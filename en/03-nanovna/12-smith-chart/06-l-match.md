---
book: nanovna
chapter: 12
id: 12-6
title: Building an L Match on the Smith Chart — Making 24 Ω Into 50 Ω
tier: 200
source: 自作
board: [PF, BB]
device: LV64
ja: dbbcb167b47b12de27644547caa6dfb1cfc03ea4
---

# 12-6 Building an L Match on the Smith Chart — Making 24 Ω Into 50 Ω

In 12-5 you saw that **a series part moves the point on an r circle, and a shunt part moves it on a g circle**. Using these 2 moves one after the other, **you can carry a 24 Ω (z = 0.48) load to the center (50 Ω)**.
An **L matching network** of just one coil and one capacitor lowers the SWR at 1 MHz from 2.08 to about 1.02. The procedure takes 2 steps:

1. Add a **coil in series**. It moves the point **up** on the r = 0.48 circle, **as far as where this circle meets the g = 1 circle through the center**
2. Add a **capacitor in shunt**. It moves the point **down on the g = 1 circle** until it **reaches the center**

> **The figures in this chapter are screens calculated from ideal models, not measured on hardware.** The circuit values (L = 3.9 µH, C = 3.3 nF) are E12 values, and by calculation they give 49.0 + j0.2 Ω and SWR 1.02 at 1 MHz.
> The frequency is 3 MHz or less, so it can be built on a perfboard or on a breadboard.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/circuit/06-l-match.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 L matching network (makes 24 Ω look like 50 Ω)
parts:
  J1: sma 2,3 mirror
  G0: ground 2,4
  C1: capacitor 5,3 5,5 3.3n
  G1: ground 5,5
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

- **L1 (3.9 µH) in series ahead of the load R1 (24 Ω), and C1 (3.3 nF) in shunt at the input**. Seen from the cable side, C1 comes first, L1 next and R1 last
- Finding the values (1 MHz): with the load R_L = 24 Ω and the reference 50 Ω, **Q = √(50 / 24 − 1) = 1.04**. The series reactance X_L = Q × R_L = 25 Ω → L = X_L / (2π × 1 MHz) (π is pi) = **3.98 µH**
  (3.9 µH in E12). The shunt reactance X_C = 50 / Q = 48 Ω → C = 1 / (2π × 1 MHz × 48 Ω) = **3.31 nF** (3.3 nF in E12)
- **The steps on the Smith chart and the equations show the same thing**. The chart is a graph of the Q and X of the equations

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/perfboard/06-l-match.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 L matching network (perfboard, edge SMA)
points:
  GND: 011
parts:
  J1: sma/female-edge a10 011 09
  C1: capacitor/ceramic e9 e4 3.3n
  L1: inductor f10 k10 3.9u
  R1: resistor k9 k4 24
wires:
  - a10 -- e10
  - e10 -- f10
  - k10 -- k9
  - e9 -- e10
  - e4 -- e3 black
  - k4 -- k3 black
  - e3 -- e2 black
  - k3 -- k2 black
  - 09 -- 02 black
  - 02 -- e2 black
  - e2 -- k2 black
```

</details>

- From the SMA (A10), a wire along row 10 goes to E10. **E10 is the top end of C1** (the vertical capacitor from E9 to E4), and from F10 to K10 is **L1 (3.9 µH)**. Past K10 is the top end of **R1 (24 Ω)** (the vertical resistor from K9 to K4)
- GND is a wire along row 2 that joins the bottom end of C1 (E2), the bottom end of R1 (K2) and the GND of the SMA (09 → 02). **Keep the pins of C1 and R1 short**
- The load R1 is **a dummy load for measuring** (in practice, replace it with a load of around 24 Ω, such as an antenna, on the wire at K9)
- The values are **L1 3.9 µH (E12), C1 3.3 nF (E12), R1 24 Ω (E24)**. The coil is a small axial inductor. C is ceramic (C0G)

## Building it on a breadboard

Before making the perfboard fixture, you can build and try the same circuit on a breadboard.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/breadboard/06-l-match.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2b L matching network on a breadboard
board: half
parts:
  VNA:
    type: device
    at: top
    label: VNA (SMA cable end)
    pins: [GND, RF]
  C1: capacitor/ceramic a6 -t6 3.3n
  L1: inductor c6 c11 3.9u
  R1: resistor a11 -t11 24
wires:
  - VNA.GND -- -t1 black
  - VNA.RF -- e6 orange
```

</details>

- Column 6 is the input (the orange wire is the VNA's RF). **C1 (3.3 nF) goes from column 6 to the top − rail (GND), L1 (3.9 µH) crosses from column 6 to column 11, and R1 (24 Ω) goes from column 11 to GND**. The same C1 → L1 → R1 order as the schematic
- The top − rail is GND, and a black wire goes to the VNA's GND. Take the calibration on this breadboard, and keep the orange wire as it was during calibration ("Before measuring" of [03-nanovna/12-smith-chart/01-map.md](01-map.md))
- "R1 only" and "add L1" in the procedure below are made by pulling out and plugging in C1 and L1. For R1 only, move the orange wire to column 11

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the LiteVNA64 screen, and the NanoVNA-H4 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 500 kHz–2 MHz |
| Points | 151 |
| Calibration | SOLT (1-1). For the perfboard, Open / Short / Load **at the cable end (just before it plugs into the fixture's SMA)**. For the breadboard, take it **on the breadboard** ("Before measuring" of [03-nanovna/12-smith-chart/01-map.md](01-map.md)) |
| Display | Smith chart and SWR of S11. Marker at 1 MHz |

The procedure is to **add the parts one at a time and measure each time**:

0. Before building, measure L1 and C1 one at a time ("Before measuring" of [03-nanovna/12-smith-chart/01-map.md](01-map.md)). If the values are off from 3.9 µH and 3.3 nF, recalculate the equations above with those values and estimate the best frequency
1. R1 only (remove both the L1 wire and the C1 wire. On the breadboard, pull out C1 and L1 and move the RF wire to column 11): look at the 24 Ω point (Fig. 3)
2. Add L1 (move the RF wire back to column 6): the point moves up (Fig. 4)
3. Add C1: the point reaches the center (Fig. 5)

The following are **screens calculated from ideal models**.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/06-l-match-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 500k-2M 151
title: Fig. 3 Before matching — 24 Ω alone (z = 0.48, SWR 2.08)
dut:
  - series R 24
  - short
traces:
  - S11 smith
  - S11 swr
markers:
  - 1M
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/06-l-match-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 500k-2M 151
title: Fig. 4 Add L 3.9 µH in series — up the r = 0.48 circle
dut:
  - series L 3.9u
  - series R 24
  - short
traces:
  - S11 smith
  - S11 swr
markers:
  - 1M
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/06-l-match-3.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 500k-2M 151
title: Fig. 5 Add C 3.3 nF in shunt — down the g circle to center
dut:
  - shunt C 3.3n
  - series L 3.9u
  - series R 24
  - short
traces:
  - S11 smith
  - S11 swr
markers:
  - 700k
  - 1M
  - 1.4M
```

</details>

- The move from Fig. 3 to Fig. 4 is **the series L**: up, with the real part staying 24 Ω (24 + j24.5 Ω). The move from Fig. 4 to Fig. 5 is **the shunt C**: along the g circle to the center
- The SWR of Fig. 5 is **nearly 1 at 1 MHz** and rises away from that frequency. **A match is perfect at only one frequency**. The SWR stays at 1.5 or less over **about 680 kHz–1.26 MHz** (calculated). In the figure, 700 kHz is 35 + j6.6 Ω (SWR 1.48) and 1.4 MHz is 49 − j34 Ω (SWR 1.96)

## Values to check

Calculated values (50 Ω reference).

| Stage | Z at 1 MHz | z | SWR |
| --- | --- | --- | --- |
| R1 only (Fig. 3) | 24 Ω | 0.48 | 2.08 |
| + L1 (Fig. 4) | 24 + j24.5 Ω | 0.48 + j0.49 | 2.69 |
| + C1 (Fig. 5) | 49.0 + j0.2 Ω | 0.98 + j0.00 | 1.02 |

- **In the reverse order the point does not arrive**: adding the shunt C first and then the series L usually does not reach the center. **The circle the point moves on** is fixed for each part, so the order of adding them matters
- The order of the 2 steps above is for **a load smaller than 50 Ω** (z < 1). **For a load larger than 50 Ω** (z > 1), it changes to **shunt first, then series** (the idea is the same, with left and right swapped)
- When you measure the real circuit, **the best frequency may be a little off from 1 MHz**. The main cause is the tolerance of the parts (coils are often ±10 %). The inductance of the pins and wires (tens of nH) is about 1 % of 3.9 µH and has little effect at 1 MHz. To correct the offset, change L1 or C1 to the neighboring E12 value (3.3 µH, 4.7 µH, 2.7 nF, 3.9 nF) and pick the one with the smaller SWR

## Verification with LTspice

In `sim/06-l-match.cir`, the `dut:` models of the figures were run through an AC analysis in LTspice (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice puts on a coil is fixed at 1 µΩ).
This compares ideal models with each other, not with measurements.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 1 MHz | SWR | 2.08 | 2.08 | Agrees |
| Fig. 4 | 1 MHz | SWR | 2.69 | 2.69 | Agrees |
| Fig. 5 | 700 kHz | SWR | 1.48 | 1.48 | Agrees |
| Fig. 5 | 1 MHz | SWR | 1.02 | 1.02 | Agrees |
| Fig. 5 | 1.4 MHz | SWR | 1.96 | 1.96 | Agrees |

</details>

All 5 points agree with the readings in the figures.

## Sources

Original work. The equation for the values of an L matching network (Q = √(R_high / R_low − 1)) follows content common to textbooks on matching networks.

See also: [Impedance matching (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E3%82%A4%E3%83%B3%E3%83%94%E3%83%BC%E3%83%80%E3%83%B3%E3%82%B9%E6%95%B4%E5%90%88), [Smith chart (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E3%82%B9%E3%83%9F%E3%82%B9%E3%83%81%E3%83%A3%E3%83%BC%E3%83%88)
