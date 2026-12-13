---
book: nanovna
chapter: 7
id: 7-6
title: Antenna bandwidth (width at SWR 2)
tier: 50
source: 自作
board: —
device: H4
ja: 9879d5accfaca77fb06ff2f9bc9110f71fa5d091
---

# 7-6 Antenna bandwidth (width at SWR 2)

With a dipole tuned exactly to 144 MHz (continuing from 7-2), measure **the width of frequencies over which the SWR
stays at 2 or below**. The higher the Q of the antenna, the narrower this width.

## Equations checked in this experiment

Represented by a series RLC equivalent circuit with R = 70 Ω at resonance and ±jX added away from it,
Q is set by **Q = 2π f₀ L / R** (π is pi). With L = 500 nH and f₀ = 144 MHz, Q ≈ 6.5.

Once Q is known, a rough guide to the fractional bandwidth is **Δf / f₀ ≈ 1 / Q** (Δ is delta) (the full width at SWR 2 is
somewhat wider than this. The difference between R = 70 Ω and the 50 Ω system also matters, so to be exact, sweep and find it).

## Schematic

The same form of equivalent circuit as 7-2. This time C is chosen so that it **resonates at exactly 144 MHz**.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/circuit/06-antenna-bandwidth.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Dipole tuned exactly to 144 MHz (series RLC model)
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 4,2 6,2 70
  L1: inductor 6,2 8,2 500n
  C1: capacitor 8,2 10,2 2.44p
  G1: ground 2,3
  G2: ground 10,3
wires:
  - J1.1 -- 4,2
  - 10,2 -- 10,3
  - J1.2 -- 2,3
```

</details>

## Sweep settings

The instrument is the VNA. The figures of this book are drawn with the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

This exercise has no wiring diagram — it measures the antenna itself, and there is no circuit to put on a board.

| Item | Value |
| --- | --- |
| Range | 120 MHz–170 MHz |
| Points | 251 |
| Calibration | SOLT |
| Display | S11 SWR |

**Radio waves are emitted**: when you sweep with an antenna connected, the NanoVNA output goes out directly as radio waves.
The upper limit for a very-low-power radio station that needs no license is 500 µV/m at a distance of 3 m (322 MHz or below) and 35 µV/m
(322 MHz–10 GHz) (Article 6 of the Enforcement Regulations for the Radio Act). Even an output below 1 mW (0-3) can exceed this when it
leaves an antenna, so **sweep only while measuring, and do not keep sweeping with the antenna connected**.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/06-antenna-bandwidth.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 120M-170M 251
title: Fig. 2 144 MHz dipole — shaded is SWR ≤ 2 (11.7 MHz)
dut:
  - series R 70
  - series L 500n
  - series C 2.44p
  - short
traces:
  - S11 swr
markers:
  - 138.3M
  - 144M
  - 150M
notes:
  - band 138.3M 150M: width at SWR 2
```

</details>

- The minimum SWR is 1.40 near 144 MHz (the ratio of R = 70 Ω to 50 Ω)
- The points where SWR = 2 are at about 138.3 MHz and 150.0 MHz. **The bandwidth is about 11.7 MHz**
  (a fractional bandwidth of about 8.1 % of 144 MHz)

## Values to check

Calculated values.

| Frequency | SWR | What it shows |
| --- | --- | --- |
| 138.3 MHz | 2.00 | lower edge of the band |
| 140 MHz | 1.73 | inside the band |
| 144 MHz | 1.40 | resonance (best) |
| 148 MHz | 1.69 | inside the band |
| 150.0 MHz | 2.00 | upper edge of the band |

- **A bandwidth of about 11.7 MHz (fractional bandwidth about 8.1 %)** is a typical value for a half-wave dipole of
  thin wire. Thicker elements (such as pipes) add capacitance and lower the Q, and
  the band becomes wider
- The bandwidth value changes depending on whether SWR 2 or SWR 1.5 is the criterion. Choose the criterion to match
  the transmit tolerance of the radio (in amateur radio, SWR 2 or below is often used
  as a rough guide)
- Even for the same antenna, when its length is off as in 7-2, the **center of this band only
  shifts**, and the width itself stays nearly the same (as long as Q does not change)

## Verification with LTspice

`sim/06-antenna-bandwidth.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; the default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other and is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 | 138.3 MHz | SWR | 2.01 | 2.01 | Agrees |
| Fig. 2 | 144 MHz | SWR | 1.40 | 1.40 | Agrees |
| Fig. 2 | 150 MHz | SWR | 1.99 | 1.99 | Agrees |

</details>

All 3 points agree with the figure readings.

## Sources

Original work.
The upper limit of field strength for very-low-power radio stations (at a distance of 3 m, 500 µV/m at 322 MHz or below and 35 µV/m at 322 MHz–10 GHz) is from
[Article 6, paragraph 1, item 1 of the Enforcement Regulations for the Radio Act](https://laws.e-gov.go.jp/law/325M50080000014).
