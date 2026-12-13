---
book: circuits
chapter: 1
id: 1-14
title: Potato Battery and Lemon Battery
tier: 200
source: Lessons in Electric Circuits Vol. VI 第 3 章 (Potato battery) を参考に自作
board: BB
era: 古
ja: fd7b48209060115d4aaa687c47115ed98bba5890
---

# 1-14 Potato Battery and Lemon Battery

Stick two different kinds of metal into water containing acid or salt (an **electrolyte**), and a voltage appears between them. This is how batteries began; Volta's pile of 1800 was the same.
Push a galvanized nail (zinc) and a copper plate into a lemon or a potato, and with materials at hand you get a cell of about 0.9 V each.

- **The voltage is set by the pair of metals**. Zinc gives up electrons and dissolves easily; copper does so less readily. This difference in "how easily it dissolves" becomes the voltage.
  The standard difference between zinc and copper is 1.1 V, but inside a lemon the reaction on the copper side releases hydrogen, and in practice it is about **0.8 to 1.0 V** (a rough guide)
- **The current is set by the size of the fruit and the area of the electrodes**. The current path through the fruit is thin and long, so the **internal resistance** is large, 0.5 to several kΩ (a rough guide).
  Cutting a lemon in two does not change the voltage, but the internal resistance rises

In this exercise you use the Thévenin equivalent method of 0-7 to measure the **open-circuit voltage** and the **internal resistance** of one lemon cell, and light a red LED with four in series.
A potato works with the same procedure (the voltage is almost the same, and the internal resistance is often larger than a lemon's).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/circuit/14-lemon-battery.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 4 lemon cells light a red LED (0.9 V, 1 kΩ each)
parts:
  B4: battery 2,1 2,3 0.9
  B3: battery 2,3 2,5 0.9
  B2: battery 2,5 2,7 0.9
  B1: battery 2,7 2,9 0.9
  G1: ground 2,9
  M2: voltmeter 5,7 5,9 l=$\mathrm{CH2}$
  G2: ground 5,9
  D1: led 6,3 6,6 red
  G3: ground 6,6
  M1: voltmeter 9,3 9,6 l=$\mathrm{CH1}$
  G4: ground 9,6
wires:
  - 2,7 -- 5,7
  - 2,1 -- 6,1
  - 6,1 -- 6,3
  - 6,1 -- 9,1
  - 9,1 -- 9,3
style:
  grid: on
  pitch: 1.2
```

</details>

B1 to B4 are four lemons (each with one zinc nail and one copper plate pushed in). Connect the copper (+) of one lemon to the zinc (−) of the next with an alligator-clip lead to put them in series.
CH2 views the voltage of the first (B1), and CH1 the total of the four.

Treating one cell as "a 0.9 V voltage source in series with a 1 kΩ internal resistance" (the Thévenin equivalent of 0-7):

- **1 kΩ connected to one cell**: 0.9 V × 1 k / (1 k + 1 k) = **0.45 V**, current 0.45 mA. When the voltage is half the open-circuit voltage, the internal resistance equals the load, 1 kΩ
- **Four in series**: both the voltage and the internal resistance are 4 times, 3.6 V and 4 kΩ. With a red LED connected, the V<sub>F</sub> of the LED remains (about 1.8 V; lower than the 2.0 V of 1-1 because the current is small), and
  the current is (3.6 − 1.84) / 4 kΩ ≈ **0.44 mA**. That is 1/20 of the 9 mA of 1-1, a brightness you can just make out in a dark place
- **Three in series**: 2.7 V and 3 kΩ, about 0.3 mA. Dimmer still. Two (1.8 V) do not reach the V<sub>F</sub> of the LED and it does not light
- The internal resistance is large, so the battery output may be connected directly to the LED (the fruit plays the role of the resistor that sets the current)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/breadboard/14-lemon-battery.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Cells in series at columns 3 to 15, LED at 17
board: half
parts:
  B1: battery b6(+) b3(-) 0.9V
  B2: battery d9(+) d6(-) 0.9V
  B3: battery b12(+) b9(-) 0.9V
  B4: battery d15(+) d12(-) 0.9V
  D1: led c17 c20 red i=0.44mA vf=1.8V
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 2+, 2-, 1+, 1-]
wires:
  - AD.GND -- -t1 black
  - a3 -- -t3 black
  - AD.2+ -- a6 blue
  - AD.2- -- -t8 black
  - e15 -- e17 orange
  - AD.1+ -- a15 orange
  - AD.1- -- -t18 black
  - a20 -- -t20 black
```

</details>

In Fig. 2 each lemon is drawn as a battery symbol (B1 to B4). In reality, clip the alligator-clip leads coming from the lemons onto jumper wires plugged into those columns of the breadboard.

- **Column 3** is − of B1 (the zinc nail), taken to the − rail (GND) with a black wire. **Column 6** is + of B1 (copper) and − of B2. Columns 9 and 12 connect the same way, and **column 15** is + of B4 (the total +)
- 2+ of CH2 is on column 6 (the voltage of B1 alone), and 1+ of CH1 on column 15 (the total of the four)
- The orange wire runs from column 15 to the anode of the LED in column 17. The cathode (column 20) goes to the − rail
- No supply is used (Supplies stay off). The battery + does not get a red wire, the mark of a supply, because it does not go into a + rail

## Instrument settings

The instruments are the AD3 Scope and a multimeter that reads current. Only DC voltages and currents are measured, so there is no oscilloscope figure.

| Instrument | Setting |
| --- | --- |
| Scope CH1, CH2 | DC, 1 V/div. Read the mean (Average) in Measurements of WaveForms |
| Multimeter | DC current (mA or µA). For the LED current, connect it in place of the orange wire that joins columns 15 and 17 |

The input of the AD3 Scope is about 1 MΩ, a load of only 0.1 % on a battery with 1 kΩ internal resistance. A multimeter voltage range (about 10 MΩ) reads the same.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| B1 to B4 | Lemons (or potatoes) and electrodes | Per fruit, one galvanized nail (− electrode) and one copper plate or thick copper wire (+ electrode). Push them in about 3 cm, about 2 cm apart |
| — | Leads | About 8 leads with alligator clips |
| D1 | LED (5 mm) | Red. The brighter the type, the smaller the current at which it is visible |
| RL | Resistor (1/4 W) | 1 kΩ (the load for measuring the internal resistance. Not drawn in the figure. Connect it across one cell in place of the LED) |

Do not eat the lemons or nails after the experiment (zinc and copper have dissolved into them).

## Values to check

The numbers are rough guides based on 0.9 V and 1 kΩ per cell. They move by a factor of about 2 with the freshness of the fruit, the area of the electrodes and how deep they are pushed in, so reread the table from your measured values.

| Measure | Expected value (rough guide) | What it shows |
| --- | --- | --- |
| Open-circuit voltage of B1 (CH2, LED removed) | 0.8 to 1.0 V | Set by the pair of zinc and copper. Does not depend on the size of the fruit |
| Voltage of B1 with 1 kΩ connected | about 0.45 V (around half of the open-circuit value) | Internal resistance = 1 kΩ × (open-circuit voltage / loaded voltage − 1) |
| Open-circuit voltage of the four (CH1) | about 3.6 V | Voltages add in series |
| Voltage and current of the four with the LED connected | about 1.8 V, about 0.44 mA | Most of the voltage is dropped in the internal resistance. The LED glows faintly |
| Leave it connected for a few minutes | The current slowly falls | Polarization (hydrogen bubbles stick to the copper surface and slow the reaction). Disconnect and wait a little and it recovers |

**Comparing different electrodes**: push in another zinc nail in place of the copper and you get 0 V (two of the same metal give no difference).
Aluminum foil and copper give a slightly lower voltage than zinc and copper. This way you can confirm that the voltage is set by the pair of metals.

## Verification with LTspice

`sim/14-lemon-battery.cir` treats one lemon as "a 0.9 V voltage source and 1 kΩ" in series (an assumption; the chemical reaction and polarization are not included), and solves the .op for different numbers of cells and loads.
The LED is the same model as in 1-1 (an assumption).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| 1 cell + 1 kΩ | 0.45 V, 0.45 mA | 0.450 V, 0.450 mA | Match |
| 4 cells + red LED | about 1.8 V, 0.44 mA | 1.84 V, 0.441 mA | Match |
| 3 cells + red LED | about 0.3 mA | 1.81 V, 0.295 mA | Match |
| 4 cells + 1 kΩ | (for reference) | 0.72 V, 0.72 mA | The divider of 4 kΩ and 1 kΩ |

</details>

What LTspice checks is only the calculation for "a battery with a large internal resistance"; the 0.9 V and 1 kΩ themselves are not checked (they are values to measure on the real thing).

## Sources

Based on [Lessons in Electric Circuits Vol. VI Chapter 3, Potato battery](https://www.ibiblio.org/kuphaldt/electricCircuits/Exper/EXP_3.html), with the LED and the internal resistance measurement added. Original work.

See also: [Voltaic cell (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ボルタ電池), [Lemon battery (Wikipedia)](https://en.wikipedia.org/wiki/Lemon_battery)
