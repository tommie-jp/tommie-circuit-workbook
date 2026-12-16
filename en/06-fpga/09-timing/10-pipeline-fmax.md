---
book: fpga
chapter: 9
id: 9-10
title: Raising the maximum frequency with a pipeline
tier: 200
source: 自作
board: —
device: FPGA
ja: b99f15489ccb1887a0f4cd9f289c0d4f95c29ba6
---

# 9-10 Raising the maximum frequency with a pipeline

> [!WARNING]
> **Every maximum frequency in this exercise is an estimate from place-and-route (nextpnr) on a PC. Nothing was measured on hardware.**
> The correctness of the values was checked with Icarus Verilog. Synthesis, place-and-route and bitstream generation were run on a local PC; nothing was programmed.

In 9-3 you saw that the maximum operating frequency is set by **the single slowest path**. In 9-9, missing the target gave FAIL.
One way to reach the target is a **pipeline**: put FFs in the middle of a long combinational path to cut it short, and reduce the work done in one clock.

In this exercise you build the sum of 8 32-bit numbers in 2 circuits, one that adds in 1 clock and one split into 3 stages, and compare

- the maximum frequency (nextpnr estimate)
- the number of clocks until the answer comes out (latency)
- the number of FFs and LUTs used

This exercise builds nothing (it reads simulation and place-and-route reports), so it has no wiring diagram, no Analog Discovery 3 figure and no `logic` figure.

## Overview

- Adding 8 numbers in 1 clock puts 7 additions (a tree of 3 levels, depending on the arrangement) between FF and FF
- Add 2 at a time and cut with FFs, add those sums 2 at a time and cut, then do the last addition. Between stages there is only one addition
- **The period gets shorter, but the answer comes out 2 clocks later**. Feed 8 new numbers every clock and one sum comes out every clock (the work per second grows by the ratio of the frequencies)
- FFs are needed between stages. The 4 pairwise sums (128 bits) and the 2 sums of 4 (64 bits) add 192
- Other circuits must not mistake the delayed values for ones from the same moment. Delay the control signals by the same number of stages (2-19)

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/plantuml/10-pipeline-fmax.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Top: 3 stages (one addition per stage). Bottom: everything in 1 clock

rectangle "x (FF)\n32 bits × 8" as X0 #E8F0FE
rectangle "7 additions\n(within 1 clock)" as A0 #FFF8E1
rectangle "y (FF)" as Y0 #F3E5F5
X0 --> A0
A0 --> Y0

rectangle "x (FF)\n32 bits × 8" as X1 #E8F0FE
rectangle "add in pairs\n4 sums" as P1 #FFF8E1
rectangle "s1 (FF)\n32 × 4" as S1 #F3E5F5
rectangle "add in pairs\n2 sums" as P2 #FFF8E1
rectangle "s2 (FF)\n32 × 2" as S2 #F3E5F5
rectangle "the last one" as P3 #FFF8E1
rectangle "y (FF)" as Y1 #F3E5F5
X1 --> P1
P1 --> S1
S1 --> P2
P2 --> S2
S2 --> P3
P3 --> Y1
@enduml
```

</details>

## Verilog

The full text is `sim/10-pipeline.v`. The main part of the 3-stage side:

```verilog
// sum8_pipe.v (excerpt)  add 2 at a time and cut with FFs at each stage
    always @(posedge clk) begin
        for (i = 0; i < 4; i = i + 1)
            s1[i] <= x[64*i +: 32] + x[64*i + 32 +: 32];   // stage 1
        s2[0] <= s1[0] + s1[1];                              // stage 2
        s2[1] <= s1[2] + s1[3];
        y     <= s2[0] + s2[1];                              // stage 3
    end
```

The side that adds in 1 clock (`sum8`) is the single line `y <= x[31:0] + x[63:32] + … + x[255:224];`.

So that synthesis does not remove bits, the top level `top_sum8` (`sim/10-pipeline-top.v`) shifts bits one at a time from one pin (`si`) into a 256-bit shift register
and outputs the XOR of the 32 bits of the sum on one pin (`so`). With `PIPE` 0 it uses `sum8`, with 1 `sum8_pipe`. The constraints are in `sim/10-pipeline.cst`.

## Testbench

`sim/10-pipeline-tb.v`. At 27 MHz, the same `x` goes into both circuits. The 1st time it is eight ones (sum 8), the 2nd time eight 0xFFFFFFFFs
(overflowing to 0xFFFFFFF8), and the remaining 10 times `$random`. The output of `sum8` 1 clock later and of `sum8_pipe` 3 clocks later is compared with the sum computed in the testbench.

```bash
# bash on WSL2
iverilog -g2012 -Wall -o sum8.out sum8.v tb_sum8.v
vvp -n sum8.out
```

```text
clock 2: sum8 = 0x00000008
clock 3: sum8 = 0xfffffff8
clock 4: sum8_pipe = 0x00000008
clock 5: sum8_pipe = 0xfffffff8
matches 24, mismatches 0
```

"clock N" is the Nth rising edge from the start. The first `x` was fed after the 1st rising edge, so `sum8` gave its sum on the 2nd rising edge.
The same value came out of `sum8_pipe` exactly 2 clocks later. 12 times × 2 circuits: all 24 matched.

## Synthesis and place-and-route

Yosys 0.70+16 and nextpnr-himbaechel 0.11.1-179 from the OSS CAD Suite (`--freq 27`). `PIPE` is changed with Yosys's `chparam` (9-3).

```bash
# bash on WSL2
yosys -p "read_verilog top_sum8.v sum8.v; chparam -set PIPE 1 top_sum8; \
          synth_gowin -top top_sum8 -json s1.json"
nextpnr-himbaechel --json s1.json --write ps1.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=sum8.cst --freq 27
```

| Circuit | Maximum frequency | Slowest path | LUT4 | ALU | DFF | Latency |
| --- | --- | --- | --- | --- | --- | --- |
| `sum8` (1 clock) | 77.15 MHz | 12.96 ns (logic 7.29 + routing 5.67) | 589 | 34 | 288 | 1 clock |
| `sum8_pipe` (3 stages) | 147.97 MHz | 6.76 ns (logic 4.63 + routing 2.13) | 251 | 238 | 480 | 3 clocks |

- The maximum frequency became 1.92 times. Even with 3 stages it does not become 3 times, because the one 32-bit addition left in each stage (the carry chain, 9-3) and the clk-to-q and setup of the FFs remain
- DFF grew by 192 (288 → 480): exactly the 128 of `s1` and the 64 of `s2`
- **LUT4 went down** (589 → 251). Yosys turned the one-line expression into a single addition of 8 numbers (`$macc`) and built much of it from LUTs.
  The pairwise `+` went onto the Gowin carry chain (ALU) (34 → 238). How you write it changes the elements the tool uses
- The routing delay dropped from 5.67 ns to 2.13 ns. Small additions fit in a narrow area, and the wires get shorter
- At 27 MHz (period 37.04 ns), either one is in time. The pipeline is needed when the target exceeds 77 MHz (when you want to turn the FAIL of 9-9 into PASS)

`gowin_pack` produced bitstreams for both (programming not done).

## Values to check

| Item | Value | Where it came from |
| --- | --- | --- |
| Times the sum matched | 24 / 24 | Icarus Verilog |
| Delay of `sum8_pipe` | 2 clocks later than `sum8` | (same) |
| Maximum frequency | 77.15 MHz → 147.97 MHz | nextpnr 0.11.1-179 estimate (default `--seed`) |
| Number of DFFs | 288 → 480 | (same) |
| Maximum frequency on hardware | measure and write it in | the procedure in "To check on hardware" of 9-3 (raise with the PLL) |

## Verification by simulation

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (Verilator 5.042, `-Wall`, `top_sum8` with `PIPE` 0 and 1) | 0 warnings | 0 (`-Wno-DECLFILENAME` added) | Agrees |
| testbench (Icarus Verilog 12.0, `-Wall`) | the 5 lines of the `text` block in the text | the same | Agrees |
| place-and-route (`PIPE` = 0, 1) | maximum frequency, path, LUT4, ALU, DFF of the table | the same (the final `Max frequency` line after routing. The estimates right after placement are 100.39 and 130.55 MHz) | Agrees |
| `$macc` | the one-line expression is merged into one addition | `creating $macc model` appeared for the `+` of `sum8` in Yosys's `ALUMACC` pass | Agrees |
| `gowin_pack` | a bitstream is produced | `.fs` produced for both | Agrees |

Numbers not checked: the maximum frequency on hardware. The spread with different `--seed` values (it moved by 20–30 % in 9-3).

## Sources

Original work. Cutting a combinational path with a pipeline is a standard technique in digital circuit design.

See also: [Pipeline (computing) (Wikipedia)](https://en.wikipedia.org/wiki/Pipeline_(computing)), [nextpnr](https://github.com/YosysHQ/nextpnr), [Icarus Verilog](https://steveicarus.github.io/iverilog/)
