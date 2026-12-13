---
book: analog-discovery
chapter: 3
id: 3-16
title: Moving the bias point with the DC offset (transistor operating point)
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 0a7a1f0659a75ac5d0fa812042ba7a431d452b05
---

# 3-16 Moving the bias point with the DC offset (transistor operating point)

In a common-emitter amplifier, the DC applied to the base (the bias) sets the **operating point**. Usually a resistor voltage divider makes the bias;
here there is no bias resistor: the Wavegen **Offset** is the bias itself, and the **Amplitude** is the small input signal.
Move the operating point with the single Offset knob, and check on the Scope the three behaviors of the output sine: clipped at the top (cutoff), amplified cleanly (active) and clipped at the bottom (saturation).
Finally, compare them with the DC characteristic (transfer characteristic) taken by sweeping the Offset over 0–3 V.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/circuit/16-dc-offset-bias-point.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 The W1 Offset is the base bias itself
parts:
  V1: sine 1,4 1,6 l=$\mathrm{W1}$
  M1: voltmeter 3,4 3,6 l=$\mathrm{CH1}$
  RB: resistor 3,4 5,4 1k
  Q1: npn 6,4 2SC1815
  VCC: vcc 6,1 5V
  RC: resistor 6,1 6,3 2.2k
  RE: resistor 6,5 6,7 1k
  M2: voltmeter 8,3 8,7 l=$\mathrm{CH2}$
  G1: ground 1,7
wires:
  - 1,4 -- 3,4
  - 5,4 -- Q1.B
  - 6,3 -- Q1.C
  - Q1.E -- 6,5
  - 6,3 -- 8,3
  - 1,6 -- 1,7 -- 3,7 -- 6,7 -- 8,7
  - 3,6 -- 3,7
```

</details>

- V1 (W1) is the sum of the Offset (DC) and a 1 kHz sine of Amplitude 0.3 V. RB (1 kΩ) is a guard that limits the base current flowing from W1; almost no voltage drops across it
- RE (1 kΩ) is the emitter resistor. The collector current is I<sub>C</sub> ≈ (V<sub>offset</sub> − 0.63 V) / RE and hardly depends on h<sub>FE</sub>
- The +5 V that RC (2.2 kΩ) connects to is V+ of the AD3 Supplies. The gain is −RC / RE ≈ −2.2 (inverting)
- CH1 is W1, CH2 is the collector

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/breadboard/16-dc-offset-bias-point.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 2SC1815 and three resistors on the top block
board: half
parts:
  RB: resistor c5 c10 1k
  Q1: transistor e12 e11 e10 2SC1815 cap=below
  RC: resistor a7 a11 2.2k cap=above
  RE: resistor d12 d16 1k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 1-, 2-, W1, 1+, 2+, V+]
wires:
  - AD.GND -- -t2 black
  - AD.1- -- -t3 black
  - AD.2- -- -t4 black
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange
  - AD.2+ -- b11 blue
  - b7 -- +t7 red
  - b16 -- -t16 black
  - AD.V+ -- +t20 red
```

</details>

- Insert Q1 (2SC1815) into columns 10, 11 and 12 of row e with the flat face toward the back (row a side). From the left, B, C, E (the mirror of E, C, B as seen from the front)
- RB goes from column 5 (W1) to column 10 (B). RC goes from column 11 (C) to column 7, and column 7 to the + rail. RE goes from column 12 (E) to column 16, and column 16 to the − rail
- W1 (yellow) and 1+ (orange) are in column 5, 2+ (blue) in column 11 at the collector. V+ (red) is in column 20 of the + rail

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| Q1 | NPN transistor | 2SC1815 (GR or Y) |
| RC | Resistor (collector) | 2.2 kΩ |
| RE | Resistor (emitter) | 1 kΩ |
| RB | Resistor (base series) | 1 kΩ |
| — | Power supply | 5 V (V+ of the AD3 Supplies. Current up to 1.5 mA) |
| — | Instrument | Analog Discovery 3 (W1, Scope CH1 and CH2) |

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ 5 V on |
| Wavegen | W1: Sine 1 kHz, Amplitude 0.3 V, **Offset 0.8 V → 1.4 V → 2.0 V** |
| Scope | CH1 and CH2 both DC coupling, Range 500 mV/div, position −4 div (0–4 V fits on the screen). Time 200 µs/div, trigger CH1 rising edge (level at the Offset value). Maximum, Minimum and Average in Measure |

When the Offset exceeds 1.25 V, the W1 output leaves the ±1.25 V range and switches to the ±5 V range (resolution 665 µV) (specification).
That is fine enough for an amplitude of 0.3 V. The W1 current is only the base current through RB, a few µA.

At Offset 1.4 V, CH2 swings opposite to CH1 at 2.1 times (Fig. 3).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/scope/16-dc-offset-bias-point-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Offset 1.4 V — CH2 inverted, 1.26 Vpp about 3.32 V
time: 200us/div
trigger: ch1 rising 1.4V
ch1: {wave: sine 1kHz 0.3V offset 1.4V, range: 500mV/div, position: -4div}
ch2: {wave: = 3.321V - 2.105 * (ch1 - 1.4V), range: 500mV/div, position: -4div}
measure: [vmax, vmin, avg]
```

</details>

At Offset 2.0 V, Q1 saturates at the input peak (2.3 V) and the CH2 trough flattens at 1.67 V (Fig. 4).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/scope/16-dc-offset-bias-point-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 Offset 2.0 V — saturation clips CH2 at 1.67 V
time: 200us/div
trigger: ch1 rising 2V
ch1: {wave: sine 1kHz 0.3V offset 2V, range: 500mV/div, position: -4div}
ch2: {wave: "= max(1.667V, 2.046V - 2.137 * (ch1 - 2V))", range: 500mV/div, position: -4div}
measure: [vmax, vmin, avg]
```

</details>

## Values to check

LTspice values (an approximate model of the 2SC1815, h<sub>FE</sub> assumed 250). The CH2 Average is almost equal to the collector voltage at the operating point.

| Offset | V<sub>C</sub> at the operating point (DC) | CH2 Max / Min | CH2 Vpp | Behavior |
| --- | --- | --- | --- | --- |
| 0.8 V | 4.55 V (I<sub>C</sub> 0.2 mA) | 4.99 V / 3.95 V | 1.04 V | Q1 turns off at the input trough (0.5 V) and the CH2 peak flattens at 5 V (cutoff) |
| 1.4 V | 3.32 V (I<sub>C</sub> 0.76 mA) | 3.95 V / 2.69 V | 1.26 V | 2.1 times without clipping at either end (active) |
| 2.0 V | 2.05 V (I<sub>C</sub> 1.34 mA) | 2.68 V / 1.66 V | 1.02 V | saturates at the input peak (2.3 V) and the CH2 trough flattens (saturation) |

Change the Offset over 0–3 V in steps of 0.1 V, set the Amplitude to 0 and read the CH2 Average: this draws the DC transfer characteristic (Fig. 5).
You can do the same with the Wavegen DC function (3-1).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/graph/16-dc-offset-bias-point.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 5 Collector vs W1 DC — only 0.6–2.1 V amplifies
x: W1 DC V 0..3
y: Collector voltage V 0..5.5
lines:
  Collector V:
    - 0.0 5.000
    - 0.1 5.000
    - 0.2 5.000
    - 0.3 5.000
    - 0.4 5.000
    - 0.5 4.990
    - 0.6 4.903
    - 0.7 4.740
    - 0.8 4.553
    - 0.9 4.356
    - 1.0 4.153
    - 1.1 3.948
    - 1.2 3.740
    - 1.3 3.531
    - 1.4 3.321
    - 1.5 3.110
    - 1.6 2.898
    - 1.7 2.686
    - 1.8 2.473
    - 1.9 2.260
    - 2.0 2.046
    - 2.1 1.832
    - 2.2 1.669
    - 2.3 1.674
    - 2.4 1.701
    - 2.5 1.733
    - 2.6 1.768
    - 2.7 1.804
    - 2.8 1.840
    - 2.9 1.877
    - 3.0 1.915
notes:
  - mark 0.8
  - mark 1.4
  - mark 2.0
```

</details>

What this shows:

- **Put the operating point in the middle of the slope (1.4 V), and there is equal room to swing up and down**. Below 0.6 V is cutoff with V<sub>C</sub> = 5 V;
  above about 2.1 V is saturation, and V<sub>C</sub> does not fall below the emitter voltage (about 1.6 V)
- The slope is −2.1. It is a little smaller than RC / RE = 2.2 because the internal emitter resistance (about 26 mV / I<sub>C</sub> = 34 Ω) and RB / h<sub>FE</sub> add to RE
- Raising the amplitude from 0.3 V to 0.6 V makes both sides start to clip even at the 1.4 V operating point. The operating point and the amplitude together set the "range without clipping"
- In a real amplifier a resistor voltage divider plays the role of this Offset, and the signal is added through a coupling capacitor. Making both with one Wavegen is handy
  as a tool for finding "where it is good to put" the bias before deciding it

## Verification with LTspice

Run with `sim/16-dc-offset-bias-point.cir` (transient analysis, Offset 0.8, 1.4 and 2.0 V with amplitude 0 and 0.3 V) and `sim/16-dc-offset-bias-point-dc.cir` (DC sweep).
The 2SC1815 is the same approximate model as in other exercises, not a measurement. The numbers in the table are the LTspice values themselves, and CH2 in Figs. 3 and 4 is a piecewise-linear approximation fitted to those values.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Operating point and swing at Offset 1.4 V | 3.32 V, 1.26 Vpp | 3.321 V, 1.257 Vpp | Match |
| Peak at Offset 0.8 V (cutoff) | 4.99 V | 4.990 V | Match |
| Trough at Offset 2.0 V (saturation) | 1.66 V | 1.664 V | Match |
| Start of saturation (V<sub>CE</sub> = 0.3 V) | about 2.1 V | 2.13 V | Match |
| Largest V+ current | 1.5 mA | 1.52 mA | Match (far below the rough guide of 200 mA for the Supplies on USB power) |

</details>

## Sources

Original work. Instrument names and operation from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Wavegen and Supplies sections); output ranges from
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf).
See also: [Biasing (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/バイアス_(電子工学))
