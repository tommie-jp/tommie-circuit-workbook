---
book: nanovna
chapter: 11
id: 11-4
title: Measuring the output of the NanoVNA — frequency, power and harmonics
tier: 100
source: 自作
board: —
device: SA
ja: ef6951432dfac900e6ba30b442e0e39ee000094a
---

# 11-4 Measuring the output of the NanoVNA — frequency, power and harmonics

The output of **CH0 (port 1)** of the NanoVNA, which is always used as "the tool that measures",
is this time measured as **the side being looked at** with a spectrum analyzer. 0-3 only said that "the output of CH0
is below 0 dBm"; here that value is checked concretely.

## Schematic

The output of CH0 is brought down with the same 20 dB pad as in 0-3 (43 Ω, 11 Ω, 43 Ω) and fed into the tinySA. The reason for going
through the pad is the same as in 0-3 — **the output of CH0 itself is small, but through the pad the reflection is also
attenuated, so the effect of any disturbance in the input impedance of the tinySA returning to CH0 is
reduced as well**.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/circuit/04-nanovna-output.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 CH0 output through a 20 dB pad into the tinySA
parts:
  X1:
    type: device
    at: 1,2
    label: NanoVNA
    pins: [CH0, GND]
    turn: mirror
  P1: resistor 5,2 7,2 43
  P2: resistor 7,2 7,4 11
  P3: resistor 7,2 9,2 43
  X2:
    type: device
    at: 11,2
    label: tinySA
    pins: [RF, GND]
  GV: ground 4,4
  GP: ground 7,4
  GM: ground 10,4
wires:
  - X1.CH0 -| 5,2
  - 9,2 -| X2.RF
  - X1.GND -| 4,4
  - X2.GND -| 10,4
```

</details>

## Wiring diagram

The pad is used to measure 10 MHz and above, so it is built not on a breadboard but on a perfboard with edge SMA connectors (the same board as Fig. 2 of 0-3, 3-5).
Attach the cable from CH0 of the NanoVNA to J1 and the cable to RF of the tinySA to J2.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/11-spectrum-analyzer/perfboard/04-nanovna-output.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 20 dB pad on a perfboard (CH0 to the tinySA)
points:
  GND: b7
parts:
  J1: sma/female-edge a10 011 09
  P1: resistor c10 f10 43
  P2: resistor h10 h8 11
  P3: resistor j10 m10 43
  J2: sma/female-edge x10 y9
wires:
  - a10 -- c10
  - f10 -- h10
  - h10 -- j10
  - m10 -- x10
  - h8 -- h7 black
  - h7 -- GND black
  - 09 -- b9 black
  - b9 -- GND black
  - y9 -- o9 black
  - o9 -- o7 black
  - o7 -- h7 black
```

</details>

The output of CH0 is 0 dBm or less (1 mW, equivalent to about 6.3 mA), so the current through the perfboard is a few mA or less, within the range of 200 mA per hole.
0.25 W resistors are fine.

## Instrument settings

The instrument is the tinySA Ultra. The signal source is CH0 of the NanoVNA, and the AD3 and the oscilloscope are not used (an exercise that looks at 10 MHz and above).

| General name | Value | tinySA Ultra menu |
| --- | --- | --- |
| Start and stop | 1 MHz–60 MHz (covers the 10 MHz fundamental up to the fifth harmonic at 50 MHz) | `FREQUENCY` → `START` / `STOP` |
| RBW | 100 kHz | `FREQUENCY` → `RBW` |
| Reference level | −20 dBm (assuming the signal, including the pad, stays around −20 dBm) | `LEVEL` → `REF LEVEL` |

On the NanoVNA side, fix the frequency of CH0 at 10 MHz (CW) (if the firmware of the model has no
"keep putting out a single frequency" setting, set the sweep to Start = Stop = 10 MHz).

## Values to check

**The output of CH0 is not a sine wave.** Many NanoVNAs put out a signal close to a square wave made with a clock
generator IC such as the Si5351, and a square wave has odd
harmonics (the same reasoning as 4-2 of the Analog Discovery book). The calculated difference from the fundamental when an ideal square wave (50% duty cycle) is
**assumed**:

| Order n | Frequency (10 MHz base) | Difference from the fundamental (calculated value, same formula as 4-2 of the Analog Discovery book) |
| --- | --- | --- |
| 1 (fundamental) | 10 MHz | 0 dB (reference) |
| 2 | 20 MHz | Does not appear at an ideal 50% duty cycle (if you see it, it is evidence that the duty cycle is off 50%, the same idea as 11-3) |
| 3 | 30 MHz | −9.5 dB |
| 4 | 40 MHz | Does not appear ideally |
| 5 | 50 MHz | −14.0 dB |

**This table is only a rough guide on the assumption "if it were a square wave, it would look like this".** The actual
CH0 of the NanoVNA contains an internal low-pass filter and, depending on the model, circuits that change
how the output is made for each band (the H4, which reaches up to 1.5 GHz, is said to make the high frequencies from
harmonics of lower frequencies — covered in detail in 9-10), so it
often does not follow this calculation.

| Measure | How to record it |
| --- | --- |
| Level of the fundamental (10 MHz) | Record the measured value (if it comes to about −20 dBm including the pad, CH0 without the pad is below 0 dBm, as the rough guide of 0-3 says) |
| Levels of the second, third, fourth and fifth harmonics (difference from the fundamental) | Measure them and record how much they differ from the ideal table above. **If there are far fewer harmonics than ideal, the internal filter is working** |
| When the sweep frequency is changed (for example 100 MHz, 900 MHz) | Record whether the way the harmonics appear changes. At settings near 1.5 GHz, the effect of the "harmonic method" covered in 9-10 may show |

## Verification with LTspice

`sim/04-nanovna-output.cir` solved the 20 dB pad of Fig. 1 (43, 11, 43 Ω) with CH0 as a 50 Ω source.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Attenuation of the pad | about 20 dB (−19.76 dB of 0-3) | −19.76 dB | Agrees |
| Input of the pad | about 52.8 Ω | 52.8 Ω | Agrees |

</details>

The table of square-wave harmonics was checked by arithmetic: the odd harmonics go as 1/n, so the third is 20 log₁₀(1/3) = −9.5 dB and the fifth −14.0 dB, and the even harmonics are 0 at D = 50 %, which agrees with the text.
The actual output of CH0 (the internal filter and the harmonic method) is a property of the instrument and outside the scope of SPICE.

## Sources

Original work. The pad values and the reasoning are the same as in 0-3. The formula for square-wave harmonics is from 4-2 of the Analog Discovery book.

See also: [Spectrum analyzer (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/スペクトラムアナライザ), [Harmonics (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/高調波)
