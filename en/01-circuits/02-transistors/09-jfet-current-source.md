---
book: circuits
chapter: 2
id: 2-9
title: JFET Constant Current
tier: 100
board: BB
source: 自作
ja: 17566e71fde7c8727ede4cc3d9acd552b0ce7ab3
---

# 2-9 JFET Constant Current

A junction FET (JFET), like the MOSFET of 2-5, has three pins (gate, drain, source) and
passes almost no current into the gate. Unlike a MOSFET, it passes the most current when no voltage is applied to the gate (V<sub>GS</sub> = 0)
(this current is called I<sub>DSS</sub>), and the lower the gate is below the source, the smaller the current.
When the gate is V<sub>GS(off)</sub> below the source, the current stops.

Using this property, **just adding one resistor to the source and taking the gate directly to GND** gives a
two-terminal constant current element (a constant current diode) that keeps passing almost the same current even when the supply voltage changes. It is a way to make a
constant current with fewer parts than the current mirror of 2-7. In this exercise you set the current by calculation, sweep the supply voltage with a variable power supply, and check the range over which the current does not change.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/circuit/09-jfet-current-source.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Constant current from JFET self-bias
parts:
  V1: vsource 1,1 1,4 5
  G0: ground 1,4
  D1: led 4,1 4,3
  J1: njfet 4,4
  G1: ground 3,5
  RS: resistor 4,5 4,7 470
  G2: ground 4,7
wires:
  - 1,1 -- 4,1
  - 4,3 -- J1.D
  - 3,5 |- J1.G
  - J1.S -- 4,5
style:
  grid: on
  pitch: 1.2
```

</details>

The gate of `J1` in Fig. 1 is taken directly to GND by `G1`. When the source floats above
GND through `RS`, a reverse bias of **V<sub>GS</sub> = −I<sub>D</sub> × RS** (a voltage in the direction that makes the gate lower than the source)
appears between gate and source, and this throttles the FET's own current (self-bias).
J1 is assumed to be a 2SK30A of rank Y (the group with I<sub>DSS</sub> of 1.2 to 3.0 mA), but **units vary a lot even within the same rank**,
and the magnitude of V<sub>GS(off)</sub> spreads from the low 1 V range to about 2.5 V. At 5 V
the drain voltage is only 5 − V<sub>F</sub> = 3.0 V, and a unit with a large magnitude of V<sub>GS(off)</sub>
cannot stay in the constant current region (see below). So, on the assumption that you **measure the
V<sub>GS(off)</sub> of the actual J1 before building and pick a unit whose magnitude is about 1.5 V or less**,
the typical values are taken as I<sub>DSS</sub> = 1.5 mA and V<sub>GS(off)</sub> = −1.5 V
(calculated values; a rough guide for a selected unit). With RS at 1 kΩ the current is only about 0.57 mA and the LED is dim, so
it was **lowered to 470 Ω** to get enough brightness.

- Solving Shockley's equation I<sub>D</sub> = I<sub>DSS</sub>(1 − V<sub>GS</sub>/V<sub>GS(off)</sub>)<sup>2</sup>
  together with V<sub>GS</sub> = −I<sub>D</sub>×RS gives, for RS = 470 Ω,
  **I<sub>D</sub> ≈ 0.82 mA** and V<sub>GS</sub> ≈ **−0.39 V** (calculated values)
- Minimum drain-source voltage: V<sub>DS(min)</sub> =
  V<sub>GS</sub> − V<sub>GS(off)</sub> ≈ −0.39 − (−1.5) ≈ **1.11 V**. While V<sub>DS</sub> is larger than this,
  raising the drain voltage hardly increases the current (pinch-off; also called the constant current region)
- With the LED (V<sub>F</sub> ≈ 2.0 V) connected, the drain voltage is 5 − 2.0 = 3.0 V,
  the source voltage is I<sub>D</sub>×RS ≈ 0.39 V, and V<sub>DS</sub> ≈ **2.61 V**. The difference from the minimum of
  1.11 V, that is, the headroom, is about **1.5 V** (calculated value)
- This headroom is set by "drain voltage 3.0 V (fixed) − magnitude of V<sub>GS(off)</sub>" and
  **does not move when you change RS** (RS sets only the drain current). If you insert an unselected unit with
  V<sub>GS(off)</sub> = −2.5 V, the headroom shrinks to 3.0 − 2.5 = **about 0.5 V**,
  and the spread may push it below pinch-off

Even when you change the supply voltage from 5 V to 7 V or 9 V, I<sub>D</sub> stays at about 0.82 mA as long as V<sub>DS</sub> is above the minimum.
**With the method of 1-1, "set the current with one resistor", the current changed with the supply voltage, but JFET self-bias is nearly independent of the supply voltage.**

## Wiring diagram

The power is +5 V from the Supplies of the Analog Discovery 3 (AD3). The current is about 0.8 mA, within the 200 mA per hole and within the rough guide for the USB-powered Supplies (1 W for 2 rails, 200 mA at 5 V).
Read the voltage across RS with 1+ / 1− of the AD3 Scope used as a voltmeter (÷470 Ω gives I<sub>D</sub>; the DCV range of a multimeter also works).
Only DC currents and voltages are observed, so there is no oscilloscope waveform figure.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/breadboard/09-jfet-current-source.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 JFET constant current, Scope 1+ / 1− across RS
# Top red rail = +5V, blue rail = GND
board: half
parts:
  PS:
    type: device
    at: top
    label: AD3 Supplies 5V
    pins: [V+, GND]
  SC:
    type: device
    at: top
    label: AD3 Scope (DC voltmeter)
    pins: [1+, 1-]
  D1: led b7(A) b12(K) red i=0.82mA vf=2.0V
  J1: transistor e10(S) e11(G) e12(D) 2SK30A
  RS: resistor a10 -t10 470
wires:
  - PS.V+ -- +t1 red
  - PS.GND -- -t2 black
  - +t7 -- a7 red
  - a11 -- -t11 black
  - SC.1+ -- c10 orange
  - SC.1- -- -t14 black
```

</details>

- Insert J1 at e10 (S), e11 (G), e12 (D). With the flat face toward you and the pins pointing down, the 2SK30A (TO-92) is S (source), G (gate), D (drain) from the left. The source is the pin drawing in Toshiba's 2SK30ATM datasheet (1997-04-10 edition): pin 1 SOURCE, pin 2 GATE, pin 3 DRAIN. Parts from other makers may appear with the same pinout, so check the datasheet of the part you bought too
- Insert the anode of D1 (LED) at b7 and the cathode at b12 (the column of the drain). +5 V comes through the red wire `+t7 → a7`
- RS (470 Ω) stands upright from `a10` in column 10 of the source into the GND rail. The gate (column 11) goes directly to GND through the black wire `a11 → -t11`
- Scope 1+ (orange) into column 10 of the source (`c10`), 1− (black) into the GND rail. The reading is the voltage across RS (about 0.4 V)

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| J1 | N-channel JFET | 2SK30A (rank Y, selected for a V<sub>GS(off)</sub> magnitude of 1.5 V or less), typical I<sub>DSS</sub> = 1.5 mA, V<sub>GS(off)</sub> = −1.5 V |
| RS | Resistor (1/4 W) | 470 Ω |
| D1 | LED (red, 5 mm) | V<sub>F</sub> ≈ 2.0 V |
| — | Power supply | 5 V (V+ of the AD3 Supplies) |
| — | Instrument | Scope 1+ / 1− of the AD3 (reads the voltage across RS) |
| — | Variable regulated power supply (if you have one) | 0 to 12 V, current limit about 20 mA. Used only to sweep the supply voltage in the next section |

## Sweeping the supply voltage with a variable regulated power supply

If you have a variable regulated power supply (bench power supply, 0-6), connect it instead of the 5 V USB supply and
check **whether the current stays the same when the supply voltage changes**. You also find out "how low it can go before it is no longer
a constant current".

1. Set the supply to 0 V and the current limit to about 20 mA before connecting it to the circuit
2. Put a multimeter across RS (÷470 Ω gives the current) and read it while lowering the supply 12 V → 9 V → 7 V → 5 V →
   4 V → 3.5 V → 3 V → 2.5 V
3. Note the supply voltage at which the current starts to fall. That value minus V<sub>F</sub> and the voltage across RS
   is the V<sub>DS(min)</sub> of this unit (the minimum voltage that keeps the current constant)

| Supply voltage | LED current (calculated value) | V<sub>DS</sub> | State |
| --- | --- | --- | --- |
| 12 V | 0.82 mA | 9.6 V | constant current (J1 dissipates about 8 mW, no problem) |
| 9 V | 0.82 mA | 6.6 V | constant current |
| 5 V | 0.82 mA | 2.6 V | constant current (the default of this exercise) |
| 4 V | 0.82 mA | 1.6 V | constant current |
| 3.5 V | 0.82 mA | 1.1 V | just at the lower limit of constant current (V<sub>DS(min)</sub> ≈ 1.1 V) |
| 3 V | 0.73 mA | 0.7 V | constant current starts to break down (J1 enters the linear region) |
| 2.5 V | 0.44 mA | 0.3 V | the current falls with the supply voltage, close to a plain resistor |
| 2 V or less | almost 0 | — | does not reach the V<sub>F</sub> of the LED |

- The calculation is the ideal value with the LED's V<sub>F</sub> constant at 2.0 V. In a real LED V<sub>F</sub> also drops as the current
  decreases, so the fall starts more gently. Also, a JFET passes slightly more current the larger
  V<sub>DS</sub> is (channel-length modulation), so at 12 V it may read a few % more than
  at 5 V
- **The lower limit is V<sub>F</sub> + voltage across RS + V<sub>DS(min)</sub> ≈ 2.0 + 0.4 + 1.1 = 3.5 V**.
  With an unselected unit (taking I<sub>DSS</sub> = 3 mA and V<sub>GS(off)</sub> = −2.5 V),
  the current rises to about 1.5 mA, V<sub>DS(min)</sub> rises to about 1.8 V, and the lower limit is around 4.5 V
- In the one-resistor circuit of 1-1, the current changes almost in proportion to the supply voltage.

## Values to check

| Measure | Expected value (calculated value, varies by unit) | What it shows |
| --- | --- | --- |
| voltage across RS (÷470 Ω gives I<sub>D</sub>) | about 0.4 V (I<sub>D</sub> ≈ 0.8 mA) | the source current is exactly the LED current |
| V<sub>GS</sub> (gate to source) | about −0.4 V | the JFET throttles its own current with this reverse bias |
| LED current when the supply voltage changes from 5 V to 9 V | hardly changes (only the V<sub>DS</sub> headroom grows) | constant current against the supply voltage. The experiment down to the lower limit is in the previous section |
| current with RS changed to 220 Ω | rises to around 1.1 mA (calculated value; the headroom does not change) | RS moves only the drain current and does not change the V<sub>DS</sub> headroom |

## Verification with LTspice

Fig. 1 was run as a transient analysis with `sim/09-jfet-current-source.cir`, sweeping the supply voltage from 2 V to 12 V and reading the LED current.
J1 is a substitute SPICE JFET model (I<sub>DSS</sub> = 1.5 mA, V<sub>GS(off)</sub> = −1.5 V, channel-length modulation λ (lambda) = 0.01 are assumptions, not measurements).
The LED is an assumed model with V<sub>F</sub> of about 1.5 V (1 µA) and about 2.0 V (8.5 mA).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| I<sub>D</sub> at 5 V (RS = 470 Ω) | about 0.82 mA | 0.84 mA | Match |
| V<sub>GS</sub> and V<sub>DS</sub> at 5 V | about −0.39 V, about 2.61 V | −0.39 V, 2.73 V | Match (the LED's V<sub>F</sub> is about 1.9 V) |
| current at 3.5 V and 4 V | 0.82 mA (just at the lower limit) | 0.83 mA | Match |
| current at 3 V | 0.73 mA | 0.78 mA | Close (V<sub>DS</sub> grows as the LED's V<sub>F</sub> drops with the current) |
| current at 2.5 V and 2 V | 0.44 mA, almost 0 | 0.55 mA, 0.20 mA | Close (the LED model is 1.5 V at 1 µA, gentler than the "V<sub>F</sub> = 2.0 V constant" of the text) |
| current at 12 V (relative to 5 V) | a few % more | 0.87 mA (+4%) | Match |
| current with RS = 220 Ω | about 1.1 mA | 1.08 mA | Match |
| current at 5 V and lower limit of an unselected unit (I<sub>DSS</sub> = 3 mA, V<sub>GS(off)</sub> = −2.5 V) | about 1.5 mA, around 4.5 V | 1.55 mA, falls from about 4.5 V (1.49 mA at 4 V, 1.03 mA at 3 V) | Match |

</details>

## Sources

Original work.

See also: [JFET (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/JFET), [Constant current source (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/定電流源), [Lessons in Electric Circuits Vol. III, Chapter 5, Junction field-effect transistors](https://www.ibiblio.org/kuphaldt/electricCircuits/Semi/SEMI_5.html)
