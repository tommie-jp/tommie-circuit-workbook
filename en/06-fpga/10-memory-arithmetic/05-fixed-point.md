---
book: fpga
chapter: 10
id: 10-5
title: Fixed point
tier: 200
source: 自作
board: —
device: SIM
ja: 79dbd760ea1576c6c7faf8d373d19e6269873ed8
---

# 10-5 Fixed point

An FPGA circuit handles only integers. To calculate with fractions such as 1.5 or −2.25, agree that an integer stands for **the integer divided by a fixed number**.
This is called **fixed point**. The designer decides the position of the binary point (below which bit the value is a fraction) and fixes it.

In this exercise a multiplier is built for numbers whose lower 4 of 8 bits are the fraction (Q4.4).
The three steps after multiplying, **shift**, **rounding** and **overflow**, are written into the circuit, and the error is counted over all 65 536 combinations.

This exercise runs only in Verilator on a PC. Nothing is built, so it has no wiring diagram and no Analog Discovery 3.

## Overview

- **Q format**: Q4.4 means "4 integer bits (including the sign), 4 fraction bits". An 8-bit two's complement number (1-11) is read as **the value divided by 16**.
  1 LSB (the lowest bit) is 1/16 = 0.0625, and the range is −8.0 to +7.9375
- With the same 8 bits, Q8.0 (an ordinary integer) gives −128 to 127, and Q1.7 gives −1.0 to 0.9921875. It is **a trade between range and resolution**: without adding bits you cannot have both

| Value | Q4.4 integer | Hex | Value read back | Error |
| --- | --- | --- | --- | --- |
| 1.5 | 24 | 18 | 1.5 | 0 |
| −2.25 | −36 | DC | −2.25 | 0 |
| 0.1 | 1.6 → 2 | 02 | 0.125 | +0.025 |
| π (pi) ≈ 3.14159 | 50.27 → 50 | 32 | 3.125 | −0.0166 |
| 10 | 160 | (does not fit in 8 bits) | — | — |

0.1 and π are not multiples of 1/16, so **they are off from the moment they go in**. Binary fixed point represents exactly only numbers whose denominator is a power of 2.

- **Addition**: if the binary points are in the same place, the integer `+` works as it is (Q4.4 + Q4.4 = Q4.4). If they differ, shift first to line them up
- **Multiplication**: multiplying the integers also adds the fraction bits. Q4.4 × Q4.4 becomes a 16-bit Q8.8 (the value divided by 16 × 16 = 256).
  To return to Q4.4, **shift right by 4 bits** (divide by 16)
- **Rounding**: the shift drops the lower 4 bits. Dropping them as they are is **truncation**, with an error of −1 LSB to 0 (always biased toward the smaller side).
  Adding 0.5 LSB (8 = 2^3 in Q8.8) before dropping them gives **rounding to nearest**, with the error kept within −0.5 to +0.5 LSB
- **Overflow**: when the value returned does not fit in 8 bits, discarding the upper bits flips the sign, and 4.0 × 2.5 becomes negative.
  To prevent that, **clamp** to the largest (7F) or smallest (80) value that can be represented (saturation). When it clamps, it sets `sat` to 1 to say so
- **Signed shift**: to shift a negative number right, use `>>>`, which fills the top with the sign bit. `>>` fills with 0 and gives a positive number.
  `>>>` fills with the sign only when the value is declared `signed` (1-11)

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/plantuml/05-fixed-point.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Multiply 8 bits × 8 bits into 16 bits, add 0.5 LSB, shift 4 bits right, clamp to 8 bits

rectangle "a (Q4.4)\n8 bits" as A #E8F0FE
rectangle "b (Q4.4)\n8 bits" as B #E8F0FE
rectangle "full = a × b\n16 bits (Q8.8)" as M #FFF8E1
rectangle "+ HALF (8)\n>>> 4" as R #FFF8E1
rectangle "compare and clamp\n7F or 80" as S #E6F4EA
rectangle "p (Q4.4)\n8 bits" as P #F3E5F5
rectangle "sat" as SAT #F3E5F5

A --> M
B --> M
M --> R
R --> S
S --> P
S --> SAT
@enduml
```

</details>

## Verilog

```verilog
// qmul.v  signed fixed-point multiplication. The lower F of W bits are the fraction (Q(W-F).F)
//   ROUND = 1: round to nearest (halves go to the larger side). ROUND = 0: truncate (to the smaller side)
//   a product that does not fit is clamped to the largest or smallest value (sat is 1)
module qmul #(
    parameter W     = 8,
    parameter F     = 4,
    parameter ROUND = 1
) (
    input  wire signed [W-1:0] a,
    input  wire signed [W-1:0] b,
    output wire signed [W-1:0] p,
    output wire                sat
);
    localparam signed [2*W-1:0] ONE  = 1;
    localparam signed [2*W-1:0] HALF = ROUND ? (ONE <<< (F - 1)) : 0;   // 0.5 LSB (the product has 2F fraction bits)
    localparam signed [2*W-1:0] MAXV = (ONE <<< (W - 1)) - ONE;          // largest W-bit value
    localparam signed [2*W-1:0] MINV = -(ONE <<< (W - 1));               // smallest W-bit value

    wire signed [2*W-1:0] full = a * b;                // the product is 2W bits, with 2F fraction bits
    wire signed [2*W-1:0] r    = (full + HALF) >>> F;  // bring the fraction back to F bits

    assign sat = (r > MAXV) || (r < MINV);
    assign p   = (r > MAXV) ? MAXV[W-1:0] :
                 (r < MINV) ? MINV[W-1:0] : r[W-1:0];
endmodule
```

- Changing `W` and `F` makes Q8.8 (`W` = 16, `F` = 8) and others from the same circuit (`parameter` of 1-12)
- `full` is `2W` bits, so even −8.0 × −8.0 = 64.0 (4000 in Q8.8) fits without overflow. Whether to clamp is decided by comparing the shifted `r` with the 8-bit range
- `a`, `b`, `full` and `r` are all `signed`. If even one is not `signed`, the whole expression is calculated unsigned (1-11)
- Inputs and outputs are combinational; there is no clock

## Testbench

Five cases are set for 10 µs each and kept in the waveform. Then, over all 256 × 256 = 65 536 Q4.4 combinations,
the errors of the two circuits, rounding (`ROUND` = 1) and truncation (`ROUND` = 0), are compared with the correct product calculated in `real`.
Q8.8 (`W` = 16) is tried with one million random values from −8 to +8. The whole testbench is in sim/05-fixed-point-tb.v. Its core is the following.

```verilog
// set one case and print the values in decimal (Q4.4 divided by 16 gives the value)
task show(input signed [7:0] ta, input signed [7:0] tb);
    begin
        a = ta; b = tb; #10;
        $display("%8.4f x %8.4f = %8.4f (truncated %8.4f) p=%h sat=%0d  correct product %8.4f",
                 $itor(a) / 16.0, $itor(b) / 16.0, $itor(p) / 16.0, $itor(pt) / 16.0,
                 p, sat, $itor(a) * $itor(b) / 256.0);
    end
endtask
...
show(8'sh18, 8'shDC);   //  1.5    x -2.25
show(8'sh02, 8'sh50);   //  0.125  x  5.0  (0.1 becomes 0.125)
show(8'sh32, 8'sh20);   //  3.125  x  2.0  (pi becomes 3.125)
show(8'sh13, 8'sh13);   //  1.1875 x 1.1875 (rounding and truncation differ)
show(8'sh40, 8'sh28);   //  4.0    x  2.5  (10 cannot be represented)
...
// for every pair: a product that does not fit even after rounding must be clamped; one that fits must be within +/-0.5 LSB
exact = $itor(i) * $itor(j) / 16.0;           // correct product (in LSBs)
if (exact >= 127.5 || exact < -128.5) begin   // does not fit even after rounding
    nsat = nsat + 1;
    if (!sat || p !== (exact > 0.0 ? 8'sd127 : -8'sd128)) ng = ng + 1;
end else begin
    er = $itor(p) - exact;
    ...
```

## Run it

```bash
# bash on WSL2
verilator --lint-only -Wall qmul.v
verilator --lint-only -Wall -GW=16 -GF=8 qmul.v
verilator --lint-only -Wall -GROUND=0 qmul.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_qmul qmul.v tb_qmul.v
./obj_dir/Vtb_qmul
```

All three lints passed with 0 warnings (Verilator 5.042). The run printed the following.

```text
  1.5000 x  -2.2500 =  -3.3750 (truncated  -3.3750) p=ca sat=0  correct product  -3.3750
  0.1250 x   5.0000 =   0.6250 (truncated   0.6250) p=0a sat=0  correct product   0.6250
  3.1250 x   2.0000 =   6.2500 (truncated   6.2500) p=64 sat=0  correct product   6.2500
  1.1875 x   1.1875 =   1.4375 (truncated   1.3750) p=17 sat=0  correct product   1.4102
  4.0000 x   2.5000 =   7.9375 (truncated   7.9375) p=7f sat=1  correct product  10.0000
Q4.4 all 65536: 40319 clamped, rounding error -0.4375..0.5000 LSB, truncation -0.9375..0.0000 LSB
Q8.8 random 1000000 (-8..+8): rounding error -0.4961..0.5000 LSB
PASS
```

## Simulated waveforms

The VCD was read and drawn in the same form as a logic analyzer screen. These are simulation values, not a waveform measured on hardware.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/logic/05-fixed-point.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 4.0 x 2.5 (10) does not fit, P clamps to 7F, SAT is 1
device: generic
time: 5us/div
signals:
  A7: edges 0s=0
  A6: edges 0s=0 40us=1
  A5: edges 0s=0 20us=1 30us=0
  A4: edges 0s=1 10us=0 20us=1 40us=0
  A3: edges 0s=1 10us=0
  A2: edges 0s=0
  A1: edges 0s=0 10us=1 40us=0
  A0: edges 0s=0 30us=1 40us=0
  B7: edges 0s=1 10us=0
  B6: edges 0s=1 20us=0
  B5: edges 0s=0 20us=1 30us=0 40us=1
  B4: edges 0s=1 20us=0 30us=1 40us=0
  B3: edges 0s=1 10us=0 40us=1
  B2: edges 0s=1 10us=0
  B1: edges 0s=0 30us=1 40us=0
  B0: edges 0s=0 30us=1 40us=0
  P7: edges 0s=1 10us=0
  P6: edges 0s=1 10us=0 20us=1 30us=0 40us=1
  P5: edges 0s=0 20us=1 30us=0 40us=1
  P4: edges 0s=0 30us=1
  P3: edges 0s=1 20us=0 40us=1
  P2: edges 0s=0 20us=1
  P1: edges 0s=1 20us=0 30us=1
  P0: edges 0s=0 30us=1
  SAT: edges 0s=0 40us=1
buses:
  A: A7..A0 hex
  B: B7..B0 hex
  P: P7..P0 hex
cursors: [35us, 45us]
```

</details>

## Values to check (values obtained by running the simulation)

| Time | A | B | P (rounded) | Value | If truncated | Correct product | SAT |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 0–10 µs | 18 (1.5) | DC (−2.25) | CA | −3.375 | same | −3.375 | 0 |
| 10–20 µs | 02 (0.125) | 50 (5.0) | 0A | 0.625 | same | 0.625 | 0 |
| 20–30 µs | 32 (3.125) | 20 (2.0) | 64 | 6.25 | same | 6.25 | 0 |
| 30–40 µs | 13 (1.1875) | 13 (1.1875) | 17 | 1.4375 | 16 (1.375) | 1.41015625 | 0 |
| 40–50 µs | 40 (4.0) | 28 (2.5) | 7F | 7.9375 | 7F | 10 | 1 |

- At cursor X1 = 35 µs in Fig. 2, P = 17. The Q8.8 product is 0169 (361 ÷ 256 = 1.41015625); dropping 4 bits gives 22.5625 LSB.
  Rounding gives 23 (17), truncation 22 (16). The rounding error is +0.4375 LSB, the truncation error −0.5625 LSB
- At X2 = 45 µs, P = 7F, SAT = 1. Had the upper bits been discarded, the result would be 10 × 16 = 160 = A0, read as −6.0
- 0.125 × 5.0 = 0.625 at 10–20 µs is correct as a calculation. The error came where 0.1 was entered as 0.125: **the error at input was multiplied by 5 in the product** (0.625 where it should be 0.5)
- 40 319 of the 65 536 combinations clamped. A product of two Q4.4 numbers can be −64 to +64, yet Q4.4 holds only ±8.
  To keep the same format after multiplying, decide on a smaller range for the inputs, or add integer bits
- For the pairs that did not clamp, the error is −0.4375 to +0.5 LSB with rounding and −0.9375 to 0 LSB with truncation.
  The middle of the truncation error is −0.5 LSB; when multiplications are stacked in many stages, this bias accumulates

## Putting it on the FPGA

```bash
# bash on WSL2
yosys -p "read_verilog qmul.v; chparam -set W 8 -set F 4 qmul; synth_gowin -top qmul -json q.json; stat"
```

| Circuit | yosys 0.33 (`/usr/bin/yosys`) | yosys 0.70+16 (OSS CAD Suite) |
| --- | --- | --- |
| Q4.4 (`W` = 8) | 33 ALU, 369 LUT, 227 MUX2_LUT | **1 MULT9X9**, 29 ALU, 9 LUT |
| Q8.8 (`W` = 16) | 65 ALU, 2 206 LUT, 1 682 MUX2_LUT | **1 MULT18X18**, 57 ALU, 22 LUT, 3 MUX2_LUT |

- With the new version, the multiplication became one multiplier cell (as in 10-4). **The remaining ALUs are the adder that adds 0.5 LSB and the two comparisons that decide whether to clamp**
- The rounding and clamping circuits grow in proportion to the bit count. Doubling `W` for more precision also changed the multiplier to a larger cell (MULT18X18)
- The numbers are synthesis results. Nothing was run on hardware

## Verification by simulation

sim/05-fixed-point.v (`qmul`) and sim/05-fixed-point-tb.v (`tb_qmul`) were run with Verilator 5.042, Yosys 0.33 and Yosys 0.70+16.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, three ways: default, `W` = 16, `ROUND` = 0) | 0 warnings | 0 | Agrees |
| P and SAT of the five cases | CA, 0A, 64, 17, 7F; SAT is 1 only for the last | same | Agrees |
| truncation at 30–40 µs | 16 | 16 | Agrees |
| the 65 536 Q4.4 combinations | 40 319 clamped, rounding −0.4375 to +0.5 LSB, truncation −0.9375 to 0 LSB | same, PASS | Agrees |
| one million random Q8.8 values | −0.4961 to +0.5 LSB | same | Agrees |
| transitions in Fig. 2 | 0, 10, 20, 30, 40 µs | same as the VCD (taken with `--until 49.9`) | Agrees |
| synthesis (0.33 / 0.70+16) | the table above | same | Agrees |

The correct product was calculated in `real` (double-precision floating point). Every Q4.4 and Q8.8 product is a multiple of 2^−16 and is represented exactly in double precision.
There is no hardware, so numbers that would come from hardware are not verified.

## Sources

Original work. The Q-format notation (Q4.4 and so on) is a name widely used in digital signal processing.

See also: [Fixed-point arithmetic (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/固定小数点数), [Q (number format) (Wikipedia)](https://en.wikipedia.org/wiki/Q_(number_format))
