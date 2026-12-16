---
book: fpga
chapter: 15
id: 15-2
title: Reading and Writing the PSRAM of the 9K — 64 Mbit of Memory inside the Package
tier: 200
source: 自作
board: BB
device: FPGA
ja: a366e9663e90d54b8518f63f2b1405e988614a47
---

# 15-2 Reading and Writing the PSRAM of the 9K — 64 Mbit of Memory inside the Package

> [!WARNING]
> **This exercise has not been built on hardware.** The controller passed the Verilator lint and a test against a homemade PSRAM model.
> Synthesis, place-and-route and bitstream generation also went through on my PC, and I checked that the 26 PSRAM wires were placed at their fixed locations inside the package.
> **Programming the board, and whether the real PSRAM can be read and written, have not been checked.** The model was written by me from general HyperRAM documents;
> the documents of the chip inside the 9K (said to be a Winbond W955D8MBYA) could not be obtained. **Whether the latency setting works with the chip inside is not verified**.

The FPGA of the Tang Nano 9K (GW1NR-9) holds two **PSRAM** chips inside its package. Each is 32 Mbit, 64 Mbit in total.
That is about 140 times the block RAM (468 kbit). A PSRAM is a DRAM inside and does its own refresh. Unlike the SDRAM of 15-3, the user does not have to send refreshes.

In exchange it has few wires. There are only 8 data wires, and the command, the address and the data all travel on these 8 wires in turn. On top of that, one byte is sent on **both the rising and the falling edge of the clock** (DDR).
In this exercise you write a small controller of your own that writes all 16 bits × 2 097 152 words of one of the two chips and reads them back.

The Analog Discovery 3 is not included (the PSRAM wires are connected inside the package and no pins come out). The wiring diagram shows only the wiring that runs the board from batteries (Fig. 2).
The screen figure is one read drawn from the times of the simulation (Fig. 1).

## Inside the PSRAM

| Item | Value | Source |
| --- | --- | --- |
| capacity | 32 Mbit × 2 chips | Gowin DS117 |
| data wires | 8 per chip, sent on both edges (DDR) | (same) |
| strobe | RWDS (shared by read and write), 1 per chip | (same) |
| clock | up to 166 MHz | (same) |
| power supply | 1.8 V. The connected IO bank is also 1.8 V | DS117, UG803 |
| wire names | `O_psram_ck[1:0]`, `O_psram_ck_n[1:0]`, `O_psram_cs_n[1:0]`, `O_psram_reset_n[1:0]`, `IO_psram_dq[15:0]`, `IO_psram_rwds[1:0]` | Apicula table |

This set of wires (CK and CK#, CS#, RWDS, 8 DQ) is the same as a memory of the **HyperRAM** type, and the public controller for the PSRAM of the 9K (zf3/psram-tang-nano-9k) also treats it as HyperRAM.
DS117 has no command table, so this exercise was written to the rules of a general HyperRAM document (Infineon S27KS0642).

## The shape of one transaction

One transaction runs from CS# going low to CS# going high. CK may be stopped; the transaction advances by as many CK cycles as you run.

| Order | CK number | On the wires | Driven by |
| --- | --- | --- | --- |
| 1 | 1–3 | 48 bits (6 bytes) of command and address | FPGA |
| 2 | 4 to (3 + latency − 1) | nothing. Waiting for the PSRAM to open the row | — |
| 3 | 3 + latency | one data word (upper byte, lower byte). Continue CK for the next word | FPGA when writing, PSRAM when reading |

The 48 bits of command and address have these meanings, from the top.

| Bit | Meaning | Value in this exercise |
| --- | --- | --- |
| 47 | 1 = read, 0 = write | — |
| 46 | 0 = memory, 1 = configuration register | — |
| 45 | 1 = advance the address in sequence | 1 |
| 44–16 | upper part of the word address (bit 3 and up) | address bits 20–3 packed at the bottom |
| 15–3 | not used | 0 |
| 2–0 | lower 3 bits of the word address | — |

- The **latency** is the number of CK cycles from the rising edge of the third CK to the rising edge of the data CK. It is set by configuration register 0
- **RWDS** has three roles. Between the command and address, the PSRAM drives it to signal "double the latency"; when reading it is a strobe that moves with the data;
  when writing it is a mask driven by the FPGA (only the bytes with 0 are written)
- The latency right after power-up differs by chip (the Infineon part is 2 × 7 clocks). So **the first thing is to write configuration register 0 to set it**.
  A register write has no latency: the 2 bytes of the value follow right after the command and address `60 00 01 00 00 00`

The value this exercise writes is `0x8FEF`: latency 3 clocks (bits 7–4 = 1110), always doubled (bit 3 = 1), so **the data is on the 9th CK**.
With the latency always doubled, the RWDS between the command and address does not need to be watched. This "3 clocks" value is the same as the value the zf3 controller uses on the 9K.

## Making DDR with ordinary flip-flops

In DDR the data is sent so that it arrives in the **middle** between the CK edges. If the FPGA clock and CK have the same frequency,
the data has to change every half clock and CK has to be shifted by a quarter period, which needs ODDR at the output, IDDR at the input and a PLL for the shifted clock (8-10). The zf3 controller works in this form at 81 MHz.

This exercise does the opposite and **runs slowly**. CK is a quarter of `clk` (6.75 MHz), and one CK period is split into four ticks.

| Tick | Action |
| --- | --- |
| 0 | put the first byte on the wires (CK is 0) |
| 1 | raise CK. The PSRAM reads the first byte |
| 2 | put the second byte on the wires |
| 3 | lower CK. The PSRAM reads the second byte |

The data changes one clock (37 ns) before the CK edge and holds until one clock after it. The PSRAM needs 0.6 ns before and after, so this is enough.
When reading, the data is taken in the tick after CK moves. The PSRAM data comes out within 5.5 ns of the CK edge, so it is settled 37 ns later.
Both the output and the input need only ordinary flip-flops clocked on the rising edge of `clk`.

The point to watch is that **CS# may stay low for at most 4 µs**. During that time the PSRAM cannot do its own refresh.
One transaction of this exercise fits in 41 clocks (1.52 µs). If you make CK slower than this, count again.

## Controller

```verilog
// A small controller for a HyperRAM-type PSRAM. One read or write is one word (16 bits). Only one of the chips is used.
// CK is a quarter of clk (6.75 MHz at 27 MHz). The data changes one clock before the CK edge, so
// DDR, which sends on both edges, can be made with ordinary flip-flops only (no ODDR, IDDR or PLL)
module psram_ctrl #(
    parameter integer T_INIT = 8192,     // wait after releasing reset (clocks). 303 µs at 27 MHz (150 µs or more)
    parameter [15:0]  CR0    = 16'h8FEF, // value written to configuration register 0: latency 3 clocks, always doubled
    parameter integer LAT    = 6         // CK cycles from the command and address to the data (2 × 3 clocks)
) (
    input             clk,
    input             rst,
    // user side
    input             req,       // set to 1 and wait. Lower it on the clock where ack is 1
    input             we,        // 1 = write, 0 = read
    input      [20:0] addr,      // word (16-bit) address. 2 097 152 words per chip
    input      [15:0] wdata,
    output reg [15:0] rdata,
    output reg        ack,       // 1 only on the clock where it finishes
    output            ready,     // initialization is done
    output reg        rwds_ok,   // on a read, RWDS moved 1 → 0 together with the data
    // PSRAM (one chip)
    output reg        ck,
    output reg        ck_n,
    output reg        cs_n,
    output reg        reset_n,
    output reg [7:0]  dq_o,
    output reg        dq_oe,
    input      [7:0]  dq_i,
    output reg        rwds_o,
    output reg        rwds_oe,
    input             rwds_i
);
    localparam [2:0] S_RESET = 3'd0, S_WAIT = 3'd1, S_IDLE = 3'd2, S_RUN = 3'd3, S_END = 3'd4;
    localparam [1:0] K_CFG = 2'd0, K_WRITE = 2'd1, K_READ = 2'd2;

    localparam integer IW = $clog2(T_INIT);

    // number of the CK that carries the data (counted from 1). Command and address are 1–3, the configuration value 4, read/write data 3 + LAT
    localparam [4:0] N_DATA = 5'd3 + LAT[4:0];

    reg [2:0]    state;
    reg [1:0]    kind;       // what is being done
    reg [IW-1:0] icnt;
    reg          init_done;
    reg [1:0]    q;          // the 4 ticks within one CK period
    reg [4:0]    n;          // which CK (0 is the preparation after CS# goes low)
    reg [47:0]   ca;         // 6 bytes of command and address
    reg [15:0]   wd;
    reg [7:0]    hi;         // upper byte that was read
    reg          rwds_hi;    // RWDS at the upper byte

    assign ready = init_done;

    wire [4:0] last = (kind == K_CFG) ? 5'd4 : N_DATA;   // number of the last CK

    always @(posedge clk)
        if (rst) begin
            state <= S_RESET; kind <= K_CFG; icnt <= {IW{1'b0}}; init_done <= 1'b0;
            q <= 2'd0; n <= 5'd0; ca <= 48'd0; wd <= 16'd0; hi <= 8'd0; rwds_hi <= 1'b0;
            ck <= 1'b0; ck_n <= 1'b1; cs_n <= 1'b1; reset_n <= 1'b0;
            dq_o <= 8'd0; dq_oe <= 1'b0; rwds_o <= 1'b0; rwds_oe <= 1'b0;
            rdata <= 16'd0; ack <= 1'b0; rwds_ok <= 1'b0;
        end else begin
            ack <= 1'b0;
            case (state)
                S_RESET:                             // 1. hold RESET# low for 16 clocks, then release it
                    if (icnt == 15) begin
                        reset_n <= 1'b1; icnt <= {IW{1'b0}}; state <= S_WAIT;
                    end else icnt <= icnt + 1'b1;
                S_WAIT:                              // 2. wait 150 µs or more, then write configuration register 0
                    if (icnt == T_INIT[IW-1:0] - 1'b1) begin
                        kind <= K_CFG;
                        ca   <= 48'h6000_0100_0000;
                        wd   <= CR0;
                        cs_n <= 1'b0; q <= 2'd0; n <= 5'd0; state <= S_RUN;
                    end else icnt <= icnt + 1'b1;
                S_IDLE:
                    if (req && !ack) begin           // 3. read or write. Build the 48 bits of command and address and lower CS#
                        kind <= we ? K_WRITE : K_READ;
                        ca   <= {!we, 1'b0, 1'b1, 11'd0, addr[20:3], 13'd0, addr[2:0]};
                        wd   <= wdata;
                        cs_n <= 1'b0; q <= 2'd0; n <= 5'd0; state <= S_RUN;
                    end
                S_RUN: begin
                    q <= q + 2'd1;
                    case (q)
                        2'd0: begin                  // put the first byte on the wires (CK is 0)
                            if (n >= 5'd1 && n <= 5'd3) begin
                                dq_o <= ca[47:40]; dq_oe <= 1'b1;
                            end else if (n == last && kind != K_READ) begin
                                dq_o <= wd[15:8]; dq_oe <= 1'b1;
                            end else
                                dq_oe <= 1'b0;
                            // when writing, drive RWDS at 0 from the CK before the data (0 = write this word)
                            rwds_oe <= (kind == K_WRITE && n >= N_DATA - 5'd1);
                            rwds_o  <= 1'b0;
                        end
                        2'd1:                        // raise CK. The PSRAM reads the first byte
                            if (n >= 5'd1 && n <= last) begin
                                ck <= 1'b1; ck_n <= 1'b0;
                            end
                        2'd2: begin                  // put the second byte on the wires
                            if (n >= 5'd1 && n <= 5'd3) begin
                                dq_o <= ca[39:32]; ca <= {ca[31:0], 16'd0};
                            end else if (n == last && kind != K_READ)
                                dq_o <= wd[7:0];
                            // when reading: take the upper byte that came out on the CK rising edge
                            if (kind == K_READ && n == N_DATA) begin
                                hi <= dq_i; rwds_hi <= rwds_i;
                            end
                        end
                        default: begin               // lower CK. The PSRAM reads the second byte
                            ck <= 1'b0; ck_n <= 1'b1;
                            if (n == last) state <= S_END;
                            n <= n + 5'd1;
                        end
                    endcase
                end
                default: begin                       // S_END: raise CS# one clock after CK went low
                    q <= q + 2'd1;
                    if (q == 2'd0) begin
                        // when reading: take the lower byte that came out on the CK falling edge
                        if (kind == K_READ) begin
                            rdata   <= {hi, dq_i};
                            rwds_ok <= rwds_hi && !rwds_i;
                        end
                        cs_n <= 1'b1; dq_oe <= 1'b0; rwds_oe <= 1'b0;
                    end
                    if (q == 2'd3) begin             // raise CS# and wait 3 clocks
                        if (kind == K_CFG) init_done <= 1'b1;
                        else ack <= 1'b1;
                        state <= S_IDLE;
                    end
                end
            endcase
        end
endmodule
```

- Initialization is: lower and release RESET# → wait 150 µs or more → write configuration register 0
- `rwds_ok` marks whether RWDS moved 1 → 0 together with the data on a read. If the latency is miscounted, this does not match

## Top level

`mem_test16` (`sim/02-psram-9k-test.v`) is the 16-bit version of `mem_test` of 15-3. It writes a value made from the address to every address, and after writing them all, reads them back and compares.
A word with `rwds_ok` at 0 is also counted as a failure. The LED and UART output are the same as 15-3 (`sim/02-psram-9k-top.v`). Only the part that connects to the PSRAM is shown.

```verilog
    // connect to chip 0. Chip 1 is not selected (CS# = 1) and its clock is stopped
    assign O_psram_ck      = {1'b0, ck};
    assign O_psram_ck_n    = {1'b1, ck_n};
    assign O_psram_cs_n    = {1'b1, cs_n};
    assign O_psram_reset_n = {reset_n, reset_n};
    assign IO_psram_dq[7:0]  = dq_oe ? dq_o : 8'bz;
    assign IO_psram_dq[15:8] = 8'bz;
    assign IO_psram_rwds[0]  = rwds_oe ? rwds_o : 1'bz;
    assign IO_psram_rwds[1]  = 1'bz;
```

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "btn_n" 4;
IO_PORT "btn_n" IO_TYPE=LVCMOS18 PULL_MODE=UP;
IO_LOC "txd" 17;
IO_PORT "txd" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "led_n[0]" 10;
IO_PORT "led_n[0]" IO_TYPE=LVCMOS18 PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[1]" 11;
IO_PORT "led_n[1]" IO_TYPE=LVCMOS18 PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[2]" 13;
IO_PORT "led_n[2]" IO_TYPE=LVCMOS18 PULL_MODE=UP DRIVE=8;
```

- **`O_psram_…` and `IO_psram_…` are fixed names**: no `IO_LOC` is written for them (the same mechanism as 15-3). They are declared with the width for both chips as in the table, and the unused chip 1 keeps CS# at 1
- The buttons and LEDs of the 9K are in the same **1.8 V bank** (BANK3) as the PSRAM, so `IO_TYPE=LVCMOS18` is written. Adding the same setting to the PSRAM wires did not change the resulting bitstream
- Running through all words takes 94 clocks per word for writing and reading together. 2 097 152 words take **about 7.3 s** (calculated value)

## Run it

```bash
# bash on WSL2
yosys -p "read_verilog top.v psram_ctrl.v mem_test16.v uart_tx.v; synth_gowin -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C \
    --vopt cst=top.cst --freq 27
gowin_pack -d GW1N-9C -o top.fs pnr.json
openFPGALoader -b tangnano9k top.fs
```

The programming on line 4 has **not been run**. After programming, the "testing" LED (pin 13) lights for about 7 seconds, and when it goes out, "pass" (pin 10) or "fail" (pin 11) lights.
The terminal on the PC (typed the same way as 8-26) shows `PASS` or `FAIL` every second. Pressing the button (pin 4) starts again.

On `FAIL`, suspect the latency first. Try changing `LAT` one step at a time, or set `CR0` to `0x8F1F` (2 × 6 clocks) and `LAT` to 12.
If that still does not work, there is the route of leaving the open tools and using the PSRAM IP of the Gowin IDE (IPUG943, listed in DS117). The inside of the IP cannot be read, but the maker has matched it to the chip inside.

## Expected single read

The times of the simulation are copied. The time CS# goes low is 0 s.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/logic/02-psram-9k.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 Address in 3 CK, data 6 CK after the 3rd
device: generic
time: 200ns/div
start: -200ns
signals:
  CS_N:    edges -200ns=1 0ns=0 1518.5ns=1
  CK:      edges -200ns=0 222.2ns=1 296.3ns=0 370.4ns=1 444.4ns=0 518.5ns=1 592.6ns=0 666.7ns=1 740.7ns=0 814.8ns=1 888.9ns=0 963.0ns=1 1037.0ns=0 1111.1ns=1 1185.2ns=0 1259.3ns=1 1333.3ns=0 1407.4ns=1 1481.5ns=0
  RWDS:    edges -200ns=0 5.5ns=1 598.1ns=0 1412.9ns=1 1487ns=0
  DQ_HOST: edges -200ns=0 185.2ns=1 629.6ns=0
  DQ_MEM:  edges -200ns=0 1412.9ns=1 1524ns=0
cursors: [518.5ns, 1407.4ns]
```

</details>

- `DQ_HOST` is high while the FPGA drives the data wires, `DQ_MEM` while the PSRAM (model) drives them. The command and address are on CK 1–3, the read data on the 9th
- X1 is the rising edge of the 3rd CK, X2 the rising edge of the 9th. ΔX (delta X) = 888.9 ns is 6 CK periods, twice the latency of 3 clocks
- `RWDS` is 1 between the command and address (the doubling signal), 0 during the wait, and moves 1 → 0 when the data comes out. The controller takes the upper byte 37 ns after X2 and the lower byte 37 ns after it lowers CK

## Running on batteries

Fig. 2 is the wiring that runs the programmed Tang Nano 9K from three AA batteries (4.5 V). The result is seen on the LEDs of the board, so the USB can be unplugged after programming.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/breadboard/02-psram-9k.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Tang Nano 9K on three AA batteries
board: full
parts:
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  U1: tang-nano-9k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  D1: schottky c1 c5 1N5819 cap=above
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - -t32 -- a32 black
```

</details>

- The battery + goes into column 1 (`a1`), then through the Schottky diode D<sub>1</sub> (1N5819; `c1` is the anode, the cathode on the striped side is `c5`)
  to the top + rail (from `a5`). A red wire runs down from the + rail to `5V` of the board (position 31, column 27).
  The battery − goes to the top − rail, and `GND` of the board (position 26, column 32) also goes to the − rail
- **D<sub>1</sub> stops the 5 V of USB from flowing into the batteries when the USB cable and the batteries are connected at the same time** (the same idea as on the VSYS of the Pico 2 in 11-11 of the circuits book).
  The 4.5 V of the batteries drops by about 0.3 V in D<sub>1</sub>, and about 4.2 V reaches `5V` (calculated value). With USB connected, the 5 V of USB is higher, so the board takes its power from USB
- The board is inserted from column 10, leaving columns 1–9 on the left free for the batteries and D<sub>1</sub>. The USB-C cable is needed only for programming (left of the figure)
- **Whether the board runs on power fed into the `5V` pin, and whether the board's internal supplies (3.3 V and others) come up at 4.2 V, has not been checked** (the board schematic has not been read).
  If it does not run, change to four NiMH cells (4.8 V) or power it from USB-C
- Only the board current (expected around 100 mA, not measured) flows through the breadboard, within the board's limits (200 mA per hole, 500 mA in total)

## Values to check

Simulation values and calculated values. Not measured on hardware.

| Measure | Simulation, calculated value | Hardware (measure and write) |
| --- | --- | --- |
| time the "testing" LED is lit | about 7.3 s (calculated value: 94 clocks × 2 097 152 words ÷ 27 MHz) | |
| result LED | "pass" (pin 10) lights | |
| UART (115 200 bps) | `PASS` every second | |
| CK frequency | 6.75 MHz (27 MHz ÷ 4) | — |
| time CS# is held low | 1.52 µs (4 µs or less) | — |
| time for initialization | 305 µs | — |
| resources used | LUT4 441, ALU 134, DFF 226 (as nextpnr counts) | — |
| maximum clock frequency | 96.08 MHz (nextpnr estimate; PASS at 27 MHz) | — |

## Verification by simulation

Run with Icarus Verilog 12.0 and Verilator 5.042. Synthesis with Yosys 0.70+16, place-and-route with nextpnr-himbaechel 0.11.1-179, the bitstream with gowin_pack (Apicula 0.37.dev29).
The files are `sim/02-psram-9k-ctrl.v`, `-test.v`, `-top.v`, `.cst`, the model `-model.v` and the test bench `-tb.v` (the transmitter is `sim/01-uart-tx.v` of 7-1; the location check is `sim/03-sdram-20k-sipcheck.py` of 15-3).

The model reads the command and address on both edges and imitates configuration register 0, writes (with the RWDS mask) and reads. It checks the wait (150 µs), the CS# time (4 µs), the times before and after the data (0.6 ns) and whether CK# is the inverse of CK, and counts the violations.
**The latency right after power-up is deliberately different from the controller's value** (2 × 6 clocks). If the configuration was not written, the results do not match.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | 0 warnings | 0 | Agrees |
| 1024 words (addresses 2049 apart) | `PASS`, 0 rule violations | same. 1 configuration, 1024 writes, 1024 reads; chip 1 does not move | Agrees |
| 16 384 words (addresses 129 apart), 1024 words (addresses in sequence) | `PASS` | `PASS` for both, 0 rule violations | Agrees |
| clocks per word | 94 | 94.0 | Agrees |
| data CK | the 9th, 888.9 ns from X1 | rising edge of the 3rd at 518.5 ns, of the 9th at 1407.4 ns (read from the dumped transitions) | Agrees |
| deliberate break 1: configuration left at the power-up value (`CR0` = `0x8F1F`) | becomes `FAIL` | `FAIL`, all 1024 words differ | Agrees |
| deliberate break 2: count the latency one short (`LAT` = 5) | becomes `FAIL` | `FAIL`, all 1024 words differ | Agrees |
| deliberate break 3: count one too many (`LAT` = 7) | becomes `FAIL` | `FAIL` with addresses in sequence (1023 words). **With addresses 2049 apart it shows `PASS` and misses it** | Conditional |
| setting without doubling (`CR0` = `0x8FE7`, `LAT` = 3) | `PASS` | `PASS`, 70 clocks per word | Agrees |
| synthesis, place-and-route | goes through | went through. LUT4 441, ALU 134, DFF 226, 96.08 MHz | Agrees |
| locations of the 26 PSRAM wires | as in the Apicula table | all 26 at the locations in the table (`pnr.json` compared with the table). 0 differ | Agrees |
| `gowin_pack` | a `.fs` is made | 2,069,362 bytes | Agrees |

Why "deliberate break 3" misses it: writing one CK late puts the data into the neighboring address (continuing CK advances to the next word). Reading one late reads the neighboring address, so if the addresses are far apart the results still agree.
With addresses in sequence, the next write destroys the neighboring word, so it is found. The top level put on the board runs the addresses in sequence (`STEP` = 1).

Not checked: programming, reading and writing the real PSRAM, the part number of the chip inside and its power-up setting, whether the latency value of 3 clocks works, and whether it works with a 6.75 MHz CK (the general documents say that the lower limit of CK is set by how long CS# may stay low; this exercise fits in 1.52 µs).
**That the tools placed the wires and that the PSRAM works are different things**; the latter can only be known on hardware.

## Sources

Original work. No code was copied. The form that splits the two DDR edges into four ticks and runs slowly is my own decision.
The procedure of first writing configuration register 0 to set the latency, and the latency value of 3 clocks (`1110`), follow the same idea as
[`psram_controller.v`](https://github.com/zf3/psram-tang-nano-9k/blob/main/src/psram_controller.v) of [zf3/psram-tang-nano-9k](https://github.com/zf3/psram-tang-nano-9k) (naming the chip inside as W955D8MBYA is also a note in that code).

- PSRAM structure (32 Mbit × 2, 8 bits, DDR, RWDS, 1.8 V): 2.2.2 of Gowin [DS117 (GW1NR datasheet)](https://cdn.gowinsemi.com.cn/DS117E.pdf)
- Bank voltage (the bank connected to the PSRAM is 1.71–1.89 V): Gowin [UG803 (GW1NR-9 pin document)](https://cdn.gowinsemi.com.cn/UG803E.pdf)
- 48 bits of command and address, latency, configuration register 0, timing rules: Infineon [S27KS0642 datasheet](https://www.infineon.com/assets/row/public/documents/10/49/infineon-s27kl0642-s27ks0642-hyperram-self-refresh-dram-3-0-v-1-8-v-64-mbit-automotive-e-grade-1-preliminary-datasheet-en.pdf) (a general HyperRAM, not the document of the chip inside the 9K)
- Table of fixed names and locations: `SDRAM_PARAMS` in `chipdb_builder.py` of [Apicula](https://github.com/YosysHQ/apicula/blob/master/apycula/chipdb_builder.py). That ODDR and IDDR are usable with the open tools: Apicula [Supported primitives](https://github.com/YosysHQ/apicula/wiki/Supported-primitives)
- Clock, button, LED and UART pins: the constraint file of Sipeed [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example/blob/main/uart/src/top.cst) and the [Tang Nano 9K page](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
