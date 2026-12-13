---
book: fpga
chapter: 8
id: 8-3
title: Connecting the board and the programming tools
tier: 50
source: 自作
board: BB
device: FPGA
ja: 44f3498704a48162b687d939b5a9c6a2b4878403
---

# 8-3 Connecting the board and the programming tools

> [!WARNING]
> **This exercise has not been built on hardware.** Installing the tools (OSS CAD Suite) and printing their versions was checked on a PC,
> but connecting a Tang Nano 20K by USB and finding it (`--detect`) has not been run.

From Chapter 8 on, the book uses a real FPGA. First, connect a Tang Nano 20K to the PC and the breadboard,
and check that the programming tool finds the board.
Writing a circuit to it comes in the next exercise, 8-4. This exercise writes nothing.
To build with the Tang Nano 9K, open "Building it with the Tang Nano 9K" at the end of the exercise (8-2).

You need three things.

| Item | Role |
| --- | --- |
| Tang Nano 20K | The FPGA board. It carries a USB-C connector and a circuit that programs it from USB (USB-JTAG) (8-2) |
| USB-C cable | Connects the PC and the board. One cable does both power and programming. A charge-only cable does not work |
| OSS CAD Suite | A bundle of open tools. It contains synthesis (yosys), place-and-route (nextpnr), bitstream generation (`gowin_pack` of Apicula) and programming (openFPGALoader) |

The Gowin tools (Gowin EDA) can do the same. This book goes on with open tools that run from the command line,
as Verilator did in Chapters 0–7 (the "open tools" column of 8-2).

## Installing the tools

OSS CAD Suite works by just unpacking the tgz that YosysHQ publishes for each date.
The version installed here is the Linux (x64) one of 2026-10-10.

```bash
# bash on WSL2
# get the tgz for your OS from https://github.com/YosysHQ/oss-cad-suite-build/releases
tar xzf oss-cad-suite-linux-x64-20261010.tgz
source oss-cad-suite/environment      # add the tools to the PATH of this terminal
```

Check that they are installed by printing their versions. The results here:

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

Check in the board list that openFPGALoader knows the Tang Nano 20K.

```bash
# bash on WSL2
openFPGALoader --list-boards | grep tangnano20k
openFPGALoader --list-fpga | grep GW2A
```

```text
tangnano20k                ft2232             Undefined
0x0000081b  Gowin         GW2A            GW2A(R)-18(C)
0x0000281b  Gowin         GW2A            GW2A-55
```

The board name is `tangnano20k`. openFPGALoader treats the programming circuit on the board as `ft2232` (an FTDI USB chip).
The FPGA of the Tang Nano 20K (GW2AR-18) is the `GW2A(R)-18(C)` line of the list (printed with openFPGALoader v1.1.1 on 2026-12-14).

- On Linux, install a udev rule so that an ordinary user can open the USB programmer.
  Copy `99-openfpgaloader.rules` from the openFPGALoader distribution to `/etc/udev/rules.d/` (steps in the openFPGALoader documentation)
- Using it from WSL2 on Windows needs a setting that passes the USB device to WSL2 (usbipd-win). This exercise has not checked it

## Finding the board

Connect the board to the PC with the USB-C cable and type these two commands.

```bash
# bash on WSL2
openFPGALoader --scan-usb
openFPGALoader -b tangnano20k --detect
```

- `--scan-usb` lists the programmers connected to the PC. With no board connected it prints `No USB devices found` (checked on the PC used here)
- `--detect` reads the FPGA model number (IDCODE) through the programmer. If the name `GW2A(R)-18(C)` appears, the board and the tools are connected

**`--detect` has not been run.** The form of the output will be added when the board is connected.
If the board is not found, suspect in turn the cable (is it charge-only?), the udev rule, and on WSL2 the usbipd setting.

## Schematic

This exercise writes nothing to the board, so the circuit is only the connection to the AD3.
8-4, 8-5 and 8-7 measure with this connection as it is.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/03-connect-board-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 AD3 DIO0, DIO1 read 20K IO73, IO74, GND shared
parts:
  AD:
    type: device
    at: 4,4
    label: AD3
    pins: [DIO0, DIO1, GND]
    turn: mirror
  U1: tang-nano-20k 8,6
  G1: ground 5.5,5
  G2: ground 10.5,5
wires:
  - AD.DIO0 -- U1.IO73
  - AD.DIO1 -- U1.IO74
  - AD.GND -| 5.5,5
  - U1.GND39 -| 10.5,5
```

</details>

- The pin names of U1 are the FPGA pin numbers of the Sipeed pinout diagram with `IO` in front (`IO73` is FPGA pin 73).
  The number on the left (`01`–`40`) is the header pin number, which is not the FPGA pin number
- IO73 and IO74 are 3.3 V pins. Every header pin of the 20K is 3.3 V (8-2)
- `5V` (pin 40) and `3V3_19`, `3V3_25` (pins 19 and 25) are power pins. In this exercise nothing is connected to them

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | The FPGA board. Powered from USB-C |
| — | Breadboard (half, 30 columns) | 1 | The board covers columns 10–29, and the battery and D<sub>1</sub> go in columns 1–9 on the left |
| — | Jumper wires | 8 | 3 for GND, 2 for DIO, 3 for the battery + |
| — | USB-C cable (one that carries data) | 1 | The PC and the board |
| BAT | 3 AA batteries and a battery box (4.5 V) | 1 | The power supply when running away from the PC. Insert its leads into the breadboard |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | Stops the USB 5 V from flowing into the batteries |
| AD | Analog Discovery 3 | 1 | Logic reads IO73 and IO74 (from 8-4) |

The supply is **3.3 V** (the FPGA pins), not the book's default 5 V, because 5 V on an FPGA pin destroys it (0-3).
The board runs on the 5 V of USB-C (or about 4.2 V from the batteries into the `5V` pin) and makes 3.3 V on the board. Only the battery voltage reaches the + rail of the breadboard.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/03-connect-board-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 Tang Nano 20K across the gap with AD3, battery-ready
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

- The two header rows of the Tang Nano 20K are 8 pitches (20.32 mm) apart. Insert it across the gap of the breadboard, in rows b and h (`@ b10`).
  Outside it, 1 hole (row a) is left above and 2 holes (rows i and j) below
- Pins 1–20 are in the lower row (row h) and pins 21–40 in the upper row (row b). The USB-C is on the pin 1 side (left). The board covers columns 10–29
- Take the wires from the outer holes. The holes of rows c to g are under the board's PCB and are not used
- GND (pin 39) is in column 11 of the upper row. Run it from a11 up to the upper − rail, and join the upper and lower − rails at column 30
- Wire colors: black only for GND. Green and yellow for the DIO of the AD3. Red only for the + from the batteries to the board's `5V`
- If your board has no pin headers, solder the headers on first. If a header is bent, the two rows do not go in at the same time

### Running on batteries

After programming, the board can run away from the PC on 3 AA batteries (4.5 V). Every wiring diagram from Chapter 8 on includes this wiring.
Programming and the UART to the PC need the USB-C cable, so the batteries are for running a programmed circuit away from the PC.

- Put the battery + into column 1 (`a1`), through the Schottky diode D<sub>1</sub> (1N5819. `b1` is the anode, and the cathode on the striped side is `b5`),
  to the upper + rail (from `a5`). From the + rail, run a red wire down to the board's `5V` (pin 40, column 10). The battery − goes to the upper − rail.
  D<sub>1</sub> is in row b to keep clear of the drawing of the USB-C cable
- **D<sub>1</sub> stops the USB 5 V from flowing into the batteries when the USB cable and the batteries are connected at the same time** (the same idea as on VSYS of the Pico 2 in 11-11 of the circuits book).
  The 4.5 V of the batteries drops by about 0.3 V across D<sub>1</sub>, so about 4.2 V reaches `5V` (calculated). With USB connected, the USB 5 V is higher, so the board takes its power from USB
- The upper + rail carries about 4.2 V, which is higher than the FPGA IO (3.3 V). **Do not run a wire from the + rail to an IO pin** (0-3)
- **It has not been checked whether the board runs on power fed into the `5V` pin, or whether the board's internal supplies (3.3 V and others) come up from 4.2 V**.
  If it does not run, change to 4 NiMH batteries (4.8 V) or power it from USB-C
- The only current through the breadboard is the board's current (expected around 100 mA, not measured), which is within the limits of the breadboard (200 mA per hole, 500 mA in total)

### Building it with the Tang Nano 9K

<details><summary>Schematic, wiring diagram and board name for the 9K (Fig. 3, Fig. 4)</summary>

The 9K (8-2) fits the same way. Its header rows are 9 pitches (22.8 mm) apart, so insert it in rows b and i. The board is long (24 columns), so insert it from column 1 of a full breadboard (63 columns) and put the batteries and the diode in columns 28–32 on the right.
Where the 20K has IO73 and IO74 (pins 1 and 2), the 9K has IO38 and IO37.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/03-connect-board-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 AD3 DIO0, DIO1 read 9K IO38, IO37, GND shared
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

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/03-connect-board-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 4 With the Tang Nano 9K, AD3 to pins 1, 2 (IO38, IO37)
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

- The rows that face each other are a↔h, b↔i and c↔j; with b↔i, 1 hole (rows a and j) is left outside. The holes of rows c to h are under the board's PCB
- Pins 1–24 are in the lower row (row i) and pins 25–48 in the upper row (row b). `5V` is pin 31 (column 18) and `GND` is pin 26 (column 23), in other places than on the 20K
- **`IO79`–`IO86` in the right column are 1.8 V**, so this book does not use them for measured lines (0-3). IO38 and IO37 are 3.3 V
- The battery + goes from `a28` through D<sub>1</sub> (`c28` is the anode, `c31` the cathode) to the + rail, and from the + rail to `5V` (`a18`). The − rails are joined top and bottom at column 32
- The board name is `tangnano9k` (`openFPGALoader -b tangnano9k --detect`. Not run). In the FPGA list it is the `GW1N(R)-9C` line (`0x0100481b`)
- To build the exercises from 8-4 on with the 9K, use the 9K numbers for `IO_LOC` in the constraint file (the differences in the clock, button, LED and USB serial numbers are in the table of 8-2 and in 8-25)

</details>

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
| `openFPGALoader -b tangnano20k --detect` | the name `GW2A(R)-18(C)` (rough guide. Not run) | there is an FPGA beyond the programmer |
| The GND wire | continuity between the AD3 GND and a11 on a multimeter (rough guide) | the measurement reference from 8-4 on is shared |

When it is connected on hardware, add the output of `--detect` to this table.

## Verification by simulation (not applicable)

This exercise is about installing the tools and inserting the board into the breadboard, and has no Verilog. It needs the real board and a reinstall of OSS CAD Suite,
and cannot be checked with the tools of this environment (yosys 0.33, Verilator 5.042).

## Sources

Original work.

- Pinout and row spacing of the Tang Nano 20K: the pinout and dimension drawings on Sipeed's [Tang Nano 20K page](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- Pinout, row spacing and 1.8 V pins of the Tang Nano 9K: the pinout and dimension drawings on Sipeed's [Tang Nano 9K page](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
- OSS CAD Suite: the Releases of [YosysHQ/oss-cad-suite-build](https://github.com/YosysHQ/oss-cad-suite-build)
- Board names and udev rule of openFPGALoader: the [openFPGALoader](https://github.com/trabucayre/openFPGALoader) repository (`99-openfpgaloader.rules`) and the output of `--list-boards`
- Support of the Tang Nano 9K and 20K by the open tools: the README of [Apicula](https://github.com/YosysHQ/apicula)
