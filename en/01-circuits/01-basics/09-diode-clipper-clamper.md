---
book: circuits
chapter: 1
id: 1-9
title: Diode Clipper and Clamper
tier: 100
board: BB
source: 自作
ja: 3e0cc38c20421271a92685a601a1148af87663ce
---

# 1-9 Diode Clipper and Clamper

As seen in 1-4, a diode passes current in only one direction (the forward direction). A silicon small-signal
diode (1N4148) keeps about 0.7 V across itself while current flows (the value that corresponds to V<sub>F</sub> of an LED).
These two properties alone are enough to **shape** an AC waveform. You build two circuits: a **clipper**, which cuts off part of the amplitude, and
a **clamper**, which shifts the whole waveform up or down. Clippers have been used as protection circuits that guard inputs, and
clampers for things such as setting the DC level of a television video signal.

## Schematic

Clipper (cuts the amplitude at about ±0.7 V).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/circuit/09-diode-clipper-clamper-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Diode clipper (W1 in, compare CH2 and CH1)
parts:
  W1: square 2,1 2,3 l=$\mathrm{W1}$
  G3: ground 2,3
  M2: voltmeter 4,1 4,3 l=$\mathrm{CH2}$
  G4: ground 4,3
  R1: resistor 4,1 6,1 1k
  D1: diode 7,1 7,3
  G1: ground 7,3
  D2: diode 9,3 9,1
  G2: ground 9,3
  OUT: port 11,1
  M1: voltmeter 13,1 13,3 l=$\mathrm{CH1}$
  G5: ground 13,3
wires:
  - 2,1 -- 4,1
  - 6,1 -- 7,1
  - 7,1 -- 9,1
  - 9,1 -- 11,1
  - 11,1 -- 13,1
style:
  grid: on
```

</details>

Clamper (shifts the whole waveform up).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/circuit/09-diode-clipper-clamper-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Diode clamper (W1 in, compare CH2 and CH1)
parts:
  W1: square 2,1 2,3 l=$\mathrm{W1}$
  G1: ground 2,3
  M2: voltmeter 4,1 4,3 l=$\mathrm{CH2}$
  G2: ground 4,3
  C1: capacitor 4,1 6,1 1u
  D3: diode 7,3 7,1
  G3: ground 7,3
  RL: resistor 9,1 9,3 100k
  G4: ground 9,3
  OUT: port 11,1
  M1: voltmeter 13,1 13,3 l=$\mathrm{CH1}$
  G5: ground 13,3
wires:
  - 2,1 -- 4,1
  - 6,1 -- 7,1
  - 7,1 -- 9,1
  - 9,1 -- 11,1
  - 11,1 -- 13,1
style:
  grid: on
```

</details>

## Wiring diagram

Feed a ±5 V, 1 kHz square wave from W1 of the Analog Discovery (AD), view the input on CH2 (2+) and
the output on CH1 (1+) (Fig. 3 and Fig. 4). 1−, 2− and GND go to the top − rail. No DC supply is needed.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/breadboard/09-diode-clipper-clamper-1.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 3 Clipper (W1, CH2 to input, CH1 to output)
board: half
parts:
  R1: resistor b3 b8 1k
  D1: diode a8 -t8 1N4148
  D2: diode -t11 a11 1N4148
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [2-, 2+, W1, GND, 1-, 1+]
wires:
  - AD.2- -- -t1 black
  - AD.2+ -- a2 orange
  - e2 -- e3 orange
  - AD.W1 -- a3 yellow
  - AD.GND -- -t5 black
  - e8 -- e11 blue
  - d11 -- d13 blue
  - AD.1- -- -t10 black
  - AD.1+ -- a13 blue
```

</details>

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/breadboard/09-diode-clipper-clamper-2.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 4 Clamper (W1, CH2 to input, CH1 to output)
board: half
parts:
  C1: capacitor b3 b8 1uF
  D3: diode -t8 a8 1N4148
  RL: resistor a12 -t12 100k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [2-, 2+, W1, GND, 1-, 1+]
wires:
  - AD.2- -- -t1 black
  - AD.2+ -- a2 orange
  - e2 -- e3 orange
  - AD.W1 -- a3 yellow
  - AD.GND -- -t5 black
  - e8 -- e12 blue
  - d12 -- d14 blue
  - AD.1- -- -t10 black
  - AD.1+ -- a14 blue
```

</details>

## How it works

**Clipper (Fig. 1)**: assume a ±5 V square wave at the input. `D1` conducts when the output
exceeds +0.7 V and does not let it go any higher. `D2` is put in the other way round, so
it conducts when the output falls below −0.7 V.

- When the input is +5 V: `D1` conducts and the output is capped at **+0.7 V** (calculated value)
- When the input is −5 V: `D2` conducts and the output is capped at **−0.7 V** (calculated value)
- When the input is between −0.7 V and +0.7 V: neither diode conducts, and the output is
  **the input as it is**

**Clamper (Fig. 2)**: assume a ±5 V square wave (1 kHz) at the input. `D3`
conducts when the output tries to go below about −0.5 V (the current is small, a few tens of µA, so V<sub>F</sub> is lower than 0.7 V), and holds it from going any lower.
`C1` passes the AC straight through, while being charged each time `D3` conducts so that it keeps this
lower limit.

- So that the output is −0.5 V at the minimum of the input (−5 V), `C1` charges to about
  **4.5 V** (= −0.5 − (−5)) (calculated value. LTspice also gives 4.5 V)
- The output = the input + an offset of 4.5 V, so at the maximum of the input (+5 V) the output is
  lifted up to +5 + 4.5 = **+9.5 V** (calculated value). **Raising the whole waveform by +4.5 V
  without changing its shape** is what a clamper does
- The time constant of `RL` (100 kΩ) and `C1` (1 µF) = 100 ms. Half a period at 1 kHz (0.5 ms) is
  about 0.5% of this, so the voltage sags only very slightly while `D3` is not conducting
  (calculated value)

The clipper **cuts the amplitude**, and the clamper **raises the waveform while keeping the amplitude** —
with similar parts, they do entirely different jobs.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1 | Resistor (1/4 W) | 1 kΩ |
| D1, D2, D3 | Small-signal diode | 1N4148 |
| C1 | Film capacitor | 1 µF |
| RL | Resistor (1/4 W) | 100 kΩ |

## Values to check

Feed a ±5 V, 1 kHz square wave from W1 (or a signal generator), connect the input to CH2 and the output to CH1 of the oscilloscope, and
compare them (Fig. 5 and Fig. 6). Use DC coupling (the inputs of the AD3 itself are DC coupled only, so leave them as they are). If you use AC coupling (viewing with the DC component removed) on a general-purpose oscilloscope, the DC that the clamper
added disappears, and the output looks as if it were at the same height as the input.

| Measure | Expected value (calculated value) | What it shows |
| --- | --- | --- |
| Fig. 1, maximum and minimum of the input (CH2) | +5 V, −5 V | The input is a ±5 V square wave |
| Fig. 1, output (CH1) when the input is +5 V | about +0.7 V | D1 is clipping |
| Fig. 1, output (CH1) when the input is −5 V | about −0.7 V | D2 is clipping |
| Fig. 2, minimum of the output (CH1, viewed with DC coupling) | about −0.5 V | D3 is clamping the lower limit |
| Fig. 2, maximum of the output (CH1, viewed with DC coupling) | about +9.5 V | The whole waveform is raised by +4.5 V |
| Fig. 2, amplitude of the output (maximum − minimum) | about 10 V (the same as the input) | A clamper does not change the amplitude (the difference from a clipper) |

## Viewing on the oscilloscope

Overlay CH1 (output) and CH2 (input) at the same 2 V/div (DC coupling).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/scope/09-diode-clipper-clamper-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 5 Clipper out (CH1), in (CH2), output capped at ±0.7 V
time: 200us/div
trigger: ch2 rising 0V
ch1: {wave: square 1kHz 5V | clip -0.7V 0.7V, range: 2V/div}
ch2: {wave: square 1kHz 5V, range: 2V/div}
measure: [vmax, vmin, vpp, freq]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/scope/09-diode-clipper-clamper-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 6 Clamper out (CH1), in (CH2), same shape raised 4.5 V
time: 200us/div
trigger: ch2 rising 0V
ch1: {wave: square 1kHz 5V | offset 4.5V, range: 2V/div, position: -1div}
ch2: {wave: square 1kHz 5V, range: 2V/div, position: -1div}
measure: [vmax, vmin, vpp, freq]
```

</details>

## Verification with LTspice

`sim/09-diode-clipper-clamper.cir` feeds a ±5 V, 1 kHz square wave into Fig. 1 and Fig. 2 and reads the steady-state maximum and minimum. The diode is a stand-in model for the 1N4148 (D4148 in `09-rf/sim/agc.cir`; not a measurement).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Clipper output (maximum, minimum) | about +0.7 V, about −0.7 V | +0.65 V, −0.65 V | Match |
| Minimum of the clamper output | about −0.5 V | −0.50 V | Match |
| Maximum of the clamper output | about +9.5 V | +9.57 V | Match |
| Amplitude of the clamper | about 10 V | 10.07 V | Match |

</details>

If you think of the lower limit of the clamper as "0.7 V remains", like the LED of 1-1, it would be −0.7 V, but the current in D3 is only the few tens of µA that make up for the 100 kΩ load, so V<sub>F</sub> is low (about 0.5 V).
The text and Fig. 6 were first written with the 0.7 V estimate and were corrected to −0.5 V and +9.5 V (a lift of 4.5 V) to match this result.

## Sources

Original work.

See also: [Clipper (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/クリッパー), [Clamper (electronics) (Wikipedia)](https://en.wikipedia.org/wiki/Clamper_(electronics)), [1N4148 datasheet (Vishay, 81857)](https://www.vishay.com/docs/81857/1n4148.pdf)
