---
book: analog-discovery
chapter: 7
id: 7-6
title: Sending from the protocol analyzer
tier: 100
source: 自作 (計器の操作は Digilent の Using the Protocol Analyzer)
board: BB
ja: c9ab00709a65bb9a466e9f71586e03dcbcfd6385
---

# 7-6 Sending from the protocol analyzer

So far, **Protocol** only received in 7-3, and in the I2C of 7-4 and the SPI of 7-5 it sent addresses and commands as
the bus master. In fact Protocol was already sending in 7-4 and 7-5, but the aim was to read the value that came back.
UART is a one-to-one line, so there are cases where **sending is the aim itself** (typing commands into a GPS module,
configuring a Bluetooth module, and so on). Here the UART mode of Protocol actually sends 1 byte, the Pico 2
receives it, adds 1 and sends it back, and Logic captures both TX and RX at the same time to check this.

What is seen is 0 or 1 and their order, so the figure is a logic screen, not an oscilloscope screen.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/circuit/06-uart-echo.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 The AD3 sends to the Pico 2 and receives the reply
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [DIO0, DIO1, GND]
  MCU: pico2 5,3
wires:
  - AD.DIO0 -- MCU.GP0
  - AD.DIO1 -- MCU.GP1
  - AD.GND -- MCU.GND3
```

</details>

- Connect **GP0 (UART0 TX)** of the Pico 2 to DIO0 of the AD (RX of Protocol), and **GP1
  (UART0 RX)** to DIO1 (TX of Protocol). 7-3 only received, so
  GP1 (receive on the Pico 2 side) was not used
- The Pico 2 is powered over USB (not drawn in this figure). GND is also carried by a direct wire (for the same reason as
  7-3)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/breadboard/06-uart-echo.svg)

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
    pins: [DIO0, DIO1, GND]
wires:
  - AD.DIO0 -- j5 yellow
  - AD.DIO1 -- j6 white
  - AD.GND -- j7 black
```

</details>

- `pico2 @ h5` is the same orientation as 7-3 (USB to the left). The left end of the lower row (h) is GP0 (h5),
  the second is GP1 (h6), and the third is GND (h7)
- The wires avoid the holes of row h that the board itself uses and are taken from **the free row j in the same column**
  (the same way as 7-3)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Protocol | UART, **TX = DIO1**, **RX = DIO0**, Baud = 115200, 8N1. Enter the 1 byte `0x41` (`'A'`) in the send field and Write |

The instruments are Protocol and Logic of the Analog Discovery 3. The Pico 2 is powered from USB, so Supplies is not used.
The DIO lines of the AD3 use 3.3 V signals and connect directly to the GPIO (3.3 V) of the Pico 2.

On the Pico 2 side, keep running a simple program that only adds 1 to the byte received on GP1 (UART0 RX)
and sends it back from GP0 (UART0 TX) ("Pico 2 program" below).

## Pico 2 program

The programs are given with **C/C++ (Pico SDK) first and MicroPython second** (both behave the same).
UART0 of the Pico 2 (RP2350) has the default TX = GP0 and RX = GP1.

### C/C++ (Pico SDK)

`main.c` (receives 1 byte on UART0, adds 1 and sends it back).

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
        uint8_t c = (uint8_t)uart_getc(UART_ID);   // wait until 1 byte arrives
        uart_putc_raw(UART_ID, (char)(c + 1));     // add 1 and send it back (0xFF wraps to 0x00)
    }
}
```

In the same folder put `pico_sdk_import.cmake` (copy the one in the SDK's `external/` folder) and
`CMakeLists.txt`.

```cmake
cmake_minimum_required(VERSION 3.13)
set(PICO_BOARD pico2 CACHE STRING "Board type")
include(pico_sdk_import.cmake)
project(uart_echo C CXX ASM)
pico_sdk_init()
add_executable(uart_echo main.c)
target_link_libraries(uart_echo pico_stdlib hardware_uart)
pico_add_extra_outputs(uart_echo)
```

Point `PICO_SDK_PATH` to the SDK folder and build with `cmake -B build -DPICO_BOARD=pico2` and
`cmake --build build`. This produces `build/uart_echo.uf2`. **Connect USB while holding down the BOOTSEL button**,
and copy the file to the USB drive that appears (the volume name is `RP2350` by default) to write it. If you forget
`PICO_BOARD=pico2`, the program is built for the Pico (RP2040) and does not run on the Pico 2.

### MicroPython

Install the `.uf2` of MicroPython for the Pico 2 (`RPI_PICO2`) and run the following in Thonny.

```python
from machine import UART, Pin

uart = UART(0, baudrate=115200, tx=Pin(0), rx=Pin(1))   # 8N1 is the default

while True:
    data = uart.read(1)   # None if nothing has arrived
    if data:
        uart.write(bytes([(data[0] + 1) & 0xFF]))   # add 1 (0xFF wraps to 0x00)
```

In this environment, the C/C++ program was confirmed to build as far as the `.uf2` with `PICO_BOARD=pico2`.
**It has not yet been tested on hardware.** The MicroPython program has not been run (not verified).

Seen on Logic as high and low on the lines, the send of Protocol and the reply look like Fig. 3.
The sending side TX (DIO1) has one frame of 86.8 µs from the start bit (L) at t = 0, with the data 1 0 0 0 0 0 1 0 (0x41) from the low bit.
On the receiving side RX (DIO0), the 0x42 frame appears a little later.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/logic/06-uart-echo.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 TX sends 0x41 ('A'), 0x42 ('B') comes back on RX
device: ad3
time: 25us/div
start: -20us
sample: 1MHz
signals:
  TX: dio1 pattern 101000001011 bit 8.68us from -8.68us
  RX: dio0 pattern 100100001011 bit 8.68us from 91.32us
decode:
  TXdata: uart TX baud 115200 8N1 ascii
  RXdata: uart RX baud 115200 8N1 ascii
trigger: TX falling at 0s
```

</details>

The boxes in Fig. 3 are the decoding at 115200 baud, 8N1, ASCII, showing 'A' (0x41) and 'B' (0x42).
The 13.2 µs before RX starts is **a placeholder value for the figure**. The real delay is set by the Pico 2 program (row 4 of the table below).

## Values to check

Calculated values. At 115200 bps, 1 bit = 1/115200 s (the same as 7-3).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Decoded result of DIO1 (TX of Protocol) | `0x41` (`'A'`) | it sends what you typed |
| Decoded result of DIO0 (RX of Protocol) | `0x42` (`'B'`) | the Pico 2 received it, added 1 and sent it back |
| Time of 1 frame (start + 8 data + stop) | 86.8 µs (10 bits) | the same baud rate as 7-3, so the same value |
| Delay from send to reply | rough guide, known only by measuring (set by the software processing time of the Pico 2, not by the hardware transmission time) | apart from the wiring and the baud rate, how fast the reply comes depends on the other side's program |

**Enable both the sending side (DIO1) and the receiving side (DIO0), and the decoded result of Protocol shows
TX and RX side by side, so the character sent and the character returned can be compared at once.**
In 7-4 and 7-5 only the "value read" was looked at, but with UART the waveform of the sending side can also be
decoded and checked in the same way.

## Verification with LTspice (not applicable)

Checked by arithmetic on UART. 0x41 from the LSB is 1, 0, 0, 0, 0, 0, 1, 0, and the reply 0x42 is 0, 1, 0, 0, 0, 0, 1, 0. These agree with the TX pattern `101000001011` and the RX pattern `100100001011` of Fig. 3. One frame of 86.8 µs is the same as 7-3.

## Verification with the program

The program from the text was run on a PC, and the same quantities as in the text's table were compared (`npm run pico:test`, `npm run pico`). **It has not yet been tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| UART settings | UART0 at 115200 baud, 8N1 | C: mock of the Pico SDK; MicroPython: stub of `machine` |
| Value returned | 0x00, 0x41, 0x7F, 0xFE and 0xFF are returned with 1 added. 0xFF wraps to 0x00 | C: mock of the Pico SDK; MicroPython: stub of `machine` |

Not checked: the waveform on the wire; missed bytes on receive

## Sources

Original work. Instrument names and operation follow Digilent's
[Using the Protocol Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-protocol-analyzer)
(the UART section, using the send (Write) function).
