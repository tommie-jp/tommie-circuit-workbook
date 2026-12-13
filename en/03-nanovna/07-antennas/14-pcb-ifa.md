---
book: nanovna
chapter: 7
id: 7-14
title: Inverted-F antenna on a board (PIFA)
tier: 200
source: 自作
board: CB
device: V2
ja: 3606dac716c3fb37beaecdb9d2ef6ce8ae71147d
---

# 7-14 Inverted-F antenna on a board (PIFA)

At the edge of the board of a radio module or a USB dongle, an antenna made of a bent copper trace is drawn.
It is an **inverted-F antenna** (IFA), and the flat form drawn on a board is also called a PIFA.
It needs no parts: making the board makes the antenna.

In this exercise, cut a 2.4 GHz inverted-F out of a double-sided copper-clad board with a craft knife, measure its resonance with the V2,
and **trim the tip of the arm to bring the resonance into place**. The arm length cannot be settled by calculation (it moves with the board's relative permittivity,
the size of the ground and the case), so make it long at first and shorten it while measuring.

## Shape and function

Seen from the side, it has the shape of an F lying on its back.

| Part | Function |
| --- | --- |
| arm (A1) | a trace running parallel to the edge of the ground. The tip is open. The radio waves leave from here |
| short (S1) | a trace that drops the root of the arm to ground. At DC the feed point is shorted to GND |
| feed (F2) | connects a 50 Ω line to the arm a little away from the short (a tap) |
| where the ground is removed | under and around the arm, the ground on the back is removed too. With ground close by, no radio waves leave |

- **Resonance**: it resonates where the length from the short to the tip of the arm (height H + length L) is roughly a quarter wavelength
- **Resistance at the feed point**: the farther the feed is from the short, the higher it is. Match 50 Ω with the distance (the tap spacing)
- Near resonance the feed point looks like a **parallel resonance** (L ∥ R ∥ C). Because it is parallel, it is inductive (+jX) below the resonance
  and capacitive (−jX) above it (the opposite of the series-resonant whip of 7-13)

## Equations checked in this experiment

| Equation | Meaning |
| --- | --- |
| **λ<sub>0</sub>/4 (λ is lambda) = 75 / f[MHz] [m]** | a quarter wavelength in air. 30.7 mm at 2440 MHz |
| **H + L ≈ 0.85 × λ<sub>0</sub>/4** | a trace on a board can be shorter by the effect of the FR4. 0.85 is a rough guide; 26 mm at 2440 MHz |
| **Δl (Δ is delta) ≈ (H + L) × (1 − f<sub>meas</sub> / f<sub>target</sub>)** | the length to cut from the tip of the arm to raise the resonance to f<sub>target</sub> (the resonance is inversely proportional to the length) |
| **Q = R / (ω<sub>0</sub>L (ω is omega))** | Q of a parallel RLC |

## Schematic

The **equivalent circuit** of the inverted-F seen from the feed point (valid only near resonance). R1 stands for radiation and loss, L1 for the short trace,
and C1 for the capacitance at the tip of the arm.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/circuit/14-pcb-ifa.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Feed point of an inverted-F (parallel RLC equivalent)
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 4,2 4,4 55
  L1: inductor 6,2 6,4 0.3n
  C1: capacitor 8,2 8,4 l=$C_1$
  G1: ground 2,5
wires:
  - J1.1 -- 4,2
  - 4,2 -- 6,2
  - 6,2 -- 8,2
  - J1.2 -- 2,4
  - 2,4 -- 2,5
  - 2,4 -- 4,4
  - 4,4 -- 6,4
  - 6,4 -- 8,4
```

</details>

| State | C1 | Resonance f<sub>0</sub> | Q |
| --- | --- | --- | --- |
| as built (arm 1.2 mm too long) | 15.6 pF | 2326.5 MHz | 12.5 |
| after trimming the tip of the arm | 14.2 pF | 2438.5 MHz | 12.0 |

R1 = 55 Ω (an example that came out a little high with a 6 mm tap spacing) and L1 = 0.3 nH are all **equivalent-circuit** values (rough guides).
Trimming the arm reduces both C1 and L1 a little, but here it is represented by C1 alone.

## Wiring diagram

Cut 40 mm × 40 mm out of a 5×7 cm double-sided FR4 board (thickness 1.6 mm, relative permittivity 4.4 as a rough guide), peel off the top copper and leave the traces.
For the top 12 mm, **remove the ground on the back too** (the dashed frame in the figure; the area with no copper in the view from the back).

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/copper/14-pcb-ifa.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
board:
  size: 40x40mm
  ground: back
title: Fig. 2 Inverted-F on a board (2.44 GHz, arm made long)
f: 2.44G
copper:
  F1: line 12,40 12,12 3.06mm
  F2: line 12,12 12,4 1mm
  A1: line 6,4 24,4 1mm
  S1: line 6,4 6,14 1mm
  P1: pad 6,14.5 2x2mm
  V1: via 6,14.5
  X1: slot 20,6 40x12mm
parts:
  J1: sma bottom 12 CH0
notes:
  - dim 6,1.5 24,1.5
  - dim 26,4 26,12
  - dim 6,6 12,6
  - text 30,9: no back ground
```

</details>

| What | Dimensions and placement |
| --- | --- |
| board | double-sided FR4, thickness 1.6 mm, 40 mm × 40 mm. The bottom 28 mm has solid copper (GND) on the back |
| where the ground is removed | the top 12 mm (40 mm × 12 mm). No copper is left on either side (on the top only the traces stay) |
| feed line (F1) | width 3.06 mm (calculated for 50 Ω). From the SMA at the bottom edge to the edge of the ground (12 mm from the top) |
| feed tap (F2) | width 1 mm. 8 mm from the edge of the ground to the arm |
| arm (A1) | width 1 mm. At a height of 8 mm (H) above the edge of the ground, 18 mm (L) from the short to the tip. **H + L = 26 mm** |
| short (S1) | width 1 mm. From the left end of the arm down to an island (P1) 2.5 mm past the edge of the ground. Drill a 0.8 mm hole in the middle of the island, pass a wire through and solder it to the solid copper on the back |
| tap spacing | 6 mm between the centers of the short (S1) and the feed (F2) |
| edge SMA (J1) | 12 mm from the left of the bottom edge. The center pin to F1, the shell legs to the solid copper on the back |

- The 1 mm width of the arm, tap and short is not a 50 Ω line but part of the antenna's shape (the reason it is thinner than 3 mm).
  Making it wider widens the bandwidth a little and lowers the resonance a little (rough guide)
- Above 1 GHz, the loss of FR4 and the spread of its relative permittivity matter. This exercise does not settle the dimensions by calculation
  but measures and trims the arm, so FR4 is used as it is
- The Z0 and electrical length printed on the traces of the figure come from the equation for a line with ground directly below. They do not hold where the ground is removed (A1, F2, S1).
  Only the 50 Ω of F1 can be relied on
- Build the arm at the 18 mm of the figure (H + L = 26 mm) and measure. If the resonance is low, trim the tip of the arm. **An arm that is too long can be cut,
  but an arm that is too short cannot be extended**, so start long when building (the rough guide 0.85 may be raised to 0.9)
- In the netlist the center and the shell of CH0 are the same GND because the short (S1) connects them at DC.
  This is correct for an inverted-F (0 Ω on a multimeter; if open, suspect the solder in the hole of the short)

## Sweep settings

The instrument is the VNA. The figures of this exercise are drawn with the NanoVNA V2 (a historical model), and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).
The NanoVNA-H4 goes only up to 1.5 GHz, so it cannot measure this.

| Item | Value |
| --- | --- |
| Range | 2.0 GHz–3.0 GHz |
| Points | 201 (every 5 MHz) |
| Calibration | SOLT (at the end of the cable; connect the board's SMA to the cable) |
| Display | S11 SWR, Smith chart |

- Do not hold the board in your hand. Let the root of the cable stick out over the edge of the desk and measure with the board floating in the air (7-11, 9-5)
- Measure again after every trim. Cut about 0.5 mm at a time (from the rough guide of about 90 MHz per 1 mm in the table below)
- **Radio waves are emitted**: sweep only while measuring (same as 7-12 and 7-13)

The **screen you should see** as built (arm long).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/14-pcb-ifa-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 2G-3G 201
title: Fig. 3 As built — resonance 2.33 GHz, SWR over 2 in band
dut:
  - series L 0.3n rp 55 cp 15.6p
  - short
traces:
  - S11 swr
  - S11 smith
markers:
  - 2330M
  - 2402M
  - 2440M
  - 2480M
notes:
  - band 2400M 2483.5M: 2.4 GHz band
```

</details>

The **screen you should see** after trimming 1.2 mm from the tip of the arm (same settings as Fig. 3).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/14-pcb-ifa-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 2G-3G 201
title: Fig. 4 Arm trimmed 1.2 mm — SWR 1.5 or less over the band
dut:
  - series L 0.3n rp 55 cp 14.2p
  - short
traces:
  - S11 swr
  - S11 smith
markers:
  - 2330M
  - 2402M
  - 2440M
  - 2480M
notes:
  - band 2400M 2483.5M: 2.4 GHz band
```

</details>

- In Fig. 3 the dip is outside the band on the left (2.33 GHz). The points in the band are in the lower half of the Smith chart
  (capacitive), which shows they are above the parallel resonance
- In Fig. 4 the dip moves to 2.44 GHz and the band fits in the dip. The SWR at the dip (1.10) is set by R1 = 55 Ω and
  does not change when the arm is trimmed. To lower it further, narrow the tap spacing (R goes down)
- The trace on the Smith chart turns clockwise. For both parallel and series resonance, the trace of a passive device turns clockwise with frequency

## Values to check

Calculated values (equivalent circuit; R, L and C are rough guides).

| State | 2330 MHz | 2402 MHz | 2440 MHz | 2480 MHz | Width with SWR 2 or less |
| --- | --- | --- | --- | --- | --- |
| as built | SWR 1.11 | 33.5 − j26.8 Ω, SWR 2.12 | 22.6 − j27.1 Ω, SWR 2.97 | 15.4 − j24.7 Ω, SWR 4.10 | 2259–2396 MHz |
| after trimming the arm | 25.2 + j27.4 Ω, SWR 2.72 | 48.7 + j17.5 Ω, SWR 1.43 | 55.0 − j0.8 Ω, SWR 1.10 | 47.3 − j19.1 Ω, SWR 1.48 | 2365–2514 MHz (150 MHz, 6.1 %) |

- The cut needed to move the resonance 2326.5 → 2438.5 MHz (112 MHz) is 26 × (1 − 2326.5 / 2438.5) = **1.2 mm**.
  **1 mm of arm is about 90 MHz**. The width of the 2.4 GHz band (83.5 MHz) is less than 1 mm of arm
- The width with SWR 2 or less, 150 MHz, is 1.8 times the band (83.5 MHz). The margin is 33–34 MHz on each side, 0.4 mm of arm.
  Considering the accuracy of cutting with a craft knife and the effect of the case, it is quicker to **measure and match at the end**
- The bandwidth of the inverted-F (6 %) is narrower than the quarter-wave rod of 7-13 (12 %) and wider than the spring (2.6 %).
  Because it lies flat on the board, electric field collects between it and the edge of the ground, and Q goes up

## Verification with LTspice

`sim/14-pcb-ifa.cir` runs the `dut:` model of the figure (L ∥ R ∥ C to GND) through an LTspice AC analysis
(a 50 Ω source; the series resistance of the inductor is fixed at 1 µΩ). `.meas` reads |Γ (gamma)| = |2·V − 1| from the voltage at CH0, and this is turned into SWR.
This compares ideal models with each other and is not a measurement. LTspice cannot derive R, L and C from the copper shape (an electromagnetic field calculation), so
the arm length and the length to cut come from the arithmetic of the equations above (rough guides).

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 2330 MHz | SWR | 1.11 | 1.107 | Agrees |
| Fig. 3 | 2402 MHz | SWR | 2.12 | 2.122 | Agrees |
| Fig. 3 | 2440 MHz | SWR | 2.97 | 2.972 | Agrees |
| Fig. 3 | 2480 MHz | SWR | 4.10 | 4.105 | Agrees |
| Fig. 4 | 2402 MHz | SWR | 1.43 | 1.426 | Agrees |
| Fig. 4 | 2440 MHz | SWR / R | 1.10 / 55.0 Ω | 1.101 / 55.0 Ω | Agrees |
| Fig. 4 | 2480 MHz | SWR | 1.48 | 1.484 | Agrees |

</details>

## Sources

Original work. The shape of the inverted-F antenna (short, tapped feed, arm) follows
[Inverted-F antenna (Wikipedia)](https://en.wikipedia.org/wiki/Inverted-F_antenna).
The dimensions are rough guides I chose myself; the dimensions of the documents below are not copied.

See also: [TI Application Note AN043 Small Size 2.4 GHz PCB antenna](https://www.ti.com/lit/an/swra117d/swra117d.pdf), [Microstrip (Wikipedia)](https://en.wikipedia.org/wiki/Microstrip)
