---
book: analog-discovery
chapter: 3
id: 3-5
title: The drop with 50 Ω on the output — output impedance
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: cac5bf1594c2408c1c7912cf4f0558a9ea565c07
---

# 3-5 The drop with 50 Ω on the output — output impedance

Most bench (stand-alone) function generators have an **output impedance of 50 Ω**.
Connect a 50 Ω load and the voltage divider halves the voltage exactly (−6.02 dB):
with that kind of generator, everyone takes this for granted.

W1 of the Wavegen in the Analog Discovery 3 (AD3) is **different**. Its specified output impedance is
**0 Ω** (direct to the header, with the note "not precisely controlled"), and it behaves almost as
an ideal voltage source. Connect 50 Ω and the voltage hardly drops — instead,
push the **current** too hard and the tops of the waveform flatten. The AD3 can put out at most
**30 mA** without distortion (up to 40 mA before the hardware cutoff). This experiment measures both.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/circuit/05-output-impedance.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Measuring the output impedance
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  S1: switch 5,1 7,1
  RL: resistor 7,1 9,1 50
  G1: ground 1,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 1,3 -- 3,3 -- 9,3
  - 9,1 -- 9,3
```

</details>

- With S1 open, CH1 reads the open-circuit voltage as it is (the input resistance of CH1 itself is
  1 MΩ or more and can be ignored)
- Close S1 and R<sub>L</sub> = 50 Ω sits between the W1 output and GND. For a bench
  generator this load halves the voltage; this experiment measures what it does to W1
- 50 Ω is not in E24, so make it from **two 100 Ω resistors in parallel** (RL1 and RL2 in Fig. 2)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/breadboard/05-output-impedance.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery 3
board: half
parts:
  S1: switch c5 c8
  RL1: resistor b8 b13 100
  RL2: resistor d8 d13 100
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 1+, W1, 1-]
wires:
  - AD.GND -- -t2 black
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange
  - AD.1- -- -t8 black
  - a13 -- -t13 black
```

</details>

Measure with S1 pulled out (open), then plug it in (shorted) and measure again. If you have no actual switch,
pulling and plugging a jumper wire is fine. Keep R<sub>L</sub> fixed at 50 Ω and
change only the amplitude.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, 1 kHz, Offset 0 V. **Raise Amplitude in the order 0.5 V → 1 V → 1.5 V → 2 V** |
| Scope | CH1: DC coupling, Range adjusted to the amplitude (0.5 V/div, for example). Besides Amplitude (0-peak) in Measure, **look at the shape of the tops of the waveform** |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/scope/05-output-impedance.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 1 kHz, open (CH1) vs 50 Ω (CH2), about 3 % apart
time: 500us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.5V, range: 200mV/div}
ch2: {wave: sine 1kHz 0.485V, range: 200mV/div}
measure: [vpp]
```

</details>

Fig. 3 overlays the values of the reading example (V<sub>open</sub> = 0.500 V, V<sub>L</sub> = 0.485 V) on the same scale.
Where a bench generator would drop to exactly half (0.25 V) with 50 Ω, W1 drops by only about 3 %.
The real values change with the unit and the wiring, so recalculate R<sub>o</sub> from your own readings.

## Values to check

### 1. Measure the output impedance R<sub>o</sub> (Amplitude 0.5 V)

Calculated values and a reading example. Solve **V<sub>L</sub> = V<sub>open</sub> × R<sub>L</sub> / (R<sub>L</sub> + R<sub>o</sub>)** for
R<sub>o</sub> and you get **R<sub>o</sub> = R<sub>L</sub> × (V<sub>open</sub> / V<sub>L</sub> − 1)**.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| CH1 open (S1 off) | almost 0.500 V (the amplitude as set) | the output stage is almost an ideal voltage source |
| CH1 with the 50 Ω load (S1 on) | only a little below 0.500 V (within a few % as a rough guide) | proof that R<sub>o</sub> is only a few ohms. Very different from the −6.02 dB of a bench generator |

**Reading example** (the real values change with the unit and the wiring, so this only shows how to calculate):
if you read V<sub>open</sub> = 0.500 V and V<sub>L</sub> = 0.485 V,
R<sub>o</sub> = 50 × (0.500 / 0.485 − 1) ≈ **1.5 Ω**. The R<sub>o</sub> measured here is
**a rough guide, not a datasheet specification** (it is the sum of the PTC resistance and the wiring resistance,
and it varies from unit to unit).

### 2. Current is the real limit (R<sub>L</sub> fixed at 50 Ω, raise the amplitude)

Calculated values. Load current (0-peak) ≈ Amplitude ÷ 50 Ω (R<sub>o</sub> is small, so the denominator stays
almost R<sub>L</sub>). The AD3 specification gives at most 30 mA of DC current without distortion
and 40 mA up to the hardware cutoff.

| Amplitude | Calculated load current (0-peak) | Waveform you should see |
| --- | --- | --- |
| 0.5 V | 10.0 mA (1/3 of 30 mA) | clean sine wave |
| 1.0 V | 20.0 mA (2/3 of 30 mA) | clean sine wave |
| 1.5 V | 30.0 mA (exactly the limit without distortion) | still within the specification. Whether the tops start to round depends on the unit (**not verified**) |
| 2.0 V | 40.0 mA (exactly the hardware cutoff value) | above 30 mA, so outside the specification. The tops should look flattened (how a cutoff looks is **not verified**) |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/graph/05-output-impedance.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Load current follows Amplitude, 30 mA limit at 1.5 V
x: Amplitude V 0..2.5
y: Load current mA 0..60
lines:
  50 Ω load mA: x/50*1000
notes:
  - level 30mA
  - level 40mA
  - text 0.55 32mA: no-distortion limit 30 mA
  - text 0.55 42mA: hardware cutoff 40 mA
  - mark 0.5
  - mark 1
  - mark 1.5
  - mark 2
```

</details>

What it shows:

- **What causes the drop is the current, not R<sub>o</sub>.** W1 is not "a voltage source that
  copes with a 50 Ω load"; it is really "an almost ideal voltage source that delivers up to 30 mA without distortion"
- **When the tops start to flatten, that is the current limit, not the voltage divider.** The output stage cannot
  supply the current it needs, and only the peaks go flat (clipping). **Do not leave it running
  for long with the tops flattened**
- The **Discovery BNC Adapter** has a **jumper that selects 50 Ω / 0 Ω** on the AWG output
  (0 Ω by default). Choose the 50 Ω side and a real 50 Ω goes in series,
  so it behaves like a bench generator: "half the voltage into a 50 Ω load"
  (this experiment is about the 0 Ω side). The AD3 manual also recommends the 50 Ω side when the edges
  ring with a large capacitive load

## Verification with LTspice (not applicable)

Checked by arithmetic on the divider and the current. R<sub>o</sub> = 50 × (0.500 / 0.485 − 1) = 1.55 Ω (the reading example), and the drop is (0.500 − 0.485) / 0.500 = 3 %. A bench generator (50 Ω) gives 50 / (50 + 50), half (−6.02 dB). The load current into 50 Ω is 10, 20, 30 and 40 mA at amplitudes of 0.5, 1.0, 1.5 and 2.0 V. These agree with the values in the text.

## Sources

Original work. Instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Wavegen section). The output impedance of W1 (0 Ω, not precisely controlled),
the DC current of 30 mA (the maximum without distortion) and 40 mA (up to the hardware cutoff), and the 0 Ω / 50 Ω selection
with the BNC adapter come from Digilent's
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
(the Wavegen section) and
[Reference Manual](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf)
(the Analog Output section). The part numbers of the output stage are not in the AD3 documents, so they are not given here.
