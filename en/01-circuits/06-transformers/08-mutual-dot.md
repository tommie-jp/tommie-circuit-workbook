---
book: circuits
chapter: 6
id: 6-8
title: Mutual induction and polarity (dots)
tier: 200
source: 自作
ja: aa16d5c01264e1321e064560adc61bb52a98b63d
---

# 6-8 Mutual induction and polarity (dots)

In two windings on the same core, the flux made by the current of one also passes through the other, so changing the
current of one makes a voltage appear on the other (**mutual induction**). Its strength is the **mutual inductance M**.
With the two self-inductances L1 and L2 and the coupling coefficient k (0 to 1), M = k√(L1 L2).

The other important thing is the **direction**. Whether the voltage on the secondary has the same direction as the
primary or the opposite one is set by which end each winding starts from (the winding direction). In a schematic the
convention is to put a dot (●) at the start of a winding, and **the dotted ends get voltages in the same direction**. The
flyback of 6-6, the center tap of 6-4 and the current transformer of 6-9 all behave differently if you get this
direction wrong. In this exercise you check, with two windings you wind yourself,

1. that when you measure with the dots (winding starts) lined up the two voltages are **in the same direction**, and
   when you connect one the other way round they are **in opposite directions** (180°)
2. that when you connect the two in series, they give L1 + L2 + 2M with the directions lined up (series aiding) and
   L1 + L2 − 2M with one reversed (series opposing), **a difference of 36 times with the same parts**.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/circuit/08-mutual-dot.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Polarity of two windings (A1, B1 start, B open)
parts:
  W1: sine 2,2 2,4 l=$\mathrm{W1}$
  G1: ground 2,4
  RA: resistor 2,2 4,2 220
  T1: transformer 6,3 20t-20t
  G2: ground 4.5,4.5
  G3: ground 7.5,4.5
  M1: voltmeter 4,2.5 4,4.5 l=$\mathrm{CH1}$
  G4: ground 4,4.5
  M2: voltmeter 9,2.5 9,4.5 l=$\mathrm{CH2}$
  G5: ground 9,4.5
wires:
  - 4,2 -- 4,2.5
  - 4,2 -- 5,2
  - 5,2 |- T1.A1
  - T1.A2 -| 4.5,4.5
  - T1.B1 -| 7.5,2
  - 7.5,2 -- 9,2
  - 9,2 -- 9,2.5
  - T1.B2 -| 7.5,4.5
notes:
  - text 5.75,2.75 small red right: Start (A1)
  - text 7.6,2.75 small red center: Start (B1)
style:
  grid: on
  pitch: 1.6
```

</details>

- T1 in Fig. 1 is two windings A and B of 20 turns each, wound **in the same direction** on an FT37-43. The winding
  starts are A1 and B1 (the "Start" marks in the figure are where the dots go). The schematic symbol cannot show dots, so
  they are shown in words
- W1 (20 kHz, amplitude 1 V) goes into A through RA (220 Ω, Ω is ohm). RA holds the current of W1 below 5 mA (the
  Wavegen of the AD3 delivers up to about 10 mA)
- CH1 is across A (A1 side is +), CH2 is across B (B1 side is +). Nothing is connected to B (open)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/breadboard/08-mutual-dot.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard build (T1 two 20 t windings on FT37-43)
board: half
parts:
  AD:
    type: device
    at: top
    label: AD3 (W1 and Scope)
    pins: [W1, GND, 1+, 1-, 2+, 2-]
  RA: resistor c5 c10 220
  T1: transformer/toroid b10(A1) b13(A2) b18(B1) b21(B2) FT37-43 20t:20t
wires:
  - AD.W1 -- a5 yellow
  - AD.GND -- -t7 black
  - a13 -- -t13 black
  - a21 -- -t21 black
  - AD.1+ -- a10 orange
  - AD.1- -- -t11 black
  - AD.2+ -- a18 green
  - AD.2- -- -t19 black
```

</details>

Fig. 2 inserts the 4 pins of T1 (the ends of the hand-wound wire) in `b10` (A1), `b13` (A2), `b18` (B1) and `b21` (B2).

- **Mark the winding starts** (color the end of the insulation with an oil-based marker, for example). Once the winding
  is done you cannot tell which end is the start
- W1 (yellow) goes to `a5`, and RA (`c5`–`c10`) takes it to the column of A1 (column 10). A2 (column 13) and B2
  (column 21) go to the upper − rail (GND)
- 1+ of Scope (orange) goes to the column of A1 (`a10`), 2+ (green) to the column of B1 (`a18`). 1− and 2− go to the −
  rail. GND of the AD3 also goes to the − rail (Supplies is not used)
- **For the series aiding and series opposing connections**: take B2 off GND, join A2 and B1 with a wire (series aiding),
  and connect B2 to GND. For series opposing, join A2 and B2 and connect B1 to GND. CH1 stays on the column of A1 (it sees
  across the two windings in series)

## Instrument settings

The oscilloscope is Scope of the AD3. This exercise compares the amplitude of a 20 kHz sine wave and the direction
(phase) of two waves, which is much lower than 10 MHz.

| Setting | Value |
| --- | --- |
| Wavegen W1 | Sine, 20 kHz, amplitude 1 V, offset 0 V |
| Scope CH1 (A1, column 10) | DC, 50 mV/div, 0 V at 2 divisions above the center |
| Scope CH2 (B1, column 18) | DC, 50 mV/div, 0 V at 2 divisions below the center |
| Time | 20 µs/div (µ is micro; 4 periods in 200 µs) |
| Trigger | CH1, rising, 0 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/06-transformers/scope/08-mutual-dot.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 A (CH1) and B (CH2) — starts aligned, in phase
time: 20us/div
trigger: ch1 rising 0V
ch1: {wave: sine 20kHz 159mVpp, range: 50mV/div, position: 2div}
ch2: {wave: sine 20kHz 151mVpp, range: 50mV/div, position: -2div}
cursors: [12.5us, 62.5us]
measure: [vpp, freq, phase]
```

</details>

Fig. 3 is an expected waveform drawn from the LTspice values. It is not a measurement. CH1 and CH2 have the same scale;
only the 0 V position is moved up and down so that they do not overlap. The two peak at the same time (phase 0°). If you
swap 2+ and 2− of CH2 (making the B2 side +), CH2 turns upside down and the phase becomes 180°. The amplitude of B is
0.95 times that of A because, with 20 turns each, the turns ratio is 1 and B is smaller only by the coupling coefficient
k (assumed to be 0.95).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| T1 | Homemade transformer (hand-wound on an FT37-43) | 20 turns each for A and B (about 140 µH each, rough guide from A<sub>L</sub> 350 nH/turn²). Wound in the same direction, winding starts marked |
| RA | Resistor | 220 Ω |
| — | Signal source and instruments | Wavegen W1 and Scope 1+/2+ of the AD3 |

## Values to check

The reactance of 140 µH at 20 kHz is 2π × 20 kHz × 140 µH ≈ 17.6 Ω (π is pi). It forms a voltage divider with RA
(220 Ω), so the voltage across A is about 8 % of 1 V.

| Measure | Expected value (LTspice) | What it shows |
| --- | --- | --- |
| Across A (CH1) | about 159 mVpp | Voltage divider of RA and the reactance of A |
| Across B (CH2, winding starts aligned) | about 151 mVpp, same direction as CH1 (0°) | Mutual induction. The ratio 0.95 is the coupling coefficient |
| B connected the other way (2+ and 2− swapped) | about 151 mVpp, opposite to CH1 (180°) | The dot convention: dotted ends have the same direction |
| Across the series aiding pair (A2–B1) (CH1) | about 595 mVpp | L = L1 + L2 + 2M ≈ 546 µH (about 3.9 times one winding) |
| Across the series opposing pair (A2–B2) (CH1) | about 16 mVpp | L = L1 + L2 − 2M ≈ 14 µH. The fluxes cancel |
| Ratio of series aiding to series opposing | about 36 times | The same two windings, changed only by the direction |

When you find the two values of L (L<sub>aid</sub> and L<sub>opp</sub>) from the voltages across the series aiding and
series opposing pairs, M = (L<sub>aid</sub> − L<sub>opp</sub>) / 4 gives the mutual inductance (about 133 µH in this
exercise, k = 133 / 140 = 0.95). Find L from the voltage V across the pair and the voltage across RA: the current is
I = V<sub>RA</sub> / 220 Ω and L = V / (2π f I). k changes with how you wind by hand, and comes closer to 1 the more the
two windings are wound on top of each other (in the same place).

## Verification with LTspice

`sim/08-mutual-dot.cir` places the three connections (B open, series aiding, series opposing) side by side in the same
deck, runs a transient analysis, and reads the voltages across and the directions. L comes from the rough guide for
A<sub>L</sub>; the coupling coefficient of 0.95 and the winding resistance of 0.2 Ω are assumed, not measured.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Match |
| --- | --- | --- | --- |
| Across A | about 159 mVpp (calculated 159 mVpp) | 159.3 mVpp | Agrees |
| Across B (open) | about 151 mVpp (0.95 times A) | 151.3 mVpp | Agrees |
| Directions of A and B | same (0°) | difference of the zero-crossing times 0.09 µs (0.6°) | Agrees |
| Across the series aiding pair | about 595 mVpp (calculated 594.5 mVpp) | 594.5 mVpp | Agrees |
| Across the series opposing pair | about 16 mVpp (calculated 16.4 mVpp) | 16.4 mVpp | Agrees |
| Peak current of W1 (series aiding / series opposing) | 5 mA or less | 4.3 / 4.5 mA (8.7 / 9.1 mApp) | Agrees |

</details>

## Sources

Original work.

See also: [Mutual induction (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/相互誘導), [Inductance (Wikipedia)](https://en.wikipedia.org/wiki/Inductance) (the section on mutual inductance)
