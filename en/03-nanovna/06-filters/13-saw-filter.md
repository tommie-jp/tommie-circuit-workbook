---
book: nanovna
chapter: 6
id: 6-13
title: SAW Filters 433 / 915 MHz
tier: 200
source: 自作。フィルタの規格は RFM (Akoustis) のデータシート (SF2136E・SF2098E)
board: CB
device: H4
ja: 1773c7adf358846b6ae429a252578505ce5230e9
---

# 6-13 SAW Filters 433 / 915 MHz

A **SAW filter** (surface acoustic wave filter) is a part that makes its band with sound waves traveling over a piezoelectric substrate.
Like the ceramic filter (6-12), a single part gives a band-pass with steep skirts, but it works from several hundred MHz to GHz,
and most are **made with 50 Ω input and output**, so there is no need to match the terminations with resistors.
Mount a 433.92 MHz part (SF2136E) and a 915 MHz part (SF2098E) on the same fixture and measure them, and confirm
the specified band and loss, and that **the H4 cannot read the full depth of the skirts**.

This exercise looks at S-parameters, so it uses no AD3 or oscilloscope figure (it uses vna figures instead).

## Equations checked in this experiment

Both are 3.0 × 3.0 mm 6-pin packages (SM3030-6). **Pin 2 is the input, pin 5 the output, and the other 4 pins are GND**;
the source and load are 50 Ω. Datasheet specifications (excerpt; typical values, guaranteed values in parentheses):

| Part | Center | Band | Insertion loss | Attenuation outside the band |
| --- | --- | --- | --- | --- |
| SF2136E | 433.92 MHz | 3 dB width 5 MHz | 2.0 dB (3.3 dB or less); 433.05–434.79 MHz | 50 dB at 411–414 MHz, 51 dB at 454–457 MHz |
| SF2098E | 915 MHz | 902–928 MHz | 1.9 dB (4.0 dB or less); ripple 1.0 dB | 18 dB at 890–894 MHz, 47 dB at 940–941 MHz, 37–39 dB at 10–800 MHz and 967–1350 MHz |

The allowed input power is up to +10 dBm for the SF2136E and +15 dBm for the SF2098E. The NanoVNA's output is below 0 dBm (0-3), so you can measure them as they are.

The measuring side has limits too. The dynamic range of the H4 (the difference between the floor S21 can read and 0 dB) is
**70 dB up to 300 MHz, 60 dB up to 900 MHz and 40 dB up to 1.5 GHz** (9-4).
The skirts at 433.92 MHz (50 dB) are inside the 60 dB and can be read, but **outside the 915 MHz band (37–49 dB) nearly overlaps the 40 dB floor**.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/circuit/13-saw-filter.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 SAW filter between CH0 and CH1 (kept at 50 Ω)
parts:
  J1: sma 2,2 mirror CH0
  T1: tline 3,2 6,2 50 l=$\mathrm{L1}$
  U1: ceramic-filter 8,2 SF2136E
  T2: tline 10,2 13,2 50 l=$\mathrm{L2}$
  J2: sma 15,2 CH1
  G1: ground 2,3
  G2: ground 8,4
  G3: ground 15,3
wires:
  - J1.1 -- 3,2
  - 6,2 -- U1.IN
  - U1.OUT -- 10,2
  - 13,2 -- J2.1
  - U1.GND -- 8,4
  - J1.2 -- 2,3
  - J2.2 -- 15,3
```

</details>

- U1 is drawn in place of the real part with a 3-pin box symbol. The real part has 4 GND pins (pins 1, 3, 4, 6); the figure combines them into one
- T1 and T2 are the lines of Fig. 2 (L1 and L1n, L2n and L2). For the 915 MHz version, just replace U1 with the SF2098E

## Wiring diagram

433 MHz and 915 MHz are above the rough guide for perfboard (300 MHz), and the surface-mount SAW should sit between 50 Ω lines, so it is built on a copper-clad board.
Cut a **grounded coplanar waveguide (CPWG)** into a double-sided copper-clad board (FR4, 1.6 mm). Cut two grooves in the top copper to leave the line,
and make the rest of the top and the whole back GND. The 4 GND pins of the SAW sit directly on the top GND on both sides of the line.
Make two identical boards and change only U1.

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/copper/13-saw-filter.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
board:
  size: 60x24mm
  ground: both
  cut: 0.3mm
title: Fig. 2 SAW fixture (CPWG, GND on top and back)
copper:
  L1: line 0,12 20.5,12 1.65mm
  L1n: line 20.5,12 28.5,12 1mm
  L2n: line 31.5,12 39.5,12 1mm
  L2: line 39.5,12 60,12 1.65mm
  V1: via 28.25,7
  V2: via 31.75,7
  V3: via 28.25,17
  V4: via 31.75,17
  V5: via 8,8
  V6: via 16,8
  V7: via 44,8
  V8: via 52,8
  V9: via 8,16
  V10: via 16,16
  V11: via 44,16
  V12: via 52,16
parts:
  J1: sma left 12 CH0
  J2: sma right 12 CH1
  U1: box 30,12 3x3mm 6 SF2136E
notes:
  - text 30,20.5: "U1 (3×3 mm): pin 2 in, pin 5 out, rest GND"
```

</details>

| What | Dimensions and placement |
| --- | --- |
| Board | double-sided FR4, 1.6 mm, relative permittivity 4.4. Cut 60 mm × 24 mm from a 5×7 cm board |
| Lines L1, L2 | 1.65 mm wide, with 0.3 mm grooves on both sides (50 Ω, calculated value on the line label in the figure). It is narrower than 3 mm because it is a coplanar waveguide with GND brought close by the grooves |
| Lines L1n, L2n | narrow the last 8 mm before the SAW to 1 mm wide (60 Ω), so that pins 1 and 3 of the SAW (1.05 mm from pin 2) do not touch the line |
| Vias | 4 mm from the line, every 8 mm, plus 4 beside the GND pins of the SAW. Tie the top and back GND with φ0.8 (φ is phi) mm wire |
| Edge SMA | center pin to the end of the line, the outer shell's legs to the top and back GND |

- The narrowed 8 mm of 60 Ω is about 15° at 915 MHz (from the figure's calculation). The reflection coefficient of the step from 50 Ω is 10/110 = 0.09 (−21 dB), and even in the worst case where the two steps add up, the effect on insertion loss is 0.15 dB or less (arithmetic)
- SAW parts are sensitive to ESD (a datasheet caution). Ground the soldering iron and do not touch the pins with your fingers

## Sweep settings

The instrument is a VNA. The figures of this exercise are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures them with the same procedure.

| Item | SF2136E | SF2098E |
| --- | --- | --- |
| Range | 403.92–463.92 MHz (center ±30 MHz) | 840–990 MHz |
| Points | 241 (every 250 kHz) | 301 (every 500 kHz) |
| Calibration | SOLT; at the end of the cables, calibrate again for each range (1-4) | Same |
| Display | Log Mag of S21 | Log Mag of S21 and S11 |

The figure's model is an LC **equivalent circuit** matched to the specified band and loss (Chebyshev 0.5 dB with 3 and 5 sections,
with loss put in through the Q of the resonators; a rough guide to the shape, not what is inside a SAW). The **expected screen** for the SF2136E:

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/13-saw-filter-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 403.92M-463.92M 241
title: Fig. 3 SF2136E (equiv.) — center −2.0 dB, 3 dB 5.0 MHz
dut:
  - shunt L 117.8p esr 0.000362
  - shunt C 1.142n
  - series L 1.961u esr 6.03
  - series C 68.6f
  - shunt L 117.8p esr 0.000362
  - shunt C 1.142n
traces:
  - S21 logmag
markers:
  - 431.44M
  - 433.92M
  - 436.43M
  - 454M
notes:
  - band 433.05M 434.79M
```

</details>

The SF2098E:

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/13-saw-filter-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 840M-990M 301
title: Fig. 4 SF2098E (equiv.) — −1.9 to −3.0 dB at 902–928 MHz
dut:
  - shunt L 178.3p esr 0.0019
  - shunt C 169.7p
  - series L 305.8n esr 3.25
  - series C 98.94f
  - shunt L 119.7p esr 0.00127
  - shunt C 252.7p
  - series L 305.8n esr 3.25
  - series C 98.94f
  - shunt L 178.3p esr 0.0019
  - shunt C 169.7p
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 892M
  - 915M
  - 928M
  - 940M
notes:
  - band 902M 928M
```

</details>

## Values to check

Calculated values (from the equivalent circuit above). The shaded band is the specified passband.

| Fig. | Marker | Frequency | S21 | S11 | Meaning |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 1 | 431.44 MHz | −5.02 dB | — | lower edge of the 3 dB width |
| Fig. 3 | 2 | 433.92 MHz | **−2.00 dB** | — | center; specified insertion loss 2.0 dB |
| Fig. 3 | 3 | 436.43 MHz | −5.00 dB | — | upper edge of the 3 dB width (5.0 MHz wide) |
| Fig. 3 | 4 | 454 MHz | −59.57 dB | — | 20 MHz above the center (specification 51 dB) |
| Fig. 4 | 1 | 892 MHz | −25.54 dB | −0.56 dB | 10 MHz below the band (specification 18 dB) |
| Fig. 4 | 2 | 915 MHz | **−1.90 dB** | −22.47 dB | center; specified insertion loss 1.9 dB |
| Fig. 4 | 3 | 928 MHz | −2.91 dB | −10.95 dB | upper edge of the band |
| Fig. 4 | 4 | 940 MHz | −28.68 dB | −0.41 dB | 12 MHz above the band (specification 47 dB) |

- What you read on the real part is **the loss at the center and the width of the band**. It passes if it is within the datasheet's guaranteed values (SF2136E 3.3 dB or less,
  SF2098E 4.0 dB or less)
- The skirts of the equivalent circuit are symmetric and fall deeper the farther they go. **A real SAW levels off at about 37–50 dB outside the band**
  (the share that passes straight from input to output as radio waves; a rough guide). Compare the skirt shape with the datasheet numbers
- The S11 of Fig. 4 is −22 dB at 915 MHz. The datasheet's VSWR of 1.8 (typical) is −10.9 dB as S11, so
  the real part is not as well matched as the equivalent circuit

What it shows:

- **The H4 cannot read the skirts at 915 MHz**. Above 900 MHz the floor of the H4 is near −40 dB, and outside the SF2098E's band
  (37–49 dB) is buried in that floor. When the screen goes flat at −40 dB, suspect the limit of the instrument, not of the filter.
  The V2 does not use harmonics, so its floor is deeper (checked in 9-4)
- 433.92 MHz lies in the H4's 300–900 MHz band (floor −60 dB), so the specified 50 dB can be read. The margin is only 10 dB, though
- A single part gives a steep band 1 % wide (5 MHz / 434 MHz) that LC (6-3) cannot make.
  The band is set at the factory and cannot be adjusted

## Verification with LTspice

`sim/13-saw-filter.cir` puts the `dut:` model of the figure through an LTspice AC analysis (50 Ω source and 50 Ω termination; the default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 431.44 MHz | S21 | −5.02 dB | −5.03 dB | Agrees |
| Fig. 3 | 433.92 MHz | S21 | −2.00 dB | −2.00 dB | Agrees |
| Fig. 3 | 436.43 MHz | S21 | −5.00 dB | −5.00 dB | Agrees |
| Fig. 3 | 454 MHz | S21 | −59.57 dB | −59.57 dB | Agrees |
| Fig. 4 | 892 MHz | S21 / S11 | −25.54 dB / −0.56 dB | −25.54 dB / −0.56 dB | Agrees |
| Fig. 4 | 915 MHz | S21 / S11 | −1.90 dB / −22.47 dB | −1.90 dB / −22.46 dB | Agrees |
| Fig. 4 | 928 MHz | S21 / S11 | −2.91 dB / −10.95 dB | −2.92 dB / −10.95 dB | Agrees |
| Fig. 4 | 940 MHz | S21 / S11 | −28.68 dB / −0.41 dB | −28.68 dB / −0.41 dB | Agrees |

</details>

All 8 points agree with the figure readings. VSWR 1.8 → S11 −10.9 dB (Γ (gamma) = 0.8/2.8) and the −21 dB of the 60 Ω step are arithmetic.

## Sources

Original work. The specifications, pins and outline of the SAW filters come from the RFM (Akoustis) datasheets
[SF2136E](https://rfmi.akoustis.com/wp-content/uploads/pdf-front/sf2136e-ds-rev07272022.pdf) and
[SF2098E](https://rfmi.akoustis.com/wp-content/uploads/pdf-front/sf2098e-ds-rev07262022.pdf).
The dynamic range of the H4 is the value from 9-4.

See also: [Surface acoustic wave (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E8%A1%A8%E9%9D%A2%E5%BC%BE%E6%80%A7%E6%B3%A2), [Coplanar waveguide (Wikipedia)](https://en.wikipedia.org/wiki/Coplanar_waveguide)
