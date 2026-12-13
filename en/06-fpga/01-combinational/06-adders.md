---
book: fpga
chapter: 1
id: 1-6
title: Half adder and full adder
tier: 50
source: 自作
board: —
device: SIM
ja: 0da3c7629e7f43ba48d5ae5b85d117bf84c8ae01
---

# 1-6 Half adder and full adder

Binary addition is made with a circuit. Adding two single digits gives two outputs: the digit of the answer (the sum) and the carry passed to the next digit up.
A half adder made only of XOR and AND, and a full adder that stacks two of them and also takes the carry from the digit below, are written in Verilog.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).
The exercise that builds the same circuit with ICs such as the CD4070 is 10-3 of the circuits book.

## Overview

- As in 1 + 1 = 10 (binary), a single-digit addition gives "the sum of this digit" and "the carry to the next digit up".
  The sum is made with XOR, the carry with AND
- A **half adder** adds two inputs, a and b. It does not take a carry from the digit below (cin)
- A **full adder** adds three, a, b and cin. It uses two half adders and combines the two carries with OR.
  The two carries are never 1 at the same time, so they can be combined with OR
- The half adder is made a box (module) and called twice from the full adder. This uses the "calling a box" style seen in 1-2

## Logic diagram

Fig. 1 is the half adder.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/circuit/06-adders-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Half adder (sum is XOR, carry is AND)
parts:
  a: port 1,3
  b: port 1,11
  X1: xor 8,3
  A1: and 8,7
  sum: port 14,3
  carry: port 14,7
wires:
  - 1,3 -- 3,3
  - 3,3 -- 3,7
  - 3,3 |- X1.a
  - 3,7 |- A1.a
  - 1,11 -- 5,11
  - 5,11 -- 5,3
  - 5,3 |- X1.b
  - 5,11 |- A1.b
  - X1.out -- 14,3
  - A1.out -- 14,7
style:
  grid: off
  pitch: 1.2
```

</details>

Fig. 2 is the full adder. X1 and A1 are the first half adder (`u_ha1`), X2 and A2 the second (`u_ha2`), and O1 (OR) combines the two carries.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/circuit/06-adders-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Full adder, u_ha1 (X1 A1) + u_ha2 (X2 A2) + OR
parts:
  a: port 1,3
  b: port 1,11
  cin: port 1,17
  X1: xor 8,3
  A1: and 8,7
  X2: xor 20,3
  A2: and 20,11
  O1: or 28,7
  sum: port 34,3
  cout: port 34,7
wires:
  - 1,3 -- 3,3
  - 3,3 -- 3,7
  - 3,3 |- X1.a
  - 3,7 |- A1.a
  - 1,11 -- 5,11
  - 5,11 -- 5,3
  - 5,3 |- X1.b
  - 5,11 |- A1.b
  - X1.out -- 14,3
  - 14,3 |- X2.a
  - 14,3 -- 14,11
  - 14,11 |- A2.a
  - 1,17 -- 17,17
  - 17,17 -- 17,3
  - 17,3 |- X2.b
  - 17,11 |- A2.b
  - A1.out -- 25,7
  - 25,7 |- O1.a
  - A2.out -- 25,11
  - 25,11 |- O1.b
  - X2.out -- 34,3
  - O1.out -- 34,7
style:
  grid: off
  pitch: 1.2
```

</details>

- The sum of the first half adder (the output of X1) goes into a of the second half adder. This line branches to both X2 and A2
- The vertical line of cin and the horizontal line of the first carry (the output of A1) cross, but there is no dot, so they are not connected

## Verilog

```verilog
// half_adder.v
module half_adder (
    input  wire a,
    input  wire b,
    output wire sum,
    output wire carry
);
    assign sum   = a ^ b;
    assign carry = a & b;
endmodule
```

```verilog
// full_adder.v
module full_adder (
    input  wire a,
    input  wire b,
    input  wire cin,
    output wire sum,
    output wire cout
);
    wire s1, c1, c2;
    half_adder u_ha1 (.a(a),  .b(b),   .sum(s1),  .carry(c1));
    half_adder u_ha2 (.a(s1), .b(cin), .sum(sum), .carry(c2));
    assign cout = c1 | c2;
endmodule
```

- `half_adder` is called twice inside `full_adder`. The internal wires `s1`, `c1` and `c2` correspond to the lines of Fig. 2
- `cout = c1 | c2;` is O1 of Fig. 2

## Run it

```cpp
// tb_full_adder.cpp
#include <cstdio>
#include "Vfull_adder.h"

int main() {
    Vfull_adder top;
    std::printf("# a b cin sum cout\n");
    for (int i = 0; i < 8; i++) {
        top.a   = (i >> 2) & 1;
        top.b   = (i >> 1) & 1;
        top.cin = i & 1;
        top.eval();
        std::printf("%x %x %x %x %x\n", top.a, top.b, top.cin, top.sum, top.cout);
    }
    return 0;
}
```

```bash
# bash on WSL2
verilator --lint-only -Wall full_adder.v half_adder.v
verilator -Wall --cc --exe --build full_adder.v half_adder.v tb_full_adder.cpp
./obj_dir/Vfull_adder
```

Giving a, b, cin from 000 to 111 in turn gave the following.

```text
# a b cin sum cout
0 0 0 0 0
0 0 1 1 0
0 1 0 1 0
0 1 1 0 1
1 0 0 1 0
1 0 1 0 1
1 1 0 0 1
1 1 1 1 1
```

## Instrument settings

This exercise is not built, so no instrument is used. Fig. 3 draws the result of the run in the same form as a logic analyzer screen.
It is not a measured waveform but a calculated figure made from the run, with each change of the inputs taken as 1 ms.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/logic/06-adders.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 sum and cout for a b cin 000 to 111
device: generic
window: 8ms
signals:
  a: pattern 00001111 bit 1ms
  b: pattern 00110011 bit 1ms
  cin: pattern 01010101 bit 1ms
  sum: pattern 01101001 bit 1ms
  cout: pattern 00010111 bit 1ms
```

</details>

## Values to check

| a | b | cin | sum | cout | In decimal |
| --- | --- | --- | --- | --- | --- |
| 0 | 0 | 0 | 0 | 0 | 0 |
| 0 | 0 | 1 | 1 | 0 | 1 |
| 0 | 1 | 0 | 1 | 0 | 1 |
| 0 | 1 | 1 | 0 | 1 | 2 |
| 1 | 0 | 0 | 1 | 0 | 1 |
| 1 | 0 | 1 | 0 | 1 | 2 |
| 1 | 1 | 0 | 0 | 1 | 2 |
| 1 | 1 | 1 | 1 | 1 | 3 |

- Read cout as the twos place and sum as the ones place, and you get the answer of a + b + cin (the last column)
- Only in the last row (a = b = cin = 1) are sum and cout both 1. 1 + 1 + 1 = 3 (11 in binary); this row can be made only by a full adder, which can add cin
- The 8 lines of the run are the same as this table

## Verification by simulation

The tools are Verilator 5.042 (the testbench of the text, `sim/06-adders-tb.cpp`, built with `--cc --exe --build` and run) and Icarus Verilog 12.0. The circuit is in `sim/06-adders.v`. `sim/06-adders-tb.v` checks `{cout, sum} == a + b + cin` for the 8 combinations.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint | no warnings | no warnings | Agrees |
| 8 rows of the truth table | sum = 01101001, cout = 00010111 | the same, 8/8 agree with a + b + cin | Agrees |
| pattern of Fig. 3 | sum 01101001, cout 00010111 | matches the run | Agrees |
| connections of Figs. 1 and 2 | half adder = XOR and AND, full adder = 2 half adders and OR | matches the netlist | Agrees |

The heading line of the result comes out as `# a b cin sum cout`, so a `#` was added to the output shown in the text.

## Sources

Original work. The idea of the circuit follows 10-3 of the circuits book (half adder and full adder).

See also: [Adder (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/加算器)
