---
book: circuits
chapter: 3
id: 3-9
title: Monostable (two transistors)
tier: 200
source: 自作
era: 古
ja: 0d2f2ed6d9c6bb245d2623beca742fe9f7760a1a
---

# 3-9 Monostable (two transistors)

In the astable multivibrator of 3-1, both feedback paths were capacitors, and it could stay in neither state.
If you replace one of the feedback paths with a resistor instead of a capacitor, you get a circuit that
**stays in one state (stable), and stays in the other (quasi-stable) only for a fixed time before returning**.
This is the monostable multivibrator. Give it one trigger pulse and it **puts out a single pulse whose width is set
by R and C**.
It is the classic two-transistor form of what the 555 monostable of 3-3 does.

- **Stable state**: Q2 on, Q1 off. The base of Q2 keeps receiving current from R2, so left alone the circuit stays
  this way
- **Trigger**: a positive pulse into the base of Q1 turns Q1 on, and the collector of Q1 falls. That fall passes
  through C1 and pushes the base of Q2 below GND, and Q2 turns off
- **Quasi-stable state**: while Q2 is off, the collector of Q2 sends current through R3 into the base of Q1 and keeps
  Q1 on (the resistor feedback).
  The base of Q2 is charged from C1 through R2, and when it comes back to about 0.6 V, Q2 turns on and Q1 loses its
  base current and turns off. The circuit is back in the stable state

The pulse width is set by the same formula as the on time of one side in 3-1. In this exercise W1 gives a trigger every
second, and the oscilloscope shows a pulse of about 0.26 s at the collector of Q2 (the output) and the base of Q2
slowly coming back during that time.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/03-oscillators/circuit/09-transistor-monostable.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Monostable (C1 and R3 feedback, DT triggers Q1 base)
parts:
  VCC: vcc 1,1 5V
  R1: resistor 1,1 1,3 330
  D1: led 1,3 1,4 red
  Q1: npn 1,6 mirror 2SC1815
  G1: ground 1,7
  C1: ecap 2,4 3,4 10u
  R2: resistor 7,1 7,3 47k
  RC2: resistor 10,1 10,3 1k
  Q2: npn 10,6 2SC1815
  G2: ground 10,7
  R3: resistor 9,5 8,5 10k
  DT: diode 4,9 4,7 1N4148
  CT: capacitor 3,9 4,9 10n
  W1: square 2,9 2,11 l=$\mathrm{W1}$
  G3: ground 2,11
  RT: resistor 5,9 5,11 10k
  G4: ground 5,11
  M1: voltmeter 12,4 12,6 l=$\mathrm{CH1}$
  G5: ground 12,6
  M2: voltmeter 8,7 8,9 l=$\mathrm{CH2}$
  G6: ground 8,9
wires:
  - 1,1 -- 7,1
  - 7,1 -- 10,1
  - 1,4 |- Q1.C
  - Q1.E |- 1,7
  - 1,4 -- 2,4
  - 3,4 -- 7,4
  - 7,3 -- 7,4
  - 7,4 -- 7,6
  - 7,6 -- 8,6
  - 8,6 -- Q2.B
  - 8,6 -- 8,7
  - 10,3 -- 10,4
  - 10,4 -- 10,5
  - 10,5 |- Q2.C
  - 10,4 -- 12,4
  - Q2.E |- 10,7
  - 10,5 -- 9,5
  - 8,5 -- 4,5
  - 4,5 -- 4,6
  - 4,6 -- Q1.B
  - 4,7 -- 4,6
  - 2,9 -- 3,9
  - 4,9 -- 5,9
style:
  grid: on
```

</details>

- In Fig. 1, Q1 is on the left and Q2 on the right. **C1 goes from the collector of Q1 to the base of Q2** (the same
  capacitor feedback as in 3-1), and **R3 goes from the collector of Q2 to the base of Q1** (the resistor feedback).
  Where the wire of R3 (row 5) crosses the wire coming down from R2 to the base of Q2 (column 7) there is no dot, so
  they are not connected
- The trigger input is at the lower left. CT (10 nF) and RT (10 kΩ; Ω is ohm) differentiate the rising edge of the
  square wave from W1 into a spike about 0.1 ms wide (time constant τ (tau) = 0.1 ms).
  DT (1N4148) passes only the positive spike to the base of Q1 and blocks the negative spike of the falling edge
- The LED (D1) is at the collector of Q1 and lights only during the pulse (while Q1 is on). CH1 is the collector of
  Q2 (the output) and CH2 the base of Q2 (the point that sets the time)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/03-oscillators/breadboard/09-transistor-monostable.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard build (Q1 and trigger left, Q2 right)
board: half
parts:
  AD3:
    type: device
    at: top
    label: AD3 Supplies 5V
    pins: [V+, GND]
  SC:
    type: device
    at: bottom
    label: AD3 Wavegen and Scope
    pins: [W1, 1-, 2-, 2+, 1+]
  R1: resistor b2 b5 330
  D1: led c5(A) c7(K) red i=8.6mA vf=2.0V
  C1: capacitor/electrolytic a7(+) a11(-) 10uF v=16V
  R2: resistor b11 b15 47k
  RC2: resistor b18 b21 1k
  Q1: transistor h6 h7 h8 2SC1815 cap=right
  Q2: transistor h17(B) h18(C) h19(E) 2SC1815
  R3: resistor g13 g18 10k
  DT: diode g3 g8 1N4148 cap=above:-1,0
  CT: capacitor i1 i3 10n
  RT: resistor j3 -b3 10k
wires:
  - AD3.V+ -- +t1 red
  - AD3.GND -- -t4 black
  - +t2 -- a2 red
  - +t15 -- a15 red
  - +t21 -- a21 red
  - -t29 -- -b29 black
  - j6 -- -b6 black
  - j19 -- -b19 black
  - e7 -- f7 orange
  - d11 -- d17 green
  - e17 -- f17 green
  - e18 -- f18 orange
  - j8 -- j13 yellow
  - SC.W1 -- j1 yellow
  - SC.1+ -- j18 orange
  - SC.2+ -- j17 green
  - SC.1- -- -b10 black
  - SC.2- -- -b12 black
```

</details>

Like the schematic, Fig. 2 has Q1 on the left and Q2 on the right. The upper block (rows a–e) holds the resistors, the
LED and C1, and the lower block (rows f–j) the transistors and the trigger.

- The power supply is the AD3 Supplies (V+ at 5 V). V+ goes to the top + rail and GND to the top − rail, joined to the
  bottom − rail by the black wire in column 29.
  The current is about 8.6 mA for the LED and about 4.9 mA for Q2, within the range of V+
- **Looking at the flat face of a 2SC1815, the pins are E, C, B from the left.** Q1 has its flat face toward you (row
  j side), with E, C, B in columns 6, 7, 8.
  Q2 has its flat face away from you, with B, C, E in columns 17, 18, 19 (the same orientation as Q2 in 3-1)
- Column 7 (collector of Q1) is carried up by an orange wire across the gap, where the cathode of D1 and the + of C1
  are plugged in. The − of C1 (column 11) is the base side of Q2, and one end of R2 is also in column 11. A green wire
  (row d) carries column 11 to column 17, and it crosses the gap to the base of Q2 (`h17`)
- Column 18 (collector of Q2) is joined to RC2 above by an orange wire. R3 (`g13`–`g18`) and the yellow wire
  (`j8`–`j13`) are the resistor feedback from the collector of Q2 back to the base of Q1 (column 8)
- The trigger is at the lower left. Plug W1 (yellow) into `j1`, differentiate it with CT (`i1`–`i3`) and RT (column 3
  to the bottom − rail), and pass it through DT (`g3`–`g8`, cathode in column 8) to the base of Q1
- Scope 1+ (orange) goes to the collector of Q2 (`j18`) and 2+ (green) to the base of Q2 (`j17`). 1− and 2− go to the
  bottom − rail

## Instrument settings

The oscilloscope is the AD3 Scope. This exercise looks at the width of a 0.26 s pulse and the way the base of Q2 comes
back (a waveform in time), far slower than 10 MHz.
The trigger comes from W1 of Wavegen.

| Setting | Value |
| --- | --- |
| Wavegen W1 | Square, 1 Hz, amplitude 2.5 V, offset 2.5 V (0–5 V) |
| Scope CH1 (collector of Q2, column 18) | DC, 1 V/div |
| Scope CH2 (base of Q2, column 17) | DC, 1 V/div |
| Time | 100 ms/div, trigger position 1 div from the left. 0 V of both channels 1 div below the center |
| Trigger | CH1, rising edge, 2.5 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/03-oscillators/scope/09-transistor-monostable.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Output (CH1) 0.26 s pulse, Q2 base (CH2) from −2.7 V
time: 100ms/div
trigger: ch1 rising 2.5V at -4div
ch1: {wave: "= 0.14V + 4.47V * step(t) * (1 - step(t - 264.5ms))", range: 1V/div, position: -1div}
ch2: {wave: "= 0.7V * (1 - step(t)) + step(t) * (1 - step(t - 264.5ms)) * (5V - 7.71V * exp(-t / 470ms)) + 0.7V * step(t - 264.5ms)", range: 1V/div, position: -1div}
cursors: [1ms, 265.5ms]
measure: [vmax, vmin]
```

</details>

Fig. 3 is the expected waveform drawn with the LTspice values (see "Verification with LTspice" below), not a
measurement. At the trigger, CH1 rises from 0.14 V to 4.6 V and returns after the cursor spacing of 264.5 ms.
At the same instant CH2 jumps from 0.7 V to −2.7 V and rises toward 5 V with the time constant of R2 and C1 (0.47 s).
The pulse ends where it reaches 0.6 V. At the next rising edge of W1 (1 s later) the same thing happens again.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| Q1, Q2 | NPN transistor | 2SC1815 |
| R1 | Resistor (LED current limit) | 330 Ω |
| R2 | Resistor (sets the time) | 47 kΩ |
| C1 | Electrolytic capacitor (sets the time) | 10 µF (µ is micro) |
| RC2 | Resistor (collector of Q2) | 1 kΩ |
| R3 | Resistor (feedback) | 10 kΩ |
| CT | Ceramic capacitor (differentiates the trigger) | 10 nF (103) |
| RT | Resistor (differentiates the trigger) | 10 kΩ |
| DT | Small-signal diode | 1N4148 |
| D1 | LED (red, 5 mm) | V<sub>F</sub> ≈ 2.0 V |
| — | Power supply | 5 V (V+ of the AD3 Supplies) |
| — | Signal source and instrument | AD3 Wavegen W1 (trigger), Scope 1+/2+ |

## Values to check

The pulse width is the time from where the base of Q2 is pushed down (about −2.7 V) until charging toward 5 V brings
it to 0.6 V:

t ≈ R2 × C1 × ln((5 − (−2.7)) / (5 − 0.6)) = 47 kΩ × 10 µF × ln(7.7 / 4.4) ≈ **0.263 s**

The push-down stays at about 2.7 V rather than 5 V because, as in 3-1, the LED at the collector of Q1 lets that
collector rise only to 3.5 V when Q1 is off.
The common formula 0.693 × R2 × C1 (0.33 s) assumes a push-down equal to the 5 V supply, and comes out 20 % too long
for this circuit.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Width of the output (CH1) pulse | about 0.26 s | Set by R2 × C1. It does not depend on the width of the trigger (0.1 ms) |
| Output level (during the pulse / while waiting) | about 4.6 V / about 0.14 V | During the pulse Q2 is off. It stays at 4.6 V because the 0.4 mA sent from R3 into the base of Q1 drops across RC2 |
| Lowest point of the base of Q2 (CH2) | about −2.7 V | C1 passes on the fall of the collector of Q1 (3.5 V → 0.14 V) as it is |
| LED current during the pulse | about 8.6 mA | (5 V − 0.14 V − 2.0 V) ÷ 330 Ω |
| Pulse width with parts of different hFE | unchanged (within 1 %) | The width is set by the charging of the base of Q2, and hFE has almost no effect |

A second trigger during the pulse does not lengthen it, because Q1 is already on. Doubling R2 (100 kΩ) roughly doubles
the width.
After the pulse ends, C1 returns to its original voltage through R1 and the LED in a few ms, so the next trigger does
not have to be 1 s later
(as long as the trigger interval is longer than the pulse width, the same width comes out every time).

## Verification with LTspice

Fig. 1 was run as a transient analysis with `sim/09-transistor-monostable.cir`, and the width of the second pulse and
the voltage at each point were read.
Q1 and Q2 use the same 2SC1815 model as 3-1 (BF varied over 120, 250 and 400), the LED is a red model of 2 V (around
8 mA), and the 1N4148 a general model. All are assumptions, not measurements.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Match |
| --- | --- | --- | --- |
| Pulse width (hFE 250) | about 0.263 s (formula) | 0.2646 s | Agrees |
| Width with hFE 120 / 400 | unchanged | 0.2642–0.2647 s (difference 0.2 %) | Agrees |
| Output level (during the pulse) | about 4.6 V | 4.61 V | Agrees |
| Output low level (while waiting) | about 0.14 V | 0.14 V | Agrees |
| Lowest point of the base of Q2 | about −2.7 V | −2.71 V | Agrees |
| LED current during the pulse | about 8.6 mA | 8.6 mA | Agrees |
| Collector of Q1 during the pulse | about 0.14 V | 0.14 V | Agrees |
| Collector of Q1 while waiting | about 3.5 V | 3.48 V | Agrees |

</details>

## Sources

Original work. The circuit of 3-1 with one of its feedback paths replaced by a resistor.

See also: [Multivibrator (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/マルチバイブレータ), [Multivibrator (Wikipedia)](https://en.wikipedia.org/wiki/Multivibrator) (the Monostable section)
