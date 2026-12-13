---
book: fpga
chapter: 1
id: 1-5
title: always @(*) and case — a decoder
tier: 50
source: 自作
board: —
device: SIM
ja: 59b6498229e03b159caff4b817097c13f8225975
---

# 1-5 always @(*) and case — a decoder

A decoder is a circuit that makes only one of its outputs 1 according to the combination of its inputs.
A 2 → 4 decoder that turns a 2-bit input a into 4 outputs y is written with `always @(*)` and `case`.
Unlike `assign`, which writes one equation per line, it lets the output for each input be listed like a table.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).

## Overview

- `always @(*)` is a way of writing a combinational circuit that means "run the statements inside again each time any signal appearing on a right-hand side changes".
  `(*)` is the mark that picks up the needed signals automatically
- A signal given a value inside `always` is declared `reg`, not `wire`. Even written as `reg`, it stores nothing in a combinational circuit
- `case (a)` branches by the value of a. Each line is written `value: statement;`
- **`default:` sets the value when no line matches.** a is 2 bits, so 0–3 already cover every value,
  but `default` is still written. If a is widened later or a line is left out, an input with no defined output
  turns the circuit into a storage element that "remembers the previous value" (a latch). 1-13 makes this mistake on purpose and looks at it
- Assignments inside `always @(*)` are written with `=` (blocking assignment). The `<=` of sequential circuits is distinguished in 2-2

## Logic diagram

Fig. 1 is the decoder drawn with gates. Four lines are prepared, a1, a0 and the inverse of each,
and two of them at a time go into each AND. Which of the 4 ANDs becomes 1 is decided by the value of a.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/circuit/05-case-decoder.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Decoder from 2 bits to 4 lines
parts:
  a1: port 1,2
  a0: port 1,4
  N1: not 6,2
  N2: not 13,4
  Y0: and 21,8
  Y1: and 21,12
  Y2: and 21,16
  Y3: and 21,20
  y0: port 26,8
  y1: port 26,12
  y2: port 26,16
  y3: port 26,20
wires:
  - 1,2 -- 4,2
  - 4,2 -- 4,20
  - 4,2 -- N1.in
  - N1.out -- 9,2
  - 9,2 -- 9,12
  - 1,4 -- 12,4
  - 12,4 -- 12,20
  - 12,4 -- N2.in
  - N2.out -- 16,4
  - 16,4 -- 16,16
  - 9,8 |- Y0.a
  - 9,12 |- Y1.a
  - 4,16 |- Y2.a
  - 4,20 |- Y3.a
  - 16,8 |- Y0.b
  - 12,12 |- Y1.b
  - 16,16 |- Y2.b
  - 12,20 |- Y3.b
  - Y0.out -- 26,8
  - Y1.out -- 26,12
  - Y2.out -- 26,16
  - Y3.out -- 26,20
style:
  grid: off
  pitch: 1.2
```

</details>

- The lines running sideways from the vertical lines of a1 and a0 are not connected where they cross unless there is a dot. They branch only where there is a dot
- Y0 becomes 1 when both a1 and a0 are 0 (the AND of the inverted inputs), Y3 when both are 1
- Y1 becomes 1 when a1 is 0 and a0 is 1, Y2 when a1 is 1 and a0 is 0

## Verilog

```verilog
// decoder2to4.v
module decoder2to4 (
    input  wire [1:0] a,
    output reg  [3:0] y
);
    always @(*) begin
        case (a)
            2'd0:    y = 4'b0001;
            2'd1:    y = 4'b0010;
            2'd2:    y = 4'b0100;
            2'd3:    y = 4'b1000;
            default: y = 4'b0000;
        endcase
    end
endmodule
```

- `4'b0001` on the right of each line is how "the 4-bit binary number 0001" is written. `4'b0001` and `4'd1` are the same value; here binary is used to show which line is 1
- The lowest bit of output y (`y[0]`) corresponds to Y0 in the figure

## Run it

```cpp
// tb_decoder2to4.cpp
#include <cstdio>
#include "Vdecoder2to4.h"

int main() {
    Vdecoder2to4 top;
    std::printf("# a y\n");
    for (int a = 0; a < 4; a++) {
        top.a = a;
        top.eval();
        std::printf("%x %x\n", top.a, top.y);
    }
    return 0;
}
```

```bash
# bash on WSL2
verilator --lint-only -Wall decoder2to4.v
verilator -Wall --cc --exe --build decoder2to4.v tb_decoder2to4.cpp
./obj_dir/Vdecoder2to4
```

Giving a from 0 to 3 in turn gave the following (in hexadecimal).

```text
# a y
0 1
1 2
2 4
3 8
```

## Instrument settings

This exercise is not built, so no instrument is used. Fig. 2 draws the result of the run in the same form as a logic analyzer screen.
It is not a measured waveform but a calculated figure made from the run, with each change of the input taken as 1 ms.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/logic/05-case-decoder.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 y as a changes 0 to 3 (Verilator run)
device: generic
window: 4ms
signals:
  a0: pattern 0101 bit 1ms
  a1: pattern 0011 bit 1ms
  y0: pattern 1000 bit 1ms
  y1: pattern 0100 bit 1ms
  y2: pattern 0010 bit 1ms
  y3: pattern 0001 bit 1ms
buses:
  a: a1 a0 hex
  y: y3 y2 y1 y0 hex
```

</details>

## Values to check

| a (binary) | y (binary, y3 y2 y1 y0) | Output that is 1 |
| --- | --- | --- |
| 00 | 0001 | y0 |
| 01 | 0010 | y1 |
| 10 | 0100 | y2 |
| 11 | 1000 | y3 |

- In every row only one output is 1. This way of output is called **one-hot**
- The y column of the run (1, 2, 4, 8 in hexadecimal) corresponds to binary 0001, 0010, 0100, 1000

## Verification by simulation

The tools are Verilator 5.042 (the testbench of the text, `sim/05-case-decoder-tb.cpp`, built with `--cc --exe --build` and run) and Icarus Verilog 12.0. The circuit is in `sim/05-case-decoder.v`.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint | no warnings | no warnings | Agrees |
| y for a = 0–3 (hexadecimal) | 1, 2, 4, 8 | the same | Agrees |
| pattern of Fig. 2 | y0 1000, y1 0100, y2 0010, y3 0001 | matches the run | Agrees |
| connections of Fig. 1 | Y0–Y3 are ANDs of a1, a0 and their inverses | matches the netlist | Agrees |

The heading line of the result comes out as `# a y`, so a `#` was added to the output shown in the text.

## Sources

Original work.

See also: [Decoder (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/デコーダ), [Verilog (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Verilog)
