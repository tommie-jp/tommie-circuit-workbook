---
book: analog-discovery
chapter: 7
id: 7-10
title: Measuring the duty cycle of PWM
tier: 100
source: 自作 (計器の操作は Digilent の Using the Logic Analyzer)
board: BB
ja: 9c1bc00874e877841ef9a9320cb35e095a4380e9
---

# 7-10 Measuring the duty cycle of PWM

**PWM (pulse width modulation)** keeps the period constant and changes the fraction of time spent at H (the duty cycle).
It is the standard way to adjust the brightness of an LED or the speed of a motor. Here a PWM signal made by Patterns
drives an LED. While watching the LED, compute the duty cycle from the waveform captured by Logic and compare it
with the value set in Patterns.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/circuit/10-pwm-duty.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 PWM from Patterns, seen on an LED and with Logic
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [GND, DIO0]
  R1: resistor 3,4 5,4 1k
  D1: led 5,4 7,4 red
  G1: ground 7,4
wires:
  - AD.DIO0 -| 3,4
  - AD.GND -| 7,4
```

</details>

- R1 (1 kΩ) limits the LED current. With DIO0 at H (3.3 V) and a forward voltage of 2.0 V for the red LED,
  the current is (3.3 − 2.0) / 1 kΩ = **1.3 mA**, well within the LED limit (20 mA) and
  the drive capability of the DIO pins (the AD3 DIO default is 4 mA drive, selectable from 4, 8, 12 and 16 mA).
  The H voltage is 2.4–3.3 V by specification, so even in the worst case of 2.4 V, (2.4 − 2.0) / 1 kΩ = 0.4 mA flows and the LED lights
- While DIO0 is L (0 V), the LED is off. **The higher the duty cycle, the longer the LED is on,
  and the brighter it looks** (the human eye integrates blinking faster than a few tens of Hz)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/breadboard/10-pwm-duty.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 The breadboard and the Analog Discovery
board: half
parts:
  R1: resistor f5 f7 1k
  D1: led/5mm g7(A) g9(K) red i=1.3mA vf=2.0V
  AD:
    type: device
    at: bottom
    label: Analog Discovery
    pins: [DIO0, GND]
wires:
  - AD.DIO0 -- j5 yellow
  - AD.GND -- -b6 black
  - j9 -- -b9 black
```

</details>

R1 (f5 to f7) and D1 (g7 to g9) share column 7 of the same lower block,
so the f7 end of R1 and the anode of D1 (g7) are the same node without any extra wire.
DIO0 comes from the other end of R1 (j5, in the same column as f5), and GND from the cathode column of D1
(j9).

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Patterns | DIO0 = Clock, 1 kHz, **Duty = 25%** |
| Logic | Enable DIO0. Rate much faster than 1 kHz (about 1 MS/s). Read the H time and the time of one period with the cursors |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/scope/10-pwm-duty-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Duty 25% — H 250 µs, period 1000 µs
time: 500us/div
trigger: ch1 rising 1.65V at -4div
ch1: {wave: square 1kHz 1.65V offset 1.65V duty 25%, range: 500mV/div, position: -3div}
cursors: [0, 250us]
measure: [period, duty]
```

</details>

At Duty 75%, the period stays the same and only the H time grows three times longer.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/scope/10-pwm-duty-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 Duty 75% — H 750 µs, same period 1000 µs
time: 500us/div
trigger: ch1 rising 1.65V at -4div
ch1: {wave: square 1kHz 1.65V offset 1.65V duty 75%, range: 500mV/div, position: -3div}
cursors: [0, 750us]
measure: [period, duty]
```

</details>

## Values to check

Calculated values. The Patterns period is set as 1 kHz → 1000 µs, with Duty 25%.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Time of one period | 1000 µs (1 kHz) | as set by the Patterns frequency |
| H time | 250 µs | 1000 µs × 25% |
| L time | 750 µs | 1000 µs − 250 µs |
| Duty cycle = H time / one period | 250 / 1000 = **25%** | OK if the value computed from the times read with the Logic cursors matches the Patterns setting |

**Change Duty (for example to 75%) and measure again in the same way: the brightness of the LED changes,
and so does the duty cycle computed from the Logic readings.** This confirms that the brightness you see
corresponds to the numbers of the waveform.

## Verification with LTspice (not applicable)

Checked by arithmetic. Assuming V<sub>F</sub> = 2.0 V for the LED, a 3.3 V High gives (3.3 − 2.0) / 1 kΩ = 1.3 mA, and even the worst case of 2.4 V gives (2.4 − 2.0) / 1 kΩ = 0.4 mA. The period at 1 kHz is 1000 µs; at duty 25 % High is 250 µs and Low 750 µs, and at 75 % High is 750 µs. These agree with the values in the text.

## Sources

Original work. Instrument names and operation from Digilent's
[Using the Logic Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-logic-analyzer)
(the Pattern Generator section). The drive capability of the AD3 DIO pins (default 4 mA; 4, 8, 12, 16 mA) and the
output H voltage (2.4–3.3 V) are from the Digital Channels section of
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf).
