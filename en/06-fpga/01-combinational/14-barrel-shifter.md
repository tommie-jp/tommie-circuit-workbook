---
book: fpga
chapter: 1
id: 1-14
title: Barrel shifter
tier: 200
source: 自作
board: —
device: SIM
ja: d36623dc4eb1f3afa0a6be23fd8f5c11c3416c5e
---

# 1-14 Barrel shifter

A circuit that shifts an 8-bit value by any amount from 0 to 7 bits at once (a barrel shifter) is written.
The shift register of 2-6 moves one bit per clock, so shifting by 7 bits takes 7 clocks.
A barrel shifter is a combinational circuit: change the shift amount `sh` and the answer comes out on the spot. This is what is inside a CPU's shift and rotate instructions.

The shift amount is split in binary into 1, 2 and 4, and three stages are stacked, each choosing to shift or not.
The same left shift is also written with the operator `<<` and with `case`, and the answers and the synthesized size are compared.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).

## Overview

- A **left shift** moves the bits to higher digits and puts 0 into the emptied lower digits. Bits pushed out at the top are thrown away. For an unsigned number it doubles, quadruples and so on
- A **left rotate** does not throw away the pushed-out bits but returns them to the lower digits. Rotating 8 times gives back the original
- The shift amount `sh` is 3 bits. `sh = 5` is 101 in binary, so "shift by 4" followed by "shift by 1" does it.
  Stage 1 handles 1 bit with `sh[0]`, stage 2 handles 2 bits with `sh[1]`, and stage 3 handles 4 bits with `sh[2]`
- Each stage is 8 of the 2-input multiplexers of 1-4 side by side. It chooses either the shifted value or the unshifted one. The 3 stages make 24
- The style that makes all 8 cases, one per shift amount, and chooses among them (`case`) needs an 8-input multiplexer per bit.
  For a width of `N` bits, the stage style needs `N × log2(N)` multiplexers and the make-them-all style `N × N` inputs' worth

## Logic diagram

Fig. 1 is the order of the stages. The inside of each stage is 8 of the 2-input multiplexers in the figure of 1-4 side by side.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/plantuml/14-barrel-shifter.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "din[7:0]" as D #FFF8E1
rectangle "stage 1\nif sh[0] is 1\nshift by 1 bit\n(8 multiplexers)" as S1 #E8F0FE
rectangle "stage 2\nif sh[1] is 1\nshift by 2 bits\n(8 multiplexers)" as S2 #E8F0FE
rectangle "stage 3\nif sh[2] is 1\nshift by 4 bits\n(8 multiplexers)" as S3 #E8F0FE
rectangle "dout[7:0]" as Q #E6F4EA

D --> S1
S1 --> S2 : s1
S2 --> S3 : s2
S3 --> Q
@enduml
```

</details>

- In a left shift, each stage puts 0 into the emptied lower digits (1 in stage 1, 2 in stage 2, 4 in stage 3). Those 7 are "the original bit if `sh` is 0, 0 if it is 1",
  so they shrink from a multiplexer to an AND with one NOT (the synthesis table below)
- In a left rotate, the pushed-out bits go round to the lower digits instead of 0. Every one stays a multiplexer

## Verilog

```verilog
// barrel_shl.v  8-bit left shift. Three stages that shift by 1, 2 and 4 bits
module barrel_shl (
    input  wire [7:0] din,
    input  wire [2:0] sh,
    output wire [7:0] dout
);
    wire [7:0] s1 = sh[0] ? {din[6:0], 1'b0}  : din;   // stage 1: 1 bit
    wire [7:0] s2 = sh[1] ? {s1[5:0],  2'b00} : s1;    // stage 2: 2 bits
    assign dout   = sh[2] ? {s2[3:0],  4'h0}  : s2;    // stage 3: 4 bits
endmodule
```

```verilog
// barrel_rol.v  8-bit left rotate. Pushed-out bits come back in from the right
module barrel_rol (
    input  wire [7:0] din,
    input  wire [2:0] sh,
    output wire [7:0] dout
);
    wire [7:0] s1 = sh[0] ? {din[6:0], din[7]}   : din;
    wire [7:0] s2 = sh[1] ? {s1[5:0],  s1[7:6]}  : s1;
    assign dout   = sh[2] ? {s2[3:0],  s2[7:4]}  : s2;
endmodule
```

- The concatenation `{din[6:0], 1'b0}` packs the lower 7 bits up by one and adds 0 at the bottom (1-3). The rotate brings `din[7]` round instead of 0
- `wire [7:0] s1 = …;` is the style that puts the declaration and the `assign` on one line
- The two compared against are `shl_op`, written with the operator (`assign dout = din << sh;`), and `shl_case`, which lists the 8 cases
  (each line of `case (sh)` writes the finished shift, such as `{din[4:0], 3'b0}`). The full text, and the box `barrel_cmp` that puts the 4 side by side, are in `sim/14-barrel-shifter.v`

## Run it

`barrel_cmp` makes `same` 1 when the 3 left shifts agree. The testbench outputs `din = 0xB5` shifted by 0–7,
then compares all `din` and `sh` (256 × 8 = 2048 cases) with the left shift and left rotate calculated in C++.

```cpp
// tb_barrel_cmp.cpp  (excerpt)
    for (int s = 0; s < 8; s++) {
        top.din = 0xB5;
        top.sh = s;
        top.eval();
        std::printf("%d %02x %02x %d\n", s, top.shl, top.rol, top.same);
    }
    // exhaustive: expected values are C++ (d << s) & 0xFF and the rotate (d << s) | (d >> (8 - s))
```

```bash
# bash on WSL2
verilator --lint-only -Wall --top-module barrel_cmp barrel_cmp.v barrel_shl.v barrel_rol.v shl_op.v shl_case.v
verilator -Wall --cc --exe --build --top-module barrel_cmp barrel_cmp.v barrel_shl.v barrel_rol.v shl_op.v shl_case.v tb_barrel_cmp.cpp
./obj_dir/Vbarrel_cmp
```

The lint passed with no warnings. The result of the run is as follows (hexadecimal).

```text
# sh shl rol same
0 b5 b5 1
1 6a 6b 1
2 d4 d6 1
3 a8 ad 1
4 50 5b 1
5 a0 b6 1
6 40 6d 1
7 80 da 1
2048 cases tried, 0 mismatches
```

## Simulated waveforms

This exercise is not built, so no instrument is used. Fig. 2 draws the result of the left rotate in the same form as a logic analyzer screen.
It is not a measured waveform but a calculated figure made from the run, with each step of `sh` taken as 1 ms. Cursor X1 is in the middle of `sh` = 3 (3.5 ms).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/01-combinational/logic/14-barrel-shifter.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 din 0xB5 rotated left by sh (from the run)
device: generic
window: 8ms
axis: ms
signals:
  sh0: pattern 01010101 bit 1ms
  sh1: pattern 00110011 bit 1ms
  sh2: pattern 00001111 bit 1ms
  r0: pattern 11011010 bit 1ms
  r1: pattern 01101101 bit 1ms
  r2: pattern 10110110 bit 1ms
  r3: pattern 01011011 bit 1ms
  r4: pattern 10101101 bit 1ms
  r5: pattern 11010110 bit 1ms
  r6: pattern 01101011 bit 1ms
  r7: pattern 10110101 bit 1ms
buses:
  sh: sh2..sh0 dec
  rol: r7..r0 hex
cursors: [3.5ms]
```

</details>

- Each lane takes over the pattern of the lane below it 1 ms later (r1 at 1–8 ms is the same as r0 at 0–7 ms). The bits go round one digit up at a time
- A bit pushed out of r7 appears in r0 in the next 1 ms. This is the rotate

## Values to check (results of the run)

For `din = 0xB5` (1011 0101 in binary).

| sh | Left shift `shl` | Left rotate `rol` | same |
| --- | --- | --- | --- |
| 0 | 0xB5 | 0xB5 | 1 |
| 1 | 0x6A | 0x6B | 1 |
| 2 | 0xD4 | 0xD6 | 1 |
| 3 (X1) | 0xA8 | 0xAD | 1 |
| 4 | 0x50 | 0x5B | 1 |
| 5 | 0xA0 | 0xB6 | 1 |
| 6 | 0x40 | 0x6D | 1 |
| 7 | 0x80 | 0xDA | 1 |

- At `sh = 1`, the left shift is 0x6A and the left rotate 0x6B. They differ only in the lowest bit: the rotate brought the pushed-out top 1 back to the bottom
- The rotate at `sh = 4`, 0x5B, is 0xB5 with its upper and lower 4 bits swapped
- In all 2048 cases the stage version, `<<` and `case` agreed, and they also agreed with the C++ calculation

Synthesized size (Yosys 0.70+16. `synth` gives generic gates, `synth_gowin` the LUTs of the Tang Nano 9K. The 19 input and output buffers are excluded).

| Circuit | `synth` cells | Breakdown | `synth_gowin` |
| --- | --- | --- | --- |
| `barrel_shl` (stages) | 26 | 17 `$_MUX_`, 6 `$_AND_`, 1 `$_ANDNOT_`, 2 `$_NOT_` | 31 LUT, 12 MUX2 |
| `shl_op` (`<<`) | 26 | 17 `$_MUX_`, 6 `$_AND_`, 1 `$_ANDNOT_`, 2 `$_NOT_` | 31 LUT, 12 MUX2 |
| `shl_case` (8 cases) | 71 | 41 `$_NAND_`, 25 `$_AND_` and others | 56 LUT, 39 MUX2 |
| `barrel_rol` (stages) | 24 | 24 `$_MUX_` | 88 LUT, 64 MUX2 |

- The stage version of the left rotate has exactly 24 `$_MUX_` = 8 × 3 stages, just the number in Fig. 1
- In the left shift, the 7 whose other choice is 0 shrank to 6 `$_AND_` and 1 `$_ANDNOT_` (passes the original bit only when `sh` is 0). 7 = 1 + 2 + 4, the total of the digits emptied in each stage. The other 2, `$_NOT_`, invert `sh`
- Even written with `<<`, the synthesis tool made the same 26-cell circuit as the stage version. The `case` listing 8 cases came out 2.7 times larger, at 71 cells.
  The synthesis tool does not always rebuild it into stages by itself, so the way it is written decides the size

## Verification by simulation

The tools are Verilator 5.042 (the testbench of the text, `sim/14-barrel-shifter-tb.cpp`, built with `--cc --exe --build` and run) and Yosys 0.70+16.
The circuit is `sim/14-barrel-shifter.v` with 5 modules side by side. Because they are in one file, `-Wno-DECLFILENAME` was added for the lint and the build.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (each of the 5 modules) | no warnings | no warnings | Agrees |
| 0xB5 shifted by 0–7 | the table in the text | the same 8 lines | Agrees |
| exhaustive | 2048 cases, 0 mismatches | 2048 cases, 0 mismatches | Agrees |
| `synth` cells | 26, 26, 71, 24 | the same (the breakdown as in the table too) | Agrees |
| `synth_gowin` | the LUTs and MUX2s in the table | the same (`barrel_shl` is 9 LUT1, 4 LUT2, 9 LUT3, 9 LUT4, 9 MUX2_LUT5, 2 MUX2_LUT6, 1 MUX2_LUT7) | Agrees |
| pattern of Fig. 2 | r0–r7 and sh | matches the sequence made from the run | Agrees |

The `synth_gowin` numbers are from before place-and-route, not numbers from running on the Tang Nano 9K.

## Sources

Original work.

See also: [Barrel shifter (Wikipedia)](https://en.wikipedia.org/wiki/Barrel_shifter)
