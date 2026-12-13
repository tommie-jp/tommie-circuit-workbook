---
book: analog-discovery
chapter: 9
id: 9-7
title: Measuring hFE
tier: 200
source: 自作 (計器の操作は Digilent の Using the Oscilloscope)
board: BB
ja: b6547682ae480b7f1f361b0c7975da2fd1401e99
---

# 9-7 Measuring hFE

Measure the DC current gain of a transistor, hFE = I<sub>c</sub> / I<sub>b</sub>, with the **differential inputs of
the AD3 Scope**. The two channels read the voltages across the base resistor Rb and the collector resistor Rc at the
same time, and Ohm's law turns them into currents. Swinging W1 slowly with a triangle wave gives the hFE over an
I<sub>b</sub> range of 3–43 µA (microamperes) in one pass. Where the Ic–Vce curves of 9-6 showed hFE as "the height
of the flat part", here Math puts the ratio itself on the screen.

The other aim is to check with numbers that **the input resistance of the instrument mixes into the current being
measured**. Each pin of the AD3 Scope input is about 1 MΩ (ohms) to GND, and about 0.65 µA escapes through 1− on the
base. Where I<sub>b</sub> is a few µA, this becomes an error of nearly 20 %.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/circuit/07-hfe.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Ib and Ic from the voltages across Rb and Rc
parts:
  AD:
    type: device
    at: 1,2
    turn: mirror
    label: Analog Discovery
    pins: [2+, V+, 2-, 1-, 1+, W1, GND]
  Rc: resistor 15,3.25 15,4.5 220
  Rb: resistor 7,5.5 10,5.5 100k
  Q1: npn 13,5.5 2SC1815
  G1: ground 14,7
  G2: ground 4,7
wires:
  - AD.2+ -| 16,3.25
  - 16,3.25 -- 15,3.25
  - AD.V+ -| 15,3.25
  - AD.2- -| 14,4.5
  - 14,4.5 -- 15,4.5
  - Q1.C -| 15,4.5
  - AD.1- -| 11,5.5
  - 10,5.5 -- 11,5.5
  - 11,5.5 -- Q1.B
  - AD.1+ -| 7,5.5
  - AD.W1 -| 6,5.5
  - 6,5.5 -- 7,5.5
  - Q1.E -| 14,7
  - AD.GND -| 4,7
```

</details>

- W1 → Rb (100 kΩ) → base. CH1 (1+, 1−) sits differentially across Rb and reads V<sub>Rb</sub> = I<sub>b</sub> × 100 kΩ
- V+ (5 V) → Rc (220 Ω) → collector. CH2 (2+, 2−) is across Rc: V<sub>Rc</sub> = I<sub>c</sub> × 220 Ω
- The emitter is on GND. hFE = (V<sub>Rc</sub> / 220 Ω) / (V<sub>Rb</sub> / 100 kΩ) = 454.5 × V<sub>Rc</sub> / V<sub>Rb</sub>

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/breadboard/07-hfe.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery
board: half
parts:
  Rb: resistor c14 c20 100k
  Rc: resistor d26 d21 220
  Q1: transistor g20(B) g21(C) g22(E) 2SC1815
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, W1, 1+, 1-, 2-, 2+]
wires:
  - AD.V+ -- +t8 red
  - AD.GND -- -t9 black
  - AD.W1 -- a14 yellow [h-10]
  - AD.1+ -- b14 orange [h10]
  - AD.1- -- a20 white
  - AD.2- -- a21 purple
  - AD.2+ -- +t24 gray
  - a26 -- +t26 red
  - e20 -- f20 orange
  - e21 -- f21 purple
  - j22 -- -b22 black
  - -t28 -- -b28 black
```

</details>

- The real pin order of Q1 is E, C, B looking at the flat face. To insert it as in the figure, B, C, E from the left (g20 to g22), turn the flat face to the back (toward rows a–e) (the same as 9-1)
- Rb (c14 to c20) and Rc (d21 to d26) sit in the upper block, and short wires across the gap carry the base (column 20) and the collector (column 21) to Q1
- CH1 goes into column 14 (1+), the same as W1, and column 20 of the base (1−, white). 2+ of CH2 (gray) is on the + rail, 2− (purple) on column 21 of the collector
- The top and bottom − rails are joined at column 28. The emitter goes to the bottom − rail through `j22 -- -b22`

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, turn on Master Enable |
| Wavegen | W1: Triangle, 10 Hz, Offset 3 V, Amplitude 2 V (back and forth over 1–5 V) |
| Scope | Both CH1 and CH2 left at the 1 MΩ input. CH1 1 V/div, CH2 500 mV/div, 20 ms/div. Trigger on the rising edge of CH1 |
| Scope Math | `C2 / C1 * 454.5` (apparent hFE). The syntax of Math expressions differs between WaveForms versions, so follow the examples in the expression field (rough guide) |

W1 starts from 1 V because the Math division misbehaves when V<sub>Rb</sub> is close to 0 V (division by zero).
10 Hz is slow enough that the temperature of the transistor hardly changes, and one screen sweeps a base current of
3–43 µA.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/scope/07-hfe.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CH2 tracks CH1, Math (hFE) dips at low Ib (calc.)
time: 20ms/div
trigger: ch1 rising 2.35V
ch1: {wave: triangle 10Hz 2V offset 2.35V, range: 1V/div, position: -2.35div}
ch2: {wave: ch1 | gain 0.44 | offset -28.6mV, range: 500mV/div, position: -2div}
math: {expr: ch2 / ch1 * 454.5, unit: 1, range: 10/div, position: -18div}
measure: [vmax, vmin, avg]
```

</details>

Fig. 3 shows calculated values with V<sub>BE</sub> held at 0.65 V and a true hFE of 200. CH1 is a triangle wave of
0.35–4.35 V, CH2 0.13–1.89 V. Math comes out at 163–197, not the true 200. The difference arises because the
0.65 µA escaping from the base into the 1 MΩ of 1− is included in the current through Rb but does not enter the base.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| Rb | Resistor (1/4 W) | 100 kΩ (sets I<sub>b</sub> and turns the current into a voltage) |
| Rc | Resistor (1/4 W) | 220 Ω (turns I<sub>c</sub> into a voltage; 16 mW at the maximum 8.6 mA) |
| Q1 | NPN transistor | 2SC1815 |
| — | Power supply | V+ of the Analog Discovery (5 V). 43 mW at the maximum 8.6 mA |

## Values to check

Calculated values, assuming V<sub>BE</sub> = 0.65 V, a true hFE of 200 and a Scope input resistance of 1 MΩ.

| W1 | V<sub>Rb</sub> (CH1) | Apparent I<sub>b</sub> = V<sub>Rb</sub> / Rb | True I<sub>b</sub> (minus 0.65 µA) | I<sub>c</sub> | V<sub>Rc</sub> (CH2) | Apparent hFE (Math) |
| --- | --- | --- | --- | --- | --- | --- |
| 1 V | 0.35 V | 3.50 µA | 2.85 µA | 0.57 mA | 0.13 V | 163 |
| 3 V | 2.35 V | 23.5 µA | 22.9 µA | 4.57 mA | 1.01 V | 194 |
| 5 V | 4.35 V | 43.5 µA | 42.9 µA | 8.57 mA | 1.89 V | 197 |

- **To get the true hFE, add back the leak through 1−**: I<sub>b</sub> = V<sub>Rb</sub> / Rb − V<sub>B</sub> / 1 MΩ.
  V<sub>B</sub> (the base voltage) is the W1 voltage minus CH1. With Math set to `C2 / (C1 - 0.065) * 454.5`
  (0.065 V = 0.65 µA × 100 kΩ), the line on the screen becomes nearly flat at 200
- About V<sub>c</sub> / 1 MΩ ≈ 3 µA also escapes through 2− (the collector), but that is 0.5 % or less of the
  0.6–9 mA of I<sub>c</sub> and does not matter
- The 2SC1815 is sold sorted by hFE into O (70–140), Y (120–240), GR (200–400) and BL (350–700) (rough guide; the
  manufacturer's classification). Compare the rank on the bag you bought with the measured value. Even a GR part at
  400 raises V<sub>Rc</sub> only to 3.8 V, leaving V<sub>ce</sub> at 1.2 V, still not saturated (the reason Rc is
  220 Ω)
- On a real part, hFE falls where I<sub>c</sub> is below 0.1 mA and above 50 mA. The range of this exercise
  (0.6–9 mA) falls on the flat part

## Verification with LTspice

`sim/07-hfe.cir` solves Fig. 1 in DC (W1 swept over 1–5 V, the 1 MΩ of 1− attached to the base).
Q1 uses the same 2SC1815 model as 9-6 (BF 200, VAF 100 V, IKF 0.15 A). **It is an assumption, not a measured value**.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| V<sub>Rb</sub> (W1 = 1, around 3, 5 V) | 0.35, 2.35, 4.35 V | 0.374 V (1 V), 1.34 V (2 V), 4.30 V (5 V) | Agrees (the model's V<sub>BE</sub> is 0.63–0.70 V) |
| I<sub>c</sub> (W1 = 1, 5 V) | 0.57, 8.57 mA | 0.647, 8.22 mA | Agrees |
| Apparent hFE (W1 = 1 V) | 163 | 173 | Both read below the true value because of the 1 MΩ leak |
| Apparent hFE (W1 = 5 V) | 197 | 191 | Agrees |
| True hFE (I<sub>c</sub>/I<sub>b</sub>, 1 V, 2 V, 5 V) | 200 | 207, 204, 194 | Agrees (higher at the low end by the Early effect, lower at 8 mA by IKF) |
| V<sub>ce</sub> at W1 = 5 V | 3.1 V (5 V − 1.89 V) | 3.19 V | Agrees. Not saturated |

</details>

## Sources

Original work. Instrument names and operation follow Digilent's
[Using the Oscilloscope](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope).
Reference: [Bipolar transistor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/バイポーラトランジスタ)
