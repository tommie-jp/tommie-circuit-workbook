---
book: circuits
chapter: 2
id: 2-20
title: Triggering a Thyristor and a Triac (Low-Voltage AC)
tier: 200
source: 自作
era: 古
ja: e86a3e9e431088ff6d8c96d838ba61b9a54d87d9
---

# 2-20 Triggering a Thyristor and a Triac (Low-Voltage AC)

A **thyristor** (SCR) is a switch that conducts from anode to cathode once a small current flows into its gate, and keeps conducting after the gate current stops (**latching**).
It turns off only when the main current falls below the **holding current** I<sub>H</sub>. With AC the current passes through 0 every half cycle, so it turns off by itself;
with DC, once it is on, it does not go out until the main current is cut. "Turning it on" with the gate is called **triggering** (firing).

A **triac** is a device that works like two thyristors in inverse parallel fired by one gate, and it passes both half cycles of AC. Its terminals are MT1, MT2 and gate (G).
The combination of the direction of the gate current (+ / −) and the direction of the MT2 voltage (+ / −) gives four **quadrants**, which differ in how easily it fires.

In this exercise, with a 12 V AC adapter (50 / 60 Hz) as the power supply, we check that

- the thyristor passes only the positive half cycle even while the gate is held (half wave). When you stop pressing, it turns off at the next point where the current reaches 0
- with DC, once pressed, it stays on after you let go
- the triac passes both half cycles while the gate is held. Firing the gate with a **negative current** makes it fire reliably in both half cycles

Controlling brightness by changing the phase is covered in 7-13 (phase control with a triac) and in 10-5 of the Denken Level 3 book.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/circuit/20-thyristor-triac-trigger.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Firing a thyristor (left) and triac (right), 12 V AC
parts:
  VAC: sine 1,4 1,9 l=$\mathrm{AC12V}$
  G1: ground 1,9
  M1: voltmeter 3,4 3,9 l=$\mathrm{CH1}$
  RL1: resistor 6,4 6,6 680
  Q1: thyristor 6,6 6,11 2N5064
  G2: ground 6,11
  M2: voltmeter 4.5,6 4.5,11 l=$\mathrm{CH2}$
  RG1: resistor 10,9 8,9 1k
  RGK: resistor 8,9 8,11 1k
  G3: ground 8,11
  VCC: vcc 10,6 5V
  SW1: switch 10,6 10,9
  RL2: resistor 13,4 13,6 680
  T1: triac 13,6 13,11 Z0103MA
  G4: ground 13,11
  RG2: resistor 15,9 17,9 1k
  SW2: switch 17,9 17,12
  VEE: vee 17,12 5V
wires:
  - 1,4 -- 3,4
  - 1,9 -- 3,9
  - 3,4 -- 6,4
  - 6,4 -- 13,4
  - 6,6 -- 4.5,6
  - 4.5,11 -- 6,11
  - Q1.g -| 8,9
  - T1.g -| 15,9
style:
  grid: on
  pitch: 1.2
```

</details>

The left of Fig. 1 is the thyristor and the right is the triac. The AC comes from a 12 V AC adapter (one terminal, AC2, is GND). The gate supply is the AD3 Supplies:
the thyristor is fired from +5 V through `SW1`, and the triac from −5 V (VEE) through `SW2`. CH1 reads the AC, and CH2 reads the anode of the thyristor (MT2 when looking at the triac).

- **AC**: 12 V (RMS value), so the amplitude is about 17 V (period 20 ms in a 50 Hz region, 16.7 ms at 60 Hz). Never connect directly to the mains
- **Main current**: while conducting, (17 − 0.9) V / 680 Ω ≈ **24 mA** at the peak. This is well above the I<sub>H</sub> of the 2N5064 (5 mA max) and the I<sub>H</sub> of the Z0103MA (10 mA max)
- **Thyristor gate**: `RG1` (1 kΩ) sends about 4.3 mA, `RGK` (1 kΩ) diverts 0.7 mA to GND, and about 3.6 mA goes into the gate.
  The 2N5064 needs 200 µA or less to fire. `RGK` keeps the gate from being so sensitive that noise fires it
- **Half wave**: the thyristor does not pass the reverse direction (the negative half cycle). While held, only the positive half cycle appears across the load, and the average load voltage is about Vm / π (pi) ≈ **5 V**
- **Triac gate**: about 4 mA is drawn out to −5 V through `RG2` (1 kΩ) (rough guide). The gate trigger current I<sub>GT</sub> of the Z0103MA is
  3 mA max with MT2 + and gate + (quadrant 1), MT2 + and gate − (quadrant 2) and MT2 − and gate − (quadrant 3), and 5 mA max only with MT2 − and gate + (quadrant 4).
  **A negative gate means quadrants 2 and 3**, and 3 mA is enough in both half cycles. If you fire it from +5 V, the negative half cycle falls in quadrant 4, and some units do not fire at 4 mA
- **Loss**: the on voltage is about 0.9 to 1 V (rough guide). About 20 mW at a 24 mA peak, and neither part gets hot

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/breadboard/20-thyristor-triac-trigger.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Thyristor (upper block) and triac (lower block)
# Top + rail = +5 V (V+). Both − rails are GND (joined at column 30). −5 V (V−) does not go to a rail but straight to SW2
board: half
parts:
  RL1: resistor b2 b10 680
  Q1: thyristor e8(K) e9(G) e10(A) 2N5064 cap=right
  RGK: resistor a9 -t9 1k
  RG1: resistor c9 c14 1k
  SW1: switch b14 b17
  T1: triac f8(MT1) f9(G) f10(MT2) Z0103MA cap=right
  RL2: resistor i2 i10 680
  RG2: resistor j9 j14 1k cap=above:2,0
  SW2: switch g14 g17
  AC:
    type: device
    at: top
    label: AC adapter (12 V AC)
    pins: [AC1, AC2]
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (V+, CH1, CH2)
    pins: [1-, 1+, 2+, 2-, V+]
  AD1:
    type: device
    at: bottom
    label: Analog Discovery 3 (V−)
    pins: [V-]
wires:
  - AC.AC1 -- a2 yellow
  - AC.AC2 -- -t3 black
  - AD.1- -- -t5 black
  - AD.1+ -- a6 blue
  - d6 -- d2 blue
  - a8 -- -t8 black
  - AD.2+ -- a10 green
  - AD.2- -- -t12 black
  - a17 -- +t17 red
  - AD.V+ -- +t20 red
  - e2 -- f2 yellow
  - j8 -- -b8 black
  - AD1.V- -- j17 purple
  - -t30 -- -b30 black
```

</details>

Fig. 2 places the thyristor in the upper block and the triac in the lower block. The top + rail is +5 V, and both − rails are GND (joined at column 30).
−5 V does not go to a rail: V− of the AD3 (purple) connects straight to the end of `SW2` (`j17`).

- **AC (column 2)**: AC1 of the AC adapter (yellow) goes into `a2` and AC2 (black) to the GND rail. From column 2, `RL1` (`b2`–`b10`) goes to the thyristor; the yellow wire `e2`–`f2` crosses to column 2 below, and `RL2` (`i2`–`i10`) goes to the triac.
  The 1+ of CH1 (blue) goes from `a6` to column 2 through `d6`–`d2`
- **Thyristor (2N5064)**: with the flat face toward you, K, G, A from the left (columns 8–10). K goes to GND, G (column 9) has `RGK` and `RG1`, `SW1` follows `RG1`, and the far side of `SW1` goes to +5 V. The 2+ of CH2 (green) is on A (`a10`)
- **Triac (Z0103MA)**: with the flat face toward you, MT1, G, MT2 from the left (columns 8–10; pins 1, 2, 3 in the onsemi datasheet). **The order differs between makers, so check the datasheet of the part you bought**.
  MT1 goes to the lower GND rail, and G (column 9) goes through `RG2` and `SW2` to −5 V. To look at the triac, move 2+ from `a10` to the MT2 column (`g10`)
- `SW1` and `SW2` are switches that close only while pressed (a tactile switch also works; then check which pins form a pair)
- Use an AC adapter with an **AC output** (AC 12 V). Some give about 14 V with no load, which makes the peak nearly 20 V. If that exceeds the rough guide for the breadboard (peaks up to 20 V), use a 9 V one

## Instrument settings

The instrument is the AD3 oscilloscope (to see the AC waveform and the device voltage side by side). Set both CH1 and CH2 to 5 V/div, the time base to 5 ms/div, and trigger on the rising edge of CH1 at 0 V.
In Supplies set V+ to +5 V and V− to −5 V. The 1− of CH1 and the 2− of CH2 are on GND.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/scope/20-thyristor-triac-trigger-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 SW1 held, thyristor at 0.9 V on + half only
time: 5ms/div
trigger: ch1 rising 0V
ch1: {wave: sine 50Hz 17V, range: 5V/div, position: 0div}
ch2: {wave: ch1 | clip -20V 0.92V, range: 5V/div, position: 0div}
measure: [vmax, vmin]
```

</details>

Fig. 3 is with `SW1` held. CH2 (the anode) sticks at about 0.9 V in the positive half cycle (conducting) and falls with CH1 to −17 V in the negative half cycle (blocking the reverse direction).
When you let go of `SW1`, it turns off at the end of that half cycle (where the current approaches 0), and from the next positive half cycle CH2 is the same wave as CH1.

Move 2+ to MT2 (`g10`) and hold `SW2`, and you get Fig. 4.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/scope/20-thyristor-triac-trigger-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 SW2 held, triac (CH2) at about ±1 V on both halves
time: 5ms/div
trigger: ch1 rising 0V
ch1: {wave: sine 50Hz 17V, range: 5V/div, position: 0div}
ch2: {wave: ch1 | clip -1V 1V, range: 5V/div, position: 0div}
measure: [vmax, vmin]
```

</details>

CH2 (MT2) in Fig. 4 sticks at about ±1 V in both half cycles, and the whole AC appears across the load. Only where the current crosses 0 does it follow CH1 for the short time until it fires again
(with a unit at the datasheet's worst-case latching current I<sub>L</sub> of 15 mA, firing again is delayed by about a fifth of a half cycle (about 40°)). The figure is a rough shape with the on voltage set to 1 V.

**Seeing latching with DC**: pull AC1 of the AC adapter out of `a2`, and instead connect column 2 to the +5 V rail with a red wire. Press `SW1` once and let go.
CH2 stays at 0.9 V and does not come back (the main current is about 6 mA, just above the I<sub>H</sub> of the 2N5064 (5 mA max)). Pull out the column 2 wire once and it turns off.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| Q1 | Thyristor (TO-92) | 2N5064 (I<sub>GT</sub> 200 µA or less, I<sub>H</sub> 5 mA or less) |
| T1 | Triac (TO-92) | Z0103MA (I<sub>GT</sub> 3 mA (quadrants 1–3), 5 mA (quadrant 4), I<sub>H</sub> 10 mA or less) |
| RL1, RL2 | Resistor (1 W) | 680 Ω (about 0.21 W at full wave with the triac. 1/4 W is not enough) |
| RG1, RG2, RGK | Resistor (1/4 W) | 1 kΩ |
| SW1, SW2 | Push-button switch | closes only while pressed |
| — | AC power supply | AC adapter 12 V (AC output) — to pass more current than the holding current of the devices. W1 of the AD3 (about 10 mA) is not enough |
| — | Gate power supply | V+ (+5 V) and V− (−5 V) of the AD3 |

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| CH2 before pressing `SW1` | same as CH1 (±17 V) | the thyristor is off |
| CH2 while holding `SW1` (positive / negative half cycle) | about 0.9 V / −17 V | only the positive half cycle passes (half wave) |
| After letting go of `SW1` | turns off at the next current zero | with AC it turns off by itself |
| After pressing and releasing `SW1` with 5 V DC | CH2 stays at about 0.9 V | latching |
| CH2 (MT2) while holding `SW2` | about ±1 V in both half cycles | the triac passes both directions |
| Triac fired from +5 V on the gate | some units do not fire in the negative half cycle | quadrant 4 is hard to fire |

## Verification with LTspice

The thyristor side was run as a transient analysis with `sim/20-thyristor-trigger.cir`. Mode 1 holds the gate on AC, mode 2 presses it only from 21 to 22 ms on AC,
and mode 3 presses it only from 21 to 22 ms on 5 V DC. The thyristor is the same NPN + PNP two-transistor model as in 10-5 of the Denken Level 3 book (a substitute for the 2N5064, an assumption),
and the AC adapter is an ideal 12 V (amplitude 17 V). Not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Current through `RG1` (while pressed) | about 4.3 mA | 4.32 mA | Match |
| On voltage (anode) | about 0.9 V | 0.92 V | Match |
| Peak main current | about 24 mA | 23.6 mA | Match |
| Anode in the negative half cycle | −17 V | −16.99 V | Match |
| Average load voltage while held | about 5 V (Vm / π = 5.4 V less the on voltage) | 4.96 V | Match |
| Pressed only from 21 to 22 ms (AC) | conducts only for that half cycle and is off in the next | 10 mA at 21.5 ms, 23.6 mA at 25 ms, off at 29.7 ms, 0 mA at 45 ms | Match |
| Pressed only from 21 to 22 ms (5 V DC) | stays on after release | 6.06 mA even at 45 ms, on voltage 0.88 V | Match |

</details>

LTspice has no triac part, and no model with the differences between the four quadrants was prepared, so the triac was not simulated (out of scope).
The triac numbers are arithmetic from the datasheet values: the peak main current (17 − 1) V / 680 Ω ≈ 23.5 mA and the gate current (5 − 0.8) V / 1 kΩ ≈ 4.2 mA (rough guide) were compared with I<sub>H</sub> and I<sub>GT</sub>.

## Sources

Original work. The 2N5064 values and pin order are from the onsemi datasheet of the 2N5060 series (search by part number), and the per-quadrant I<sub>GT</sub>, I<sub>L</sub>, I<sub>H</sub> and pin order of the Z0103MA from the onsemi Z0103MA datasheet (search by part number).

See also: [Thyristor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/サイリスタ), [TRIAC (Wikipedia)](https://en.wikipedia.org/wiki/TRIAC)
