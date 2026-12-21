---
book: fpga
chapter: 0
id: 0-10
title: Synthesizing for an FPGA with open tools — Yosys and nextpnr
tier: 200
source: 自作
board: BB
device: FPGA
ja: ba6891c10d7bea5ddb1a20e824aa737e9e834654
---

# 0-10 Synthesizing for an FPGA with open tools — Yosys and nextpnr

FPGA makers hand out their own tools (Gowin EDA for the Tang Nano 20K), but these tools cannot be seen inside, and installing them may need registration.
This book uses **open tools** whose source is public: Yosys for synthesis, nextpnr for place-and-route, and Apicula (`gowin_pack`), which makes the bitstream for the Tang Nano.
The three are distributed together in one package called **OSS CAD Suite**.

In this exercise OSS CAD Suite is installed, and the full adder of 1-6 is taken for the Tang Nano 20K from synthesis to the file just before writing.
No board is needed yet. Writing and lighting the LEDs are done in 8-3 and 8-4. The role of each tool is summarized in [0-12](12-fpga-tool-roles.md).
To build with the Tang Nano 9K, open "Building it with the Tang Nano 9K" at the end of the exercise (8-2).

The body of this exercise only runs tools inside the PC and needs no board. For checking by writing it after finishing 8-3 and 8-4, the schematic and the wiring diagram are placed before "Values to check".
There are no Analog Discovery 3 or logic analyzer screen figures. The result shows on the 2 LEDs of the board, and it is a combinational circuit that does not change with time, so there is no waveform to look at.

> [!NOTE]
> Writing (`openFPGALoader`) and lighting on the board were not done. Synthesis, place-and-route and the bitstream were run on the PC.

## Overview

| Stage | Tool | Goes in | Comes out |
| --- | --- | --- | --- |
| 1. synthesis | Yosys (`synth_gowin`) | Verilog | netlist of LUTs and FFs (`fa_top.json`) |
| 2. place-and-route | nextpnr-himbaechel | netlist and constraints file (`fa_top.cst`) | netlist with locations and routing decided (`pnr.json`) |
| 3. bitstream | `gowin_pack` (Apicula) | `pnr.json` | the configuration written to the FPGA (`fa_top.fs`) |
| 4. writing | openFPGALoader | `fa_top.fs` | a running FPGA (8-4) |

- **Synthesis** turns Verilog into a combination of FPGA parts (LUTs, FFs, input and output buffers). Where they go is not decided yet
- **Place-and-route** decides where in the FPGA each part goes and which wiring connects them. The pin numbers are set in the constraints file (8-5)
- The **bitstream** is the chosen locations and wiring turned into the sequence of zeros and ones written to the FPGA
- The FPGA of the Tang Nano 20K is the GW2AR-18 (part number `GW2AR-LV18QN88C8/I7`). The tools are given the part number and the family (`GW2A-18C`), and synthesis gets `-family gw2a` (8-25)

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/00-tools/plantuml/10-open-synthesis.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "fa_top.v\nfull_adder.v\nhalf_adder.v" as V #FFF8E1
rectangle "Yosys\nsynth_gowin" as Y #E8F0FE
rectangle "fa_top.cst\n(pin numbers)" as C #FFF8E1
rectangle "nextpnr-himbaechel" as N #E8F0FE
rectangle "gowin_pack" as G #E8F0FE
rectangle "fa_top.fs" as F #E6F4EA
rectangle "openFPGALoader\n(8-4, not done in this exercise)" as L #EEEEEE

V --> Y
Y --> N : fa_top.json
C --> N
N --> G : pnr.json
G --> F
F --> L
@enduml
```

</details>

## 1. Install OSS CAD Suite

How to install it is step 2 of 8-3 (unpack the `2026-10-14` version and add it to `PATH`, and use the `2026-12-20` version only for the tools that build circuits: Yosys, nextpnr, gowin_pack and openFPGALoader).
8-3 is the exercise for readers whose board has arrived, but its step 2 can be typed without a board. After installing, print the versions to check.

```bash
# bash on WSL2
yosys -V
nextpnr-himbaechel --version
```

The versions checked are Yosys `0.72+34`, nextpnr `nextpnr-0.11.1-218-g0989c9d4` and Apicula `0.37.dev33` (read from the package name).

## Verilog

The circuit is the full adder of 1-6 (`full_adder.v` and `half_adder.v` as they are). Only a top level that connects to the board is added.

```verilog
// fa_top.v  top level connecting the full adder of 1-6 to the Tang Nano pins (same for the 20K and the 9K)
// 3 switches (0 when pressed) to a, b, cin; the 2 board LEDs (lit at 0) to sum, cout
module fa_top (
    input  wire [2:0] sw_n,    // sw_n[0] = a, sw_n[1] = b, sw_n[2] = cin. 0 = on
    output wire [1:0] led_n    // led_n[0] = sum, led_n[1] = cout. 0 = lit
);
    wire a   = ~sw_n[0];
    wire b   = ~sw_n[1];
    wire cin = ~sw_n[2];
    wire sum;
    wire cout;
    full_adder u_fa (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));
    assign led_n = ~{cout, sum};
endmodule
```

- The switches are pulled up and become 0 when on. The board LEDs light at 0 (8-4). Both are inverted before going to the full adder
- The `_n` at the end of a name marks "active at 0". This is the rule of this book

The constraints file `fa_top.cst` (excerpt). The switches are IO29, IO25 and IO28 (header positions 12, 10 and 09), and the LEDs are pins 15 and 16 of the board.

```text
IO_LOC "sw_n[0]" 29;
IO_PORT "sw_n[0]" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "led_n[0]" 15;
IO_PORT "led_n[0]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
```

All header pins of the 20K are 3.3 V (8-2). IO15–IO20 are shared with the board LEDs, so they are not used for switches (8-25). IO26 (position 11) in between is skipped: it goes to GND through 5.1 kΩ on the board and the pull-up loses against it (8-2).

## Run it

The three stages are put together in a `Makefile`. `make` runs stages 1 to 3 and stops if one fails on the way.

```make
# Makefile  synthesis -> place-and-route -> bitstream in one run (Tang Nano 20K; no writing; excerpt, clean omitted)
TOP    = fa_top
SRC    = fa_top.v full_adder.v half_adder.v
DEVICE = GW2AR-LV18QN88C8/I7
FAMILY = GW2A-18C

all: $(TOP).fs

$(TOP).json: $(SRC)
    yosys -p "read_verilog $(SRC); synth_gowin -family gw2a -top $(TOP) -json $@" -l synth.log

pnr.json: $(TOP).json $(TOP).cst
    nextpnr-himbaechel --json $< --write $@ --device $(DEVICE) \
        --vopt family=$(FAMILY) --vopt cst=$(TOP).cst -l pnr.log

$(TOP).fs: pnr.json
    gowin_pack -d $(FAMILY) -o $@ $<
```

- Indent a `Makefile` with **tabs** (with spaces `make` cannot read it). The text shows spaces because of Markdown rules. The original, `sim/10-open-synthesis-20k.mk`, uses tabs
- `-l synth.log` and `-l pnr.log` keep the reports that scroll on the screen in files. The numbers are read from these files
- Before synthesis, `verilator --lint-only -Wall fa_top.v full_adder.v half_adder.v` was run as usual. There were 0 warnings

### Synthesis report (`synth.log`)

```text
       10 cells
        3   $scopeinfo
        3   IBUF
        2   LUT3
        2   OBUF
```

- 2 LUT3s. sum and cout are both functions of 3 inputs (a, b, cin). The inversions of the switches and LEDs go into the LUT tables and do not become separate parts
- `$scopeinfo` is a marker that keeps the names of the module hierarchy (`u_fa` and so on), not a part of the circuit
- The old Yosys that `apt` of the OS installs (0.33 on Ubuntu 24.04) has no `-family` option for `synth_gowin` (`Unknown option`) and could not synthesize for the 20K. Use the Yosys of OSS CAD Suite

### Place-and-route report (`pnr.log`)

```text
Info:                  IOB:       5/     66     7%
Info:                 LUT4:       2/  20736     0%
Info:                  ALU:       0/  15552     0%
Info:                  DFF:       0/  15552     0%
Info: No Fmax available; no interior timing paths found in design.
```

- The 5 IOBs (pin buffers) are the 3 switches and the 2 LEDs. The 2 LUT4s are the 2 LUT3s of synthesis placed in 4-input LUTs
- There are no flip-flops, so no maximum operating frequency (Fmax) comes out. It is saying "there is no path bounded by clocks". How to read Fmax is in 9-3
- Changing `led_n[0]` in the constraints file from pin 15 to pin 17 (the third board LED) moved the location of the output buffer (`NEXTPNR_BEL` in `pnr.json`) from `X0Y46/IOBA` to `X0Y48/IOBA`. This confirms that the constraints file takes effect

### Bitstream

`fa_top.fs` was 4,618,824 bytes, the same size as the blinking circuit of 8-25. The bitstream lists the whole configuration of the FPGA, so its size does not change even if the circuit is small.
`gowin_pack` prints warnings such as `Numpy is not available`, but they only make it slower and do not change the result (8-4).

## Schematic and wiring diagram (for checking by writing it)

The wiring for checking by writing it with the steps of 8-4. The placement of the board (`@ b10`) and the battery wiring are the same as "Run it on batteries" in 8-3, and the placement of the DIP switch is the same as in 8-6.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/00-tools/circuit/10-open-synthesis-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 3 DIP switches pull IO29, IO25, IO28 to GND
parts:
  U1: tang-nano-20k 8,6
  SW1: dip-switch4 5.8,5.88 mirror
  G1: ground 5,6.8
  G2: ground 9.8,4
wires:
  - SW1.A2 -| 6.6,5.75
  - U1.IO28 -- 6.6,5.75
  - SW1.A3 -| 6.6,6
  - U1.IO25 -- 6.6,6
  - SW1.A4 -| 6.6,6.5
  - U1.IO29 -- 6.6,6.5
  - SW1.B2 -| 5,6.8
  - SW1.B3 -| 5,6.8
  - SW1.B4 -| 5,6.8
  - U1.GND39 -| 9.8,4
```

</details>

- Contact k of the DIP switch is between `Ak` and `Bk`. The A side goes to the FPGA pin, and the B sides are tied together to GND. The pull-up resistor is inside the FPGA (`PULL_MODE=UP`), so the figure has no resistor
- Switches 4, 3 and 2 are `sw_n[0]` (a, IO29), `sw_n[1]` (b, IO25) and `sw_n[2]` (cin, IO28). Switch 1 is not used
- Not in the figure: the board LEDs for sum and cout (pins 15 and 16) are connected to the FPGA on the board. No instrument is connected

| Part | Value or part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA board. Powered and written through USB-C |
| SW1 | 4-position DIP switch | 1 | a, b, cin (3 positions used) |
| — | breadboard (full, 63 columns) | 1 | with the DIP switch it does not fit on a half board (30 columns) (8-6) |
| — | jumper wire | 9 | 4 for GND, 3 for the DIP switch, 2 for the battery + |
| BAT | 3 AA batteries and battery box (4.5 V) | 1 | the power supply for running away from the PC (8-3). Plug its leads into the breadboard |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | stops the 5 V of USB from flowing into the batteries (8-3) |

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/00-tools/breadboard/10-open-synthesis-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 3 DIP switches to header 09, 10, 12, battery also works
board: full
parts:
  U1: tang-nano-20k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  D1: schottky b1 b5 1N5819 cap=above
  SW1: dip-switch4 @ e32 r180
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - a32 -- -t32 black
  - a33 -- -t33 black
  - a34 -- -t34 black
  - j18 -- j34 orange [v17]
  - j19 -- j33 yellow [v10]
  - j21 -- j32 orange [v3]
```

</details>

- Plug the DIP switch across the gap in columns 32–35 (as in 8-6). Run orange and yellow wires to the lower columns (row j) from IO28, IO25, IO29 (positions 09, 10 and 12, columns 18, 19 and 21),
  and take the upper columns from row a down to the top − rail (GND). Turning a switch ON makes the pin 0 (the pull-up inside the FPGA, `PULL_MODE=UP`). The switch in column 35 is not used
- The switches in columns 32, 33 and 34 are `sw_n[0]` (a, IO29), `sw_n[1]` (b, IO25) and `sw_n[2]` (cin, IO28)
- sum and cout come out on the board LEDs (pins 15 and 16), so no LED is needed on the breadboard
- The battery wiring is the same as in 8-3 (D<sub>1</sub> stops backflow when USB and the batteries are connected at the same time; whether it runs when fed from `5V` is not verified).
  Red is only the + from the batteries to `5V` and does not go to any IO
- Wire colors: black is only GND. Orange and yellow are the DIP switch

### Building it with the Tang Nano 9K

<details><summary>Schematic, wiring diagram, pin table, constraints file and synthesis results for the 9K (Fig. 3, Fig. 4)</summary>

On the 9K (8-2) too, insert the board from column 10 (`@ b10`). The battery wiring is the same as in "Building it with the Tang Nano 9K" in 8-3, in columns 1–9 on the left. The DIP switch goes in columns 37–40, and the wires come from IO53, IO54, IO55 (positions 18–20).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/00-tools/circuit/10-open-synthesis-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 With the Tang Nano 9K, IO53 to IO55 to GND
parts:
  U1: tang-nano-9k 8,6
  SW1: dip-switch4 5.8,7.63 mirror
  G1: ground 5,8.55
  G2: ground 9.8,9.1
wires:
  - SW1.A2 -| 6.6,7.5
  - U1.IO53 -- 6.6,7.5
  - SW1.A3 -| 6.6,7.75
  - U1.IO54 -- 6.6,7.75
  - SW1.A4 -| 6.6,8
  - U1.IO55 -- 6.6,8
  - SW1.B2 -| 5,8.55
  - SW1.B3 -| 5,8.55
  - SW1.B4 -| 5,8.55
  - U1.GND -| 9.8,9.1
```

</details>

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/00-tools/breadboard/10-open-synthesis-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 4 With the Tang Nano 9K, DIP switch to pins 55 to 53
board: full
parts:
  U1: tang-nano-9k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  D1: schottky c1 c5 1N5819 cap=above
  SW1: dip-switch4 @ e37 r180
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
  - a37 -- -t37 black
  - a38 -- -t38 black
  - a39 -- -t39 black
  - j27 -- j39 orange [v17]
  - j28 -- j38 yellow [v10]
  - j29 -- j37 orange [v3]
```

</details>

- The switches in columns 37, 38 and 39 are `sw_n[0]` (a, pin 55), `sw_n[1]` (b, pin 54) and `sw_n[2]` (cin, pin 53). The switch in column 40 is not used
- The parts are the same as for the 20K, with U1 replaced by a Sipeed Tang Nano 9K (GW1NR-9)

| Signal | 20K pin | 9K pin | 9K constraints file |
| --- | --- | --- | --- |
| `sw_n[0]` (a) | IO29 (header position 12, column 21) | pin 55 (header position 20, column 29) | `IO_LOC "sw_n[0]" 55;` |
| `sw_n[1]` (b) | IO25 (header position 10, column 19) | pin 54 (header position 19, column 28) | `IO_LOC "sw_n[1]" 54;` |
| `sw_n[2]` (cin) | IO28 (header position 09, column 18) | pin 53 (header position 18, column 27) | `IO_LOC "sw_n[2]" 53;` |
| `led_n[0]` (sum) | pin 15 (board LED) | pin 10 (board LED) | `IO_LOC "led_n[0]" 10;` |
| `led_n[1]` (cout) | pin 16 (board LED) | pin 11 (board LED) | `IO_LOC "led_n[1]" 11;` |

- The Verilog (`fa_top.v`) does not change by a single line. The circuit uses no buttons, so the difference in button orientation (8-25) does not matter. The constraints file is `sim/10-open-synthesis.cst`
- Pins 55, 54 and 53 are 3.3 V IOs. **IO79–IO86 in the right column of the 9K are 1.8 V**, so nothing is assigned to them (0-3)
- The `Makefile` changes 2 lines and drops `-family gw2a` from synthesis (`sim/10-open-synthesis.mk`)

```make
DEVICE = GW1NR-LV9QN88PC6/I5
FAMILY = GW1N-9C
```

Results on the 9K:

| What to look at | 9K value |
| --- | --- |
| synthesis (Yosys 0.72+34) | 10 cells (3 `$scopeinfo`, 3 IBUF, 2 LUT3, 2 OBUF), the same as the 20K |
| place-and-route | IOB 5 / 71, LUT4 2 / 8640, ALU 0 / 6480, DFF 0 / 6480, no Fmax |
| change `led_n[0]` from pin 10 to pin 13 | the output location moves from `X0Y14/IOBA` to `X0Y20/IOBB` |
| `fa_top.fs` | 2,069,362 bytes (the same as the blinking circuit of 8-4) |
| board name | `tangnano9k` (`openFPGALoader -b tangnano9k`; not run) |

</details>

## Values to check

| What to check | Value |
| --- | --- |
| tool versions | Yosys 0.72+34, nextpnr 0.11.1-218, Apicula 0.37.dev33 (all from OSS CAD Suite 2026-12-20) |
| exit code of `make` | 0 |
| synthesis | 3 IBUF, 2 LUT3, 2 OBUF (and 3 `$scopeinfo`) |
| place-and-route | 5 IOB, 2 LUT4, 0 ALU, 0 DFF, no Fmax |
| `fa_top.fs` | 4,618,824 bytes |
| after writing, do the switches light the LEDs | measure and write it in (write it with the steps of 8-4) |

After writing, see whether the LEDs light according to the truth table of 1-6 for the 8 switch combinations (sum is LED0, cout is LED1; lit is 1).

## Verification by simulation

The circuit is in `sim/10-open-synthesis.v`, the 20K constraints file in `sim/10-open-synthesis-20k.cst` and the `Makefile` in `sim/10-open-synthesis-20k.mk`
(for the 9K, `sim/10-open-synthesis.cst` and `sim/10-open-synthesis.mk`).
They were copied to a working folder under the names of the text (`fa_top.v` and so on), and `make` was run in a terminal with the tools added as in step 2 of 8-3 (2026-12-21; the circuit-building tools from OSS CAD Suite 2026-12-20).
When run on 2026-12-16 with Yosys 0.70+16 and nextpnr 0.11.1-179, all the numbers below were the same.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (Verilator 5.042) | 0 warnings | 0 | Agrees |
| `make` (20K) | exit code 0 | 0 | Agrees |
| synthesis (Yosys 0.72+34, 20K) | 10 cells (3 `$scopeinfo`, 3 IBUF, 2 LUT3, 2 OBUF) | the same | Agrees |
| place-and-route (20K) | IOB 5 / 66, LUT4 2 / 20736, no Fmax | the same | Agrees |
| change the constraint to pin 17 (20K) | the output location changes | `X0Y46/IOBA` → `X0Y48/IOBA` | Agrees |
| `fa_top.fs` (20K) | 4,618,824 bytes | the same | Agrees |
| 9K synthesis (Yosys 0.72+34) | 10 cells | the same | Agrees |
| 9K place-and-route | IOB 5 / 71, LUT4 2, no Fmax | the same | Agrees |
| 9K, change the constraint to pin 13 | the output location changes | `X0Y14/IOBA` → `X0Y20/IOBB` | Agrees |
| 9K `fa_top.fs` | 2,069,362 bytes | the same | Agrees |

The logic of this full adder itself was checked for all 8 combinations in 1-6. No simulation after place-and-route was done in this exercise.

## Sources

Original work. The tools are the 2026-12-20 version of [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build) (the simulators are the 2026-10-14 version).
The commands (`--device` and `--vopt family`, `gowin_pack -d`) follow the README of [Apicula](https://github.com/YosysHQ/apicula), 8-4 and 8-25.
The LED numbers and the 9K switch numbers are the same as in the constraints files of 8-6 and 8-25 (originally from Sipeed's [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) and [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example)).
