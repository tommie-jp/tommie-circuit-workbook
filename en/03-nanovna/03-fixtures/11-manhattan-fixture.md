---
book: nanovna
chapter: 3
id: 3-11
title: A Fixture Built Directly on Copper-Clad Board (Manhattan Style)
tier: 200
source: 自作
board: CB
device: H4
ja: e1dca7408a221c7588224344828021d031b2a161
---

# 3-11 A Fixture Built Directly on Copper-Clad Board (Manhattan Style)

The shunt fixture of 3-2 took the GND side of the part back to the shell of the SMA through a wire. That wire is several cm long,
becomes an inductance and throws off the value of the part above 100 MHz (3-6).
**Manhattan style** keeps all the copper of a single-sided copper-clad board (a board with copper over its whole face, sold in shops as a "blank PCB") as a GND plane, and cuts free only
small islands where the signal passes. The GND side of the part is **soldered directly to the plane right next to the island**, so
the return path almost disappears. Put the same 51 Ω in shunt and compare with a perfboard fixture of the 3-2 type.

A copper-clad board is chosen instead of a perfboard because at 300 MHz the few nH of the return path matter
(a perfboard fixture is good to about 300 MHz as a rough guide, 3-6). The frequency goes up to 500 MHz, the range of the NanoVNA-H4,
and only the NanoVNA output (0 dBm or less) passes, so it stays within the range of the copper-clad board (1 GHz, 100 mW or less).

## Schematic

The equivalent circuit with 51 Ω in shunt on the Manhattan fixture. L1 and L2 are the wires (5 mm) bridging from the SMA islands to the middle
island; Le is the inductance of the 1608 chip resistor and the solder. The values are estimates (rough guide).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/circuit/11-manhattan-fixture.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Manhattan shunt fixture (equivalent circuit)
parts:
  J1: sma 1,2 mirror CH0
  L1: inductor 3,2 5,2 3n
  R1: resistor 6,3 6,4 51
  Le: inductor 6,4 6,5 1n
  L2: inductor 7,2 9,2 3n
  J2: sma 11,2 CH1
  G1: ground 1,3
  G2: ground 6,6
  G3: ground 11,3
wires:
  - J1.1 -- 3,2
  - 5,2 -- 6,2 -- 7,2
  - 6,2 -- 6,3
  - 6,5 -- 6,6
  - 9,2 -- J2.1
  - J1.2 -- 1,3
  - J2.2 -- 11,3
```

</details>

- R1 is the part being measured (DUT). Its path to GND is only the 1 nH of Le and goes through no other wire
- With the same 51 Ω (a leaded part) in the perfboard fixture of 3-2, L1 and L2 become 26 nH each
  (half of the 52 nH full-width wire of 3-6), and Le becomes 15 nH (from h7 around the GND wire to the shell of the SMA,
  about 2.3 cm, 16 nH by the empirical formula of 8-3; a rough guide). Fig. 4 is drawn with these values

## Parts

| Part | Value / type | Note |
| --- | --- | --- |
| Copper-clad board | Single-sided FR4, 1.6 mm thick. Cut 40 mm × 30 mm out of a 5×7 cm board | Keep all the copper on the front as the GND plane |
| J1, J2 | Edge SMA (female) | Center pin on islands S1 and S2, the arms of the shell to the GND plane on the front |
| R1 | 51 Ω, 1608 chip resistor | Placed across the lower edge of island P1 and the GND plane |
| Jumper | Tinned wire 0.5 mm, about 5 mm | Bridges S1–P1 and P1–S2 |

## Copper-clad board dimension drawing

The front is the GND plane (`ground: front`). The groove around each island is 0.5 mm.

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/copper/11-manhattan-fixture.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
board:
  size: 40x30mm
  ground: front
  cut: 0.5mm
title: Fig. 2 Manhattan shunt fixture (40 mm × 30 mm)
copper:
  S1: pad 3,15 6x3mm
  P1: pad 20,15 4x4mm
  S2: pad 37,15 6x3mm
parts:
  J1: sma left 15 CH0
  J2: sma right 15 CH1
  R1: resistor/1608 20,17.25 r90 51
wires:
  - S1 -- P1
  - P1 -- S2
notes:
  - dim 0,26 20,26
  - text 14,21: R1 from P1 to GND plane
```

</details>

| What | Size / placement |
| --- | --- |
| Islands S1, S2 | 6 mm × 3 mm. Touching the left and right edges; the SMA center pin sits on them |
| Island P1 | 4 mm × 4 mm. Center 20 mm from the left edge (dimension line), 15 mm from the top edge (the same height as S1 and S2) |
| Groove | 0.5 mm around each island. Score two lines with a cutter and peel off the copper between them |
| R1 | Across the groove below P1, one end soldered to P1 and the other to the GND plane |

- One island is needed per node of the schematic (3: the CH0 entrance, the middle and the CH1 exit). The GND node is not an island
- After making the islands, check with a multimeter that there is no continuity between the islands and the GND plane. Leftover copper makes a short
- Bridge the islands with jumpers. The wire length becomes L1 and L2, so place the islands close together and bridge them short
- The islands in the figure are at least 3 mm wide and can be cut by hand. The current is only the NanoVNA output, small enough for the width

## Sweep settings

The instrument is a VNA. The figures of this exercise are drawn for the NanoVNA-H4; the standard LiteVNA64 measures it by the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–500 MHz |
| Points | 101 |
| Calibration | SOLT. Open / Short / Load / Thru at the end of the cables (just before they plug into the SMA of the fixture) |
| Display | S21 and S11 Log Mag |

The screen you should see with **51 Ω on the Manhattan fixture** (the equivalent circuit of Fig. 1).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/11-manhattan-fixture-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-500M 101
title: Fig. 3 Manhattan — 300 MHz S21 −3.53 dB, S11 −9.33 dB
dut:
  - series L 3n
  - shunt R 51 esl 1n
  - series L 3n
traces:
  - S21 logmag 2dB
  - S11 logmag 2dB
markers:
  - 30M
  - 100M
  - 300M
```

</details>

The screen you should see with **51 Ω on a perfboard fixture of the 3-2 type** (the same settings).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/03-fixtures/vna/11-manhattan-fixture-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-500M 101
title: Fig. 4 Perfboard — 300 MHz S21 −6.93 dB, S11 −3.01 dB
dut:
  - series L 26n
  - shunt R 51 esl 15n
  - series L 26n
traces:
  - S21 logmag 2dB
  - S11 logmag 2dB
markers:
  - 30M
  - 100M
  - 300M
```

</details>

- The ideal with 51 Ω in shunt is flat at S21 −3.47 dB and S11 −9.66 dB (seen from CH0, 51 Ω ∥ 50 Ω = 25.2 Ω)
- In Fig. 3, even at 300 MHz S21 stays within 0.1 dB of the ideal and S11 moves only 0.3 dB. Fig. 4 starts to depart at 100 MHz, and at 300 MHz S21
  drops 3.5 dB and S11 rises 6.6 dB. Almost all of the difference comes from the 52 nH of the through path and the 15 nH of the return path

## Values to check

Calculated values (the equivalent circuits of Fig. 1 and Fig. 4, CH1 terminated in 50 Ω). The ideal is the value of the 51 Ω alone.

| Frequency | Ideal S21 / S11 | Manhattan S21 / S11 | Perfboard S21 / S11 |
| --- | --- | --- | --- |
| 30 MHz | −3.47 dB / −9.66 dB | −3.47 dB / −9.65 dB | −3.51 dB / −9.38 dB |
| 100 MHz | Same | −3.47 dB / −9.62 dB | −3.99 dB / −7.41 dB |
| 300 MHz | Same | −3.53 dB / −9.33 dB | −6.93 dB / −3.01 dB |

- **The difference in S11 is large**. In the perfboard fixture at 300 MHz, 6.6 dB of the reflection is due to the fixture. When S11 (Smith), from which the part's
  value is read, is off by this much, 51 Ω looks like 26.0 Ω + j67.9 Ω (including the 50 Ω in parallel)
- The Manhattan fixture gives 25.3 Ω + j7.6 Ω at 300 MHz. The remaining +j7.6 Ω comes from the 1 nH and the 3 nH,
  small enough to subtract with port extension (3-7) or de-embedding (3-8)
- Lengthening the jumpers between the islands from 5 mm to 10 mm raises L1 and L2 to about 7 nH (empirical formula).
  Keep the jumpers short and place the islands close together

## Verification with LTspice

In `sim/11-manhattan-fixture.cir`, the `dut:` models of the figures were run through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination. The default series resistance LTspice gives an inductor is fixed at 1 µΩ). This compares ideal models with each other and is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 (Manhattan) | 30 MHz | S21 / S11 | −3.47 dB / −9.65 dB | −3.47 dB / −9.65 dB | Agrees |
| Fig. 3 | 300 MHz | S21 / S11 | −3.53 dB / −9.33 dB | −3.53 dB / −9.33 dB | Agrees |
| Fig. 4 (perfboard) | 100 MHz | S21 / S11 | −3.99 dB / −7.41 dB | −3.99 dB / −7.41 dB | Agrees |
| Fig. 4 | 300 MHz | S21 / S11 | −6.93 dB / −3.01 dB | −6.93 dB / −3.01 dB | Agrees |
| Fig. 3 / Fig. 4 | 300 MHz | R + jX | 25.3 Ω + j7.6 Ω / 26.0 Ω + j67.9 Ω | 25.28 Ω + j7.56 Ω / 25.97 Ω + j67.88 Ω | Agrees |

</details>

The jumper estimates were checked by arithmetic. Putting l = 5 mm and d = 0.5 mm into the empirical formula for a straight wire, L (nH) ≈ 0.2 l {ln(2l/d) − 0.75},
gives 2.9 nH, and l = 10 mm gives 6.9 nH. The 23 mm perfboard return path with d = 0.64 mm gives 16.1 nH.

## Sources

Original work. The way of making the islands and the idea behind it follow Chuck Adams (K7QO), [Manhattan Building Techniques](https://www.qrpme.com/docs/K7QO%20Manhattan.pdf).
