---
book: nanovna
chapter: 8
id: 8-6
title: S21 / S11 of an LNA (MMIC)
tier: 100
source: 自作。ERA-3SM+ の特性と推奨回路は Mini-Circuits のデータシート
board: CB
device: H4
ja: 4787e8eb3bbeb967a91b6cf735e4dbe2be9b670b
---

# 8-6 S21 / S11 of an LNA (MMIC)

Measure an **MMIC** (monolithic microwave IC) amplifier. The example is the
**ERA-3SM+** from Mini-Circuits (DC–3 GHz, Darlington connection, **input and output both matched to 50 Ω**).
The input and output of the transistor of 8-4 were far from 50 Ω, but an MMIC has matching and
feedback inside, and the difference is that **it goes straight into the middle of a 50 Ω line**. Measure the gain (S21) and the input reflection (S11)
in the range of the H4 (100 MHz–1.5 GHz).

The frequency is close to GHz, so the fixture is not a perfboard but **a 50 Ω microstrip on a
copper-clad board** (the rough guide for perfboard fixtures is up to about 300 MHz, 3-6).

**Mind the maximum input of CH1** (0-3): the output of the ERA-3SM+ reaches +13.6 dBm in saturation (typical value
of the datasheet). **Always put a 20 dB fixed SMA attenuator on the output**
(at most about −6 dBm then reaches CH1).

## Equations checked in this experiment

Read the typical values of the datasheet (Id = 35–40 mA).

| Frequency | Gain (S21) | Input return loss (−S11) | Output return loss (−S22) |
| --- | --- | --- | --- |
| 100 MHz | 23.4 dB | 30 dB | 21 dB |
| 1 GHz | 21 dB | 19 dB | 17 dB |

**Bias**: the output pin of the MMIC (pin 3) is the exit of the signal and also the entrance of the power supply.
From 5 V, the resistor Rbias sets the current, which goes into pin 3 through an RFC (a coil that blocks RF).

**Rbias = (Vcc − Vd) / Id = (5 − 3.2) / 35 mA = 51.4 Ω → 51 Ω from E24**
(Id = 35.3 mA; Rbias dissipates 64 mW, within half of 1/4 W).
The recommended table of the datasheet starts at Vcc 7 V. At 5 V, Rbias is small, and
**Rbias alone eats into the 50 Ω of the output** (51 Ω goes in parallel with the output and the gain drops a lot).
That is why **an RFC is needed**. The RFC is 1 µH and 100 nH in series. The 1 µH takes care of the low frequencies
(630 Ω at 100 MHz) and the 100 nH of those above the self-resonance of the 1 µH (put the 100 nH on the MMIC side).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/circuit/06-mmic-lna.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 One ERA-3SM+ stage (5 V, Rbias 51 Ω + RFC)
parts:
  BAT: battery 1,1 1,7 5 l=$\mathrm{BAT}$
  J1: sma 3,5 mirror CH0
  C1: capacitor 4,5 5,5 1n
  U1:
    type: ic3
    at: 7,5
    label: ERA-3SM+
    pins: [IN, GND, OUT]
  Rb: resistor 10,1 10,2 51
  L2: inductor 10,2 10,3 1u
  L1: inductor 10,3 10,4 100n
  Cbp: capacitor 12,2 12,3 10n
  C2: capacitor 11,5 12,5 1n
  J2: sma 14,5 CH1
  GBAT: ground 1,7
  GJ1: ground 3,6
  GU1: ground 7,6
  GCbp: ground 12,3
  GJ2: ground 14,6
wires:
  - 1,1 -- 10,1
  - J1.1 -- 4,5
  - J1.2 -- 3,6
  - 5,5 |- U1.IN
  - U1.GND |- 7,6
  - U1.OUT -| 10,5
  - 10,5 -- 10,4
  - 10,5 -- 11,5
  - 10,2 -- 12,2
  - 12,5 -- 14,5 -- J2.1
  - J2.2 -- 14,6
```

</details>

- The pins of U1 are 1 = IN, 2 and 4 = GND (drawn as one in the figure), 3 = OUT and the power supply.
  **Take the GND pins to the ground plane on the back by the shortest path through vias**. Inductance here
  upsets the feedback of the MMIC and spoils the flatness of the gain
- C1 and C2 (1 nF) block DC. They are a small 1.6 Ω at 100 MHz
- Cbp (10 nF) takes the point between Rbias and the RFC to GND at AC
- Fit a **20 dB fixed SMA attenuator** on J2 and connect the CH1 cable after it

## Wiring diagram

The board is double-sided copper-clad FR4 (1.6 mm thick, relative permittivity assumed to be 4.4) and fits on a 5×7 cm copper-clad board. The whole back is GND.
Connect the CH0 cable to J1 and the CH1 cable to J2 through the 20 dB attenuator. Take the 5 V supply from a USB adapter or similar.

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/copper/06-mmic-lna.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
title: Fig. 2 ERA-3SM+ on copper-clad board
f: 1G
sheets:
  - name: fixture
    board:
      size: 70x50mm
      ground: back
    copper:
      Lin: line 0,36 27,36 3.06mm
      Lout: line 41,36 70,36 3.06mm
      G1: pad 34,28 4x4mm
      VG1a: via 33,28
      VG1b: via 35,28
      G2: pad 34,44 4x4mm
      VG2a: via 33,44
      VG2b: via 35,44
      N1: pad 46,26 4x4mm
      N2: pad 56,26 4x4mm
      VCC: pad 66,26 4x4mm
      GCb: pad 56,14 4x4mm
      VCb: via 56,14
    parts:
      J1: sma left 36 CH0
      J2: sma right 36 CH1
      C1: capacitor/1608 12,36 1n
      C2: capacitor/1608 60,36 1n
      U1: mmic 27,36 G1 41,36 G2 ERA-3SM+
      L1: inductor 46,36 N1 100n
      L2: inductor N1 N2 1u
      Cbp: capacitor N2 GCb 10n
      Rb: resistor N2 VCC 51
      BAT:
        type: device
        at: 62,-9
        label: 5 V
        pins: ["-", "+"]
    wires:
      - BAT.+ -- VCC red
      - BAT.- -- GCb black
  - name: thru
    board:
      size: 56x20mm
      ground: back
    copper:
      L3: line 0,10 56,10 3.06mm
    parts:
      J3: sma left 10 CH0
      J4: sma right 10 CH1
```

</details>

| What | Dimensions and placement |
| --- | --- |
| 50 Ω line | **3.06 mm wide** (calculated value 50.0 Ω, effective relative permittivity 3.3; the values of the line labels in the figure). It runs left to right, 36 mm below the top edge of the copper-clad board (below the middle, because the power supply islands are above it) |
| Edge-mount SMA (J1, J2) | One each on the left and right edges. Solder the center pin to the end of the line, and the shell pins to the ground plane on the back at the edge (there is no GND copper at the front edge) |
| U1 (ERA-3SM+) | In the middle of the line. Cut the line between pin 1 (IN) and pin 3 (OUT) |
| GND of U1 (pins 2 and 4) | GND islands (4 mm × 4 mm) above and below the line. **Two 0.8 mm holes per island, with a wire through each to the ground plane on the back** (in place of vias) |
| C1, C2 (1 nF, 1608) | Cut 1 mm out of the line and place them across the gap |
| L1 (100 nH), L2 (1 µH) | Straight up at a right angle from the line on the OUT side. The 100 nH goes on the side near the line |
| Cbp, Rbias | On the island after L2 (N2). Cbp goes to a GND island (through a hole to the ground plane on the back), Rbias (1/4 W axial) to the 5 V island |
| Thru (Fig. 2 (sheet 2)) | Cut **56 mm × 20 mm** from the same double-sided FR4 as the fixture and run one line 3.06 mm wide. The length of 56 mm is the sum of Lin (27 mm) and Lout (29 mm) of the fixture. The edge-mount SMA connectors (J3, J4) are fitted in the same way as J1 and J2 |

- The current in the copper-clad board is Id = 35 mA, small enough for a line 3 mm wide (the rough guide for a copper-clad board in this book is 500 mA or less)
- The 50 Ω width was calculated with Hammerstad's approximations. A different board thickness or relative permittivity changes the width
  (3-13 and 5-15 check it by measurement)
- **Check the fixture alone first**: before mounting U1, C1 and C2, measure the S21 and S11 of the line before it is cut (the thru).
  If S11 is −20 dB or less at 1.5 GHz, the fixture is usable (the same idea as 3-6)
- **The fixture and the thru are in one figure because they are cut from the same substrate with the same line width**. The lines on both sides of U1
  add up to the length of the thru line, so with the S21 of the thru as the reference, the loss and delay of the fixture's lines
  can be subtracted to read the S21 of U1 alone. After U1 is mounted, the thru can still be used to check the fixture

## Sweep settings

The instrument is a VNA. The figures in this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S-parameters. The 5 V supply is a USB adapter).

| Item | Value |
| --- | --- |
| Range | 100 MHz–1.5 GHz |
| Points | 141 |
| Calibration | SOLT, at the end of the CH0 cable and **at the end on the CH1 side with the 20 dB attenuator fitted** (the attenuator is included in the calibration) |
| Display | Fig. 3 is the Log Mag of S21, Fig. 4 the Log Mag and Smith of S11 |

When the attenuator is **included** in the calibration, the S21 on the screen is the gain of the MMIC itself (such as +21 dB).
When it is **not included** (calibrate at the end of the cable, then fit it), the screen shows the gain − 20 dB.
Write in your table which way you calibrated.

The model of this fence cannot draw a screen with gain, so
**the reference of the attenuator alone** (−20 dB when not included in the calibration) is shown first (the same way as 8-1).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/vna/06-mmic-lna-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 100M-1.5G 141
title: Fig. 3 S21 of the 20 dB attenuator alone (reference)
dut:
  - series R 40.9
  - shunt R 10.1
  - series R 40.9
traces:
  - S21 logmag
markers:
  - 100M
  - 1G
  - 1.5G
notes:
  - text 150M -40dB: with MMIC +3.4 dB (100 MHz), +1.0 dB (1 GHz) (calc.)
```

</details>

The input reflection (S11) is a passive screen, so it can be drawn. It is drawn with **an equivalent circuit that matches only the magnitude**
of the datasheet's input return loss (30 dB at 100 MHz, 19 dB at 1 GHz):
50 Ω with 3 Ω and 1.8 nH in series. The phase is not matched.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/vna/06-mmic-lna-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 100M-1.5G 141
title: Fig. 4 MMIC input S11 — −30 dB up to −16 dB (equiv.)
dut:
  - series R 3 esl 1.8n
  - shunt R 50
  - open
traces:
  - S11 logmag
  - S11 smith
markers:
  - 100M
  - 1G
  - 1.5G
```

</details>

- S11 is below −15 dB at every frequency (SWR 1.4 or less). On the Smith chart it stays **very close to the center**.
  Compare it with the transistors of 8-2 and 8-4 (near the rim) to see what being matched means
- As the frequency rises, the inductance of the pins and the internal wiring moves it little by little upward (inductive)

## Values to check

The S21 on the screen when the attenuator is **not included in the calibration** (= gain − 20 dB) is listed too.
The gain and S11 are typical values of the datasheet; the attenuator is an ideal 20.0 dB (calculated value).

| Frequency | S21 of the MMIC | S21 on the screen (not in the calibration) | S11 (equivalent circuit) |
| --- | --- | --- | --- |
| 100 MHz | +23.4 dB | +3.4 dB | −30.1 dB |
| 1 GHz | +21 dB | +1.0 dB | −18.9 dB |
| 1.5 GHz | about +19.9 dB (on a straight line from 21 and 18.7 dB at 1 GHz and 2 GHz) | about −0.1 dB | −15.7 dB |

| Bias | Value |
| --- | --- |
| Vd (voltage at pin 3 of U1) | 3.2 V (typical value, 3.0–3.4 V) |
| Id | 35 mA (read the 1.8 V across Rbias with a multimeter) |

- **S21 drops by only about 3 dB up to 1.5 GHz**. Compared with the transistor of 8-4 (which drops 20 dB per decade),
  being flat over a wide bandwidth is the feature of an MMIC
- If the gain drops below 100 MHz, C1 and C2 or the RFC are too small. If it ripples at the upper end, suspect the vias of the GND pins
  or the self-resonance of the RFC
- The H4 uses harmonics above 300 MHz, so the readings scatter more from 900 MHz to 1.5 GHz
  (9-4). Overlay several sweeps and average them

## Verification with LTspice

`sim/06-mmic-lna.cir` runs the `dut:` models of the figures through an LTspice AC analysis (50 Ω source and 50 Ω termination. The default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other. It is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 100 MHz | S21 | −20.00 dB | −20.00 dB | Agrees |
| Fig. 3 | 1 GHz | S21 | −20.00 dB | −20.00 dB | Agrees |
| Fig. 3 | 1.5 GHz | S21 | −20.00 dB | −20.00 dB | Agrees |
| Fig. 4 | 100 MHz | S11 | −30.14 dB | −30.14 dB | Agrees |
| Fig. 4 | 1 GHz | S11 | −18.94 dB | −18.94 dB | Agrees |
| Fig. 4 | 1.5 GHz | S11 | −15.65 dB | −15.65 dB | Agrees |

</details>

All 6 points agree with the figure readings.

## Sources

- [Mini-Circuits, ERA-3SM+ datasheet (Rev. R)](https://www.minicircuits.com/pdfs/ERA-3SM+.pdf): gain, return loss, Vd, recommended current, maximum ratings, recommended circuit
- The width of the [microstrip (Wikipedia)](https://en.wikipedia.org/wiki/Microstrip) was calculated with Hammerstad's approximations
