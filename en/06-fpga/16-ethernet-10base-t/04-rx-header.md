---
book: fpga
chapter: 16
id: 16-4
title: Reading a frame — checking the destination MAC and CRC in logic, and printing the header over USB serial
tier: 300
source: 自作
board: PF
device: FPGA
ja: b61c43f205db7468ce3c117ad5034c33c7316834
---

# 16-4 Reading a frame — checking the destination MAC and CRC in logic, and printing the header over USB serial

> [!WARNING]
> **This exercise has not been built on hardware.** The header-checking circuit was checked in Verilator by looping back the transmitter output (the testbench reads back the lines that appear on the UART).
> Synthesis, place-and-route and bitstream generation were run on a local PC. Programming the board and checking that lines appear in the PC's terminal were not done.

The board of [16-3](03-rx-manchester.md) is used as it is. The schematic and wiring diagram are Fig. 1 and Fig. 2 of 16-3 and are not repeated here (only Verilog is added).
There are no oscilloscope or Logic figures either. What is looked at is the text in the PC's terminal, and the board's USB serial (8-26) is not brought out to the header pins.
To build with the Tang Nano 9K, open "Building it with the Tang Nano 9K" at the end of the synthesis and place-and-route section (8-2).

## Aim

16-3 produced a sequence of bytes. This exercise **reads that sequence as a frame**.

1. **Look at the destination** — accept a frame only when its first 6 bytes (the destination MAC) are our address or the broadcast address. Frames addressed to other devices are discarded
2. **Check that it is not corrupted** — calculate CRC-32 over all the received bytes and check that it agrees with the FCS
3. **Make it readable** — put the destination, source, EtherType, length and CRC verdict on one line of text and send it to the PC over the board's USB serial

Each time a frame is received, a line like the following appears in the PC's terminal.

```text
D=ffffffffffff S=3c7c3f123456 T=0806 L=040 OK
```

In 5-4 this was a job for `printf` on the CPU of the Pico 2. Logic has no `printf`, so the hexadecimal characters are made one at a time and handed to the UART.

## Checking while receiving

Instead of storing the frame in memory and checking it afterward, **the work advances a little each time a byte arrives**.

| What is checked | What is done as each byte arrives | What is looked at at the end of the frame |
| --- | --- | --- |
| destination, source, EtherType | only the first 14 bytes are packed from the left into a 112-bit register | whether the upper 48 bits are our MAC, or all ones |
| length | count | whether it is 64 or more (the minimum length including the FCS) |
| CRC | advance by one byte (8 bits) | whether it has reached the fixed value `0xDEBB20E3` |

### The CRC is calculated through the FCS

The sender (16-2) inverted the CRC of the data and appended it as the FCS. If the receiver passes **the data and the FCS together** through the same calculation,
a correct frame always ends with the same value, whatever its contents. For the right-shifting CRC-32 it is `0xDEBB20E3`.

- The receiver does not need to know "where the FCS starts". It calculates to the end and compares one value
- 16-2 calculated one bit at a time. Here a whole byte arrives at once, so the same formula is stacked 8 times and advanced in one clock (`crc_byte`)

## Turning it into hexadecimal characters and sending it

The line is 47 characters (including the 2 characters of the line break). There are 31 hexadecimal digits (destination 12, source 12, EtherType 4, length 3), placed in order from the top in a 124-bit register `digits`.

- `pos` counts which character it is. Labels such as `D=`, spaces, `OK` and the line break are characters determined by `pos` (`fixed`)
- At a digit position, the **top 4 bits** of `digits` are turned into a character and sent, and `digits` is shifted 4 bits left. The next digit is always at the top
- Turning 4 bits into a character is one addition. Add `0x30` for 0–9 and `0x57` for 10–15 (`a` is `0x61` = 10 + `0x57`)
- The UART is `uart_tx` of 7-1 as it is. At 60 MHz and 115,200 bps, one bit is 521 clocks (115,163 bps, −0.03 %)
- Sending one line takes 47 characters × 10 bits ÷ 115,200 bps = **4.1 ms**. If another frame arrives in the meantime, that one is not printed (the LED still counts it)

## Verilog

```verilog
// Check the destination MAC and CRC of a received frame; if it is for us or a broadcast, turn the header into one line of text and send it over the UART.
// Example: D=ffffffffffff S=020000000002 T=0800 L=040 OK  (destination, source, EtherType, length including FCS (hex), CRC verdict)
module eth_hdr #(
    parameter [47:0] MY_MAC = 48'h02_00_00_00_00_02,
    parameter CLK_HZ = 60_000_000,
    parameter BAUD   = 115_200
) (
    input        clk,
    input        rst,
    input        rx_sof,
    input  [7:0] rx_data,
    input        rx_valid,
    input        rx_eof,
    output       txd,       // to the PC (the board's USB serial)
    output reg   good       // 1 for one clock when a frame for us (or a broadcast) with a correct CRC is received
);
    localparam [31:0] CRC_RESIDUE = 32'hDEBB20E3;   // calculated through the FCS, a correct frame always ends with this value
    localparam [5:0]  LAST_POS    = 6'd46;

    // advance CRC-32 by one byte (8 bits) in one clock. The 1-bit formula of 16-2 stacked 8 times
    function [31:0] crc_byte(input [31:0] c, input [7:0] d);
        integer i;
        reg [31:0] r;
        begin
            r = c;
            for (i = 0; i < 8; i = i + 1)
                r = {1'b0, r[31:1]} ^ ((r[0] ^ d[i]) ? 32'hEDB88320 : 32'h0);
            crc_byte = r;
        end
    endfunction

    function [7:0] hex(input [3:0] n);
        hex = (n < 4'd10) ? (8'h30 + {4'd0, n}) : (8'h57 + {4'd0, n});   // 0-9 and a-f
    endfunction

    reg [10:0]  count;       // number of bytes received (stops at 2047)
    reg [111:0] head;        // the first 14 bytes. Destination 6, source 6, EtherType 2
    reg [31:0]  crc;
    reg [123:0] digits;      // the 31 digits to send (destination 12, source 12, EtherType 4, length 3)
    reg         crc_ok;
    reg         printing;
    reg [5:0]   pos;         // which character in the line
    reg [7:0]   ch;
    reg         start;
    wire        busy;

    wire [47:0] dst    = head[111:64];
    wire        for_me = (dst == MY_MAC) || (dst == 48'hFFFF_FFFF_FFFF);
    wire        fcs_ok = (crc == CRC_RESIDUE) && (count >= 11'd64);

    // 1 if character pos of the line is a hex digit. List the non-digit places (labels, spaces, verdict, line break); the rest are digits
    function is_digit(input [5:0] p);
        case (p)
            6'd0, 6'd1, 6'd14, 6'd15, 6'd16, 6'd29, 6'd30, 6'd31, 6'd36, 6'd37, 6'd38,
            6'd42, 6'd43, 6'd44, 6'd45, 6'd46: is_digit = 1'b0;
            default:                           is_digit = 1'b1;
        endcase
    endfunction

    // characters at the non-digit places
    function [7:0] fixed(input [5:0] p, input ok);
        case (p)
            6'd0:    fixed = "D";
            6'd15:   fixed = "S";
            6'd30:   fixed = "T";
            6'd37:   fixed = "L";
            6'd1, 6'd16, 6'd31, 6'd38: fixed = "=";
            6'd43:   fixed = ok ? "O" : "N";
            6'd44:   fixed = ok ? "K" : "G";
            6'd45:   fixed = 8'h0D;
            6'd46:   fixed = 8'h0A;
            default: fixed = " ";
        endcase
    endfunction

    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) uart (.clk(clk), .rst(rst), .data(ch), .start(start), .txd(txd), .busy(busy));

    always @(posedge clk)
        if (rst) begin
            count    <= 11'd0;
            head     <= 112'd0;
            crc      <= 32'hFFFFFFFF;
            digits   <= 124'd0;
            crc_ok   <= 1'b0;
            printing <= 1'b0;
            pos      <= 6'd0;
            ch       <= 8'h00;
            start    <= 1'b0;
            good     <= 1'b0;
        end else begin
            good <= 1'b0;

            // receiving side: as each byte arrives, count it, advance the CRC, and remember the first 14 bytes
            if (rx_sof) begin
                count <= 11'd0;
                crc   <= 32'hFFFFFFFF;
            end else if (rx_valid) begin
                crc <= crc_byte(crc, rx_data);
                if (count != 11'd2047) count <= count + 11'd1;
                if (count < 11'd14)    head  <= {head[103:0], rx_data};
            end

            // end of frame: if the destination matches, start sending one line (if the previous line is still being sent, this one is not printed)
            if (rx_eof && for_me) begin
                good <= fcs_ok;
                if (!printing) begin
                    digits   <= {head, 1'b0, count};
                    crc_ok   <= fcs_ok;
                    printing <= 1'b1;
                    pos      <= 6'd0;
                end
            end

            // sending side: when the UART is free, hand it the next character
            if (printing && !busy && !start) begin
                ch    <= is_digit(pos) ? hex(digits[123:120]) : fixed(pos, crc_ok);
                if (is_digit(pos)) digits <= {digits[119:0], 4'd0};   // each time a digit is sent, bring the next one to the top
                start <= 1'b1;
                pos   <= pos + 6'd1;
                if (pos == LAST_POS) printing <= 1'b0;
            end else begin
                start <= 1'b0;
            end
        end
endmodule
```

- `head` is packed 8 bits at a time to the left. It stops after 14 bytes, and the upper 48 bits are the destination
- `for_me` is 1 when the destination is our MAC or all ones (broadcast). **Frames for other devices are discarded here** (no line, no `good`)
- `fcs_ok` is 1 when the CRC has the fixed value and the length is 64 bytes or more
- `good` marks a frame "for us and not corrupted". In 16-5 it is the signal to send a reply
- Whether a position is a digit (`is_digit`) is a table listing the 16 non-digit places. At first it was four range comparisons such as `pos >= 2 && pos <= 13`,
  but the LUT4 count after place-and-route rose from 900 to 2,283 (2.5 times). An example of the same meaning giving a different circuit size depending on how it is written (8-8)

The top module `top_hdr_20k` adds `eth_hdr` to 16-3 and connects `txd` to the board's USB serial (pin 69, 8-26).
The board LED (pin 16) toggles at each `good`. The full text is sim/04-rx-header-20k.v and the constraints are sim/04-rx-header-20k.cst.

## Simulation

The testbench (sim/04-rx-header-tb.v) makes 4 frames with the 16-2 transmitter, feeds them to the receiver, and **reads back and prints the characters that came out of the UART**.

| Frame | Destination | On the wire | Line expected |
| --- | --- | --- | --- |
| 1 | `ff:ff:ff:ff:ff:ff` (broadcast) | as sent | printed, `OK` |
| 2 | `02:00:00:00:00:99` (another device) | as sent | **not printed** |
| 3 | `02:00:00:00:00:02` (us) | as sent | printed, `OK` |
| 4 | broadcast | one bit in the middle of the data inverted | printed, `NG` |

```bash
# bash on WSL2
verilator --lint-only -Wall --top-module eth_hdr eth_hdr.v uart_tx.v
verilator --binary --timing --top-module tb_hdr tb.v eth_tx.v eth_rx.v eth_hdr.v uart_tx.v
./obj_dir/Vtb_hdr
```

```text
UART: D=ffffffffffff S=020000000002 T=0800 L=040 OK
UART: D=020000000002 S=020000000002 T=0800 L=040 OK
UART: D=ffffffffffff S=020000000002 T=0800 L=040 NG
times good went to 1: 2
```

- The second frame (for another device) prints no line, and `good` does not count it
- The fourth frame becomes `NG` from just one inverted bit. It is valid as Manchester code (the inverted bit still changes in the middle), so it is an error that 16-3 alone could not notice
- `L=040` is 64 bytes in hexadecimal (60 data + 4 FCS)
- `0xDEBB20E3` was confirmed by passing the 16-2 frame and FCS through the same calculation in Python (a calculation separate from the circuit)

## Synthesis and place-and-route

The steps are the same as in 16-1 (the top module is `top_hdr_20k`, and `eth_hdr.v` and `uart_tx.v` of 7-1 are added to the files). Programming the board was not done.

```bash
# bash on WSL2
yosys -p "read_verilog top_hdr_20k.v pll60.v eth_tx.v eth_rx.v eth_hdr.v uart_tx.v; synth_gowin -family gw2a -top top_hdr_20k -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 60
gowin_pack -d GW2A-18C -o top.fs pnr.json
```

| What to look at | Result |
| --- | --- |
| resources used (nextpnr) | IOB 8 / 384, LUT4 900 / 20,736, ALU 196 / 15,552, DFF 477 / 15,552, rPLL 1 / 2 |
| maximum frequency estimate for 60 MHz | 172.86 MHz (PASS at 60.00 MHz) |
| size of `top.fs` | 4,618,782 bytes |

The increase over 16-3 is 473 LUT4 and 333 DFF. Most of the DFFs are the registers that remember the first 14 bytes (112 bits) and the digits (124 bits).

### Building it with the Tang Nano 9K

<details><summary>Pin table, top level, constraints and synthesis results for the 9K</summary>

On the 9K (8-2) the 9K board of 16-3 (Fig. 4 and Fig. 5 of 16-3) is used as it is, and `eth_hdr.v` does not change by a single line. Only the pin numbers differ.

| Signal | 20K pin (header number) | 9K pin (header number) |
| --- | --- | --- |
| `rxd`, `rx_active` | IO41, IO42 (35, 36) | IO49, IO48 (29, 30) |
| `tx_p`, `tx_m` | IO71, IO72 (23, 24) | IO32, IO31 (27, 28) |
| `uart_txd` (board USB serial) | 69 | 17 |
| `clk` (27 MHz on the board) | 4 | 52 |
| `led_lock_n`, `led_good_n` (board LEDs) | 15, 16 | 10, 11 |

The 9K top module is `top_hdr` (in sim/04-rx-header.v), with the constraints in sim/04-rx-header.cst.
Program with `openFPGALoader -b tangnano9k top.fs`. Run synthesis and place-and-route with the device names changed (as in the 9K subsection of 16-3).

| What to look at | Result |
| --- | --- |
| resources used (nextpnr) | IOB 8 / 276, LUT4 900 / 8,640, ALU 196 / 6,480, DFF 477 / 6,480, rPLL 1 / 2 |
| maximum frequency estimate for 60 MHz | 84.18 MHz (PASS at 60.00 MHz) |

For the expected values, read the LED numbers from the table above.

</details>

## Run it

Connect the PC and the board with USB-C and open a terminal as in 8-26 (115,200 bps, 8N1).

```bash
# bash on WSL2
openFPGALoader -b tangnano20k top.fs
python3 -m serial.tools.miniterm /dev/ttyUSB1 115200
```

From another PC connected to the same router, do something that sends a broadcast. For example, a `ping` to a host that does not exist. The PC does not know that host's MAC, so
it sends an ARP request (EtherType `0806`, destination broadcast).

```bash
# bash on WSL2
ping -c 3 192.168.1.250
```

## Values to check

Calculated values and values from the tools. Not measured on hardware.

| What | Value | Basis |
| --- | --- | --- |
| line in the terminal (ARP request) | `D=ffffffffffff S=<PC's MAC> T=0806 L=040 OK` | the line format of the testbench. ARP is 42 bytes, padded to 60 bytes when sent |
| frame for another device | no line | the second frame of the testbench |
| corrupted frame | `NG` (the LED does not change) | the fourth frame of the testbench |
| time to send one line | 4.1 ms | 47 characters × 521 clocks × 10 bits |
| board LED (pin 16) | toggles for each frame that is for us and not corrupted | `good` |
| resources used (nextpnr) | 900 LUT4, 477 DFF | place-and-route output |

- The frames we send ourselves (UDP once a second) do not come back to us. Transmit and receive are separate pairs, and the router does not send a frame back to the port it came from
- If `NG` keeps appearing, look at the shape of `RXD` from the receive circuit (16-3). If lines with `L=` below 64 appear, transitions are being lost in the middle of the frame

## Verification by simulation (including items out of scope)

The files of the main text and of the 9K subsection were run with Verilator 5.053, Python 3, Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63 and gowin_pack (Apicula 0.35.dev3).
The files are sim/04-rx-header-eth-hdr.v and sim/04-rx-header-tb.v (transmit and receive from 16-2 and 16-3, the UART is 07-serial/sim/01-uart-tx.v),
for the 20K sim/04-rx-header-20k.v and sim/04-rx-header-20k.cst (the PLL is sim/01-link-pulse-pll60-20k.v), and for the 9K sim/04-rx-header.v and sim/04-rx-header.cst.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`eth_hdr.v` and `uart_tx.v`, `-Wall`) | 0 warnings | 0 (`-Wno-DECLFILENAME`) | Agrees |
| broadcast, for us | line printed, `OK` | both lines `OK` | Agrees |
| for another device | no line | none | Agrees |
| one bit inverted | `NG` | `NG` | Agrees |
| times `good` | 2 | 2 | Agrees |
| line format | `D=… S=… T=0800 L=040` | same | Agrees |
| fixed CRC value | `0xDEBB20E3` | `DEBB20E3` from the 16-2 frame and FCS in Python | Agrees |
| 20K resources used (nextpnr, `GW2AR-LV18QN88C8/I7`) | IOB 8, LUT4 900, ALU 196, DFF 477, rPLL 1 / 2 | same | Agrees |
| 20K maximum frequency for 60 MHz | 172.86 MHz | 172.86 MHz (PASS at 60.00 MHz) | Agrees |
| 20K `top.fs` | 4,618,782 bytes | same | Agrees |
| LUT4 of the version written with range comparisons (20K) | 2,283 (900 for the table version) | 2,283 / 20,736 (11 %). The table version is 900 | Agrees |
| 9K resources used (nextpnr) | IOB 8, LUT4 900, ALU 196, DFF 477 | same | Agrees |
| 9K maximum frequency for 60 MHz | 84.18 MHz | 84.18 MHz (PASS at 60.00 MHz) | Agrees |
| LUT4 of the version written with range comparisons (9K) | 2,283 | 2,283 / 8,640 (26 %) | Agrees |

Numbers not checked: the lines in the PC's terminal, and reading real LAN frames (hardware is needed).

## Sources

Original work. The UART is `uart_tx` of [7-1](../07-serial/01-uart-tx.md), and the board's USB serial is [8-26](../08-fpga-board/26-usb-uart.md).

See also: [Ethernet frame (Wikipedia)](https://en.wikipedia.org/wiki/Ethernet_frame) (order of destination, source and EtherType, and the FCS),
[Cyclic redundancy check (Wikipedia)](https://en.wikipedia.org/wiki/Cyclic_redundancy_check) (the CRC-32 polynomial and the right-shifting form `0xEDB88320`)
