---
book: analog-discovery
chapter: 7
id: 7-23
title: Clock overshoot and ringing
tier: 200
source: 自作 (計器の操作は Digilent の Using the Oscilloscope)
board: BB
ja: 7bba41bf40980730b2ef0eb483ae74cd0af3851c
---

# 7-23 Clock overshoot and ringing

When a clock with a fast rising edge is sent down a long wire, the voltage at the receiving end jumps above the supply (overshoot) and swings for a while (ringing).
The inductance L of the wire and the input capacitance C of the receiver form a series resonant circuit, and with a small driver resistance it is hardly damped.
With real wiring (tens of nH for a few cm, a few pF at the input) the resonance is at hundreds of MHz, which the AD3 cannot see, so here
**a model with L enlarged to 22 µH (microhenries) and C to 220 pF** brings the resonance down to 2.17 MHz, and a 100 kHz clock from a GPIO of the Raspberry Pi Pico 2
strikes it. The series resistor R1 is changed among 0 Ω (ohms), 220 Ω and 560 Ω, and **Scope** shows the overshoot shrinking until the circuit is critically damped.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/circuit/23-clock-overshoot-ringing.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 L1 and C1 imitate the wire and the receiver input
parts:
  U1: pico2 3,6
  G2: ground 5,3.2 r270
  R1: resistor 6,10 8.5,10 220
  L1: inductor 8.5,10 11,10 22u
  C1: capacitor 11,10 11,12 220p
  G1: ground 11,12
  AD:
    type: device
    at: 15,9.6
    label: AD3
    pins: [1+, 2+, 1-, 2-, GND]
  G4: ground 13.5,12
wires:
  - U1.GP16 -- 5.5,10
  - 5.5,10 -- 6,10
  - 5.5,10 -- 5.5,8.4
  - 5.5,8.4 -- 12,8.4
  - 12,8.4 |- AD.1+
  - U1.GND38 -| 5,3.2
  - 11,10 -- 12.5,10
  - 12.5,10 |- AD.2+
  - AD.1- -| 13.5,12
  - AD.2- -| 13,12
  - AD.GND -| 12.5,12
  - 12.5,12 -- 13,12 -- 13.5,12
notes:
  - text 1,13.4 small left: "R1 is changed among 0 Ω (wire), 220 Ω and 560 Ω"
style:
  grid: on
  pitch: 1.2
```

</details>

- Resonant frequency f<sub>0</sub> = 1 / (2π (pi) √(L × C)). C is C1 (220 pF) plus the 24 pF input capacitance of Scope (AD3 specification), 244 pF, so f<sub>0</sub> = 2.17 MHz
- Characteristic impedance Z<sub>0</sub> = √(L / C) = 300 Ω. Its ratio to the total series resistance R (GPIO output resistance + R1) sets the damping ratio ζ (zeta) = R / (2 Z<sub>0</sub>)
- The output resistance of the GPIO is taken as about 40 Ω (assumption). From V<sub>OH</sub> ≥ 2.62 V and V<sub>OL</sub> ≤ 0.5 V at 12 mA drive in the RP2350 datasheet, it is 42–57 Ω or less
- Do not connect an IC at the top of C1. The overshoot reaches nearly 6 V, above the absolute maximum rating of the input of a 3.3 V IC
- CH1 is GP16 (sending end), CH2 is the top of C1 (receiving end)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/breadboard/23-clock-overshoot-ringing.svg)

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
  R1: resistor b24 b28 220
  L1: inductor c28 c32 22u
  C1: capacitor d32 d34 220p
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [1+, 2+, GND, 1-, 2-]
wires:
  - a34 -- -t34 black
  - a7 -- -t7 black
  - AD.1+ -- a24 yellow
  - AD.2+ -- a32 blue
  - AD.GND -- -t36 black
  - AD.1- -- -t37 black
  - AD.2- -- -t38 black
```

</details>

The Pico 2 sits at h5. GP16 (pin 21) is column 24 of the upper row. R1 (b24–b28), L1 (c28–c32) and C1 (d32–d34) line up to the right in the upper block, and the other end of C1 goes from a34 to −t.
GND (pin 38, column 7) also goes from a7 to −t. 1+ goes to a24 (GP16), 2+ to a32 (the top of C1), and GND, 1− and 2− to −t.
For R1 = 0 Ω, plug a single wire into b24–b28.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Scope | CH1 2 V/div, CH2 1 V/div (it swings up to 6 V, so use a range above 0.5 V/div), Time 500 ns/div, Trigger on the rising edge of CH1 at 1.65 V. Put a cursor on the first peak and add Maximum in Measure |
| Sampling | 125 MS/s (every 8 ns). 58 points in one 461 ns period of 2.17 MHz |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/scope/23-clock-overshoot-ringing-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 R1 0 Ω — CH2 jumps to 5.98 V, rings at 2.17 MHz
time: 500ns/div
trigger: ch1 rising 1.65V at -4div
ch1: {wave: square 100kHz 1.65V offset 1.65V, range: 2V/div, position: 1.5div}
ch2: {wave: ch1 | lc 2.17MHz 7.51, range: 1V/div, position: -3.5div}
cursors: [0, 231ns]
measure: [vmax]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/scope/23-clock-overshoot-ringing-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 R1 220 Ω — overshoot drops to 22 % (4.03 V)
time: 500ns/div
trigger: ch1 rising 1.65V at -4div
ch1: {wave: square 100kHz 1.65V offset 1.65V, range: 2V/div, position: 1.5div}
ch2: {wave: ch1 | lc 2.17MHz 1.15, range: 1V/div, position: -3.5div}
cursors: [0, 255ns]
measure: [vmax]
```

</details>

## Pico 2 program

It keeps putting out a 100 kHz clock with a 50 % duty cycle on GP16. C/C++ (Pico SDK) comes first, MicroPython second.

### C/C++ (Pico SDK)

```c
#include "pico/stdlib.h"
#include "hardware/pwm.h"

#define CLK_PIN 16

int main(void) {
    gpio_set_function(CLK_PIN, GPIO_FUNC_PWM);
    gpio_set_drive_strength(CLK_PIN, GPIO_DRIVE_STRENGTH_12MA);  // strong drive (low output resistance)
    gpio_set_slew_rate(CLK_PIN, GPIO_SLEW_RATE_FAST);            // fast rising edge
    uint slice = pwm_gpio_to_slice_num(CLK_PIN);
    pwm_set_clkdiv(slice, 1.0f);
    pwm_set_wrap(slice, 1499);              // 1500 / 150 MHz = 10 µs (100 kHz)
    pwm_set_gpio_level(CLK_PIN, 750);       // Duty 50 %
    pwm_set_enabled(slice, true);
    while (true) tight_loop_contents();
}
```

`CMakeLists.txt` has the same form as in 7-3, with `pico_stdlib hardware_pwm` in `target_link_libraries`. Build and flash as in 7-3.

### MicroPython

```python
from machine import Pin, PWM
import time

pwm = PWM(Pin(16), freq=100_000, duty_u16=32768)   # 100 kHz, Duty 50 %
while True:
    time.sleep(1)
```

The MicroPython version leaves the drive strength at the default (4 mA). Its output resistance is higher than in the C version, so the ringing comes out weaker (rough guide).

## Parts

| Part | Value / part number | Note |
| --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | Powered from USB. Clock = GP16 |
| R1 | 0 Ω (wire), 220 Ω, 560 Ω | Swap them. 560 Ω gives critical damping (total R of 600 Ω = 2 Z<sub>0</sub>) |
| L1 | 22 µH | Axial leaded type. Stands in for the inductance of the wire. Its DC resistance, around 1 Ω, is ignored (rough guide) |
| C1 | 220 pF (221) | Ceramic. Stands in for the input capacitance of the receiver |
| Power supply | USB 5 V | The AD3 Supplies are not used |

## Values to check

Calculated values. L = 22 µH, C = 244 pF, Z<sub>0</sub> = 300 Ω, GPIO output resistance 40 Ω (assumption). Overshoot = exp(−πζ / √(1 − ζ<sup>2</sup>)).

| R1 | Total R | ζ | Peak voltage (overshoot) | Ringing frequency | What it shows |
| --- | --- | --- | --- | --- | --- |
| 0 Ω | 40 Ω | 0.067 | 5.98 V (81 %) | 2.17 MHz | Hardly damped. Envelope time constant 2L / R = 1.1 µs |
| 220 Ω | 260 Ω | 0.43 | 4.03 V (22 %) | 1.96 MHz | The second peak is barely visible |
| 560 Ω | 600 Ω | 1.0 | 3.30 V (0 %) | — | Critical damping. Reaches 3.3 V in the shortest time without swinging |

| Measure | Expected value | What it shows |
| --- | --- | --- |
| CH1 period | 10.0 µs (100 kHz) | wrap 1499 |
| Time to the first peak | 231 ns (0 Ω), 255 ns (220 Ω) | Half a period of the ringing |
| Envelope of the ringing at 0 Ω | 1/e every 1.1 µs | The total R (= output resistance + R1) can be worked back from the ratio of peak heights |

**The cure is a series resistor at the sending end (damping resistor)**. On a real board, match the total R to Z<sub>0</sub> (the characteristic impedance for a transmission line) by putting 22–47 Ω at the sending end.
Weakening the drive from 12 mA to 2 mA also raises the output resistance and works in the same direction. **If it does not work**: if CH2 is the same square wave as CH1, check the L1 column;
if CH2 is 0 V, check the orientation and column of C1; if the ringing frequency is far from 2.17 MHz, check the value of C1 (whether the 24 pF of Scope was added).

## Verification with LTspice

`02-analog-discovery/07-logic/sim/23-clock-ringing.cir`. A 0–3.3 V step (rise 2 ns) → output resistance 40 Ω (assumption) → R1 → L1 → C1 244 pF.

<details><summary>Results table</summary>

| Value in the text | LTspice | Verdict |
| --- | --- | --- |
| 0 Ω: peak 5.98 V, ringing 2.17 MHz | 5.976 V, 2.168 MHz | agrees |
| 220 Ω: peak 4.03 V, ringing 1.96 MHz | 4.030 V, 1.958 MHz | agrees |
| 560 Ω: overshoot 0 % | maximum 3.300 V (does not exceed 3.3 V) | agrees |

</details>

## Verification with the program

The program in the text was run on a PC and the same quantities as in the tables of the text were compared (`npm run pico:test`). **Not yet tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| Clock period and duty cycle | GP16 (A of slice 0), 10.0 µs (100 kHz) with wrap 1499, 50 %. MicroPython uses freq 100,000 Hz and duty_u16 32768 | C: Pico SDK mock; MicroPython: `machine` stub |
| Drive strength | The C version uses 12 mA and a fast rising edge | C: Pico SDK mock |

Not checked: the waveform on the wire and the ringing (external parts).

## Sources

Original work. Instrument names and operation from Digilent's
[Using the Oscilloscope](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope).
GPIO V<sub>OH</sub>, V<sub>OL</sub> and drive strength from Table 1683 of the [RP2350 datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf),
the 24 pF input capacitance and the bandwidth of Scope from [Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf).
See also: [RLC circuit (Wikipedia)](https://en.wikipedia.org/wiki/RLC_circuit), [Ringing (signal) (Wikipedia)](https://en.wikipedia.org/wiki/Ringing_(signal))
