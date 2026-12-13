---
book: circuits
chapter: 1
id: 1-12
title: Protection Devices — Fuse, PTC and Varistor
tier: 200
source: 自作
board: BB
ja: 00b1dac7cff21b336baa954fc1ad9be7a4a6fd76
---

# 1-12 Protection Devices — Fuse, PTC and Varistor

There are three parts that protect a supply and its wiring from faults in a circuit (shorted parts, wiring mistakes) and from voltage spikes coming from outside (surges).

| Part | What it works against | How it works | Does it recover? |
| --- | --- | --- | --- |
| **Fuse** | Too much current | A thin metal wire inside melts from its own heat and breaks | No (replace it) |
| **PTC (polyswitch, resettable fuse)** | Too much current | When the current warms it, at a certain temperature its resistance suddenly rises by several orders of magnitude (**positive temperature coefficient**, an extreme form of the lamp of 1-16), and it throttles the current | Yes, when the current is cut and it cools |
| **Varistor** | Too high a voltage | Above a certain voltage (the varistor voltage) it suddenly conducts and holds the line voltage there | Yes (it degrades after taking large spikes many times) |

Fuses and PTCs go **in series** with the line, and varistors **in parallel** between the line and GND. In this exercise you put all three on a 5 V line,
cause an overcurrent with a 22 Ω load, and measure a fuse blowing and a PTC throttling the current. You confirm that the varistor does nothing at 5 V (passes no current), and
look at how it suppresses surges in LTspice (that needs voltages above the 20 V limit of the breadboard).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/circuit/12-protection-devices.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 F1, PTC1 in series, VR1 across, RL 22 Ω overload
parts:
  VCC: vcc 2,2 5V
  SW1: button 2,2 4,2
  F1: fuse 4,2 6,2 50mA
  PTC1: thermistor-ptc 7,2 9,2 MF-R005
  VR1: varistor 6.5,3 6.5,5
  G1: ground 6.5,5
  RL: resistor 10,3 10,5 22
  G2: ground 10,5
  M1: voltmeter 12,3 12,5 l=$\mathrm{CH1}$
  G3: ground 12,5
wires:
  - 6,2 -- 6.5,2
  - 6.5,2 -- 7,2
  - 6.5,2 -- 6.5,3
  - 9,2 -- 10,2
  - 10,2 -- 10,3
  - 10,2 -- 12,2
  - 12,2 -- 12,3
style:
  grid: on
  pitch: 1.2
```

</details>

The supply is a 5 V USB AC adapter (0.5 A or more). Current flows in the load `RL` only while `SW1` is pressed, and CH1 views the voltage across `RL` (÷ 22 Ω gives the current).

- **PTC1** (Bourns MF-R005): according to the datasheet, the current it can carry continuously without tripping, I<sub>hold</sub>, is 50 mA, the current at which it always trips, I<sub>trip</sub>, is 100 mA (23 °C),
  its cold resistance is 7.3 to 11.1 Ω, its power dissipation while tripped is 0.22 W (typical), and with 0.5 A it trips within 5 s
- **The moment SW1 is pressed**: taking the PTC as 9.2 Ω (the middle of the range), the current is 5 V / (22 + 9.2) Ω = **160 mA**, 1.6 times I<sub>trip</sub>. `RL` is at **3.5 V**
- **After the PTC trips**: the PTC settles where it keeps the 0.22 W that holds itself warm. Solving I × (5 V − 22 Ω × I) = 0.22 W gives I = **60 mA**, **1.3 V** across `RL` and 3.7 V across the PTC
  (its resistance is then 62 Ω). **In a 5 V circuit the PTC cannot throttle the current to 0; tens of mA keep flowing**. The higher the circuit voltage, the smaller the current when tripped (0.22 W ÷ voltage)
- **F1** (fast-acting, 50 mA): 160 mA is a little over 3 times the rating. A fast-acting fuse blows at about this level in around 1 second (a rough guide; check the time–current table in the datasheet of your part), and the current becomes 0
- **VR1** (a part with a varistor voltage of about 22 V): 5 V is far below the varistor voltage, so almost no current flows (it does not pull on the 5 V line)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/breadboard/12-protection-devices.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 SW1 to F1, PTC1, RL. VR1 after F1 to GND
board: half
parts:
  J1: usb-c/female e3 e4 e5 e6
  SW1: button @ e9
  F1: fuse h11 h15 50mA
  PTC1: thermistor-ptc i15 i19 MF-R005 cap=above
  VR1: varistor j15 -b15
  RL: resistor h19 h25 22
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3 (Scope only)
    pins: [1+, 1-]
wires:
  - a3 -- -t3 black
  - a6 -- +t6 red
  - +t9 -- a9 red
  - -t29 -- -b29 black
  - AD.1+ -- j19 orange
  - j25 -- -b25 black
  - AD.1- -- -b27 black
```

</details>

As in 1-16, VBUS (column 6) of the USB-C receptacle board `J1` goes to the top + rail and GND (column 3) to the top − rail. Column 9 above `SW1` is connected to the + rail, and pressing it brings 5 V to column 11 of the lower block.

- In the lower block, `F1` (the fuse) runs from column 11 to column 15, `PTC1` from column 15 to column 19, `RL` from column 19 to column 25, and column 25 goes to the bottom − rail. The top and bottom − rails are joined at column 29
- `VR1` is plugged vertically from column 15 (after F1) to the bottom − rail
- 1+ of CH1 is on column 19 (the top of `RL`), and 1− on GND
- **To try the PTC**, pull out `F1` and join columns 11 and 15 with a wire. **To try the fuse**, pull out `PTC1` and join columns 15 and 19 with a wire (replace a blown fuse)

160 mA is below the 200 mA continuous rating of one breadboard hole. `RL` dissipates 3.5 V × 160 mA = 0.56 W, so use a 2 W part (under half its rating).
When trying the fuse, 5 V ÷ 22 Ω ≈ 230 mA (about 1.1 W) flows, exceeding the guide for Supplies on USB power (1 W for both rails, 200 mA at 5 V), so the supply is a USB AC adapter. Only the Scope of the AD3 is used.

## Instrument settings

The instrument is the AD3 Scope. It captures the change over the seconds to tens of seconds until the PTC trips, so the time base is set long and it is used like a chart recorder.

| Item | Value |
| --- | --- |
| Scope CH1 (voltage across RL) | DC, 500 mV/div, Position −3.5 div |
| Time | 2 s/div (20 s on screen), trigger point at the left edge |
| Trigger | CH1 rising, 1 V, Single. Hold SW1 down and wait 20 s |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/scope/12-protection-devices.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 PTC1 trips, RL from 3.5 V to 1.3 V (8 s is a guide)
time: 2s/div
trigger: ch1 rising 1V at -5div
ch1: {wave: = step(t) * (1.31V + 2.22V / (1 + exp((t - 8s) / 0.6s))), range: 500mV/div, position: -3.5div}
cursors: [1s, 15s]
measure: [vmax]
```

</details>

In Fig. 3, X1 (right after pressing) is 3.5 V (160 mA) and X2 (after tripping) is 1.3 V (60 mA). The time until it trips varies greatly with the current and the surrounding temperature.
What the datasheet promises is within 5 s at 0.5 A; at 160 mA it is longer (the 8 s in the figure is a rough guide to show the shape).
Release SW1 and let it cool for about a minute, and the PTC returns to its original 10 Ω or so; press again and the same thing happens. With a fuse, CH1 drops from 3.5 V to 0 V and stays there.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| F1 | Fuse (fast-acting, 5×20 mm glass tube with a fuse holder, or with leads) | 50 mA |
| PTC1 | PTC (polyswitch) | Bourns MF-R005 (I<sub>hold</sub> 50 mA, I<sub>trip</sub> 100 mA) |
| VR1 | Varistor (disc type) | A part with a varistor voltage of about 22 V |
| RL | Resistor (2 W) | 22 Ω (the load. Dissipates 0.56 W) |
| SW1 | Tactile switch | 1 |
| J1 | USB-C receptacle DIP breakout board | 1 |
| — | Power supply | 5 V USB AC adapter (0.5 A or more). Because 160 mA exceeds the AD3 Supplies |

## Values to check

| Measure | Expected value (calculated value) | What it shows |
| --- | --- | --- |
| Cold resistance of PTC1 (multimeter, out of the circuit) | 7.3 to 11.1 Ω | The datasheet range |
| Voltage across RL right after pressing SW1 (with the PTC) | about 3.5 V (160 mA) | An overcurrent of 1.6 times I<sub>trip</sub> |
| Voltage across RL and across the PTC after tripping | about 1.3 V (60 mA), about 3.7 V | At 5 V the current cannot be throttled to 0 |
| Right after pressing again, 1 minute after releasing SW1 | about 3.5 V | The PTC recovers |
| With the fuse, the voltage across RL after pressing | 3.5 V → 0 V (around 1 second, a rough guide) | The fuse blows and does not recover |
| Current in VR1 (a multimeter on a µA range in series with VR1) | almost 0 | At 5 V the varistor does nothing |

**A varistor suppressing a surge** (LTspice): suppose a 60 V spike lasting 1 ms arrives on the 5 V line from a source with 10 Ω internal resistance.
Without the varistor, the load (22 Ω) sees 60 × 22 / 32 = **41 V**. With a varistor whose varistor voltage is 22 V, it passes 1.9 A to GND during the spike and
holds the load voltage at **28 V**. The clamped voltage is higher than the varistor voltage, so choose a varistor "a little below the voltage rating of the part you want to protect", and use it together with a fuse
(with a long overvoltage the varistor heats up, and the fuse ahead of it blows and opens the line).

## Verification with LTspice

`sim/12-protection.cir` solves the .op with two models of the PTC, "cold 9.2 Ω" and "after tripping, settled at 0.22 W" (both assumptions, built from typical values in the datasheet).
The surge is a .tran in `sim/12-protection-surge.cir`, with the varistor as a behavioral model "22 V at 1 mA, current proportional to the 30th power of the voltage" (an assumption, not the values of a part number).
The time until the fuse and the PTC trip is not calculated, because the datasheets do not give their thermal construction.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Current and RL voltage right after pressing | 160 mA, 3.5 V | 160.2 mA, 3.52 V | Match |
| Current, RL and PTC after tripping | 60 mA, 1.3 V, 3.7 V | 59.7 mA, 1.31 V, 3.69 V | Match |
| Current in VR1 at 5 V | almost 0 | 5 × 10<sup>−23</sup> A (model) | Match (real leakage is larger than this, but a rough guide is µA or less) |
| Load voltage during the surge (without / with VR1) | 41 V / 28 V | 41.3 V / 28.3 V | Match |
| Current in VR1 during the surge | 1.9 A | 1.89 A | Match |

</details>

## Sources

Original work.

See also: [MF-R series datasheet (Bourns)](https://www.bourns.com/docs/Product-Datasheets/mfr.pdf), [Fuse (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ヒューズ), [Resettable fuse (Wikipedia)](https://en.wikipedia.org/wiki/Resettable_fuse), [Varistor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/バリスタ)
