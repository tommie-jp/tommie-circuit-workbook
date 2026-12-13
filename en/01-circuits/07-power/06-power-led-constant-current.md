---
book: circuits
chapter: 7
id: 7-6
title: Constant current for a power LED
tier: 100
board: PF
source: 自作
era: 今
ja: eee16f712e5a7aa270c227360d1f12e8feff2130
---

# 7-6 Constant current for a power LED

A 1 W class power LED of the kind used for lighting is lit at a set current (about 350 mA).
If the current is set by a single resistor as in 1-1, a power LED easily falls into a vicious circle (thermal runaway):
heating lowers V<sub>F</sub>, the current rises, and it heats further. So the LM317, an adjustable voltage regulator IC,
is made into a two-terminal **constant-current circuit** that keeps a constant current flowing even if the voltage
wanders a little.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/circuit/06-power-led-constant-current.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Lighting a power LED with an LM317 current source
parts:
  VCC: vcc 2,2 9V
  U1:
    type: ic3
    at: 4,3
    label: LM317
    pins: [IN, OUT, ADJ]
  R1: resistor 4,5 6,5 3.6 i=I
  D1: led 6,5 6,7
  G1: ground 6,7
wires:
  - 2,2 |- U1.IN
  - U1.OUT -- 4,5
  - U1.ADJ -| 6,5
style:
  grid: on
  pitch: 1.2
```

</details>

- The LM317 always keeps 1.25 V (the reference voltage in the datasheet) between OUT and ADJ.
  This voltage is across R1 (3.6 Ω), so the current is fixed at I = 1.25 V / R1 = 1.25 / 3.6 ≈ 347 mA.
  The small current drawn by ADJ itself (about 50 µA) is small enough to ignore
- Only two wires connect to the outside of the circuit: IN (supply side) and ADJ (LED side). This is the standard
  "two-terminal constant-current circuit". OUT only returns to ADJ through R1 and does not go outside
- Watch the heat. From the 9 V supply, what remains after subtracting the LED (V<sub>F</sub> ≈ 3.2 V) and the drop
  across R1 (1.25 V), about 4.55 V, becomes heat inside the LM317
  (P ≈ 4.55 V × 0.347 A ≈ 1.58 W). Fit a heat sink to the TO-220 LM317, or reduce the heat by lowering the supply
  voltage to the minimum needed (V<sub>F</sub> of the LED + 1.25 V + 3 V ≈ 7.5 V)
- Watch the power in R1 as well. P = I²R = 0.347² × 3.6 ≈ 0.43 W, so a 1/4 W resistor is not enough; use a 1 W class
  resistor. The smaller the resistor, the more its value drifts with heat, so choose a rating with margin for the
  resistor that sets the current when you can

## Wiring diagram

About 350 mA flows through the LED, above the 200 mA per hole limit of a breadboard (the board table in the README).
The path this current takes (the pins of U1, R1 and D1) cannot be plugged into a breadboard, so it is soldered on a
perfboard (5×7 cm), where each wire and land can carry up to 500 mA continuously. The 9 V supply is 12 V or less and
the frequency is DC, so it is within the range of the perfboard.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/07-power/perfboard/06-power-led-constant-current.svg)

<details><summary>Figure source (perf fence)</summary>

```perf
# Perfboard wiring diagram (tommie-fence perf fence)
board:
  size: 5x7cm
  h: 1.6mm
  material: FR-4
  slots: on
title: Fig. 2 Built on a perfboard (component side)
parts:
  U1: ic3/to220 e4 e5 e6 LM317
  R1: resistor f8 i8 3.6
  D1: led j8 m8 white i=350mA vf=3.2V
  PSU:
    type: device
    at: top
    label: 9 V supply
    pins: "- +"
  AD:
    type: device
    at: z12
    label: AD3 Scope
    pins: 1- 1+
wires:
  - PSU.+ -- b6 red
  - b6 -- e6 red
  - PSU.- -- b2 black
  - b2 -- v2 black
  - e5 -- f5
  - f5 -- f8
  - e4 -- i4
  - i4 -- i8
  - i8 -- j8
  - m8 -- v8 black
  - v8 -- v2 black
  - f8 -- f13
  - AD.1+ -- f13
  - i8 -- i12
  - AD.1- -- i12
```

</details>

- The perfboard is 5×7 cm (18 columns × 24 rows, 1.6 mm FR-4). The figure is seen from the component side; the row A
  side at the top is the + supply, and row V at the bottom is the GND strip
- Seen with the flat face (the side with the metal tab) toward you, the pins of U1 (LM317, TO-220) are ADJ, OUT and IN
  from the left. Columns 4, 5 and 6 in the figure are in that order.
  The + of the supply (red) goes to IN (column 6), a wire goes from OUT (column 5) to the upper end of R1 (rows F–I of
  column 8), and a wire goes from ADJ (column 4) to the lower end of R1 (row I). The OUT wire comes out of the hole
  under the body of U1
- The lower end of R1 (row I, column 8) is the ADJ node, and the anode of D1 (row J) connects here too. The cathode of
  D1 (row M) goes to the GND strip on row V
- D1 is drawn with the LED symbol, but the real power LED is mounted on a star-shaped aluminum board. Solder wires to
  the two pads + and − of that board, and connect the wires to the holes in rows J and V of the perfboard.
  The path of the LED current through U1, R1 and D1 is made only of wires and lands rated 500 mA or more
- For the 9 V supply use a separate AC adapter that can deliver 350 mA or more. Supplies of the AD3 goes only up to
  5 V, and 9 V at 350 mA (about 3.2 W) also exceeds the rough guide for USB power (1 W for the two supply channels), so
  it is not used as the supply. Only Scope of the AD3 is used: put 1+ on the upper end of R1 (the hole run out to
  column 13 on row F) and 1− on the lower end of R1 (column 12 on row I), and read the voltage across R1 as the
  difference
- Fix the heat sink of the LM317 through the hole of the TO-220 with an M3 screw. The current on the perfboard is
  350 mA continuously, within the limit of 500 mA per land

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | LM317 (TO-220, adjustable regulator wired as a current source) | Reference voltage (between OUT and ADJ) 1.25 V |
| R1 | Resistor (sets the current, 1 W class) | 3.6 Ω |
| — | Board | Perfboard 5×7 cm (1.6 mm, FR-4). Heat sink for the LM317 (with M3 screw) |
| — | Instruments | Scope of the Analog Discovery 3 (1+ = upper end of R1, 1− = lower end of R1) |
| D1 | Power LED (white, 1 W class) | V<sub>F</sub> ≈ 3.2 V, rated current about 350 mA |
| — | Power supply | 9 V (an AC adapter with DC output that can deliver 350 mA or more; a separate supply because Supplies of the AD3 goes only up to 5 V and this exceeds the rough guide for USB power, 1 W for the two supply channels). The LM317 needs a difference of about 3 V or more between input and output. Against the total of 4.45 V for the LED (V<sub>F</sub> ≈ 3.2 V) and R1 (1.25 V), the default 5 V does not give enough difference. If heat is a concern, it may be lowered to about 7.5 V |

## Instrument settings

The instrument is Scope of the Analog Discovery 3, and it reads the voltage across R1 as the difference between 1+ and
1− (a differential input does not need a common GND, so it can be put straight across R1).
Set Channel 1 to DC and a range of 500 mV/div or 1 V/div, and read Mean (the average).
This exercise looks only at DC voltages and currents that do not change with time, so no oscilloscope waveform figure
(scope) is given (the average in Scope or a multimeter is enough for the readings).

## Values to check

The values in the table are calculated values. The reference voltage of the LM317 is taken as 1.25 V (a typical
datasheet value).
Measure voltages with the multimeter's DC voltage range. Find the LED current by dividing the voltage across R1 by
3.6 Ω, or measure it by putting the multimeter's current (A) range in series between the supply and IN.
A power LED is dazzling to look at directly, so point its light-emitting face at a wall or the like.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| voltage across R1 (between OUT and ADJ) | 1.25 V | the reference voltage the LM317 keeps, as it is |
| current through the LED | about 347 mA (= 1.25 V / 3.6 Ω) | set by R1 alone, almost independent of the supply voltage |
| voltage across the LED | about 3.2 V (V<sub>F</sub>, rough guide) | hardly changes because the current is constant |
| power in the LM317 (approximate) | about 1.6 W | a rough guide to whether a heat sink is needed. If it is too hot to touch, it needs cooling |
| power in R1 | about 0.43 W | a 1/4 W resistor would be overloaded. The reason for a 1 W class part |
| supply voltage lowered from 9 V to 7.5 V | the current stays almost the same, about 347 mA, and the heat in the LM317 drops to about 1.06 W | a constant-current circuit keeps the current when the voltage changes (only the heat changes) |

## Verification with LTspice (not applicable)

The LM317 is a part that keeps a 1.25 V reference voltage inside the IC, and it has no internal model that SPICE can
check (the values are typical datasheet values).
The numbers in the text were checked by arithmetic. The current is 1.25 V ÷ 3.6 Ω ≈ 347 mA, the power in R1 is
1.25 V × 0.347 A ≈ 0.43 W, the power in the LM317 is (9 V − 3.2 V − 1.25 V) × 0.347 A ≈ 1.6 W, and at 7.5 V it is
(7.5 − 3.2 − 1.25) V × 0.347 A ≈ 1.06 W.

## Sources

Original work.

See also: [Texas Instruments LM317 datasheet](https://www.ti.com/lit/ds/symlink/lm317.pdf), [Current source (Wikipedia)](https://en.wikipedia.org/wiki/Current_source)
