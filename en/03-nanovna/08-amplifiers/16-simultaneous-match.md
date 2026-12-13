---
book: nanovna
chapter: 8
id: 8-16
title: Matching the Input and Output at the Same Time
tier: 200
source: 自作。2SC3355 の定格は NEC (現 Renesas) のデータシート
board: PF
device: H4
ja: fa4e1b1135e93a01af3158f411de8df1f41ca4e5
---

# 8-16 Matching the Input and Output at the Same Time

> **The values come from LTspice and equations. They have not been measured on hardware.** The 2SC3355 model (hFE 100, f<sub>T</sub> about 7 GHz) is an assumption.

In 12-6 a single passive load was matched. An amplifier needs matching in **two places, at the input and at the output**, and
**matching one side changes what the other side looks like**
(unless S12 (the reverse transmission) is 0, the network on the output moves the input impedance). The match that satisfies both at once is
the **simultaneous conjugate match**, and then the gain is the maximum available gain (MAG).
This exercise takes one 2SC3355 stage at 21 MHz, calculates the simultaneous conjugate match point from the S parameters (the quantities measured in 8-4), adds an L network at the input and at the output,
and checks with the VNA that S11 and S22 drop together and S21 reaches the MAG.

## Equations checked in this experiment

S parameters of the amplifier (21 MHz, the 2-port of Q1 in the circuit below including the bias and stabilizing resistors; values from LTspice):

| | Magnitude | Complex |
| --- | --- | --- |
| S11 | −0.90 dB | 0.901 − j0.024 |
| S21 | +10.48 dB | −3.342 − j0.035 |
| S12 | −48.7 dB | 0.00005 + j0.00368 |
| S22 | −1.87 dB | 0.805 + j0.049 |

**Is it stable?** (8-5): K = (1 − \|S11\|² − \|S22\|² + \|Δ (delta)\|²) / (2 \|S12 S21\|) = **2.71** (Δ = S11 S22 − S12 S21, \|Δ\| = 0.73).
Since K > 1 and \|Δ\| < 1, no passive matching network makes it oscillate. **The simultaneous conjugate match point cannot be found until this is checked**
(for K < 1 there is no solution). What keeps it stable is R<sub>S</sub> at the collector (470 Ω, with C<sub>S</sub> blocking DC) and R<sub>E</sub> at the emitter (22 Ω);
with R<sub>S</sub> removed, K = 0.06 and the stage is unstable (LTspice).

**Simultaneous conjugate match point** (Γ (gamma) is the reflection coefficient normalized to 50 Ω):

- B<sub>1</sub> = 1 + \|S11\|² − \|S22\|² − \|Δ\|², C<sub>1</sub> = S11 − Δ S22*. **Γ<sub>MS</sub> = (B<sub>1</sub> − √(B<sub>1</sub>² − 4\|C<sub>1</sub>\|²)) / (2 C<sub>1</sub>)**
- Γ<sub>ML</sub> at the output has the same form with 1 and 2 swapped

With the numbers in, Γ<sub>MS</sub> = 0.905 + j0.052 (Z<sub>S</sub> presented on the source side = **759 + j444 Ω**) and Γ<sub>ML</sub> = 0.816 + j0.010 (Z<sub>L</sub> presented on the load side = **493 + j30 Ω**).
Then **MAG = \|S21\| / \|S12\| × (K − √(K² − 1)) = 22.4 dB**. Unmatched (left at 50 Ω), S21 is 10.5 dB, so matching adds 12 dB.

**Matching each side separately**: setting the input to the conjugate of S11 (the conjugate of Q1's input, 904 − j226 Ω) and the output to the conjugate of S22, a "one side at a time" match,
is an approximation that takes S12 = 0. Here S12 is small at −49 dB, yet Z<sub>S</sub> still differs a lot: 904 + j226 Ω against 759 + j444 Ω.
Because S11 is close to 1 (the input is a high resistance), even a small S12 moves the match point a lot. A rough guide to the error of one-side-at-a-time matching (the unilateral figure of merit U = 0.14) is −1.1 to +1.3 dB in gain.

**L network values** (as in 12-6, solved with the G circle and the R circle): the input goes from 50 Ω to Z<sub>S</sub> with series L<sub>i</sub> = **1.67 µH** and shunt C<sub>i</sub> = **28.4 pF**.
The output goes from Z<sub>L</sub> to 50 Ω with shunt C<sub>o</sub> = **44.7 pF** and series L<sub>o</sub> = **1.13 µH**. A single E12 part each misses the match (1.8 µH, 27 pF, 1.2 µH, 47 pF give
S11 −18 dB and S22 −15 dB, LTspice), so **make each from two parts**: L<sub>i</sub> = 1.5 µH + 150 nH, C<sub>i</sub> = 27 pF + 1.5 pF, C<sub>o</sub> = 39 pF + 5.6 pF, L<sub>o</sub> = 1.0 µH + 120 nH.

**Bias**: R1 (6.8 kΩ) and R2 (2.2 kΩ) put the base at about 1.2 V, and the emitter current is about 13 mA (a rough calculated guide). The collector gets 5 V through L1 (10 µH).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/circuit/16-simultaneous-match.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 2SC3355 stage with L-network matching (21 MHz)
parts:
  J1: sma 1,6 mirror CH0
  Li1: inductor 2,6 3,6 1.5u
  Li2: inductor 4,6 5,6 150n
  Ci1: capacitor 6,6 6,8 27p
  Ci2: capacitor 8,6 8,8 1.5p
  Cin: capacitor 9,6 10,6 100n
  R1: resistor 11,2 11,4 6.8k
  R2: resistor 10,7.5 10,9 2.2k
  Q1: npn 12,6 2SC3355
  RE: resistor 12,8 12,9 22
  L1: inductor 13,2 13,4 10u
  RS: resistor 14,6 14,7.5 470
  CS: capacitor 14,8 14,9 100n
  Cout: capacitor 15,5 16,5 100n
  Co1: capacitor 17,5 17,7 39p
  Co2: capacitor 19,5 19,7 5.6p
  Lo1: inductor 20,5 21,5 1u
  Lo2: inductor 22,5 23,5 120n
  J2: sma 24,5 CH1
  VCC: vcc 11,1 5V
  G1: ground 1,7
  G2: ground 6,8
  G3: ground 8,8
  G4: ground 10,9
  G5: ground 12,9
  G6: ground 14,9
  G7: ground 17,7
  G8: ground 19,7
  G9: ground 24,6
wires:
  - J1.1 -- 2,6
  - 3,6 -- 4,6
  - 5,6 -- 6,6 -- 8,6 -- 9,6
  - 10,6 -- 11,6
  - 11,4 -- 11,6
  - 10,6 -- 10,7.5
  - 11,6 -- Q1.B
  - 11,1 -- 11,2
  - 11,1 -- 13,1 -- 13,2
  - 13,4 -- 13,5
  - Q1.C |- 13,5
  - 13,5 -- 15,5
  - 14,5 -- 14,6
  - 14,7.5 -- 14,8
  - Q1.E -- 12,8
  - 16,5 -- 17,5 -- 19,5 -- 20,5
  - 21,5 -- 22,5
  - 23,5 -- J2.1
  - J1.2 -- 1,7
  - J2.2 -- 24,6
style:
  pitch: 1.2
```

</details>

- From the left: the input L network (L<sub>i1</sub> and L<sub>i2</sub> in series, C<sub>i1</sub> and C<sub>i2</sub> in shunt), the Q1 stage, and the output L network (C<sub>o1</sub> and C<sub>o2</sub> in shunt, L<sub>o1</sub> and L<sub>o2</sub> in series)
- **R<sub>S</sub> and C<sub>S</sub> stabilize the stage** (they tie the collector to GND for AC through 470 Ω and lower the Q of the output). Without them it may oscillate
- The S parameters above are those of the 2-port made of C<sub>in</sub>, R1, R2, Q1, R<sub>E</sub>, L1, R<sub>S</sub>, C<sub>S</sub> and C<sub>out</sub> together

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/perfboard/16-simultaneous-match.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  h: 1.6mm
  material: FR-4
  silk: board
  slots: on
title: Fig. 2 Built on a perfboard (component side, 2 edge SMAs)
parts:
  J1: sma/female-edge a10 09
  Li1: inductor b10 d10 1.5u
  Li2: inductor e10 g10 150n
  Ci1: capacitor h10 h7 27p
  Ci2: capacitor j10 j7 1.5p
  Cin: capacitor k10 l10 100n
  R2: resistor m10 m7 2k2
  R1: resistor n13 n10 6k8
  Q1: transistor o10 p10 q10 2SC3355
  RE: resistor p9 p6 22
  L1: inductor q11 q14 10u
  RS: resistor r10 r8 470
  CS: capacitor s8 s6 100n
  Cout: capacitor s10 u10 100n
  Co1: capacitor v10 v7 39p
  Co2: capacitor w10 w7 5p6
  Lo1: inductor w11 w14 1u
  Lo2: inductor x16 x12 120n
  J2: sma/female-edge x11 y10
  PSU:
    type: device
    at: f21
    label: PSU 5V
    pins: ["-", "+"]
wires:
  - a10 -- b10
  - d10 -- e10
  - g10 -- h10
  - h10 -- j10
  - j10 -- k10
  - l10 -- m10
  - m10 -- n10
  - n10 -- o10
  - p10 -- p9
  - q10 -- q11
  - q10 -- r10
  - r10 -- s10
  - r8 -- s8
  - u10 -- v10
  - v10 -- w10
  - w10 -- w11
  - w14 -- w16
  - w16 -- x16
  - x12 -- x11
  - n13 -- n15 red
  - n15 -- q15 red
  - q14 -- q15 red
  - PSU.+ -- g18 red
  - g18 -- n18 red
  - n18 -- n15 red
  - PSU.- -- f18 black
  - f18 -- c18 black
  - c18 -- 018 black
  - 018 -- 011 black
  - 09 -- b9 black
  - b9 -- b6 black
  - b6 -- h6 black
  - h7 -- h6 black
  - h6 -- j6 black
  - j7 -- j6 black
  - j6 -- m6 black
  - m7 -- m6 black
  - m6 -- p6 black
  - p6 -- s6 black
  - s6 -- v6 black
  - v7 -- v6 black
  - v6 -- w6 black
  - w7 -- w6 black
  - w6 -- y6 black
  - y6 -- y10 black
```

</details>

- The signal runs along row 10 from left to right. The GND strip is row 6 and the 5 V strip is row 15 (red). The power supply's − goes along the pads of the left edge to the arm (GND) of J1
- Q1 (2SC3355) is in the order `o10` (B), `p10` (E), `q10` (C). **The 2SC3355 is B, E, C with the printed face toward you** (unlike the E, C, B of the 2SC1815)
- L<sub>o1</sub> and L<sub>o2</sub> fold back upward at the right edge to J2. At 21 MHz the length of the folded wire does not matter
- L<sub>i1</sub> and L<sub>o1</sub> are axial inductors. C<sub>i</sub> and C<sub>o</sub> are C0G ceramics. 21 MHz can be measured with the perfboard fixture (3-6)

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| Q1 | NPN RF transistor (TO-92) | 2SC3355 |
| Li1, Li2 | axial inductor | 1.5 µH + 150 nH (1.65 µH in series) |
| Ci1, Ci2 | ceramic capacitor (C0G) | 27 pF + 1.5 pF (28.5 pF in parallel) |
| Co1, Co2 | ceramic capacitor (C0G) | 39 pF + 5.6 pF (44.6 pF in parallel) |
| Lo1, Lo2 | axial inductor | 1.0 µH + 120 nH (1.12 µH in series) |
| L1 | axial inductor (choke) | 10 µH |
| R1, R2 | resistor (1/4 W) | 6.8 kΩ, 2.2 kΩ |
| RE | resistor (1/4 W) | 22 Ω |
| RS | resistor (1/4 W) | 470 Ω (stabilizing) |
| Cin, Cout, CS | multilayer ceramic capacitor | 0.1 µF (104) |
| J1, J2 | SMA connector (edge mount) | — |
| — | power supply | 5 V (about 15 mA) |

## Sweep settings

The instrument is the VNA (NanoVNA-H4; the LiteVNA64 is the same). The AD3 and the oscilloscope are not used (this exercise looks at S parameters).

| Item | Value |
| --- | --- |
| Range | 15–27 MHz |
| Points | 201 |
| Calibration | SOLT, with a 20 dB SMA attenuator left on CH0 (also for THRU) |
| Display | Log Mag of S21 and S11. S22 is measured as S11 with the board turned around (8-2) |
| Order | Measure the S parameters unmatched (wires in place of L<sub>i</sub> and L<sub>o</sub>, C<sub>i</sub> and C<sub>o</sub> left off), check K, then add the matching |

**Why the attenuator goes on CH0**: with a gain of 22 dB, feeding the CH0 output in directly makes the output a few dBm and drives Q1 close to saturation (a swing of 13 mA × about 470 Ω).
Dropping 20 dB keeps the measurement small-signal. The output stays well below the upper limit of CH1 (0-3).

The input side can be drawn as an **equivalent circuit** loaded with Q1's input while the output is matched (the conjugate of Z<sub>S</sub> = 759 − j444 Ω, which at 21 MHz is 759 Ω in series with 17.1 pF).
It agrees with the real circuit only at the single point of 21 MHz; at other frequencies it does not show how Q1's input changes.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/vna/16-simultaneous-match.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 15M-27M 201
title: Fig. 3 Input S11 (equivalent at 21 MHz only), deep dip
dut:
  - series L 1.65u
  - shunt C 28.5p
  - series C 17.07p
  - series R 759
  - short
traces:
  - S11 logmag
  - S11 smith
markers:
  - 19M
  - 21M
  - 23M
```

</details>

S21 and S22 have gain and cannot be drawn with `dut:`, so the lines calculated with LTspice are in Fig. 4.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/graph/16-simultaneous-match.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 S21, S11, S22 of the matched amplifier (LTspice)
x: Frequency Hz 15M..27M
y:
  - dB
lines:
  S21 dB:
    - 15M 16.74
    - 17M 18.97
    - 19M 21.21
    - 20M 22.03
    - 21M 22.40
    - 22M 22.16
    - 23M 21.36
    - 25M 18.76
    - 27M 15.66
  S11 dB:
    - 15M -2.49
    - 17M -3.91
    - 19M -7.70
    - 20M -12.60
    - 21M -33.58
    - 22M -13.95
    - 23M -8.18
    - 25M -3.92
    - 27M -2.31
  S22 dB:
    - 15M -3.64
    - 17M -5.27
    - 19M -9.27
    - 20M -14.19
    - 21M -33.43
    - 22M -16.28
    - 23M -10.37
    - 25M -5.87
    - 27M -3.87
notes:
  - level 22.4dB
  - mark 21M
```

</details>

- **S11 and S22 dip together at the same 21 MHz**, and S21 peaks there at 22.4 dB (= MAG). The matched band (S11 below −10 dB) is narrow, about 20–22.5 MHz.
  This is because Q1's input is a high resistance near 900 Ω and the transformation ratio from 50 Ω is large (the Q of the L network is about 4)
- The dip of the equivalent circuit in Fig. 3 agrees with the real circuit only at the single point of 21 MHz. See the shape of the band in the LTspice lines of Fig. 4

## Values to check

Calculated values (LTspice, with each element made from two parts).

| Frequency | S21 | S11 | S22 |
| --- | --- | --- | --- |
| 19 MHz | +21.2 dB | −7.7 dB | −9.3 dB |
| 21 MHz | **+22.4 dB** | **−33.6 dB** | **−33.4 dB** |
| 23 MHz | +21.4 dB | −8.2 dB | −10.4 dB |

| Comparison (21 MHz) | S21 | S11 | S22 |
| --- | --- | --- | --- |
| unmatched | +10.5 dB | −0.9 dB | −1.9 dB |
| exact calculated values (1.67 µH, 28.4 pF, 44.7 pF, 1.13 µH) | +22.4 dB | −50.6 dB | −55.2 dB |
| one E12 part each (1.8 µH, 27 pF, 47 pF, 1.2 µH) | +22.2 dB | −18.3 dB | −15.1 dB |

- **Matching adds 12 dB to S21**, the largest change. The added amount is the power that was thrown away in reflections at the input and output
- **If only the input is matched and the output is left at 50 Ω**, the input dip moves away from 21 MHz and becomes shallower (the output matching changes what the input looks like).
  When building, add the output L network first, then the input L network, and finally trim both a little at a time
- If the dips of S11 and S22 do not line up, trim by changing C<sub>i</sub> and C<sub>o</sub> 1 pF at a time. A shallow dip comes from the loss (Q) of the inductors and differences in the transistor model

## Verification with LTspice

`sim/16-simultaneous-match-sparam.cir` reads the S parameters of the Q1 stage (21 MHz, twice: forward and reverse), and `sim/16-simultaneous-match.cir`
reads S11, S21 and S22 of the matched amplifier with `.ac`. K, Γ<sub>MS</sub>, Γ<sub>ML</sub> and MAG were calculated from those S parameters with the equations above.
The 2SC3355 model (Q3355) is an assumption and the inductors are lossless. These are not measurements.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| K (R<sub>S</sub> 470 Ω) | 2.71 | calculated from the S parameters (LTspice) | — |
| K (R<sub>S</sub> removed) | unstable | 0.06 | Agrees |
| MAG | 22.4 dB (equation) | S21 22.40 dB (L network with the calculated values) | Agrees |
| S11, S22 (21 MHz, calculated values) | 0 (equation) | −50.6 dB, −55.2 dB | Agrees |
| S11, S22 (21 MHz, two parts each) | −33.6 dB, −33.4 dB | the same (Fig. 4) | Agrees |
| S11 of Fig. 3 (21 MHz, equivalent circuit) | −35.08 dB (49.7 − j1.7 Ω) | −33.58 dB for the whole amplifier | Agrees (the equivalent circuit fixes Q1's input at its 21 MHz value) |
| S12 (after matching, 21 MHz) | — | −36.8 dB | the reverse direction stays small after matching |

</details>

## Sources

- [NEC, 2SC3355 datasheet (P10355EJ3V1DS00)](https://static.chipdip.ru/lib/225/DOC000225164.pdf): ratings, f<sub>T</sub>, pin order B, E, C
- The equations of the simultaneous conjugate match and the MAG are the standard equations of microwave amplifier design (found in textbooks such as G. Gonzalez, *Microwave Transistor Amplifiers*)

See also: [Impedance matching (Wikipedia)](https://en.wikipedia.org/wiki/Impedance_matching), [Smith chart (Wikipedia)](https://en.wikipedia.org/wiki/Smith_chart)
