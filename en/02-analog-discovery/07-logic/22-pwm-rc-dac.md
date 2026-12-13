---
book: analog-discovery
chapter: 7
id: 7-22
title: A DAC from PWM and RC
tier: 200
source: 自作 (計器の操作は Digilent の Using the Oscilloscope)
board: BB
ja: d0a959dffd363c4f27596e1e758a56007e93cbe6
---

# 7-22 A DAC from PWM and RC

The Raspberry Pi Pico 2 has no DAC (digital-to-analog converter). Instead, filtering a **PWM** square wave with an RC low-pass
gives a DC voltage proportional to the duty cycle (only the mean value remains). Here a 10-bit (1024-step) PWM runs at 146.5 kHz,
is filtered by R1 = 10 kΩ (kilohms) and C1 = 100 nF (τ (tau) = 1 ms), and makes a staircase of 4 steps, 0, 256, 512 and 768, each 20 ms long.
**Scope** of the AD3 measures the output voltage (DC accuracy), the remaining ripple, and the time it takes to settle after a step changes.
The PWM that set the brightness of an LED in 11-4 of the circuits book is used here as a voltage source.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/circuit/22-pwm-rc-dac.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 RC filters the GP16 PWM into DC
parts:
  U1: pico2 3,6
  G2: ground 5,3.2 r270
  R1: resistor 6,10 9,10 10k
  C1: capacitor 9,10 9,12 100n
  G1: ground 9,12
  AD:
    type: device
    at: 13,9.6
    label: AD3
    pins: [1+, 2+, 1-, 2-, GND]
  G4: ground 11.5,12
wires:
  - U1.GP16 -- 5.5,10
  - 5.5,10 -- 6,10
  - U1.GND38 -| 5,3.2
  - 5.5,10 -- 5.5,8.4
  - 5.5,8.4 -- 10,8.4
  - 10,8.4 |- AD.1+
  - 9,10 -- 10.5,10
  - 10.5,10 |- AD.2+
  - AD.1- -| 11.5,12
  - AD.2- -| 11,12
  - AD.GND -| 10.5,12
  - 10.5,12 -- 11,12 -- 11.5,12
style:
  grid: on
  pitch: 1.2
```

</details>

- Mean output = 3.3 V × level / 1024. The −3 dB point of R1 and C1 is 1 / (2π (pi) × 10 kΩ × 100 nF) = 159 Hz, which attenuates the 146.5 kHz PWM to about 1/920
- **The 1 MΩ input of Scope is also a load.** It forms a divider with R1, so the output is 1 MΩ / (1 MΩ + 10 kΩ) = 0.990 times, and the time constant becomes (10 kΩ ∥ 1 MΩ) × 100 nF = 0.99 ms.
  When a load is attached, put a voltage follower after the filter
- CH1 is the PWM on GP16 itself, CH2 is the filtered output

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/breadboard/22-pwm-rc-dac.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (Pico 2 powered from USB)
board: full
parts:
  MCU: pico2 @ h5
  W1:
    type: usb-cable
    from: MCU.USB
  R1: resistor b24 b29 10k
  C1: capacitor c29 c31 100n
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [1+, 2+, GND, 1-, 2-]
wires:
  - a31 -- -t31 black
  - a7 -- -t7 black
  - AD.1+ -- a24 yellow
  - AD.2+ -- a29 blue
  - AD.GND -- -t33 black
  - AD.1- -- -t34 black
  - AD.2- -- -t35 black
```

</details>

The Pico 2 sits at h5. GP16 (pin 21) is column 24 of the upper row (c24). R1 goes in b24–b29 to bring it out to the right, and C1 (c29–c31) sits at column 29.
The other end of C1 goes from a31 to −t, and the GND of the Pico 2 (pin 38, column 7) also goes from a7 to −t. 1+ goes to a24 (PWM), 2+ to a29 (output), and GND, 1− and 2− to −t.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Scope (staircase) | CH1 and CH2 both 500 mV/div, Time 10 ms/div, Trigger on the falling edge of CH2 at 1.2 V (the 768 → 0 step). Put the cursors at the end of each step |
| Scope (ripple) | CH1 1 V/div, CH2 2 mV/div with Offset −1.634 V, Time 2 µs/div (µs is microseconds), Trigger on the rising edge of CH1. Stop the program's step at 512 to look |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/scope/22-pwm-rc-dac-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 0→256→512→768, 20 ms each, CH2 climbs with τ 0.99 ms
time: 10ms/div
trigger: ch2 falling 1.2V at -4.5div
ch2: {wave: "= 0.817V * (step(t - 20ms) + step(t - 40ms) + step(t - 60ms)) - 2.450V * step(t - 80ms) + 2.450V * (1 - step(t)) | rc 990us", range: 500mV/div, position: -3div}
cursors: [15ms, 35ms]
measure: [vmax]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/scope/22-pwm-rc-dac-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 Level 512 — PWM (CH1) and ripple (CH2, magnified)
time: 2us/div
trigger: ch1 rising 1.65V at -4div
ch1: {wave: square 146.48kHz 1.65V offset 1.65V, range: 1V/div, position: 0.5div}
ch2: {wave: triangle 146.48kHz 5.63mVpp, range: 2mV/div, position: -2.5div}
measure: [freq, vpp]
```

</details>

While the PWM is H, C1 charges and the voltage rises; while it is L, C1 discharges and the voltage falls, so the ripple is nearly a triangle wave.

## Pico 2 program

C/C++ (Pico SDK) comes first, MicroPython second (same behavior).

### C/C++ (Pico SDK)

```c
#include "pico/stdlib.h"
#include "hardware/pwm.h"

#define PWM_PIN 16
#define WRAP    1023                     // 10 bits: 1024 steps, 0-1023
static const uint16_t levels[] = {0, 256, 512, 768};

int main(void) {
    gpio_set_function(PWM_PIN, GPIO_FUNC_PWM);
    uint slice = pwm_gpio_to_slice_num(PWM_PIN);   // GP16 is A of slice 0
    pwm_set_clkdiv(slice, 1.0f);                   // count at the full 150 MHz
    pwm_set_wrap(slice, WRAP);                     // period 1024 / 150 MHz = 6.83 µs (146.5 kHz)
    pwm_set_gpio_level(PWM_PIN, 0);
    pwm_set_enabled(slice, true);

    while (true) {
        for (uint i = 0; i < 4; i++) {
            pwm_set_gpio_level(PWM_PIN, levels[i]);  // output = 3.3 V × level / 1024
            sleep_ms(20);
        }
    }
}
```

`CMakeLists.txt` has the same form as in 7-3: write `pico_stdlib hardware_pwm` in `target_link_libraries`. Build and flash as in 7-3.

### MicroPython

```python
from machine import Pin, PWM
import time

LEVELS = (0, 256, 512, 768)          # 10-bit levels (0-1023)
pwm = PWM(Pin(16), freq=146_484)     # 150 MHz / 1024 ≈ 146.5 kHz

while True:
    for level in LEVELS:
        pwm.duty_u16(level * 64)     # convert to 65536 steps: output = 3.3 V × level / 1024
        time.sleep_ms(20)
```

The MicroPython `PWM` chooses wrap by itself from the frequency. At 146,484 Hz, wrap is around 1023 (rough guide).

## Parts

| Part | Value / part number | Note |
| --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | Powered from USB. PWM = GP16 |
| R1 | 10 kΩ | At most 3.3 V / 10 kΩ = 0.33 mA, within the 4 mA (default) of the GPIO |
| C1 | 100 nF (104) | Ceramic. τ = R1 × C1 = 1 ms |
| Power supply | USB 5 V | The AD3 Supplies are not used |

## Values to check

Calculated values. PWM period T = 1024 / 150 MHz = 6.827 µs (146.48 kHz), output = 3.3 V × level / 1024 × 0.990 (the 1 MΩ of Scope).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| CH1 frequency | 146.5 kHz | wrap 1023, clkdiv 1 |
| Output at each step (level 0, 256, 512, 768) | 0, 0.817, 1.634, 2.450 V | 0.990 times 3.3 V × level / 1024. One step (level 1) is 3.2 mV |
| Time to 63 % after a step changes | 0.99 ms (τ). 4.6 τ = 4.6 ms to 99 % | A 20 ms step is 20 τ, so it settles completely |
| Ripple at level 512 | 5.63 mVpp (4.22 mVpp at 256 and 768) | 3.3 V × D (1 − D) × T / τ. Largest at D = 50 % |
| Shape of the ripple | 146.5 kHz triangle wave | Charges at H, discharges at L |

**Trade-off between speed and smoothness**: making τ 10 times larger cuts the ripple to 1/10, but the settling time also grows 10 times.
A two-stage RC lowers the ripple further for the same settling speed. The top of the output, 3.3 V, is the H voltage of the GPIO itself,
so the drop of the H voltage under load (a few mV as a rough guide) and the error of the 3.3 V supply become errors of the DAC.
**If it does not work**: if CH1 shows no square wave, check the program or the GP16 column; if it does and CH2 is 0, check the R1 and C1 columns.

## Verification with LTspice

`02-analog-discovery/07-logic/sim/22-pwm-rc-dac.cir`. A 0 / 3.3 V square wave (period 1024 / 150 MHz) → R1 → C1 and the 1 MΩ of Scope.
The output resistance of the GPIO is ignored (assumption). The mean and the peak-to-peak value were measured over 15–20 ms.

<details><summary>Results table</summary>

| Value in the text | LTspice | Verdict |
| --- | --- | --- |
| 0.817, 1.634, 2.450 V at D 25 %, 50 %, 75 % | 0.8168, 1.6337, 2.4505 V | agrees |
| Ripple 5.63 mVpp (D 50 %) | 5.63 mVpp | agrees |
| Ripple 4.22 mVpp (D 25 %, 75 %) | 4.22, 4.22 mVpp | agrees |

</details>

τ 0.99 ms is arithmetic ((10 kΩ ∥ 1 MΩ) × 100 nF).

## Verification with the program

The program in the text was run on a PC and the same quantities as in the tables of the text were compared (`npm run pico:test`). **Not yet tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| PWM period | GP16 (A of slice 0), 6.827 µs (146.48 kHz) with wrap 1023 and clkdiv 1. MicroPython uses freq 146,484 Hz | C: Pico SDK mock; MicroPython: `machine` stub |
| Order and length of the steps | 0, 256, 512, 768 for 20 ms each, one cycle in 80 ms. Duty cycle 0, 25, 50, 75 % | C: Pico SDK mock; MicroPython: `machine` stub |

Not checked: the voltage after the RC (external parts).

## Sources

Original work. Instrument names and operation from Digilent's
[Using the Oscilloscope](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope).
PWM slices, wrap and clkdiv from the PWM section of the [RP2350 datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf),
the 1 MΩ Scope input from [Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf).
See also: [Pulse-width modulation (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E3%83%91%E3%83%AB%E3%82%B9%E5%B9%85%E5%A4%89%E8%AA%BF)
