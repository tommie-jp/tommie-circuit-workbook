---
book: fpga
chapter: 1
id: 1-7
title: 4-bit adder — four full adders in a row compared with the + operator
tier: 50
source: 自作
board: —
device: SIM
ja: 45f79ffce49a2319f2806953e758a5ca3c734d61
---

# 1-7 4-bit adder — four full adders in a row compared with the + operator

An adder that adds two 4-bit numbers is written in two ways. One puts four full adders of 1-6 in a row and connects the carries (a ripple adder);
the other leaves it to the `+` operator. The same inputs go into both, and the outputs are compared.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).
The exhaustive test that compares all inputs is done in 3-4.

## Overview

- A **ripple adder** connects the carry (cout) of the full adder of a lower digit to the carry input (cin) of the full adder of the next digit up.
  The carry travels from the bottom to the top in turn like a ripple, hence the name
- The `+` operator writes the addition in one line. The tool that turns Verilog into FPGA parts (the synthesis tool) chooses a suitable adder circuit
- The sum of two 4-bit numbers is 5 bits (15 + 15 + 1 = 31). The fifth bit is cout

## Logic diagram

Fig. 1 is the block diagram of four full adders (1-6) in a row. The inside of each block is the same as Fig. 2 of 1-6.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/plantuml/07-adder4.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "u_fa0 (full_adder)\na[0] + b[0] + cin\n→ sum[0]" as FA0 #E8F0FE
rectangle "u_fa1 (full_adder)\na[1] + b[1] + c1\n→ sum[1]" as FA1 #E8F0FE
rectangle "u_fa2 (full_adder)\na[2] + b[2] + c2\n→ sum[2]" as FA2 #E8F0FE
rectangle "u_fa3 (full_adder)\na[3] + b[3] + c3\n→ sum[3]" as FA3 #E8F0FE

rectangle "cin" as CIN #FFF8E1
rectangle "cout" as COUT #FFF8E1

CIN --> FA0
FA0 --> FA1 : c1
FA1 --> FA2 : c2
FA2 --> FA3 : c3
FA3 --> COUT
@enduml
```

</details>

- The carry lines (c1, c2, c3) pass one by one from left (lower digit) to right (upper digit)
- The answer of an upper digit is not settled until the carry of the lower digit is decided. With more digits there are as many more stages to wait for (this comparison is covered in 1-15)

## Verilog

The full adder `full_adder` and the half adder `half_adder` are those of 1-6 as they are. First the ripple adder.

```verilog
// adder4_ripple.v  (full_adder and half_adder are those of 1-6)
module adder4_ripple (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output wire [3:0] sum,
    output wire       cout
);
    wire c1, c2, c3;
    full_adder u_fa0 (.a(a[0]), .b(b[0]), .cin(cin), .sum(sum[0]), .cout(c1));
    full_adder u_fa1 (.a(a[1]), .b(b[1]), .cin(c1),  .sum(sum[1]), .cout(c2));
    full_adder u_fa2 (.a(a[2]), .b(b[2]), .cin(c2),  .sum(sum[2]), .cout(c3));
    full_adder u_fa3 (.a(a[3]), .b(b[3]), .cin(c3),  .sum(sum[3]), .cout(cout));
endmodule
```

Next the adder written with `+`.

```verilog
// adder4_plus.v
module adder4_plus (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output wire [3:0] sum,
    output wire       cout
);
    wire [4:0] total = {1'b0, a} + {1'b0, b} + {4'b0, cin};   // widen to 5 bits and add
    assign {cout, sum} = total;
endmodule
```

Last, a box for comparison that puts the same inputs into both and makes `same` 1 if the answers agree.

```verilog
// adder4_cmp.v  same inputs into the 2 adders; same tells whether the outputs agree
module adder4_cmp (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output wire [3:0] sum,
    output wire       cout,
    output wire       same
);
    wire [3:0] sum_p;
    wire       cout_p;
    adder4_ripple u_ripple (.a(a), .b(b), .cin(cin), .sum(sum),   .cout(cout));
    adder4_plus   u_plus   (.a(a), .b(b), .cin(cin), .sum(sum_p), .cout(cout_p));
    assign same = ({cout, sum} == {cout_p, sum_p});
endmodule
```

- In `adder4_plus.v`, `1'b0` is concatenated in front of `a` and `b`, and `4'b0` in front of `cin`, to make all three 5 bits wide.
  Written without this as `assign {cout, sum} = a + b + cin;`, the Verilator lint warned about the width mismatch (the warning that actually came out)

```text
%Warning-WIDTHEXPAND: adder4_plus.v:9:32: Operator ADD expects 5 bits on the RHS, but RHS's VARREF 'cin' generates 1 bits.
                                        : ... note: In instance 'adder4_cmp.u_plus'
    9 |     assign {cout, sum} = a + b + cin;    
      |                                ^
                      ... For warning description see https://verilator.org/warn/WIDTHEXPAND?v=5.042
                      ... Use "/* verilator lint_off WIDTHEXPAND */" and lint_on around source to disable this message.
```

- `==` in `same` is the comparison operator that outputs 1 when the two sides are equal
- `{cout, sum}` is a 5-bit concatenation, the style seen in 1-3

## Run it

```cpp
// tb_adder4_cmp.cpp
#include <cstdio>
#include "Vadder4_cmp.h"

int main() {
    Vadder4_cmp top;
    // 5 combinations of {a, b, cin} (trying all inputs is in 3-4)
    const int a_list[]   = {5, 9, 9, 7, 15};
    const int b_list[]   = {3, 1, 9, 1, 15};
    const int cin_list[] = {0, 0, 0, 1, 1};
    std::printf("# a b cin sum cout same\n");
    for (int i = 0; i < 5; i++) {
        top.a = a_list[i];
        top.b = b_list[i];
        top.cin = cin_list[i];
        top.eval();
        std::printf("%x %x %x %x %x %x\n", top.a, top.b, top.cin, top.sum, top.cout, top.same);
    }
    return 0;
}
```

```bash
# bash on WSL2
verilator --lint-only -Wall adder4_cmp.v adder4_ripple.v adder4_plus.v full_adder.v half_adder.v
verilator -Wall --cc --exe --build adder4_cmp.v adder4_ripple.v adder4_plus.v full_adder.v half_adder.v tb_adder4_cmp.cpp
./obj_dir/Vadder4_cmp
```

The results of the 5 additions (in hexadecimal) were as follows. `sum` is the output of the ripple adder.

```text
# a b cin sum cout same
5 3 0 8 0 1
9 1 0 a 0 1
9 9 0 2 1 1
7 1 1 9 0 1
f f 1 f 1 1
```

## Instrument settings

This exercise is not built, so no instrument is used. Fig. 2 draws the result of the run in the same form as a logic analyzer screen.
It is not a measured waveform but a calculated figure made from the run, with each change of the inputs taken as 1 ms.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/logic/07-adder4.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Five additions (same is 1 if + agrees)
device: generic
window: 5ms
signals:
  a0: pattern 11111 bit 1ms
  a1: pattern 00011 bit 1ms
  a2: pattern 10011 bit 1ms
  a3: pattern 01101 bit 1ms
  b0: pattern 11111 bit 1ms
  b1: pattern 10001 bit 1ms
  b2: pattern 00001 bit 1ms
  b3: pattern 00101 bit 1ms
  cin: pattern 00011 bit 1ms
  sum0: pattern 00011 bit 1ms
  sum1: pattern 01101 bit 1ms
  sum2: pattern 00001 bit 1ms
  sum3: pattern 11011 bit 1ms
  cout: pattern 00101 bit 1ms
  same: pattern 11111 bit 1ms
buses:
  a: a3 a2 a1 a0 hex
  b: b3 b2 b1 b0 hex
  sum: sum3 sum2 sum1 sum0 hex
```

</details>

## Values to check

| a | b | cin | Answer (decimal) | sum | cout | same |
| --- | --- | --- | --- | --- | --- | --- |
| 0x5 | 0x3 | 0 | 8 | 0x8 | 0 | 1 |
| 0x9 | 0x1 | 0 | 10 | 0xA | 0 | 1 |
| 0x9 | 0x9 | 0 | 18 | 0x2 | 1 | 1 |
| 0x7 | 0x1 | 1 | 9 | 0x9 | 0 | 1 |
| 0xF | 0xF | 1 | 31 | 0xF | 1 | 1 |

- 9 + 9 = 18 in the third row does not fit in 4 bits (0–15). 18 − 16 = 2 remains in sum, and the overflowing 16 comes out on cout
- The last row is 31, the two 4-bit maximums plus cin; sum is 0xF and cout is 1 (16 + 15 = 31)
- `same` is 1 in all 5 rows, so the answers of the ripple adder and `+` agree. Only 5 combinations were tried, so "always the same" cannot be said yet. 3-4 tries all 512

## Verification by simulation

The tools are Verilator 5.042 (the testbench of the text, `sim/07-adder4-tb.cpp`, built with `--cc --exe --build` and run) and Icarus Verilog 12.0. The circuit is in `sim/07-adder4.v`.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint | no warnings | no warnings | Agrees |
| sum and cout for the 5 combinations (hexadecimal) | 8/0, a/0, 2/1, 9/0, f/1 | the same | Agrees |
| same | 1 in all 5 rows | 1 in all 5 rows | Agrees |
| pattern of Fig. 2 | 15 lines, a, b, cin, sum, cout, same | matches the calculated sequence | Agrees |
| warning when written without matching widths | `WIDTHEXPAND` (cin is 1 bit) | the same warning came out for a separate module written as `a + b + cin` | Agrees |

The exhaustive check (512 combinations) is done in exercise 3-4. The heading line of the result comes out as `# a b cin sum cout same`, so a `#` was added to the output shown in the text.

## Sources

Original work.

See also: [Adder (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/加算器), [Verilog (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Verilog)
