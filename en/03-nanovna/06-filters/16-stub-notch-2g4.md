---
book: nanovna
chapter: 6
id: 6-16
title: 2.4 GHz notch (stub)
tier: 200
source: 自作
board: CB
device: V2
ja: ceaa20b75d85e8145b0d7bf615e65e75e5644c68
---

# 6-16 2.4 GHz notch (stub)

In 5-7 we saw a **stub**, a coaxial cable with an open end, take the signal to ground at the frequency where its length is λ (lambda)/4.
Do the same with a microstrip on a copper-clad board and you get **a notch that drops only 2.45 GHz without any parts**.
Think of keeping nearby Wi-Fi (2.4 GHz) out of a receiver for GPS at 1.575 GHz or for the 900 MHz band,
and see with the NanoVNA V2 how the width of the stub (its Z0) changes **the width of the notch and the loss at the frequency you want to keep**.

This exercise looks at S-parameters, so it uses no AD3 or oscilloscope figure (it uses vna figures).

## Equations checked in this experiment

Seen from its input, an open-ended stub of length l has Z = −jZ<sub>s</sub> cot βl (Z<sub>s</sub> is the Z0 of the stub, β (beta) the phase constant).
At βl = 90° (l = λ<sub>g</sub>/4), Z = 0 and it shorts the main line to GND, so S21 drops deeply.
λ<sub>g</sub> = v<sub>f</sub> × c / f, and for FR4 with a thickness of 1.6 mm and a relative permittivity of 4.4 (Hammerstad's equations, calculated values):

| Stub | Width | v<sub>f</sub> | λ<sub>g</sub>/4 at 2.45 GHz | Open-end extension | Length to cut (from the center of the main line) |
| --- | --- | --- | --- | --- | --- |
| 50 Ω | 3.06 mm | 0.548 | 16.76 mm | 0.62 mm | 16.14 mm (14.61 mm from the edge of the main line) |
| 100 Ω | 0.71 mm | 0.574 | 17.56 mm | 0.45 mm | 17.11 mm (15.58 mm from the edge of the main line) |

The electric field spills out a little past the open end, so the line looks longer than it is (open-end extension). Cut it shorter by that amount.

**Z<sub>s</sub> sets the width of the notch**. Near resonance Z = −jZ<sub>s</sub> cot βl ≈ jZ<sub>s</sub> (π (pi)/2)(Δ (delta)f / f<sub>0</sub>), so
the smaller Z<sub>s</sub> (the wider the stub), the smaller Z stays away from the center (a wide notch). In exchange, Z is small at distant frequencies too,
and a little of the signal you want to keep is lost.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/circuit/16-stub-notch-2g4.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Open stub on a 50 Ω line (1/4 wave at 2.45 GHz)
parts:
  J1: sma 2,2 mirror CH0
  TA: tline 3,2 6,2 50 l=$\mathrm{T1}$
  TS: tline 7,2 7,5 50 l=$\mathrm{S1}$
  TB: tline 8,2 11,2 50 l=$\mathrm{T1}$
  J2: sma 12,2 CH1
  G1: ground 2,3
  G2: ground 12,3
wires:
  - J1.1 -- 3,2
  - 6,2 -- 7,2 -- 8,2
  - 11,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 12,3
notes:
  - text 7,5.3 center: open
```

</details>

- The T1 of Fig. 1 is the main line drawn in two parts (the left and right halves of T1 in Fig. 2). S1 is S1 of Fig. 2 (S2 in the 100 Ω version)
- The end of S1 is left open on purpose (this is why check says it is "connected to nothing")

## Wiring diagram

2.4 GHz is beyond the rough guide for perfboard (300 MHz), and the stub itself is a line with a set Z0 and length, so cut it on a copper-clad board.
The loss of FR4 rises above 1 GHz, but the length sets the frequency of the notch and the loss only makes it shallower, so FR4 is used.
It is double-sided FR4 (1.6 mm, relative permittivity 4.4) with solid copper (GND) on the back. Cut two pieces of 40 mm × 30 mm from a 5×7 cm board.

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/copper/16-stub-notch-2g4.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
title: Fig. 2 Open stub notch (2.45 GHz)
f: 2.45G
board:
  size: 40x30mm
  ground: back
sheets:
  - name: 50Ω-stub
    copper:
      T1: line 0,24 40,24 3.06mm
      S1: line 20,24 20,7.86 3.06mm
    parts:
      J1: sma left 24 CH0
      J2: sma right 24 CH1
    notes:
      - dim 10,7.86 10,22.47
  - name: 100Ω-stub
    copper:
      T2: line 0,24 40,24 3.06mm
      S2: line 20,24 20,6.89 0.71mm
    parts:
      J3: sma left 24 CH0
      J4: sma right 24 CH1
    notes:
      - dim 10,6.89 10,22.47
```

</details>

| What | Dimensions and placement |
| --- | --- |
| Main lines T1, T2 | 3.06 mm wide (50 Ω), 40 mm |
| Stub S1 | 3.06 mm wide, 14.61 mm from the upper edge of the main line (dimension line). Straight up from the middle of the main line |
| Stub S2 | 0.71 mm wide (100 Ω), 15.58 mm from the upper edge of the main line. It is narrower than 3 mm so that a high Z0 narrows the notch |
| Edge-mount SMA | One each on the left and right edges. The shell pins go to the ground plane on the back at the edge |

- **If the notch comes out at a low frequency, trim the end of the stub**. Trimming 0.5 mm raises it by about 3 % (of 16.8 mm, rough guide). Making it longer is hard, so
  cut it a little long and trim it to fit
- The T junction is not in the model. The notch of a real board can be off by a few % (rough guide)

## Sweep settings

The instrument is a VNA. 2.4 GHz is outside the range of the H4 (up to 1.5 GHz), so the figures in this exercise are drawn for the NanoVNA V2 (up to 3 GHz).
The standard LiteVNA64 measures with the same procedure.

| Item | Value |
| --- | --- |
| Range | 1–3 GHz |
| Points | 401 (5 MHz steps) |
| Calibration | SOLT, at the ends of the cables (9-2) |
| Display | Log Mag of S21 |

The model is lossless lines (12 mm on each side of the main line, and the open stub). The stub length is the electrical length including the open-end extension.
The **screen you should see** for the 50 Ω stub. The shaded band is the 2.4 GHz band (2.4–2.4835 GHz).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/16-stub-notch-2g4-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 1G-3G 401
title: Fig. 3 50 Ω stub — deep at 2.45 GHz, GPS −2.1 dB
dut:
  - line 50 12mm vf 0.548
  - shunt line 50 16.76mm vf 0.548 open
  - line 50 12mm vf 0.548
traces:
  - S21 logmag
markers:
  - 1.575G
  - 2.4G
  - 2.45G
  - 2.4835G
notes:
  - band 2.4G 2.4835G
```

</details>

The 100 Ω stub. The sweep and markers are the same as Fig. 3.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/16-stub-notch-2g4-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 1G-3G 401
title: Fig. 4 100 Ω stub — half the width, GPS −0.6 dB
dut:
  - line 50 12mm vf 0.548
  - shunt line 99.7 17.56mm vf 0.574 open
  - line 50 12mm vf 0.548
traces:
  - S21 logmag
markers:
  - 1.575G
  - 2.4G
  - 2.45G
  - 2.4835G
notes:
  - band 2.4G 2.4835G
expect:
  - match: S21 LOGMAG
    why: a figure that compares the width with Fig. 3 on the same sweep
```

</details>

## Values to check

Calculated values (model with lossless lines).

| Marker | Frequency | 50 Ω stub (Fig. 3) | 100 Ω stub (Fig. 4) | Meaning |
| --- | --- | --- | --- | --- |
| 1 | 1.575 GHz | −2.13 dB | −0.64 dB | GPS. Loss of the signal you want to keep |
| 2 | 2.400 GHz | −23.78 dB | −17.95 dB | lower end of the 2.4 GHz band |
| 3 | 2.450 GHz | −62.71 dB | −71.72 dB | center of the notch (λ<sub>g</sub>/4) |
| 4 | 2.4835 GHz | −27.50 dB | −21.35 dB | upper end of the 2.4 GHz band |

- The width that drops deeper than −10 dB is 2.19–2.71 GHz (515 MHz) with the 50 Ω stub and 2.32–2.58 GHz (260 MHz) with 100 Ω (calculated values)
- The depth at the center (−60 to −70 dB) is the value of the lossless model. A real board is shallower because of the loss of FR4. What to read is **the frequency and the width of the notch**
- An open stub drops again at 3 times the frequency (7.35 GHz) (as in 5-7). That is outside the range of the V2

What it shows:

- **A wide stub drops wide and deep, but it also cuts into distant frequencies** (−2.1 dB at GPS). A narrow stub is shallower at the ends of the band, −18 to −21 dB, but
  its loss at GPS is only −0.6 dB. Choose the width by what you want to keep
- To drop the width of the 2.4 GHz band (83.5 MHz) by 20 dB or more, the 50 Ω stub is enough. For a deeper, steeper notch,
  place two of them λ<sub>g</sub>/4 apart (the two drops overlap)
- The equations are the same as for a stub made of coaxial cable (5-7, 6-18); only the length is shorter (the difference between a v<sub>f</sub> of 0.55 and 0.66)

## Verification with LTspice

`sim/16-stub-notch-2g4.cir` runs the `dut:` models of the figures through an LTspice AC analysis (50 Ω source and 50 Ω termination. The lines are lossless T elements, and the open end of the stub is 1 TΩ).
This compares ideal models with each other. It is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 1.575 GHz | S21 | −2.13 dB | −2.13 dB | Agrees |
| Fig. 3 | 2.400 GHz | S21 | −23.78 dB | −23.78 dB | Agrees |
| Fig. 3 | 2.450 GHz | S21 | −62.71 dB | −62.71 dB | Agrees |
| Fig. 3 | 2.4835 GHz | S21 | −27.50 dB | −27.50 dB | Agrees |
| Fig. 4 | 1.575 GHz | S21 | −0.64 dB | −0.64 dB | Agrees |
| Fig. 4 | 2.400 GHz | S21 | −17.95 dB | −17.95 dB | Agrees |
| Fig. 4 | 2.450 GHz | S21 | −71.72 dB | −71.72 dB | Agrees |
| Fig. 4 | 2.4835 GHz | S21 | −21.35 dB | −21.35 dB | Agrees |

</details>

All 8 points agree with the figure readings. The widths and Z0 of the stubs agree with the labels of Fig. 2 (calculated by the copper fence), and the electrical lengths agree with 87° and 88° (the labels of Fig. 2; 90° with the open-end extension added).

## Sources

Original work. The Z0, effective relative permittivity and open-end extension of the [microstrip (Wikipedia)](https://en.wikipedia.org/wiki/Microstrip) were calculated with Hammerstad's approximations.

See also: [Stub (electronics) (Wikipedia)](https://en.wikipedia.org/wiki/Stub_(electronics)), [Distributed-element filter (Wikipedia)](https://en.wikipedia.org/wiki/Distributed-element_filter)
