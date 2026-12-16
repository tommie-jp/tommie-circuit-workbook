---
book: fpga
chapter: 16
id: 16-2
title: Sending one frame — Manchester coding and CRC-32 in logic, the FCS checked in simulation
tier: 300
source: 自作。フレームの中身は番外 5-2 と同じ形
board: PF
device: FPGA
ja: 8dc8bcf338f0b2e29d7cbc9cf8ac8dbde7e87328
---

# 16-2 Sending one frame — Manchester coding and CRC-32 in logic, the FCS checked in simulation

> [!WARNING]
> **This exercise has not been built on hardware.** The transmit circuit was run in Verilator, the TX+ and TX− sequences it produced were decoded in Python, and the CRC was checked against a separate calculation (zlib).
> Synthesis, place-and-route and bitstream generation were run on a local PC. Programming the board, checking that UDP reaches a PC, and measuring with the AD3 were not done.

The board of [16-1](01-link-pulse.md) is used as it is. The schematic and wiring diagram are Fig. 1 and Fig. 2 of 16-1 and are not repeated here (only Verilog is added).
There is no oscilloscope figure either. What is looked at is a sequence of zeros and ones, so a Logic screen is used (the waveform on the line is in Fig. 5 of 16-1 and Fig. 6 of 05-etc 5-2).
To build with the Tang Nano 9K, open "Building it with the Tang Nano 9K" at the end of the synthesis and place-and-route section (8-2).

## Aim

A **frame** is added to the link pulses of 16-1. Once a second, one UDP broadcast is sent and received by a PC connected to the same router.
In 5-2 the CPU of the Pico 2 turned the frame into a sequence of symbols four times as long and handed it to the PIO. Here there is no CPU, so three jobs are done in logic.

1. **Send in order** — a state machine outputs the preamble, SFD, data, FCS and end marker in turn
2. **Manchester coding** — each bit becomes two symbols. One XOR
3. **Calculate CRC-32** — calculate it one bit at a time while sending the data, and send it as the last 4 bytes (FCS)

A frame whose FCS is wrong by even one bit is **silently discarded** by the PC's LAN port (it does not appear in Wireshark either). Before puzzling over "it does not arrive" on hardware,
this exercise first confirms in simulation that the FCS is right.

## Frame format

In the order it flows on the wire. Within a byte, **the LSB (lowest digit) goes first**.

| Section | Length | Contents |
| --- | --- | --- |
| preamble | 7 bytes | `0x55`. On the wire 1, 0, 1, 0, …; the receiver locks its clock to it |
| SFD | 1 byte | `0xD5`. On the wire 1, 0, 1, 0, 1, 0, 1, 1. The final 1, 1 marks the start of the frame |
| data | 60 bytes | destination MAC 6, source MAC 6, EtherType 2, IP header 20, UDP header 8, UDP data 18 |
| FCS | 4 bytes | CRC-32 of the 60 data bytes |
| TP_IDL | 300 ns | HIGH for 6 symbols. Marks the end of the frame |

- 60 data bytes is the minimum (64 bytes with the FCS). A short frame is padded with zeros to 60 bytes. This exercise makes the UDP data 18 bytes so the total is exactly 60 bytes
- The frame length is (8 + 60 + 4) bytes × 8 bits × 100 ns = **57.6 µs**. 57.9 µs with TP_IDL
- Leave at least 9.6 µs between frames. Link pulses are sent 16 ms after the last frame

## Manchester coding is one XOR

Each bit (100 ns) is split into two symbols (50 ns each), the first half and the second half, and **always changes direction in the middle**.
1 is LOW → HIGH, 0 is HIGH → LOW. The receiver can recover the clock from the transition in the middle (16-3).

| Bit | First half (`half` = 0) | Second half (`half` = 1) |
| --- | --- | --- |
| 1 | LOW | HIGH |
| 0 | HIGH | LOW |

As a formula, the table is `(bit ^ half) ? LOW : HIGH`. LOW when the bit and `half` differ, HIGH when they are the same.

## Calculating CRC-32 one bit at a time

The C program of 5-2 calculated the CRC with a loop that went round 8 times per byte. In logic it is calculated only **once per bit sent**.

```text
next crc = (crc shifted 1 bit right) ^ ((crc[0] ^ bit sent) ? 0xEDB88320 : 0)
```

- The initial value is `0xFFFFFFFF`. When the 480 data bits have been sent, **`crc` inverted is the FCS**
- The FCS is sent lowest digit first. In logic, it is just a matter of sending `~crc[0]` 32 times while shifting `crc` right; no other register is needed
- `0xEDB88320` is the CRC-32 polynomial `0x04C11DB7` with its bits reversed. Matched to the LSB-first order, it becomes the right-shifting form

## Verilog

`eth_tx.v` is the whole transmitter. It replaces `nlp_tx` of 16-1 (it also sends the link pulses).

```verilog
// 10BASE-T transmitter. start sends one frame; while nothing is being sent, a link pulse (NLP) goes out every 16 ms.
// Order sent: preamble 7 bytes (0x55), SFD (0xD5), len data bytes, FCS 4 bytes (CRC-32), TP_IDL (HIGH for 300 ns).
// Symbols are 2 bits: 00 = idle, 01 = LOW (TX- is H), 10 = HIGH (TX+ is H). Same convention as 16-1
module eth_tx #(
    parameter INTERVAL_SYM = 320000   // link pulse interval. 320,000 symbols x 50 ns = 16 ms
) (
    input             clk,      // 60 MHz from the PLL
    input             rst,
    input             start,    // set to 1 for one clock to send one frame
    input      [10:0] len,      // number of data bytes (from the destination MAC up to just before the FCS; 60 or more)
    output reg [10:0] rd_idx,   // number of the next data byte needed. rd_data only has to be ready within one byte time
    input      [7:0]  rd_data,
    output reg        tx_p,     // TX+
    output reg        tx_m,     // TX-
    output            busy      // 1 while a frame is being sent
);
    localparam S_IDLE = 3'd0, S_PRE = 3'd1, S_DATA = 3'd2, S_FCS = 3'd3, S_TPIDL = 3'd4;
    localparam IDLE = 2'b00, LOW = 2'b01, HIGH = 2'b10;
    localparam GAP_SYM = 19'd194;      // 2 symbols of link pulse + 9.6 us between frames (192 symbols)

    reg [1:0]  phase;                  // divides 60 MHz by 3
    reg [2:0]  state;
    reg        pending;                // start received, waiting to begin sending
    reg [18:0] idle_sym;               // number of symbols since entering idle
    reg [7:0]  cur;                    // byte being sent now
    reg [2:0]  bitcnt;                 // which bit within the byte (sent LSB first)
    reg        half;                   // first half (0) or second half (1) of the bit
    reg [10:0] nbyte;                  // number of bytes sent so far in this section
    reg [31:0] crc;

    wire sym_en = (phase == 2'd2);
    wire tx_bit = (state == S_FCS) ? ~crc[0] : cur[bitcnt];
    // Manchester: 1 is LOW -> HIGH, 0 is HIGH -> LOW (always changes in the middle of the bit)
    wire [1:0] manchester = (tx_bit ^ half) ? LOW : HIGH;
    wire [31:0] crc_next = {1'b0, crc[31:1]} ^ ((crc[0] ^ tx_bit) ? 32'hEDB88320 : 32'h0);
    wire byte_end = half && (bitcnt == 3'd7);

    assign busy = (state != S_IDLE);

    always @(posedge clk)
        if (rst) begin
            phase    <= 2'd0;
            state    <= S_IDLE;
            pending  <= 1'b0;
            idle_sym <= 19'd0;
            cur      <= 8'h55;
            bitcnt   <= 3'd0;
            half     <= 1'b0;
            nbyte    <= 11'd0;
            crc      <= 32'hFFFFFFFF;
            rd_idx   <= 11'd0;
            tx_p     <= 1'b0;
            tx_m     <= 1'b0;
        end else begin
            phase <= sym_en ? 2'd0 : phase + 2'd1;
            if (start) pending <= 1'b1;
            if (sym_en) begin
                case (state)
                    S_IDLE: begin
                        {tx_p, tx_m} <= (idle_sym < 19'd2) ? HIGH : IDLE;       // the first 2 symbols are the link pulse
                        idle_sym <= (idle_sym == INTERVAL_SYM - 1) ? 19'd0 : idle_sym + 19'd1;
                        if (pending && idle_sym >= GAP_SYM) begin
                            state   <= S_PRE;
                            pending <= 1'b0;
                            cur     <= 8'h55;
                            bitcnt  <= 3'd0;
                            half    <= 1'b0;
                            nbyte   <= 11'd0;
                            crc     <= 32'hFFFFFFFF;
                            rd_idx  <= 11'd0;
                        end
                    end
                    S_TPIDL: begin
                        {tx_p, tx_m} <= HIGH;                                   // end-of-frame marker. HIGH for 6 symbols
                        nbyte <= nbyte + 11'd1;
                        if (nbyte == 11'd5) begin
                            state    <= S_IDLE;
                            idle_sym <= 19'd2;                                  // next link pulse 16 ms later
                        end
                    end
                    default: begin                                              // S_PRE, S_DATA, S_FCS
                        {tx_p, tx_m} <= manchester;
                        half <= ~half;
                        if (half) begin
                            bitcnt <= bitcnt + 3'd1;
                            if (state == S_DATA) crc <= crc_next;
                            if (state == S_FCS)  crc <= {1'b0, crc[31:1]};
                        end
                        if (byte_end) begin
                            nbyte <= nbyte + 11'd1;
                            case (state)
                                S_PRE:
                                    if (nbyte == 11'd7) begin                   // sent up to the SFD
                                        state  <= S_DATA;
                                        nbyte  <= 11'd0;
                                        cur    <= rd_data;
                                        rd_idx <= 11'd1;
                                    end else begin
                                        cur <= (nbyte == 11'd6) ? 8'hD5 : 8'h55;
                                    end
                                S_DATA:
                                    if (nbyte == len - 11'd1) begin
                                        state <= S_FCS;
                                        nbyte <= 11'd0;
                                    end else begin
                                        cur    <= rd_data;
                                        rd_idx <= rd_idx + 11'd1;
                                    end
                                default:                                        // S_FCS
                                    if (nbyte == 11'd3) begin
                                        state <= S_TPIDL;
                                        nbyte <= 11'd0;
                                    end
                            endcase
                        end
                    end
                endcase
            end
        end
endmodule
```

- There are 5 states (idle, preamble, data, FCS, TP_IDL). From the preamble to the FCS the same "send 1 bit as 2 symbols" mechanism is used; the only difference is **where the bit comes from** (`tx_bit`)
- The data is received one byte at a time from outside. `rd_idx` shows "the number of the next byte needed", and `rd_data` is taken in at the byte boundary.
  One byte takes 48 clocks, so the outside circuit can prepare it slowly. This form is also used in 16-5 to rewrite a received frame and send it back
- The CRC is calculated over the data section only (the preamble and SFD are not included). In the FCS section, the same register is shifted right and sent
- After a frame is sent, `idle_sym` goes back to 2. The link pulse comes 16 ms after the last one sent, not right behind the frame
- `start` may come at any time. If it comes right after a link pulse, sending waits until `GAP_SYM` (9.7 µs) has passed

The top module `top_tx_20k` puts the 60-byte frame in a table read with `$readmemh` (8-24) and issues `start` once a second.
`tx_busy` (IO42) is 1 while a frame is being sent and is used as the AD3 trigger. It is the same pin as `beat` in 16-1; only its job changes.
The full text is sim/02-tx-frame-20k.v and the constraints are sim/02-tx-frame-20k.cst. The PLL is `pll60.v` of 16-1 (the 20K version), used as it is.

```verilog
    reg [7:0] frame [0:63];
    initial $readmemh("frame.hex", frame);

    always @(posedge clk60) begin
        rd_data <= frame[rd_idx[5:0]];
        // (omitted) each time timer counts 60,000,000, set start to 1 for one clock
    end

    eth_tx tx (.clk(clk60), .rst(rst_sync[1]), .start(start), .len(11'd60),
               .rd_idx(rd_idx), .rd_data(rd_data), .tx_p(tx_p), .tx_m(tx_m), .busy(tx_busy));
```

### Making the 60 bytes of the frame

The IP header checksum is a fixed number once the contents are fixed, so the logic does not calculate it; it is calculated on the PC and written into the table.
`gen` of sim/02-tx-frame-frame.py writes out the 60 bytes in hexadecimal, one byte per line.

```bash
# bash on WSL2
python3 -I 02-tx-frame-frame.py gen > frame.hex
```

| Item | Value |
| --- | --- |
| destination MAC | `ff:ff:ff:ff:ff:ff` (broadcast; the other side's MAC need not be known) |
| source MAC | `02:00:00:00:00:02` (a locally administered address) |
| IP | 192.168.1.251 → 255.255.255.255, TTL 64, UDP |
| UDP | port 1234 → 1234, checksum 0 (may be omitted in IPv4) |
| UDP data | `FPGA 10BASE-T 16-2` (18 bytes) |

Match the source IP address to the router's LAN by rewriting `SRC_IP` in the script (if the router is 192.168.0.1, use 192.168.0.251).

## Checking the FCS in simulation

The testbench (sim/02-tx-frame-tb.v) has `eth_tx` send one frame and writes TX+ and TX− to a file every clock.
`check` in the same script reads it back. **To check with a calculation separate from the circuit**, the CRC is recalculated with Python's `zlib.crc32`.

```bash
# bash on WSL2
verilator --lint-only -Wall eth_tx.v
verilator --binary --timing --top-module tb_tx tb.v eth_tx.v
./obj_dir/Vtb_tx
python3 -I 02-tx-frame-frame.py check dump.txt
```

```text
frame length: 3474 clocks (width of busy)
OK  symbols (preamble to FCS): 1152
OK  TP_IDL HIGH symbols: 6
OK  preamble and SFD: 55555555555555d5
OK  data 60 bytes: ffffffffffff0200…
OK  FCS (vs zlib.crc32): 83fb6662
OK  IP header checksum (0 when summed again): 0
destination ff:ff:ff:ff:ff:ff  source 02:00:00:00:00:02  EtherType 0x0800
IP 192.168.1.251 → 255.255.255.255  UDP 1234 → 1234  data 'FPGA 10BASE-T 16-2'
```

3,474 clocks is 1,158 symbols = 57.9 µs, the same as the calculation in the table above.

## Synthesis and place-and-route

The steps are the same as in 16-1 (the top module is `top_tx_20k`, and `eth_tx.v` is added to the files). Programming the board was not done.

```bash
# bash on WSL2
yosys -p "read_verilog top_tx_20k.v pll60.v eth_tx.v; synth_gowin -family gw2a -top top_tx_20k -json tx.json"
nextpnr-himbaechel --json tx.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=tx.cst --freq 60
gowin_pack -d GW2A-18C -o tx.fs pnr.json
```

| What to look at | Result |
| --- | --- |
| resources used (nextpnr) | IOB 6 / 384, LUT4 367 / 20,736, ALU 112 / 15,552, DFF 126 / 15,552, BSRAM 0 / 46, rPLL 1 / 2 |
| maximum frequency estimate for 60 MHz | 210.35 MHz (PASS at 60.00 MHz) |
| size of `tx.fs` | 4,618,782 bytes |

The 60-byte table did not become block RAM; it was built from LUTs (BSRAM 0). The LUTs used are about 2 % of the 20K.

### Building it with the Tang Nano 9K

<details><summary>Pin table, top level, constraints and synthesis results for the 9K</summary>

On the 9K (8-2) the 9K board of 16-1 (Fig. 7 of 16-1) is used as it is, and `eth_tx.v` does not change by a single line. Only the pin numbers differ.

| Signal | 20K pin (header number) | 9K pin (header number) |
| --- | --- | --- |
| `tx_p`, `tx_m` | IO71, IO72 (23, 24) | IO32, IO31 (27, 28) |
| `tx_busy` | IO42 (36) | IO48 (30) |
| `clk` (27 MHz on the board) | 4 | 52 |
| `led_lock_n`, `led_tx_n` (board LEDs) | 15, 16 | 10, 11 |

The 9K top module is `top_tx` (in sim/02-tx-frame.v), the constraints are sim/02-tx-frame.cst, and the PLL is the 9K `pll60.v` of 16-1.

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "tx_p" 32;
IO_PORT "tx_p" IO_TYPE=LVCMOS33 DRIVE=24;
IO_LOC "tx_m" 31;
IO_PORT "tx_m" IO_TYPE=LVCMOS33 DRIVE=24;
IO_LOC "tx_busy" 48;
IO_PORT "tx_busy" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "led_lock_n" 10;
IO_PORT "led_lock_n" PULL_MODE=UP DRIVE=8;
IO_LOC "led_tx_n" 11;
IO_PORT "led_tx_n" PULL_MODE=UP DRIVE=8;
```

For the 9K, run synthesis and place-and-route with the device names changed (drop `-family` from `synth_gowin`, use `--device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C` and `gowin_pack -d GW1N-9C`).

| What to look at | Result |
| --- | --- |
| resources used (nextpnr) | IOB 6 / 276, LUT4 367 / 8,640, ALU 112 / 6,480, DFF 126 / 6,480, BSRAM 0 / 26, rPLL 1 / 2 |
| maximum frequency estimate for 60 MHz | 106.73 MHz (PASS at 60.00 MHz) |

For the instrument settings and expected values, read the pin and LED numbers from the table above (the logic-analyzer GND is Y11).

</details>

## Instrument settings

The instrument is Logic on the Analog Discovery 3 (3.3 V, 125 MS/s). The connections are the same as in 16-1; only DIO2 changes its role from `beat` to `tx_busy`.

| Item | Setting |
| --- | --- |
| Logic | DIO2 = IO42 (`tx_busy`), DIO1 = IO71 (`tx_p`), DIO0 = IO72 (`tx_m`), GND = GND of the Tang Nano 20K (position 26) |
| Sampling | 125 MS/s (8 ns). 6 samples per 50 ns symbol |
| Trigger | rising edge of DIO2. A frame comes once a second |
| Time base | 10 µs/div for the whole frame (Fig. 1), 100 ns/div for the start of the preamble (Fig. 2) |

At 125 MS/s the capture is 262 µs long, so one frame (57.9 µs) fits in one capture.

### Expected Logic screen

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/16-ethernet-10base-t/logic/02-tx-frame-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 One frame — tx_busy is H for 57.9 µs
device: ad3
time: 10us/div
sample: 125MHz
signals:
  tx_busy: dio2 pulse 10us 57.9us
cursors: [15us, 72.9us]
trigger: tx_busy rising at 10us
```

</details>

Fig. 1 shows only `tx_busy` (at 10 µs/div the transitions of `tx_p` and `tx_m` are too fine to read).
X1 is placed 5 µs after the rising edge and X2 5 µs after the falling edge, so ΔX (Δ is delta) = 57.9 µs equals the length of the H.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/16-ethernet-10base-t/logic/02-tx-frame-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Preamble — 100 ns per bit, tx_p and tx_m opposite
device: ad3
time: 100ns/div
sample: 125MHz
signals:
  tx_busy: dio2 pulse 50ns 5us
  tx_p: dio1 pattern 0001100110011001100110 bit 50ns
  tx_m: dio0 pattern 0010011001100110011001 bit 50ns
cursors: [225ns, 325ns]
trigger: tx_busy rising at 50ns
```

</details>

The start of the preamble (`0x55` = 1, 0, 1, 0, … from the LSB). Bit 1 is LOW → HIGH (`tx_m` is H, then `tx_p` is H), bit 0 the reverse.
Ones and zeros alternate, so two symbols of the same polarity come in a row, and **the only transitions are in the middle of each bit, every 100 ns**.
The cursors are placed in the middle of symbols, 100 ns apart. ΔX is the length of one bit.

## Values to check

Calculated values and values from the tools. Not measured on hardware.

| What | Value | Basis |
| --- | --- | --- |
| frame length (ΔX in Fig. 1) | 57.9 µs (57.6 µs + TP_IDL 0.3 µs) | 3,474 clocks in the testbench |
| length of one bit (ΔX in Fig. 2) | 100 ns (1/ΔX is 10 MHz) | 6 clocks |
| FCS | `83 fb 66 62` (in sending order) | agrees with `zlib.crc32` |
| frame interval | 1 s | `PERIOD_CLK` |
| board LED (pin 16) | turns on and off once a second | `led_tx_n` |
| UDP received on the PC | 192.168.1.251:1234 → 255.255.255.255:1234, `FPGA 10BASE-T 16-2` | `frame.hex` |
| resources used (nextpnr) | 367 LUT4, 126 DFF | place-and-route output |

To receive it, run the following on a PC (Linux) connected to the same router. One line a second means success. Wireshark also shows it (`udp.port == 1234`).

```bash
# bash on a Linux PC (WSL2 does not reach the LAN directly with its default NAT)
nc -ul 1234
```

## When it does not arrive

1. **Is the router's LED on?** — If not, go back to 16-1 (the link pulses come from the same circuit)
2. **Does the LED on pin 16 change once a second?** — If not, `start` is not being issued
3. **Do Fig. 1 and Fig. 2 appear?** — Is the width of `tx_busy` 57.9 µs, and is the start of the preamble shaped as in Fig. 2?
4. **Is the PC's LAN port counting errors?** — The LAN port and driver discard frames with a wrong FCS, and they do not appear in Wireshark.
   With `ethtool -S <name of the LAN port>`, see whether the CRC error count (its name differs by driver) rises each time a frame is sent.
   If it rises, the frames arrive but their contents are corrupted (the swing on the line, or the timing of the transitions)
5. **The PC's firewall** — Is it dropping broadcast UDP? If it appears in Wireshark but not in `nc`, this is the place

## Verification by simulation (including items out of scope)

The files of the main text and of the 9K subsection were run with Verilator 5.053, Python 3 (`zlib`), Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63 and gowin_pack (Apicula 0.35.dev3).
The files are sim/02-tx-frame-eth-tx.v, sim/02-tx-frame-tb.v, sim/02-tx-frame-frame.py and sim/02-tx-frame-frame.hex,
for the 20K sim/02-tx-frame-20k.v and sim/02-tx-frame-20k.cst (the PLL is sim/01-link-pulse-pll60-20k.v), and for the 9K sim/02-tx-frame.v and sim/02-tx-frame.cst.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`eth_tx.v`, `-Wall`) | 0 warnings | 0 (`-Wno-DECLFILENAME`) | Agrees |
| frame length | 57.9 µs | 3,474 clocks = 1,158 symbols | Agrees |
| preamble to FCS | (8 + 60 + 4) × 16 = 1,152 symbols | 1,152 | Agrees |
| TP_IDL | HIGH for 6 symbols | 6 | Agrees |
| preamble and SFD | `55` × 7, `d5` | same | Agrees |
| 60 data bytes | same as `frame.hex` | same | Agrees |
| FCS | same as `zlib.crc32` | agrees at `83fb6662` | Agrees |
| IP header checksum | 0 when summed again | 0 | Agrees |
| 20K resources used (nextpnr, `GW2AR-LV18QN88C8/I7`) | IOB 6, LUT4 367, ALU 112, DFF 126, BSRAM 0, rPLL 1 / 2 | same | Agrees |
| 20K maximum frequency for 60 MHz | 210.35 MHz | 210.35 MHz (PASS at 60.00 MHz; same on 2 runs) | Agrees |
| 20K `tx.fs` | 4,618,782 bytes | same | Agrees |
| 9K resources used (nextpnr) | IOB 6, LUT4 367, ALU 112, DFF 126, BSRAM 0 | same | Agrees |
| 9K maximum frequency for 60 MHz | 106.73 MHz | 106.73 MHz (PASS at 60.00 MHz) | Agrees |

Numbers not checked: the waveform on the line, the router receiving it and passing it to the PC, and its appearing in `nc` on the PC (hardware is needed).

## Sources

Original work. The frame contents and the procedure for receiving on a PC have the same form as 05-etc [5-2](../../05-etc/05-ethernet-10base-t/02-tx-link-pulse.md).

See also: [Ethernet frame (Wikipedia)](https://en.wikipedia.org/wiki/Ethernet_frame) (preamble, SFD, LSB-first order, 64-byte minimum, CRC-32),
[10BASE-T FPGA interface on fpga4fun.com](https://www.fpga4fun.com/10BASE-T.html) (an earlier example of sending UDP from FPGA pins),
[DP83848C datasheet (Texas Instruments)](https://www.ti.com/lit/ds/symlink/dp83848c.pdf) (an implemented TP_IDL length, typically 300 ns),
[UNH-IOL 10BASE-T MAU test suite (v5.1)](https://www.iol.unh.edu/sites/default/files/testsuites/ethernet/CL14_MAU/MAU_Test_Suite_v5.1.pdf) (9.6 µs between frames),
[Netdev features — Linux kernel documentation](https://www.kernel.org/doc/html/latest/networking/netdev-features.html) (frames with a wrong FCS are discarded by default; `rx-fcs` and `rx-all`)
