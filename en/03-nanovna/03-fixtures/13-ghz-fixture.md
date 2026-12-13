---
book: nanovna
chapter: 3
id: 3-13
title: GHz Fixture — Edge SMA + Short Microstrip
tier: 200
source: 自作
board: CB
device: V2
ja: f527a1688c83febd3c386c7ab720a9700608acaa
---

# 3-13 GHz Fixture — Edge SMA + Short Microstrip

The microstrip cut to the 50 Ω width in 3-12 does not reflect by itself. At GHz,
the source of reflection moves to **the root of the edge SMA**. The center pin of the SMA is narrower than the line, and the shape changes at the dielectric under the pin and
at the edge of the board, so a small capacitance appears there. In this exercise that capacitance is estimated at 0.3 pF
(rough guide), and you check up to 3 GHz on the NanoVNA V2 that **a shorter line keeps the reflections of the two roots from adding up**.

The usable range of a copper-clad board is up to 1 GHz as a rough guide, and 3 GHz is outside it. In this exercise the line is cut down to 12 mm,
so the loss of FR4 stays under 0.1 dB even at 3 GHz (rough guide), and the spread of the relative permittivity εr (epsilon r)
only turns the phase a little on a 12 mm line. So FR4 is used as it is.
Only the NanoVNA output (0 dBm or less) passes.

## Schematic

The equivalent circuit at GHz. C1 and C2 are the capacitances at the roots of the SMAs; TL1 is the 12 mm 50 Ω line.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/circuit/13-ghz-fixture.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 GHz fixture equivalent (root C + short line)
parts:
  J1: sma 1,2 mirror CH0
  C1: capacitor 3,2 3,4 0.3p
  TL1: tline 5,2 9,2 50 l=$\mathrm{12mm}$
  C2: capacitor 11,2 11,4 0.3p
  J2: sma 13,2 CH1
  G1: ground 1,3
  G2: ground 3,4
  G3: ground 11,4
  G4: ground 13,3
wires:
  - J1.1 -- 3,2 -- 5,2
  - 9,2 -- 11,2 -- J2.1
  - J1.2 -- 1,3
  - J2.2 -- 13,3
```

</details>

- C1 and C2 are not parts but the capacitance of the joint between the SMA center pin and the line (equivalent circuit). 0.3 pF is an estimate;
  on the real board it changes with the type of SMA and how the solder is applied. At 3 GHz it is a shunt of 177 Ω
- With only one root, S11 at 3 GHz is −17.1 dB. The reflections of the two roots add up delayed by the length of the line,
  and depending on the length they reinforce or cancel each other

## Parts

| Part | Value / type | Note |
| --- | --- | --- |
| Copper-clad board | Double-sided FR4, 1.6 mm thick, εr 4.4 (assumption). Cut 12 mm × 16 mm out of a 5×7 cm board | The back is unbroken copper |
| J1, J2 | Edge SMA (female), for 1.6 mm boards | Lay the center pin on the end of the line, and clamp the board from above and below with the arms of the shell |

## Copper-clad board dimension drawing

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/copper/13-ghz-fixture.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
board:
  size: 12x16mm
  ground: back
title: Fig. 2 GHz fixture (12 mm line)
f: 3G
copper:
  L1: line 0,8 12,8 3.06mm
parts:
  J1: sma left 8 CH0
  J2: sma right 8 CH1
```

</details>

| What | Size / placement |
| --- | --- |
| Line L1 | 3.06 mm wide, 12 mm long (the 50 Ω width calculated in 3-12; 79° at 3 GHz) |
| Board edge | File off about 0.5 mm of the copper at the edge, so that the line on the front and the plane on the back do not touch at the edge |
| J1, J2 | Lay the center pin only 1–2 mm onto the end of the line, with no pin tip left over. Solder the arms of the shell on both top and bottom |

- Cutting 1 mm out of the middle of the line makes a fixture where a 1608 chip part bridges it in series (as in 3-12).
  The port extension that moves the reference plane to the middle is 36.5 ps for 6 mm on each side (velocity factor 0.548)
- Unless both the upper and lower arms are attached to the back plane and the front edge, the current on the shell goes around and a dip appears in S21 at GHz
  (rough guide). Flow solder on both faces

**Compensating the root (optional)**: Making the line a little narrower at the root lets the inductance of the narrow part cancel the capacitance of the root.
What it takes to cancel is L = C × Z0² = 0.3 pF × 50² = 0.75 nH. A line 1.0 mm wide (87.5 Ω) gives about this value
at 1.5 mm long (calculated value; a rough guide ignoring the capacitance of the narrow line itself). The width drops below 3 mm
for the compensation; this is written as an exception to the rule for line width (3 mm or more).

## Sweep settings

The instrument is a VNA. This exercise looks above 1.5 GHz, so its figures are drawn for the NanoVNA V2 (a historical model); the standard LiteVNA64 measures it by the same procedure (the H4 goes up to 1.5 GHz). The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 100 MHz–3 GHz |
| Points | 301 |
| Calibration | SOLT, at the end of the cables (the limits of the supplied kit at GHz are in 9-2) |
| Display | S11 Log Mag and Smith chart |

The screen you should see with **the 12 mm line** (Fig. 2).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/13-ghz-fixture-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 100M-3G 301
title: Fig. 3 12 mm line — one S11 peak, −19.6 dB at 1.7 GHz
dut:
  - shunt C 0.3p
  - line 50 12mm vf 0.548
  - shunt C 0.3p
traces:
  - S11 logmag
  - S11 smith
markers:
  - 1G
  - 1.7G
  - 3G
```

</details>

The screen you should see **with the same roots and the 50 mm line of 3-12**. The settings are the same as Fig. 3.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/13-ghz-fixture-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 100M-3G 301
title: Fig. 4 50 mm line — reflections stack, −11.9 dB at 3 GHz
dut:
  - shunt C 0.3p
  - line 50 50mm vf 0.548
  - shunt C 0.3p
traces:
  - S11 logmag
  - S11 smith
markers:
  - 1G
  - 1.7G
  - 3G
```

</details>

- The S11 of Fig. 4 has dips at 0.80 GHz and 2.41 GHz and ripples about every 1.6 GHz (the reciprocal of the round trip between the two roots,
  50 mm × 2 ÷ (0.548 c) = 0.61 ns). The reflection of the root capacitance grows with frequency, so
  the peaks are higher at higher frequency. In Fig. 3 the line is short and the period of the ripple is a long 6.8 GHz, so only one peak comes before 3 GHz
- On the Smith chart, the point of Fig. 4 goes around the center many times, while the point of Fig. 3 draws only one small loop

## Values to check

Calculated values (root capacitance 0.3 pF, lossless line, CH1 terminated in 50 Ω).

| Frequency | One root only S11 | 12 mm line S11 | 50 mm line S11 | 12 mm + 0.75 nH compensation S11 |
| --- | --- | --- | --- | --- |
| 1 GHz | −26.5 dB | −21.7 dB | −28.9 dB | −46.6 dB |
| 1.7 GHz | — | −19.6 dB (peak) | −16.1 dB | −33.7 dB |
| 3 GHz | −17.1 dB | −36.3 dB | −11.9 dB | −22.0 dB |

- **With a short line, the worst S11 over 0–3 GHz stays at −19.6 dB**. The 50 mm line gets as bad as −11.9 dB at 3 GHz.
  This is why the line of a GHz fixture is kept as short as possible
- The low value of the 12 mm line at 3 GHz is on the way to the dip where the reflections of the two roots cancel (a little above 3 GHz); it moves if the root capacitance or εr
  changes. Do not read the depth of the dip as the quality of the fixture
- Compensation improves it by 14 dB at 1.7 GHz. Adjust it by trimming the compensation length while watching S11, up to the frequency
  where you want to keep it below −20 dB
- S21 does not drop even 0.3 dB up to 3 GHz (values without loss). Judge a GHz fixture by S11

## Verification with LTspice

In `sim/13-ghz-fixture.cir`, the `dut:` models of the figures were run through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. The line is a lossless T element, and the series resistance of the inductor is 1 µΩ). This compares ideal models with each other and is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 (12 mm) | 1 GHz / 1.7 GHz / 3 GHz | S11 | −21.7 / −19.6 / −36.3 dB | −21.70 / −19.64 / −36.32 dB | Agrees |
| Fig. 4 (50 mm) | 1 GHz / 1.7 GHz / 3 GHz | S11 | −28.9 / −16.1 / −11.9 dB | −28.94 / −16.14 / −11.91 dB | Agrees |
| Fig. 4 | 3 GHz | S21 | −0.29 dB | −0.289 dB | Agrees |
| With compensation | 1 GHz / 1.7 GHz / 3 GHz | S11 | −46.6 / −33.7 / −22.0 dB | −46.62 / −33.66 / −22.00 dB | Agrees |
| One root | 3 GHz | S11 | −17.1 dB | −17.08 dB | Agrees |

</details>

The compensation length was checked by arithmetic. L = 0.3 pF × 50² = 0.75 nH. By the Hammerstad-Jensen formula a 1.0 mm wide line has
Z0 87.5 Ω and εeff 3.08, and L = Z0 × l × √εeff / c gives l = 1.46 mm.

## Sources

Original work. The idea of compensating the root of an edge SMA with a narrow line comes from the treatment of discontinuities in [Microstrip (Wikipedia)](https://en.wikipedia.org/wiki/Microstrip) and from the low-pass section of a transmission line (a pair of L and C with Z0 = √(L / C)).
