---
book: fpga
chapter: 7
id: 7-20
title: Making Baud Rate Error with the Pico 2 and Seeing Whether the AD3 Can Read It
tier: 100
source: 自作
board: BB
device: PICO
ja: 536509d23ed813195fabcbc5bf2691ae30ec56cf
---

# 7-20 Making Baud Rate Error with the Pico 2 and Seeing Whether the AD3 Can Read It

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passes the Verilator lint, and each row of the hardware table was reproduced in a PC simulation.
> Writing to the Pico 2 and measuring with the AD3 have not been done. The "Values to check" are simulation values and calculated values.

7-6 worked out the baud rate error that a 10-bit UART character allows, by equation (−5.0 % to +5.56 %) and by simulation
(−4.35 % to +5.55 % with the receiver of 7-2). In this exercise the length of one bit of the Pico 2 sender (7-1) is changed, and
the boundary between the AD3 Protocol UART reading correctly and producing garbled characters is measured.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/circuit/20-baud-skew-pico.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 UART TXD out of Pico 2 GP15, read by AD3 DIO0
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

- The same circuit as 7-1. GP15 of the Pico 2 is the sending line (TXD), and DIO0 of the AD3 is the receiving side. Connect the GND of the AD3 to the GND of the Pico 2 (pin 18) (0-4)
- In this exercise, **only the length of one bit on the sending side is changed**, to see where the AD3 Protocol (the receiver) misreads

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/breadboard/20-baud-skew-pico.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 Pico 2 on the breadboard, AD3 DIO0 and GND wired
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

- The same wiring as 7-1. Yellow from DIO0 to GP15 (column 24), black to GND (column 22). Red is not used
- The signal is around 4800 bps, within the range of the breadboard (3 MHz or below)

## Verilog

The sender uses the `uart_tx.v` and `hello_top.v` of 7-1 as they are (en/06-fpga/07-serial/01-uart-tx.md).
**To set the number of clocks per bit, `DIV`, directly**, a small top level with `CLK_HZ = DIV × 4800` is added.

```verilog
// A top level that uses the hello_top of 7-1 with the number of clocks per bit, DIV, set directly.
// With CLK_HZ = DIV x 4800, the divider of uart_tx becomes DIV clocks.
// One bit lasts DIV x (clock period). The clock period is set by the interval (µs) of the timer interrupt of 5-7
module skew_top #(
    parameter integer DIV = 16
) (
    input  clk,
    input  rst,
    output txd       // GP15
);
    hello_top #(.CLK_HZ(DIV * 4800), .BAUD(4800)) u_hello (.clk(clk), .rst(rst), .txd(txd));
endmodule
```

One bit lasts **DIV × (clock period)**. The clock period is set by the interval of the timer interrupt of 5-7 (a whole number of µs (microseconds)).
Changing the combination of DIV and the interval changes the length of one bit in 1 µs steps.

The Verilator lint passes with no warnings (`verilator --lint-only -Wall --top-module skew_top skew_top.v hello_top.v uart_tx.v`, checked).

### Pico 2 pin assignment

The same as 7-1. `clk` is changed 0 → 1 and evaluated by a timer interrupt **every TCLK_US µs** (5-7). TCLK_US is changed to the values in the table below.
Whether a circuit of this size fits in one clock when the clock is made as fast as 10–12 µs is checked with the method of 5-9 (rows that do not fit are left out).

| Verilog | Pico 2 | Direction | Setting |
| --- | --- | --- | --- |
| `clk` | (no pin) | — | timer interrupt **every TCLK_US µs** (5-7) |
| `rst` | (no pin) | — | 1 for the first clock after start-up only |
| `txd` | GP15 | output | outputs 1 (idle) right after start-up |

## Run it — reproduce each row of the hardware table with the sender of 7-1

On hardware, the length of one bit is changed by `DIV × TCLK_US`. The 12 cases below are sent with the `uart_tx` of 7-1 (which leaves a 2-clock gap between characters)
and received with the receiver (the `uart_rx` of 7-2).

```verilog
`timescale 1ns / 1ps
// Reproduces each row of the hardware table (the uart_tx divider DIV and the clock period TCLK_US).
// The sender runs the uart_tx of 7-1 with a divider of DIV clocks; the receiver is the uart_rx of 7-2 (set to 13 us, 4800 bps).
// Sends 0x00-0xFF in a row with 2 clocks between characters and counts the characters received correctly
module row #(
    parameter integer DIV     = 16,
    parameter integer TCLK_US = 13
);
    reg txclk;
    initial begin txclk = 1'b0; forever #(TCLK_US * 500) txclk = ~txclk; end
    reg rxclk;
    initial begin rxclk = 1'b0; forever #6500 rxclk = ~rxclk; end

    reg        rst;
    reg  [7:0] data;
    reg        start;
    wire       txd, busy;
    uart_tx #(.CLK_HZ(DIV * 4800), .BAUD(4800)) tx (
        .clk(txclk), .rst(rst), .data(data), .start(start), .txd(txd), .busy(busy));

    wire [7:0] rdata;
    wire       valid, ferr, smp;
    uart_rx rx (.clk(rxclk), .rst(rst), .rxd(txd), .data(rdata), .valid(valid), .frame_err(ferr), .sample(smp));

    localparam real BIT_NS = DIV * TCLK_US * 1000.0;     // one bit of the sender
    real    ts [0:255];                                  // time each character started to be sent
    integer nok, nferr, idx, i, k;
    reg     fe_d;

    always @(posedge rxclk) begin
        fe_d <= ferr;
        if (ferr && !fe_d) nferr = nferr + 1;
        if (valid) begin
            // the character just received is the last one whose head is at least 8.5 bits in the past
            idx = -1;
            for (k = 0; k < 256; k = k + 1)
                if (ts[k] > 0.0 && ts[k] + 8.5 * BIT_NS <= $realtime) idx = k;
            if (idx >= 0 && rdata === idx[7:0]) nok = nok + 1;
        end
    end

    initial begin
        nok = 0; nferr = 0; fe_d = 1'b0;
        for (i = 0; i < 256; i = i + 1) ts[i] = 0.0;
        rst = 1'b1; start = 1'b0; data = 8'h00;
        #(40 * 1000) rst = 1'b0;
        #(10 * 208000);
        @(negedge txclk);
        for (i = 0; i < 256; i = i + 1) begin
            @(negedge txclk);
            while (busy) @(negedge txclk);
            data  = i[7:0];
            ts[i] = $realtime;
            start = 1'b1;
            @(negedge txclk);
            start = 1'b0;
            @(negedge txclk);
        end
        while (busy) @(negedge txclk);
        #(3 * 208000);
        $display("%2d x %2d us = %3d us  error %6.2f %%  received %3d / 256  framing errors %2d",
                 DIV, TCLK_US, DIV * TCLK_US, (BIT_NS / 208000.0 - 1.0) * 100.0, nok, nferr);
    end
endmodule

module tb_rows;
    localparam integer N = 12;
    localparam integer DIVS  [0:N-1] = '{16, 15, 14, 18, 20, 17, 16, 15, 18, 20, 17, 16};
    localparam integer TCLKS [0:N-1] = '{12, 13, 14, 11, 10, 12, 13, 14, 12, 11, 13, 14};
    genvar g;
    generate
        for (g = 0; g < N; g = g + 1) begin : rows
            row #(.DIV(DIVS[g]), .TCLK_US(TCLKS[g])) u ();
        end
    endgenerate
    initial begin
        #1000000000;             // 1 s is enough for all rows to finish
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_rows tb_rows.v skew_top.v hello_top.v uart_tx.v uart_rx.v
./obj_dir/Vtb_rows
```

```text
16 x 12 us = 192 us  error  -7.69 %  received   0 / 256  framing errors 40
15 x 13 us = 195 us  error  -6.25 %  received   1 / 256  framing errors 35
14 x 14 us = 196 us  error  -5.77 %  received   0 / 256  framing errors 25
18 x 11 us = 198 us  error  -4.81 %  received 256 / 256  framing errors  0
20 x 10 us = 200 us  error  -3.85 %  received 256 / 256  framing errors  0
17 x 12 us = 204 us  error  -1.92 %  received 256 / 256  framing errors  0
16 x 13 us = 208 us  error   0.00 %  received 256 / 256  framing errors  0
15 x 14 us = 210 us  error   0.96 %  received 256 / 256  framing errors  0
18 x 12 us = 216 us  error   3.85 %  received 256 / 256  framing errors  0
20 x 11 us = 220 us  error   5.77 %  received 217 / 256  framing errors 10
17 x 13 us = 221 us  error   6.25 %  received 128 / 256  framing errors  1
16 x 14 us = 224 us  error   7.69 %  received  44 / 256  framing errors  1
```

- **With a 2-clock gap between characters, the limit for a fast sender (the lower side) widens.** 198 µs (−4.81 %) gets through.
  The stop bit of a fast sender is short, and the value read late falls on the 1 (idle) before the start of the next character. The 1 side (+5.56 %) does not change
- 220 µs (+5.77 %) exceeds the upper limit of the equation, +5.56 %, and only 217 characters are received. From 221 µs on, fewer than half
- At 192, 195 and 196 µs (−7.7 %, −6.3 %, −5.8 %) not a single character is read, and framing errors appear

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | enable DIO0. The DIO are 3.3 V. Connect the grounds together (0-4) |
| Time base | 500 µs/div (5 ms over 10 divisions. One character = 10 bits is about 2 ms). Sampling 1 MS/s |
| Trigger | falling edge of DIO0 (start bit) |
| Protocol | UART. RX = DIO0, **4800 bps, 8 bits, no parity, 1 stop**. Read the characters with the Logic decoding (`decode:`) or with the Protocol UART |
| Length of one bit | put the Logic cursors on the falling and rising edges of the start bit (the edge at the 1st bit) and read ΔX (Δ is delta) |

## Expected Logic screen

Where the receiver of 7-2 reads is seen in a simulation. The sender is shifted by +5.0 % (one bit 218.4 µs), and one 0x55 (0101 0101,
a character that changes on every bit) is sent. `SMP` is the `sample` of 7-2 (1 for one clock right after reading the line).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/logic/20-baud-skew-pico.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 Sender +5.0 % (0x55), last SMP in the stop bit
device: ad3
time: 250us/div
start: -50us
sample: 1MHz
signals:
  TXD: dio0 edges -50us=1 0s=0 218.4us=1 436.8us=0 655.2us=1 873.6us=0 1092us=1 1310.4us=0 1528.8us=1 1747.2us=0 1965.6us=1
  SMP: dio1 edges -50us=0 132.5us=1 145.5us=0 340.5us=1 353.5us=0 548.5us=1 561.5us=0 756.5us=1 769.5us=0 964.5us=1 977.5us=0 1172.5us=1 1185.5us=0 1380.5us=1 1393.5us=0 1588.5us=1 1601.5us=0 1796.5us=1 1809.5us=0 2004.5us=1 2017.5us=0
cursors: [1965.6us, 2004.5us]
trigger: TXD falling at 0s
```

</details>

- The sender's bit boundaries are every 218.4 µs. `SMP` comes every 208 µs (one bit of the receiver), and **drifts forward** little by little
- The 1st read is in the middle of the start bit (at bit 0.55). The last, 10th read (the stop bit) is at 2004.5 µs
- The stop bit starts at 1965.6 µs (= 9 × 218.4). **The read is 38.9 µs later (X1 to X2).** The rising edge of `SMP` comes one clock after the line is read, so
  the line was read about 26 µs in, leaving a margin of 2 clocks inside the stop bit. Widening to +5.56 % uses up this margin

## Procedure for measuring on hardware

1. Set `DIV` of `skew_top.v` and the timer interrupt interval `TCLK_US` of 5-7 to the values of one row of the table below, and write it to the Pico 2
2. Read the length of one bit (ΔX) on Logic and check that it matches `DIV × TCLK_US`
3. See whether the decoding of the AD3 Protocol UART (4800 bps, 8N1) shows `Hi` or garbled characters
4. Repeat for every row, and write the boundary between "read" and "garbled" in the table

The range the AD3 Protocol UART allows does not follow the same calculation as the receiver of this exercise (7-2).
**The "measure and fill in" column of the table is the boundary of the AD3 receiver.** The boundary of the Pico 2 receiver is checked in 7-7 by changing the sending speed (Rate) of the AD3 Protocol UART.

## Values to check

Simulation values and calculated values. Not measured on hardware.

| DIV × TCLK_US | 1 bit | Error (calculated) | Read by the receiver of 7-2 (simulation) | Read by the AD3 Protocol (measure and fill in) |
| --- | --- | --- | --- | --- |
| 16 × 12 µs | 192 µs | −7.69 % | 0 / 256 (not read) | |
| 15 × 13 µs | 195 µs | −6.25 % | 1 / 256 (not read) | |
| 14 × 14 µs | 196 µs | −5.77 % | 0 / 256 (not read) | |
| 18 × 11 µs | 198 µs | −4.81 % | 256 / 256 | |
| 20 × 10 µs | 200 µs | −3.85 % | 256 / 256 | |
| 17 × 12 µs | 204 µs | −1.92 % | 256 / 256 | |
| **16 × 13 µs** | **208 µs** | **0.00 %** | **256 / 256** | |
| 15 × 14 µs | 210 µs | +0.96 % | 256 / 256 | |
| 18 × 12 µs | 216 µs | +3.85 % | 256 / 256 | |
| 20 × 11 µs | 220 µs | +5.77 % | 217 / 256 | |
| 17 × 13 µs | 221 µs | +6.25 % | 128 / 256 | |
| 16 × 14 µs | 224 µs | +7.69 % | 44 / 256 | |

- The error is the ratio against one bit of the receiver, 208 µs (16 clocks × 13 µs). The reference 16 × 13 µs is 4808 bps, +0.16 % against 4800 bps
- Against the 208.33 µs that the AD3 reads at 4800 bps, the error of each row is about 0.16 % smaller
- The boundary on hardware should be somewhere around ±5 %, depending on how the AD3 receiver is made. Measure it and compare it with the boundaries of the simulation of 7-6 (the receiver of 7-2) (−4.35 %, +5.55 %)

## Verification by simulation

With Verilator 5.042, `skew_top.v` and `tb_rows.v` were extracted from the text and run again together with the `uart_tx.v` and `hello_top.v` of 7-1
and the `uart_rx.v` of 7-2.
They are kept as `sim/06-baud-tolerance.v` (`skew_top`), `sim/06-baud-tolerance-rows-tb.v` (`tb_rows`) and
`sim/06-baud-tolerance-fig4-tb.v` (the test that takes the waveform of Fig. 3).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, `skew_top`) | 0 warnings | 0 | Agrees |
| table of 12 cases | the 12 rows in the text | all 12 rows the same | Agrees |
| rising edges of SMP in Fig. 3 | 132.5, 340.5 … 2004.5 µs | same (when the first clock comes 2.5 µs after the start) | Agrees |

The times of `SMP` in Fig. 3 also depend on the phase against the clock. `sim/06-baud-tolerance-fig4-tb.v` uses the same phase as the figure in the text (the first clock comes
2.5 µs after the falling edge of the start). Changing the phase moves all the reads back or forth by the same amount.

The boundary of reception by the AD3 Protocol needs hardware and has not been checked.

## Sources

Original work. The 8N1 form of UART and reading with 16x ticks are in 7-1 and 7-2. The error equation was derived in this exercise
from the rule of 7-2 that the receiver reads in the middle of each bit. How to use the Logic and Protocol of the AD3: Digilent's
[Using the Protocol Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-protocol-analyzer) and
[Using the Logic Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-logic-analyzer).
