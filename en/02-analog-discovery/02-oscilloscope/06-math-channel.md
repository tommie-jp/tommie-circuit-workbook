---
book: analog-discovery
chapter: 2
id: 2-6
title: Math channel — difference, product (instantaneous power) and integral
tier: 50
source: 自作
board: BB
ja: 17a35361fd7e98dbaa06ce6b8d01c31bf8ab5adf
---

# 2-6 Math channel — difference, product (instantaneous power) and integral

The Scope **Math channel** shows a waveform computed from two inputs as one new
trace. Using CH1 (the source voltage) and CH2 (across 1 Ω (ohm) = the current),
try three operations: difference, product and integral.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/06-math-channel.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Measuring the voltage and the current
parts:
  M1: voltmeter 1,1 1,3 l=$\mathrm{CH1}$
  W1: sine 3,1 3,3 1
  R1: resistor 3,1 6,1 100
  Rs: resistor 6,1 6,3 1
  M2: voltmeter 8,1 8,3 l=$\mathrm{CH2}$
  G1: ground 3,3
wires:
  - 1,1 -- 3,1
  - 6,1 -- 8,1
  - 1,3 -- 3,3 -- 6,3 -- 8,3
```

</details>

W1 (1 kHz, amplitude 1 V) → R1 (100 Ω) → Rs (1 Ω) → GND. CH1 is the W1 output
itself, CH2 is across Rs (= the current expressed as a value in mV).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/breadboard/06-math-channel.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Measuring voltage and current on the breadboard
board: half
parts:
  R1: resistor c7 c10 100
  Rs: resistor d10 d15 1R
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [1+, W1, 2+, 1-, GND, 2-]
wires:
  - AD.W1 -- b7 yellow
  - AD.GND -- b15 black
  - AD.1+ -- a7 orange
  - AD.1- -- a15 black
  - AD.2+ -- b10 blue
  - AD.2- -- c15 black
```

</details>

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Sine, 1 kHz, amplitude 1 V |
| Scope (CH1, CH2) | DC. Narrow the CH2 Range to about ±20 mV |
| Math 1 | `CH1 − CH2` (the voltage across R1 alone) |
| Math 2 | `CH1 × CH2` (instantaneous power. CH2 is across 1 Ω, so its number is the same as the current in A) |
| Math 3 | `∫ CH2 dt` (charge. The integration interval is the full display width of the graph) |

CH2 swings only 9.9 mV, so narrow it to 5 mV/div (a different scale from CH1).
Math is the instantaneous power CH1 × CH2 (with 1 Ω, the number in V² is the power in W).
CH1 and CH2 have different scales, so on the screen they lie exactly on top of each other (the current is in phase with the voltage).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/06-math-channel.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Power (Math) swings at 2f, average 4.95 mW, not 0
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
ch2: {wave: ch1 | gain 0.0099, range: 5mV/div}
math: {expr: ch1 * ch2, unit: W, range: 2mW/div, position: -3div}
measure: [vmax, avg]
```

</details>

## Values to check

| Item | Expected value (calculated) | Calculation |
| --- | --- | --- |
| Peak current | 9.90 mA | 1 V ÷ (100 Ω + 1 Ω) |
| CH2 peak | 9.90 mV | 9.90 mA × 1 Ω |
| Math 1 (CH1−CH2) peak | about 0.990 V | across R1 (100 Ω) alone. It looks almost the same as CH1, but smaller by the CH2 part (about 1%) |
| Math 2 (CH1×CH2) average | about 4.95 mW | I<sub>rms</sub>² × (R1 + Rs) = (9.90 mA / √2)² × 101 Ω |
| Math 3 (∫CH2 dt) over one period | comes back almost to 0 C | the net charge moved in one AC period is 0 (because the average current is 0). Contrast this with **the average power, which is not 0** |

## Verification with LTspice (not applicable)

Checked by AC arithmetic on an ideal generator and resistors. The peak current is 1 V / (100 + 1) Ω = 9.90 mA, the CH2 peak is 9.90 mV and the voltage across R1 is 100 Ω × 9.90 mA = 0.990 V. The average of the instantaneous power CH1 × CH2 is (9.90 mA / √2)² × 101 Ω = 4.95 mW (= 1 V² / 2 / 101 Ω). These agree with the values in the text.

## Sources

Original work.

See also: [WaveForms Oscilloscope (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope), [Integrator circuit (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/積分回路)
