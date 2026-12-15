---
book: nanovna
chapter: 8
id: 8-4
title: S-Parameters of a Transistor with Bias Tees
tier: 100
source: 自作
board: PF
device: H4
ja: a3d2206aa91310163fcd185422f68023e2d9d08c
---

# 8-4 S-Parameters of a Transistor with Bias Tees

The amplifier of 8-1 gave the S21 of a "circuit" including Rc, Re and the bias resistors. Here we measure the S-parameters of
**the transistor (2SC1815) itself**. The emitter goes straight to GND, and the base and collector get their DC through
**bias tees** (a pair of a coil that passes only DC and a capacitor that passes
only AC). That keeps DC out of the NanoVNA ports (construction in Fig. 1 and Fig. 2).

The measurement goes in two stages. **First the bias tees alone** (a wire in place of the transistor), to confirm that they do not disturb the signal;
then plug in the transistor and measure S11 and S21.

This exercise looks at S-parameters, so the AD3 and oscilloscope figures are not used (vna figures instead).

## Equations checked in this experiment

Small-signal model of the transistor (hybrid-π (pi), an **equivalent circuit**):

| Element | Equation | Value (Ic = 4.3 mA, calculated) |
| --- | --- | --- |
| g<sub>m</sub> | Ic / 26 mV | 0.165 S |
| r<sub>π</sub> | h<sub>FE</sub> / g<sub>m</sub> | 1.2 kΩ (h<sub>FE</sub> = 200) |
| C<sub>π</sub> | g<sub>m</sub> / (2π f<sub>T</sub>) | 330 pF (f<sub>T</sub> = 80 MHz) |
| C<sub>µ</sub> (mu) | C<sub>ob</sub> of the datasheet | 2 pF |
| r<sub>bb′</sub> | typical value of the datasheet | 50 Ω |
| r<sub>o</sub> | V<sub>A</sub> / Ic | about 23 kΩ (Early voltage V<sub>A</sub> assumed to be 100 V) |

- **S21 at low frequency ≈ 2 g<sub>m</sub> × 50 Ω = 16.5 times = 24.3 dB** (the base input is
  much higher than 50 Ω, so the base gets about twice the incoming wave). r<sub>bb′</sub> shaves off
  a little, giving 23.5 dB at 1 MHz (calculated value)
- As the frequency rises, C<sub>π</sub> gradually shorts the base, and **S21 falls by 20 dB per decade from about
  10 MHz**. Past f<sub>T</sub> (80 MHz) it goes below 0 dB
- The input Z shows r<sub>π</sub> ∥ C<sub>π</sub> at low frequencies, and at high frequencies
  C<sub>π</sub> shorts and **only r<sub>bb′</sub> (50 Ω)** is left. So S11 gets smaller as the frequency rises (it looks matched)

f<sub>T</sub> is the minimum of the datasheet (80 MHz); r<sub>bb′</sub> and C<sub>ob</sub> are typical values. The f<sub>T</sub> of a real part is
often higher, and the start of the S21 fall moves to a higher frequency too.

**Bias**: RB = 200 kΩ to the base gives Ib = (5 − 0.7) V / 200 kΩ = 21.5 µA and
Ic = h<sub>FE</sub> × Ib = 4.3 mA (the same operating point as 8-1). h<sub>FE</sub> varies, so
read the voltage across Rs (100 Ω) on the collector side with a multimeter (0.43 V for 4.3 mA) to confirm.
If it is off, change RB within E24 (240 kΩ or 300 kΩ if Ic is too large). Vce = 5 − 0.43 ≈ 4.6 V.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/circuit/04-bias-tee-transistor.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Two bias tees supply DC to the 2SC1815
parts:
  BAT: battery 1,1 1,7 5 l=$\mathrm{BAT}$
  Cd: capacitor 2,1 2,3 10u
  J1: sma 3,5 mirror CH0
  C1: capacitor 4,5 5,5 0.1u
  RB: resistor 6,1 6,3 200k
  L1: inductor 6,3 6,5 100u
  Q1: npn 8,5
  Rs: resistor 10,1 10,2 100
  L2: inductor 10,2 10,4 100u
  C2: capacitor 11,4 12,4 0.1u
  J2: sma 14,4 CH1
  GBAT: ground 1,7
  GCd: ground 2,3
  GJ1: ground 3,6
  GQ1: ground 8,7
  GJ2: ground 14,5
wires:
  - 1,1 -- 2,1 -- 6,1 -- 10,1
  - J1.1 -- 4,5
  - J1.2 -- 3,6
  - 5,5 -- 6,5 -- Q1.B
  - Q1.E |- 8,7
  - Q1.C |- 10,4
  - 10,4 -- 11,4
  - 12,4 -- 14,4 -- J2.1
  - J2.2 -- 14,5
```

</details>

- C1 and L1 are the input bias tee, C2 and L2 the output bias tee. The capacitors (0.1 µF)
  block DC and pass AC; the coils (100 µH) pass DC and block AC
- **The emitter goes straight to GND** (no Re or Ce as in 8-1; only the transistor is to be measured).
  The operating point is set by RB alone, and the spread of h<sub>FE</sub> shows up directly in Ic
- Cd (10 µF) drops the 5 V line to GND at AC. The upper ends of RB and Rs are GND at AC

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/perfboard/04-bias-tee-transistor.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  slots: on
title: Fig. 2 Built on perfboard (two bias tees + 2SC1815)
parts:
  J1: sma/female-edge a10 09
  BAT: battery d16 a16 5
  Cd: capacitor e15 e14 10u
  C1: capacitor c10 e10 100n
  RB: resistor g16 g13 200k
  L1: inductor h13 h10 100u
  Q1: transistor l9 k9 j9
  Rs: resistor n16 n13 100
  L2: inductor m13 m10 100u
  C2: capacitor o10 q10 100n
  J2: sma/female-edge x10 y9
wires:
  - d16 -- e16 red
  - e16 -- g16 red
  - g16 -- n16 red
  - e15 -- e16 red
  - a16 -- a14 black
  - a14 -- a11 black
  - a11 -- 011 black
  - e14 -- a14 black
  - a10 -- c10
  - e10 -- h10
  - h10 -- j10
  - j10 -- j9
  - g13 -- h13
  - k10 -- k9
  - k10 -- m10
  - m13 -- n13
  - m10 -- o10
  - q10 -- x10
  - 09 -- b9 black
  - b9 -- b6 black
  - b6 -- l6 black
  - l6 -- u6 black
  - l9 -- l6 black
  - y9 -- u9 black
  - u9 -- u6 black
```

</details>

- Q1 is a TO-92 on a breakout board, as in 8-1. Match the pins to the real part (1 = E, 2 = C, 3 = B).
  **Keep the run from the emitter (l9) to the GND line (row 6) short and wide**. The
  inductance here lowers the gain directly
- L1 and L2 are axial 100 µH coils. They are **630 Ω at 1 MHz** and put almost no
  load on the 50 Ω signal line
- 5 V is on row 16 at the top (red), GND on row 6 at the bottom (black). The battery − goes to the shell of J1 (011),
  and the lower arm of the shell (09) connects to row 6 (the two arms of J1 are the same metal piece)

## Sweep settings

| Item | Value |
| --- | --- |
| Range | 1 MHz to 150 MHz |
| Points | 150 |
| Calibration | SOLT. Put a **20 dB pad** (as in the figure of 0-3) at the end of the CH0 cable and calibrate at the end of the pad |
| Display | Fig. 3: Log Mag of S21 and S11. Fig. 4: Log Mag and Smith of S11 |

**Why a pad goes on the input**: at 1 MHz this transistor amplifies by 23.5 dB.
To measure it as a small signal, keep the base swing to a few mV (near 26 mV the waveform distorts and
S21 reads small). Lowering the CH0 output by 20 dB keeps it there. **If S21 reads the same with 10 dB more pad, the measurement is small-signal**.

The **screen you should see** with **the bias tees alone** (Q1 removed, j10 and k10 joined with a wire).
Each coil has a winding capacitance (assumed 3 pF) in parallel.

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/vna/04-bias-tee-transistor-1.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-150M 150
title: Fig. 3 Bias tees only, S21 0 dB, S11 < −20 dB to 100 MHz
dut:
  - series C 100n
  - shunt L 100u cp 3p
  - shunt L 100u cp 3p
  - series C 100n
traces:
  - S21 logmag 10dB
  - S11 logmag
markers:
  - 1M
  - 9.2M
  - 150M
notes:
  - text 60M -60dB: S21 is 0 dB, on the top edge of the frame
```

</details>

- At 1 MHz the two coils (50 µH in parallel, 314 Ω), and at 150 MHz the winding capacitance (6 pF for the two), let a little of the signal escape to GND. S21 drops by less than 0.1 dB everywhere, so
  **in this range the bias tees hardly disturb the measurement** (above 100 MHz, where S11 goes over −20 dB,
  read it as "just short of the limit of the fixture", as in 3-6)
- 9.2 MHz is the self-resonance of the coil (100 µH and 3 pF). Here the coil's Z is highest and
  S11 is smallest

**The input side after the transistor is plugged in** (S11). The **screen you should see** for an **equivalent circuit**
built from the parts of the hybrid-π that affect the input
(r<sub>bb′</sub>, r<sub>π</sub>, C<sub>π</sub> and the 18 pF of the Miller effect of C<sub>µ</sub>).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/vna/04-bias-tee-transistor-2.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-150M 150
title: Fig. 4 Base S11 — nears 50 Ω as frequency rises (equiv.)
dut:
  - series R 50
  - shunt R 1k2
  - shunt C 348p
  - open
traces:
  - S11 logmag
  - S11 smith
markers:
  - 5M
  - 30M
  - 100M
```

</details>

- At 5 MHz C<sub>π</sub> and r<sub>π</sub> are still visible: 57 Ω − j91 Ω (S11 −3.8 dB). At 100 MHz
  C<sub>π</sub> is almost a short, only the 50 Ω of r<sub>bb′</sub> is left, and S11 is −27 dB
- On the Smith chart it is **an arc in the capacitive lower half going from the right toward the center**. It moves toward the center
  not because it was matched, but because r<sub>bb′</sub> happens to be close to 50 Ω
- The S21 (gain) screen cannot be drawn because the fence model has no element with gain (calculated values in the table below)

## Values to check

Calculated values (the hybrid-π model of the table in "Equations checked in this experiment", input and output both terminated with 50 Ω).

| Frequency | S11 | S21 | S12 (flipped) | S22 (flipped) |
| --- | --- | --- | --- | --- |
| 1 MHz | −0.87 dB | +23.5 dB | −58.9 dB | −0.07 dB |
| 5 MHz | −3.75 dB | +20.6 dB | −47.8 dB | −0.45 dB |
| 30 MHz | −16.5 dB | +7.95 dB | −44.9 dB | −0.89 dB |
| 100 MHz | −26.8 dB | −2.41 dB | −44.8 dB | −0.91 dB |

| Bias tees alone | 1 MHz | 9.2 MHz | 150 MHz |
| --- | --- | --- | --- |
| S21 | −0.01 dB | 0.00 dB | −0.09 dB |
| S11 | −26.6 dB | −49.2 dB (self-resonance) | −17.1 dB |

- S21 falls by 12.7 dB from 5 MHz to 30 MHz. The product of the frequency and the S21
  ratio is almost constant (the idea behind f<sub>T</sub>)
- Measure S12 and S22 by **turning the perfboard around** and plugging J2 into CH0 and J1 into CH1 instead
  (the NanoVNA measures only the one direction CH0 → CH1, as in 8-2). S12 is the amount that leaks backward through
  C<sub>µ</sub>; S22 looks at the high Z of the collector (almost total reflection). **With all four,
  8-5 can calculate the stability (K factor)**
- After measuring, save the data as Touchstone and put it alongside. The two `.s2p` files of the front and the reverse give the four S-parameters

## Verification with LTspice

`sim/04-bias-tee-transistor.cir` puts the `dut:` models of the figures through an LTspice AC analysis (50 Ω source and 50 Ω termination. The default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 1 MHz | S21 / S11 | −0.01 dB / −26.59 dB | −0.01 dB / −26.59 dB | Agrees |
| Fig. 3 | 9.2 MHz | S21 / S11 | 0.00 dB / −49.17 dB | 0.00 dB / −49.17 dB | Agrees |
| Fig. 3 | 150 MHz | S21 / S11 | −0.09 dB / −17.10 dB | −0.09 dB / −17.10 dB | Agrees |
| Fig. 4 | 5 MHz | S11 / Z | −3.75 dB / 56.9 Ω − j90.9 Ω | −3.75 dB / 56.9 Ω − j90.9 Ω | Agrees |
| Fig. 4 | 30 MHz | S11 / Z | −16.45 dB / 50.2 Ω − j15.2 Ω | −16.45 dB / 50.2 Ω − j15.2 Ω | Agrees |
| Fig. 4 | 100 MHz | S11 / Z | −26.81 dB / 50.0 Ω − j4.6 Ω | −26.81 dB / 50.0 Ω − j4.6 Ω | Agrees |

The `dut:` of Fig. 3 and Fig. 4 are equivalent circuits of parts of the setup; the table of S-parameters including the transistor was checked with the hybrid-π of `sim/04-bias-tee-transistor-hybrid-pi.cir` (C<sub>π</sub> = g<sub>m</sub> / (2π f<sub>T</sub>) − C<sub>µ</sub> = 327 pF, bias tees as ideal coupling). It is not a measurement.

| Frequency | S11 (text) | S11 (LTspice) | S21 (text) | S21 (LTspice) | S12 (text) | S12 (LTspice) | S22 (text) | S22 (LTspice) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 MHz | −0.87 dB | −0.86 dB | +23.5 dB | +23.5 dB | −58.9 dB | −58.9 dB | −0.07 dB | −0.07 dB |
| 5 MHz | −3.75 dB | −3.70 dB | +20.6 dB | +20.6 dB | −47.8 dB | −47.8 dB | −0.45 dB | −0.45 dB |
| 30 MHz | −16.5 dB | −16.4 dB | +7.95 dB | +7.95 dB | −44.9 dB | −44.9 dB | −0.89 dB | −0.88 dB |
| 100 MHz | −26.8 dB | −26.7 dB | −2.41 dB | −2.41 dB | −44.8 dB | −44.8 dB | −0.91 dB | −0.91 dB |

</details>

Only S11 comes out 0.05–0.1 dB smaller than the text (the S11 of the text is the value of the simplified equivalent circuit of Fig. 4). The rest agrees. With the RFC of the bias tee (100 µH) at its real value, S22 at 1 MHz moves to −0.28 dB and S21 to +23.4 dB (nothing changes above 5 MHz).

## Sources

Original work. The f<sub>T</sub> (minimum), C<sub>ob</sub> and r<sub>bb′</sub> of the 2SC1815 are datasheet values.
The hybrid-π model is from standard electronic-circuit textbooks.

See also: [Bias tee (Wikipedia)](https://en.wikipedia.org/wiki/Bias_tee), [Hybrid-pi model (Wikipedia)](https://en.wikipedia.org/wiki/Hybrid-pi_model)
