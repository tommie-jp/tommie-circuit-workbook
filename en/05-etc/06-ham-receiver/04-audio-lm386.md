---
book: etc
chapter: 6
id: 6-4
title: Audio stage — 46 dB with an LM386, passing only the region around the 700 Hz of CW
tier: 300
source: 自作 (外付けの部品は TI の LM386 のデータシートの応用例 (利得 200 倍) による)
board: BB
ja: 7a060947aead6be47c9ec79ca451316524742266
---

# 6-4 Audio stage — 46 dB with an LM386, passing only the region around the 700 Hz of CW

In the direct-conversion receiver ([6-5](05-direct-conversion.md)), the SA612 mixer turns the 7 MHz signal straight into sound.
There is no RF amplification and no IF amplification, so **the audio stage carries almost all the gain**. Here only that audio stage is built
on a breadboard, and its gain and bandwidth are measured with the Analog Discovery 3 (AD3) before it is connected behind the mixer in the next exercise.

- The IC is the LM386N-1. A 10 µF between pins 1 and 8 raises the gain from 20 times to **200 times (46 dB)**
- The SA612 output is differential, OUT_A and OUT_B, each coming out through a 1.5 kΩ inside the IC.
  In this exercise **two 1.5 kΩ resistors (R1, R2)** take the place of the SA612 and connect to the two inputs of the LM386 in the same way
- CW (Morse) is heard as a 700 Hz tone. Tones far from 700 Hz (mains hum, and on the high side noise and beats from neighboring stations)
  are cut with **3 capacitors**. The 47 nF between OUT_A and OUT_B cuts the high side, the two 10 nF coupling capacitors the low side

The frequency response and distortion of the LM386 itself were measured in [02-analog-discovery/09-amplifiers/14-lm386.md](../../02-analog-discovery/09-amplifiers/14-lm386.md) (gain of 20).
What is added here is a gain of 200, a differential input, and 3 capacitors that narrow the bandwidth.

**Equations that set the bandwidth.** All three corners are set by first-order RC.

| Corner | Parts | Equation | Value |
| --- | --- | --- | --- |
| high side (low-pass) | R1 + R2 and C1 | 1 ÷ (2π × 3.0 kΩ × 47 nF) | 1.13 kHz |
| low side (high-pass) | C2, C3 and the LM386 input resistance 50 kΩ | 1 ÷ (2π × 50 kΩ × 10 nF) | 318 Hz |
| output (high-pass) | C6 and the load | 1 ÷ (2π × 33 Ω × 220 µF) | 22 Hz (86 Hz with 8 Ω) |

The 1.13 kHz and 318 Hz corners are only 3.6 times apart, so even at the top of the peak both slopes have a little effect.
The top forms near the geometric mean of the two corners (about 600 Hz), the gain is 2.4 dB below 46 dB at **43.6 dB**,
and the −3 dB width is **214 Hz–1.70 kHz** ("Verification with LTspice" below). 700 Hz is just to the right of the top, at 43.55 dB.

**How true is "only the region around 700 Hz"?** The slopes form a gentle peak of 6 dB/oct on each side, not comparable with a CW filter (about 500 Hz wide).
The effect is only to lower 50 Hz hum by 14.6 dB from the top, 100 Hz by 8.4 dB and 3 kHz by 6.8 dB.
With coupling capacitors of 100 nF, the usual value for audio amplifiers, the low-side corner drops to 32 Hz and 50 Hz falls by only 1.9 dB (the blue line in Fig. 4).
An amplifier with a gain of 200 picks up mains hum easily, so **use 10 nF to cut the low side**.
The selectivity that cuts neighboring stations is made by the crystal ladder filter later in this chapter ([6-9](09-crystal-ladder-filter.md)).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/circuit/04-audio-lm386.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 LM386 audio stage, gain 200 (R1, R2 act as SA612)
parts:
  AD:
    type: device
    at: 1,2
    turn: mirror
    label: Analog Discovery 3
    pins: [2+, V+, 1+, W1, 1-, 2-, GND]
  V5: vcc 11.5,1.8 5V
  C9: capacitor 14.6,2.2 14.6,3.4 100n
  C8: ecap 17,2.2 17,3.4 100u
  G9: ground 14.6,3.4
  G8: ground 17,3.4
  R3: resistor 3.8,5 5,5 150k
  R1: resistor 5.4,5 5.4,6.4 1.5k
  C1: capacitor 7.4,5 7.4,7.1 47n
  R2: resistor 7.4,7.1 7.4,8.5 1.5k
  C2: capacitor 8.4,5 9.6,5 10n
  C3: capacitor 8.4,7.1 9.6,7.1 10n
  G1: ground 5.4,8.5
  G2: ground 7.4,8.5
  U1: ic 12,5.8 LM386
  C4: ecap 12,3.2 13.5,3.2 10u
  G4: ground 12,8.5
  C5: ecap 13.4,8 13.4,9.2 10u
  G5: ground 13.4,9.2
  R4: resistor 14.8,5.8 14.8,7.2 10
  C7: capacitor 14.8,7.2 14.8,8.5 47n
  G7: ground 14.8,8.5
  C6: ecap 15.6,5.8 17,5.8 220u
  RL: resistor 18,5.8 18,7.3 33
  GL: ground 18,8.5
  G0: ground 3.2,8.5
wires:
  - AD.2+ -| 19,5.8
  - 19,5.8 -- 18,5.8
  - 18,5.8 -- 17,5.8
  - AD.V+ -| 5.6,2.2
  - 5.6,2.2 -- 11.5,2.2
  - 11.5,2.2 -- 14.6,2.2
  - 14.6,2.2 -- 17,2.2
  - 11.5,2.2 -- 11.5,1.8
  - 11.5,2.2 -| U1.VS
  - AD.W1 -| 3.4,5
  - AD.1+ -| 3.8,5
  - 3.4,5 -- 3.8,5
  - 5,5 -- 5.4,5
  - 5.4,5 -- 7.4,5
  - 7.4,5 -- 8.4,5
  - 9.6,5 -| 9.9,5.8
  - 9.9,5.8 -| U1.3
  - 9.6,7.1 -| 9.9,6.3
  - 9.9,6.3 -| U1.2
  - 7.4,7.1 -- 8.4,7.1
  - 5.4,6.4 -- 5.4,8.5
  - 12,3.2 -| U1.GAIN1
  - 13.5,3.2 -- 13.5,4
  - 13.5,4 -| U1.GAIN8
  - U1.GND |- 12,8.5
  - U1.BYPASS |- 13.4,8
  - U1.VOUT -| 14.8,5.8
  - 14.8,5.8 -- 15.6,5.8
  - 18,7.3 -- 18,8.5
  - AD.1- -| 3.2,8.5
  - AD.2- -| 3.2,8.5
  - AD.GND -| 3.2,8.5
notes:
  - text 6.4,4.6 blue center: A
  - text 6.9,6.8 blue center: B
style:
  pitch: 1.2
```

</details>

- **R1 and R2 (1.5 kΩ)** stand in for OUT_A and OUT_B of the SA612. The SA612 outputs connect to the supply through 1.5 kΩ inside the IC,
  and for AC they look like "points connected to GND through 1.5 kΩ". So points A and B are taken to GND through 1.5 kΩ
- **R3 (150 kΩ)** is only for testing and is not fitted in [6-5](05-direct-conversion.md). R3 and R1 divide the W1 signal by 1/101 (−40.1 dB),
  making at point A "a signal source of about 10 mV with a 1.5 kΩ output resistance". Feeding W1 straight into an amplifier with a gain of 200
  would mean using an amplitude near the minimum of W1, buried in noise, so W1 is set to 0.5 V and brought down with resistors
- **C1 (47 nF)** is between A and B. Together with R1 + R2 = 3.0 kΩ it makes a 1.13 kHz low-pass
- **C2 and C3 (10 nF)** are coupling capacitors. Each of the two LM386 inputs connects to GND through 50 kΩ inside the IC (the equivalent circuit in the datasheet).
  This 50 kΩ sets the DC, so no external bias resistors are needed. 10 nF and 50 kΩ make a 318 Hz high-pass
- **C4 (10 µF)** is between pin 1 (+) and pin 8. It shorts the 1.35 kΩ inside the IC for AC and raises the gain from 20 to 200
- **C5 (10 µF)** is on pin 7 (BYPASS). It stops supply ripple from reaching the input stage ("Stopping oscillation" below)
- **C6 (220 µF)** blocks the DC of the output (about 2.5 V). **R4 and C7** are the Zobel network of the datasheet's application example (10 Ω + 0.05 µF, with 47 nF from E12)
- **RL (33 Ω)** stands in for 32 Ω headphones. It allows measuring without sound, and its impedance does not change with frequency
- **C8 (100 µF) and C9 (100 nF)** decouple the supply. Put C9 right next to pin 6 (VS)
- CH1 is W1 (before R3), CH2 is across RL

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/breadboard/04-audio-lm386.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery 3
board: half
parts:
  U1: dip8 @ e18 r180 LM386
  R3: resistor c9 c15 150k
  R1: resistor a15 -t15 1.5k cap=left
  R2: resistor a16 -t16 1.5k cap=right
  C1: capacitor/ceramic e15 e16 47n
  C2: capacitor/ceramic b15 b19 10n
  C3: capacitor/ceramic d16 d20 10n cap=right
  C4: capacitor/electrolytic c21(+) c23(-) 10uF cap=above v=16V
  C5: capacitor/electrolytic i20(+) i24(-) 10uF cap=below v=16V
  C6: capacitor/electrolytic h18(+) h12(-) 220uF cap=above v=16V
  R4: resistor i18 i16 10
  C7: capacitor/ceramic j16 -b16 47n
  RL: resistor i12 i8 33
  C9: capacitor/ceramic +b20 -b20 100n cap=right
  C8: capacitor/electrolytic +b3(+) -b3(-) 100uF cap=right v=16V
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND, 1-, 1+, W1]
  AD2:
    type: device
    at: bottom
    label: Analog Discovery 3 (Scope CH2)
    pins: [2+, 2-]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - AD.1- -- -t4 black
  - AD.1+ -- a7 orange
  - AD.W1 -- a9 yellow
  - b7 -- b9 yellow
  - AD2.2+ -- j12 gray
  - AD2.2- -- -b14 black
  - j8 -- -b8 black
  - a18 -- -t18 black
  - e23 -- f23 green
  - g23 -- g21 green
  - j19 -- +b19 red
  - j24 -- -b24 black
  - +t29 -- +b29 red
  - -t30 -- -b30 black
```

</details>

- The breadboard is a **half** board. The circuit is audio only (20 kHz or below) and draws under 20 mA, so it fits within the range of a breadboard (3 MHz, 500 mA)
- U1 is placed with `r180` (as in [02-analog-discovery/09-amplifiers/14-lm386.md](../../02-analog-discovery/09-amplifiers/14-lm386.md)).
  The upper row is 4=GND (column 18), 3=+INPUT (column 19), 2=−INPUT (column 20), 1=GAIN1 (column 21); the lower row is 5=VOUT, 6=VS, 7=BYPASS, 8=GAIN8
- **Point A is column 15 and point B is column 16** (both in the upper half). R1 (a15) and R2 (a16) plug straight into the upper − rail. C1 (e15–e16) plugs into adjacent columns
- C2 (b15–b19) runs from point A to pin 3, C3 (d16–d20) from point B to pin 2. **Keep the input wiring in the upper half only**, away from the output (lower half)
- C4 runs from c21 (+, pin 1) to c23. Column 23 is carried to the lower half with a green wire (e23–f23) and back to pin 8 with g23–g21
- Output: from C6 (h18 is +, h12 is −) to RL (i12–i8, column 8 to the − rail). The Zobel R4 (i18–i16) and C7 (from j16 to the − rail)
- 6=VS goes to the lower + rail with `j19 -- +b19`. C9 plugs between the rails right next to it (column 20). C5 (i20 is +) goes from column 24 to the − rail
- The AD3 is drawn as two boxes (it is one unit). W1 and 1+ are columns 9 and 7 in the upper half (one node through the yellow wire), 2+ is column 12 in the lower half (the top of RL).
  Columns 7 and 9 are separate because two wires plugged into one column from above would look overlapped

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V. Turn on Master Enable (about 11 mA average, 56 mW, at an output of 0.75 V<sub>p</sub>; within the rough guide of 1 W for USB-powered Supplies) |
| Wavegen | W1: Sine, 700 Hz, Amplitude 500 mV, Offset 0 V |
| Scope | CH1 200 mV/div, CH2 500 mV/div, 500 µs/div, trigger on CH1 rising at 0 V |
| Network | sweep 20 Hz–20 kHz, 101 points, amplitude 500 mV, Reference = CH1, DUT = CH2 |
| Spectrum (noise) | W1 stopped, CH2, 0–5 kHz, Hann window, unit dBm |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/scope/04-audio-lm386.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 W1 0.5 V at 700 Hz (CH1), RL 1.49 Vpp (CH2)
time: 500us/div
trigger: ch1 rising 0V
ch1: {wave: sine 700Hz 500mV, range: 200mV/div}
ch2: {wave: sine 700Hz 0.745V phase -6.6deg, range: 500mV/div}
cursors: [0, 1.4286ms]
measure: [vpp, freq]
```

</details>

Fig. 3 shows calculated values from the model below. The gain from W1 to RL is 1.49 times (+3.5 dB), made up of
the R3 and R1 divider −40.1 dB, the C1 low-pass −1.6 dB, the C2 and C3 high-pass −0.8 dB, the LM386 +46.0 dB, and a 0.06 dB loss at the output.
The cursors span one period of 700 Hz (1.43 ms). CH1 and CH2 differ in scale by 2.5 times, so compare sizes by the Vpp readings. CH2 lags CH1 by 6.6° (slightly above the 600 Hz top, so on the lagging side).

**Reading Network.** The gain on the screen is from W1 to RL, so it reads +3.5 dB at the top.
The gain seen from the source at point A (the 9.9 mV made by R3 and R1), that is, the gain when placed behind the SA612 in 6-5, is this **plus 40.1 dB**.

## Values to check

Calculated values with the LM386 as a behavioral model ("Verification with LTspice" below). **Not built on hardware (not measured).**

| Item | Calculated value | Network reading (referred to W1) |
| --- | --- | --- |
| top of the gain | 43.6 dB (152 times), 602 Hz | +3.5 dB |
| gain at 700 Hz | 43.55 dB (150 times) | +3.5 dB |
| lower −3 dB end | 214 Hz | 3 dB below the top |
| upper −3 dB end | 1.70 kHz | same |
| 50 Hz, 100 Hz (hum) | −14.6 dB, −8.4 dB from the top | −11.1 dB, −4.9 dB |
| 3 kHz | −6.8 dB from the top | −3.3 dB |
| across RL (W1 0.5 V, 700 Hz) | 1.49 Vpp | CH2 in Fig. 3 |
| output where clipping starts | about 3 Vpp (with W1 raised to about 1 V; rough guide) | — |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/06-ham-receiver/graph/04-audio-lm386.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Gain vs frequency, coupling 10 nF (used) and 100 nF
x: Frequency Hz log 20..20k
y: Gain dB 15..50
lines:
  C2, C3 = 10 nF dB:
    - 20 18.51
    - 30 23.57
    - 50 29.01
    - 70 32.17
    - 100 35.24
    - 150 38.34
    - 200 40.21
    - 300 42.23
    - 400 43.14
    - 500 43.52
    - 600 43.61
    - 700 43.55
    - 800 43.38
    - 1000 42.88
    - 1200 42.26
    - 1500 41.26
    - 2000 39.63
    - 3000 36.81
    - 5000 32.71
    - 7000 29.80
    - 10000 26.54
    - 20000 19.43
  C2, C3 = 100 nF dB:
    - 20 37.01
    - 30 40.73
    - 50 43.54
    - 70 44.52
    - 100 45.08
    - 150 45.36
    - 200 45.43
    - 300 45.36
    - 400 45.19
    - 500 44.95
    - 600 44.67
    - 700 44.36
    - 800 44.03
    - 1000 43.31
    - 1200 42.57
    - 1500 41.47
    - 2000 39.75
    - 3000 36.86
    - 5000 32.73
    - 7000 29.81
    - 10000 26.55
    - 20000 19.43
notes:
  - mark 50
  - mark 700
  - mark 3k
  - level 40.6dB
```

</details>

Fig. 4 is the gain from the source at point A to RL (RL = 33 Ω). The horizontal dashed line is 3 dB below the top of the 10 nF line (40.6 dB).
With 100 nF, 50 Hz passes almost untouched at 43.5 dB; with 10 nF it drops to 29.0 dB. The high side is set by C1, so the two lines overlap there.

- **With an 8 Ω speaker as the load**, the corner with C6 rises to 86 Hz, the lower end becomes 232 Hz and the top 43.4 dB (calculated).
  At 5 V there is not enough power to drive a speaker, so in this chapter you listen with headphones
- **The LM386 input resistance of 50 kΩ is a typical value in the datasheet**, with no guaranteed minimum or maximum. The lower end (214 Hz) moves from one IC to another.
  If it measures below 150 Hz, change C2 and C3 to 6.8 nF; if above 300 Hz, to 15 nF
- **Clipping**: the DC at the output is about 2.5 V. From the datasheet's output at 6 V into 8 Ω (325 mW = 4.6 Vpp at 10 % distortion), the swing is taken as about 1.5 V narrower than the supply,
  and about 3 Vpp is set as the rough guide at 5 V. Raise W1 to 1 V and read the amplitude at which the top of CH2 goes flat

### Stopping oscillation

An amplifier with a gain of 200 oscillates if only a little of the output returns to the input. There are 3 return paths.

| Symptom | Return path | Parts that stop it |
| --- | --- | --- |
| a "put-put" sound of a few Hz (motorboating), starting when headphones are connected | the output current makes the supply voltage wobble, and that reaches the input stage | C5 (10 µF on BYPASS) and C8 (100 µF). Without C5 the datasheet's supply rejection (typical 50 dB) is not obtained |
| oscillation at tens of kHz to MHz (no sound, but the IC is warm and draws much current) | inductance of the output stage and the load wiring | the R4 and C7 Zobel, and C9 right next to pin 6 |
| a "beep" | capacitance from the output wiring to the input wiring | separate the input (upper half) and output (lower half). Keep the A and B wires short |

How to check: stop W1 and look at CH2 at both 100 ms/div and 10 µs/div. If both are flat, it is not oscillating.
Also check that the Supplies current stays within 4–8 mA (the datasheet's quiescent current: typical 4 mA, maximum 8 mA).

### Noise with the input open

- With W1 stopped, the input connects to GND through the 1.5 kΩ of R1 and R2, and only a "hiss" of noise comes out.
  The thermal noise of 3.0 kΩ is 7 nV/√Hz, 0.27 µV over a 1.5 kHz bandwidth. Multiplied by 150, about 40 µV<sub>rms</sub> appears across RL (calculated).
  The datasheet gives no value for the LM386's own input-referred noise, so **measure it with Spectrum and compare it with this 40 µV** (the LM386 should be larger)
- **Pull out R1 and R2** (open the input) and the input is connected to GND only through 50 kΩ; bringing a finger near makes hum (50 Hz and its harmonics) loud.
  This is the symptom when you forget to plug in the SA612 in 6-5, or when one side of C2 or C3 comes out. With one side out the gain remains, so there is sound but more hum

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | audio power amplifier | LM386N-1 (supply 4–12 V) |
| R1, R2 | resistor (1/4 W) | 1.5 kΩ (stands in for the SA612 output) |
| R3 | resistor (1/4 W) | 150 kΩ (for testing; not fitted in 6-5) |
| R4 | resistor (1/4 W) | 10 Ω |
| RL | resistor (1/4 W) | 33 Ω (stands in for 32 Ω headphones; 34 mW at 3 Vpp) |
| C1, C7 | multilayer ceramic capacitor | 47 nF (473) |
| C2, C3 | multilayer ceramic capacitor | 10 nF (103) |
| C4, C5 | electrolytic capacitor | 10 µF, 16 V |
| C6 | electrolytic capacitor | 220 µF, 16 V |
| C8 | electrolytic capacitor | 100 µF, 16 V |
| C9 | multilayer ceramic capacitor | 100 nF (104) |
| — | power supply | V+ of the Analog Discovery 3 (5 V) |

## Verification with LTspice

No SPICE model of the LM386 is at hand, so in `sim/04-audio-lm386.cir` the LM386 is replaced by a **behavioral model**:
both inputs (pins 2 and 3) at 50 kΩ to GND, a differential gain of 200, one pole at 30 kHz (from the datasheet's 300 kHz at a gain of 20, assuming a constant gain-bandwidth product),
an output DC of 2.5 V and an output resistance of 0.2 Ω. **The model is an assumption and does not include distortion, noise or clipping.**
It was also compared with `sim/04-audio-lm386.py`, which solves the same model by nodal equations (the phase is from this one).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Arithmetic | Verdict |
| --- | --- | --- | --- | --- |
| gain at the top (referred to W1), frequency | 1.50 times (43.6 dB from point A), 602 Hz | 1.5009 times, 603 Hz | 1.5009 times, 602 Hz | Agrees |
| gain at 700 Hz (referred to W1) | 1.49 times (43.55 dB) | 1.4896 times | 1.4896 times | Agrees |
| both −3 dB ends | 214 Hz, 1.70 kHz | 214.0 Hz, 1697 Hz | 214 Hz, 1697 Hz | Agrees |
| 50, 100 and 3 k Hz (from the top) | −14.6, −8.4, −6.8 dB | −14.6, −8.4, −6.8 dB | −14.6, −8.4, −6.8 dB | Agrees |
| 8.2 Ω load: top, lower end | 43.4 dB, 232 Hz | 1.4605 times (43.4 dB), 232 Hz | 43.38 dB, 232 Hz | Agrees |
| C2, C3 = 100 nF: lower end, 50 Hz | 39 Hz, −1.9 dB from the top | 39.1 Hz, −1.9 dB | 39 Hz, −1.9 dB | Agrees |
| phase at 700 Hz (CH2 − CH1) | −6.6° | — | −6.6° | arithmetic only |

</details>

Values not checked: the clipping at 3 Vpp (an estimate from the datasheet's 6 V values), noise (thermal noise calculation only), and whether it oscillates (the model has no return path).

## Sources

Original work. The external parts (10 µF between pins 1 and 8, BYPASS, Zobel, output capacitor) and the typical values (gain 46 dB, input resistance 50 kΩ, bandwidth 300 kHz,
quiescent current, output at 6 V into 8 Ω) are from the application examples and electrical characteristics of TI's [LM386 datasheet](https://www.ti.com/lit/ds/symlink/lm386.pdf).
That the SA612 output is 1.5 kΩ is from NXP's [SA612A datasheet (Wayback Machine copy)](https://web.archive.org/web/20240421033218/https://www.nxp.com/docs/en/data-sheet/SA612A.pdf).
The Network and Spectrum operations are the same as in [02-analog-discovery/09-amplifiers/14-lm386.md](../../02-analog-discovery/09-amplifiers/14-lm386.md).
