---
book: circuits
chapter: 8
id: 8-10
title: Temperature Sensor IC (LM35 / TMP36)
tier: 100
source: 自作
board: BB
era: 今
ja: 305ab2e8b20db70adec327a1b697f7a358b069c1
---

# 8-10 Temperature Sensor IC (LM35 / TMP36)

Read temperature as a voltage with a temperature sensor IC.
The thermistor of 8-2 needed a voltage divider and amplification to read its change in resistance. A temperature sensor IC
puts out a voltage proportional to the temperature directly. The LM35 and the TMP36 are both 3-pin TO-92 parts with the same
pin order, so you can swap one for the other and compare them.
Connect one to the ADC of a microcontroller (covered in 11-3) and you have a thermometer.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/circuit/10-temperature-ic.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Taking the output of a temperature sensor IC
parts:
  VCC: vcc 2,2 5V
  C1: capacitor 2,4 2,6 100n
  G2: ground 2,6
  U1:
    type: ic3
    model: LM35
    at: 4,4
    label: LM35
    pins: [VS, VOUT, GND]
  G1: ground 5,5
  OUT: port 6,6
wires:
  - 2,2 -- 2,4
  - 2,4 -- U1.VS
  - U1.GND -| 5,5
  - U1.VOUT -- 4,6 -- 6,6
style:
  grid: on
  pitch: 1.2
```

</details>

- The LM35 has a characteristic of 10 mV/°C with 0 V at 0 °C, with no offset. At a room temperature of 25 °C
  it puts out about 250 mV. Measuring temperatures below zero needs a negative supply
  (a 0–100 °C part such as the LM35DZ works on a single supply)
- The TMP36 is also 10 mV/°C, but with an offset: 500 mV at 0 °C (750 mV at 25 °C)
  (V<sub>out</sub> = 0.5 V + 0.01 V/°C × T). It has 0.5 V even at 0 °C, so
  it does not go below 0 V when the temperature swings negative. Measuring temperatures below zero on a single supply is the difference from the LM35
- Both have the same pin order, 1 = +Vs, 2 = Vout, 3 = GND (from the left with the flat face toward you). You can swap them in the same circuit
  and compare them (only the formula differs)
- C1 (0.1 µF) is the supply bypass capacitor (a capacitor that sends supply noise to GND), placed between +Vs and GND, close to the IC.
  It is not put on V<sub>out</sub> (connecting a capacitance directly to the output of the LM35 makes it prone to oscillation). It is the standard value the datasheet specifies

## Wiring diagram

The power supply is the +5 V of the Supplies on the Analog Discovery 3 (AD3) (the LM35 draws less than 60 µA (datasheet), within the book's guide for the Supplies on USB power (1 W for both rails, 200 mA at 5 V)).
Read V<sub>out</sub> by putting 1+ / 1− of the AD3 Scope on it as a DC voltmeter (the DCV range of a multimeter reads the same value).
This exercise looks only at a DC voltage, so it has no oscilloscope waveform figure.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/breadboard/10-temperature-ic.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Reading the LM35 output with the AD3 as a voltmeter
board: half
parts:
  PS:
    type: device
    at: top
    label: AD3 Supplies 5V
    pins: [V+, GND]
  SC:
    type: device
    at: bottom
    label: AD3 Scope (DC voltmeter)
    pins: [1+, 1-]
  U1: ic3 b8(VS) b9(VOUT) b10(GND) LM35
  C1: capacitor/ceramic c13 c16 100n
wires:
  - PS.V+ -- +t1 red
  - PS.GND -- -t2 black
  - +t8 -- a8 red
  - a10 -- -t10 black
  - +t13 -- a13 red
  - a16 -- -t16 black
  - SC.1+ -- e9 orange
  - SC.1- -- e10 gray
```

</details>

- U1 (LM35, TO-92), with the flat printed face toward you, has +Vs, Vout, GND from the left (the same order as 1, 2, 3 in the bottom view of the TO-92 in the datasheet).
  Insert it in row b at columns 8, 9, 10. Run short wires from +Vs (column 8) to the top + rail in red and from GND (column 10) to the top − rail in black
- Insert C1 (0.1 µF) in columns 13 and 16, just to the right of the IC, and connect column 13 to the + rail with a red wire and column 16 to the − rail with a black wire.
  Through the rails it sits between +Vs and GND and bypasses close to the IC. Nothing is attached to Vout (column 9)
- Connect 1+ of the AD3 Scope to `e9` (the Vout column) and 1− to `e10` (the GND column). Set the Scope to DC coupling at about 100 mV/div and
  read the average (DC) in Measurements on the screen. To try the TMP36, insert it in the same three holes instead

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Temperature sensor IC (LM35DZ, TO-92) | +Vs 4–30 V, 10 mV/°C (0 V at 0 °C) |
| C1 | Multilayer ceramic capacitor (bypass) | 0.1 µF |
| — | Power supply | 5 V (V+ of the Supplies on the AD3) |
| — | Instrument | Scope 1+ / 1− of the AD3 (reads the DC voltage). A multimeter also works |

## Values to check

The values in the table are calculated values. For the LM35, V<sub>out</sub> = 0.01 × T [V] (T in °C);
for the TMP36 (swapped into the same circuit), V<sub>out</sub> = 0.5 + 0.01 × T [V].
Measure V<sub>out</sub> between OUT and GND with the DC voltage range of the multimeter (a range that reads mV).

| Temperature | V<sub>out</sub> of the LM35 (calculated value) | V<sub>out</sub> of the TMP36 (calculated value, for reference) |
| --- | --- | --- |
| 0 °C | 0 V | 0.50 V |
| 25 °C (room temperature) | 0.25 V | 0.75 V |
| 37 °C (body temperature) | 0.37 V | 0.87 V |
| 100 °C | 1.00 V | 1.50 V |
| −10 °C | Cannot be measured (a single supply cannot put out less than 0 V) | 0.40 V (an advantage of the TMP36) |

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Pinched between your fingers | The voltage creeps up over a few seconds | It approaches body temperature (a surface temperature of about 32–35 °C) |
| With C1 removed | Supply noise gets onto V<sub>out</sub> more easily (rough guide) | Why the datasheet recommends bypassing the supply |

## Verification with LTspice

The insides of the LM35 and the TMP36 are outside the scope of SPICE, so the datasheet formulas V<sub>out</sub> = 0.01 × T (LM35) and 0.5 + 0.01 × T (TMP36) are calculated with .meas in `sim/10-temperature-ic.cir` and compared with the table (arithmetic).

<details><summary>Results table</summary>

| Temperature | LM35 (text) | LM35 (arithmetic) | TMP36 (text) | TMP36 (arithmetic) | Verdict |
| --- | --- | --- | --- | --- | --- |
| 0 °C | 0 V | 0 V | 0.50 V | 0.50 V | Agrees |
| 25 °C | 0.25 V | 0.25 V | 0.75 V | 0.75 V | Agrees |
| 37 °C | 0.37 V | 0.37 V | 0.87 V | 0.87 V | Agrees |
| 100 °C | 1.00 V | 1.00 V | 1.50 V | 1.50 V | Agrees |
| −10 °C | Cannot be measured | — | 0.40 V | 0.40 V | Agrees |

</details>

## Sources

Original work.

See also: [Texas Instruments LM35 datasheet](https://www.ti.com/lit/ds/symlink/lm35.pdf), [TMP36 datasheet (Analog Devices, mirrored by Adafruit)](https://cdn-learn.adafruit.com/assets/assets/000/010/131/original/TMP35_36_37.pdf)
