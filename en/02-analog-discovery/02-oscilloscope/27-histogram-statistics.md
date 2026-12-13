---
book: analog-discovery
chapter: 2
id: 2-27
title: Measurement histograms and statistics
tier: 200
source: 自作
board: BB
ja: 2b1636576452f1518c88d93913f9e038120d7a59
---

# 2-27 Measurement histograms and statistics

For a waveform that differs every time, like noise, reading the values of one screen (RMS, average) does not tell you how
certain that number is. The WaveForms Scope has a **histogram** display **that counts the distribution of voltages** and
**statistics of the Measurements collected over each capture** (average, minimum, maximum and so on). In this exercise the
noise of W1 (Noise) goes through an RC low-pass, and you look at

- how **the shape of the distribution** changes between the input (CH1) and the output (CH2) (a flat distribution → a bell-shaped distribution)
- how much the RMS of the output wobbles from capture to capture, and how many captures must be averaged for the number to settle

The RMS of noise is the same quantity as the width of the distribution (the standard deviation σ (sigma)), so you read the
same number in two ways, from the histogram and from the Measurements.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/27-histogram-statistics.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 W1 Noise through RC low-pass, time constant 100 µs
parts:
  W1: vsource 2,2 2,4 l=$\mathrm{W1}$
  G1: ground 2,4
  M1: voltmeter 3.5,2 3.5,4 l=$\mathrm{CH1}$
  G2: ground 3.5,4
  R1: resistor 5,2 8,2 10k
  C1: capacitor 9.5,2 9.5,4 10n
  G3: ground 9.5,4
  M2: voltmeter 11,2 11,4 l=$\mathrm{CH2}$
  G4: ground 11,4
wires:
  - 2,2 -- 3.5,2 -- 5,2
  - 8,2 -- 9.5,2 -- 11,2
```

</details>

- W1 is Noise, amplitude 1 V, offset 0 V. Set the rate at which it changes to a new random number (the frequency field of Noise) to 100 kHz (rough guide)
- A low-pass of R1 (10 kΩ) and C1 (10 nF). Time constant τ (tau) = 100 µs, −3 dB at 1.59 kHz
- CH1 is W1 (input), and CH2 is across C1 (output)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/breadboard/27-histogram-statistics.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD3 (only R1 and C1)
board: half
parts:
  R1: resistor c8 c14 10k
  C1: capacitor/film e14 e18 10n
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 1-, 1+, W1, 2+, 2-]
wires:
  - AD.W1 -- a8 yellow
  - b8 -- b6 white
  - AD.1+ -- a6 orange
  - AD.2+ -- a14 blue
  - a18 -- -t18 black
  - AD.GND -- -t2 black
  - AD.1- -- -t3 black
  - AD.2- -- -t20 black
```

</details>

W1 is on column 8 (a8). A white wire carries column 8 to column 6, and CH1 (1+) is on a6. R1 is c8 to c14 and C1 e14 to
e18, with column 18 going to the − rail. CH2 (2+) is on column 14 (a14). GND, 1− and 2− go to the top − rail. The power supply (Supplies) is not used.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Noise, frequency 100 kHz, amplitude 1 V, offset 0 V |
| Scope | CH1 500 mV/div, CH2 200 mV/div, Time 1 ms/div (one capture is 10 ms), Trigger Auto (it does not trigger cleanly on noise) |
| Measurements | RMS and Average of CH1 and CH2. Turn on the statistics display (average, minimum, maximum, count and so on of the values collected over each capture) |
| Histogram | Add Histogram to the Scope display (the number of points at each voltage) |

The names and places of the statistics and histogram fields differ between WaveForms versions (rough guide; the View field of Scope and the settings of the Measurements window).

Fig. 3 is the screen you should see. Noise cannot be drawn with the wave notation of the scope figure, so W1 Noise is
assumed to be "a uniformly distributed random number within ±1 V, changed every 100 kHz", and the waveform after the RC was
calculated and put in `27-noise-rc.csv` (not measured). The dashed line is the position of the average (0 V).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/27-histogram-statistics.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CH1 (W1 Noise) and CH2 (after RC), calculated
time: 1ms/div
trigger: ch1 rising 0V
ch1: {wave: dc 0V, range: 500mV/div, position: 2div}
ch2: {wave: dc 0V, range: 200mV/div, position: -2div}
data: 27-noise-rc.csv calculated
measure: [rms, avg, vmax, vmin]
```

</details>

The RMS of CH2 over the one capture (10 ms) of Fig. 3 is 132 mV. The next capture gives a different number (table below).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/graph/27-histogram-statistics.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Share per 50 mV, CH1 flat, CH2 bell (σ 0.129 V)
x: Voltage V -1.2..1.2
y: Share % 0..18
lines:
  CH1 (uniform ±1 V) %:
    - -1.2 0
    - -1.001 0
    - -0.999 2.5
    - 0.999 2.5
    - 1.001 0
    - 1.2 0
  CH2 (normal σ 0.129 V) %: 5*exp(-x^2/(2*0.129^2))/(0.129*sqrt(2*pi))
notes:
  - mark 0
  - mark 0.129
  - mark 0.258
```

</details>

Fig. 4 is the shape the histograms of CH1 and CH2 should approach with enough points (what percentage of the points falls
in each 50 mV bin). CH1 is flat at 2.5 % each from −1 to +1 V, and CH2 is a normal distribution (bell) centered on 0 V with σ = 0.129 V.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1 | Resistor (1/4 W) | 10 kΩ |
| C1 | Film capacitor | 10 nF (103) |

## Values to check

Calculated values. CH1 is a uniform distribution within ±A (A = 1 V), so its average is 0 V and RMS = A/√3 = 0.577 V.
For the variance of CH2, the input changing every 100 kHz (interval T = 10 µs) goes through an RC with τ = 100 µs, so with
a = e<sup>−T/τ</sup> = 0.905, σ<sub>out</sub><sup>2</sup> = σ<sub>in</sub><sup>2</sup> × (1 − a)/(1 + a) = σ<sub>in</sub><sup>2</sup> × 0.050
(this also agrees with the approximation ≈ π (pi) f<sub>c</sub> T). σ<sub>out</sub> = 0.577 V × √0.050 = **0.129 V**.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| histogram of CH1 | flat from −1 to +1 V (drops at the ends) | whether W1 Noise is uniformly distributed (rough guide; if it is not flat, its shape is the distribution of W1 Noise) |
| histogram of CH2 | a bell centered on 0 V. About 68 % of the points within ±σ (±0.129 V), about 95 % within ±2σ | the RC adds up about 10 random numbers (τ / T = 10), so the flat distribution approaches a normal distribution (central limit theorem) |
| RMS of CH1 | 0.577 V | the RMS of a uniform distribution is A/√3 |
| RMS of CH2 (average of many captures) | 0.129 V | narrowing the bandwidth reduces the noise: √0.050 = 0.22 times |
| capture-to-capture wobble of the CH2 RMS (every 10 ms) | about 8 mV standard deviation (6 %), about 108 to 143 mV from minimum to maximum | 10 ms holds only a few tens of mutually dissimilar stretches, so one RMS is only certain to about 6 % |
| capture-to-capture wobble of the CH2 Average | about 19 mV standard deviation | even for noise with a 0 V average, the average of one screen is not 0 |
| certainty of the statistics average | 1/√N for an average of N captures. 6 % → 0.6 % at 100 | more captures make the statistics average settle. The minimum and maximum spread out as the count grows |

**Write a noise number read from one screen together with its certainty** (for this exercise, "RMS 0.13 V ± 6 %"). Read
the statistics average of the Measurements and it gets smaller. σ can also be read from the width of the histogram, and it
is the same number as the RMS of the Measurements (when the average is 0).

## Verification with LTspice

`sim/27-noise-rc.cir` makes W1 Noise a source that changes a uniform random number within ±1 V every 100 kHz (`rand()`;
an assumption), passes it through the RC, and reads the RMS over 200 ms and the RMS of five 10 ms windows. The
capture-to-capture wobble (statistics of 99 captures) and the waveform of Fig. 3 were calculated in Python with the same assumption.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| RMS of CH1 | 0.577 V | 0.568 V | Agrees (1.6 % low, within the scatter of the number of random values in 200 ms) |
| RMS of CH2 (200 ms) | 0.129 V | 0.128 V | Agrees |
| average of CH2 (200 ms) | 0 V | −4.0 mV | Agrees (rough guide for the wobble of a 200 ms average, ±4 mV) |
| maximum and minimum of CH2 | about ±0.43 V (±3.3σ) | +0.425 V and −0.435 V | Agrees |
| RMS of CH2 per 10 ms (5 windows) | about 108 to 143 mV | 118 to 133 mV | Agrees |

</details>

In the Python calculation (1 s, 99 captures of 10 ms), the CH2 RMS has an average of 127 mV and a standard deviation of
7.8 mV, 67.6 % within ±σ and 95.7 % within ±2σ, and the standard deviation of Average is 18.8 mV. The values in the table are based on these numbers.

## Sources

Original work.

See also: [Histogram (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ヒストグラム), [Central limit theorem (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/中心極限定理), [Continuous uniform distribution (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/連続一様分布)
