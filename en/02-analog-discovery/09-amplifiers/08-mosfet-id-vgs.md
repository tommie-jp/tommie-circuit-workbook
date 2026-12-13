---
book: analog-discovery
chapter: 9
id: 9-8
title: Id–Vgs of a MOSFET
tier: 200
source: 自作 (計器の操作は Digilent の Using the Oscilloscope)
board: BB
ja: c072a65293bf80c3ee546dffa0ee02a9caacec8e
---

# 9-8 Id–Vgs of a MOSFET

Swing the gate voltage V<sub>gs</sub> of an N-channel MOSFET (2N7000) from 0 to 3 V with W1 and read the drain
current I<sub>d</sub> from the voltage across the drain resistor Rd. In the XY view of the Scope (X = V<sub>gs</sub>,
Y = voltage across Rd), the transfer characteristic (the Id–Vgs curve) comes out as a single line. Where the bipolar
transistor of 9-7 moves a current with a current, the MOSFET **moves a current with a voltage**. Almost no DC current
flows into the gate, so no correction for an input leak like in 9-7 is needed.

In the saturation region, I<sub>d</sub> = K (V<sub>gs</sub> − V<sub>th</sub>)<sup>2</sup> is a good approximation,
and √I<sub>d</sub> is a linear function of V<sub>gs</sub>. Redraw the measured points as √I<sub>d</sub>, and read K
from the slope of the line and the threshold voltage V<sub>th</sub> from where it crosses the horizontal axis.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/circuit/08-mosfet-id-vgs.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Swing Vgs with W1, Id from the voltage across Rd
parts:
  AD:
    type: device
    at: 1,2
    turn: mirror
    label: Analog Discovery
    pins: [2+, V+, 2-, 1+, W1, 1-, GND]
  Rd: resistor 15,3.25 15,4.5 330
  Rg: resistor 7,5.5 10,5.5 100
  Q1: nmos 13,5.5 2N7000
  G1: ground 14,7
  G2: ground 4,7
wires:
  - AD.2+ -| 16,3.25
  - 16,3.25 -- 15,3.25
  - AD.V+ -| 15,3.25
  - AD.2- -| 14,4.5
  - 14,4.5 -- 15,4.5
  - Q1.D -| 15,4.5
  - AD.1+ -| 11,5.5
  - 10,5.5 -- 11,5.5
  - 11,5.5 -- Q1.G
  - AD.W1 -| 7,5.5
  - Q1.S -| 14,7
  - AD.1- -| 5,7
  - 5,7 -- 4,7
  - AD.GND -| 4,7
```

</details>

- W1 → Rg (100 Ω, Ω is ohms) → gate. Rg is a stopper resistor that keeps the gate and the wiring capacitance from
  oscillating; it drops no DC voltage
- CH1 (1+) is on the gate, 1− on GND. The source is on GND, so CH1 reads V<sub>gs</sub> directly
- V+ (5 V) → Rd (330 Ω) → drain. CH2 (2+, 2−) is across Rd: V<sub>Rd</sub> = I<sub>d</sub> × 330 Ω.
  Rd also limits I<sub>d</sub> to at most 5 V / 330 Ω = 15 mA (a part with a low threshold is not destroyed even if
  W1 is raised too far)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/breadboard/08-mosfet-id-vgs.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery
board: half
parts:
  Rg: resistor c14 c21 100
  Rd: resistor d27 d22 330
  Q1: transistor g20 g21 g22 2N7000
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, 1-, W1, 1+, 2-, 2+]
wires:
  - AD.V+ -- +t8 red
  - AD.GND -- -t9 black
  - AD.1- -- -t11 black
  - AD.W1 -- a14 yellow
  - AD.1+ -- a21 orange
  - AD.2- -- a22 purple
  - AD.2+ -- +t25 gray
  - a27 -- +t27 red
  - e21 -- f21 orange
  - e22 -- f22 purple
  - j20 -- -b20 black
  - -t29 -- -b29 black
```

</details>

- Q1 (2N7000) is drawn as in the table, S, G, D from the left (g20 to g22). **Sources disagree on the pin order of
  the 2N7000** (both S G D and D G S appear), so check with a multimeter before inserting it, and if it differs, swap
  the S and D holes while keeping G in the middle
- Rg (c14 to c21) and Rd (d22 to d27) sit in the upper block, and short wires across the gap carry the gate
  (column 21) and the drain (column 22) to Q1
- The source (column 20) goes to the bottom − rail through `j20 -- -b20`. The top and bottom − rails are joined at
  column 29

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, turn on Master Enable |
| Wavegen | W1: Triangle, 10 Hz, Offset 1.5 V, Amplitude 1.5 V (back and forth over 0–3 V) |
| Scope | XY view (X = CH1, Y = CH2). CH1 500 mV/div, CH2 1 V/div |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/scope/08-mosfet-id-vgs.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Vgs (X), Id × 330 Ω (Y), square law past 2.1 V
view: xy
ch1: {wave: triangle 10Hz 1.5V offset 1.5V, range: 500mV/div, position: -3div}
ch2: {wave: "= min(16.5 / 1V * max(ch1 - 2.1V, 0V)^2, 4.82V)", range: 1V/div, position: -3div}
xy: ch1 ch2
```

</details>

Fig. 3 shows calculated values from the saturation formula with the 2N7000 set to V<sub>th</sub> = 2.1 V and
K = 50 mA/V<sup>2</sup> (Y = 330 Ω × 50 mA/V<sup>2</sup> × (V<sub>gs</sub> − 2.1 V)<sup>2</sup>).
Once V<sub>gs</sub> passes 2.62 V, V<sub>ds</sub> becomes smaller than V<sub>gs</sub> − V<sub>th</sub> and the part
enters the linear region, and I<sub>d</sub> levels off at about 14.6 mA (Y = 4.82 V), set by Rd. Fig. 3 draws the
bend as a sharp corner, but on the real part and in the LTspice model it is rounded.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| Rg | Resistor (1/4 W) | 100 Ω (gate stopper resistor) |
| Rd | Resistor (1/4 W) | 330 Ω (turns I<sub>d</sub> into a voltage and limits it to 15 mA; 72 mW at most) |
| Q1 | N-channel MOSFET | 2N7000 |
| — | Power supply | V+ of the Analog Discovery (5 V). 75 mW at the maximum 15 mA |

## Values to check

Calculated values, assuming V<sub>th</sub> = 2.1 V and K = 50 mA/V<sup>2</sup> (model values; sources give a spread
of 0.8–3 V for the V<sub>GS(th)</sub> of the 2N7000).

| V<sub>gs</sub> | I<sub>d</sub> (saturation formula) | V<sub>Rd</sub> (CH2) | V<sub>ds</sub> | √I<sub>d</sub> |
| --- | --- | --- | --- | --- |
| 2.1 V or less | 0 | 0 | 5 V | 0 |
| 2.2 V | 0.50 mA | 0.17 V | 4.83 V | 0.71 √mA |
| 2.4 V | 4.50 mA | 1.49 V | 3.52 V | 2.12 √mA |
| 2.5 V | 8.00 mA | 2.64 V | 2.36 V | 2.83 √mA |
| 2.6 V | 12.5 mA | 4.13 V | 0.88 V | 3.54 √mA |

Plotted against V<sub>gs</sub>, √I<sub>d</sub> is a straight line. The slope is √K (= 7.07 √mA/V), and the crossing
with the horizontal axis is V<sub>th</sub>.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/graph/08-mosfet-id-vgs.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 √Id is linear in Vgs, axis crossing is Vth (calc.)
x: Gate voltage Vgs V 1.8..2.6
y: Square root of current √mA 0..4
lines:
  Saturation formula √mA: sqrt(50)*max(x-2.1, 0)
  LTspice √mA:
    - 2.2 0.724
    - 2.4 2.158
    - 2.5 2.861
    - 2.6 3.550
notes:
  - mark 2.1
  - mark 2.5
```

</details>

- Only the saturation region from 2.2 to 2.6 V lies on the line. Above 2.62 V is the linear region, and the points
  bend below the line
- The V<sub>GS(th)</sub> in datasheets is defined as "the V<sub>gs</sub> at which I<sub>d</sub> = 1 mA", a different
  definition from the crossing of the √I<sub>d</sub> line. In this model they differ by 0.14 V: 2.24 V at 1 mA and
  2.10 V at the crossing. Compare values read with the same definition
- V<sub>th</sub> falls with temperature (rough guide: minus a few mV/°C). Warm Q1 with a finger and the rise in
  Fig. 3 moves to the left

## Verification with LTspice

`sim/08-mosfet-id-vgs.cir` solves Fig. 1 in DC (W1 swept over 0–3 V). The 2N7000 uses the same LEVEL 1 model as other
exercises (V<sub>TO</sub> 2.1 V, K<sub>P</sub> 0.1 A/V<sup>2</sup> = twice K, λ (lambda) 0.01). **It is an assumption, not a measured value**.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| I<sub>d</sub> (V<sub>gs</sub> = 2.2, 2.4, 2.5, 2.6 V) | 0.50, 4.50, 8.00, 12.5 mA | 0.52, 4.66, 8.18, 12.6 mA | Agrees (2–4 % more because of λ) |
| V<sub>ds</sub> (V<sub>gs</sub> = 2.6 V) | 0.88 V | 0.84 V | Agrees. Still in the saturation region (larger than V<sub>gs</sub> − V<sub>th</sub> = 0.5 V) |
| Leveled-off I<sub>d</sub> (V<sub>gs</sub> = 2.8, 3.0 V) | about 14.6 mA | 14.4, 14.6 mA | Agrees |
| V<sub>gs</sub> at I<sub>d</sub> = 1 mA | 2.24 V | 2.24 V | Agrees |
| V<sub>gs</sub> at I<sub>d</sub> = 10 mA | 2.55 V | 2.54 V | Agrees |

</details>

## Sources

Original work. Instrument names and operation follow Digilent's
[Using the Oscilloscope](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope).
The range of V<sub>GS(th)</sub> (0.8–3 V at I<sub>d</sub> = 1 mA) is from the [Vishay 2N7000 / BS170 datasheet](https://www.vishay.com/docs/70226/70226.pdf).
Reference: [MOSFET (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/MOSFET)
