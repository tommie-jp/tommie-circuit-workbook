---
book: fpga
chapter: 1
id: 1-8
title: 7-segment decoder
tier: 100
source: 自作
board: —
device: SIM
ja: 2b18d720a96a7964249c6f3e59fcda6626aa61f8
---

# 1-8 7-segment decoder

A decoder that turns a 4-bit number (0–F) into the 7 lines a–g of a 7-segment display is written.
The 2 → 4 decoder of 1-5 output "only one line at 1"; this one is a decoder that "makes several lines 1 so that they form the shape of the number".
It is written as a `case` table, and one line of the table (segment e) is compared, with numbers, against a logic diagram turned into gates.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).
The wiring that actually lights a 7-segment display is covered in 12-4.

## Overview

- A 7-segment display draws digits with combinations of 7 long, thin light-emitting parts (segments), a–g.
  a is the top bar, b the upper right, c the lower right, d the bottom bar, e the lower left, f the upper left and g the middle bar
- The output of this exercise, `seg[6:0]`, is in the order `{g, f, e, d, c, b, a}`, and **1 means lit**.
  On a display whose common terminal is the cathode (GND side), a segment given 1 lights. A common-anode display lights the other way round, so use it with `~seg`
- The input is 4 bits, so there are 16 cases, 0–F. The table has 16 rows and leaves nothing out. `default` is also written, for the same reason as in 1-5
- The `seg7dec` of 12-4 uses only 0–9 of this exercise's table

## Logic diagram

Looked at one line at a time, the `case` table is a logic circuit with 4 inputs and 1 output.
Drawing all 7 lines with gates would be large, so only segment e, the one with the fewest terms, is drawn.
From column e of the 16-row table, the rows that are 1 were grouped into the sum of the following 4 products.

- d3·d2 (d3 and d2 both 1: C, D, E, F)
- d3·d1 (d3 and d1 both 1: A, B, E, F)
- inverse of d2 · inverse of d0 (0, 2, 8, A)
- d1 · inverse of d0 (2, 6, A, E)

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/circuit/08-seg7-decoder.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Gates of segment e
parts:
  d3: port 1,2
  d2: port 1,4
  d1: port 1,6
  d0: port 1,8
  N0: not 13,23
  N2: not 13,26
  T1: and 24,11
  T2: and 24,14
  T3: and 24,17
  T4: and 24,20
  O1: or 31,12
  O2: or 31,19
  O3: or 39,15
  e: port 45,15
wires:
  - 1,2 -- 4,2
  - 4,2 -- 4,14
  - 1,4 -- 6,4
  - 6,4 -- 6,26
  - 1,6 -- 8,6
  - 8,6 -- 8,20
  - 1,8 -- 10,8
  - 10,8 -- 10,23
  - 10,23 -- N0.in
  - 6,26 -- N2.in
  - N0.out -- 16,23
  - 16,23 -- 16,17
  - N2.out -- 18,26
  - 18,26 -- 18,17
  - 4,11 |- T1.a
  - 6,11 |- T1.b
  - 4,14 |- T2.a
  - 8,14 |- T2.b
  - 18,17 |- T3.a
  - 16,17 |- T3.b
  - 8,20 |- T4.a
  - 16,20 |- T4.b
  - T1.out -- 28,11
  - 28,11 |- O1.a
  - T2.out -- 28,14
  - 28,14 |- O1.b
  - T3.out -- 28,17
  - 28,17 |- O2.a
  - T4.out -- 28,20
  - 28,20 |- O2.b
  - O1.out -- 36,12
  - 36,12 |- O3.a
  - O2.out -- 36,19
  - 36,19 |- O3.b
  - O3.out -- 45,15
style:
  grid: off
  pitch: 0.8
```

</details>

- T1 is d3·d2, T2 is d3·d1, T3 is inverse of d2 · inverse of d0, T4 is d1 · inverse of d0. N2 and N0 are NOTs that invert d2 and d0
- Only the dots on the vertical lines are connections. A crossing without a dot only looks like overlapping lines and is not connected
- O1, O2 and O3 combine the 4 products with OR. The ORs have 2 inputs, so 3 of them are enough

## Verilog

The decoder itself, written as a `case` table.

```verilog
// seg7_decoder.v  turns a 4-bit number (0-F) into a 7-segment lighting pattern
module seg7_decoder (
    input  wire [3:0] d,
    output reg  [6:0] seg    // {g, f, e, d, c, b, a}. 1 = lit (common-cathode order)
);
    always @(*) begin
        case (d)
            4'h0:    seg = 7'b0111111;
            4'h1:    seg = 7'b0000110;
            4'h2:    seg = 7'b1011011;
            4'h3:    seg = 7'b1001111;
            4'h4:    seg = 7'b1100110;
            4'h5:    seg = 7'b1101101;
            4'h6:    seg = 7'b1111101;
            4'h7:    seg = 7'b0000111;
            4'h8:    seg = 7'b1111111;
            4'h9:    seg = 7'b1101111;
            4'hA:    seg = 7'b1110111;
            4'hB:    seg = 7'b1111100;
            4'hC:    seg = 7'b0111001;
            4'hD:    seg = 7'b1011110;
            4'hE:    seg = 7'b1111001;
            4'hF:    seg = 7'b1110001;
            default: seg = 7'b0000000;
        endcase
    end
endmodule
```

Segment e written as the gates of Fig. 1.

```verilog
// seg_e_gates.v  only segment e, written as the gates of Fig. 1
module seg_e_gates (
    input  wire [3:0] d,
    output wire       e
);
    wire nd2 = ~d[2];
    wire nd0 = ~d[0];
    wire t1  = d[3] & d[2];
    wire t2  = d[3] & d[1];
    wire t3  = nd2 & nd0;
    wire t4  = d[1] & nd0;
    assign e = (t1 | t2) | (t3 | t4);
endmodule
```

A box for comparison that puts the two side by side and makes `same` 1 if e agrees.

```verilog
// seg7_cmp.v  the case table and the gate version of e side by side; same is 1 if e agrees
module seg7_cmp (
    input  wire [3:0] d,
    output wire [6:0] seg,
    output wire       same
);
    wire e_gates;
    seg7_decoder u_dec (.d(d), .seg(seg));
    seg_e_gates  u_e   (.d(d), .e(e_gates));
    assign same = (seg[4] == e_gates);
endmodule
```

- `seg[4]` is e. It is the third from the left of `{g, f, e, d, c, b, a}`, number 4 counting from the right starting at 0
- `wire nd2 = ~d[2];` declares and assigns at the same time, the same as `wire nd2; assign nd2 = ~d[2];`

## Run it

```cpp
// tb_seg7_cmp.cpp
#include <cstdio>
#include "Vseg7_cmp.h"

int main() {
    Vseg7_cmp top;
    int bad = 0;
    std::printf("# d seg same\n");
    for (int d = 0; d < 16; d++) {
        top.d = d;
        top.eval();
        std::printf("%X %02x %d\n", top.d, top.seg, top.same);
        if (!top.same) bad++;
    }
    std::printf("inputs with same 0: %d\n", bad);
    return bad;
}
```

```bash
# bash on WSL2
verilator --lint-only -Wall --top-module seg7_cmp seg7_cmp.v seg7_decoder.v seg_e_gates.v
verilator -Wall --cc --exe --build --top-module seg7_cmp seg7_cmp.v seg7_decoder.v seg_e_gates.v tb_seg7_cmp.cpp
./obj_dir/Vseg7_cmp
```

The lint passed with no warnings. Giving the 16 cases in turn gave the following (`seg` in hexadecimal).

```text
# d seg same
0 3f 1
1 06 1
2 5b 1
3 4f 1
4 66 1
5 6d 1
6 7d 1
7 07 1
8 7f 1
9 6f 1
A 77 1
B 7c 1
C 39 1
D 5e 1
E 79 1
F 71 1
inputs with same 0: 0
```

## Instrument settings

This exercise is not built, so no instrument is used. Fig. 2 draws the result of the run in the same form as a logic analyzer screen.
It is not a measured waveform but a calculated figure made from the run, with each change of the input taken as 1 ms.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/logic/08-seg7-decoder.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 a to g as d goes 0 to F (Verilator run)
device: generic
window: 16ms
signals:
  d0: pattern 0101010101010101 bit 1ms
  d1: pattern 0011001100110011 bit 1ms
  d2: pattern 0000111100001111 bit 1ms
  d3: pattern 0000000011111111 bit 1ms
  a: pattern 1011011111101011 bit 1ms
  b: pattern 1111100111100100 bit 1ms
  c: pattern 1101111111110100 bit 1ms
  d: pattern 1011011011011110 bit 1ms
  e: pattern 1010001010111111 bit 1ms
  f: pattern 1000111011111011 bit 1ms
  g: pattern 0011111011110111 bit 1ms
buses:
  num: d3 d2 d1 d0 hex
  seg: g f e d c b a hex
```

</details>

## Values to check

A table that calculates the gates of Fig. 1 one row at a time for the 16 inputs. The rightmost "e (gates)" agrees in every row with "e (case)" taken from the `case` table.
t1–t4 are the outputs of T1–T4 in Fig. 1; if any one of them is 1, e is 1.

| d | d3 d2 d1 d0 | seg (g f e d c b a) | e (case) | t1 | t2 | t3 | t4 | e (gates) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | 0000 | 0111111 | 1 | 0 | 0 | 1 | 0 | 1 |
| 1 | 0001 | 0000110 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2 | 0010 | 1011011 | 1 | 0 | 0 | 1 | 1 | 1 |
| 3 | 0011 | 1001111 | 0 | 0 | 0 | 0 | 0 | 0 |
| 4 | 0100 | 1100110 | 0 | 0 | 0 | 0 | 0 | 0 |
| 5 | 0101 | 1101101 | 0 | 0 | 0 | 0 | 0 | 0 |
| 6 | 0110 | 1111101 | 1 | 0 | 0 | 0 | 1 | 1 |
| 7 | 0111 | 0000111 | 0 | 0 | 0 | 0 | 0 | 0 |
| 8 | 1000 | 1111111 | 1 | 0 | 0 | 1 | 0 | 1 |
| 9 | 1001 | 1101111 | 0 | 0 | 0 | 0 | 0 | 0 |
| A | 1010 | 1110111 | 1 | 0 | 1 | 1 | 1 | 1 |
| B | 1011 | 1111100 | 1 | 0 | 1 | 0 | 0 | 1 |
| C | 1100 | 0111001 | 1 | 1 | 0 | 0 | 0 | 1 |
| D | 1101 | 1011110 | 1 | 1 | 0 | 0 | 0 | 1 |
| E | 1110 | 1111001 | 1 | 1 | 1 | 0 | 1 | 1 |
| F | 1111 | 1110001 | 1 | 1 | 1 | 0 | 0 | 1 |

- Of the digits 0–9, e (the lower left bar) lights for 4 of them: 0, 2, 6 and 8. 1, 3, 4, 5, 7 and 9 have the lower left empty. This is just the shape of the digits
- 8 lights all 7 segments, `7'b1111111` (7f in hexadecimal); 1 is only b and c, `7'b0000110` (06)
- Of A–F, only b and d have lowercase shapes, because uppercase B and D are hard to tell from 8 and 0. This table follows that custom too
- e is 1 in 10 of the 16 cases. If counting column e of the table gives 10, nothing was copied wrongly

## Verification by simulation

The tools are Verilator 5.042 (the testbench of the text, `sim/08-seg7-decoder-tb.cpp`, built with `--cc --exe --build` and run) and Icarus Verilog 12.0. The circuit is in `sim/08-seg7-decoder.v`.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint | no warnings | no warnings (`--top-module seg7_cmp`) | Agrees |
| seg for the 16 cases (hexadecimal) | 3f 06 5b 4f 66 6d 7d 07 7f 6f 77 7c 39 5e 79 71 | the same | Agrees |
| inputs with same 0 | 0 | 0 | Agrees |
| pattern of Fig. 2 | 7 lines, a–g | matches the sequence read from each bit of seg | Agrees |
| t1–t4 and e (gates) in "Values to check" | 16-row table | matches the 16 rows calculated from the equations | Agrees |
| number of cases with e at 1 | 10 | 10 (0, 2, 6, 8, A–F) | Agrees |
| connections of Fig. 1 | T1 = d3·d2, T2 = d3·d1, T3 = ~d2·~d0, T4 = d1·~d0 | matches the netlist | Agrees |

The heading line of the result comes out as `# d seg same` (as shown in the text).

## Sources

Original work.

See also: [Seven-segment display (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/7セグメントディスプレイ)
