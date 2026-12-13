---
book: nanovna
chapter: 7
id: 7-1
title: Reading SWR and impedance
tier: 50
source: 自作
board: —
device: H4
ja: 7cdddf091ce85b20b13fa5a79d59b49e92857a55
---

# 7-1 Reading SWR and impedance

At the start of the antenna chapter, check **how SWR and the Smith chart move when the load changes**.
Learn to read them with a simple load: a single resistor connected directly to CH0.

## Equations checked in this experiment

When only a resistor R is connected to a 50 Ω system, the reflection coefficient and the impedance are related by

**Γ (gamma) = (R − 50) / (R + 50)**, **SWR = (1 + |Γ|) / (1 − |Γ|)**

With R = 50 Ω, Γ = 0 (SWR = 1, no reflection). Whether R is larger or smaller, the absolute value of Γ grows,
and so does the SWR (the sign does not matter: for 100 Ω and for 25 Ω the numerator and denominator of the equation
only swap, and |Γ| is the same).

## Schematic

A one-port load with the resistor soldered directly to an SMA connector (no board is used).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/circuit/01-swr-impedance-reading.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Load of one resistor
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 4,2 4,4 100
  G1: ground 2,3
  G2: ground 4,4
wires:
  - J1.1 -- 4,2
  - J1.2 -- 2,3
```

</details>

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/perfboard/01-swr-impedance-reading.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 One-resistor load on perfboard (at the CH0 end)
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  R1: resistor d10 g10 100
wires:
  - a10 -- d10
  - g10 -- g9 black
  - g9 -- 09 black
```

</details>

Swap R1 among 25 Ω, 50 Ω, 100 Ω and 200 Ω and watch how the SWR and the Smith chart move
(make values not in E24 by the method of the table in 5-5). The current through the perfboard is a few mA or less, within the range of a perfboard.

## Sweep settings

The instrument is the VNA. The figures of this book are drawn with the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 10 MHz–100 MHz (only a resistor, so nearly constant regardless of frequency) |
| Points | 101 |
| Calibration | SOLT |
| Display | S11 Smith chart, SWR |

The **screen you should see** with 100 Ω as the load.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/01-swr-impedance-reading.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 10M-100M 101
title: Fig. 3 100 Ω — Smith point at r = 2, SWR flat 2.00
dut:
  - series R 100
  - short
traces:
  - S11 smith
  - S11 swr
markers:
  - 50M
```

</details>

- On the Smith chart, the point stays on the real axis at r = 2 (100 Ω), to the right of the center (50 Ω), and does
  not move (pure resistance, independent of frequency)
- The SWR is also constant regardless of frequency (2.00)

## Values to check

Calculated values. Check that they are symmetric about R = 50 Ω.

| Load | Γ | SWR | Position on the Smith chart |
| --- | --- | --- | --- |
| short (0 Ω) | −1.00 | ∞ | left end |
| 25 Ω | −0.33 | 2.00 | left of center (r = 0.5) |
| 50 Ω | 0.00 | 1.00 | exactly at the center |
| 100 Ω | +0.33 | 2.00 | right of center (r = 2) |
| open | +1.00 | ∞ | right end |

- **The SWR is the same 2.00 for 25 Ω and for 100 Ω** — the SWR alone does not tell whether the load is off
  on the high side or the low side. Only **the Smith chart or the R + jX display**
  tells (right or left of the center)
- Short and open both give SWR = ∞, but on the Smith chart they sit at opposite ends.
  The three standards (Open, Short, Load) of the calibration kit made in 1-2 are exactly these three typical cases

## Verification with LTspice

`sim/01-swr-impedance-reading.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; the default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other and is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 50 MHz | SWR | 2.00 | 2.00 | Agrees |

</details>

The 1 point agrees with the figure reading.

## Sources

Original work.

See also: [Standing wave ratio (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/定在波比), [Smith chart (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/スミスチャート)
