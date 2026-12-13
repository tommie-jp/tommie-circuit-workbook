---
book: nanovna
chapter: 8
id: 8-1
title: Amplifier S21 (Gain vs Frequency)
tier: 50
source: 自作
board: PF
device: H4
ja: fe8ee6413be4c3eee78e91b6fa65cf1970ef57ba
---

# 8-1 Amplifier S21 (Gain vs Frequency)

Measure the gain of a small-signal amplifier (one 2SC1815 stage) with S21. **An amplifier produces power
(it is not a passive part), so the `dut:` of the fence in this book (only a cascade of R, L, C and
transmission lines) cannot draw a screen with gain.** Here the figure shows what it can draw
(the reference screen of the attenuator alone), and the actual reading with the gain added is given by calculation.

**Watch the maximum input of CH1**: as covered in 0-3, the power you may put into CH1 of the NanoVNA has
an upper limit, and going over it breaks the instrument. If the amplifier output goes straight into CH1, it is higher than
the NanoVNA's own output level by the gain and may reach the limit. **Always put an attenuator between the amplifier output
and CH1** (here a 10 dB pad, the same idea as 3-5).

## Equations checked in this experiment

**Av = (Rc ∥ R_L) / re′**, **re′ = 26 mV / Ic** (midband gain of a common emitter stage with the emitter bypassed
by a large capacitor). R_L is the load connected beyond the collector,
here the 50 Ω system (the entrance of the output attenuator, 50.3 Ω). **The gain is set not by Rc alone but by
its value in parallel with the 50 Ω load**.

Bias: Vcc = 5 V, R1 = 8.2 kΩ, R2 = 3.9 kΩ, Re = 200 Ω, Rc = 270 Ω
(calculated with h<sub>FE</sub> = 200).

Vb ≈ 1.56 V (down from the divider's 1.61 V by the base current), Ve = Vb − 0.7 = 0.86 V,
Ic ≈ Ve / Re = 4.3 mA, re′ = 26 mV / 4.3 mA ≈ 6.1 Ω.
The collector DC is Vc = 5 − 4.3 mA × 270 Ω ≈ 3.85 V (Vce ≈ 3.0 V).

Rc ∥ R_L = 270 ∥ 50.3 ≈ 42.4 Ω, so **Av = 42.4 / 6.1 ≈ 7.0 times ≈ 16.9 dB**
(base-to-collector voltage gain, calculated value, midband).

S21 comes out larger than this. The Z of the amplifier input (R1 ∥ R2 ∥ h<sub>FE</sub>re′ ≈ 830 Ω) is
much higher than 50 Ω, so the base gets almost twice the voltage of the incoming wave
(2 × 830 / (830 + 50) = 1.89 times, +5.5 dB).
**Rough guide for S21 at low frequency ≈ 16.9 + 5.5 ≈ 22.4 dB**.

**The gain falls as the frequency rises**. Calculated with the same hybrid-π (pi) **equivalent circuit** as 8-2 and 8-4
(g<sub>m</sub> = Ic / 26 mV = 0.165 S, r<sub>π</sub> 1.2 kΩ, C<sub>π</sub> = g<sub>m</sub> / (2π f<sub>T</sub>) ≈ 330 pF
(f<sub>T</sub> 80 MHz), C<sub>µ</sub> (mu) 2 pF, r<sub>bb′</sub> 50 Ω, r<sub>o</sub> 23 kΩ),
C<sub>π</sub> (and C<sub>µ</sub>, enlarged by the Miller effect) gradually shorts the base at AC, and
**S21 drops 3 dB from 22.0 dB at the low end by 5 MHz, and is 6.4 dB at 30 MHz** (calculated values).
The 22.0 dB at the low end is 0.4 dB below the rough guide above because of r<sub>bb′</sub> and r<sub>o</sub>.
f<sub>T</sub> 80 MHz is the minimum in the datasheet, so a real part often extends to higher frequencies
(with f<sub>T</sub> 200 MHz the 3 dB drop is at 12 MHz, and 13.3 dB at 30 MHz).

**Upper limit of the output swing**: the collector current cannot go below 0, so the swing without clipping is
Ic × (Rc ∥ R_L) = 4.3 mA × 42.4 Ω ≈ **0.18 V (one-sided amplitude)**. The power it can deliver into 50 Ω is
at most **about −5 dBm**, and at CH1 beyond the attenuator (10 dB) **about −15 dBm**.
That is well below the rough guide of 0-3 (do not put a signal much above 0 dBm into CH1).
In terms of the input, clipping starts when the base goes above 26 mV (about −27 dBm in the wave coming from CH0).
If the CH0 output is larger than this, the gain reads small; then add an attenuator (20 dB or so) on the input side
as well and include it in the calibration.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/circuit/01-amplifier-s21.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 2SC1815 single stage + output attenuator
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
  PR1: resistor 10,2 10,5 100
  PR2: resistor 10,2 12,2 68
  PR3: resistor 12,2 12,5 100
  J2: sma 14,2 CH1
  GJ1: ground 2,4
  GBAT: ground 1,5
  GR2: ground 6,5
  GRE: ground 8,6
  GCE: ground 9,6
  GPR1: ground 10,5
  GPR3: ground 12,5
  GJ2: ground 14,3
wires:
  - J1.1 -- 4,3
  - J1.2 -- 2,4
  - 1,1 -- 6,1 -- 8,1
  - 6,3 -- Q1.B
  - Q1.C |- 8,2
  - Q1.E |- 8,4
  - 8,4 -- 9,4
  - 8,6 -- 9,6
  - 12,2 -- 14,2 -- J2.1
  - J2.2 -- 14,3
```

</details>

- The collector resistor Rc (270 Ω) of Q1 and the 50 Ω beyond it, in parallel, set the gain. The emitter's Re (200 Ω) is
  bypassed by Ce (10 µF) so that it is shorted at AC; it only stabilizes the DC operating point
- PR1, PR2 and PR3 at the output are a 10 dB (calculated 9.6 dB) π attenuator
  (100 Ω, 68 Ω, 100 Ω, the same design as 8-3). The signal passes through it before CH1

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/perfboard/01-amplifier-s21.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 27x9
  slots: on
title: Fig. 2 Built on perfboard (amplifier + attenuator)
parts:
  J1: sma/female-edge e1 f0
  C1: capacitor e3 e5 100n
  R1: resistor c6 e6 8k2
  R2: resistor e8 h8 3k9
  BAT: battery c4 c1 5
  Q1: transistor f12 f11 f10
  Rc: resistor c11 e11 270
  Re: resistor g12 i12 200
  Ce: capacitor g14 i14 10u
  C2: capacitor e15 e17 100n
  PR1: resistor e19 h19 100
  PR2: resistor e20 e22 68
  PR3: resistor e23 h23 100
  J2: sma/female-edge e26 f27
wires:
  - e1 -- e3
  - e5 -- e6
  - e6 -- e8
  - e8 -- e10
  - e10 -- f10
  - c4 -- c6 red
  - c6 -- c11 red
  - e11 -- f11
  - e11 -- e15
  - f12 -- g12
  - g12 -- g14
  - e17 -- e19
  - e19 -- e20
  - e22 -- e23
  - e23 -- e25
  - e25 -- e26
  - c1 -- d1 black
  - d1 -- d0 black
  - f0 -- f2 black
  - f2 -- h2 black
  - h2 -- h8 black
  - h8 -- i8 black
  - i8 -- i12 black
  - i12 -- i14 black
  - i14 -- i19 black
  - i19 -- h19 black
  - h19 -- h23 black
  - f27 -- f25 black
  - f25 -- h25 black
  - h25 -- h23 black
```

</details>

- Q1 is a TO-92 on a breakout board (`transistor` has 3 pins). Wire it to the pin order of the real
  2SC1815 (1 = E, 2 = C, 3 = B)
- Vcc is 5 V (5 V from USB, or 4.5 V from three AA batteries). At 4.5 V, Ic ≈ 3.5 mA and
  S21 is about 1.6 dB smaller at 1 MHz (calculated value; at 30 MHz it hardly changes)

## Sweep settings

The instrument is the VNA. The figures of this book are drawn for the NanoVNA-H4, and the standard LiteVNA64 measures with the same procedure. The AD3 and the oscilloscope are not used (an exercise that looks at S-parameters).

| Item | Value |
| --- | --- |
| Range | 1 MHz to 30 MHz (from where the gain is flat to where it falls off with f<sub>T</sub>) |
| Points | 61 |
| Calibration | SOLT (before the attenuator) |
| Display | Log Mag of S21 |

The screen that **checks the S21 of the output attenuator alone before the amplifier goes in**
(gain cannot be drawn, so look at this reference first).

![NanoVNA screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/03-nanovna/08-amplifiers/vna/01-amplifier-s21.svg)

<details><summary>Figure source (vna fence)</summary>

```vna
# NanoVNA screen (tommie-fence vna fence)
device: h4
sweep: 1M-30M 61
title: Fig. 3 S21 of the output attenuator alone (reference)
dut:
  - shunt R 100
  - series R 68
  - shunt R 100
traces:
  - S21 logmag
markers:
  - 1M
  - 5M
  - 10M
  - 30M
notes:
  - text 3M -30dB: Reference −9.63 dB. With the amp, +12.3 dB at 1 MHz (calc.)
```

</details>

- The attenuator alone is constant regardless of frequency (−9.63 dB, calculated value). **Confirm this reference
  first**, then add the amplifier in front of the attenuator
- The markers are the four frequencies of the table below. After adding the amplifier, read with the same markers
- With the amplifier added, the actual CH1 reading should be "amplifier gain − attenuator loss",
  but **this fence cannot draw a screen with gain** (the table of values to check
  gives the calculated values)

## Values to check

Calculated values (hybrid-π equivalent circuit, f<sub>T</sub> 80 MHz. The CH1 side is the attenuator + 50 Ω).

| Frequency | Attenuator alone | S21 of the amplifier alone | Amplifier + attenuator (CH1 reading) |
| --- | --- | --- | --- |
| 1 MHz | −9.63 dB | +21.9 dB | **+12.3 dB** |
| 5 MHz | −9.63 dB | +19.1 dB | +9.4 dB |
| 10 MHz | −9.63 dB | +15.1 dB | +5.5 dB |
| 30 MHz | −9.63 dB | +6.4 dB | −3.2 dB |

| Item | Value | What it shows |
| --- | --- | --- |
| Rough guide for S21 at low frequency | +22.4 dB | the 16.9 dB of (Rc ∥ 50 Ω) / re′ plus +5.5 dB for the high Z of the input |
| Frequency of the 3 dB drop | about 5 MHz | where C<sub>π</sub> starts to short the base (for f<sub>T</sub> 80 MHz) |
| Upper limit of the power reaching CH1 | about −15 dBm | where the output clips (−5 dBm) minus the 10 dB of the attenuator |

- +12.3 dB means the signal enters CH1 **stronger** than the NanoVNA's output level.
  This 5 V single-stage amplifier can put out only about −5 dBm before clipping, but
  so that the same procedure works for bigger amplifiers, **do not remove the attenuator during the measurement**
- The gain starts to fall from a few MHz, and at 30 MHz it loses to the 10 dB of the attenuator and S21 goes below 0 dB
  (in this model). **If the real f<sub>T</sub> is higher, the start of the fall moves to a higher frequency than in the table**.
  The measured 3 dB frequency gives an idea of f<sub>T</sub>
- At still higher frequencies (such as the MMIC LNA of 8-6), a different part with a higher f<sub>T</sub> is needed

## Verification with LTspice

`sim/01-amplifier-s21.cir` puts the `dut:` model of the figure through an LTspice AC analysis (50 Ω source and 50 Ω termination. The default series resistance LTspice gives an inductor is fixed at 1 µΩ).
This compares ideal models with each other; it is not a measurement.

<details><summary>Results table</summary>

| Figure | Frequency | Item | Figure reading | LTspice | Verdict |
| --- | --- | --- | --- | --- | --- |
| Fig. 3 | 1 MHz | S21 | −9.63 dB | −9.63 dB | Agrees |
| Fig. 3 | 5 MHz | S21 | −9.63 dB | −9.63 dB | Agrees |
| Fig. 3 | 10 MHz | S21 | −9.63 dB | −9.63 dB | Agrees |
| Fig. 3 | 30 MHz | S21 | −9.63 dB | −9.63 dB | Agrees |

All four points agree with the figure readings.

The gain of the amplifier itself cannot be expressed by the `dut:` of the figure (it contains a transistor), so `sim/01-amplifier-s21-hybrid-pi.cir` holds the same hybrid-π model as 8-4, solved with LTspice.
The model uses C<sub>π</sub> = g<sub>m</sub> / (2π f<sub>T</sub>) − C<sub>µ</sub> (327 pF), to match the frequency where |h<sub>fe</sub>| = 1 to f<sub>T</sub> = 80 MHz. It is not a measurement.

| Frequency | Amplifier alone (text) | Amplifier alone (LTspice) | Amplifier + attenuator (text) | Amplifier + attenuator (LTspice) | Verdict |
| --- | --- | --- | --- | --- | --- |
| 1 MHz | +21.9 dB | +21.8 dB | +12.3 dB | +12.2 dB | Agrees (within 0.1 dB) |
| 5 MHz | +19.1 dB | +19.1 dB | +9.4 dB | +9.5 dB | Agrees |
| 10 MHz | +15.1 dB | +15.1 dB | +5.5 dB | +5.5 dB | Agrees |
| 30 MHz | +6.4 dB | +6.5 dB | −3.2 dB | −3.2 dB | Agrees |

</details>

The low-frequency rough guide of +22.4 dB is an arithmetic value: (R<sub>c</sub> ∥ 50 Ω) / r<sub>e</sub>′ = 42.2 Ω / 6.05 Ω = 6.97 times (16.9 dB) plus +5.5 dB because the 50 Ω of the input is small compared with r<sub>π</sub>. It differs by 0.6 dB from LTspice's +21.8 dB at 1 MHz (shaved a little by r<sub>bb′</sub> and C<sub>1</sub>). It is the value of the rough-guide table; the reading at 1 MHz is +21.8 dB.

## Sources

Original work. The f<sub>T</sub> (minimum 80 MHz) and C<sub>ob</sub> of the 2SC1815 are datasheet values. The hybrid-π model is
the same as 8-4 (from standard electronic-circuit textbooks).

See also: [Hybrid-pi model (Wikipedia)](https://en.wikipedia.org/wiki/Hybrid-pi_model), [S-parameters (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Sパラメータ)
