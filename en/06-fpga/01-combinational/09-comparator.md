---
book: fpga
chapter: 1
id: 1-9
title: Comparator — equality and magnitude
tier: 100
source: 自作
board: —
device: SIM
ja: fb2029cd6ea190656f2ebfe71a39ec879df29a51
---

# 1-9 Comparator — equality and magnitude

A circuit that compares two numbers a and b and outputs three signals, "equal", "a is greater" and "a is less", is written.
First a 1-bit comparator is drawn with gates, and four of them in a row make 4 bits.
The same 4 bits are also written with the comparison operators `==` `>` `<`, and the answers are checked to agree for all 256 inputs.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).

## Overview

- The comparator has 3 outputs (`eq` `gt` `lt`). **For any input, exactly one of the 3 is 1**
- For 1 bit, equal is XNOR (the inverse of exclusive OR). a is greater only when "a is 1 and b is 0", and a is less only when "a is 0 and b is 1"
- The magnitude of several bits is **looked at from the top digit down**. If a top digit differs, that decides it. Only while the upper digits are equal does the next digit down count
- Verilog's `==` `>` `<` compare as **unsigned numbers** by default. How signed numbers are compared is covered in 1-11

## Logic diagram

Fig. 1 is the 1-bit comparator. X1 is equality (XNOR), G1 is a > b and L1 is a < b.
Nb and Na are NOTs that invert one input of each AND.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/circuit/09-comparator.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Smallest form of a comparator (1 bit)
parts:
  a: port 1,2
  b: port 1,4
  X1: xnor 14,8
  Nb: not 9,15
  G1: and 17,13
  Na: not 9,17
  L1: and 17,19
  eq: port 25,8
  gt: port 25,13
  lt: port 25,19
wires:
  - 1,2 -- 4,2
  - 4,2 -- 4,17
  - 1,4 -- 6,4
  - 6,4 -- 6,19
  - 4,8 |- X1.a
  - 6,8 |- X1.b
  - 4,13 |- G1.a
  - 6,15 -- Nb.in
  - Nb.out -- 13,15
  - 13,15 |- G1.b
  - 4,17 -- Na.in
  - Na.out -- 13,17
  - 13,17 |- L1.a
  - 6,19 |- L1.b
  - X1.out -- 25,8
  - G1.out -- 25,13
  - L1.out -- 25,19
style:
  grid: off
  pitch: 0.8
```

</details>

- The vertical lines of a and b branch only at the dots. A crossing without a dot is not connected
- For inputs (0, 0) and (1, 1) only X1 is 1. For (1, 0) only G1 is 1, for (0, 1) only L1

Fig. 2 is the block diagram of the 4-bit comparator made of four of these in a row.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/plantuml/09-comparator.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "u3 (cmp1)\na[3] and b[3]\n→ e[3] g[3] l[3]" as C3 #E8F0FE
rectangle "u2 (cmp1)\na[2] and b[2]\n→ e[2] g[2] l[2]" as C2 #E8F0FE
rectangle "u1 (cmp1)\na[1] and b[1]\n→ e[1] g[1] l[1]" as C1 #E8F0FE
rectangle "u0 (cmp1)\na[0] and b[0]\n→ e[0] g[0] l[0]" as C0 #E8F0FE
rectangle "decide from the top digit down\neq = e3·e2·e1·e0\ngt = g3 + e3·g2 + e3·e2·g1 + e3·e2·e1·g0\nlt has the same form using l" as OUT #E6F4EA

C3 --> OUT
C2 --> OUT
C1 --> OUT
C0 --> OUT
@enduml
```

</details>

- The equation for gt continues downward: "if g3 is 1, a is greater. Otherwise, if e3 is 1 (the top digits are equal) and g2 is 1, it is greater", and so on
- When a top digit differs, e3 is 0, so the lower terms are 0 whatever the e and g of the lower digits are

## Verilog

The 1-bit comparator (Fig. 1).

```verilog
// cmp1.v  1-bit comparator
module cmp1 (
    input  wire a,
    input  wire b,
    output wire eq,    // a == b
    output wire gt,    // a > b
    output wire lt     // a < b
);
    assign eq = ~(a ^ b);
    assign gt = a & ~b;
    assign lt = ~a & b;
endmodule
```

The 4-bit comparator made of four of them in a row (Fig. 2).

```verilog
// cmp4_bits.v  4-bit comparator from four 1-bit comparators, deciding from the top digit down
module cmp4_bits (
    input  wire [3:0] a,
    input  wire [3:0] b,
    output wire       eq,
    output wire       gt,
    output wire       lt
);
    wire [3:0] e;
    wire [3:0] g;
    wire [3:0] l;
    cmp1 u3 (.a(a[3]), .b(b[3]), .eq(e[3]), .gt(g[3]), .lt(l[3]));
    cmp1 u2 (.a(a[2]), .b(b[2]), .eq(e[2]), .gt(g[2]), .lt(l[2]));
    cmp1 u1 (.a(a[1]), .b(b[1]), .eq(e[1]), .gt(g[1]), .lt(l[1]));
    cmp1 u0 (.a(a[0]), .b(b[0]), .eq(e[0]), .gt(g[0]), .lt(l[0]));

    assign eq = e[3] & e[2] & e[1] & e[0];
    // the magnitude of a lower digit counts only while the upper digits are equal
    assign gt = g[3] | (e[3] & g[2]) | (e[3] & e[2] & g[1]) | (e[3] & e[2] & e[1] & g[0]);
    assign lt = l[3] | (e[3] & l[2]) | (e[3] & e[2] & l[1]) | (e[3] & e[2] & e[1] & l[0]);
endmodule
```

The 4-bit comparator written with comparison operators.

```verilog
// cmp4_op.v  4-bit comparator written with comparison operators
module cmp4_op (
    input  wire [3:0] a,
    input  wire [3:0] b,
    output wire       eq,
    output wire       gt,
    output wire       lt
);
    assign eq = (a == b);
    assign gt = (a >  b);
    assign lt = (a <  b);
endmodule
```

A box for comparison that puts the two side by side and makes `same` 1 if all 3 outputs agree.

```verilog
// cmp4_cmp.v  same inputs into the 2 comparators; same is 1 if all 3 outputs agree
module cmp4_cmp (
    input  wire [3:0] a,
    input  wire [3:0] b,
    output wire       eq,
    output wire       gt,
    output wire       lt,
    output wire       same
);
    wire eq_p;
    wire gt_p;
    wire lt_p;
    cmp4_bits u_bits (.a(a), .b(b), .eq(eq),   .gt(gt),   .lt(lt));
    cmp4_op   u_op   (.a(a), .b(b), .eq(eq_p), .gt(gt_p), .lt(lt_p));
    assign same = ({eq, gt, lt} == {eq_p, gt_p, lt_p});
endmodule
```

- The version written with operators takes 3 lines. The version built bit by bit is there to show how the circuits of Figs. 1 and 2 work
- In real designs, using `==` `>` `<` is the usual way. The synthesis tool chooses a comparison circuit that suits the FPGA used

## Run it

```cpp
// tb_cmp4_cmp.cpp
#include <cstdio>
#include "Vcmp4_cmp.h"

int main() {
    Vcmp4_cmp top;
    // first, 6 cases to look at
    const int a_list[] = {5, 5, 3, 8, 7, 15};
    const int b_list[] = {5, 3, 9, 7, 8, 0};
    std::printf("# a b eq gt lt same\n");
    for (int i = 0; i < 6; i++) {
        top.a = a_list[i];
        top.b = b_list[i];
        top.eval();
        std::printf("%x %x %d %d %d %d\n", top.a, top.b, top.eq, top.gt, top.lt, top.same);
    }
    // next, compare all 256 cases
    int bad = 0;
    int ones = 0;
    for (int a = 0; a < 16; a++) {
        for (int b = 0; b < 16; b++) {
            top.a = a;
            top.b = b;
            top.eval();
            if (!top.same) bad++;
            if (top.eq + top.gt + top.lt != 1) bad++;   // exactly one of the 3 is 1
            if (top.eq != (a == b) || top.gt != (a > b) || top.lt != (a < b)) bad++;
            ones++;
        }
    }
    std::printf("%d cases tried, %d mismatches\n", ones, bad);
    return bad;
}
```

```bash
# bash on WSL2
verilator --lint-only -Wall --top-module cmp4_cmp cmp4_cmp.v cmp4_bits.v cmp4_op.v cmp1.v
verilator -Wall --cc --exe --build --top-module cmp4_cmp cmp4_cmp.v cmp4_bits.v cmp4_op.v cmp1.v tb_cmp4_cmp.cpp
./obj_dir/Vcmp4_cmp
```

The lint passed with no warnings. The result of the run (a and b in hexadecimal) was as follows.

```text
# a b eq gt lt same
5 5 1 0 0 1
5 3 0 1 0 1
3 9 0 0 1 1
8 7 0 1 0 1
7 8 0 0 1 1
f 0 0 1 0 1
256 cases tried, 0 mismatches
```

## Instrument settings

This exercise is not built, so no instrument is used. Fig. 3 draws the 6 cases of the run in the same form as a logic analyzer screen.
It is not a measured waveform but a calculated figure made from the run, with each change of the inputs taken as 1 ms.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/logic/09-comparator.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 Six comparisons (from the Verilator run)
device: generic
window: 6ms
signals:
  a0: pattern 111011 bit 1ms
  a1: pattern 001011 bit 1ms
  a2: pattern 110011 bit 1ms
  a3: pattern 000101 bit 1ms
  b0: pattern 111100 bit 1ms
  b1: pattern 010100 bit 1ms
  b2: pattern 100100 bit 1ms
  b3: pattern 001010 bit 1ms
  eq: pattern 100000 bit 1ms
  gt: pattern 010101 bit 1ms
  lt: pattern 001010 bit 1ms
buses:
  a: a3 a2 a1 a0 hex
  b: b3 b2 b1 b0 hex
```

</details>

## Values to check

| a | b | eq | gt | lt | Reason |
| --- | --- | --- | --- | --- | --- |
| 0x5 | 0x5 | 1 | 0 | 0 | all 4 digits are equal |
| 0x5 | 0x3 | 0 | 1 | 0 | the top digits (a[3], b[3]) are equal. a[2] is 1 and b[2] is 0, so a is greater |
| 0x3 | 0x9 | 0 | 0 | 1 | the top bit a[3] is 0 and b[3] is 1, which decides it |
| 0x8 | 0x7 | 0 | 1 | 0 | decided by the top bit alone. The lower 3 digits are greater in b, but they are not looked at |
| 0x7 | 0x8 | 0 | 0 | 1 | a and b of the row above swapped. gt and lt swap too |
| 0xF | 0x0 | 0 | 1 | 0 | maximum and minimum |

- In every row exactly one of eq, gt and lt is 1
- Rows 4 (8 and 7) and 5 (7 and 8) show that even when all the lower 3 digits of the 4 bits differ, the top bit decides the magnitude. They are 1000 and 0111 in binary
- Only 6 cases are shown, but the `same` column was checked for all 256 cases, with 0 mismatches. The exhaustive style of testing was covered in 3-4

## Verification by simulation

The tools are Verilator 5.042 (the testbench of the text, `sim/09-comparator-tb.cpp`, built with `--cc --exe --build` and run) and Icarus Verilog 12.0. The circuit is in `sim/09-comparator.v`.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint | no warnings | no warnings (`--top-module cmp4_cmp`) | Agrees |
| eq, gt, lt for the 6 cases | 100, 010, 001, 010, 001, 010 | the same | Agrees |
| mismatches over 256 cases | 0 | 0 (checking same, exactly one of the 3 at 1, and agreement with the operators) | Agrees |
| pattern of Fig. 3 | a, b, eq, gt, lt | matches the calculated sequence | Agrees |
| connections of Fig. 1 | eq = XNOR, gt = a·~b, lt = ~a·b | matches the netlist | Agrees |

The heading line of the result comes out as `# a b eq gt lt same` (as shown in the text).

## Sources

Original work.

See also: [Digital comparator (Wikipedia)](https://en.wikipedia.org/wiki/Digital_comparator), [Verilog (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Verilog)
