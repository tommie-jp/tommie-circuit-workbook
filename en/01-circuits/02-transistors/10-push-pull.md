---
book: circuits
chapter: 2
id: 2-10
title: Push-Pull (Class B) and Crossover Distortion
tier: 100
board: BB
source: 自作
ja: 42adb43398c33556b6b13219226b108728d29e4c
---

# 2-10 Push-Pull (Class B) and Crossover Distortion

A PNP transistor has the voltage and current directions reversed from an NPN transistor (2-1), and it conducts when the base is
about 0.7 V **lower** than the emitter. Stack an NPN and a PNP one above the other, connect the bases to a common input and the emitters to a
common output, and **the NPN passes current while the input is +, the PNP while it is −**, taking turns.
Because the two push and pull, it is called push-pull, and the way of using it in which each works for only half a cycle
is called class B. It is the basic form of an output stage that drives a heavy load such as a speaker with current in both directions.

In plain class B, with no DC voltage (bias) added to the bases, there is a **gap** of ±0.7 V around the point where the input crosses 0 V (the zero crossing)
in which neither transistor conducts. There the output waveform is cut flat.
This is **crossover distortion** (distortion means the shape of the output waveform differs from the input).
In this exercise you feed in a sine wave and look at the cut on the oscilloscope.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/circuit/10-push-pull.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Class B push-pull (W1 in, CH2 input, CH1 output)
parts:
  VCC: vcc 6,2 5V
  VEE: vee 6,8 5V
  W1: sine 2,5 2,7 l=$\mathrm{W1}$
  G0: ground 2,7
  M2: voltmeter 4,5 4,7 l=$\mathrm{CH2}$
  G2: ground 4,7
  Q1: npn 6,4
  Q2: pnp 6,6
  RL: resistor 8,5 8,7 100
  G1: ground 8,7
  M1: voltmeter 10,5 10,7 l=$\mathrm{CH1}$
  G3: ground 10,7
wires:
  - 6,2 -- Q1.C
  - 6,8 -- Q2.C
  - 2,5 -- 4,5 -- 5,5
  - 5,5 |- Q1.B
  - 5,5 |- Q2.B
  - Q1.E -- 6,5 -- Q2.E
  - 6,5 -- 8,5 -- 10,5
style:
  grid: on
  pitch: 1.2
```

</details>

The +5 V and −5 V in Fig. 1 are V+ and V− of the Analog Discovery (set them to ±5 V in the Supplies tool of WaveForms).
Connect the collector of `Q1` to +5 V and the collector of `Q2` to −5 V.
The bases of `Q1` and `Q2` are the common input (W1 and CH2), and the emitters are the common output (the top end of `RL`, CH1).

- When the input is **+3 V**: `Q1` (NPN) conducts, and the output = 3 − 0.7 = **+2.3 V**
  (current in `RL` = 100 Ω is 23 mA)
- When the input is **−3 V**: `Q2` (PNP) conducts, and the output = −3 + 0.7 = **−2.3 V**
  (the current flows the other way)
- While the input is between **−0.7 V and +0.7 V**: neither `Q1` nor `Q2` conducts (for both,
  |V<sub>BE</sub>| does not reach 0.7 V), and the output **sticks at 0 V**
  (calculated value). If the input waveform is a sine wave, the output goes flat only near the zero crossing.
  This is **crossover distortion**

Even if you raise the input amplitude, the gap of "about 1.4 V wide (±0.7 V)" near the zero crossing
does not change, so **the smaller the signal amplitude, the more the share of distortion stands out**.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/breadboard/10-push-pull.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Class B push-pull, W1 and CH2 in, CH1 out
# +5V on the top + rail, GND on the top − rail, −5V on the bottom − rail
board: half
parts:
  Q1: transistor c10(B) c11(C) c12(E) 2SC1815
  Q2: transistor h10(B) h11(C) h12(E) 2SA1015
  RL: resistor a12 -t12 100
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V-, V+, GND, 2-, 2+, W1, 1+, 1-]
wires:
  - AD.V- -- -b1 purple
  - AD.V+ -- +t2 red
  - AD.GND -- -t3 black
  - AD.2- -- -t5 black
  - AD.2+ -- a7 blue
  - AD.W1 -- a8 yellow
  - AD.1+ -- a15 orange
  - AD.1- -- -t16 black
  - e7 -- e8 blue
  - b8 -- b10 yellow
  - +t11 -- a11 red
  - e10 -- f10 yellow
  - e12 -- f12 orange
  - b12 -- b15 orange
  - j11 -- -b11 purple
```

</details>

In Fig. 2, `Q1` (NPN) goes in the upper half and `Q2` (PNP) in the lower half, and the bases (column 10) and
the emitters (column 12) are joined with short wires across the gap. Both the 2SC1815 and the 2SA1015 are E, C, B from the left looking at the flat face,
so insert both with the flat face toward the back (turned 180 degrees), making them B, C, E from the left.

- **Power**: V+ (red) of the AD to the top + rail (+5 V), GND (black) to the top − rail,
  and V− (purple) to the bottom − rail (−5 V). The bottom rail is only for −5 V and is not GND
- **Collector of Q1 (upper column 11)**: a red wire to the +5 V rail
- **Collector of Q2 (lower column 11)**: a purple wire to the bottom −5 V rail
- **Input (column 10)**: W1 (yellow) into `a8`, and `b8`–`b10` to the base. 2+ of CH2 (blue)
  into `a7`, passed on with `e7`–`e8`
- **Output (column 12)**: `RL` stands upright into the top − rail (GND). 1+ of CH1 (orange)
  into `a15`, passed on with `b12`–`b15`
- 2− and 1− (black) of the AD into the top − rail (GND)

## Viewing on the oscilloscope

Set W1 to a 100 Hz, 6 Vpp (±3 V) sine wave and overlay CH2 (input) and CH1 (output) at the same 1 V/div.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/scope/10-push-pull-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Input CH2, output CH1 sticks at 0V near zero
time: 2ms/div
trigger: ch2 rising 0V
ch2: {wave: sine 100Hz 6Vpp, range: 1V/div}
ch1: {wave: "= 3V * sin(2 * pi * 100Hz * t) - clip(3V * sin(2 * pi * 100Hz * t), -0.7V, 0.7V)", range: 1V/div}
measure: [vpp, vmax, vmin]
```

</details>

In Fig. 3 the peak of CH1 is +2.3 V and the trough −2.3 V (4.6 Vpp), 0.7 V lower than the input (6 Vpp) at both top and bottom.
While the input is between ±0.7 V, CH1 is flat at 0 V. This is crossover distortion.

If you lower W1 to 2 Vpp (±1 V), the width of the gap stays the same, so the share of distortion grows (Fig. 4).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/scope/10-push-pull-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 At 2 Vpp only ±0.3 V peaks remain at the output
time: 2ms/div
trigger: ch2 rising 0V
ch2: {wave: sine 100Hz 2Vpp, range: 500mV/div}
ch1: {wave: "= 1V * sin(2 * pi * 100Hz * t) - clip(1V * sin(2 * pi * 100Hz * t), -0.7V, 0.7V)", range: 500mV/div}
measure: [vpp, vmax, vmin]
```

</details>

CH1 gives only 0.6 Vpp (peak +0.3 V, trough −0.3 V), and close to half of each cycle sticks at 0 V.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| Q1 | NPN transistor | 2SC1815 |
| Q2 | PNP transistor | 2SA1015 |
| RL | Resistor (1/4 W, stands in for a speaker) | 100 Ω |
| — | Power supply | V+ (+5 V) and V− (−5 V) of the Analog Discovery |

## Values to check

Feed a sine wave (6 Vpp = ±3 V, 100 Hz) from W1 and overlay CH2 (input) and CH1 (output) (Fig. 3).

| Measure | Expected value (calculated value) | What it shows |
| --- | --- | --- |
| output at input +3 V (peak of CH1) | about +2.3 V | Q1 conducts. The output is 0.7 V lower than the input |
| output at input −3 V (trough of CH1) | about −2.3 V | Q2 conducts. The output is 0.7 V higher than the input (the same amount lower in magnitude) |
| amplitude of CH1 (input 6 Vpp) | about 4.6 Vpp | 0.7 V is shaved off at both top and bottom |
| output while the input is between −0.7 and +0.7 V | sticks at 0 V | crossover distortion itself |
| shape of the output waveform on the oscilloscope | a sine wave that is flat near the zero crossing | the distortion is visible. The current through RL is distorted in the same shape |
| CH1 with input 2 Vpp (Fig. 4) | about 0.6 Vpp (±0.3 V) | the smaller the amplitude, the larger the share of distortion |

## Verification with LTspice

Fig. 1 was run as a transient analysis with `sim/10-push-pull.cir`, reading the output for a 100 Hz sine wave with amplitudes of ±3 V and ±1 V.
Q1 is a substitute model of the 2SC1815 and Q2 of the 2SA1015 (the same IS, BF, VAF and IKF as `09-rf/sim/agc.cir`; Q2 is a PNP with the same values. It is an assumption made from rough guides, not a measurement).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| peak and trough of CH1 with input 6 Vpp | +2.3 V, −2.3 V | +2.25 V, −2.25 V | Match (V<sub>BE</sub> is 0.75 V at 23 mA) |
| amplitude of CH1 with input 6 Vpp | about 4.6 Vpp | 4.5 Vpp | Match |
| input range over which the output sticks at 0 V | ±0.7 V | ±0.67 V (input at which the output reaches 50 mV) | Match |
| CH1 with input 2 Vpp | about 0.6 Vpp (±0.3 V) | 0.66 Vpp (±0.33 V) | Match |

</details>

## Sources

Original work.

See also: [Push-pull (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/プッシュプル), [Crossover distortion (Wikipedia)](https://en.wikipedia.org/wiki/Crossover_distortion)
