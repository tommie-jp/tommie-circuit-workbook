---
book: circuits
chapter: 4
id: 4-14
title: Current to voltage (transimpedance, photodiode)
tier: 200
source: 自作
ja: 1beefa69904565d45f836b1fec3bc772e08f4035
---

# 4-14 Current to voltage (transimpedance, photodiode)

A photodiode passes a **current** almost proportional to the light it receives (the photocurrent I<sub>ph</sub>). It is not a part that outputs a voltage.
If you turn it into a voltage with a resistor, the resistor voltage also appears across the photodiode, and part of the photocurrent flows back
through the diode (with about 0.4 V in the forward direction, almost no current goes to the resistor). The capacitance C<sub>D</sub> across it is also charged and discharged each time.
**Receive the photocurrent at the − input of an op amp (virtual ground) and let it flow in the feedback resistor Rf**, and the photodiode stays at 0 V across it
while the output gives V<sub>out</sub> = I<sub>ph</sub> × Rf. This circuit, which turns a current into a voltage, is called a **transimpedance amplifier** (TIA).
It is the basic front end of light sensors, optical communication receivers and current meters.

In this exercise the BPW34 receives the light of a red LED blinked by W1, and you check that the photocurrent becomes a voltage across Rf (10 kΩ), and that
without Cf in parallel with Rf the corners of the output overshoot (the feedback gets close to unstable).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/circuit/14-transimpedance.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Rf turns photocurrent into voltage, Cf for stability
parts:
  VP: vsource vp mid 5
  VN: vsource mid vm 5
  G1: ground 3,8.5
  W1: square 2,3 2,5 4 l=$\mathrm{W1}$
  GW: ground 2,5
  R1: resistor 3,3 5,3 330
  D1: led 5,3 5,5 red
  GD1: ground 5,5
  D2: photodiode 8,6 8,4 BPW34
  GD2: ground 8,6
  U1: opamp 12,5 +down
  GU1: ground 10,6
  Rf: resistor 10,2.8 14,2.8 10k
  Cf: capacitor 10,1 14,1 100p
  OUT: port 16,5 out
points:
  vp: 2,7
  vm: 2,10
  mid: 2,8.5
wires:
  - mid -- 3,8.5
  - 2,3 -- 3,3
  - 8,4 -- 10,4
  - 10,4 |- U1.-
  - 10,6 |- U1.+
  - 10,4 -- 10,2.8
  - 10,2.8 -- 10,1
  - 14,1 -- 14,2.8
  - 14,2.8 -- 14,5
  - U1.out -- 14,5 -- 16,5
notes:
  - text 6.5,4.3 orange: light
style:
  grid: on
  pitch: 1.2
spice:
  U1: vp=5 vn=-5
```

</details>

- VP and VN at the lower left are the ±5 V supply. They are made with V+ and V− of the AD3 Supplies, as in 4-1
- **The left side emits the light**: W1 (a square wave between 0 V and 4 V, 1 kHz) blinks the red LED D1. With R1 (330 Ω) the current is (4 − 1.9) / 330 ≈ 6.4 mA
- **D2 (BPW34) has its anode on GND and its cathode on the − input**. The photocurrent flows from the cathode to the anode, so it pulls current out of the − input node.
  The op amp sends the same current in from its output through Rf and holds the − input at 0 V (virtual ground). The output is **V<sub>out</sub> = I<sub>ph</sub> × Rf** (positive)
- The voltage across D2 stays at 0 V (zero bias). C<sub>D</sub> (about 70 pF for the BPW34) is not charged or discharged, and all the photocurrent flows in Rf.
  Unlike receiving it with a resistor only (the comparison in the table below), the output stays proportional to the photocurrent
- **Cf (100 pF) is for stability**. C<sub>D</sub> and Rf make a lag at the − input, and together with the lag in the op amp feedback,
  the output overshoots on a step input (about 45 % overshoot without Cf; this is the feedback stability seen in 4-20). Cf cancels that lag.
  The bandwidth drops to f = 1 / (2π × Rf × Cf) ≈ 159 kHz (π is pi), which is plenty for blinking at 1 kHz
- A larger Rf raises the sensitivity (V/A). But keep it at a value where even room light (about 75 µA at 1 klx for the BPW34) does not drive the output to its limit

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/breadboard/14-transimpedance.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (LED and BPW34 face each other)
board: half
parts:
  AD3:
    type: device
    at: top
    label: AD3 (Supplies ±5V, W1, Scope)
    pins: [V-, V+, GND, 2+, 1+, W1, 1-, 2-]
  U1: dip8 @ e14 LM358
  Rf: resistor b16 b10 10k cap=left
  Cf: capacitor d16 d10 100p cap=left
  D2: photodiode c19(A) c16(K) BPW34
  D1: led c21(A) c23(K) red cap=above i=6.4mA vf=1.9V
  R1: resistor d21 d25 330
wires:
  - AD3.V- -- -b1 blue
  - AD3.V+ -- +t3 red
  - AD3.GND -- -t4 black
  - AD3.2+ -- a10 green
  - AD3.1+ -- a24 yellow
  - AD3.W1 -- a25 yellow
  - c24 -- c25 yellow
  - AD3.1- -- -t28 black
  - AD3.2- -- -t29 black
  - a14 -- +t14 red
  - j17 -- -b17 blue
  - a17 -- -t17 black
  - c15 -- c10 green
  - a19 -- -t19 black
  - a23 -- -t23 black
  - g14 -- g15 white
  - j16 -- -b16 blue
notes:
  - text below: Top red +5V, top blue GND, bottom blue −5V (V−)
```

</details>

- V+ of the AD3 goes to the top red rail, GND to the top blue rail, and V− around the left end to the bottom blue rail. The current is the 6.4 mA of the LED (from W1) and a few mA, within the rough guide for the USB-powered Supplies (1 W for the two rails, 200 mA at 5 V)
- The LM358 sits in columns 14 to 17. **The amplifier on the upper-block side (pins 5–7) is used**. The + input (pin 5, column 17) goes to GND by `a17 → -t17`, pin 8 (column 14) to +5 V by `a14 → +t14`, and pin 4 (column 17) to −5 V by `j17 → -b17`
- **Column 16 is the − input (pin 6)**. Insert the cathode (K) of D2 (BPW34) in column 16 and the anode (A) in column 19; column 19 goes to GND by `a19 → -t19`. The output (pin 7, column 15) goes out to column 10 by green `c15 → c10`.
  Rf (row b) and Cf (row d) sit side by side between columns 16 and 10
- **D1 (red LED) goes next to D2 (columns 21 to 23)**. Bend the LED so that its head points at the light-receiving face of D2, 5 mm to 1 cm away. R1 (330 Ω, row d) sits between columns 21 and 25, and W1 (yellow) is column 25.
  Room light puts a DC level on the output, so cover the LED and D2 together with a tube of black paper
- The amplifier on the lower-block side (pins 1–3) is not used, so its output and − input are joined by white `g14 → g15`, and its + input (column 16) goes to V− by `j16 → -b16` (the input range of the LM358 includes V−)
- Scope 1+ (yellow) goes into column 24 and sees W1 through the short yellow wire `c24 → c25`. 2+ (green) goes to column 10 of the output (`a10`)

## Instrument settings

Use the Analog Discovery 3 (AD3) Scope as the oscilloscope. This exercise reads the shape and height of a 1 kHz square wave, far lower than 10 MHz.
W1 is a 1 kHz square wave (Low 0 V, High 4 V). CH1 looks at W1 and CH2 at the TIA output.

| Setting | Value |
| --- | --- |
| Wavegen W1 | Square, 1 kHz, amplitude 2 V, offset 2 V (0 V to 4 V) |
| Scope CH1 (W1, column 24) | DC, 2 V/div. Put 0 V one division above the center |
| Scope CH2 (output, column 10) | DC, 50 mV/div. Put 0 V at the bottom edge of the screen (four divisions below the center) |
| Time | 200 µs/div (two periods of 1 kHz) |
| Trigger | CH1, rising edge, 2 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/scope/14-transimpedance.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 LED (CH1), output (CH2, Iph 20 µA × 10 kΩ)
time: 200us/div
trigger: ch1 rising 2V
ch1: {wave: square 1kHz 2V offset 2V, range: 2V/div, position: 1div}
ch2: {wave: square 1kHz 0.1V offset 0.1V | rc 1us, range: 50mV/div, position: -4div}
cursors: [250us, 750us]
measure: [vmax, vmin, freq]
```

</details>

Fig. 3 is an expected picture with the photocurrent **assumed** to be 20 µA (it changes a lot with the distance and direction between the LED and D2). CH2 is 0.2 V while the LED is on and 0 V while it is off,
and cursors X1 (250 µs) and X2 (750 µs) read the middle of the on and off periods. Divide the height you read by 10 kΩ to get the photocurrent (20 µA for 0.2 V).
The corners of CH2 are rounded by the time constant τ (tau) = Rf × Cf = 1 µs. This is not visible on a screen of 200 µs per division, so set Time to 2 µs/div to magnify the rising edge.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Op amp (one of two in the package; the other is not used) | LM358 |
| D2 | Photodiode | BPW34 (C<sub>D</sub> 70 pF @ 0 V, about 75 µA at 1 klx; typical values from the datasheet) |
| Rf | Resistor (turns the photocurrent into a voltage) | 10 kΩ |
| Cf | Ceramic capacitor (feedback stability) | 100 pF |
| D1 | LED (red, 5 mm) | V<sub>F</sub> ≈ 1.9 V |
| R1 | Resistor (LED current) | 330 Ω |
| — | Signal source | 1 kHz square wave (0 V to 4 V). The LED current of 6.4 mA is within what W1 can supply (about 10 mA) |
| — | Power supply | ±5 V (AD3 Supplies; V+ = +5 V, V− = −5 V) |
| — | Instrument | AD3 W1 (signal source), Scope 1+/2+ (W1 and output), multimeter |

## Values to check

Cover the LED and D2 with the black tube before measuring. The photocurrent in the table is an assumption of 20 µA (a rough guide); the actual height changes with the distance. Read the values in proportion.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Output (while the LED is on) | 0.2 V (for I<sub>ph</sub> = 20 µA) | V<sub>out</sub> = I<sub>ph</sub> × Rf. Divide the height by 10 kΩ to get the photocurrent |
| Output (while the LED is off) | almost 0 V | With enough cover, only the dark current (nA) × 10 kΩ and the input offset of the LM358 (a few mV) |
| Voltage at the − input (column 16) | almost 0 V (does not move with light) | D2 stays at zero bias |
| Rise time of the output (10 % to 90 %) | about 2.2 µs | 2.2 × Rf × Cf. Read it with Time at 2 µs/div |
| Rise time with Cf removed | about 0.5 µs, with about 45 % overshoot | Faster, but it overshoots and rings. Cf is there for feedback stability |
| With the cover removed | a DC level appears (about 75 mV at 100 lx) | Room light (about 75 µA at 1 klx for the BPW34). The 100 Hz / 120 Hz flicker of the lighting also appears |
| Comparison: voltage of D2 received with only 10 kΩ in place of Rf | about −0.2 V (0.2 V forward across D2) | As the photocurrent grows, the forward current grows and the output stops being proportional |

## Verification with LTspice

`sim/14-transimpedance.cir` runs Fig. 1 as a transient analysis. D2 is modeled as a photocurrent source (a 1 kHz square wave between 0 and 20 µA, an **assumption**) and
C<sub>D</sub> of 70 pF (the typical value from the datasheet). Cf at 100 pF and at 0, and the comparison "received with a resistor only", are solved in the same file.
The op amp is a simple one-pole model (GBW 1 MHz). It is an **assumption** modeled on the LM358, not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Output (on) | 0.2 V | 0.200 V | Match |
| Output (off) | almost 0 V | 0 V | Match |
| Voltage at the − input | almost 0 V | 2 µV or less | Match |
| Rise time (Cf 100 pF) | about 2.2 µs | 2.05 µs | Match |
| With Cf removed | about 0.5 µs, about 45 % overshoot | 0.54 µs, maximum 0.290 V (45 % overshoot) | Match |
| Voltage of D2 received with a resistor only | about −0.2 V | −0.200 V | Match (the forward current of the diode is not in the model) |

</details>

## Sources

Original work.

See also: [Transimpedance amplifier (Wikipedia)](https://en.wikipedia.org/wiki/Transimpedance_amplifier), [Photodiode (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/フォトダイオード), [Vishay BPW34 datasheet](https://www.vishay.com/docs/81521/bpw34.pdf), [TI LM358 datasheet](https://www.ti.com/lit/ds/symlink/lm358.pdf)
