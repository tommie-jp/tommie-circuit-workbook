---
book: nanovna
chapter: 2
id: 2-1
title: Trace formats — Log Mag / phase / Smith / SWR
tier: 50
source: 自作
board: —
device: H4
ja: 392d2d97c9afa52791f6623e9bd81e202cc9ea55
---

# 2-1 Trace formats — Log Mag / phase / Smith / SWR

The NanoVNA can show the same measurement (the S parameters) in **many different ways**.
This exercise checks which format is for seeing what, using a resonant DUT (a series RLC standing in for
an antenna) as the example.

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

This exercise has no wiring diagram: it is about the screen and the PC software, and there is no circuit to build.

| Item | Value |
| --- | --- |
| Range | 100 MHz–180 MHz |
| Points | 161 |
| Calibration | not needed: this exercise checks ideal values |
| Display | S11 Log Mag, phase, Smith, SWR (4 traces) |

The DUT is a series resonant circuit of R 35 Ω, L 220 nH and C 6.2 pF (its end is shorted, standing in for the feed point of an
antenna). It resonates at about 136 MHz.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/02-display/vna/01-trace-formats-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 100M-180M 161
title: Fig. 1 Log Mag and phase — dip and phase turn at 136 MHz
dut:
  - series R 35
  - series L 220n
  - series C 6.2p
  - short
traces:
  - S11 logmag
  - S11 phase
markers:
  - 136M
notes:
  - text 140M -30dB: Dip at resonance, 136 MHz (−15.06 dB)
```

</details>

Look at the same DUT in the remaining two formats (Smith and SWR).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/02-display/vna/01-trace-formats-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 100M-180M 161
title: Fig. 2 Smith and SWR — SWR only down to 1.43 at resonance
dut:
  - series R 35
  - series L 220n
  - series C 6.2p
  - short
traces:
  - S11 smith
  - S11 swr
markers:
  - 136M
notes:
  - text 124M 6: 1.43 even at resonance (R is 35 Ω)
```

</details>

- **Log Mag** — shows the size of the reflection in dB. It dips at resonance (the smaller S11,
  the less reflection)
- **Phase** — the phase changes sharply on either side of resonance. Its slope against frequency is the
  group delay (6-8)
- **Smith chart** — places the reflection coefficient, as a complex number, on a circular chart. At resonance the trace
  comes close to the real axis (R = 35 Ω, X ≈ 0)
- **SWR** — the standing wave ratio. Even at resonance it only drops to 1.43, **because R (35 Ω) is
  off from 50 Ω**: a circuit that resonates but is not matched does not bring the SWR all the way
  down (7-1 covers this in detail)

## Values to check

| Value at 136 MHz | Number (calculated value) |
| --- | --- |
| S11 Log Mag | −15.06 dB |
| S11 phase | −176.60° |
| S11 (R + jX) | 35.0 Ω − j0.8 Ω |
| SWR | 1.43 |

**Resonance (X ≈ 0) and matching (R = 50 Ω) are different things.** This DUT resonates, but
R is small, so the SWR does not drop to 1. Comparing one and the same measurement in the 4
formats makes this difference clear.

## Verification with LTspice

`sim/01-trace-formats.cir` puts the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; a one-port `dut:` ends in a short or an open; the default series resistance LTspice gives a coil is fixed at 1 µΩ). This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 1, Fig. 2 | 136 MHz | S11 Log Mag | −15.06 dB | −15.06 dB | Agrees |
| same | 136 MHz | S11 phase | −176.60° | −176.6° | Agrees |
| same | 136 MHz | R + jX | 35.0 Ω − j0.8 Ω | 35.01 Ω − j0.76 Ω | Agrees |
| same | 136 MHz | SWR | 1.43 | 1.43 | Agrees |

</details>

The resonance 1 / (2π√(220 nH × 6.2 pF)) (π is pi) = 136.3 MHz also agrees.

## Sources

Original work.

See also: [Smith chart (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/スミスチャート), [Standing wave ratio (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/定在波比), [S-parameters (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Sパラメータ)
