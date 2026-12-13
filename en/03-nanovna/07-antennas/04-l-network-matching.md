---
book: nanovna
chapter: 7
id: 7-4
title: L network matching
tier: 50
source: 自作
board: PF
device: H4
ja: 7e15d96dc57d5ea4edbbf9b82366c9686ff22ef6
---

# 7-4 L network matching

Bring a load that is off from 50 Ω close to 50 Ω with an **L network matching circuit** of one coil and one
capacitor. Here a dummy load (about 25 − j15 Ω, standing for a slightly low and
capacitive load like the whip of 7-3) is matched to 50 Ω at 50 MHz.

## Equations checked in this experiment

An L network that matches a load Z_L = R_L + jX_L (R_L < 50 Ω) to 50 Ω
puts one shunt reactance X_p at the input and one series reactance X_s on the load side.

The load itself is modeled as R plus a series C. 25 Ω is not in E24, so R is **two 51 Ω resistors in parallel**
(25.5 Ω), and C is the value for 15 Ω at 50 MHz (calculated value 212.2 pF) rounded to 220 pF in E12.
At 50 MHz this load is **25.5 − j14.5 Ω**.

The calculated values that match it to 50 Ω (at 50 MHz, from solving the simultaneous equations):
**series L = 125.6 nH**, **shunt C = 62.4 pF**.
Rounded to the E12 series: **L = 120 nH**, **C = 68 pF**.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/circuit/04-l-network-matching.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 L network (shunt C, series L) and dummy load
parts:
  J1: sma 2,2 mirror CH0
  C1: capacitor 4,2 4,4 68p
  L1: inductor 4,2 6,2 120n
  R1: resistor 6,2 8,2 51
  R2: resistor 6,4 8,4 51
  C2: capacitor 8,2 10,2 220p
  G1: ground 2,3
  G2: ground 4,4
  G3: ground 10,3
wires:
  - J1.1 -- 4,2
  - 6,2 -- 6,4
  - 8,2 -- 8,4
  - 10,2 -- 10,3
  - J1.2 -- 2,3
```

</details>

- C1 (the shunt at the input) and L1 (series) are the matching circuit. R1 and R2 (two 51 Ω in parallel, 25.5 Ω) and C2 are
  the dummy load (25.5 − j14.5 Ω at 50 MHz)

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/perfboard/04-l-network-matching.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Built on perfboard (matching circuit + dummy load)
parts:
  J1: sma/female-edge a10 09
  C1: capacitor c10 c8 68p
  L1: inductor e10 i10 120n
  R1: resistor k10 m10 51
  R2: resistor k8 m8 51
  C2: capacitor o10 o8 220p
wires:
  - a10 -- c10
  - c10 -- e10
  - i10 -- k10
  - k10 -- k8
  - m10 -- o10
  - m10 -- m8
  - c8 -- c7 black
  - c7 -- o7 black
  - o7 -- o8 black
  - 09 -- b9 black
  - b9 -- b7 black
  - b7 -- c7 black
```

</details>

- R1 (row i) and R2 (row k) are put in parallel by the wires in columns 11 and 13
- The lower end of C1 (k3) and the lower end of C2 (k15) are joined by the GND bus in row l. The outer conductor of J1 also goes
  to the same bus

## Sweep settings

The instrument is the VNA. The figures of this book are drawn with the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 30 MHz–70 MHz |
| Points | 201 |
| Calibration | SOLT |
| Display | S11 Log Mag, SWR |

The **screen you should see** after rounding to E12.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/04-l-network-matching.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 30M-70M 201
title: Fig. 3 After L matching (rounded) — SWR 1.12 at 50 MHz
dut:
  - shunt C 68p
  - series L 120n
  - series R 25.5
  - series C 220p
  - short
traces:
  - S11 logmag
  - S11 swr
markers:
  - 50M
  - 60M
notes:
  - text 50M 2.18: 2.18 unmatched (load alone)
```

</details>

- Even with the rounded values, at 50 MHz **S11 is about −25 dB and the SWR about 1.12**. The best point is at 50.5 MHz, and
  its SWR is almost the same as at 50 MHz. The SWR of the unmatched load alone (25.5 − j14.5 Ω)
  is 2.18, so this is a large improvement

## Values to check

Calculated values.

| State | Frequency | Z (seen from the input) | SWR |
| --- | --- | --- | --- |
| without matching circuit (load only) | 50 MHz | 25.5 − j14.5 Ω | 2.18 |
| with matching circuit | 50 MHz | 46.3 − j4.0 Ω | 1.12 (also 1.12 at the best point, 50.5 MHz) |
| with matching circuit | 60 MHz | 56.7 − j26.0 Ω | 1.65 |

- **An L network is narrowband**. It matches well right at 50 MHz, but moving away to 60 MHz,
  the SWR worsens to 1.65. It is not suited to antennas used over a wide band
- Because the parts are rounded to the E12 series, the SWR does not drop to 1.0 (1.12 at best).
  To match exactly, fine-tune with a trimmer capacitor

## Verification with LTspice

`sim/04-l-network-matching.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; the default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other and is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 50 MHz | S11 / SWR | −25.01 dB / 1.12 | −25.01 dB / 1.12 | Agrees |
| Fig. 3 | 60 MHz | S11 / SWR | −12.22 dB / 1.65 | −12.22 dB / 1.65 | Agrees |

</details>

All 2 points agree with the figure readings.

## Sources

Original work. The design equations of the L network (simultaneous equations) are from standard textbooks on impedance matching.

See also: [Impedance matching (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/インピーダンス整合), [Lessons In Electric Circuits Vol. II, Chapter 14 (Transmission Lines)](https://www.ibiblio.org/kuphaldt/electricCircuits/AC/AC_14.html)
