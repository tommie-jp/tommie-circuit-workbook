---
book: analog-discovery
chapter: 3
id: 3-10
title: A waveform from a formula (sin x + sin 3x) into the FFT
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 5aedd2d4df4ee0b461a75596d6db379a8784ca04
---

# 3-10 A waveform from a formula (sin x + sin 3x) into the FFT

The Custom function of 3-4 only reads a CSV, so a list of **values calculated from a formula** gives
any waveform you like. With the simple formula y = sin x + sin 3x, make a waveform in which the fundamental and the third harmonic
are mixed at **the same size**, and check with the FFT of chapter 4 that two lines stand up just as expected
(in contrast to the square wave of 4-2, whose harmonics fall as 1/n).

## Making the waveform

Take x from 0 to 2π, with π (pi), at N = 16 equally spaced points and calculate y = sin x + sin 3x.
The Wavegen Amplitude multiplies values normalized to −1 to 1, so **divide everything by the maximum**
to fit it within ±1. The maximum is **1.5396** (x ≈ 0.6155 rad). None of the 16 points falls on this x,
so find it from the formula, not from the point values.

| k | x = 2πk/16 | y = sin x + sin 3x | Normalized (y ÷ 1.5396) |
| --- | --- | --- | --- |
| 0 | 0.000 | 0.0000 | 0.0000 |
| 1 | 0.393 | 1.3066 | 0.8486 |
| 2 | 0.785 | 1.4142 | 0.9186 |
| 3 | 1.178 | 0.5412 | 0.3515 |
| 4 | 1.571 | 0.0000 | 0.0000 |
| 5 | 1.963 | −0.5412 | −0.3515 |
| 6 | 2.356 | −1.4142 | −0.9186 |
| 7 | 2.749 | −1.3066 | −0.8486 |
| 8 | 3.142 | 0.0000 | 0.0000 |
| 9 | 3.534 | 1.3066 | 0.8486 |
| 10 | 3.927 | 1.4142 | 0.9186 |
| 11 | 4.320 | 0.5412 | 0.3515 |
| 12 | 4.712 | 0.0000 | 0.0000 |
| 13 | 5.105 | −0.5412 | −0.3515 |
| 14 | 5.498 | −1.4142 | −0.9186 |
| 15 | 5.890 | −1.3066 | −0.8486 |

Make the right-hand column (the normalized values) into a CSV with one value per line.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/circuit/10-formula-waveform.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Loopback (W1 connected directly to 1+)
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1
  - 1,3 -- 3,3
```

</details>

The symbol of V1 is a sine source, but in practice Custom puts out the CSV above.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/breadboard/10-formula-waveform.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 W1 connected directly to 1+ (same as 0-3)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, W1, 1+, 1-]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange [v126]
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
```

</details>

Insert W1 and 1+ in the same column 5, and gather GND and 1− on the top − rail. There are no parts and no power supply is used.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | Function: Custom, load the CSV above (16 points). **Frequency 1000 Hz**, Amplitude 1 V, Offset 0 V |
| Spectrum | Source: Channel 1. Start 0 Hz, Stop 5 kHz. Window: Flat-top (4-1, 4-3). Unit: dBm |

Custom repeats one period of the CSV at the rate set by Frequency (3-4). The CSV holds
sin x (one period) and sin 3x (three periods) at the same time, so the frequency components of the output
are two lines: **1000 Hz (the fundamental, from sin x) and 3000 Hz (the third harmonic, from sin 3x)**.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/spectrum/10-formula-waveform.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 Equal lines (+6.25 dBm) at 1000 and 3000 Hz
device: ad3
sweep: 0-5kHz
samples: 8192
window: flattop
unit: dBm
ref: 13dBm
signal:
  - sine 1kHz 0.6495V
  - sine 3kHz 0.6495V
markers: [1kHz, 3kHz]
```

</details>

What CH1 shows on the real instrument is the sum of these two (the middle trace of Fig. 4, MATH).
So that you can see what the sum is made of, Fig. 4 also shows the components 1 kHz (top) and 3 kHz (bottom) separately.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/scope/10-formula-waveform.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 1 kHz + 3 kHz, real CH1 is the middle (about 2 Vpp)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.6495V, range: 500mV/div, position: 2.7div}
ch2: {wave: sine 3kHz 0.6495V, range: 500mV/div, position: -2.7div}
math: {expr: ch1 + ch2, unit: V, range: 500mV/div}
measure: [vpp, freq]
```

</details>

## Values to check

Calculated values. Normalization divides both terms by the same factor (1/1.5396), so **the amplitudes of the two
harmonics stay equal**, as in the original formula.

| Measure | Expected value (calculated) | What it shows |
| --- | --- | --- |
| 1000 Hz (fundamental, sin x) | amplitude 0.6495 V, +6.25 dBm | Amplitude 1 V ÷ 1.5396 |
| 3000 Hz (third harmonic, sin 3x) | amplitude 0.6495 V, +6.25 dBm | **the same height** as the fundamental |
| Other bins | near the noise floor | the original formula has no 2nd, 4th, 5th ... components |

What this shows:

- **The harmonics of the ideal square wave of 4-2 fell as 1/n, but here the first and third harmonics come out
  exactly the same height.** The coefficients of sin x and sin 3x in the formula are both 1
  (normalization only multiplies both by the same factor, so the ratio does not change)
- Change the coefficients to a formula such as y = sin x + (1/3) sin 3x and the third harmonic becomes
  1/3 of the fundamental (exactly the square wave formula of 4-2). Being able to decide how the harmonics are put together
  yourself is the advantage of a formula waveform
- N = 16 points can represent up to the third harmonic (16 points per period, and the third harmonic oscillates
  3 times per period, so there is room to spare). To mix in higher orders, increase the number of points
- If the Wavegen holds the value of each point until the next point (a staircase), higher components come out a little lower.
  The rough guide in that case is −0.06 dB for the fundamental and −0.51 dB for the third harmonic (calculated from sinc).
  If the two lines differ by about 0.5 dB, suspect this staircase effect

## Verification with LTspice (not applicable)

Checked with numerical arithmetic (Python). The maximum of y = sin x + sin 3x is 1.5396 (x ≈ 0.6155 rad), and the 16 point values and the normalized values (÷ 1.5396) agree with the table in the text. An amplitude of 1 V / 1.5396 = 0.6495 V is a sine RMS value of 0.4593 V, 4.22 mW in 50 Ω = +6.25 dBm. The sinc of the staircase output is sin(π/16) / (π/16) = 0.9936 (−0.056 dB) at 1 kHz and 0.9433 (−0.51 dB) at 3 kHz. These agree with the values in the text.

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Wavegen section).
