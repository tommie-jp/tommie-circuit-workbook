---
book: fpga
chapter: 1
id: 1-2
title: module and port — make a circuit a box and call it
tier: 50
source: 自作
board: —
device: SIM
ja: b90ac66a67da2a530ea9903feb99f5f3485ef544
---

# 1-2 module and port — make a circuit a box and call it

In 1-1, assign lines were placed side by side in one module. A large circuit is built by making small circuits into boxes (modules)
and calling them from another module. In this exercise you make an XOR box `my_xor` from AND, OR and NOT,
and call it twice to make a 3-input parity (whether the number of ones is odd).

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).

## Overview

- A **module** is a box of circuit. It has a name and **ports** (openings that exchange signals with the outside)
- Calling a box inside another module is called **instantiation**. The same box may be called any number of times, and each call makes one more separate circuit
- A call is written `box_name instance_name (.port_name(wire_to_connect), …);`.
  With ports named (`.a(a)`), you do not need to remember the order of the ports, and a wrong connection is easier to notice
- A wire used only inside the box is declared with `wire`. It is an internal wire that does not go outside

## Logic diagram

Fig. 1 is the inside of `my_xor`. XOR is 1 when "exactly one of a and b is 1".
It is OR (a or b is 1) with AND (both 1) taken away, and can be written `(a | b) & ~(a & b)`.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/circuit/02-module-port-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Inside my_xor (logic diagram)
parts:
  a: port 1,2
  b: port 1,10
  G1: or 8,2
  G2: and 8,6
  G3: not 13,6
  G4: and 19,4
  y: port 24,4
wires:
  - 1,2 -- 3,2
  - 3,2 -- 3,5
  - 3,2 |- G1.a
  - 3,5 |- G2.a
  - 1,10 -- 5,10
  - 5,10 -- 5,3
  - 5,3 |- G1.b
  - 5,9 |- G2.b
  - G2.out -- G3.in
  - G1.out -- 17,2
  - 17,2 |- G4.a
  - G3.out -- 15,6
  - 15,6 |- G4.b
  - G4.out -- 24,4
style:
  grid: off
  pitch: 1.2
```

</details>

- The output of G1 is `a_or_b` and the output of G2 is `a_and_b`. G3 inverts it, and G4 takes the AND with the output of G1
- The horizontal line of a crosses the vertical line of b in one place. There is no dot, so they are not connected

Fig. 2 is `parity3`, which connects two of these boxes. a and b go into the first XOR, and its output and c go into the second XOR.
X1 in the figure is `u_ab` in the Verilog, and X2 is `u_y`.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/circuit/02-module-port-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 parity3 connects two my_xor (X1 is u_ab, X2 is u_y)
parts:
  a: port 1,4
  b: port 1,8
  c: port 1,12
  X1: xor 9,6
  X2: xor 19,10
  y: port 25,10
wires:
  - 1,4 -- 4,4
  - 4,4 |- X1.a
  - 1,8 -- 4,8
  - 4,8 |- X1.b
  - X1.out -- 14,6
  - 14,6 |- X2.a
  - 1,12 -- 4,12
  - 4,12 |- X2.b
  - X2.out -- 25,10
style:
  grid: off
  pitch: 1.2
```

</details>

## Verilog

First make the box.

```verilog
// my_xor.v
module my_xor (
    input  wire a,
    input  wire b,
    output wire y
);
    wire a_or_b  = a | b;
    wire a_and_b = a & b;
    assign y = a_or_b & ~a_and_b;
endmodule
```

Next, call that box twice.

```verilog
// parity3.v
module parity3 (
    input  wire a,
    input  wire b,
    input  wire c,
    output wire y
);
    wire ab;
    my_xor u_ab (.a(a),  .b(b), .y(ab));
    my_xor u_y  (.a(ab), .b(c), .y(y));
endmodule
```

- `my_xor u_ab (.a(a), .b(b), .y(ab));` means: make one `my_xor` box named `u_ab`,
  and connect the outside wire a to port a of the box, the outside wire b to port b, and the internal wire `ab` to port y
- The internal wire `ab` is the line that goes from X1 to X2 in Fig. 2
- The file names match the module names. Verilator's `-Wall` warns when they differ

## Run it

```cpp
// tb_parity3.cpp
#include <cstdio>
#include "Vparity3.h"

int main() {
    Vparity3 top;
    std::printf("# a b c y\n");
    for (int i = 0; i < 8; i++) {
        top.a = (i >> 2) & 1;
        top.b = (i >> 1) & 1;
        top.c = i & 1;
        top.eval();
        std::printf("%x %x %x %x\n", top.a, top.b, top.c, top.y);
    }
    return 0;
}
```

```bash
# bash on WSL2
verilator --lint-only -Wall parity3.v my_xor.v
verilator -Wall --cc --exe --build parity3.v my_xor.v tb_parity3.cpp
./obj_dir/Vparity3
```

Verilator finds the module that no one calls by itself and builds it as the outermost one (the top level).
Here `parity3` becomes the top level and the executable is `Vparity3`. The run gave the following.

```text
# a b c y
0 0 0 0
0 0 1 1
0 1 0 1
0 1 1 0
1 0 0 1
1 0 1 0
1 1 0 0
1 1 1 1
```

## Instrument settings

This exercise is not built, so no instrument is used. Fig. 3 draws the result of the run in the same form as a logic analyzer screen.
It is not a measured waveform but a calculated figure made from the run above, with each change of the inputs taken as 1 ms.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/logic/02-module-port.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 y for a b c from 000 to 111 (from the Verilator run)
device: generic
window: 8ms
signals:
  a: pattern 00001111 bit 1ms
  b: pattern 00110011 bit 1ms
  c: pattern 01010101 bit 1ms
  y: pattern 01101001 bit 1ms
```

</details>

## Values to check

y is 1 when the number of ones among a, b and c is odd.

| a | b | c | Number of ones | y |
| --- | --- | --- | --- | --- |
| 0 | 0 | 0 | 0 | 0 |
| 0 | 0 | 1 | 1 | 1 |
| 0 | 1 | 0 | 1 | 1 |
| 0 | 1 | 1 | 2 | 0 |
| 1 | 0 | 0 | 1 | 1 |
| 1 | 0 | 1 | 2 | 0 |
| 1 | 1 | 0 | 2 | 0 |
| 1 | 1 | 1 | 3 | 1 |

- The 8 rows of the run come in the same order as this table
- The table does not change if `my_xor` inside `parity3` is rewritten as `a ^ b`. If the ports stay the same, changing what is inside the box does not change how it works from outside

## Verification by simulation

The tools are Verilator 5.042 (the testbench of the text, `sim/02-module-port-tb.cpp`, built with `--cc --exe --build` and run) and Icarus Verilog 12.0. The circuit is in `sim/02-module-port.v`. `sim/02-module-port-tb.v` also checks, for all 8 cases, that `y` matches `^{a,b,c}` (parity).

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint | no warnings | no warnings | Agrees |
| 8 rows of the truth table | y = 01101001 (1 when the number of ones is odd) | the same, matches the parity operator 8/8 | Agrees |
| pattern of Fig. 3 | y 01101001 | matches the run | Agrees |
| connections of Fig. 1 and Fig. 2 | my_xor = (a OR b) AND NOT (a AND b), parity3 = two stages of XOR | matches the netlist | Agrees |

The heading line of the result comes out as `# a b c y`. The output shown in the text had no `#`, so it was added.

## Sources

Original work.

See also: [Verilog HDL (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Verilog_HDL)
