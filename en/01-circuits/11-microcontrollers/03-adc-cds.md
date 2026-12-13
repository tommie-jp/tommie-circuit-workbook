---
book: circuits
chapter: 11
id: 11-3
title: Reading a CdS Cell with the ADC
tier: 100
board: BB
source: 自作
era: 今
ja: f36640a2c1baea22650310c292a38b231225d722
---

# 11-3 Reading a CdS Cell with the ADC

The CdS cell in 8-1 used a transistor to switch ON/OFF between "dark" and "bright". With the ADC of the Pico 2 (RP2350)
(analog-to-digital converter, a circuit that turns a voltage into a number), brightness can be read as a number
in fine steps. In this exercise GP26 (ADC0, input 0 of the ADC) measures the voltage of a CdS voltage
divider, and you confirm that the value changes with brightness.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/circuit/03-adc-cds.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Reading the CdS divider with ADC0 (GP26)
parts:
  U1: pico2 3,4
  P1: vcc 6,1.8 3.3V
  P2: vcc 5,1.8 3.3V
  CDS1: photoresistor 6,1.8 6,3.8 GL5528 l=$\mathrm{CDS1}$
  R1: resistor 6,3.8 6,5.8 10k
  G1: ground 6,5.8
wires:
  - U1.3V3 -| 5,1.8
  - U1.GP26 -| 6,3.8
style:
  pitch: 1.2
```

</details>

- A voltage divider (1-2) with the CdS cell on the 3V3 side (the 3.3 V that the Pico 2 itself supplies) and the fixed resistor R1 (10 kΩ (kilohms)) on the GND side.
  GP26 reads the point between the two (V<sub>node</sub> below). The brighter it is (the lower the CdS resistance),
  the closer the voltage read by the ADC comes to 3.3 V
- The resistance of a CdS cell (cadmium sulfide cell, the typical GL5528) changes greatly with brightness.
  As a rough guide it is around 1 kΩ in direct light, around 10 kΩ indoors, and 200 kΩ or more in complete darkness
- R1 = 10 kΩ is chosen to be of the same order as the CdS resistance at indoor brightness.
  Then indoor light gives about half the voltage, and the measurable range of the ADC is used without waste

Calculated values (V<sub>node</sub> = 3.3 V × R1 / (R<sub>CdS</sub> + R1)):

| Brightness | CdS resistance (rough guide) | V<sub>node</sub> | `adc_read()` value (0–4095) | `read_u16()` value (0–65535) |
| --- | --- | --- | --- | --- |
| Bright (light shone on it) | about 1 kΩ | about 3.0 V | about 3700 | about 59600 |
| Indoors | about 10 kΩ (same as R1) | **1.65 V (half)** | **about 2048 (half)** | **about 32768 (half)** |
| Complete darkness | about 200 kΩ | about 0.16 V | about 200 | about 3100 |

The ADC of the Pico 2 is 12 bit (4096 steps from 0 to 4095, at most 500 kS/s = 500,000 times a second), and
`adc_read()` in C/C++ returns that value as it is. `read_u16()` in MicroPython stretches it to 0–65535
to match other boards (the resolution stays 12 bit).
The reference voltage is `ADC_VREF` (pin 35); on the Pico 2 board it is made by filtering the 3.3 V
supply (according to the datasheet). The ADC returns "which of 4096 equal steps of the reference voltage" the input is, so
the formula back to a voltage is V = value × 3.3 V / 4096 (divide by 65535 for `read_u16()`). For a more precise
reference, connect an external voltage reference to `ADC_VREF`.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/breadboard/03-adc-cds.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (Pico 2 on USB, AD3 Scope only)
board: full
parts:
  MCU: pico2 @ h5
  W1:
    type: usb-cable
    from: MCU.USB
  CDS1: photoresistor b33 b30 GL5528 cap=right
  R1: resistor c30 c40 10k
  SC:
    type: device
    at: top
    label: AD3 Scope
    pins: [1+, 1-]
wires:
  - MCU.3V3 -- +t9 red
  - MCU.GND38 -- -t7 black
  - +t33 -- a33 red
  - MCU.GP26 -- e30 yellow [v-48, h310, v92]
  - d40 -- -t40 black
  - SC.1+ -- a30 yellow [v10, h-80, v92]
  - SC.1- -- -t42 black
```

</details>

- Power comes from the USB of the Pico 2. Connect `3V3` (pin 36, upper side of column 9) to the top + rail and `GND` (pin 38, upper side of column 7) to the top − rail
  (the same as 11-2. Just plugging in USB does not bring power out to the rails)
- The CdS cell (CDS1) is in columns 30 to 33 (row b) and R1 in columns 30 to 40 (row c). Column 30 is the divider point (V<sub>node</sub>); the yellow wire from GP26 (pin 31) (e30)
  and 1+ of the AD3 (yellow, a30) also plug into column 30. The right end of CDS1 (column 33) goes to the + rail and the right end of R1 (column 40) to the − rail.
  The red wire (to the + rail) is placed to the right of the divider point, so it does not cross the yellow wire from GP26
- The AD3 is not used as a power supply; connect **only the oscilloscope (Scope)**. 1+ goes to V<sub>node</sub> (column 30) and 1− (black) to the − rail (GND).
  The Scope input is 1 MΩ, so it puts almost no load on the 10 kΩ divider (an error of about 1%)
- The current through the breadboard is at most 3.3 V ÷ (1 kΩ + 10 kΩ) = 0.3 mA, when the CdS cell is 1 kΩ (bright).
  This is within the breadboard limits (200 mA per hole, 500 mA for the whole breadboard)

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Microcontroller | Raspberry Pi Pico 2 (powered from USB) |
| CDS1 | CdS cell | GL5528 |
| R1 | Resistor (divider) | 10 kΩ |
| — | Instrument | Scope of the Analog Discovery 3 (1+ = V<sub>node</sub>, 1− = GND) |

## Instrument settings

The instrument is the AD3 oscilloscope (Scope). Watch, as a shape in time, **V<sub>node</sub> drop from about 1.65 V to about 0.16 V the moment you cover the CdS cell with your hand, and come back when you take the hand away**.
Covering and uncovering are each a one-time change, so set the trigger to Single (catch it only once)
and fit the time from covering to uncovering (about 1.2 s) on one screen. Indoor brightness (CdS = 10 kΩ) and complete darkness (200 kΩ) are used as the example here
(the calculated values above. The CdS resistance is a rough guide that varies a lot from part to part).

| Item | Value |
| --- | --- |
| Power | USB of the Pico 2 (Supplies on the AD3 is not used) |
| CH1 (1+) | V<sub>node</sub> (column 30). 500 mV/div, 0 V one division up from the bottom |
| 1− | GND |
| Time range | 200 ms/div (2 s per screen) |
| Trigger | Falling edge of CH1, 0.9 V (midway between 1.65 V and 0.16 V), Single. Place the trigger point two divisions from the left |
| Measurements | Maximum, Minimum |
| Cursors | Place X1 before covering (−200 ms) and X2 while covered (600 ms) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/scope/03-adc-cds.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Covering the CdS drops the node from 1.65V to 0.16V
time: 200ms/div
trigger: ch1 falling 0.9V at -3div
ch1: {wave: = 1.65V - 1.493V * step(t) + 1.493V * step(t - 1.2s) | rc 50ms, range: 500mV/div, position: -3div}
cursors: [-200ms, 600ms]
measure: [vmax, vmin]
```

</details>

- In Fig. 3, X1 (before covering) is about 1.65 V and X2 (while covered) is about 0.16 V. These are the same values as the "Indoors" and "Complete darkness" rows of the calculated values table above,
  and they also agree with the voltage the program prints (V = value × 3.3 V / 4096)
- The figure shows an ideal shape. In reality the hand movement and the CdS response take time (a CdS cell changes over tens to hundreds of ms after the light changes; a rough guide).
  In the figure the hand movement is represented as a smooth change with a time constant of 50 ms

## Program

As in 11-1, C/C++ is listed first and MicroPython second. Both read GP26 every 0.5 s and
print the value and the voltage on the PC screen.

### C/C++ (Pico SDK)

`main.c` (reads GP26 every 0.5 s and sends the value and the voltage to the USB serial port).

```c
#include <stdio.h>
#include "pico/stdlib.h"
#include "hardware/adc.h"

#define ADC_PIN 26      // GP26 = ADC0
#define ADC_INPUT 0
#define ADC_VREF_VOLTS 3.3f
#define ADC_STEPS 4096.0f   // 12 bit

int main(void) {
    stdio_init_all();
    adc_init();
    adc_gpio_init(ADC_PIN);
    adc_select_input(ADC_INPUT);

    while (true) {
        uint16_t value = adc_read();                       // 0 to 4095
        float voltage = value * ADC_VREF_VOLTS / ADC_STEPS;
        printf("%u %.3f\n", value, voltage);
        sleep_ms(500);
    }
}
```

- `adc_init()` starts the ADC, and `adc_gpio_init(26)` switches GP26 to an analog input
- `adc_select_input(0)` selects input 0 (GP26) of the ADC inputs 0 to 3
- `adc_read()` does one conversion and returns a value from 0 to 4095. `* 3.3 / 4096` turns it back into a voltage

`CMakeLists.txt` has the same form as in 11-2, with the name changed to `adc` and `hardware_adc` added to
`target_link_libraries` (`pico_stdlib hardware_adc`). The build and the write are the same as in 11-1
(`cmake -B build -DPICO_BOARD=pico2 && cmake --build build`, copy the `.uf2` to the BOOTSEL drive).

### MicroPython

`ADC(26)` prepares the ADC on GP26, and `adc.read_u16()` returns a value from 0 to 65535.

```python
from machine import ADC
import time

adc = ADC(26)  # GP26 = ADC0

while True:
    value = adc.read_u16()          # 0 to 65535
    voltage = value * 3.3 / 65535
    print(value, voltage)
    time.sleep(0.5)
```

The C/C++ program was confirmed to build as far as the `.uf2` with `PICO_BOARD=pico2`.
It has not yet been tested on hardware. The MicroPython program has not been run (not verified).

## Values to check

Read the values on the USB serial port (C/C++) or in the Thonny window (MicroPython).

| Measure | Expected value |
| --- | --- |
| Between GP26 (pin 31) and GND with the multimeter on a DC voltage range | almost the same as the voltage the program prints |
| Value in a bright place (light shone on the CdS cell) | large (3000 to 3999 with `adc_read()`, 50,000 to 59,999 with `read_u16()`, calculated) |
| Value with the CdS cell covered by hand | small (a few hundred with `adc_read()`, a few thousand with `read_u16()`, calculated) |
| CdS cell and R1 swapped | the relation of dark and bright is reversed (the darker, the larger the value) |

The CdS resistance varies a lot from part to part, and the values in the table above are rough guides. Check the actual values
by covering the cell with your hand or shining light on it while the values are displayed.

## Verification with LTspice

`sim/03-adc-cds.cir` solves the divider of Fig. 1 with the CdS cell at 1 kΩ, 10 kΩ and 200 kΩ (the CdS resistances are rough guides, not measured).
The ADC is taken as ideal, 12 bit with a 3.3 V reference, and the value is calculated as V × 4096 / 3.3.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| V<sub>node</sub> and `adc_read()` when bright (1 kΩ) | about 3.0 V, about 3700 | 3.00 V, 3724 | Agrees |
| Indoors (10 kΩ) | 1.65 V, about 2048 | 1.650 V, 2048 | Agrees |
| Complete darkness (200 kΩ) | about 0.16 V, about 200 | 0.157 V, 195 | Agrees |
| V<sub>node</sub> indoors with the Scope (1 MΩ) connected | an error of about 1 % | 1.642 V (0.5 % lower) | Agrees |

</details>

The `read_u16()` value is V ÷ 3.3 V × 65535: 3.00 V → 59578, 1.65 V → 32768, 0.157 V → 3121, which agree with about 59600, about 32768 and about 3100 in the table. ADC quantization is outside the scope of SPICE.

## Verification with the program

The program from the text was run on a PC, and the same quantities as in the text's table were compared (`npm run pico:test`, `npm run pico`). **It has not yet been tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| ADC input | Uses only ADC0 (GP26) | C: mock of the Pico SDK |
| Value and voltage | Prints 1.650 V when the reading is 2048 (32768 in MicroPython). Every 500 ms | C: mock of the Pico SDK; MicroPython: stub of `machine` |

Not checked: the CdS resistance; ADC error and noise

## Sources

Original work. The ADC specifications (12 bit, 500 kS/s) come from the [RP2350 datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf) (12.4 ADC),
and the description of `ADC_VREF` from the [Raspberry Pi Pico 2 datasheet](https://datasheets.raspberrypi.com/pico/pico-2-datasheet.pdf).
