---
book: nanovna
chapter: 5
id: 5-3
title: Cable loss (1 m, 30 / 144 / 430 MHz)
tier: 50
source: 自作
board: —
device: H4
ja: e0fd5aef2df6399d8c3c755bb3d9bdf723e1ff0c
---

# 5-3 Cable loss (1 m, 30 / 144 / 430 MHz)

A coaxial cable is not perfectly lossless. The signal shrinks little by little through the **skin effect** in the
conductors and the loss in the dielectric. Connect a 1 m coaxial cable (RG-58 class) between CH0 and CH1, measure
S21, and compare the attenuation in three bands common in amateur radio (30 MHz, 144 MHz,
430 MHz).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/circuit/03-cable-loss.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 A 1 m cable between CH0 and CH1
parts:
  J1: sma 2,2 mirror
  J2: sma 8,2
  G1: ground 2,3
  G2: ground 8,3
wires:
  - J1.1 -- 5,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
notes:
  - text 2,1 center: CH0
  - text 8,1 center: CH1
  - text 5,2.7 center: 1 m coaxial cable
```

</details>

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4; the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram: it measures the cable itself, and there is no circuit to put on a board.

| Item | Value |
| --- | --- |
| Range | 10 MHz–500 MHz |
| Points | 401 |
| Calibration | SOLT. Open / Short / Load / Thru at the SMA on both ends of the cable |
| Display | S21 Log Mag |

The ideal `line` model has no loss, so the screen you should see (ideal) **stays at 0 dB**. A measurement
sinks below it. The amount it sinks is the loss of the cable itself.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/03-cable-loss.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 10M-500M 401
title: Fig. 2 S21 of a 1 m cable (ideal 0 dB, no loss)
dut:
  - line 50 1m vf 0.66
traces:
  - S21 logmag
markers:
  - 30M
  - 144M
  - 430M
notes:
  - text 160M 0dB: calculated loss −0.06 / −0.14 / −0.25 dB
```

</details>

## Values to check

An estimate calculated from the skin-effect equation (not a measurement). The conductor loss of a coaxial cable is
α (alpha) ∝ R_s (1/a + 1/b), with the surface resistance R_s = √(π (pi) f µ₀ / σ (sigma)). The attenuation per
meter is calculated with an inner conductor radius a ≈ 0.405 mm, an inner radius of the outer conductor
b ≈ 1.43 mm taken from the dielectric outer diameter (worked back from a relative permittivity of 2.30 and Z₀ = 50 Ω),
and a copper conductivity σ = 5.96 × 10⁷ S/m. The dielectric loss (assuming tan δ (delta) = 2 × 10⁻⁴) is about
0.01 dB even at 430 MHz and hardly matters.

| Frequency | Attenuation in 1 m (calculated) |
| --- | --- |
| 30 MHz | about 0.06 dB |
| 144 MHz | about 0.14 dB |
| 430 MHz | about 0.25 dB |

This equation treats both the center conductor and the outer conductor as smooth copper tubes. A real RG-58 has
a stranded center conductor and a braided outer conductor, so it comes out larger than this estimate
(1.5–2 times as a rough guide).

What this shows:

- **The attenuation grows roughly with the square root of the frequency** (as the skin-effect equation says).
  430 MHz is 14.3 times the frequency of 30 MHz, but the attenuation is only about 4 times larger
  (close to √14.3 ≈ 3.8)
- The value for 1 m looks small, but **running 10 m to the antenna makes it 10 times larger**.
  At 430 MHz that is about 2.5 dB by the estimate, and about 40 % of the power is lost in the line.
  A real cable loses even more. This is why feed lines are kept short and good cables are used at higher frequencies
  (5-13 covers cable loss in the GHz range)
- The numbers here are estimates from the skin-effect equation and shift with the real construction (stranded or solid),
  plating and dielectric material. **Measure and overlay the result to see how much they differ**

## Verification with LTspice

`sim/03-cable-loss.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives a coil is fixed at 1 µΩ).
This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 | 30 MHz | S21 | 0.00 dB | 0.00 dB | Agrees |
| Fig. 2 | 144 MHz | S21 | 0.00 dB | 0.00 dB | Agrees |
| Fig. 2 | 430 MHz | S21 | 0.00 dB | 0.00 dB | Agrees |

</details>

All 3 points agree with the figure readings.

## Sources

Original work. The attenuation estimate is a calculation with the skin-effect equation (conductor loss).

See also: [Skin effect (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/表皮効果), [Coaxial cable (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/同軸ケーブル)
