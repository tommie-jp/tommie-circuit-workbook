---
book: nanovna
chapter: 7
id: 7-19
title: Slot antenna
tier: 200
source: 自作
board: CB
device: V2
ja: 957d77641901a2834292501cf61e2329c69729a1
---

# 7-19 Slot antenna

Cut a **long narrow opening (a slot)** in a copper ground plane, and it becomes an antenna. It is the "inverse" of a dipole
made by leaving a copper wire, and it resonates when the slot is a half wavelength long. It can be built into the body of an aircraft or the ground plane of a board,
and nothing sticks out.

In this exercise, **cut a slot in the ground on the back** of a double-sided copper-clad board and feed it with a microstrip on the top that crosses the slot.
Beyond the slot the line is extended by a quarter wavelength and its end is left open (an open stub). The screen also shows that getting this length wrong
spoils the match.

## Equations checked in this experiment

| Equation | Value |
| --- | --- |
| **Babinet's principle: Z<sub>slot</sub> × Z<sub>dipole</sub> = η<sub>0</sub>² / 4** | η<sub>0</sub> (eta) = 376.7 Ω (the impedance of free space); half-wave dipole 73.1 Ω → **485 Ω** at the middle of a half-wave slot |
| **Resistance at distance d from the end: R(d) = 485 × sin²(π (pi) d / L<sub>s</sub>)** | the slot voltage is largest at the middle and 0 at both ends (shorted). With L<sub>s</sub> = 46 mm and d = 4.5 mm, **44 Ω** |
| **Slot length L<sub>s</sub> ≈ λ<sub>0</sub> (lambda) / (2√ε<sub>s</sub> (ε is epsilon))** | λ<sub>0</sub> = 122.9 mm (2.44 GHz). Only one side of the slot is FR4, so ε<sub>s</sub> ≈ 1.8 (rough guide) → **46 mm** |
| **Stub λ<sub>g</sub>/4 = λ<sub>0</sub> × v<sub>f</sub> / 4** | with the microstrip v<sub>f</sub> = 0.55, **16.8 mm** |

- The middle of the slot, at 485 Ω, is too high, so **feed it near the end (4.5 mm)**. Both the 485 Ω and the sin² equation
  are values for an infinitely wide thin copper sheet and are lower on a board (rough guide). In the end, confirm by measuring
- The quarter-wave open stub makes the slot position look like a **short** at the resonant frequency. The current on the line is largest right above the slot,
  and it excites the slot strongly

## Schematic

The **equivalent circuit** seen from the slot position (near resonance only). Where the microstrip crosses the slot,
the slot is in **series** with the line (because the ground current of the line flows around the slot). The slot itself is
a parallel resonance (L1 ∥ R1 ∥ C1), and the stub T1 follows it.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/circuit/19-slot-antenna.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Slot and stub equivalent (slot in series with line)
parts:
  J1: sma 2,2 mirror CH0
  L1: inductor 5,2 7,2 0.36n
  R1: resistor 5,3.5 7,3.5 44
  C1: capacitor 5,5 7,5 11.8p
  T1: tline 9,2 11,2 50
  G1: ground 2,3
wires:
  - J1.1 -- 4,2
  - 4,2 -- 5,2
  - 4,2 -- 4,5
  - 4,3.5 -- 5,3.5
  - 4,5 -- 5,5
  - 7,2 -- 8,2
  - 8,2 -- 8,5
  - 7,3.5 -- 8,3.5
  - 7,5 -- 8,5
  - 8,2 -- 9,2
  - 11,2 -- 12,2
  - J1.2 -- 2,3
notes:
  - text 12.2,2 left small: open
  - text 10,2.6 small: 16.8 mm
```

</details>

R1 = 44 Ω (the equation above); L1 and C1 are **equivalent-circuit** values chosen for a resonance of 2441.9 MHz and Q = 8.0 (rough guides). The end of T1 is open.
At resonance T1 (λ<sub>g</sub>/4) looks like a short, and only R1 = 44 Ω is left at CH0.

## Wiring diagram

Cut 60 mm × 40 mm out of a 5×7 cm double-sided FR4 board (thickness 1.6 mm). On the **top**, peel off everything except the feed line;
on the **back**, keep the solid copper and cut out only the slot (the dashed frame; the horizontal band with no copper in the view from the back).

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/copper/19-slot-antenna.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
board:
  size: 60x40mm
  ground: back
title: Fig. 2 Slot antenna fed by a microstrip (2.44 GHz)
f: 2.44G
copper:
  F1: line 11.5,40 11.5,3.2 3.06mm
  X1: slot 30,20 46x2mm
parts:
  J1: sma bottom 11.5 CH0
notes:
  - dim 7,24 53,24
  - dim 7,28 11.5,28
  - dim 5,3.2 5,20
  - text 32,16: slot cut in back ground (2 mm wide)
```

</details>

| What | Dimensions and placement |
| --- | --- |
| slot (back) | length 46 mm, width 2 mm. Peel the back copper only in the band 19–21 mm from the top edge and 7–53 mm from the left edge |
| feed line (top) | width 3.06 mm (calculated for 50 Ω). From the SMA at the bottom edge upward, across the slot, ending 16.8 mm beyond the center line of the slot (3.2 mm from the top edge). The end is open (connected to nothing) |
| feed position | the center of the line 4.5 mm from the left end of the slot |
| edge SMA (J1) | 11.5 mm from the left of the bottom edge. The center pin to the line, the shell legs to the solid copper on the back |

- The slot is the band with no copper in the view from the back. Make two cuts with a craft knife and peel off the copper between them.
  To line up the top and the back, measure from the edge of the board, or drill fine holes at both ends of the slot to carry the marks to the back
- The 16.8 mm of the line is measured from the middle of the slot (20 mm from the top edge). If it is too long, it can be cut shorter
- The 4.5 mm dimension line lies over the line (because it measures from the end of the slot to the center of the line)
- Above 1 GHz, the loss of FR4 and the spread of εr matter. This exercise measures and matches the slot length (the resonance) and the stub length, so FR4 is used as it is

## Sweep settings

The instrument is the VNA. The figures of this exercise are drawn with the NanoVNA V2 (a historical model), and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters).
The NanoVNA-H4 goes only up to 1.5 GHz, so it cannot measure this.

| Item | Value |
| --- | --- |
| Range | 2.0 GHz–3.0 GHz |
| Points | 201 (every 5 MHz) |
| Calibration | SOLT (at the SMA at the end of the cable). Then **move the reference plane onto the slot by port extension** (20 mm from the SMA, about 121 ps at a velocity factor of 0.55; 1-10) |
| Display | S11 SWR, Smith chart |

- The slot radiates to both the top and the back (in the two directions perpendicular to the board). Keep objects and hands 20 cm away on both sides of the board
- **Radio waves are emitted**: sweep only while measuring (same as 7-12 and 7-13)

The **screen you should see** with the stub at λ<sub>g</sub>/4 (16.8 mm).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/19-slot-antenna-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 2G-3G 201
title: Fig. 3 Stub 16.8 mm — 44 Ω at 2.44 GHz, SWR 1.14
dut:
  - series L 0.36n rp 44 cp 11.8p
  - line 50 16.8mm vf 0.55
  - open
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

The **screen you should see** when the stub is made 4 mm too long (20.8 mm) (same settings as Fig. 3).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/07-antennas/vna/19-slot-antenna-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 2G-3G 201
title: Fig. 4 Stub 20.8 mm — +j19.5 Ω at 2.44 GHz, SWR 1.54
dut:
  - series L 0.36n rp 44 cp 11.8p
  - line 50 20.8mm vf 0.55
  - open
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

- In Fig. 3 the dip is in the middle of the band (2.44 GHz), and the point on the Smith chart passes a little left of the center (44 Ω)
- In Fig. 4 the stub is longer, so the open stub does not become a short at the resonant frequency, and **an inductive reactance (+j19.5 Ω) remains in series**.
  The trace on the Smith chart is lifted up (to the inductive side), and the dip moves to 2.49 GHz and becomes shallower
- If the stub is too long, cut the end of the line shorter. **1 mm moves the reactance by about 5 Ω** (near 2.44 GHz, rough guide)

## Values to check

Calculated values (equivalent circuit; R, L and C are rough guides, the stub is a lossless 50 Ω line).

| Stub | 2402 MHz | 2440 MHz | 2480 MHz | Width with SWR 2 or less |
| --- | --- | --- | --- | --- |
| 16.8 mm (Fig. 3) | 41.2 + j9.2 Ω, SWR 1.32 | 44.0 + j0.1 Ω, SWR 1.14 | 41.5 − j9.4 Ω, SWR 1.32 | 2334–2552 MHz (218 MHz, 8.9 %) |
| 20.8 mm (Fig. 4) | 41.2 + j28.1 Ω, SWR 1.89 | 44.0 + j19.5 Ω, SWR 1.54 | 41.5 + j10.6 Ω, SWR 1.35 | 2392–2578 MHz |

- The bandwidth of the slot (8.9 %) is wider than the inverted-F of 7-14 (6 %) and much wider than the patch of 7-15 (2.5 %).
  The wide opening uses a large current in the ground plane, so Q is low (rough guide)
- Even with the stub 4 mm wrong, the SWR does not exceed 2. But the lower edge of the band (2402 MHz) approaches SWR 1.9.
  An error in the slot length (a shift of resonance) and an error in the stub can be told apart on the Smith chart: a shift of resonance **moves the point around the circle**,
  while a stub error **shifts the whole trace up or down** (a series reactance is added)

## Verification with LTspice

`sim/19-slot-antenna.cir` runs the `dut:` model of the figure (an L ∥ R ∥ C in series and a stub with an open end) through an LTspice AC analysis
(a 50 Ω source; the stub is a lossless T element with Td = l / (0.55 × 299792458); the series resistance of the inductor is fixed at 1 µΩ).
`.meas` reads |Γ (gamma)| = |2·V − 1| and Z = 50·V / (1 − V) from the voltage at CH0. This compares ideal models with each other and is not a measurement.
Babinet's 485 Ω, the 44 Ω near the end and the slot and stub lengths come from arithmetic (Python). LTspice cannot calculate the electromagnetic field of the slot.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 2402 MHz | SWR | 1.32 | 1.322 | Agrees |
| Fig. 3 | 2440 MHz | SWR / R | 1.14 / 44.0 Ω | 1.137 / 43.99 Ω | Agrees |
| Fig. 3 | 2480 MHz | SWR | 1.32 | 1.320 | Agrees |
| Fig. 4 | 2402 MHz | SWR | 1.89 | 1.894 | Agrees |
| Fig. 4 | 2440 MHz | SWR / \|X\| | 1.54 / 19.5 Ω | 1.541 / 19.55 Ω | Agrees |
| Fig. 4 | 2480 MHz | SWR | 1.35 | 1.347 | Agrees |

</details>

LTspice's `.meas` dropped the sign of the imaginary part (only the magnitude is returned), so X was compared by magnitude. The sign (inductive) comes from the stub equation
−jZ<sub>0</sub> cot βl (β is beta; positive when βl exceeds 90°).

## Sources

Original work. The relation between the slot and the dipole (Z<sub>slot</sub> Z<sub>dipole</sub> = η<sub>0</sub>² / 4) follows
[Babinet's principle (Wikipedia)](https://en.wikipedia.org/wiki/Babinet%27s_principle) and
[Slot antenna (Wikipedia)](https://en.wikipedia.org/wiki/Slot_antenna). The Z<sub>0</sub> and velocity factor of the microstrip are the same as in 9-3.

See also: [Slot antenna (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E3%82%B9%E3%83%AD%E3%83%83%E3%83%88%E3%82%A2%E3%83%B3%E3%83%86%E3%83%8A), [Microstrip (Wikipedia)](https://en.wikipedia.org/wiki/Microstrip)
