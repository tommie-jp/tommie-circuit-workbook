---
book: fpga
chapter: 0
id: 0-9
title: Write the Pico 2 with the Debug Probe and read the UART log
tier: 200
source: 自作
board: BB
device: PICO
ja: 5f5b8e9a81025b61365c56f9eb11f75945bb8f1b
---

# 0-9 Write the Pico 2 with the Debug Probe and read the UART log

> [!WARNING]
> **This exercise has not been built on hardware.** The Pico 2 program was checked to build as far as the `.elf` and the `.uf2` and with a mock on the PC,
> but it has not been written with the Debug Probe and run. The "Values to check" are calculated values or rough guides, not measured values.

In 0-2 the program was written by connecting USB while holding the BOOTSEL button and copying the `.uf2` to the drive that appeared.
Pressing the button and replugging USB at every rewrite is tedious, and it shakes the wiring on the breadboard.
With the **Raspberry Pi Debug Probe** the Pico 2 can be written through SWD (the pins dedicated to writing and debugging).
The same Probe shows the UART of the Pico 2 to the PC as a serial port, so the `printf` log can be read too.

In this exercise a program that outputs one line, `tick 0`, `tick 1` …, every second is written with the Probe and read through the Probe's UART.
The same line (GP0) is also connected to the AD3 Logic, and Protocol (UART decoding) is checked to read the same characters. The Pico 2 exercises from Chapter 5 on read their logs this way.

## Overview

- The Probe has two ports. **D** (SWD) connects to the 3 pads at the end of the Pico 2 (SWCLK, GND, SWDIO), **U** (UART) to pins 1–3 of the Pico 2 (GP0, GP1, GND)
- The UART is connected with **TX and RX crossed**. The Probe's TX (sent by the Probe) goes to GP1 of the Pico 2 (RX of UART0), and GP0 of the Pico 2 (TX of UART0) goes to the Probe's RX
- The Probe's I/O is 3.3 V, the same as the Pico 2 pins (0-3). The Probe is powered from the PC's USB and the Pico 2 from its own USB. The two GNDs are connected by the Probe's wire
- SWD writes the `.elf` (not the `.uf2`). The writing tool is OpenOCD, and the setting for the Pico 2 (RP2350), `target/rp2350.cfg`, is in Raspberry Pi's OpenOCD
- The `\n` at the end of a `printf` line is sent by the Pico SDK as `\r\n` (CR and LF) (the SDK default `PICO_STDIO_DEFAULT_CRLF` is 1). One line `tick 0` is 8 characters
- At 115200 bps 8N1, one bit is 8.68 µs and one character of 10 bits is 86.8 µs. This is within the range of signals on a breadboard (3 MHz or less)

## Parts

| Symbol | Part | Qty | Role |
| --- | --- | --- | --- |
| MCU | Raspberry Pi Pico 2 (with pin headers) | 1 | runs the program |
| PROBE | Raspberry Pi Debug Probe (2 cables supplied) | 1 | writes through SWD, shows the UART to the PC |
| AD | Analog Discovery 3 | 1 | reads GP0 with Logic and Protocol |
| — | breadboard (full) | 1 | holds the Pico 2 |
| — | jumper wire | 2 | DIO0 and GND of the AD3 |
| — | USB cable (micro-B) | 2 | Pico 2 to PC, Probe to PC |

The supply is 3.3 V (made inside the Pico 2 from the 5 V of USB). It departs from the book's default of 5 V so that 5 V is not put on the Pico 2 pins (0-3).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/00-tools/circuit/09-debug-probe-uart.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Probe U to UART0 (GP0, GP1), AD3 DIO0 reads GP0
parts:
  MCU: pico2 3,8 mirror
  DP:
    type: device
    at: 10,4.8
    label: Debug Probe (U)
    pins: [RX, TX, UGND]
  AD:
    type: device
    at: 16,4.4
    label: AD3
    pins: [DIO0, GND]
  G1: ground 7,5.8
  G2: ground 14.4,5.6
wires:
  - MCU.GP0 -- 6,4.4
  - 6,4.4 -| DP.RX
  - MCU.GP1 -| DP.TX
  - MCU.GND3 -- 7,5.2
  - 7,5.2 -| DP.UGND
  - 7,5.2 -- 7,5.8
  - 6,4.4 -- 6,3.6 -- 14.4,3.6 -- 14.4,4.4
  - 14.4,4.4 -| AD.DIO0
  - 14.4,4.8 -| AD.GND
  - 14.4,4.8 -- 14.4,5.6
style:
  pitch: 1.2
```

</details>

- UART0 of the Pico 2 is GP0 (TX) and GP1 (RX). Connect the 3 wires of the Probe's U, and DIO0 (reads GP0) and GND of the AD3
- The AD3 only reads GP0 and outputs nothing
- The 3 SWD wires (Fig. 3) are not drawn, because the Pico 2 symbol in the schematic has no pads. See Fig. 3 for those connections

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/00-tools/breadboard/09-debug-probe-uart-1.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Probe U to GP0, GP1, GND, AD3 to GP0 and GND
board: full
parts:
  MCU: pico2 @ h15 use=GP0:UART0_TX,GP1:UART0_RX
  W1:
    type: usb-cable
    from: MCU.USB
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, GND]
  PROBE:
    type: device
    model: RPI-DEBUG-PROBE
    at: bottom
    pins: [TX, UGND, RX]
wires:
  - PROBE.TX -- j16
  - PROBE.RX -- j15
  - PROBE.UGND -- j17
  - AD.DIO0 -- i15 white
  - AD.GND -- i17 black
```

</details>

- `pico2 @ h15` is the orientation with the USB to the left. Column 15 of the lower row is pin 1 (GP0), column 16 is pin 2 (GP1) and column 17 is pin 3 (GND)
- The wires of the Probe's U go into row j, the wires of the AD3 into row i. Rows i and j of the same column are connected inside the board
- The Probe's wires have the colors of the supplied cable (orange is TX, black GND, yellow RX). The AD3 DIO0 is white, GND black. Red is not used (no power is distributed)
- The Probe is shown in the lower band turned 180 degrees (U on the right). The order of the Probe's port (TX, GND, RX) does not match the order of the Pico 2 pins (GP0, GP1, GND), so the Probe's black and orange cross at one place. The real cable twists there too
- The black GND wire of the AD3 passes over the Probe's yellow and orange. The wires are not connected to each other

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/00-tools/breadboard/09-debug-probe-uart-2.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 3 Debug Probe D to the SWD pads (SWCLK, GND, SWDIO)
board: full
parts:
  MCU: pico2 @ h15
  W1:
    type: usb-cable
    from: MCU.USB
  PROBE:
    type: device
    model: RPI-DEBUG-PROBE
    at: top
    pins: [SC, DGND, SD]
wires:
  - PROBE.SC -- MCU.SWCLK
  - PROBE.DGND -- MCU.SWGND
  - PROBE.SD -- MCU.SWDIO
```

</details>

- The SWD pads do not go into holes. Solder a 3-pin header to the pads, and plug in the supplied Probe cable whose end is a 0.1-inch socket
- The pads are at the end opposite the USB, in the order SWDIO, GND, SWCLK from the top. The Probe's port is SC, GND, SD from the left, so orange (SC) and yellow (SD) cross at one place
- Figs. 2 and 3 show the same Pico 2 and one Probe. The figures are split by port (in one figure, one set of wires would run across the whole board)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO0. Sampling at 10 MS/s. Trigger on the falling edge of DIO0 (the start bit at the beginning of a character) |
| Protocol (UART) | RX on DIO0, 115200 bps, 8 bits, no parity, 1 stop (8N1). Overlay the decoding on the Logic screen |
| serial port of the PC | the port the Probe's U provides (`/dev/ttyACM0` or similar on Linux), 115200 bps |

Sampling at 10 MS/s draws one bit of 8.68 µs with about 86 points. It is not too fast, but to fit one line (about 0.7 ms) and the next line (1 s later) on the same screen, lower it to 1 MS/s.

## Pico 2 program

The programs are listed with **C/C++ (Pico SDK) first and MicroPython second**. Both output `tick 0`, `tick 1` … on UART0 every second.

### C/C++ (Pico SDK)

`main.c`:

```c
#include <stdio.h>
#include "pico/stdlib.h"

int main(void) {
    stdio_init_all();             // printf goes to UART0 (GP0 TX, GP1 RX, 115200 bps)
    for (int n = 0; ; n++) {
        printf("tick %d\n", n);   // the SDK sends \n as \r\n
        sleep_ms(1000);
    }
}
```

`CMakeLists.txt`:

```cmake
cmake_minimum_required(VERSION 3.13)
set(PICO_BOARD pico2 CACHE STRING "Board type")
include(pico_sdk_import.cmake)
project(tick C CXX ASM)
pico_sdk_init()
add_executable(tick main.c)
target_link_libraries(tick pico_stdlib)
pico_enable_stdio_uart(tick 1)
pico_enable_stdio_usb(tick 0)
pico_add_extra_outputs(tick)
```

- `pico_enable_stdio_uart(tick 1)` sends `printf` to UART0. USB serial (`pico_enable_stdio_usb`) is not used (it is used in 5-14)
- The commands to build are the same as in 0-2. Both `build/tick.elf` (written through SWD) and `build/tick.uf2` (written with BOOTSEL) are made

### Write with the Debug Probe

```bash
# bash on WSL2
openocd -f interface/cmsis-dap.cfg -f target/rp2350.cfg -c "adapter speed 5000" \
    -c "program build/tick.elf verify reset exit"
```

- `interface/cmsis-dap.cfg` is the setting for the Probe (it talks the protocol called CMSIS-DAP), `target/rp2350.cfg` the setting for the RP2350 of the Pico 2
- `program … verify reset exit` writes, reads back and compares, resets the Pico 2 to run it, and ends OpenOCD
- The example in Raspberry Pi's documentation is for the Pico (RP2040) and says `target/rp2040.cfg`. For the Pico 2 change it to `rp2350.cfg`
- Use Raspberry Pi's version of OpenOCD (the one in the Pico extension of VS Code, or raspberrypi/openocd built yourself). On Linux, `sudo` is needed without USB permissions

### Read the log

```bash
# bash on WSL2
minicom -b 115200 -o -D /dev/ttyACM0
```

`tick 0`, `tick 1` … come out one line per second. Quit `minicom` with Ctrl-A followed by X. On Windows open the Probe's COM port at 115200 bps with Tera Term or similar.

### MicroPython

MicroPython writes the `.uf2` with BOOTSEL (not through SWD). The interactive screen (REPL) is on USB, so output to UART0 is made explicit with `machine.UART`. **It has not been run (not verified).**

```python
from machine import UART, Pin
from time import sleep_ms

uart = UART(0, baudrate=115200, tx=Pin(0), rx=Pin(1))

n = 0
while True:
    uart.write(b'tick %d\r\n' % n)   # same sequence as the C version (add CR and LF yourself)
    n += 1
    sleep_ms(1000)
```

## Expected Logic screen

The 8 characters of one line `tick 0` on GP0 are seen with a trigger on the falling edge of DIO0 (the start bit of the first character).
This is a calculated figure drawn on the assumption that the 8 characters follow without gaps, not a measured waveform (an estimate: the UART transmit FIFO holds 32 characters, so the 8 characters go in at once).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/00-tools/logic/09-debug-probe-uart.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 One line "tick 0" and CR, LF on GP0 (TX)
device: ad3
time: 80us/div
sample: 10MHz
signals:
  TX: dio0 pattern 110001011101010010110101100011010110101101000000100100000110010101100001001010000111 bit 8.681us
decode:
  UART: uart TX baud 115200 8N1 ascii
cursors: [17.362us, 104.172us]
trigger: TX falling at 17.362us
```

</details>

- X1 is the start of the start bit of `t` (17.36 µs), X2 the start of the next `i` (104.17 µs). ΔX = 86.81 µs is the length of one character (10 bits)
- The last two characters, `0x0D` (CR) and `0x0A` (LF), are the end of line the SDK made from `\n`
- One line is about 8 × 86.81 = 694 µs. The next line comes 1 second later

## Values to check

Not measured on hardware. Calculated values and rough guides.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| end of OpenOCD | a confirmation line such as `** Verified OK **` (rough guide; measure and write it in) | it was written through SWD and the readback agreed |
| serial screen of the PC | `tick 0`, `tick 1`, `tick 2` … (calculated value) | the Probe's U shows UART0 of the Pico 2 to the PC |
| Protocol decoding | `t` `i` `c` `k` ` ` `0` `0x0D` `0x0A` (calculated value) | the AD3 reads the same characters. The end of line is CR and LF |
| length of one character (ΔX) | 86.81 µs (calculated value; 10 bits ÷ 115200 bps) | the baud rate is 115200 bps |
| interval between lines | about 1 s (rough guide; the time of `printf` adds to `sleep_ms(1000)`) | measure and write it in |
| H voltage | about 3.3 V (rough guide) | the Probe's I/O and the Pico 2 pins agree at 3.3 V |

- If Protocol shows garbled characters, first recheck the baud rate (115200) and 8N1. Next check that the AD3 GND is connected (0-4)
- If nothing appears on the PC screen, check whether TX and RX are crossed (yellow and orange in Fig. 2)

## Verification by simulation (not applicable)

This is an exercise of Pico 2 C / MicroPython with the Debug Probe and the AD3; it has no Verilog. What was checked is the following.

- In the Docker of 0-2 (`wb-pico-sdk`, Pico SDK 2.2.0), `tick.elf` (394,444 bytes) and `tick.uf2` (31,744 bytes) were made from the `main.c` and `CMakeLists.txt` of the text
- That the default of `PICO_STDIO_DEFAULT_CRLF` is 1 was checked in `stdio.h` of `pico_stdio` in Pico SDK 2.2.0
- The sequence of 8 characters in Fig. 4 was made by converting `tick 0` and CR, LF into 8N1 bits. The decoding of the logic fence returned the 8 characters in the same order, and ΔX came out as 86.81 µs

Writing with OpenOCD, the Probe's serial port and the measurement with the AD3 need hardware, so they are not checked.

## Verification with the program

The program from the text was run on a PC, and the same quantities as in the text's table were compared (`npm run pico:test`). **It has not yet been tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| `printf` of C | 4 lines, `tick 0` to `tick 3`, in 3.5 s, every 1 s | C: mock of the Pico SDK |
| `uart.write` of MicroPython | 115200 8N1, GP0 TX, GP1 RX, 4 lines in 3.5 s (from `tick 0\r\n`), 1 s apart | MicroPython: stub of `machine` |

Not checked: that the SDK converts `\n` to `\r\n` (the mock does not convert), OpenOCD, the Probe, and the waveform seen on the AD3

## Sources

Original work. How to connect the Debug Probe and the commands for OpenOCD and `minicom` follow Raspberry Pi's Debug Probe documentation
(`microcontrollers/debug-probe` of [raspberrypi/documentation](https://github.com/raspberrypi/documentation)).
The RP2350 setting `rp2350.cfg` is in `tcl/target` of [raspberrypi/openocd](https://github.com/raspberrypi/openocd).
The default for CR and LF is from 2.2.0 of [raspberrypi/pico-sdk](https://github.com/raspberrypi/pico-sdk). The Probe's pin order and wire colors follow the parts table of tommie-fence.
