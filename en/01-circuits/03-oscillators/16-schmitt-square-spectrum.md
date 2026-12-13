---
book: circuits
chapter: 3
id: 3-16
title: Examining the output of the Schmitt oscillator — square-wave harmonics and LED current
tier: 100
source: 自作
board: BB
ja: a439b62e0ad531023767b0f127f4bfd83371f8c3
---

# 3-16 Examining the output of the Schmitt oscillator — square-wave harmonics and LED current

**Build 3-8 (RC oscillation with a Schmitt CMOS (40106)) first.** This exercise examines the output of the 40106 of 3-8 from two sides.
The output of U1 (a square wave of about 1.23 kHz) is viewed frequency by frequency with Spectrum (FFT) of the AD3, not with the time-domain oscilloscope.
For the output of U2, calculation shows that the current the LED can get is not set by R2 alone. The circuit, the calculation of the thresholds and period, and how to read the oscilloscope stay as in 3-8.

This exercise uses the board of Fig. 2 of 3-8 and its AD3 connections as they are and only adds a way of measuring, so the schematic, wiring diagram, AD3 and oscilloscope figures are not repeated.

## The LED current is set by the output of the 40106

R2 of 3-8 is 1 kΩ (kilohm). With R2 alone it would be (5 − 2.0) V ÷ 1 kΩ = 3 mA, but the output voltage of the 40106 drops when it supplies current.
The I<sub>OH</sub> of the TI CD40106B (5 V, 25 °C) is typically 1 mA (minimum 0.51 mA) at an output of 4.6 V, and typically 3.2 mA
(minimum 1.6 mA) at 2.5 V. The straight line through these two points crosses the line of R2 and the LED (output = 2.0 V + 1 kΩ × current) at about 1.8 mA
(output about 3.8 V), or about 1.2 mA with the minimum values. Even with a smaller R2, the output side sets the ceiling. If the LED is dim,
use a high-brightness LED, or change to a 74HC14, which has the same pinout (its thresholds differ, so the frequency changes too).

## Instrument settings

A square wave is the sum of its fundamental and the harmonics at odd multiples of it (3, 5, 7 times...). Apply Spectrum (FFT) of the AD3 to the output of U1,
and that series appears as a row of peaks. Set the frequency to 0–10 kHz, the window to Flat top and the number of points to 32768, and read the heights of the peaks of the fundamental (about 1.23 kHz) and of the third harmonic (about 3.69 kHz).

The screen you should see (calculated from a square wave of about 1.231 kHz with a duty cycle of 47.94 %, the same as Fig. 3 of 3-8; not a measurement).

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/03-oscillators/spectrum/16-schmitt-square-spectrum.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 1 Square-wave spectrum, odd harmonics dominate
device: ad3
sweep: 0-10kHz
samples: 32768
window: flattop
unit: dBm
ref: 33dBm
signal: pulse 1231Hz 2.5V offset 2.5V duty 47.94%
markers: [1231Hz, 2462Hz, 3693Hz, 6155Hz]
```

</details>

## Values to check

- The fundamental (1.231 kHz) is about +20.0 dBm. The third harmonic (3.693 kHz) is about +10.3 dBm, about 9.7 dB below the fundamental (close to the 1/3 = −9.5 dB of an ideal square wave)
- The fifth harmonic (6.155 kHz) is about +5.6 dBm (about 14.4 dB below the fundamental; ideally 1/5 = −14 dB)
- The second harmonic (2.462 kHz) is about −3.8 dBm. The duty cycle is off from 50 %, so the even multiples remain. The larger the offset, the higher the second-harmonic peak
- The line at 0 Hz is the DC component (average about 2.4 V)

| Measure | Expected value | What it shows |
| --- | --- | --- |
| LED current (while lit) | about 1.8 mA (about 1.2 mA with the minimum values) | The output of the 40106 can supply only a few mA at 5 V. The 3 mA set by R2 alone does not flow, and the LED is a little dim |

## Verification with LTspice

This exercise is out of scope for LTspice (the circuit is as in 3-8). The LED current is set by a value **placed as an assumption**, the straight line joining two points of the output current I<sub>OH</sub> of the 40106, so the formula was checked by arithmetic.

<details><summary>Results table</summary>

| Item | Value in the text | Arithmetic | Result |
| --- | --- | --- | --- |
| LED current | about 1.8 mA | 1.82 mA from I = 1 + (4.6 − 2.0 − I) × 1.048 | Agrees |

</details>

## Sources

Original work. The output current is from the Texas Instruments
[CD40106B datasheet](https://www.ti.com/lit/ds/symlink/cd40106b.pdf) (Electrical Characteristics: I<sub>OH</sub>).

See also: [Square wave (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/矩形波)
