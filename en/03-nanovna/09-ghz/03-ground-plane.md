---
book: nanovna
chapter: 9
id: 9-3
title: Ground as a plane — the difference between perfboard and copper-clad board in S21
tier: 100
source: 自作
board: CB
device: V2
ja: e0483f0a3c0fce331656febb29176f42a2ff3726
---

# 9-3 Ground as a plane — the difference between perfboard and copper-clad board in S21

Build the same "plain thru" (just one wire joining the center conductors) on **perfboard** (the short thru of the table in 3-6,
with the SMA connectors moved close, 3 holes or 7.6 mm apart) and as **a microstrip on double-sided copper-clad board** (the back is all GND),
and compare them on the V2 up to 3 GHz.

On perfboard, the signal wire and the GND return wire run apart, and the loop between them becomes
**an inductance**. The table in 3-6 estimated it at about 3.7 nH (the calculations below round it to 5 nH; a rough guide). As the frequency rises,
this reactance approaches 50 Ω, the transmission drops and the reflection grows.
On copper-clad board, there is a GND plane just below the signal line (1.6 mm), and the return current flows in the plane
right under the line. The line and the plane become **a transmission line with a fixed Z0**, so it does not reflect even when it is long.

## Equations checked in this experiment

**Perfboard** (equivalent circuit): series L = 5 nH (the estimate of 3-6).
S21 = 100 / (100 + j 2π (π is pi) f L), S11 = j 2π f L / (100 + j 2π f L).
At the frequency where 2π f L reaches 100 Ω (f = 3.2 GHz), S21 is −3 dB.

**Copper-clad**: a microstrip of width w = 3.0 mm, thickness h = 1.6 mm and relative permittivity 4.4 (assumed FR4) has
Z0 = 50.8 Ω and an effective relative permittivity of 3.3 (velocity factor 0.55). Z0 is almost equal to 50 Ω, so regardless of length
S11 is small (around −36 dB) and S21 is 0 dB (loss is ignored).

## Schematic

The **equivalent circuit** of the perfboard thru. The 5 nH estimated in 3-6 is drawn split in half between the center wire (L1) and
the GND return (L2).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/09-ghz/circuit/03-ground-plane.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Equivalent circuit of the perfboard thru
parts:
  J1: sma 2,3 mirror CH0
  L1: inductor 4,3 7,3 2.5n
  J2: sma 9,3 CH1
  L2: inductor 4,5 7,5 2.5n
  G1: ground 2,6
wires:
  - J1.1 -- 4,3
  - 7,3 -- J2.1
  - J1.2 -- 2,5
  - 2,5 -- 4,5
  - 2,5 -- 2,6
  - 7,5 -| J2.2
```

</details>

- The shield of CH1 (the GND of J2) can get back to the shield of CH0 (the GND of J1) only through L2.
  **The inductance of the return path counts just like the inductance of the signal wire** (what S21 sees is L1 + L2)
- On copper-clad board, a 50 Ω transmission line (40 mm) takes the place of L1 and L2

## Wiring diagram

The perfboard side uses the board of Fig. 2 of 3-6 with the SMA connectors moved close, so that the center conductors are 3 holes (7.6 mm) apart, and it is not drawn here. Fig. 2 of 3-6 itself (23 holes across the full width, about 52 nH) is not used.
The copper-clad side is built from a 40 mm × 20 mm piece cut from a 5×7 cm double-sided board.

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/09-ghz/copper/03-ground-plane.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
board:
  size: 40x20mm
  ground: back
title: Fig. 2 Copper-clad thru (40 mm microstrip)
f: 3G
copper:
  L1: line 0,10 40,10 3.06mm
parts:
  J1: sma left 10 CH0
  J2: sma right 10 CH1
```

</details>

| What | Dimensions and placement |
| --- | --- |
| board | double-sided FR4, 1.6 mm thick, 40 mm × 20 mm. The back is copper all over (GND) |
| line | in the middle of the front, **3.06 mm wide and 40 mm long** (calculated value 50.0 Ω). Peel off the copper around it on the front (at least 3 mm away from the line) |
| edge-mount SMA (J1, J2) | one on each of the left and right edges. Solder the center pin to the end of the line, and the shield legs to the solid copper on the back at the edge of the board |

- The 40 mm line is 5 times as long as the perfboard thru (7.6 mm). **Even so, it does not reflect**: that is the strength of
  a transmission line with GND taken as a plane. On perfboard, using a thru with 3.8 cm between the center conductors (about 27 nH at the 7 nH/cm of 4-7)
  drops S21 to −3 dB at 590 MHz (calculated value)
- There are no parts, and the only current is the NanoVNA output (0 dBm or less), which is small enough for the line
- A line width of 3.06 mm gives 50 Ω (the value on the line label in the figure, from an approximate formula for Z0; the S21 and S11 values in the text are calculated for 3.0 mm and 50.8 Ω).
  If the relative permittivity of the board is different, the width changes too (measured in 5-15)

## Sweep settings

The instrument is the VNA. The figures in this exercise are drawn for the NanoVNA V2 (a historical model), and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

| Item | Value |
| --- | --- |
| Range | 100 MHz–3 GHz (V2; starting from 50 kHz squashes the steep rise of S11 at low frequencies against the left edge) |
| Points | 301 |
| Calibration | SOLT (at the end of the cables, accepting the limits of the supplied kit in 9-2) |
| Display | S21 and S11 Log Mag (overlaid in one frame) |

The screen you should see for **the perfboard thru** (the 5 nH equivalent circuit).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/09-ghz/vna/03-ground-plane-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 100M-3G 301
title: Fig. 3 Perfboard thru — S21 −2.8 dB, S11 −3.3 dB at 3 GHz
dut:
  - series R 0 esl 5n
traces:
  - S21 logmag 10dB
  - S11 logmag
markers:
  - 500M
  - 1G
  - 3G
```

</details>

The screen you should see for **the copper-clad microstrip** (50.8 Ω, 40 mm). The settings are the same as Fig. 3.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/09-ghz/vna/03-ground-plane-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: v2
sweep: 100M-3G 301
title: Fig. 4 Microstrip — S21 0 dB, S11 near −36 dB
dut:
  - line 50.8 40mm vf 0.55
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 500M
  - 1G
  - 3G
```

</details>

- In Fig. 3, S21 falls with frequency and S11 rises, and near 3 GHz they **almost cross**
  (about as much passes through as bounces back). S21 has dropped only 2.8 dB even at 3 GHz and stays near the top edge of
  a 10 dB/division frame. What this figure shows is that **the difference in reflection comes out much larger**
- In Fig. 4, S21 stays on the 0 dB top edge. S11 is only the slight difference between 50.8 Ω and 50 Ω, and
  it ripples with the length of the line (a dip at 2.06 GHz, where the line is half a wavelength). In a real board the loss of FR4 drops S21 by about 0.5 dB at 3 GHz (rough guide)
- The difference starts to appear around 300 MHz (the same place as "perfboard is good to about 300 MHz" in 3-6)

## Values to check

Calculated values (perfboard is the 5 nH equivalent circuit, copper-clad is a lossless 50.8 Ω line).

| Frequency | Perfboard S21 | Perfboard S11 | Copper-clad S21 | Copper-clad S11 |
| --- | --- | --- | --- | --- |
| 500 MHz | −0.11 dB | −16.2 dB | 0.00 dB | −39.2 dB |
| 1 GHz | −0.41 dB | −10.5 dB | 0.00 dB | −36.0 dB |
| 3 GHz | −2.76 dB | −3.28 dB | 0.00 dB | −36.1 dB |

- **In the GHz range S11 differs by 30 dB or more**. With this much reflection from the fixture, the reflection of a part mounted on it
  is buried and cannot be read. This is why GHz fixtures are built on copper-clad board (3-13, 8-6)
- Even on perfboard, making the GND wire thick and short and running it along the signal wire reduces the 5 nH. But it cannot match
  a GND plane (where the return runs right under the line)

## Verification with LTspice

`sim/03-ground-plane.cir` puts the `dut:` model of the figure through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination; a one-port `dut:` ends in a short or an open; the default series resistance LTspice gives a coil is fixed at 1 µΩ). This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 (perfboard, 5 nH) | 500 MHz | S21 / S11 | −0.11 dB / −16.2 dB | −0.11 dB / −16.18 dB | Agrees |
| Fig. 3 | 1 GHz | same | −0.41 dB / −10.5 dB | −0.41 dB / −10.47 dB | Agrees |
| Fig. 3 | 3 GHz | same | −2.76 dB / −3.28 dB | −2.76 dB / −3.28 dB | Agrees |
| Fig. 4 (copper-clad, 50.8 Ω, 40 mm, VF 0.55) | 500 MHz | S21 / S11 | 0.00 dB / −39.2 dB | 0.00 dB / −39.20 dB | Agrees |
| Fig. 4 | 1 GHz | same | 0.00 dB / −36.0 dB | 0.00 dB / −36.00 dB | Agrees |
| Fig. 4 | 3 GHz | same | 0.00 dB / −36.1 dB | 0.00 dB / −36.07 dB | Agrees |
| Fig. 4 | 2.06 GHz (half wavelength) | S11 | dip | −91.7 dB (dip) | Agrees |
| long perfboard thru (27 nH in series) | 590 MHz | S21 | −3 dB | −3.01 dB | Agrees |

</details>

The frequency where 2π f L reaches 100 Ω with L = 5 nH, 3.2 GHz, also agrees (arithmetic).

## Sources

Original work. The Z0 and effective relative permittivity of the [microstrip (Wikipedia)](https://en.wikipedia.org/wiki/Microstrip) were calculated with Hammerstad's approximate formulas.
