---
book: circuits
chapter: 4
id: 4-13
title: Instrumentation amplifier (three op amps)
tier: 200
source: 自作
ja: a859288e62f05a4812bf8a3c212c8a296a45b555
---

# 4-13 Instrumentation amplifier (three op amps)

The differential amplifier of 4-7 amplifies the difference between two inputs, but its input resistances are 10 kΩ and 110 kΩ: **different on the two sides, and small**.
The bridge of a strain gauge or a pressure sensor (a bridge of four resistors: when a resistor on one side changes, a small difference appears between the two midpoints)
has an output resistance of a few kΩ, so connecting 4-7 to it as it is loads the bridge and the difference cannot be read correctly.
**Put two voltage followers in front of the differential amplifier to receive the inputs** and the input resistance becomes almost infinite.
Bridge one resistor Rg between the − inputs of the two followers, and that one resistor sets the gain. This is the three-op-amp **instrumentation amplifier**,
the standard front end of measurement.

In this exercise you build an instrumentation amplifier with three of the amplifiers of an LM324 (four in a package), and check that the difference of a bridge excited by W1 (amplitude 47.6 mV) becomes
about 10 times larger, 0.48 V, and that the differential amplifier of 4-7 connected to the same bridge gives only 0.30 V.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/circuit/13-instrumentation-amp.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Instrumentation amp (U1, U2, Rg, U3) reads a bridge
parts:
  VP: vsource vp mid 5
  VN: vsource mid vm 5
  G1: ground 3,9
  W1: sine 2,2 2,4 2 l=$\mathrm{W1}$
  GW: ground 2,4
  R7: resistor 6,1 6,3 10k
  R8: resistor 6,3 6,5 10k
  G8: ground 6,5
  R5: resistor 4,3 4,6 10k
  R6: resistor 4,6 4,9 11k
  G6: ground 4,9
  U1: opamp 10,3.36 +up
  Rf1: resistor 9,5 12,5 10k
  Rg: resistor 9,5 9,8 2.2k
  Rf2: resistor 9,8 12,8 10k
  U2: opamp 10,10 +down
  R11: resistor 13,3.36 15,3.36 10k
  R12: resistor 15,2 19,2 10k
  R13: resistor 13,10 15,10 10k
  R14: resistor 15,10 15,12 10k
  G14: ground 15,12
  U3: opamp 17,6.4 +down
  OUT: port 21,6.4 out
points:
  vp: 2,7.5
  vm: 2,10.5
  mid: 2,9
wires:
  - mid -- 3,9
  - 2,2 -- 2,1 -- 4,1 -- 6,1
  - 4,1 -- 4,3
  - 6,3 -- 8,3
  - 8,3 |- U1.+
  - 4,6 -- 7,6
  - 7,6 |- U2.+
  - 9,5 |- U1.-
  - 9,8 |- U2.-
  - U1.out -- 12,3.36
  - 12,5 -- 12,3.36 -- 13,3.36
  - U2.out -- 12,10
  - 12,8 -- 12,10 -- 13,10
  - 15,3.36 -- 15,2
  - 15,3.36 |- U3.-
  - 15,10 |- U3.+
  - 19,2 -- 19,6.4
  - U3.out -- 19,6.4 -- 21,6.4
notes:
  - text 7,2.7 blue: A
  - text 5,5.7 blue: B
style:
  grid: on
  pitch: 1.2
spice:
  U1: vp=5 vn=-5
  U2: vp=5 vn=-5
  U3: vp=5 vn=-5
```

</details>

- VP and VN at the lower left are the ±5 V supply. They are made with V+ and V− of the AD3 Supplies, as in 4-1
- **The bridge on the left** is excited by W1 (1 kHz, amplitude 2 V). Midpoint A of the right arm (R7 and R8, 10 kΩ and 10 kΩ) is exactly half of W1,
  and midpoint B of the left arm (R5 and R6, 10 kΩ and 11 kΩ) is 11/21 = 0.524 times W1. The difference V<sub>B</sub> − V<sub>A</sub> is 0.0238 times W1 (amplitude 47.6 mV),
  and A and B both swing about 1 V (the common-mode component). R6 is 11 kΩ to make the case where the sensor resistance has changed by 10 %
- **Input stage (U1, U2)**: the + inputs receive A and B. No current flows into a + input, so the bridge is not loaded.
  By the virtual short, the two ends of Rg are at A and B, and a current of (V<sub>B</sub> − V<sub>A</sub>) / Rg flows in Rg. The same current flows in Rf1 and Rf2,
  so the difference between the two outputs is spread **(1 + 2 × Rf / Rg) times = 1 + 20 k / 2.2 k = 10.1 times**. The common-mode component passes at 1 times
- **Difference stage (U3)**: the differential amplifier of 4-7 with all four resistors at 10 kΩ, a gain of 1. It takes out only the difference of the input-stage outputs and removes the common-mode component.
  The overall gain is 10.1, and the output is **10.1 × 47.6 mV = 0.48 V** (amplitude)
- To change the gain, **change only the one resistor Rg** (21 times with 1 kΩ, 3 times with 10 kΩ). Leave the four matched resistors of the difference stage as they are

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/breadboard/13-instrumentation-amp.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (LM324 turned 180°)
board: half
parts:
  AD3:
    type: device
    at: top
    label: AD3 (Supplies ±5V, W1, Scope)
    pins: [1+, W1, V+, GND, 2+, 1-, 2-, V-]
  U1: dip14 @ e12 r180 LM324
  R7: resistor b3 b7 10k
  R8: resistor a7 -t7 10k cap=right
  R5: resistor d3 d11 10k cap=below:2,0
  R6: resistor a11 -t11 11k cap=right
  Rg: resistor i13 i17 2.2k cap=right
  Rf1: resistor j13 j10 10k cap=left
  Rf2: resistor h17 h21 10k cap=right
  R11: resistor c10 c17 10k
  R12: resistor b17 b23 10k cap=above
  R13: resistor d21 d16 10k cap=right
  R14: resistor a16 -t16 10k cap=right
wires:
  - AD3.1+ -- a2 yellow
  - AD3.W1 -- a3 yellow
  - c2 -- c3 yellow
  - AD3.V+ -- +t5 red
  - AD3.GND -- -t13 black
  - AD3.2+ -- a18 green
  - AD3.1- -- -t26 black
  - AD3.2- -- -t27 black
  - AD3.V- -- -b30 blue
  - a15 -- +t15 red
  - j15 -- -b15 blue
  - e7 -- f7 orange
  - g7 -- g14 orange
  - e11 -- f11 white
  - h11 -- h16 white
  - i12 -- i10 green
  - f10 -- e10 green
  - g18 -- g21 orange
  - e21 -- f21 orange
  - c18 -- c23 green
  - b12 -- b13 white
  - a14 -- -t14 black
notes:
  - text below: Top red +5V, top blue GND, bottom blue −5V (V−)
```

</details>

- **Insert the LM324 turned 180°** (notch on the right, pin 1 at the upper right). Pin 4 (+5 V) lands in column 15 of the upper block and pin 11 (−5 V) in column 15 of the lower block,
  so the short wires `a15 → +t15` and `j15 → -b15` supply power. **The two amplifiers in the lower block (pins 8–10 and 12–14) are the input stage, and one amplifier in the upper block (pins 1–3) is the difference stage**.
  The remaining amplifier in the upper block (pins 5–7) is not used, but a floating input can make it oscillate and shake the supply,
  so it is made a follower with its + input tied to GND (white `d12 → d13`, black `a14 → -t14`)
- The AD3 is drawn as one box. V+ goes to the top red rail, GND to the top blue rail, and V− around the right end to the bottom blue rail. The current is a few mA, within the rough guide for the USB-powered Supplies (1 W for the two rails, 200 mA at 5 V)
- **The bridge is at the upper left**: W1 (yellow) is column 3. R7 (row b) and R5 (row d) start from column 3 and make A (column 7) and B (column 11). R8 (10 kΩ) and R6 (11 kΩ) go from columns 7 and 11 to the top blue rail (GND).
  Scope 1+ goes into column 2 and sees W1 through the short yellow wire `c2 → c3`
- **A and B to the input stage**: A goes down to the lower block by orange `e7 → f7`, and on to the + input of U1 (pin 10, column 14) by `g7 → g14`. B goes to the + input of U2 (pin 12, column 16) by white `e11 → f11` and `h11 → h16`.
  The two run in rows g and h, so they do not cross
- **Input stage**: Rg (row i) sits between the two − inputs (column 13 of pin 9 and column 17 of pin 13). The U1 output (pin 8, column 12) goes out to column 10 by green `i12 → i10`, and Rf1 (row j) brings it back to column 13.
  The U2 output (pin 14, column 18) goes out to column 21 by orange `g18 → g21`, and Rf2 (row h) brings it back to column 17
- **Difference stage**: the U1 output (column 10) goes up to the upper block by green `f10 → e10`, and through R11 (row c) to the − input of U3 (pin 2, column 17). The U2 output (column 21) goes up by orange `e21 → f21`,
  and through R13 (row d) to the + input of U3 (pin 3, column 16). R14 goes from column 16 to GND, and R12 sits between columns 17 and 23; column 23 returns to the output (pin 1, column 18) by green `c18 → c23`.
  Scope 2+ (green) goes into column 18 of the output (`a18`)

## Instrument settings

Use the Analog Discovery 3 (AD3) Scope as the oscilloscope. This exercise compares the amplitudes of two 1 kHz sine waves, far lower than 10 MHz.
CH1 looks at W1 (the bridge excitation) and CH2 at the output. Also check that the output swings in the same direction as the excitation (a positive difference, because the B side is larger).

| Setting | Value |
| --- | --- |
| Wavegen W1 | Sine, 1 kHz, amplitude 2 V, offset 0 V |
| Scope CH1 (W1, column 2) | DC, 1 V/div |
| Scope CH2 (output, column 18) | DC, 200 mV/div |
| Time | 200 µs/div (two periods of 1 kHz) |
| Trigger | CH1, rising edge, 0 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/scope/13-instrumentation-amp.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Drive (CH1, amplitude 2 V), output (CH2, 0.48 V)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 2V, range: 1V/div}
ch2: {wave: sine 1kHz 0.481V, range: 200mV/div}
cursors: [250us, 750us]
measure: [vpp, freq]
```

</details>

In Fig. 3, CH1 is 4 Vpp (4 divisions) and CH2 is 0.96 Vpp (about 4.8 divisions). With cursors X1 (250 µs) and X2 (750 µs) on the peak and the trough, CH2 reads +0.48 V and −0.48 V.
It swings in the same direction as CH1. The common-mode component of A and B (amplitude about 1 V) hardly remains in the output.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1, U2, U3 | Op amp (three of the four amplifiers of one LM324) | LM324 |
| R5, R7, R8 | Resistors (bridge) | 10 kΩ each |
| R6 | Resistor (the bridge arm where the sensor changed by 10 %) | 11 kΩ |
| Rg | Resistor (the one that sets the gain) | 2.2 kΩ |
| Rf1, Rf2 | Resistors (input-stage feedback) | 10 kΩ each |
| R11–R14 | Resistors (difference stage; the better matched, the more common mode is removed; ±1 % metal film) | 10 kΩ each |
| — | Signal source | 1 kHz sine wave, amplitude 2 V (bridge excitation) |
| — | Power supply | ±5 V (AD3 Supplies; V+ = +5 V, V− = −5 V) |
| — | Instrument | AD3 W1 (signal source), Scope 1+/2+ (excitation and output), multimeter |

## Values to check

Feed W1 and read the amplitudes on the oscilloscope. To see A, B and the input-stage outputs, move Scope 1+. The values in the table are calculated.
Gain G = (1 + 2 × 10 kΩ / 2.2 kΩ) × 1 = 10.1.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| A (column 7) | amplitude 1.00 V | W1 × 10/20 |
| B (column 11) | amplitude 1.05 V | W1 × 11/21. The difference is 47.6 mV and the common mode about 1 V |
| U1 output (column 10) | amplitude 0.78 V | A − (10 k / 2.2 k) × 47.6 mV. The input stage spreads the difference |
| U2 output (column 21) | amplitude 1.26 V | B + 4.55 × 47.6 mV |
| Output (column 18) | amplitude 0.48 V (same direction as W1) | 10.1 × 47.6 mV. The 1 V of common mode disappears |
| Output with Rg changed to 1 kΩ | amplitude 1.0 V | Gain 21. The one resistor Rg sets the gain |
| Comparison: differential amplifier of 4-7 (10 kΩ / 100 kΩ, gain 10) on the same bridge | amplitude about 0.30 V (60 % of the calculated 0.48 V) | The input resistances of 4-7 (10 kΩ and 110 kΩ) load the bridge (output resistance about 5 kΩ) |
| Comparison: output with R14 of the difference stage 1 % larger and the bridge balanced (R6 = 10 kΩ) | about 10 mVpp | 0.5 % of the common mode (2 Vpp) leaks through. The mismatch of the difference-stage resistors sets the common-mode rejection |

The common-mode leakage is set by the mismatch of the difference-stage resistors and does not depend on the input-stage gain. **The input stage spreads only the difference before handing it to the difference stage**,
so the smaller Rg and the higher the gain, the better the ratio of leakage to signal (common-mode rejection ratio, CMRR). Commercial instrumentation amplifier ICs (such as the INA128)
put these three op amps and matched resistors on one chip.

## Verification with LTspice

`sim/13-instrumentation-amp.cir` runs Fig. 1 as a transient analysis. The same file also holds the two comparisons (the differential amplifier of 4-7 connected to the same bridge,
and only the common mode fed into a balanced bridge), side by side with the case where a difference-stage resistor is off by 1 %.
The op amp is a simple one-pole model (GBW 1 MHz). It is an **assumption** modeled on the LM324, not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Amplitudes of A and B | 1.00 V and 1.05 V | 1.000 V and 1.047 V | Match |
| Amplitudes of the U1 and U2 outputs | 0.78 V and 1.26 V | 0.783 V and 1.264 V | Match |
| Output amplitude | 0.48 V | 0.480 V | Match |
| Output with the differential amplifier of 4-7 | about 0.30 V | 0.303 V | Match |
| Common mode only (no resistor mismatch) | 0 V | 0 V | Match |
| Common mode only (R14 off by 1 %) | about 10 mVpp | 9.9 mVpp | Match |

</details>

## Sources

Original work.

See also: [Instrumentation amplifier (Wikipedia)](https://en.wikipedia.org/wiki/Instrumentation_amplifier), [Wheatstone bridge (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ホイートストンブリッジ), [TI LM324 datasheet](https://www.ti.com/lit/ds/symlink/lm324.pdf)
