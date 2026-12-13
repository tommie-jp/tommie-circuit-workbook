---
book: circuits
chapter: 8
id: 8-6
title: Motion Sensing (PIR Module)
tier: 100
source: 自作
board: BB
era: 今
ja: e55744fd1a59c568420ab7afbfc4599a4bcd36aa
---

# 8-6 Motion Sensing (PIR Module)

Build a motion sensor that turns on an LED when a person comes near, using a ready-made module.
A PIR (pyroelectric infrared) sensor detects changes in the infrared radiation (heat) given off by the human body.
It is a hard part to adjust for sensitivity when you build the circuit yourself, but a module such as the HC-SR501
is ready to use once you connect its three wires, VCC, GND and OUT. Unlike the interrupted-light detection of 8-5,
it reacts only to the change in heat when a person or an animal moves (it does not react to a person who stays still).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/circuit/06-pir.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 A PIR module turns on the indicator
parts:
  M1:
    type: device
    model: HC-SR501
    at: 3,3
    label: HC-SR501
    pins: [VCC, OUT, GND]
    turn: mirror
  VCC: vcc 5,2 5V
  G1: ground 5,5
  R1: resistor 7,4 7,6 150
  D1: led 7,6 7,8 red
  G2: ground 7,8
wires:
  - 5,2 |- M1.VCC
  - M1.GND -| 5,5
  - M1.OUT -| 7,4
style:
  grid: on
  pitch: 1.2
```

</details>

- The typical specification of M1 (HC-SR501) is that OUT gives 3.3 V for H whatever the supply voltage
  (datasheet value). Even with a 5 V supply, OUT rises only to 3.3 V.
  A red LED can still be lit directly through the series resistor R1
- OUT is H while the module detects and L while it does not. On many modules a jumper on the board selects
  either "keep H extended while motion continues (retrigger)" or "H for a fixed time after one detection"
- Two trimmer potentiometers on the board (trimmers, seen in 5-6) adjust the sensitivity and the hold time (about 5 s to 200 s).
  They are self-contained in the module, so Fig. 1 does not draw them
- OUT can also go directly to a GPIO of a microcontroller (Chapter 11). This figure uses an LED
  indicator instead

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/breadboard/06-pir.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 PIR module and LED (1+ watches OUT)
board: half
parts:
  M1:
    type: device
    model: HC-SR501
    at: top
    label: HC-SR501 (PIR module)
    pins: [VCC, OUT, GND]
  R1: resistor c10 c14 150
  D1: led e14(A) e18(K) red i=8.7mA vf=2.0V
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3 (Supplies and Scope)
    pins: [V+, GND, 1+, 1-]
wires:
  - AD.V+ -- +b1 red
  - AD.GND -- -b2 black
  - +b30 -- +t30 red
  - -b29 -- -t29 black
  - M1.VCC -- +t5 red
  - M1.GND -- -t13 black
  - M1.OUT -- a10 yellow
  - AD.1+ -- d10 blue
  - AD.1- -- -b12 black
  - b18 -- -t18 black
```

</details>

- The 5 V supply is V+ of the Supplies on the Analog Discovery 3 (AD3) (set it to 5 V in WaveForms and turn the output on). Connect V+ to the bottom + rail and GND to the bottom − rail, and carry them over to the top rails with the two wires at the right end. The HC-SR501 is not inserted in the breadboard: wire its VCC to the top + rail and its GND to the top − rail
- OUT (yellow) goes to column 10. R1 in column 10 (columns 10→14) continues to the anode of D1 (column 14), and the cathode of D1 (column 18) goes down to the − rail with a black wire. 1+ (blue) is also inserted in column 10 to watch OUT. 1− goes to the − rail
- The current is about 8.7 mA while the LED is lit, and the module itself draws a few tens of µA (a rough guide from the datasheet). The total fits within the book's guide for the AD3 Supplies on USB power (1 W for both rails, 200 mA at 5 V) and within the 500 mA of the breadboard

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| M1 | Motion sensor module (HC-SR501) | Detection range about 7 m, detection angle about 120°, H of OUT is 3.3 V |
| R1 | Resistor | 150 Ω |
| D1 | LED (red) | V<sub>F</sub> ≈ 2.0 V |
| — | Power supply | 5 V (V+ of the Supplies on the AD3. About 9 mA for the module and the LED) |
| — | Instrument | Supplies (V+ = 5 V) and Scope (1+ = OUT, 1− = GND) of the Analog Discovery 3 |

## Instrument settings

The instruments are the Supplies (V+ = 5 V) and Scope of the Analog Discovery 3. The time OUT stays H is a change on the scale of seconds, so a multimeter reading alone cannot measure it: watch it on an oscilloscope, which has a time axis.
Put 1+ of the Scope on OUT (column 10) and 1− on GND, set Time base to 1 s/div, Range to 1 V/div and the trigger to a rising edge of 1+ at 1.65 V (Single), and wave your hand in front of the sensor. Turn the hold-time trimmer on the board to the shortest setting (about 5 s) beforehand.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/scope/06-pir.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 OUT stays H after detecting (shortest hold time)
time: 1s/div
trigger: ch1 rising 1.65V at -2div
ch1: {wave: "= 3.3V * step(t) * step(5s - t)", range: 1V/div, position: -3div}
measure: [vmax, vmin]
notes:
  - band 0 5s: hold time about 5 s
```

</details>

Fig. 3 is the ideal shape, drawn for a single detection with the hold time set to the shortest (about 5 s, the lower end of the board's adjustment range; a rough guide from the datasheet). At the moment of detection (t = 0) OUT rises from 0 V to 3.3 V, and 5 s later it returns to 0 V.
On real hardware, the width of H changes with the position of the hold-time trimmer and the retrigger setting, and the rising edge comes at the moment you wave your hand. The width of the shaded band (0 to 5 s) is the hold time.

## Values to check

The values in the table are calculated values. Measure the OUT voltage between OUT and GND with the DC voltage range of the multimeter.
Wave your hand in front of the sensor and it detects; move away and stay still, and OUT returns to L after the hold time. Read the hold time on the Scope (Fig. 3).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| OUT while not detecting | About 0 V | D1 is dark |
| OUT while detecting | About 3.3 V | (3.3 − 2.0) / 150 Ω ≈ 8.7 mA flows in R1, and D1 lights |
| Time OUT stays H after a detection | About 5–200 s (depends on the trimmer on the board) | The adjustment range of the hold time |
| Right after power-on | OUT is unstable for a few tens of seconds (initialization time) | The start-up time until the sensor gets used to the surrounding heat. A standard caution written in the datasheet |

## Verification with LTspice

The inside of the PIR module is outside the scope of SPICE, so `sim/06-pir.cir` replaces OUT with a 3.3 V voltage source and solves only the R1 and LED side. The LED is the same assumed model as in 1-1 (not measured).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Current in R1 (while detecting) | About 8.7 mA | 8.65 mA | Agrees |
| Across the LED | About 2.0 V | 2.00 V | Agrees |

</details>

The hold time (5–200 s) and the initialization time are set inside the module and are outside the scope of SPICE (the values are only taken from the datasheet).

## Sources

Original work.

See also: [Motion sensor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/人感センサー), [Passive infrared sensor (Wikipedia)](https://en.wikipedia.org/wiki/Passive_infrared_sensor)
