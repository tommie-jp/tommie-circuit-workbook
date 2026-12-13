---
book: fpga
chapter: 1
id: 1-12
title: parameter and generate — a part whose width can change
tier: 100
source: 自作
board: —
device: SIM
ja: 666e66eb6728dcaa23cb23a78127c7837236c4ba
---

# 1-12 parameter and generate — a part whose width can change

The adder of 1-7 was for 4 bits only. Rewriting it each time 8 bits are needed is tedious, so write one adder that takes the width as an argument.
The mechanism that passes the width is `parameter`; the mechanism that places as many full adders as that width needs is `generate`.
Build the same part with width 4 and width 8, and check that it gives the same answers as a version written with `+`.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only on the PC (`device: SIM`).

## Overview

- **`parameter`** is a constant that can be passed in from outside when a box (module) is instantiated. Writing `module adder_n #(parameter N = 4) (...)` makes the default value of `N` 4
- The caller writes `adder_n #(.N(8)) u1 (...)` to use it with `N` set to 8. It can be passed by name, like the port `.a(...)`
- Signal widths can also be written with `N`, as in `[N-1:0]`, so changing `N` alone changes the width of the ports
- **`generate`** builds the circuit at the stage before simulation and synthesis (called elaboration). Numbers fixed here do not change during operation
  - `for` places N copies of the same circuit. The loop variable is declared with `genvar`. An ordinary `integer` cannot be used
  - `if` switches the shape of the circuit itself by the value of a `parameter`. The circuit on the side not chosen is not built
  - The contents are named with `begin : name`. In simulation waveforms, this name appears in the hierarchy
- `for` and `if` inside `always` describe behavior and are different from the ones inside `generate`. It is `generate` that places circuits

## Logic diagram

Fig. 1 is a block diagram of how the contents of `adder_n` switch.
If `USE_PLUS` is 0, it places N full adders; otherwise it places one `+`. Both look the same from outside, with the same ports.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/plantuml/12-parameter-generate.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "adder_n #(.N, .USE_PLUS)\nports a[N-1:0] b[N-1:0] cin\n→ sum[N-1:0] cout" as TOP #FFF8E1
rectangle "USE_PLUS == 0 (g_ripple)\nN full_adder instances\nplaced by generate for, carries chained" as R #E8F0FE
rectangle "USE_PLUS != 0 (g_plus)\n{cout, sum} = a + b + cin\n(added in N+1 bits)" as P #E8F0FE

TOP --> R : USE_PLUS is 0
TOP --> P : USE_PLUS is not 0
@enduml
```

</details>

- The `generate for` inside g_ripple builds 4 `full_adder` instances when N is 4, and 8 when N is 8. Each gets a hierarchical name such as `g_ripple.g_fa[0].u_fa`
- Of the carry wires `c[0]` to `c[N]`, `c[0]` is `cin` and `c[N]` is `cout`. This generalizes `c1`, `c2`, `c3` of 1-7 with numbers

## Verilog

The full adder and half adder are those of 1-6, used as they are.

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

The adder whose width can change.

```verilog
// adder_n.v  adder with a changeable width N. USE_PLUS selects the full-adder version or the + version
module adder_n #(
    parameter N        = 4,
    parameter USE_PLUS = 0
) (
    input  wire [N-1:0] a,
    input  wire [N-1:0] b,
    input  wire         cin,
    output wire [N-1:0] sum,
    output wire         cout
);
    generate
        if (USE_PLUS != 0) begin : g_plus
            wire [N:0] total = {1'b0, a} + {1'b0, b} + {{N{1'b0}}, cin};
            assign {cout, sum} = total;
        end else begin : g_ripple
            wire [N:0] c;
            assign c[0] = cin;
            genvar i;
            for (i = 0; i < N; i = i + 1) begin : g_fa
                full_adder u_fa (.a(a[i]), .b(b[i]), .cin(c[i]), .sum(sum[i]), .cout(c[i+1]));
            end
            assign cout = c[N];
        end
    endgenerate
endmodule
```

- The default `parameter N = 4` is used only when the caller does not write `#(.N(...))`
- `USE_PLUS != 0` is the condition of the `generate if`. This condition must be a constant fixed at elaboration, not during operation
- `{N{1'b0}}` writes N zeros in a row. `{{N{1'b0}}, cin}` brings cin to N+1 bits before adding (a generalization, by width, of the `4'b0` written in 1-7)
- `genvar i;` is placed inside `generate`. The update of `for` is written `i = i + 1`

A box that builds width 4 and width 8 in two versions each and compares them.

```verilog
// adder_param_cmp.v  build width-4 and width-8 adders as full-adder and + versions, and compare the answers
module adder_param_cmp (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire       cin,
    output wire [7:0] sum8,      // width 8, full-adder version
    output wire       cout8,
    output wire [3:0] sum4,      // width 4, full-adder version (low 4 bits of a and b)
    output wire       cout4,
    output wire       same4,     // the two width-4 versions agree
    output wire       same8      // the two width-8 versions agree
);
    wire [7:0] sum8_p;
    wire       cout8_p;
    wire [3:0] sum4_p;
    wire       cout4_p;

    adder_n #(.N(8), .USE_PLUS(0)) u_r8 (.a(a),      .b(b),      .cin(cin), .sum(sum8),   .cout(cout8));
    adder_n #(.N(8), .USE_PLUS(1)) u_p8 (.a(a),      .b(b),      .cin(cin), .sum(sum8_p), .cout(cout8_p));
    adder_n #(.N(4), .USE_PLUS(0)) u_r4 (.a(a[3:0]), .b(b[3:0]), .cin(cin), .sum(sum4),   .cout(cout4));
    adder_n #(.N(4), .USE_PLUS(1)) u_p4 (.a(a[3:0]), .b(b[3:0]), .cin(cin), .sum(sum4_p), .cout(cout4_p));

    assign same8 = ({cout8, sum8} == {cout8_p, sum8_p});
    assign same4 = ({cout4, sum4} == {cout4_p, sum4_p});
endmodule
```

- `#(.N(8), .USE_PLUS(0))` is the width-8 version with full adders. `#(.N(4), .USE_PLUS(1))` is the width-4 version that uses `+`
- The same `adder_n` is built four times, with the four combinations of `N` and `USE_PLUS`. Each becomes a separate circuit

## Run it

```cpp
// tb_adder_param_cmp.cpp
#include <cstdio>
#include "Vadder_param_cmp.h"

int main() {
    Vadder_param_cmp top;
    const int a_list[]   = {0x0F, 0xFF, 0x7F, 0xFF, 0x34};
    const int b_list[]   = {0x01, 0x01, 0x7F, 0xFF, 0x1C};
    const int cin_list[] = {0, 0, 1, 1, 0};
    std::printf("# a b cin sum8 cout8 sum4 cout4 same4 same8\n");
    for (int i = 0; i < 5; i++) {
        top.a = a_list[i];
        top.b = b_list[i];
        top.cin = cin_list[i];
        top.eval();
        std::printf("%02x %02x %d %02x %d %x %d %d %d\n", top.a, top.b, top.cin,
                    top.sum8, top.cout8, top.sum4, top.cout4, top.same4, top.same8);
    }
    // try every 8-bit a, b and cin (2^17 cases)
    long bad = 0;
    long tried = 0;
    for (int a = 0; a < 256; a++) {
        for (int b = 0; b < 256; b++) {
            for (int cin = 0; cin < 2; cin++) {
                top.a = a;
                top.b = b;
                top.cin = cin;
                top.eval();
                int total = a + b + cin;
                int total4 = (a & 0xF) + (b & 0xF) + cin;
                if (!top.same8 || !top.same4) bad++;
                if (top.sum8 != (total & 0xFF) || top.cout8 != (total >> 8)) bad++;
                if (top.sum4 != (total4 & 0xF) || top.cout4 != (total4 >> 4)) bad++;
                tried++;
            }
        }
    }
    std::printf("tried %ld cases, mismatches %ld\n", tried, bad);
    return bad != 0;
}
```

```bash
# bash on WSL2
verilator --lint-only -Wall --top-module adder_param_cmp adder_param_cmp.v adder_n.v full_adder.v half_adder.v
verilator -Wall --cc --exe --build --top-module adder_param_cmp adder_param_cmp.v adder_n.v full_adder.v half_adder.v tb_adder_param_cmp.cpp
./obj_dir/Vadder_param_cmp
```

The lint passed with no warnings. The first 5 cases (hexadecimal) and the result of the exhaustive test were as follows.

```text
# a b cin sum8 cout8 sum4 cout4 same4 same8
0f 01 0 10 0 0 1 1 1
ff 01 0 00 1 0 1 1 1
7f 7f 1 ff 0 f 1 1 1
ff ff 1 ff 1 f 1 1 1
34 1c 0 50 0 0 1 1 1
tried 131072 cases, mismatches 0
```

## Instrument settings

This exercise is not built, so no instrument is used. Fig. 2 draws the 5 cases of the run results in the same form as a logic analyzer screen.
It is not a waveform measured on hardware but a computed figure made from the run results: each change of the input is taken as 1 ms.
a and b are given in the table; the figure shows the answers (sum8 and sum4) and the carries.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/logic/12-parameter-generate.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Width-8 and width-4 answers (from Verilator)
device: generic
window: 5ms
signals:
  cin: pattern 00110 bit 1ms
  s0: pattern 00110 bit 1ms
  s1: pattern 00110 bit 1ms
  s2: pattern 00110 bit 1ms
  s3: pattern 00110 bit 1ms
  s4: pattern 10111 bit 1ms
  s5: pattern 00110 bit 1ms
  s6: pattern 00111 bit 1ms
  s7: pattern 00110 bit 1ms
  cout8: pattern 01010 bit 1ms
  t0: pattern 00110 bit 1ms
  t1: pattern 00110 bit 1ms
  t2: pattern 00110 bit 1ms
  t3: pattern 00110 bit 1ms
  cout4: pattern 11111 bit 1ms
  same4: pattern 11111 bit 1ms
  same8: pattern 11111 bit 1ms
buses:
  sum8: s7 s6 s5 s4 s3 s2 s1 s0 hex
  sum4: t3 t2 t1 t0 hex
```

</details>

## Values to check

| a | b | cin | Width-8 answer (cout8, sum8) | Width-4 answer (cout4, sum4) | same4 | same8 |
| --- | --- | --- | --- | --- | --- | --- |
| 0x0F | 0x01 | 0 | 0, 0x10 | 1, 0x0 | 1 | 1 |
| 0xFF | 0x01 | 0 | 1, 0x00 | 1, 0x0 | 1 | 1 |
| 0x7F | 0x7F | 1 | 0, 0xFF | 1, 0xF | 1 | 1 |
| 0xFF | 0xFF | 1 | 1, 0xFF | 1, 0xF | 1 | 1 |
| 0x34 | 0x1C | 0 | 0, 0x50 | 1, 0x0 | 1 | 1 |

- In row 1 the same input 0x0F + 0x01 gives 0x10 (no carry) at width 8, while at width 4 the low 4 bits F + 1 give 0x0 with a carry of 1. The width `N` decides the shape of the answer
- In row 2, 0xFF + 0x01 is 0x100 at width 8: sum8 is 0x00 and cout8 is 1
- In row 3, 0x7F + 0x7F + 1 = 0xFF, and the width-8 carry is 0
- In every row same4 and same8 are 1. The full-adder version and the `+` version agreed in the 5 cases
- Trying every 8-bit a, b and cin (2 to the 17th = 131072 cases) gave 0 mismatches. The width-4 answers also all matched the low 4 bits of a and b added in C++
- To widen the adder, only the caller's `#(.N(...))` changes; the body of `adder_n` is not touched

## Verification by simulation

The tools are Verilator 5.042 (the testbench of the text, `sim/12-parameter-generate-tb.cpp`, built and run with `--cc --exe --build`) and Icarus Verilog 12.0. The circuit is in `sim/12-parameter-generate.v`.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint | no warnings | no warnings (`--top-module adder_param_cmp`) | Agrees |
| sum8, cout8, sum4, cout4 for the 5 cases | table in the text | same | Agrees |
| exhaustive | 131072 cases, 0 mismatches | 131072 cases, 0 mismatches | Agrees |
| patterns of Fig. 2 | s0–s7, t0–t3, cout8 and others | match the computed sequence | Agrees |

The heading line of the run output is `# a b cin sum8 cout8 sum4 cout4 same4 same8` (as shown in the text).

## Sources

Original work.

See also: [Verilog (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Verilog)
