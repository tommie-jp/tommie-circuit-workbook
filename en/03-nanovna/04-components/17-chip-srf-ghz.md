---
book: nanovna
chapter: 4
id: 4-17
title: SRF of chip parts (0603 / 0805) in the GHz range
tier: 200
source: 自作
board: CB
device: V2
ja: da1634964a896a2083d9d16e036858453f6b7949
---

# 4-17 SRF of chip parts (0603 / 0805) in the GHz range

In 4-2 the self-resonant frequency (SRF) of a leaded 0.1 µF capacitor was at 11 MHz.
A chip capacitor without leads has a much smaller ESL (equivalent series inductance), and for 10 pF the SRF comes in the GHz range.
Here the same 10 pF C0G in two sizes, **0603 (1608 in metric, 1.6 mm × 0.8 mm)** and
**0805 (2012, 2.0 mm × 1.25 mm)**, is mounted in **shunt** (from the line to GND) on a microstrip on a copper-clad board,
and the V2 sweeps up to 3 GHz to compare the SRFs.

In the GHz range, **the path that takes the part to GND (pad and via)** matters as much as the ESL of the part itself.
The conclusion of this exercise is that "the mounting moves the SRF more than the size does".

## Equations checked in this experiment

Write the Z (impedance) of the part's branch (C, ESR and ESL in series) as Z = ESR + j(ωL − 1/(ωC)), where ω (omega) is 2πf (π, pi).
When Z goes to GND from the middle of a 50 Ω line,

- S21 = 2Z / (2Z + 50), S11 = −50 / (2Z + 50) (the same equations as the parallel fixture of 3-2)
- SRF = 1 / (2π√(L·C)). At the SRF, Z = ESR and S21 has a dip. The ESR can be read from the depth of the dip
  (if Z is well below 25 Ω, S21 ≈ Z / 25)

**Why measure in shunt**: near the SRF, Z is smaller than 1 Ω. With \|Z\| from S11 (the method of 4-2), values below 1 Ω
lie almost on top of a reflection of 1 and cannot be read, but with shunt S21, 0.2 Ω becomes a dip of −42 dB that reads clearly.

## Schematic

The equivalent circuit of the fixture. L combines the ESL of the part and the inductance of the pad and vias.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/17-chip-srf-ghz.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Chip capacitor in shunt on a microstrip (equivalent)
parts:
  J1: sma 2,2 mirror CH0
  T1: tline 3,2 6,2 50 l=$\mathrm{20mm}$
  T2: tline 6,2 9,2 50 l=$\mathrm{20mm}$
  J2: sma 10,2 CH1
  C1: capacitor 6,2.75 6,3.75 10p
  R1: resistor 6,3.75 6,4.75 0.2 l=$\mathrm{ESR}$
  L1: inductor 6,4.75 6,5.75 0.9n l=$\mathrm{L}$
  G1: ground 2,3
  G2: ground 10,3
  G3: ground 6,6
wires:
  - J1.1 -- 3,2
  - 9,2 -- J2.1
  - 6,2 -- 6,2.75
  - 6,5.75 -- 6,6
  - J1.2 -- 2,3
  - J2.2 -- 10,3
```

</details>

- T1 and T2 are 50 Ω lines and do not change the magnitude of S21 (loss is not modeled). Only the phase turns
- L1 is set to 0.9 nH for 1608 and 1.1 nH for 2012 (table below, rough guides)

## Wiring diagram

Cut 40 mm × 20 mm from a 5×7 cm double-sided copper-clad board. Add one pad in the middle of the same line as the thru of Fig. 2 in 9-3.

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/copper/17-chip-srf-ghz.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
board:
  size: 40x20mm
  ground: back
title: Fig. 2 Shunt chip fixture (swap 1608 and 2012)
f: 1.6G
copper:
  L1: line 0,8 40,8 3.06mm
  P1: pad 20,12 3x3mm
  V1: via 19,12.5
  V2: via 21,12.5
parts:
  J1: sma left 8 CH0
  J2: sma right 8 CH1
  C1: capacitor/1608 20,10 r90 10p
notes:
  - dim 0,17 20,17
  - text 23,15: P1 to the back GND by 2 vias
```

</details>

| What | Dimensions and placement |
| --- | --- |
| Board | double-sided FR4, 1.6 mm thick, 40 mm × 20 mm. The back is solid copper (GND) |
| Line L1 | in the middle of the front, 3.06 mm wide and 40 mm long (calculated value 50 Ω). Remove the surrounding copper on the front |
| Pad P1 | leave a 3 mm × 3 mm pad 1.0 mm from the lower edge of the line. Drill two 0.8 mm holes, pass copper wire through them and solder it to the back GND (vias) |
| C1 | place it across the lower edge of the line and the pad, at right angles to the line (do not cut the line). After measuring the 1608, remove it and mount the 2012 in the same place |
| Edge-mount SMA (J1, J2) | left and right edges. The center pin to the end of the line, the shell legs to the copper plane on the back |

- The inductance of one via, with thickness h = 1.6 mm and hole diameter d = 0.8 mm, is
  0.2·h·(ln(4h/d) + 1) ≈ 1.0 nH (approximate formula, a rough guide). Two side by side give about half, 0.5 nH
- A copper-clad board is used because the GHz range needs a 50 Ω line and GND taken from a plane (a perfboard works up to about 300 MHz, 3-6 and 9-3).
  Above 1 GHz the loss and relative permittivity of FR4 vary, but this exercise reads the **position** of the dip, so tell the line loss apart by comparing with the Thru value of the calibration (5-15)
- Sweep once without C1 and check that the fixture alone is a thru (S21 ≈ 0 dB) (Fig. 4 of 9-3)

## Parts

| Part | Value | Note |
| --- | --- | --- |
| C1 (first) | 10 pF C0G, 1608 (0603) | ESL is 0.4 nH (rough guide) |
| C1 (second) | 10 pF C0G, 2012 (0805) | ESL is 0.6 nH (rough guide) |
| J1, J2 | edge-mount SMA (female) | 2 |
| Board | double-sided FR4 1.6 mm | 40 mm × 20 mm |

The ESL of the parts is not a manufacturer's value but a rough guide estimated from the size. L1 adds the 0.5 nH of the vias:
0.9 nH for 1608 and 1.1 nH for 2012. The ESR is set to 0.2 Ω at GHz (rough guide).

## Sweep settings

The instrument is a VNA. The figures in this exercise are drawn for the NanoVNA V2 (a historical model, up to 3 GHz), and the standard LiteVNA64 measures it with the same procedure (the LiteVNA64 can extend to 6 GHz).
The AD3 and the oscilloscope are not used (this exercise looks at S parameters). The H4 stops at 1.5 GHz and does not reach the SRF.

| Item | Value |
| --- | --- |
| Range | 100 MHz–3 GHz |
| Points | 301 |
| Calibration | SOLT, at the cable ends (just before they plug into the fixture's SMA connectors). The reference plane and the handling of the fixture's line are in 9-2 and 3-13 |
| Display | Log Mag of S21 and S11 (overlaid in one frame) |

The screen you should see for the 1608 10 pF (ideal model).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/17-chip-srf-ghz-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 100M-3G 301
title: Fig. 3 1608, 10 pF (L 0.9 nH) — −42 dB dip at 1.68 GHz
dut:
  - shunt C 10p esr 0.2 esl 0.9n
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 500M
  - 1678M
  - 3G
```

</details>

The screen after swapping to the 2012 10 pF (L 1.1 nH). The settings are the same as Fig. 3.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/17-chip-srf-ghz-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 100M-3G 301
title: Fig. 4 2012, 10 pF (L 1.1 nH) — dip moves to 1.52 GHz
dut:
  - shunt C 10p esr 0.2 esl 1.1n
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 500M
  - 1517M
  - 3G
```

</details>

- Below the dip the part is capacitive: as the frequency rises, Z gets smaller and S21 drops. Above the dip it is inductive:
  Z grows and S21 returns toward 0 dB
- S11 sticks to 0 dB at the dip (almost everything bounces back at GND). The S21 dip is easier to read in both position and depth

## Values to check

Calculated values (model: 10 pF + ESR 0.2 Ω + L).

| Mounting | L | SRF | S21 @ 500 MHz | S21 @ SRF | S21 @ 3 GHz |
| --- | --- | --- | --- | --- | --- |
| 1608, 2 vias (Fig. 3) | 0.9 nH | 1.678 GHz | −2.44 dB | −42.0 dB | −7.54 dB |
| 2012, 2 vias (Fig. 4) | 1.1 nH | 1.517 GHz | −2.53 dB | −42.0 dB | −5.64 dB |
| 1608, 1 via (no figure) | 1.4 nH | 1.345 GHz | −2.66 dB | −42.0 dB | −3.85 dB |

S11 is −3.73 dB at 500 MHz, −0.07 dB at 1.678 GHz and −0.91 dB at 3 GHz in Fig. 3, and −3.63 dB, −0.07 dB and −1.45 dB in Fig. 4 (calculated values).

What it shows:

- **Going from 1608 to 2012 lowers the SRF by about 10 %** (L goes from 0.9 to 1.1 nH).
  **Going from 2 vias to 1 via lowers it by about 20 %** (0.9 to 1.4 nH). The mounting matters more
- **The depth of the dip (−42 dB) does not depend on L**. At the SRF, Z is only the ESR, and the ESR can be worked back from S21 ≈ 2·0.2 / 50.4.
  If the measured dip is shallower, the ESR (and, at GHz, the board loss) is larger
- Above the SRF this capacitor is **an inductor**. If you choose 10 pF for 2.4 GHz bypassing,
  a 1608 taken to GND by 2 vias puts it near the SRF (where Z is small). Change to 100 pF and the SRF drops by a factor of √10 to 0.53 GHz, and Z at 2.4 GHz becomes large (calculated value)
- Work L back from the measured SRF: L = 1 / ((2π·SRF)²·C). Check C by reading 1/(ωC) from S21 at low frequency (100–300 MHz)

## Verification with LTspice

`sim/17-chip-srf-ghz.cir` runs the `dut:` model of each figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination.
The default series resistance LTspice gives an inductor is fixed at 1 µΩ). This compares ideal models with each other. It is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 500 MHz | S21 | −2.44 dB | −2.44 dB | Agrees |
| Fig. 3 | 1.678 GHz | S21 | −42.0 dB | −42.01 dB | Agrees |
| Fig. 3 | 3 GHz | S21 | −7.54 dB | −7.54 dB | Agrees |
| Fig. 4 | 500 MHz | S21 | −2.53 dB | −2.53 dB | Agrees |
| Fig. 4 | 1.517 GHz | S21 | −42.0 dB | −42.01 dB | Agrees |
| Fig. 4 | 3 GHz | S21 | −5.64 dB | −5.64 dB | Agrees |
| 1 via | 1.345 GHz | S21 | −42.0 dB | −42.01 dB | Agrees |

</details>

All 7 points agree. The approximate formula for the via inductance (1.0 nH) was checked by arithmetic (not in LTspice).

## Sources

Original work. The via inductance uses the widely used approximate formula 0.2·h·(ln(4h/d) + 1) nH.

See also: [Equivalent series inductance (Wikipedia)](https://en.wikipedia.org/wiki/Equivalent_series_inductance), [Via (electronics) (Wikipedia)](https://en.wikipedia.org/wiki/Via_(electronics)), [Microstrip (Wikipedia)](https://en.wikipedia.org/wiki/Microstrip)
