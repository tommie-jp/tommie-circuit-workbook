---
book: circuits
chapter: 12
id: 12-6
title: Intercom (LM386)
tier: 200
source: 自作
board: PF
ja: de1a07d01965bcd5445f6e0ff8d7754606b4ec51
---

# 12-6 Intercom (LM386)

An old-style wired intercom: a main unit and a remote unit joined by two wires, where a button swaps who talks and who listens.
The key idea is that **a speaker can also be a microphone**. When your voice shakes the speaker cone, the coil moves in the magnet and puts out a voltage of a few mV (the same mechanism as a dynamic microphone; a rough guide).
So the speaker on the talking side is used as a microphone, the LM386 amplifies it 200 times (46 dB), and it drives the speaker on the listening side.
Only two speakers are used, so the remote unit holds just a speaker and the wire, and the power supply and the amplifier are on the board of the main unit.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/circuit/06-intercom-lm386.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 S1 makes the talker a mic, LM386 drives the other
parts:
  SP2: speaker 1.5,4 1.5,5 l=$\mathrm{SP2}$
  GS2: ground 1.5,5
  S1A: spdt 6,6 mirror
  U1: ic 11,6 LM386
  VCC: vcc 10.5,3.5 5V
  C3: ecap 8.5,4 8.5,5 100u
  G3: ground 8.5,5
  C4: capacitor 6.5,4 6.5,5 0.1u
  G4: ground 6.5,5
  C1: ecap 13,3.5 13,4.5 10u
  GIN: ground 9,7
  C2: ecap 11.5,7.5 11.5,8.5 10u
  G2: ground 11.5,8.5
  GU: ground 11,8.5
  R2: resistor 13.5,6 13.5,7 10
  C5: capacitor 13.5,7 13.5,8 47n
  G5: ground 13.5,8
  C6: ecap 14.5,6 16.5,6 220u
  S1B: spdt 17.5,6 r180 mirror
  SP1: speaker 20,7 20,8 l=$\mathrm{SP1}$
  GS1: ground 20,8
  R1: resistor 19,9 21,9 10k
  W1: port 21,9
wires:
  - 1.5,4 -- 1.5,1.5 -- 5,1.5 -- 18.5,1.5
  - S1A.1 -| 5,1.5
  - S1A.2 -| 4,9.5
  - 4,9.5 -- 19,9.5
  - S1A.in -- U1.+INPUT
  - 10.5,3.5 -- 10.5,4
  - U1.VS |- 10.5,4
  - 10.5,4 -- 8.5,4 -- 6.5,4
  - U1.GAIN1 |- 13,3.5
  - U1.GAIN8 |- 13,4.5
  - U1.-INPUT -| 9,7
  - U1.BYPASS |- 11.5,7.5
  - U1.GND |- 11,8.5
  - U1.VOUT -| 13.5,6
  - 13.5,6 -- 14.5,6
  - 16.5,6 -- S1B.in
  - S1B.2 -| 18.5,1.5
  - S1B.1 -| 19,7
  - 19,7 -- 19,9 -- 19,9.5
  - 19,7 -- 20,7
notes:
  - text 5.6,5.5 small blue right: 1 Listen
  - text 5.6,6.5 small blue right: 2 Talk
  - text 18.4,5.5 small blue right: 2 Talk
  - text 18,6.5 small blue left: 1 Listen
  - text 2.3,4.5 small blue left: Remote unit (another room)
style:
  grid: on
```

</details>

- S1 is a 2-pole, 2-throw toggle switch (ON-ON); S1A and S1B move together with the same lever. Mount it on the case of the main unit. Normally it is at "1 Listen", and only while it is pushed (flipped) is it at "2 Talk"
- **1 Listen**: S1A connects SP2 of the remote unit to the + input of the LM386, and S1B connects the output to SP1 of the main unit. The voice at the remote unit sounds at the main unit
- **2 Talk**: S1A connects SP1 to the input, and S1B connects the output to SP2. The voice at the main unit sounds at the remote unit. In either direction, the speaker acting as a microphone and the speaker that sounds are in different rooms, so sound has little path back and howling is unlikely
- Gain of the LM386: with C1 (10 µF) between pin 1 and pin 8 it is 200 times (46 dB in the datasheet). Without it, 20 times
- The + input at pin 3 connects directly to the speaker, which is at 0 V DC (the LM386 input is pulled to GND inside through 50 kΩ). The unused − input (pin 2) goes to GND (following the datasheet: when the gain is raised, tie the unused input to GND or through a capacitor)
- The output (pin 5) swings around 2.5 V, half the supply, so C6 (220 µF) blocks the DC before the speaker. The low-frequency end of 8 Ω and C6 is 1 ÷ (2π (π is pi) × 8 Ω × 220 µF) ≈ 90 Hz, so the voice (300 Hz to 3 kHz) passes
- R2 (10 Ω) and C5 (47 nF) stop the output from oscillating (the datasheet example is 0.05 µF; 47 nF from E12 is used). C2 (10 µF) keeps noise off pin 7 (BYPASS), and C3 (100 µF) and C4 (0.1 µF) keep noise off the power supply
- R1 (10 kΩ) and W1 are the inlet for feeding a stand-in for the voice from the AD3 signal generator into SP1 when checking. Normally nothing is connected; R1 is more than 1000 times larger than the 8 Ω of SP1, so it has no effect on the operation

## Building it on a perfboard

It is a project that goes into the case of the main unit, so it is built on a perfboard. The two speakers and S1 are off the board and are wired to pin headers (SP1, SP2, J1).

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/perfboard/06-intercom-lm386.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 7x5cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
title: Fig. 2 Perfboard (component side), yellow circles for AD3
points:
  PWR: a17
  GND: a5
  TP_W1: p11
parts:
  U1: dip8 h12 LM386
  C1: capacitor/electrolytic g9 g12 10u v=16V
  C2: capacitor/electrolytic i14 e14 10u v=16V
  C3: capacitor/electrolytic c16 c13 100u v=16V
  C4: capacitor b16 b13 0.1u
  C6: capacitor/electrolytic o11 o8 220u v=16V
  R2: resistor w12 w9 10
  C5: capacitor w8 w6 47n
  R1: resistor p8 p11 10k
  J1: sip4 m7
  SP2: sip2 k6
  SP1: sip2 r7
wires:
  - PWR -- b17 red
  - b17 -- c17 red
  - c17 -- j17 red
  - j17 -- x17 red
  - GND -- b5 black
  - b5 -- c5 black
  - c5 -- e5 black
  - e5 -- i5 black
  - i5 -- l5 black
  - l5 -- s5 black
  - s5 -- w5 black
  - w5 -- x5 black
  - j12 -- j17 red
  - b16 -- b17 red
  - c16 -- c17 red
  - b13 -- b5 black
  - c13 -- c5 black
  - h9 -- g9
  - h12 -- g12
  - i12 -- i14
  - e14 -- e5 black
  - i9 -- i5 black
  - k9 -- k10 black
  - k10 -- i10 black
  - i10 -- i9 black
  - j9 -- j8 yellow
  - j8 -- n8 yellow
  - n8 -- n7 yellow
  - m7 -- l7 blue
  - l7 -- k7 blue
  - k7 -- k6 blue
  - l6 -- l5 black
  - k12 -- o12 orange
  - o12 -- w12 orange
  - o12 -- o11 orange
  - o8 -- o7 orange
  - p7 -- q7 white
  - q7 -- r7 white
  - p7 -- p8 white
  - s7 -- s5 black
  - w9 -- w8
  - w6 -- w5 black
notes:
  - mark a17 yellow
  - mark a5 yellow
  - mark p11 yellow
  - mark k7 yellow
  - text a17 red large bold right: V+
  - text b4 red large bold center: GND
  - text p13 red large bold center: W1, 1+
  - text k4 red large bold center: 2+
```

</details>

- The figure is seen from the component side. Row 17 at the top is 5 V and row 5 at the bottom is GND. Connect the power supply to a17 and a5 at the left end
- Insert U1 (LM386) with the notch on the left, in h12 to k12 and h9 to k9. The upper row from the left is pin 8 (GAIN), pin 7 (BYPASS), pin 6 (VS, j12) and pin 5 (VOUT, k12); the lower row is pin 1 (GAIN), pin 2 (−INPUT), pin 3 (+INPUT, j9) and pin 4 (GND, k9)
- C1 (g9 to g12) has its + on the pin 1 side (g9). Pin 2 (i9) goes down column I to GND. Pin 4 (k9) is joined to pin 2 through row 10 under the IC and goes to GND by the same wire
- The output (k12) runs right along row 12 on an orange wire. Through C6 (o11 to o8, + at the top) it goes to pin 3 of J1 (o7). R2 (w12 to w9) and C5 (w8 to w6) at the right end stop the oscillation
- J1 (m7 to p7) is the four wires to S1: **pin 1 = SP2, pin 2 = + input, pin 3 = output, pin 4 = SP1**. At the terminals of S1, connect pin 2 to the common of S1A, pin 3 to the common of S1B, pin 1 to "1" of S1A and "2" of S1B, and pin 4 to "2" of S1A and "1" of S1B with jumper wires
- SP2 (k6, l6) is the two-core wire to the remote unit, and SP1 (r7, s7) is the speaker of the main unit. On both, pin 1 is + and pin 2 is GND
- **The AD3 is a temporary connection clipped on only when checking**. Clip V+ (5 V) to a17, GND to a5, W1 and Scope 1+ to the top end of R1 (p11), and 2+ to + of SP2 (k7). 1− and 2− go to GND
- In normal use the AD3 is removed, so the power supply is a 5 V USB adapter. Played loud, the LM386 can draw more than 100 mA (more than 0.5 W at 5 V). At the low volume of the check below it is about 16 mA, within the guide for Supplies on the AD3 on USB power (1 W for both rails, 200 mA at 5 V)

## Instrument settings

The instrument is the AD3. Set S1 to "2 Talk", feed 1 kHz from W1 through R1 into SP1 in place of a voice, and watch the wave at SP2 of the remote unit.
The voltage across SP1 is W1 × 8 Ω ÷ (10 kΩ + 8 Ω), that is 1/1250, so W1 with an amplitude of 2 V gives 1.6 mV. The LM386 multiplies this by 200 and SP2 gets an amplitude of 0.31 V.
1.6 mV is small and hard to read on the Scope, so compare W1 with the output and check that the overall ratio is 0.16 (200 ÷ 1250).

| Item | Value |
| --- | --- |
| Power | V+ of Supplies at 5 V |
| W1 | Sine wave 1 kHz, amplitude 2 V (4 Vpp), offset 0 V |
| S1 | "2 Talk" |
| CH1 (1+) | W1 (top end of R1). 1 V/div |
| CH2 (2+) | + of SP2 (the speaker of the remote unit). 100 mV/div |
| Time range | 200 µs/div |
| Trigger | Rising edge of CH1, 0 V |
| Measurements | Peak2Peak, Frequency |
| Cursors | X1 at 250 µs (crest), X2 at 750 µs (trough) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/12-projects/scope/06-intercom-lm386.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 S1 at Talk, W1 into SP1 gives 0.62 Vpp at SP2
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 2V, range: 1V/div}
ch2: {wave: sine 1kHz 0.31V, range: 100mV/div}
cursors: [250us, 750us]
measure: [vpp, freq]
```

</details>

- CH1 is 4 Vpp and CH2 is 0.62 Vpp. At X1, CH1 = 2.00 V and CH2 = 0.31 V; at X2, −2.00 V and −0.31 V. Fed at the + input, the LM386 does not invert, so the two traces swing in the same direction
- SP2 receives (0.31 V)² ÷ 2 ÷ 8 Ω ≈ 6 mW, and a quiet 1 kHz tone is heard from the remote unit
- Lower W1 to 90 Hz and CH2 drops to about 0.71 times (−3 dB). This is the low-frequency end of C6 and 8 Ω
- After checking, remove W1, return S1 to "1 Listen", speak into the speaker of the remote unit, and check that the voice is heard at the main unit

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Audio power amplifier IC | LM386N-1 (operating voltage 4 to 12 V) |
| SP1, SP2 | Speaker (connected to a 2-pin header) | 8 Ω, small, about 0.5 W. SP2 is the remote unit, joined to the main unit by a two-core wire (a few m) |
| S1 | Toggle switch (connected to J1) | 2 poles, 2 throws (ON-ON). A momentary type that is at "Talk" only while pushed (ON-(ON)) is also fine |
| J1 | Pin header | 4 pins |
| C1 | Electrolytic capacitor (gain) | 10 µF, 16 V |
| C2 | Electrolytic capacitor (BYPASS) | 10 µF, 16 V |
| C3 | Electrolytic capacitor (power supply) | 100 µF, 16 V |
| C4 | Ceramic capacitor (power supply) | 0.1 µF (104) |
| C5 | Ceramic capacitor (oscillation stopper) | 47 nF (473) |
| C6 | Electrolytic capacitor (output) | 220 µF, 16 V |
| R1 | Resistor (test inlet) | 10 kΩ |
| R2 | Resistor (oscillation stopper) | 10 Ω |
| — | Power supply | 5 V (normally a 5 V USB adapter; V+ of the AD3 when checking) |
| — | Instruments | W1 and Scope on the Analog Discovery 3 (1+ = W1, 2+ = + of SP2, 1− and 2− = GND) |

## Values to check

| Measure | Expected value |
| --- | --- |
| DC at pin 5 (output) of the LM386 | About 2.5 V (half the supply; multimeter) |
| SP2 with W1 at 4 Vpp, 1 kHz | 0.62 Vpp (0.16 times W1, calculated value) |
| SP2 with W1 lowered to 90 Hz | About 0.71 times the value at 1 kHz |
| Supply current while checking | About 16 mA (quiescent current 4 mA plus the output current) |
| S1 at "1 Listen", speak at the remote unit | The voice comes out of SP1 of the main unit |

## Verification with LTspice

`sim/06-intercom-lm386.cir` runs a transient analysis at 1 kHz and 90 Hz with S1 at "Talk" (W1 → R1 → SP1 → LM386 → C6 → SP2).
The datasheet has no SPICE model of the LM386, so it is represented by a behavioral model built from the datasheet values (input resistance 50 kΩ, gain 200, quiescent current 4 mA) (an assumption).
The speakers are 8 Ω resistors. These are not measurements.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Across SP1 (input of the LM386) | 3.2 mVpp (amplitude 1.6 mV) | 3.20 mVpp | Agrees |
| Gain from the input to the output (pin 5) | 200 times | 197 times | Agrees (lower by the output resistance of the model) |
| SP2 at 1 kHz | 0.62 Vpp | 0.621 Vpp | Agrees |
| Power into SP2 | about 6 mW | 6.0 mW | Agrees |
| SP2 at 90 Hz (ratio to 1 kHz) | about 0.71 times | 0.445 Vpp (0.72 times) | Agrees |
| Supply current (1 kHz) | about 16 mA | 16.3 mA | Agrees (approximation in which the supply provides half-waves of the output current) |

</details>

The switching of S1 (at "Listen", SP2 → input and output → SP1) was checked with the netlist of Fig. 1: 1 of S1A and 2 of S1B connect to SP2, and 2 of S1A and 1 of S1B connect to SP1.

## Sources

Original work. How the gain of the LM386 is set, the handling of the unused input, the oscillation stopper, the quiescent current and the operating voltage follow the [LM386 datasheet (TI)](https://www.ti.com/lit/ds/symlink/lm386.pdf).

See also: [Intercom (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/インターホン), [Microphone (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/マイクロホン)
