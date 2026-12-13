---
book: nanovna
chapter: 7
id: 7-22
title: Imitating radiation efficiency (Wheeler cap)
tier: 200
source: 自作
board: —
device: H4
ja: 670b4a055055896bbd15ee7ce16fc94f7938e3ee
---

# 7-22 Imitating radiation efficiency (Wheeler cap)

An antenna with an SWR close to 1 is not necessarily an antenna that radiates well. A 50 Ω resistor (dummy load) also has an SWR of 1,
but it radiates nothing at all. The R at the feed point is the sum of the **radiation resistance R<sub>rad</sub>** (the part that leaves as radio waves) and the **loss resistance R<sub>loss</sub>**
(the part that becomes heat in the conductors, the coil and the ground plane), and the VNA shows only the sum.

The **Wheeler cap** is a method that separates the two with the VNA alone. When the antenna is completely covered by a metal cover (cap),
the waves cannot get out, only the R<sub>rad</sub> part disappears, and R<sub>loss</sub> remains. Measure R twice, with and without the cover, and
the radiation efficiency follows. Here a short loaded 435 MHz monopole (a 7 cm rod with a coil at its base) stands on a metal ground plane,
and a metal can about the size of a kitchen pot serves as an "imitation" cap.

## Equations checked in this experiment

| Equation | Meaning |
| --- | --- |
| **R<sub>free</sub> = R<sub>rad</sub> + R<sub>loss</sub>** | R at resonance without the cover (free space) |
| **R<sub>cap</sub> = R<sub>loss</sub>** | R at resonance inside the cover (no waves get out, so R<sub>rad</sub> disappears) |
| **η = (R<sub>free</sub> − R<sub>cap</sub>) / R<sub>free</sub>** | Radiation efficiency η (eta). With 15 Ω and 3 Ω it is 80 % (−0.97 dB) |
| **r ≈ λ / 2π** | Rough guide to the cap radius (the radius of Wheeler's "radiansphere"; λ (lambda) is the wavelength, π (pi) the ratio of circumference to diameter). 11.0 cm at 435 MHz (λ = 69.0 cm) |
| **f<sub>cav</sub> = 2.744 c / (2π a)** | Lowest resonance (a TM mode) of the cavity formed by a hemispherical cap of radius a and the ground plane. 873 MHz for a = 15 cm |

Conditions of use (assumptions of Wheeler's method):

- **The antenna is small** (the whole fits in a sphere of radius λ/2π). The 7 cm loaded monopole meets this. A half-wave dipole does
  not fit, so the method does not suit it
- For a **series resonance** (a short rod that can be modeled as series R-L-C), compare R. For a small loop (parallel resonance), compare
  the conductance G in place of R
- **The cap does not resonate as a cavity** (the sweep range is well below f<sub>cav</sub>). If the cap is too close to the antenna,
  it changes even the L and C of the antenna

## Schematic

The antenna is represented by a series R-L-C equivalent circuit. R1 is R<sub>rad</sub> and R2 is R<sub>loss</sub>. **Putting the cap on makes R1 zero**.
No board is used.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/circuit/22-wheeler-cap.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Small monopole feed point (equivalent), Rrad, Rloss
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 4,2 6,2 12 l=$R_\mathrm{rad}$
  R2: resistor 6,2 8,2 3 l=$R_\mathrm{loss}$
  L1: inductor 8,2 10,2 200n
  C1: capacitor 10,2 12,2 0.669p
  G1: ground 2,3
  G2: ground 12,3
wires:
  - J1.1 -- 4,2
  - 12,2 -- 12,3
  - J1.2 -- 2,3
```

</details>

- R1 = 12 Ω and R2 = 3 Ω are **assumed** values; they change with the construction (the Q of the coil, the size of the ground plane). Measuring them is the point of this exercise
- L1 = 200 nH and C1 = 0.669 pF are equivalent-circuit values (resonance at 435 MHz). Most of L1 is the loading coil, and C1 is the capacitance between the short rod and the ground plane
- The ground plane is a copper-clad board or metal plate about 20 cm square. Attach the outer conductor of the SMA to the ground plane and the center conductor to the coil
- The cap is a metal can larger than the ground plane (radius 11–15 cm). **Leave no gap between the rim of the can and the ground plane** (waves leaking from a gap
  leave some R<sub>rad</sub>). Press the rim down all the way around with aluminum foil and clips

## Sweep settings

The instrument is the VNA. The figures of this book are drawn with the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

This exercise has no wiring diagram — it measures the antenna itself, and there is no circuit to put on a board.

| Item | Value |
| --- | --- |
| Range | 420 MHz–450 MHz |
| Points | 301 (every 0.1 MHz; fine because the bandwidth inside the cover is as narrow as 2.4 MHz) |
| Calibration | SOLT (just before the SMA on the back of the ground plane) |
| Display | S11 Smith chart and R |
| Placement | Without the cover, no objects within 1 m. With the cover, put the can on and press the rim down |

**Radio waves are emitted**: When you sweep with an antenna connected, the NanoVNA's output goes straight out as radio waves.
The limit for a very-low-power radio station, which needs no license, is 500 µV/m at a distance of 3 m (322 MHz or below) and 35 µV/m
(322 MHz–10 GHz) (Article 6 of the Enforcement Regulations for the Radio Act). Even an output under 1 mW (0-3) can exceed this once it leaves an antenna,
so **sweep only while measuring, and do not keep sweeping with the antenna connected**
(the measurement inside the cover emits no waves, so it is safe in this respect too).

The **screen you should see** without the cover (free space).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/22-wheeler-cap-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 420M-450M 301
title: Fig. 2 No cover — R = 15 Ω at 435 MHz (12 rad + 3 loss)
dut:
  - series R 15
  - series L 200n
  - series C 0.669p
  - short
traces:
  - S11 smith
  - S11 r
markers:
  - 430M
  - 435M
  - 440M
```

</details>

The **screen you should see** with the cap on (same settings as Fig. 2; only R differs).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/22-wheeler-cap-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 420M-450M 301
title: Fig. 3 In the cap — only the 3 Ω loss remains in R
dut:
  - series R 3
  - series L 200n
  - series C 0.669p
  - short
traces:
  - S11 smith
  - S11 r
markers:
  - 430M
  - 435M
  - 440M
```

</details>

- In both figures the point crosses the real axis of the Smith chart at 435 MHz (X = 0, resonance). **Read R at that frequency**
- Fig. 2 moves along the r = 0.3 circle (15 Ω), and Fig. 3 along the r = 0.06 circle (3 Ω). The circle inside the cover is close to the outer edge: nearly everything is reflected
- The model does not change L and C, so X is the same in both figures. In the real one the cap shifts the resonance a little, so
  read R inside the cover at **the resonance inside the cover** (where X = 0)

## Values to check

Calculated values (equivalent circuit; R<sub>rad</sub> = 12 Ω and R<sub>loss</sub> = 3 Ω are assumed).

| Frequency | Z without the cover | SWR without the cover | Z inside the cap | SWR inside the cap |
| --- | --- | --- | --- | --- |
| 430 MHz | 15.0 − j12.9 Ω | 3.58 | 3.0 − j12.9 Ω | 17.78 |
| 435 MHz | 15.0 − j0.3 Ω | 3.33 | 3.0 − j0.3 Ω | 16.67 |
| 440 MHz | 15.0 + j12.2 Ω | 3.55 | 3.0 + j12.2 Ω | 17.67 |

- **η = (15 − 3) / 15 = 80 %** (−0.97 dB). 20 % of the power sent becomes heat inside the antenna
- Inside the cover the Q rises from 36 to 182 (Q = ωL / R, where ω (omega) is the angular frequency). The resonance becomes sharp because the antenna has turned into a "good coil" with small loss that also radiates nothing.
  With coarse points you step over the dip and misread R, so the points are every 0.1 MHz
- To reduce the loss, rewind the coil, which is often most of R<sub>loss</sub>, with thicker wire, and enlarge the ground plane. Each time, measure twice and
  compare η. **The SWR does not tell η** — adding loss resistance actually brings the SWR closer to 1 (R moves toward 50 Ω), but η falls
- If R<sub>cap</sub> is nearly the same as R<sub>free</sub>, waves are leaking from the rim of the cover, or the cap is too small and changes the L and C of
  the antenna. Check by changing the can (radius 11 cm and 15 cm, for example) and seeing whether the value stays the same
- This method suits comparing how large the loss is. The absolute value has a spread of a few % with the size and placement of the cap (rough guide)

## Verification with LTspice

`sim/22-wheeler-cap.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source, with the end of the one-port model shorted;
the default series resistance LTspice gives an inductor is fixed at 1 µΩ). That the cap stops radiation cannot itself be represented by a circuit, so
it was checked by replacing it with "set R<sub>rad</sub> to 0". η is the arithmetic of the table above. This compares ideal models with each other and is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 2 | 430 MHz | R / \|X\| / SWR | 15.0 Ω / 12.9 Ω / 3.58 | 15.0 Ω / 12.9 Ω / 3.58 | Agrees |
| Fig. 2 | 435 MHz | R / \|X\| / SWR | 15.0 Ω / 0.3 Ω / 3.33 | 15.0 Ω / 0.26 Ω / 3.33 | Agrees |
| Fig. 2 | 440 MHz | R / \|X\| / SWR | 15.0 Ω / 12.2 Ω / 3.55 | 15.0 Ω / 12.2 Ω / 3.55 | Agrees |
| Fig. 3 | 430 MHz | R / \|X\| / SWR | 3.0 Ω / 12.9 Ω / 17.78 | 3.0 Ω / 12.9 Ω / 17.78 | Agrees |
| Fig. 3 | 435 MHz | R / \|X\| / SWR | 3.0 Ω / 0.3 Ω / 16.67 | 3.0 Ω / 0.26 Ω / 16.67 | Agrees |
| Fig. 3 | 440 MHz | R / \|X\| / SWR | 3.0 Ω / 12.2 Ω / 17.67 | 3.0 Ω / 12.2 Ω / 17.67 | Agrees |

</details>

All 6 points agree with the figure readings (the SWR is not shown in the figures, so it was compared with the table of values to check).
The sign of X from `.meas` cannot be trusted, so X was compared by magnitude.

## Sources

Original work. The method of stopping radiation with a cap and measuring the loss resistance is from H. A. Wheeler, "The Radiansphere Around a Small Antenna",
Proceedings of the IRE, 1959. The factor 2.744 for the resonance of the hemispherical cavity is the value of the lowest TM mode of a spherical cavity.
The field-strength limits of a very-low-power radio station (at a distance of 3 m, 500 µV/m at 322 MHz or below and 35 µV/m at 322 MHz–10 GHz) are from
[Article 6, Paragraph 1, Item 1 of the Enforcement Regulations for the Radio Act](https://laws.e-gov.go.jp/law/325M50080000014).

See also: [Radiation efficiency (Wikipedia)](https://en.wikipedia.org/wiki/Radiation_efficiency), [Antenna efficiency (Wikipedia)](https://en.wikipedia.org/wiki/Antenna_efficiency)
