---
book: nanovna
chapter: 6
id: 6-14
title: Microstrip LPF (Stepped Impedance, 1 GHz)
tier: 200
source: 自作
board: CB
device: H4
ja: a0767d8ab38757882c51966a468d6592f0c21e5f
---

# 6-14 Microstrip LPF (Stepped Impedance, 1 GHz)

An LC low-pass with a 1 GHz cutoff needs part values of about 2 pF and 13 nH. At these sizes
the parasitics of chip parts and the length of the wiring matter as much as the values themselves, and the filter cannot be built as designed.
So **make the filter from the width of a line alone, with no parts**. A short section of narrow line (high Z0) acts as a series L,
and a short section of wide line (low Z0) acts as a C to GND. This is the **stepped-impedance** low-pass.
Cut it into a copper-clad board and measure it with the H4 up to 1.5 GHz. The calculation also shows that a line filter has a **pass-through** that LC does not.

This exercise looks at S-parameters, so it uses no AD3 or oscilloscope figure (it uses vna figures instead).

## Equations checked in this experiment

The starting point is a 5th-order Butterworth LC (maximally flat, as in 6-1), with g values g1 = g5 = 0.618, g2 = g4 = 1.618, g3 = 2.000.
For a 1 GHz cutoff and Z0 = 50 Ω, C1 = C5 = 1.97 pF, L2 = L4 = 12.9 nH and C3 = 6.37 pF (C = g / (2π (pi) f<sub>c</sub> Z0), L = g Z0 / (2π f<sub>c</sub>)).

The electrical length βl of a line section (β (beta) is the phase constant, l the length) is, in the approximation for a short section (βl below about 45°),

- L section (Z<sub>h</sub> = 100 Ω): **βl = g × Z0 / Z<sub>h</sub>**
- C section (Z<sub>l</sub> = 20 Ω): **βl = g × Z<sub>l</sub> / Z0**

The length is l = βl / (2π) × λ<sub>g</sub> (λ (lambda)<sub>g</sub> is the wavelength on the line), with λ<sub>g</sub> = v<sub>f</sub> × c / f (v<sub>f</sub> is 1/√ε<sub>eff</sub>; ε (epsilon)<sub>eff</sub> is the effective relative permittivity). On FR4 1.6 mm thick with a relative permittivity of 4.4
(Z0 and ε<sub>eff</sub> from the Hammerstad equations; calculated values):

| Section | Role | Z0 | Width | v<sub>f</sub> | Electrical length at 1 GHz | Length |
| --- | --- | --- | --- | --- | --- | --- |
| C1, C5 | 1.97 pF | 20 Ω | 11.11 mm | 0.517 | 13.9° | 6.0 mm |
| L2, L4 | 12.9 nH | 99.7 Ω | 0.71 mm | 0.574 | 45.6° | 21.8 mm |
| C3 | 6.37 pF | 20 Ω | 11.11 mm | 0.517 | 45.1° | 19.4 mm |
| T1, T2 (connecting) | — | 49.9 Ω | 3.07 mm | 0.548 | 17.5° | 8.0 mm |

The error of the approximation was corrected by shortening the lengths by 1.7 % (the lengths at which the line model puts −3 dB at 1.00 GHz).

## Schematic

The original LC:

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/circuit/14-stepped-impedance-lpf-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Original LC (5th-order Butterworth, 1 GHz)
parts:
  J1: sma 2,2 mirror CH0
  C1: capacitor 4,2 4,4 1.97p
  L2: inductor 5,2 7,2 12.9n
  C3: capacitor 8,2 8,4 6.37p
  L4: inductor 9,2 11,2 12.9n
  C5: capacitor 12,2 12,4 1.97p
  J2: sma 14,2 CH1
  G1: ground 2,3
  G2: ground 4,4
  G3: ground 8,4
  G4: ground 12,4
  G5: ground 14,3
wires:
  - J1.1 -- 4,2 -- 5,2
  - 7,2 -- 8,2 -- 9,2
  - 11,2 -- 12,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 14,3
```

</details>

What is cut into the board is just 7 lines of different Z0 joined together.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/circuit/14-stepped-impedance-lpf-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Stepped-impedance low-pass (7 lines in cascade)
parts:
  J1: sma 2,2 mirror CH0
  TA: tline 3,2 5,2 49.9 l=$\mathrm{T1}$
  TB: tline 5,2 7,2 20 l=$\mathrm{C1}$
  TC: tline 7,2 9,2 99.7 l=$\mathrm{L2}$
  TD: tline 9,2 11,2 20 l=$\mathrm{C3}$
  TE: tline 11,2 13,2 99.7 l=$\mathrm{L4}$
  TF: tline 13,2 15,2 20 l=$\mathrm{C5}$
  TG: tline 15,2 17,2 49.9 l=$\mathrm{T2}$
  J2: sma 18,2 CH1
  G1: ground 2,3
  G2: ground 18,3
wires:
  - J1.1 -- 3,2
  - 17,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 18,3
```

</details>

- The line names are the same as the copper names in Fig. 3. C1 of Fig. 1 becomes the C1 section of Fig. 2

## Wiring diagram

1 GHz is above the rough guide for perfboard (300 MHz), and lines of a set Z0 are needed, so the filter is cut into a copper-clad board.
Double-sided FR4 (1.6 mm, relative permittivity 4.4), with solid copper (GND) on the whole back. It is 91 mm long, so cut 91 mm × 30 mm from a 7×10 cm board.

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/copper/14-stepped-impedance-lpf.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
board:
  size: 91x30mm
  ground: back
title: Fig. 3 Stepped-impedance low-pass (microstrip)
copper:
  T1: line 0,15 8,15 3.07mm
  C1: line 8,15 14,15 11.11mm
  L2: line 14,15 35.8,15 0.71mm
  C3: line 35.8,15 55.2,15 11.11mm
  L4: line 55.2,15 77,15 0.71mm
  C5: line 77,15 83,15 11.11mm
  T2: line 83,15 91,15 3.07mm
parts:
  J1: sma left 15 CH0
  J2: sma right 15 CH1
notes:
  - dim 8,33 14,33
  - dim 14,33 35.8,33
  - dim 35.8,33 55.2,33
  - dim 55.2,33 77,33
  - dim 77,33 83,33
```

</details>

| What | Dimensions and placement |
| --- | --- |
| Top copper | peel it off, leaving only the lines. The line widths are on the figure's labels, the lengths on the dimension lines below the figure |
| L2, L4 lines | 0.71 mm wide (100 Ω). It is narrower than 3 mm because the high Z0 is what makes the L action. Leave it by making two cuts with a cutter |
| C1, C3, C5 | 11.11 mm wide (20 Ω) rectangles, centered on the line |
| Edge SMA | one on each of the left and right edges. The outer shell's legs go to the solid copper on the back at the edge |

- Length errors turn directly into cutoff shifts. If L2 and L4 are each 1 mm long, −3 dB drops by 2.7 % (calculated value)
- Where the width changes (a step), a small capacitance appears that the model in the table does not include. The cutoff of the real board
  can come out a few % lower than the figure (rough guide). To adjust it, trim both ends of the C3 rectangle a little at a time
- The only thing that flows is the NanoVNA's output (0 dBm or less)

## Sweep settings

The instrument is a VNA. The figures of this exercise are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures it with the same procedure.

| Item | Value |
| --- | --- |
| Range | 10 MHz–1.5 GHz (up to the H4's limit) |
| Points | 299 (every 5 MHz) |
| Calibration | SOLT, at the end of the cables |
| Display | Log Mag of S21 and S11 |

The model is the same 7 lossless lines as Fig. 2 (the step capacitances are not included). The **expected screen**:

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/14-stepped-impedance-lpf-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 10M-1.5G 299
title: Fig. 4 Line low-pass — −3 dB at 1 GHz, −14 dB at 1.5 GHz
dut:
  - line 49.9 8mm vf 0.548
  - line 20 6mm vf 0.517
  - line 99.7 21.8mm vf 0.574
  - line 20 19.4mm vf 0.517
  - line 99.7 21.8mm vf 0.574
  - line 20 6mm vf 0.517
  - line 49.9 8mm vf 0.548
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 500M
  - 1G
  - 1.2G
  - 1.5G
```

</details>

The same model seen up to 4 GHz within the LiteVNA64's range (where the H4 cannot see):

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/14-stepped-impedance-lpf-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: litevna64
sweep: 10M-4G 400
title: Fig. 5 Same model up to 4 GHz — passes through at 3.3 GHz
dut:
  - line 49.9 8mm vf 0.548
  - line 20 6mm vf 0.517
  - line 99.7 21.8mm vf 0.574
  - line 20 19.4mm vf 0.517
  - line 99.7 21.8mm vf 0.574
  - line 20 6mm vf 0.517
  - line 49.9 8mm vf 0.548
traces:
  - S21 logmag
markers:
  - 1G
  - 2.32G
  - 3.34G
```

</details>

## Values to check

Calculated values (lossless line model).

| Fig. | Marker | Frequency | S21 | S11 | Meaning |
| --- | --- | --- | --- | --- | --- |
| Fig. 4 | 1 | 500 MHz | −0.02 dB | −22.49 dB | passband |
| Fig. 4 | 2 | 1 GHz | **−2.96 dB** | −3.06 dB | cutoff |
| Fig. 4 | 3 | 1.2 GHz | −7.47 dB | −0.86 dB | starting to fall |
| Fig. 4 | 4 | 1.5 GHz | −14.12 dB | −0.17 dB | H4's limit |
| Fig. 5 | 2 | 2.32 GHz | −21.83 dB | — | deepest point |
| Fig. 5 | 3 | 3.34 GHz | **−0.01 dB** | — | pass-through (the stopband ends) |

The LC of Fig. 1 (ideal parts) falls by −17.7 dB at 1.5 GHz. The line version is at −14.1 dB, 3.6 dB shallower.

What it shows:

- **A filter made of lines becomes something else as the frequency rises**. The electrical length of a section grows in proportion to frequency,
  and the C section C3 reaches about 150° at 3.3 GHz and no longer acts as a C. The stopband bottoms out at −22 dB at 2.3 GHz,
  and at 3.3 GHz it passes through at 0 dB. It does not have the shape of the 5th-order LC (6-1), which falls deeper the farther you go
- To remove the harmonics of a 1 GHz transmitter, the 2nd harmonic (2 GHz) falls by −20.7 dB, but the 3rd (3 GHz) falls by only −14.3 dB
  (the trace of Fig. 5; calculated values). Whether a harmonic lands on the pass-through **cannot be checked with the H4's 1.5 GHz**. Look with a V2 or LiteVNA64
- The measured S21 comes out a little lower from just below 1 GHz because of the FR4 loss. Compare the cutoff frequencies

## Verification with LTspice

`sim/14-stepped-impedance-lpf.cir` puts the `dut:` model of the figure (7 lossless T elements) and the LC of Fig. 1 through an LTspice AC analysis
(50 Ω source and 50 Ω termination). This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 4 | 500 MHz | S21 / S11 | −0.02 dB / −22.49 dB | −0.02 dB / −22.49 dB | Agrees |
| Fig. 4 | 1 GHz | same | −2.96 dB / −3.06 dB | −2.96 dB / −3.06 dB | Agrees |
| Fig. 4 | 1.2 GHz | same | −7.47 dB / −0.86 dB | −7.47 dB / −0.86 dB | Agrees |
| Fig. 4 | 1.5 GHz | same | −14.12 dB / −0.17 dB | −14.12 dB / −0.17 dB | Agrees |
| Fig. 5 | 2.32 GHz | S21 | −21.83 dB | −21.83 dB | Agrees |
| Fig. 5 | 3.34 GHz | S21 | −0.01 dB | −0.01 dB | Agrees |
| Fig. 1 (LC) | 1 GHz / 1.5 GHz | S21 | −3 dB / −17.7 dB | −3.04 dB / −17.74 dB | Agrees |

</details>

The widths and Z0 of the sections agree between the labels of Fig. 3 (the copper fence's calculation) and the Hammerstad equations. The electrical lengths are the arithmetic 360° × length / (v<sub>f</sub> × c / 1 GHz).

## Sources

Original work. The stepped-impedance approximation (βl = gZ0/Z<sub>h</sub>, βl = gZ<sub>l</sub>/Z0) follows the standard design method for distributed-element filters.
The Z0 and effective relative permittivity of the [microstrip](https://en.wikipedia.org/wiki/Microstrip) were calculated with the Hammerstad approximations.

See also: [Distributed-element filter (Wikipedia)](https://en.wikipedia.org/wiki/Distributed-element_filter), [Butterworth filter (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E3%83%90%E3%82%BF%E3%83%BC%E3%83%AF%E3%83%BC%E3%82%B9%E3%83%95%E3%82%A3%E3%83%AB%E3%82%BF)
