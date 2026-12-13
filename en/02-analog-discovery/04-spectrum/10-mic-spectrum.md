---
book: analog-discovery
chapter: 4
id: 4-10
title: Spectrum of Sound from a Microphone
tier: 100
source: 自作
board: BB
ja: 806bb25cbc6c4a7c519a9ddcc93861dcf0afd900
---

# 4-10 Spectrum of Sound from a Microphone

Use the same microphone amplifier stage as 8-4 of the circuits book (reacting to sound with a microphone), AC-couple it to CH1 in place
of the LED, and look at the spectrum of a voice or a hand clap with Spectrum.
Unlike 3-1 to 4-9, which were periodic signals, what this exercise handles is **sound that changes from moment to moment**.
Reading the FFT is the same, but some things work differently, such as averaging (4-5) not being usable.

What you look at is the frequency content, so the figure is a spectrum screen rather than an oscilloscope screen.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/circuit/10-mic-spectrum.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Mic amplifier output AC-coupled to CH1
parts:
  VCC: vcc 1,1 5V
  R1: resistor 1,1 3,1 2.2k
  MK1: mic 3,1 5,1
  G1: ground 5,1
  C1: capacitor 3,1 3,4 1u
  VCC: vcc 1,4 5V
  R2: resistor 1,4 3,4 100k
  Q1: npn 5,6
  VCC: vcc 7,3 5V
  RC: resistor 7,3 7,5 470
  G2: ground 5,8
  C2: capacitor 7,5 9,5 1u
  M1: voltmeter 9,5 9,8 l=$\mathrm{CH1}$
  G3: ground 9,8
wires:
  - 3,4 |- Q1.B
  - Q1.C |- 7,5
  - Q1.E |- 5,8
```

</details>

- MK1, R1, C1, R2 and Q1 are the same microphone bias plus one-transistor amplifier (common emitter) as 8-4 of the circuits book.
  RC (470 Ω (ohms)) is the collector load of Q1 (in place of the LED of 8-4)
- C2 (1 µF (microfarad)) blocks DC and passes only AC (the sound vibration) to CH1: **AC coupling**.
  `1-` of CH1 is GND and `1+` is the far side of C2 — the AD3 input (1 MΩ ∥ 24 pF) itself sets
  the DC reference, so no extra resistor is needed

## Assumed microphone

MK1 is assumed to be a two-pin electret condenser microphone (ECM, the drain-output type with a FET inside).
The calculation uses the typical specifications of the commonly sold φ6–10 (φ is phi) mm parts.

| Item | Assumed value | How this section uses it |
| --- | --- | --- |
| type | 2 terminals (output and GND), drain output of the built-in FET | current flows from the power supply through R1, and the sound signal is taken from the midpoint with R1 |
| sensitivity | −44 dB (0 dB = 1 V/Pa), that is, about 6.3 mV/Pa | estimate of the output size |
| operating voltage | 1.5–10 V (standard 2–3 V) | through R1 from 5 V, about 2–3 V remains across the microphone |
| current consumption | 0.5 mA or less (typically about 0.3 mA) | the voltage drop across R1 = 2.2 kΩ is 0.3 mA × 2.2 kΩ ≈ 0.7 V |
| output impedance | about 2.2 kΩ (set by the load resistor R1) | R1 is the recommended load of 2.2 kΩ |
| frequency range | about 20 Hz to 16 kHz | a voice (up to 5 kHz) fits in the flat part |

Estimate of the output: ordinary speech from about 30 cm away is 60 dB SPL (about 0.02 Pa), so
the microphone output is 6.3 mV/Pa × 0.02 Pa ≈ 0.13 mV (with R1 alone as the load).
Beyond C1, the input resistance of Q1, h<sub>ie</sub> ≈ h<sub>FE</sub> × 26 mV ÷ 4.3 mA ≈ 0.6 kΩ, sits
in parallel with R1, so what reaches the base is 0.13 mV × 0.6 kΩ ÷ (2.2 kΩ + 0.6 kΩ) ≈ 0.03 mV.
The voltage gain of Q1 is g<sub>m</sub> × RC = (4.3 mA ÷ 26 mV) × 470 Ω ≈ 78 times, so about
2 mV<sub>p</sub> arrives at CH1. The fundamental-frequency peak of Fig. 3 (about −44 dBm) is this estimate (calculated value).
If you have the datasheet of the real part, replace the sensitivity and the recommended load resistance with its values.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/breadboard/10-mic-spectrum.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Mic amplifier on a breadboard, read by the AD
board: half
parts:
  R1: resistor b2 b5 2.2k
  MK1: mic e5 e8
  C1: capacitor c5 c10 1u
  R2: resistor +t10 b10 100k
  Q1: transistor e10(B) e12(C) e14(E) 2SC1815
  RC: resistor +t16 b16 470
  C2: capacitor d16 d21 1u
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, 1+, 1-]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t12 black
  - a2 -- +t2 red
  - a8 -- -t8 black
  - a14 -- -t14 black
  - c12 -- c16 green
  - AD.1+ -- b21 yellow
  - AD.1- -- -t23 black
```

</details>

The LED is removed from the circuit of 8-4, and the end of the collector load (RC) goes through C2 to `1+` of the AD.
On the breadboard it fits in the top half of one board (rows `a` to `e`): R2 and RC go straight in from the + rail,
and Q1 has its pins spread one hole apart so that B, C and E sit in columns 10, 12 and 14. C (column 12) and
RC (column 16) are joined by a green jumper.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, Master Enable |
| Scope | CH1: leave it DC-coupled (C2 blocks DC, so no DC rides on CH1), Range about 5 mV/div (sound is small, a few mV, so narrow it, the same idea as 2-4) |
| Spectrum | Source: Channel 1. Start 0 Hz, Stop 5 kHz (the range that holds the fundamental frequency of a voice and its main overtones). Window: Hann (for a changing signal like a voice, Hann rather than Flat-top, 4-3) |

## Example spectrum

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/10-mic-spectrum.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 An "aah", peaks at the fundamental and its multiples
device: ad3
sweep: 0-2kHz
samples: 8192
window: hann
unit: dBm
ref: -27dBm
signal:
  - sine 150Hz 2mV
  - sine 300Hz 1.4mV
  - sine 450Hz 0.8mV
  - sine 600Hz 1mV
  - sine 750Hz 0.4mV
  - sine 900Hz 0.3mV
  - sine 1200Hz 0.2mV
markers: [150Hz, 300Hz, 450Hz, 600Hz]
```

</details>

- An **ideal example**: a voice with a fundamental frequency of 150 Hz (the rough pitch of a male voice), with the heights of the overtones
  chosen arbitrarily and added together. In a real voice the order of the peak heights changes from person to person and
  vowel to vowel, and the skirts of the peaks spread a little
- The overtone heights do not fall neatly as 1/n (the 4th order at 600 Hz is higher than the 3rd).
  This is what makes voices sound different
- The figure is narrowed to 0–2 kHz so the peaks are easy to see. In a measurement, set Stop to 5 kHz and
  also look at the higher overtones and the spread of consonants

## Values to check

Calculated values (the bias point, with the same assumption h<sub>FE</sub> = 100 as 8-4) and values to confirm by measurement.

| Measure | Expected value (calculated value) | What it shows |
| --- | --- | --- |
| base current of Q1 | about 43 µA (= (5 − 0.7) / 100 kΩ) | the same R2 as 8-4 |
| collector current of Q1 (silence) | about 4.3 mA | |
| C-E voltage of Q1 (silence) | about 2.98 V (= 5 − 4.3 mA × 470 Ω) | RC = 470 Ω was chosen to put this voltage near half the supply and leave room for the swing |
| spectrum of a voice (a held vowel) | a fundamental-frequency peak around 100–300 Hz and a row of overtones at its integer multiples | the rough range of the fundamental frequency of the human voice (measured) |
| spectrum of a hand clap | not a particular peak but spread thinly over a wide range of frequencies | a sound close to an impulse has no particular frequency (measured) |

What it shows:

- **The averaging (Average) of 4-5 is not used here.** Average assumes "a periodic signal that
  repeats with the same phase every time". A voice or a clap changes its waveform each time,
  so averaging would rather make the signal itself disappear
- A periodic sound like a voice appears in the FFT as a row of the fundamental frequency and its integer multiples (overtones).
  It looks like the harmonics of the square wave in 4-2, but **the order of the overtone heights is not the same
  every time** (it does not fall neatly as 1/n like a square wave) — the difference between voices is the difference in this
  distribution of overtone heights
- The resistance seen from C1 (1 µF) is the sum of R1 (2.2 kΩ) and the input of Q1 (h<sub>ie</sub> ≈ 0.6 kΩ;
  the 100 kΩ of R2 is in parallel and hardly matters), about 2.8 kΩ. The corner of the coupling high-pass is
  1/(2π (π is pi) × 1 µF × 2.8 kΩ) ≈ 57 Hz (calculated value), lower than the fundamental frequency of a voice (100–300 Hz),
  so the effect on the voice band is small

## Verification with LTspice

`sim/10-mic-spectrum-op.cir` (DC) and `sim/10-mic-spectrum.cir` (AC) solve Fig. 1. Q1 is the 2SC1815 model of `09-rf/sim/agc.cir` with BF = 100 (to match the assumption h<sub>FE</sub> = 100 in the text). The ECM is entered as a Thévenin equivalent, "0.13 mV with R1 as the load, output impedance 2.2 kΩ". The models are assumptions, **not measured**.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| base current of Q1 | about 43 µA | 43.2 µA | Agrees |
| collector current of Q1 | about 4.3 mA | 4.30 mA | Agrees |
| C-E voltage of Q1 | about 2.98 V | 2.98 V | Agrees |
| CH1 for a 0.13 mV sound | about 2 mV<sub>p</sub> | 1.97 mV (1 kHz) | Agrees |
| corner of the coupling | about 57 Hz | −3 dB at 57 Hz (1.42 mV) | Agrees |
| peak of Fig. 3 (2 mV) | about −44 dBm | −43.98 dBm (50 Ω, 2 mV<sub>p</sub>) | Agrees |

</details>

## Sources

Original work. The microphone amplifier stage is the same as 8-4 of the circuits book (reacting to sound with a microphone).

Reference: [Electret microphone (Wikipedia)](https://en.wikipedia.org/wiki/Electret_microphone), [Fast Fourier transform (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/高速フーリエ変換), [Analog Discovery 3 Reference Manual (Digilent, PDF)](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf)
