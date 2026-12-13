---
book: nanovna
chapter: 4
id: 4-18
title: GHz characteristics of ferrite beads
tier: 200
source: 自作
board: CB
device: V2
ja: 429deb9f82d72e110b09fb83e0e5fffe36c98d5a
---

# 4-18 GHz characteristics of ferrite beads

In 4-5 a leaded ferrite bead was measured up to 900 MHz, and R (the resistive part) and X (the reactance) traded places.
A datasheet usually gives a bead's value at one point, such as "600 Ω at 100 MHz". But when you put in a bead to stop
2.4 GHz noise from Wi-Fi or BLE, **a bead that is large at 100 MHz is not necessarily large at 2.4 GHz**.
Here a 1608 (0603) chip bead is mounted **in series** on a microstrip on a copper-clad board, and the V2 sweeps up to 3 GHz
to compare a general-purpose bead with a bead made for the GHz range.

## Equations checked in this experiment

The bead model is the same as in 4-5: Rdc + (L ∥ R ∥ C). Rdc is the DC resistance, L the inductance of the core, R the core loss, and C the capacitance between the electrodes.

- Peak frequency f0 = 1 / (2π√(L·C)) (π, pi). At f0, \|Z\| = R (its upper limit), and above it C takes over and \|Z\| falls
- With Z in series in a 50 Ω line, S21 = 100 / (100 + Z) and S11 = Z / (100 + Z) (the same equations as the series fixture of 3-1)
- Work Z back from S21: Z = 100·(1/S21 − 1) (S21 is a complex number. Save a Touchstone file with NanoVNA-Saver or similar and calculate in a spreadsheet)

| Bead (model, rough guide) | L | R | C | Rdc | f0 |
| --- | --- | --- | --- | --- | --- |
| A: general purpose (about 600 Ω at 100 MHz) | 1 µH | 800 Ω | 0.6 pF | 0.3 Ω | 205.5 MHz |
| B: for the GHz range (about 600 Ω at 1 GHz) | 150 nH | 600 Ω | 0.15 pF | 0.3 Ω | 1.061 GHz |

The values are not those of a manufacturer's part number. They are rough guides chosen to give a typical Z-f curve.
When you measure a real bead, compare it with the Z-f graph in the datasheet of the bead you bought.

## Schematic

The equivalent circuit of the fixture (values of bead A).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/circuit/18-ferrite-bead-ghz.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Chip bead in series on a microstrip (equivalent)
parts:
  J1: sma 2,3 mirror CH0
  T1: tline 3,3 5,3 50 l=$\mathrm{20mm}$
  R1: resistor 5,3 6,3 0.3 l=$\mathrm{Rdc}$
  L1: inductor 6.5,2 8.5,2 1u
  R2: resistor 6.5,3 8.5,3 800
  C1: capacitor 6.5,4 8.5,4 0.6p
  T2: tline 9,3 11,3 50 l=$\mathrm{20mm}$
  J2: sma 12,3 CH1
  G1: ground 2,4
  G2: ground 12,4
wires:
  - J1.1 -- 3,3
  - 6,2 -- 6,3
  - 6,3 -- 6,4
  - 6,2 -- 6.5,2
  - 6,3 -- 6.5,3
  - 6,4 -- 6.5,4
  - 8.5,2 -- 9,2
  - 9,2 -- 9,3
  - 9,3 -- 9,4
  - 8.5,3 -- 9,3
  - 8.5,4 -- 9,4
  - 11,3 -- J2.1
  - J1.2 -- 2,4
  - J2.2 -- 12,4
```

</details>

- R1, L1, R2 and C1 together are one bead. For bead B only the values change
- T1 and T2 are 50 Ω lines and do not change the magnitude of S21

## Wiring diagram

As in 4-17, cut 40 mm × 20 mm from a 5×7 cm double-sided copper-clad board. Cut a 0.8 mm gap in the middle of the line and solder the bead across the gap.

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/copper/18-ferrite-bead-ghz.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
board:
  size: 40x20mm
  ground: back
title: Fig. 2 A 1608 bead in series in the middle of the line
f: 1G
copper:
  L1: line 0,10 40,10 3.06mm
parts:
  J1: sma left 10 CH0
  J2: sma right 10 CH1
  FB1: bead/1608 20,10 600R@100M
notes:
  - dim 0,16 20,16
  - text 23,14: cut the line 0.8 mm, FB1 across it
```

</details>

| What | Dimensions and placement |
| --- | --- |
| Board | double-sided FR4, 1.6 mm thick, 40 mm × 20 mm. The back is solid copper (GND) |
| Line L1 | in the middle of the front, 3.06 mm wide and 40 mm long (calculated value 50 Ω). Cut a 0.8 mm gap in the middle (20 mm from the left end) |
| FB1 | mount it across the gap. After measuring A, remove it and mount B in the same place |
| Edge-mount SMA (J1, J2) | left and right edges. The center pin to the end of the line, the shell legs to the copper plane on the back |

- A copper-clad board is used because the GHz range needs a 50 Ω line and a GND plane (a perfboard works up to about 300 MHz, 3-6 and 9-3).
  Filling the gap with solder instead of a bead makes a thru, so you can check the S21 of the fixture alone first
- The bead is only 0.8 mm wide against the 3.06 mm line. The effect of this narrowing is small at 3 GHz (rough guide), but
  if it bothers you, mount a 0 Ω chip resistor in the same place, sweep it, and use its S21 as the reference (the idea of 3-8)

## Parts

| Part | Value | Note |
| --- | --- | --- |
| FB1 (A) | chip ferrite bead, 1608, general purpose, about 600 Ω at 100 MHz | model in the table above |
| FB1 (B) | chip ferrite bead, 1608, for the GHz range (about 600 Ω around 1 GHz) | model in the table above |
| J1, J2 | edge-mount SMA (female) | 2 |
| Board | double-sided FR4 1.6 mm | 40 mm × 20 mm |

## Sweep settings

The instrument is a VNA. The figures in this exercise are drawn for the NanoVNA V2 (a historical model, up to 3 GHz), and the standard LiteVNA64 measures it with the same procedure.
The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

| Item | Value |
| --- | --- |
| Range | 100 MHz–3 GHz |
| Points | 301 |
| Calibration | SOLT, at the cable ends (just before they plug into the fixture's SMA connectors) |
| Display | Log Mag of S21 (5 dB/div). S11 moves only about 3 dB near 0 dB, so read it from the table |

The screen you should see for bead A (general purpose) (ideal model).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/18-ferrite-bead-ghz-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 100M-3G 301
title: Fig. 3 Bead A — deep at 205 MHz, only −4 dB at 2.4 GHz
dut:
  - series L 1u rp 800 cp 0.6p esr 0.3
traces:
  - S21 logmag 5dB
markers:
  - 100M
  - 1G
  - 2.4G
  - 3G
```

</details>

The screen after swapping to bead B (for the GHz range). The settings are the same as Fig. 3.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/04-components/vna/18-ferrite-bead-ghz-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 100M-3G 301
title: Fig. 4 GHz bead B — dip at 1.06 GHz, −13.6 dB at 2.4 GHz
dut:
  - series L 150n rp 600 cp 0.15p esr 0.3
traces:
  - S21 logmag 5dB
expect:
  - match: S21 LOGMAG
    why: compared side by side with Fig. 3 on the same sweep. The dip is wide around 1 GHz, and a narrower sweep would drop 2.4 GHz and 3 GHz
markers:
  - 100M
  - 1G
  - 2.4G
  - 3G
```

</details>

- For a series bead, the larger Z is, the lower S21 goes. The **dip** in S21 is the **peak** of the bead's \|Z\|
- A bead stops noise by turning it into heat, not by reflecting it, but in a 50 Ω system a large Z also increases the reflection.
  That is why S11 is close to 0 dB. Inside a circuit, how well it works depends on the impedances on either side (see "What it shows" below)

## Values to check

Calculated values (models in the table above).

| Bead | Frequency | Z | \|Z\| | S21 | S11 |
| --- | --- | --- | --- | --- | --- |
| A | 100 MHz | 412 + j400 Ω | 574 Ω | −16.25 dB | −1.07 dB |
| A | 205.5 MHz (f0) | 800 Ω | 800 Ω | −19.08 dB | −1.02 dB |
| A | 1 GHz | 86 − j247 Ω | 262 Ω | −9.81 dB | −1.45 dB |
| A | 2.4 GHz | 15 − j109 Ω | 110 Ω | −4.01 dB | −3.16 dB |
| A | 3 GHz | 10 − j88 Ω | 88 Ω | −2.95 dB | −4.04 dB |
| B | 100 MHz | 15 + j93 Ω | 94 Ω | −3.39 dB | −3.94 dB |
| B | 1 GHz | 597 + j42 Ω | 598 Ω | −16.88 dB | −1.34 dB |
| B | 1.061 GHz (f0) | 600 Ω | 600 Ω | −16.90 dB | −1.34 dB |
| B | 2.4 GHz | 274 − j299 Ω | 405 Ω | −13.60 dB | −1.44 dB |
| B | 3 GHz | 187 − j278 Ω | 335 Ω | −12.04 dB | −1.53 dB |

What it shows:

- **A has 574 Ω at 100 MHz, but falls to 110 Ω at 2.4 GHz.** Most of that is X (capacitive), and
  R (the part turned into heat) is only 15 Ω. Above f0 the 0.6 pF between the electrodes lets signals pass the bead
- **B is small at 100 MHz, 94 Ω, but exceeds 300 Ω from 1 to 3 GHz.** Choose by the frequency you want to stop.
  Choosing only by the datasheet's "value at 100 MHz" misses at GHz
- Comparing in the 2.4 GHz band, S21 is −4.0 dB for A and −13.6 dB for B. The difference is about 10 dB
- The core loss of a real bead changes with frequency, so the peak is gentler than in a model written with just L, R and C.
  Work Z back from the measured S21 and overlay it on the Z-f curve in the datasheet
- Inside a circuit the impedance on either side of the bead is not always 50 Ω. Where it is low on both sides, as on a power line,
  the same bead works more strongly than it looks in a 50 Ω system (the ratio of the Z values that divide the signal becomes larger)

## Verification with LTspice

`sim/18-ferrite-bead-ghz.cir` runs the `dut:` model of each figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination.
The default series resistance LTspice gives an inductor is fixed at 1 µΩ). This compares ideal models with each other. It is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 (A) | 100 MHz | S21 | −16.25 dB | −16.25 dB | Agrees |
| Fig. 3 (A) | 205.5 MHz | S21 | −19.08 dB | −19.08 dB | Agrees |
| Fig. 3 (A) | 2.4 GHz | S21 | −4.01 dB | −4.01 dB | Agrees |
| Fig. 3 (A) | 3 GHz | S21 | −2.95 dB | −2.95 dB | Agrees |
| Fig. 4 (B) | 100 MHz | S21 | −3.39 dB | −3.39 dB | Agrees |
| Fig. 4 (B) | 1.061 GHz | S21 | −16.90 dB | −16.90 dB | Agrees |
| Fig. 4 (B) | 2.4 GHz | S21 | −13.60 dB | −13.60 dB | Agrees |

</details>

All 7 points agree. The equation for working back Z, Z = 100·(1/S21 − 1), was checked by arithmetic with the pairs of Z and S21 in the table.

## Sources

Original work.

See also: [Ferrite bead (Wikipedia)](https://en.wikipedia.org/wiki/Ferrite_bead), [Microstrip (Wikipedia)](https://en.wikipedia.org/wiki/Microstrip)
