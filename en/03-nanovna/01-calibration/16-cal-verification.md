---
book: nanovna
chapter: 1
id: 1-16
title: Verifying the calibration — with another Load and an attenuator
tier: 200
source: 自作
board: PF
device: H4
ja: b0c798b2b22393c8cef884c37f9452616faaf897
---

# 1-16 Verifying the calibration — with another Load and an attenuator

Reconnecting the Load used for calibration right after calibrating and seeing "−60 dB, good" checks nothing.
The calibration decided that this Load is "zero reflection", so the same part always reads close to zero (1-7).
**Whether a calibration is right is checked by measuring something of known value that was not used in the calibration**. This is called verifying the calibration.
In this exercise you build, on perfboard, two verification standards whose reflection can be calculated beforehand from their DC resistance.

## Decisions for the verification standards

| Decision | Reason |
| --- | --- |
| **a different part** from the standards used for calibration | the same part only makes the calibration agree with itself |
| **its value is known by a method other than the VNA** | calculate the reflection from the DC resistance of a multimeter (1-8). If calculation and reading agree, both the calibration and the instrument are right |
| **two different** sizes of reflection | a small reflection (−40 dB) shows the directivity error, a medium reflection (−20 dB) the reflection tracking error |
| compare at a low frequency | compare where the parasitics of the resistor pins are small (around 10 MHz in this exercise). Higher up, the parasitics and the calibration error mix |

## Two standards

- **Standard A (51 Ω Load)**: one 51 Ω resistor (E24). The reflection is (51 − 50) ÷ (51 + 50) = 0.0099, **−40.1 dB**.
  A different part from the calibration Load (supplied, or homemade in 3-4). It is offset from 50 Ω by only 1 Ω, so a reading near −40 dB
  confirms that "a −40 dB reflection can be read"
- **Standard B (attenuator + Short)**: a 10 dB T attenuator of 27, 36 and 27 Ω (the same values as 3-5) with its far end
  shorted on the board. Seen from the input it is a resistance of 27 + (36 ∥ 27) = 42.43 Ω, with a reflection of **−21.73 dB** and a phase of 180°
- **S21 is verified** by putting the 10 dB attenuator of 3-5 (−10.07 dB) between CH0 and CH1 (nothing new to build)

After building, measure the DC resistance with a multimeter between the center and the outside of J1 and J2. From the value R you read, recalculate the expected reflection
|Γ (gamma)| = |R − 50| ÷ (R + 50) (the resistors have a ±5 % tolerance, so the values in the tables hold for exact E24 values).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/circuit/16-cal-verification.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Standard A (51 Ω) and B (10 dB pad, far end shorted)
parts:
  J1: sma 2,2 mirror
  R1: resistor 4,2 4,4 51
  G1: ground 2,3
  G2: ground 4,4
  J2: sma 2,6 mirror
  R2: resistor 4,6 6,6 27
  R3: resistor 6,6 6,8 36
  R4: resistor 6,6 8,6 27
  G3: ground 2,7
  G4: ground 6,8
  G5: ground 9,7
wires:
  - J1.1 -- 4,2
  - J1.2 -- 2,3
  - J2.1 -- 4,6
  - J2.2 -- 2,7
  - 8,6 -- 9,6 -- 9,7
notes:
  - text 4.6,3 blue left: standard A (-40.1 dB)
  - text 9.2,6.5 blue left: short
  - text 7,9 blue center: standard B (42.43 Ω, -21.73 dB)
```

</details>

J1 and J2 connect to the end of the CH0 cable (both are one-port standards).

## Wiring diagram

On a 5×7 cm perfboard (landscape, 1.6 mm FR-4), line up two edge SMA connectors on the left edge.
The middle between the two groups on the board (rows 6 and 13) is the vertical center of the board. The GND strip is row 9.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/perfboard/16-cal-verification.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Board of the verification standards (component side)
points:
  GND: b9
parts:
  J2: sma/female-edge a6 07 05
  R2: resistor c6 f6 27
  R3: resistor h6 h9 36
  R4: resistor j6 m6 27
  J1: sma/female-edge a13 014 012
  R1: resistor c13 c10 51
wires:
  - a6 -- c6
  - f6 -- h6
  - h6 -- j6
  - m6 -- m9 black
  - a13 -- c13
  - c10 -- c9 black
  - 07 -- b7 black
  - b7 -- b9 black
  - 012 -- b12 black
  - b12 -- b9 black
  - b9 -- c9 black
  - c9 -- h9 black
  - h9 -- m9 black
```

</details>

- The upper group (J2) is standard B. R2 and R4 (27 Ω) are the main line on row 6, and R3 (36 Ω) is the branch down to the GND strip.
  The black wire from the end of R4 (m6) down to the GND strip (m9) is "the short at the far end". **Keep this wire as short as possible**
  (a long one adds inductance, and the Short rotates with frequency, 3-4)
- The lower group (J1) is standard A. One row from the lower pin of R1 (51 Ω) to the GND strip
- Each SMA shell goes to the GND strip with its own wire. The shell pins on the unused side (05, 014) are only soldered to hold the connector

## Sweep settings

The instrument is the VNA. The figures of this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures them with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz–300 MHz (the rough upper limit for a perfboard fixture) |
| Points | 101 |
| Calibration | SOLT at the ends of the CH0 and CH1 cables (the supplied kit). This board is not used for calibration |
| What is measured | J1 (standard A) and J2 (standard B) on CH0. The attenuator of 3-5 between CH0 and CH1 |
| Display | S11 Log Mag and Smith |

The **screen you should see** for standard B (ideal model, without the parasitics of the resistors).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/vna/16-cal-verification-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 3 Standard B (pad + Short), flat −21.73 dB, 42.43 Ω
dut:
  - series R 27
  - shunt R 36
  - series R 27
  - short
traces:
  - S11 logmag
  - S11 smith
markers:
  - 10M
  - 100M
  - 300M
```

</details>

Standard A. The inductance of the R1 pins and the board wiring is **assumed** to be 2 nH (the same estimate as the homemade Load of 3-9).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/01-calibration/vna/16-cal-verification-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 101
title: Fig. 4 Standard A (51 Ω + 2 nH assumed), −40.0 dB at 10 MHz
dut:
  - series L 2n
  - series R 51
  - short
traces:
  - S11 logmag
  - S11 smith
markers:
  - 10M
  - 100M
  - 300M
```

</details>

- Standard A is −40.0 dB at 10 MHz (from the 51 Ω resistor). As the frequency rises, the 2 nH makes the reflection grow,
  to −28.3 dB at 300 MHz. **Compare the 10 MHz value**. Higher frequencies show the parasitics of standard A, not the calibration

## Pass criteria

| Standard | Expected (10 MHz) | Pass (rough guide of this book) | What to suspect if it fails |
| --- | --- | --- | --- |
| A (51 Ω) | −40.0 dB | below −37 dB | quality of the calibration Load (1-7), connecting and disconnecting the Load (0-8) |
| B (42.43 Ω) | −21.73 dB, 180° | within ±0.3 dB and ±2° of expected | definitions of the Open and Short (1-12), a change of range (1-4) |
| S21 of the attenuator of 3-5 | −10.07 dB | within ±0.1 dB of expected | Thru calibration (1-3), Enhanced response (1-15) |

±0.3 dB was set from the table of 0-8: the swing of a −20 dB reading when a small error of −50 dB rides on it
(+0.27 / −0.28 dB). The −37 dB for A is the upper end when the same error rides on a −40 dB reading
(+2.4 dB).

## Values to check

Calculated values (ideal models).

| What is measured | 10 MHz | 100 MHz | 300 MHz |
| --- | --- | --- | --- |
| S11 of standard A (Fig. 4) | −40.02 dB (51.0 + j0.13 Ω) | −35.97 dB (51.0 + j1.26 Ω) | −28.27 dB (51.0 + j3.77 Ω) |
| S11 of standard B (Fig. 3) | −21.73 dB (42.43 Ω) | −21.73 dB | −21.73 dB |
| S21 of the attenuator of 3-5 | −10.07 dB | −10.07 dB | −10.07 dB |

## Verification with LTspice

In `sim/16-cal-verification.cir`, the models of Fig. 3, Fig. 4 and the attenuator of 3-5 were put through an LTspice AC analysis (a 50 Ω source and a 50 Ω termination, the end shorted. The series resistance of the inductor 1 µΩ). This compares ideal models with each other, not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| S11 of standard A (10 / 100 / 300 MHz) | −40.02 / −35.97 / −28.27 dB | −40.02 / −35.97 / −28.27 dB (51.00 + j0.13 / j1.26 / j3.77 Ω) | Agrees |
| S11 of standard B (same) | −21.73 dB, 180°, 42.43 Ω | −21.73 dB, 180.00°, 42.43 Ω | Agrees |
| S21 of the attenuator of 3-5 (same) | −10.07 dB | −10.067 dB | Agrees |

</details>

The DC formulas (51 − 50) ÷ (51 + 50) → −40.09 dB and 27 + 36 × 27 ÷ (36 + 27) = 42.43 Ω → −21.73 dB also agree by arithmetic.

## Sources

Original work.

References: [Network analyzer (electrical) (Wikipedia)](https://en.wikipedia.org/wiki/Network_analyzer_(electrical)), [Attenuator (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/アッテネータ)
