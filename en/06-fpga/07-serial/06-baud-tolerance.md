---
book: fpga
chapter: 7
id: 7-6
title: How Many Percent of Baud Rate Error Is Allowed
tier: 100
source: 自作
board: —
device: SIM
ja: f8c7055d1bcdefe3f22b55efb3445767796a5f10
---

# 7-6 How Many Percent of Baud Rate Error Is Allowed

> [!WARNING]
> **This exercise has not been built on hardware.** In a PC simulation,
> the receiver of 7-2 received characters from "a sender with shifted bit lengths", and the boundary where it misreads was found.
> The "Values to check" are simulation values and calculated values.

UART has no clock on the line. The sender and the receiver each set the length of one bit with their own clock.
**The frequencies of the 2 clocks differ a little.** How far they can differ and still let the characters be read can be calculated.

7-1 said "with a whole-µs (microsecond) clock (7 µs), 9600 bps is off by 7 % and the receiver misreads" and chose 13 µs and 4800 bps.
This exercise gives the answer to "how many percent" with an equation and a simulation.

This exercise is only an equation and a PC simulation, and is not built (`device: SIM`). It has no wiring diagram, Analog Discovery 3 or Logic figures.
Changing the bit length of the Pico 2 sender and reading it with the AD3 is 7-20.

## Working it out with an equation

One character is 10 bits (start, 8 data, stop). The receiver starts counting at the falling edge of the start bit
and reads **in the middle of the n-th bit (bit n + 0.5)** (the start is the 0th, bit0 the 1st, and the stop the 9th).

If one bit of the sender is T<sub>s</sub> and one bit of the receiver is T<sub>r</sub>, the n-th bit lies between the sender's times n × T<sub>s</sub> and (n + 1) × T<sub>s</sub>.
The condition for the receiver's reading time (n + 0.5) × T<sub>r</sub> to fall in this interval is

n × T<sub>s</sub> ≤ (n + 0.5) × T<sub>r</sub> < (n + 1) × T<sub>s</sub>

that is, T<sub>s</sub> ÷ T<sub>r</sub> is at least (n + 0.5) ÷ (n + 1) and at most (n + 0.5) ÷ n.
Tabulating the range for each n shows that the later the bit, the narrower the range.

| n (bit) | Lower limit of T<sub>s</sub> ÷ T<sub>r</sub> | Upper limit |
| --- | --- | --- |
| 1 (bit0) | 0.7500 | 1.5000 |
| 5 (bit4) | 0.9167 | 1.1000 |
| 8 (bit7) | 0.9444 | 1.0625 |
| **9 (stop)** | **0.9500** | **1.0556** |

The narrowest is the last, the 9th (the stop bit). **The range is −5.0 % to +5.56 %.**
Writing the error as ε (epsilon) = (T<sub>s</sub> − T<sub>r</sub>) ÷ T<sub>r</sub>:

- Lower limit: from 9.5 × T<sub>r</sub> < 10 × T<sub>s</sub>, ε > −0.5 ÷ 10 = **−5.0 %**
- Upper limit: from 9 × T<sub>s</sub> ≤ 9.5 × T<sub>r</sub>, ε ≤ 0.5 ÷ 9 = **+5.56 %**

"Over the 10 bits of one character, it can be read with up to half a bit of drift", so **the error is about ±5 %** (0.5 ÷ 10).

- **When both the sender and the receiver are off**, the errors add. The ±5 % is shared by 2 devices, so a rough guide is to keep each device within 2 % (including a margin for quantization)
- When the receiver reads with 16x ticks (7-2), the reading time is up to 1 tick late (1 clock = 0.6 % of the 160 clocks of one character). The lower limit becomes about 0.6 % narrower (checked by the simulation below)
- The amount the receiver's clock drifts during one character does not pile up across characters, because the receiver starts counting again at each falling edge

## Where the error comes from

Crystal errors are in ppm (parts per million. 1 % = 10 000 ppm), far from 5 %.
An error of this size actually appears when **rounding when dividing the clock by an integer**.

| Clock | Baud rate | 16x tick divider | Resulting rate | Error (calculated) | Within ±5 %? |
| --- | --- | --- | --- | --- | --- |
| 76.923 kHz (13 µs) | 4800 bps | 1 | 4808 bps | +0.16 % | yes |
| 76.923 kHz (13 µs) | 2400 bps | 2 | 2404 bps | +0.16 % | yes |
| 142.857 kHz (7 µs) | 9600 bps | 1 | 8929 bps | −6.99 % | **no** |
| 27 MHz (FPGA board) | 9600 bps | 176 | 9588 bps | −0.12 % | yes |
| 27 MHz (FPGA board) | 19200 bps | 88 | 19176 bps | −0.12 % | yes |
| 27 MHz (FPGA board) | 115200 bps | 15 | 112500 bps | −2.34 % | yes (over 2 % for one device) |

(Resulting rate = clock ÷ divider ÷ 16. Error = resulting rate ÷ baud rate − 1. 7 µs is the nearest whole-µs period.)

## Run it — change the error step by step and see whether the receiver can read

Make one bit of the sender (1 + error) times the 208 µs bit of the receiver (the `uart_rx` of 7-2, set to 13 µs and 4800 bps).
Change the error from −8 % to +8 %, and at each error send 0x00–0xFF **with no gaps between characters** and count the characters received correctly.

```verilog
`timescale 1ns / 1ps
// Makes one bit of the sender (1 + error) times one bit of the receiver (16 clocks x 13 us = 208 us)
// and receives with the uart_rx of 7-2. The error changes from SKEW0 to SKEW1 in steps of SKEWD (unit 0.01 %);
// at each error, 0x00-0xFF are sent with no gaps between characters and the characters received correctly are counted
module tb_skew;
    parameter integer SKEW0 = -800, SKEW1 = 800, SKEWD = 50;
    localparam real BIT_RX_NS = 208000.0;      // one bit of the receiver

    reg clk;
    initial begin
        clk = 1'b0;
        forever #6500 clk = ~clk;              // 13 us
    end
    reg  rst;
    reg  line;
    wire [7:0] data;
    wire valid, frame_err, sample;
    uart_rx dut (.clk(clk), .rst(rst), .rxd(line),
                 .data(data), .valid(valid), .frame_err(frame_err), .sample(sample));

    integer nok, nbad, nframe;
    real    tfirst, bt;                        // time of the head of the first character, and one bit of the sender
    integer idx;
    reg     fe_d;

    // valid comes 9-10.4 bits after the head of a character. Work out which character from the time and compare with it
    always @(posedge clk) begin
        if (valid) begin
            idx = $rtoi((($realtime - tfirst) / bt - 9.7) / 10.0 + 0.5);
            if (data === idx[7:0]) nok = nok + 1;
            else                   nbad = nbad + 1;
        end
        fe_d <= frame_err;
        if (frame_err && !fe_d) nframe = nframe + 1;   // framing errors are counted on the rising edge
    end

    task automatic send(input [7:0] b, input real bit_ns);
        integer k;
        begin
            line = 1'b0; #(bit_ns);
            for (k = 0; k < 8; k = k + 1) begin
                line = b[k]; #(bit_ns);
            end
            line = 1'b1; #(bit_ns);
        end
    endtask

    integer skew, i;
    initial begin
        line = 1'b1; rst = 1'b1; fe_d = 1'b0;
        #40000 rst = 1'b0;
        #1000000;
        $display("skew(%%)   ok  bad  lost  frame_err");
        for (skew = SKEW0; skew <= SKEW1; skew = skew + SKEWD) begin
            bt = BIT_RX_NS * (1.0 + skew * 0.0001);
            nok = 0; nbad = 0; nframe = 0;
            rst = 1'b1; #40000 rst = 1'b0;
            #(10 * BIT_RX_NS);
            for (i = 0; i < 256; i = i + 1) begin
                if (i == 0) tfirst = $realtime;
                send(i[7:0], bt);
            end
            #(5 * BIT_RX_NS);
            $display("%6.2f   %3d  %3d  %4d  %4d", skew * 0.01, nok, nbad, 256 - nok - nbad, nframe);
        end
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_skew tb_skew.v uart_rx.v
./obj_dir/Vtb_skew
```

```text
skew(%)   ok  bad  lost  frame_err
 -8.00     0   49   207    44
 -7.50     0   41   215    42
 -7.00     0   39   217    40
 -6.50     1   39   216    41
 -6.00     2   31   223    32
 -5.50     1   36   219    36
 -5.00     1   22   233    23
 -4.50     6   25   225    13
 -4.00   256    0     0     0
 -3.50   256    0     0     0
 -3.00   256    0     0     0
 -2.50   256    0     0     0
 -2.00   256    0     0     0
 -1.50   256    0     0     0
 -1.00   256    0     0     0
 -0.50   256    0     0     0
  0.00   256    0     0     0
  0.50   256    0     0     0
  1.00   256    0     0     0
  1.50   256    0     0     0
  2.00   256    0     0     0
  2.50   256    0     0     0
  3.00   256    0     0     0
  3.50   256    0     0     0
  4.00   256    0     0     0
  4.50   256    0     0     0
  5.00   256    0     0     0
  5.50   256    0     0     0
  6.00   179    0    77    52
  6.50   115   13   128     1
  7.00    64   64   128     1
  7.50    64   64   128     1
  8.00    38   90   128     1
```

(Run with Verilator 5.042. `ok` is characters received correctly, `bad` characters with a wrong value, `lost` characters not received, and `frame_err` the number of times the stop bit was 0.)

## Values to check (values obtained by running the simulation)

Result of searching for the boundaries in 0.05 % steps (reproduced with `-GSKEW0=-450 -GSKEW1=-425 -GSKEWD=5` and similar):

| Error | Characters received / 256 |
| --- | --- |
| −4.40 % | 23 (misread characters appear) |
| −4.35 % | 256 |
| +5.55 % | 256 |
| +5.60 % | 251 (missed characters appear) |

**The range where every character gets through is −4.35 % to +5.55 %.** Of the −5.0 % to +5.56 % of the equation, the lower side is 0.65 % narrower.
This matches the receiver reading up to 1 clock (13 µs) late (0.6 % of the 160 clocks of one character).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/07-serial/graph/06-baud-tolerance.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 1 Sender bit error vs characters received (of 256)
x: sender bit length error % -8..8
y: received correctly chars 0..256
lines:
  simulation chars:
    - -8 0
    - -7 0
    - -6 2
    - -5 1
    - -4.5 6
    - -4.4 23
    - -4.35 256
    - 0 256
    - 5.55 256
    - 5.6 251
    - 6 179
    - 6.5 115
    - 7 64
    - 8 38
notes:
  - band -4.35 5.55: all received
  - mark 0
```

</details>

Outside the boundaries, almost nothing can be read (0 to a few tens of characters). The counts at the boundary (23 characters near −4.4 %, 6 to 10 characters near −4.5 %)
change a little with how the phases of the sender's and receiver's clocks line up.

## Verification by simulation

With Verilator 5.042, `tb_skew.v` was extracted from the text and run again together with the `uart_rx.v` of 7-2.
It is kept as `sim/06-baud-tolerance-tb.v` (`tb_skew`).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| sweep from −8 to +8 % (33 lines) | the table in the text | all 33 lines the same | Agrees |
| boundary −4.35 % | 256 | 256 | Agrees |
| boundary −4.40 % | 23 | changes with the sweep range (23 for −4.50 to −4.25, 36 for −4.40 alone, 17 for −5.00 to −4.00) | Agrees (changes with phase) |
| boundary +5.55 % / +5.60 % | 256 / 251 | 256 / 251 | Agrees |
| lower and upper limits of the equation | −5.0 %, +5.56 % | 0.5 ÷ 10, 0.5 ÷ 9 | Agrees |

The number of characters at −4.40 % changes with the phase of the sender and the clock. The 23 in the text is the value from `-GSKEW0=-450 -GSKEW1=-425 -GSKEWD=5`;
running only the single point `-GSKEW0=-440 -GSKEW1=-440` gave 36 characters. The text also says "changes a little with phase".

The boundary for reception by the AD3 Protocol needs hardware and has not been checked (7-20).

## Sources

Original work. The 8N1 form of UART and reading with 16x ticks are in 7-1 and 7-2. The error equation was derived in this exercise
from the rule of 7-2 that the receiver reads in the middle of each bit.

See also: [UART (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/UART)
