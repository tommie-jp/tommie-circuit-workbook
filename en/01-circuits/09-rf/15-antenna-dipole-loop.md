---
book: circuits
chapter: 9
id: 9-15
title: Antennas — Dipole and Loop, SWR
tier: 200
source: 自作
tools: [VNA]
board: CB
ja: 9737f1cff8778beb0978ccbf897e28c24b87bc66
---

# 9-15 Antennas — Dipole and Loop, SWR

The radios of 9-2 and 9-3 only strung up a long wire as the antenna. The wire is much shorter than the medium-wave wavelength (300 m at 1 MHz),
so it works only weakly as an antenna. Here, in the **144 MHz band (wavelength about 2.07 m)**, which is easy to measure with a VNA (the book's standard is the LiteVNA64),
we build a **half-wave dipole** and a **small loop**, and use S11 and SWR to measure
"how well the antenna is matched to the feed line". S11 is the fraction of the signal sent by the VNA
that bounces back from the antenna (the reflection coefficient). SWR (standing wave ratio) expresses that reflection as a number of 1 or more:
1 means no reflection (perfectly matched), and the larger it is, the more reflection. This exercise is **receiving and measuring only** and
does not transmit (the output of the VNA is around −10 dBm (rough guide), a weak measuring signal that needs no license under the Radio Act).
The historical NanoVNA-H4 can also measure it with the same procedure.

- **Half-wave dipole**: Cut a wire of length λ/2 (λ is lambda, the wavelength) in two at the center and feed it at the gap.
  λ/2 at 145 MHz is 299.8 / 145 / 2 = **1.034 m**. Because of the thickness of the wire and the end effect it looks a little longer electrically, so
  in practice it resonates at **0.95 times, about 0.98 m** (49 cm on each side)
- A dipole at resonance looks like **a pure resistance of about 73 Ω (ohms)** (radiation resistance) in free space.
  **Fed with 50 Ω coax, the minimum SWR is 73 / 50 = 1.46**.
  Away from resonance, it is capacitive (X < 0) on the short side and inductive (X > 0) on the long side
- Near resonance it can be replaced with a **series RLC**. With R = 73 Ω and Q set to 10,
  L = Q·R / (2πf<sub>0</sub> (π is pi)) = **801 nH** and C = 1 / ((2πf<sub>0</sub>)²L) = **1.504 pF** (the model of Fig. 6).
  The thinner the wire, the higher the Q (Q = 10 is a rough guide for a wire of 1–2 mm diameter)
- **Trimming the length**: The resonant frequency is nearly inversely proportional to the length. If f<sub>0</sub> comes out low at 142 MHz
  (2 % too long), cutting 1 cm from each side (2 % of 0.98 m) raises it to 145 MHz. **What is cut off cannot be put back**, so
  make it about 1 m at first and cut a little at a time
- **1:1 balun**: The shield of the coax is ground, so the center and the shield are **unbalanced**. A dipole is a symmetric, **balanced** load.
  Connected directly, current also flows on the outside of the coax shield, the feed line radiates too, and the SWR
  changes just by bringing a hand near. **Thread a few ferrite cores (FT-37-43 or similar) onto the coax near the feed point, or
  wind the coax 5–6 turns (a choke) to stop the current on the outside of the shield** (a 1:1 current balun).
  It does not change the impedance
- **Small loop**: A loop with a circumference shorter than λ/10 (here 10 cm in diameter) has a very small radiation resistance.
  R<sub>r</sub> = 31171 × (A / λ²)² (A is the area). With A = π × 0.05² = 7.85 × 10⁻³ m² and λ = 2.07 m,
  **R<sub>r</sub> ≈ 0.10 Ω**. On the other hand, the skin-effect loss resistance of copper wire of 2 mm diameter is **about 0.16 Ω**, so
  **the efficiency is 0.10 / (0.10 + 0.16) ≈ 40 %**. The loop itself is a coil of L ≈ 0.25 µH (microhenries; at 145 MHz
  X ≈ 230 Ω), so it is brought to resonance with **a tuning capacitor of about 4.8 pF**, and matched to 50 Ω with a smaller loop or
  a tap (a magnetic loop). **Its Q is several hundred and its bandwidth very narrow**.
  The range over which the SWR of the loop drops is far narrower than that of the dipole, and turning the tuning capacitor just a little takes it off

> [!NOTE]
> Connecting a transmitter needs an amateur radio license and the 144–146 MHz allocation.
> A **very-low-power radio station**, which needs no license, is "a field strength of 500 µV/m or less at a distance of 3 m" (322 MHz or below), and
> a matched antenna easily exceeds that limit. This exercise uses only the measuring signal of the VNA.

Because this exercise looks at S-parameters, it does not use AD3 or oscilloscope figures (it uses a vna figure).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/circuit/15-antenna-dipole-loop-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 VNA to the dipole through a balun
parts:
  J1: sma 2,3 mirror
  G1: ground 2,4
  T1: tline 3,3 6,3 50 l=$\mathrm{1m}$
  T2: transformer 8,3
  G2: ground 7,4
  ANT1: antenna 11,1
  ANT2: antenna 13,1
wires:
  - J1.1 -- 3,3
  - J1.2 -- 2,4
  - 6,3 -| T2.A1
  - T2.A2 -| 7,4
  - T2.B1 -| 11,1
  - T2.B2 -| 13,1
notes:
  - text 1,3 right: PORT1
  - text 10.7,2 right small: 49cm side
  - text 13.3,2 left small: 49cm side
  - text 9,4 left small: 1:1 current balun
```

</details>

- J1 is PORT1 of the LiteVNA64 (the port that measures S11. CH0 on a NanoVNA-H4). T1 is the coax of the feed line (50 Ω, 1 m).
  **Before measuring, calibrate OPEN, SHORT and LOAD at the end of the coax (just before the balun)**; the length of the coax then
  disappears from the screen and the impedance of the feed point is seen as it is
- T2 is the balun. A current balun is in reality "ferrite threaded onto the coax", and the transformer symbol stands for
  its work of **switching between balanced and unbalanced at 1:1**
- ANT1 and ANT2 are the left and right elements of the dipole (copper wire of 1–2 mm diameter or aluminum rod, 49 cm on each side).
  **Stretch them in a straight line**, about 1 m away from metal and walls (when close, both f<sub>0</sub> and R change)

The model of the dipole near resonance (the `dut:` of Fig. 6). It is a one-port seen from the feed point, so the end goes to ground.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/circuit/15-antenna-dipole-loop-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Model of the dipole near resonance (series RLC)
parts:
  J1: sma 2,3 mirror
  G1: ground 2,4
  R1: resistor 4,3 6,3 73 l=$\mathrm{R_r}$
  L1: inductor 6,3 8,3 801n
  C1: capacitor 8,3 10,3 1.504p
  G2: ground 11,4
wires:
  - J1.1 -- 4,3
  - J1.2 -- 2,4
  - 10,3 -- 11,3 -- 11,4
notes:
  - text 2,2 center: PORT1
```

</details>

The resonance model of the small loop. Through the coupling loop (the primary of T1), the large loop (the secondary of T1,
L ≈ 0.25 µH) and the tuning capacitor CT form a closed resonant circuit.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/circuit/15-antenna-dipole-loop-3.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 Small loop and tuning capacitor
parts:
  J1: sma 2,3 mirror
  G1: ground 2,4
  T1: transformer 6,3
  G2: ground 5,4
  CT: capacitor 9,3 11,3 4.7p
wires:
  - J1.1 -- 3,3
  - J1.2 -- 2,4
  - 3,3 -| T1.A1
  - T1.A2 -| 5,4
  - T1.B1 -| 9,3
  - T1.B2 -| 11,3
notes:
  - text 1,3 right: PORT1
  - text 9,4 center small: secondary is the large loop (0.25 µH)
```

</details>

- J1 is PORT1 of the VNA. T1 stands for the **magnetic coupling** between the coupling loop (2 cm diameter) and the large loop (10 cm diameter).
  The coil of the large loop on the secondary (0.25 µH) and CT (4.7 pF) resonate near 145 MHz

## Wiring diagram

**Why a copper-clad board**: The circuit of this exercise is in the 145 MHz band, far above both the rough guide for a perfboard (10 MHz or less) and
the upper limit for a breadboard (3 MHz, for circuits built on a copper-clad board). A wire pushed into a hole or the wiring of perfboard
lands has roughly 10 nH per 1 cm (about 9 Ω at 145 MHz); it becomes part of the dipole element or the loop, and
f<sub>0</sub> and the SWR change every time it is rebuilt. **On a double-sided copper-clad board, the back can be an unbroken GND plane, and
the feed point can be made with a 50 Ω line (3.06 mm wide) on the front and an edge-mount SMA connector**.
The characteristic impedance of the line is set by the board thickness (1.6 mm) and the relative permittivity (4.4), so however many times it is made, it gives the same
feed point (a design value; check the real one by measuring). It fits on a 5×7 cm copper-clad board (the first of the standard ranking) laid sideways,
70×50 mm. FR-4, 1.6 mm, double-sided 1 oz. On the copper-clad board are only the SMA, a few cm of line, the islands (and CT);
the elements that set the resonance (the dipole wires and the loop) are stretched outside the copper-clad board.

**Checking the range**: The frequency of 145 MHz is inside the range of a copper-clad board (above 10 MHz up to 1 GHz). The voltage is the VNA's
around −10 dBm (about 0.1 mW), under 100 mW, and the current is under a milliampere. The minimum width of islands and lines is 3.06 mm
(3 mm or more), and the minimum groove between islands is 1 mm (0.3 mm or more). No mains power is used.

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/copper/15-antenna-dipole-loop-1.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
board:
  size: 70x50mm
  ground: back
title: Fig. 4 Feed point of the dipole (copper-clad board)
f: 145M
copper:
  L1: line 0,25 24,25 3.06mm
  ANT1: pad 26,25 6x6mm
  ANT2: pad 26,39 6x6mm
  VA2: via 26,39
parts:
  J1: sma/female-edge left 25 PORT1
notes:
  - text 31,25: ANT1 left element 49cm (center side)
  - text 31,39: ANT2 right element 49cm (shield side)
  - dim 26,28 26,36
```

</details>

- The top is the front (component side), the bottom the view from the back. **The back is copper all over and is GND**. On the front, strip the copper so that only the islands and the line in the figure
  remain (or glue small pieces of another copper sheet on as islands). J1 is an edge-mount SMA connector (female, `sma/female-edge`)
  clamped onto the left edge of the copper-clad board and soldered. The center conductor sits on line L1 1 mm from the edge, and the shield goes to the ground of the copper-clad board (the GND on the back)
- L1 is a 50 Ω line (3.06 mm), 24 mm long. Its electrical length at 145 MHz is short, about 8° (estimate), and
  the feed point is right next to the connector. ANT1 (a 6×6 mm island) is at the end of L1, and the left element is soldered to it.
  ANT2 (a 6×6 mm island) goes down to the GND on the back through the via marked by the circle in it, and the right element is soldered to it.
  The two islands are 8 mm apart
- **Correspondence with the schematic (Fig. 1)**: The netlist of `copper-fence check` is
  `L1 : J1.1` (the center of J1 = L1 and ANT1 are one island) and `GND : J1.2` (the shield of J1 = the GND on the back. The via of ANT2 also goes here),
  the same as "center side of J1 = ANT1, shield side = ANT2" in the schematic. The elements are outside the copper-clad board, so
  only the names of the islands (ANT1, ANT2) appear in the figure for the netlist
- T2 of the schematic (the 1:1 current balun) is **ferrite threaded onto the coax**, fitted on the coax before J1, outside the copper-clad board.
  It is not on the copper-clad board
- The copper-clad board with GND on the back (7 cm, about 1/30 of the wavelength) is very small compared with the element (0.98 m), so its effect of working as part of
  the element on the ANT2 side is estimated to be small. The stray capacitance from the area of the island, by the parallel-plate formula C = ε<sub>0</sub>ε<sub>r</sub>A/h (ε is epsilon)
  (ε<sub>r</sub> = 4.4, h = 1.6 mm, A = 36 mm²), is **about 0.9 pF** (around 1 pF including the fringing at the edges).
  The part from the ANT1 island is in parallel with the feed point, so f<sub>0</sub> and the SWR shift a little from the calculation.
  When tuning f<sub>0</sub>, attach the elements a little long and trim only the elements, leaving the copper-clad board as it is

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/copper/15-antenna-dipole-loop-2.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
board:
  size: 70x50mm
  ground: back
title: Fig. 5 Small loop and tuning capacitor (copper-clad board)
f: 145M
copper:
  L1: line 0,15 24,15 3.06mm
  CPL1: pad 26,15 6x6mm
  CPL2: pad 26,29 6x6mm
  VC2: via 26,29
  LP1: pad 52,17 6x7mm
  LP2: pad 52,24.5 6x6mm
parts:
  J1: sma/female-edge left 15 PORT1
  CT: capacitor/2012 52,21 r90 4.7p
notes:
  - text 31,15: CPL1 2cm coupling loop (center)
  - text 31,29: CPL2 2cm coupling loop (shield)
  - text 57,14: LP1 loop 10cm
  - text 57,28: LP2 loop 10cm
```

</details>

- The top is the front, the bottom the view from the back (the back is GND all over). J1 is the same edge-mount SMA connector as in Fig. 4.
  The center goes through the 50 Ω line L1 (24 mm) to CPL1, and the shield goes to CPL2 (through the via to the GND on the back).
  Solder the two pins of the coupling loop (2 cm diameter) to CPL1 and CPL2. **Moving it closer strengthens the coupling, moving it away weakens it** —
  find the position that matches 50 Ω while watching the SWR. Place the coupling loop toward the inside of the large loop
- Solder the two pins of the large loop (10 cm diameter, 2 mm copper wire) to LP1 and LP2, and solder CT (4.7 pF,
  the E12 value close to the calculated 4.8 pF. An NP0 chip, size 2012) between them. The islands are 1 mm apart.
  To tune by turning, replace it with a trimmer (10 pF)
- **Correspondence with the schematic (Fig. 3)**: The netlist is `L1 : J1.1` (the center of J1 = CPL1),
  `GND : J1.2` (the shield of J1 = the GND on the back = CPL2), `LP1 : CT.1` and `LP2 : CT.2`,
  the same connections as the schematic: the primary of T1 (the coupling loop, between J1 and GND), and both ends of the secondary (the large loop) on both ends of CT.
  The magnetic coupling of T1 is between the two loops outside the copper-clad board and does not appear in the netlist
- The stray capacitance of the LP1 and LP2 islands (about 1 pF each) sits between the ends of the loop and GND. For the resonance of the loop they act
  in series, so the amount added to CT is estimated at around 0.5 pF. f<sub>0</sub> comes out a little lower than calculated

## Instrument settings

S11 and SWR are measured at each frequency, so a VNA is used.

| Item | Setting |
| --- | --- |
| Instrument | LiteVNA64 (PORT1 only) |
| Sweep | 135–155 MHz, 101 points (if the dip cannot be found, widen to 100–200 MHz to look for it, then narrow) |
| Calibration | OPEN / SHORT / LOAD at the end of the coax (PORT2 is not used, so THRU can be skipped) |
| Traces | S11 SWR, S11 Smith |
| Markers | 140 MHz, 145 MHz, 150 MHz |

## Instrument screen

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/vna/15-antenna-dipole-loop.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: litevna64
sweep: 135M-155M 101
title: Fig. 6 SWR and Smith of the dipole (f0 145 MHz)
dut:
  - series R 73
  - series L 801n
  - series C 1.504p
  - short
traces:
  - S11 swr
  - S11 smith
markers:
  - 140M
  - 145M
  - 150M
notes:
  - band 144M 146M: 144 MHz band
```

</details>

- The dip of the SWR in Fig. 6 is f<sub>0</sub>. The bottom of the dip does not go down to 1 but to **1.46** (the difference between 73 Ω and 50 Ω)
- On the Smith chart (a chart that shows the reflection coefficient as a point inside a circle, from whose position the impedance can be read), the locus crosses the real axis (the horizontal line) **at 73 Ω**. The lower half (frequencies below f<sub>0</sub>) is
  capacitive, with the element short compared with the wavelength, and the upper half (higher frequencies) is long and inductive
- **If the dip is at a frequency below the band, the element is too long; if above, too short**. Cut the same amount from both sides to bring the dip into the band

## Values to check

Calculated values (the model with R = 73 Ω and Q = 10. The real thing changes with placement and wire diameter).

| Measure | Expected value |
| --- | --- |
| Frequency f<sub>0</sub> of the SWR dip | 145 MHz (with 0.98 m elements) |
| SWR at f<sub>0</sub> | 1.46 (R = 73 Ω, return loss 14.6 dB. Return loss expresses how small the reflection is in dB) |
| SWR / X at 140 MHz | 2.46 / −51 Ω (capacitive) |
| SWR / X at 150 MHz | 2.40 / +50 Ω (inductive) |
| Width with SWR ≤ 2 | 141.5–148.6 MHz (about 7 MHz, covering 144–146 MHz) |
| Elements 2 % too long | f<sub>0</sub> drops to ≈ 142 MHz |
| Remove the balun | Touching the coax moves the SWR dip (current is flowing on the shield) |
| Loop of 10 cm diameter | R<sub>r</sub> ≈ 0.10 Ω, loss about 0.16 Ω, tuning about 4.8 pF, bandwidth much narrower than the dipole |

## Parts

| Part | Value / part number | Notes |
| --- | --- | --- |
| Dipole elements | Copper wire (1–2 mm diameter) or aluminum rod, about 50 cm on each side | Cut long and trim |
| Coax | 50 Ω (RG-58 or 1.5D-2 V), about 1 m, SMA male | To PORT1 of the VNA |
| Balun | A few ferrite cores, FT-37-43 or clip-on type | Threaded onto the coax near the feed point |
| Feed point | Copper-clad board 5×7 cm (FR-4, 1.6 mm, double-sided 1 oz), edge-mount SMA connector (female) | Islands and a 50 Ω line (3.06 mm) on the front, GND all over the back. The left and right elements are soldered to the islands |
| Loop | Copper wire 2 mm, 10 cm diameter, chip capacitor 2012 4.7 pF NP0 (CT), trimmer 10 pF | Matched to 50 Ω with a small coupling loop (2 cm diameter) |
| Instrument | LiteVNA64 | 50 kHz–6.3 GHz. A NanoVNA-H4 (up to 1.5 GHz) can measure it with the same procedure |

## Verification with LTspice

The deck is `sim/15-antenna-dipole-loop.cir` (AC analysis. The dipole is replaced with the series RLC model R = 73 Ω, L = 801 nH, C = 1.504 pF and seen from a 50 Ω source).
The model is exactly the calculated values of the text (Q = 10), not values measured on a real dipole.

<details><summary>Results table</summary>

| What to check | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| SWR and return loss at 145 MHz | 1.46, 14.6 dB | 1.46, 14.6 dB | Agrees |
| SWR / X at 140 MHz | 2.46 / −51 Ω | 2.46 / −51.3 Ω | Agrees |
| SWR / X at 150 MHz | 2.40 / +50 Ω | 2.40 / +49.5 Ω | Agrees |
| Width with SWR ≤ 2 | 141.5–148.6 MHz | 1.99 at 141.5 MHz, 1.99 at 148.6 MHz | Agrees |

</details>

Values checked by arithmetic (Python): L = Q R / (2π f<sub>0</sub>) = 801 nH, C = 1.504 pF. Half wavelength 1.034 m, 0.982 m at 0.95 times. 2 % longer gives f<sub>0</sub> = 145 / 1.02 = 142.2 MHz.
For the 10 cm diameter loop, R<sub>r</sub> = 31171 (A / λ²)² = 0.105 Ω, skin resistance (2 mm copper wire) 0.157 Ω, efficiency 40 %, X = 228 Ω, tuning 4.82 pF.
The 50 Ω line on the copper-clad board (3.06 mm wide, ε<sub>r</sub> 4.4, h 1.6 mm) has Z<sub>0</sub> ≈ 50 Ω, an electrical length of about 8° for 24 mm, and the island (36 mm²) has a capacitance of 0.88 pF. All agree with the text.

**Out of scope**: The radiation pattern, the real radiation resistance and resonant frequency (they change with placement and wire diameter), the LiteVNA64 measurement, and the shift of f<sub>0</sub> from the stray capacitance of the loop depend on the real thing and cannot be checked by circuit calculation.

## Sources

Original work. The radiation resistance of 73 Ω for a half-wave dipole and the formula for the radiation resistance of a small loop,
R<sub>r</sub> = 31171 (A/λ²)², are from a standard antenna textbook (C. A. Balanis, *Antenna Theory*).
The upper limit of field strength for very-low-power radio stations is from Article 6 of the [Enforcement Regulations for the Radio Act](https://elaws.e-gov.go.jp/document?lawid=325M50080000014).
