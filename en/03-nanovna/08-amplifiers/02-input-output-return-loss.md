---
book: nanovna
chapter: 8
id: 8-2
title: Input and Output S11 / S22
tier: 50
source: 自作
board: PF
device: H4
ja: 212e85acf1ebcc68e59b173cd4a124cc53940f8b
---

# 8-2 Input and Output S11 / S22

Measure the **reflection at the input (S11)** and the **reflection at the output (S22)** of the same amplifier as 8-1.
**The NanoVNA does not measure S22 or S12** (only the one direction CH0 → CH1). To measure S22,
**turn the board around**, plug the output into CH0 instead, and measure it as S11.

## Equations checked in this experiment

The transistor is seen through the same hybrid-π (pi) **equivalent circuit** as 8-4 (Ic 4.3 mA:
g<sub>m</sub> 0.165 S, r<sub>π</sub> 1.2 kΩ, C<sub>π</sub> = g<sub>m</sub> / (2π f<sub>T</sub>) ≈ 330 pF (f<sub>T</sub> 80 MHz),
C<sub>µ</sub> (mu) (C<sub>ob</sub>) 2 pF, r<sub>bb′</sub> 50 Ω). Re is dropped to GND at AC by Ce (10 µF).

**Input side**: inside the base, r<sub>π</sub> is in parallel with **about 346 pF**: C<sub>π</sub> plus the Miller effect of C<sub>µ</sub>
(2 pF × (1 + g<sub>m</sub> × 42 Ω) ≈ 16 pF; 42 Ω is Rc 270 Ω in parallel with the 50 Ω at the exit).
In front of that is r<sub>bb′</sub> (50 Ω), and the bias resistors
(8.2 kΩ ∥ 3.9 kΩ = 2.64 kΩ) are in parallel with it all.

- Near DC it is 2.64 kΩ ∥ (50 Ω + 1.2 kΩ) ≈ **850 Ω**, much larger than 50 Ω
- But the reactance of 346 pF is 460 Ω at 1 MHz, already smaller than r<sub>π</sub>.
  As the frequency rises, C<sub>π</sub> shorts the inside of the base, and **only the 50 Ω of r<sub>bb′</sub> is left**
  (49 Ω in parallel with 2.64 kΩ). So the input reflection **gets smaller with frequency** (as in Fig. 4 of 8-4)

**Output side**: seen from the collector, Rc (270 Ω) is in parallel with the feedback through C<sub>µ</sub>.
Above a few MHz the inside of the base is almost shorted by C<sub>π</sub>, so the collector voltage is
divided by C<sub>µ</sub> and C<sub>π</sub>, returns to the base, and becomes a current through g<sub>m</sub>. This
looks like a resistance of C<sub>π</sub> / (g<sub>m</sub> C<sub>µ</sub>) = 330 pF / (0.165 S × 2 pF) ≈ **1 kΩ**, and in
parallel with 270 Ω it is about **213 Ω**. C<sub>µ</sub> (2 pF) is in parallel with that too (the transistor's own output resistance is
several tens of kΩ and can be ignored).

Looking at the mismatch with the 50 Ω system through Γ (gamma) = (Z − 50)/(Z + 50), the input side reflects strongly at low frequency
and approaches 50 Ω higher up. The output side is 213–270 Ω against 50 Ω and reflects moderately at every frequency.

## Schematic

The same circuit as Fig. 1 of 8-1 (one 2SC1815 stage). On the input side, measure the apparent impedance of the base
seen from J1 (CH0); on the output side, the apparent impedance of
Rc seen from J2 (turned around and plugged into CH0).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/circuit/02-input-output-return-loss.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Same circuit as 8-1 (S11 at J1, S22 at J2 flipped)
parts:
  J1: sma 2,3 mirror CH0
  C1: capacitor 4,3 6,3 0.1u
  R1: resistor 6,1 6,3 8k2
  R2: resistor 6,3 6,5 3k9
  BAT: battery 1,1 1,5 5
  Q1: npn 8,3
  Rc: resistor 8,1 8,2 270
  Re: resistor 8,4 8,6 200
  Ce: capacitor 9,4 9,6 10u
  C2: capacitor 8,2 10,2 0.1u
  J2: sma 12,2 Load
  GJ1: ground 2,4
  GBAT: ground 1,5
  GR2: ground 6,5
  GRE: ground 8,6
  GCE: ground 9,6
  GJ2: ground 12,3
wires:
  - J1.1 -- 4,3
  - J1.2 -- 2,4
  - 1,1 -- 6,1 -- 8,1
  - 6,3 -- Q1.B
  - Q1.C |- 8,2
  - Q1.E |- 8,4
  - 8,4 -- 9,4
  - 8,6 -- 9,6
  - 10,2 -- 12,2 -- J2.1
  - J2.2 -- 12,3
```

</details>

- The difference from 8-1 is that no attenuator sits at the output, and **the port not being measured is terminated with the
  Load (50 Ω) of the calibration kit**. Only the reflection is looked at here, so CH1 is not used.
  The Load takes the amplified signal, so there is no worry about a large signal entering CH1.
  To measure S22, connect J2 to CH0 and J1 to the Load instead
- At the measured frequencies (1–300 MHz) C2 (the output coupling capacitor, 0.1 µF) has a small
  reactance of 1.6 Ω or less and hardly changes how the output side looks (Rc 270 Ω).
  On the other hand it **blocks DC**: the collector carries about 3.9 V DC,
  so removing C2 puts that voltage straight onto the NanoVNA port.
  **Always fit C2**

## Wiring diagram

A perfboard on the same idea as 8-1 (no attenuator; the DC-blocking C2 stays).

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/perfboard/02-input-output-return-loss.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Built on perfboard (amplifier, no attenuator)
parts:
  J1: sma/female-edge a10 09
  C1: capacitor c10 e10 100n
  R1: resistor f12 f10 8k2
  R2: resistor h10 h7 3k9
  BAT: battery d12 a12 5
  Q1: transistor l9 k9 j9
  Rc: resistor k12 k10 270
  Re: resistor l8 l5 200
  Ce: capacitor n8 n5 10u
  C2: capacitor o10 q10 100n
  J2: sma/female-edge x10 y9
wires:
  - a10 -- c10
  - e10 -- f10
  - f10 -- h10
  - h10 -- j10
  - j10 -- j9
  - d12 -- f12 red
  - f12 -- k12 red
  - k10 -- k9
  - k10 -- o10
  - q10 -- x10
  - l9 -- l8
  - l8 -- n8
  - l5 -- n5 black
  - a12 -- a11 black
  - a11 -- 011 black
  - 09 -- b9 black
  - b9 -- b5 black
  - b5 -- h5 black
  - h7 -- h5 black
  - h5 -- l5 black
  - y9 -- s9 black
  - s9 -- s5 black
  - s5 -- n5 black
```

</details>

- C2 (the output coupling capacitor) stays in the same place as in 8-1. At the measured frequencies the
  reactance of C2 is small, and from J2 the collector (Rc) is seen almost as it is.
  Removing C2 puts the collector's roughly 3.9 V DC onto the NanoVNA port, so do not remove it

## Sweep settings

The instrument is the VNA. The figures of this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz to 300 MHz |
| Points | 201 |
| Calibration | SOLT |
| Display | Log Mag of S11 |

The **screen you should see** on the **input side** (J1 = CH0, J2 on the Load). A model built from the equivalent circuit above
(bias resistors 2.64 kΩ, r<sub>bb′</sub>, r<sub>π</sub>, 346 pF).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/vna/02-input-output-return-loss-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 201
title: Fig. 3 Input S11 — nears 50 Ω as frequency rises (equiv.)
dut:
  - shunt R 2k64
  - series R 50
  - shunt R 1k2
  - shunt C 346p
  - open
traces:
  - S11 logmag
  - S11 smith
markers:
  - 30M
  - 100M
  - 300M
```

</details>

The **screen you should see** on the **output side** (board turned around, J2 plugged into CH0, J1 on the Load).
Rc 270 Ω, the 1 kΩ of feedback and C<sub>µ</sub> 2 pF in parallel (**an equivalent circuit that holds above 30 MHz**).
Sweep and markers are the same as Fig. 3.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/vna/02-input-output-return-loss-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-300M 201
title: Fig. 4 Output Z (flipped), R 211 to 129 Ω, X capacitive
dut:
  - shunt R 270
  - shunt R 1k
  - shunt C 2p
  - open
traces:
  - S11 r
  - S11 x
  - S11 smith
markers:
  - 30M
  - 100M
  - 300M
```

</details>

- The input side is −1.2 dB at 1 MHz (strong reflection), but falls to −8 dB at 10 MHz and −27 dB at 100 MHz.
  On the Smith chart it is an arc in the capacitive lower half moving from the right toward the center.
  It moves toward the center not because it is matched, but because r<sub>bb′</sub> happens to be close to 50 Ω
- The output side is almost flat around S11 −4.1 dB above 30 MHz. In the Log Mag of S11 it sticks near the top
  of the frame and the change cannot be read, so Fig. 4 is drawn with R and X (Ω). R falls slowly from 211 Ω at 30 MHz,
  and at 300 MHz the capacitance of C<sub>µ</sub> pulls it to 129 − j104 Ω, toward the capacitive side
- The equivalent circuit of Fig. 4 does not hold below 10 MHz, where the 1 kΩ of feedback has not fully taken effect yet
  (at 1 MHz the complete model gives 267 Ω, S11 −3.3 dB; see the table below)

## Values to check

Calculated values (hybrid-π model; the opposite side of the exit or entrance is terminated with 50 Ω). At 30, 100 and 300 MHz the
input S11 and Z are the marker readings of Fig. 3 and the output Z those of Fig. 4 (the output S11 is calculated from that Z); 1 and 10 MHz are values of the complete model (including the feedback g<sub>m</sub>).

| Frequency | S11 (input, J1) | Input Z | S11 (output, J2 flipped) | Output Z |
| --- | --- | --- | --- | --- |
| 1 MHz | −1.19 dB | 237 − j339 Ω | −3.29 dB | 267 − j14 Ω |
| 10 MHz | −7.98 dB | 52 − j44 Ω | −3.96 dB | 220 − j26 Ω |
| 30 MHz | −16.65 dB | 49.3 − j14.8 Ω | −4.16 dB | 211 − j17 Ω |
| 100 MHz | −26.82 dB | 49.1 − j4.4 Ω | −4.15 dB | 198 − j53 Ω |
| 300 MHz | −35.09 dB | 49.1 − j1.5 Ω | −4.01 dB | 129 − j104 Ω |

- The input reflection gets smaller higher up because C<sub>π</sub> (set by f<sub>T</sub>) shorts the inside of the base.
  **In a real part with a larger f<sub>T</sub> (the 80 MHz of the datasheet is the minimum), C<sub>π</sub> is
  smaller, and the fall of the reflection moves to higher frequencies than in the table**
- **The input at low frequencies, and the output at every frequency, are not matched to 50 Ω** (mismatch). This is typical of a single-stage
  common emitter amplifier, and the matching circuits of 7-4 and 8-16 bring it close to 50 Ω
- The NanoVNA has no menu that reads S22 directly. **Physically turning the board around and measuring again
  as S11** is the only way (a reversible fixture like the one in 3-1 makes it easier)

## Verification with LTspice

`sim/02-input-output-return-loss.cir` puts the `dut:` models of the figures through an LTspice AC analysis (50 Ω source and 50 Ω termination. The default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 30 MHz | S11 | −16.65 dB | −16.65 dB | Agrees |
| Fig. 3 | 100 MHz | S11 | −26.82 dB | −26.82 dB | Agrees |
| Fig. 3 | 300 MHz | S11 | −35.09 dB | −35.09 dB | Agrees |
| Fig. 4 | 30 MHz | R / X | 211.2 Ω / −16.9 Ω | 211.2 Ω / −16.9 Ω | Agrees |
| Fig. 4 | 100 MHz | R / X | 198.4 Ω / −53.0 Ω | 198.4 Ω / −53.0 Ω | Agrees |
| Fig. 4 | 300 MHz | R / X | 129.4 Ω / −103.7 Ω | 129.4 Ω / −103.7 Ω | Agrees |

All six points agree with the figure readings.

The complete version of the same hybrid-π model (C<sub>π</sub> = 327 pF of `sim/04-bias-tee-transistor-hybrid-pi.cir`, the same as 8-4, with the bias resistors, the 270 Ω collector resistor, R<sub>e</sub> and C<sub>e</sub> added) was solved with LTspice and compared with the table. It is not a measurement.

| Frequency | Input S11 (text) | S11 (LTspice) | Input Z (text) | Z (LTspice) | Output S22 (text) | S22 (LTspice) | Output Z (text) | Z (LTspice) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 MHz | −1.19 dB | −1.18 dB | 237 − j339 Ω | 238 − j343 Ω | −3.29 dB | −3.32 dB | 267 − j14 Ω | 264 − j15 Ω |
| 10 MHz | −7.98 dB | −7.89 dB | 52 − j44 Ω | 52 − j45 Ω | −3.96 dB | −4.00 dB | 220 − j26 Ω | 218 − j26 Ω |
| 30 MHz | −16.65 dB | −16.54 dB | 49.3 − j14.8 Ω | 49.4 − j14.9 Ω | −4.16 dB | −4.18 dB | 211 − j17 Ω | 209 − j24 Ω |
| 100 MHz | −26.82 dB | −26.72 dB | 49.1 − j4.4 Ω | 49.1 − j4.5 Ω | −4.15 dB | −4.19 dB | 198 − j53 Ω | 196 − j54 Ω |
| 300 MHz | −35.09 dB | −35.04 dB | 49.1 − j1.5 Ω | 49.1 − j1.5 Ω | −4.01 dB | −4.05 dB | 129 − j104 Ω | 129 − j102 Ω |

</details>

S11 agrees within 0.1 dB. The input S11 at 30, 100 and 300 MHz and the output Z are values of the simplified equivalent circuits of Fig. 3 and Fig. 4 (with the Miller effect of C<sub>µ</sub> lumped into one capacitance), and a difference of 0.1 dB and a few Ω from the complete model remains (the output X at 30 MHz is −17 Ω in Fig. 4 against −24 Ω in the complete model). The shape and the order of magnitude (the input approaches 50 Ω higher up; the output is capacitive around 200 Ω) do not change.

## Sources

Original work. The f<sub>T</sub> (minimum) and C<sub>ob</sub> of the 2SC1815 are datasheet values. The hybrid-π model is
the same as 8-4 (from standard electronic-circuit textbooks).

See also: [Hybrid-pi model (Wikipedia)](https://en.wikipedia.org/wiki/Hybrid-pi_model), [Return loss (Wikipedia)](https://en.wikipedia.org/wiki/Return_loss)
