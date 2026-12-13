---
book: analog-discovery
chapter: 2
id: 2-2
title: Measurements — Vpp, RMS, frequency and duty cycle
tier: 50
source: 自作
board: BB
ja: 439562818fe389f7cfaa1c9a1d32e32c1618c966
---

# 2-2 Measurements — Vpp, RMS, frequency and duty cycle

Use the Scope **Measurements** (automatic measurements). Make one square wave with a 30% duty cycle
and read Vpp, Vmax, Vmin, average, RMS, frequency and duty cycle at once.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/02-measurements.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Square wave with a 30% duty cycle
parts:
  W1: square 1,1 1,3 1.65
  R1: resistor 3,1 3,3 1k
  M1: voltmeter 5,1 5,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 1,3 -- 3,3 -- 5,3
```

</details>

W1 is a square wave with an amplitude of 1.65 V, an offset of 1.65 V (0–3.3 V) and a duty cycle of 30%.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/breadboard/02-measurements.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Measuring a square wave on the breadboard
board: half
parts:
  R1: resistor c5 c10 1k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [1+, W1, 1-, GND]
wires:
  - AD.W1 -- b5 yellow
  - AD.GND -- b10 black
  - AD.1+ -- a5 orange
  - AD.1- -- a10 black
```

</details>

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Square, 1 kHz, amplitude 1.65 V, offset 1.65 V, duty cycle 30% |
| Scope (CH1) | DC, add Vpp, Vmax, Vmin, Average, RMS, Frequency and Duty Cycle to Measurements |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/02-measurements.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 30 % duty square, Average 0.99 V, RMS 1.81 V
time: 200us/div
trigger: ch1 rising 1.65V
ch1: {wave: square 1kHz 1.65V offset 1.65V duty 30%, range: 500mV/div, position: -3div}
measure: [vmax, avg, rms, duty]
```

</details>

## Values to check

| Measurement | Expected value (calculated) | Calculation |
| --- | --- | --- |
| Vmax | 3.30 V | offset + amplitude |
| Vmin | 0.00 V | offset − amplitude |
| Vpp | 3.30 V | Vmax − Vmin |
| Average | 0.99 V | duty cycle 30% × 3.3 V |
| RMS | 1.81 V | √0.3 × 3.3 V (the RMS of a two-level signal is √duty cycle × High) |
| Frequency | 1.000 kHz | as set on the Wavegen |
| Duty Cycle | 30.0 % | as set on the Wavegen |

Check that Average and RMS come out quite different from Vpp and Vmax.
Unlike a sine wave, the duty cycle of a square wave sets both Average and RMS.

## Verification with LTspice (not applicable)

Checked by arithmetic on the statistics of the square wave. At 0–3.3 V and a 30 % duty cycle: Vmax 3.30 V, Vmin 0 V, Vpp 3.30 V, average 0.3 × 3.3 = 0.99 V, RMS √0.3 × 3.3 = 0.548 × 3.3 = 1.81 V. These agree with the values in the text.

## Sources

Original work.

See also: [WaveForms Oscilloscope (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope), [Oscilloscope (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/オシロスコープ), [Duty cycle (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/デューティ比)
