---
book: nanovna
chapter: 12
id: 12-5
title: Series and Shunt — Series Moves Along an R Circle, Shunt Along a G Circle
tier: 200
source: 自作
board: BB
device: LV64
ja: d4ecd0747bd0d79aa4d9758fbfa61a4a9d9dffea
---

# 12-5 Series and Shunt — Series Moves Along an R Circle, Shunt Along a G Circle

In 12-2 you saw that adding a part in **series** with 50 Ω moves the point along the r = 1 circle. This exercise adds the movement when a part is added in **shunt** (in parallel) with the load,
and sorts it all into the two rules below. A matching network (12-6) can be built from these two rules alone.

- A **series part** adds to the **impedance Z** (Z + jX). The real part does not change, so the point moves **along an r circle**
- A **shunt part** adds to the **admittance Y** (= 1 / Z) (Y + jB). The conductance g does not change, so the point moves **along a g circle**.
  A g circle is **an r circle mirrored to the opposite side through the center**, and it too touches the chart at the right end

> **The figures in this chapter are screens calculated from ideal models and were not measured on hardware.**

## The direction is set by L or C

| Part | Connection | Circle it moves along | Direction |
| --- | --- | --- | --- |
| Coil | Series | r circle | Up (inductive side) |
| Capacitor | Series | r circle | Down (capacitive side) |
| Capacitor | Shunt | g circle | Down (capacitive side) |
| Coil | Shunt | g circle | Up (inductive side) |

- **The direction is up for a coil and down for a capacitor**, in series or in shunt alike (up is inductive and down is capacitive at every point, as long as you read Z)
- What changes is **which circle the point moves along**. Adding the same capacitor in series and in shunt to the same load (24 Ω here) moves the point down in both cases, but along different paths
- A shunt part **moves the point less at lower frequency** (the B = ωC of a capacitor, where ω is omega, is proportional to frequency). The X = ωL of a series coil also grows in proportion to frequency

## Sweep settings

The instrument is the VNA. The figures in this book are drawn to match the LiteVNA64 screen, and the NanoVNA-H4 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

The four circuits are inserted side by side on one breadboard, and you measure them one at a time by moving the VNA's RF wire to the column of the circuit to measure (the wiring diagram is Fig. 5). Each vna figure is preceded by a schematic of that circuit alone. The 24 Ω load is the same value as in [12-6](06-l-match.md). The frequency is kept to 3 MHz or below (the range where the parasitics of the breadboard do not show. The reason is in the sweep settings of [12-1](01-map.md)).

| Item | Value |
| --- | --- |
| Range | 100 kHz–3 MHz |
| Points | 101 |
| Calibration | Take the Open / Short / Load of SOLT (1-1) **on the breadboard** (procedure in "Before measuring" of [12-1](01-map.md)) |
| Display | S11 Smith chart. Markers at 500 kHz, 1, 2 and 3 MHz |

## Series parts

Add a **series** coil (3.9 µH) and a series capacitor (10 nF) to a 24 Ω (z = 0.48) load.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/circuit/05-series-shunt-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Circuit of Fig. 1 (series coil L1 3.9 µH on 24 Ω)
parts:
  J1: sma 2,3 mirror
  G0: ground 2,4
  L1: inductor 5,3 9,3 3.9u
  R1: resistor 9,3 9,5 24
  G2: ground 9,5
wires:
  - J1.1 -- 5,3
  - J1.2 -- 2,4
notes:
  - text 7,2 small center: input
  - text 9,7 small center: load
style:
  pitch: 1.0
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/05-series-shunt-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 100k-3M 101
title: Fig. 1 Series coil 3.9 µH on 24 Ω — up along r = 0.48
dut:
  - series L 3.9u
  - series R 24
  - short
traces:
  - S11 smith
markers:
  - 500k
  - 1M
  - 2M
  - 3M
```

</details>

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/circuit/05-series-shunt-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Circuit of Fig. 2 (series capacitor C1 10 nF on 24 Ω)
parts:
  J1: sma 2,3 mirror
  G0: ground 2,4
  C1: capacitor 5,3 9,3 10n
  R1: resistor 9,3 9,5 24
  G2: ground 9,5
wires:
  - J1.1 -- 5,3
  - J1.2 -- 2,4
notes:
  - text 7,2 small center: input
  - text 9,7 small center: load
style:
  pitch: 1.0
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/05-series-shunt-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 100k-3M 101
title: Fig. 2 Series capacitor 10 nF on 24 Ω — down along r = 0.48
dut:
  - series C 10n
  - series R 24
  - short
traces:
  - S11 smith
markers:
  - 500k
  - 1M
  - 2M
  - 3M
```

</details>

## Shunt parts

Add a capacitor and a coil **in shunt at the input** of the same 24 Ω load (in parallel with the load, seen from the cable).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/circuit/05-series-shunt-3.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Circuit of Fig. 3 (shunt capacitor C1 3.3 nF on 24 Ω)
parts:
  J1: sma 2,3 mirror
  G0: ground 2,4
  C1: capacitor 5,3 5,5 3.3n
  G1: ground 5,5
  R1: resistor 9,3 9,5 24
  G2: ground 9,5
wires:
  - J1.1 -- 5,3
  - J1.2 -- 2,4
  - 5,3 -- 9,3
notes:
  - text 7,2 small center: input
  - text 9,7 small center: load
style:
  pitch: 1.0
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/05-series-shunt-3.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 100k-3M 101
title: Fig. 3 Shunt capacitor 3.3 nF on 24 Ω — down along g = 2.08
dut:
  - shunt C 3.3n
  - series R 24
  - short
traces:
  - S11 smith
markers:
  - 500k
  - 1M
  - 2M
  - 3M
```

</details>

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/circuit/05-series-shunt-4.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Circuit of Fig. 4 (shunt coil L1 3.9 µH on 24 Ω)
parts:
  J1: sma 2,3 mirror
  G0: ground 2,4
  L1: inductor 5,3 5,5 3.9u
  G1: ground 5,5
  R1: resistor 9,3 9,5 24
  G2: ground 9,5
wires:
  - J1.1 -- 5,3
  - J1.2 -- 2,4
  - 5,3 -- 9,3
notes:
  - text 7,2 small center: input
  - text 9,7 small center: load
style:
  pitch: 1.0
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/05-series-shunt-4.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 100k-3M 101
title: Fig. 4 Shunt coil 3.9 µH on 24 Ω — up along g = 2.08
dut:
  - shunt L 3.9u
  - series R 24
  - short
traces:
  - S11 smith
markers:
  - 500k
  - 1M
  - 2M
  - 3M
```

</details>

- The 1 MHz point of Fig. 3 (19.2 − j9.6 Ω) lands below and to the left of the center. **A shunt C lowers the real part of Z from 24 Ω and makes the imaginary part capacitive** (Z = 1 / (1/24 + jωC))
- A shunt coil does the opposite: it moves the point up, and the real part drops. **Both stay on the g = 2.08 circle**. The series movements (Fig. 1 and Fig. 2) are on the r = 0.48 circle

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/breadboard/05-series-shunt.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 5 Four circuits side by side (Fig. 1 selected)
board: half
parts:
  VNA:
    type: device
    at: top
    label: VNA (SMA cable end)
    pins: [GND, RF]
  L1: inductor c3 c7 3.9u
  R1: resistor a7 -t7 24
  C1: capacitor/film c9 c13 10n
  R2: resistor a13 -t13 24
  C2: capacitor/ceramic a17 -t17 3.3n
  R3: resistor a21 -t21 24
  L2: inductor a24 -t24 3.9u
  R4: resistor a28 -t28 24
wires:
  - VNA.GND -- -t1 black
  - VNA.RF -- e3 orange
  - d17 -- d21 yellow
  - d24 -- d28 yellow
```

</details>

- One circuit per column: the input of **Fig. 1 (series 3.9 µH) is column 3, Fig. 2 (series 10 nF) column 9, Fig. 3 (shunt 3.3 nF) column 17 and Fig. 4 (shunt 3.9 µH) column 24**. The one orange wire selects the circuit: move it to row e of the input column of the circuit to measure
- **Series** (Fig. 1 and Fig. 2): the coil or capacitor spans sideways from the input column, and the 24 Ω in the column it reaches goes down to the top − rail (GND)
- **Shunt** (Fig. 3 and Fig. 4): the capacitor or coil in the input column goes straight down to GND, and a short yellow wire connects to the 24 Ω in the neighboring column. Seen from the input, the part and the 24 Ω sit in parallel
- The top − rail is GND, and a black wire goes to the VNA's GND. Take the calibration on this breadboard, and leave the orange wire as it was when you calibrated ("Before measuring" of [12-1](01-map.md)). Measure each coil and capacitor before inserting it
- The parts are E12 and E24: coil 3.9 µH (axial), capacitors 10 nF (film) and 3.3 nF (ceramic, C0G preferred), resistors 24 Ω

## Values to check

Calculated values (50 Ω reference).

| Figure | Frequency | Z | z |
| --- | --- | --- | --- |
| Fig. 1 (24 Ω + 3.9 µH) | 1 MHz | 24 + j24.5 Ω | 0.48 + j0.49 |
| Fig. 2 (24 Ω + 10 nF) | 1 MHz | 24 − j15.9 Ω | 0.48 − j0.32 |
| Fig. 3 (24 Ω ∥ 3.3 nF) | 1 MHz | 19.2 − j9.6 Ω | 0.38 − j0.19 |
| Fig. 4 (24 Ω ∥ 3.9 µH) | 1 MHz | 12.2 + j12.0 Ω | 0.24 + j0.24 |

- **In the series movements (Fig. 1 and Fig. 2) the real part stays at 24 Ω**, and in the shunt movements (Fig. 3 and Fig. 4) **the real part drops from 24 Ω** (Fig. 3 goes from 22.6 Ω at 500 kHz to 7.4 Ω at 3 MHz). A shunt part adds to Y, so the real and imaginary parts of Z move together
- In shunt and in series alike, **a coil moves the point up and a capacitor moves it down**. The next exercise combines these two movements to carry 24 Ω to the center

## Verification with LTspice

In `sim/05-series-shunt.cir`, the `dut:` models of the figures were run through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This compares ideal models with each other. It is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 1 | 500 kHz | Z | 24.0 Ω + j12.3 Ω | 24.0 Ω + j12.3 Ω | Agrees |
| Fig. 1 | 1 MHz | Z | 24.0 Ω + j24.5 Ω | 24.0 Ω + j24.5 Ω | Agrees |
| Fig. 1 | 2 MHz | Z | 24.0 Ω + j49.0 Ω | 24.0 Ω + j49.0 Ω | Agrees |
| Fig. 1 | 3 MHz | Z | 24.0 Ω + j73.5 Ω | 24.0 Ω + j73.5 Ω | Agrees |
| Fig. 2 | 500 kHz | Z | 24.0 Ω − j31.8 Ω | 24.0 Ω − j31.8 Ω | Agrees |
| Fig. 2 | 1 MHz | Z | 24.0 Ω − j15.9 Ω | 24.0 Ω − j15.9 Ω | Agrees |
| Fig. 2 | 2 MHz | Z | 24.0 Ω − j8.0 Ω | 24.0 Ω − j8.0 Ω | Agrees |
| Fig. 2 | 3 MHz | Z | 24.0 Ω − j5.3 Ω | 24.0 Ω − j5.3 Ω | Agrees |
| Fig. 3 | 500 kHz | Z | 22.6 Ω − j5.6 Ω | 22.6 Ω − j5.6 Ω | Agrees |
| Fig. 3 | 1 MHz | Z | 19.2 Ω − j9.6 Ω | 19.2 Ω − j9.6 Ω | Agrees |
| Fig. 3 | 2 MHz | Z | 12.1 Ω − j12.0 Ω | 12.1 Ω − j12.0 Ω | Agrees |
| Fig. 3 | 3 MHz | Z | 7.4 Ω − j11.1 Ω | 7.4 Ω − j11.1 Ω | Agrees |
| Fig. 4 | 500 kHz | Z | 5.0 Ω + j9.7 Ω | 5.0 Ω + j9.7 Ω | Agrees |
| Fig. 4 | 1 MHz | Z | 12.2 Ω + j12.0 Ω | 12.2 Ω + j12.0 Ω | Agrees |
| Fig. 4 | 2 MHz | Z | 19.4 Ω + j9.5 Ω | 19.4 Ω + j9.5 Ω | Agrees |
| Fig. 4 | 3 MHz | Z | 21.7 Ω + j7.1 Ω | 21.7 Ω + j7.1 Ω | Agrees |

</details>

All 16 points agree with the figure readings.

## Sources

Original work. The idea of the admittance (g and b) Smith chart follows the content common to textbooks on matching networks.

See also: [Smith chart (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E3%82%B9%E3%83%9F%E3%82%B9%E3%83%81%E3%83%A3%E3%83%BC%E3%83%88), [Impedance matching (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E3%82%A4%E3%83%B3%E3%83%94%E3%83%BC%E3%83%80%E3%83%B3%E3%82%B9%E6%95%B4%E5%90%88)
