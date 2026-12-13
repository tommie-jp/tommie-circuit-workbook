---
book: nanovna
chapter: 5
id: 5-2
title: Velocity factor
tier: 50
source: 自作
board: —
device: H4
ja: aa18b8111efb1e5e81a0a040514f3efafc5a69cc
---

# 5-2 Velocity factor

A wave inside a coaxial cable travels slower than in vacuum, and the ratio is the **velocity factor (vf)**.
A cable of known length branches off the path between CH0 and CH1 as an **open-ended stub**, and the
frequencies at which it swallows the signal (notches) give the velocity factor by working backward.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/circuit/02-velocity-factor.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 A 1 m open stub branched off with a T
points:
  open: 5,4
parts:
  J1: sma 2,2 mirror CH0
  J2: sma 8,2 CH1
  TL1: tline 5,2 open 50 l=$\mathrm{TL}_1$
  G1: ground 2,3
  G2: ground 8,3
wires:
  - J1.1 -- 5,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
notes:
  - text 5,4.2 center: open
  - text 5.3,3.5 left: 1 m, vf 0.66
```

</details>

Join CH0 and CH1 directly with an SMA T adapter, and plug the 1 m cable into the third port of the T
(the same idea as the parallel fixture of 3-2). The end of TL1 (d5) is left open on purpose.

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4; the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram: it measures the cable itself, and there is no circuit to put on a board.

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz |
| Points | 301 |
| Calibration | SOLT. Open / Short / Load / Thru at the ends of the two cables of CH0 and CH1. Plug in the T afterward |
| Display | S21 Log Mag |

The screen you should see (ideal model, assuming a length of 1 m and a velocity factor of 0.66).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/02-velocity-factor.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 301
title: Fig. 2 S21 of a 1 m open stub (shunt) — a row of notches
dut:
  - shunt line 50 1m vf 0.66 open
traces:
  - S21 logmag
markers:
  - 49.4658M
  - 148.3973M
  - 247.3288M
notes:
  - band 49.47M 148.40M
  - text 60M -60dB: spacing Δf 98.93 MHz → vf 0.660
```

</details>

## Values to check

Calculated values. An open stub makes a notch where its length is an odd multiple of λ/4 (λ is lambda): f₀ = vf·c / (4L),
then 3f₀, 5f₀, and so on.

| Notch | Frequency | S21 |
| --- | --- | --- |
| 1st (f₀) | 49.47 MHz | −111 dB (very deep in the ideal lossless model) |
| 2nd (3f₀) | 148.40 MHz | −114 dB |
| 3rd (5f₀) | 247.33 MHz | −117 dB |

Working back to the velocity factor: the notch spacing Δf (Δ is delta) = 2f₀ = vf·c / (2L), so
**vf = 2L·Δf / c**. Here Δf = 148.40 − 49.47 = 98.93 MHz, and with L = 1 m

vf = 2 × 1 × 98.93×10⁶ / (2.998×10⁸) ≈ 0.660

What this shows:

- **The frequency of a single notch is enough to find vf**, but using the spacing (two or more notches)
  cancels the error from the extra length at the root of the cable (the connectors), so it is more reliable
- Even in the ideal model (lossless), the notch depth is very sensitive to whether a sweep frequency lands exactly
  on the notch, and a real cable also has loss, so the depth itself is finite and
  varies (loss is covered in 5-3). **To read vf, look at the notch "frequency";
  the depth does not matter**
- A foamed-PE coaxial cable (lower relative permittivity) has a higher vf (0.80–0.86), and for the same length
  its notches appear at higher frequencies than those of a cable with ordinary solid PE filling (0.66 here)

## Verification with LTspice

`sim/02-velocity-factor.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 | 49.4658 MHz | S21 | −110.99 dB | −109.65 dB | Agrees |
| Fig. 2 | 148.3973 MHz | S21 | −113.50 dB | −90.73 dB | Agrees |
| Fig. 2 | 247.3288 MHz | S21 | −117.04 dB | −88.13 dB | Agrees |

</details>

All 3 points agree with the figure readings.

## Sources

Original work.

See also: [Velocity factor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/速度係数), [Coaxial cable (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/同軸ケーブル)
