---
book: analog-discovery
chapter: 7
id: 7-3
title: Watching UART (Pico 2)
tier: 50
source: 自作 (計器の操作は Digilent の Using the Protocol Analyzer)
board: BB
ja: c53e1eaf4be4704a6fb58d50bfdb8f54847a6f11
---

# 7-3 Watching UART (Pico 2)

In the UART mode of **Protocol** (the protocol analyzer), the AD receives and decodes the characters that a Raspberry Pi Pico 2
sends from UART0 (GP0). Write a simple program into the Pico 2 that sends `'U'` every second (0x55,
01010101 in binary — the standard test character whose waveform, start and stop bits included, is easy to see).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/circuit/03-uart-pico.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 The AD3 receives UART0 of the Pico 2
parts:
  AD:
    type: device
    at: 1,2
    turn: mirror
    label: Analog Discovery
    pins: [DIO0, GND]
  MCU: pico2 5,4
wires:
  - AD.DIO0 -| 3,1.75
  - 3,1.75 -- MCU.GP0
  - AD.GND -| 3,2.25
  - 3,2.25 -- MCU.GND3
```

</details>

- Just connect **GP0 (UART0 TX)** of the Pico 2 to DIO0 of the AD (RX of Protocol).
  The AD only receives, so it sends nothing
- The Pico 2 is powered over USB (not drawn in this figure). **GND is also common with the AD through USB**,
  but a direct wire carries it as well, to avoid noise

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/breadboard/03-uart-pico.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 The breadboard and the Analog Discovery
board: half
parts:
  MCU: pico2 @ h5
  W1:
    type: usb-cable
    from: MCU.USB
  AD:
    type: device
    at: bottom
    label: Analog Discovery
    pins: [DIO0, GND]
wires:
  - AD.DIO0 -- j5 yellow
  - AD.GND -- j7 black
```

</details>

- `pico2 @ h5` points the USB to the left. **The left end of the lower row (h) is pin 1 = GP0**
  (h5), and the third is GND (h7)
- The wires avoid the holes of row h that the board itself uses and are taken from **the free row j in the same column**
  (j5 = column of GP0, j7 = column of GND)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Protocol | UART, RX = DIO0, Baud = 115200, 8N1 (8 data bits, no parity, 1 stop bit) |

On the Pico 2 side, run a program that sends `'U'` every second at the same 115200 bps ("Pico 2 program" below).

## Pico 2 program

The programs are given with **C/C++ (Pico SDK) first and MicroPython second** (both behave the same).
UART0 of the Pico 2 (RP2350) has the default TX = GP0 and RX = GP1.

### C/C++ (Pico SDK)

`main.c` (sends 0x55 (`'U'`) every second from TX of UART0 (GP0)).

```c
#include "pico/stdlib.h"
#include "hardware/uart.h"

#define UART_ID uart0
#define BAUD_RATE 115200
#define UART_TX_PIN 0
#define UART_RX_PIN 1

int main(void) {
    uart_init(UART_ID, BAUD_RATE);
    gpio_set_function(UART_TX_PIN, GPIO_FUNC_UART);
    gpio_set_function(UART_RX_PIN, GPIO_FUNC_UART);
    uart_set_format(UART_ID, 8, 1, UART_PARITY_NONE);  // 8N1

    while (true) {
        uart_putc_raw(UART_ID, 'U');   // 0x55
        sleep_ms(1000);
    }
}
```

In the same folder put `pico_sdk_import.cmake` (copy the one in the SDK's `external/` folder) and
`CMakeLists.txt`.

```cmake
cmake_minimum_required(VERSION 3.13)
set(PICO_BOARD pico2 CACHE STRING "Board type")
include(pico_sdk_import.cmake)
project(uart_send C CXX ASM)
pico_sdk_init()
add_executable(uart_send main.c)
target_link_libraries(uart_send pico_stdlib hardware_uart)
pico_add_extra_outputs(uart_send)
```

Point `PICO_SDK_PATH` to the SDK folder and build with `cmake -B build -DPICO_BOARD=pico2` and
`cmake --build build`. This produces `build/uart_send.uf2`. **Connect USB while holding down the BOOTSEL button**,
and copy the file to the USB drive that appears (the volume name is `RP2350` by default) to write it. If you forget
`PICO_BOARD=pico2`, the program is built for the Pico (RP2040) and does not run on the Pico 2.

### MicroPython

Install the `.uf2` of MicroPython for the Pico 2 (`RPI_PICO2`) and run the following in Thonny.

```python
from machine import UART, Pin
from time import sleep

uart = UART(0, baudrate=115200, tx=Pin(0), rx=Pin(1))   # 8N1 is the default

while True:
    uart.write(b'U')   # 0x55
    sleep(1)
```

In this environment, the C/C++ program was confirmed to build as far as the `.uf2` with `PICO_BOARD=pico2`.
**It has not yet been tested on hardware.** The MicroPython program has not been run (not verified).

Drawn as the voltage on DIO0, one frame of `'U'` (0x55) looks as follows. The LSB is sent first, so after the
start bit (L) the bits alternate 1, 0, 1, 0, … and the frame ends with the stop bit (H).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/scope/03-uart-pico.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 One 'U' frame is 86.8 µs, one bit is 8.68 µs
time: 10us/div
trigger: ch1 falling 1.65V at -4div
ch1: {wave: = 3.3V * (1 - step(t) * step(78.125us - t) * step(sin(2 * pi * 57.6kHz * t))), range: 1V/div, position: -3div}
cursors: [0, 8.68us]
notes:
  - band 0 86.8us: 1 frame (10 bits)
```

</details>

## Values to check

Calculated values. At 115200 bps, 1 bit = 1/115200 s.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Time of 1 bit | 8.68 µs | the inverse of the baud rate |
| Time of 1 frame (start + 8 data + stop) | 86.8 µs (10 bits) | one character 'U' |
| Decoded result in Protocol | `0x55` (`'U'`) | if it matches the character sent, the wiring and the baud rate are right |
| Interval between transmissions | every 1 s | as in the program |

**If the baud rate does not match, the characters come out garbled.** Set Baud to 9600 on purpose and you get
a value other than `0x55` or a frame error. One bit at 9600 bps (104 µs) is longer than one frame at
115200 bps (86.8 µs), so the receiver reads the whole frame as little more than the start bit and the bit after it
(the speeds differ by about 12 times).

## Verification with LTspice (not applicable)

Checked by arithmetic on UART timing. 1 bit 1 / 115200 = 8.68 µs, 1 frame (start + 8 + stop = 10 bits) = 86.8 µs, and 0x55, sent from the LSB as alternating 1, 0, 1, 0, …, looks like a 57.6 kHz square wave. 1 bit at 9600 bps is 104 µs, 115200 / 9600 = 12 times. These agree with the equation of Fig. 3 (57.6 kHz, 78.125 µs = 9 bits).

## Verification with the program

The program from the text was run on a PC, and the same quantities as in the text's table were compared (`npm run pico:test`, `npm run pico`). **It has not yet been tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| UART settings | UART0 at 115200 baud, 8N1. GP0 is TX, GP1 is RX | C: mock of the Pico SDK; MicroPython: stub of `machine` |
| Character sent | 0x55 ('U') every 1 s | C: mock of the Pico SDK; MicroPython: stub of `machine` |

Not checked: the waveform on the wire. UART does not appear in the GPIO record of picoemu, so it was not checked with picoemu

## Sources

Original work. Instrument names and operation follow Digilent's
[Using the Protocol Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-protocol-analyzer)
(the UART section).
