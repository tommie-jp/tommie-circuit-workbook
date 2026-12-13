---
book: fpga
chapter: 8
id: 8-3
title: Connecting the board and the programming tools
tier: 50
source: 自作
board: BB
device: FPGA
ja: e2b3b42e1370dd272cb5db116e330c04c388cf96
---

# 8-3 Connecting the board and the programming tools

> [!WARNING]
> **This exercise has not been built on hardware.** Installing the tools (OSS CAD Suite) and printing their versions was checked on a PC,
> but connecting a Tang Nano 9K by USB and finding it (`--detect`) has not been run.

From Chapter 8 on, the book uses a real FPGA. First, connect a Tang Nano 9K to the PC and the breadboard,
and check that the programming tool finds the board.
Writing a circuit to it comes in the next exercise, 8-4. This exercise writes nothing.

You need three things.

| Item | Role |
| --- | --- |
| Tang Nano 9K | The FPGA board. It carries a USB-C connector and a circuit that programs it from USB (USB-JTAG) (8-2) |
| USB-C cable | Connects the PC and the board. One cable does both power and programming. A charge-only cable does not work |
| OSS CAD Suite | A bundle of open tools. It contains synthesis (yosys), place-and-route (nextpnr), bitstream generation (`gowin_pack` of Apicula) and programming (openFPGALoader) |

The Gowin tools (Gowin EDA) can do the same. This book goes on with open tools that run from the command line,
as Verilator did in Chapters 0–7 (the "open tools" column of 8-2).

## Installing the tools

OSS CAD Suite works by just unpacking the tgz that YosysHQ publishes for each date.
The version installed here is the Linux (x64) one of 2026-10-10.

```bash
# bash on WSL2
# take the tgz for your OS from https://github.com/YosysHQ/oss-cad-suite-build/releases
tar xzf oss-cad-suite-linux-x64-20261010.tgz
source oss-cad-suite/environment      # add the tools to the PATH of this terminal
```

Check the installation by printing the versions. These are the results on the PC used here.

```bash
# bash on WSL2
yosys -V
nextpnr-himbaechel --version
openFPGALoader --Version
```

```text
Yosys 0.69+274 (git sha1 7513f8df8, Release, Clang /usr/bin/clang++ 21.1.8)
"nextpnr-himbaechel" -- Next Generation Place and Route (Version nextpnr-0.11.1-54-g861c57be)
openFPGALoader v1.1.1
```

Check in the board list that openFPGALoader knows the Tang Nano 9K.

```bash
# bash on WSL2
openFPGALoader --list-boards | grep tangnano9k
openFPGALoader --list-fpga | grep GW1N
```

```text
tangnano9k                 ft2232             Undefined
0x0100481b  Gowin         GW1N            GW1N(R)-9C
```

The board name is `tangnano9k`. openFPGALoader treats the programming circuit on the board as an `ft2232` (an FTDI USB chip).
The FPGA of the Tang Nano 9K (GW1NR-9C) matches the `GW1N(R)-9C` line of the list.

- On Linux, install a udev rule so that an ordinary user can open the USB programmer.
  Copy `99-openfpgaloader.rules` from the openFPGALoader distribution to `/etc/udev/rules.d/` (the steps are in the openFPGALoader documents)
- To use it from WSL2 on Windows, you need a setting that passes the USB device to WSL2 (usbipd-win). This exercise has not checked it

## Finding the board

Connect the board to the PC with the USB-C cable and type these two commands.

```bash
# bash on WSL2
openFPGALoader --scan-usb
openFPGALoader -b tangnano9k --detect
```

- `--scan-usb` lists the programmers connected to the PC. With no board connected it prints `No USB devices found` (checked on the PC used here)
- `--detect` reads the FPGA model number (IDCODE) through the programmer. If the name `GW1N(R)-9C` appears, the board and the tools are connected

**`--detect` has not been run.** The form of the output will be added when the board is connected.
If the board is not found, suspect in turn the cable (is it charge-only?), the udev rule, and on WSL2 the usbipd setting.

## Schematic

This exercise writes nothing to the board, so the circuit is only the connection to the AD3.
8-4, 8-5 and 8-7 measure with this connection as it is.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/03-connect-board.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 AD3 DIO0 and DIO1 read IO38 and IO37, GND shared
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

- The pin names of U1 are the FPGA pin numbers of the Sipeed pinout diagram with `IO` in front (`IO38` is FPGA pin 38).
  The numbers on the left (`01`–`48`) are the header pin numbers, which are not the FPGA pin numbers
- IO38 and IO37 are 3.3 V pins. `IO79`–`IO86` in the right column are 1.8 V, so this book does not use them for measured lines (0-3)
- `5V` (pin 31) and `3V3` (pin 25) are power pins. In this exercise nothing is connected to them

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 9K (GW1NR-9) | 1 | The FPGA board. Powered from USB-C |
| — | Breadboard (full, 63 columns) | 1 | On a half board (30 columns) only 3 columns are left to the right of the board, and the battery and D<sub>1</sub> do not fit |
| — | Jumper wires | 8 | 3 for GND, 2 for DIO, 3 for the battery + |
| — | USB-C cable (one that carries data) | 1 | The PC and the board |
| BAT | 3 AA batteries and a battery box (4.5 V) | 1 | The power supply when running away from the PC. Insert its leads into the breadboard |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | Stops the USB 5 V from flowing into the batteries |
| AD | Analog Discovery 3 | 1 | Logic reads IO38 and IO37 (from 8-4) |

The supply is **3.3 V** (the FPGA pins), not the book's default 5 V, because 5 V on an FPGA pin destroys it (0-3).
The board runs on the 5 V of USB-C (or about 4.2 V from the batteries into the `5V` pin) and makes 3.3 V on the board. Only the battery voltage reaches the + rail of the breadboard.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/03-connect-board-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 Tang Nano 9K across the gap with AD3, battery-ready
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

- The two header rows of the Tang Nano 9K are 9 pitches (22.8 mm) apart. Insert it across the gap of the breadboard, in rows b and i (`@ b1`).
  The facing pairs that fit are a↔h, b↔i and c↔j. With b↔i, one hole is left on the outside (rows a and j)
- Pins 1–24 are in the lower row (row i) and pins 25–48 in the upper row (row b). The USB-C is on the pin 1 side (left)
- Take the wires from the one outer hole. The holes of rows c to h are under the board's PCB and are not used
- GND (pin 26) is in column 23 of the upper row. Run it from a23 to the upper − rail, and join the upper and lower − rails at column 32
- Wire colors: black only for GND. Green and yellow for the DIO of the AD3. Red only for the + from the batteries to the board's `5V`
- If your board has no pin headers, solder the headers on first. If a header is bent, the two rows do not go in at the same time

### Running on batteries

After programming, the board can run away from the PC on 3 AA batteries (4.5 V). Every wiring diagram from Chapter 8 on includes this wiring.
Programming and the UART to the PC need the USB-C cable, so the batteries are for running a programmed circuit away from the PC.

- Put the battery + into column 28 (`a28`), through the Schottky diode D<sub>1</sub> (1N5819. `c28` is the anode, and the cathode on the striped side is `c31`),
  to the upper + rail (from `a31`). Run a red wire from the + rail down to the board's `5V` (pin 31, column 18). The battery − goes to the upper − rail
- **D<sub>1</sub> stops the USB 5 V from flowing into the batteries when the USB cable and the batteries are connected at the same time** (the same idea as on VSYS of the Pico 2 in 11-11 of the circuits book).
  The 4.5 V of the batteries drops by about 0.3 V in D<sub>1</sub>, and about 4.2 V reaches `5V` (calculated value). When USB is connected, its 5 V is higher, so the board takes power from USB
- The upper + rail carries about 4.2 V, which is higher than the FPGA IO (3.3 V). **Do not run a wire from the + rail to an IO pin** (0-3)
- **It has not been checked whether the board runs on power fed into the `5V` pin, or whether the board's internal supplies (3.3 V and others) come up from 4.2 V**.
  If it does not run, change to 4 NiMH cells (4.8 V) or power it from USB-C
- The only current through the breadboard is the board's current (expected around 100 mA, not measured), which is within the limits of the board (200 mA per hole, 500 mA in total)

### Building it with the Tang Nano 20K

The 20K (8-2, 8-25) fits the same way. Its header rows are 8 pitches (20.32 mm) apart, so insert it in rows b and h. The board is short (20 columns), so insert it from column 10 and leave columns 1–9 on the left for the batteries and the diode.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/03-connect-board-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 With the Tang Nano 20K, AD3 to pins 1, 2 (IO73, IO74)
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

- Pins 1–20 are in the lower row (row h) and pins 21–40 in the upper row (row b). `5V` is pin 40 (column 10) and `GND` is pin 39 (column 11), in different places from the 9K
- Where the 9K has IO38 and IO37 (pins 1 and 2), the 20K has IO73 and IO74. When you build the exercises from 8-4 on with the 20K,
  change the `IO_LOC` numbers in the constraints file from the 9K ones to the 20K ones (how to change the clock, button, LED and USB serial numbers is in 8-25)
- The board name for finding the board is `tangnano20k` (`openFPGALoader -b tangnano20k --detect`. Not run)
- The battery and diode wiring is the same as for the 9K. D<sub>1</sub> is placed in row b to keep clear of the USB-C cable drawing

## Instrument settings

This exercise writes nothing, so the pin outputs are undefined. The Logic figures start in 8-4.
Here you only check the wiring.

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO0 and DIO1. The DIO is 3.3 V. Share GND (0-4) |

## Values to check

| What to check | Value to check | What it shows |
| --- | --- | --- |
| `openFPGALoader --scan-usb` | one programmer is listed (rough guide) | the USB cable and the PC settings work |
| `openFPGALoader -b tangnano9k --detect` | the name `GW1N(R)-9C` (rough guide. Not run) | there is an FPGA beyond the programmer |
| The GND wire | continuity between the AD3 GND and a23 on a multimeter (rough guide) | the measurement reference from 8-4 on is shared |

When it is connected on hardware, add the output of `--detect` to this table.

## Verification by simulation (not applicable)

This exercise is about installing the tools and inserting the board into the breadboard, and has no Verilog. It needs the real board and a reinstall of OSS CAD Suite,
and cannot be checked with the tools of this environment (yosys 0.33, Verilator 5.042).

## Sources

Original work.

- Pinout, row spacing and 1.8 V pins of the Tang Nano 9K: the pinout and dimension drawings on Sipeed's [Tang Nano 9K page](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
- OSS CAD Suite: the Releases of [YosysHQ/oss-cad-suite-build](https://github.com/YosysHQ/oss-cad-suite-build)
- Board names and udev rule of openFPGALoader: the [openFPGALoader](https://github.com/trabucayre/openFPGALoader) repository (`99-openfpgaloader.rules`) and the output of `--list-boards`
- Support of the Tang Nano 9K by the open tools: the README of [Apicula](https://github.com/YosysHQ/apicula)
