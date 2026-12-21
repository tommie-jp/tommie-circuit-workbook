---
book: fpga
chapter: 8
id: 8-3
title: When the Tang Nano 20K arrives — install the tools and check the factory behavior, the programmer, the LEDs and the buttons
tier: 50
source: 自作
board: BB
device: FPGA
ja: acea5af357ac98d4711bc248b2f90564d2110b96
---

# 8-3 When the Tang Nano 20K arrives — install the tools and check the factory behavior, the programmer, the LEDs and the buttons

> [!WARNING]
> **Only part of this exercise has been done on hardware.** Installing the tools (OSS CAD Suite) and printing their versions, the factory LiteX terminal (step 1),
> the USB connection and FPGA detection (step 3), and programming the SRAM with the LED and button behavior (step 5) were done on hardware (2026-12-12).
> Whether the LEDs chase at the factory (step 1), the wiring inserted into the breadboard (step 4), and the measurement with Logic and running on batteries (steps 5 and 6) have not been checked.
> Apart from what is written in the hardware column, the "Values to check" are calculated values and values from the documentation, not measured values.

From chapter 8 on, a real FPGA is used. When you buy a Tang Nano 20K, check **whether the board is broken** before putting your own circuit on it.
This is so that, if something does not work later, you can tell "my Verilog" from "the board". There are 6 checks, lightest first.

1. **Just connect USB** — whether the LEDs chase with the circuit loaded at the factory
2. **Install the tools** — the open tools from synthesis to programming (OSS CAD Suite)
3. **Find it from the PC** — whether the FPGA can be seen beyond the programmer (BL616)
4. **Insert it into a breadboard** — the way of inserting used by the exercises from chapter 8 on, and how to connect the AD3 and the batteries
5. **Program a self-test** — look at the oscillator, the 6 LEDs, the 2 buttons and the 6 header pins connected to the LEDs
6. **Unplug USB** — whether the board runs on batteries fed into the header's `5V`

**If the board arrives first, you may do this exercise before reading chapters 0 to 7.** It uses nothing made in chapters 0 to 7.
Programming in step 5 is one script. The meaning of the 4 steps it runs inside (synthesis, place-and-route, bitstream generation, programming) is read in the next exercise, 8-4.
Only for the measurement with the AD3's Logic (step 5), read the 3.3 V rule (0-3) and how to connect Logic (0-4) first.

HDMI, SDRAM, the RGB LED, the TF card and the speaker are not looked at in this exercise (the exercises of chapter 15 check them). Building the factory LiteX SoC yourself is 8-27.
To build it with a Tang Nano 9K, open "Building it with the Tang Nano 9K" in step 4 (8-2). The 9K has a different factory circuit and different board LED pins, so steps 1, 5 and 6 are written for the 20K only.
There is no scope figure (what we look at is 0 or 1 and the order, so it is a Logic figure).

The commands are typed in WSL2 (Ubuntu) on Windows 11. The first line of each command box says where to type it: `# bash on WSL2` or `# PowerShell on Windows`. On a Linux PC, type only the bash boxes and skip the PowerShell boxes.

You need the following 3 things. The breadboard, the batteries and the AD3 are in the "Parts" table of step 4.

| Item | Role |
| --- | --- |
| Tang Nano 20K | The FPGA board. It carries a USB-C port and a circuit that programs over USB (BL616, which serves as both USB-JTAG and USB serial) (8-2) |
| USB-C cable | Connects the PC and the board. One cable does both power and programming. A charge-only cable does not work |
| OSS CAD Suite | A bundle of open tools. It includes synthesis (yosys), place-and-route (nextpnr), bitstream generation (Apicula's `gowin_pack`) and programming (openFPGALoader) |

Gowin's tools (Gowin EDA) can do the same. Like Verilator in chapters 0 to 7, this book proceeds with open tools
that can be run from the command line (the "open tools" column of 8-2).

## 1. Connect USB and look at the factory behavior

Connect it to the PC with a USB-C cable. For a board without pin headers, this check can be done even before inserting it into a breadboard.

- According to Sipeed's unboxing page, the factory circuit is LiteX (a small computer built inside the FPGA. "What LiteX is" below), and **the LEDs chase when the power is turned on**
- According to the same page, a serial port appears on the PC, and opening it at 115 200 bps shows the LiteX terminal. Typing `leds 62` lights only 1 LED. Getting as far as the terminal was also checked here ("Example: VS Code's Serial Monitor…" below)
- If the LEDs do not chase, change the cable (is it charge-only?) and the USB port. A board whose flash has been rewritten does not chase, so go on to steps 2 and 3

### What LiteX is

[LiteX](https://github.com/enjoy-digital/litex) is an open-source tool (BSD-2-Clause) that assembles a small computer (SoC) inside the FPGA from a CPU, memory, a UART, timers and so on.

- The factory circuit of the 20K is built from the 20K definition that comes with LiteX. This definition contains a circuit that chases the 6 LEDs in turn (`LedChaser`). This circuit is why the LEDs chase in step 1
- The terminal belongs to the LiteX BIOS. `leds` is a command that writes a value to the LED register, and 62 is 111110 in binary. The LEDs light at 0, so only 1 lights (read from the LiteX source, not seen on hardware)
- Installing LiteX on a PC, building an SoC yourself and running your own C on it is 8-27

## 2. Install the tools

What Yosys, nextpnr, gowin_pack and openFPGALoader each do is summarized in [0-12](../00-tools/12-fpga-tool-roles.md).

[OSS CAD Suite releases](https://github.com/YosysHQ/oss-cad-suite-build/releases) come out every day. This book was checked with **the `2026-12-20` version for the tools that build circuits (Yosys, nextpnr, gowin_pack, openFPGALoader), and the `2026-10-14` version for the simulators (Verilator, Icarus Verilog)**.
On Linux (including WSL2), the 2 stages below install it. The first stage installs the whole 2026-10-14 version. There is also a Windows version (`oss-cad-suite-windows-x64-….tgz`) (not tried in this exercise).

```bash
# bash on WSL2
wget https://github.com/YosysHQ/oss-cad-suite-build/releases/download/2026-10-14/oss-cad-suite-linux-x64-20261014.tgz
tar xzf oss-cad-suite-linux-x64-20261014.tgz
source oss-cad-suite/environment      # add the tools to this terminal's PATH
```

The second stage makes small scripts that call only the circuit-building tools of the 2026-12-20 version, and puts them at the front of `PATH`.

```bash
# bash on WSL2 (in the same folder as above)
wget https://github.com/YosysHQ/oss-cad-suite-build/releases/download/2026-12-20/oss-cad-suite-linux-x64-20261220.tgz
mkdir oss-20261220 fpga-20261220
tar xzf oss-cad-suite-linux-x64-20261220.tgz -C oss-20261220
for t in yosys yosys-abc yosys-config nextpnr-himbaechel gowin_pack gowin_unpack openFPGALoader; do
  printf '#!/bin/sh\nexec "%s/oss-20261220/oss-cad-suite/bin/%s" "$@"\n' "$PWD" "$t" > fpga-20261220/$t
  chmod +x fpga-20261220/$t
done
export PATH="$PWD/fpga-20261220:$PATH"   # type this after environment
```

- `source oss-cad-suite/environment` puts OSS CAD Suite's `bin` at the front of that terminal's `PATH`. After reopening the terminal, type the `source` line and the last `export` line again
- **Why the 2 versions are mixed**: some circuits built with nextpnr and gowin_pack of 2026-10-14 misbehaved only on the real board (11-22), and their timing estimates did not count paths through small LUTs (9-3).
  In Apicula's hardware-in-the-loop test (HIL), the input registers built with the 2026-10-14 version also stuck at 0 ([apicula #668](https://github.com/YosysHQ/apicula/issues/668), fixed in the 2026-12-20 version).
  On the other hand, with Verilator of the 2026-12-20 version (5.055), some of this book's testbenches do not pass. For the simulators, use the 2026-10-14 version, the same as CI
- Keep the 3 tools that build circuits (Yosys, nextpnr, gowin_pack) at the same version. Yosys of 2026-12-15 (0.72+2) stopped partway through the synthesis of 15-7 ([yosys #6676](https://github.com/YosysHQ/yosys/issues/6676)). The 2026-12-20 version (0.72+34) does not stop
- Whether the tools build the board's parts (multipliers, memory, PLL and so on) correctly can be checked with the board connected, by `sh doTest-hw-tang-nano-20k.sh` (it runs Apicula's HIL; usage is in the Apicula HIL section of [tests/fpga-hw/README.md](../../../tests/fpga-hw/README.md))
- Even if a Yosys installed with the OS's `apt` (0.33 on Ubuntu 24.04) is present, the OSS CAD Suite one is found first in a terminal that has read `environment`. Check which one is used with `yosys -V`.
  0.33 has no `-family` option for `synth_gowin` and cannot synthesize for the 20K (0-10)
- Pin the version by date. The numbers in the results change little by little between daily versions

Check that they are installed by printing their versions. The results here (2026-12-21):

```bash
# bash on WSL2
yosys -V
nextpnr-himbaechel --version
openFPGALoader --Version
```

```text
Yosys 0.72+34 (git sha1 f91aacab1, Release, Clang /usr/bin/clang++ 21.1.8)
"nextpnr-himbaechel" -- Next Generation Place and Route (Version nextpnr-0.11.1-218-g0989c9d4)
openFPGALoader v1.2.0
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
The FPGA of the Tang Nano 20K (GW2AR-18) is the `GW2A(R)-18(C)` line of the list (printed with openFPGALoader v1.2.0 on 2026-12-21; the same with v1.1.1).

## 3. Find the FPGA from the PC

With the board still connected to the PC by the USB-C cable, type the following 2 commands.
On WSL2, hand the USB device to WSL2 first ("When nothing appears in `lsusb` on WSL2" below. On a PC doing this for the first time, this is where it stops).

```bash
# bash on WSL2
lsusb | grep 0403:6010
openFPGALoader -b tangnano20k --detect
```

- openFPGALoader treats the 20K's programmer as `ft2232` (USB ID `0403:6010`) (the tables of `--list-boards` and `--list-cables`). If the 1st line shows that ID, the PC sees the programmer
- `--detect` reads the FPGA's part number (IDCODE) through the programmer. The 20K's FPGA is `0x0000081b`, and if the name `GW2A(R)-18(C)` appears, it reaches the FPGA (the table of `--list-fpga`). On the PC here (openFPGALoader v1.1.1) the following lines appeared (2026-12-12)

  ```text
  Jtag frequency : requested 6.00MHz    -> real 6.00MHz
  index 0:
      idcode 0x81b
      manufacturer Gowin
      family GW2A
      model  GW2A(R)-18(C)
      irlength 8
  ```

- To list only the programmers, use `openFPGALoader --scan-usb`. With no board connected it prints `No USB devices found` (checked on the PC here)
- If it appears in `lsusb` but `--detect` stops with `unable to open ftdi device: -4 (usb_open() failed)`, the udev rules are not installed (an ordinary user cannot open the programmer). Install `99-openfpgaloader.rules` from the openFPGALoader repository and reload the rules. The user must be in the `plugdev` group (see with `id`)

  ```bash
  # bash on WSL2
  sudo cp 99-openfpgaloader.rules /etc/udev/rules.d/
  sudo udevadm control --reload-rules && sudo udevadm trigger
  ```

- If it is not found, suspect the udev rules and, on WSL2, the usbipd settings ("When nothing appears in `lsusb` on WSL2" below). If that fails, try updating the programmer's firmware as on Sipeed's page

### When nothing appears in `lsusb` on WSL2

<details><summary>Handing the board to WSL2 with usbipd-win (4 steps in PowerShell and bash)</summary>

WSL2 does not see Windows USB devices by itself. usbipd-win on the Windows side hands the devices to WSL2 one by one.

1. In PowerShell on Windows, type the following and look for the line of `0403:6010` (`USB Serial Converter A, USB Serial Converter B`). If there is no such line, Windows does not see the board either. Change the cable (is it charge-only?) and the USB port

   ```powershell
   # PowerShell on Windows
   usbipd list
   ```

2. Share it with the `BUSID` of that line (e.g. `2-11`. It changes with the port used). Type this in **an administrator PowerShell**, only the first time. `STATE` becomes `Shared`

   ```powershell
   # PowerShell on Windows (run as administrator)
   usbipd bind --busid 2-11
   ```

3. In an ordinary PowerShell (not administrator), attach it to WSL2

   ```powershell
   # PowerShell on Windows
   usbipd attach --wsl --busid 2-11
   ```

4. In bash on WSL2, type the following. It is fine if the line `Future Technology Devices International, Ltd FT2232C/D/H Dual UART/FIFO IC` appears

   ```bash
   # bash on WSL2
   lsusb | grep 0403:6010
   ```

- **Replugging releases the `attach`** (`bind` remains). If you replug for each programming, keep `usbipd attach --wsl --busid 2-11 --auto-attach` open in PowerShell on Windows. From bash on WSL2, `sh doUSB-attach-Tang-Nano.sh` in the root of the repository does the same (it finds the BUSID from the line of `0403:6010`. Stop it with Ctrl+C)
- While it is attached, Windows cannot see it. When programming with the Windows version of the Gowin IDE, type `usbipd detach --busid 2-11` in PowerShell on Windows to give it back
- On 2026-12-12, steps 1 to 4 were done on the author's PC (usbipd-win, WSL2 with Ubuntu 24.04), and the line above was seen in `lsusb`

</details>

### Finding the serial port (`/dev/ttyUSB*`)

After the `attach`, Linux's `ftdi_sio` driver sees the programmer as the 2 ports of an FT2232 and makes 2 serial ports.
The one connected to the FPGA UART (8-26) is **the 2nd (`if01`)**, and the 1st (`if00`) is the programming (JTAG) port.

```bash
# bash on WSL2
ls -l /dev/serial/by-id/
```

On the PC here the following lines appeared (2026-12-12). `2025030317` is a per-board number and changes with the board.

```text
usb-SIPEED_USB_Debugger_2025030317-if00-port0 -> ../../ttyUSB0
usb-SIPEED_USB_Debugger_2025030317-if01-port0 -> ../../ttyUSB1
```

| Port | End of the by-id name | Use |
| --- | --- | --- |
| `/dev/ttyUSB0` | `-if00-port0` | Programming (JTAG). Used by openFPGALoader. Do not open it in a terminal |
| `/dev/ttyUSB1` | `-if01-port0` | The FPGA UART. This is the one to open in a terminal (`miniterm` and so on) |

- The `ttyUSB` number changes if another USB serial device was connected first or after replugging. To open it by a fixed name, use `/dev/serial/by-id/usb-SIPEED_USB_Debugger_…-if01-port0`
- If there is no `/dev/serial/by-id/` and no `ttyUSB` appears, the `attach` has not been done yet (3 above). If it appears in `lsusb` but no `ttyUSB` appears, look for the line `FTDI USB Serial Device converter now attached to ttyUSB…` with `dmesg | tail`
- The port is owned by `root:plugdev` (read and write up to the group). If the user is in the `plugdev` or `dialout` group (see with `id`), it can be opened without `sudo`

### Example: opening the factory LiteX terminal with VS Code's Serial Monitor

The LiteX terminal of step 1 can also be opened with the VS Code extension [Serial Monitor](https://marketplace.visualstudio.com/items?itemName=ms-vscode.vscode-serial-monitor) (Microsoft).
Installed in VS Code connected to WSL2, it shows a "Serial Monitor" tab in the bottom panel. Choose as follows there and press "Start Monitoring".

| Field | Value to choose |
| --- | --- |
| Monitor Mode | Serial |
| View Mode | Text |
| Port | `/dev/ttyUSB1 - SIPEED` (`ttyUSB0` is the JTAG port, so do not choose it) |
| Baud rate | 115200 |
| Line ending | CRLF |

When it is open and you press Enter, the `litex>` prompt appears. Typing `help` in the bottom field and sending it returns the list of BIOS commands.
On the PC here (a 20K as shipped) it was as follows (2026-12-12).

```text
---- Opened the serial port /dev/ttyUSB1 ----
---- Sent utf8 encoded message: "help\r\n" ----
help

LiteX BIOS, available commands:

leds                     - Set Leds value
buttons                  - Get Buttons value
flush_l2_cache           - Flush L2 cache
flush_cpu_dcache         - Flush CPU data cache
crc                      - Compute CRC32 of a part of the address space
ident                    - Identifier of the system
help                     - Print this help

serialboot               - Boot from Serial (SFL)
reboot                   - Reboot
boot                     - Boot from Memory

mem_cmp                  - Compare memory content
mem_speed                - Test memory speed
mem_test                 - Test memory access
mem_copy                 - Copy address space
mem_write                - Write address space
mem_read                 - Read address space
mem_list                 - List available memory regions

sdram_mr_write           - Write SDRAM Mode Register
sdram_test               - Test SDRAM
sdram_init               - Initialize SDRAM (Init + Calibration)

litex>
litex>
```

- The list has `leds` and `buttons`, so the `leds 62` of step 1 (light only 1 LED) can be typed from this terminal. `buttons` reads the state of the 2 buttons
- The 3 `sdram_` commands handle the SDRAM inside the package of the 20K's FPGA
- If the list appears, the round trip PC → USB serial (`ttyUSB1`) → LiteX inside the FPGA → PC works. The echo of 8-26 uses the same port
- If no characters come back at all, check that Port is not `ttyUSB0` and that Baud rate is 115200. A board whose flash has been rewritten has no LiteX, so nothing comes back. If it is none of these, replug USB ("When only the UART path stops" in the 8-26's [side note](26-uart-limit/README.md))

- `serialboot` in the list is a command that sends C built on the PC over the USB serial into main memory and runs it. How it works (with a figure) and how to type it are in "How `serialboot` works" in the [8-27 Building an SoC with LiteX](27-litex-soc.md). **On a real 20K, no C of our own has been loaded yet**
- Memory commands such as `mem_test` can test whether the FPGA, the SDRAM in the package and the USB serial work together. The result here (`mem_test` of the 8 MiB SDRAM gave `Memtest OK`) and how to type it are in the [side note: testing the board with the factory LiteX terminal](03-litex-bios/README.md)

## 4. Insert it into a breadboard

The exercises from chapter 8 on insert the board into a breadboard, measure with the AD3's Logic, and run on batteries when away from the PC. That way of inserting is decided here.
Nothing is programmed yet, so the circuit is only the connection to the AD3. 8-4, 8-5 and 8-7 measure with this connection as it is.
Steps 1 to 3 can be done before inserting it into the breadboard.

### Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/03-tang-nano-20k-first-test-1.svg)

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
- `5V` (position 40) and `3V3_19`, `3V3_25` (positions 19 and 25) are power pins. In this exercise nothing is connected to them

### Parts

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

### Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/03-tang-nano-20k-first-test-1.svg)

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
- A "position" is the number beside a pin name in the figures (the order counted from the end of the header). It is not printed on the board and is not an FPGA pin number (8-2)
- Positions 01–20 are in the lower row (row h) and positions 21–40 in the upper row (row b). The USB-C is on the position 01 side (left). The board covers columns 10–29
- Take the wires from the outer holes. The holes of rows c to g are under the board's PCB and are not used
- GND (position 39) is in column 11 of the upper row. Run it from a11 up to the upper − rail, and join the upper and lower − rails at column 30
- Wire colors: black only for GND. Green and yellow for the DIO of the AD3. Red only for the + from the batteries to the board's `5V`
- If your board has no pin headers, solder the headers on first. If a header is bent, the two rows do not go in at the same time

#### Running on batteries

After programming, the board can run away from the PC on 3 AA batteries (4.5 V). Every wiring diagram from Chapter 8 on includes this wiring.
Programming and the UART to the PC need the USB-C cable, so the batteries are for running a programmed circuit away from the PC.

- Put the battery + into column 1 (`a1`), through the Schottky diode D<sub>1</sub> (1N5819. `b1` is the anode, and the cathode on the striped side is `b5`),
  to the upper + rail (from `a5`). From the + rail, run a red wire down to the board's `5V` (position 40, column 10). The battery − goes to the upper − rail.
  D<sub>1</sub> is in row b to keep clear of the drawing of the USB-C cable
- **D<sub>1</sub> stops the USB 5 V from flowing into the batteries when the USB cable and the batteries are connected at the same time** (the same idea as on VSYS of the Pico 2 in 11-11 of the circuits book).
  The 4.5 V of the batteries drops by about 0.3 V across D<sub>1</sub>, so about 4.2 V reaches `5V` (calculated). With USB connected, the USB 5 V is higher, so the board takes its power from USB
- The upper + rail carries about 4.2 V, which is higher than the FPGA IO (3.3 V). **Do not run a wire from the + rail to an IO pin** (0-3)
- **It has not been checked whether the board runs on power fed into the `5V` pin, or whether the board's internal supplies (3.3 V and others) come up from 4.2 V**.
  If it does not run, change to 4 NiMH batteries (4.8 V) or power it from USB-C
- The only current through the breadboard is the board's current (expected around 100 mA, not measured), which is within the limits of the breadboard (200 mA per hole, 500 mA in total)

#### Building it with the Tang Nano 9K

<details><summary>Schematic, wiring diagram and board name for the 9K (Fig. 3, Fig. 4)</summary>

The 9K (8-2) fits the same way. Its header rows are 9 pitches (22.8 mm) apart, so insert it in rows b and i. The board is long (24 columns), so use a full breadboard (63 columns). As with the 20K, insert it from column 10 and leave columns 1–9 on the left for the batteries and the diode.
Where the 20K has IO73 and IO74 (positions 01 and 02), the 9K has IO38 and IO37.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/03-tang-nano-20k-first-test-2.svg)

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

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/03-tang-nano-20k-first-test-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 4 With the Tang Nano 9K, AD3 to IO38, IO37 (positions 01, 02)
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
    pins: [DIO0, DIO1, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - -t32 -- a32 black
  - -t39 -- -b39 black
  - AD.GND -- -b14 black
  - AD.DIO0 -- j10 green
  - AD.DIO1 -- j11 yellow
```

</details>

- The rows that face each other are a↔h, b↔i and c↔j; with b↔i, 1 hole (rows a and j) is left outside. The holes of rows c to h are under the board's PCB
- Positions 01–24 are in the lower row (row i) and positions 25–48 in the upper row (row b). `5V` is position 31 (column 27) and `GND` is position 26 (column 32), in other places than on the 20K
- **`IO79`–`IO86` in the right column are 1.8 V**, so this book does not use them for measured lines (0-3). IO38 and IO37 are 3.3 V
- The battery + goes from `a1` through D<sub>1</sub> (`c1` is the anode, `c5` the cathode) to the + rail, and from the + rail to `5V` (`a27`). The − rails are joined top and bottom at column 39
- If the rails of your full breadboard are split in the middle, bridge the gap in the upper and lower − rails with a wire
- Of the exercises that show batteries, only 12-4 inserts the board from column 1, because the parts on the right leave no room to move it to column 10. There the batteries go straight into the rails at the left end, and the diode stands vertically in the `5V` column
- The board name is `tangnano9k` (`openFPGALoader -b tangnano9k --detect`. Not run). In the FPGA list it is the `GW1N(R)-9C` line (`0x0100481b`)
- To build the exercises from 8-4 on with the 9K, use the 9K numbers for `IO_LOC` in the constraint file (the differences in the clock, button, LED and USB serial numbers are in the table of 8-2 and in 8-25)

</details>

## 5. Program a self-test

It lights the 6 LEDs one at a time in turn every 0.5 seconds. While button S1 is held, all 6 light, and while S2 is held, all 6 go out.

```verilog
// Self-test for when the Tang Nano 20K arrives. Lights the board's 6 LEDs one at a time in turn every 0.5 seconds; the 2 buttons light all or turn all off
module top #(
    parameter STEP = 13_500_000        // clocks to keep one LED lit (0.5 s at 27 MHz. 3 s per round of 6)
) (
    input        clk,                  // pin 4. The board's 27 MHz
    input        s1,                   // pin 88. Button S1 (1 when pressed). All 6 light while held
    input        s2,                   // pin 87. Button S2 (1 when pressed). All 6 go out while held
    output [5:0] led_n                 // pins 15 to 20. Board LEDs (lit by 0)
);
    localparam integer W = $clog2(STEP);
    reg [W-1:0] cnt;
    reg [2:0]   pos;                   // 0 to 5. Which LED to light now

    initial begin                      // no reset. The values right after programming are set here
        cnt = {W{1'b0}};
        pos = 3'd0;
    end

    always @(posedge clk)
        if (cnt == STEP[W-1:0] - 1'b1) begin
            cnt <= {W{1'b0}};
            pos <= (pos >= 3'd5) ? 3'd0 : pos + 3'd1;   // returns to 0 even if it starts at 6 or 7
        end else
            cnt <= cnt + 1'b1;

    wire [5:0] walk = 6'b000001 << pos;                  // only one 1
    wire [5:0] led  = s1 ? 6'b111111 : s2 ? 6'b000000 : walk;

    assign led_n = ~led;
endmodule
```

- The buttons are not used for reset, so **the LEDs run without pressing a button**
- One LED is 0.5 s and one round 3.000 s. If 10 rounds timed with a watch take 30 s, the 27 MHz oscillator is working

The constraints file `top.cst` (the numbers are the same as in Sipeed's example. The buttons are `PULL_MODE=DOWN` as in 8-25).

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "s1" 88;
IO_PORT "s1" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "s2" 87;
IO_PORT "s2" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "led_n[0]" 15;
IO_PORT "led_n[0]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[1]" 16;
IO_PORT "led_n[1]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[2]" 17;
IO_PORT "led_n[2]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[3]" 18;
IO_PORT "led_n[3]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[4]" 19;
IO_PORT "led_n[4]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[5]" 20;
IO_PORT "led_n[5]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
```

Synthesis through programming can be done with the single script `sim/03-build.sh`. The Verilog and constraints above are copied in `sim/` (`03-tang-nano-20k-first-test-top.v`, `03-tang-nano-20k-first-test.cst`).

```bash
# bash on WSL2 (in this exercise's folder 06-fpga/08-fpga-board)
sh sim/03-build.sh                    # synthesis, place-and-route, bitstream and programming
NOLOAD=1 sh sim/03-build.sh           # with no board, stop after making top.fs
sh sim/03-build.sh top.v top.cst      # use your own edited top.v and top.cst
```

- It first prints the tool versions (Yosys, nextpnr-himbaechel, Apicula of gowin_pack, openFPGALoader). When writing down results, write the versions too
- The products (`top.json`, `pnr.json`, `top.fs`) go to `/tmp/build-8-3` (can be changed with `OUT=…`)
- It stops if a tool is not found. Add the `bin` of OSS CAD Suite to `PATH` (step 2)

Inside, the script types the following 4 steps in order. Typing them by hand is the same.

```bash
# contents of 03-build.sh (excerpt. In the folder holding top.v and top.cst)
yosys -p "read_verilog top.v; synth_gowin -family gw2a -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

On 2026-12-12, this was run through the last line on the author's PC (WSL2, Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63, gowin_pack (Apicula 0.35.dev3) of OSS CAD Suite 2026-10-14, openFPGALoader v1.1.1), and `Done` appeared after `Load SRAM ... 100.00%`. The script `sim/03-build.sh` also got through programming on the same day. This writes to the SRAM inside the FPGA (8-12). **The flash is not rewritten, so turning the power off and on returns to the factory LiteX.**
Run again with Yosys (0.72+34), nextpnr (0.11.1-218) and gowin_pack of the 2026-12-20 version, the place-and-route result was LUT4 58 / 20,736, DFF 27, IOB 9, the estimated maximum frequency 292.48 MHz, and `top.fs` 4,618,824 bytes (2026-12-21).
With nextpnr of the 2026-12-15 version (0.11.1-179), the frequency estimate was 317.76 MHz and the rest was the same.

The following lines appear along the way, but neither is an error.

- 55 lines from `Info: Cell O_sdram_clk not found` to `IO_sdram_dq[31]`: the package of the 20K's FPGA contains SDRAM, and nextpnr tries to apply the fixed placement of its pins. This circuit does not use the SDRAM, so it only reports that there is no part with that name (`Info` lines)
- `UserWarning: Numpy is not available` from `gowin_pack` (also `Msgspec` and `fastcrc`): a notice that the Python inside OSS CAD Suite lacks the parts that make it faster. The contents of `top.fs` do not change (the same 4,618,824 bytes).
  To silence it, install the 3 into the Python (3.11) inside the 2026-12-20 version (`oss-20261220/oss-cad-suite`). `pip3` is in `py3bin`, not `bin` (it is not found with the `PATH` that adds `bin`).
  After replacing OSS CAD Suite with a newer dated version, install them again

  ```bash
  # bash on WSL2
  oss-20261220/oss-cad-suite/py3bin/pip3 install numpy msgspec fastcrc   # in the folder of step 2
  NOLOAD=1 sh sim/03-build.sh 2>&1 | sed -n '/== 3/,$p'    # gone if no UserWarning appears under == 3
  ```

### Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/03-tang-nano-20k-first-test-3.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 5 The AD3 Logic reads the 6 self-test LEDs. Runs on batteries too
board: full
parts:
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, GND]
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  U1: tang-nano-20k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  D1: schottky c1 c5 1N5819 cap=above
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - AD.DIO0 -- j15 yellow
  - AD.DIO1 -- j16 green
  - AD.DIO2 -- j24 blue
  - AD.DIO3 -- j25 orange
  - AD.DIO4 -- j26 purple
  - AD.DIO5 -- j27 brown
  - AD.GND -- j29 black
expect:
  - match: (FPGA
    why: This circuit lights the board LEDs; the AD3 DIO only reads the same signals as inputs, so nothing conflicts
```

</details>

- The board is inserted from column 10. The LED pins line up on the lower row as `IO15` `IO16` (columns 15 and 16) and `IO17` `IO20` `IO19` `IO18` (columns 24 to 27. Not in number order)
- Connect DIO0 to DIO5 of the AD3 in this order from the left so the wires do not cross, and connect GND to `GND` (column 29).
  **DIO3 is `led_n[5]` and DIO5 is `led_n[3]`, swapped**, so in Logic name the lines and reorder them. Set the AD3's DIO to 3.3 V (0-4).
  **If 0 and 1 can be read here, the soldering of these 6 header pins and `GND` is checked too**
- The battery + goes into column 1, and through the Schottky diode D<sub>1</sub> (1N5819. `c1` is the anode, the band side is `c5`) to the upper + rail.
  Connect the board's `5V` (column 10) to the + rail and `GND` (column 11) to the − rail
- The idea of the batteries and D<sub>1</sub> is the same as "Running on batteries" in step 4. The differences from Fig. 2 are the full breadboard, D<sub>1</sub> in row c, and the AD3 wires moved to the 6 LEDs
- Without batteries, leave out the batteries and D<sub>1</sub> and go as far as step 5

### Instrument settings

| Item | Setting |
| --- | --- |
| Logic | Enable DIO0 to DIO5. Names: DIO0 to 2 are `led_n0` to `2`, DIO5, 4, 3 are `led_n3`, `4`, `5`. The DIO is 3.3 V. Share GND (0-4) |
| Time base | 500 ms/div (5 s window). 500 ms before the trigger |
| Sampling | 1 kS/s (changes every 0.5 s) |
| Trigger | falling edge of DIO0 (the moment the 1st LED lights) |

### Expected Logic screen

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/logic/03-tang-nano-20k-first-test.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 6 0 (lit) walks led_n[0] to [5], 0.5 s each, 3 s round
device: ad3
time: 500ms/div
start: -500ms
sample: 1kHz
signals:
  led_n0: dio0 edges -500ms=1 0s=0 500ms=1 3000ms=0 3500ms=1
  led_n1: dio1 edges -500ms=1 500ms=0 1000ms=1 3500ms=0 4000ms=1
  led_n2: dio2 edges -500ms=1 1000ms=0 1500ms=1 4000ms=0
  led_n3: dio5 edges -500ms=1 1500ms=0 2000ms=1
  led_n4: dio4 edges -500ms=1 2000ms=0 2500ms=1
  led_n5: dio3 edges -500ms=0 0s=1 2500ms=0 3000ms=1
cursors: [250ms, 3250ms]
trigger: led_n0 falling at 0s
```

</details>

The two cursors are placed in the middle of the 0 of `led_n[0]`, one round apart. ΔX (delta X) is one round of 3.000 s.
If a line never goes to 0, suspect the soldering of that pin's header.

## 6. Unplug USB and run on batteries

With Fig. 5 as it is, unplug the USB cable.

- If the LEDs keep chasing, the board is running on the batteries fed into the `5V` pin (the SRAM contents remain as long as the power is not cut)
- Removing the batteries too and reconnecting them erases the SRAM and returns to the factory LiteX (the same chasing as in step 1)
- **Whether power can be fed from the `5V` pin, whether the board's internal supplies come up at about 4.2 V, and whether USB and the batteries may be connected at the same time have not been checked** (the board's schematic has not been read. Chapter 15 uses the same wiring, so check it here first).
  If it stops when USB is unplugged, change to 4 NiMH cells (4.8 V) or power it from USB-C

To try the other parts (the RGB LED, HDMI, sound and so on) right away, write Sipeed's prebuilt examples ([a side note: reading Sipeed's examples](02-tang-nano-examples/README.md).

## Values to check

Calculated values and values from the documentation. The hardware column is what was seen with the author's PC and 20K (2026-12-12).

| Step | Item | Value to check | Hardware (write what you see) |
| --- | --- | --- | --- |
| 1 | Right after connecting USB | The LEDs chase (Sipeed's unboxing page) | |
| 1 | Open `/dev/ttyUSB1` at 115 200 bps and send `help` | The `litex>` prompt and the list of BIOS commands | Appeared (2026-12-12) |
| 2 | `yosys -V` and the other 2 | The versions are printed | Printed (Yosys 0.72+34, nextpnr-0.11.1-218, openFPGALoader v1.2.0. 2026-12-21) |
| 3 | `lsusb` | A `0403:6010` line appears | Appeared (2026-12-12) |
| 3 | `--detect` | `GW2A(R)-18(C)` (IDCODE `0x0000081b`) | `GW2A(R)-18(C)`, `idcode 0x81b` (2026-12-12) |
| 4 | GND wire | Continuity between the AD3's GND and a11 on a tester | |
| 5 | LEDs | Light one at a time in turn. 0.500 s each, 3.000 s per cycle (30 s for 10 cycles) | Lit one at a time in turn (seen by eye. The time was not measured with Logic) |
| 5 | While S1 is held | All 6 light | They lit |
| 5 | While S2 is held | All 6 go out | They went out |
| 5 | Logic | Fig. 6. `led_n0` to `led_n5` go 0 in turn for 0.5 s each, ΔX = 3.000 s | |
| 6 | Unplug USB | The LEDs keep chasing | |
| 6 | Reconnect the batteries too | Back to the factory chasing | |

- Whether the LEDs light in the order of their positions has not been checked. Even if the order jumps, it is fine as long as each of the 6 lights once
- If all 6 stay lit, S1 is stuck at 1; if they stay dark, S2 is stuck at 1 (the button direction is reversed, or it is broken. The basis for reading the direction as "1 when pressed" is 8-25). When they stay dark, also suspect a failed programming. If pressing changes nothing, the buttons probably pull to GND

## Verification by simulation

With Verilator 5.053 (lint), Icarus Verilog 14.0 (test), Yosys 0.72+34, nextpnr-himbaechel 0.11.1-218 and gowin_pack (Apicula 0.37.dev33),
`sim/03-tang-nano-20k-first-test-top.v`, `sim/03-tang-nano-20k-first-test.cst` and `sim/03-tang-nano-20k-first-test-tb.v` of step 5 were run. The place-and-route and `gowin_pack` lines are the numbers of a rerun on 2026-12-21 with `NOLOAD=1 sh sim/03-build.sh`
(a test that runs 4.6 s at 27 MHz and holds S1 from 3.2 s and S2 from 3.7 s for 0.2 s each).

| Item | Number in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`) | 0 warnings | 0 | Matched |
| LED order | One at a time from `led_n[0]` to `[5]` | 111110 → 111101 → … → 011111 → 111110 | Matched |
| Time per LED, per cycle | 0.500 s, 3.000 s | Every 0.500013 s, 3.000078 s (the rounding of the test clock's half period) | Matched |
| While S1 is held | All 6 light | 000000 from 3.2 to 3.4 s | Matched |
| While S2 is held | All 6 go out | 111111 from 3.7 to 3.9 s | Matched |
| Place-and-route | LUT4 58, DFF 27, IOB 9, 292.48 MHz | Same (the frequency changes with the tool version) | Matched |
| `gowin_pack` | 4,618,824 bytes | 4,618,824 bytes | Matched |

The numbers and names in step 3 were read from the tables of openFPGALoader v1.1.1. Installing the tools, finding the board and inserting it into the breadboard (steps 1 to 4) have no Verilog, so they are outside simulation.
Not checked: the LED chasing in step 1, the wiring of step 4, the measurement with Logic in step 5, and step 6 (batteries).

## Sources

Original.

- Factory LiteX, the LEDs chasing at power-on, the 115 200 bps terminal and the `leds` command: Sipeed's [Tang Nano 20K Unbox](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/example/unbox.html).
  The LiteX source is [litex in TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example/tree/main/litex) (build steps in `how_to_build.md`)
- What LiteX is: [the LiteX README](https://github.com/enjoy-digital/litex). The 20K definition is litex-boards'
  [`targets/sipeed_tang_nano_20k.py`](https://github.com/litex-hub/litex-boards/blob/master/litex_boards/targets/sipeed_tang_nano_20k.py),
  the `leds` command is in [`bios/cmds/cmd_bios.c`](https://github.com/enjoy-digital/litex/blob/master/litex/soc/software/bios/cmds/cmd_bios.c),
  and the LED polarity is in [`cores/led.py`](https://github.com/enjoy-digital/litex/blob/master/litex/soc/cores/led.py)
- Board specification (BL616, LEDs light at 0, 2 buttons), pinout and row spacing: the pinout and dimension drawings on Sipeed's [Tang Nano 20K page](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- Tang Nano 9K pinout, row spacing and 1.8 V pins: the pinout and dimension drawings on Sipeed's [Tang Nano 9K page](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
- Pin numbers: [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example)'s
  [`led/blink_leds/src/blink_leds.cst`](https://github.com/sipeed/TangNano-20K-example/blob/main/led/blink_leds/src/blink_leds.cst) (clock, LEDs) and
  [`hdmi/src/hdmi.cst`](https://github.com/sipeed/TangNano-20K-example/blob/main/hdmi/src/hdmi.cst) (buttons)
- OSS CAD Suite: the Releases of [YosysHQ/oss-cad-suite-build](https://github.com/YosysHQ/oss-cad-suite-build)
- How the programmer is handled, the IDCODE and the udev rule: `--list-boards`, `--list-cables`, `--list-fpga` and `99-openfpgaloader.rules` of [openFPGALoader](https://github.com/trabucayre/openFPGALoader)
- That the open tools support the Tang Nano 9K and 20K, and the commands for the 20K: the README and `examples/Makefile` of [Apicula](https://github.com/YosysHQ/apicula)
