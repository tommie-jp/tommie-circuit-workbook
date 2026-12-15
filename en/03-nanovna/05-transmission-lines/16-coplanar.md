---
book: nanovna
chapter: 5
id: 5-16
title: Coplanar line
tier: 200
source: 自作
board: CB
device: V2
ja: 8d7eb26f8f8c1c1ff99db32df5144ec1cf8aff43
---

# 5-16 Coplanar line

A microstrip (5-15) has the top copper peeled off widely around the line. When you make one by hand, it is easier to
**cut only narrow gaps** on both sides of the line and leave the rest of the top copper as GND. Such a line is called a
**coplanar waveguide** (CPW), and when the back is GND too, it is a **grounded coplanar waveguide** (CPWG).
Because GND on the same side is close, the capacitance between the line and GND increases, and **Z₀ drops with the width of the gap**.

Make one line that keeps the 50 Ω microstrip width (3.06 mm) with 0.3 mm gaps, and one with 0.5 mm gaps and
the line narrowed to 2.0 mm, and compare them up to 3 GHz with the V2. It is a copper-clad board because in this exercise the width of the gap
and the GND planes set the Z₀ of the line (it cannot be made on perfboard).

## Equations checked in this experiment

The Z₀ and effective relative permittivity ε<sub>eff</sub> (epsilon) of a CPWG follow from conformal mapping equations (in the form of Wadell's book). With line width S, gap width W and
substrate thickness h, form k = S / (S + 2·W) and k₃ = tanh(πS/4h) / tanh(π(S + 2·W)/4h) (π is pi), and
express them as ratios of the complete elliptic integral K. Only the results are used here (assuming FR4 with a thickness of 1.6 mm and a relative permittivity of 4.4).

| Line width S | Gap 0.3 mm | Gap 0.5 mm | Gap 1.0 mm | Gap 2.0 mm |
| --- | --- | --- | --- | --- |
| 3.06 mm | **38.2 Ω** | 41.6 Ω | 45.9 Ω | 49.2 Ω |
| 2.5 mm | 42.0 Ω | 46.0 Ω | 51.3 Ω | 55.3 Ω |
| 2.0 mm | 46.3 Ω | **51.1 Ω** | 57.5 Ω | 62.3 Ω |

- The wider the gap, the closer to the microstrip value (50 Ω at 3.06 mm)
- Put a line of length l whose Z₀ is off 50 Ω between 50 Ω ends, and S11 is largest at the frequency where the line is λ (lambda)/4.
  There |S11| = |Z₀² − 50²| / (Z₀² + 50²). **Z₀ can be worked back from the height of this peak**

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/circuit/16-coplanar.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 40 mm coplanar line, CH0 to CH1 (two boards in turn)
parts:
  J1: sma 2,2 mirror CH0
  TL1: tline 4,2 7,2 Z0 l=$\mathrm{TL}_1$
  J2: sma 9,2 CH1
  G1: ground 2,3
  G2: ground 9,3
wires:
  - J1.1 -- 4,2
  - 7,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 9,3
notes:
  - text 5.5,2.7 center: 40 mm, 38.2 Ω or 51.1 Ω
```

</details>

## Wiring diagram

Cut two pieces of 40 mm × 20 mm from a 5×7 cm double-sided board. Leave all the top copper except the gaps, and tie the front and back GND together every 6 mm with vias
(a wire through a 0.8 mm hole, soldered on the front and the back).

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/copper/16-coplanar.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
title: Fig. 2 40 mm CPWG, GND both sides
f: 1.09G
sheets:
  - name: narrow
    board:
      size: 40x20mm
      ground: both
      cut: 0.3mm
    copper:
      L1: line 0,10 40,10 3.06mm gap 0.3mm
      V1: via 5,6
      V2: via 11,6
      V3: via 17,6
      V4: via 23,6
      V5: via 29,6
      V6: via 35,6
      V7: via 5,14
      V8: via 11,14
      V9: via 17,14
      V10: via 23,14
      V11: via 29,14
      V12: via 35,14
    parts:
      J1: sma left 10 CH0
      J2: sma right 10 CH1
  - name: 50Ω
    board:
      size: 40x20mm
      ground: both
      cut: 0.5mm
    copper:
      L2: line 0,10 40,10 2mm gap 0.5mm
      V21: via 5,6
      V22: via 11,6
      V23: via 17,6
      V24: via 23,6
      V25: via 29,6
      V26: via 35,6
      V27: via 5,14
      V28: via 11,14
      V29: via 17,14
      V30: via 23,14
      V31: via 29,14
      V32: via 35,14
    parts:
      J3: sma left 10 CH0
      J4: sma right 10 CH1
```

</details>

| What | Dimensions and placement |
| --- | --- |
| Board | Double-sided FR4, 1.6 mm thick, two pieces of 40 mm × 20 mm. The back is solid copper (GND) |
| Sheet 1 (narrow gap) | Line width 3.06 mm, 0.3 mm gaps on both sides (calculated value 38.2 Ω) |
| Sheet 2 (50 Ω) | Line width 2.0 mm, 0.5 mm gaps on both sides (calculated value 51.1 Ω) |
| Vias | 6 on each side, every 6 mm. Keep them about 1.5 mm from the edge of the gap |
| Edge-mount SMA | Left and right edges. Solder the center pin to the line and the shell pins to the front GND and the ground plane on the back |

- To make a gap, cut two lines with a craft knife and peel off the copper between them. Any copper left in the gap shorts the line
  to GND. **After cutting, check with a multimeter that the line and GND are open**
- On sheet 1 the gap is narrow, and the shell pins of the SMA reach over the gap (sheet 1 of Fig. 2). Look with a magnifier whether they touch the line, and if they do, bend them outward a little
- The via spacing of 6 mm is 1/10 of the wavelength in the line at 3 GHz (59 mm). If the spacing is wide, another wave (a parallel-plate wave) builds up between the front and back GND
  and puts a dip in S21 at some frequency (rough guide)

## Sweep settings

The instrument is a VNA. The figures in this exercise are drawn for the NanoVNA V2 (a historical model), and the standard LiteVNA64 measures with the same procedure (3 GHz is outside the range of the H4). The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 50 MHz–3 GHz |
| Points | 301 |
| Calibration | SOLT, at the ends of the CH0 and CH1 cables (where the board's SMA connectors plug in) |
| Display | Log Mag of S21 and S11 |

The screen you should see for sheet 1 (narrow gap, 38.2 Ω, 40 mm) (ideal model, loss not modeled).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/16-coplanar-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 50M-3G 301
title: Fig. 3 38.2 Ω — S11 −11.6 dB at 1.09 GHz (λ/4)
dut:
  - line 38.2 40mm vf 0.581
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 1.09G
  - 2.18G
  - 3G
expect:
  - match: S21 LOGMAG
    why: a figure that shows the S11 peak. Read the 0.3 dB drop of S21 in the table of readings
```

</details>

Sheet 2 (50 Ω, 51.1 Ω, 40 mm). The sweep and markers are the same as Fig. 3.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/05-transmission-lines/vna/16-coplanar-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 50M-3G 301
title: Fig. 4 Gap 0.5, width 2.0 mm (51.1 Ω) — S11 < −33 dB
dut:
  - line 51.1 40mm vf 0.586
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 1.09G
  - 2.18G
  - 3G
```

</details>

## Values to check

Calculated values (lossless line, relative permittivity assumed to be 4.4).

| Frequency | S11 of sheet 1 | S21 of sheet 1 | S11 of sheet 2 | S21 of sheet 2 |
| --- | --- | --- | --- | --- |
| 1.09 GHz (λ/4 of sheet 1) | **−11.61 dB** | −0.31 dB | −33.25 dB | 0.00 dB |
| 2.18 GHz (λ/2) | −59.30 dB (dip) | 0.00 dB | −66.06 dB | 0.00 dB |
| 3 GHz | −12.22 dB | −0.27 dB | −34.04 dB | 0.00 dB |

- On sheet 1, S11 peaks at 1.09 GHz, where the line is λ/4, and falls into a dip at 2.18 GHz, where it is λ/2
  (a λ/2 line shows the same Z at both ends, so it looks like 50 Ω). **From the peak height of −11.6 dB, |S11| = 0.263 and
  Z₀ = 50 × √((1 − 0.263) / (1 + 0.263)) = 38.2 Ω** can be worked back
- The peak frequency gives the velocity factor: vf = 4 × 0.04 m × 1.09 GHz / c = 0.581 (ε<sub>eff</sub> = 2.96).
  This is faster than a microstrip of the same width (0.548 in 5-15), **because part of the electric field passes through the air above the gaps**
- On sheet 2 the peak is below −33 dB, so it can be used as a 50 Ω line. **When you narrow the gap, narrow the line too**
- On a real board the loss of FR4 lowers S21 at 3 GHz by about 0.4 dB (rough guide). Compare the measured peak height and frequency with
  the table above, and if they are off, measure the relative permittivity again with the method of 5-15 and recalculate

## Verification with LTspice

`sim/16-coplanar.cir` runs the `dut:` models of the figures through an LTspice AC analysis (50 Ω source and 50 Ω termination, lossless T element). This compares ideal models with each other. It is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 (38.2 Ω) | 1.09 GHz | S11 / S21 | −11.61 dB / −0.31 dB | −11.61 dB / −0.31 dB | Agrees |
| Fig. 3 | 2.18 GHz | S11 | −59.30 dB | −59.30 dB | Agrees |
| Fig. 3 | 3 GHz | S11 / S21 | −12.22 dB / −0.27 dB | −12.22 dB / −0.27 dB | Agrees |
| Fig. 4 (51.1 Ω) | 1.09 GHz | S11 | −33.25 dB | −33.25 dB | Agrees |
| Fig. 4 | 2.18 GHz | S11 | −66.06 dB | −66.06 dB | Agrees |
| Fig. 4 | 3 GHz | S11 | −34.04 dB | −34.04 dB | Agrees |

</details>

.meas gives the magnitude as a linear value, so it was converted to dB with 20 log₁₀. The Z₀ table is arithmetic, solving the conformal mapping equations in Python (the elliptic integrals of SciPy),
and agrees with the line labels of Fig. 2 (38.2 Ω and 51.1 Ω).

## Sources

Original work. The Z₀ of the CPWG was calculated with the grounded coplanar waveguide equations of B. C. Wadell, *Transmission Line Design Handbook* (Artech House, 1991).

See also: [Coplanar waveguide (Wikipedia)](https://en.wikipedia.org/wiki/Coplanar_waveguide)
