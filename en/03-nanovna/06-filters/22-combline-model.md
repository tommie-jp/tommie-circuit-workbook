---
book: nanovna
chapter: 6
id: 6-22
title: Combline Model
tier: 200
source: 自作
board: CB
device: V2
ja: 5045584e080982e83858be4b6c026653630e8d72
---

# 6-22 Combline Model

A **combline** is a filter made of resonators: short lines laid side by side with **the same end** of each grounded and a small
capacitor at the other end. They stand like the teeth of a comb, hence the name.
The lines can be shorter than λ/4 (λ (lambda) is the wavelength on the line; here 60°),
and the resonant frequency can be tuned with the end capacitors.

Build a two-line combline that passes the 2.4 GHz band (Wi-Fi, Bluetooth) on a copper-clad board,
and **measure how strongly the two resonators are coupled (the coupling coefficient k) from the spacing of the two split peaks**.
Then raise the position of the input and output (the tap) and measure it as a filter. The H4 goes only up to 1.5 GHz, so
this exercise is measured with the V2 (or the LiteVNA64).

## Equations checked in this experiment

When two resonators are brought close, one resonance splits into two: in the **even mode** the two swing in the same direction,
and in the **odd mode** in opposite directions, and their frequencies f<sub>e</sub> and f<sub>o</sub> differ.
How far they split is the strength of the coupling:

**k = |f<sub>o</sub>² − f<sub>e</sub>²| / (f<sub>o</sub>² + f<sub>e</sub>²)**

To make a bandwidth BW with a 2-section Butterworth, k = BW / (f₀ √(g₁g₂)) (g₁ = g₂ = 1.414).
The strength of the input and output coupling is the external Q (Q<sub>e</sub> = g₁ f₀ / BW); the higher the tap is raised from the grounded end,
the lower Q<sub>e</sub> becomes (the wider the band).

Calculated values for the dimensions of this exercise (FR4, 1.6 mm thick, relative permittivity 4.4 assumed):

| Quantity | Value | How it is found |
| --- | --- | --- |
| Line width w | 1.5 mm | 73 Ω for a single line. Effective relative permittivity 3.15 |
| Length L | 11.5 mm | 60° at 2.44 GHz |
| Gap between the two s | 3.5 mm | even mode 79.0 Ω, odd mode 68.6 Ω (approximations of Garg and Bahl, a rough guide) |
| End capacitor C<sub>L</sub> | 0.5 pF | 1608 C0G |
| Grounded end | wrap the board edge to the back GND with copper foil tape | inductance assumed 0.1 nH |
| f<sub>e</sub> and f<sub>o</sub> (tap at the bottom) | 2.332 GHz, 2.516 GHz | coupled-line calculation |
| k | 0.076 | equation above |
| Rough bandwidth | k × f₀ × 1.414 ≈ 260 MHz | 2.31–2.57 GHz. Includes Wi-Fi's 2.400–2.4835 GHz with margin |
| Tap | 1.6 mm from the grounded end | position giving Q<sub>e</sub> ≈ 14 (the peak was flattened with the coupled-line calculation) |

The approximation for the gap loses accuracy where s exceeds twice the board thickness. So **measure the gap after building it
to confirm it** (step 1 below). In a combline the frequency can be tuned afterward with the end capacitors and Q<sub>e</sub> with the tap,
but **k is set by the gap and cannot be fixed after cutting**.

## Parts

| Part | Value or dimensions | Note |
| --- | --- | --- |
| Board | double-sided FR4, 1.6 mm, 30 × 20 mm | the back is all GND |
| R1 and R2 (resonators) | lines 1.5 mm wide and 11.5 mm long, 5 mm between centers | leave the front copper with a cutter knife |
| C1 and C2 | 0.5 pF, 1608, C0G | tolerance ±0.1 pF (±20 %). The frequency can move by ±8 %, so have 0.47 and 0.56 pF ready for tuning |
| GND islands | 2 × 2 mm, two vias | ground the upper ends of C1 and C2 |
| Input and output lines | 3.06 mm wide (50 Ω) | attached 1.6 mm from the lower end of the resonators |
| Copper foil tape | 5 mm wide | at the lower edge of the board, wrap the resonator ends into the back GND and solder |
| J1 and J2 | edge SMA | |

## Schematic

The two resonators cannot be drawn as "coupled lines" with even and odd modes, so the figure draws an equivalent circuit:
each resonator is a grounded line (split below and above the tap) with its end capacitor, and the coupling of the two is
lumped into a small capacitance C<sub>K</sub> between the upper ends. C<sub>K</sub> is not a part.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/circuit/22-combline-model.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Two-line combline (equivalent, CK is the coupling)
parts:
  J1: sma 2,4 mirror CH0
  T1A: tline 4,6 4,4 94.9
  T1B: tline 4,4 4,2 94.9
  C1: capacitor 6,2 6,4 0.5p
  CK: capacitor 7,2 9,2 0.063p
  C2: capacitor 10,2 10,4 0.5p
  T2B: tline 12,4 12,2 94.9
  T2A: tline 12,6 12,4 94.9
  J2: sma 14,4 CH1
  G1: ground 2,5
  G2: ground 4,6
  G3: ground 6,4
  G4: ground 10,4
  G5: ground 12,6
  G6: ground 14,5
wires:
  - J1.1 -- 4,4
  - 4,2 -- 6,2 -- 7,2
  - 9,2 -- 10,2 -- 12,2
  - 12,4 -- J2.1
  - J1.2 -- 2,5
  - J2.2 -- 14,5
notes:
  - text 8,7.3 center: T1A, T2A 1.7 mm, T1B, T2B 8.89 mm (94.9 Ω, vf 0.563)
```

</details>

## Wiring diagram

The dimension drawing of the front. The two vertical lines are the resonators, and their lower ends (y = 20 mm) are the board edge. Copper foil tape is
wrapped around the edge to connect to the back GND (the path to GND is shorter than through a via). C1 and C2 sit vertically on the upper ends,
and the GND islands above them go down to the back through vias.

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/copper/22-combline-model.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
title: Fig. 2 Two-line combline (2.44 GHz, 3.5 mm gap)
f: 2.44G
board:
  size: 30x20mm
  h: 1.6mm
  er: 4.4
  ground: back
style:
  back: off
copper:
  R1: line 12.5,8.5 12.5,20 1.5mm
  R2: pad 17.5,14.25 1.5x11.5mm
  F1: line 0,12 6,12 6,18.4 11.75,18.4 3.06mm
  F2: line 30,12 24,12 24,18.4 18.25,18.4 3.06mm
  G1: pad 12.5,6.4 2x2mm
  G2: pad 17.5,6.4 2x2mm
  V1: via 12,6
  V2: via 13,6
  V3: via 17,6
  V4: via 18,6
parts:
  J1: sma left 12 CH0
  J2: sma right 12 CH1
  C1: capacitor/1608 12.5,7.9 r90 0.5p
  C2: capacitor/1608 17.5,7.9 r90 0.5p
notes:
  - dim 12.5,3.5 17.5,3.5
  - text 18.5,2.5: R1, R2 are 11.5 mm long
  - text 15,22: lower edge to back GND with copper tape
```

</details>

| What | Dimensions and placement |
| --- | --- |
| Resonators R1 and R2 | 1.5 mm wide, 11.5 mm long (y = 8.5–20 mm), 5 mm between centers (3.5 mm gap) |
| Input and output F1 and F2 | 3.06 mm wide, 50 Ω. Bent into an L from the SMA (y = 12 mm), with the center 1.6 mm from the lower edge (y = 18.4 mm), butting into the resonator |
| C1 and C2 | sit vertically between the upper end of the resonator and the GND island |
| Lower edge | leave the resonator ends up to the edge, wrap copper foil tape from front to back and solder |

## Sweep settings

The instrument is a VNA (NanoVNA V2; the LiteVNA64 measures it with the same procedure). The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1.5 GHz–3 GHz (up to the upper limit of the V2) |
| Points | 301 (every 5 MHz) |
| Calibration | SOLT, at the ends of the CH0 and CH1 cables |
| Display | S21 and S11 Log Mag |

Procedure:

1. **Measure k**: first attach the input and output lines at the lower end of the resonators (0.3 mm from the edge; lower the tap).
   The coupling is weak, so **two peaks** stand up in S21 (2.332 GHz and 2.516 GHz by calculation, −19 dB between them).
   Find k from the frequencies of the two peaks and compare it with the calculated 0.076
2. **Tune the frequency**: if the middle of the two peaks (√(f<sub>e</sub> f<sub>o</sub>) = 2.42 GHz) is off
   2.44 GHz, change C1 and C2 by the same amount (smaller raises it)
3. **Make it a filter**: raise the input and output lines to 1.6 mm from the edge. The two peaks join into one flat peak

The expected screen after step 3 (equivalent circuit model; velocity factor of the lines vf = 1/√3.15 = 0.563).
The model values were chosen to fit the S21 of the coupled-line calculation (line 94.9 Ω, C<sub>L</sub> 0.446 pF,
C<sub>K</sub> 0.0631 pF). The markers are at both edges of the Wi-Fi band and about ±240 MHz outside it.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/22-combline-model.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 1.5G-3G 301
title: Fig. 3 Combline (equivalent) — within −0.6 dB over Wi-Fi
dut:
  - shunt line 94.9 1.70mm vf 0.563 short
  - line 94.9 8.89mm vf 0.563
  - shunt C 0.446p
  - series C 0.0631p
  - shunt C 0.446p
  - line 94.9 8.89mm vf 0.563
  - shunt line 94.9 1.70mm vf 0.563 short
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 2.2G
  - 2.4G
  - 2.4835G
  - 2.7G
notes:
  - band 2.4G 2.4835G
```

</details>

## Values to check

The readings of Fig. 3 and the calculation with coupled lines (even and odd modes), lossless.

| Frequency | Fig. 3 (equivalent circuit) S21 / S11 | Coupled-line calculation S21 / S11 |
| --- | --- | --- |
| 2.2 GHz | −11.18 / −0.34 dB | −12.20 / −0.27 dB |
| 2.4 GHz | −0.58 / −9.03 dB | −0.40 / −10.60 dB |
| 2.4835 GHz | −0.01 / −27.80 dB | −0.19 / −13.78 dB |
| 2.7 GHz | −12.41 / −0.26 dB | −13.24 / −0.21 dB |

| Item | Fig. 3 (equivalent circuit) | Coupled-line calculation |
| --- | --- | --- |
| −3 dB bandwidth | 2.279–2.562 GHz | 2.307–2.565 GHz |
| S21 at 1.5 GHz | −45.1 dB | −29.6 dB |
| S21 at 3 GHz | −22.8 dB | −21.5 dB |

- In the passband and up to ±250 MHz outside it, the S21 of the two calculations agree within 1–2 dB (the depth of the S11 dip does not agree). **The equivalent circuit is usable only
  close to the band**. At 1.5 GHz they differ by as much as 15 dB (because the coupling is lumped into one capacitance).
  Far from the band, read the measured values or the coupled-line calculation
- Loss is not included. If the Q<sub>u</sub> of a resonator on an FR4 line is taken as 80 (a rough guide), the peak drops by
  4.343 × (2.44 / 0.26) × 2.83 / 80 ≈ **1.4 dB**. If the real peak drops much more than that,
  suspect the soldering of the copper foil tape at the edge (the grounded end)
- If the k measured in step 1 is off 0.076, it is the error of the approximation. Too large a k widens the band;
  too small a k lowers the top of the peak. When remaking the gap, estimate that k becomes about 0.01 smaller for every 0.5 mm wider s
  (by calculation 0.087 at s = 3 mm, 0.076 at 3.5 mm, 0.066 at 4 mm)
- The floor below 2 GHz and above 2.9 GHz (−20 to −30 dB) cannot be made deep with a few combline sections.
  If you know where you want deep attenuation, combine it with a commercial chip bandpass or a filter with attenuation poles

## Verification with LTspice

`sim/22-combline-model.cir` runs the `dut:` model of the figure through an LTspice AC analysis (50 Ω source and 50 Ω termination; the lines are lossless T elements).
This compares ideal models with each other. It is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 2.2 GHz | S21 / S11 | −11.18 dB / −0.34 dB | −11.18 dB / −0.34 dB | Agrees |
| Fig. 3 | 2.4 GHz | S21 / S11 | −0.58 dB / −9.03 dB | −0.58 dB / −9.03 dB | Agrees |
| Fig. 3 | 2.4835 GHz | S21 / S11 | −0.01 dB / −27.80 dB | −0.01 dB / −27.80 dB | Agrees |
| Fig. 3 | 2.7 GHz | S21 / S11 | −12.41 dB / −0.26 dB | −12.41 dB / −0.26 dB | Agrees |

</details>

All 4 points agree with the figure readings.

LTspice has no coupled-line element, so the coupled-line (even and odd mode) calculation was done in Python by building the Y matrix of the
even- and odd-mode lines and solving the node equations (arithmetic). The "Coupled-line calculation" column of the table and
f<sub>e</sub>, f<sub>o</sub>, k and the rough bandwidth come from this calculation.

## Sources

Original work. The even- and odd-mode equations of coupled microstrip are the approximations of Garg and Bahl
(R. Garg, I. J. Bahl, "Characteristics of Coupled Microstriplines", IEEE Trans. MTT, 1979),
and the single line uses the equations of Hammerstad and Jensen.

See also: [Microstrip (Wikipedia)](https://en.wikipedia.org/wiki/Microstrip), [Prototype filter (Wikipedia)](https://en.wikipedia.org/wiki/Prototype_filter)
