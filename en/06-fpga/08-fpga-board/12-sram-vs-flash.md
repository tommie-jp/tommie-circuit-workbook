---
book: fpga
chapter: 8
id: 8-12
title: Programming that disappears at power-off, and programming that stays
tier: 100
source: 自作
board: BB
device: FPGA
ja: 91c2b01d1993b496b0412224d331f12e76ad5a09
---

# 8-12 Programming that disappears at power-off, and programming that stays

> [!WARNING]
> **This exercise has not been built on hardware.** The form of the programming commands was read from `--help` and the documents of openFPGALoader,
> and the bitstream sizes were counted from files made with gowin_pack. **Programming the board and the power-cycle check have not been run.**
> The time from power-on to start in the "Values to check" is "measure and write", with no fixed number.

The `openFPGALoader -b tangnano20k top.fs` of 8-4 puts the circuit on the FPGA, but **it disappears when the power goes off**.
Unplug the USB and plug it back in, and the board returns to its state before programming.
This exercise lays out the difference between programming that disappears and programming that stays, the form of the commands, and the steps for checking on hardware.
To build with the Tang Nano 9K, open "Building it with the Tang Nano 9K" at the end of the exercise (8-2).

The wiring diagram shows the wiring of "Steps for checking on hardware" below (one wire added to the wiring of 8-3). There is no `logic` figure,
because the value to look at (the time from power-on to start) is not fixed in advance but measured and written.

## Why it disappears

The LUT tables, the use of the FFs and the routing switches inside the FPGA (8-1) are held in **SRAM**, a memory that loses its contents when the power goes off.
Writing `top.fs` to SRAM makes it run at once. Its contents vanish at power-off, so at the next power-on it is empty again.

To keep it, write the same contents also to a memory that keeps them without power (**flash**). At power-on, the FPGA
reads the contents from flash and puts them into SRAM.

| Where to write | Write speed | At power-off | When to use |
| --- | --- | --- | --- |
| SRAM | fast (rough guide. The number is "measure and write") | **disappears** | while trying and fixing |
| Flash | slow (erase, then write. Rough guide) | **stays**. Runs by itself at power-on | when the circuit is decided |

The Sipeed example page, in its explanation of the programming tool, uses SRAM as the example ("We'll use download to SRAM as an example"),
and says that to keep it with no power you change the access mode ("If you need to store firmware with no power, just change Access mode and choose your target .fs file").

## Commands

The programming tool used in 8-4 is openFPGALoader. Here are the descriptions from `--help` (v1.1.1).

| Option | Description in `--help` | Destination |
| --- | --- | --- |
| `-m` (`--write-sram`) | write bitstream in SRAM (default: true) | the FPGA's SRAM. This is the default |
| `-f` (`--write-flash`) | write bitstream in flash (default: false) | flash |
| `--external-flash` | select ext flash for device with internal and external storage | on an FPGA with both internal and external storage, selects the external one |
| `--verify` | Verify write operation (SPI Flash only) | reads back after writing to check (SPI flash only) |
| `--detect` | detect FPGA, add -f to show connected flash | reads the FPGA model number. With `-f` added, it also shows the connected flash |

`-m`, `-f` and `--dump-flash` cannot be given together (`Error: --write-flash, --write-sram and --dump-flash are mutually exclusive`).

### Programming the Tang Nano 20K — what the documents confirm and what they do not

Reading the Gowin page of openFPGALoader (`doc/vendors/gowin.rst`) and `--list-boards` gave the following.

| Topic | What it says |
| --- | --- |
| SRAM (`-m`) | the board names accepted by `-b` include `tangnano20k` (`--list-boards` has a `tangnano20k ft2232` line, 8-25) |
| Flash (`-f`) | "Only with Trenz TEC0117, runber, brs-100-gw1nr9 and epm11". **The Tang Nano 20K is not in this list** |
| External SPI flash | "using `--external-flash` instead of `-f` writes to an external SPI flash connected to MSPI" |

- **This exercise cannot say that writing to the Tang Nano 20K with `-f` makes it stay.** Whether the `-f` mentioned in the programming section of 8-4 writes to flash on the Tang Nano 20K
  could not be confirmed from the page above (**not verified**). Try writing on hardware, and add the results to this table
- **The reading side worked on the author's 20K** (2026-12-17). `openFPGALoader -b tangnano20k --detect -f` reported the flash ID (0B 40 17), and
  `--external-flash --dump-flash -o 0 --file-size 8388608 full.bin` copied the 8 MB to `full.bin` in about 1 minute 14 seconds. **A copy made before you try writing is what you would need to restore the factory contents** (restoring is not verified).
  Both erase the circuit in the FPGA's SRAM, so write the circuit that was running again
- `--external-flash`, which writes to external flash, is on the page. The flash of the Tang Nano 20K is 64 Mbit (8-2)

```bash
# bash on WSL2
# while trying and fixing (SRAM. Disappears at power-off)
openFPGALoader -b tangnano20k top.fs

# write to the external SPI flash (the form on the page. Whether it stays is checked on hardware)
openFPGALoader -b tangnano20k --external-flash --verify top.fs
```

Both are **not run**.

## Bitstream size

Whether it fits in flash was checked from the size of the bitstreams made with gowin_pack.
The three 20K circuits of 8-4, 8-9 and 8-17 (with different numbers of LUTs and FFs) were made with the commands of 8-25 (`-d GW2A-18C`).

| Circuit | Size of `.fs` (characters) |
| --- | --- |
| Blinker of 8-4 (`top`, `sim/04-blink-flow-20k.v`) | 4,618,824 |
| Push button and 7-segment display of 8-9 (`top_btn_seg_20k`) | 4,618,824 |
| Drive strength of 8-17 (`top_drive20k`) | 4,618,824 |

- **Small or large, the circuit gives the same size.** One 24-bit counter of 8-4 and the push button and 7-segment display of 8-9 make no difference.
  The `.fs` lists the configuration of the whole FPGA, so it includes the settings (0 or 1) of the unused parts too
- The `.fs` is a text file of 1,360 lines. The first 2 lines are comments (`//CheckSum` and `//UserCode`), and the other 1,358 lines are only `0` and `1`. **Without the comments and line breaks it is 4,617,424 characters (bits)**, about 577 kilobytes (calculated value)
- The flash of the 20K is 64 Mbit, so one circuit uses about 7 % (calculated value, from the value of 8-2 and the numbers above)
- With `-c` (`--compress`) of gowin_pack, the same circuits gave 730,656 to 771,952 characters (different per circuit).
  Whether openFPGALoader accepts a compressed `.fs` has not been checked in this exercise

## Steps for checking on hardware

Use the `blink` of 8-4 (blinking at 1 Hz) in its 20K form (`sim/04-blink-flow-20k.v` and `.cst`). `blink_out` comes out on IO73 (position 01). **Not run**.

| Step | What to do | What to look at |
| --- | --- | --- |
| 1 | Add one wire to the wiring of 8-3, from `3V3_25` of the Tang Nano 20K (position 25, column 25 of the upper row) to DIO1 of the AD3. Enable DIO0 (IO73) and DIO1 in Logic | DIO1 is H at 3.3 V |
| 2 | Write to SRAM (`openFPGALoader -b tangnano20k top.fs`) | the board LED and DIO0 blink at 1 Hz |
| 3 | Remove the batteries, unplug the USB and plug it back in | **the LED does not blink**. DIO0 does not move (back to the state before programming) |
| 4 | Write to flash (`--external-flash`. This step checks whether it stays) | programming finishes and the LED blinks |
| 5 | With the batteries still removed, unplug the USB and plug it back in | if it blinks, it stayed. If not, this way of writing does not make it stay |
| 6 | If it ran in step 5, trigger on the rising edge of DIO1 and measure the time to the first change of DIO0 | the table below |

If it did not run in step 5, the `--external-flash` form of this exercise does not match the settings inside the Tang Nano 20K.
Add the result to this exercise together with the form of the programming command.

**If the batteries are connected ("Running on batteries" in 8-3), remove them before steps 3, 5 and 6.** With them connected, the board keeps running on the batteries even with the USB unplugged,
and the power is not really cycled.

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | The FPGA board. Power and programming from USB-C |
| — | Breadboard (full, 63 columns) | 1 | full so that the DIO1 wire can go around to the right |
| — | Jumper wires | 8 | 3 for GND, 2 for DIO, 3 for the battery + |
| — | USB-C cable (one that carries data) | 1 | The PC and the board. Unplugging and plugging cycles the power |
| BAT | 3 AA batteries and a battery box (4.5 V) | 1 | The power supply when running away from the PC (8-3). **Remove it for the power cycles of this exercise** |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | Stops the USB 5 V from flowing into the batteries (8-3) |
| AD | Analog Discovery 3 | 1 | Logic reads IO73 and 3V3 |

## Wiring diagram

The schematic is Fig. 1 of 8-3 (IO73 and IO74 of the 20K read by DIO0 and DIO1 of the AD3) with a wire added from `3V3_25` to DIO1.
In this exercise DIO1 goes to `3V3_25` (position 25) instead of IO74. Placement and battery wiring are the same as Fig. 2 of 8-3, and a full breadboard is used so that the DIO1 wire can go around to the right.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/12-sram-vs-flash-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 1 8-3 wiring plus a wire from 3V3 (position 25) to DIO1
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
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, GND, DIO1]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - -t34 -- -b34 black
  - AD.GND -- -b27 black
  - AD.DIO0 -- i10 green
  - a25 -- AD.DIO1 yellow [v-18, h130, v355]
```

</details>

- The placement is the same as in 8-3 (`@ b10`). IO73 (position 01) goes from `i10` to DIO0, and `3V3_25` (position 25) goes from column 25 of the upper row (`a25`) to DIO1
- The 20K has two 3.3 V pins, at positions 19 and 25. Using position 25 in the upper row, with the batteries on the left, the yellow wire only crosses the upper strip to the right and meets no other wire.
  The 20K board covers up to column 30, so the yellow wire comes down between columns 31 and 32. The upper and lower − rails are joined at column 34
- The battery wiring is the same as "Running on batteries" in 8-3. D<sub>1</sub> stops backflow when USB and the batteries are connected at the same time. Whether it runs when fed from the `5V` pin has not been checked
- **In this exercise, remove the batteries before the power-cycle steps (3, 5, 6)** (pull the battery + lead out of `a1`).
  With the batteries connected, the board keeps running on them even with the USB unplugged, and the SRAM contents do not vanish. The power is not really cycled
- DIO1 receives 3.3 V, within the range of the AD3's DIO. No wire runs from the + rail (about 4.2 V from the batteries) to a DIO

### Building it with the Tang Nano 9K

<details><summary>Wiring diagram, pin table, programming commands and bitstream size for the 9K (Fig. 2)</summary>

On the 9K (8-2), the schematic is Fig. 3 of 8-3 with a wire added from `3V3` to DIO1. Placement and battery wiring are the same as Fig. 4 of 8-3 (`@ b10`).

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/12-sram-vs-flash-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 With the 9K, 3V3 is position 25 (column 33)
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
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, GND, DIO1]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
  - -t41 -- -b41 black
  - AD.GND -- -b14 black
  - AD.DIO0 -- j10 green
  - a33 -- AD.DIO1 yellow [v-10, h90, v330]
```

</details>

- IO38 (position 01) goes from `j10` to DIO0, and `3V3` (position 25) goes from column 33 of the upper row (`a33`) to DIO1
- To keep clear of other wires, the yellow wire goes from `a33` around the right end of the board and down
- The upper and lower − rails are joined at column 41.
  Before the power-cycle steps, pull the battery + lead out of `a1`
- The parts are the same as for the 20K, with U1 replaced by a Sipeed Tang Nano 9K (GW1NR-9). The blinker is the 9K form of 8-4, and `blink_out` comes out on IO38

| Wire | 20K | 9K |
| --- | --- | --- |
| DIO0 (blink) | IO73 (position 01, `i10`) | IO38 (position 01, `j10`) |
| DIO1 (power) | `3V3_25` (position 25, `a25`) | `3V3` (position 25, `a33`) |
| Board `5V` / `GND` | position 40 (`a10`) / position 39 (`a11`) | position 31 (`a27`) / position 26 (`a32`) |

The programming command changes `-b tangnano20k` to `-b tangnano9k`. On the Gowin page of openFPGALoader, the board names accepted by `-b` with `-m` include `tangnano9k` (`openFPGALoader -m -b BOARD_NAME *.fs`).
The Tang Nano 9K is not in the `-f` list (Trenz TEC0117, runber, brs-100-gw1nr9, epm11), so this exercise cannot say that `-f` makes it stay on the 9K either (**not verified**).

```bash
# bash on WSL2
openFPGALoader -b tangnano9k top.fs
openFPGALoader -b tangnano9k --external-flash --verify top.fs
```

- Both are **not run**. The external SPI flash of the Tang Nano 9K is 32 Mbit (8-2)
- Whether the Tang Nano 9K's FPGA has "internal flash" has not been checked in this exercise (**not verified**)

The 9K bitstreams were made from the four circuits of 8-4, 8-23, 8-9 and 8-10 with `-d GW1N-9C`.

| Circuit | Size of `.fs` (characters) |
| --- | --- |
| Blinker of 8-4 (`top`) | 2,069,362 |
| TD4 of 8-23 with ROM added | 2,069,362 |
| Push button and 7-segment display of 8-9 | 2,069,362 |
| PLL of 8-10 | 2,069,362 |

- On the 9K too, the size is the same for every circuit. 728 lines; **without line breaks 2,068,592 characters (bits)**, about 258 kilobytes (calculated value)
- About 6 % of the 32 Mbit external flash (calculated value)
- Compressed with `-c`, they gave 349,472 to 362,784 characters (different per circuit)

</details>

## Instrument settings

The settings for checking on hardware.

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO0 and DIO1. The DIO is 3.3 V. Share GND (0-4) |
| Time base | start at 100 ms/div (1 s window). If the start time is outside the window, 500 ms/div (5 s window) |
| Sampling | 1 kS/s (1 ms steps. Enough to read the start time in ms) |
| Trigger | rising edge of DIO1 (3V3). Wait in Single mode, then plug in the USB |

## Values to check

| Item | Value to check | Where it comes from |
| --- | --- | --- |
| Blinking after writing to SRAM and replugging the USB | **none** (SRAM is lost. Rough guide) | checked in step 3 |
| Blinking after writing to flash and replugging the USB | measure and write | checked in step 5 |
| Time from power-on to the first change | measure and write (the first inversion of blink is 0.5 s after the reset is released. Subtract 0.5 s from the measured value to get the time to start) | step 6 |
| Size of `.fs` | 4,618,824 characters (independent of the circuit) | gowin_pack output |
| Number of bits in the `.fs` | 4,617,424 (without the comments and line breaks) | same |
| Share of the flash used | about 7 % (calculated value) | the numbers above and the 64 Mbit of 8-2 |

## Verification by simulation (not applicable)

This exercise is about the destinations of openFPGALoader (SRAM and flash) and the size of the `.fs`, and has no Verilog to run in a testbench. Checking the programming needs openFPGALoader
and a real Tang Nano 20K. Nothing was programmed in this environment, so the wording of `--help` has not been checked.

The size of the `.fs` was counted by making three 20K circuits with Yosys 0.70+16, nextpnr-himbaechel 0.11.1-179 and gowin_pack.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| `.fs` of the 20K blinker of 8-4 (`-d GW2A-18C`) | 1,360 lines, 4,618,824 characters, 4,617,424 without the comments and line breaks | same (place-and-route PASS at 27 MHz) | Agrees (programming not run) |
| `.fs` of the 20K circuits of 8-9 and 8-17 | 4,618,824 characters | same | Agrees |
| `.fs` compressed with `-c` | 730,656 to 771,952 characters | 730,656 for 8-17, 737,840 for 8-4, 771,952 for 8-9 | Agrees |

## Sources

Original work.

- Form and descriptions of the commands (`-m` `-f` `--external-flash` `--verify` `--detect`): `--help` of openFPGALoader v1.1.1 (in OSS CAD Suite 2026-10-10)
- Description of Gowin programming (boards supported by `-m`, `-f` only for Trenz TEC0117, runber, brs-100-gw1nr9 and epm11, `--external-flash`):
  `doc/vendors/gowin.rst` of [openFPGALoader](https://github.com/trabucayre/openFPGALoader)
- Using writing to SRAM as the example, and changing the access mode to keep it with no power:
  Sipeed's [Tang Nano 9K LED example](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/examples/led.html)
- Flash of 64 Mbit (20K) and 32 Mbit (9K): the table of 8-2 (Sipeed's [Tang Nano 20K page](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html) and [Tang Nano 9K page](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html))
- Board name `tangnano20k`: `--list-boards` of openFPGALoader v1.1.1 (8-25)
