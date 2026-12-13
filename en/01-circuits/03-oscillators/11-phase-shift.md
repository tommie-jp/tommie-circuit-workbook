---
book: circuits
chapter: 3
id: 3-11
title: Phase-shift oscillation (3 RC stages)
tier: 200
source: 自作
era: 古
ja: 84726c049014b966309be5bc2070e5ab6a8e0cf0
---

# 3-11 Phase-shift oscillation (3 RC stages)

In a common-emitter amplifier (2-3), the input and output move in opposite directions (the phase is shifted by 180°). Pass that output through **a circuit that shifts it by exactly 180° at one frequency** and
feed it back to the input: the total is 360°, the signal is back in the same direction, and only that frequency keeps going around the loop. The phase-shift oscillator builds the shifting circuit as a ladder of three C and R stages.
It is a classic circuit that makes a wave close to a sine wave without using a coil.

- **Why three stages**: one C and R stage can shift by less than 90°. Two stages cannot reach 180°; with three stages there is, for the first time, a frequency at which the shift is 180°
- **Frequency**: when the three stages use the same R and C and the collector resistor R<sub>C</sub> of Q1 is connected to the entrance of the ladder, f ≈ 1 / (2πRC√(6 + 4R<sub>C</sub>/R)) (π is pi).
  π (pi) is the ratio of a circle's circumference to its diameter. In this exercise R = R<sub>C</sub> = 4.7 kΩ (Ω is ohm) and C = 10 nF, so f ≈ 1 / (2π × 4.7 kΩ × 10 nF × √10) ≈ **1.07 kHz**
- **Gain condition**: at the frequency where the shift is 180°, the ladder also reduces the amplitude. With R<sub>C</sub> = R, the circuit does not oscillate unless the current gain hFE of the transistor is
  23 + 29 + 4 = **56 or more** (otherwise it cannot win back what the ladder loses). The GR rank of the 2SC1815 (hFE 200–400) has plenty

The R of the third stage is not a separate part: it is **the resistance seen from the base** (R1, R2 and the input resistance of the transistor in parallel, about 4.4 kΩ).
In this exercise you see that the built circuit oscillates at about 1.1 kHz, that the collector (CH1) and the base (CH2) move in opposite directions, and that their amplitudes differ by about 55 times.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/03-oscillators/circuit/11-phase-shift.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Phase-shift oscillator (3 RC stages, Q1 inverts)
parts:
  VCC: vcc 2,1 5V
  R1: resistor 2,1 2,4 33k
  R2: resistor 2,7 2,9 10k
  G1: ground 2,9
  RC: resistor 4,1 4,3 4.7k
  Q1: npn 4,5 2SC1815
  RE: resistor 4,6 4,8 1k
  G2: ground 4,8
  CE: ecap 6,6 6,8 100u
  G3: ground 6,8
  M1: voltmeter 5,3 5,5 l=$\mathrm{CH1}$
  G4: ground 5,5
  C1: capacitor 6,3 7,3 10n
  R3: resistor 8,3 8,5 4.7k
  G5: ground 8,5
  C2: capacitor 9,3 10,3 10n
  R4: resistor 11,3 11,5 4.7k
  G6: ground 11,5
  C3: capacitor 12,3 13,3 10n
  M2: voltmeter 8,10 8,12 l=$\mathrm{CH2}$
  G7: ground 8,12
wires:
  - 2,1 -- 4,1
  - 2,4 -- 2,5
  - 2,5 -- Q1.B
  - 2,5 -- 2,6
  - 2,6 -- 2,7
  - 4,3 |- Q1.C
  - 4,3 -- 5,3
  - 5,3 -- 6,3
  - Q1.E -- 4,6
  - 4,6 -- 6,6
  - 7,3 -- 8,3
  - 8,3 -- 9,3
  - 10,3 -- 11,3
  - 11,3 -- 12,3
  - 13,3 -- 14,3
  - 14,3 -- 14,10
  - 14,10 -- 8,10
  - 8,10 -- 1,10
  - 1,10 -- 1,6
  - 1,6 -- 2,6
style:
  grid: on
```

</details>

- The left of Fig. 1 is the common-emitter amplifier (the same form as 2-3, with RE bypassed by CE). C1 and R3, C2 and R4, and C3 extending to the right are the three stages of the ladder
- The wire after C3 runs around the bottom and back to the base. This loop is the feedback: the phase lags more the further right you go along the ladder, and it reaches 180° where it returns to the base
- CH1 is the collector, CH2 is the base (the return of the loop)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/03-oscillators/breadboard/11-phase-shift.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard build (Q1 below, ladder above)
board: half
parts:
  AD:
    type: device
    at: top
    label: AD3 (Supplies 5V and Scope)
    pins: [V+, GND, 1-, 2-, 1+, 2+]
  Q1: transistor h9 h10 h11 2SC1815 cap=right
  RE: resistor i9 i5 1k
  CE: capacitor/electrolytic f9(+) f5(-) 100uF v=16V
  R2: resistor j11 -b11 10k cap=right
  RC: resistor b6 b10 4.7k
  R1: resistor b11 b15 33k
  C1: capacitor d10 d16 10n
  R3: resistor a16 -t16 4.7k
  C2: capacitor e16 e20 10n
  R4: resistor a20 -t20 4.7k
  C3: capacitor d20 d24 10n
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - -t3 -- -b3 black
  - +t6 -- a6 red
  - +t15 -- a15 red
  - j5 -- -b5 black
  - e10 -- f10 orange
  - e11 -- f11 green
  - e24 -- f24 yellow
  - i24 -- i11 yellow
  - AD.1+ -- a10 orange
  - AD.2+ -- a11 green
  - AD.1- -- -t4 black
  - AD.2- -- -t5 black
```

</details>

In Fig. 2, Q1, RE, CE and R2 are in the lower block, and RC, R1 and the ladder are in the upper block.

- The power comes from Supplies of the AD3 (V+ set to 5 V). It goes into the upper + rail and − rail, and a black wire in column 3 carries it to the lower − rail. The circuit draws about 0.6 mA
- **Put the 2SC1815 in row h with its flat face toward you (the row j side), E, C, B from the left (columns 9, 10, 11)**
- Emitter (column 9): RE (`i5`–`i9`) and CE (`f9`–`f5`, + in column 9) meet in column 5, and column 5 goes to the lower − rail. Base (column 11): R2 goes straight down to the lower − rail
- The collector (column 10) is lifted to the upper block by an orange wire and the base (column 11) by a green wire. RC (`b6`–`b10`) and R1 (`b11`–`b15`) go from columns 6 and 15 to the + rail
- The ladder runs to the right in the upper block: C1 (`d10`–`d16`), R3 (from column 16 to the − rail), C2 (`e16`–`e20`), R4 (from column 20 to the − rail), C3 (`d20`–`d24`).
  A yellow wire from column 24 crosses to the lower block, and the yellow wire `i24`–`i11` returns it to the base
- Scope 1+ (orange) goes to the collector (`a10`), 2+ (green) to the base (`a11`). 1− and 2− go to the upper − rail

## Instrument settings

Use Scope of the AD3 as the oscilloscope. This exercise looks at the period of a sine wave of about 1 kHz and at the amplitude ratio and direction of the collector and the base, far below 10 MHz.

| Setting | Value |
| --- | --- |
| Scope CH1 (collector, column 10) | DC, 1 V/div |
| Scope CH2 (base, column 11) | DC, 20 mV/div, offset to put 1.13 V at the center |
| Time | 200 µs/div (microseconds, about 2.2 periods in 2 ms) |
| Trigger | CH1, rising, 2.5 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/03-oscillators/scope/11-phase-shift.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Collector (CH1) and base (CH2), opposite, ~1.1 kHz
time: 200us/div
trigger: ch1 rising 2.5V
ch1: {wave: sine 1107Hz 3.78Vpp offset 2.5V, range: 1V/div, position: -2.5div}
ch2: {wave: sine 1107Hz 69mVpp offset 1.135V phase 180deg, range: 20mV/div, position: -56.75div}
cursors: [226us, 1129us]
measure: [vpp, freq, phase]
```

</details>

Fig. 3 is an expected waveform drawn from the LTspice values, not a measurement. Only the fundamental is drawn, as a sine wave. The real collector is slightly flattened on the low side (near 0.6 V),
and in LTspice the harmonic distortion is about 6 %. The base has a small amplitude, and the distortion components stand out more in its waveform (the ladder cannot fully attenuate the harmonics).
CH2 uses a scale 50 times finer than CH1 (to see the shape and direction). The cursor spacing of 903 µs (µ is micro) is one period. When CH1 is at a peak, CH2 is at a trough (phase 180°).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| Q1 | NPN transistor | 2SC1815 (GR rank. Needs hFE of 56 or more) |
| R1 | Resistor (base divider) | 33 kΩ |
| R2 | Resistor (base divider) | 10 kΩ |
| RC | Resistor (collector) | 4.7 kΩ |
| RE | Resistor (emitter) | 1 kΩ |
| CE | Electrolytic capacitor (emitter bypass) | 100 µF |
| C1, C2, C3 | Film capacitor (ladder) | 10 nF (103) |
| R3, R4 | Resistor (ladder) | 4.7 kΩ |
| — | Power supply | 5 V (V+ of Supplies on the AD3) |
| — | Instrument | Scope 1+/2+ of the AD3 |

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Oscillation frequency (CH1) | about 1.1 kHz (formula 1.07 kHz) | Set by the R and C of the ladder. The 10 in √10 of the formula is the 6 of the three stages plus the 4 that RC adds to the ladder |
| Collector swing (CH1) | about 3.8 Vpp (0.6–4.4 V), DC about 2.6 V | The amplitude stops where the transistor swings to its limits |
| Base swing (CH2) | about 69 mVpp, opposite to CH1 | What the ladder loses. The ratio of about 55 times to the collector is the gain needed for oscillation |
| First and second stages of the ladder (between C1 and R3, between C2 and R4) | about 1.1 Vpp and about 0.24 Vpp | The amplitude gets smaller and the phase lags more with each stage |
| Frequency with a transistor of a different hFE | 1.08–1.15 kHz (hFE 400–120) | The R of the third stage is the input resistance of the base, so it moves by a few % with hFE |

Changing C1 to C3 to 22 nF roughly halves the frequency (0.5 kHz). Lowering R3 or R4 to 2.2 kΩ increases what the ladder loses, and the oscillation may stop.
The Wien bridge (3-7) uses its amplifier in the positive direction (in phase) and sets the gain to exactly 3 to make a sine wave. This circuit uses it in the opposite direction,
and the excess gain is absorbed by the transistor swinging to its limits, so the waveform distortion is large.

## Verification with LTspice

`sim/11-phase-shift.cir` runs Fig. 1 as a 0.2-second transient analysis, and the frequency and amplitude were read over the last 10 ms.
Q1 is the same 2SC1815 model as in 3-1, with BF swept over 120, 250 and 400 (an assumption, not measured).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Oscillation frequency (hFE 250) | about 1.1 kHz (formula 1.07 kHz) | 1.107 kHz | Agrees (3 % above the formula, because the R of the third stage is about 4.4 kΩ, not 4.7 kΩ) |
| Frequency at hFE 120 / 400 | 1.08–1.15 kHz | 1.151 / 1.081 kHz | Agrees |
| Collector swing | about 3.8 Vpp (0.6–4.4 V) | 3.78 Vpp (0.61–4.39 V) | Agrees |
| Collector DC | about 2.6 V | 2.58 V | Agrees |
| Base swing | about 69 mVpp | 69.2 mVpp (DC 1.135 V) | Agrees |
| First and second stages of the ladder | about 1.1 Vpp and about 0.24 Vpp | 1.09 Vpp and 0.242 Vpp | Agrees |
| Harmonic distortion at the collector | about 6 % | 6.4 % | The value in the text is the LTspice reading |
| Supply current | about 0.6 mA | 0.63 mA | Agrees |

</details>

## Sources

Original work.

See also: [Electronic oscillator (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/発振回路), [Phase-shift oscillator (Wikipedia)](https://en.wikipedia.org/wiki/Phase-shift_oscillator)
