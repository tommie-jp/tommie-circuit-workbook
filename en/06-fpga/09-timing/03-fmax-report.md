---
book: fpga
chapter: 9
id: 9-3
title: Maximum operating frequency — reading the timing report
tier: 100
source: 自作
board: —
device: FPGA
ja: cf6d26d9000d7717e7cfd9c8d8ab0ac4e5254a22
---

# 9-3 Maximum operating frequency — reading the timing report

> [!WARNING]
> **Every number in this exercise is an estimate from place-and-route (nextpnr) on a PC. Nothing was measured on hardware.**
> Synthesis and place-and-route were run on a local PC and the nextpnr report was read. Whether the delay values match a real FPGA has not been checked.
> To check on hardware, measure with the procedure in the last section and add the results to the table.

In 9-1 you saw the window around the clock edge during which D must not move (setup and hold).
FPGA tools check whether this window is kept between every pair of flip-flops (FFs) in the circuit.
The fastest clock at which it is kept is the circuit's **maximum operating frequency**.

In this exercise you make the counter of 2-4 in 3 widths and read the following 3 things from the place-and-route report.

- What the maximum operating frequency is, in MHz
- Where the slowest path (the **critical path**) runs and how many ns it takes
- Why more bits make it slower

This exercise builds nothing, so it has no wiring diagram, no Analog Discovery 3 figure and no `logic` figure.

## Overview

- The delay of one path from FF to FF is the sum of the following 4 parts

| Section | What it is |
| --- | --- |
| clk-to-q | from the rising clock edge until the FF output Q changes |
| routing | the wire from the FF output to the input of the next element |
| logic | inside LUTs and adders (ALUs). Added for each one passed |
| setup | the time the D of the next FF must be settled before the rising edge (the setup of 9-1) |

- The length of one clock (the period) **must be longer than the delay of the slowest path**. If it is shorter, the next rising edge comes before D settles
- Maximum operating frequency = 1 ÷ delay of the slowest path. nextpnr prints this on the `Max frequency for clock` line
- Only the single slowest path matters. However fast the other paths are, the frequency does not go up
- `--freq` tells the tool the target frequency. Without it, the check is done at 12 MHz (8-4).
  The target is **the criterion for pass or fail**; it does not change the speed of the circuit itself ("Raising the target" below)

## Block diagram

Fig. 1 is the slowest path nextpnr reported for the 8-bit counter. The numbers are copied from the report below.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/plantuml/03-fmax-report.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Slowest path of the 8-bit counter. Total 3.22 ns (nextpnr estimate)

rectangle "FF Q\nclk-to-q 0.46" as Q #E8F0FE
rectangle "routing\n0.41" as W #FFF8E1
rectangle "carry chain (ALU)\nfirst 1.04\nthen 0.06 per bit × 6" as C #E6F4EA
rectangle "top SUM\n0.56" as S #E6F4EA
rectangle "FF D\nsetup 0.40" as D #F3E5F5

Q --> W
W --> C
C --> S
S --> D
@enduml
```

</details>

## Verilog

The counter is `counter.v` of 2-4 as it is. Only the top level, which lets you change the width `W`, is written here.
The output is one line, the most significant bit `msb`. If the intermediate bits were thrown away, the synthesis tool would remove the unused bits,
so only the "most significant bit", which needs all the bits, is brought out.

```verilog
// top_fmax.v  top level for finding the maximum operating frequency. Change W to list the values for each counter width
module top_fmax #(
    parameter W = 16
) (
    input  clk,        // pin 52. The board's 27 MHz
    input  rst_n,      // pin 4. The board's push button (0 when pressed)
    output msb         // pin 38. The most significant bit of the counter
);
    wire [W-1:0] count;

    counter #(.W(W)) u (.clk(clk), .rst(~rst_n), .count(count));

    assign msb = count[W-1];
endmodule
```

The constraints file `fmax.cst`. How to write it is in 8-5.

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "msb" 38;
IO_PORT "msb" IO_TYPE=LVCMOS33 DRIVE=8;
```

```bash
# bash on WSL2
verilator --lint-only -Wall top_fmax.v counter.v
```

Lint passed with 0 warnings.

## Synthesis and place-and-route

The tools are yosys 0.69+274 and nextpnr-himbaechel 0.11.1-54 from the OSS CAD Suite (8-3).
The width is changed with yosys's `chparam`.

```bash
# bash on WSL2
yosys -p "read_verilog top_fmax.v counter.v; chparam -set W 32 top_fmax; \
          synth_gowin -top top_fmax -json t32.json"
nextpnr-himbaechel --json t32.json --write p32.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C \
    --vopt cst=fmax.cst --freq 27
```

The results of 3 runs with `W` at 8, 16 and 32 are listed. "Maximum frequency" is the `Max frequency` value printed at the end of place-and-route.

| Width W | LUT4 | ALU | DFF | Maximum frequency (place-and-route estimate) | Slowest path |
| --- | --- | --- | --- | --- | --- |
| 8 | 12 | 10 | 8 | 310.75 MHz | 3.22 ns |
| 16 | 20 | 18 | 16 | 272.18 MHz | 3.67 ns |
| 32 | 36 | 34 | 32 | 218.05 MHz | 4.59 ns |

- All 3 PASSed at 27 MHz (period 37.04 ns). Even the slowest, 32 bits, has a margin of about 8 times 27 MHz
- Each time the width doubles, the maximum frequency drops. 8 → 16 added 0.45 ns, 16 → 32 added 0.92 ns.
  Both are about 0.06 ns per bit
- Calculating 1 ÷ 3.22 ns = 310.6 MHz agrees with the reported value within rounding

## Reading the report

Here is the report of the slowest path at 32 bits (lines of the same kind are omitted in the middle).

```text
Info: Critical path report for clock 'u.clk' (posedge -> posedge):
Info:       type curr  total name
Info:   clk-to-q  0.46  0.46 Source count_DFFR_Q_31.Q
Info:    routing  0.41  0.87 Net count[0] (23,16) -> (23,15)
Info:      logic  1.04  1.91 Source count_DFFR_Q_30_D_ALU_SUM_CIN_ALU_COUT.COUT
Info:      logic  0.06  1.97 Source count_DFFR_Q_30_D_ALU_SUM.COUT
Info:      logic  0.06  2.03 Source count_DFFR_Q_29_D_ALU_SUM.COUT
   ... (27 more lines of 0.06 ns)
Info:      logic  0.06  3.62 Source count_DFFR_Q_1_D_ALU_SUM.COUT
Info:      logic  0.56  4.19 Source count_DFFR_Q_D_ALU_SUM.SUM
Info:      setup  0.40  4.59 Source count_DFFR_Q.D
Info: 4.17 ns logic, 0.41 ns routing
Info: Max frequency for clock 'u.clk': 218.05 MHz (PASS at 27.00 MHz)
```

- `curr` is the delay of that section and `total` the sum from the start. The final `total`, 4.59 ns, is the delay of this path
- The path runs through **the carry chain of the adder**. In `r + 1`, the carry propagates bit by bit from the least significant to the most significant bit.
  Gowin FPGAs have dedicated circuitry (ALUs) that passes this chain quickly, at 0.06 ns per bit
- The first 1.04 ns of the path is from the input of the first ALU to its carry output. The wires along the chain (routing) come out as 0.00 ns in the nextpnr estimate
- The 0.41 ns of routing is only the one wire from the FF output to the entrance of the chain. It was the same for all 3 circuits
- More bits make the chain longer. That is why it gets slower

## Not the same every time

Place-and-route decides where to put elements by searching. Changing the random seed (`--seed`) changes the placement, and the numbers may change too.
The maximum frequency was compared with `--seed` 1–5 (without the option the values are 310.75, 272.18 and 218.05 MHz, the same as seeds 2–5 in the table).

| Width W | seed 1 | seed 2 | seed 3 | seed 4 | seed 5 |
| --- | --- | --- | --- | --- | --- |
| 8 | 316.36 | 310.75 | 310.75 | 310.75 | 310.75 |
| 16 | 272.18 | 272.18 | 272.18 | 272.18 | 272.18 |
| 32 | 218.05 | 220.80 | 218.05 | 218.05 | 218.05 |

The unit is MHz. Even the same circuit changed by about 1–2 % with the seed (a large circuit can change more). **When you write down a number, add the tool versions and the `--seed`.**

## Raising the target

Given `--freq 300`, the 32-bit counter's estimate of 218.05 MHz does not reach the target.

```text
ERROR: Max frequency for clock 'u.clk': 218.05 MHz (FAIL at 300.00 MHz)
```

nextpnr stopped with exit code 1 (the `--write` file `p300.json` was written).
**FAIL does not mean "the circuit breaks"; it means "the window is not expected to be kept at this target".**
Without `--freq`, the verdict is made at 12 MHz, so always pass the clock you actually use (27 on this board) (8-4).

## What these numbers do not say

- What comes out here is only the estimate for **paths from FF to FF driven by the clock `clk`**.
  It does not include the delays of signals coming in from pins or going out to pins (9-13)
- How well the nextpnr delay values match the delays of a real FPGA has not been checked in this exercise.
  They have not been compared with the report of Gowin's own tool (Gowin EDA) either
- Temperature, voltage and chip-to-chip variation are not included in this estimate. Leave a margin
- Verilator has no delays, so it cannot give these numbers (9-1)

## To check on hardware (measure and write it in)

1. The board's oscillator (27 MHz) runs at only 1/8 of the maximum frequency, so the limit cannot be seen.
   Make a clock faster than 27 MHz with the PLL inside the FPGA. This exercise does not cover how to use the PLL
2. **Divide** the circuit's output down to a speed the Logic tool of the AD3 can read before bringing it to the breadboard.
   Signals brought out to the breadboard must be 3 MHz or less (README)
3. Raise the clock in steps and watch whether the period of the counter output is as calculated (no missed counts).
   The frequency at which it stops agreeing with the calculation is a rough guide to the limit on hardware
4. Add the results to the table of this exercise as a "measured" column

## Values to check

Calculated values and tool estimates. Not measured on hardware.

| Item | Value to check | Where it came from |
| --- | --- | --- |
| Maximum frequency, 8 bits | 310.75 MHz | output of nextpnr 0.11.1-54 (default `--seed`) |
| Maximum frequency, 16 bits | 272.18 MHz | (same) |
| Maximum frequency, 32 bits | 218.05 MHz | (same) |
| Slowest path, 32 bits | 4.59 ns (logic 4.17 ns + routing 0.41 ns) | (same) |
| Delay of one ALU stage | 0.06 ns | (same) |
| Period of 27 MHz | 37.04 ns (calculated value) | 1 ÷ 27 MHz |
| Maximum frequency on hardware | measure and write it in | the procedure above |

## Verification by simulation

After checking lint and synthesis with Verilator 5.042 and Yosys 0.33, synthesis and place-and-route were run again with the commands of the text, using Yosys 0.70+16 and nextpnr-himbaechel 0.11.1-63 from the OSS CAD Suite
(`top_fmax.v` and `fmax.cst` of the text and `counter.v` of 2-4).
The files are `sim/03-fmax-report.v`, `sim/03-fmax-report-counter.v` and `sim/03-fmax-report.cst`.
`--seed` 1–5 and the case without the option were run. `gowin_pack` was not run (this exercise reads the report and programs nothing).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | 0 warnings | 0 | Agrees |
| maximum frequency (W = 8, 16, 32, no `--seed`) | 310.75, 272.18, 218.05 MHz | 310.75, 272.18, 218.05 MHz | Agrees |
| slowest path (W = 32) | 4.59 ns (logic 4.17 ns + routing 0.41 ns, including setup 0.40 ns) | the same. 0.46 (clk-to-q), 0.41 (routing), 1.04, the run of 0.06, 0.56, 0.40 (setup), total 4.59 ns, `4.17 ns logic, 0.41 ns routing` | Agrees |
| path for W = 8 | 3.22 ns | the same (the reciprocal of 310.75 MHz) | Agrees |
| `--seed` table (1–5) | W = 8: 316.36, 310.75, 310.75, 310.75, 310.75; W = 16: stays 272.18; W = 32: 218.05, 220.80, 218.05, 218.05, 218.05 | all 15 the same | Agrees |
| LUT4, ALU, DFF after place-and-route (nextpnr `Device utilisation`) | 12, 10, 8 / 20, 18, 16 / 36, 34, 32 | the same | Agrees |
| right after synthesis (yosys `stat`) | (the numbers in the table of the text are nextpnr values) | ALU 8, 16, 32; DFFR 8, 16, 32; LUT1 2 | a difference in counting, not in versions |
| `--freq 300` (W = 32) | FAIL, exit code 1, `p300.json` is written | `ERROR: Max frequency ... 218.05 MHz (FAIL at 300.00 MHz)`, exit code 1 | Agrees |

- The estimate printed partway through placement with `--freq 300` (193.27 MHz) is a different line from the final 218.05 MHz. The FAIL verdict is made on the final value
- nextpnr's ALU 10 is yosys's ALU 8 plus 2 (W = 16 and 32 also add 2 each). LUT4 12 is the 2 LUT1s plus the 10 ALUs (20 = 2 + 18, 36 = 2 + 34).
  Read the LUT4 and ALU in the table of the text as nextpnr's `Device utilisation` values
- No version differences appeared (Yosys 0.70+16 and nextpnr 0.11.1-63 gave the same numbers as the versions in the text)
- The maximum frequency on hardware (raised with the PLL and measured) needs hardware and was not checked

## Sources

Original work.

- Form of the `Max frequency` and critical path reports: output of nextpnr-himbaechel 0.11.1-54 (the same values confirmed on 0.11.1-63)
- How to invoke it (`--device`, `--vopt family`): the Tang Nano 9K section of the README of [Apicula](https://github.com/YosysHQ/apicula) (8-4)
- Setup and hold: 9-1
