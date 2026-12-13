---
book: fpga
chapter: 1
id: 1-10
title: Priority encoder
tier: 100
source: 自作
board: —
device: SIM
ja: fabb553d55f3e8fee91b2a2084627d20e0769d98
---

# 1-10 Priority encoder

Write a circuit that outputs the number of the single highest-priority input even when several inputs are 1 at the same time (a priority encoder).
The decoder of 1-5 went "number → one line". This goes the other way, "one line → number", and the answer is still a single number when two or more lines are 1.
Write it once with `casez` and once with `if / else if`, and check that these two and the gates of Fig. 1 give the same output for all 16 inputs.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only on the PC (`device: SIM`).

## Overview

- Of the inputs `req[3:0]`, **the higher the bit number, the higher the priority**. If `req[3]` is 1, the answer is 3 whatever the others are
- There are two outputs: the chosen number `code[1:0]`, and `valid`, which shows that at least one line was 1
- **Why `valid` is needed**: `code` is 0 for `req = 4'b0001`, and `code` is also 0 for `req = 4'b0000` (nothing). `code` alone cannot tell the two apart
- `casez` lets you write `?` in each row of a `case` with the meaning "either 0 or 1" (matches both). `4'b01??` means "only the second line from the top is 1, the top line is 0, the bottom two lines can be anything"
- `case` compares the rows from the top and runs only the first row that matches. The trick is to order the rows from the highest priority down
- There is also `casex`, but it counts `x` as "either" too, so when an unknown value gets into the input it matches an unexpected row. It is not used here

## Logic diagram

Fig. 1 shows the gates for 4 inputs. As equations:

- `code[1]` = r3 + r2 (if either is 1, the number is 2 or 3, and the upper digit is 1)
- `code[0]` = r3 + (r2 inverted)·r1 (the lower digit is 1 for number 3, or when r2 is 0 and r1 is 1)
- `valid` = r3 + r2 + r1 + r0

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/circuit/10-priority-encoder.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Priority encoder (4 inputs)
parts:
  r3: port 1,2
  r2: port 1,4
  r1: port 1,6
  r0: port 1,8
  O1: or 20,11
  O2: or 20,14
  O3: or 30,12
  N1: not 13,20
  A1: and 20,21
  O4: or 30,17
  valid: port 36,12
  code1: port 36,14
  code0: port 36,17
wires:
  - 1,2 -- 4,2
  - 4,2 -- 4,17
  - 1,4 -- 6,4
  - 6,4 -- 6,20
  - 1,6 -- 8,6
  - 8,6 -- 8,21
  - 1,8 -- 10,8
  - 10,8 -- 10,11
  - 8,11 |- O1.a
  - 10,11 |- O1.b
  - 4,14 |- O2.a
  - 6,14 |- O2.b
  - O1.out -- 26,11
  - 26,11 |- O3.a
  - O2.out -- 26,14
  - 26,14 -- 36,14
  - 26,14 |- O3.b
  - O3.out -- 36,12
  - 6,20 -- N1.in
  - N1.out -- 17,20
  - 17,20 |- A1.a
  - 8,21 |- A1.b
  - A1.out -- 26,21
  - 26,21 |- O4.b
  - 4,17 |- O4.a
  - O4.out -- 36,17
style:
  grid: off
  pitch: 0.8
```

</details>

- O2 is `code[1]` (the OR of r3 and r2). Its output also branches into O3, which makes `valid` (at the black dot)
- O1 is the OR of r1 and r0. O3 ORs it with the output of O2 to make `valid`
- N1 is a NOT that inverts r2, and A1 is the AND of that and r1. O4 ORs that with r3 to make `code[0]`
- When r3 is 1, `code` is 3 (11 in binary) whatever r2 and r1 are, because r3 makes both `code[1]` and `code[0]` 1

## Verilog

The version written with `casez`.

```verilog
// pri_casez.v  4-input priority encoder written with casez
module pri_casez (
    input  wire [3:0] req,
    output reg  [1:0] code,
    output reg        valid
);
    always @(*) begin
        casez (req)
            4'b1???: begin code = 2'd3; valid = 1'b1; end
            4'b01??: begin code = 2'd2; valid = 1'b1; end
            4'b001?: begin code = 2'd1; valid = 1'b1; end
            4'b0001: begin code = 2'd0; valid = 1'b1; end
            default: begin code = 2'd0; valid = 1'b0; end
        endcase
    end
endmodule
```

The version written with `if / else if`. It tests from the top, so the priority shows directly in how it is written.

```verilog
// pri_if.v  4-input priority encoder written with if / else if
module pri_if (
    input  wire [3:0] req,
    output reg  [1:0] code,
    output reg        valid
);
    always @(*) begin
        if (req[3]) begin
            code = 2'd3; valid = 1'b1;
        end else if (req[2]) begin
            code = 2'd2; valid = 1'b1;
        end else if (req[1]) begin
            code = 2'd1; valid = 1'b1;
        end else if (req[0]) begin
            code = 2'd0; valid = 1'b1;
        end else begin
            code = 2'd0; valid = 1'b0;
        end
    end
endmodule
```

The version that writes the gates of Fig. 1 as they are.

```verilog
// pri_gates.v  4-input priority encoder written exactly as the gates of Fig. 1
module pri_gates (
    input  wire [3:0] req,
    output wire [1:0] code,
    output wire       valid
);
    assign code[1] = req[3] | req[2];
    assign code[0] = req[3] | (~req[2] & req[1]);
    assign valid   = (req[1] | req[0]) | (req[3] | req[2]);
endmodule
```

A comparison box that puts the three side by side and sets `same` to 1 when their outputs agree.

```verilog
// pri_cmp.v  feed the same input to the three versions; same is 1 when the outputs agree
module pri_cmp (
    input  wire [3:0] req,
    output wire [1:0] code,
    output wire       valid,
    output wire       same
);
    wire [1:0] code_i;
    wire       valid_i;
    wire [1:0] code_g;
    wire       valid_g;
    pri_casez u_casez (.req(req), .code(code),   .valid(valid));
    pri_if    u_if    (.req(req), .code(code_i), .valid(valid_i));
    pri_gates u_gates (.req(req), .code(code_g), .valid(valid_g));
    assign same = ({code, valid} == {code_i, valid_i}) && ({code, valid} == {code_g, valid_g});
endmodule
```

- `default` sets the output when `req` is 0 (when no row matches). It sets `code` to 0 and `valid` to 0
- Inside `always @(*)`, `code` and `valid` are assigned in every branch. If even one is missing, you get the latch seen in 1-13

## Run it

```cpp
// tb_pri_cmp.cpp
#include <cstdio>
#include "Vpri_cmp.h"

int main() {
    Vpri_cmp top;
    int bad = 0;
    std::printf("# req code valid same\n");
    for (int req = 0; req < 16; req++) {
        top.req = req;
        top.eval();
        std::printf("%x %x %d %d\n", top.req, top.code, top.valid, top.same);
        if (!top.same) bad++;
    }
    std::printf("inputs with same = 0: %d\n", bad);
    return bad;
}
```

```bash
# bash on WSL2
verilator --lint-only -Wall --top-module pri_cmp pri_cmp.v pri_casez.v pri_if.v pri_gates.v
verilator -Wall --cc --exe --build --top-module pri_cmp pri_cmp.v pri_casez.v pri_if.v pri_gates.v tb_pri_cmp.cpp
./obj_dir/Vpri_cmp
```

The lint passed with no warnings. Applying the 16 inputs in order gave the following (`req` and `code` in hexadecimal).

```text
# req code valid same
0 0 0 1
1 0 1 1
2 1 1 1
3 1 1 1
4 2 1 1
5 2 1 1
6 2 1 1
7 2 1 1
8 3 1 1
9 3 1 1
a 3 1 1
b 3 1 1
c 3 1 1
d 3 1 1
e 3 1 1
f 3 1 1
inputs with same = 0: 0
```

## Instrument settings

This exercise is not built, so no instrument is used. Fig. 2 draws the run results in the same form as a logic analyzer screen.
It is not a waveform measured on hardware but a computed figure made from the run results: each step of the input from 0 to F is taken as 1 ms.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/logic/10-priority-encoder.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Outputs for req 0 to F (from Verilator)
device: generic
window: 16ms
signals:
  r0: pattern 0101010101010101 bit 1ms
  r1: pattern 0011001100110011 bit 1ms
  r2: pattern 0000111100001111 bit 1ms
  r3: pattern 0000000011111111 bit 1ms
  valid: pattern 0111111111111111 bit 1ms
  c1: pattern 0000111111111111 bit 1ms
  c0: pattern 0011000011111111 bit 1ms
buses:
  req: r3 r2 r1 r0 hex
  code: c1 c0 dec
```

</details>

## Values to check

| req (binary) | Matching row | code | valid |
| --- | --- | --- | --- |
| 1??? (8–F) | row 1 | 3 | 1 |
| 01?? (4–7) | row 2 | 2 | 1 |
| 001? (2, 3) | row 3 | 1 | 1 |
| 0001 (1) | row 4 | 0 | 1 |
| 0000 (0) | default | 0 | 0 |

- The `?` in the table marks "either". The rows cover 8, 4, 2, 1 and 1 inputs, 16 in all
- When `req` is 6 (0110), r2 and r1 are both 1, but code is 2. r2, with the higher number, wins
- When `req` is 1 and when it is 0, code is 0 in both cases. Only valid tells them apart
- The outputs of the three versions agreed for all 16 inputs (0 inputs with `same` = 0)

## Verification by simulation

The tools are Verilator 5.042 (the testbench of the text, `sim/10-priority-encoder-tb.cpp`, built and run with `--cc --exe --build`) and Icarus Verilog 12.0. The circuit is in `sim/10-priority-encoder.v`.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint | no warnings | no warnings (`--top-module pri_cmp`) | Agrees |
| code and valid for the 16 inputs | req 0 → 0/0, 1 → 0/1, 2 and 3 → 1/1, 4–7 → 2/1, 8–f → 3/1 | same | Agrees |
| inputs with same = 0 | 0 | 0 (casez, if and gates agree) | Agrees |
| patterns of Fig. 2 | valid, c1, c0 | match the computed sequence | Agrees |
| connections of Fig. 1 | code1 = r3 + r2, code0 = r3 + ~r2·r1, valid = OR of the 4 lines | match the netlist | Agrees |

The heading line of the run output is `# req code valid same` (as shown in the text).

## Sources

Original work.

See also: [Priority encoder (Wikipedia)](https://en.wikipedia.org/wiki/Priority_encoder)
