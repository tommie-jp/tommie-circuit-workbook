---
book: circuits
chapter: 5
id: 5-9
title: Reverse polarity protection — diode / P-MOSFET
tier: 100
board: BB
source: 自作
era: 今
ja: 5d9b82d0d327a04c0a6d92effd3b0eb84e659490
---

# 5-9 Reverse polarity protection — diode / P-MOSFET

Keep the circuit from being damaged even when a battery or power supply is connected the wrong way round. Putting
batteries into a battery box the wrong way is common, so this circuit is essential in battery-powered devices. Two
methods are compared.

- **Series diode** (Fig. 1): the long-standing standard. But it always throws away voltage and power equal to its forward voltage
- **P-channel MOSFET** (Fig. 2): used with the gate fixed to GND (grounded gate). The voltage drop can be made as small as current × on-resistance.
  The standard in today's low-voltage, high-current devices

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/circuit/09-reverse-polarity-protection-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Diode method
parts:
  V1: battery vin gnd 5
  G1: ground gnd
  D1: schottky vin 3,1 1N5819
  RL1: resistor 3,1 3,3 100
  G2: ground 3,3
points:
  vin: 1,1
  gnd: 1,3
style:
  grid: on
```

</details>

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/circuit/09-reverse-polarity-protection-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 P-MOSFET method (grounded gate)
parts:
  V2: battery vin2 gnd2 5
  G3: ground gnd2
  Q1: pmos 4,1 r90 mirror IRF9540
  RL2: resistor 6,1 6,3 100
  G4: ground 4,3
  G5: ground 6,3
points:
  vin2: 1,1
  gnd2: 1,3
wires:
  - vin2 -- Q1.D
  - Q1.S -- 6,1
  - Q1.G -- 4,3
style:
  grid: on
```

</details>

- Fig. 1: just put D1 (a Schottky diode, 1N5819) in series on the + side of the supply.
  In the right direction D1 conducts and current flows; in the wrong direction D1 blocks the current.
  The weakness is that it keeps consuming its forward voltage (about 0.3 to 0.5 V, depending on the current) all the time
- Fig. 2: put the P-channel MOSFET (IRF9540) in with the **drain on the battery side and the source on the load side**,
  and fix the gate to GND (the minus of the battery). The key point is that D and S face the opposite way from the usual use (2-5)
- Inside a MOSFET there is a parasitic diode (body diode) pointing from drain to source.
  When connected the right way, this diode conducts first and the source rises to about 4.6 V
- Then the voltage between gate and source, V<sub>GS</sub> (seen in 2-5), becomes strongly negative
  (the source is nearly +5 V and the gate is 0 V, so V<sub>GS</sub> ≈ −5 V). A P-channel device turns ON when V<sub>GS</sub> is negative,
  so the channel turns fully ON and shorts the parasitic diode, and the current flows only through the on-resistance
  (the channel can also pass current in the direction from drain to source)
- When connected the wrong way, the drain goes to −5 V and the parasitic diode is reverse biased.
  The source is at 0 V through the load and the gate is also at 0 V, so V<sub>GS</sub> = 0 V, it stays OFF and no current flows.
  If the source is put on the battery side, the parasitic diode conducts on reverse connection and lets the current straight through, so it does not protect
- The voltage drop of the MOSFET method is proportional to the current (I × R<sub>DS(on)</sub>). The drop of the diode method is nearly constant,
  so the smaller the current, the more the MOSFET has the advantage, and at large currents the heating in the on-resistance starts to matter

## Wiring diagram

The load current is about 50 mA (0.25 W at 5 V), within the rough guide for Supplies on USB power. But the reverse-connection experiment swaps the supply wires, and if you swap V+ and GND of the AD3, the GND of the AD3, which is shared with Scope, ends up on the + side of the circuit and is easy to mix up. **Here a USB adapter (5 V) is the power supply, and the AD3 is used only as the Scope that reads voltages.**
The current through the breadboard is 50 mA, within the range of 200 mA per hole. The reverse-connection experiment is done by swapping the supply wires (+5 V into the GND hole and GND into the +5 V hole).
This exercise looks only at DC voltages, so no oscilloscope waveform figure is given.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/breadboard/09-reverse-polarity-protection-1.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 3 Diode method (Fig. 1), Scope 1+ to load, 2+ to supply
# Upper red rail = +5V, blue rail = GND
board: half
parts:
  PS:
    type: device
    at: top
    label: 5 V supply (USB adapter)
    pins: [+5V, GND]
  SC:
    type: device
    at: bottom
    label: AD3 Scope (DC voltmeter)
    pins: [1+, 2+, 1-, 2-]
  D1: diode b10(A) b14(K) 1N5819
  RL1: resistor/half c14 c18 100
wires:
  - PS.+5V -- +t1 red
  - PS.GND -- -t2 black
  - +t10 -- a10 red
  - a18 -- -t18 black
  - SC.1+ -- d14 orange
  - SC.2+ -- +t20 green
  - SC.1- -- -t22 black
  - SC.2- -- -t23 black
notes:
  - text below: Upper red rail +5V, blue rail GND. For reverse connection, swap the PS wires
```

</details>

- D1 (1N5819) is plugged in with the anode in column 10 and the cathode (striped side) in column 14. +5 V goes to the anode column of D1 by the red wire `+t10 → a10`. RL1 (100 Ω (ohms), 1/2 W or more) spans from column 14 of the cathode of D1 to column 18 and goes to GND by the black wire `a18 → -t18`
- 1+ (orange) of Scope goes to column 14 of the cathode of D1 (`d14`, the voltage that reaches the load), and 2+ (green) to the upper red rail (the supply voltage). 1− and 2− (black) go to the upper blue rail. The difference between the two is the voltage drop of D1 (about 0.4 V)

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/breadboard/09-reverse-polarity-protection-2.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 4 P-MOSFET (Fig. 2), Scope 1+ to load, 2+ to supply
# Upper red rail = +5V, blue rail = GND. The IRF9540 is in G, D, S order (as in Fig. 2, D on the supply side, S on the load side)
board: half
parts:
  PS:
    type: device
    at: top
    label: 5 V supply (USB adapter)
    pins: [+5V, GND]
  SC:
    type: device
    at: bottom
    label: AD3 Scope (DC voltmeter)
    pins: [1+, 2+, 1-, 2-]
  Q1: transistor/to220 e10(G) e11(D) e12(S) IRF9540
  RL2: resistor/half b12 b16 100
wires:
  - PS.+5V -- +t1 red
  - PS.GND -- -t2 black
  - a10 -- -t10 black
  - +t11 -- a11 red
  - a16 -- -t16 black
  - SC.1+ -- d12 orange
  - SC.2+ -- +t20 green
  - SC.1- -- -t22 black
  - SC.2- -- -t23 black
notes:
  - text below: Upper red rail +5V, blue rail GND. Gate (col 10) to GND, drain (col 11) to supply
```

</details>

- Q1 (IRF9540, TO-220), with the printed face toward you and the pins pointing down, runs G (gate), D (drain), S (source) from the left. The figure plugs G into column 10, D into column 11 and S into column 12. This order agrees with the TO-220AB drawing (G, D, S) in the Vishay IRF9540 datasheet (Document Number 91078, S11-0512 Rev. B, 2011-03-21 edition). When you use a part from another maker, check that part's datasheet too
- **The gate (column 10) goes to GND by the black wire `a10 → -t10`, the drain (column 11) to the + side of the supply by the red wire `+t11 → a11`, and the source (column 12) to the load**. D and S face the opposite way from the MOSFET switch of 2-5. RL2 (100 Ω, 1/2 W or more) spans from column 12 to column 16 and goes to GND by the black wire `a16 → -t16`
- 1+ (orange) of Scope goes to column 12 of the source (`d12`, the voltage that reaches the load), and 2+ (green) to the upper red rail (the supply voltage). The difference is the voltage drop of the MOSFET (about 0.01 V)

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| D1 | Schottky barrier diode | 1N5819 (V<sub>F</sub> is 0.3 to 0.45 V at 0.1 A; 0.29 V in the LTspice model) |
| Q1 | P-channel MOSFET | IRF9540 (R<sub>DS(on)</sub> ≈ 0.2 Ω, TO-220. 0.2 Ω is the value at V<sub>GS</sub> = −10 V; at −5 V it is larger. The calculation in the table assumes 0.2 Ω) |
| RL1, RL2 | Resistor (load; use a 2 W class part, since it dissipates about 0.2 to 0.25 W) | 100 Ω each |
| — | Power supply | 5 V (USB adapter. The reverse-connection experiment swaps the wires, so Supplies on the AD3, whose GND is shared with Scope, is not used) |
| — | Instruments | Scope 1+ / 2+ of the AD3 (DC voltages of the load and the supply), multimeter |

## Values to check

The values in the table are calculated values for RL = 100 Ω. The forward voltage of the diode is assumed to be 0.40 V and the on-resistance of the MOSFET 0.2 Ω.
How to measure: with the multimeter's DC voltage range, measure across the battery and across RL. The difference is the voltage drop of the protection element.
Find the load current by dividing the voltage across RL by 100 Ω. When you reconnect the battery the wrong way round, the voltage across RL becomes 0 V with either method.

| Measure | Diode method | P-MOSFET method | What it tells you |
| --- | --- | --- | --- |
| Load current | about 46.0 mA | about 49.9 mA | The MOSFET drops less voltage, so slightly more current flows too |
| Voltage drop of the protection element | about 0.40 V (V<sub>F</sub> assumed constant) | about 0.010 V (0.0499 A × 0.2 Ω) | The MOSFET's is about 1/40 of the diode's |
| Dissipation in the protection element | about 18.4 mW | about 0.5 mW | The MOSFET also heats much less |
| Voltage that reaches the load | about 4.60 V | about 4.99 V | The MOSFET has the advantage, as less is lost from the 5 V |
| Dissipation in RL | about 0.21 W | about 0.25 W | Right at the rating of a 1/4 W resistor. Use 2 W class resistors for RL1 and RL2 (the dissipation is under half the rating, with margin) |

## Verification with LTspice

In LTspice (the 1N5819 is a widely circulated model, and the IRF9540 is an approximate model with V<sub>th</sub> = −3.5 V that reaches 0.2 Ω at −10 V; not measured),
RL = 100 Ω and a 5 V battery were checked. Connected the wrong way round, the current in RL is 0 for both methods (32 µA (microamperes) for the diode, 1 nA for the MOSFET), so the protection works.
The values for the right direction are as follows, a little different from the assumptions of the table (0.40 V, 0.2 Ω).

<details><summary>Results table</summary>

| Item | Diode method | P-MOSFET method |
| --- | --- | --- |
| Load current | 47.4 mA | 49.6 mA |
| Voltage drop of the protection element | 0.26 V (table assumes 0.40 V) | 0.044 V (table assumes 0.010 V) |
| Voltage that reaches the load | 4.74 V | 4.96 V |
| Dissipation in the protection element | 12 mW | 2.2 mW |

</details>

The V<sub>F</sub> of the diode in the model is 0.26 V at 47 mA, lower than the 0.40 V of the table.
The drop of the MOSFET is larger than in the table because V<sub>GS</sub> is only about −5 V, and R<sub>DS(on)</sub> rises to around 0.9 Ω instead of 0.2 Ω.
Even so, the drop is about 1/6 and the dissipation about 1/5 of the diode's, and the MOSFET still has the advantage.

Raise the current further and the story changes. The loss of the diode grows nearly in proportion to the current
(I × V<sub>F</sub>), while the loss of the MOSFET grows with the square of the current (I² × R<sub>DS(on)</sub>).
The two become equal at I = V<sub>F</sub> / R<sub>DS(on)</sub>,
which with the assumptions of the table can be estimated at around 0.45 / 0.2 = 2.25 A. But with R<sub>DS(on)</sub> at V<sub>GS</sub> = −5 V (around 0.9 Ω),
they become equal at around 0.35 A, where V<sub>F</sub> is about 0.35 V (LTspice; the current was swept from 0.05 A to 3 A and the point where the losses become equal was read).
At larger currents the diode has the smaller loss. Remember that the MOSFET method has the advantage "up to a moderate current".
For a light load of a few hundred mA or less, the diode method, with fewer parts, is often enough.
In a circuit that can drive the gate deep, to near V<sub>GS</sub> = −10 V, or with a logic-level P-channel device with a small R<sub>DS(on)</sub>, the current at which they become equal approaches the estimate of the table
(the decks are `sim/09-reverse-polarity-protection.cir` and `sim/09-reverse-polarity-crossover.cir`).

## Sources

Original work.

See also: [Vishay IRF9540 datasheet](https://www.vishay.com/docs/91078/91078.pdf), [Vishay 1N5817 to 1N5819 datasheet](https://www.vishay.com/docs/88525/1n5817.pdf), [MOSFET (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/MOSFET)
