---
book: circuits
chapter: 5
id: 5-15
title: Power supply protection — fuse, PTC, TVS
tier: 200
source: 自作
ja: 210475052c76e0750504abbde638cadc748c623a
---

# 5-15 Power supply protection — fuse, PTC, TVS

What happens if you connect a 9 V AC adapter by mistake to a circuit that runs on 5 V? If nothing is done, the ICs of the circuit are destroyed.
The protection placed at the power input works as a pair of two roles.

- **A part that stops the voltage** — a TVS (Transient Voltage Suppressor). It belongs to the zener diode family. Above a set voltage (6.45 to 7.14 V for the P6KE6.8A of this exercise) it
  passes a large current and holds the voltage from rising any further. While it holds the voltage, though, the TVS produces heat
- **A part that stops the current** — a fuse or a PTC (polyswitch). It cuts off when the current is too large. A fuse has to be replaced once it has blown, but
  a PTC, when warmed by the current, suddenly raises its resistance and throttles the current, and returns to normal when it cools (a resettable fuse)

The TVS holds the voltage and protects the circuit, its large current warms the PTC, which throttles the current and keeps the TVS from burning out. In this exercise you raise the voltage of the bench power supply (Chapter 13)
from 5 V to 9 V and watch this order in the voltage and current waveforms. The parts one by one are covered in 1-12, and a battery connected backward in 5-9.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/circuit/15-ptc-tvs-protection.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 PTC and TVS guard a 5 V circuit (PSU with I limit)
parts:
  U1:
    type: device
    at: 2,2
    label: PSU
    pins: ["+", "GND", "-"]
    turn: mirror
  PTC1: thermistor-ptc 4,2 7,2 l=$\mathrm{PTC1}$
  D1: zener 8,6 8,2 l=$\mathrm{TVS1}$
  R1: resistor 11,2 11,4 330
  D2: led 11,4 11,6 red
  RS: resistor 8,6 8,8 1
  M1: voltmeter 14,2 14,8 l=$\mathrm{CH1}$
  M2: voltmeter 6,6 6,8 l=$\mathrm{CH2}$
  G1: ground 8,8
  G2: ground 3,3
wires:
  - U1.+ -| 4,2
  - U1.- -| 3,3
  - 7,2 -- 8,2 -- 11,2 -- 14,2
  - 11,6 -- 8,6
  - 8,6 -- 6,6
  - 6,8 -- 8,8 -- 14,8
style:
  grid: on
  pitch: 1.2
```

</details>

- PSU is a bench power supply with a current limit. Normally 5.0 V with a 200 mA current limit. In place of "9 V by mistake", turn the voltage knob up to 9.0 V
- PTC1 is an MF-R005 (hold current 50 mA, trip current 100 mA, cold resistance 7.3 to 11.1 Ω (ohms); datasheet values)
- TVS1 is a P6KE6.8A (breakdown voltage 6.45 to 7.14 V, standoff voltage that may be applied normally 5.8 V; datasheet values). Put it in parallel with the cathode (stripe) on the + side
- R1 (330 Ω) and the red LED stand in for the 5 V circuit being protected (about 9 mA at 5 V)
- RS (1 Ω) is a shunt that shows the current of the whole circuit. CH2 is across RS (1 mV per 1 mA), and CH1 is the circuit voltage VL

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/breadboard/15-ptc-tvs-protection.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard build (protected 5 V circuit after PTC1)
board: half
parts:
  PSU:
    type: device
    at: top
    label: Bench power supply (5 V → 9 V, 200 mA limit)
    pins: ["-", "+"]
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3 (Scope)
    pins: [1-, 1+, 2+, 2-]
  PTC1: thermistor-ptc b3 b7 MF-R005
  TVS1: zener c7(K) c11(A) P6KE6.8A
  R1: resistor a7 a14 330 cap=above
  D2: led c14(A) c17(K) red i=9mA vf=2.0V
  RS: resistor h11 -b11 1 cap=left
wires:
  - PSU.- -- -t2 black
  - PSU.+ -- a3 red
  - b17 -- b11 orange
  - e7 -- f7 yellow
  - e11 -- f11 green
  - -t30 -- -b30 black
  - AD.1+ -- j7 yellow
  - AD.1- -- -b5 black
  - AD.2+ -- g11 green
  - AD.2- -- -b13 black
```

</details>

- The + (red) of the bench power supply goes to column 3, and the − (black) to the upper blue rail. Column 7, after PTC1 (`b3`–`b7`), is VL
- Plug TVS1 with its stripe (cathode) in column 7 (`c7`) and its anode in column 11 (`c11`). The far ends of R1 (`a7`–`a14`) and the LED (`c14`–`c17`) also go to column 11 (orange wire `b17`–`b11`)
- A short green wire carries column 11 to the lower block, and RS (`h11`) goes to the lower blue rail. The lower and upper blue rails are joined at column 30
- CH1 (1+) goes to `j7`, where column 7 is carried down, and CH2 (2+) to the top of RS (`g11`). 1− and 2− go to the lower blue rail
- During the fault, 200 mA flows through PTC1, TVS1, RS and the holes that join them. That is exactly the limit of one breadboard hole (200 mA continuous), so do not set the current limit of the bench power supply above 200 mA

## Instrument settings

The power comes from the bench power supply (to set the voltage and the current limit and create the fault. Supplies on the AD3 has no current limit setting, and the 200 mA of the fault (1 W at 5 V) is at the very edge of the rough guide for USB power). Only Scope of the AD3 is used.

1. With the output of the bench power supply off, set it to 5.0 V with a 200 mA current limit, connect the circuit and turn the output on. The LED lights
2. Set Scope to DC coupling, CH1 1 V/div, CH2 50 mV/div, both with 0 V one division from the bottom (−4 div), and the time base to 5 s/div. Trigger in single mode on the rising edge of CH1 at 6 V
3. Turn the voltage knob of the bench power supply quickly up to 9.0 V (t = 0). Wait about 40 seconds
4. Return the voltage to 5.0 V and wait about a minute. When PTC1 has cooled, the current returns to the original value (about 9 mA)

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/scope/15-ptc-tvs-protection.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 5 V raised to 9 V — TVS holds 7 V, PTC throttles
time: 5s/div
trigger: ch1 rising 6V at -4div
ch1: {wave: "= 4.92V * (1 - step(t)) + step(t) * (6.85V + 0.24V / (1 + exp((t - 11.7s) / 1.16s)))", range: 1V/div, position: -4div}
ch2: {wave: "= 8.8mV * (1 - step(t)) + step(t) * (32.7mV + 167.3mV / (1 + exp((t - 11.7s) / 1.16s)))", range: 50mV/div, position: -4div}
cursors: [3s, 38s]
measure: [vmax, vmin]
notes:
  - text ch2 3s 200mV: Supply current limit 200 mA
  - text ch2 25s 33mV: PTC warms up and throttles to 33 mA
```

</details>

Fig. 3 is the ideal (calculated) screen, drawn by approximating the LTspice result below (the PTC is an assumed thermal model) with smooth formulas. Read it as follows.

- t < 0: 5 V. VL is 4.92 V (0.08 V is lost across the 9 Ω of PTC1 and RS), and the current is 8.8 mA
- At t = 0 TVS1 acts and VL stops at 7.09 V (6.89 V of TVS1 + 0.2 V of RS). The current sticks at the 200 mA limit of the bench power supply (X1). The bench power supply goes into CC
- 200 mA flows for about 10 seconds, PTC1 warms up, its resistance rises and the current falls (it drops below 100 mA after 12 s)
- From 20 seconds on, it settles where PTC1 has throttled the current to about 33 mA (X2). VL is 6.85 V, and TVS1 still passes a little current and holds the voltage

**The important point**: even after PTC1 has throttled the current, VL does not return to 5 V but stays at 6.85 V. What the pair of TVS1 and PTC1 protects is "not letting the circuit voltage rise above the voltage of TVS1" and
"not burning out TVS1", not making it 5 V. So choose the TVS by **the voltage the protected circuit can withstand** (for 74HC, the absolute maximum rating of 7 V, for example).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| PTC1 | Polyswitch (resettable fuse, leaded) | MF-R005 (hold 50 mA, trip 100 mA, 60 V) |
| TVS1 | TVS diode (unidirectional) | P6KE6.8A (breakdown 6.45 to 7.14 V, peak 600 W) |
| R1 | Resistor (1/4 W) | 330 Ω (dissipation about 70 mW at 6.85 V) |
| D2 | LED (red, 5 mm) | — |
| RS | Resistor (1/4 W) | 1 Ω (dissipation 40 mW at 200 mA) |
| — | Power supply | Bench power supply (CV/CC, 5.0 V → 9.0 V, current limit 200 mA). The 9 V creates the "wrong power supply" |
| — | Instrument | Scope of the AD3 (1+ = VL, 2+ = top of RS) |

If you put in a fuse (for example a 100 mA fast-acting one) instead of PTC1, it blows right after t = 0, the current becomes 0 and VL also becomes 0 V. It is reliable, but once blown it has to be replaced.
On the breadboard, do not try the fuse; watch the behavior with PTC1.

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| VL and current in normal use (5 V) | 4.92 V, 8.8 mA | When cold, PTC1 is a resistance of about 9 Ω |
| VL right after switching to 9 V (CH1) | about 7.1 V | TVS1 holds it at the breakdown voltage (within 6.45 to 7.14 V; includes the 0.2 V of RS) |
| Current right after switching to 9 V (CH2) | 200 mA (limit of the bench power supply) | TVS1 passes a large current. The dissipation in TVS1 is about 1.4 W |
| Time until the current drops below 100 mA | about 12 s (assumed model) | The time for PTC1 to warm up. The datasheet gives 5 s or less at 0.5 A |
| Current and VL after settling | about 33 mA, 6.85 V | PTC1 does not cut off completely; it settles at the current that keeps it warm |
| Temperature of PTC1 after settling | 60 to 70 °C (65 °C in the model) | Do not touch it with your fingers. TVS1 is warm too |
| 1 minute after returning to 5 V | 8.8 mA | PTC1 cools and recovers (resettable) |

The time for PTC1 to start tripping and the current it settles at change a lot with the individual PTC1, the ambient temperature and the length of its leads. The 12 s and 33 mA in the table are rough guides from the model, so replace them with what you measure.

## Verification with LTspice

`sim/15-ptc-tvs-protection.cir` ran Fig. 1 for 50 seconds. The bench power supply is a CV/CC model made of a 200 mA current source and an ideal diode that diverts it to the set voltage.
PTC1 is an assumed thermal model (cold resistance 9.2 Ω, thermal resistance 600 K/W, heat capacity 0.1 J/K, resistance rising sharply above 80 °C). It was matched to the hold and trip currents of the datasheet so that at the hold current of 50 mA it warms by only 11 K,
and at 100 mA it nearly reaches 80 °C. TVS1 is assumed to have a breakdown of 6.8 V and a dynamic resistance of 0.065 Ω.

<details><summary>Results table</summary>

| Measure | Value in the text | LTspice | Match |
| --- | --- | --- | --- |
| VL and current in normal use | 4.92 V, 8.8 mA | 4.919 V, 8.81 mA | Agrees |
| VL and current right after switching to 9 V | 7.09 V, 200 mA | 7.088 V, 200.1 mA | Agrees |
| Output of the bench power supply (right after) | goes into CC | 8.93 V (below 9 V) | Agrees |
| Current in TVS1 (right after) | about 185 mA | 185 mA | Agrees |
| Time until below 100 mA | about 12 s | 12.1 s | The value in the text is the LTspice reading (assumed model) |
| Current and VL after settling | 33 mA, 6.85 V | 32.7 mA, 6.849 V | Agrees |
| Temperature and dissipation of PTC1 after settling | 65 °C, 70 mW | 65.2 °C, 70.4 mW | The value in the text is the LTspice reading (assumed model) |

</details>

The time to trip and the settling current are set by the thermal assumptions of the PTC. What was checked here is the order, in which the TVS holds and the PTC throttles, and the arithmetic of the voltage and current balance at that time.

## Sources

Original work.

See also: [Bourns MF-R series (PTC) datasheet](https://www.bourns.com/docs/Product-Datasheets/mfr.pdf), [Vishay P6KE series (TVS) datasheet](https://www.vishay.com/docs/88369/p6ke.pdf), [Fuse (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ヒューズ), [Resettable fuse (Wikipedia)](https://en.wikipedia.org/wiki/Resettable_fuse), [Transient-voltage-suppression diode (Wikipedia)](https://en.wikipedia.org/wiki/Transient-voltage-suppression_diode)
