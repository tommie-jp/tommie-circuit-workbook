---
book: nanovna
chapter: 5
id: 5-6
title: The difference between 50 Ω and 75 Ω
tier: 50
source: 自作
board: —
device: H4
ja: 523ecf892c60c087fbf7033435427dfcaff48c52
---

# 5-6 The difference between 50 Ω and 75 Ω

Radios and the NanoVNA are 50 Ω systems, but TV and CATV coaxial cable (RG-6 and the like) is a 75 Ω system.
Joining lines of different characteristic impedance creates a reflection **from the ratio of the line's Z0 to the
system's Z0 (50 Ω) alone**. A 75 Ω cable is compared in two cases: (1) its far end correctly terminated in 75 Ω,
and (2) its far end terminated in 50 Ω by mistake.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/circuit/06-fifty-vs-seventy-five.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 A 75 Ω cable on a 50 Ω system
parts:
  J1: sma 2,2 mirror
  G1: ground 2,3
wires:
  - J1.1 -- 8,2
  - J1.2 -- 2,3
notes:
  - text 2,1 center: CH0 (50 Ω)
  - text 5,5 center: 75 Ω cable
  - text 8.2,2: end (terminated in 75 Ω or 50 Ω)
```

</details>

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4; the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram: it measures a cable, and there is no circuit to put on a board (the termination resistors use the board of Fig. 2 in 5-5).

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz |
| Points | 301 |
| Calibration | SOLT. Open / Short / Load / Thru at the root of the cable (the SMA of CH0, the 50 Ω reference) |
| Display | S11 SWR |

Far end correctly terminated in 75 Ω: nothing along the line causes a reflection, so the SWR is constant,
coming only from the entrance (the 50/75 boundary).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/06-fifty-vs-seventy-five-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 301
title: Fig. 2 75 Ω cable, end terminated in 75 Ω — SWR constant
dut:
  - line 75 2m vf 0.66
  - series R 75
  - short
traces:
  - S11 swr
markers:
  - 24.73M
  - 49.47M
```

</details>

Far end **terminated in 50 Ω by mistake** (instead of 75 Ω): reflections happen at both the entrance and the
far end, and the phase turns by the length of the line, so the SWR swings with frequency.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/06-fifty-vs-seventy-five-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 301
title: Fig. 3 75 Ω cable ended in 50 Ω (wrong) — SWR swings
dut:
  - line 75 2m vf 0.66
  - series R 50
  - short
traces:
  - S11 swr
markers:
  - 24.73M
  - 49.47M
```

</details>

## Values to check

Calculated values. With 75 Ω correctly terminated in 75 Ω, the Z seen from the entrance stays 75 Ω wherever
you cut the line. With the far end terminated in 50 Ω, there are steps at both the entrance (50/75) and the
far end (75/50), and the phase over the length of the line turns between the two reflections, so the SWR is
largest at odd multiples of λ/4 (λ is lambda) and smallest at even multiples.
For a 2 m line with vf 0.66, λ/4 comes every 24.73 MHz.

| Item | Value |
| --- | --- |
| SWR terminated in 75 Ω | 75 / 50 = **1.5 (constant at every frequency)** |
| Largest SWR terminated in 50 Ω (24.73 MHz, an odd multiple of λ/4) | 75² / 50² = **2.25** |
| Smallest SWR terminated in 50 Ω (49.47 MHz, an integer multiple of λ/2) | **1.0 (looks matched by chance)** |

What this shows:

- **When the termination is correct, the 50/75 difference costs only "the 1.5 at the entrance".** This is treated
  much like a common BNC adapter or a difference in an instrument's input impedance, and in practice it often
  does not matter
- **With the wrong termination, the SWR runs wild with cable length and frequency.** A 75 Ω cable terminated by
  mistake in a 50 Ω load has an SWR of exactly 1 at integer multiples of λ/2 and "happens to look good",
  but in between (odd multiples of λ/4) it worsens to 2.25: a typical case where **measuring only one frequency
  misleads you**
- When you connect a 75 Ω CATV splitter or a TV antenna cable to a 50 Ω radio, keep **both the entrance and
  the far end** in mind. Matching only one side to 75 Ω leaves the swing if the other side is off

## Verification with LTspice

`sim/06-fifty-vs-seventy-five.cir` runs the `dut:` model of the figures through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 | 24.73 MHz | SWR | 1.50 | 1.50 | Agrees |
| Fig. 2 | 49.47 MHz | SWR | 1.50 | 1.50 | Agrees |
| Fig. 3 | 24.73 MHz | SWR | 2.25 | 2.25 | Agrees |
| Fig. 3 | 49.47 MHz | SWR | 1.00 | 1.00 | Agrees |

</details>

All 4 points agree with the figure readings.

## Sources

Original work.

See also: [Characteristic impedance (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/特性インピーダンス), [Standing wave ratio (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/電圧定在波比), [Lessons in Electric Circuits Vol. II, Chapter 14, Transmission lines](https://www.ibiblio.org/kuphaldt/electricCircuits/AC/AC_14.html)
