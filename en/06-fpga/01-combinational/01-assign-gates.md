---
book: fpga
chapter: 1
id: 1-1
title: AND, OR and NOT with assign — the logic diagram beside the Verilog
tier: 50
source: 自作
board: —
device: SIM
ja: a34d72f55fad51b4dfb8f8e0cd7be91ebb90625f
---

# 1-1 AND, OR and NOT with assign — the logic diagram beside the Verilog

Verilog is a language that describes how a circuit is connected, in text. In this chapter you run the Verilog you write
with [Verilator](https://veripool.org/guide/latest/) on a PC and compare it with the logic diagram.
The first exercise writes three gates, AND, OR and NOT, with `assign`.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3.
It runs only inside the PC (`device: SIM`). Checked with Verilator 5.042.

## Overview

- `assign y = expression;` declares that the value of the right-hand expression always flows onto the wire (`wire`) on the left.
  It is not a statement that "runs once when execution reaches that line", like an assignment in C
- The operators are `&` for AND, `|` for OR and `~` for NOT. On a 1-bit signal each one works as that gate
- Any number of `assign` lines all work at the same time. Swapping their order gives the same circuit
- Inputs are written `input wire`, outputs `output wire`. The openings of the circuit seen from outside are called **ports**

## Logic diagram

Fig. 1 below is the logic diagram of the circuit you are about to write. There are two inputs, a and b, and three outputs.
Gate G1 (NOT) uses only a; G2 (AND) and G3 (OR) use both a and b.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/circuit/01-assign-gates.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Logic diagram of AND, OR and NOT
parts:
  a: port 1,2
  b: port 1,8
  G1: not 8,2
  G2: and 8,5
  G3: or 8,8
  y_not: port 13,2
  y_and: port 13,5
  y_or: port 13,8
wires:
  - 1,2 -- 3,2
  - 3,2 -- 3,7
  - 3,2 |- G1.in
  - 3,5 |- G2.a
  - 3,7 |- G3.a
  - 1,8 -- 5,8
  - 5,8 -- 5,6
  - 5,6 |- G2.b
  - 5,8 |- G3.b
  - G1.out -- 13,2
  - G2.out -- 13,5
  - G3.out -- 13,8
style:
  grid: off
  pitch: 1.2
```

</details>

- A dot on a line means the line branches there and the same signal is connected.
  Branches run from the vertical line of a to the inputs of G1, G2 and G3
- The vertical line of b crosses the horizontal line from a to G3, but there is no dot at the crossing. A crossing without a dot is not connected
- Each output, y_not, y_and and y_or, is the output of one gate

## Verilog

Fig. 1 turns directly into three `assign` lines.

```verilog
// gates.v
module gates (
    input  wire a,
    input  wire b,
    output wire y_and,
    output wire y_or,
    output wire y_not
);
    assign y_and = a & b;
    assign y_or  = a | b;
    assign y_not = ~a;
endmodule
```

- `module gates ( … );` gives the name of the box and its list of ports. `endmodule` closes it
- `y_not = ~a;` is G1, `y_and = a & b;` is G2 and `y_or = a | b;` is G3. The figure and the expressions line up one to one

## Run it

Verilator turns Verilog into C++ and builds an executable that runs on the PC.
The C++ program that gives the inputs and reads the results (the **testbench**) is written as follows.
3-1 looks at how to write a testbench in detail. Here it is enough to read it as: put a value into `top.a`, call `top.eval()`,
and the outputs for that input appear in `top.y_and` and the others.

```cpp
// tb_gates.cpp
#include <cstdio>
#include "Vgates.h"

int main() {
    Vgates top;
    std::printf("# a b y_and y_or y_not\n");
    for (int i = 0; i < 4; i++) {
        top.a = (i >> 1) & 1;   // upper bit of i = 0..3 to a, lower bit to b
        top.b = i & 1;
        top.eval();             // after changing the inputs, eval computes the outputs
        std::printf("%x %x %x %x %x\n", top.a, top.b, top.y_and, top.y_or, top.y_not);
    }
    return 0;
}
```

First check for mistakes with `--lint-only`. If no `%Warning` appears and the exit code is 0, it passes.
Then convert to C++, build and run.

```bash
# bash on WSL2
verilator --lint-only -Wall gates.v
verilator -Wall --cc --exe --build gates.v tb_gates.cpp
./obj_dir/Vgates
```

The run gave the following (the first line is the column names).

```text
# a b y_and y_or y_not
0 0 0 0 1
0 1 0 1 1
1 0 0 1 0
1 1 1 1 0
```

## Instrument settings

This exercise is not built, so no instrument is used. Instead, Fig. 2 draws the result of the run in the same form as a logic analyzer screen.
This figure is not a measured waveform but a calculated figure made from the run above.
Verilator has no time inside it, so each change of the inputs is taken as 1 ms and laid out side by side.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/logic/01-assign-gates.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Outputs for inputs 00, 01, 10, 11 (Verilator)
device: generic
window: 4ms
signals:
  a: pattern 0011 bit 1ms
  b: pattern 0101 bit 1ms
  y_and: pattern 0001 bit 1ms
  y_or: pattern 0111 bit 1ms
  y_not: pattern 1100 bit 1ms
```

</details>

## Values to check

The result of the run above is the truth table of AND, OR and NOT.

| a | b | y_and (a AND b) | y_or (a OR b) | y_not (NOT a) |
| --- | --- | --- | --- | --- |
| 0 | 0 | 0 | 0 | 1 |
| 0 | 1 | 0 | 1 | 1 |
| 1 | 0 | 0 | 1 | 0 |
| 1 | 1 | 1 | 1 | 0 |

- y_and is 1 only in the row where a and b are both 1
- y_or is 0 only in the row where a and b are both 0
- y_not is the opposite of a, whatever b is. Changing b does not move the y_not column

## Verification by simulation

The tools are Verilator 5.042 (the testbench of the text, `sim/01-assign-gates-tb.cpp`, built with `--cc --exe --build` and run) and Icarus Verilog 12.0. The circuit is in `sim/01-assign-gates.v`.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint | no warnings | no warnings (`verilator --lint-only -Wall`) | Agrees |
| 4 rows of the truth table | y_and = 0001, y_or = 0111, y_not = 1100 | the same (both C++ and Icarus) | Agrees |
| pattern of Fig. 2 | a 0011, b 0101, y_and 0001, y_or 0111, y_not 1100 | matches the run | Agrees |
| connections of Fig. 1 | G1 = NOT a, G2 = a AND b, G3 = a OR b | matches the netlist | Agrees |

The testbench prints the heading line of the result with a `#`, as `# a b y_and y_or y_not`. The output shown in the text had no `#`, so it was added.

## Sources

Original work. How to use Verilator follows the [Verilator manual](https://veripool.org/guide/latest/).
