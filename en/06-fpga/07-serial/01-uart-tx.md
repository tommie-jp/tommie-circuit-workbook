---
book: fpga
chapter: 7
id: 7-1
title: UART Transmitter — Baud Rate Divider and Shift Register
tier: 50
source: 自作
board: BB
device: PICO
ja: e5f7eff157def309199f4491832ec76b5ef01d16
---

# 7-1 UART Transmitter — Baud Rate Divider and Shift Register

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passes the Verilator lint, and a PC simulation
> sent the 256 characters 0x00–0xFF and compared them with a receiver that reads at exactly 4800 bps.
> Writing to the Pico 2 and measuring with the AD3 have not been done. The "Values to check" are simulation values and calculated values.

UART is the simplest asynchronous communication: it sends one character (8 bits) at a time over a single line.
While nothing is being sent, the line is 1 (idle). One character is sent as the following 10 bits. This is called 8N1 (8 data bits, no parity, 1 stop bit).

| Order | Bit | Value |
| --- | --- | --- |
| 1 | start | 0 (the drop from the idle 1 to 0 signals the start of a character) |
| 2–9 | data bit0–bit7 | the value of the character. Sent **least significant bit (bit0) first** |
| 10 | stop | 1 |

The sender and the receiver have no clock line. Instead, both agree on the length of one bit (the baud rate, bps) in advance.
In this exercise, the sender is written in Verilog. It has two parts.

- **Baud rate divider**: counts the clock to make the length of one bit (the same dividers as 2-5 and 2-7)
- **Shift register**: lines up the 10 bits, shifts them to the right, and puts the rightmost bit out on the pin (2-6)

## Choosing the clock and the baud rate

The Soft-FPGA on the Pico 2 fixes its clock with the timer interrupt of 5-7. The interrupt period is set in whole µs (microseconds).
In this chapter (7-1 to 7-3), the receiver (7-2) ticks at 16 times the baud rate, so a combination where **one clock period = 1/16 of the baud rate** was chosen.

| Baud rate | 1/16 bit | Nearest whole µs | Baud rate at that period | Error |
| --- | --- | --- | --- | --- |
| 9600 bps | 6.510 µs | 7 µs | 8929 bps | −7.0 % |
| 4800 bps | 13.021 µs | **13 µs** | 4808 bps | **+0.16 %** |
| 2400 bps | 26.042 µs | 26 µs | 2404 bps | +0.16 % |

(Calculated values. Error = resulting baud rate ÷ chosen baud rate − 1)

With whole µs, 9600 bps is off by 7 %, and the receiver misreads (how much error is allowed is in 7-6).
**This chapter uses 4800 bps with a 13 µs clock (76.923 kHz).** One bit is 16 clocks = 208 µs (208.33 µs at exactly 4800 bps).

Whether 13 µs is enough for the computation of one clock of a circuit of this size (measured in 5-5 and 5-6) is checked with the method of 5-9.
If it is not, use 26 µs and 2400 bps (in the Verilog, only `CLK_HZ` and `BAUD` change).

## Diagram of the sending order

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/plantuml/01-uart-tx.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 start loads 10 bits, which shift right every 16 clocks

rectangle "start\n(1 clock)" as START
rectangle "data\n8 bits" as DATA
rectangle "shreg 10 bits\n{1, data, 0}" as SH #FFF8E1
rectangle "cnt\ncounts 0–15" as CNT #E6F4EA
rectangle "nbits\n10–0 left" as NB #E6F4EA
rectangle "txd\n(outputs shreg[0])" as TXD

START --> SH : load
DATA --> SH
CNT --> SH : at 15, shift right 1 bit
CNT --> NB : at 15, decrement by 1
SH --> TXD
@enduml
```

</details>

- When `start` comes, the shift register `shreg` is loaded with {the stop 1, the 8 data bits, the start 0}. The right end is the start bit
- `cnt` counts 0–15, and on the clock where it is 15, `shreg` shifts right by 1 bit. A 1 goes into the empty left end (after sending, the idle 1 keeps coming out)
- When `nbits` reaches 0, sending is done. `busy` returns to 0 and the next character is accepted

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/circuit/01-uart-tx.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 UART TXD out of Pico 2 GP15, read by AD3 DIO0
parts:
  MCU: pico2 3,6 mirror
  G1: ground 5,9
  AD:
    type: device
    at: 8.5,10
    label: AD3
    pins: [DIO0, GND]
  G2: ground 7,10.8
wires:
  - MCU.GND18 |- 5,9
  - MCU.GP15 |- AD.DIO0
  - AD.GND |- 7,10.2 -- 7,10.8
style:
  pitch: 1.2
  grid: on
```

</details>

- GP15 of the Pico 2 is the sending line (TXD). The AD3 only reads it on DIO0 and drives nothing
- Connect the GND of the AD3 to the GND of the Pico 2 (pin 18) (0-4)
- The only parts are the Pico 2 and the AD3. Power comes from the USB of the Pico 2, and the pins are 3.3 V (0-3)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/breadboard/01-uart-tx.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 Pico 2 on the breadboard, AD3 DIO0 and GND wired
board: half
parts:
  MCU: pico2 @ h5
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [GND, DIO0]
wires:
  - AD.GND -- j22 black
  - AD.DIO0 -- j24 yellow
```

</details>

- `pico2 @ h5` is the same orientation as 0-4. GP15 (pin 20) is in column 24 and GND (pin 18) in column 22. Take the wires from the row j holes of those columns
- DIO0 is yellow and GND is black. Red is not used (no + supply is distributed on the breadboard)
- The only current is the tiny current into the DIO input of the AD3. The signal is 4800 bps (one bit is 208 µs), within the range of the breadboard (3 MHz or below)

## Verilog

### uart_tx.v — transmitter

```verilog
// UART transmitter (8N1). Set start to 1 for one clock to send data.
// One bit lasts CLK_HZ / BAUD clocks. A 10-bit shift register shifts right and its LSB goes out on the pin
module uart_tx #(
    parameter CLK_HZ = 76_923,   // when the clock is fixed at 13 µs on the Pico 2
    parameter BAUD   = 4800
) (
    input        clk,
    input        rst,
    input  [7:0] data,
    input        start,
    output       txd,
    output       busy
);
    localparam integer DIV  = (CLK_HZ + BAUD / 2) / BAUD;   // clocks per bit (rounded)
    localparam integer W    = (DIV > 1) ? $clog2(DIV) : 1;
    localparam integer LAST = DIV - 1;

    reg [9:0]   shreg;   // {stop, 8 data bits, start}. Shifts right
    reg [3:0]   nbits;   // bits left
    reg [W-1:0] cnt;     // counts the clocks within one bit

    assign txd  = shreg[0];
    assign busy = (nbits != 4'd0);

    always @(posedge clk)
        if (rst) begin
            shreg <= 10'h3FF;                     // 1 (idle) while nothing is sent
            nbits <= 4'd0;
            cnt   <= {W{1'b0}};
        end else if (!busy) begin
            if (start) begin
                shreg <= {1'b1, data, 1'b0};
                nbits <= 4'd10;
                cnt   <= {W{1'b0}};
            end
        end else if (cnt == LAST[W-1:0]) begin
            cnt   <= {W{1'b0}};
            shreg <= {1'b1, shreg[9:1]};          // 1 bit right. A 1 into the empty top
            nbits <= nbits - 4'd1;
        end else
            cnt <= cnt + 1'b1;
endmodule
```

- `DIV` is the number of clocks per bit. `(CLK_HZ + BAUD / 2) / BAUD` is a rounded division. 76 923 ÷ 4800 = 16.03, which gives 16
- The right end of `shreg`, `shreg[0]`, goes out on the pin. Each 1-bit shift to the right brings out start → bit0 → … → bit7 → stop in order
- While sending (`busy` is 1), `start` is not accepted

### hello_top.v — sends "Hi" every 0.5 s

```verilog
// Sends the 4 characters "Hi\r\n" every 0.5 s. The top level to put on the Pico 2
module hello_top #(
    parameter CLK_HZ = 76_923,
    parameter BAUD   = 4800
) (
    input  clk,
    input  rst,
    output txd       // GP15
);
    localparam integer HALF = CLK_HZ / 2;                 // clocks in 0.5 s
    localparam integer W    = $clog2(HALF);

    reg [W-1:0] tcnt;    // counts 0.5 s
    reg [2:0]   idx;     // number of the next character to send. 4 = done
    reg         start;
    reg [7:0]   data;
    wire        busy;

    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_tx (
        .clk(clk), .rst(rst), .data(data), .start(start), .txd(txd), .busy(busy));

    function [7:0] msg(input [2:0] i);
        case (i)
            3'd0:    msg = "H";
            3'd1:    msg = "i";
            3'd2:    msg = 8'h0D;    // \r
            default: msg = 8'h0A;    // \n
        endcase
    endfunction

    always @(posedge clk)
        if (rst) begin
            tcnt  <= {W{1'b0}};
            idx   <= 3'd4;           // do not send
            start <= 1'b0;
            data  <= 8'h00;
        end else begin
            start <= 1'b0;
            if (tcnt == HALF[W-1:0] - 1'b1) begin
                tcnt <= {W{1'b0}};
                idx  <= 3'd0;        // start sending one line every 0.5 s
            end else
                tcnt <= tcnt + 1'b1;

            if (idx != 3'd4 && !busy && !start) begin
                data  <= msg(idx);
                start <= 1'b1;       // uart_tx loads it on the next clock
                idx   <= idx + 3'd1;
            end
        end
endmodule
```

- `tcnt` counts 0.5 s (38 461 clocks), and setting `idx` to 0 starts sending one line
- When `busy` is 0, `start` is set to 1 for one clock only and the next character is handed over. On a clock where `start` is 1, the next character is not issued (it waits for `uart_tx` to load it and for `busy` to become 1)
- The characters sent are `H` (0x48), `i` (0x69), CR (0x0D) and LF (0x0A)

The Verilator lint passes with no warnings (`verilator --lint-only -Wall --top-module hello_top hello_top.v uart_tx.v`, checked).

### Pico 2 pin assignment

How to build it is in 5-3 and 5-7 (the model is `verilator-TD4/main.cpp` in [Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4)).

| Verilog | Pico 2 | Direction | Setting |
| --- | --- | --- | --- |
| `clk` | (no pin) | — | changed 0 → 1 and evaluated by a timer interrupt **every 13 µs** (5-7) |
| `rst` | (no pin) | — | 1 for the first clock after start-up only |
| `txd` | GP15 | output | outputs 1 (idle) right after start-up |

## Run it — simulation on a PC

With the clock at 13 µs, check the following two things.

1. Print the times of the edges of the first `H` of `hello_top`
2. Send the 256 characters 0x00–0xFF in a row with `uart_tx` and compare them with **a receiver that reads at exactly 4800 bps** (a receiver written inside the testbench that waits 1.5 bits after the falling edge and then reads once per bit). The sender runs at 4808 bps, so this also checks that it can talk to a partner that is off by 0.16 %

```verilog
`timescale 1ns / 1ps
// Runs with one clock = 13 µs (76.923 kHz).
// (1) prints the times of the edges of the first 'H' of hello_top
// (2) sends 0x00-0xFF in a row with uart_tx and compares them with a receiver reading at exactly 4800 bps (inside this testbench)
module tb_tx;
    localparam real BIT_NS = 1.0e9 / 4800.0;      // 208 333 ns
    reg clk;
    reg rst;
    initial begin
        clk = 1'b0;
        forever #6500 clk = ~clk;                  // period 13 µs
    end

    // (1)
    wire txd_hello;
    hello_top dut_hello (.clk(clk), .rst(rst), .txd(txd_hello));

    realtime t0;
    integer  nedge = 0;
    always @(txd_hello)
        if (!rst && nedge < 16) begin
            if (nedge == 0) t0 = $realtime;
            $display("hello: edge %0d txd=%b at %10.3f us (start + %8.3f us)",
                     nedge, txd_hello, $realtime / 1000.0, ($realtime - t0) / 1000.0);
            nedge = nedge + 1;
        end

    // (2)
    reg  [7:0] data;
    reg        start;
    wire       txd, busy;
    uart_tx dut_tx (.clk(clk), .rst(rst), .data(data), .start(start), .txd(txd), .busy(busy));

    integer i, errors = 0, got = 0;
    reg [7:0] rx;
    integer   b;

    // receiver at exactly 4800 bps: waits 1.5 bits after the falling edge, then reads once per bit
    initial begin
        #1000;
        forever begin
            @(negedge txd);
            #(BIT_NS * 1.5);
            for (b = 0; b < 8; b = b + 1) begin
                rx[b] = txd;
                #(BIT_NS);
            end
            if (txd !== 1'b1) begin
                errors = errors + 1;
                $display("stop bit error at byte %0d", got);
            end
            if (rx !== got[7:0]) begin
                errors = errors + 1;
                $display("NG: sent %02h got %02h", got[7:0], rx);
            end
            got = got + 1;
        end
    end

    initial begin
        rst = 1'b1; start = 1'b0; data = 8'h00;
        #26000 rst = 1'b0;
        for (i = 0; i < 256; i = i + 1) begin
            @(negedge clk);
            while (busy) @(negedge clk);
            data  = i[7:0];
            start = 1'b1;
            @(negedge clk);
            start = 1'b0;
            @(negedge clk);                       // wait for busy to become 1
        end
        while (busy) @(negedge clk);
        #(BIT_NS);
        $display("bytes %0d, errors %0d", got, errors);
        if (got == 256 && errors == 0) $display("PASS");
        else                            $display("FAIL");
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_tx tb_tx.v hello_top.v uart_tx.v
./obj_dir/Vtb_tx
```

```text
hello: edge 0 txd=0 at 500038.500 us (start +    0.000 us)
hello: edge 1 txd=1 at 500870.500 us (start +  832.000 us)
hello: edge 2 txd=0 at 501078.500 us (start + 1040.000 us)
hello: edge 3 txd=1 at 501494.500 us (start + 1456.000 us)
hello: edge 4 txd=0 at 501702.500 us (start + 1664.000 us)
hello: edge 5 txd=1 at 501910.500 us (start + 1872.000 us)
hello: edge 6 txd=0 at 502144.500 us (start + 2106.000 us)
hello: edge 7 txd=1 at 502352.500 us (start + 2314.000 us)
hello: edge 8 txd=0 at 502560.500 us (start + 2522.000 us)
hello: edge 9 txd=1 at 502976.500 us (start + 2938.000 us)
hello: edge 10 txd=0 at 503184.500 us (start + 3146.000 us)
hello: edge 11 txd=1 at 503392.500 us (start + 3354.000 us)
hello: edge 12 txd=0 at 503808.500 us (start + 3770.000 us)
hello: edge 13 txd=1 at 504016.500 us (start + 3978.000 us)
hello: edge 14 txd=0 at 504250.500 us (start + 4212.000 us)
hello: edge 15 txd=1 at 504458.500 us (start + 4420.000 us)
bytes 256, errors 0
PASS
```

None of the 256 characters differed, and every stop bit was 1 (run with Verilator 5.042).
The edges of `H` are at 832, 1040, 1456, 1664 and 1872 µs, all multiples of 208 µs (16 clocks).
The 2nd character (`i`) starts at 2106 µs. After the stop bit (1872–2080 µs) there is a gap of 2 clocks (26 µs):
the 2 clocks for issuing `start` one clock late and for `uart_tx` to load it.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | enable DIO0. The DIO are 3.3 V. Connect the grounds together (0-4) |
| Time base | 500 µs/div (5 ms over 10 divisions. One character = 10 bits = 2.08 ms takes about 4 divisions). Sampling 1 MS/s (208 samples per bit) |
| Trigger | falling edge of DIO0 (start bit). Show 0.5 ms before the trigger |
| Decoding | add UART to Logic (DIO0, 4800 bps, 8 bits, no parity, 1 stop) |

## Expected Logic screen

The edge times of the simulation are copied as they are. The start of `H` is taken as 0 s.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/logic/01-uart-tx.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 "H" (0x48) goes out LSB first, 1 bit is 208 µs
device: ad3
time: 500us/div
start: -500us
sample: 1MHz
signals:
  TXD: dio0 edges -500us=1 0s=0 832us=1 1040us=0 1456us=1 1664us=0 1872us=1 2106us=0 2314us=1 2522us=0 2938us=1 3146us=0 3354us=1 3770us=0 3978us=1 4212us=0 4420us=1
decode:
  UART: uart TXD baud 4800 8N1 ascii
cursors: [936us, 1144us]
trigger: TXD falling at 0s
```

</details>

- Before 0 s is the idle 1. The drop to 0 at 0 s is the start bit
- `H` = 0x48 = 0100 1000. It is sent from the least significant bit, so after the start come 0, 0, 0, 1, 0, 0, 1, 0, and last the stop 1
- X1 (936 µs) is 1 in the middle of bit3, and X2 (1144 µs) is 0 in the middle of bit4. ΔX (Δ is delta) = 208 µs is the length of one bit, and 1/ΔX = 4.808 kHz is the baud rate (4808 bps)
- The decoding shows `H` and `i`. The 3rd character (CR) is cut at the right edge of the window, so no decoding box appears for it. 0x48 and 0x69 are values read in hexadecimal

## Values to check

Simulation values and calculated values. Not measured on hardware. Read the length of one bit with the Logic cursors and add it to the table.

| What to look at | Simulation / calculated value | Hardware (measure and fill in) |
| --- | --- | --- |
| length of one bit | 208 µs (16 clocks × 13 µs) | |
| baud rate | 4808 bps (calculated value. +0.16 % against 4800 bps) | |
| length of one character (10 bits) | 2.080 ms | |
| gap between characters | 26 µs (2 clocks) | |
| interval between starts of one line ("Hi" and CR LF, 4 characters) | 0.5 s (38 461 clocks) | |
| decoding | `H` `i` (0x48 0x69) | |
| comparison with a receiver at exactly 4800 bps | 0 mismatches in 256 characters | |

On hardware, the baud rate is set by the accuracy of the clock fixed in 5-7. One bit is off by as much as one clock is off from 13 µs.

## Verification by simulation

With Verilator 5.042, `uart_tx.v`, `hello_top.v` and `tb_tx.v` were extracted from the text and run again.
They are kept as `sim/01-uart-tx.v` `sim/01-uart-tx-hello.v` `sim/01-uart-tx-tb.v`.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, `hello_top` as top) | 0 warnings | 0 | Agrees |
| edges of `H` (time from start) | 832, 1040, 1456, 1664, 1872 µs | same | Agrees |
| start of the 2nd character | 2106 µs | 2106 µs | Agrees |
| 16 edges (Fig. 4) | the 16 lines in the text | the same 16 lines (times included) | Agrees |
| 256 characters read by a receiver at exactly 4800 bps | bytes 256, errors 0, PASS | same | Agrees |
| interval between starts of one line | 0.5 s (38 461 clocks) | `CLK_HZ / 2` = 38 461 | Agrees |

The baud rate on the Pico 2 hardware and whether the 13 µs clock is fast enough need hardware and have not been checked.

## Sources

Original work. The form of the UART transmitter follows the same idea as `examples/03-uart` (`uart_tx.v`) in [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga),
rewritten in this exercise with a shift register. How to use the Logic of the AD3: Digilent's
[Using the Logic Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-logic-analyzer).
