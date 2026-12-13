---
book: circuits
chapter: 13
id: 13-8
title: Charging with constant current — NiMH, and why not Li-ion
tier: 200
source: 自作
ja: 1b11b4c16662cb9488784d26db5bf40f8e3eb9f3
---

# 13-8 Charging with constant current — NiMH, and why not Li-ion

A nickel-metal hydride (NiMH) rechargeable battery can be charged just by **passing a small constant current for a
set time**. Write the capacity of the battery as C (for an 800 mAh AAA cell, 800 mA for one hour); passing a current
of 1/10 of the capacity (0.1 C = 80 mA) for 14–16 hours is the long-standing standard charge (a rough guide). Charging
is not 100 % efficient, so 1.4–1.6 times the capacity is put in as charge.
80 mA × 16 h = 1,280 mAh, 1.6 times 800 mAh.

With the CC of the bench power supply (13-2), this constant current is made directly. The voltage knob does not set
the current; it is placed at 1.65 V as an **upper limit**.
While the battery voltage is below the limit, 80 mA flows in CC, and only if the battery voltage rises too high
because of some fault does the supply enter CV and cut back the current.

A slow 0.1 C charge is in the range said not to harm the battery much even if it goes on for a while after full
charge (a rough guide). Faster charging (0.5 C or 1 C) is the job of a dedicated charger that detects full charge by
the voltage dip (−ΔV, delta) or by temperature and stops; do not do it with a bench power supply.

**Do not charge Li-ion (lithium-ion) cells with a bench power supply.** Li-ion needs a fixed procedure (CC-CV): CC,
then CV at 4.20 V (a value set by the cell type), and stop when the current has become small enough.
Setting the voltage even slightly above 4.2 V, forgetting to stop, or passing a large current through a cell without
a protection circuit can each cause heating or fire. The CV/CC of a bench power supply looks similar, but it has no
way to stop and no way to watch the cell temperature. Charge Li-ion with a dedicated charger IC such as the TP4056 in
5-8.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/13-bench-supply/circuit/08-nimh-cc-charge.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 One NiMH cell charged at a constant 80 mA
parts:
  U1:
    type: device
    at: 2,3
    label: PSU
    pins: ["+", "-"]
    turn: mirror
  B1: battery 7,3 7,6 1.2
  M1: voltmeter 9,3 9,6 l=$\mathrm{CH1}$
  RS: resistor 7,6 7,8 1
  M2: voltmeter 5,6 5,8 l=$\mathrm{CH2}$
  G1: ground 7,8
wires:
  - U1.+ -- 7,3 -- 9,3
  - 7,6 -- 9,6
  - 5,6 -- 7,6
  - U1.- -| 4,8
  - 4,8 -- 5,8 -- 7,8
style:
  grid: on
  pitch: 1.2
```

</details>

- PSU is the bench power supply (voltage upper limit 1.65 V, current limit 80 mA). B1 is an AAA NiMH cell (nominal
  1.2 V, 800 mAh as an example) in a battery holder
- RS (1 Ω) is a shunt that shows the current. CH2 is across RS (80 mV at 80 mA), and CH1 across the battery
- Connect the + of the battery to the + of the bench power supply, and − to − (through RS). Connected the other way,
  current flows in the direction that discharges the battery, so check the polarity with a multimeter before
  connecting

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/13-bench-supply/breadboard/08-nimh-cc-charge.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Battery holder wires, RS in the return
board: half
parts:
  PSU:
    type: device
    at: top
    label: Bench supply (1.65 V, limit 80 mA)
    pins: ["-", "+"]
  BAT:
    type: device
    at: top
    label: AAA NiMH cell (holder)
    pins: ["+", "-"]
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3 (CH2)
    pins: [2+, 2-, GND]
  AD1:
    type: device
    at: top
    label: AD3 (CH1)
    pins: [1+, 1-]
  RS: resistor g10 g15 1
wires:
  - PSU.- -- -b1 black
  - PSU.+ -- a5 red
  - BAT.+ -- b5 red
  - BAT.- -- a10 blue
  - e10 -- f10 blue
  - j15 -- -b15 black
  - AD1.1+ -- c5 yellow
  - AD1.1- -- c10 white
  - AD.2+ -- j10 green
  - AD.2- -- i15 black
  - AD.GND -- -b20 black
```

</details>

- Plug the + (red) of the bench power supply and the + (red) of the battery holder into column 5. The − (blue) of the
  battery holder goes to column 10, crosses from there to the lower block into RS (`g10`–`g15`), and from column 15 to
  the bottom blue rail
- The − (black) of the bench power supply goes to the bottom blue rail. RS sits between the − of the bench power
  supply and the − of the battery
- CH1 has 1+ on column 5 and 1− on column 10 (across the battery). CH2 has 2+ on column 10 (`j10`) and 2− on column 15
  (`i15`). The GND of the AD3 goes to the bottom blue rail
- The current is 80 mA, within the range of the breadboard (200 mA per hole). But it stays connected for 16 hours, so
  watch for loose breadboard contacts (check the current on the display of the bench power supply from time to time)

## Instrument settings

The power comes from the bench power supply (its CC is the subject of this exercise). The AD3 is used only for Scope.

1. With no battery connected, set the bench power supply to 1.65 V with a current limit of 80 mA. Turn the output off,
   then connect the battery
2. Set Scope to CH1 500 mV/div and CH2 20 mV/div, both with 0 V one division up from the bottom (−4 div), time base
   1 s/div. Trigger: single, on a rising edge of CH2 at 40 mV
3. Turn the output on (t = 0). Check that the display of the bench power supply shows CC and 80 mA
4. Set a timer for 16 hours, and turn the output off when the time is up (the bench power supply does not stop by
   itself). Every hour, check the battery voltage and temperature (not warm to the touch)

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/13-bench-supply/scope/08-nimh-cc-charge.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Output on, 80 mA (CH2), cell 1.25 V to 1.26 V (CH1)
time: 1s/div
trigger: ch2 rising 40mV at -4div
ch1: {wave: "= 1.25V + 8mV * step(t)", range: 500mV/div, position: -4div}
ch2: {wave: "= 80mV * step(t)", range: 20mV/div, position: -4div}
cursors: [5s]
measure: [vmax, vmin]
```

</details>

Fig. 3 is the ideal (calculated) screen, drawn with the battery modeled as a 1.25 V EMF + 0.1 Ω internal resistance
(assumption). CH2 is flat at 80 mV (= 80 mA).
CH1 rises from 1.25 V by the share of the internal resistance (80 mA × 0.1 Ω = 8 mV) to 1.26 V. The output of the
bench power supply is this plus the 80 mV of RS, 1.34 V, below the 1.65 V limit, so it stays in CC.

Over the 16 hours the battery voltage rises slowly into the 1.4 V range (a rough guide; it depends on the battery type
and temperature). Scope cannot follow this on screen, so read it with a multimeter every hour and make a table.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| B1 | NiMH rechargeable battery (AAA) and battery holder | Nominal 1.2 V, 800 mAh as an example (read the capacity from the battery label) |
| RS | Resistor (1/4 W) | 1 Ω (6.4 mW at 80 mA) |
| — | Power supply | Bench power supply (voltage upper limit 1.65 V, current limit 80 mA = 0.1 C). This is an exercise of this chapter, so the bench power supply is used |
| — | Instruments | Scope of the AD3 (CH1 = battery, CH2 = across RS), multimeter |

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| current (CH2 and the display of the bench power supply) | constant at 80 mA (0.1 C), display CC | the CC of the bench power supply sets the charging current |
| battery voltage (start) | about 1.26 V (EMF 1.25 V + 8 mV of internal resistance, assumed model) | the battery voltage is lifted a little by the current |
| output of the bench power supply (start) | about 1.34 V | there is margin up to the 1.65 V limit, so it stays in CC |
| battery voltage (rough guide at the end) | in the 1.4 V range | the voltage rises as the battery nears full charge |
| charge put in | 80 mA × 16 h = 1,280 mAh (1.6 times the capacity) | put in extra to cover the charging efficiency |
| if the battery voltage rose to 1.6 V | the bench power supply enters CV and the current is cut back to 45 mA (model) | the voltage upper limit is insurance against faults |

- For an AA cell (2,000 mAh), 0.1 C is 200 mA, exactly the limit of one breadboard hole (200 mA). Connect an AA cell
  from the battery holder straight to the bench power supply, not through the breadboard
- Charging several cells in series without watching the voltage of each cell overcharges the cells of lower capacity.
  This exercise uses one cell only

## Verification with LTspice

`sim/08-nimh-cc-charge.cir` solves the current and voltage when the bench power supply of Fig. 1 is turned on at
t = 1 s, for three battery EMFs: 1.25 V, 1.45 V and 1.60 V.
The battery is an assumed model of EMF + 0.1 Ω internal resistance (no charging chemistry), and the bench power supply
is a CV/CC model (the same as in 5-15).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| current (EMF 1.25 V and 1.45 V) | 80 mA | 80.0 mA and 80.0 mA | Agrees (both CC) |
| battery terminal voltage (EMF 1.25 V) | about 1.26 V | 1.258 V | Agrees |
| output of the bench power supply (EMF 1.25 V and 1.45 V) | about 1.34 V and 1.54 V | 1.338 V and 1.538 V | Agrees |
| current at EMF 1.60 V | 45 mA (enters CV) | 45.5 mA, output 1.650 V | Agrees |

</details>

How the voltage changes over the 16-hour charge is not checked, because the battery model has no chemistry. The
"1.4 V range" in the table is a rough guide, to be replaced with measured values.

## Sources

Original work.

See also: [Nickel-metal hydride battery (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ニッケル・水素充電池), [Lithium-ion battery (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/リチウムイオン二次電池), [Battery charger (Wikipedia)](https://en.wikipedia.org/wiki/Battery_charger)
