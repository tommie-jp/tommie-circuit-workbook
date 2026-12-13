---
book: analog-discovery
chapter: 1
id: 1-11
title: Tracking of Supplies (± symmetric)
tier: 200
source: 自作 (トラッキングは Digilent の Analog Discovery 3 の公式資料)
board: BB
device: AD3
ja: f7dc22205f892b3424bafee1682c95c283521411
---

# 1-11 Tracking of Supplies (± symmetric)

Many circuits, such as the dual supply of an op amp, want +V and −V of **the same magnitude**. Supplies of the
Analog Discovery 3 (AD3) has **Tracking**: turned on, V− follows V+ with the same magnitude and the opposite sign
(set V+ to 3 V and V− becomes −3 V). Typing the two values separately risks changing only one and breaking the symmetry.

In this exercise two resistors of the same value are connected between V+ and V−, and the symmetry is checked by **whether the
middle point stays at 0 V**. The middle voltage is (V+ + V−) ÷ 2, so half of any asymmetry appears there directly.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/circuit/11-supplies-tracking.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Two 1 kΩ between V+ and V-, middle read by CH2
parts:
  VP: vcc 3,1 5V
  R1: resistor 3,1 3,3 1k
  R2: resistor 3,3 3,5 1k
  VN: vee 3,5 5V
  M1: voltmeter 1,1 1,3 l=$\mathrm{CH1}$
  G1: ground 1,3
  M2: voltmeter 5,3 5,5 l=$\mathrm{CH2}$
  G2: ground 5,5
wires:
  - 1,1 -- 3,1
  - 3,3 -- 5,3
```

</details>

- VP is V+ of the AD3 (the figure shows the +5 V step), VN is V− (−5 V). With Tracking on, VN follows VP
- CH1 reads V+, CH2 reads the middle of R1 and R2. With R1 = R2 the middle is (V+ + V−) ÷ 2

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/breadboard/11-supplies-tracking.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 V+ on the red rail, V- straight to column 16 in blue
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND, 1+, 1-, 2-, 2+, V-]
  R1: resistor c8 c12 1k
  R2: resistor d12 d16 1k
wires:
  - AD.V+ -- +t2 red
  - AD.GND -- -t3 black
  - a8 -- +t8 red
  - AD.1+ -- +t5 yellow
  - AD.1- -- -t6 black
  - AD.2- -- -t10 black
  - AD.2+ -- a12 green
  - AD.V- -- a16 blue
```

</details>

- −5 V is not put on the red rail (as in 1-1). Plug the blue V− wire straight into column 16
- 1+ of CH1 goes to the + rail (V+), 2+ of CH2 to column 12 in the middle. 1− and 2− go to the GND rail
- The current in the resistors at ±5 V is 10 V ÷ 2 kΩ (kilohm) = 5 mA, 25 mW per resistor

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | **Turn Tracking on**. Raise V+ through 1 V → 2 V → 3 V → 4 V → 5 V (V− follows at −1 to −5 V). Master Enable |
| Voltmeter | CH1 and CH2 both DC |
| For comparison | Turn Tracking off, keep V− fixed at −5 V, and raise only V+ in the same order |

No oscilloscope figure is given. Only DC voltages are watched, and they do not change with time, so the voltmeter readings are enough.

On a version of AD2 Supplies without this function, type V+ and V− once each with the same magnitude. The step of checking afterward that CH2 is near 0 V is the same.

## Parts

| Symbol | Part | Value, type | Note |
| --- | --- | --- | --- |
| R1, R2 | Metal film resistor | 1 kΩ, ±1 %, 1/4 W | Use ones with a small tolerance (see "the resistor mismatch" below). 25 mW is below 125 mW, half the rating |

## Values to check

| V+ setting | With Tracking: V− | With Tracking: CH2 | Without Tracking (V− fixed at −5 V): CH2 |
| --- | --- | --- | --- |
| 1 V | −1 V | 0 V | −2.0 V |
| 2 V | −2 V | 0 V | −1.5 V |
| 3 V | −3 V | 0 V | −1.0 V |
| 4 V | −4 V | 0 V | −0.5 V |
| 5 V | −5 V | 0 V | 0 V |

- With Tracking, CH2 stays near 0 V wherever V+ is moved. Without Tracking it moves by (V+ − 5 V) ÷ 2
- Twice the departure of CH2 from 0 V is the difference between the magnitudes of V+ and V−. The readback resolution of Supplies is 8 mV, so
  a difference of a few mV is hard to see in the readback (CH2 resolves 0.336 mV steps on a low range)
- **The resistor mismatch**: if R1 and R2 are off by ±1 %, the middle moves by up to (V+ − V−) × 2 % ÷ 4 = ±50 mV (at ±5 V).
  If CH2 is off by a few tens of mV, swap R1 and R2 and measure again. If the sign reverses, it is the resistor mismatch; if it does not change, it is the supply mismatch

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/graph/11-supplies-tracking.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 3 CH2 — 0 V tracked, −2.0 V to 0 V with V− fixed
x: V+ setting V 1..5
y: CH2 voltage V -2.5..0.5
lines:
  With Tracking V: 0*x
  V− fixed at −5 V V: (x-5)/2
notes:
  - mark 1
  - mark 3
  - mark 5
```

</details>

## Verification with LTspice (not applicable)

A divider of two resistors, checked by arithmetic. The middle is V− + (V+ − V−) × R2 / (R1 + R2) = (V+ + V−) / 2 (R1 = R2).
With Tracking, V− = −V+, giving 0 V. With V− fixed at −5 V: (1 − 5) / 2 = −2.0 V, (3 − 5) / 2 = −1.0 V, and 0 V at 5 V.
The current is 10 V / 2 kΩ = 5 mA, and the power in one resistor is 5 V × 5 mA = 25 mW. With R1 = 1.01 kΩ and R2 = 0.99 kΩ the middle is
−5 + 10 × 0.99 / 2.00 = −0.05 V, which agrees with the ±50 mV in the text.

## Sources

Original work. Tracking (the function that moves the two supplies as a pair), the Supplies voltage ranges and the 8 mV readback resolution are from Digilent's
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
(the Programmable Power Supply section and its footnotes) and the
[Analog Discovery 3 Reference Manual](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf)
(the Power Supplies section). Whether Tracking can be used on the AD2 depends on the WaveForms version and has not been checked.
