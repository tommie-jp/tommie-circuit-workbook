---
book: circuits
chapter: 2
id: 2-15
title: Two-Stage Amplifier with Negative Feedback
tier: 200
source: 自作
ja: 27d12a564cd96d5a2952875ceea173aac004c22d
---

# 2-15 Two-Stage Amplifier with Negative Feedback

Connecting two common-emitter stages multiplies the gains, to about 1000 times. But that 1000 moves by as much as 20 % with hFE and temperature,
and the output distorts once the input passes 1 mV. So part of the excess gain is spent on **negative feedback**, and the gain is set again by a ratio of resistors.

In this circuit the output (collector of Q2) is returned to the emitter of Q1 through `RF` (2.2 kΩ). A common-emitter stage inverts once,
so after two stages the output moves in the same direction as the input. It is returned to the emitter of Q1 (where moving in the same direction as the input reduces the gain), so the feedback is negative.

- The feedback fraction β (beta) is `RE1A` / (`RE1A` + `RF`) = 100 / 2300 ≈ 0.043
- If the gain without feedback (the **open-loop gain**) A is large, the overall gain approaches 1 / β = 1 + `RF` / `RE1A` = **23 times**.
  Exactly, it is A / (1 + Aβ), and the larger Aβ (the **loop gain**), the closer it is to 1 / β
- By the amount of the loop gain, the effect of hFE, the distortion and the narrowness of the bandwidth all become smaller. This is the negative feedback done inside one stage in 2-21, now applied across two stages

In this exercise, confirm on the oscilloscope that the circuit with feedback has a gain of 22 with the output in the same direction as the input, and compare gain and distortion with the feedback cut (J1 removed).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/circuit/15-two-stage-feedback.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Two-stage amp, output fed back via RF to Q1 emitter
parts:
  VCC: vcc 5,2 5V
  W1: sine 1,6 1,9 l=$\mathrm{W1}$
  M1: voltmeter 3,6 3,9 l=$\mathrm{CH1}$
  G1: ground 1,9
  CIN: capacitor 3,6 5,6 1u
  R1: resistor 5,2 5,6 33k
  R2: resistor 5,6 5,10 10k
  G2: ground 5,10
  RC1: resistor 8,2 8,4 4.7k
  Q1: npn 8,6
  RE1A: resistor 8,8 8,10 100
  RE1B: resistor 8,10 8,12 910
  G3: ground 8,12
  CE1: ecap 10,10 10,12 100u
  C12: capacitor 8,4 11,4 1u
  R3: resistor 12,2 12,5 20k
  R4: resistor 12,5 12,9 10k
  G4: ground 12,9
  RC2: resistor 14,2 14,4 2.2k
  Q2: npn 14,5
  RE2: resistor 14,7 14,9 1k
  G5: ground 14,9
  CE2: ecap 16,7 16,9 100u
  OUT: port 17,4
  M2: voltmeter 20,4 20,6 l=$\mathrm{CH2}$
  G6: ground 20,6
  CF: ecap 18,6 18,8 10u
  RF: resistor 13,14 10,14 2.2k
wires:
  - 1,6 -- 3,6
  - 1,9 -- 3,9
  - 5,2 -- 8,2
  - 8,2 -- 12,2
  - 12,2 -- 14,2
  - 5,6 -- Q1.B
  - 8,4 -- Q1.C
  - Q1.E -- 8,8
  - 8,10 -- 10,10
  - 8,12 -- 10,12
  - 11,4 |- 12,5
  - 12,5 -- Q2.B
  - 14,4 -- Q2.C
  - Q2.E -- 14,7
  - 14,7 -- 16,7
  - 14,9 -- 16,9
  - 14,4 -- 17,4
  - 17,4 -- 18,4
  - 18,4 -- 20,4
  - 18,4 -- 18,6
  - 18,8 -- 18,14
  - 18,14 -- 13,14
  - 10,14 -- 7,14
  - 7,14 -- 7,8
  - 7,8 -- 8,8
style:
  grid: on
  pitch: 1.2
```

</details>

The power supply in Fig. 1 is V+ (5 V) of the AD3. CH1 reads the input (W1) and CH2 the output (collector of Q2).

- **First stage (Q1)**: the divider `R1`/`R2` puts the base at about 1.15 V and the emitter at about 0.5 V, so I<sub>E1</sub> ≈ 0.5 V / 1.01 kΩ ≈ **0.5 mA**.
  The collector is at 5 − 0.5 mA × 4.7 kΩ ≈ **2.6 V**. As in 2-21 the emitter resistance is split in two, and only `RE1B` is bypassed by `CE1`.
  The feedback is returned to the top of the unbypassed `RE1A` (100 Ω)
- **Second stage (Q2)**: the same circuit as 2-3, I<sub>E2</sub> ≈ 0.93 mA and the collector at about **2.8 to 3.0 V**. It connects to the first stage through `C12`, so the operating points of the two stages are set separately
- **Blocking DC in the feedback**: `CF` (10 µF) keeps the DC of the output (about 2.8 V) from flowing into the emitter of Q1 (0.5 V). At 1 kHz it is 16 Ω, as good as not there
- **Open-loop gain**: the first stage is `RC1` ∥ (the 3.4 kΩ input of the second stage) ≈ 1.97 kΩ divided by (re1 50 Ω + `RE1A` 100 Ω), about 13 times;
  the second stage is 2.2 kΩ / re2 28 Ω ≈ 79 times. Multiplied, **about 1000 times**
- **With feedback**: the loop gain Aβ ≈ 1000 × 0.043 ≈ 44. The overall gain is 23 / (1 + 1/44) ≈ **22.5 times** (calculated value)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/breadboard/15-two-stage-feedback.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Two-stage amp, CF, RF, RE2, CE2 in lower block
board: full
parts:
  CIN: capacitor c5 c9 1uF
  R1: resistor a9 +t9 33k
  R2: resistor b9 b13 10k
  Q1: transistor d16(B) d17(C) d18(E) 2SC1815 cap=below
  RC1: resistor a17 +t17 4.7k
  RE1A: resistor c18 c21 100
  RE1B: resistor a21 -t21 910
  CE1: capacitor/electrolytic d21(+) d24(-) 100uF v=16V
  C12: capacitor c26 c30 1uF
  R3: resistor a30 +t30 20k
  R4: resistor b30 b34 10k
  Q2: transistor d38(B) d39(C) d40(E) 2SC1815 cap=below
  RC2: resistor a39 +t39 2.2k
  RE2: resistor j40 -b40 1k
  CE2: capacitor/electrolytic h40(+) h44(-) 100uF v=16V
  CF: capacitor/electrolytic g39(+) g35(-) 10uF v=16V
  RF: resistor h35 h30 2.2k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND, 1+, W1, 1-, 2+, 2-]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - AD.1+ -- a4 blue
  - e4 -- e5 blue
  - AD.W1 -- a5 yellow
  - AD.1- -- -t7 black
  - a13 -- -t13 black
  - e9 -- e16 orange
  - a24 -- -t24 black
  - b17 -- b26 orange
  - a34 -- -t34 black
  - e30 -- e38 orange
  - e39 -- f39 green
  - e40 -- f40 white
  - j44 -- -b44 black
  - i30 -- i18 white
  - e18 -- f18 white
  - -t62 -- -b62 black
  - AD.2+ -- b39 green
  - AD.2- -- -t45 black
```

</details>

Fig. 2 is a full-size breadboard. The two amplifier stages are lined up in the upper block, and the feedback `CF`/`RF` and the second-stage emitter parts `RE2`/`CE2` are in the lower block.
5 V goes from V+ (red) of the AD3 to the top + rail. **The bottom − rail is connected to the top − rail by the black wire at column 62**.

- Insert Q1 and Q2 in row d with the flat face away from you (B, C, E from the left, seen from the front). Row e is left free so that the wires crossing the gap can start there
- **First stage (columns 5–24)**: column 9, at the far end of `CIN` (`c5`–`c9`), is the base divider point. The orange wire `e9`–`e16` goes to B of Q1. `RE1A` goes from E (column 18) to column 21,
  and `RE1B` and `CE1` go from column 21 to GND
- **Between the stages**: from C of Q1 (column 17), the orange wire `b17`–`b26` and `C12` (`c26`–`c30`) lead to the second-stage base divider point (column 30). The orange wire `e30`–`e38` goes to B of Q2
- **Second stage (columns 30–44)**: `RC2` goes from C of Q2 (column 39) to the + rail, and 2+ of CH2 goes into `b39`. E of Q2 (column 40) is brought down with a white wire, and `RE2` and `CE2` go to the bottom − rail
- **Feedback**: C of Q2 is brought down with the green wire `e39`–`f39`, then through `CF` (+ on column 39), `RF` (`h35`–`h30`) and the white wire `i30`–`i18` back to column 18, the emitter of Q1 (column 18 joins the upper and lower blocks with `e18`–`f18`)

**Cutting the feedback (J1)**: remove the white wire `i30`–`i18`. Only `RE1A` remains on the emitter of Q1, and the circuit has the open-loop gain.

## Instrument settings

The instrument is the AD3 oscilloscope (to compare the size and direction of the input and output in the waveform). Set W1 to a 1 kHz, 44 mVpp sine wave. Set CH1 to 20 mV/div and CH2 to 200 mV/div,
and set the Offset of CH2 to −2.8 V to remove the DC. Set the time base to 200 µs/div and trigger on the rising edge of CH1.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/scope/15-two-stage-feedback.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 With feedback, 44 mVpp in, 0.97 Vpp out in phase
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 44mVpp, range: 20mV/div, position: 2.5div}
ch2: {wave: ch1 | gain 22, range: 200mV/div, position: -1.5div}
measure: [vpp, freq, phase]
```

</details>

CH2 in Fig. 3 is about 0.97 Vpp, about 22 times CH1. Its peaks and troughs line up with CH1, and the phase is 0°.

**Comparing with the feedback cut**: remove the white wire `i30`–`i18` and lower W1 to 1 mVpp (at 44 mVpp the output would exceed the supply range and its top and bottom would be flattened).
CH2 is about 1 Vpp, so the gain is about 1000. Pointing the Spectrum tool of WaveForms at CH2 at the same output of about 1 Vpp, the harmonics at 2 kHz and 3 kHz are
about 20 dB higher than with feedback (distortion factor 0.35 % → 3.7 %; LTspice values). 1 mVpp is at the small end of the Wavegen of the AD3, so noise stands out.
You may instead put a 10 kΩ and 100 Ω divider (1/101) between W1 and `CIN` and set W1 to 100 mVpp to make about 1 mVpp.

Sweeping 10 Hz–1 MHz with the Network Analyzer of the AD3, the gain with feedback is flat up to 1 MHz (−3 dB at 10 MHz in the model), and without feedback it falls at about 200 kHz.
The bandwidth widens by the amount of the loop gain.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1 | Resistor (1/4 W) | 33 kΩ |
| R2, R4 | Resistor (1/4 W) | 10 kΩ |
| R3 | Resistor (1/4 W) | 20 kΩ |
| RC1 | Resistor (1/4 W) | 4.7 kΩ |
| RE1A | Resistor (1/4 W) | 100 Ω (receives the feedback; not bypassed) |
| RE1B | Resistor (1/4 W) | 910 Ω |
| RC2, RF | Resistor (1/4 W) | 2.2 kΩ |
| RE2 | Resistor (1/4 W) | 1 kΩ |
| CIN, C12 | Film capacitor | 1 µF |
| CE1, CE2 | Electrolytic capacitor | 100 µF |
| CF | Electrolytic capacitor | 10 µF (+ toward the collector of Q2) |
| Q1, Q2 | NPN transistor | 2SC1815 |
| — | Power supply | V+ of the AD3 (5 V, about 2 mA) |

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Base / emitter / collector of Q1 | about 1.15 V / 0.53 V / 2.6 V | the operating point of the first stage |
| Base / collector of Q2 | about 1.64 V / 2.8 V | the operating point of the second stage (same as 2-3) |
| Gain with feedback (44 mVpp → CH2) | about 22 times (0.97 Vpp), same direction | close to 1 + `RF` / `RE1A` = 23 |
| Gain without feedback (1 mVpp → CH2) | about 1000 times | the open-loop gain |
| Distortion factor at 1 Vpp output (with / without feedback) | about 0.35 % / about 3.7 % | negative feedback cuts the distortion to about 1/10 |
| Gain with units of different hFE (with feedback) | almost the same (within 2 %) | the gain is set by a ratio of resistors |

## Verification with LTspice

`sim/15-two-stage-feedback.cir` reads the gain at 1 kHz and the −3 dB bandwidth with .ac, sweeping J1 in and out (`rj` at 1 mΩ and 1 GΩ) and hFE (`bf` at 120, 250, 400).
`sim/15-two-stage-feedback-tran.cir` applies the input that gives about 1 Vpp at the output and reads the operating point and the distortion factor (FFT of the last 10 periods, up to the 5th harmonic).
Q1 and Q2 are the same 2SC1815 substitute model as in 2-3, and hFE and the rest are assumptions (not a measurement).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Base / emitter / collector of Q1 | about 1.15 V / 0.5 V / 2.6 V | 1.15 V / 0.53 V / 2.56 V | Match |
| Base / collector of Q2 | about 1.64 V / 2.8 to 3.0 V | 1.64 V / 2.80 V | Match |
| Gain with feedback (hFE 120 / 250 / 400) | about 22.5 times | 21.7 / 22.1 / 22.2 times (2 % spread) | Match |
| Gain without feedback (hFE 120 / 250 / 400) | about 1000 times | 749 / 1016 / 1157 times (±21 % spread) | Match (moves a lot with hFE) |
| −3 dB with feedback (high side / low side) | above 1 MHz | 10.7 MHz / 34 Hz | Match |
| −3 dB without feedback (high side, hFE 250) | about 200 kHz | 212 kHz | The value in the text is read from LTspice |
| Distortion factor at 0.97 Vpp output (with feedback) | about 0.35 % | 0.35 % | The value in the text is read from LTspice |
| Distortion factor at 1.01 Vpp output (without feedback) | about 3.7 % | 3.73 % | The value in the text is read from LTspice |

</details>

The 10.7 MHz with feedback is calculated from the transistor model and the oscilloscope capacitance only, and cannot be seen with the stray capacitance of the breadboard and the bandwidth of the AD3 (rough guide).
Gain × bandwidth is 22 × 10.7 MHz ≈ 240 MHz with feedback and 1016 × 212 kHz ≈ 220 MHz without, almost the same: the feedback trades gain for bandwidth.

## Sources

Original work. The first stage is the circuit of 2-21, the second stage that of 2-3.

See also: [Negative feedback (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/負帰還), [Negative-feedback amplifier (Wikipedia)](https://en.wikipedia.org/wiki/Negative-feedback_amplifier)
