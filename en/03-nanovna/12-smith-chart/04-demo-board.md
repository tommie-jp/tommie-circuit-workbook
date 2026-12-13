---
book: nanovna
chapter: 12
id: 12-4
title: Smith Chart Demo Board — Swap Between 8 Loads and Measure One Point at a Time
tier: 100
source: 自作
board: [PF, BB]
device: LV64
ja: cf8dae5311161066797a5a1cb873cf91b5ec5e4f
---

# 12-4 Smith Chart Demo Board — Swap Between 8 Loads and Measure One Point at a Time

A fixture for checking the Smith chart read in 12-1 to 12-3 with **points you measure yourself**. **Eight loads**
(Open, Short, 51 Ω, 24 Ω, 100 Ω, a coil, a capacitor, 51 Ω + coil) are soldered onto a perfboard with one edge SMA, and a 2-pin jumper **connects only one of them to the SMA**.
Each time you move the jumper, the point jumps to another place on the chart; watching this teaches you the relation between position and value by feel.

> **The screens in this chapter's figures are calculated from an ideal model and have not been measured on hardware.** A Touchstone file measured on the fixture overlays the same screen when written in the fence's `data:`.
> The measurement frequency is **up to 3 MHz** (marker at 1 MHz). In this range, on the perfboard fixture or on a breadboard, the points are expected to **land at the same positions as the ideal in the figures** (an estimate before building and checking it yourself. The size of the parasitics is in "Why stop at 3 MHz" below).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/circuit/04-demo-board.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Demo board circuit (close only one JP)
points:
  open: 5,5
parts:
  J1: sma 2,3 mirror
  G0: ground 2,4
  JP1: switch 5,3 open
  JP2: switch 8,3 8,5
  G2: ground 8,5
  JP3: switch 11,3 11,5
  R1: resistor 11,5 11,8 51
  G3: ground 11,8
  JP4: switch 14,3 14,5
  R2: resistor 14,5 14,8 24
  G4: ground 14,8
  JP5: switch 17,3 17,5
  R3: resistor 17,5 17,8 100
  G5: ground 17,8
  JP6: switch 20,3 20,5
  L1: inductor 20,5 20,8 8.2u
  G6: ground 20,8
  JP7: switch 23,3 23,5
  C1: capacitor 23,5 23,8 3.3n
  G7: ground 23,8
  JP8: switch 26,3 26,5
  R4: resistor 26,5 26,7 51
  L2: inductor 26,7 26,10 8.2u
  G8: ground 26,10
wires:
  - J1.1 -- 5,3
  - 5,3 -- 8,3
  - 8,3 -- 11,3
  - 11,3 -- 14,3
  - 14,3 -- 17,3
  - 17,3 -- 20,3
  - 20,3 -- 23,3
  - 23,3 -- 26,3
  - J1.2 -- 2,4
notes:
  - text 5,6 small center: Open
  - text 8,6 small center: Short
  - text 11,9 small center: 51 Ω
  - text 14,9 small center: 24 Ω
  - text 17,9 small center: 100 Ω
  - text 20,9 small center: L
  - text 23,9 small center: C
  - text 26,11 small center: R + L
style:
  pitch: 1.0
```

</details>

- The center conductor of J1 is the **common line (bus)**. JP1 to JP8 are 2-pin jumpers, and **only one is closed at a time** (closing two puts the loads in parallel)
- JP1 is Open (closing it attaches nothing). JP2 is Short (closing it connects straight to ground). For the others, closing the JP **attaches that load to the end of J1**
- The loads behind open JPs are **disconnected**, and only one JP pin (less than a few pF) is attached to the bus. At 3 MHz this is too small to see

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/perfboard/04-demo-board.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Demo board (perfboard, edge SMA and 8 JPs)
unused: [JP1.1]
points:
  GND: 011
parts:
  J1: sma/female-edge a10 011 09
  JP1: sip2 c11 r90
  JP2: sip2 h11 r90
  JP3: sip2 m11 r90
  JP4: sip2 r11 r90
  JP5: sip2 e10 r90
  JP6: sip2 j10 r90
  JP7: sip2 o10 r90
  JP8: sip2 t10 r90
  R1: resistor m12 m17 51
  R2: resistor r12 r17 24
  R3: resistor e8 e3 100
  L1: inductor j8 j3 8.2u
  C1: capacitor/ceramic o8 o3 3.3n
  R4: resistor t8 t5 51
  L2: inductor u5 u2 8.2u
wires:
  - a10 -- c10
  - c10 -- e10
  - e10 -- h10
  - h10 -- j10
  - j10 -- m10
  - m10 -- o10
  - o10 -- r10
  - r10 -- t10
  - h11 -- h18 black
  - m11 -- m12
  - r11 -- r12
  - m17 -- m18 black
  - r17 -- r18 black
  - 011 -- 018 black
  - 018 -- h18 black
  - h18 -- m18 black
  - m18 -- r18 black
  - 09 -- 02 black
  - e9 -- e8
  - j9 -- j8
  - o9 -- o8
  - t9 -- t8
  - t5 -- u5
  - e3 -- e2 black
  - j3 -- j2 black
  - o3 -- o2 black
  - 02 -- e2 black
  - e2 -- j2 black
  - j2 -- o2 black
  - o2 -- u2 black
```

</details>

- **The SMA is an edge connector** (the same as 3-1): solder its recessed arms to the copper at the edge of the perfboard (column 0) and pass the center conductor through A10. The GND at the left edge (09 and 011) goes with black wires to the top GND (018) and the bottom GND (02)
- The **bus** is the white wire on row 10 and **passes one pin of each JP** (JP1 to JP4 in columns C, H, M and R, JP5 to JP8 in columns E, J, O and T). The upper 4 (JP1 to JP4) go up from row 11, and the lower 4 (JP5 to JP8) go down from row 9
- **The loads are soldered vertically**: rows 12 to 17 for the upper 4 and rows 8 to 3 for the lower 4. The GND wires are row 18 (top) and row 2 (bottom). Cut the leads short and lay the parts flat on the board
- **JP2 is a single wire to GND** (H11 → H18): Short. **JP1 has nothing attached** (only the pin at C11): Open
- **The load of JP8 is 51 Ω and 8.2 µH in series**: the resistor from T8 to T5 and the coil from U5 to U2 are joined by the wire between T5 and U5
- For the jumper, prepare just one **shorting plug to fit on a JP** (2.54 mm pitch) and move it around. **It is not drawn in the figure**
- The resistors are 1/4 W metal film (1 % tolerance). **51 Ω and 24 Ω are E24**, and so is 100 Ω. 51 Ω is 2 % above 50 Ω, but its SWR is 1.02, which is good enough to stand in for a Load
- **8.2 µH** (E12) is +j51.5 Ω at 1 MHz and **3.3 nF** (E12) is −j48.2 Ω. Both are parts of "almost ±j50 Ω". The coil is a small axial inductor (with short leads), and the capacitor is ceramic (C0G recommended)

## Building on a breadboard

Before making the perfboard fixture, you can also **try the same 8 loads on a breadboard**. In place of the jumpers (JP), **move one wire (orange) to the column of the chosen load**.

> **Frequency range.** A breadboard adds stray capacitance between columns (about 2.5 pF, [02-analog-discovery/08-breadboard-limits/02-row-capacitance.md](../../02-analog-discovery/08-breadboard-limits/02-row-capacitance.md)) and the inductance of the wire (about 43 nH for a 5 cm jumper, [02-analog-discovery/08-breadboard-limits/03-jumper-inductance.md](../../02-analog-discovery/08-breadboard-limits/03-jumper-inductance.md)).
> Up to 3 MHz, both are too small to see compared with the loads ("Why stop at 3 MHz" below).
> Take the calibration on the breadboard ("Sweep settings"). The reference plane moves to the tip of the orange wire, and the length of the wire is not part of what is measured.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/breadboard/04-demo-board.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2b Breadboard version, JP3 (51 Ω) selected
board: half
parts:
  VNA:
    type: device
    at: top
    label: VNA (SMA cable end)
    pins: [GND, RF]
  R1: resistor a8 -t8 51
  R2: resistor a11 -t11 24
  R3: resistor a14 -t14 100
  L1: inductor a17 -t17 8.2u
  C1: capacitor/ceramic a20 -t20 3.3n
  R4: resistor b23 b26 51
  L2: inductor a26 -t26 8.2u
wires:
  - VNA.GND -- -t1 black
  - VNA.RF -- e8 orange
  - -t5 -- a5 black
```

</details>

- One load per column: **JP1 Open is column 2 (nothing attached), JP2 Short is column 5 (a black wire to GND), JP3 51 Ω is column 8, JP4 24 Ω is column 11, JP5 100 Ω is column 14, JP6 8.2 µH is column 17, JP7 3.3 nF is column 20, and JP8 51 Ω + 8.2 µH is column 23 to column 26**
- **The only choice is the one orange wire**. Move the wire from the RF of the VNA to the column you want to measure (row e). The figure shows JP3 (column 8) selected; the top rail with the blue line is GND (a black wire to the GND of the VNA). Do not insert it into two columns at once (the loads would be in parallel)
- In JP8, **the 51 Ω in column 23 spans sideways to column 26, and the 8.2 µH in column 26 goes to GND**. To select it, use column 23 (row b)
- The parts have the same values as Fig. 2 for the perfboard
- At the end of the SMA cable, use an SMA board that converts to a pin header, or strip the end of the cable and split it into two wires (RF and GND)

## Sweep settings

The instrument is a VNA. The figures in this book follow the LiteVNA64 screen, and the NanoVNA-H4 measures it with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 100 kHz–3 MHz |
| Points | 101 |
| Calibration | SOLT (1-1). For the perfboard fixture, Open / Short / Load **at the end of the cable (just before it plugs into the SMA of the demo board)**. For the breadboard, take it **on the breadboard** ("Before measuring" in [03-nanovna/12-smith-chart/01-map.md](01-map.md)) |
| Display | Smith chart of S11. Put marker 1 at 1 MHz |

Procedure:

1. Connect the end of the calibrated cable firmly to the SMA of the demo board (without overtightening, 0-2). On a breadboard, insert the calibrated orange wire as it is into the chosen column.
   Measure the coils and capacitors one by one before soldering (inserting) them, and write down the values
2. **Close only one JP** (leave all the others open)
3. Put marker 1 at 1 MHz and write the Smith position and the Z reading into the table below
4. Change the JP and repeat. **When all 8 are measured, 8 points line up on the chart**

The following are **screens calculated from the ideal model**.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/04-demo-board-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 100k-3M 101
title: Fig. 3 JP1 Open — right end
dut: open
traces:
  - S11 smith
markers:
  - 1M
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/04-demo-board-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 100k-3M 101
title: Fig. 4 JP2 Short — left end
dut: short
traces:
  - S11 smith
markers:
  - 1M
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/04-demo-board-3.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 100k-3M 101
title: Fig. 5 JP3 51 Ω — center (SWR 1.02)
dut:
  - series R 51
  - short
traces:
  - S11 smith
markers:
  - 1M
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/04-demo-board-4.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 100k-3M 101
title: Fig. 6 JP4 24 Ω — left on the real axis (SWR 2.08)
dut:
  - series R 24
  - short
traces:
  - S11 smith
markers:
  - 1M
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/04-demo-board-5.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 100k-3M 101
title: Fig. 7 JP5 100 Ω — right on the real axis (SWR 2.0)
dut:
  - series R 100
  - short
traces:
  - S11 smith
markers:
  - 1M
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/04-demo-board-6.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 100k-3M 101
title: Fig. 8 JP6 8.2 µH — upper rim (+j51.5 Ω)
dut:
  - series L 8.2u
  - short
traces:
  - S11 smith
markers:
  - 1M
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/04-demo-board-7.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 100k-3M 101
title: Fig. 9 JP7 3.3 nF — lower rim (−j48.2 Ω)
dut:
  - series C 3.3n
  - short
traces:
  - S11 smith
markers:
  - 1M
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/04-demo-board-8.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 100k-3M 101
title: Fig. 10 JP8 51 Ω + 8.2 µH — r = 1 circle (51 + j51.5 Ω)
dut:
  - series R 51
  - series L 8.2u
  - short
traces:
  - S11 smith
markers:
  - 1M
```

</details>

## Why stop at 3 MHz

When you measure the loads on a breadboard, **a stray capacitance of 2.5 pF and a 43 nH inductance of a 5 cm wire are added, and the points rotate a little**.
Below are Smith charts calculated with a **model that adds these two to the load**. To see **what happens above 3 MHz**, only these 3 figures have the sweep widened to 30 MHz (markers at 3 MHz and 30 MHz).
**At 3 MHz the points are close to the ideal positions of the figures, and at 30 MHz the rotation is visible**. This is why the sweep of this exercise stops at 3 MHz.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/04-demo-board-9.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 1M-30M 101
title: Fig. 11 Breadboard Open — down from the right end (2.5 pF)
dut:
  - shunt C 2.5p
  - open
traces:
  - S11 smith
markers:
  - 3M
  - 30M
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/04-demo-board-10.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 1M-30M 101
title: Fig. 12 Breadboard Short — up from the left end (43 nH)
dut:
  - series L 43n
  - short
traces:
  - S11 smith
markers:
  - 3M
  - 30M
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/12-smith-chart/vna/04-demo-board-11.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
sweep: 1M-30M 101
title: Fig. 13 Breadboard 51 Ω — near center (2.5 pF and 43 nH)
dut:
  - series L 43n
  - shunt C 2.5p
  - series R 51
  - short
traces:
  - S11 smith
markers:
  - 3M
  - 30M
```

</details>

- **The model is an assumption**: 2.5 pF and 43 nH are just the values of the two exercises named in "Building on a breadboard", added on both sides of the load. The real parasitics change with the column used, the length of the wire and the leads of the parts. **These figures show a rough guide to the values, not measured values**
- Open rotates to a little below the right end (the capacitive side), and Short to a little above the left end (the inductive side). **The rotation is large at 30 MHz** (the 2.5 pF of Open is −j2.1 kΩ, and the 43 nH of Short is +j8.1 Ω)
- At 3 MHz, the 2.5 pF of Open is −j21 kΩ and the 43 nH of Short is +j0.8 Ω; neither can be told apart in the figures
- To measure above 3 MHz, **take the calibration (Open / Short / Load) again in the same column with the same wire length**; the reference plane moves to the base of the load and the parasitics disappear

## Values to check

Calculated values (1 MHz, reference 50 Ω). Compare them with the measured values.

| JP | Load | Ideal Z | z | \|Γ (gamma)\| | SWR | Place on the chart |
| --- | --- | --- | --- | --- | --- | --- |
| JP1 | Open | ∞ | ∞ | 1 | ∞ | right end |
| JP2 | Short | 0 Ω | 0 | 1 | ∞ | left end |
| JP3 | 51 Ω | 51 Ω | 1.02 | 0.010 | 1.02 | center |
| JP4 | 24 Ω | 24 Ω | 0.48 | 0.351 | 2.08 | left on the real axis |
| JP5 | 100 Ω | 100 Ω | 2 | 0.333 | 2.00 | right on the real axis |
| JP6 | 8.2 µH | +j51.5 Ω | +j1.03 | 1 | ∞ | upper rim |
| JP7 | 3.3 nF | −j48.2 Ω | −j0.96 | 1 | ∞ | lower rim |
| JP8 | 51 Ω + 8.2 µH | 51 + j51.5 Ω | 1.02 + j1.03 | 0.455 | 2.67 | on the r = 1 circle |

- **24 Ω and 100 Ω land at the same distance from the center (SWR 2), symmetric left and right**. If they are off, suspect the resistor values or the reference plane
- The real Open and Short rotate a little from the right and left ends, but up to 3 MHz this is expected to be hardly visible ("Why stop at 3 MHz" above)
- JP6 (8.2 µH) and JP7 (3.3 nF) are **near the rim** (a real coil has a little resistance, so it sits slightly inside the rim). **If these two points come at the top and bottom of the rim, you have confirmed that up is a coil and down is a capacitor**
- Also check that over the 100 kHz–3 MHz sweep the traces of JP6 and JP7 move **clockwise along the rim, upward and downward** (12-2)

## Verification with LTspice

In `sim/04-demo-board.cir`, the `dut:` models of the figures were run through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This is a comparison between ideal models, not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 5 | 1 MHz | Z | 51.0 Ω + j0.0 Ω | 51.0 Ω + j0.0 Ω | Agrees |
| Fig. 6 | 1 MHz | Z | 24.0 Ω + j0.0 Ω | 24.0 Ω + j0.0 Ω | Agrees |
| Fig. 7 | 1 MHz | Z | 100.0 Ω + j0.0 Ω | 100.0 Ω + j0.0 Ω | Agrees |
| Fig. 8 | 1 MHz | Z | 0.0 Ω + j51.5 Ω | 0.0 Ω + j51.5 Ω | Agrees |
| Fig. 9 | 1 MHz | Z | 0.0 Ω − j48.2 Ω | 0.0 Ω − j48.2 Ω | Agrees |
| Fig. 10 | 1 MHz | Z | 51.0 Ω + j51.5 Ω | 51.0 Ω + j51.5 Ω | Agrees |
| Fig. 11 | 3 MHz | Z | 0.0 Ω − j21.22 kΩ | 0.0 Ω − j21.22 kΩ | Agrees |
| Fig. 11 | 30 MHz | Z | 0.0 Ω − j2.12 kΩ | 0.0 Ω − j2.12 kΩ | Agrees |
| Fig. 12 | 3 MHz | Z | 0.0 Ω + j0.8 Ω | 0.0 Ω + j0.8 Ω | Agrees |
| Fig. 12 | 30 MHz | Z | 0.0 Ω + j8.1 Ω | 0.0 Ω + j8.1 Ω | Agrees |
| Fig. 13 | 3 MHz | Z | 51.0 Ω + j0.7 Ω | 51.0 Ω + j0.7 Ω | Agrees |
| Fig. 13 | 30 MHz | Z | 51.0 Ω + j6.9 Ω | 51.0 Ω + j6.9 Ω | Agrees |

</details>

## Sources

Original work.

See also: [Smith chart (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E3%82%B9%E3%83%9F%E3%82%B9%E3%83%81%E3%83%A3%E3%83%BC%E3%83%88), [Smith chart (Wikipedia)](https://en.wikipedia.org/wiki/Smith_chart)
