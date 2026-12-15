---
book: nanovna
chapter: 4
id: 4-20
title: Leaded and chip resistors (GHz)
tier: 200
source: 自作
board: CB
device: V2
ja: 1c3e29c10ea6b510b13d8149561597088bcecddf
---

# 4-20 Leaded and chip resistors (GHz)

4-1 measured the \|Z\| of resistors up to 300 MHz and saw where the inductance of the leads makes it start to rise.
Here the same 51 Ω is used as a **50 Ω termination**: a leaded 1/4 W carbon film resistor and a 1608 (0603) chip resistor
are mounted at the end of a line on a copper-clad board and compared up to 3 GHz with the V2. Whether a part works as a termination is decided by its reflection (return loss, SWR),
so we look at S11. This exercise leads straight to choosing parts when you make a calibration Load (1-2) or a homemade calibration kit (3-4) for GHz.

## Equations checked in this experiment

The resistor model is R and the parasitic L in series, with the capacitance Cp between the two ends in parallel (the same as 4-1).

- Z = (R + jωL) ∥ (1 / (jωCp)), where ω (omega) is 2πf (π, pi)
- Reflection coefficient Γ (gamma) = (Z − 50) / (Z + 50), return loss = 20·log₁₀\|Γ\| (Log Mag of S11), SWR = (1 + \|Γ\|) / (1 − \|Γ\|)

| Resistor (model, rough guide) | R | L | Cp |
| --- | --- | --- | --- |
| Leaded (1/4 W, leads cut to 2 mm each) | 51 Ω | 6 nH | 0.3 pF |
| Chip (1608) | 51 Ω | 0.9 nH (part 0.4 nH + 2 vias 0.5 nH) | 0.05 pF |

L and Cp are not manufacturer's values but rough guides estimated from the length of the leads (about 1 nH per mm) and the size of the body.
The via value for the chip is the same as in 4-17.

## Schematic

The equivalent circuits of the two fixtures. Both are 1-port measurements connected only to CH0, measured one at a time.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/20-lead-vs-chip-resistor.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Leaded (left), chip (right) terminations, equivalent
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 4,2 4,3.25 51
  L1: inductor 4,3.25 4,4.5 6n
  C1: capacitor 5.5,2.5 5.5,4 0.3p
  G1: ground 2,3
  G2: ground 4,5
  J2: sma 9,2 mirror CH0
  R2: resistor 11,2 11,3.25 51
  L2: inductor 11,3.25 11,4.5 0.9n
  C2: capacitor 12.5,2.5 12.5,4 0.05p
  G3: ground 9,3
  G4: ground 11,5
wires:
  - J1.1 -- 4,2
  - 4,2 -- 5.5,2
  - 5.5,2 -- 5.5,2.5
  - 5.5,4 -- 5.5,4.5
  - 5.5,4.5 -- 4,4.5
  - 4,4.5 -- 4,5
  - J1.2 -- 2,3
  - J2.1 -- 11,2
  - 11,2 -- 12.5,2
  - 12.5,2 -- 12.5,2.5
  - 12.5,4 -- 12.5,4.5
  - 12.5,4.5 -- 11,4.5
  - 11,4.5 -- 11,5
  - J2.2 -- 9,3
```

</details>

- L1 and C1 (L2 and C2) are parasitics, not real parts. The single R1 (R2) looks like these three
- The lines of the fixtures (17 mm and 20 mm) are not drawn. Measure with the reference plane moved to the base of the resistor by port extension (1-10, 3-7)

## Wiring diagram

Cut two pieces of 30 mm × 20 mm from a 5×7 cm double-sided copper-clad board. On both, run a 50 Ω line from the SMA on the left edge,
mount the resistor at its end and take it to the GND on the back.

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/copper/20-lead-vs-chip-resistor.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
title: Fig. 2 51 Ω to GND at line end
f: 3G
board:
  size: 30x20mm
  ground: back
sheets:
  - name: leaded
    copper:
      L1: line 0,10 17,10 3.06mm
      P1: pad 27,10 4x4mm
      V1: via 27,10 1.2mm
    parts:
      J1: sma left 10 CH0
      R1: resistor 16,10 P1 51
    notes:
      - text 4,16: R1 lead through V1 to back GND
  - name: chip
    copper:
      L2: line 0,10 20,10 3.06mm
      P2: pad 22.5,10 3x4mm
      V2: via 23,9
      V3: via 23,11
    parts:
      J2: sma left 10 CH0
      R2: resistor/1608 20.4,10 51
    notes:
      - text 4,16: P2 to back GND by 2 vias
```

</details>

| What | Dimensions and placement |
| --- | --- |
| Board | Double-sided FR4, 1.6 mm thick, two pieces of 30 mm × 20 mm. The back is solid copper (GND) |
| Lines L1, L2 | 3.06 mm wide (calculated value 50 Ω). L1 is 17 mm long and L2 is 20 mm. Peel off the copper around them on the front |
| Leaded R1 | Lay it flat, solder one lead to the end of the line, pass the other through the hole of P1 (1.2 mm diameter) and solder it to the back GND. Cut the leads 2 mm from the body |
| Chip R2 | Place it across the end of the line and P2. P2 is 3 mm × 4 mm with two vias of 0.8 mm diameter |
| Edge-mount SMA (J1, J2) | Left edge. The center pin to the end of the line, the shell pins to the ground plane on the back |

- A copper-clad board is used because a 50 Ω line and a GND plane are needed up to 3 GHz (a perfboard works up to about 300 MHz, 3-6)
- The leaded part spans about 10 mm from the end of the line to the hole of P1 (6 mm body and 2 mm for each lead). This length, and the path through the hole back to the GND on the back, become L directly

## Parts

| Part | Value | Note |
| --- | --- | --- |
| R1 | 51 Ω, 1/4 W carbon film (leaded) | E24. Cut the leads to 2 mm |
| R2 | 51 Ω, 1608 chip resistor | E24 |
| J1, J2 | edge-mount SMA (female) | 1 per board |
| Board | double-sided FR4 1.6 mm | two pieces of 30 mm × 20 mm |

To compare with the 50 Ω calibration Load, use 51 Ω, the E24 value closest to 50 Ω. The Γ of 51 Ω is 1/101,
so the limit of the return loss is −40.1 dB (without parasitics).

## Sweep settings

The instrument is a VNA. The figures in this exercise are drawn for the NanoVNA V2 (a historical model, up to 3 GHz), and the standard LiteVNA64 measures with the same procedure.
The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 100 MHz–3 GHz |
| Points | 301 |
| Calibration | SOLT, at the end of the cable. Then remove the line with port extension (with VF 0.55, the 20 mm of the chip board is 121 ps one way and the 17 mm of the leaded board is 103 ps, rough guides) |
| Display | Log Mag and Smith chart of S11 |

The screen you should see for the leaded part (ideal model).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/20-lead-vs-chip-resistor-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 100M-3G 301
title: Fig. 3 Leaded 51 Ω — −10 dB at 1 GHz, −2.9 dB at 3 GHz
dut:
  - series R 51 esl 6n cp 0.3p
  - short
traces:
  - S11 logmag
  - S11 smith
markers:
  - 100M
  - 1G
  - 2.4G
  - 3G
```

</details>

The screen you should see for the chip part. The settings are the same as Fig. 3.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/20-lead-vs-chip-resistor-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 100M-3G 301
title: Fig. 4 Chip 51 Ω — still −16.9 dB at 3 GHz
dut:
  - series R 51 esl 0.9n cp 0.05p
  - short
traces:
  - S11 logmag
  - S11 smith
markers:
  - 100M
  - 1G
  - 2.4G
  - 3G
```

</details>

- On the Smith chart both start near the center (50 Ω) at 100 MHz and turn into the upper half (inductive) as the frequency rises.
  At 3 GHz the leaded part has gone out close to the right end (large R). This is the path toward the parallel resonance of L and Cp
- The Log Mag frame is 10 dB/div. To read the differences around −30 dB for the chip part, use the marker values

## Values to check

Calculated values (the model is the table above).

| Resistor | Frequency | Z | Return loss | SWR |
| --- | --- | --- | --- | --- |
| Leaded | 100 MHz | 51.1 + j3.3 Ω | −29.34 dB | 1.07 |
| Leaded | 1 GHz | 58.5 + j34.5 Ω | −10.11 dB | 1.91 |
| Leaded | 2.4 GHz | 126.8 + j103.6 Ω | −4.02 dB | 4.40 |
| Leaded | 3 GHz | 239.3 + j122.3 Ω | −2.88 dB | 6.08 |
| Chip | 100 MHz | 51.0 + j0.5 Ω | −39.16 dB | 1.02 |
| Chip | 1 GHz | 51.2 + j4.8 Ω | −26.16 dB | 1.10 |
| Chip | 2.4 GHz | 52.0 + j11.7 Ω | −18.75 dB | 1.26 |
| Chip | 3 GHz | 52.5 + j14.7 Ω | −16.85 dB | 1.34 |

What it shows:

- **The leaded part exceeds SWR 1.5 at 623 MHz** (calculated value). It can serve as a termination, an attenuator or a calibration Load only up to a few hundred MHz
- **The chip part is only SWR 1.34 even at 3 GHz.** The parasitic L is 1/7, so X at the same frequency is also 1/7.
  Even so, about half of the 0.9 nH is the vias, so when you make a Load for GHz, add vias or put two 100 Ω in parallel to reduce L
- The difference between 51 Ω and 50 Ω (−40 dB) is already buried in the parasitics at 100 MHz. At GHz, the quality of a termination is decided by its shape (L), not by the accuracy of its value
- In a real leaded part the groove in the film (the spiral that trims the resistance) is an inductance too, and it can get worse at lower frequencies than the model

## Verification with LTspice

`sim/20-lead-vs-chip-resistor.cir` runs the `dut:` models of the figures through an LTspice AC analysis and finds the Z seen from CH0
(50 Ω source; the end of the 1-port `dut:` is shorted. The default series resistance LTspice gives an inductor is fixed at 1 µΩ). This compares ideal models with each other. It is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 (leaded) | 1 GHz | Z | 58.5 + j34.5 Ω | 58.47 + j34.53 Ω | Agrees |
| Fig. 3 (leaded) | 3 GHz | Z | 239.3 + j122.3 Ω | 239.33 + j122.28 Ω | Agrees |
| Fig. 4 (chip) | 1 GHz | Z | 51.2 + j4.8 Ω | 51.17 + j4.84 Ω | Agrees |
| Fig. 4 (chip) | 3 GHz | Z | 52.5 + j14.7 Ω | 52.55 + j14.67 Ω | Agrees |

</details>

All 4 points agree. The return loss and SWR were found from this Z by arithmetic with the equations above.

## Sources

Original work.

See also: [Resistor (Wikipedia)](https://en.wikipedia.org/wiki/Resistor), [Surface-mount technology (Wikipedia)](https://en.wikipedia.org/wiki/Surface-mount_technology), [Standing wave ratio (Wikipedia)](https://en.wikipedia.org/wiki/Standing_wave_ratio)
