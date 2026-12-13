---
book: circuits
chapter: 8
id: 8-18
title: A Solar Cell as a Light Sensor
tier: 200
source: 自作
board: BB
ja: d971ad0d4373e08d281d8f1e874351dfce1f7f50
---

# 8-18 A Solar Cell as a Light Sensor

A solar cell is several large-area photodiodes connected in series (the same PN junction as the BPW34 of 8-19).
Its proper use is as a power source, but it also works as a sensor that measures the strength of light. The solar garden light (12-10) uses the voltage of the solar cell
to tell day from night, and lights its LED only at night.

To read the strength of light from a solar cell, **which quantity you read** matters.

- **Short-circuit current** (the current when the terminals are connected through a low-resistance load): **proportional** to the strength of light. Five times the light gives five times the current
- **Open-circuit voltage** (the voltage with nothing connected): rises only with the **logarithm** of the strength of light. Five times the light raises it by only about 20 %,
  and when it gets dark it is slow to return to 0 V (the charge stored in the junction capacitance escapes only through the small current of the diode)

In this exercise, a small solar cell with 100 Ω in parallel reads the short-circuit current as a voltage, and is compared under the light of a white LED blinked by W1 of the Analog Discovery 3 (AD3).
You also remove the 100 Ω and read the open-circuit voltage to check that it is not proportional and that it is slow.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/circuit/18-solar-cell-sensor.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 100 Ω across PV1 reads the short-circuit current
parts:
  W1: square 2,5 2,7 l=$\mathrm{W1}$
  G0: ground 2,7
  M2: voltmeter 3,3 3,5 l=$\mathrm{CH2}$
  G5: ground 3,5
  R2: resistor 4,3 6,3 220
  D2: led 6,3 6,5 white
  G6: ground 6,5
  PV1: solar 9,3 9,5 l=$\mathrm{PV1}$
  G1: ground 9,5
  R1: resistor 11,3 11,5 100
  G2: ground 11,5
  M1: voltmeter 14,3 14,5 l=$\mathrm{CH1}$
  G3: ground 14,5
wires:
  - 2,5 -- 2,3 -- 3,3 -- 4,3
  - 9,3 -- 11,3 -- 14,3
notes:
  - text 2,8.5 blue left: "Shine D2 (light source) on PV1 (aim it from about 1 cm)"
  - text 2,9.5 blue left: "Remove R1 to read the open-circuit voltage"
style:
  grid: on
  pitch: 1.2
```

</details>

- **PV1** is a small solar cell (4 cells in series. A rough guide is about 2 V open-circuit and a few tens of mA short-circuit in clear sunshine). The + side goes to the CH1 point and the − side to GND
- With **R1 (100 Ω)** in parallel, the voltage across the solar cell is a small I × 100 Ω (50 mV at 0.5 mA), and none of the 4 junctions reaches 0.1 V.
  Almost no current flows in the junction diodes, and the photocurrent flows straight through R1. **The voltage of CH1 is proportional to the strength of light**
- **With R1 removed**, the solar cell faces only the 1 MΩ of the AD3. Almost all the photocurrent flows into the junction diodes, and the voltage becomes
  the open-circuit voltage (the logarithm of the strength of light)
- **Speed of response**: a solar cell has a large junction area and a large capacitance (**assumed** to be a few tens of nF for 4 cells). With R1 in parallel, the time constant is a fast 100 Ω × 50 nF = 5 µs,
  but with R1 removed, when it gets dark the charge of the capacitance escapes only through the 1 MΩ and the small current of the diode, and it lags by milliseconds to seconds
- **Light source**: a 0 to 5 V square wave from W1 blinks the white LED D2 through R2 (220 Ω). The current while lit is (5 − 3.0) V ÷ 220 Ω ≈ 9 mA,
  within the current W1 can supply (about 10 mA)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/breadboard/18-solar-cell-sensor.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Solar cell and 100 Ω (bend D2 toward the solar cell)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (W1, CH2)
    pins: [GND, 2+, W1, 2-]
  R2: resistor c22 c26 220
  D2: led b26(A) b28(K) white i=9mA vf=3.0V
  PV1: solar g14 g8
  R1: resistor i14 -b14 100
  SC:
    type: device
    at: bottom
    label: Analog Discovery 3 (CH1)
    pins: [1+, 1-]
wires:
  - AD.GND -- -t2 black
  - -t1 -- -b1 black
  - j8 -- -b8 black
  - AD.W1 -- a22 yellow
  - b22 -- b20 yellow
  - AD.2+ -- a20 blue
  - AD.2- -- -t24 black
  - a28 -- -t28 black
  - h14 -- h17 orange
  - SC.1+ -- j17 orange
  - SC.1- -- -b16 black
```

</details>

- This exercise uses no power supply (the solar cell is the source). Connect GND of the AD3 to the top − rail, and join the top and bottom − rails at the left end
- **PV1**: insert the wires of the solar cell, the − side into `g8` (column 8 goes to the − rail) and the + side into `g14`. For a part without wires, solder lead wires to its terminals before inserting them.
  Place the solar cell itself beside the breadboard with its receiving face up
- **R1**: insert it between column 14 and the bottom − rail. To read the open-circuit voltage, pull out only R1
- **Light source**: W1 (yellow) goes to `a22`, and through R2 (columns 22–26) to D2 (white, anode `b26`, cathode `b28`, column 28 to the − rail). CH2 (2+) is on `a20`, extended from column 22 with a yellow wire.
  Leave the pins of D2 long and bend them so that it points at the middle of the receiving face of the solar cell from 1 cm above. At first, cover the solar cell and D2 with a box or your hand to keep out the room light
- Oscilloscope CH1 (1+, orange) is on column 17 (`j17`), extended from column 14 with an orange wire
- The only current is the 9 mA of D2 (from W1). The current from the solar cell is 1 mA or less (room light and the LED)

## Instrument settings

The instrument is the AD3. Set W1 to a square wave, 100 Hz, amplitude 2.5 V, offset 2.5 V (0 to 5 V). In Scope, put CH1 on the solar cell (column 14) and CH2 on W1 (column 20),
with 2 ms/div horizontally, 10 mV/div for CH1 and 2 V/div for CH2. Trigger on a rising edge of CH2 at 2.5 V. Read Maximum and Minimum of CH1 in Measurements.

The screen you should see (with R1 inserted. A calculated value **assuming** that the light of D2 makes a photocurrent of 0.5 mA, not measured).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/scope/18-solar-cell-sensor.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 With R1 (100 Ω), the blinking is a 50 mV square wave
time: 2ms/div
trigger: ch2 rising 2.5V at -4div
ch1: {wave: square 100Hz 25mV offset 25mV, range: 10mV/div, position: -3div}
ch2: {wave: square 100Hz 2.5V offset 2.5V, range: 2V/div, position: 0div}
measure: [vmax, vmin, freq]
cursors: [1ms, 6ms]
```

</details>

- CH1 is a 100 Hz square wave like CH2, with a height of 50 mV (= 0.5 mA × 100 Ω). The height divided by 100 Ω is the short-circuit current from the light of D2
- Casting a shadow with your hand lowers the height, in proportion to the depth of the shadow. Letting in the room light lifts the whole square wave (the short-circuit current from the room light)
- **With R1 removed**, CH1 (set the vertical to 500 mV/div) rises to over 1 V and does not return to 0 V even when D2 goes out. Comparing photocurrents of 0.1 mA and 0.5 mA,
  with R1 they give 10 mV and 50 mV (5 times), but without R1 only about 1.07 V and 1.32 V (20 % more) (the LTspice table below)
- With R1 the rise takes about 5 µs, and at 2 ms/div the corners look sharp. Without R1, it takes 0.2–0.6 ms to rise after the LED lights

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| PV1 | Small solar cell (polycrystalline or monocrystalline) | A part with 4 cells in series (rough guide: about 2 V open-circuit, a few tens of mA short-circuit in clear sunshine). Check the rating of the part |
| R1 | Resistor (1/4 W) | 100 Ω (lower it to 10 Ω outdoors in clear sunshine; note below) |
| R2 | Resistor (1/4 W) | 220 Ω |
| D2 | LED (white, light source) | V<sub>F</sub> ≈ 3.0 V. A high-brightness 5 mm part |
| — | Signal | W1 of the AD3 (0 to 5 V, 100 Hz square wave, about 9 mA while lit) |

How to choose R1: keep the voltage across it from exceeding 0.1 V per cell (0.4 V for 4 cells). For a part with a 40 mA short-circuit current in clear sunshine,
0.4 V ÷ 40 mA = 10 Ω. The power in R1 is then 40 mA × 0.4 V = 16 mW, within half of 1/4 W (125 mW).

## Values to check

The photocurrent is an assumption (it varies a lot with the distance and direction between D2 and the solar cell, and with the size of the solar cell).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| CH1, with R1, D2 lit (photocurrent 0.5 mA) | About 50 mV | Short-circuit current × 100 Ω. Proportional to the strength of light |
| CH1, with R1, photocurrent 0.1 mA | About 10 mV | 1/5 of the light gives 1/5 of the voltage |
| CH1, with R1, D2 dark | About 0 V (lifted only by the room light) | No light, no short-circuit current |
| CH1, without R1, photocurrent 0.5 mA / 0.1 mA | About 1.32 V / about 1.07 V | The open-circuit voltage is the logarithm of the light. Five times rises only 20 % |
| CH1, without R1, 5 ms after D2 goes out | About 0.48 V (does not return to 0 V) | The charge of the junction capacitance is slow to escape |
| Rise, with R1 | About 11 µs (10–90 %) | 2.2 × 100 Ω × 50 nF |

## Verification with LTspice

`sim/18-solar-cell-sensor.cir` solves the solar-cell side of Fig. 1. The solar cell is an equivalent circuit of "photocurrent + diode + 50 nF junction capacitance",
with the diode chosen so that one cell gives "0.5 V open-circuit at 40 mA short-circuit" (4 cells in series; all assumed). R1 (100 Ω and 1 MΩ) and the photocurrent (0.1 mA and 0.5 mA) are swept with `.step`.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| With R1, 0.5 mA | About 50 mV | 50.0 mV | Agrees |
| With R1, 0.1 mA | About 10 mV | 10.0 mV | Agrees |
| Without R1, 0.5 mA | About 1.32 V | 1.322 V | Agrees |
| Without R1, 0.1 mA | About 1.07 V | 1.071 V | Agrees (1.23 times for 5 times the light) |
| Without R1, 5 ms after going out | Does not return to 0 V | 0.48 V | Agrees |
| Rise (10–90 %), with R1 | About 11 µs | 11.2 µs | Agrees |
| Rise (10–90 %), without R1 | 0.2–0.6 ms | 0.16 ms (0.5 mA), 0.60 ms (0.1 mA) | Agrees |

</details>

The values inside the solar cell (diode coefficients, capacitance) are assumptions and differ a lot between parts. The open-circuit voltage figures change from part to part,
but the tendency "the short-circuit current is proportional, the open-circuit voltage is logarithmic and slow" does not.

## Sources

Original work.

See also: [Solar cell (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/太陽電池), [Photodiode (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/フォトダイオード)
