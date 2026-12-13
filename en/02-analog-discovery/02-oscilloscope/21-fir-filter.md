---
book: analog-discovery
chapter: 2
id: 2-21
title: Removing noise with the FIR filter channel
tier: 200
source: 自作
board: BB
device: AD3
ja: f1387f6b06fddafb109d7e85dab42ab1e858ab80
---

# 2-21 Removing noise with the FIR filter channel

The AD3 Scope has a **filter channel** for each input. It applies an FIR (finite impulse response) digital filter inside
the AD3 to the captured sequence of numbers and shows the result as one more trace. You can keep only the band you want to
see without adding an RC filter to the circuit. A 50 kHz noise is mixed into a 1 kHz signal with resistors, and an FIR
low-pass removes the 50 kHz. **An FIR is a filter whose phase shifts in proportion to frequency (constant group delay)**,
and you also see that the cleaned waveform comes out slightly later than the original.

**Alternative on the AD2**: The AD2 does not have this channel. The Filter of Math (Butterworth and Chebyshev IIR
filters, and FIR filters with written coefficients, calculated on the PC side) does the same. The Average of Sample Mode
(2-14) works if the noise is not synchronized with the 1 kHz, but a frequency 50 times higher made from the same clock, as
W2 in this exercise, lands in the same place every time and does not disappear by averaging.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/21-fir-filter.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Mixing 50 kHz noise (W2) into a 1 kHz signal (W1)
parts:
  M1: voltmeter 1,2 1,6 l=$\mathrm{CH1}$
  W1: sine 3,2 3,6 1
  R1: resistor 3,2 6,2 10k
  M2: voltmeter 6,3 6,6 l=$\mathrm{CH2}$
  R2: resistor 9,2 6,2 10k
  W2: sine 9,2 9,6 0.5
  G1: ground 3,6
wires:
  - 1,2 -- 3,2
  - 6,2 -- 6,3
  - 1,6 -- 3,6 -- 6,6 -- 9,6
```

</details>

- W1 (1 kHz, amplitude 1 V) is the signal to see, and W2 (50 kHz, amplitude 0.5 V) stands in for noise (a model of the noise of a switching power supply)
- The point mixed through R1 and R2 (10 kΩ) is the average of the two voltages, (W1 + W2) / 2. The 1 MΩ input
  resistance of Scope loads the 5 kΩ output resistance, so it is really 0.995 times: 1 kHz is 0.4975 V and 50 kHz is 0.2488 V (amplitude)
- CH1 is W1 itself (the phase reference), and CH2 is the mixed point. The filter is applied to CH2

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/breadboard/21-fir-filter.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (W1 and W2 mixed by two 10 kΩ)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [1+, W1, 2+, W2, GND, 1-, 2-]
  R1: resistor c5 c10 10k
  R2: resistor d15 d10 10k
wires:
  - AD.1+ -- a3 orange
  - b3 -- b5 yellow
  - AD.W1 -- a5 yellow
  - AD.2+ -- a10 blue
  - AD.W2 -- a15 green
  - AD.GND -- -t18 black
  - AD.1- -- -t20 black
  - AD.2- -- -t22 black
```

</details>

- R1 goes from column 5 of W1 to column 10, the mixing point, and R2 from column 15 of W2 to the same column 10. 2+ (blue) is on column 10
- 1+ (orange) goes into column 3 and is connected to column 5 of W1 by a yellow wire (so that two wires do not come down into the same column from above)
- GND, 1− and 2− go to the top − rail. The returns of W1 and W2 are connected to GND inside the AD3

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Sine, 1 kHz, Amplitude 1 V |
| Wavegen (W2) | Sine, 50 kHz, Amplitude 0.5 V (Run synchronized with W1) |
| Scope (CH1) | DC, 500 mV/div. Trigger CH1, Rising, 0 V |
| Scope (CH2) | DC, 200 mV/div |
| Time | 200 µs/div. Lower Rate to 1 MS/s (reason below) |
| Filter of CH2 | Source: Decimate, Mode: FIR Window (Hamming), Type: Low pass, Cutoff 10 kHz, Size 64 (number of taps) |

The filter channel is folded under CH2 in the Channels column of Scope (from the help that comes with WaveForms; how to
open it differs between versions, so this is a rough guide). With Source set to Decimate, the filter runs at the Rate of
Scope (here 1 MS/s). If Rate stays high, cutting at 10 kHz needs orders of magnitude more taps. **The sharpness of an FIR
is decided by the number of taps ÷ Rate (= the length of time the filter looks at, 64 µs).** The Filter editing screen has
a preview of the transfer characteristic, so check how far 50 kHz drops there first.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/21-fir-filter.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 The CH2 FIR filter (red) removes the 50 kHz from CH2
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
ch2: {wave: = 0.4975V * sin(2 * pi * 1kHz * t) + 0.2488V * sin(2 * pi * 50kHz * t), range: 200mV/div}
math: {expr: 0.4962V * sin(2 * pi * 1kHz * (t - 31.5us)), range: 200mV/div}
measure: [vpp, phase]
```

</details>

The red line in Fig. 3 (in the Math slot in the fence) is the filter channel. It draws the output of an ideal FIR (the
arithmetic values below): 50 kHz drops to 0.4 % (−48 dB) and disappears from view, while 1 kHz remains at 0.997 times.
The scale differs from CH1 (W1, 500 mV/div), so compare amplitudes by numbers. The red line lags CH1 by 31.5 µs (−11.3°
at 1 kHz), because a 64-tap FIR puts out the value at the time of its middle tap (tap 31.5).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1 | Resistor (W1 side) | 10 kΩ |
| R2 | Resistor (W2 side) | 10 kΩ |
| — | Instrument | AD3 Wavegen (W1, W2) and Scope (1+ = W1, 2+ = mixed point), filter channel of CH2 |

## Values to check

The filter values are calculated by arithmetic with the window method using a 64-tap Hamming window (Rate 1 MS/s, Cutoff
10 kHz, normalized to 1 at DC). How WaveForms builds FIR Window is not published, so read the detailed values again in the
Filter preview (rough guide).

| Item | Expected value | Calculation and how to read it |
| --- | --- | --- |
| amplitude of 1 kHz on CH2 | 0.4975 V | 1 V / 2 × 0.995 (the share of the 1 MΩ of Scope) |
| amplitude of 50 kHz on CH2 | 0.249 V | 0.5 V / 2 × 0.995 |
| Vpp of CH2 | 1.49 V | (0.4975 + 0.2488) × 2 (where the peaks coincide) |
| FIR gain at 1 kHz | 0.997 (−0.02 dB) | output Vpp 0.992 V |
| FIR gain at 50 kHz | 0.0039 (−48 dB) | 0.249 V → 0.96 mV. Three 14-bit steps (0.336 mV) |
| −6 dB frequency of the FIR | about 13 kHz (−2.4 dB at 10 kHz) | the Cutoff of the window method is not "the −6 dB point" |
| group delay | 31.5 µs (−11.3° at 1 kHz) | (64 − 1) / 2 / 1 MS/s. Constant regardless of frequency |

How to check:

1. Place CH2 with the filter off next to CH2 with it on, and read Vpp in Measurements (1.49 V → 0.992 V)
2. Lower W2 to 5 kHz. The FIR gain at 5 kHz is 0.93 (−0.6 dB), and nearly all the noise remains. **A filter cannot separate noise close in frequency**
3. Reduce Size to 16, and the time the filter looks at becomes 16 µs; 50 kHz drops only −4.2 dB (same arithmetic). The delay shrinks to 7.5 µs
4. Change W2 to Noise (Frequency = the DAC update rate, 1 MHz). Of the wideband noise, the part above 13 kHz disappears and the line gets thinner
5. With Mode set to IIR Butterworth, the same sharpness takes less calculation, but the delay changes with frequency and the shape of a square wave is distorted. An FIR does not distort it

## Verification with LTspice

`sim/21-fir-mix.cir` runs an AC analysis of the mixing circuit (Fig. 1). The Scope input is **assumed** to be a 1 MΩ
resistor, and the input capacitance is ignored (not measured). The FIR is a numerical calculation inside Scope, so it is
not solved in SPICE; it is checked by the window-method arithmetic above (coefficients made in Python, frequency response calculated).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice / arithmetic | Verdict |
| --- | --- | --- | --- |
| gain from W1 to CH2 (1 kHz) | 0.4975 | 0.4975 (LTspice) | Agrees |
| gain from W2 to CH2 (50 kHz) | 0.4975 (0.5 V → 0.2488 V) | 0.4975 → 0.2488 V (LTspice) | Agrees |
| FIR gain at 1 kHz and 50 kHz | −0.02 dB and −48 dB | −0.023 dB and −48.3 dB (arithmetic) | Agrees |
| FIR gain at 5 kHz and 10 kHz | −0.6 dB and −2.4 dB | −0.59 dB and −2.37 dB (arithmetic) | Agrees |
| group delay | 31.5 µs | 31.5 µs (arithmetic, (N − 1) / 2 / f<sub>s</sub>) | Agrees |
| gain at 50 kHz with 16 taps | −4.2 dB | −4.17 dB (arithmetic) | Agrees |

</details>

## Sources

Original work. The filter channel (Source, Mode, Size, Window, Cutoff) and the Filter of Math are from the help that comes with WaveForms (the Filter Channels and Math Channels sections of Oscilloscope).

See also: [FIR filter (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/FIRフィルタ), [Digital filter (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/デジタルフィルタ)
