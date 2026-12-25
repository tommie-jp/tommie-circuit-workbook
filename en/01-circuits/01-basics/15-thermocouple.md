---
book: circuits
chapter: 1
id: 1-15
title: Thermocouple — A Voltage from Two Metals
tier: 200
source: Lessons in Electric Circuits Vol. VI 第 3 章 (Thermocouple) を参考に自作
board: BB
era: 古
ja: 38aea522937acd407ad7306a7ada996815cb7018
---

# 1-15 Thermocouple — A Voltage from Two Metals

Weld together the ends of two wires of different metals (the **measuring junction**) and warm that point, and a small voltage appears between the two ends on the other side (the **cold junction**).
This is called the **Seebeck effect**, and such a pair of wires is called a **thermocouple**. The battery of 1-14 made its voltage by a chemical reaction; a thermocouple makes its voltage from a **difference in temperature**.
The one on the end of a multimeter's temperature range or an oven thermometer is usually type K (chromel and alumel).

- The voltage is set by **the temperature difference between the measuring junction and the cold junction**; type K gives about **41 µV** per 1 °C of difference. Even a 100 °C difference gives only about 4 mV
- The size of the voltage does not depend on the thickness or length of the wires. It is set only by the pair of metals and the temperatures of the two junctions
- The cold junction (where the thermocouple wires touch the metal clips of the breadboard) is also part of the thermometer. With the cold junction at 25 °C, bringing the measuring junction to 25 °C gives 0 V

A few mV can just barely be read on the mV range of a multimeter. In this exercise a non-inverting amplifier (4-2) with an LM358 amplifies it **101 times**, and the Scope of the Analog Discovery 3 (AD3) reads it.
With three cases — pinched between fingers (37 °C), put in hot water (80 °C) and put in ice water (0 °C) — you confirm that the output is proportional to the temperature difference.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/circuit/15-thermocouple.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 K thermocouple (TC) amplified 101 times by LM358
parts:
  TC: vsource 2,4 2,6 l=$\mathrm{TC}$
  G1: ground 2,6
  U1: opamp 6,4 +up
  R2: resistor 6,7 8,7 100k
  R1: resistor 5,7.5 5,9.5 1k
  G2: ground 5,9.5
  M1: voltmeter 11,4 11,6 l=$\mathrm{CH1}$
  G3: ground 11,6
wires:
  - 2,4 |- U1.+
  - 5,7 |- U1.-
  - 5,7 -- 6,7
  - 5,7 -- 5,7.5
  - 8,7 -- 9,7
  - U1.out -- 9,4
  - 9,4 -- 9,7
  - 9,4 -- 11,4
notes:
  - text 1.2,3.3 left: measuring junction
style:
  grid: on
  pitch: 1.2
spice:
  U1: vp=5 vn=-5
```

</details>

`TC` is the thermocouple (+ is chromel, − is alumel; − goes to GND). `U1` is the first section of an LM358, powered by V+ (+5 V) and V− (−5 V) of the AD3 (not drawn; pins 8 and 4).
It is a non-inverting amplifier.

- **Gain**: 1 + `R2` / `R1` = 1 + 100 k / 1 k = **101 times**. A 1 °C difference gives 41 µV × 101 ≈ **4.1 mV**
- **Output at each temperature** (cold junction at 25 °C. The thermoelectric voltage of type K is calculated from the reference equations of the international temperature scale ITS-90):
  80 °C gives 3.267 − 1.000 = 2.267 mV → **0.229 V**, 0 °C gives 0 − 1.000 = −1.000 mV → **−0.101 V**, and 37 °C gives 0.489 mV → **0.049 V**
- **Negative at 0 °C**: when the measuring junction is colder than the cold junction, the voltage reverses. The supply is ±5 V so that the output can swing negative too
- The long thermocouple wires pick up 50 Hz and 60 Hz hum from the mains. If it bothers you, add 0.1 µF in parallel with `R2` (100 k × 0.1 µ cuts above about 16 Hz). Temperature changes only slowly, so speed is not needed
- **Input offset**: the LM358 has an input error (offset) of typically 2 mV (maximum 7 mV), which becomes **about 0.2 V** after 101 times. That is about as large as the 80 °C signal (0.229 V).
  So first read the output with the measuring junction at room temperature (the same temperature as the cold junction) as "0", and subtract it from later readings

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/breadboard/15-thermocouple.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Feedback left, TC right, V- on lower - rail
board: half
parts:
  U1: dip8 @ e10 LM358
  R2: resistor g6 g10 100k
  R1: resistor h11 h15 1k
  TC: sip2 @ j14
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (V+, GND, 1-)
    pins: [V+, GND, 1-]
  AD1:
    type: device
    at: bottom
    label: Analog Discovery 3 (V-, 1+)
    pins: [V-, 1+]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - AD.1- -- -t4 black
  - a10 -- +t10 red
  - a13 -- -t13 black
  - c11 -- c12 white
  - i6 -- i11 orange
  - g12 -- g14 green
  - a15 -- -t15 black
  - e15 -- f15 black
  - AD1.V- -- -b5 blue
  - j13 -- -b13 blue
  - AD1.1+ -- j10 orange
```

</details>

The LM358 (U1) is at columns 10 to 13. Along the lower row from the left are pin 1 (OUT1), pin 2 (IN1−), pin 3 (IN1+) and pin 4 (V−), and along the upper row from the right are pins 5 to 8.
The feedback is on the left of the LM358 and the thermocouple on the right.

- **Power**: V+ (+5 V) to the top + rail, and pin 8 (above column 10) to the + rail. **V− (−5 V) goes into the bottom − rail** (blue), and pin 4 (below column 13) to it.
  In this figure the bottom − rail is not GND but **−5 V** (only blue wires connect to it). GND is only the top − rail
- **The unused second section**: pin 5 (IN2+, above column 13) goes to GND, and pin 6 (IN2−) and pin 7 (OUT2) are joined by the white wire (a voltage follower, so it does not oscillate)
- **Feedback**: `R2` is plugged between pin 1 (OUT1, column 10) and column 6, and column 6 goes with the orange wire to pin 2 (IN1−, column 11). `R1` runs from pin 2 (column 11) to column 15 (GND)
- **Thermocouple**: plug the two wires into row j of column 14 (+, chromel) and column 15 (−, alumel). Column 14 goes with the green wire to pin 3 (IN1+, column 12). Column 15 crosses to GND at the top with a black wire
- 1+ of CH1 is on pin 1 (OUT1, below column 10), and 1− on GND

The insulation colors of thermocouples differ by standard and by product. Take as + the wire with the marking, or the one that makes the output move + when you pinch the junction.

## Instrument settings

The instruments are the AD3 Supplies (V+ = +5 V, V− = −5 V) and Scope. Temperature changes slowly, so the Scope is run at a long time base and used like a chart recorder.

| Item | Value |
| --- | --- |
| Supplies | V+ at +5.0 V, V− at −5.0 V |
| Scope CH1 | DC, 100 mV/div |
| Time | 2 s/div (20 s on screen). Set Mode to Scan (Screen) so the waveform keeps being drawn from left to right |
| How to read | First read the mean with the measuring junction at room temperature, and subtract that value (the offset) from later readings |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/scope/15-thermocouple.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Into 80 °C water, output rises 0.23 V from 0.2 V
time: 2s/div
trigger: ch1 rising 205mV at -3div
ch1: {wave: = 0.202V + step(t) * 0.229V * (1 - exp(-t/1.5s)), range: 100mV/div, position: -3div}
cursors: [-4s, 10s]
measure: [vmax, vmin]
```

</details>

Fig. 3 is for a part whose LM358 offset is 0.2 V (typical), with the measuring junction put into hot water at t = 0 (a rough guide). X1 is the room-temperature reading (0.202 V) and X2 the hot-water reading;
the difference of **0.229 V** is the 80 − 25 = 55 °C difference (101 times 2.267 mV). The speed of the rise (time constant 1.5 s) is a rough guide set by the thickness of the wires and the size of the junction.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| TC | Type K thermocouple | A bead type for multimeter temperature measurement. The small bead at the end of the wires is the measuring junction |
| U1 | Op amp (dual, DIP-8) | LM358 |
| R1 | Resistor (1/4 W) | 1 kΩ |
| R2 | Resistor (1/4 W) | 100 kΩ |
| — | Power supply | V+ (+5 V) and V− (−5 V) of the AD3. ±5 V so that the output can also swing below 0 V |
| — | Temperatures | Hot water (around 80 °C), ice water (0 °C), a kitchen thermometer (to check the readings) |

## Values to check

The numbers assume the cold junction (the breadboard) at 25 °C, with the offset subtracted. If the cold junction is at a different temperature, reread them from the difference to that temperature (about 41 µV/°C for type K).

| Measuring junction | Thermoelectric voltage (calculated value) | Output − offset (calculated value) | What it tells you |
| --- | --- | --- | --- |
| Room temperature (25 °C) | 0 mV | 0 V | No voltage at the same temperature as the cold junction |
| Pinched between fingers (about 37 °C) | 0.489 mV | about 0.049 V | Even a 12 °C difference can be read |
| Hot water at 80 °C | 2.267 mV | about 0.229 V | A 55 °C difference. Compare with the thermometer reading |
| Ice water (0 °C) | −1.000 mV | about −0.101 V | Colder than the cold junction gives the opposite sign |
| Offset (the room-temperature reading itself) | — | typically 0.2 V (−0.7 to +0.7 V) | The input error of the LM358, made visible by the gain of 101 |

Dividing the difference between the 80 °C and 0 °C readings (about 0.33 V) by 80 °C gives about 4.1 mV per 1 °C (about 41 µV at the thermocouple).
Putting the cold junction in 0 °C ice water while measuring with the measuring junction is the original way of measuring with a thermocouple (the beginning of **cold-junction compensation**). The temperature range of a multimeter measures the cold-junction temperature inside and adds it.

## Verification with LTspice

`sim/15-thermocouple.cir` treats the thermocouple as a voltage source of thermoelectric voltage (0 V, −1.000 mV, 2.267 mV and 3.096 mV with the cold junction at 25 °C) and solves the .op with two offsets, 0 and 2 mV.
The op amp is the same generic model as in 4-2 (an assumption standing in for the LM358, not a measurement), and the offset is added as a voltage source in series with the input. The thermoelectric voltages were calculated with the ITS-90 type K equations.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice (offset 0 / 2 mV) | Result |
| --- | --- | --- | --- |
| Room temperature (0 mV) | 0 V / 0.2 V | 0 V / 0.202 V | Match |
| 80 °C (2.267 mV) | 0.229 V | 0.229 V / 0.431 V | Match (difference 0.229 V) |
| 0 °C (−1.000 mV) | −0.101 V | −0.101 V / 0.101 V | Match |
| 100 °C (3.096 mV) | (for reference) 0.313 V | 0.312 V / 0.514 V | Match |

</details>

The gain is 100.9 times (smaller than 101 by the effect of the model's open-loop gain of 10<sup>5</sup>). With a 2 mV offset, the output stays positive even at 0 °C.
Read without subtracting the offset, the ice water would be mistaken for "hotter than room temperature".

## Sources

Based on [Lessons in Electric Circuits Vol. VI Chapter 3, Thermocouple](https://www.ibiblio.org/kuphaldt/electricCircuits/Exper/EXP_3.html), with the amplifier and the offset subtraction added. Original work.

See also: [Thermocouple (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/熱電対), [Thermocouple (Wikipedia)](https://en.wikipedia.org/wiki/Thermocouple), [LM358 datasheet (TI, SLOS068)](https://www.ti.com/lit/ds/symlink/lm358.pdf)
