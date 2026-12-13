---
book: circuits
chapter: 11
id: 11-11
title: USB Power and Power Supply Design (VSYS / VBUS)
tier: 200
source: 自作
era: 今
ja: 313e5dc74abb9eed4ae9f01c4fa4b4ff7668b423
---

# 11-11 USB Power and Power Supply Design (VSYS / VBUS)

The Pico 2 has three power entry points: **VBUS** (pin 40), where the 5 V from USB arrives; **VSYS** (pin 39), the main power line of the board;
and **3V3** (pin 36), which brings the 3.3 V made on the board out to the outside. VBUS from USB passes through the Schottky diode D1 on the board to become VSYS,
and a buck-boost switching power supply (RT6150) makes 3.3 V from VSYS ("Powering Pico 2" in the Pico 2 datasheet).

VSYS may be fed with 1.8 to 5.5 V. Here V+ (5 V) of the AD3 is fed into VSYS through one more Schottky diode (1N5819).
With the two diodes D1 and 1N5819, **whichever voltage is higher supplies VSYS**, and no current flows back into the other (a diode OR).
The program reads the VSYS voltage and whether USB is plugged in, and prints them.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/circuit/11-usb-vsys-power.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 5V to VSYS via 1N5819 (USB VBUS goes via D1 on board)
parts:
  U1: pico2 7,4.5 mirror
  DEXT: schottky 3,2.5 5,2.5 1N5819 l=$D_\mathrm{EXT}$
  P5: vcc 2,2.5 5V
  G1: ground 5.5,4
wires:
  - 2,2.5 -- 3,2.5
  - U1.VSYS -| 5,2.5
  - U1.GND38 -| 5.5,4
style:
  grid: on
```

</details>

- D<sub>EXT</sub> (1N5819) passes current only from the external 5 V into VSYS. Even with USB plugged in, the external 5 V does not flow back into VBUS of the USB (D1 does the same).
  **Do not connect an external supply directly to VBUS or 3V3**. Fed into VBUS it flows back into the USB port of the PC, and fed into 3V3 it fights the power supply of the board
- A Schottky diode is used because its forward voltage is only about 0.2 to 0.3 V, smaller than that of an ordinary diode (0.6 to 0.7 V), so VSYS drops less
- GPIO29 reads VSYS divided by 3 on ADC3. GPIO24 returns H or L for whether VBUS is present (both are wired on the board; Pico 2 datasheet)
- Keep the current drawn from 3V3 by external circuits to 300 mA or less (same datasheet)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/breadboard/11-usb-vsys-power.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 AD3 V+ (5V) via 1N5819 to VSYS (column 6)
board: full
parts:
  MCU: pico2 @ h5
  DEXT: schottky c31 c27 1N5819
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [1+, 2+, 1-, 2-, GND, V+]
wires:
  - MCU.GND38 -- -t7 black
  - AD.V+ -- a31 red
  - b6 -- b27 orange
  - AD.GND -- -t21 black
  - AD.1+ -- a6 yellow
  - AD.2+ -- a9 green
  - AD.1- -- -t18 black
  - AD.2- -- -t19 black
```

</details>

- Carry an orange wire from `VSYS` of the Pico 2 (upper side of column 6) to column 27, and plug D<sub>EXT</sub> (columns 27 to 31, row c) with its cathode (the striped side) in column 27 and its anode in column 31.
  V+ of the AD3 (red) goes to column 31 (`a31`), and GND of the AD3 to the top − rail. `GND` of the Pico 2 (upper side of column 7) also goes to the top − rail
- Connect 1+ of the AD3 Scope to VSYS (`a6`) and 2+ to 3V3 (`a9` in column 9), and 1− and 2− to the top − rail
- When the AD3 runs from USB, the rough guide for Supplies is 1 W for the two supply channels (200 mA at 5 V). A Pico 2 with nothing attached draws about 25 mA (rough guide), so it fits;
  but if you add circuits that draw current from 3V3 and exceed the guide, use a separate 5 V supply (a USB adapter) in place of V+
- Only the current of the Pico 2 (about 25 mA) flows through the breadboard, within the limits

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Microcontroller | Raspberry Pi Pico 2 |
| D<sub>EXT</sub> | Schottky diode | 1N5819 (1 A, 40 V) |
| — | Power supply and instrument | V+ (5 V) of Supplies and the Scope of the Analog Discovery 3 (1+ = VSYS, 2+ = 3V3, 1− and 2− = GND) |

## Instrument settings

The instrument is the AD3 Scope. **With USB unplugged**, turn on V+ in Supplies and see the order in which VSYS rises and then 3V3 comes up. It happens once, so catch it with Single.

| Item | Value |
| --- | --- |
| Power | V+ of the AD3 Supplies at 5 V (USB unplugged) |
| CH1 (1+) | VSYS. 1 V/div, 0 V one division up from the bottom |
| CH2 (2+) | 3V3. The same 1 V/div and the same 0 V position as CH1 |
| Time range | 1 ms/div |
| Trigger | Rising edge of CH1, 1 V, Single. Place the trigger point two divisions from the left |
| Measurements | Maximum |
| Cursors | X1 at 0.5 ms (around when 3V3 starts to rise), X2 at 5 ms (after it has settled) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/scope/11-usb-vsys-power.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 VSYS and 3V3 at V+ turn-on (rise speed is a guide)
time: 1ms/div
trigger: ch1 rising 1V at -3div
ch1: {wave: = 4.76V * step(t + 0.24ms) * (1 - exp(-(t + 0.24ms) / 1ms)), range: 1V/div, position: -3div}
ch2: {wave: = 3.3V * step(t - 0.5ms) | rc 0.2ms, range: 1V/div, position: -3div}
cursors: [0.5ms, 5ms]
measure: [vmax]
```

</details>

- VSYS (CH1) rises to 5 V − the forward voltage of the 1N5819 ≈ 4.76 V (see LTspice below). 3V3 (CH2) rises to 3.3 V after VSYS passes about 1.8 V, where the switching power supply starts working
- At X1 (0.5 ms) VSYS ≈ 2.5 V and 3V3 is 0 V; at X2 (5 ms) VSYS ≈ 4.7 V and 3V3 ≈ 3.3 V. **The shape and time of the rise are a rough guide** (the rise of the AD3 Supplies and the start-up time of the RT6150 were not taken from datasheets). Measure on hardware and correct them
- With USB also plugged in, whichever is higher of VBUS (5.0 to 5.1 V) and the external 5 V supplies VSYS. When they are close, the two diodes share the current

## Program

### C/C++ (Pico SDK)

```c
#include <stdio.h>
#include "pico/stdlib.h"
#include "hardware/adc.h"

#define PIN_VBUS_SENSE 24   // H when VBUS is present
#define PIN_VSYS_ADC   29   // VSYS / 3 (ADC3)

int main(void) {
    stdio_init_all();
    gpio_init(PIN_VBUS_SENSE);
    gpio_set_dir(PIN_VBUS_SENSE, GPIO_IN);
    adc_init();
    adc_gpio_init(PIN_VSYS_ADC);
    adc_select_input(3);

    while (true) {
        float vsys = adc_read() * 3.3f / 4096.0f * 3.0f;   // undo the 1/3 divider on the board
        printf("VSYS %.2f V  VBUS %s\n", vsys, gpio_get(PIN_VBUS_SENSE) ? "yes" : "no");
        sleep_ms(1000);
    }
}
```

- `CMakeLists.txt` has the same form as in 11-2, with the name `power` and `target_link_libraries` set to `pico_stdlib hardware_adc`.
  When it runs only from the external 5 V with USB unplugged, there is no port to see the output, so use `pico_enable_stdio_uart(power 1)` and read it from UART0 (GP0)

### MicroPython

```python
from machine import ADC, Pin
import time

vbus = Pin(24, Pin.IN)       # 1 when VBUS is present
vsys = ADC(29)               # VSYS / 3 (ADC3)

while True:
    v = vsys.read_u16() * 3.3 / 65535 * 3
    print("VSYS %.2f V  VBUS %s" % (v, "yes" if vbus.value() else "no"))
    time.sleep(1)
```

## Values to check

| Measure | Expected value |
| --- | --- |
| VSYS (external 5 V only) | about 4.76 V (multimeter; the program gives the same) |
| VSYS (USB only) | about 4.76 V (with VBUS at 5.0 V; lower by the forward voltage of D1) |
| VSYS (both, VBUS 5.1 V) | about 4.86 V. Almost all the current comes from the USB side (see LTspice below) |
| `VBUS` display | yes with USB plugged in, no when unplugged |
| 3V3 | about 3.3 V in every case |

## Verification with LTspice

`sim/11-usb-vsys-power.cir` solves the OR of D1 and D<sub>EXT</sub>. Both diodes use the 1N5819 model (the part number of D1 is an assumption),
and the consumption of the Pico 2 is represented by a constant current of 25 mA from VSYS (an assumption). These are not measured values.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| VSYS with external 5 V only | about 4.76 V | 4.762 V | Agrees |
| VSYS with USB only (5.0 V) | about 4.76 V | 4.762 V | Agrees |
| GPIO29 (VSYS ÷ 3) | about 1.59 V | 1.587 V | Agrees |
| VSYS with both (VBUS 5.1 V, external 5.0 V) | about 4.86 V | 4.864 V | Agrees |
| Same, current on the USB side and on the external side | almost all from USB | 23.6 mA, 1.4 mA | Agrees |

</details>

## Verification with the program

The program from the text was run on a PC with the ADC reading set to the value for VSYS 4.76 V (1970), and the results were compared (`npm run pico:test`). **It has not yet been tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| Settings | GP24 as input, GP29 as ADC3 | C: mock of the Pico SDK; MicroPython: stub of `machine` |
| Display | `VSYS 4.76 V  VBUS yes` every 1 s. `no` when GP24 is L | C: mock of the Pico SDK; MicroPython: stub of `machine` |

Not checked: the actual voltages; the diode currents; the rise of 3V3

## Sources

Original work. VBUS, VSYS, D1, GPIO24, GPIO29 (VSYS/3) and the 300 mA of 3V3 come from the [Pico 2 datasheet](https://datasheets.raspberrypi.com/pico/pico-2-datasheet.pdf) (Pinout, Power Supply, Powering Pico 2).

References: [ショットキーバリアダイオード (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ショットキーバリアダイオード)
