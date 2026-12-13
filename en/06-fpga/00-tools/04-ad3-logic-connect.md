---
book: fpga
chapter: 0
id: 0-4
title: Connecting the AD3 Logic — set DIO to 3.3 V and share GND
tier: 50
source: 自作
board: BB
device: PICO
ja: 76d7795210c67da02bde1a09c82130b4126d1ebc
---

# 0-4 Connecting the AD3 Logic — set DIO to 3.3 V and share GND

> [!WARNING]
> **This exercise has not been built on hardware.** The Pico 2 program was checked to build as far as the `.uf2`, but it has not been written to the board and run.
> The "Values to check" are calculated values or rough guides, not measured values.

The instrument of this book is the **Logic** (logic analyzer) of the Analog Discovery 3 (AD3).
Logic records the high and low levels (H and L) of the DIO pins in time order and shows them as waveforms.

In this exercise two pins of the Pico 2 (GP14 and GP15) output the value of a 2-bit counter, 0 → 1 → 2 → 3, and DIO0 and DIO1 of the AD3 read it.
These 2 bits are in the same order as the lower 2 bits of the counter written in Chapter 2.

There are two things to keep.

- Set the DIO H level to **3.3 V**. The GPIO of the Pico 2 is 3.3 V, so it can be read as it is (0-3)
- **Share GND**. Connect the GND of the AD3 and the GND of the Pico 2 with one wire on the breadboard

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/00-tools/circuit/04-ad3-logic-connect.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 AD3 DIO0 and DIO1 read GP14 and GP15 of the Pico 2
parts:
  AD:
    type: device
    at: 1,5.25
    label: AD3
    pins: [GND, DIO0, DIO1]
    turn: mirror
  MCU: pico2 6,3
wires:
  - AD.GND -| MCU.GND18
  - AD.DIO0 -| MCU.GP14
  - AD.DIO1 -| MCU.GP15
```

</details>

- The Pico 2 is the side that outputs, the AD3 the side that reads. The AD3 outputs nothing
- GP14 is the lower bit of the value (bit0), GP15 the upper bit (bit1)
- Without the GND wire, the AD3 has no reference against which to measure the voltage of the Pico 2

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/00-tools/breadboard/04-ad3-logic-connect.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Pico 2 on a breadboard, AD3 DIO0, DIO1, GND
board: half
parts:
  MCU: pico2 @ h5
  W1:
    type: usb-cable
    from: MCU.USB
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [GND, DIO0, DIO1]
wires:
  - AD.GND -- j22 black
  - AD.DIO0 -- j23 yellow
  - AD.DIO1 -- j24 green
```

</details>

- `pico2 @ h5` is the orientation with the USB to the left. The left end of the lower row (h) is pin 1 (GP0)
- GP14 (pin 19) is in column 23, GP15 (pin 20) in column 24 and GND (pin 18) in column 22. Take the wires from the free holes below in the same column (row j)
- DIO0 is yellow, DIO1 green and GND black. Red is only for power, so it is not used
- The Pico 2 is powered from USB. The power supply tool of the AD3 is not used
- The current that flows is the very small current into the DIO inputs, within the range of the breadboard

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO0 and DIO1. Sampling at 100 kS/s. Make one bus (DIO1 upper, DIO0 lower, decimal) |
| Logic trigger | rising edge of DIO0 |

The sampling rate is 100 kS/s, much faster than 4 times the fastest change shown (500 Hz of bit0).
The DIO of the AD3 carries 3.3 V signals. Check the allowed input in Digilent's specifications.

## Pico 2 program

The programs are listed with **C/C++ (Pico SDK) first and MicroPython second**. Both add 1 to a value every 1 ms and output the lower 2 bits on GP14 and GP15.

### C/C++ (Pico SDK)

`main.c`:

```c
#include "pico/stdlib.h"

#define PIN_BIT0 14
#define PIN_BIT1 15

int main(void) {
    gpio_init(PIN_BIT0);
    gpio_set_dir(PIN_BIT0, GPIO_OUT);
    gpio_init(PIN_BIT1);
    gpio_set_dir(PIN_BIT1, GPIO_OUT);

    uint32_t n = 0;
    while (true) {
        gpio_put(PIN_BIT0, n & 1);
        gpio_put(PIN_BIT1, (n >> 1) & 1);
        n++;
        sleep_ms(1);
    }
}
```

Where to put `CMakeLists.txt` and `pico_sdk_import.cmake`, and the commands to build, are the same as in 0-2. Write `add_executable(count2 main.c)` to make `count2.uf2`.
The build was checked to succeed in the Docker of 0-2 as far as `count2.uf2` (12800 bytes) with `PICO_BOARD=pico2`. **It has not been run on hardware.**

### MicroPython

Install the `.uf2` of MicroPython for the Pico 2 (`RPI_PICO2`) and run it in Thonny. **It has not been run (not verified).**

```python
from machine import Pin
from time import sleep_ms

bit0 = Pin(14, Pin.OUT)
bit1 = Pin(15, Pin.OUT)

n = 0
while True:
    bit0.value(n & 1)
    bit1.value((n >> 1) & 1)
    n += 1
    sleep_ms(1)
```

## Expected Logic screen

The value advances 0 → 1 → 2 → 3 → 0 every 1 ms. bit0 inverts every 1 ms and bit1 every 2 ms.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/00-tools/logic/04-ad3-logic-connect.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 Counts 0 → 1 → 2 → 3, bit0 period 2 ms
device: ad3
time: 1ms/div
start: -1ms
sample: 100kHz
signals:
  DIO0: dio0 pattern 01010101010 bit 1ms
  DIO1: dio1 pattern 00110011001 bit 1ms
buses:
  Count: DIO1 DIO0 dec
cursors: [1.5ms, 3.5ms]
trigger: DIO0 rising at 1ms
```

</details>

The cursors are placed in the middle of a bit (on a transition it is unclear whether the old or the new value is meant). The two are 2 ms apart, one period of bit0.

## Values to check

Not measured on hardware. Calculated values and rough guides.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| sequence of the bus value | 0 → 1 → 2 → 3 → 0 … (calculated value) | it reads as a 2-bit counter |
| period of bit0 (DIO0) | about 2 ms → about 500 Hz (rough guide) | a little longer than the 1 ms of `sleep_ms(1)` by the few µs of the loop's work |
| period of bit1 (DIO1) | twice bit0, about 4 ms (rough guide) | the upper bit runs at half the speed of the lower |
| H voltage | about 3.3 V (rough guide) | the H level of the Pico 2 GPIO |
| remove the AD3 GND wire | no waveform, or it looks random (rough guide) | without a shared GND there is no reference. To check this, only remove the wire and touch nothing else |

Measure the periods on hardware and add them to this table. The accuracy of `sleep_ms` on the Pico 2 is not assumed until it is measured.

## Verification by simulation (not applicable)

This is an exercise of Pico 2 C / MicroPython and the AD3 Logic; it has no Verilog. Only the calculation can be checked.
Adding 1 to `n` at a time and outputting `n & 1` and `(n >> 1) & 1`, bit0 inverts every 1 ms (period 2 ms) and bit1 every 2 ms (period 4 ms),
and the value advances 0 → 1 → 2 → 3 → 0. This agrees with the table in the text and the pattern of Fig. 3. The loop time added to `sleep_ms(1)` (about 500 Hz) and the voltage need hardware, so they are not checked.

## Verification with the program

The program from the text was run on a PC, and the same quantities as in the text's table were compared (`npm run pico:test`, `npm run pico`). **It has not yet been tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| 2-bit counter | bit0 (GP14) inverts every 1 ms, bit1 (GP15) every 2 ms | C: mock of the Pico SDK; MicroPython: stub of `machine`; picoemu (Cortex-M33) |

Not checked: the waveform seen on the AD3, and the wiring

## Sources

Original work. How to use the AD3 Logic follows Digilent's
[Using the Logic Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-logic-analyzer).
The handling of pins in the Pico SDK follows Raspberry Pi's Pico SDK documentation. The approach to the connection is the same as in 7-3 of the Analog Discovery book.
