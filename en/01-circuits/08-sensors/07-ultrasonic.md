---
book: circuits
chapter: 8
id: 8-7
title: Ultrasonic (HC-SR04)
tier: 100
source: 自作
board: BB
era: 今
ja: a2da5a2fca24f58020eee09858d9b2d30ef64ec4
---

# 8-7 Ultrasonic (HC-SR04)

Measure the distance to an object with the HC-SR04, an ultrasonic module (ultrasound is sound above 20 kHz, which the human ear cannot hear).
The module sends out ultrasound and finds the distance from the time until the echo comes back.
Send a short pulse to TRIG and ultrasound goes out; ECHO is H from the moment of sending until the echo is received.
The length of the H time is proportional to the distance, so measuring the time gives the distance.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/circuit/07-ultrasonic.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Dividing ECHO of the HC-SR04 down for 3.3V logic
parts:
  M1:
    type: device
    at: 3,3
    label: HC-SR04
    pins: [VCC, TRIG, ECHO, GND]
    turn: mirror
  VCC: vcc 4.5,2 5V
  TRIG: port 7,2
  G1: ground 4.5,4
  R1: resistor 5.5,4 5.5,6 1k
  R2: resistor 5.5,6 5.5,8 1.5k
  ECHO: port 7,6
  G2: ground 5.5,8
wires:
  - 4.5,2 |- M1.VCC
  - 7,2 |- M1.TRIG
  - M1.GND -| 4.5,4
  - M1.ECHO -| 5.5,4
  - 5.5,6 -- 7,6
style:
  grid: on
  pitch: 1.2
```

</details>

- Send an H pulse of 10 µs or longer to TRIG and the module automatically sends out 8 cycles of
  40 kHz ultrasound
- ECHO goes H at 5 V, the same as VCC. If the microcontroller uses 3.3 V logic (such as the Pico 2),
  this can exceed the absolute maximum rating of its input (the limit beyond which it is damaged). So the voltage divider R1, R2 (seen in 1-2)
  brings it down to 3.0 V before it goes to the GPIO (the ECHO terminal on the right of Fig. 1). R2 / (R1 + R2) ×
  5 V = 1.5 kΩ / 2.5 kΩ × 5 V = 3.0 V
- From the time t that ECHO is H, the distance d is d [cm] ≈ t [µs] / 58.
  The sound makes a round trip, so going 1 cm and back takes 2 × 0.01 m ÷ 343 m/s ≈ 58 µs (speed of sound about 343 m/s)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/breadboard/07-ultrasonic.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 HC-SR04 and divider (W1 to TRIG, 1+ on divided ECHO)
board: half
parts:
  M1:
    type: device
    at: top
    label: HC-SR04 (ultrasonic module)
    pins: [VCC, TRIG, ECHO, GND]
  R1: resistor b10 b14 1k
  R2: resistor d14 d18 1.5k
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3 (Supplies, W1, Scope)
    pins: [V+, GND, W1, 1+, 1-]
wires:
  - AD.V+ -- +b1 red
  - AD.GND -- -b2 black
  - +b30 -- +t30 red
  - -b29 -- -t29 black
  - M1.VCC -- +t4 red
  - M1.GND -- -t22 black
  - M1.TRIG -- a6 green
  - M1.ECHO -- a10 yellow
  - AD.W1 -- c6 green
  - AD.1+ -- e14 blue
  - AD.1- -- -b17 black
  - b18 -- -t18 black
```

</details>

- The 5 V supply is V+ of the Supplies on the Analog Discovery 3 (AD3) (set it to 5 V in WaveForms and turn the output on). Connect V+ to the bottom + rail and GND to the bottom − rail, and carry them over to the top rails with the two wires at the right end. The HC-SR04 is not inserted in the breadboard: wire its VCC to the top + rail and its GND to the top − rail
- TRIG (green) goes to column 6. W1 of the AD3 (green) also goes into column 6 and sends pulses to TRIG. W1 can supply up to 30 mA, and the TRIG input needs only a very small current
- ECHO (yellow) goes to column 10. R1 (columns 10→14) and R2 (columns 14→18) are the divider, and column 14 corresponds to the ECHO terminal on the right of Fig. 1. The right end of R2 (column 18) goes to the − rail with a black wire. 1+ (blue) is inserted in column 14 to watch the divided ECHO. 1− goes to the − rail
- The HC-SR04 draws about 15 mA while working (a rough guide from the datasheet), and the divider draws 5 V ÷ 2.5 kΩ = 2 mA. The total fits within the book's guide for the AD3 Supplies on USB power (1 W for both rails, 200 mA at 5 V) and within the 500 mA of the breadboard

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| M1 | Ultrasonic distance sensor (HC-SR04) | Measuring range about 2–400 cm, ECHO at VCC (5 V) level |
| R1 | Resistor | 1 kΩ |
| R2 | Resistor | 1.5 kΩ |
| — | Power supply | 5 V (V+ of the Supplies on the AD3. About 15 mA for the module and 2 mA for the divider) |
| — | Instrument and TRIG signal source | W1 (TRIG) and Scope (1+ = divided ECHO, 1− = GND) of the Analog Discovery 3 |

## Instrument settings

The instruments are the Supplies (V+ = 5 V), W1 (the TRIG pulse) and Scope of the Analog Discovery 3. The H width of ECHO is a few ms and can be read only as a waveform in time, so watch it on the oscilloscope.
Set W1 to Pulse in Simple mode, Amplitude 2.5 V, Offset 2.5 V (0–5 V), width 10 µs or more, period 60 ms or more. Put 1+ of the Scope on the divided ECHO (column 14) and 1− on GND, and set Time base 1 ms/div, Range 1 V/div and the trigger to a rising edge of 1+ at 1.5 V.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/scope/07-ultrasonic.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 H width of divided ECHO (object at 100 cm)
time: 1ms/div
trigger: ch1 rising 1.5V at -2div
ch1: {wave: "= 3.0V * step(t) * step(5.83ms - t)", range: 1V/div, position: -3div}
measure: [vmax, vmin]
notes:
  - band 0 5.83ms: H width 5.83 ms
```

</details>

Fig. 3 is the ideal shape, drawn for a single echo from 100 cm. The H voltage is the divided 3.0 V, and the width is t = 2 × 1 m ÷ 343 m/s ≈ 5.83 ms (the 100 cm row of the table below).
Read the width of the shaded band and you have the distance (5.83 ms ÷ 58 µs/cm ≈ 100 cm). Change the distance and the width of the band changes in proportion.

## Values to check

The values in the table are calculated values. They are calculated as t = 2d / 343 with a speed of sound of 343 m/s (a rough guide at an air temperature of 20 °C),
and compared with the formula t / 58.

How to measure: send a pulse to TRIG from W1 of the Analog Discovery (Pulse, 5 V, width 10 µs or more, period 60 ms or more) or from a microcontroller,
watch the divided ECHO on the oscilloscope (1+ on ECHO, 1− on GND), and read the H time (Fig. 3).

| Distance | Time ECHO is H (calculated value) | Comparison with the formula t / 58 |
| --- | --- | --- |
| 10 cm | 583 µs | 10 × 58 = 580 µs (nearly the same) |
| 50 cm | 2.92 ms | 50 × 58 = 2900 µs (nearly the same) |
| 100 cm | 5.83 ms | 100 × 58 = 5800 µs (nearly the same) |
| 400 cm (rough guide to the upper limit of measurement) | 23.3 ms | Around here the echo can be too weak to measure |

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Divided ECHO voltage (when H) | 3.0 V (= 5 V × 1.5k / 2.5k) | Within the absolute maximum rating of 3.3 V logic |
| With a TRIG pulse width of 5 µs | May not work | It does not meet the 10 µs minimum in the datasheet |
| Pointed in a direction with nothing in it | ECHO does not stay H forever: it returns to L after a fixed time (depends on the module; about 38 ms as a rough guide) | The module has a mechanism that gives up waiting (a timeout) |

## Verification with LTspice

The inside of the HC-SR04 (sending and receiving ultrasound) is outside the scope of SPICE, so `sim/07-ultrasonic.cir` solves only the divider on ECHO. The H time is the arithmetic t = 2d / 343 m/s.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice (arithmetic) | Verdict |
| --- | --- | --- | --- |
| Divided ECHO (when H) | 3.0 V | 3.00 V | Agrees |
| H time at 10 cm | 583 µs | 583 µs | Agrees |
| 50 cm | 2.92 ms | 2.92 ms | Agrees |
| 100 cm | 5.83 ms | 5.83 ms | Agrees |
| 400 cm | 23.3 ms | 23.3 ms | Agrees |

</details>

## Sources

Original work.

See also: [HC-SR04 datasheet](https://cdn.sparkfun.com/datasheets/Sensors/Proximity/HCSR04.pdf), [Ultrasonic transducer (Wikipedia)](https://en.wikipedia.org/wiki/Ultrasonic_transducer)
