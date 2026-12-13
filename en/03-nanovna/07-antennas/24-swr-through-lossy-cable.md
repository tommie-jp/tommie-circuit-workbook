---
book: nanovna
chapter: 7
id: 7-24
title: SWR through the coax vs SWR at the feed point (cable loss makes it look good)
tier: 200
source: 自作
board: —
device: H4
ja: 15b37c929ef76b0a5feb74afa7dab7cbd70f2f2c
---

# 7-24 SWR through the coax vs SWR at the feed point (cable loss makes it look good)

The SWR of an antenna changes with **where it is measured**. When a long coaxial cable runs from the antenna to the radio, the reflection
returned at the antenna is also attenuated inside the coax, so the SWR measured on the radio side (at the near end of the coax) looks **better** than the SWR at the feed point.
As seen in 5-3, at 430 MHz a 10 m coax loses a few dB. Here, check that a mismatched antenna with an SWR of 2.9 at the feed point
looks like an SWR of 1.65 when measured from the near end of a coax with 3 dB of loss, and that **even with the antenna disconnected and the end open, it looks like only an SWR of 3**.

## Equations checked in this experiment

| Equation | Meaning |
| --- | --- |
| **\|Γ<sub>in</sub>\| = \|Γ<sub>L</sub>\| × 10<sup>−2A/20</sup> = \|Γ<sub>L</sub>\| × 10<sup>−A/10</sup>** | The reflection coefficient Γ (gamma) seen at the near end of a coax with one-way loss A [dB]. The reflection loses twice, going and coming back |
| **SWR = (1 + \|Γ\|) / (1 − \|Γ\|)** | SWR from the reflection coefficient |
| **A = RL<sub>open</sub> / 2** | Half the return loss RL [dB] at the near end of a coax with its far end open (or shorted) is the one-way loss. A quick way to measure the loss of a coax |
| **The Z<sub>in</sub> point turns on the Smith chart** | A lossless coax does not change \|Γ\|; it only turns the point by its length (5-5). A lossy coax moves the point toward the center while it turns (a spiral) |

An antenna with SWR 2.93 (\|Γ<sub>L</sub>\| = 0.491) at the feed point, measured at the near end of a coax with A = 3 dB, gives
\|Γ<sub>in</sub>\| = 0.491 × 0.501 = 0.246, SWR = 1.65.

## Schematic

The antenna is represented by a series R-L-C equivalent circuit and connected to CH0 through a 10 m coax (TL1). No board is used.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/circuit/24-swr-through-lossy-cable.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Antenna (equivalent) after 10 m coax, two planes
parts:
  J1: sma 2,2 mirror CH0
  TL1: tline 4,2 7,2 50 l=$\mathrm{TL}_1$
  R1: resistor 9,2 11,2 36
  L1: inductor 11,2 13,2 180n
  C1: capacitor 13,2 15,2 0.82p
  G1: ground 2,3
  G2: ground 15,3
wires:
  - J1.1 -- 4,2
  - 7,2 -- 9,2
  - 15,2 -- 15,3
  - J1.2 -- 2,3
notes:
  - text 3,1.5 center: plane A
  - text 8,1.5 center: plane B
  - text 5.5,3 center: 10 m, vf 0.66, loss 3 dB
```

</details>

- R1, L1 and C1 are **equivalent-circuit** values. They model the 430 MHz quarter-wave whip of 7-3 made too long; its own resonance is 414 MHz.
  At 435 MHz it is 36 + j45.8 Ω (inductive)
- TL1 is a 10 m coax (equivalent to RG-58). The 3 dB loss at 430 MHz is a **rough guide**: the estimate of 5-3 (2.5 dB for 10 m) taken a little larger for
  a real stranded conductor and braid. Measure the value of your own coax with "measure with the end open" below
- Plane A is CH0 of the NanoVNA (the radio side, the near end of the coax). Plane B is the feed point of the antenna

## Sweep settings

The instrument is the VNA. The figures of this book are drawn with the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

This exercise has no wiring diagram — it measures the antenna itself and the coax, and there is no circuit to put on a board.

| Item | Value |
| --- | --- |
| Range | 400 MHz–470 MHz |
| Points | 701 (every 0.1 MHz; fine because a 10 m coax turns the point about 0.1 turn on the Smith chart per 1 MHz) |
| Calibration | Fig. 2 at plane B (the feed point of the antenna; take the NanoVNA to the antenna). Figs. 3 and 4 at plane A (the near end of the coax) |
| Display | S11 Smith chart and SWR |

**Radio waves are emitted**: When you sweep with an antenna connected, the NanoVNA's output goes straight out as radio waves.
The limit for a very-low-power radio station, which needs no license, is 500 µV/m at a distance of 3 m (322 MHz or below) and 35 µV/m
(322 MHz–10 GHz) (Article 6 of the Enforcement Regulations for the Radio Act). Even an output under 1 mW (0-3) can exceed this once it leaves an antenna,
so **sweep only while measuring, and do not keep sweeping with the antenna connected**.

The **screen you should see** measured at the feed point (plane B).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/24-swr-through-lossy-cable-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 400M-470M 701
title: Fig. 2 Feed point (plane B) — SWR 2.93 at 435 MHz
dut:
  - series R 36
  - series L 180n
  - series C 0.82p
  - short
traces:
  - S11 smith
  - S11 swr
markers:
  - 430M
  - 435M
  - 440M
notes:
  - band 430M 440M: 430 MHz band
```

</details>

The **screen you should see** for the same antenna measured at the near end of the 10 m coax (plane A). The model is a lossless coax (`line`) in cascade with
a matched 3 dB attenuator (a π (pi) network of 292, 17.6 and 292 Ω resistors, standing in for the loss, not real parts).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/24-swr-through-lossy-cable-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 400M-470M 701
title: Fig. 3 Coax near end (plane A) — looks like SWR 1.65
dut:
  - line 50 10m vf 0.66
  - shunt R 292
  - series R 17.6
  - shunt R 292
  - series R 36
  - series L 180n
  - series C 0.82p
  - short
traces:
  - S11 smith
  - S11 swr
markers:
  - 430M
  - 435M
  - 440M
notes:
  - band 430M 440M: 430 MHz band
```

</details>

The **screen you should see** with the antenna removed and the end of the coax open (plane A).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/24-swr-through-lossy-cable-3.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 400M-470M 701
title: Fig. 4 End open (antenna off) — still SWR 3.01
dut:
  - line 50 10m vf 0.66
  - shunt R 292
  - series R 17.6
  - shunt R 292
  - open
traces:
  - S11 smith
  - S11 swr
markers:
  - 435M
```

</details>

- The point of Fig. 2 moves slowly in the upper half of the Smith chart (inductive). The SWR dip is outside the band (414 MHz)
- In Fig. 3 the point of the same antenna becomes a spiral that turns fast by the length of the coax (about 0.1 turn per 1 MHz). Its distance from the center is half that of Fig. 2.
  The SWR dip is at the same 414 MHz as in Fig. 2, but it becomes shallow and flat (minimum 1.18), and inside the band it is 1.5–1.8. **Judging the match by the depth of the dip misleads you**
- Fig. 4 is open, yet it is a circle of radius 0.5 (SWR 3.01). The point makes about one turn per 10 MHz, so the only marker is at 435 MHz. **An SWR of 3 at the near end cannot be told apart from having no antenna at all**

## Values to check

Calculated values (equivalent circuit; the 3 dB coax loss is a rough guide. The Z at plane A changes with the length of the coax, so compare by SWR).

| Frequency | Z at plane B | SWR at plane B | SWR at plane A (through 3 dB coax) | SWR at plane A (end open) |
| --- | --- | --- | --- | --- |
| 430 MHz | 36 + j34.9 Ω | 2.36 | 1.51 | 3.01 |
| 435 MHz | 36 + j45.8 Ω | 2.93 | 1.65 | 3.01 |
| 440 MHz | 36 + j56.5 Ω | 3.61 | 1.79 | 3.01 |

How it looks for each coax loss (SWR at the feed point → SWR at the near end, calculated values):

| SWR at the feed point | Loss 1 dB | Loss 3 dB | Loss 6 dB |
| --- | --- | --- | --- |
| 1.5 | 1.38 | 1.22 | 1.11 |
| 2 | 1.72 | 1.40 | 1.18 |
| 3 | 2.32 | 1.67 | 1.29 |
| ∞ (open or short) | 8.72 | 3.01 | 1.67 |

- **Open the far end and look at the SWR at the near end, and you know the loss of the coax** (A = RL / 2. SWR 3.01 gives RL = 6.0 dB, A = 3.0 dB).
  Measure the value of the coax alone this way before measuring the antenna
- The SWR at the near end looks good because the reflection becomes heat in the coax: **it is no proof that the antenna is matched**.
  With a 6 dB coax, even an SWR of 3 at the feed point looks like only 1.29 (3/4 of the power sent becomes heat in the coax)
- When adjusting an antenna, calibrate at plane B and measure at the feed point (the NanoVNA runs on its battery, so it can be taken to the antenna).
  If it cannot be taken there, measure the S-parameters of the coax beforehand and subtract them (de-embedding, 3-8)
- The coax of the model is exactly 50 Ω, so the SWR does not change with length. If the real coax is slightly off 50 Ω, the SWR at the near end
  ripples finely with frequency (the period of the ripple is about 10 MHz, corresponding to about 0.1 turn per 1 MHz). If you see the ripple, suspect the coax or a connector

## Verification with LTspice

`sim/24-swr-through-lossy-cable.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source, with the end of the one-port model shorted or open;
the coax is a lossless T element with TD = 10 m / (0.66 c), and the loss is a 3 dB π network of resistors; the default series resistance LTspice gives an inductor is fixed at 1 µΩ).
The table for each loss was checked by the arithmetic of the equations. This compares ideal models with each other and is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 | 430 / 435 / 440 MHz | SWR | 2.36 / 2.93 / 3.61 | 2.36 / 2.93 / 3.61 | Agrees |
| Fig. 3 | 430 / 435 / 440 MHz | SWR | 1.51 / 1.65 / 1.79 | 1.51 / 1.65 / 1.79 | Agrees |
| Fig. 4 | 430 / 435 / 440 MHz | SWR | 3.01 (marker at 435 MHz) | 3.01 / 3.01 / 3.01 | Agrees |

</details>

All 9 points agree with the table of values to check.

## Sources

Original work. That the reflection coefficient at the near end of a lossy line looks smaller by twice the loss is a standard equation found in transmission line textbooks.
The field-strength limits of a very-low-power radio station (at a distance of 3 m, 500 µV/m at 322 MHz or below and 35 µV/m at 322 MHz–10 GHz) are from
[Article 6, Paragraph 1, Item 1 of the Enforcement Regulations for the Radio Act](https://laws.e-gov.go.jp/law/325M50080000014).

See also: [Standing wave ratio (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/定在波比), [Standing wave ratio (Wikipedia)](https://en.wikipedia.org/wiki/Standing_wave_ratio)
