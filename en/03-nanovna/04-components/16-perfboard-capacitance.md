---
book: nanovna
chapter: 4
id: 4-16
title: Capacitance of perfboard wiring
tier: 100
source: 自作
board: [PF, BB]
device: H4
ja: dcbbd2c174ac73b500d4334d0a47e81927bdea25
---

# 4-16 Capacitance of perfboard wiring

Even **two wires that are not connected** on a perfboard form a capacitor when they run side by side.
This capacitance moves a homemade Open (3-4) away from an ideal open, adds to the small capacitors of a filter
(Chapter 6), and increases the leakage of an open switch (4-15). In the series fixture of 3-1, lay the wire from CH0
and the wire from CH1 side by side two holes apart, and read the capacitance between them from S21.

This exercise looks at S parameters, so it has no oscilloscope figure (the figures are VNA screens).

## Schematic

An equivalent circuit that draws the capacitance between the two wires as a capacitor C1. No part is inserted.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/16-perfboard-capacitance.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Two parallel wires are a small capacitor (equivalent)
parts:
  J1: sma 2,2 mirror CH0
  C1: capacitor 4,2 6,2 0.5p
  J2: sma 8,2 CH1
  G1: ground 2,3
  G2: ground 8,3
wires:
  - J1.1 -- 4,2
  - 6,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
notes:
  - text 5,1 center: wire-to-wire capacitance
```

</details>

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/perfboard/16-perfboard-capacitance.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Two wires two holes apart (not connected)
unused: [J1.1, J2.1]
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
wires:
  - a10 -- m10
  - x10 -- x12
  - x12 -- d12
  - 09 -- y9 black
notes:
  - box d12 m10 blue
  - text h20: 10 holes side by side (about 2.3 cm)
```

</details>

- The wires on row 10 (CH0 side) and row 12 (CH1 side) run side by side for 10 holes, columns d–m, two holes (5.08 mm) apart.
  **The two wires are not connected anywhere**. Both are 0.5 mm tinned wire laid along the perfboard
- First measure **the fixture without the wires (SMA connectors only)**. The leakage between the SMA connectors ("nothing
  inserted" in 3-1) is the reference, and what the wires add is the capacitance between them
- Also measure with a spacing of one hole (2.54 mm, row 11 instead of row 12) and compare
- One end of each wire is floating. Leaving the parts unconnected is the point of this exercise, so the center
  conductors of J1 and J2 are listed in `unused:` to keep them out of the check's (ERC) "not connected" warning

## Comparing with a breadboard

Measure **two adjacent columns of a breadboard** the same way and compare. A breadboard column is a long metal strip that
runs about 1.5 cm alongside the strip of the next column. The facing metal is much wider than two thin perfboard wires.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/breadboard/16-perfboard-capacitance.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 3 CH0 and CH1 wires in adjacent columns (not connected)
board: half
parts:
  P0:
    type: device
    at: top
    label: CH0 (SMA breakout)
    pins: [GND, RF]
  P1:
    type: device
    at: top
    label: CH1 (SMA breakout)
    pins: [GND, RF]
wires:
  - P0.GND -- -t1 black
  - P1.GND -- -t2 black
  - P0.RF -- e10 orange
  - P1.RF -- e11 yellow
```

</details>

- Columns 10 and 11 are **not connected anywhere**. Keep the wires from the SMA breakout boards to 5 cm or less, and insert the two wires apart from each other
- Calibration and sweep settings are the same as for the perfboard. First measure without the wires (breakout boards only) as the reference
- 2.5 pF is the value of the capacitance between columns in [8-2 of the Analog Discovery book](../../02-analog-discovery/08-breadboard-limits/02-row-capacitance.md) (an assumption).
  Work out C from the measured |S21| with the same equation as 4-9, and compare it with the perfboard's about 0.5 pF
- In 8-7 (perfboard), the input capacitance of the AD3 hid this difference. In the 50 Ω system of the VNA, **the difference shows up directly in S21**

Calculated values (series fixture, S21 = 100 / (100 + 1/(jωC)), ω (omega)).

| Frequency | Perfboard, 2 holes (0.5 pF) | Perfboard, 1 hole (0.7 pF) | Breadboard (2.5 pF) |
| --- | --- | --- | --- |
| 10 MHz | −50.1 dB | −47.1 dB | −36.1 dB |
| 100 MHz | −30.1 dB | −27.1 dB | −16.2 dB |
| 300 MHz | −20.6 dB | −17.7 dB | −7.4 dB |

- The 0.7 pF for one hole is an estimate from the equation above with D = 2.54 mm (arccosh(5.08) ≈ 2.31, C' ≈ 0.30 pF/cm) and a length of about 2.3 cm
- At 100 MHz the breadboard **leaks about 14 dB (5 times) more** than the perfboard.
  Read it at 100 MHz. At 300 MHz the inductance of the breakout board's wires adds in, and the comparison is no longer of capacitance alone
- On a copper-clad board there is a GND plane under the wires, so less leaks to the facing wire. The capacitance between an island and the GND plane is in 3-11, and the difference made by taking GND from a plane is in 9-3

## Estimating the capacitance

The capacitance per meter of two parallel wires (diameter d, center spacing D) is

```text
C' = π ε0 εeff / arccosh(D / d)
```

With d = 0.5 mm and D = 5.08 mm, arccosh(10.2) ≈ 3.01. Half of the wire touches air and half touches the board
(paper phenolic or glass epoxy, relative permittivity 4–5), so assume εeff ≈ 2.5 (ε is epsilon). Then
C' ≈ 23 pF/m = 0.23 pF/cm. Over the roughly 2.3 cm side by side (9 gaps between 10 holes) this gives **about 0.5 pF** (an estimate).

## Sweep settings

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz |
| Points | 201 |
| Calibration | SOLT. Open / Short / Load / Thru at the cable ends (the fixture's SMA connectors) |
| Display | Log Mag and phase of S21 |

The screen you should see for 0.5 pF (0.5 pF in the series fixture).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/16-perfboard-capacitance.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 201
title: Fig. 4 Leakage of 0.5 pF — S21 is −20.6 dB at 300 MHz
dut:
  - series C 0.5p
traces:
  - S21 logmag
  - S21 phase 2deg at 90deg
markers:
  - 10M
  - 100M
  - 300M
```

</details>

## Values to check

Calculated values. S21 of the series fixture = 100 / (100 + 1/(jωC)). Work out C from the measured |S21| with the same equation as 4-9.

| Frequency | X of 0.5 pF | S21 (calculated value) | Phase |
| --- | --- | --- | --- |
| 10 MHz | −31.8 kΩ | −50.1 dB | +89.8° |
| 100 MHz | −3.18 kΩ | −30.1 dB | +88.2° |
| 300 MHz | −1.06 kΩ | −20.6 dB | +84.6° |

What it shows:

- **Even a capacitance below 1 pF leaks up to the −20 dB range at 300 MHz.** At 300 MHz, 0.5 pF is
  only about 1 kΩ
- The phase is still +84.6° at 300 MHz and hardly moves from near +90°. That the phase line of Fig. 4 is
  flat is intended: it is the sign that **the leakage path is a capacitance only** (no resistor or inductor mixed in)
- The same leakage becomes the "turning clockwise from the right end" error in the homemade Open of 3-4, and worse isolation
  in an open switch (4-15)
- Keep high-frequency wires **apart**, and run **a GND wire between them** (the capacitance goes to GND, and less leaks to the
  facing wire). This is why the fixture's input and output wires are placed at opposite ends of the perfboard
- At low frequency (10 MHz) the leakage is a small −50 dB and hard to tell from the leakage between the SMA connectors.
  **Read capacitance at high frequency**

## Verification with LTspice

`sim/16-perfboard-capacitance.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other. It is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 4 | 10 MHz | S21 / S21 phase | −50.06 dB / 89.82° | −50.06 dB / 89.8° | Agrees |
| Fig. 4 | 100 MHz | S21 / S21 phase | −30.06 dB / 88.20° | −30.06 dB / 88.2° | Agrees |
| Fig. 4 | 300 MHz | S21 / S21 phase | −20.55 dB / 84.62° | −20.55 dB / 84.6° | Agrees |

</details>

All 3 points agree with the figure readings.

## Sources

Original work. The equation for the capacitance of two parallel wires is the standard one found in electromagnetics textbooks.

See also: [Parasitic capacitance (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/寄生容量), [Perfboard (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ユニバーサル基板)
