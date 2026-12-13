---
book: nanovna
chapter: 7
id: 7-10
title: λ/4 ground plane
tier: 100
source: 自作
board: —
device: H4
ja: 899f213e09525668fcf4fe2afa619e1a2baa9119
---

# 7-10 λ/4 ground plane

Measure at 145 MHz a ground plane (GP) antenna made of a quarter-wavelength vertical element and four **radials**
spreading out from the feed point. It belongs to the same family as the whip of 7-3, but
here look at how **the R at the feed point changes with the angle of the radials**. With the radials horizontal it is
about 36 Ω; **drooping them about 45° downward** brings it close to **about 50 Ω**, and the SWR drops close to 1 without a matching network.

## Equations checked in this experiment

| Equation | Meaning |
| --- | --- |
| **l ≈ 71.5 / f[MHz] [m]** | rough guide to the length of the vertical element (same as 7-3). 49 cm at 145 MHz |
| radial length ≈ about 1.05 times the element | rough guide. Four of 52 cm at 145 MHz |
| R at the feed point ≈ **36 Ω** (horizontal) → **about 50 Ω** (45° downward) | the more the radials droop, the higher R (rough guide; moves with nearby objects) |
| **SWR = 50 / R** (for R < 50 Ω, at resonance) | with X = 0 at resonance, the SWR is the ratio of R to 50 Ω |

## Schematic

The GP is represented by the equivalent circuit of its feed point (series R-L-C). Only R1 changes with the angle of the radials;
L1 and C1 keep the values that resonate at 145 MHz (set by the element length). No board is used.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/circuit/10-ground-plane.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 GP feed point (series RLC equivalent circuit)
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 4,2 6,2 l=$R_1$
  L1: inductor 6,2 8,2 250n
  C1: capacitor 8,2 10,2 4.82p
  G1: ground 2,3
  G2: ground 10,3
wires:
  - J1.1 -- 4,2
  - 10,2 -- 10,3
  - J1.2 -- 2,3
```

</details>

- R1 is 36 Ω with horizontal radials and 50 Ω at 45° downward (table below). These are **equivalent-circuit** values
- L1 = 250 nH is half of the dipole of 7-2 (500 nH). A GP is one side of a dipole completed by the mirror image in the ground,
  so both R and X are about half those of the dipole

Rough guide to building it:

| Item | Value |
| --- | --- |
| Vertical element | copper wire or aluminum rod about 2 mm in diameter, 49 cm. Soldered to the center pin of an SMA (female, panel mount) |
| Radials | four pieces of the same wire, 52 cm each, one in each of the four holes of the SMA flange |
| Feed | a calibrated NanoVNA connected directly to the SMA (or at the end of a coax calibrated with SOLT) |

## Sweep settings

The instrument is the VNA. The figures of this book are drawn with the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

This exercise has no wiring diagram — it measures the antenna itself, and there is no circuit to put on a board.

| Item | Value |
| --- | --- |
| Range | 120 MHz–170 MHz (resonance at 145 MHz in the middle) |
| Points | 201 |
| Calibration | SOLT |
| Display | S11 SWR, Smith chart |

**Radio waves are emitted**: When you sweep with an antenna connected, the output of the NanoVNA is radiated as it is.
The limit for a very-low-power radio station, which needs no license, is 500 µV/m at a distance of 3 m (322 MHz or below) and 35 µV/m
(322 MHz–10 GHz) (Article 6 of the Enforcement Regulations for the Radio Act). Even an output below 1 mW (0-3) can exceed this once it
leaves an antenna, so **sweep only while you measure, and do not keep sweeping with the antenna connected**.

The **screen you should see** with the radials horizontal.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/10-ground-plane-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 120M-170M 201
title: Fig. 2 Radials horizontal — 36 Ω at 145 MHz, SWR 1.39
dut:
  - series R 36
  - series L 250n
  - series C 4.82p
  - short
traces:
  - S11 swr
  - S11 smith
markers:
  - 140M
  - 145M
  - 150M
```

</details>

The **screen you should see** with the radials drooping 45° downward (same settings as Fig. 2; only R1 is 50 Ω).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/10-ground-plane-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 120M-170M 201
title: Fig. 3 Radials 45° down — 50 Ω at 145 MHz, SWR 1.00
dut:
  - series R 50
  - series L 250n
  - series C 4.82p
  - short
traces:
  - S11 swr
  - S11 smith
markers:
  - 140M
  - 145M
  - 150M
```

</details>

- On the Smith chart of Fig. 2 the resonance point is left of the center (r = 0.72); in Fig. 3 it is **exactly at the center**
- The SWR dip is 1.39 in Fig. 2 and 1.00 in Fig. 3. The width of the dip (SWR 2 or less) is wider in Fig. 3
- The figure chooses the scale of the SWR frame to fit the values, so it differs between Fig. 2 (1/division) and Fig. 3 (0.5/division).
  **Compare widths and heights with the readings and the table of values to check, not with the divisions**

## Values to check

Calculated values (equivalent circuit; the 36 Ω and 50 Ω of R1 are rough-guide values).

| Radials | Z at 145 MHz | SWR at 145 MHz | SWR at 140 MHz | SWR at 150 MHz | Width with SWR 2 or less |
| --- | --- | --- | --- | --- | --- |
| horizontal | 36 + j0 Ω | 1.39 | 1.64 | 1.63 | 136.8–153.7 MHz (16.9 MHz) |
| 45° downward | 50 + j0 Ω | 1.00 | 1.37 | 1.36 | 134.2–156.7 MHz (22.5 MHz) |

- **The angle of the radials alone changes R, and it matches 50 Ω without a matching network**. Drooping them also
  raises the resonance a little, so on the real antenna cut the element a little long and trim it while watching the SWR (same procedure as 7-2)
- Remove the radials and the outer conductor of the coax takes their place. Then just gripping the coax moves the SWR —
  the same phenomenon as "without a balun" in 7-8. **The radials also serve to stop the common-mode current**
- The amateur radio band around 145 MHz is 144–146 MHz. With either form the SWR is low enough

## Verification with LTspice

`sim/10-ground-plane.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; the default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other and is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 | 140 MHz | SWR | 1.64 | 1.64 | Agrees |
| Fig. 2 | 145 MHz | SWR | 1.39 | 1.39 | Agrees |
| Fig. 2 | 150 MHz | SWR | 1.63 | 1.63 | Agrees |
| Fig. 3 | 140 MHz | SWR | 1.37 | 1.37 | Agrees |
| Fig. 3 | 145 MHz | SWR | 1.00 | 1.00 | Agrees |
| Fig. 3 | 150 MHz | SWR | 1.36 | 1.36 | Agrees |

</details>

All 6 points agree with the figure readings.

## Sources

Original work. The feed-point impedance of a quarter-wavelength GP (about 36 Ω with horizontal radials, approaching about 50 Ω when the radials
droop) is standard material found in antenna engineering textbooks and in amateur radio antenna
guides.
The field-strength limits for a very-low-power radio station (at a distance of 3 m, 500 µV/m at 322 MHz or below and 35 µV/m at 322 MHz–10 GHz) follow
[Article 6, Paragraph 1, Item 1 of the Enforcement Regulations for the Radio Act](https://laws.e-gov.go.jp/law/325M50080000014).
