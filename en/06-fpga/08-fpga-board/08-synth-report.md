---
book: fpga
chapter: 8
id: 8-8
title: Reading the synthesis report — counts of LUTs and flip-flops
tier: 100
source: 自作
board: —
device: FPGA
ja: 97c9b938e9631eac86a490f9de5b95fad16b956b
---

# 8-8 Reading the synthesis report — counts of LUTs and flip-flops

> [!WARNING]
> **This exercise needs no hardware.** Synthesis (yosys) and place-and-route (nextpnr) were actually run on a PC to get the numbers.
> This exercise does not program the board or measure with the AD3. All numbers are "synthesis results", not measured values.

This exercise **reads** the synthesis and place-and-route tables copied in 8-4. The answer to "does it fit on this board?" is in the synthesis report.

There is no wiring diagram, no Analog Discovery 3 and no `logic` figure (**an exercise with nothing to build**. It only reads tool output, with no wiring and no signals).

## The two places the report appears

The counts of LUTs and flip-flops (FFs) appear twice.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/plantuml/08-synth-report.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Counts appear in 2 places, stat right after synthesis and Device utilisation at the end of place-and-route

rectangle "Verilog" as V
rectangle "yosys\nsynth_gowin" as Y #FFF8E1
rectangle "stat\n(count per cell type)" as S #E6F4EA
rectangle "top.json" as J
rectangle "nextpnr-himbaechel" as N #FFF8E1
rectangle "Device utilisation\n(share of the FPGA)" as U #E6F4EA

V --> Y
Y --> S : 1st
Y --> J
J --> N
N --> U : 2nd
@enduml
```

</details>

| Place | What appears | What it shows |
| --- | --- | --- |
| `stat` of yosys | the count per cell type (`LUT4`, `DFFR`, `ALU` and so on) | which FPGA cells the circuit was split into |
| `Device utilisation` of nextpnr | amount used / amount in the FPGA | whether it fit, and what % it used |

## Reading the cell names

The names in `stat` are the cell names of the Gowin FPGA. Their meaning can be read from the descriptions in yosys's cell models (`share/yosys/gowin/cells_sim.v` of OSS CAD Suite).

| Name | What it is | Relation to 8-4 |
| --- | --- | --- |
| `LUT1`–`LUT4` | a LUT with 1–4 inputs (8-1). A function of up to 4 inputs fits in one | the comparison `cnt == LAST` and so on |
| `MUX2_LUT5`–`MUX2_LUT8` | a selector that picks one of two LUT outputs. Combines LUT4s to make functions of 5–8 inputs | functions that 4 inputs are not enough for |
| `ALU` | one bit of the dedicated carry circuit (8-1) | 24 of them for the 24 bits of `cnt + 1` |
| `DFF` `DFFE` | an FF. A name with `E` has a clock enable input (2-5) | `led` |
| `DFFR` `DFFS` | `R` is a **synchronous** reset that clears to 0 with the clock, `S` a synchronous set to 1 (2-3) | the `blink` of 8-4 is `DFFR` |
| `DFFC` `DFFP` | `C` is an **asynchronous** clear (to 0), `P` an asynchronous preset (to 1) (2-3) | the TD4 uses `negedge reset_n`, so `DFFC` |
| `IBUF` `OBUF` | buffers of the input and output pins | one per input and one per output |
| `GND` `VCC` | cells that make the constants 0 and 1 | not counted |

An FF name is `DFF` + the asynchronous type (`C` or `P`, or the synchronous `R` `S` if none) + `E` for enable. `DFFRE` is "an FF with a synchronous reset and a clock enable".

## Synthesizing three circuits

Synthesize the `top` of 8-4, the `top_td4` of 8-22 and the `seg7_decoder` of 1-8. The commands are the same as in 8-4.

```bash
# bash on WSL2
yosys -p "read_verilog top.v blink.v; synth_gowin -top top -json top.json; stat"
yosys -p "read_verilog top_td4.v blink.v TD4.v; synth_gowin -top top_td4 -json top_td4.json; stat"
yosys -p "read_verilog seg7_decoder.v; synth_gowin -top seg7_decoder; stat"
```

The `stat` tables, grouped into LUTs, selectors, ALUs, FFs and IO buffers. The tools were run in two versions: yosys 0.33 (`/usr/bin/yosys`), as written in 8-4 and 8-22, and yosys 0.69+274 of OSS CAD Suite (2026-10-10).

| Circuit | LUT (total of LUT1–4) | MUX2_LUT | ALU | FF | IBUF / OBUF |
| --- | --- | --- | --- | --- | --- |
| `seg7_decoder` | 7 / 7 | 0 / 0 | 0 / 0 | 0 / 0 | 4 / 7 |
| `top` (blinker of 8-4) | 20 / 16 | 10 / 5 | 24 / 24 | 25 / 25 | 2 / 2 |
| `top_td4` (8-22) | 50 / 28 | 7 / 0 | 30 / 29 | 35 / 35 | 6 / 9 |

Each cell is in the order "yosys 0.33 / yosys 0.69".

- **`seg7_decoder` has 7 LUT4s and 0 FFs.** Each of the 7 outputs depends only on the 4 inputs (`d[3:0]`), and each output becomes one LUT4.
  The 16 lines of the `case` in 1-8 are exactly the 16 rows inside the LUT (8-1)
- **`top` has 25 FFs**: the 24 bits of `cnt` and the 1 bit of `led`. There are also 24 ALUs. One bit of `cnt + 1` is one ALU
- **The number of FFs (the amount of memory the circuit holds) does not change with the version. The number of LUTs does.**
  `top_td4` fell from 50 to 28, and the selectors (`MUX2_LUT`) from 7 to 0. Both results come from the same Verilog
- **When you write numbers, add the tool version.** The numbers in 8-4, 8-7 and 8-22 of this book are from 0.33

## Comparing with the place-and-route report

Place-and-route was run with the same commands as in 8-4 (nextpnr-himbaechel 0.11.1-54), and the main lines were taken from the final `Device utilisation`.

```bash
# bash on WSL2
nextpnr-himbaechel --json top_td4.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C \
    --vopt cst=td4.cst --freq 27
```

| Circuit (from which yosys version) | IOB | LUT4 | MUX2_LUT5 / 6 / 7 | ALU | DFF |
| --- | --- | --- | --- | --- | --- |
| `top` (0.33) | 4 / 276 | 46 / 8,640 | 6 / 3 / 1 | 26 / 6,480 | 25 / 6,480 |
| `top` (0.69) | 4 / 276 | 42 / 8,640 | 4 / 1 / 0 | 26 / 6,480 | 25 / 6,480 |
| `top_td4` (0.33) | 15 / 276 | 86 / 8,640 | 5 / 2 / 0 | 36 / 6,480 | 35 / 6,480 |
| `top_td4` (0.69) | 15 / 276 | 62 / 8,640 | 0 / 0 / 0 | 34 / 6,480 | 35 / 6,480 |

The `stat` of `top_td4` (0.33) side by side with this table.

| Where to look | stat (yosys 0.33) | Device utilisation (nextpnr) |
| --- | --- | --- |
| LUT | 50 (LUT1 25, LUT2 8, LUT3 8, LUT4 9) | 86 LUT4 |
| ALU | 30 | 36 |
| FF | 35 | 35 |
| IO buffers | IBUF 6 + OBUF 9 = 15 | 15 IOB |

- **The `LUT4` line is LUTs plus ALUs.** 50 + 36 = 86. In the other five results (`top` with 0.33 and 0.69, `top_td4` with 0.69, and the two variants of 8-23) too,
  "LUTs of `stat` + ALUs of nextpnr = LUT4 of nextpnr" held (46 = 20 + 26, 42 = 16 + 26, 62 = 28 + 34, 92 = 56 + 36, 80 = 44 + 36).
  This addition is what "nextpnr counts differently from synthesis" in 8-4 means
- **nextpnr counts more ALUs than `stat`.** After place-and-route, ALUs with names containing `HEAD` or `DUMMY`
  had been added for each carry chain (read from the cell names in `pnr.json`). Why they are added (the internals of Apicula) has not been checked
- **`MUX2_LUT` (the cells that select LUT4 outputs) is not included in the `LUT4` count and is counted separately**
- **The share used is around 1 %.** The LUT4 of `top_td4` is 86 / 8,640, 1.0 % (0.33), and 62 / 8,640, 0.7 % (0.69).
  A small CPU like the TD4 is one hundredth of the Tang Nano 9K. This is the answer to "how much fits" in 8-2

## Steps for reading the report

1. Compare the total of the FFs (`DFF…`) in `stat` with the number of `reg` bits in the Verilog. **If there are fewer, registers the circuit does not read have disappeared** (an example is 8-23)
2. Add `LUT` and `ALU` and check that the sum matches the `LUT4` of nextpnr
3. Compare `IBUF` and `OBUF` with the number of inputs and outputs (the constraints file of 8-5)
4. Divide the amount used by the amount in the FPGA (LUT4 8,640, DFF 6,480. 8-2)

## Values to check

Synthesis and place-and-route results (not measured values). The tools are yosys 0.33 and 0.69+274, and nextpnr-himbaechel 0.11.1-54.

| Item | Value to check | Where it comes from |
| --- | --- | --- |
| LUT4 and FF of `seg7_decoder` | 7 and 0 | `stat` of yosys |
| FF and ALU of `top` (8-4) | 25 and 24 (independent of the version) | same |
| LUT of `top_td4` (8-22) | 50 (0.33), 28 (0.69) | same |
| Amount used by `top_td4` | LUT4 86 / 8,640 (0.33), 62 / 8,640 (0.69) | `Device utilisation` of nextpnr |
| LUT4 addition | LUTs of `stat` + ALUs of nextpnr = LUT4 of nextpnr | held in 6 results |

The numbers are tool output before programming, and do not change when the board is programmed.

## Verification by simulation

The `top.v` of 8-4, the `top_td4.v` of 8-22 and the `seg7_decoder.v` of 1-8 were synthesized again with Yosys 0.33, Yosys 0.70+16 and nextpnr-himbaechel 0.11.1-63. No new Verilog was written, so nothing is in `sim/`.
`TD4_b.v` is the one with 3 lines of the ROM changed in 8-23.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| `seg7_decoder` | LUT 7, FF 0, IBUF 4, OBUF 7 | same (LUT4 × 7) | Agrees |
| `top` (8-4) | LUT 20, MUX 10, ALU 24, FF 25, IBUF 2, OBUF 2 | same | Agrees |
| `top_td4` (8-22) | LUT 50, MUX 7, ALU 30, FF 35, IBUF 6, OBUF 9 | same | Agrees |
| LUT / MUX2_LUT / ALU / FF of `stat` with yosys 0.70+16 | `seg7_decoder` 7, 0, 0, 0, `top` 16, 5, 24, 25, `top_td4` 28, 0, 29, 35 | same | Agrees |
| nextpnr `top` | 0.33: LUT4 46, MUX 6/3/1, ALU 26, DFF 25. 0.69: 42, 4/1/0, 26, 25 | same (IOB 4) | Agrees |
| nextpnr `top_td4` | 0.33: LUT4 86, MUX 5/2/0, ALU 36, DFF 35. 0.69: 62, 0/0/0, 34, 35 | same (IOB 15) | Agrees |
| "LUT4 = LUTs of stat + ALUs of nextpnr" | 20 + 26 = 46, 16 + 26 = 42, 50 + 36 = 86, 28 + 34 = 62 | same. Also 56 + 36 = 92 (0.33) and 44 + 36 = 80 (0.70+16) with `TD4_b.v` | Agrees |

For the 0.69 column of the tables, the 0.70+16 used here gave the same numbers as the 0.69+274 of the text.

## Sources

Original work.

- Cell names and meanings (asynchronous clear of `DFFC`, synchronous reset of `DFFR`, `ALU` and others): the models in
  `share/yosys/gowin/cells_sim.v` of the yosys in OSS CAD Suite (2026-10-10), and the comments in it
- `TD4.v`: `verilator-TD4/TD4.v` of [tommie-jp/Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4). Originally
  [asfdrwe/simpleTD4](https://github.com/asfdrwe/simpleTD4) (MIT license)
- Commands (`synth_gowin`, `--device` and `--vopt family` of nextpnr): the same as 8-4. The Tang Nano 9K section of the [Apicula](https://github.com/YosysHQ/apicula) README
- Size (LUT4 8,640, FF 6,480): the table of 8-2 (Sipeed's [Tang Nano 9K page](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html))
