---
book: fpga
chapter: 8
id: 8-18
title: Comparing the results of open tools and vendor tools
tier: 200
source: 自作
board: BB
device: FPGA
ja: b12b18c7140f75cd4717645d342eb6b1cdc18851
---

# 8-18 Comparing the results of open tools and vendor tools

> [!WARNING]
> **This exercise was only half run.** The open-tool side (yosys, nextpnr, gowin_pack) was actually run on a PC to get the numbers.
> **The vendor tool (Gowin EDA) is not installed here and has never been run.** Every cell for the vendor tool is "measure and write",
> with no fixed number. Programming and the comparison of behavior on hardware have not been run either.

This book has taken Chapter 8 from synthesis to programming with **open tools** (tools whose insides are public) (8-4).
FPGA vendors also distribute their own tools. For the FPGA of the Tang Nano 9K, that is Gowin's **Gowin EDA**.
Passing the same Verilog and the same constraints file through both does not give the same number of LUTs or the same estimate of the maximum frequency.
This exercise decides what to compare and how, and takes the numbers for the open-tool side. The vendor-tool side is left blank with the steps written out.

There are no Analog Discovery 3 settings and no `logic` figure (the main point is comparing tool output, and the signal shapes are the same as in 8-13).
The wiring diagram shows the wiring for programming the two `.fs` files and measuring the three frequencies of 8-13 (step 4 of the procedure below) (Fig. 2).

## Two paths

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/plantuml/18-open-vs-vendor.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 From the same Verilog and .cst, two paths make a bitstream (.fs)

rectangle "Verilog\n+ constraints file (.cst)" as SRC
rectangle "yosys\nsynth_gowin" as Y #E6F4EA
rectangle "nextpnr-himbaechel" as N #E6F4EA
rectangle "gowin_pack\n(Apicula)" as P #E6F4EA
rectangle "Gowin EDA\n(synthesis, place-and-route,\nbitstream)" as G #FFF8E1
rectangle ".fs" as FS1
rectangle ".fs" as FS2
rectangle "program with\nopenFPGALoader" as L

SRC --> Y
Y --> N
N --> P
P --> FS1
SRC --> G
G --> FS2
FS1 --> L
FS2 --> L
@enduml
```

</details>

| Stage | Open tools (this book) | Vendor tool |
| --- | --- | --- |
| Synthesis | `synth_gowin` of yosys | Gowin EDA |
| Place-and-route | nextpnr-himbaechel | Gowin EDA |
| Bitstream | `gowin_pack` (Apicula. The layout of the settings inside the FPGA was worked out by investigation, not from vendor documents) | Gowin EDA |
| Programming | openFPGALoader | Gowin's Programmer (this book sticks to openFPGALoader. 8-3) |
| Watching inside signals | write it yourself (8-16) | GAO (8-16) |
| Availability | free. All in OSS CAD Suite (0-10) | the Standard edition needs a license. The Education edition is free, with fewer supported FPGAs and IP (Sipeed's guide) |
| Insides | readable | not readable |

The notation of the constraints file (`.cst`) is Gowin's, and nextpnr reads it (8-5). The same file can be given to both.

## What to compare

| What to compare | Where it appears in the open tools | Why compare it |
| --- | --- | --- |
| Counts of LUT4, ALU, DFF and block RAM | `Device utilisation` of nextpnr (8-8) | shows the skill of synthesis. The number of FFs is set by the circuit, so it should be the same for both (8-8) |
| Estimated maximum frequency | `Max frequency` of nextpnr (9-3) | the delay models differ. The vendor tool computes with the vendor's delay data |
| Time to run the tools | (timed by hand) | affects how often you can rewrite and try |
| Whether it runs on hardware, and the measured frequency | AD3 (8-7) | the real thing, not an estimate |

**Numbers vary even within one tool.** The number of LUTs changes with the yosys version (8-8), and the maximum frequency in nextpnr changes with the random seed of placement (`--seed`) (9-3).
Before talking about a difference between tools, know the size of the variation within one of them.

## Running the open-tool side

The three circuits of this chapter were passed with the same commands (8-4). The tools are yosys 0.70+16 and nextpnr-himbaechel 0.11.1-63, with `--freq 27`.
nextpnr was run 3 times with `--seed` 1, 2 and 3.

```bash
# bash on WSL2
yosys -p "read_verilog top_div.v clkdiv.v; synth_gowin -top top_div -json div.json"
for s in 1 2 3; do
  nextpnr-himbaechel --json div.json --write div-p$s.json \
      --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=top.cst --freq 27 --seed $s
done
gowin_pack -d GW1N-9C -o div.fs div-p1.json
```

| Circuit | LUT4 | ALU | DFF | BSRAM | Maximum frequency (seed 1 / 2 / 3) |
| --- | --- | --- | --- | --- | --- |
| Blinker of 8-4 (`top`) | 42 | 26 | 25 | 0 | 153.44 / 167.62 / 167.79 MHz |
| Divider of 8-13 (`top_div`) | 75 | 42 | 21 | 0 | 225.58 / 212.22 / 225.07 MHz |
| Inside logic analyzer of 8-16 (`top_ila`) | 574 | 210 | 296 | 2 | 140.77 / 131.39 / 137.06 MHz |

- The resource counts did not change with the seed (the same all 3 times). What changes is the placement and the maximum frequency that follows from it
- **The maximum frequency varied by 6–10 % from the seed alone** (8-4 from 153.44 to 167.79 MHz, 8-16 from 131.39 to 140.77 MHz). A difference between tools smaller than this cannot be called a difference
- The `.fs` size is 2,069,320 bytes for 8-4 and 8-13, and 3,556,680 bytes for 8-16, which uses block RAM. How the contents are packed is up to the tool, so the vendor tool's `.fs` is not necessarily the same size
- On this PC, each took under 1 second for synthesis, under 5 seconds for 3 place-and-route runs, and about 2 seconds for `gowin_pack` (rough guide. Varies with the PC)

## The vendor-tool side — steps only

Gowin EDA is not available here, so take the numbers with the following steps and add them next to the table above.

1. In Gowin EDA (first check that the Education edition offers the Tang Nano 9K's FPGA), make a new project and set the FPGA to `GW1NR-LV9QN88PC6/I5`.
   The table in Sipeed's guide gives the Tang Nano 9K as this model number and `GW1NR-9C`
2. Add the Verilog and `.cst` of the three circuits above as they are, and specify the name of the top module
3. Run synthesis and place-and-route, and copy the resource table (LUT, ALU, FF, block RAM) and the maximum frequency of the timing report. For how to write the 27 MHz clock constraint, see 9-9
4. Program the resulting `.fs` with openFPGALoader (8-4), measure the 3 MHz, 1 MHz and 100 kHz of 8-13 with the AD3, and see whether they have the same frequencies as the `.fs` of the open tools

| Circuit | LUT | ALU | FF | BSRAM | Maximum frequency | Frequency on hardware |
| --- | --- | --- | --- | --- | --- | --- |
| Blinker of 8-4 | measure and write | measure and write | measure and write | measure and write | measure and write | measure and write |
| Divider of 8-13 | measure and write | measure and write | measure and write | measure and write | measure and write | measure and write |
| Logic analyzer of 8-16 | measure and write | measure and write | measure and write | measure and write | measure and write | measure and write |

Points to watch when reading:

- **The number of FFs should be the same.** If not, one of them removed unused registers (8-23) or duplicated FFs. Follow the names in the report
- **The numbers of LUTs may differ.** The counting differs too: the `LUT4` of nextpnr includes the ALUs (8-8). Read first how the vendor tool's table counts
- **The maximum frequencies cannot be compared as they are, because the delay models differ.** Both are estimates. The real value is only known on hardware (the ring oscillator of 9-4 measures the delay of the FPGA)
- At 27 MHz, the three circuits above should have margin with either tool (over 4 times in the open-tool estimate). The difference matters when a fast clock from the PLL is used (8-10)

### Wiring for measuring the two `.fs` files

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/18-open-vs-vendor.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 Wired as in 8-13, j1-j3 to DIO0-DIO2
board: full
parts:
  U1: tang-nano-9k @ b1
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  D1: schottky c28 c31 1N5819 cap=below:1,0
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, DIO1, DIO2, GND]
wires:
  - BAT.+ -- a28 red
  - BAT.- -- -t29 black
  - a31 -- +t31 red
  - +t18 -- a18 red
  - a23 -- -t23 black
  - -t32 -- -b32 black
  - AD.GND -- -b29 black
  - AD.DIO0 -- j1 green
  - AD.DIO1 -- j2 yellow
  - AD.DIO2 -- j3 orange
```

</details>

- The wiring of Fig. 3 of 8-13 with the battery wiring of 8-3 added (D<sub>1</sub> stops reverse current when USB and the batteries are connected at the same time. Whether it runs on power fed into `5V` is not verified)
- Both `.fs` files are measured with the same wiring. Each programming needs the USB-C cable
- No figure for the Tang Nano 20K. This exercise compares the vendor tool on the 9K's FPGA (`GW1NR-LV9QN88PC6/I5`). The same comparison on the 20K would mean measuring again from the Gowin EDA side. The comparison of the 9K and the 20K with the open tools is 15-8

## Values to check

The open-tool side is tool output (not measured values). The vendor-tool side is "measure and write".

| Item | Value to check | Where it comes from |
| --- | --- | --- |
| LUT4, ALU, DFF and BSRAM of the three circuits | the table above (unchanged by the seed) | nextpnr 0.11.1-63 |
| Variation of the maximum frequency with the seed | 6–10 % (relative to the lowest value) | same (seeds 1–3) |
| Size of `.fs` | 2,069,320 bytes (8-4, 8-13), 3,556,680 bytes (8-16) | gowin_pack |
| Resource counts and maximum frequency of Gowin EDA | "measure and write" | the steps above |
| Frequencies of 8-13 when the two `.fs` files are programmed | "measure and write" | AD3 (the wiring of 8-13) |

## Verification by simulation

There is no new Verilog. `sim/04-blink-flow.v` `sim/04-blink-flow-blink.v` `sim/04-blink-flow.cst` of 8-4, `sim/13-divide-for-breadboard*.v` `.cst` of 8-13,
and `sim/16-internal-la-top.v` `sim/16-internal-la.cst` of 8-16 (with the `la` set of 12-6) were passed again with Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63 and gowin_pack.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| Resources of 8-4 and seeds 1–3 | LUT4 42, ALU 26, DFF 25, 153.44, 167.62, 167.79 MHz | same (IOB 4) | Agrees |
| Resources of 8-13 and seeds 1–3 | LUT4 75, ALU 42, DFF 21, 225.58, 212.22, 225.07 MHz | same (IOB 5) | Agrees |
| Resources of 8-16 and seeds 1–3 | LUT4 574, ALU 210, DFF 296, BSRAM 2, 140.77, 131.39, 137.06 MHz | same (IOB 9) | Agrees |
| Size of `.fs` | 2,069,320, 2,069,320, 3,556,680 | same | Agrees |
| Gowin EDA | (not run) | — | Not applicable |

The resource counts of 8-4 were the same as the `top` (0.69) row of the table of 8-8.

## Sources

Original work.

- Standard and Education editions of Gowin EDA, and the model numbers of the Tang Nano 9K's FPGA (`GW1NR-LV9QN88PC6/I5`, `GW1NR-9C`): Sipeed's [Install Gowin IDE](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-Doc/install-the-ide.html)
- Distribution of Gowin EDA and the Programmer: Gowin's [support page](https://www.gowinsemi.com/en/support/home/)
- Open tools: [Yosys](https://github.com/YosysHQ/yosys), [nextpnr](https://github.com/YosysHQ/nextpnr), [Apicula](https://github.com/YosysHQ/apicula), [openFPGALoader](https://github.com/trabucayre/openFPGALoader)
