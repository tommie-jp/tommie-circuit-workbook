---
book: analog-discovery
chapter: 4
id: 4-15
title: Spectrum of PWM and a Low-pass Filter
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 7dff160922f44e2cccfea9962cb22eecae9c2ce7
---

# 4-15 Spectrum of PWM and a Low-pass Filter

Put an RC low-pass filter on the PWM (pulse-width modulation) of a microcontroller and you get a DC voltage proportional to the duty cycle (a simple D/A conversion).
In time it looks like "nearly flat DC with a small ripple", but in Spectrum you see that **PWM is DC plus a row of harmonics**,
and that the low-pass filter is a tool that **cuts the harmonics as the square of frequency** (−40 dB/dec for two stages).

W1 makes a 10 kHz PWM of 0–3.3 V with a duty cycle of 25% (imitating the 3.3 V PWM of a microcontroller), and the spectra before (CH1) and after (CH2) two RC stages
are compared. Also read a clue in the shape: a PWM with a duty cycle of 25% loses the orders that are multiples of 4 (40 kHz, 80 kHz, ...).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/circuit/15-pwm-lowpass.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 W1 PWM smoothed by two RC stages (159 Hz each)
parts:
  V1: square 1,2 1,4 l=$\mathrm{W1}$
  G1: ground 1,4
  M1: voltmeter 3,2 3,4 l=$\mathrm{CH1}$
  G2: ground 3,4
  R1: resistor 3,1 6,1 1k
  C1: capacitor 6,1 6,4 1u
  G3: ground 6,4
  R2: resistor 6,1 9,1 10k
  C2: capacitor 9,1 9,4 100n
  G4: ground 9,4
  M2: voltmeter 11,2 11,4 l=$\mathrm{CH2}$
  G5: ground 11,4
wires:
  - 1,2 -- 1,1 -- 3,1
  - 3,1 -- 3,2
  - 9,1 -- 11,1 -- 11,2
```

</details>

- The first stage is R1 1 kΩ (Ω is ohm) and C1 1 µF (µ is micro), and the second stage is R2 10 kΩ and C2 100 nF. Both have a corner at 1 / (2π (π is pi) × 1 ms) = 159 Hz
- The second stage uses ten times the resistance to lighten the load on the first stage. The −3 dB point of the two stages together is 94 Hz (LTspice)
- The 1 MΩ input resistance of CH2 forms a divider with R1 + R2 = 11 kΩ and lowers the DC by 1.1%

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/breadboard/15-pwm-lowpass.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD3 (two RC stages)
board: half
parts:
  R1: resistor c3 c8 1k
  C1: capacitor b8 -t8 1u
  R2: resistor d8 d14 10k
  C2: capacitor h14 -b14 100n
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [1+, W1, 1-, GND, 2+, 2-]
wires:
  - AD.W1 -- b3 yellow
  - AD.1+ -- a3 orange
  - AD.1- -- -t5 black
  - AD.GND -- -t6 black
  - -t1 -- -b1 black
  - e14 -- f14 white
  - AD.2+ -- a14 blue
  - AD.2- -- -t16 black
```

</details>

R1 (columns 3–8) and C1 (column 8 to the top − rail) are the first stage, and R2 (columns 8–14) is the second. For C2, a white wire carries column 14 to the bottom half, and C2 goes into the bottom − rail.
W1 (yellow) and CH1 (1+, orange) are at column 3, and CH2 (2+, blue) at column 14. The parts are non-polarized film or ceramic.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Square, 10 kHz, Amplitude 1.65 V, Offset 1.65 V (0–3.3 V), Symmetry 25% (duty cycle) |
| Scope | CH1 and CH2: DC, 1 V/div. Time 50 µs/div. Trigger: rising edge of CH1 at 1.65 V |
| Spectrum | Source: Channel 1, then Channel 2. Start 0 Hz, Stop 50 kHz, 8192 FFT points, Window: Flat-top. Unit: dBm |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/scope/15-pwm-lowpass.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CH1 25% PWM of 0 to 3.3 V, CH2 its mean 0.816 V
time: 50us/div
trigger: ch1 rising 1.65V
ch1: {wave: pulse 10kHz 1.65V offset 1.65V duty 25%, range: 1V/div, position: -3div}
ch2: {wave: "= 0.8157V - 0.376mV * cos(2 * pi * 10kHz * t)", range: 1V/div, position: -3div}
measure: [freq, duty, avg]
```

</details>

The ripple of CH2 (Vpp 0.78 mV) hides in the line width at 1 V/div. The remainder, too small to read in time, is read in dB on Spectrum.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/15-pwm-lowpass-1.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 4 PWM (CH1), DC and 10 kHz harmonics, no 4th
device: ad3
sweep: 0-50kHz
samples: 8192
window: flattop
unit: dBm
ref: 20dBm
scale: 15dB
signal: pulse 10kHz 3.3Vpp offset 1.65V duty 25%
markers: [0, 10kHz, 20kHz, 30kHz]
```

</details>

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/15-pwm-lowpass-2.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 5 After the RC (CH2), DC stays, 10 kHz cut by 72 dB
device: ad3
sweep: 0-50kHz
samples: 8192
window: flattop
unit: dBm
ref: 20dBm
scale: 15dB
signal:
  - dc 0.8157V
  - sine 10kHz 0.376mV
  - sine 20kHz 66.5uV
  - sine 30kHz 13.9uV
markers: [0, 10kHz, 20kHz, 30kHz]
```

</details>

Figs. 4 and 5 are side by side on the same scale (REF 20 dBm, 15 dB/div). The line heights in Fig. 5 are the calculated values in the table below (from the LTspice gain).
On the real instrument the noise floor of the AD3 lies below these, and 30 kHz (−87 dBm) may be buried.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1 | resistor | 1 kΩ |
| C1 | film or ceramic capacitor | 1 µF (105) |
| R2 | resistor | 10 kΩ |
| C2 | film or ceramic capacitor | 100 nF (104) |
| — | signal source | Wavegen W1 of the AD3 (0–3.3 V. The current through R1 is 3.3 mA or less) |

## Values to check

Calculated values. For a PWM of height A = 3.3 V and duty cycle D = 0.25, the amplitude of the nth order is (2A ÷ nπ) × |sin(nπD)|, and the DC is A × D.
The low-pass gains are the .ac values from LTspice.

| Line | CH1 (PWM) | Gain of the two RC stages | CH2 (after) |
| --- | --- | --- | --- |
| DC | 0.825 V (+11.34 dBm) | 0.989 (divider with the 1 MΩ of CH2) | 0.816 V (+11.24 dBm) |
| 10 kHz (1st order) | 1.486 V (+13.44 dBm) | 2.53 × 10⁻⁴ (−71.9 dB) | 0.376 mV (−58.50 dBm) |
| 20 kHz (2nd order) | 1.050 V (+10.43 dBm) | 6.33 × 10⁻⁵ (−84.0 dB) | 66.5 µV (−73.54 dBm) |
| 30 kHz (3rd order) | 0.495 V (+3.90 dBm) | 2.82 × 10⁻⁵ (−91.0 dB) | 13.9 µV (−87.14 dBm) |
| 40 kHz (4th order) | 0 (sin π = 0) | — | 0 |

What it shows:

- **The DC of a PWM is set by the duty cycle, and the low-pass filter passes it.** The heights of the harmonics are also set by the duty cycle; at 25%, the orders that are multiples of 4 vanish.
  Make the duty cycle 50% and all the even orders vanish (the square wave of 4-2)
- **Two RC stages act as the square of frequency well above the corner (159 Hz).** From 10 kHz to 20 kHz the gain became 1/4 (−12 dB).
  With one stage only it would be 1/2 (−6 dB) each time, and what remains at 10 kHz would stay at about −36 dB
- The ripple seen in time (Vpp 0.78 mV) and the 10 kHz line of the spectrum (amplitude 0.376 mV = Vpp 0.75 mV) are looking at nearly the same thing. The difference is the lines of the 2nd order and up
- Raise the PWM frequency ten times to 100 kHz, and with the same RC what remains drops by about 40 dB. This is why a microcontroller PWM D/A "raises the frequency"

## Verification with LTspice

`sim/15-pwm-lowpass.cir` (transient analysis, 40–60 ms) and `sim/15-pwm-lowpass-ac.cir` (.ac) solve Fig. 1. The PWM is a PULSE source (0–3.3 V, period 100 µs, High 25 µs),
and the input of CH2 is 1 MΩ.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| output DC | 0.816 V | 0.8157 V | Agrees |
| output ripple | Vpp 0.78 mV | Vpp 0.779 mV | Agrees |
| gain at 10 kHz | 2.53 × 10⁻⁴ | 2.532 × 10⁻⁴ | Agrees |
| gain at 20 kHz | 6.33 × 10⁻⁵ | 6.333 × 10⁻⁵ | Agrees |
| gain at 30 kHz | 2.82 × 10⁻⁵ | 2.815 × 10⁻⁵ | Agrees |
| −3 dB | 94 Hz | 94.4 Hz | Agrees |

</details>

Hand calculation: the transfer of two RC stages is 1 / (1 + jω (ω is omega, R1C1 + R2C2 + R1C2) − ω²R1C1R2C2). At 10 kHz, ω²R1C1R2C2 = 3948
and jω × 2.1 ms = 132, so |denominator| = 3949 and the gain is 2.53 × 10⁻⁴.

## Sources

Original work. The names and operation of the instruments are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Wavegen and Spectrum sections). The Fourier series of a pulse train is the standard formula found in signal-processing textbooks.

Reference: [Pulse-width modulation (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/パルス幅変調)
