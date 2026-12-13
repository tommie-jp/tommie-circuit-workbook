---
book: nanovna
chapter: 12
id: 12-1
title: A Map of the Smith Chart — Rim, Real Axis, R Circles, X Circles
tier: 50
source: 自作
board: BB
device: LV64
ja: ef83aa977a7e9d91dc89fda92336f7aea54ebe39
---

# 12-1 A Map of the Smith Chart — Rim, Real Axis, R Circles, X Circles

The Smith chart draws the **reflection coefficient Γ (gamma)** on a grid on which the impedance Z can be read. The S11 of a VNA is Γ itself,
and the Smith chart reads it back as "a resistor of so many Ω, plus a coil or a capacitor of so many Ω". In this exercise you learn to read the grid from
**the places where 4 known loads land, one point each**. From the second exercise (12-2) on, you watch those points move with frequency.

> **The figures in this chapter are screens calculated from ideal models, not measured on hardware.** If you measure with the fixture of 12-4,
> you can write the Touchstone file in the fence's `data:` and overlay it on the same screen.

## How to read it

Read the grid with **z = Z / 50** (normalized), the impedance Z seen from the input of the measured circuit into the load, divided by the 50 Ω reference.
Remember only this one relation to the reflection coefficient.

Γ = (Z − 50) / (Z + 50) = (z − 1) / (z + 1)

- **The center (Γ = 0) is 50 Ω** (z = 1). There is no reflection, that is, this is the matched point. The farther from the center, the larger the reflection
- **The right end (Γ = +1) is open** (Z = ∞), and **the left end (Γ = −1) is short** (Z = 0). These 2 points are the Open and Short of calibration (1-2)
- **The horizontal line (the real axis) is pure resistance**. Right of the center is more than 50 Ω, left of it less. Twice 50 Ω (100 Ω, z = 2) is about 1/3 of the way from the center to the right end
- **The upper half above the real axis is inductive (+jX, a coil), the lower half capacitive (−jX, a capacitor)**. To remember it: "coil on top, capacitor below".
  The larger X is, the closer the point is to the rim
- **The R circles** all touch at the right end. Each joins the points of equal resistance. **The X arcs** start at the right end and curve up and down. Each joins the points of equal reactance
- **The rim (|Γ| = 1) is pure reactance**. Only points with zero resistance (no loss) lie on the rim. A coil or a capacitor stays near the rim as long as its resistance is small

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the LiteVNA64 screen, and the NanoVNA-H4 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

Put the 4 loads side by side on one breadboard, and measure them one at a time by moving the VNA's RF wire to the column of the load to measure (the wiring diagram is Fig. 5).
Each vna figure is preceded by a schematic of that load alone.

| Item | Value |
| --- | --- |
| Range | 100 kHz–3 MHz |
| Points | 101 |
| Calibration | Take the Open / Short / Load of SOLT (1-1) **on the breadboard** (Fig. 6 in "Before measuring" below) |
| Display | Smith chart of S11. Marker at 1 MHz |

The frequency stops at 3 MHz. The stray capacitance between breadboard columns (about 2.5 pF, [02-analog-discovery/08-breadboard-limits/02-row-capacitance.md](../../02-analog-discovery/08-breadboard-limits/02-row-capacitance.md)) is −j21 kΩ at 3 MHz,
and the inductance of a 5 cm wire (about 43 nH, [02-analog-discovery/08-breadboard-limits/03-jumper-inductance.md](../../02-analog-discovery/08-breadboard-limits/03-jumper-inductance.md)) is +j0.8 Ω. Both are too small to see next to the loads (tens of Ω).
This is the range in which **the points land at the ideal positions of the figures even on a breadboard**.

## The four points

**25 Ω** (Γ = −1/3, z = 0.5). On the left half of the real axis, about 1/3 of the way from the center to the left end. It does not move when the frequency changes (pure resistance).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/circuit/01-map-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Circuit of Fig. 1 (25 Ω, 12 Ω and 13 Ω in series)
parts:
  J1: sma 2,3 mirror
  G0: ground 2,4
  R1: resistor 5,3 9,3 12
  R2: resistor 9,3 9,5 13
  G1: ground 9,5
wires:
  - J1.1 -- 5,3
  - J1.2 -- 2,4
style:
  pitch: 1.0
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/01-map-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 100k-3M 101
title: Fig. 1 25 Ω — on the real axis, left of center
dut:
  - series R 25
  - short
traces:
  - S11 smith
markers:
  - 1M
```

</details>

**100 Ω** (Γ = +1/3, z = 2). On the right half of the real axis. Symmetric with 25 Ω, at the same distance from the center.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/circuit/01-map-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Circuit of Fig. 2 (100 Ω)
parts:
  J1: sma 2,3 mirror
  G0: ground 2,4
  R1: resistor 5,3 5,5 100
  G1: ground 5,5
wires:
  - J1.1 -- 5,3
  - J1.2 -- 2,4
style:
  pitch: 1.0
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/01-map-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 100k-3M 101
title: Fig. 2 100 Ω — on the real axis, right of center
dut:
  - series R 100
  - short
traces:
  - S11 smith
markers:
  - 1M
```

</details>

**An 8.2 µH coil** (Z = +j51.5 Ω at 1 MHz, z = +j1.03). Near the rim in the upper half. **As the frequency rises, it turns clockwise along the rim to the right**.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/circuit/01-map-3.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Circuit of Fig. 3 (coil 8.2 µH)
parts:
  J1: sma 2,3 mirror
  G0: ground 2,4
  L1: inductor 5,3 5,5 8.2u
  G1: ground 5,5
wires:
  - J1.1 -- 5,3
  - J1.2 -- 2,4
style:
  pitch: 1.0
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/01-map-3.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 100k-3M 101
title: Fig. 3 Coil 8.2 µH — rim of the upper half
dut:
  - series L 8.2u
  - short
traces:
  - S11 smith
markers:
  - 1M
```

</details>

**A 3.3 nF capacitor** (Z = −j48.2 Ω at 1 MHz, z = −j0.96). Near the rim in the lower half. **As the frequency rises, it turns clockwise along the rim to the left**.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/circuit/01-map-4.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Circuit of Fig. 4 (capacitor 3.3 nF)
parts:
  J1: sma 2,3 mirror
  G0: ground 2,4
  C1: capacitor 5,3 5,5 3.3n
  G1: ground 5,5
wires:
  - J1.1 -- 5,3
  - J1.2 -- 2,4
style:
  pitch: 1.0
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/01-map-4.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 100k-3M 101
title: Fig. 4 Capacitor 3.3 nF — rim of the lower half
dut:
  - series C 3.3n
  - short
traces:
  - S11 smith
markers:
  - 1M
```

</details>

- At 1 MHz, both 8.2 µH and 3.3 nF have a reactance of nearly 50 Ω in magnitude (z nearly ±j1). **The z = ±j1 arcs pass the rim above and below, about 90° from the real axis**.
  These 2 parts become loads of the demo board of 12-4. With E12 values they do not come out at exactly 50 Ω (8.2 µH is +j51.5 Ω, 3.3 nF is −j48.2 Ω)
- Putting the 4 points side by side, one chart teaches the 3 directions: right on the real axis is larger resistance, up is a coil, down is a capacitor

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/breadboard/01-map-1.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 5 Four loads on a breadboard (25 Ω of Fig. 1 selected)
board: half
parts:
  VNA:
    type: device
    at: top
    label: VNA (SMA cable end)
    pins: [GND, RF]
  R1: resistor c3 c7 12
  R2: resistor a7 -t7 13
  R3: resistor a12 -t12 100
  L1: inductor a17 -t17 8.2u
  C1: capacitor/ceramic a22 -t22 3.3n
wires:
  - VNA.GND -- -t1 black
  - VNA.RF -- e3 orange
```

</details>

- One load per column: **25 Ω (Fig. 1) is column 3** (R1, 12 Ω, crosses to column 7, and R2, 13 Ω, goes to the top − rail), **100 Ω (Fig. 2) is column 12, 8.2 µH (Fig. 3) is column 17, and 3.3 nF (Fig. 4) is column 22**
- **Only the one orange wire selects the load**. Move the wire from the VNA's RF to row e of the column of the load to measure. The top − rail (blue line) is GND, and a black wire connects it to the VNA's GND. Do not plug it into 2 columns at once (the loads would be in parallel)
- 25 Ω is not in E24, so it is made from **12 Ω and 13 Ω (both E24) in series**
- For the end of the SMA cable, use an SMA board that converts to a pin header, or strip the cable and split it into 2 wires, RF and GND. Keep the wires to 5 cm or less
- The coil is a small axial inductor (8.2 µH, E12), and the capacitor is ceramic (3.3 nF, E12. C0G is better)

## Before measuring — calibrate on the breadboard and measure the parts

### Calibrate on the breadboard

If you calibrate at the end of the cable, the wire from the cable end to the breadboard column is also included in what you measure.
**Take the Open / Short / Load of the calibration at the breadboard columns**, and the reference plane of the calibration
([03-nanovna/01-calibration/05-reference-plane.md](../../../03-nanovna/01-calibration/05-reference-plane.md), Japanese only) moves to the tip of the orange wire,
so the parasitics of the wire and the breadboard are subtracted by the calibration. **What you measure is only the load plugged into the column**.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/breadboard/01-map-2.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 6 Three cal standards on the breadboard (taking Open)
board: half
parts:
  VNA:
    type: device
    at: top
    label: VNA (SMA cable end)
    pins: [GND, RF]
  R1: resistor b11 b14 100
  R2: resistor d11 d14 100
wires:
  - VNA.GND -- -t1 black
  - VNA.RF -- e3 orange
  - -t7 -- a7 black
  - -t14 -- a14 black
notes:
  - text f3 large bold center: Open
  - text f7 large bold center: Short
  - text f12 large bold center: Load
```

</details>

1. Set the VNA range to the same 100 kHz–3 MHz as for the measurement, then start the calibration (1-1)
2. **Open**: plug the orange wire into row e of column 3 (a column with nothing in it) and take it
3. **Short**: move it to column 7 (a black wire to the top − rail) and take it
4. **Load**: move it to column 11 (through two 100 Ω in parallel = 50 Ω to GND from column 14) and take it
5. Save the calibration. **Do not change the orange wire after this**. The tip of the wire is the reference plane, so changing the wire or rerouting it a lot moves the reference plane

- At 3 MHz or less, standards made on a breadboard work almost ideally. The stray capacitance of the Open column (about 2.5 pF) is −j21 kΩ at 3 MHz,
  the black wire of the Short (about 20 nH, estimate) is +j0.4 Ω, and the two 100 Ω (1 % tolerance) in parallel of the Load are within ±1 % of 50 Ω
- One 51 Ω resistor also works as the Load (2 % high, SWR 1.02). Then a measured 51 Ω load (JP3 of [03-nanovna/12-smith-chart/04-demo-board.md](04-demo-board.md)) looks like 50 Ω
- Build the standards in empty columns of the same breadboard as the loads, and you can retake the calibration right away

### Measure the coil and capacitor before building

The largest cause of a mismatch between the figure and the measurement is not the parasitics of the breadboard but **the tolerance of the parts**. Many axial coils are ±10 %,
so the +j51.5 Ω (1 MHz) of 8.2 µH lands somewhere between +j46 and 57 Ω. A capacitor is ±5 % even in C0G.

After calibration, **plug the coil and the capacitor into a column one at a time (column to the top − rail) and work out the value from the reading of the 1 MHz marker**.
This is exactly how Fig. 3 and Fig. 4 are measured.

- Coil: L = X / (2π f) (π is pi). Example: +j51.5 Ω gives 51.5 / (2π × 1 MHz) = 8.2 µH
- Capacitor: C = 1 / (2π f |X|). Example: −j48.2 Ω gives 1 / (2π × 1 MHz × 48.2) = 3.3 nF
- Write the value next to the value in the parts list. **If a point is off from the figure, first recalculate with this value**. Measure the coils and capacitors of 12-2 and the later exercises the same way before building

## Values to check

Calculated values (1 MHz, 50 Ω reference).

| Load | Z | z = Z / 50 | \|Γ\| | Angle of Γ | SWR | Place |
| --- | --- | --- | --- | --- | --- | --- |
| 25 Ω | 25 Ω | 0.5 | 0.333 | 180° | 2.0 | real axis, left of center |
| 100 Ω | 100 Ω | 2 | 0.333 | 0° | 2.0 | real axis, right of center |
| 8.2 µH | +j51.5 Ω | +j1.03 | 1.000 | +88° | ∞ | rim, top |
| 3.3 nF | −j48.2 Ω | −j0.96 | 1.000 | −92° | ∞ | rim, bottom |

- 25 Ω and 100 Ω are **both 1/3 from the center** (both SWR 2). **They sit at the same distance on either side of the center**, because the resistances are symmetric as ratios: "25 Ω is half of 50 Ω, 100 Ω is twice".
  SWR depends only on the ratio (how many times 50 Ω, or what fraction of it)
- The coil and the capacitor sit at nearly symmetric places at the top and bottom of the rim. A part with little loss goes around the rim

## Verification with LTspice

In `sim/01-map.cir`, the `dut:` models of the figures were run through an AC analysis in LTspice (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice puts on a coil is fixed at 1 µΩ).
This compares ideal models with each other, not with measurements.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 1 | 1 MHz | Z | 25.0 Ω + j0.0 Ω | 25.0 Ω + j0.0 Ω | Agrees |
| Fig. 2 | 1 MHz | Z | 100.0 Ω + j0.0 Ω | 100.0 Ω + j0.0 Ω | Agrees |
| Fig. 3 | 1 MHz | Z | 0.0 Ω + j51.5 Ω | 0.0 Ω + j51.5 Ω | Agrees |
| Fig. 4 | 1 MHz | Z | 0.0 Ω − j48.2 Ω | 0.0 Ω − j48.2 Ω | Agrees |

</details>

All 4 points agree with the readings in the figures.

## Sources

Original work. How to read the Smith chart grid (R circles, X arcs, rim) follows content common to VNA manuals and RF textbooks
(e.g. [Smith chart (Wikipedia)](https://en.wikipedia.org/wiki/Smith_chart)).
