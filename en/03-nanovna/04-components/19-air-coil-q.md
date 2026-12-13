---
book: nanovna
chapter: 4
id: 4-19
title: Q of an air-core coil up to just below 1 GHz
tier: 200
source: 自作
board: CB
device: H4
ja: 8eb5b69d3c9b9fb0161d55a677a71c7a3b0e18b5
---

# 4-19 Q of an air-core coil up to just below 1 GHz

In 4-4 the Q of a coil was read from \|Z\| and the ratio of R and X (Q = X / R). That method works for a Q up to a few tens, but
the Q of an air-core coil reaches several hundred. When X is 100 Ω, R is about 0.3 Ω, and on the R scale of S11 it lies almost on 0 and cannot be read.

Here **resonance brings R out**. Put a C0G chip capacitor in series with the coil, and take the pair in shunt from a microstrip
on a copper-clad board to GND. At resonance the X of the coil and the X of the capacitor cancel, and
only R is left in the branch. That R shows up as the depth of the dip in S21 (the same shunt fixture as 4-17).
Change between three capacitors to put the resonance at 285 MHz, 543 MHz and 806 MHz, and watch on the H4 how Q changes with frequency.

## Equations checked in this experiment

When the branch (coil L, capacitor C and the total loss R in series) goes from a 50 Ω line to GND,

- At resonance f0 = 1 / (2π√(L·C)) (π, pi), the Z of the branch = R. S21 = R / (R + 25) (Z = R put into the shunt equation 2Z / (2Z + 50))
- Work R back from the dip depth \|S21\|: **R = 25·\|S21\| / (1 − \|S21\|)**
- R of the coil = R − (ESR of the capacitor). Q of the coil = 2πf0·L / (R of the coil)

The **width** of the dip is not used. The two 50 Ω sides of the line appear in parallel, 25 Ω, across the branch, so the Q of the dip is only 2πf0·L / 25 ≈ 2–5.
What the width gives is the Q including the 25 Ω, not the Q of the coil.

## Schematic

The equivalent circuit of the fixture (with 12 pF).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/19-air-coil-q.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Air coil plus chip capacitor in shunt (equivalent)
parts:
  J1: sma 2,2 mirror CH0
  T1: tline 3,2 6,2 50 l=$\mathrm{20mm}$
  T2: tline 6,2 9,2 50 l=$\mathrm{20mm}$
  J2: sma 10,2 CH1
  L1: inductor 6,2.75 6,3.75 25n
  C1: capacitor 6,3.75 6,4.75 12p
  G1: ground 2,3
  G2: ground 10,3
  G3: ground 6,5.25
wires:
  - J1.1 -- 3,2
  - 9,2 -- J2.1
  - 6,2 -- 6,2.75
  - 6,4.75 -- 6,5.25
  - J1.2 -- 2,3
  - J2.2 -- 10,3
```

</details>

- L1 is a hand-wound air-core coil. C1 is swapped between 12 pF, 3.3 pF and 1.5 pF
- Not drawn in the figure: the ESL of C1 and the inductance of the pad and via (about 1 nH together, the rough guide of 4-17), and
  the loss R (the R of the coil and the ESR of C1). In the screen model, the 1 nH is added to L1 to make 26 nH, and R is written in the ESR field

## Wiring diagram

As in 4-17, cut 40 mm × 20 mm from a 5×7 cm double-sided copper-clad board. Leave two islands below the line, and connect
coil → island P1 → capacitor → island P2 → vias → GND on the back.

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/copper/19-air-coil-q.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
board:
  size: 40x20mm
  ground: back
title: Fig. 2 Air coil LC and C1 in series, in shunt to GND
f: 806M
copper:
  L1: line 0,8 40,8 3.06mm
  P1: pad 20,14 3x3mm
  P2: pad 20,17.5 7x3mm
  V1: via 17.5,18
  V2: via 22.5,18
parts:
  J1: sma left 8 CH0
  J2: sma right 8 CH1
  LC: inductor 20,9 P1 25n
  C1: capacitor/1608 20,16 r90 12p
notes:
  - dim 0,4 20,4
  - text 23,13: LC is an air coil, 3 turns
```

</details>

| What | Dimensions and placement |
| --- | --- |
| Board | double-sided FR4, 1.6 mm thick, 40 mm × 20 mm. The back is solid copper (GND) |
| Line L1 | in the middle of the front, 3.06 mm wide and 40 mm long (calculated value 50 Ω) |
| Islands P1, P2 | P1 is 3 mm × 3 mm, P2 is 7 mm × 3 mm, separated by a 0.5 mm groove. Only P2 has two 0.8 mm vias, one at each end |
| LC (air-core coil) | solder it from the lower edge of the line (20 mm from the left end) to P1, raised about 3 mm off the board. Keep the coil's axis parallel to the line |
| C1 | mount it across P1 and P2. Swap in the order 12 pF → 3.3 pF → 1.5 pF |
| Edge-mount SMA (J1, J2) | left and right edges. The center pin to the end of the line, the shell legs to the copper plane on the back |

- A copper-clad board is used because 800 MHz needs a 50 Ω line and a GND plane (a perfboard works up to about 300 MHz, 3-6)
- If the coil lies flat on the board, eddy currents flow in the GND plane on the back and both L and Q drop. Decide the height and keep it the same for all three measurements

## Parts

| Part | Value | Note |
| --- | --- | --- |
| LC | air-core coil, about 25 nH | 3 turns of 0.6 mm enameled wire (or tinned wire). Inner diameter 3 mm (wound on a 3 mm drill bit), length 3 mm, 3 mm of wire at each end. L is the calculated value from Wheeler's formula (rough guide) |
| C1 | 12 pF, 3.3 pF, 1.5 pF C0G, 1608 | swap between the three. The ESR is assumed to be 0.1 Ω |
| J1, J2 | edge-mount SMA (female) | 2 |
| Board | double-sided FR4 1.6 mm | 40 mm × 20 mm |

Estimate of the coil's R (rough guide): the wire is about 40 mm long, and the skin depth δ (delta) is 3.8 µm at 300 MHz. With the skin effect alone,
R is 0.096 Ω at 300 MHz. Assuming the proximity effect (current crowding toward the neighboring turns) makes it about 3 times larger gives 0.29 Ω. R grows in proportion to √f.

## Sweep settings

The instrument is a VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures it with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

| Item | Value |
| --- | --- |
| Range | find the dips over 100 MHz–1 GHz, then narrow to 100–450 MHz for Fig. 3 and 600 MHz–1 GHz for Fig. 4 |
| Points | 401 |
| Calibration | SOLT, at the cable ends (just before they plug into the fixture's SMA connectors) |
| Display | Log Mag of S21 |

- The dynamic range of the H4 is 60 dB up to 900 MHz (measured in 9-4 of Chapter 9). The dips are −33 to −37 dB, so all of them can be read
- To read the bottom of the dip correctly, sweep again ±20 MHz around the dip with 101 points and read the lowest point

The screen you should see with 12 pF (ideal model, R = 0.380 Ω).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/19-air-coil-q-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 100M-450M 401
title: Fig. 3 C1 = 12 pF — −36.5 dB at 284.9 MHz (R = 0.38 Ω)
dut:
  - shunt C 12p esr 0.380 esl 26n
traces:
  - S21 logmag
markers:
  - 284.9M
```

</details>

The screen after swapping to 1.5 pF (R = 0.571 Ω).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/19-air-coil-q-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 600M-1G 401
title: Fig. 4 C1 = 1.5 pF — −33.0 dB at 805.9 MHz (R = 0.57 Ω)
dut:
  - shunt C 1.5p esr 0.571 esl 26n
traces:
  - S21 logmag
markers:
  - 805.9M
```

</details>

## Values to check

Calculated values (model: L = 26 nH, the coil's R proportional to √f, the ESR of C1 assumed to be 0.1 Ω).

| C1 | f0 | S21 dip | R (from the dip) | R of the coil | 2πf0·L (25 nH) | Q of the coil |
| --- | --- | --- | --- | --- | --- | --- |
| 12 pF | 284.9 MHz | −36.49 dB | 0.380 Ω | 0.280 Ω | 44.8 Ω | 160 |
| 3.3 pF | 543.4 MHz | −34.38 dB | 0.487 Ω | 0.387 Ω | 85.4 Ω | 221 |
| 1.5 pF | 805.9 MHz | −33.02 dB | 0.571 Ω | 0.471 Ω | 126.6 Ω | 269 |

What it shows:

- **Q rises with frequency.** X is proportional to f, while R, because of the skin effect, is proportional only to √f, so Q grows as √f
  (from 285 to 806 MHz, √2.83 = 1.68 times, 160 → 269). In a real coil, higher still, the capacitance between turns and radiation take over and Q levels off
- **The assumed ESR of the capacitor goes straight into the error of Q.** If the ESR is 0.2 Ω instead of 0.1 Ω, the Q with 12 pF
  goes from 160 to 249. Look at the manufacturer's ESR-f graph and subtract it. If in doubt, mount two of the same C1 in parallel and
  estimate the ESR from how the dip depth changes
- Work L back from f0: L = 1 / ((2πf0)²·C). If the L values from the three f0 do not agree, the error of C1 (±0.1 pF at 1.5 pF) and
  the stray capacitance of the pads (about 0.1–0.2 pF, rough guide) are at work. 1 pF would reach just below 1 GHz, but this stray capacitance would then be 10–20 % of C1
- The dips are −33 to −37 dB. A 1 dB difference in depth changes R by about 12 %. This is why the bottom of the dip is read with a fine sweep

## Verification with LTspice

`sim/19-air-coil-q.cir` runs the three resonant branches through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination.
The default series resistance LTspice gives an inductor is fixed at 1 µΩ). This compares ideal models with each other. It is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 (12 pF) | 284.9 MHz | S21 | −36.49 dB | −36.49 dB | Agrees |
| No figure (3.3 pF) | 543.4 MHz | S21 | −34.38 dB | −34.36 dB | Agrees |
| Fig. 4 (1.5 pF) | 805.9 MHz | S21 | −33.02 dB | −33.01 dB | Agrees |

</details>

All 3 points agree. The coil's L (Wheeler's formula), the skin depth, the estimate of R, and the equation for working R back from the dip were checked by arithmetic (not in LTspice).

## Sources

Original work. The L of the air-core coil uses Wheeler's approximate formula.

See also: [Q factor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Q値), [Skin effect (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/表皮効果), [Inductor (Wikipedia)](https://en.wikipedia.org/wiki/Inductor)
