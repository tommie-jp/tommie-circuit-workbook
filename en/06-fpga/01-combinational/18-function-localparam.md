---
book: fpga
chapter: 1
id: 1-18
title: Rewriting with function and localparam
tier: 200
source: 自作
board: —
device: SIM
ja: dcb05b4214ba8dfd156a581c5532d3d9f552f5d4
---

# 1-18 Rewriting with function and localparam

The 7-segment decoder of 1-8 listed the lighting patterns as binary numbers such as `7'b1011011`. Correct as they are, they do not show which segments light.
The priority encoder of 1-10 is for 4 inputs only; making it 8 inputs means adding lines to the `casez`.
In this exercise named constants, `localparam`, and small functions that can be called inside expressions, `function`, are used to rewrite the two in a form that is easy to read and whose width can be changed.
That the rewritten versions are the same circuits as the originals is checked with all inputs and with formal verification.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).

## Overview

- **`localparam`** is a named constant used only inside the module. Unlike the `parameter` of 1-12, it cannot be changed with `#(...)` on the calling side.
  It is used for values that should not be changed from outside (segment bit positions, state numbers and so on)
- **`function`** is a combinational part that takes inputs and returns one value. Unlike a module, it needs no instance name or port wires and can be called inside an expression as `seg7(v[3:0])`
  - The inside is written with `=`, as in `always @(*)`, and the return value goes into the function's name (`seg7`). If the name does not get a value on every path, the value is not decided, as in 1-13
  - Time (`#` or `@`) cannot be written. Anything that runs on a clock is made a module
  - Each call makes a circuit. Calling `seg7` twice puts two decoders side by side
- A `function` called only with constants is calculated at elaboration (1-12) (a constant function). It can be used to work out widths, as in `localparam W = clog2(N);`
- A `for` inside a `function` is also expanded into `N` copies of the circuit side by side. It does not repeat while running

## Logic diagram

Fig. 1 shows the shapes of the two rewrites. `seg7x2` calls the same function twice, and `pri_n` works out the width `W` from `N` before deciding the port widths.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/plantuml/18-function-localparam.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "seg7x2" {
  rectangle "v[7:4]" as VH #FFF8E1
  rectangle "v[3:0]" as VL #FFF8E1
  rectangle "seg7()\n(1st call)" as F1 #E8F0FE
  rectangle "seg7()\n(2nd call)" as F2 #E8F0FE
  rectangle "seg_hi[6:0]" as SH #E6F4EA
  rectangle "seg_lo[6:0]" as SL #E6F4EA
}
rectangle "pri_n #(N)" {
  rectangle "W = clog2(N)\n(calculated at elaboration)" as W #FDECEA
  rectangle "req[N-1:0]" as R #FFF8E1
  rectangle "prio()\na for loop checks N lines" as P #E8F0FE
  rectangle "{valid, code[W-1:0]}" as C #E6F4EA
}

VH --> F1
F1 --> SH
VL --> F2
F2 --> SL
R --> P
P --> C
W ..> C : sets the width
@enduml
```

</details>

- The first and second calls of `seg7()` become separate circuits. Synthesized for the Tang Nano 9K, one decoder of 1-8 was 7 LUT4s and `seg7x2` was 14 (table below)
- `clog2` does not become a circuit. At elaboration it becomes a number, 3 (N = 8) or 2 (N = 4), and is only used for the port widths

## Verilog

The 7-segment decoder. Each segment gets a name, and the segments to light for each digit are listed with OR.

```verilog
// seg7x2.v  the decoder of 1-8 rewritten with function and localparam, called for 2 digits (excerpt)
    // one bit per segment. Order {g, f, e, d, c, b, a}, 1 = lit (same as 1-8)
    localparam [6:0] SA = 7'b0000001;
    localparam [6:0] SB = 7'b0000010;
    // SC-SG have the same form, with the 1 bit moving up one place each

    // turns a 4-bit number into the OR of the segments to light
    function [6:0] seg7;
        input [3:0] d;
        begin
            case (d)
                4'h0:    seg7 = SA | SB | SC | SD | SE | SF;
                4'h1:    seg7 = SB | SC;
                4'h2:    seg7 = SA | SB | SD | SE | SG;
                // 4'h3-4'hE have the same form
                default: seg7 = SA | SE | SF | SG;   // 4'hF
            endcase
        end
    endfunction

    assign seg_hi = seg7(v[7:4]);
    assign seg_lo = seg7(v[3:0]);
```

- `4'h1: seg7 = SB | SC;` reads "1 lights b and c". It is the same value as `7'b0000110` of 1-8
- `default` doubles as the 4'hF line. With all 16 cases written and `default` added, the lint reports nothing left out (1-5)

The priority encoder whose width can be changed.

```verilog
// pri_n.v  the priority encoder of 1-10 rewritten as a function of width N
module pri_n #(
    parameter N = 8
) (
    input  wire [N-1:0]          req,
    output wire [clog2(N)-1:0]   code,
    output wire                  valid
);
    // number of bits needed to tell n things apart (a constant function, calculated at elaboration)
    function integer clog2;
        input integer n;
        integer k;
        begin
            clog2 = 0;
            for (k = n - 1; k > 0; k = k >> 1) clog2 = clog2 + 1;
        end
    endfunction

    localparam W = clog2(N);   // 3 if N = 8

    // looks from the bottom up and overwrites with the number of each 1 bit. What remains is the highest-numbered 1
    function [W:0] prio;       // {valid, code}
        input [N-1:0] r;
        integer i;
        begin
            prio = {(W + 1){1'b0}};
            for (i = 0; i < N; i = i + 1)
                if (r[i]) prio = {1'b1, i[W-1:0]};
        end
    endfunction

    assign {valid, code} = prio(req);
endmodule
```

- The `for` overwrites from the lowest number up, so what remains is the highest-numbered 1. It gives the same answer as the "check from the top down" `if / else if` of 1-10
- The return value is `W + 1` bits, `{valid, code}` put together. A function returns one value, so they are returned together and split outside
- `prio = {(W + 1){1'b0}};` is put in first. Without it the value is not decided when all inputs are 0
- The circuits compared against (`seg7_decoder` of 1-8, `pri_casez` of 1-10) and the box `fn_cmp` that puts them side by side are in `sim/18-function-localparam.v`

## Run it

`fn_cmp` puts `seg7x2` beside two decoders of 1-8, and `pri_n #(.N(4))` beside `pri_casez` of 1-10, and makes `same_seg` and `same_pri4` 1 when they agree.
The answer of `pri_n #(.N(8))` is compared with "the highest number of a 1 bit" worked out in C++. All values of `v` (256 cases) are tried.

```bash
# bash on WSL2
verilator --lint-only -Wall --top-module fn_cmp fn_cmp.v seg7x2.v pri_n.v seg7_decoder.v pri_casez.v
verilator -Wall --cc --exe --build --top-module fn_cmp fn_cmp.v seg7x2.v pri_n.v seg7_decoder.v pri_casez.v tb_fn_cmp.cpp
./obj_dir/Vfn_cmp
```

The lint passed with no warnings. The results of 8 examples and of the exhaustive test are as follows (hexadecimal).

```text
# v seg_hi seg_lo code8 valid8 same_seg same_pri4
00 3f 3f 0 0 1 1
01 3f 06 0 1 1 1
06 3f 7d 2 1 1 1
28 5b 7f 5 1 1 1
80 7f 3f 7 1 1 1
ff 71 71 7 1 1 1
13 06 4f 4 1 1 1
4a 66 77 6 1 1 1
256 cases tried, 0 mismatches
```

Trying to change a `localparam` from outside stops at elaboration. Passing `bad_override.v`, which writes `seg7x2 #(.SA(7'b1000000)) u (...)`, gave the following errors.

```text
bad_override.v:7: error: Cannot override localparam `SA` in `bad_override.u`.
%Error: bad_override.v:7:15: Instance attempts to override 'SA' as a parameter, but it is a local parameter
```

The first line is from Icarus Verilog, the second from the Verilator lint.

## Simulated waveforms

This exercise is not built, so no instrument is used. Fig. 2 draws the 8 examples of `pri_n #(.N(8))` in the same form as a logic analyzer screen.
It is not a measured waveform but a calculated figure made from the run, with one example taken as 1 ms. Cursor X1 is at `v = 0x13` (6.5 ms).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/logic/18-function-localparam.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 pri_n with N 8 gives the highest 1 bit
device: generic
window: 8ms
axis: ms
signals:
  r0: pattern 01000110 bit 1ms
  r1: pattern 00100111 bit 1ms
  r2: pattern 00100100 bit 1ms
  r3: pattern 00010101 bit 1ms
  r4: pattern 00000110 bit 1ms
  r5: pattern 00010100 bit 1ms
  r6: pattern 00000101 bit 1ms
  r7: pattern 00001100 bit 1ms
  c0: pattern 00011100 bit 1ms
  c1: pattern 00101101 bit 1ms
  c2: pattern 00011111 bit 1ms
  valid: pattern 01111111 bit 1ms
buses:
  req: r7..r0 hex
  code: c2..c0 dec
cursors: [6.5ms]
```

</details>

## Values to check (results of the run)

| v (req) | 1 bits | code8 | valid8 | seg_hi, seg_lo |
| --- | --- | --- | --- | --- |
| 0x00 | none | 0 | 0 | 0x3F, 0x3F ("0", "0") |
| 0x01 | 0 | 0 | 1 | 0x3F, 0x06 ("0", "1") |
| 0x06 | 1, 2 | 2 | 1 | 0x3F, 0x7D |
| 0x28 | 3, 5 | 5 | 1 | 0x5B, 0x7F |
| 0x80 | 7 | 7 | 1 | 0x7F, 0x3F |
| 0xFF | all | 7 | 1 | 0x71, 0x71 ("F", "F") |
| 0x13 (X1) | 0, 1, 4 | 4 | 1 | 0x06, 0x4F |
| 0x4A | 1, 3, 6 | 6 | 1 | 0x66, 0x77 |

- 0x00 and 0x01 both have code8 0; only valid8 differs (the same reason `valid` is needed in 1-10)
- The seg values are the same as the table of 1-8. `same_seg` was 1 for all 256 cases
- Rewriting does not change the circuit. Yosys 0.70+16 `sat` proved that `same_seg` and `same_pri4` are always 1 (`SAT proof finished - no model found: SUCCESS!`).
  This means they agree not only for the inputs tried but for any input

| Circuit | LUTs from `synth_gowin` |
| --- | --- |
| `seg7_decoder` of 1-8 (1 digit) | 7 LUT4 |
| `seg7x2` (`seg7()` called twice) | 14 LUT4 |

- Even written as a function, each call makes one decoder the same size as in 1-8. The style is for people to read; it does not change the size of the circuit

## Verification by simulation

The tools are Verilator 5.042 (the testbench of the text, `sim/18-function-localparam-tb.cpp`, built with `--cc --exe --build` and run), Icarus Verilog 12.0 and Yosys 0.70+16.
The circuit is in `sim/18-function-localparam.v` (6 modules), and the example that tries to change a `localparam` in `sim/18-function-localparam-bad.v`.
The modules are side by side in one file, so `-Wno-DECLFILENAME` was added for the lint and the build.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (`seg7x2`, `pri_n`, `fn_cmp`) | no warnings | no warnings | Agrees |
| 8 examples | as shown in the text | the same | Agrees |
| exhaustive | 256 cases, 0 mismatches | 256 cases, 0 | Agrees |
| changing a `localparam` | an error in both tools | Icarus Verilog gives an error (exit code 3), Verilator `%Error` too | Agrees |
| formal verification (`prep -flatten`, `memory_map`, `sat -prove`) | always agree | `SUCCESS` | Agrees |
| `synth_gowin` | 7 and 14 LUT4 | the same | Agrees |
| pattern of Fig. 2 | req, code, valid | matches the run | Agrees |

The `memory_map` before `sat` was added to turn the ROM (`$mem_v2`) that Yosys made from the `case` table back into gates that `sat` can read.
The error output in the text omits the file locations (paths).

## Sources

Original work.

See also: [Verilog (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Verilog)
