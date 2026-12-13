---
book: fpga
chapter: 8
id: 8-5
title: Pin assignment — the constraints file
tier: 50
source: 自作
board: BB
device: FPGA
ja: 9504086fc0098c9a0d37c8fea91471d9293c93c5
---

# 8-5 Pin assignment — the constraints file

> [!WARNING]
> **This exercise has not been built on hardware.** Rewriting the constraints file and passing place-and-route (nextpnr) and bitstream generation (gowin_pack),
> and what the tools say on mistakes, were checked on a PC. Programming and the measurement with the AD3 have not been run.

The inputs and outputs of a Verilog module (`clk`, `led_n` and so on) are only names. They do not say which FPGA pin they connect to.
That is decided by the **constraints file**. For a Gowin FPGA it is a text file with the extension `.cst`.
Its role is the same as the "pin mapping table" made in 5-3. On the Pico 2 the main loop in C reads and writes the GPIO and passes them to the Verilog inputs and outputs.
On an FPGA one line of the constraints file is that wiring.

This exercise reads the `top.cst` of 8-4 and moves `blink_out` from IO38 to IO37.
The Verilog does not change. Only one line of the constraints file is rewritten.

## How to write it

Here is the `top.cst` of 8-4 again.

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "led_n" 10;
IO_PORT "led_n" PULL_MODE=UP DRIVE=8;
IO_LOC "blink_out" 38;
IO_PORT "blink_out" IO_TYPE=LVCMOS33 DRIVE=8;
```

| Line | Meaning |
| --- | --- |
| `IO_LOC "name" number;` | connects the input or output `name` of the top module to FPGA pin `number` |
| `IO_PORT "name" settings…;` | the electrical settings of that pin |
| `IO_TYPE=LVCMOS33` | treats it as a 3.3 V CMOS signal |
| `PULL_MODE=UP` | pulls it up inside the FPGA. `DOWN` pulls down, `NONE` means none |
| `DRIVE=8` | sets the current the output can drive to 8 mA |

- The name is the Verilog port name as it is. A port with a width is written bit by bit (`"led[0]"`)
- The three settings `IO_TYPE`, `PULL_MODE` and `DRIVE` are those that appear in the constraints files of the Sipeed example (TangNano-9K-example).
  The example uses only `LVCMOS33`, `UP` and `NONE` for `PULL_MODE`, and `8` and `24` for `DRIVE`. Check other values in the Gowin documents before using them
- The head of the Sipeed example's constraints file says `Part Number: GW1NR-LV9QN88PC6/I5` and `Device: GW1NR-9C`. These are the same model numbers as passed to nextpnr in 8-4

## The number is the FPGA pin number

The number written in `IO_LOC` is **the pin number of the FPGA chip (an 88-pin package called QN88)**.
It is not the header number of the board (`01`–`48`). The fences of this book call a pin `IO38` because the name is taken from this FPGA pin number (8-3).

| Header number | Name (FPGA pin number) | Breadboard hole (with `@ b1`) | Voltage | Use in this book |
| --- | --- | --- | --- | --- |
| 1 | IO38 | j1 | 3.3 V | `blink_out` of 8-4 |
| 2 | IO37 | j2 | 3.3 V | where this exercise moves `blink_out` |
| 26 | GND | a23 | — | GND |
| 40–47 | IO79–IO86 | a2–a9 | **1.8 V** | not used (next section) |
| — | 52 (clock), 3 and 4 (push buttons), 10, 11, 13–16 (LEDs) | on the board | — | not on the header |

The numbers of the pins not on the header (52, 3, 4, 10–16) were taken from the constraints file of the Sipeed example.
The board has 6 LEDs. `led[0]`–`led[5]` of the example are pins 10, 11, 13, 14, 15 and 16.

## Moving from IO38 to IO37

Make `a37.cst` from `top.cst` with only the `blink_out` line changed to 37, and redo steps 2 to 4 of 8-4. Synthesis (1) does not need to be redone,
because the constraints file is used only from place-and-route on.

```bash
# bash on WSL2
sed 's/"blink_out" 38/"blink_out" 37/' top.cst > a37.cst
nextpnr-himbaechel --json top.json --write pnr37.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C \
    --vopt cst=a37.cst --freq 27
gowin_pack -d GW1N-9C -o top37.fs pnr37.json
openFPGALoader -b tangnano9k top37.fs
```

Place-and-route and bitstream generation passed (programming not run).
Reading in `pnr37.json` where nextpnr placed the output buffer of `blink_out`,
it was `X30Y28/IOBB` in 8-4 and `X30Y28/IOBA` in this exercise. Pins 38 and 37 are a pair of neighboring IOs inside the FPGA, and one line of the constraints file changed the place.

After programming, the blinking disappears from DIO0 (IO38) and moves to DIO1 (IO37). The wiring stays as in 8-3. Not one wire is moved.

## What the tools say on mistakes

What nextpnr (0.11.1-54) says when the constraints file is wrong was checked by making mistakes on purpose.

| Mistake | What nextpnr says | Does it stop? |
| --- | --- | --- |
| deleted the `blink_out` line | `ERROR: Unconstrained IO:blink_out_OBUF_O` | stops |
| wrote a number that does not exist (200) | `ERROR: Pin 200 not found (pin# style)` | stops |
| put two outputs on the same pin (10) | `ERROR: Can't place blink_out_OBUF_O at X0Y14/IOBA because it's already taken by led_n_OBUF_O` | stops |
| added a line with a name not in the Verilog (`nosuch`) | `Info: Cell nosuch not found` (neither an error nor a warning) | **does not stop** |
| put `blink_out` on 1.8 V pin 79 with `LVCMOS33` | says nothing. gowin_pack also made the `.fs` | **does not stop** |

- If a name is misspelled, that line is silently ignored, and the real port gets the "unconstrained" error. Compare the name in the error with the name in the constraints file
- **The tools do not stop you when you write a 3.3 V setting on a 1.8 V pin.** Connecting a 3.3 V circuit to IO79–IO86 may destroy them (0-3).
  When you choose a pin, check the table above and the table of 0-3 yourself

## Schematic

The connection is the same as in 8-3. This exercise reads DIO1 (IO37).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/05-constraints.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 New constraints move the blink to IO37 (DIO1)
parts:
  AD:
    type: device
    at: 1,3.8
    label: AD3
    pins: [DIO0, DIO1, GND]
    turn: mirror
  U1: tang-nano-9k 8,6
  G1: ground 3.5,4.8
  G2: ground 10.5,9
wires:
  - AD.DIO0 -| 5,3.24
  - U1.IO38 |- 5,3.24
  - AD.DIO1 -| 5.5,3.48
  - U1.IO37 |- 5.5,3.48
  - AD.GND -| 3.5,4.8
  - U1.GND -| 10.5,9
```

</details>

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 9K (GW1NR-9) | 1 | The FPGA board. Power and programming from USB-C (after programming it can also run on batteries) |
| — | Breadboard (full, 63 columns) | 1 | |
| — | Jumper wires | 8 | 3 for GND, 2 for DIO, 3 for the battery + |
| BAT | 3 AA batteries and a battery box (4.5 V) | 1 | The power supply when running away from the PC (8-3). Insert its leads into the breadboard |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | Stops the USB 5 V from flowing into the batteries (8-3) |
| AD | Analog Discovery 3 | 1 | Logic measures IO37 |

The supply is **3.3 V** (the FPGA pins), not the book's default 5 V, because 5 V on an FPGA pin destroys it (0-3).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/05-constraints-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 Wired as in 8-3, DIO1 reads IO37 (j2), battery-ready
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
    pins: [DIO0, DIO1, GND]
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
```

</details>

- IO37 is pin 2, in column 2 of the lower row (j2). The yellow wire was inserted there in 8-3
- The signal is 1 Hz, within the range of the breadboard (3 MHz or below)
- The battery wiring is the same as "Running on batteries" in 8-3. D<sub>1</sub> stops reverse current when USB and the batteries are connected at the same time. Whether it runs on power fed into the `5V` pin has not been checked

### Building it with the Tang Nano 20K

The placement and the battery wiring are the same as Fig. 3 of 8-3. Starting from the 20K constraints file of 8-4 (`blink_out` on pin 73 = header pin 1),
move `blink_out` to pin 2 (IO74, i11), the same header pin as IO37 on the 9K.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/05-constraints-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 With the 20K, the blink moves to pin 2 (IO74)
board: half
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
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, DIO1, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - -t30 -- -b30 black
  - AD.GND -- -b27 black
  - AD.DIO0 -- i10 green
  - AD.DIO1 -- i11 yellow
```

</details>

| Constraints file | 9K | 20K |
| --- | --- | --- |
| before the move (8-4) | `IO_LOC "blink_out" 38;` (header pin 1) | `IO_LOC "blink_out" 73;` (header pin 1) |
| after the move (this exercise) | `IO_LOC "blink_out" 37;` (header pin 2) | `IO_LOC "blink_out" 74;` (header pin 2) |

```bash
# bash on WSL2
sed 's/"blink_out" 73/"blink_out" 74/' top.cst > a74.cst
```

The 20K `top.v` and `top.cst` are those of "Building it with the Tang Nano 20K" in 8-4. From place-and-route on they passed with the 20K commands of 8-25 (`GW2AR-LV18QN88C8/I7`, `GW2A-18C`) (programming not run).
Pins 38 and 37 of the 9K were a neighboring pair inside the FPGA, but pins 73 and 74 of the 20K are at `X39Y0` and `X33Y0`, not the same pair ("Verification by simulation" below). Neighbors on the header are not always neighbors inside the FPGA.
Header pins 1 and 2 are in the same order as on the 9K, so no wire is moved.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO1. The DIO is 3.3 V. Share GND (0-4) |
| Time base | 250 ms/div (2.5 s window). Same as 8-4 |
| Sampling | 1 kS/s |
| Trigger | rising edge of DIO1 |

The settings are those of Fig. 5 of 8-4, with only the lane changed from DIO0 to DIO1.

## Expected Logic screen

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/logic/05-constraints.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 Blink moves to DIO1 (IO37), period 1 s as in 8-4
device: ad3
time: 250ms/div
start: -250ms
sample: 1kHz
signals:
  blink_out: dio1 clock 1Hz
cursors: [250ms, 1250ms]
trigger: blink_out rising at 0s
```

</details>

After the rewrite, IO38 (DIO0) is no longer part of the circuit. The voltage of the unused pin is set by the FPGA default. This book has not checked it, so it is not in the figure.

## Values to check

Calculated values and tool results. Not measured on hardware.

| Item | Value to check | Where it comes from |
| --- | --- | --- |
| Pin with the blinking | DIO1 (IO37) | one line of `a37.cst` |
| Blink period (ΔX (delta X)) | 1.000 s (calculated value) | same as 8-4. The constraints file does not change the period |
| Place of the `blink_out` buffer | `X30Y28/IOBB` (pin 38) → `X30Y28/IOBA` (pin 37) | `pnr.json` output by nextpnr |
| Redoing synthesis | not needed | the constraints file is used from place-and-route on |

When it is programmed on hardware, enable both DIO0 and DIO1 and check that the blinking appears only on DIO1.

## Verification by simulation

The `top.v` and `top.cst` of 8-4 were rewritten and run again with nextpnr-himbaechel 0.11.1-63 and gowin_pack (OSS CAD Suite, yosys 0.70+16).
A change of the constraints file only affects place-and-route and later (as in the text), so synthesis was run only once. Nothing was written to hardware.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| Place of the `blink_out` buffer (pin 38 → pin 37) | `X30Y28/IOBB` → `X30Y28/IOBA` | `NEXTPNR_BEL` in `pnr.json` is the same | Agrees |
| Deleted the `blink_out` line | `ERROR: Unconstrained IO:blink_out_OBUF_O`, stops | same | Agrees |
| Number that does not exist (200) | `ERROR: Pin 200 not found (pin# style)`, stops | same (followed by `failed to parse CST file`) | Agrees |
| Two outputs on the same pin (10) | `ERROR: Can't place blink_out_OBUF_O at X0Y14/IOBA because it's already taken by led_n_OBUF_O`, stops | same | Agrees |
| Name not in the Verilog (`nosuch`) | `Info: Cell nosuch not found`, does not stop | same. gowin_pack also made the `.fs` | Agrees |
| `LVCMOS33` on 1.8 V pin 79 | says nothing, gowin_pack also makes the `.fs` | same (no error and no warning) | Agrees |
| 20K, pin 73 → pin 74 (`sim/04-blink-flow-20k.v`, `sim/05-constraints-20k.cst`) | (not stated) | place-and-route and bitstream generation passed. The `blink_out` buffer is `X39Y0/IOBA` (pin 73) → `X33Y0/IOBB` (pin 74). Maximum frequency 297.27 MHz (PASS at 27 MHz) | Passes (programming not run) |

About 26 `Info` lines such as `Cell O_psram_ck[0] not found` appear even when the constraints file is correct (from the default constraints that nextpnr holds).
Searching among them finds the one line for `nosuch`. No check on hardware was done in this exercise.

## Sources

Original work.

- How to write the constraints file (`IO_LOC`, `IO_PORT` and the setting values) and the numbers of the on-board pins: the constraints files of Sipeed's [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example) (`led/src/9K_LED_project.cst`, `uart/src/top.cst` and others)
- The 1.8 V pins (IO79–IO86 of BANK3): the pinout diagram on Sipeed's [Tang Nano 9K page](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
- What the tools say: run with nextpnr-himbaechel (nextpnr-0.11.1-54) and gowin_pack (OSS CAD Suite 2026-10-10) on a PC
