---
book: nanovna
chapter: 1
id: 1-2
title: Checking the three calibration points on the Smith chart (Open / Short / Load)
tier: 50
source: 自作
board: —
device: H4
ja: 38940bdac0cddb9982c35b216e9976cbc2de6997
---

# 1-2 Checking the three calibration points on the Smith chart (Open / Short / Load)

The three standards used in SOLT (1-1) each land on one fixed point of the Smith chart.
If you remember where these three points should be before you start calibrating, you can check by eye
whether a calibration kit is good and how well your homemade standards (3-4) turned out.

## Sweep settings

The instrument is the VNA. The figures of this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures them with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram — it is a calibration procedure, and there is no circuit to build (the standards are the supplied ones, or the homemade kit built in 3-4).

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz |
| Points | 101 |
| Calibration | not needed yet (look at the standards themselves before calibration) |
| Display | S11 Smith chart |

**Open** — nothing connected, the end is open. The ideal is Γ (gamma) = 1∠0°, the **right edge** of the Smith chart.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/vna/02-cal-standards-smith-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 1 Open — right edge of the Smith chart
dut: open
traces:
  - S11 smith
markers:
  - 100M
```

</details>

**Short** — the center conductor tied straight to GND. The ideal is Γ = 1∠180°, the **left edge** of the Smith chart.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/vna/02-cal-standards-smith-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 2 Short — left edge of the Smith chart
dut: short
traces:
  - S11 smith
markers:
  - 100M
```

</details>

**Load** — terminated with a 50 Ω resistor. The ideal is Γ = 0, the **center** of the Smith chart.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/vna/02-cal-standards-smith-3.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 3 Load (50 Ω) — center of the Smith chart
dut:
  - series R 50
  - short
traces:
  - S11 smith
markers:
  - 100M
```

</details>

- Ideally the Open and the Short stay at **the same point whatever the frequency**. A real standard has
  a slight capacitance (Open) or inductance (Short), and as the frequency rises
  the point moves away a little (these parasitics are discussed in 1-12)
- Ideally the Load stays **at the center whatever the frequency**. A real 50 Ω can also be checked
  by measuring it at DC (1-8)

## Values to check

| Standard | Ideal Γ | Position on the Smith chart | How a real one deviates |
| --- | --- | --- | --- |
| Open | 1∠0° | right edge (∞ Ω) | the higher the frequency, the further it turns clockwise (down) along the rim (from its capacitance) |
| Short | 1∠180° | left edge (0 Ω) | turns slightly at higher frequencies (from its inductance) |
| Load (50 Ω) | 0 | center | hardly moves (if it is a good resistor) |

If the three points are off these positions, suspect a damaged calibration kit or
the way it is connected (tightening, 0-2).

## Verification with LTspice (not applicable)

This exercise is about remembering the ideal positions of Open, Short and Load, and has no circuit to calculate. With the reflection coefficient Γ = (Z − 50) / (Z + 50), the Open (Z → ∞) gives Γ = 1∠0° (right edge),
the Short (Z = 0) gives Γ = −1 = 1∠180° (left edge), and the Load (Z = 50 Ω) gives Γ = 0 (center), which agrees with the text (arithmetic). The parasitics of real standards were put through LTspice in 1-7.

## Sources

Original work.

References: [Smith chart (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/スミスチャート), [Network analyzer (electrical) (Wikipedia)](https://en.wikipedia.org/wiki/Network_analyzer_(electrical))
