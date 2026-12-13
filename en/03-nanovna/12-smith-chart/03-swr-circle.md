---
book: nanovna
chapter: 12
id: 12-3
title: The Γ Circle and SWR — the Load's SWR Is the Distance from the Center, and Adding Line Goes Around the Circle
tier: 100
source: 自作
board: BB
device: LV64
ja: 836eadd568677c1c6eb7bdd05b0c0aa429662749
---

# 12-3 The Γ Circle and SWR — the Load's SWR Is the Distance from the Center, and Adding Line Goes Around the Circle

The **distance from the center of the Smith chart is |Γ|** (gamma), and it corresponds one to one to SWR = (1 + |Γ|) / (1 − |Γ|). In other words, **every point on a circle centered on the center has the same SWR**.
In this exercise you add a 50 Ω line in front of a load and see that **making the line longer hardly changes the SWR: the point only goes around the circle**.
This is why the SWR of an antenna is the same whether you measure it at the far end of the cable (on the instrument side) or at the base of the antenna, as long as the loss is small.

The line is not a coaxial cable but an **artificial line made of coils and capacitors arranged as a ladder**.
A coax that is half a wavelength at 3 MHz (velocity factor 0.66) is about 33 m long and cannot be handled on the bench, but an artificial line fits on a breadboard.
One stage of a 2.2 µH coil and an 820 pF capacitor works like a short line with **characteristic impedance √(L / C) ≈ 51.8 Ω and delay √(LC) ≈ 42.5 ns**.
Four stages give a delay of 170 ns, **the same length as about 34 m of coax**.

> **The figures in this chapter are screens calculated from an ideal model and have not been measured on hardware.** The artificial line leaves out the loss of the parts, so on the real thing the circle spirals slowly in toward the center.

## The circle and SWR

| \|Γ\| | SWR | Reflected power |
| --- | --- | --- |
| 0 | 1.00 | 0 % |
| 0.1 | 1.22 | 1 % |
| 0.333 | 2.00 | 11 % |
| 0.5 | 3.00 | 25 % |
| 0.6 | 4.00 | 36 % |
| 1 | ∞ | 100 % |

- The rim is SWR = ∞. The closer to the center, the smaller the SWR, and **the center is 1**
- For example, a 100 Ω load (z = 2) is 1/3 of the way to the right of the center. SWR = 2. On the opposite side at the same distance, 25 Ω (z = 0.5) also has SWR = 2
- **The value of r where the SWR circle crosses the right half of the real axis is the SWR itself** (the SWR = 2 circle passes through r = 2, and through r = 0.5 on the opposite side)

## Schematic of the artificial line

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/circuit/03-swr-circle-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 4-stage artificial line and 100 Ω
parts:
  J1: sma 2,3 mirror
  G0: ground 2,4
  C1: capacitor 5,3 5,5 390p
  L1: inductor 5,3 9,3 2.2u
  C2: capacitor 9,3 9,5 820p
  L2: inductor 9,3 13,3 2.2u
  C3: capacitor 13,3 13,5 820p
  L3: inductor 13,3 17,3 2.2u
  C4: capacitor 17,3 17,5 820p
  L4: inductor 17,3 21,3 2.2u
  C5: capacitor 21,3 21,5 390p
  R1: resistor 25,3 25,5 100
  G1: ground 13,5
wires:
  - J1.1 -- 5,3
  - J1.2 -- 2,4
  - 5,5 -- 9,5
  - 9,5 -- 13,5
  - 13,5 -- 17,5
  - 17,5 -- 21,5
  - 21,3 -- 25,3
  - 21,5 -- 25,5
style:
  pitch: 1.0
```

</details>

- One stage is **a series coil L (2.2 µH) and a capacitor C (820 pF) to GND**. C1 and C5 at the two ends are half the value (390 pF, E12) (it is four π (pi) sections joined together, and the C of each end section is not shared with a neighbor)
- The part values are E12. √(2.2 µH / 820 pF) = 51.8 Ω, so it stands in for a 50 Ω line
- The artificial line **does not pass frequencies above about 7.5 MHz** (cutoff 1 / (π√(LC))). Up to 3 MHz it works as a line, but the higher the frequency, the more the characteristic impedance shifts and the SWR moves a little (table below)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/breadboard/03-swr-circle-1.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 4-stage line and 100 Ω on a breadboard (Fig. 3, 8)
board: half
parts:
  VNA:
    type: device
    at: top
    label: VNA (SMA cable end)
    pins: [GND, RF]
  C1: capacitor/ceramic a6 -t6 390p
  L1: inductor c6 c11 2.2u
  C2: capacitor/ceramic a11 -t11 820p
  L2: inductor d11 d16 2.2u
  C3: capacitor/ceramic a16 -t16 820p
  L3: inductor c16 c21 2.2u
  C4: capacitor/ceramic a21 -t21 820p
  L4: inductor d21 d26 2.2u
  C5: capacitor/ceramic a26 -t26 390p
  R1: resistor b26 b29 100
wires:
  - VNA.GND -- -t1 black
  - VNA.RF -- e6 orange
  - -t29 -- a29 black
```

</details>

- Column 6 is the input. **The coils L1 to L4 span sideways through columns 6 → 11 → 16 → 21 → 26, and the capacitors C1 to C5 of each column go down to the top − rail (GND)**. The coils go alternately into rows c and d (so that two pins do not share one hole)
- The load R1 (100 Ω) spans from column 26 to column 29, and a black wire goes from column 29 to GND. **For Fig. 8 (open end), just remove R1**
- The top − rail is GND and connects to the GND of the VNA with a black wire. The orange wire is the RF of the VNA and goes to row e of column 6
- The coils are small axial inductors (2.2 µH), and the capacitors are ceramic (820 pF and 390 pF, C0G preferred). The more evenly matched the stage values, the cleaner the circle.
  **Measure the coils and capacitors one by one before inserting them** ("Before measuring" in [03-nanovna/12-smith-chart/01-map.md](01-map.md)), and pick 4 coils (8 for 8 stages) with close values
- Do not put the body ends of neighboring coils too close together (they couple through the magnetic field and the L of the stage changes). Insert them alternately in rows c and d, as in the figure
- The frequency is up to 3 MHz. The stray capacitance of the breadboard (about 2.5 pF) is small compared with 820 pF and hardly changes the values of the line

## Sweep settings

The instrument is a VNA. The figures in this book follow the LiteVNA64 screen, and the NanoVNA-H4 measures it with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 100 kHz–3 MHz |
| Points | 201 (enough points for a smooth circle) |
| Calibration | Take the Open / Short / Load of SOLT (1-1) **on the breadboard** (procedure in "Before measuring" of [03-nanovna/12-smith-chart/01-map.md](01-map.md)). The reference plane is the tip of the orange wire, and the artificial line and load beyond it are what is measured |
| Display | Smith chart and SWR of S11 |

## Going around the circle with line in front of 100 Ω

The load is 100 Ω at the end of the 4-stage artificial line. It **goes once around at half a wavelength (about 2.92 MHz)**. The SWR trace stays near 2.0 (1.8 to 2.0) at every frequency.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/03-swr-circle-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 100k-3M 201
title: Fig. 3 4-stage line, 100 Ω — one turn, SWR stays near 2
dut:
  - shunt C 390p
  - series L 2.2u
  - shunt C 820p
  - series L 2.2u
  - shunt C 820p
  - series L 2.2u
  - shunt C 820p
  - series L 2.2u
  - shunt C 390p
  - series R 100
  - short
traces:
  - S11 smith
  - S11 swr 0.25
markers:
  - 780k
  - 1.47M
  - 2.92M
```

</details>

- **At λ (lambda)/4, 1.47 MHz, the point is on the opposite side of the center** (100 Ω → 27.9 Ω). A λ/4 line turns z into **1/z**. z = 2 goes to z ≈ 0.5
  (an ideal line would give 25 Ω. The characteristic impedance of the artificial line rises to 52.8 Ω at this frequency, so it is 52.8² / 100 = 27.9 Ω)
- At λ/2, 2.92 MHz, it returns to the original position (100 Ω). **A λ/2 line shows the load as it is**
- The radius of the circle (SWR) hardly changes. **The SWR is set by the load and does not change with the length of the line** (on an ideal lossless line it is exactly constant. On the artificial line it moves a little between 1.79 and 2.00)

## Making the line twice as long

With the same load and 8 stages of artificial line, it **goes twice around the same circle** (because the half wavelength shrinks to about 1.47 MHz).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/circuit/03-swr-circle-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 4 8-stage artificial line and 100 Ω
parts:
  J1: sma 2,3 mirror
  G0: ground 2,4
  C1: capacitor 5,3 5,5 390p
  L1: inductor 5,3 9,3 2.2u
  C2: capacitor 9,3 9,5 820p
  L2: inductor 9,3 13,3 2.2u
  C3: capacitor 13,3 13,5 820p
  L3: inductor 13,3 17,3 2.2u
  C4: capacitor 17,3 17,5 820p
  L4: inductor 17,3 21,3 2.2u
  C5: capacitor 21,3 21,5 820p
  L5: inductor 21,3 25,3 2.2u
  C6: capacitor 25,3 25,5 820p
  L6: inductor 25,3 29,3 2.2u
  C7: capacitor 29,3 29,5 820p
  L7: inductor 29,3 33,3 2.2u
  C8: capacitor 33,3 33,5 820p
  L8: inductor 33,3 37,3 2.2u
  C9: capacitor 37,3 37,5 390p
  R1: resistor 41,3 41,5 100
  G1: ground 13,5
wires:
  - J1.1 -- 5,3
  - J1.2 -- 2,4
  - 5,5 -- 9,5
  - 9,5 -- 13,5
  - 13,5 -- 17,5
  - 17,5 -- 21,5
  - 21,5 -- 25,5
  - 25,5 -- 29,5
  - 29,5 -- 33,5
  - 33,5 -- 37,5
  - 37,3 -- 41,3
  - 37,5 -- 41,5
style:
  pitch: 1.0
```

</details>

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/breadboard/03-swr-circle-2.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 5 8-stage line and 100 Ω (full-size board)
board: full
parts:
  VNA:
    type: device
    at: top
    label: VNA (SMA cable end)
    pins: [GND, RF]
  C1: capacitor/ceramic a6 -t6 390p
  L1: inductor c6 c11 2.2u
  C2: capacitor/ceramic a11 -t11 820p
  L2: inductor d11 d16 2.2u
  C3: capacitor/ceramic a16 -t16 820p
  L3: inductor c16 c21 2.2u
  C4: capacitor/ceramic a21 -t21 820p
  L4: inductor d21 d26 2.2u
  C5: capacitor/ceramic a26 -t26 820p
  L5: inductor c26 c31 2.2u
  C6: capacitor/ceramic a31 -t31 820p
  L6: inductor d31 d36 2.2u
  C7: capacitor/ceramic a36 -t36 820p
  L7: inductor c36 c41 2.2u
  C8: capacitor/ceramic a41 -t41 820p
  L8: inductor d41 d46 2.2u
  C9: capacitor/ceramic a46 -t46 390p
  R1: resistor b46 b49 100
wires:
  - VNA.GND -- -t1 black
  - VNA.RF -- e6 orange
  - -t49 -- a49 black
  - -t32 -- -t35 black
```

</details>

- 8 stages do not fit on a half-size board (30 columns), so build it on a **full-size breadboard (63 columns)**. The arrangement is the same as Fig. 2: the coils span columns 6 → 11 → … → 46, and R1 (100 Ω) goes from column 46 to column 49
- The C at each joint between stages is 820 pF, and only the two ends (columns 6 and 46) are 390 pF
- On some full-size breadboards the rails are split into left and right halves at the center. This figure uses columns 1 to 49 of the top − rail, so **bridge the center (between columns 32 and 35) with a black wire** (not needed if the rail is not split)

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/03-swr-circle-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 100k-3M 201
title: Fig. 6 8-stage line and 100 Ω — twice around the same circle
dut:
  - shunt C 390p
  - series L 2.2u
  - shunt C 820p
  - series L 2.2u
  - shunt C 820p
  - series L 2.2u
  - shunt C 820p
  - series L 2.2u
  - shunt C 820p
  - series L 2.2u
  - shunt C 820p
  - series L 2.2u
  - shunt C 820p
  - series L 2.2u
  - shunt C 820p
  - series L 2.2u
  - shunt C 390p
  - series R 100
  - short
traces:
  - S11 smith
  - S11 swr
markers:
  - 740k
  - 1.47M
  - 2.18M
  - 2.89M
```

</details>

## A line with an open end

Leave the end of the 4-stage artificial line open (remove R1 in Fig. 2). |Γ| = 1, so it **goes around the rim itself** (SWR ∞). At λ/4 (1.47 MHz) it reaches the left end (the same as a short).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/circuit/03-swr-circle-3.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 7 4-stage artificial line with the end open
parts:
  J1: sma 2,3 mirror
  G0: ground 2,4
  C1: capacitor 5,3 5,5 390p
  L1: inductor 5,3 9,3 2.2u
  C2: capacitor 9,3 9,5 820p
  L2: inductor 9,3 13,3 2.2u
  C3: capacitor 13,3 13,5 820p
  L3: inductor 13,3 17,3 2.2u
  C4: capacitor 17,3 17,5 820p
  L4: inductor 17,3 21,3 2.2u
  C5: capacitor 21,3 21,5 390p
  G1: ground 13,5
wires:
  - J1.1 -- 5,3
  - J1.2 -- 2,4
  - 5,5 -- 9,5
  - 9,5 -- 13,5
  - 13,5 -- 17,5
  - 17,5 -- 21,5
style:
  pitch: 1.0
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/03-swr-circle-3.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 100k-3M 201
title: Fig. 8 4-stage line with open end — once around the edge
dut:
  - shunt C 390p
  - series L 2.2u
  - shunt C 820p
  - series L 2.2u
  - shunt C 820p
  - series L 2.2u
  - shunt C 820p
  - series L 2.2u
  - shunt C 390p
  - open
traces:
  - S11 smith
markers:
  - 780k
  - 1.47M
  - 2.92M
```

</details>

- That a line with an open end **looks like a short** at λ/4 (the right end of the Smith chart moves to the left end) is a clue for measuring the electrical length of a line (Chapter 5)
- A line with a shorted end is the opposite: at λ/4 it looks open (right end)

## Values to check

Calculated values (4-stage artificial line, 2.2 µH and 820 pF, 390 pF at both ends, load 100 Ω).

| Frequency | Position | Zin | SWR |
| --- | --- | --- | --- |
| 780 kHz (λ/8) | lower arc | 41.0 − j28.3 Ω | 1.91 |
| 1.47 MHz (λ/4) | left of center | 27.9 Ω | 1.79 |
| 2.92 MHz (λ/2) | right of center | 100 Ω | 2.00 |

- The line with an open end is −j47.9 Ω at 780 kHz (lower rim, looks like a capacitor), 0 Ω at 1.47 MHz (left end), and −j3.0 kΩ at 2.92 MHz (just short of the right end)
- 8 stages (Fig. 6) give 27.1 Ω at 740 kHz (λ/4) and 100 Ω at 1.47 MHz (λ/2). **Doubling the stages halves the frequency at which the same point is reached**

## Verification with LTspice

In `sim/03-swr-circle.cir`, the `dut:` models of the figures were run through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 780 kHz | SWR | 1.91 | 1.91 | Agrees |
| Fig. 3 | 1.47 MHz | SWR | 1.79 | 1.79 | Agrees |
| Fig. 3 | 2.92 MHz | SWR | 2.00 | 2.00 | Agrees |
| Fig. 6 | 740 kHz | SWR | 1.85 | 1.85 | Agrees |
| Fig. 6 | 1.47 MHz | SWR | 2.00 | 2.00 | Agrees |
| Fig. 6 | 2.18 MHz | SWR | 1.71 | 1.71 | Agrees |
| Fig. 6 | 2.89 MHz | SWR | 2.00 | 2.00 | Agrees |

</details>

All 7 points agree with the figure readings.

## Sources

Original work. The transformation by a λ/4 line (Zin = Z0² / ZL) and the artificial line made of an LC ladder (constant-k π sections) are based on material common to textbooks on transmission lines and filters.

See also: [Smith chart (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/スミスチャート), [Standing wave ratio (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/定在波比), [Lessons In Electric Circuits Vol. II, Chapter 14 (Transmission Lines)](https://www.ibiblio.org/kuphaldt/electricCircuits/AC/AC_14.html)
