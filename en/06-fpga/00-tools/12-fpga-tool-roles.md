---
book: fpga
chapter: 0
id: 0-12
title: The roles of the FPGA tools — what Yosys, nextpnr, gowin_pack and openFPGALoader do
tier: 100
source: 自作
board: —
ja: 1b7ad3cf0251f906628c528e7cf648e5ce4ea25b
---

# 0-12 The roles of the FPGA tools — what Yosys, nextpnr, gowin_pack and openFPGALoader do

Between writing Verilog and seeing an LED of the FPGA light up, several tools with different names appear.
This exercise lines up **what each one receives, what it decides, and what it does not know**.
Once you know the roles, an error message tells you right away which tool is talking and which file to look at.

How to run them is in 0-10 (no board) and 8-4 (up to programming), and how to install them is in step 2 of 8-3. You may read this exercise first.

There is no wiring diagram or Analog Discovery 3 figure. Nothing is built; the exercise only lines up the work of the tools.

## There are 2 groups of tools

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/00-tools/plantuml/12-fpga-tool-roles.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Top: tools that check the circuit. Bottom: tools that put it on the FPGA

rectangle "Verilog" as V #FFF8E1
rectangle "Verilator, Icarus Verilog\ncompute the circuit's behavior on a PC" as SIM #F3E5F5
rectangle "GTKWave, Surfer\nshow waveforms" as W #F3E5F5
rectangle "Yosys\nturns it into parts (synthesis)" as Y #E8F0FE
rectangle "nextpnr\ndecides locations and routing\n(place-and-route)" as N #E8F0FE
rectangle "gowin_pack\nturns it into zeros and ones" as P #E8F0FE
rectangle "openFPGALoader\nsends it to the FPGA" as L #E8F0FE
rectangle "constraints file (.cst)\npin numbers" as C #FFF8E1
rectangle "FPGA" as F #E6F4EA

V --> SIM
SIM --> W : .vcd
V --> Y
Y --> N : .json
C --> N
N --> P : .json
P --> L : .fs
L --> F
@enduml
```

</details>

- The **checking tools** compute on a PC whether the circuit behaves as intended. The FPGA model does not matter
- The **tools that put it on the FPGA** rework the Verilog for one model and send it to the FPGA. They do not look at whether the circuit is right. A wrong circuit goes on as a wrong circuit

So the order is to check first and then put it on. Once it is on the FPGA, only the internal signals brought out to pins can be seen (0-1).

## The 4 tools that put it on the FPGA

| Tool | Stage | What it decides | What it does not know |
| --- | --- | --- | --- |
| Yosys | synthesis | which parts (LUTs, FFs, block RAM and so on) to use, how many, and how to connect them | pin numbers, where the parts go, the delay of the routing |
| nextpnr | place-and-route | where in the FPGA each part goes and which wiring to use | Verilog. It receives only parts and connections |
| gowin_pack | making the bitstream | the zeros and ones that stand for the chosen locations and routing | the meaning of the circuit, whether it meets timing |
| openFPGALoader | programming | how to send it through the USB port of the board | what is in the circuit |

Compared to a building, Yosys decides the number of rooms and how they connect, and nextpnr decides where on the site to build them and how the corridors run.
gowin_pack rewrites the finished drawing as work instructions, and openFPGALoader delivers them to the site.

### Yosys — turns Verilog into parts

Yosys is the synthesis tool. `synth_gowin` means "build it only from the parts found in a Gowin FPGA".
With the full adder of 0-10, the expressions for `sum` and `cout` each became one 3-input LUT.

| Output | Original expression | Part made by Yosys | Table inside (a, b, cin in the order 111 → 000) |
| --- | --- | --- | --- |
| `sum` | XOR of the 3 | LUT3 | `10010110` |
| `cout` | 2 or more are 1 | LUT3 | `11101000` |

The table is the truth table itself. The gate symbols disappear here. Unused signals and duplicate circuits disappear here too (8-23).

### nextpnr — decides locations and routing

nextpnr is the tool for place and route (PnR). It is made as a tool not tied to one maker, and has a separate executable for each family of FPGAs.
Gowin FPGAs are handled by `nextpnr-himbaechel`. Himbächel is the name of a mechanism inside nextpnr that lets it handle large FPGAs too; it is not only for Gowin.

nextpnr does 4 jobs.

1. **Reads the constraints file.** It keeps to what a person specified, such as `led_n[0]` on pin 15 (8-5)
2. **Places.** The LUT of `sum` in 0-10 was put at `X1Y48/LUT5`, and that of `cout` at `X1Y48/LUT1`. X and Y are addresses inside the FPGA
3. **Routes.** It connects the placed parts with the wiring and switches the FPGA already has
4. **Estimates the speed.** It adds up the delays of parts and routing and gives the maximum frequency (`Max frequency`). If that does not reach the target given with `--freq`, the result is FAIL (9-3)

Locations are searched for using random numbers. So changing `--seed` changes the locations and the maximum frequency even for the same circuit (8-21).

### gowin_pack — turns it into a form the FPGA can read

The LUT tables and the routing switches in an FPGA are all set by zeros and ones. All of those settings in a row are the **bitstream** (`.fs`).
gowin_pack turns the locations and routing chosen by nextpnr into that row. It does not choose or improve anything.

Which bit belongs to which switch was worked out by a project called **Apicula**, by reading the files of the maker's tool and by changing circuits little by little and looking at the differences in the output.
The information nextpnr uses about Gowin parts and wiring comes from there too. That is why **nextpnr and gowin_pack are kept at the version of the same day** (8-3).

### openFPGALoader — sends it to the FPGA

Behind the USB port of the board there is a small IC, separate from the FPGA, that links USB to the programming port (JTAG) of the FPGA.
openFPGALoader picks how to talk to this IC from the name of the board (`-b tangnano20k`) and sends the `.fs`. To send it from WSL2, first hand the board's USB to WSL2 with usbipd (8-3).

There are 2 destinations. With no option it is the SRAM inside the FPGA, which is lost when the power goes off. With `-f` it is the flash, which stays after the power goes off (8-12).

## The checking tools

| Tool | Role | Exercises |
| --- | --- | --- |
| Verilator | turns Verilog into C++ and runs it fast. `--lint-only` also looks for mistakes. It is also what is inside the Soft-FPGA | 0-7, 3-1 |
| Icarus Verilog (`iverilog`) | reads Verilog as it is and runs it. It can follow the undecided value `x` | 3-6, 3-11 |
| GTKWave, Surfer | open waveform files (`.vcd`) and show them. They compute nothing themselves | 0-6 |
| cocotb | a framework for writing tests in Python. The computing is done by Verilator or Icarus Verilog | 3-7 |

Yosys also has a job on the checking side. In 3-15 it is used not for synthesis but for proof.

## The bundle, and the maker's tool

- **OSS CAD Suite** is not the name of a tool but a package that bundles many of the tools above. Yosys, nextpnr, gowin_pack and openFPGALoader are all in it
- **Gowin EDA** is the tool of the FPGA maker. It handles everything from synthesis to the bitstream by itself. How it compares with the tools of this book is in 8-18
- **LiteX** is a tool that **makes** the Verilog of a circuit with a CPU, memory, UART and so on (8-27). After that, the Verilog goes to the same Yosys and nextpnr
- **gowin_pll** is a small tool that calculates the divider and multiplier values for a PLL (8-10). It comes with Apicula

## Values to check — which tool reported the error

The circuit and files of 0-10 were broken on purpose, and these are the errors that appeared. **If the earlier stage passed, you need not suspect the files up to that point.**

| Error message | Tool that said it | What was broken, and where to look |
| --- | --- | --- |
| `fa_top.v:11: ERROR: syntax error, unexpected TOK_WIRE, …` | Yosys | the `;` on line 10 was removed. Look at the reported line of the Verilog or the one before it |
| ``ERROR: Module `\half_adder' referenced in module `\full_adder' … is not part of the design.`` | Yosys | `half_adder` was not given. Look at the files listed in `read_verilog` |
| `ERROR: Unconstrained IO:led_n_OBUF_O_1` | nextpnr | `led_n[0]` in the constraints file was changed to `led[0]`. Look at the signal names in the `.cst` |
| `ERROR: Pin 99 not found (pin# style)` | nextpnr | a pin number that does not exist was written. Look at the numbers in the `.cst` |
| `ERROR: For the GW2A series you need to specify --vopt family=…` | nextpnr | `--vopt family` was left out. Look at the command you typed |
| `ERROR: Max frequency for clock … (FAIL at 300.00 MHz)` | nextpnr | the circuit of 9-3 was given an impossible target. Look at how the circuit is made, or at the clock speed |
| `The netlist was generated for chip GW2A-18C, but chip GW2A-18 is specified …` | gowin_pack | the name in `-d` was changed. Make it the same as the family given to nextpnr |

When no error appears and the LED still does not light as intended, none of these tools will tell you. Go back to the checking tools and look at the behavior in simulation.

## Verification by simulation

`sim/10-open-synthesis.v` and `sim/10-open-synthesis-20k.cst` of 0-10 were put through Yosys 0.70+16, nextpnr-himbaechel 0.11.1-179 and gowin_pack (Apicula 0.37.dev29) (2026-12-17).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| LUT tables of `sum` and `cout` | `10010110`, `11101000` | `INIT` in `fa_top.json` is the same | Agrees |
| LUT locations | `X1Y48/LUT5`, `X1Y48/LUT1` | `NEXTPNR_BEL` in `pnr.json` is the same | Agrees |
| Error messages (6, without the FAIL of 9-3) | the table above | broken one at a time, the same messages | Agrees |
| The FAIL message of 9-3 | the table above | quoted from what was checked in 9-3 | — |

Programming (openFPGALoader) was not run in this exercise.

## Sources

Original work. The role of each tool was read on the following pages (2026-12-17).

- The READMEs of [Yosys](https://github.com/YosysHQ/yosys) and [nextpnr](https://github.com/YosysHQ/nextpnr), and nextpnr's [description of Himbächel](https://github.com/YosysHQ/nextpnr/blob/master/docs/himbaechel.md)
- The READMEs of [Apicula](https://github.com/YosysHQ/apicula) (gowin_pack, gowin_pll), [openFPGALoader](https://github.com/trabucayre/openFPGALoader) and [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build)
- [Verilator](https://verilator.org), [Icarus Verilog](https://steveicarus.github.io/iverilog/), [GTKWave](https://gtkwave.github.io/gtkwave/)
