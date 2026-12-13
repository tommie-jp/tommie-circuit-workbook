---
book: analog-discovery
chapter: 2
id: 2-13
title: Drawing the forward characteristic of a diode in XY (a step before Tracer)
tier: 100
source: 自作
board: BB
ja: 2c1e32f8ec98c97969adf2cbc85718a04dd7bb02
---

# 2-13 Drawing the forward characteristic of a diode in XY (a step before Tracer)

With the XY display of 2-5, just sweeping a voltage slowly while reading the current at the same time
draws **the V-I characteristic of the part itself** on the screen. Try it here with a diode.
The AD3 Tracer (9-6) is a dedicated instrument that does this automatically, but the principle is
the same as this exercise's "sweep with a triangle wave + current-sense resistor".

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/13-diode-xy-curve.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Sweeping the forward characteristic of a diode
parts:
  W1: triangle 1,1 1,5 1.5
  R1: resistor 1,1 4,1 330
  D1: diode 4,1 4,3
  Rs: resistor 4,3 4,5 22
  M2: voltmeter 6,3 6,5 l=$\mathrm{CH2}$
  M1: voltmeter 9,1 9,5 l=$\mathrm{CH1}$
  G1: ground 1,5
wires:
  - 4,1 -- 9,1
  - 4,3 -- 6,3
  - 1,5 -- 4,5 -- 6,5 -- 9,5
```

</details>

W1 (a triangle wave with an amplitude of 1.5 V and an offset of 1.5 V, swinging 0–3 V) → R1 (330 Ω (ohms), current
limiting) → D1 (1N4148) → Rs (22 Ω, current sensing) → GND. CH1 is **after** R1 (across D1 and Rs
together), CH2 is across Rs alone (the current expressed as a voltage). The forward voltage of the diode,
V<sub>D</sub>, is taken out with Math as CH1 − CH2.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/breadboard/13-diode-xy-curve.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Measuring the diode characteristic on the breadboard
board: half
parts:
  R1: resistor b8 b12 330
  D1: diode c12(A) c14(K) 1N4148
  Rs: resistor e14 e18 22
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [W1, 1+, 2+, 1-, 2-, GND]
wires:
  - AD.W1 -- a8 yellow
  - AD.1+ -- a12 orange
  - AD.2+ -- a14 blue
  - a18 -- -t18 black
  - AD.1- -- -t19 black
  - AD.2- -- -t20 black
  - AD.GND -- -t22 black
```

</details>

CH1 (`1+` / `1-`) reads the voltage across D1 and Rs together, between the point **after** R1 (column 12 = the anode side of D1) and GND.
At the peak about 0.14 V is across Rs, so CH1 alone reads about 20 % more than the
forward voltage.
CH2 (`2+` / `2-`) is across Rs alone (column 14 and GND) and reads the current as a value in mV
(the same idea as in 2-4).

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Triangle, 10 Hz (slow), amplitude 1.5 V, offset 1.5 V (0–3 V) |
| Scope (CH1) | DC, Range about 0–1 V |
| Scope (CH2) | DC, Range about 0–200 mV |
| Math | `CH1 − CH2` (the voltage across the diode, V<sub>D</sub>) |
| Display | XY mode. X = Math (V<sub>D</sub>), Y = CH2 (current × 22 Ω) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/13-diode-xy-curve.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Knee near 0.6 V, CH2 ≈ 143 mV (6.5 mA) at 0.7 V
view: xy
ch1: {wave: triangle 10Hz 0.35V offset 0.35V, range: 100mV/div, position: -3.5div}
ch2: {wave: = 0.204uV * (exp(ch1 / 52mV) - 1), range: 20mV/div, position: -3.5div}
xy: ch1 ch2
```

</details>

Fig. 3 draws Y = 22 Ω × I<sub>S</sub>(e<sup>V<sub>D</sub>/nV<sub>T</sub></sup> − 1) with X (V<sub>D</sub>) swinging 0–0.7 V
(an ideal with n V<sub>T</sub> = 52 mV and I<sub>S</sub> chosen to give 6.5 mA at 0.7 V).

## Values to check

A silicon diode has a "knee" where the current increases sharply from about V<sub>D</sub> ≈ 0.6–0.7 V.
An estimate near the peak (when W1 is at 3 V):

I<sub>peak</sub> ≈ (3 V − 0.7 V) / (330 Ω + 22 Ω) ≈ **6.5 mA (calculated value, approximate)**

| V<sub>D</sub> (X axis) | What you see | What it shows |
| --- | --- | --- |
| 0–0.4 V | almost 0 (a horizontal line stuck to the X axis) | in this range the diode passes almost no current |
| 0.5–0.6 V | just starts to rise | the region where the current starts to increase exponentially |
| 0.65–0.7 V | the "knee" that rises sharply | the mark of the forward characteristic of a silicon diode |
| Peak (around V<sub>D</sub> ≈ 0.7 V) | the Y axis (CH2) reaches about 22 Ω × 6.5 mA ≈ 143 mV (calculated) | 22 Ω is small next to 330 Ω, so it barely disturbs the sweep itself |

A triangle wave is used because the voltage rises and falls monotonically, so it draws the same curve **twice, going up and coming down**,
and the two traces lying on top of each other also confirms that the diode has no noticeable capacitive component (lag).

## Verification with LTspice

`sim/13-diode-xy-curve.cir` sweeps a 0–3 V DC voltage across R1 330 Ω, a 1N4148 and Rs 22 Ω (the diode is the D4148 model from `09-rf/sim/agc.cir`, an assumption, **not a measurement**).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Current at the peak (3 V) | about 6.5 mA ((3 − 0.7) / 352) | 6.61 mA | Agrees |
| Diode voltage at that point | about 0.7 V | 0.674 V | The model gives 0.67 V. About 10 % more current than the text, which takes V<sub>D</sub> as 0.7 V |
| CH2 (across Rs) | about 143 mV (22 Ω × 6.5 mA) | 145 mV | Agrees |

</details>

The ideal of Fig. 3 (n V<sub>T</sub> = 52 mV, 6.5 mA at 0.7 V) is there to show the shape of the "knee". In the 1N4148 model the same current flows at a slightly lower voltage (about 0.67 V).

## Sources

Original work.

See also: [WaveForms Oscilloscope (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope), [Diode (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ダイオード)
