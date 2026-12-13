---
book: circuits
chapter: 2
id: 2-16
title: Class A Power Amplifier (Driving a Speaker)
tier: 200
source: 自作
ja: 77879e137ca5d53a7ae1ec8984c5be252be9b3c3
---

# 2-16 Class A Power Amplifier (Driving a Speaker)

A speaker is a low resistance of about 8 Ω, and applying just 1 V to it takes 125 mA. The Wavegen of the AD3 can supply only about 10 mA,
so connecting it directly flattens the waveform. A **stage that increases the current** while keeping the voltage (a power amplifier) is needed.

**Class A** keeps enough current flowing even without a signal (the **idle current** I<sub>Q</sub>) and swings that current up and down with the signal.
The transistor never cuts off, so there is no crossover distortion like the class B of 2-10. In exchange, it keeps drawing
I<sub>Q</sub> from the power supply even when no sound is playing, and turns most of it into heat. In this exercise, connect an 8 Ω speaker to the emitter follower of 2-2 and confirm with the oscilloscope and calculation that

- the upper limit of the voltage it can deliver is set by I<sub>Q</sub> (the lower side flattens first)
- the power that reaches the speaker is very small compared with the power drawn from the supply (an efficiency of a few %)

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/circuit/16-class-a-amp.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Class A emitter follower driving an 8 Ω speaker
parts:
  VCC: vcc 5,2 5V
  W1: sine 1,5 1,8 l=$\mathrm{W1}$
  M1: voltmeter 3,5 3,8 l=$\mathrm{CH1}$
  G1: ground 1,8
  CIN: ecap 5,5 3,5 10u
  R1: resistor 5,2 5,5 1.2k
  R2: resistor 5,5 5,8 1.8k
  G2: ground 5,8
  Q1: npn 7,5
  RE: resistor 7,7 7,10 56
  G3: ground 7,10
  COUT: ecap 7,7 10,7 470u
  SP: speaker 10,7 10,10 l=$\mathrm{SP}$
  M2: voltmeter 12,7 12,10 l=$\mathrm{CH2}$
  G4: ground 10,10
wires:
  - 1,5 -- 3,5
  - 1,8 -- 3,8
  - 5,2 -- 7,2
  - 7,2 -- Q1.C
  - 5,5 -- Q1.B
  - Q1.E -- 7,7
  - 10,7 -- 12,7
  - 10,10 -- 12,10
style:
  grid: on
  pitch: 1.2
```

</details>

The power supply in Fig. 1 is V+ (5 V) of the AD3. CH1 reads the input (W1) and CH2 reads across the speaker.

- **Operating point**: the divider `R1`/`R2` gives 5 × 1.8 / 3.0 = 3.0 V at the base; subtracting what the base current (about 0.15 mA) drops across the divider resistance (720 Ω) gives about 2.86 V.
  The emitter is at about 2.1 V, and I<sub>Q</sub> ≈ 2.1 V / 56 Ω ≈ **37 mA**
- **Power drawn from the supply**: 5 V × 39 mA ≈ **0.19 W** (including the 1.7 mA of the divider). About 0.1 W in Q1 and about 0.08 W in `RE` become heat
- **Upper limit of the voltage**: in the direction where the emitter current increases (up), Q1 just conducts more, but in the direction where it decreases (down) it cannot go below 0 mA.
  When the speaker current is pulled from `COUT`, that current can only go through `RE`, so the lower limit of the speaker voltage is
  −I<sub>Q</sub> × (`RE` ∥ 8 Ω) = −37 mA × 7.0 Ω ≈ **−0.26 V**
- **Speaker power**: the maximum without flattening is an amplitude of 0.26 V, 0.26² / (2 × 8) ≈ **4 mW**. That is **about 2 %** of the 0.19 W from the supply
- **Current amplification**: the voltage gain is a little under 1 (emitter follower), but W1 supplies 1 mA or less while around 30 mA flows in the speaker

The upper limit of class A efficiency is 25 % when the load is taken directly as a resistor, and 50 % when it is taken through a constant current source (2-14) or a transformer. In this circuit `RE` takes power alongside the 8 Ω, so it is even lower.
This is why today's audio ICs (such as the LM386) use class B or class AB.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/breadboard/16-class-a-amp.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Class A emitter follower and speaker
board: half
parts:
  CIN: capacitor/electrolytic c9(+) c5(-) 10uF v=16V
  R1: resistor a9 +t9 1.2k
  R2: resistor b9 b13 1.8k
  Q1: transistor e16(B) e17(C) e18(E) 2SC1815 cap=below
  RE: resistor a18 -t18 56
  COUT: capacitor/electrolytic c18(+) c23(-) 470uF v=16V
  SP: speaker b23 b27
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
  - e9 -- d16 orange [v10]
  - +t17 -- a17 red
  - a27 -- -t27 black
  - AD.2+ -- a23 green
  - AD.2- -- -t29 black
```

</details>

Fig. 2 uses the same layout as 2-21: the input on the left, Q1 in the middle and the speaker on the right. 5 V goes from V+ (red) of the AD3 to the top + rail.

- **Base (column 9)**: `CIN` (+ on column 9), `R1` to the + rail, and `R2` lying to the right (from column 13 to the − rail). An orange wire goes to B of Q1 (column 16)
- **Q1**: insert it with the flat face away from you; seen from the front it is B, C, E from the left (columns 16–18). C (column 17) goes to the + rail with a red wire
- **Emitter (column 18)**: `RE` standing up to the − rail, and `COUT` to the right (+ on column 18)
- **Speaker**: between the − side of `COUT` (column 23) and column 27. Column 27 goes to the − rail. 2+ of CH2 (green) goes into `a23`
- The speaker's wires are thin, so solder a pin header or thick solid wire to them before inserting

## Instrument settings

The instrument is the AD3 oscilloscope (to see the flattening of the speaker voltage waveform). Set W1 to a 1 kHz sine wave and raise it from 0.5 Vpp to 0.8 Vpp.
Set CH1 and CH2 both to 200 mV/div, the time base to 200 µs/div, and trigger on the rising edge of CH1. V+ in Supplies is 5 V (the current is about 39 mA).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/scope/16-class-a-amp.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 W1 0.8 Vpp, speaker (CH2) flat at −0.26 V
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.8Vpp, range: 200mV/div}
ch2: {wave: ch1 | gain 0.75 | clip -0.26V 1V, range: 200mV/div}
measure: [vpp, vmax, vmin]
```

</details>

Fig. 3 is W1 at 0.8 Vpp. The top of CH2 reaches 0.30 V, but the bottom flattens at −0.26 V. Lowering W1 to 0.5 Vpp gives CH2 about 0.38 Vpp,
round at both top and bottom (distortion factor 1.7 %). CH2 in the figure is drawn with the LTspice gain of 0.75 and the −0.26 V limit (section below).

Listening to compare, at 0.8 Vpp the 1 kHz tone becomes slightly muddy (harmonics). The current shown in Supplies hardly changes whether sound is playing or not (about 39 mA).
In class A the supply current is constant regardless of the loudness.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1 | Resistor (1/4 W) | 1.2 kΩ |
| R2 | Resistor (1/4 W) | 1.8 kΩ |
| RE | Resistor (1/4 W) | 56 Ω (about 78 mW; under 125 mW, half of 1/4 W) |
| CIN | Electrolytic capacitor (16 V) | 10 µF (+ toward the base) |
| COUT | Electrolytic capacitor (16 V) | 470 µF (+ toward the emitter) |
| Q1 | NPN transistor | 2SC1815 (I<sub>C</sub> 37 mA, dissipation about 0.1 W; within the maximum 150 mA and 400 mW) |
| SP | Speaker | 8 Ω, 0.5 W (about φ (phi) 50 mm) |
| — | Power supply | V+ of the AD3 (5 V, about 39 mA = 0.19 W; within the rough guide of 1 W for Supplies on USB power) |

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| DC at base / emitter | about 2.86 V / about 2.1 V | the operating point |
| Supply current (shown in Supplies) | about 39 mA (no change with or without sound) | class A keeps the idle current flowing |
| Speaker voltage (CH2) with W1 at 0.5 Vpp | about 0.38 Vpp (2.2 mW) | the voltage gain is a little under 1 |
| Bottom of CH2 with W1 at 0.8 Vpp | flat at about −0.26 V | lower limit = −I<sub>Q</sub> × (`RE` ∥ 8 Ω) |
| Efficiency (W1 at 0.8 Vpp) | about 3 % (5.2 mW / 0.19 W) | class A turns most of the power into heat |

## Verification with LTspice

`sim/16-class-a-amp.cir` runs a transient analysis with the W1 amplitude at 0.25, 0.4 and 0.6 V (0.5, 0.8 and 1.2 Vpp) and reads, over the last 10–20 ms, the speaker voltage, the supply current,
the power and the distortion factor (FFT, up to the 5th harmonic). Q1 is the same 2SC1815 substitute model as in 2-3, and the speaker is an 8 Ω resistor (both assumptions; not a measurement).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Base / emitter | about 2.86 V / about 2.1 V | 2.86 V / 2.09 V | Match |
| Supply current | about 39 mA | 38.8 mA (0.5 Vpp), 39.7 mA (1.2 Vpp) | Match |
| CH2 (W1 at 0.5 Vpp) | about 0.38 Vpp | 0.376 Vpp, distortion factor 1.7 % | Match |
| Top / bottom of CH2 (W1 at 0.8 Vpp) | 0.30 V / −0.26 V | 0.299 V / −0.257 V, distortion factor 6.6 % | Match |
| Lower limit of CH2 | −0.26 V (= −37 mA × 7.0 Ω) | −0.268 V (W1 at 1.2 Vpp) | Match |
| Speaker power (0.5 / 0.8 Vpp) | 2.2 mW / 5.2 mW | 2.23 mW / 5.18 mW | Match |
| Dissipation of Q1 | about 0.1 W | 0.105 W | Match |
| Peak current of W1 | 1 mA or less | 0.49 mA (0.5 Vpp), 0.76 mA (0.8 Vpp) | Match |

</details>

The voltage gain of 0.75 is lower than the rough guide for an emitter follower (0.9) because at 37 mA, in addition to the model's emitter resistance (1 Ω) and re (0.7 Ω),
the current swing exceeds half of I<sub>Q</sub> and the signal becomes large-signal.

## Sources

Original work. A speaker connected to the emitter follower of 2-2.

See also: [Amplifier (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/増幅回路), [Power amplifier classes (Wikipedia)](https://en.wikipedia.org/wiki/Power_amplifier_classes)
