---
book: fpga
chapter: 1
id: 1-11
title: Signed numbers — two's complement and signed
tier: 100
source: 自作
board: —
device: SIM
ja: c1e5ce7bd20c915f8c23b8a7ca491d5fd80dbf36
---

# 1-11 Signed numbers — two's complement and signed

See how negative numbers are written in bits (two's complement) and what Verilog's `signed` does.
The same 4 bits `1011` read as an unsigned number are 11, and read as a signed number are −5.
The bits are the same; only the reading differs. Check where the reading matters with three operations: comparison, widening and right shift.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only on the PC (`device: SIM`).

## Overview

- **Two's complement** reads the number with only the weight of the most significant bit made negative. The weights of 4 bits are 8, 4, 2, 1 unsigned, and −8, 4, 2, 1 signed

| Bit | b3 | b2 | b1 | b0 | Reading |
| --- | --- | --- | --- | --- | --- |
| unsigned weight | 8 | 4 | 2 | 1 | 0 to 15 |
| signed weight | −8 | 4 | 2 | 1 | −8 to 7 |
| example `1011` (unsigned) | 8 | 0 | 2 | 1 | 11 |
| example `1011` (signed) | −8 | 0 | 2 | 1 | −5 |

- If the most significant bit is 1, the number is negative. This bit is called the **sign bit**
- To negate a number, invert all bits and add 1. 5 (`0101`) → inverted `1010` → +1 gives `1011` (−5)
- **Negating −8 leaves −8**. 4 bits cannot hold +8: inverting `1000` and adding 1 gives `1000` again. The result has overflowed
- In Verilog, a signal declared with `signed`, as in `wire signed [3:0] sa;`, is treated as a signed number. Without it, the signal is unsigned
- Adding `signed` does not change the bit pattern. Only the handling in comparison, widening and right shift changes

## Logic diagram

To widen a signed number (4 bits to 8 bits), add **copies of the sign bit** on top. Adding zeros changes the value of a negative number.
Fig. 1 puts side by side the two ways of widening `1011` (−5 signed, 11 unsigned) to 8 bits.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/plantuml/11-signed.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "a[3:0] = 1011\nunsigned 11\nsigned -5" as A #FFF8E1
rectangle "add four zeros on top\n{4'b0000, a}\nresult 0000 1011" as Z #E8F0FE
rectangle "add four a[3] on top\n{{4{a[3]}}, a}\nresult 1111 1011" as S #E8F0FE
rectangle "unsigned 11\n(read as signed: 11)" as ZR #E6F4EA
rectangle "signed -5\n(read as unsigned: 251)" as SR #E6F4EA

A --> Z
A --> S
Z --> ZR
S --> SR
@enduml
```

</details>

- The 8 bits with zeros added stay 11. The 8 bits with the sign bit added stay −5 when read as signed
- Widening a signed number is `{{4{a[3]}}, a}`. `{4{a[3]}}` writes `a[3]` four times in a row, an application of the concatenation of 1-3

## Verilog

```verilog
// signed_demo.v  read the same 4 bits as unsigned and as signed, and compare
module signed_demo (
    input  wire [3:0] a,
    input  wire [3:0] b,
    output wire       lt_u,        // a < b, unsigned
    output wire       lt_s,        // a < b, signed
    output wire [7:0] ext_zero,    // widen to 8 bits by adding zeros on top
    output wire [7:0] ext_sign,    // widen to 8 bits by adding the sign bit on top
    output wire [3:0] neg,         // -a (invert and add 1)
    output wire [3:0] lsr,         // logical right shift (0 enters at the top)
    output wire [3:0] asr,         // arithmetic right shift (the sign bit enters at the top)
    output wire       same         // 1 when invert + 1 agrees with unary minus
);
    wire signed [3:0] sa = a;
    wire signed [3:0] sb = b;

    assign lt_u     = (a < b);
    assign lt_s     = (sa < sb);
    assign ext_zero = {4'b0000, a};
    assign ext_sign = {{4{a[3]}}, a};
    assign neg      = ~a + 4'd1;
    assign lsr      = a >> 1;
    assign asr      = sa >>> 1;

    wire [3:0] neg_op = -sa;
    assign same = (neg == neg_op);
endmodule
```

- `sa` and `sb` are just wires that put the `signed` tag on **the same bits** as `a` and `b`. Only the comparison `lt_s` is done as signed
- `>>` is a logical right shift: 0 enters at the top. `>>>` is an arithmetic right shift: on a `signed` signal the sign bit enters at the top. Using `>>>` on an unsigned signal still puts 0 at the top
- `ext_sign` can also be obtained by widening a signed signal through assignment (`wire signed [7:0] se = sa;`). Verilator's `-Wall`, however, warns about this implicit widening (the warning that actually appeared):

```text
%Warning-WIDTHEXPAND: signed_demo.v:14:26: Operator ASSIGNW expects 8 bits on the Assign RHS, but Assign RHS's VARREF 'sa' generates 4 bits.
```

- In this exercise the width and the contents of the widening are written out explicitly as `{{4{a[3]}}, a}`, so they can be seen. The lint also passes with no warnings
- In an expression that mixes signed and unsigned, **if even one operand is unsigned, the whole expression is computed as unsigned**. Here both `sa` and `sb` are `signed`, so `lt_s` compares as signed

## Run it

```cpp
// tb_signed_demo.cpp
#include <cstdio>
#include "Vsigned_demo.h"

static int as_signed4(int v) { return v >= 8 ? v - 16 : v; }

int main() {
    Vsigned_demo top;
    int bad = 0;
    std::printf("# a unsigned signed ext_zero ext_sign neg signed lsr asr same\n");
    for (int a = 0; a < 16; a++) {
        top.a = a;
        top.b = 0;
        top.eval();
        std::printf("%x %2d %3d %02x %02x %x %3d %x %x %d\n", a, a, as_signed4(a),
                    top.ext_zero, top.ext_sign, top.neg, as_signed4(top.neg),
                    top.lsr, top.asr, top.same);
        if (!top.same) bad++;
        if (as_signed4(top.ext_sign & 0xF) != as_signed4(a)) bad++;
        if (as_signed4(top.asr) != (as_signed4(a) >> 1)) bad++;
    }
    std::printf("# a b lt_u lt_s\n");
    const int a_list[] = {3, 7, 15, 8, 12};
    const int b_list[] = {5, 15, 1, 7, 12};
    for (int i = 0; i < 5; i++) {
        top.a = a_list[i];
        top.b = b_list[i];
        top.eval();
        std::printf("%x %x %d %d\n", top.a, top.b, top.lt_u, top.lt_s);
    }
    std::printf("mismatches: %d\n", bad);
    return bad;
}
```

```bash
# bash on WSL2
verilator --lint-only -Wall signed_demo.v
verilator -Wall --cc --exe --build signed_demo.v tb_signed_demo.cpp
./obj_dir/Vsigned_demo
```

The lint passed with no warnings. The run gave the following (the a column is hexadecimal, the next two columns decimal).

```text
# a unsigned signed ext_zero ext_sign neg signed lsr asr same
0  0   0 00 00 0   0 0 0 1
1  1   1 01 01 f  -1 0 0 1
2  2   2 02 02 e  -2 1 1 1
3  3   3 03 03 d  -3 1 1 1
4  4   4 04 04 c  -4 2 2 1
5  5   5 05 05 b  -5 2 2 1
6  6   6 06 06 a  -6 3 3 1
7  7   7 07 07 9  -7 3 3 1
8  8  -8 08 f8 8  -8 4 c 1
9  9  -7 09 f9 7   7 4 c 1
a 10  -6 0a fa 6   6 5 d 1
b 11  -5 0b fb 5   5 5 d 1
c 12  -4 0c fc 4   4 6 e 1
d 13  -3 0d fd 3   3 6 e 1
e 14  -2 0e fe 2   2 7 f 1
f 15  -1 0f ff 1   1 7 f 1
# a b lt_u lt_s
3 5 1 1
7 f 1 0
f 1 0 1
8 7 0 1
c c 0 0
mismatches: 0
```

## Instrument settings

This exercise is not built, so no instrument is used. Fig. 2 draws the run results in the same form as a logic analyzer screen.
It is not a waveform measured on hardware but a computed figure made from the run results: each step of a from 0 to F is taken as 1 ms.
The bus `a` is read as signed (`sint`), and so is `neg`.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/logic/11-signed.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 a and neg for a 0 to F (signed, computed)
device: generic
window: 16ms
signals:
  a0: pattern 0101010101010101 bit 1ms
  a1: pattern 0011001100110011 bit 1ms
  a2: pattern 0000111100001111 bit 1ms
  a3: pattern 0000000011111111 bit 1ms
  n0: pattern 0101010101010101 bit 1ms
  n1: pattern 0110011001100110 bit 1ms
  n2: pattern 0111100001111000 bit 1ms
  n3: pattern 0111111110000000 bit 1ms
buses:
  a: a3 a2 a1 a0 sint
  neg: n3 n2 n1 n0 sint
```

</details>

## Values to check

| a (binary) | Unsigned | Signed | neg (binary) | neg (signed) |
| --- | --- | --- | --- | --- |
| 0000 | 0 | 0 | 0000 | 0 |
| 0001 | 1 | 1 | 1111 | −1 |
| 0111 | 7 | 7 | 1001 | −7 |
| 1000 | 8 | −8 | 1000 | −8 |
| 1011 | 11 | −5 | 0101 | 5 |
| 1111 | 15 | −1 | 0001 | 1 |

- The neg of `a = 1000` is `1000`, which stays −8 as signed. 4 bits cannot hold +8
- Comparison gives different answers unsigned and signed. It was checked with the following 5 cases

| a | b | Unsigned a < b | Signed a < b | Signed values |
| --- | --- | --- | --- | --- |
| 0x3 | 0x5 | 1 | 1 | 3 < 5 |
| 0x7 | 0xF | 1 | 0 | 7 < −1 is false |
| 0xF | 0x1 | 0 | 1 | −1 < 1 is true |
| 0x8 | 0x7 | 0 | 1 | −8 < 7 is true |
| 0xC | 0xC | 0 | 0 | equal |

- If the most significant bits are the same (both 0 or both 1), the comparison gives the same answer unsigned and signed. 0x3 and 0x5 are such a case
- If the most significant bits differ, the answer is reversed. Unsigned 15 (0xF) is a large number; signed −1 is a small one
- For the right shift at `a = 8` (`1000`), the logical shift (`lsr`) gives 4 (`0100`) and the arithmetic shift (`asr`) gives c (`1100` = −4). Signed −8 divided by 2 is −4, which agrees with the arithmetic shift
- To divide a negative number by a right shift, use the arithmetic shift. The logical shift turns the sign bit into 0 and the number becomes positive

## Verification by simulation

The tools are Verilator 5.042 (the testbench of the text, `sim/11-signed-tb.cpp`, built and run with `--cc --exe --build`) and Icarus Verilog 12.0. The circuit is in `sim/11-signed.v`.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint | no warnings | no warnings | Agrees |
| table of 16 cases (ext_zero, ext_sign, neg, lsr, asr, same) | run results in the text | output matches the block in the text exactly | Agrees |
| 5 comparisons | lt_u = 1, 1, 0, 0, 0; lt_s = 1, 0, 1, 1, 0 | same | Agrees |
| mismatches | 0 | 0 | Agrees |
| patterns of Fig. 2 | n0–n3 | match the sequence of `-a` computed in 4 bits | Agrees |
| warning for `wire signed [7:0] se = sa;` | `WIDTHEXPAND` | `WIDTHEXPAND` appeared (`VARHIDDEN` also appears when names clash) | Agrees |

## Sources

Original work.

See also: [Two's complement (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/2の補数), [Verilog (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Verilog)
