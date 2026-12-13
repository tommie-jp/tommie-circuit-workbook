---
book: nanovna
chapter: 3
id: 3-4
title: Homemade Calibration Kit — Open / Short / Load (50 Ω) on Perfboard
tier: 50
source: 自作
board: PF
device: H4
ja: d540e4ba7f881aad1224ce731edacf12fc692934
---

# 3-4 Homemade Calibration Kit — Open / Short / Load (50 Ω) on Perfboard

Even without a commercial calibration kit, you can make Open, Short and Load yourself from **three small perfboards with one edge SMA each**.
Check how close to the ideal positions seen in 1-2 (the right end, the left end and the center of the Smith chart)
the standards you make can come.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/circuit/04-diy-cal-kit.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Homemade Open, Short and Load
points:
  open1: 2,1
  open2: 1,2
parts:
  J1: sma 1,1 mirror
  J2: sma 4,1 mirror
  G2: ground 5,3
  J3: sma 8,1 mirror
  R1: resistor 9,1 9,3 100
  R2: resistor 11,1 11,3 100
  G3: ground 11,3
wires:
  - J1.1 -- open1
  - J1.2 -- open2
  - J2.1 -- 5,1
  - 5,1 -- 5,3
  - J2.2 -- 4,3 -- 5,3
  - J3.1 -- 9,1 -- 11,1
  - J3.2 -- 8,3 -- 9,3 -- 11,3
notes:
  - text 1,4 blue center: Open
  - text 4.5,4 blue center: Short
  - text 9.5,4 blue center: "Load (50 Ω)"
```

</details>

- **Open** connects the center conductor to nothing; it is a part with only the shell.
  Having nothing else to connect to is intended, so the three pins are listed in `unused:` to keep them out of the ERC "not connected" report
- **Short** drops the center conductor to the shell (GND) by the shortest path. All the pins being on the same net is intended, so the part is listed in `shorted: [J2]` to keep it out of the ERC short notice
- **Load** puts 50 Ω between the center conductor and the shell. 50 Ω is not in E24, so
  **two 100 Ω resistors go in parallel** (R1 ∥ R2 = 50 Ω). With the two side by side, the inductance of the
  pins is also halved by the two in parallel, and it stays close to 50 Ω up to a higher frequency than one resistor

## Wiring diagram

Each of the three is one small 8×8 board with only one SMA edge connector on it.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/perfboard/04-diy-cal-kit-1.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Open
unused: [J1.1, J1.2, J1.3]
points:
  GND: b8
parts:
  J1: sma/female-edge a10 011 09
```

</details>

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/perfboard/04-diy-cal-kit-2.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
shorted: [J2]
title: Fig. 3 Short
points:
  GND: 09
parts:
  J2: sma/female-edge a10 011 09
wires:
  - a10 -- a9
  - a9 -- 09
```

</details>

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/perfboard/04-diy-cal-kit-3.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 4 Load (50 Ω)
points:
  GND: c7
parts:
  J3: sma/female-edge a10 011 09
  R1: resistor c10 c7 100
  R2: resistor e10 e7 100
wires:
  - a10 -- c10
  - c10 -- e10
  - 09 -- b9 black
  - b9 -- b7 black
  - b7 -- c7 black
  - c7 -- e7 black
```

</details>

- For the Short, **keep the wire from the center conductor to the shell as short as possible**. A long wire becomes an
  inductive offset, and the higher the frequency, the further the point turns away from the left end of the Smith chart
- **Keep the pins of the two 100 Ω resistors of the Load short too**. The resistance of the two in parallel (50 Ω) can also be
  checked at DC with a multimeter (1-8)

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz |
| Points | 101 |
| Calibration | This exercise looks at the homemade standards **themselves** (before calibration) |
| Display | Smith chart of S11 |

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/04-diy-cal-kit-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 5 Homemade Open — right end of the Smith chart (ideal)
dut: open
traces:
  - S11 smith
markers:
  - 300M
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/04-diy-cal-kit-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 6 Homemade Short — left end of the Smith chart (ideal)
dut: short
traces:
  - S11 smith
markers:
  - 300M
```

</details>

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/04-diy-cal-kit-3.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 7 Homemade Load (50 Ω) — Smith chart center (ideal)
dut:
  - series R 50
  - short
traces:
  - S11 smith
markers:
  - 300M
```

</details>

## Values to check

| Standard | Ideal position | Likely cause of a shift when made on perfboard |
| --- | --- | --- |
| Open | right end (∞ Ω) | stray capacitance between the shell and the center conductor (capacitance of the copper pattern, 4-16) |
| Short | left end (0 Ω) | inductance of the wire from the center conductor to GND (1 cm of pin, 4-7) |
| Load (50 Ω) | center | inductance of the resistor pins and the shift of the real resistance (the average error of the two 100 Ω resistors) |

**The closer the frequency is to 300 MHz, the further this homemade kit moves from the ideal.**
How it differs from a commercial kit, and how far it can be trusted, are covered in 1-7 and 3-6.

## Verification with LTspice (not applicable)

This exercise looks at the positions of the homemade Open, Short and Load, and there is no circuit to calculate. The Load is two 100 Ω resistors in parallel = 100 × 100 / 200 = 50 Ω (arithmetic).
The reflection of a Load with parasitics was checked in `sim/07-cal-kit-quality.cir` of 1-7 (50 Ω + 2 nH is −28.48 dB at 300 MHz). The ideal positions in Fig. 5 to Fig. 7 are the same as in 1-2 (Γ (gamma) = 1∠0°, 1∠180°, 0).

## Sources

Original work.

See also: [scikit-rf Documentation: Calibration](https://scikit-rf.readthedocs.io/en/latest/tutorials/Calibration.html), [Network analyzer (electrical) (Wikipedia)](https://en.wikipedia.org/wiki/Network_analyzer_(electrical))
