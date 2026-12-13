---
book: fpga
chapter: 10
id: 10-6
title: Division
tier: 200
source: 自作
board: —
device: SIM
ja: acc7f4b3c398c7405f89359a0c6dfce166f46e3d
---

# 10-6 Division

Like multiplication (10-4), division can be written in two ways. You either write the operators `/` and `%`, or you write your own circuit that follows the long-division steps, **one digit per clock**.

Multiplication decided digit by digit "add or do not add". Division decides digit by digit "**can it subtract or not**".
You cannot tell whether it can subtract without trying, so the circuit looks at the sign of the subtraction result and, if it could not subtract, goes back to the value before the subtraction.
This form is called **restoring division**.

This exercise builds two versions of 8-bit ÷ 8-bit (unsigned) and checks that they give the same answer in all 65 280 cases where the divisor is not 0.
It also decides what happens on division by 0.

This exercise runs only in Verilator on a PC. Nothing is built, so it has no wiring diagram and no Analog Discovery 3.

## Overview

Solve 200 ÷ 7 by binary long division. 200 is 11001000 and 7 is 111. Bring down the digits of the dividend one at a time from the top, and see whether 7 can be subtracted from the remainder so far.

| Step | Digit brought down | t = remainder doubled plus the digit | t ≥ 7? | Quotient digit | New remainder |
| --- | --- | --- | --- | --- | --- |
| 1 | 1 | 1 | no | 0 | 1 |
| 2 | 1 | 3 | no | 0 | 3 |
| 3 | 0 | 6 | no | 0 | 6 |
| 4 | 0 | 12 | yes | 1 | 12 − 7 = 5 |
| 5 | 1 | 11 | yes | 1 | 11 − 7 = 4 |
| 6 | 0 | 8 | yes | 1 | 8 − 7 = 1 |
| 7 | 0 | 2 | no | 0 | 2 |
| 8 | 0 | 4 | no | 0 | 4 |

The quotient digits read from the top give 00011100 = 28, the last remainder is 4, and 200 = 7 × 28 + 4.

- **What one step does**: shift the remainder `r` one digit left and put the next digit of the dividend at the bottom (this is t). Try subtracting the divisor from t. **If no borrow (the top bit) comes out**, the difference becomes the new remainder and the quotient digit is 1. If a borrow comes out, t itself becomes the remainder and the quotient digit is 0
- **Reuse the registers**: put the dividend in `q`, shift it one bit left each step and pass its top digit to `r`. Put the quotient digit in the freed bottom digit. After 8 steps all the digits of the dividend have left `q` and only the quotient remains
- **8 bits take 8 steps**. The count is the same whether the divisor is large or small
- **Division by 0**: 0 can be subtracted any number of times, so running the steps as they are gives a quotient with all digits 1 (FF) and a remainder equal to the dividend. This exercise returns those values in one clock and sets the flag `dz` to 1.
  With the operator `/`, division by 0 is defined in Verilog as x (unknown), and the circuit gives no value you can rely on
- **Trade-off**: the operator `/` is a combinational circuit done in one clock, a large circuit of 8 chained subtracters. Restoring division takes 8 clocks but needs only one subtracter

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/plantuml/06-divider.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 For 8 steps, try subtracting the divisor from {r, top bit of q}; with no borrow, the difference goes to r and a 1 into the bottom of q

rectangle "a (8 bits)" as A #E8F0FE
rectangle "b (8 bits)" as B #E8F0FE
rectangle "q (8 bits)\ndividend → quotient\n1 bit left each step" as Q #FFF8E1
rectangle "dv (8 bits)\ndivisor" as DV #FFF8E1
rectangle "t = {r, q[7]}\nd = t − dv" as SUB #E6F4EA
rectangle "r (8 bits)\nremainder" as R #F3E5F5

A --> Q : taken in at start
B --> DV : taken in at start
Q --> SUB : top digit
DV --> SUB
SUB --> R : d if it subtracts, t if not
SUB --> Q : quotient digit (1 if no borrow)
R --> SUB
@enduml
```

</details>

## Verilog

The version written with operators.

```verilog
// div8_op.v  Written with the operators / and %. 8-bit / 8-bit (unsigned). The value on division by 0 is not defined
module div8_op (
    input  wire [7:0] a,
    input  wire [7:0] b,
    output wire [7:0] q,
    output wire [7:0] r
);
    assign q = a / b;
    assign r = a % b;
endmodule
```

The version written with restoring division. Set `start` to 1 for one clock and it takes in a and b and computes in 8 clocks.

```verilog
// div8_seq.v  Restoring division (same as long division), one digit per clock. 8-bit / 8-bit (unsigned)
module div8_seq (
    input  wire       clk,
    input  wire       rst,
    input  wire       start,    // 1 for one clock only. a and b are taken in then
    input  wire [7:0] a,        // dividend
    input  wire [7:0] b,        // divisor
    output reg  [7:0] q,        // quotient. Valid when done
    output reg  [7:0] r,        // remainder
    output reg        busy,
    output reg        done,     // 1 for one clock only
    output reg        dz        // divided by 0 (finish in one clock with q = FF, r = a)
);
    reg  [7:0] dv;              // holds the divisor
    reg  [3:0] n;               // digits left
    wire [8:0] t = {r, q[7]};             // shift the remainder one digit left and bring down the next digit of the dividend
    wire [8:0] d = t - {1'b0, dv};        // try subtracting
    wire       ge = ~d[8];                // no borrow means it can subtract (t >= dv)

    always @(posedge clk) begin
        done <= 1'b0;
        if (rst) begin
            q <= 8'd0; r <= 8'd0; dv <= 8'd0; n <= 4'd0;
            busy <= 1'b0; dz <= 1'b0;
        end else if (start && !busy) begin
            dz <= (b == 8'd0);
            if (b == 8'd0) begin
                q <= 8'hFF; r <= a; done <= 1'b1;
            end else begin
                q <= a; r <= 8'd0; dv <= b; n <= 4'd8; busy <= 1'b1;
            end
        end else if (busy) begin
            r <= ge ? d[7:0] : t[7:0];            // the difference if it subtracts, unchanged if not
            q <= {q[6:0], ge};                    // put the quotient digit in from the bottom (q swaps the dividend digits for these)
            n <= n - 4'd1;
            if (n == 4'd1) begin
                busy <= 1'b0;
                done <= 1'b1;
            end
        end
    end
endmodule
```

- `t` is 9 bits. The remainder is smaller than the divisor (255 or less), but doubled with a digit added it can reach the ninth bit
- The ninth bit of `d` (the borrow) decides whether it can subtract. There is no separate comparator (`t >= dv`) beside the subtracter: one subtracter does both
- "Restoring" does not mean a circuit that adds the difference back. It only selects `t`, the value before the subtraction, again (one multiplexer)
- Signed division is not covered. A common form removes the signs, divides, and attaches the signs of the quotient and remainder afterwards, but how the sign of the remainder is chosen differs between languages and CPUs

## Testbench

Compute 200 ÷ 7 and 200 ÷ 0 once each and keep the waveform. With `+full` it compares all 65 280 cases 0–255 ÷ 1–255 with `div8_op`, written with operators,
and also checks that each one finishes in 8 clocks. The form is the same as the testbench of 10-4, and the whole of it is in `sim/06-divider-tb.v`.

```verilog
run(8'd200, 8'd7);       // the one run kept in the waveform
...
run(8'd200, 8'd0);       // divide by 0
...
for (i = 0; i < 256; i = i + 1)
    for (j = 1; j < 256; j = j + 1) begin
        run(i[7:0], j[7:0]);
        if (q !== q_op || r !== r_op || dz || clocks != 8) ng = ng + 1;
    end
```

## Run it

```bash
# bash on WSL2
verilator --lint-only -Wall div8_op.v
verilator --lint-only -Wall div8_seq.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_div div8_op.v div8_seq.v tb_div.v
./obj_dir/Vtb_div          # 200 / 7 and 200 / 0. Leaves the waveform (div.vcd)
./obj_dir/Vtb_div +full    # all 65 280 cases
```

Both lint runs passed with 0 warnings (Verilator 5.042). The run printed the following.

```text
200 / 7: seq q=28 r=4  op q=28 r=4 (8 clocks from the rising edge after start to done)
200 / 0: q=ff r=200 dz=1 (0 clocks)
PASS: 200 / 7 and 200 / 0
```

With `+full` it printed `PASS: all 65280 cases match / and %, each in 8 clocks`.

## Simulated waveforms

The VCD was read and drawn in the same form as a logic analyzer screen. These are simulated values, not a waveform measured on hardware.
A = 200 (C8) and B = 7 are set at 16 µs and do not change, so their lanes are left out. The top 5 bits of R (7 to 3) are always 0, so only the bottom 3 bits are shown.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/logic/06-divider.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 In 8 steps Q turns from C8 (200) into 1C (28), R = 4
device: generic
time: 12us/div
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0 105us=1 110us=0 115us=1 120us=0
  START: edges 0s=0 16us=1 26us=0
  BUSY: edges 0s=0 25us=1 105us=0
  DONE: edges 0s=0 105us=1 115us=0
  Q7: edges 0s=0 25us=1 45us=0 65us=1 75us=0
  Q6: edges 0s=0 25us=1 35us=0 55us=1 65us=0
  Q5: edges 0s=0 45us=1 55us=0
  Q4: edges 0s=0 35us=1 45us=0 105us=1
  Q3: edges 0s=0 25us=1 35us=0 95us=1
  Q2: edges 0s=0 85us=1
  Q1: edges 0s=0 75us=1 105us=0
  Q0: edges 0s=0 65us=1 95us=0
  R2: edges 0s=0 55us=1 85us=0 105us=1
  R1: edges 0s=0 45us=1 65us=0 95us=1 105us=0
  R0: edges 0s=0 35us=1 55us=0 65us=1 75us=0 85us=1 95us=0
buses:
  Q: Q7..Q0 hex
  R: R2..R0 dec
cursors: [70us, 110us]
```

</details>

## Values to check (values obtained by running the simulation)

| Rising edge | What happened | Q (binary) | Q | R |
| --- | --- | --- | --- | --- |
| 25 µs | a and b taken in. BUSY = 1 | 11001000 | C8 | 0 |
| 35 µs | step 1. t = 1, cannot subtract | 10010000 | 90 | 1 |
| 45 µs | step 2. t = 3, cannot subtract | 00100000 | 20 | 3 |
| 55 µs | step 3. t = 6, cannot subtract | 01000000 | 40 | 6 |
| 65 µs | step 4. t = 12, subtracts | 10000001 | 81 | 5 |
| 75 µs | step 5. t = 11, subtracts | 00000011 | 03 | 4 |
| 85 µs | step 6. t = 8, subtracts | 00000111 | 07 | 1 |
| 95 µs | step 7. t = 2, cannot subtract | 00001110 | 0E | 2 |
| 105 µs | step 8. t = 4, cannot subtract. DONE = 1, BUSY = 0 | 00011100 | 1C (28) | 4 |

- The upper digits of Q are what is left of the dividend, the lower digits are the quotient digits made so far. In 10000001 at 65 µs, the upper 4 digits 1000 are the digits of 200 not yet brought down, and the bottom 1 is the first quotient digit that came out as 1
- At cursor X1 = 70 µs in Fig. 2, Q = 81 and R = 5 (after step 4). At X2 = 110 µs, DONE = 1, Q = 1C (28) and R = 4, which agrees with 200 = 7 × 28 + 4
- 200 ÷ 0 gave DONE = 1, DZ = 1, Q = FF and R = 200 on the rising edge after START (not in the figure)
- The operator version `div8_op` puts out 28 and 4 at 16 µs, when A and B are set (it does not wait for the clock)

## Putting it on the FPGA

```bash
# bash on WSL2
yosys -p "read_verilog div8_op.v; synth_gowin -top div8_op -json d.json; stat"
yosys -p "read_verilog div8_seq.v; synth_gowin -top div8_seq -json d.json; stat"
```

| Circuit | yosys 0.33 (`/usr/bin/yosys`) | yosys 0.70+16 (OSS CAD Suite) |
| --- | --- | --- |
| `div8_op` (`/` and `%`) | ALU 304, LUT 1 255, MUX2_LUT 1 014 | ALU 92, LUT 51, MUX2_LUT 13 |
| `div8_seq` (restoring division) | DFF 31, ALU 13, LUT 64, MUX2_LUT 25 | DFF 31, ALU 13, LUT 83, MUX2_LUT 53 |

- Division has no dedicated part like the MULT9X9 for multiplication. In both versions, `/` became a circuit of ALUs (adder parts) in a row
- In 0.33, `/` became more than two thousand parts. It seems to make `/` and `%` separate circuits and lay out the subtraction for every digit (the inside was not traced). In 0.70+16 it came down to 92 ALUs
- Restoring division uses 13 ALUs (a 9-bit subtracter and a 4-bit counter) in both versions. The 31 DFFs are q 8, r 8, dv 8, n 4, busy, done and dz
- **In 0.70+16, `div8_seq` has more LUTs than `div8_op`.** Spending 8 clocks on one division does not always make the circuit smaller.
  Choosing a sequential circuit where speed is not needed has to be checked in the synthesis report, together with the tool version
- The numbers are synthesis results, not something run on hardware

## Verification by simulation

`sim/06-divider-op.v` (`div8_op`), `sim/06-divider-seq.v` (`div8_seq`) and `sim/06-divider-tb.v` (`tb_div`) were run with Verilator 5.042, Yosys 0.33 and Yosys 0.70+16.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, both circuits) | 0 warnings | 0 | Agrees |
| 200 ÷ 7 | q = 28, r = 4, 8 clocks | same | Agrees |
| 200 ÷ 0 | q = FF, r = 200, dz = 1 | same | Agrees |
| `+full` | all 65 280 cases the same, each in 8 clocks | same, PASS | Agrees |
| Q and R at 25–105 µs | C8/0, 90/1, 20/3, 40/6, 81/5, 03/4, 07/1, 0E/2, 1C/4 | same as the VCD. Also the same as the long-division table above | Agrees |
| Synthesis (0.33 / 0.70+16) | the table above | same | Agrees |

There is no hardware, so the numbers hardware would give have not been checked.

## Sources

Original work. Restoring division is the standard method found in digital circuit textbooks. That division by 0 gives x comes from the rules of the Verilog language (IEEE 1364-2005, 5.1.5).

See also: [Division algorithm (Wikipedia)](https://en.wikipedia.org/wiki/Division_algorithm), [除算 (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/除算), [Yosys documentation](https://yosyshq.readthedocs.io/projects/yosys/en/latest/)
