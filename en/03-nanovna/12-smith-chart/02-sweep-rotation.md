---
book: nanovna
chapter: 12
id: 12-2
title: Sweeping the Frequency Turns the Point — Series L Clockwise on the Upper Half, C on the Lower Half
tier: 100
source: 自作
board: BB
device: LV64
ja: 60adccca7f7ec7799fa9efebc7592e396dbb159a
---

# 12-2 Sweeping the Frequency Turns the Point — Series L Clockwise on the Upper Half, C on the Lower Half

The points of 12-1 were resistors that do not move when the frequency changes, or pure coils and capacitors that go around the rim. A real load is
a resistor with a coil or a capacitor **in series**. In this exercise you see that **when you put a coil or a capacitor in series with a 50 Ω resistor and sweep the frequency**,
the point moves **clockwise** on **the R = 50 Ω circle** (the circle where the real part of z is 1). Finally, you confirm that with both a coil and a capacitor,
the point crosses the real axis at the resonant frequency.

> **The figures in this chapter are screens calculated from ideal models, not measured on hardware.**

## Rules of motion

- **As the frequency rises, the point always moves clockwise** (in every Smith figure, a sweep seen from the load side moves this way)
- Adding a part in series that does not change the resistance **keeps the real part r constant and moves only the imaginary part x**. That is, the point moves **on that r circle**
- A coil has x = ωL / 50 (ω is omega), which **grows in proportion** to the frequency. It starts at 0 (the real axis) and goes along the upper half of the circle toward the right end of the real axis (∞)
- A capacitor has x = −1 / (50 ωC), more negative the lower the frequency. It starts near the right end of the circle (∞) at low frequency and comes back along the lower half toward the real axis

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the LiteVNA64 screen, and the NanoVNA-H4 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

Put the 3 loads side by side on one breadboard, and measure them one at a time by moving the VNA's RF wire to the column of the load to measure (the wiring diagram is Fig. 4).
Each vna figure is preceded by a schematic of that load alone. The frequency stops at 3 MHz (the range where the breadboard parasitics do not show. The reason is in the sweep settings of [03-nanovna/12-smith-chart/01-map.md](01-map.md)).

| Item | Value |
| --- | --- |
| Range | 100 kHz–3 MHz (Fig. 1, Fig. 2), 300 kHz–3 MHz (Fig. 3) |
| Points | 101 |
| Calibration | Take the Open / Short / Load of SOLT (1-1) **on the breadboard** (procedure in "Before measuring" of [03-nanovna/12-smith-chart/01-map.md](01-map.md)) |
| Display | Smith chart of S11 |

## A coil in series with 50 Ω

A load of 50 Ω with an 8.2 µH coil in series (Z = 50 + jωL). 50 Ω is not in E24, so it is made from **two 100 Ω in parallel**. The point turns from the center to the right along the upper half of **the R = 50 Ω circle** (the circle through the center).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/circuit/02-sweep-rotation-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Circuit of Fig. 1 (50 Ω from two 100 Ω, plus 8.2 µH)
parts:
  J1: sma 2,3 mirror
  G0: ground 2,4
  R1: resistor 5,3 9,3 100
  R2: resistor 5,1 9,1 100
  L1: inductor 9,3 9,5 8.2u
  G1: ground 9,5
wires:
  - J1.1 -- 5,3
  - J1.2 -- 2,4
  - 5,3 -- 5,1
  - 9,3 -- 9,1
style:
  pitch: 1.0
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/02-sweep-rotation-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 100k-3M 101
title: Fig. 1 50 Ω + 8.2 µH — top of r = 1, center to right
dut:
  - series R 50
  - series L 8.2u
  - short
traces:
  - S11 smith
markers:
  - 100k
  - 1M
  - 3M
```

</details>

## A capacitor in series with 50 Ω

A load of 50 Ω (two 100 Ω in parallel) with a 3.3 nF capacitor in series (Z = 50 − j / (ωC)). **The lower half of the same r = 1 circle**: it starts near the right end (x large and negative) at low frequency and approaches the center as the frequency rises.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/circuit/02-sweep-rotation-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Circuit of Fig. 2 (50 Ω from two 100 Ω, plus 3.3 nF)
parts:
  J1: sma 2,3 mirror
  G0: ground 2,4
  R1: resistor 5,3 9,3 100
  R2: resistor 5,1 9,1 100
  C1: capacitor 9,3 9,5 3.3n
  G1: ground 9,5
wires:
  - J1.1 -- 5,3
  - J1.2 -- 2,4
  - 5,3 -- 5,1
  - 9,3 -- 9,1
style:
  pitch: 1.0
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/02-sweep-rotation-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 100k-3M 101
title: Fig. 2 50 Ω + 3.3 nF — bottom of r = 1, right to center
dut:
  - series R 50
  - series C 3.3n
  - short
traces:
  - S11 smith
markers:
  - 100k
  - 1M
  - 3M
```

</details>

## Both a coil and a capacitor — resonance

A load of 24 Ω (E24) with 8.2 µH and 3.3 nF in series. **At the resonant frequency f0 = 1 / (2π √(LC)) ≈ 968 kHz** (π is pi), the reactances of the coil and the capacitor cancel, leaving a pure resistance of 24 Ω (z = 0.48).
Below f0 the load is capacitive (lower half), above it inductive (upper half), and **it crosses the real axis exactly at f0**. The point moves clockwise from bottom to top on the r = 0.48 circle.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/circuit/02-sweep-rotation-3.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Circuit of Fig. 3 (series resonance 24 Ω, 8.2 µH, 3.3 nF)
parts:
  J1: sma 2,3 mirror
  G0: ground 2,4
  R1: resistor 5,3 9,3 24
  L1: inductor 9,3 13,3 8.2u
  C1: capacitor 13,3 13,5 3.3n
  G1: ground 13,5
wires:
  - J1.1 -- 5,3
  - J1.2 -- 2,4
style:
  pitch: 1.0
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/02-sweep-rotation-3.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 300k-3M 101
title: Fig. 3 24 Ω + 8.2 µH + 3.3 nF in series, up r = 0.48
dut:
  - series R 24
  - series L 8.2u
  - series C 3.3n
  - short
traces:
  - S11 smith
markers:
  - 500k
  - 968k
  - 1.5M
  - 3M
```

</details>

- The frequency where the point crosses the real axis is the resonant frequency, and the resistance there is the series resistance itself (24 Ω). **You can read the resonant frequency and the loss resistance from one point on the Smith chart**
- The self-resonant frequency of a part (Chapter 4) is read the same way, as "the frequency that crosses the real axis"
- If the sweep is too wide, the circle crowds near the real axis and is hard to read. **To look at a resonance, use a range of about 3–5 times either side of f0**

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/breadboard/02-sweep-rotation.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 4 Three loads on a breadboard (Fig. 1 selected)
board: half
parts:
  VNA:
    type: device
    at: top
    label: VNA (SMA cable end)
    pins: [GND, RF]
  R1: resistor b3 b7 100
  R2: resistor d3 d7 100
  L1: inductor a7 -t7 8.2u
  R3: resistor b11 b15 100
  R4: resistor d11 d15 100
  C1: capacitor/ceramic a15 -t15 3.3n
  R5: resistor b19 b23 24
  L2: inductor d23 d27 8.2u
  C2: capacitor/ceramic a27 -t27 3.3n
wires:
  - VNA.GND -- -t1 black
  - VNA.RF -- e3 orange
```

</details>

- One load per column: **Fig. 1 (50 Ω + 8.2 µH) is column 3, Fig. 2 (50 Ω + 3.3 nF) is column 11, and Fig. 3 (24 Ω + 8.2 µH + 3.3 nF) is column 19**. The one orange wire selects the load: move it to row e of the column of the load to measure
- 50 Ω is **two 100 Ω in parallel** (R1 and R2, R3 and R4). The 2 resistors span the same 2 columns (columns 3 and 7, columns 11 and 15). From there the coil L1 or the capacitor C1 goes to the top − rail (GND)
- The load of Fig. 3 runs sideways from column 19 in the order **R5 24 Ω → L2 8.2 µH → C2 3.3 nF → GND** (columns 23 and 27 are the joints between parts)
- The top − rail is GND, and a black wire connects it to the VNA's GND. Take the calibration on this breadboard, and keep the orange wire as it was during calibration ("Before measuring" of [03-nanovna/12-smith-chart/01-map.md](01-map.md))
- Measure the coils L1, L2 and the capacitors C1, C2 one at a time before plugging them in and write down the values (same section). If a point is off from the figure, first recalculate with these values

## Values to check

Calculated values (50 Ω reference).

| Figure | Frequency | Z | z | Motion |
| --- | --- | --- | --- | --- |
| Fig. 1 (50 Ω + 8.2 µH) | 100 kHz | 50 + j5.2 Ω | 1 + j0.10 | just above the center |
| | 1 MHz | 50 + j51.5 Ω | 1 + j1.03 | near the top of the circle |
| | 3 MHz | 50 + j154.6 Ω | 1 + j3.09 | heading to the right end |
| Fig. 2 (50 Ω + 3.3 nF) | 100 kHz | 50 − j482.3 Ω | 1 − j9.65 | near the right end |
| | 1 MHz | 50 − j48.2 Ω | 1 − j0.96 | around the bottom of the circle |
| | 3 MHz | 50 − j16.1 Ω | 1 − j0.32 | just below the center |
| Fig. 3 (24 Ω + L + C) | 968 kHz (resonance) | 24 Ω | 0.48 | real axis, left of center |

- Multiplying the frequency by 30 multiplies the imaginary part of z by 30 for the coil (0.10 → 3.09) and by 1/30 for the capacitor (−9.65 → −0.32). **Both move on the r = 1 circle: the coil from the center to the right end, the capacitor from the right end to the center**
- In Fig. 1 and Fig. 2, 50 Ω is in series, so **the real part stays 1 at every frequency** (the point does not leave the r = 1 circle)

## Verification with LTspice

In `sim/02-sweep-rotation.cir`, the `dut:` models of the figures were run through an AC analysis in LTspice (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice puts on a coil is fixed at 1 µΩ).
This compares ideal models with each other, not with measurements.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 1 | 100 kHz | Z | 50.0 Ω + j5.2 Ω | 50.0 Ω + j5.2 Ω | Agrees |
| Fig. 1 | 1 MHz | Z | 50.0 Ω + j51.5 Ω | 50.0 Ω + j51.5 Ω | Agrees |
| Fig. 1 | 3 MHz | Z | 50.0 Ω + j154.6 Ω | 50.0 Ω + j154.6 Ω | Agrees |
| Fig. 2 | 100 kHz | Z | 50.0 Ω − j482.3 Ω | 50.0 Ω − j482.3 Ω | Agrees |
| Fig. 2 | 1 MHz | Z | 50.0 Ω − j48.2 Ω | 50.0 Ω − j48.2 Ω | Agrees |
| Fig. 2 | 3 MHz | Z | 50.0 Ω − j16.1 Ω | 50.0 Ω − j16.1 Ω | Agrees |
| Fig. 3 | 500 kHz | Z | 24.0 Ω − j70.7 Ω | 24.0 Ω − j70.7 Ω | Agrees |
| Fig. 3 | 968 kHz | Z | 24.0 Ω + j0.1 Ω | 24.0 Ω + j0.1 Ω | Agrees |
| Fig. 3 | 1.5 MHz | Z | 24.0 Ω + j45.1 Ω | 24.0 Ω + j45.1 Ω | Agrees |
| Fig. 3 | 3 MHz | Z | 24.0 Ω + j138.5 Ω | 24.0 Ω + j138.5 Ω | Agrees |

</details>

All 10 points agree with the readings in the figures.

## Sources

Original work.

See also: [Smith chart (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/スミスチャート)
