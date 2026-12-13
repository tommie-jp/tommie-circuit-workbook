---
book: fpga
chapter: 1
id: 1-4
title: Multiplexer — choose one of two with the conditional operator
tier: 50
source: 自作
board: —
device: SIM
ja: de999781caa0d614e4d5da8344a9fcb231ed4bea
---

# 1-4 Multiplexer — choose one of two with the conditional operator

A multiplexer (mux) is a circuit that chooses one of several inputs and passes it to the output.
A 2-input multiplexer that outputs a when the select signal `sel` is 0 and b when it is 1 is written with the conditional operator `? :`.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).

## Overview

- `y = sel ? b : a;` reads "b if sel is 1, otherwise a". It is written the same way as the conditional operator of C
- The inputs to choose from (a and b) may be 4-bit bundles. One `assign` chooses all 4 bits at once
- Written with gates, one bit is `(a & ~sel) | (b & sel)`. When sel is 0 only the left AND lets a through; when it is 1 only the right AND lets b through

## Logic diagram

Fig. 1 is the circuit for one bit. NOT inverts sel. One of the two ANDs gets a and the inverted sel,
the other gets b and sel, and OR combines them.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/circuit/04-multiplexer.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 1-bit multiplexer (b if sel is 1, a if 0)
parts:
  sel: port 1,2
  a: port 1,6
  b: port 1,13
  G1: not 6,2
  G2: and 12,6
  G3: and 12,11
  G4: or 19,8
  y: port 24,8
wires:
  - 1,2 -- 4,2
  - 4,2 -- 4,10
  - 4,2 -- G1.in
  - 4,10 |- G3.a
  - G1.out -- 9,2
  - 9,2 -- 9,4
  - 9,4 |- G2.b
  - 1,6 -- 3,6
  - 3,6 |- G2.a
  - 1,13 -- 3,13
  - 3,13 |- G3.b
  - G2.out -- 16,6
  - 16,6 |- G4.a
  - G3.out -- 16,11
  - 16,11 |- G4.b
  - G4.out -- 24,8
style:
  grid: off
  pitch: 1.2
```

</details>

- When sel is 0, the output of G1 becomes 1 and G2 lets a through as it is. G3 gets the 0 of sel and stays 0, and G4 outputs a
- When sel is 1, G2 gets 0 and stays 0. G3 lets b through, and G4 outputs b
- There is no dot where the vertical line of sel crosses the horizontal line of a. They are not connected

## Verilog

```verilog
// mux2.v
module mux2 (
    input  wire       sel,
    input  wire [3:0] a,
    input  wire [3:0] b,
    output wire [3:0] y
);
    assign y = sel ? b : a;   // b if sel is 1, a if 0
endmodule
```

Because `a` and `b` are 4 bits, four copies of the circuit of Fig. 1 work together on the same sel.

## Run it

```cpp
// tb_mux2.cpp
#include <cstdio>
#include "Vmux2.h"

int main() {
    Vmux2 top;
    // 6 combinations of {sel, a, b}
    const int sel_list[] = {0, 1, 0, 1, 1, 0};
    const int a_list[]   = {0x3, 0x3, 0x9, 0x9, 0x9, 0x9};
    const int b_list[]   = {0xC, 0xC, 0xC, 0xC, 0x5, 0x5};
    std::printf("# sel a b y\n");
    for (int i = 0; i < 6; i++) {
        top.sel = sel_list[i];
        top.a = a_list[i];
        top.b = b_list[i];
        top.eval();
        std::printf("%x %x %x %x\n", top.sel, top.a, top.b, top.y);
    }
    return 0;
}
```

```bash
# bash on WSL2
verilator --lint-only -Wall mux2.v
verilator -Wall --cc --exe --build mux2.v tb_mux2.cpp
./obj_dir/Vmux2
```

Running 6 combinations of sel, a and b gave the following (in hexadecimal).

```text
# sel a b y
0 3 c 3
1 3 c c
0 9 c 9
1 9 c c
1 9 5 5
0 9 5 9
```

## Instrument settings

This exercise is not built, so no instrument is used. Fig. 2 draws the result of the run in the same form as a logic analyzer screen.
It is not a measured waveform but a calculated figure made from the run, with each change of the inputs taken as 1 ms.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/logic/04-multiplexer.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 y as sel, a and b change (from the Verilator run)
device: generic
window: 6ms
signals:
  sel: pattern 010110 bit 1ms
  a0: pattern 111111 bit 1ms
  a1: pattern 110000 bit 1ms
  a2: pattern 000000 bit 1ms
  a3: pattern 001111 bit 1ms
  b0: pattern 000011 bit 1ms
  b1: pattern 000000 bit 1ms
  b2: pattern 111111 bit 1ms
  b3: pattern 111100 bit 1ms
  y0: pattern 101011 bit 1ms
  y1: pattern 100000 bit 1ms
  y2: pattern 010110 bit 1ms
  y3: pattern 011101 bit 1ms
buses:
  a: a3 a2 a1 a0 hex
  b: b3 b2 b1 b0 hex
  y: y3 y2 y1 y0 hex
```

</details>

## Values to check

| Step | sel | a | b | y | Input chosen |
| --- | --- | --- | --- | --- | --- |
| 1 | 0 | 0x3 | 0xC | 0x3 | a |
| 2 | 1 | 0x3 | 0xC | 0xC | b |
| 3 | 0 | 0x9 | 0xC | 0x9 | a (a changed) |
| 4 | 1 | 0x9 | 0xC | 0xC | b |
| 5 | 1 | 0x9 | 0x5 | 0x5 | b (b changed) |
| 6 | 0 | 0x9 | 0x5 | 0x9 | a |

- In steps 1 and 2, changing only sel without changing a and b switches y from a to b
- In step 3 sel is 0, so the change of a shows in y; in step 5 sel is 1, so the change of b shows in y. The input that is not chosen does not appear in y

## Verification by simulation

The tools are Verilator 5.042 (the testbench of the text, `sim/04-multiplexer-tb.cpp`, built with `--cc --exe --build` and run) and Icarus Verilog 12.0. The circuit is in `sim/04-multiplexer.v`.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint | no warnings | no warnings | Agrees |
| 6 combinations (hexadecimal) | y = 3, c, 9, c, 5, 9 | the same | Agrees |
| pattern of Fig. 2 | sel 010110, y0–y3 = 101011, 100000, 010110, 011101, and the others | matches the calculated sequence | Agrees |
| connections of Fig. 1 | y = (a AND NOT sel) OR (b AND sel) | matches the netlist | Agrees |

The heading line of the result comes out as `# sel a b y`, so a `#` was added to the output shown in the text.

## Sources

Original work.

See also: [Multiplexer (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/マルチプレクサ), [Verilog (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Verilog)
