---
book: circuits
chapter: 7
id: 7-7
title: High side and low side
tier: 100
board: BB
source: 自作
ja: cd03ed74b2c4fd3cfcb7cd0e4f971fe87637f437
---

# 7-7 High side and low side

A switch that turns a load on and off can be placed in one of two ways: on the GND side of the load (**low side**) or
on the supply side of the load (**high side**). 2-1 (NPN) and 7-2 (N-channel MOSFET) were both low side. This time the
same load (an LED) is switched on the high side (P-channel MOSFET), to compare how the two are driven.
Equipment that needs one side of the load to stay connected to GND (such as automotive electrical parts) needs a high
side switch.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/circuit/07-high-side-low-side.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Low side (left) and high side (right) compared
parts:
  VCC: vcc 6,2 5V
  R1: resistor 6,2 6,4 330
  D1: led 6,4 6,5
  Q1: nmos-e 6,6 2N7000
  IN1: port 2,6
  Rg1: resistor 2,6 4,6 100
  Rpd1: resistor 4,6 4,8 10k
  G1: ground 6,7
  G2: ground 4,8
  VCC: vcc 13,2 5V
  Q2: pmos-e 13,4 BSS84
  R2: resistor 13,5 13,7 330
  D2: led 13,7 13,8
  IN2: port 10,4
  Rg2: resistor 10,4 12,4 100
  Rpu2: resistor 12,4 12,2 10k
  VCC: vcc 12,2 5V
  G3: ground 13,8
wires:
  - 6,5 -- Q1.D
  - Q1.S -- 6,7
  - 4,6 |- Q1.G
  - 13,2 -- Q2.S
  - Q2.D -- 13,5
  - 12,4 |- Q2.G
notes:
  - line 8,1 8,8 ink
  - text 3,1 center: Low side (N ch)
  - text 11,1 center: High side (P ch)
style:
  grid: on
  pitch: 1.2
```

</details>

- Low side (left of Fig. 1): the load (R1 and D1) is fixed to the VCC side, and its GND side is opened and closed by Q1
  (N-channel MOSFET). This is the same form as 2-1 and 7-2. It turns on when IN1 (GPIO) is H, the natural direction.
  Rpd1 (10 kΩ) is a pull-down (seen in 7-2) that reliably keeps Q1 off when the GPIO is in the same state as connected
  to nothing (high impedance)
- High side (right of Fig. 1): the load (R2 and D2) is fixed to the GND side, and its VCC side is opened and closed by
  Q2 (P-channel MOSFET). The source of Q2 is at VCC and the drain is on the load side, so the gate-source voltage
  V<sub>GS</sub> is "the voltage of IN2 − VCC".
  When IN2 is at VCC (H), V<sub>GS</sub> = 0 and Q2 is off; when IN2 is at GND (L), V<sub>GS</sub> = −VCC and Q2 is
  on. **The on/off logic is the reverse of the low side**: that is the characteristic of the high side. Rpu2 (10 kΩ,
  pull-up to VCC) pulls the gate H when the GPIO is high impedance and reliably keeps Q2 off
- This circuit assumes VCC = 5 V (the same supply as the GPIO). If VCC is a supply higher than the GPIO (for example a
  12 V motor supply), the H of the GPIO (5 V or 3.3 V) cannot raise the gate all the way to VCC, and Q2 cannot be
  turned off reliably. In that case a circuit is needed that pulls the gate up to VCC and pulls it down to GND with one
  NPN transistor (see the PNP high side switch of 2-11 and the gate driver IC of 7-8)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/breadboard/07-high-side-low-side.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Low side (left) and high side (right) on one board
board: half
parts:
  R1: resistor f2 f5 330
  D1: led f6(A) f9(K) red i=9.1mA vf=2.0V
  Q1: transistor h9(D) h10(G) h11(S) 2N7000
  Rg1: resistor b10 b13 100
  Rpd1: resistor d10 d12 10k
  Q2: transistor h19(S) h20(G) h21(D) BSS84
  R2: resistor f22 f25 330
  D2: led f26(A) f29(K) red i=9.1mA vf=2.0V
  Rg2: resistor b17 b20 100
  Rpu2: resistor d18 d20 10k
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Supplies V+ 5V, Wavegen, Scope)
    pins: [V+, GND, 1-, 2-, W1, 1+, W2, 2+]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - j2 -- +b2 red
  - g5 -- g6 orange
  - j11 -- -b11 black
  - e10 -- f10 orange
  - a12 -- -t12 black
  - e20 -- f20 orange
  - a18 -- +t18 red
  - j19 -- +b19 red
  - g21 -- g22 orange
  - g25 -- g26 orange
  - j29 -- -b29 black
  - +t29 -- +b29 red
  - -t30 -- -b30 black
  - AD.W1 -- a13 yellow
  - AD.W2 -- a17 yellow
  - AD.1+ -- d13 blue
  - AD.2+ -- f21 green
  - AD.1- -- -t4 black
  - AD.2- -- -t6 black
```

</details>

- The supply is V+ (5 V) of Supplies of the AD3. The two LEDs draw about 18 mA (9 mA × 2 from the table below), so it
  fits the rough guide for Supplies on USB power (1 W for the two supply channels, 200 mA at 5 V), and it is also within
  the 200 mA per hole and 500 mA for the whole breadboard
- The low side is on the left and the high side on the right. The red wire of the + rail joins the top and bottom
  (`+t29` and `+b29`) so that 5 V also reaches the source of Q2 and Rpu2 on the lower side of the breadboard. The −
  rail is the same (`-t30` and `-b30`)
- Seen with the flat face toward you, the pins of Q1 are S, G and D from the left. In the figure it is inserted with the
  flat face to the back, so they are D, G and S from the left (the same as in 7-2).
  Q2, the BSS84, is surface mount (SOT-23), so it is drawn mounted on an adapter board. The pin order of adapter boards
  differs by product, so insert it so that S, G and D in the figure match the markings on your board
- The signal source is Wavegen of the AD3. Put W1 on the left end of Rg1 (column 13) and W2 on the left end of Rg2
  (column 17). Set W2 the same as W1 (Synchronized in WaveForms).
  With the same signal on both inputs, only D1 lights while IN is H and only D2 lights while it is L
- 1+ (blue) of Scope reads IN1 on column 13, and 2+ (green) reads the drain of Q2 (column 21). 1−, 2− and GND (black)
  go to the upper − rail

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| Q1 | N-channel MOSFET (logic level) | 2N7000 |
| Q2 | P-channel MOSFET (logic level; surface mount SOT-23, so mount it on an adapter board to try it) | BSS84 |
| R1, R2 | Resistor (sets the load current) | 330 Ω |
| D1, D2 | LED (red, standing in for the load) | V<sub>F</sub> ≈ 2.0 V |
| Rg1, Rg2 | Resistor (gate series) | 100 Ω |
| Rpd1 | Resistor (gate pull-down) | 10 kΩ |
| Rpu2 | Resistor (gate pull-up) | 10 kΩ |
| — | Power supply | 5 V (shared with the GPIO). V+ of Supplies of the AD3 (about 18 mA) |
| — | Signal source and instruments | W1 (IN1) and W2 (IN2) of the Analog Discovery 3 and Scope (1+ = IN1, 2+ = drain of Q2, 1− and 2− = GND) |

On the pin order of Q1 (2N7000): **check on the real part. The 2007 onsemi figure shows S G D, while the 2022 table
shows D G S, and they disagree. The pin names in the figures of this book follow the 2007 version (S G D). Check the
real part with a multimeter**.

## Instrument settings

The instrument is the Analog Discovery 3. The relation between IN switching H/L and the LEDs lighting is seen as
waveforms over time, so a multimeter is not enough (for V<sub>GS</sub> alone a multimeter is enough).
Set both W1 and W2 to Simple, Square, Frequency 100 Hz, Amplitude 2.5 V, Offset 2.5 V, Symmetry 50 % (a 0–5 V square
wave). To check by eye, use 1 Hz. In Scope, put 1+ on IN1 and 2+ on the drain of Q2, both channels at 1 V/div and
2 ms/div.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/scope/07-high-side-low-side.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 IN H lights D1 (low side), IN L lights D2 (high side)
time: 2ms/div
trigger: ch1 rising 2.5V
ch1: {wave: pulse 100Hz 2.5V offset 2.5V duty 50%, range: 1V/div, position: -3div}
ch2: {wave: "ch1 | invert | offset 5V | gain 0.98", range: 1V/div, position: -3div}
cursors: [2.5ms, 7.5ms]
measure: [vmax, vmin, freq, duty]
```

</details>

Fig. 3 shows the ideal shape. CH1 is IN1 (= IN2) and CH2 is the drain of Q2. The cursor at 2.5 ms is in the middle of
IN being H (CH1 = 5 V, CH2 = 0 V), and the one at 7.5 ms is in the middle of L (CH1 = 0 V, CH2 = about 4.9 V).
While IN is H, Q1 is on and D1 lights, and Q2 is off, so its drain is pulled to GND through R2 and D2 and sits at 0 V.
While IN is L, Q2 turns on, the drain rises to nearly 5 V, and D2 lights. CH2 moving opposite to CH1 is the reversed
logic of the high side.
The 4.9 V when on takes the drop due to the on-resistance of Q2 as 0.1 V (a rough guide; an estimate for a current of
about 9 mA, not measured).

## Values to check

The values in the table are calculated values, with VCC = 5 V and V<sub>F</sub> of the LEDs ≈ 2.0 V.
Measure V<sub>GS</sub> with the multimeter's DC voltage range, the + lead on the gate and the − lead on the source.
IN1 and IN2 can be tried by connecting them with a wire to 5 V or GND instead of a GPIO. The waveforms with a 100 Hz
square wave from Wavegen of the AD3 are in Fig. 3.

| Measure (low side) | Expected value | What it shows |
| --- | --- | --- |
| state of Q1 with IN1 = L (0 V) | off (Rpd1 holds the gate at GND) | the LED is off |
| state of Q1 with IN1 = H (5 V) | on | about 9.1 mA (= (5 − 2) / 330) flows through D1 and it lights |

| Measure (high side) | Expected value | What it shows |
| --- | --- | --- |
| V<sub>GS</sub> of Q2 with IN2 = H (5 V) | 0 V (Rpu2 holds the gate at VCC) | off, the LED is off |
| V<sub>GS</sub> of Q2 with IN2 = L (0 V) | −5 V | on, about 9.1 mA flows through D2 and it lights (the logic is the reverse of the low side) |

## Verification with LTspice (not applicable)

This exercise tells on from off by fixing the gate at GND or VCC, and the only value to check is the current through the
LED. It is not made a subject of circuit simulation.
The numbers in the text were checked by arithmetic. The LED current when on is (5 V − 2.0 V) ÷ 330 Ω ≈ 9.1 mA, and
V<sub>GS</sub> on the high side is 0 V − 5 V = −5 V.

## Sources

Original work.

See also: [MOSFET (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/MOSFET), [Power MOSFET (Wikipedia)](https://en.wikipedia.org/wiki/Power_MOSFET)
