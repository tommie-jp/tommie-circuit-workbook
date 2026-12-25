---
book: circuits
chapter: 8
id: 8-13
title: Acceleration (Module)
tier: 200
source: 自作
board: BB
era: 今
ja: febb977ffe222772c9b10dc4ebc7e3b185cf02f9
---

# 8-13 Acceleration (Module)

An accelerometer is a part that reads how far a tiny mass inside the chip moves under acceleration as a change of capacitance and outputs it as a voltage (MEMS).
It is inside smartphones for switching the screen orientation, in pedometers and in game controllers.

An accelerometer **also senses gravity as acceleration**. Even lying on the desk, it reads 1 g (9.8 m/s²) acting downward.
When you tilt the board, the angle between the direction of gravity and each axis changes, and the output of each axis changes by **1 g × sin(tilt)**.
Because of this, an accelerometer can be used as a **tilt sensor**, and gravity itself can serve as the calibration reference (±1 g can always be produced).

This exercise uses a board carrying the ADXL335, a 3-axis accelerometer with analog outputs (the Adafruit ADXL335 breakout).
The oscilloscope of the Analog Discovery 3 (AD3) shows the X-axis and Z-axis outputs while the board is turned, and you measure the voltage per 1 g (sensitivity).
Then the comparator LM393 is used to build a tilt alarm that lights an LED when the X axis is tilted by about 28°.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/circuit/13-accelerometer.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 LM393 compares ADXL335 X with a threshold from 3Vo
parts:
  M1:
    type: device
    at: 2,6
    label: ADXL335
    pins: [Vin, 3Vo, Zout, Xout, GND]
    turn: mirror
  VCC: vcc 4,4 5V
  CH2: port 5,6
  G1: ground 3.5,8.5
  R1: resistor 9,1.5 9,3.5 9.1k
  R2: resistor 9,3.5 9,5.5 11k
  G2: ground 9,5.5
  M3: voltmeter 7,6.4 7,8.4 l=$\mathrm{CH1}$
  G3: ground 7,8.4
  U1A: opamp 12,6 +up LM393
  VCC: vcc 15,2 5V
  R3: resistor 15,2 15,4 1k
  D1: led 15,4 15,6 red
wires:
  - M1.Vin -| 4,4
  - M1.3Vo -| 6,1.5
  - 6,1.5 -- 9,1.5
  - M1.Zout -- 5,6
  - M1.Xout -- 7,6.4 -- 10,6.4
  - 10,6.4 |- U1A.-
  - 9,3.5 -- 10.5,3.5
  - 10.5,3.5 |- U1A.+
  - M1.GND -| 3.5,8.5
  - U1A.out -| 15,6
notes:
  - text 11,9 blue left: "U1 is an LM393 (PIN 8 +5V, PIN 4 GND)"
  - text 11,10 blue left: "C2 (0.1 µF) is between PIN 8 and PIN 4"
style:
  grid: on
  pitch: 1.2
spice:
  U1A: vp=5 vn=0
```

</details>

- **ADXL335 board (M1)**: with 5 V on Vin, the regulator on the board makes 3.3 V and also brings it out on the 3Vo pin. The X, Y and Z outputs are
  **proportional to the supply (ratiometric)**, about 1.65 V, half of 3.3 V, at 0 g. According to Adafruit, the measuring range is at least ±3 g.
- **Sensitivity**: the voltage per 1 g is **assumed** to be about 0.33 V (the sensitivity of the ADXL335 is proportional to the supply voltage. The value varies from part to part, so it is measured with gravity in "Instrument settings" below).
- **Bandwidth**: the board has a 0.1 µF (microfarad) capacitor on each of the X, Y and Z outputs, and the bandwidth is about 50 Hz (according to Adafruit). Movements and tilts by hand pass easily,
  and the fine vibration of a motor is dropped.
- **Tilt alarm (U1A, R1, R2)**: the X output goes to the − input of the LM393, and 3Vo divided by R1 (9.1 kΩ (kilohms)) and R2 (11 kΩ), 3.3 V × 11 ÷ 20.1 ≈ **1.81 V**, goes to the + input.
  When X goes above 1.81 V, that is (1.81 − 1.65) V ÷ 0.33 V/g ≈ 0.47 g, **a tilt of more than 28°**, the output goes L and D1 lights.
- The key point is that the threshold is made **from 3Vo**, not from 5 V. The outputs are proportional to 3Vo, so even if 3Vo is a little off, the output and the threshold move by the same ratio, and the tilt angle does not change.
- The common-mode input range of the LM393 is 0–3.5 V (5 V − 1.5 V), and X at 1.65–2 V and the 1.81 V threshold are within it. The current of D1 is (5 − 2.0) V ÷ 1 kΩ ≈ 3 mA.
- The Z output (the CH2 terminal) is only connected to CH2 of the oscilloscope to watch the tilt. Y is not used.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/breadboard/13-accelerometer.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 ADXL335 board (wired from above) and LM393 tilt alarm
board: half
parts:
  M1:
    type: device
    at: top
    label: ADXL335 board (Adafruit 163)
    pins: [Vin, GND, 3Vo, Xout, Zout]
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Supplies)
    pins: [V+, GND]
  R1: resistor g8 g12 9.1k cap=left
  R2: resistor j12 -b12 11k
  U1: dip8 @ e14 LM393
  C2: capacitor/ceramic c11 c14 100n
  D1: led g19(A) g14(K) red i=3mA vf=2.0V
  R3: resistor i19 i24 1k
  SC:
    type: device
    at: bottom
    label: Analog Discovery 3 (Scope)
    pins: [1+, 1-, 2+, 2-]
wires:
  - AD.V+ -- +t27 red
  - AD.GND -- -t29 black
  - -t1 -- -b1 black
  - +t30 -- +b30 red
  - M1.Vin -- +t3 red
  - M1.GND -- -t5 black
  - M1.3Vo -- a8 orange
  - e8 -- f8 orange
  - M1.Xout -- a10 yellow
  - e10 -- f10 yellow
  - h10 -- h15 yellow
  - i12 -- i16 green
  - M1.Zout -- a20 blue
  - e20 -- f20 blue
  - +t14 -- a14 red
  - a11 -- -t11 black
  - a16 -- -t16 black
  - a17 -- -t17 black
  - j17 -- -b17 black
  - j24 -- +b24 red
  - SC.1+ -- j10 yellow
  - SC.1- -- -b9 black
  - SC.2+ -- j20 blue
  - SC.2- -- -b21 black
```

</details>

- 5 V goes from V+ of the AD3 Supplies to the top + rail. Carry it to the bottom + rail at column 30 on the right end, and join the top and bottom − rails at the left end.
- The **ADXL335 board** is not inserted in the breadboard. Connect female-to-male jumper wires to its pin header (so that you can tilt and turn it. The wires are about 20 cm).
  Vin goes to the + rail and GND to the − rail. Insert 3Vo (orange) in column 8, Xout (yellow) in column 10 and Zout (blue) in column 20, and carry them to the lower block with short wires.
  Check the pin order against the printing on the board.
- **Threshold**: R1 (columns 8–12, lower) and R2 (column 12 and the − rail). Column 12 is at 1.81 V and goes to PIN 3 (1IN+, column 16) of the LM393 with a green wire.
- Insert the **LM393** across the gap with the notch to the left. PIN 1 (1OUT) is `f14` at the lower left and PIN 8 (VCC) is `e14` at the upper left. X (column 10) goes to PIN 2 (1IN−) with the yellow wire `h10 -- h15`.
  PIN 4 (GND, column 17 lower) goes to the − rail. The inputs of the unused second circuit (PIN 5 and 6 = columns 17 and 16 upper) go to the − rail. C2 is in columns 11–14 upper.
- **LED**: the cathode of D1 goes in column 14 of PIN 1 (`g14`) and the anode in column 19 (`g19`). The right end of R3 (columns 19–24) goes to the bottom + rail.
- Oscilloscope CH1 (1+) goes on X (`j10`) and CH2 (2+) on Z (`j20`).
- The current is 1 mA or less for the ADXL335 board (a rough guide including the regulator), 0.16 mA in the threshold divider, 1 mA or less for the LM393 and 3 mA for D1, about 5 mA in total.
  This fits within the AD3 Supplies and the range of the breadboard.

## Instrument settings

The instrument is the AD3. Set V+ of the Supplies to 5 V. On Scope, CH1 goes on X and CH2 on Z, horizontal 500 ms/div, vertical 200 mV/div for both,
with the vertical position at −8 divisions to put 1.65 V in the middle of the screen (1.3–2.0 V fits on the screen). Do not use a trigger (let it scroll in Scan mode). Hold the board in your hand and
**turn it once in 2 seconds about the Y axis, keeping the X axis horizontal** (stand the board up on the desk and turn it as if rolling it slowly).

The screen you should see (calculated values for turning at a steady speed, **assuming** a sensitivity of 0.33 V/g and 1.65 V at 0 g, not measured).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/scope/13-accelerometer.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Turned about Y, X and Z swing ±1 g, 90° apart
time: 500ms/div
trigger: ch1 rising 1.65V at -5div
ch1: {wave: sine 0.5Hz 0.33V offset 1.65V, range: 200mV/div, position: -8div}
ch2: {wave: sine 0.5Hz 0.33V offset 1.65V phase 90deg, range: 200mV/div, position: -8div}
measure: [vmax, vmin, freq, phase]
cursors: [500ms, 1500ms]
```

</details>

- X and Z both swing between 1.32 and 1.98 V, a quarter turn (90°) apart. When X is at its maximum, Z is at 1.65 V (0 g).
- **Measuring the sensitivity**: put the cursors on a peak (X1) and a trough (X2) of X, and divide the difference (= 2 g) by 2 to get the voltage per 1 g. In Fig. 3 it is 0.66 V ÷ 2 = 0.33 V/g.
- With the board lying flat on the desk, X is 1.65 V (0 g) and Z is 1.98 V (+1 g). Turn it upside down and Z becomes 1.32 V (−1 g).
- **Tilt alarm**: lay the board flat and raise the end of the X axis. D1 lights when it passes about 28° (X at 1.81 V). Tilting the other way does not light it (X goes down).
- A light tap by hand adds a hump of tens of ms, rounded by the 50 Hz bandwidth. Vibration outside the bandwidth does not show.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| M1 | 3-axis accelerometer board | Adafruit ADXL335 breakout (163. With a 3.3 V regulator and 0.1 µF filters, Vin up to 5 V) |
| U1 | Comparator | LM393 (one of its 2 circuits is used) |
| R1 | Resistor (1/4 W) | 9.1 kΩ |
| R2 | Resistor (1/4 W) | 11 kΩ |
| R3 | Resistor (1/4 W) | 1 kΩ |
| C2 | Multilayer ceramic capacitor | 0.1 µF (104) |
| D1 | LED (red) | V<sub>F</sub> ≈ 2.0 V |
| — | Power supply | 5 V (V+ of the AD3 Supplies, about 5 mA) |

## Values to check

The sensitivity and the 0 g voltage are assumptions (they vary from part to part). Replace them with the measured values.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| 3Vo | About 3.3 V | Output of the regulator on the board |
| X and Z, in the 0 g orientation | About 1.65 V | Half of 3Vo (ratiometric) |
| Z, lying flat face up / face down | About 1.98 V / about 1.32 V | +1 g / −1 g. Gravity serves as the calibration reference |
| Voltage per 1 g | About 0.33 V/g | (voltage at +1 g − voltage at −1 g) ÷ 2 |
| Phase difference of X and Z while turning | 90° | The axes give 1 g × sin(angle) and 1 g × cos(angle) |
| Threshold (PIN 3 of the LM393) | About 1.81 V | 3Vo × 11 ÷ 20.1. Moves in proportion to 3Vo |
| Tilt at which D1 lights | About 28° | sin⁻¹((1.81 − 1.65) ÷ 0.33) |
| Current of D1 | About 3 mA | (5 − 2.0) V ÷ 1 kΩ |

## Verification with LTspice

`sim/13-accelerometer.cir` solves the tilt alarm side. The X output of the ADXL335 board is replaced with a voltage source of "1.65 V + 0.33 V × sin(tilt)" (assumption),
and the tilt is increased slowly over time from 0° to 90°. The open-collector output of the LM393 is replaced with a voltage-controlled switch. The inside of the accelerometer (MEMS) is outside the scope of SPICE.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Threshold | About 1.81 V | 1.806 V | Agrees |
| Tilt at which D1 lights | About 28° | 28.2° | Agrees |
| Current of D1 | About 3 mA | 3.25 mA | Agrees |
| Current the divider draws from 3Vo | 0.16 mA | 0.164 mA | Agrees (no burden on the regulator on the board) |

</details>

## Sources

Original work. The board specifications (3.3 V regulator, Vin up to 5 V, 1.65 V at 0 g, 50 Hz bandwidth with 0.1 µF) are from Adafruit's
[`ADXL335 - 5V ready triple-axis accelerometer`](https://www.adafruit.com/product/163) and
[Adafruit Analog Accelerometer Breakouts](https://cdn-learn.adafruit.com/downloads/pdf/adafruit-analog-accelerometer-breakouts.pdf) (also how to use gravity as the calibration reference).
The common-mode range of the LM393 is from the Texas Instruments [LM393 datasheet](https://www.ti.com/lit/ds/symlink/lm393.pdf).

See also: [Accelerometer (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/加速度計)
