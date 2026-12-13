---
book: nanovna
chapter: 7
id: 7-18
title: Matching at 2.4 GHz (pi network, chip parts)
tier: 200
source: 自作
board: CB
device: V2
ja: a5d018d0cec7918d4c90f18febf6cbaed96e0cef
---

# 7-18 Matching at 2.4 GHz (pi network, chip parts)

On a 2.4 GHz radio board there are often **three part footprints** in a row in front of the chip antenna (shunt, series, shunt: the shape of a π (pi)).
When the board is made, the series footprint gets 0 Ω and the two shunt footprints are left empty (DNP = do not populate);
then the VNA is put on the assembled board, the Z of the antenna is looked at, and only then are the part values chosen. The Z of the antenna
changes with the shape of the board, the case and the position of the battery, and cannot be known before the board is made.

In this exercise, apply the L network matching idea of 7-4 with 2.4 GHz chip parts (1608 size). Placing the values from the equations
does not match, and the screen shows that even **the 2 mm of line between C1 and L2** has an effect; refine the values while measuring.

## Approach of the procedure

1. Put 0 Ω on the series footprint (L2), leave the shunt footprints (C1, C3) empty, and measure the Z of the antenna
2. Move the reference plane to the position of C1 (port extension, 1-10). Turn the point on the Smith chart back by
   the 50 Ω line from the SMA to C1
3. Look at Z and decide the L network (one shunt, one series). R is lower than 50 Ω, so as in 7-4,
   put **the series part on the antenna side and the shunt part on the 50 Ω side** (C1). C3 is not used (the third part of the π is a spare for a different Z)
4. Round the values from the equations to the nearest parts, place them, measure, and refine by changing values one step at a time

## Equations checked in this experiment

Antenna Z = R<sub>L</sub> + jX<sub>L</sub> (R<sub>L</sub> < 50 Ω), ω (omega) = 2π × 2.44 GHz.

| Equation | Value (R<sub>L</sub> = 15 Ω, X<sub>L</sub> = −10 Ω) |
| --- | --- |
| reactance after adding the series part **X = √(R<sub>L</sub> × 50 − R<sub>L</sub>²)** | 22.9 Ω |
| series L **L2 = (X − X<sub>L</sub>) / ω** | 2.15 nH → 2.2 nH |
| shunt C **C1 = X / (R<sub>L</sub>² + X²) / ω** | 1.99 pF → 2.0 pF (E24) |
| electrical length of the 2 mm line **βl (β is beta) = 2π f l / (v<sub>f</sub> c)** | 10.7° (v<sub>f</sub> = 0.55, microstrip) |

The 10.7° of the line looks small, but a Z far from 50 Ω, such as R<sub>L</sub> = 15 Ω, turns a long way on the Smith chart,
and the match is off. **Place the parts as close together as possible**, and refine what is still left by measuring.

## Schematic

The antenna is represented by a series RLC **equivalent circuit** of the Z seen to the right of L2, 2 mm beyond the reference plane (the position of C1)
(the value includes the 17.5 mm of line up to the antenna). The 2 mm between C1 and L2 is drawn as the line T1.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/circuit/18-pi-match-2g4.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Pi footprint (C1, L2, C3), chip antenna (equivalent)
parts:
  J1: sma 2,2 mirror CH0
  C1: capacitor 4,2 4,4 l=$C_1$
  T1: tline 5,2 7,2 50 l=$\mathrm{2mm}$
  L2: inductor 8,2 10,2 l=$L_2$
  C3: capacitor 11,2 11,4 DNP
  R1: resistor 12,2 14,2 15
  L3: inductor 14,2 16,2 3n
  C4: capacitor 16,2 18,2 1.165p
  G1: ground 2,3
  G2: ground 4,4
  G3: ground 11,4
  G4: ground 18,3
wires:
  - J1.1 -- 4,2
  - 4,2 -- 5,2
  - 7,2 -- 8,2
  - 10,2 -- 11,2
  - 11,2 -- 12,2
  - 18,2 -- 18,3
  - J1.2 -- 2,3
```

</details>

| State | C1 | L2 | C3 |
| --- | --- | --- | --- |
| no matching (as built) | empty | 0 Ω | empty |
| per the equations | 2.0 pF | 2.2 nH | empty |
| after refining by measurement | 1.8 pF | 1.5 nH | empty |

R1, L3 and C4 are **equivalent-circuit** values (rough guides): 15 − j10.0 Ω at 2440 MHz (the chip antenna resonates at 2.69 GHz, an example that came out high).
The parasitics of the chip L and C (the self-resonance of a 1608 L is a few GHz, the ESL of a C about 0.5 nH, rough guides) are not in the model.
This is another reason to refine by measuring.

## Wiring diagram

Cut 50 mm × 30 mm out of a 5×7 cm double-sided FR4 board (thickness 1.6 mm), peel off the top and leave the line and the islands.
For the right 12 mm (under and beyond the chip antenna), **remove the ground on the back too** (the dashed frame).

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/copper/18-pi-match-2g4.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
board:
  size: 50x30mm
  ground: back
title: Fig. 2 Pi footprint and chip antenna (2.44 GHz, tuned)
f: 2.44G
copper:
  L1: line 0,15 38.5,15 3.06mm
  GA: pad 19,11.5 1.6x1.6mm
  VA: via 19,11.4 0.6mm
  GB: pad 27,18.5 1.6x1.6mm
  VB: via 27,18.6 0.6mm
  PA: pad 45,15 2x2mm
  X1: slot 44,15 12x30mm
parts:
  J1: sma left 15 CH0
  C1: capacitor/1608 19,12.9 r90 1.8p
  L2: inductor/1608 21,15 1.5n
  C3: capacitor/1608 27,17.1 r90 DNP
  ANT: box 41.5,15 6x2mm 2 2.4G
notes:
  - dim 19,7 21,7
  - dim 21,24 38.5,24
  - text 39,4: no back ground
```

</details>

| What | Dimensions and placement |
| --- | --- |
| line (L1) | width 3.06 mm (calculated for 50 Ω). 38.5 mm from the SMA on the left |
| C1 (shunt) | 1608. 19 mm from the SMA, bridging the upper edge of the line and a GND island (GA, 1.6 mm square, through to the back by a 0.6 mm hole) |
| L2 (series) | 1608. 2 mm right of C1. Cut the line 0.8 mm and bridge it (place 0 Ω at first) |
| C3 (shunt, empty) | a 1608 footprint. 6 mm right of L2, between the lower edge of the line and a GND island (GB). Not populated in this exercise |
| chip antenna (ANT) | a two-terminal 2.4 GHz chip (example 6 mm × 2 mm). The left terminal to the end of the line, the right terminal to the island for fixing (PA). Follow the datasheet for the orientation and the island |

- The GND islands (1.6 mm) and holes (0.6 mm) are smaller than 3 mm, to match the size of 1608 parts. They are close to the smallest size a craft knife can cut, so
  after cutting, check with a multimeter that the islands are not shorted to the line
- Above 1 GHz, the loss of FR4 matters. The position and values of the matching are decided by measuring on this board, so FR4 is used as it is
- Measure every time after soldering C1 or L2. Even the amount of solder changes it by about 0.1 pF (rough guide)

## Sweep settings

The instrument is the VNA. The figures of this exercise are drawn with the NanoVNA V2 (a historical model), and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 2.0 GHz–3.0 GHz |
| Points | 201 (every 5 MHz) |
| Calibration | SOLT (at the SMA at the end of the cable). Then **move the reference plane to the position of C1 by port extension** (19 mm from the SMA, about 115 ps at a velocity factor of 0.55; 1-10) |
| Display | S11 SWR, Smith chart |

- Do not hold the board or the antenna in your hand. Let the root of the cable stick out over the edge of the desk and keep it floating (7-11, 9-5)
- **Radio waves are emitted**: sweep only while measuring (same as 7-12 and 7-13)

The **screen you should see** with **no matching** (L2 = 0 Ω).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/18-pi-match-2g4-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 2G-3G 201
title: Fig. 3 No matching — 14.4 Ω at 2.44 GHz, SWR 3.48
dut:
  - line 50 2mm vf 0.55
  - series R 15
  - series L 3n
  - series C 1.165p
  - short
traces:
  - S11 swr
  - S11 smith
markers:
  - 2402M
  - 2440M
  - 2480M
notes:
  - band 2400M 2483.5M: 2.4 GHz band
```

</details>

The **screen you should see** with **the calculated values** (C1 = 2.0 pF, L2 = 2.2 nH) in place.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/18-pi-match-2g4-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 2G-3G 201
title: Fig. 4 As calculated — dip 2.28, SWR 2.13 at 2.44 GHz
dut:
  - shunt C 2.0p
  - line 50 2mm vf 0.55
  - series L 2.2n
  - series R 15
  - series L 3n
  - series C 1.165p
  - short
traces:
  - S11 swr
  - S11 smith
markers:
  - 2402M
  - 2440M
  - 2480M
notes:
  - band 2400M 2483.5M: 2.4 GHz band
```

</details>

The **screen you should see** with **the values refined by measurement** (C1 = 1.8 pF, L2 = 1.5 nH).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/18-pi-match-2g4-3.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 2G-3G 201
title: Fig. 5 Refined (1.8 pF, 1.5 nH) — SWR 1.25 or less in band
dut:
  - shunt C 1.8p
  - line 50 2mm vf 0.55
  - series L 1.5n
  - series R 15
  - series L 3n
  - series C 1.165p
  - short
traces:
  - S11 swr
  - S11 smith
markers:
  - 2402M
  - 2440M
  - 2480M
notes:
  - band 2400M 2483.5M: 2.4 GHz band
```

</details>

- In Fig. 3 the SWR is nearly flat at 3.4–3.5 in the band. The point on the Smith chart is on the left (low R), near the real axis
- In Fig. 4 the dip goes outside the band on the left (2275 MHz), and the SWR at 2.44 GHz is 2.13. The 2 mm line and L2 turn the point in the same direction (inductive),
  so the L2 from the equation **turns it too far**. The sign of this is that the point on the Smith chart has passed the center and come out on the lower side (the capacitive side)
- Fig. 5 is the result of lowering L2 one step at a time, 2.2 → 1.8 → 1.5 nH, and lowering C1 one step too. The dip comes to 2458 MHz and the point passes right near the center

## Values to check

Calculated values (equivalent circuit; the chip parasitics are not included).

| State | 2402 MHz | 2440 MHz | 2480 MHz | Width with SWR 2 or less |
| --- | --- | --- | --- | --- |
| no matching (Fig. 3) | 14.2 − j3.0 Ω, SWR 3.53 | 14.4 − j1.4 Ω, SWR 3.48 | 14.6 + j0.4 Ω, SWR 3.43 | none |
| per the equations (Fig. 4) | 60.0 − j30.9 Ω, SWR 1.79 | 55.9 − j40.5 Ω, SWR 2.13 | 48.9 − j47.8 Ω, SWR 2.54 | 2118–2426 MHz |
| refined (Fig. 5) | 40.8 + j3.5 Ω, SWR 1.24 | 46.8 + j1.2 Ω, SWR 1.07 | 53.2 − j3.3 Ω, SWR 1.09 | 2275–2633 MHz (358 MHz) |

- At SWR 3.48, 31 % (1.6 dB) is lost to reflection. After refining it is 0.2 % (0.01 dB). **Both the transmitted power and the receive sensitivity come back by 1.6 dB** (calculated values)
- The values from the equations do not match because the equations assume **0 mm between the parts**. At 2.4 GHz, 2 mm turns the point by 10.7°.
  It is possible to recalculate including the line length, but the parasitics and the solder are unknown until measured, so **in the end change the values one step at a time while watching the VNA**
- Which value to change and in which direction is decided from how the point moves on the Smith chart. A series part moves it along a circle of constant R, a shunt part along a circle of constant G (12-5).
  The procedure for building an L network on the Smith chart is 12-6

## Verification with LTspice

`sim/18-pi-match-2g4.cir` runs the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source; the 2 mm line is a lossless T element with
Td = 0.002 / (0.55 × 299792458) = 12.13 ps; the series resistance of the inductor is fixed at 1 µΩ). `.meas` reads |Γ (gamma)| = |2·V − 1| and
R = Re(50·V / (1 − V)) from the voltage at CH0. This compares ideal models with each other and is not a measurement. The values from the equations (2.15 nH, 1.99 pF, 10.7°) come from arithmetic.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 2402 MHz | SWR | 3.53 | 3.529 | Agrees |
| Fig. 3 | 2440 MHz | SWR / R | 3.48 / 14.4 Ω | 3.479 / 14.38 Ω | Agrees |
| Fig. 3 | 2480 MHz | SWR | 3.43 | 3.435 | Agrees |
| Fig. 4 | 2402 MHz | SWR | 1.79 | 1.793 | Agrees |
| Fig. 4 | 2440 MHz | SWR / R | 2.13 / 55.9 Ω | 2.128 / 55.92 Ω | Agrees |
| Fig. 4 | 2480 MHz | SWR | 2.54 | 2.539 | Agrees |
| Fig. 5 | 2402 MHz | SWR | 1.24 | 1.244 | Agrees |
| Fig. 5 | 2440 MHz | SWR / R | 1.07 / 46.8 Ω | 1.074 / 46.78 Ω | Agrees |
| Fig. 5 | 2480 MHz | SWR | 1.09 | 1.093 | Agrees |

</details>

## Sources

Original work. The L network matching equations are the same as in 7-4 (the standard impedance-matching equations). The method of placing a π footprint and choosing the values after the board is made
is a procedure widely used in application documents for 2.4 GHz modules and chip antennas, summarized in my own words.

See also: [Impedance matching (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E3%82%A4%E3%83%B3%E3%83%94%E3%83%BC%E3%83%80%E3%83%B3%E3%82%B9%E6%95%B4%E5%90%88), [Pi network (Wikipedia)](https://en.wikipedia.org/wiki/Pi_network), [TI Application Note AN043 Small Size 2.4 GHz PCB antenna](https://www.ti.com/lit/an/swra117d/swra117d.pdf)
