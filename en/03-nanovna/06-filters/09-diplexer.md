---
book: nanovna
chapter: 6
id: 6-9
title: Diplexer
tier: 100
source: 自作
board: PF
device: H4
ja: f339fa954652872c15dcc76bb3f194792cd9d2c3
---

# 6-9 Diplexer

A **diplexer** sorts the signals on one line into two outputs by frequency.
A low-pass (LPF) and a high-pass (HPF) branch off from one point at the input.
Here the dividing point (crossover) is 50 MHz: shortwave (up to 30 MHz) goes to the LPF
output, and FM broadcasting and 144 MHz go to the HPF output.

Simply placing an ordinary LPF and HPF side by side does not work: each one's input impedance gets in the way of the other,
and the match breaks down at the dividing point. Build a **(complementary) pair designed so that the input is 50 Ω when
the two are combined**, and see the difference between measuring them one at a time and measuring them combined.

This exercise looks at S-parameters, so the AD3 and oscilloscope figures are not used (vna figures instead).

## Equations checked in this experiment

Use the g values of a singly terminated 3rd-order Butterworth (from the input side): g1 = 1.5, g2 = 1.333,
g3 = 0.5. Arranged so that the input elements of the LPF and HPF are **both in series**
(LPF is L-C-L, HPF is C-L-C), the two input impedances add up to 50 Ω at the crossover.
With f_c = 50 MHz and R = 50 Ω:

| Branch | Input series (g1) | Middle shunt (g2) | Output series (g3) |
| --- | --- | --- | --- |
| LPF: L = gR / (2πf_c) (π is pi), C = g / (2πf_c R) | L1 = 238.7 nH → **220 nH** (E12) | C2 = 84.9 pF → **82 pF** (E12) | L3 = 79.6 nH → **82 nH** (E12) |
| HPF: C = 1 / (2πf_c R g), L = R / (2πf_c g) | C1 = 42.4 pF → **43 pF** (E24) | L2 = 119.4 nH → **120 nH** (E12) | C3 = 127.3 pF → **130 pF** (E24) |

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/circuit/09-diplexer.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Diplexer (LPF branch on top, HPF branch below)
parts:
  J1: sma 2,4 mirror CH0
  L1: inductor 4,2 6,2 220n
  C2: capacitor 7,2 7,4 82p
  L3: inductor 8,2 10,2 82n
  J2: sma 12,2 CH1
  C1: capacitor 4,6 6,6 43p
  L2: inductor 7,6 7,8 120n
  C3: capacitor 8,6 10,6 130p
  J3: sma 12,6 Load
  G1: ground 2,5
  G2: ground 7,4
  G3: ground 12,3
  G4: ground 7,8
  G5: ground 12,7
wires:
  - J1.1 -- 3,4
  - 3,4 -- 3,2 -- 4,2
  - 3,4 -- 3,6 -- 4,6
  - 6,2 -- 7,2 -- 8,2
  - 10,2 -- J2.1
  - 6,6 -- 7,6 -- 8,6
  - 10,6 -- J3.1
  - J1.2 -- 2,5
  - J2.2 -- 12,3
  - J3.2 -- 12,7
```

</details>

- The figure shows the measurement with the LPF output connected to CH1 and the HPF output terminated with the Load (50 Ω)
  of the calibration kit. To measure the HPF side, swap CH1 and the Load
- To measure them one at a time, disconnect one pin of the input element (L1 or C1) of the side you are not measuring

## Wiring diagram

Seen from the component side. The 3 SMA connectors go on the edges (J1 on the left, J2 and J3 on the right).

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/perfboard/09-diplexer.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Built on perfboard (row 12 LPF, row 8 HPF)
parts:
  J1: sma/female-edge a10 011 09
  L1: inductor d12 g12 220n
  C2: capacitor h12 h15 82p
  L3: inductor i12 l12 82n
  J2: sma/female-edge x12 y11
  C1: capacitor d8 g8 43p
  L2: inductor h8 h5 120n
  C3: capacitor i8 l8 130p
  J3: sma/female-edge x8 y7
wires:
  - a10 -- c10
  - c10 -- c12
  - c12 -- d12
  - g12 -- h12
  - h12 -- i12
  - l12 -- x12
  - c10 -- c8
  - c8 -- d8
  - g8 -- h8
  - h8 -- i8
  - l8 -- x8
  - 011 -- b11 black
  - b11 -- b15 black
  - b15 -- h15 black
  - h15 -- s15 black
  - s15 -- s13 black
  - s13 -- y13 black
  - 09 -- b9 black
  - b9 -- b5 black
  - b5 -- h5 black
  - h5 -- s5 black
  - s5 -- s7 black
  - s7 -- y7 black
```

</details>

- The input J1 sits at the middle of the perfboard's height (row 10), and the outputs J2 (row 12) and J3 (row 8) are split above and below row 10.
  GND is two strips: row 15 (above the LPF) and row 5 (below the HPF). The two join at the upper and lower tips of the
  notch of J1 on the left; on the right, row 15 drops to the notch of J2 and row 5 to the notch of J3. So that they do not cross the signal lines,
  the LPF's shunt C2 drops upward and the HPF's shunt L2 drops downward
- Keep the path from the dividing point (c10) to the input elements of the LPF and HPF short. If it is long,
  the sum of the two branches goes off

## Sweep settings

| Item | Value |
| --- | --- |
| Range | 1 MHz–200 MHz |
| Points | 199 (about every 1 MHz) |
| Calibration | SOLT (Thru connects the 2 cables directly) |
| Display | S21 and S11 Log Mag |

The vna fence model can only describe parts cascaded in one line, so it cannot draw the whole branched
diplexer. The figures therefore show **the expected screen when each branch is measured on its own**,
and the values for the combined pair are calculated in the "Values to check" table.
Use the same sweep and markers (30, 50 and 100 MHz) in both figures. The LPF branch alone.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/09-diplexer-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-200M 199
title: Fig. 3 LPF alone, 50 MHz −1.26 dB, S11 −6 dB (unmatched)
dut:
  - series L 220n
  - shunt C 82p
  - series L 82n
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 30M
  - 50M
  - 100M
```

</details>

The HPF branch alone.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/06-filters/vna/09-diplexer-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-200M 199
title: Fig. 4 HPF alone, 50 MHz −1.63 dB, S11 −5 dB
dut:
  - series C 43p
  - shunt L 120n
  - series C 130p
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 30M
  - 50M
  - 100M
```

</details>

## Values to check

Calculated values (lossless). "One at a time" is the value of the same model as Fig. 3 and Fig. 4 (30, 50 and 100 MHz are the marker readings); "combined" is the value with
the output of the side not measured terminated in 50 Ω (calculated by hand).

| Frequency | LPF S21 (one at a time → combined) | HPF S21 (one at a time → combined) | Input S11 (combined) |
| --- | --- | --- | --- |
| 10 MHz | −0.02 → −0.00 dB | −35.67 → −41.61 dB | −42.4 dB |
| 30 MHz | −0.20 → −0.21 dB | −8.56 → −13.42 dB | −27.8 dB |
| 50 MHz | −1.26 → **−2.59 dB** | −1.63 → **−3.52 dB** | −23.1 dB |
| 100 MHz | −11.86 → −17.05 dB | −0.16 → −0.09 dB | −32.1 dB |
| 150 MHz | −21.98 → −27.73 dB | −0.06 → −0.01 dB | −37.0 dB |

- Measured one at a time, neither branch is matched: **the input S11 at 50 MHz is −5 to −6 dB**
  (the design is terminated on one side only, so on its own it does not present 50 Ω)
- Combined, **the input S11 is −23 dB or lower everywhere from 1 to 200 MHz**.
  At 50 MHz the power splits roughly in half (−2.6 dB and −3.5 dB) between the two outputs.
  With the ideal (unrounded) values both would be −3.01 dB. Rounding to E12/E24 shifts them a little
- Combining also deepens the attenuation on the rejecting side (the HPF at 30 MHz goes from −8.6 to −13.4 dB),
  because the other branch takes over the power at that frequency

What it shows:

- **A diplexer is one circuit made of a pair of filters**. Do not measure only one side and
  conclude "it is not matched". Combine them and look at the input S11
- If one output is left open, the input impedance of that branch changes and
  the other branch's response breaks down. **Terminate the unused output in 50 Ω too** when measuring
- With the same idea you can build a circuit that absorbs a transmitter's harmonics instead of reflecting them at the filter
  (by ending the HPF side in a 50 Ω resistor)

## Verification with LTspice

`sim/09-diplexer.cir` runs the `dut:` model of the figure through an LTspice AC analysis (50 Ω source and 50 Ω termination; the default series resistance LTspice gives a coil is fixed at 1 µΩ).
This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Fig. | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 30 MHz | S21 / S11 | −0.20 dB / −13.44 dB | −0.20 dB / −13.44 dB | Agrees |
| Fig. 3 | 50 MHz | S21 / S11 | −1.26 dB / −6.00 dB | −1.26 dB / −6.00 dB | Agrees |
| Fig. 3 | 100 MHz | S21 / S11 | −11.86 dB / −0.29 dB | −11.86 dB / −0.29 dB | Agrees |
| Fig. 4 | 30 MHz | S21 / S11 | −8.56 dB / −0.65 dB | −8.56 dB / −0.65 dB | Agrees |
| Fig. 4 | 50 MHz | S21 / S11 | −1.63 dB / −5.04 dB | −1.63 dB / −5.04 dB | Agrees |
| Fig. 4 | 100 MHz | S21 / S11 | −0.16 dB / −14.46 dB | −0.16 dB / −14.46 dB | Agrees |

All 6 points agree with the figure readings.

The "combined" columns were checked by solving in LTspice the circuit that joins the two branches of the figures at the input (`sim/09-diplexer-combined.cir`, both outputs terminated in 50 Ω).

| Frequency | LPF S21 (text) | LPF (LTspice) | HPF S21 (text) | HPF (LTspice) | Input S11 (text) | S11 (LTspice) | Verdict |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 10 MHz | −0.00 dB | −0.00 dB | −41.61 dB | −41.61 dB | −42.4 dB | −42.4 dB | Agrees |
| 30 MHz | −0.21 dB | −0.21 dB | −13.42 dB | −13.42 dB | −27.8 dB | −27.8 dB | Agrees |
| 50 MHz | −2.59 dB | −2.59 dB | −3.52 dB | −3.52 dB | −23.1 dB | −23.1 dB | Agrees |
| 100 MHz | −17.05 dB | −17.05 dB | −0.09 dB | −0.09 dB | −32.1 dB | −32.1 dB | Agrees |
| 150 MHz | −27.73 dB | −27.73 dB | −0.01 dB | −0.01 dB | −37.0 dB | −37.0 dB | Agrees |

</details>

## Sources

Original work. The g values of the singly terminated Butterworth come from [standard filter design tables](https://en.wikipedia.org/wiki/Prototype_filter).

See also: [Diplexer (Wikipedia)](https://en.wikipedia.org/wiki/Diplexer)
