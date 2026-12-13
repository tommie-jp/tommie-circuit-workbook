---
book: nanovna
chapter: 7
id: 7-15
title: Patch antenna 2.4 GHz
tier: 200
source: 自作
board: CB
device: V2
ja: 66f18f428060c18b9d62972ef36fd3e402e49634
---

# 7-15 Patch antenna 2.4 GHz

Leave a **rectangle of copper (a patch)** on the top of a double-sided copper-clad board and make the whole back the ground, and that alone becomes an antenna.
It is a **microstrip patch antenna**, and it radiates strongly to the front (the direction the top of the board faces).
The dimensions follow from equations, but the **relative permittivity εr (epsilon r)** that goes into them spreads from about 4.2 to 4.7 from one FR4 board to another,
and the resonance shifts. A patch has a narrow bandwidth, so this shift is large enough to move it out of the band.

In this exercise, cut out a patch designed for εr = 4.4, measure its resonance with the V2, and if it is off, file down the radiating edge
to bring it into place. The exercise that measures the εr of FR4 itself is 5-15.

## Equations checked in this experiment

c is the speed of light (3.00 × 10<sup>8</sup> m/s), h is the board thickness (1.6 mm) and f is 2.44 GHz.

| Equation | Value (εr = 4.4) |
| --- | --- |
| width **W = c / (2f) × √(2 / (εr + 1))** | 37.4 mm |
| effective relative permittivity **εeff = (εr + 1)/2 + (εr − 1)/2 × (1 + 12h/W)<sup>−1/2</sup>** | 4.08 |
| edge extension **ΔL (Δ is delta) = 0.412h × (εeff + 0.3)(W/h + 0.264) / ((εeff − 0.258)(W/h + 0.8))** | 0.74 mm |
| length **L = c / (2f√εeff) − 2ΔL** | 28.9 mm |
| resistance seen at the edge (the feed edge) **R<sub>edge</sub>** (from the radiation conductances G1 and G12) | 321 Ω |
| inset depth **y<sub>0</sub> = (L/π (π is pi)) × arccos √(50 / R<sub>edge</sub>)** | 10.7 mm |

- The patch resonates at **a half wavelength in the direction of the length L** (it is made shorter by the edge extension ΔL).
  The radio waves leave from the two edges at the top and bottom (the edges of width W)
- The resistance at the middle of the edge (the feed edge) is high, 321 Ω. So the line is pushed into the patch by y<sub>0</sub>
  (inset feed) and fed where the resistance is 50 Ω. The resistance falls toward the center as cos²
- With εr of 4.2 the resonance is 2496 MHz, with 4.6 it is 2388 MHz (same equations; both are calculated values). **A difference of ±0.2 shifts it by about ±55 MHz**

## Schematic

The **equivalent circuit** of the patch seen from the feed point (near resonance only). The patch is a half-wave resonator open at both ends,
and at the feed point it looks like a parallel resonance (L ∥ R ∥ C) (the same form as the inverted-F of 7-14).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/circuit/15-patch-2g4.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Feed point of a patch (parallel RLC equivalent)
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 4,2 4,4 50
  L1: inductor 6,2 6,4 0.116n
  C1: capacitor 8,2 8,4 l=$C_1$
  G1: ground 2,5
wires:
  - J1.1 -- 4,2
  - 4,2 -- 6,2
  - 6,2 -- 8,2
  - J1.2 -- 2,4
  - 2,4 -- 2,5
  - 2,4 -- 4,4
  - 4,4 -- 6,4
  - 6,4 -- 8,4
```

</details>

| Board | C1 | Resonance f<sub>0</sub> | Q |
| --- | --- | --- | --- |
| εr = 4.4 (as designed) | 36.7 pF | 2439.3 MHz | 28 |
| εr = 4.6 (a board with higher permittivity) | 38.3 pF | 2387.8 MHz | 29 |

R1 = 50 Ω is the value after matching with the inset. Q = 28 comes from the following estimate (rough guide):
the Q of radiation alone is about 64 from the empirical equation for the bandwidth of a patch (1.1 % at SWR 2), and the Q of the FR4 loss (tan δ (tan delta) = 0.02) is
1 / tan δ = 50. Combining the two gives 1 / (1/64 + 1/50) ≈ 28. **The fraction that goes into radiation (the efficiency) is 28 / 64 ≈ 44 %**.

## Wiring diagram

Cut 70 mm × 70 mm out of a 7×10 cm double-sided FR4 board (thickness 1.6 mm, εr 4.4 as a rough guide), peel off the top and leave the patch and the feed line.
The back stays solid copper (GND).

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/copper/15-patch-2g4.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
board:
  size: 70x70mm
  ground: back
title: Fig. 2 2.44 GHz patch antenna (inset feed)
f: 2.44G
copper:
  P1: pad 35,21.1 37.4x18.2mm
  P2: pad 24.39,35.55 16.16x10.7mm
  P3: pad 45.61,35.55 16.16x10.7mm
  F1: line 35,70 35,30.2 3.06mm
parts:
  J1: sma bottom 35 CH0
notes:
  - dim 16.3,7 53.7,7
  - dim 11,12 11,40.9
  - dim 59,30.2 59,40.9
  - text 42,45: 1 mm gap (both sides)
  - arrow 42,44 37.1,39
```

</details>

| What | Dimensions and placement |
| --- | --- |
| board | double-sided FR4, thickness 1.6 mm, 70 mm × 70 mm. The back is solid copper (GND) |
| patch (one piece from P1 to P3) | width 37.4 mm × length 28.9 mm. 12 mm from the top edge, centered left to right. P1, P2 and P3 are one piece of copper drawn split by the gaps |
| inset | pushed in 10.7 mm from the middle of the bottom edge. **A 1 mm wide gap** on each side of the feed line |
| feed line (F1) | width 3.06 mm (calculated for 50 Ω). From the SMA at the bottom edge into the patch (30.2 mm from the top edge) |
| edge SMA (J1) | the middle of the bottom edge. The center pin to F1, the shell legs to the solid copper on the back |

- The patch is placed so that there is **10 mm or more of ground** around it (about 6 times the thickness). With a narrow ground the resonance and the direction change
- 70 mm × 70 mm does not fit on a 5×7 cm board (the patch width of 37.4 mm plus the ground on the left and right exceeds 57 mm), so
  cut it out of a 7×10 cm board
- Above 1 GHz, the loss of FR4 and the spread of εr matter. This exercise measures that spread and matches it, so FR4 is used as it is
- The 1 mm of the gaps is a rough guide for the width. The width of the gaps also moves the resistance at the feed point a little

## Sweep settings

The instrument is the VNA. The figures of this exercise are drawn with the NanoVNA V2 (a historical model), and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).
The NanoVNA-H4 goes only up to 1.5 GHz, so it cannot measure this.

| Item | Value |
| --- | --- |
| Range | 2.2 GHz–2.7 GHz (the dip falls inside for any εr from 4.2 to 4.7) |
| Points | 201 (every 2.5 MHz) |
| Calibration | SOLT (at the end of the cable) |
| Display | S11 SWR, Smith chart |

- Point the face of the patch up (at the ceiling) and hold it by the root of the cable. Do not put a hand or anything within 10 cm above the top (the radio waves go out to the front)
- **Radio waves are emitted**: sweep only while measuring (same as 7-12 and 7-13)

The **screen you should see** as designed (εr = 4.4).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/15-patch-2g4-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 2.2G-2.7G 201
title: Fig. 3 εr 4.4 — SWR 1.02 at 2.44 GHz, edges 2.3, 2.5
dut:
  - series L 0.116n rp 50 cp 36.7p
  - short
traces:
  - S11 swr
  - S11 smith
markers:
  - 2388M
  - 2402M
  - 2440M
  - 2480M
notes:
  - band 2400M 2483.5M: 2.4 GHz band
```

</details>

The **screen you should see** when the patch is made on a board with εr of 4.6 (same settings as Fig. 3).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/15-patch-2g4-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 2.2G-2.7G 201
title: Fig. 4 εr 4.6 — dip at 2.39 GHz, SWR 3+ in most of band
dut:
  - series L 0.116n rp 50 cp 38.3p
  - short
traces:
  - S11 swr
  - S11 smith
markers:
  - 2388M
  - 2402M
  - 2440M
  - 2480M
notes:
  - band 2400M 2483.5M: 2.4 GHz band
```

</details>

- In Fig. 3 the dip is in the middle of the band, but the width of the dip (61 MHz at SWR 2 or less) is narrower than the band (83.5 MHz).
  The trace on the Smith chart is a circle through the center, and at the band edges (markers 2 and 4) it moves far above and below the center
- In Fig. 4 the dip goes outside the left edge of the band (2388 MHz). **With the same dimensions and the same cutting, a different board gives this**
- If the dip is low, file down the top edge of the patch (the radiating edge) to shorten L. With Δf the amount to raise it,
  the length to remove is (L + 2ΔL) × Δf / f<sub>target</sub> = 30.4 × 52 / 2440 = **0.65 mm** (from Fig. 4 to Fig. 3).
  Do not change the inset depth y<sub>0</sub> (the resistance at the feed point hardly moves)

## Values to check

Calculated values (equivalent circuit; R, L and C are rough guides).

| Board | 2388 MHz | 2402 MHz | 2440 MHz | 2480 MHz | Width with SWR 2 or less |
| --- | --- | --- | --- | --- | --- |
| εr = 4.4 | 20.6 + j24.6 Ω, SWR 3.11 | 28.6 + j24.7 Ω, SWR 2.32 | 50.0 − j0.9 Ω, SWR 1.02 | 26.8 − j24.9 Ω, SWR 2.46 | 2409–2470 MHz (61 MHz, 2.5 %) |
| εr = 4.6 | 50.0 − j0.3 Ω, SWR 1.01 | 44.8 − j15.3 Ω, SWR 1.40 | 19.6 − j24.4 Ω, SWR 3.24 | 8.7 − j19.0 Ω, SWR 6.59 | 2359–2417 MHz (59 MHz) |

- **The bandwidth of the patch (2.5 %) is narrower than the inverted-F of 7-14 (6 %) and cannot cover the whole 2.4 GHz band (3.4 %)**.
  The centers of Wi-Fi channels 1 to 12 (2412–2467 MHz) are inside the dip, and 13 (2472 MHz) falls on the edge of the dip
- The bandwidth of an FR4 patch is as wide as 2.5 % **because the loss lowers Q**. On a lossless board (such as PTFE with εr 2.2)
  the bandwidth is narrow and the efficiency high. Even when the S11 dip is deep, about half of the power that goes in becomes heat in the board (the 44 % efficiency estimate).
  **The VNA's S11 does not tell the efficiency** (find it with the Wheeler cap of 7-22)
- A difference of 0.2 in εr becomes a shift of 52 MHz, which is nearly equal to the bandwidth (61 MHz). A patch is meant to be **built, then measured and matched**

## Verification with LTspice

`sim/15-patch-2g4.cir` runs the `dut:` model of the figure (L ∥ R ∥ C to GND) through an LTspice AC analysis
(a 50 Ω source; the series resistance of the inductor is fixed at 1 µΩ). `.meas` reads |Γ (gamma)| = |2·V − 1| from the voltage at CH0, and this is turned into SWR.
This compares ideal models with each other and is not a measurement. LTspice cannot calculate the patch dimensions, the edge resistance, the inset depth or the resonance shift due to εr
(an electromagnetic field calculation is needed), so the equations above were worked out in Python (G1 and G12 by numerical integration).

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 2402 MHz | SWR | 2.32 | 2.318 | Agrees |
| Fig. 3 | 2440 MHz | SWR | 1.02 | 1.017 | Agrees |
| Fig. 3 | 2480 MHz | SWR | 2.46 | 2.462 | Agrees |
| Fig. 4 | 2388 MHz | SWR | 1.01 | 1.006 | Agrees |
| Fig. 4 | 2402 MHz | SWR | 1.40 | 1.405 | Agrees |
| Fig. 4 | 2440 MHz | SWR | 3.24 | 3.237 | Agrees |
| Fig. 4 | 2480 MHz | SWR | 6.59 | 6.593 | Agrees |

</details>

## Sources

Original work. The equations for the width, effective relative permittivity, edge extension, length, edge resistance (radiation conductances G1 and G12) and inset feed are
the standard equations of the transmission-line model of a microstrip patch (C. A. Balanis, *Antenna Theory*, Chapter 14).
The empirical equation for the bandwidth (1.1 % at SWR 2) is an approximation used for patches on thin boards, used here as a rough guide.

See also: [Microstrip antenna (Wikipedia)](https://en.wikipedia.org/wiki/Microstrip_antenna), [Patch antenna (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E3%83%91%E3%83%83%E3%83%81%E3%82%A2%E3%83%B3%E3%83%86%E3%83%8A)
