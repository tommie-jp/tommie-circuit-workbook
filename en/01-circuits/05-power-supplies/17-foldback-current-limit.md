---
book: circuits
chapter: 5
id: 5-17
title: Current limit (foldback)
tier: 200
source: 自作
ja: da76dbc71d64a5ff08e361d12698c6cd3593f488
---

# 5-17 Current limit (foldback)

When the output of the series regulator of 5-2 is shorted, the whole input voltage is applied to the control transistor, a large current flows and it is destroyed.
A current limit is a mechanism that sets the upper limit of the current from the voltage across a sensing resistor R<sub>SC</sub>, and **foldback** goes further: the lower the output voltage falls, the lower the limit itself goes.
The current when shorted is about 1/3 of the normal limit, so the heat in the transistor stays much smaller. The name comes from the V-I line folding back in the shape of "⊃".

The circuit of this exercise is a 5 V supply in which an LM358 follower copies a 5.1 V reference (zener) to the output and a 2SC1815 (Q1) adds current, with a foldback made of Q2 and three resistors.
The base of Q2 receives k × V<sub>E</sub> (k = R2 ÷ (R1 + R2) = 0.636), the voltage of the emitter of Q1, V<sub>E</sub> = V<sub>OUT</sub> + I × R<sub>SC</sub>, divided by R1 and R2.
The emitter of Q2 is the output, so Q2 turns on and starts to steal the base current of Q1 when

k × (V<sub>OUT</sub> + I × R<sub>SC</sub>) − V<sub>OUT</sub> = V<sub>BE</sub> (about 0.75 V) → I = [V<sub>BE</sub> + V<sub>OUT</sub> × (1 − k)] ÷ (k × R<sub>SC</sub>)

For V<sub>OUT</sub> = 4.9 V this is about 33 mA, and when shorted (V<sub>OUT</sub> = 0) about 10 mA (calculated values; 31 mA and 11 mA in LTspice below).
The output voltage is in the formula, so the lower the output falls, the lower the limit goes.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/circuit/17-foldback-current-limit.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 5 V supply with foldback current limit (12 V input)
parts:
  VIN: vcc 2,1 12V
  RZ: resistor 2,1 2,3.5 680
  DZ: zener 2,6 2,3.5 5.1V
  G1: ground 2,6
  U1B: opamp 5,3.5 +up LM358
  RB: resistor 6.5,3.5 7.8,3.5 4.7k
  Q1: npn 9,3.5 2SC1815
  RSC: resistor 10,5 13,5 120
  M2: voltmeter 10,3 13,3 l=$\mathrm{CH2}$
  R1: resistor 9,5 9,7.5 3.9k
  R2: resistor 9,7.5 9,9.5 6.8k
  G2: ground 9,9.5
  Q2: npn 7,7.5 mirror 2SC1815
  RL: resistor-var 15,5 15,9.5 1k
  G3: ground 15,9.5
  M1: voltmeter 17,5 17,9.5 l=$\mathrm{CH1}$
  G4: ground 17,9.5
wires:
  - 2,1 -- 9,1
  - 9,1 -| Q1.C
  - 2,3.5 |- U1B.+
  - U1B.out -- 6.5,3.5
  - 7.8,3.5 -- 8,3.5 -| Q1.B
  - Q1.E -| 9,5
  - 9,5 -- 10,5
  - 10,5 -- 10,3
  - 13,3 -- 13,5
  - 13,5 -- 15,5 -- 17,5
  - 9,7.5 -| Q2.B
  - Q2.C |- 8,4.5
  - 8,4.5 -- 8,3.5
  - Q2.E -| 7,10.5
  - 13,5 -- 13,10.5
  - 13,10.5 -- 7,10.5 -- 4,10.5
  - 4,10.5 |- U1B.-
style:
  grid: on
  pitch: 1.2
spice:
  U1B: vp=12 vn=0
```

</details>

- The input is 12 V (bench power supply). The output of the LM358 rises only to about 1.5 V below its supply, and the base of Q1 needs up to the output + the voltage across R<sub>SC</sub> + 0.7 V (about 9.6 V at most), so 5 V or 9 V is not enough
- DZ (5.1 V) and RZ (680 Ω (ohms), about 10 mA) are the reference. U1B (the second circuit of the LM358) is a follower with its output connected to −, and keeps the output at the same voltage as the reference.
  R<sub>SC</sub> is inside the feedback loop, so the output does not drop when the current rises
- RB (4.7 kΩ) is the resistor from the output of U1B to the base of Q1. When Q2 turns on, it takes over the current of RB and throttles Q1. The larger RB is, the easier the job of Q2
- R<sub>SC</sub> (120 Ω) is the resistor that senses the current, and R1 (3.9 kΩ) and R2 (6.8 kΩ) are the foldback voltage divider
- RL (a 1 kΩ trimmer potentiometer wired as a rheostat) is the load. CH1 is the output, and CH2 is across R<sub>SC</sub> (with 120 Ω, 1 mA = 0.12 V)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/breadboard/17-foldback-current-limit.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard build (U1 uses circuit 2, red rail 12 V)
board: half
parts:
  PSU:
    type: device
    at: top
    label: Bench power supply (12 V, 100 mA limit)
    pins: ["-", "+"]
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (CH1, 2-)
    pins: [1+, 2-, 1-]
  AD1:
    type: device
    at: bottom
    label: Analog Discovery 3 (2+)
    pins: [2+]
  U1: dip8 @ e5 LM358
  RZ: resistor b1 b8 680
  DZ: zener c8(K) c3(A) 5.1V
  RB: resistor d6 d9 4.7k
  Q1: transistor f12 f13 f14 2SC1815
  RSC: resistor h12 h16 120
  R1: resistor i12 i22 3.9k
  R2: resistor j22 -b23 6.8k
  Q2: transistor f20 f21 f22 2SC1815
  RL: potentiometer i25(1) i26(W) i27(2) 1k
wires:
  - PSU.- -- -t2 black
  - PSU.+ -- +t4 red
  - +t1 -- a1 red
  - a3 -- -t3 black
  - a5 -- +t5 red
  - +t30 -- +b30 red
  - -t29 -- -b29 black
  - a7 -- a16 blue
  - e9 -- f9 orange
  - e16 -- f16 blue
  - g9 -- g14 orange
  - j13 -- +b13 red
  - j21 -- j14 orange
  - g20 -- g16 blue
  - h20 -- h25 blue
  - g25 -- g26 white
  - j27 -- -b27 black
  - g5 -- g6 white
  - g7 -- g8 white
  - j8 -- -b8 black
  - AD.1+ -- d16 yellow
  - AD.2- -- c16 purple
  - AD.1- -- -t20 black
  - AD1.2+ -- j12 green
```

</details>

- The LM358 sits in columns 5 to 8. The second circuit on row e above is used (pin 5 IN2+ = column 8, pin 6 IN2− = column 7, pin 7 OUT2 = column 6, pin 8 V+ = column 5).
  For the unused first circuit, on row f below, join OUT1 and IN1− (columns 5 and 6) and IN1+ and V− (columns 7 and 8) with short white wires, and connect V− (column 8) to GND
- Reference: from the red rail (12 V) to column 1, then through RZ (`b1`–`b8`) to column 8 (IN2+). Plug DZ with its cathode (stripe) in column 8 and its anode in column 3, and connect column 3 to GND
- RB (`d6`–`d9`) goes from OUT2 to column 9, an orange wire carries it to column 9 of the lower block, and `g9`–`g14` goes to B of Q1 (column 14)
- Q1 (2SC1815), flat face toward you, has E, C, B from the left (columns 12, 13, 14). C goes to the lower red rail (12 V) (`j13`)
- From E (column 12), R<sub>SC</sub> (`h12`–`h16`) goes to column 16 (output) and R1 (`i12`–`i22`) to column 22 (B of Q2). R2 (`j22`) goes to GND
- On Q2 (columns 20 to 22, E, C, B), C (column 21) goes to B of Q1 by the orange wire `j21`–`j14`, and E (column 20) goes by blue wires to column 16 of the output and to the load RL (columns 25 to 27)
- A blue wire carries column 16 of the output to the upper block, and `a16`–`a7` returns it to IN2− (column 7). CH1 (1+) and 2− go to column 16 above, and 2+ to E of Q1 (`j12`)
- The upper and lower red and blue rails are joined at columns 29 and 30

The current through the breadboard is at most 31 mA plus 15 mA for the reference and divider, which is within the range of the breadboard (200 mA per hole).

## Instrument settings

The power comes from the bench power supply (12 V, current limit 100 mA, as insurance in case the current limit of this circuit does not work). 12 V cannot be made with Supplies of the AD3 (±5 V).
Only Scope of the AD3 is used. Set CH1 and CH2 both to 1 V/div with 0 V one division from the bottom (−4 div), the time base to 1 s/div, and trigger in single mode on the rising edge of CH2 at 0.592 V.
Set RL to 1 kΩ and arm the trigger, then turn it at a constant speed down to 0 Ω over about 8 seconds.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/scope/17-foldback-current-limit.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Load 1 kΩ to 0 Ω in 8 s, folds at 31 mA, 11 mA short
time: 1s/div
trigger: ch2 rising 0.592V at -5div
ch1: {wave: "= 1000 * max(1 - max(t, 0s) / 8s, 0) * min(4.93V / (1000 * max(1 - max(t, 0s) / 8s, 0) + 0.001), 10.66mV / max(1 - 4.159 * max(1 - max(t, 0s) / 8s, 0), 0.001))", range: 1V/div, position: -4div}
ch2: {wave: "= 120 * min(4.93V / (1000 * max(1 - max(t, 0s) / 8s, 0) + 0.001), 10.66mV / max(1 - 4.159 * max(1 - max(t, 0s) / 8s, 0), 0.001))", range: 1V/div, position: -4div}
cursors: [6.73s, 8.2s]
measure: [vmax, vmin]
notes:
  - text ch2 6.73s 3.73V: Folds back at 31 mA
```

</details>

Fig. 3 is the ideal (calculated) screen, drawn by approximating the LTspice result below with a formula. Read it as follows.

- 0 to 6.7 s (RL from 1 kΩ to 160 Ω): CH1 is flat at 4.93 V. CH2 (= current × 120 Ω) rises as the load gets heavier
- X1 (6.73 s, RL ≈ 158 Ω): the current reaches 31 mA (CH2 3.73 V) and Q2 turns on. This is the corner where the V-I line folds back
- To the right of X1: the current **falls** while the output voltage also falls. With an ordinary current limit (the CC of the bench power supply in 13-2) the current would stay flat at 31 mA, but with foldback it falls
- X2 (8.2 s, shorted): CH1 is 0 V and CH2 is 1.28 V (= 10.7 mA). The short-circuit current is about 1/3 of the normal limit

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Op-amp (DIP-8) | LM358 (the second circuit is used) |
| Q1, Q2 | NPN transistor | 2SC1815 |
| DZ | Zener diode (0.5 W) | 5.1 V (about 10 mA, dissipation about 50 mW) |
| RZ | Resistor (1/4 W) | 680 Ω (dissipation about 70 mW) |
| RB | Resistor (1/4 W) | 4.7 kΩ |
| R<sub>SC</sub> | Resistor (**1/2 W**) | 120 Ω (0.12 W at 31 mA. It is over half of 1/4 W, so 1/2 W) |
| R1 | Resistor (1/4 W) | 3.9 kΩ |
| R2 | Resistor (1/4 W) | 6.8 kΩ |
| RL | Trimmer potentiometer (wired as a rheostat, around 0.5 W) | 1 kΩ (maximum dissipation about 0.15 W at 158 Ω) |
| — | Power supply | Bench power supply 12 V (current limit 100 mA). Because of the upper limit of the LM358 output and the base voltage of Q1, it does not work at 5 V |
| — | Instrument | Scope of the AD3 (1+ = output, 2+ and 2− = across R<sub>SC</sub>) |

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Output (light load) | 4.93 V | The follower copies the reference (the voltage of the zener at 10 mA) |
| Foldback current (X1) | 31 mA (RL ≈ 158 Ω) | The limit. The last point where the output is held |
| Short-circuit current (X2) | 10.7 mA | It folds back to about 1/3 of the limit |
| Dissipation in Q1 when shorted | about 0.10 W, (12 V − 1.06 V) × 10.7 mA | Plenty of margin to the 400 mW maximum rating of the 2SC1815 |
| With an ordinary current limit (shorted at 31 mA) | about 0.26 W ((12 V − 3.7 V) × 31 mA, calculated value) | Foldback cuts the heat in Q1 to 1/2.6 |
| Maximum dissipation in Q1 | about 0.15 W (a little before the foldback point) | No heat sink is needed |

- Foldback has a weakness too. With a load that draws a large current at the moment of switching on, such as a lamp or a motor, the output may stay low and never come up
  (it settles where the limit has dropped). If this circuit is switched on with RL left at 100 Ω, the output stops at about 1.9 V (from the V-I points of LTspice below)
- Removing R2 (k = 1) makes it an ordinary current limit (the limit is V<sub>BE</sub> ÷ R<sub>SC</sub> ≈ 6 mA). k sets how strongly it folds back

## Verification with LTspice

`sim/17-foldback-limit.cir` moved the load of Fig. 1 from 1 kΩ to 0 Ω in 8 seconds (the load is a behavioral current source whose resistance value changes with time). Q1 and Q2 are the same assumed 2SC1815 model as in 5-2,
DZ is the same assumed model as in 5-2, and the LM358 is the same general-purpose model as in the exercises of 04-opamps (output High assumed to be the supply − 1.5 V).

<details><summary>Results table</summary>

| Measure | Value in the text | LTspice | Match |
| --- | --- | --- | --- |
| Output (light load) | 4.93 V | 4.929 V | Agrees |
| Foldback current and RL at that point | 31 mA, 158 Ω | 31.1 mA, 158 Ω (6.73 s) | The value in the text is the LTspice reading |
| Estimate from the formula (V<sub>BE</sub> 0.75 V) | 33 mA, 10 mA | 31.1 mA, 10.7 mA | Close (V<sub>BE</sub> of Q2 moves within 0.75 to 0.8 V with the current) |
| Short-circuit current | 10.7 mA | 10.66 mA | Agrees |
| Dissipation in Q1 when shorted | about 0.10 W | 97 mW | Agrees |
| Maximum dissipation in Q1 | about 0.15 W | 147 mW | Agrees |
| Maximum dissipation in R<sub>SC</sub> | 0.12 W | 116 mW | Agrees |
| Output and current with RL 100 Ω | about 1.9 V | 1.88 V, 18.7 mA | Agrees |

</details>

## Sources

Original work.

See also: [Foldback (power supply design) (Wikipedia)](https://en.wikipedia.org/wiki/Foldback_(power_supply_design)), [LM358 datasheet (TI)](https://www.ti.com/lit/ds/symlink/lm358.pdf)
