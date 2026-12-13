---
book: nanovna
chapter: 5
id: 5-5
title: SWR and reflection — changing the termination
tier: 50
source: 自作
board: —
device: H4
ja: 4d97785545c23a87e10c51a7b768ea359d4c42fb
---

# 5-5 SWR and reflection — changing the termination

Change the termination (load) connected to CH0 and watch how the SWR (standing wave ratio) changes.
A perfect 50 Ω match gives SWR = 1, and the further off it is, the larger the SWR. It is the one number that says
whether an antenna or a feed line is "matched or not".

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/circuit/05-swr-termination.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 A 50 Ω termination on CH0 (two 100 Ω in parallel)
parts:
  J1: sma 2,2 mirror
  R1: resistor 4,2 4,4 100
  R2: resistor 6,2 6,4 100
  G1: ground 2,3
  G2: ground 6,4
wires:
  - J1.1 -- 4,2 -- 6,2
  - J1.2 -- 2,3
  - 4,4 -- 6,4
```

</details>

The figure is the 50 Ω termination. 50 Ω is not in E24, so use **two 100 Ω resistors in parallel** (R1 ∥ R2).
The other terminations are measured by swapping the parts at R1 and R2.

| Termination | How to make it |
| --- | --- |
| 25 Ω | 12 Ω and 13 Ω in series (two E24 values) |
| 50 Ω | two 100 Ω in parallel (Fig. 1) |
| 75 Ω, 100 Ω, 150 Ω | one resistor (in E24) |
| Short, open | a direct connection or nothing in place of R1 and R2 |

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/perfboard/05-swr-termination.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Perfboard termination (two 100 Ω in parallel, 50 Ω)
points:
  GND: b6
parts:
  J1: sma/female-edge a10 011 09
  R1: resistor d10 g10 100
  R2: resistor d7 g7 100
wires:
  - a10 -- d10
  - d10 -- d7
  - g10 -- g7 black
  - g7 -- g6 black
  - g6 -- GND black
  - 09 -- b9 black
  - b9 -- GND black
```

</details>

Swap the parts at R1 and R2 to measure the other terminations in the table. The output of the NanoVNA is 0 dBm or less, so
the current through the perfboard is a few mA at most, well within the range of a perfboard.

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4; the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 10 MHz–300 MHz |
| Points | 101 |
| Calibration | SOLT. Open / Short / Load / Thru at the root of the cable (the SMA of CH0) |
| Display | S11 SWR |

The screen you should see (ideal model). Exactly 50 Ω: SWR = 1, lying along the bottom edge of the plot.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/05-swr-termination-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 10M-300M 101
title: Fig. 3 50 Ω (matched) — SWR 1 at the bottom, Smith center
dut:
  - series R 50
  - short
traces:
  - S11 swr
  - S11 smith
markers:
  - 155M
```

</details>

A 100 Ω termination: SWR = 2.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/05-swr-termination-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 10M-300M 101
title: Fig. 4 100 Ω — SWR 2, flat at the top, Smith at the 2 point
dut:
  - series R 100
  - short
traces:
  - S11 swr
  - S11 smith
markers:
  - 155M
```

</details>

A shorted termination (0 Ω): the SWR stays large, up to the limit the instrument can measure.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/05-swr-termination-3.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 10M-300M 101
title: Fig. 5 Short — SWR at the limit, Smith at the left end
dut:
  - short
traces:
  - S11 swr
  - S11 smith
markers:
  - 155M
```

</details>

## Values to check

Calculated values. Γ (gamma) = (Z_L − 50) / (Z_L + 50), SWR = (1 + |Γ|) / (1 − |Γ|).

| Termination | Γ | SWR |
| --- | --- | --- |
| Open | 1 | ∞ |
| Short | −1 | ∞ |
| 25 Ω | −0.333 | 2.0 |
| 50 Ω (matched) | 0 | **1.0** |
| 75 Ω | 0.2 | 1.5 |
| 100 Ω | 0.333 | 2.0 |
| 150 Ω | 0.5 | 3.0 |

What this shows:

- **The SWR is the same at every frequency**: every termination here is a resistor that does not depend on frequency,
  so the SWR is a straight line across the whole sweep (with a load whose Z changes with frequency, such as an antenna,
  the SWR changes with frequency too. Covered in 7-1)
- **Open and short both give SWR = ∞ and cannot be told apart.** The SWR (a magnitude) alone tells you
  "there is a reflection" but not "why". To find the cause you need to look at the
  Smith chart or the phase
- **25 Ω and 100 Ω give the same SWR = 2**: whether the load is too large or too small relative to 50 Ω,
  the same ratio gives the same SWR. The SWR alone does not even tell whether Z_L is larger or smaller
  than 50 Ω

## Verification with LTspice

`sim/05-swr-termination.cir` runs the `dut:` model of the figures through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 155 MHz | SWR | 1.00 | 1.00 | Agrees |
| Fig. 4 | 155 MHz | SWR | 2.00 | 2.00 | Agrees |
| Fig. 5 | 155 MHz | SWR | 100.00 | 100 or more | Agrees |

</details>

All 3 points agree with the figure readings.

## Sources

Original work.

See also: [Standing wave ratio (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/電圧定在波比), [Impedance matching (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/インピーダンス整合), [Lessons in Electric Circuits Vol. II, Chapter 14, Transmission lines](https://www.ibiblio.org/kuphaldt/electricCircuits/AC/AC_14.html)
