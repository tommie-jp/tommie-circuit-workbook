---
book: nanovna
chapter: 3
id: 3-12
title: Microstrip Fixture — Calculate the 50 Ω Width on FR4 and Build It
tier: 200
source: 自作
board: CB
device: H4
ja: 8e7d97d1e6da319c1d4350cbcba049733eb039cc
---

# 3-12 Microstrip Fixture — Calculate the 50 Ω Width on FR4 and Build It

Keep the back of a double-sided copper-clad board as an unbroken GND plane and leave one copper line on the front, and the line and the back plane
become a transmission line called a **microstrip**. The characteristic impedance Z0 of the line is set by the line width w, the board
thickness h and the relative permittivity εr (epsilon r) of the base material. Calculate the width to make a 50 Ω line, and
the fixture does not reflect however many cm long the line is (9-3). In this exercise you calculate the width and check by the **ripple of S11**
whether the cut line is really 50 Ω.

A copper-clad board is used instead of a perfboard because we want to set the Z0 of the line (a perfboard wire has no defined Z0
and can be used only up to about 300 MHz, 3-6). The measurement goes to 1.5 GHz on the NanoVNA-H4, a little above 1 GHz, where the loss of FR4 and the
spread of εr begin to show. Only the NanoVNA output (0 dBm or less) passes.

## Calculating the width

A microstrip with w / h ≥ 1 can be calculated with Hammerstad's approximation (ignoring the copper thickness).

- Effective relative permittivity εeff = (εr + 1) / 2 + (εr − 1) / 2 × 1 / √(1 + 12 h / w)
- Z0 = 120π (pi) / {√εeff × (w / h + 1.393 + 0.667 ln(w / h + 1.444))}

Putting in h = 1.6 mm, εr = 4.4 and w = 3.06 mm gives εeff = 3.33 and Z0 = 50.2 Ω (a calculator is enough).
The table below and the fence figures use values calculated with the slightly more precise Hammerstad-Jensen formula; the difference is about 0.2 Ω.

| Width w | Z0 | εeff | Velocity factor 1/√εeff |
| --- | --- | --- | --- |
| 2.0 mm | 63.5 Ω | 3.22 | 0.557 |
| 2.5 mm | 56.3 Ω | 3.28 | 0.553 |
| **3.06 mm** | **50.0 Ω** | **3.33** | **0.548** |
| 3.5 mm | 46.1 Ω | 3.37 | 0.545 |
| 4.0 mm | 42.3 Ω | 3.41 | 0.541 |

Even with the same w = 3.06 mm, Z0 moves when the base material differs.

| Base material value | Z0 | Width for 50 Ω |
| --- | --- | --- |
| εr 4.2 (h 1.6 mm) | 51.1 Ω | 3.17 mm |
| εr 4.4 (h 1.6 mm) | 50.0 Ω | 3.06 mm |
| εr 4.7 (h 1.6 mm) | 48.6 Ω | 2.91 mm |
| h 1.5 mm (εr 4.4) | 48.1 Ω | — |
| h 1.7 mm (εr 4.4) | 51.9 Ω | — |

- The εr of FR4 spreads over about 4.2–4.7 and also drops a little with frequency. Measure the board thickness with calipers as well.
  **Even if you trim the width to 0.1 mm, ±1.5 Ω remains when the base material values are unknown** (calculated value)
- Getting the width wrong matters much more. Narrowed to 2.0 mm, the line is 63.5 Ω

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/circuit/12-microstrip-fixture.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 50 Ω microstrip thru
parts:
  J1: sma 2,2 mirror CH0
  TL1: tline 4,2 8,2 50 l=$\mathrm{50mm}$
  J2: sma 10,2 CH1
  G1: ground 2,3
  G2: ground 10,3
wires:
  - J1.1 -- 4,2
  - 8,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 10,3
```

</details>

- TL1 is the transmission line formed by the line on the copper-clad board and the GND plane on the back. There are no parts
- To make it a fixture for measuring parts, cut 1 mm out of the middle of the line and bridge it with a chip part (series, as in 3-1),
  or drop through a hole from the line to the back plane (shunt, as in 3-2). Before that, measure it as a thru and confirm
  that the line is 50 Ω

## Parts

| Part | Value / type | Note |
| --- | --- | --- |
| Copper-clad board | Double-sided FR4, 1.6 mm thick, εr 4.4 (assumption). Cut 50 mm × 20 mm out of a 5×7 cm board | Leave the back as unbroken copper |
| J1, J2 | Edge SMA (female) | Solder the center pin to the end of the line, and the arms of the shell to the back plane and the front edge |

## Copper-clad board dimension drawing

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/copper/12-microstrip-fixture.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
board:
  size: 50x20mm
  ground: back
title: Fig. 2 50 Ω microstrip (50 mm long)
f: 821M
copper:
  L1: line 0,10 50,10 3.06mm
parts:
  J1: sma left 10 CH0
  J2: sma right 10 CH1
```

</details>

| What | Size / placement |
| --- | --- |
| Line L1 | 3.06 mm wide and 50 mm long, in the middle of the board. The Z0 and electrical length in the line's label are as in the figure (90° at 821 MHz, that is λ/4, where λ (lambda) is the wavelength in the line) |
| Remaining copper on the front | Peel it off. If you keep it, keep it at least 3 mm from the line (nearby copper turns the line into a coplanar line and lowers Z0) |
| Back | Unbroken copper (GND) |

- Measure the width at the **inside of the cutter blade**. Laying masking tape 3.06 mm wide and peeling the copper outside it makes it easier to keep straight
- The center pin of the edge SMA (about 1.3 mm in diameter) is narrower than the line. The change of width at the root of the pin cannot be avoided,
  and it is the source of reflection at GHz (3-13)
- After soldering the line, check with a multimeter that there is no continuity between the line and the back plane

## Sweep settings

The instrument is a VNA. The figures of this exercise are drawn for the NanoVNA-H4; the standard LiteVNA64 measures it by the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 10 MHz–1.5 GHz |
| Points | 301 |
| Calibration | SOLT. Open / Short / Load / Thru at the end of the cables (just before they plug into the SMA of the fixture) |
| Display | S11 Log Mag and Smith chart |

The screen you should see with **width 3.06 mm (50.0 Ω)**.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/12-microstrip-fixture-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 10M-1.5G 301
title: Fig. 3 3.06 mm wide — S11 under −67 dB, Smith at center
dut:
  - line 50.02 50mm vf 0.548
traces:
  - S11 logmag
  - S11 smith
markers:
  - 100M
  - 821M
  - 1.5G
```

</details>

The screen you should see when **the width is cut to 2.0 mm (63.5 Ω)**. The settings are the same as Fig. 3.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/12-microstrip-fixture-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 10M-1.5G 301
title: Fig. 4 2.0 mm wide — S11 up to −12.6 dB at 836 MHz (λ/4)
dut:
  - line 63.5 50mm vf 0.557
traces:
  - S11 logmag
  - S11 smith
markers:
  - 100M
  - 836M
  - 1.5G
```

</details>

- A line whose Z0 is off 50 Ω gives a peak in S11 at frequencies where its length is an odd multiple of λ/4, and a dip (close to 0) at multiples
  of a half wavelength. The peak of Fig. 4 is at 836 MHz and the dip at 1.67 GHz (outside the sweep)
- On the Smith chart, the point of an off line turns in a circle around the center. The R at the right end of the circle (the peak frequency) is
  Z0² / 50 Ω: 80.6 Ω for a 63.5 Ω line

## Values to check

Calculated values (lossless line, CH1 terminated in 50 Ω).

| Line | Z0 | λ/4 frequency | S11 at the peak | SWR at the peak | S21 at the peak |
| --- | --- | --- | --- | --- | --- |
| 3.06 mm, εr 4.4 | 50.0 Ω | 821 MHz | −68.0 dB | 1.00 | 0.00 dB |
| 3.06 mm, εr 4.2 | 51.1 Ω | 839 MHz | −33.4 dB | 1.04 | 0.00 dB |
| 3.06 mm, εr 4.7 | 48.6 Ω | 797 MHz | −30.7 dB | 1.06 | 0.00 dB |
| 2.5 mm, εr 4.4 | 56.3 Ω | 828 MHz | −18.6 dB | 1.27 | −0.06 dB |
| 2.0 mm, εr 4.4 | 63.5 Ω | 836 MHz | −12.6 dB | 1.61 | −0.25 dB |

**Working Z0 back from the measured peak**: with the peak |S11| as Γ (gamma), Z0 = 50 Ω × √((1 + Γ) / (1 − Γ))
(when Z0 is larger than 50 Ω; it is larger if the right end of the circle on the Smith chart is to the right of 50 Ω). For −12.6 dB, Γ = 0.235 and
Z0 = 63.5 Ω. **If the peak is below −30 dB, the width is right within the spread of εr**.

- The peak frequency gives εeff: εeff = (c / (4 × 50 mm × f))². For 821 MHz it is 3.33.
  From this you can work back to εr and correct the width of the next line you cut
- On the real board, the step at the root of the SMA (3-13) and the loss of FR4 (S21 drops 0.2–0.3 dB at 1.5 GHz; rough guide) add up.
  The −68 dB of Fig. 3 is the ideal value; the S11 of the real board stays at about −25 to −30 dB (rough guide)

## Verification with LTspice

In `sim/12-microstrip-fixture.cir`, the `dut:` models of the figures were run through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. The line is a lossless T element). This compares ideal models with each other and is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 (50.02 Ω) | 821 MHz | S11 / S21 | −68.0 dB / 0.00 dB | −67.96 dB / 0.00 dB | Agrees |
| Fig. 4 (63.5 Ω) | 836 MHz | S11 / S21 | −12.6 dB / −0.25 dB | −12.59 dB / −0.25 dB | Agrees |
| Fig. 4 | 836 MHz | Z | 80.6 Ω + j0 Ω | 80.65 Ω − j0.08 Ω | Agrees |
| Fig. 4 | 1.67 GHz (half wavelength) | S11 | Dip | −83.0 dB (50.0 Ω) | Agrees |

</details>

The table of width and Z0 was checked by arithmetic (the Hammerstad-Jensen formula calculated in Python agrees with the line label `3.06mm 50.0Ω` of the copper fence).
From Γ = 0.235, 50 × √(1.235 / 0.765) = 63.5 Ω, and εeff = (299.8 / (4 × 50 × 0.821))² = 3.33 also agree.

## Sources

Original work. The formulas are the Hammerstad and Hammerstad-Jensen approximations cited in [Microstrip (Wikipedia)](https://en.wikipedia.org/wiki/Microstrip).
