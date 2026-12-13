---
book: nanovna
chapter: 5
id: 5-18
title: What bending a cable changes
tier: 200
source: 自作
board: —
device: H4
ja: ab173d3795c105411a9efd0575a40f2179df3f6d
---

# 5-18 What bending a cable changes

When a coaxial cable is bent, what changes and what does not? If it is only bent gently,
**loss and reflection hardly change, and the phase moves slightly** (5-17). But if it is bent tighter than the
allowed radius, stepped on, or squeezed with a cable tie so that **the cross-section is crushed**, Z₀ drops at that
spot alone and a peak rises in the TDR. This exercise looks at what the H4 TDR and S11 show when the middle of a 2 m
RG-58 is crushed over just 2 cm.

## Equations checked in this experiment

The Z₀ of a coaxial line is (60 / √ε<sub>r</sub>) × ln(b / a) (ε<sub>r</sub> (epsilon) is the relative permittivity of the dielectric, a the radius of the center conductor,
b the inner radius of the outer conductor). For RG-58 (a = 0.405 mm, b = 1.43 mm, ε<sub>r</sub> = 2.30) it is 49.9 Ω (ohm).

When the cable is crushed, the outer conductor comes closer to the center conductor, b gets smaller and Z₀ drops. **If b shrinks by 20 % to 1.15 mm,
Z₀ = 41.3 Ω**. Here, rounded, the crushed spot is **assumed** to be **a 40 Ω line 2 cm long**
(the real value depends on how it is crushed. Measuring and reading it is this exercise).

The reflection coefficient at the entrance of the crushed spot is Γ (gamma) = (40 − 50) / (40 + 50) = **−0.11**. At the exit it is +0.11, and
the two reflections are only 2 cm apart (4 cm round trip), so at low frequencies they cancel, and the higher the frequency, the more they show.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/circuit/18-cable-bend.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 1 m + crushed 2 cm (equivalent) + 1 m, 50 Ω Load
parts:
  J1: sma 2,2 mirror CH0
  TL1: tline 3,2 5,2 50 l=$\mathrm{TL}_1$
  TL2: tline 6,2 8,2 40 l=$\mathrm{TL}_2$
  TL3: tline 9,2 11,2 50 l=$\mathrm{TL}_3$
  R1: resistor 12,2 12,4 50
  G1: ground 2,3
  G2: ground 12,4
wires:
  - J1.1 -- 3,2
  - 5,2 -- 6,2
  - 8,2 -- 9,2
  - 11,2 -- 12,2
  - J1.2 -- 2,3
notes:
  - text 4,2.7 center: 1 m
  - text 7,2.7 center: crushed 2 cm
  - text 10,2.7 center: 1 m
```

</details>

- TL1–TL3 are one RG-58 (2 m, velocity factor 0.66). TL2 is the **equivalent circuit** of the crushed spot
- R1 is the Load of the calibration kit (50 Ω). Terminating the end leaves only the reflection of the crushed spot
- Crush **a cable you can throw away**. Clamp it in a vise, or tighten a cable tie hard over a thin rod

## Sweep settings

The instrument is the VNA. The figures in this book are drawn for the NanoVNA-H4; the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

This exercise has no wiring diagram: the cable is bent and crushed and measured, and there is no circuit to build.

| Item | Value |
| --- | --- |
| Range | 1 MHz–1.5 GHz (up to the top end of the H4. Seeing 2 cm needs a wide range) |
| Points | 401 (TDR needs an evenly spaced sweep) |
| Calibration | SOLT. Open / Short / Load / Thru at the root of TL1 (the SMA of CH0) |
| Display | S11 TDR (velocity factor 0.66) and Log Mag |

Procedure: (1) measure it straight (the TDR is flat) → (2) bend the middle into a loop 10 cm in diameter and measure →
(3) crush the middle over just 2 cm and measure. (1) and (2) give almost the same screen. The screen you should see for (3)
(ideal model).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/18-cable-bend.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-1.5G 401
title: Fig. 2 Crushed 2 cm — peak 0.10 at 1 m, S11 rising with f
dut:
  - line 50 1m vf 0.66
  - line 40 2cm vf 0.66
  - line 50 1m vf 0.66
  - series R 50
  - short
traces:
  - S11 tdr vf 0.66
  - S11 logmag
markers:
  - 300M
  - 900M
  - 1.5G
```

</details>

## Values to check

Calculated values (from the assumption of 40 Ω and 2 cm).

| Item | Value |
| --- | --- |
| TDR peak in Fig. 2 | **1.005 m** (the crushed spot. Height 0.10) |
| S11 in Fig. 2 (300 MHz) | −27.42 dB |
| S11 in Fig. 2 (900 MHz) | −18.36 dB |
| S11 in Fig. 2 (1.5 GHz) | −14.88 dB |
| Loose loop (step 2) | TDR flat, S11 stays below −40 dB (rough guide) |

- **A gentle bend does not change Z₀**, because the shape of the cross-section (b / a) is kept. What bending mainly moves is the phase
  (5-17), and the loss hardly changes either. The radius at which RG-58 may be bent repeatedly is about 10 times the outer diameter
  (50 mm) as a rough guide (check the manufacturer's data)
- **When crushed, Z₀ drops at that spot alone**. The TDR shows a peak of height 0.10 at 1 m (close to |Γ| = 0.11,
  a little lower because of the window). The position of the peak tells where it was crushed
- S11 is nearly 0 at low frequencies (the reflections at the entrance and the exit cancel). It is −27 dB at 300 MHz and −15 dB at 1.5 GHz:
  **it grows with frequency**. Used at low frequencies you do not notice it; it first causes trouble when used at GHz
- The TDR in this figure (band-pass) tells only the height of the peak. Set the H4 TDR to **LOW PASS STEP** (2-7), and
  the crushed spot **dips below** the 50 Ω line (Z₀ is lower). A spot where the center conductor has shifted away, or a connector coming loose,
  **rises above** it (Z₀ is higher). **The direction of the peak tells a crush from an opening**
- A cable once crushed does not recover when straightened. Do not use a cable that shows a peak for GHz measurements

## Verification with LTspice

`sim/18-cable-bend.cir` runs the `dut:` model of the figure through an LTspice AC analysis (50 Ω source, end terminated with 50 Ω, lossless T element). This compares ideal models with each other, not measurements.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 | 300 MHz | S11 | −27.42 dB | −27.42 dB | Agrees |
| Fig. 2 | 900 MHz | S11 | −18.36 dB | −18.36 dB | Agrees |
| Fig. 2 | 1.5 GHz | S11 | −14.88 dB | −14.88 dB | Agrees |

</details>

.meas gives \|S11\| as a linear value (0.0426, 0.121, 0.180), so it was converted to dB with 20 log₁₀.

The position of the TDR peak does not come out of an AC analysis, so it was checked by arithmetic. The entrance of the crushed spot is at 1 m, a round trip of 2 × 1 / (0.66 × 2.998 × 10⁸) = 10.1 ns.
The two reflections at the entrance and the exit (1.02 m) are only 2 cm apart, closer than the resolution of the H4 at 1.5 GHz (0.066 m, the equation of 2-7), so they merge into one peak,
and check reads it at 1.005 m, toward the middle. Z₀ = 41.3 Ω (b = 1.15 mm) is also arithmetic from the equation above.

## Sources

Original work.

See also: [Coaxial cable (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/同軸ケーブル), [Time-domain reflectometer (Wikipedia)](https://en.wikipedia.org/wiki/Time-domain_reflectometer)
