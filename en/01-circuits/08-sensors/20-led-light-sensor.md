---
book: circuits
chapter: 8
id: 8-20
title: An LED as a Light Receiver
tier: 200
source: Lessons in Electric Circuits Vol. VI ch.5 (Pulsed-light sensor)
board: BB
era: 古
ja: 5ac637b25865278adae30b3f28ea64bc58a284c8
---

# 8-20 An LED as a Light Receiver

An LED (light-emitting diode) is a PN junction that lights when current flows through it. Conversely, **it gives a small current when light falls on it** (the same action as the photodiode of 8-19).
This property has long been known, and Forrest M. Mims III used LEDs as "light receivers sensitive only to a particular color" in instruments that measure sunlight.

An LED used as a light receiver differs from a photodiode in two ways.

1. **It selects color**: an LED is sensitive only to light of the color it emits or of a shorter wavelength (closer to blue). A red LED is sensitive to red light and to green and blue light,
   but a green LED is hardly sensitive to red light. It can receive colors separately without a color filter
2. **Its current is small**: the receiving area is small, and the photocurrent is often 1 µA or less. That is hard to use as it is, so a transistor multiplies it

In this exercise, the form of the "Pulsed-light sensor" of Lessons in Electric Circuits (an LED connected between the base and the emitter of a transistor) is redrawn
for 5 V, a 2SC1815 and the Analog Discovery 3 (AD3). A receiving red LED receives the light of a red LED blinked by W1, and you watch on the oscilloscope
the current, multiplied by the current gain (h<sub>FE</sub>) of the 2SC1815, as a change in the collector voltage.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/circuit/20-led-light-sensor.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Photocurrent of the receiving LED D1 into the base
parts:
  W1: square 2,5 2,7 l=$\mathrm{W1}$
  G0: ground 2,7
  M2: voltmeter 3,3 3,5 l=$\mathrm{CH2}$
  G5: ground 3,5
  R2: resistor 4,3 6,3 330
  D2: led 6,3 6,5 red
  G6: ground 6,5
  D1: led 9,6 9,8 red
  G1: ground 9,8
  Q1: npn 11,6
  G2: ground 11,8
  VCC: vcc 11,2 5V
  RC: resistor 11,2 11,4 10k
  M1: voltmeter 13,4 13,6 l=$\mathrm{CH1}$
  G3: ground 13,6
wires:
  - 2,5 -- 2,3 -- 3,3 -- 4,3
  - 9,6 -- Q1.B
  - Q1.E -- 11,8
  - 11,4 -- Q1.C
  - 11,4 -- 13,4
notes:
  - text 2,9.5 blue left: "Shine D2 (source) on D1 (receiver). D1 feeds the base, unlit"
style:
  grid: on
  pitch: 1.2
```

</details>

- **D1 (receiver)** has its anode on the base of Q1 and its cathode on GND (the same as the emitter). When light falls on it, D1 acts as a battery and gives a photocurrent I<sub>ph</sub>
  in the direction that makes the anode +, and this becomes the base current as it is. No current flows from the power supply into D1 (it is not lit)
- **Q1** multiplies the base current by h<sub>FE</sub> and passes it in the collector. If I<sub>ph</sub> is 0.5 µA, I<sub>C</sub> ≈ 125 µA at an h<sub>FE</sub> of 250,
  the voltage drop across RC (10 kΩ) is 1.25 V, and the collector (CH1) falls from 5 V to about 3.75 V (the 0.5 µA photocurrent is **assumed**)
- In the dark the base current is 0, Q1 is off, and the collector is at 5 V. The phototransistor of 8-5 builds this "receiving diode + transistor" into one chip
- **Drawbacks**: the output changes a lot with h<sub>FE</sub> (200–400 for the GR grade of the 2SC1815) and with temperature. To read the strength of light as a number, use the current-to-voltage converter of 8-19;
  to know only whether light has come, this form is enough. The response is also slow (the small base current charges the capacitances of D1 and Q1. The rise and fall take a few tens of µs)
- **D2 (light source)**: as in 8-19, a 0 to 4 V square wave from W1 blinks it through R2 (330 Ω) (about 6.4 mA while lit)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/breadboard/20-led-light-sensor.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Receiving LED D1 and 2SC1815 (bend D2 toward D1)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Supplies, W1, CH2)
    pins: [V+, GND, 2+, W1, 2-]
  Q1: transistor f15 f16 f17 2SC1815
  D1: led i17(A) i20(K) red vf=2.0V
  RC: resistor h16 h23 10k cap=above
  R2: resistor c22 c26 330
  D2: led b26(A) b28(K) red i=6.4mA vf=2.0V
  SC:
    type: device
    at: bottom
    label: Analog Discovery 3 (CH1)
    pins: [1+, 1-]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - -t1 -- -b1 black
  - +t30 -- +b30 red
  - j20 -- -b20 black
  - j15 -- -b15 black
  - j23 -- +b23 red
  - AD.W1 -- a22 yellow
  - b22 -- b20 yellow
  - AD.2+ -- a20 blue
  - AD.2- -- -t24 black
  - a28 -- -t28 black
  - SC.1+ -- j16 orange
  - SC.1- -- -b18 black
```

</details>

- 5 V goes from V+ of the AD3 Supplies to the top + rail. Carry it over to the bottom + rail at column 30 at the right end, and join the top and bottom − rails at the left end
- Insert **Q1 (2SC1815)** with its printed face toward you, in columns 15–17 in the order E, C, B. E (column 15) goes to the − rail
- Insert **D1 (receiver)** with its anode (the long pin) in column 17 of B (`i17`) and its cathode in column 20 (`i20`, column 20 goes to the − rail). It is inserted the same way as for lighting it, but it is not connected to the power supply
- **RC** runs from column 16 of C (`h16`) to column 23, and column 23 goes to the bottom + rail with a red wire. CH1 (1+, orange) is on column 16 of C (`j16`)
- **Light source**: W1 (yellow) goes to `a22`, and through R2 (columns 22–26) to D2 (anode `b26`, cathode `b28`, column 28 to the − rail). CH2 (2+) is on `a20`, extended from column 22 with a yellow wire.
  Leave the pins of D2 long and bend them so that its head faces the head (lens) of D1, about 5 mm apart. Putting the heads of the two LEDs in a short black tube (a straw or heat-shrink tubing) keeps out the room light
- The currents are 6.4 mA for D2 (from W1) and 1 mA or less for Q1 (5 V ÷ 10 kΩ = 0.5 mA at most). They are well within the range of the AD3 and of the breadboard

## Instrument settings

The instrument is the AD3. Set V+ of the Supplies to 5 V. Set W1 to a square wave, 1 kHz, amplitude 2 V, offset 2 V (0 to 4 V).
In Scope, put CH1 on the collector of Q1 (column 16) and CH2 on W1 (column 20), with 200 µs/div horizontally, 500 mV/div for CH1 and 2 V/div for CH2. Trigger on a rising edge of CH2 at 2 V.
CH1 swings near 5 V, so lower the position of CH1 (by −8 divisions) to bring the region around 5 V onto the screen.

The screen you should see (a calculated value **assuming** a photocurrent of 0.5 µA for D1 and an h<sub>FE</sub> of 250 for Q1, not measured).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/scope/20-led-light-sensor.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 D2 lit (CH2 high), collector (CH1) drops about 1.3 V
time: 200us/div
trigger: ch2 rising 2V at -4div
ch1: {wave: square 1kHz 0.635V offset 4.345V phase 180deg | rc 15us, range: 500mV/div, position: -8div}
ch2: {wave: square 1kHz 2V offset 2V, range: 2V/div, position: -3div}
measure: [vmax, vmin, freq]
cursors: [300us, 800us]
```

</details>

- While CH2 is high (D2 lit), CH1 falls from 4.98 V to about 3.7 V. CH1 becomes a square wave inverted from CH2
- The transitions are much more rounded than in 8-19 (about 2 µs) and take a few tens of µs. At 20 µs/div horizontally, you can see it fall along an exponential curve
- **Change the color**: swap D1 for a green LED, and the light of the red D2 hardly moves it (a green LED is not sensitive to red, whose wavelength is longer than its own color).
  Conversely, make D2 a green or blue LED, and the receiving red D1 does respond
- Under room light, the 100 Hz (eastern Japan) or 120 Hz (western Japan) flicker of fluorescent lamps or LED lighting may ride on CH1

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| D1 | LED (red, used as the receiver) | A 5 mm part with a clear lens. A part with a colored diffused lens is less sensitive |
| D2 | LED (red, light source) | A high-brightness 5 mm part |
| Q1 | NPN transistor | 2SC1815 (GR. h<sub>FE</sub> 200–400) |
| RC | Resistor (1/4 W) | 10 kΩ |
| R2 | Resistor (1/4 W) | 330 Ω |
| — | Power supply, signal | V+ of the AD3 Supplies (5 V), W1 (0 to 4 V, 1 kHz square wave) |
| — | LED for comparison | A green LED (swap receiver and light source to see the difference in color) |

## Values to check

The photocurrent and h<sub>FE</sub> are assumptions. The photocurrent of the receiving LED changes by more than a factor of ten with the type of LED and with the distance and direction to the light source.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Collector (CH1), D2 dark | About 5 V | The base current is 0 and Q1 is off |
| Collector (CH1), D2 lit | About 3.7 V (photocurrent 0.5 µA) | I<sub>C</sub> = h<sub>FE</sub> × I<sub>ph</sub> ≈ 125 µA flows through RC |
| Photocurrent worked back | (5 V − CH1) ÷ 10 kΩ ÷ h<sub>FE</sub> | Use the h<sub>FE</sub> measured with a multimeter |
| Voltage of the base (column 17), while lit | About 0.6 V | The EMF of D1 is clamped by the base-emitter junction of Q1 |
| Transition time (10–90 %) | A few tens of µs | The small base current charges the capacitances of D1 and Q1. An order of magnitude slower than 8-19 |
| D1 swapped for a green LED | Hardly moves | A green LED is not sensitive to red light (it selects color) |

## Verification with LTspice

`sim/20-led-light-sensor.cir` solves the receiving side of Fig. 1. D1 is "photocurrent + LED diode + 30 pF junction capacitance", and Q1 is the same substitute model of the 2SC1815 as in 2-21
(h<sub>FE</sub> 250). The photocurrent is **assumed** to be a 1 kHz square of 0.5 µA or 1.5 µA, two cases.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Collector, dark | About 5 V | 4.98 V | Agrees |
| Collector, photocurrent 0.5 µA | About 3.75 V | 3.71 V | Agrees (I<sub>C</sub> 129 µA) |
| Collector, photocurrent 1.5 µA | About 1.25 V (5 − 3 × 1.25) | 1.24 V | Agrees (I<sub>C</sub> 376 µA) |
| Base, while lit | About 0.6 V | 0.58–0.61 V | Agrees |
| Fall, rise (10–90 %) | A few tens of µs | 18–26 µs, 26–42 µs | Agrees (the smaller the photocurrent, the slower) |

</details>

The color selection (a green LED not being sensitive to red light) is a property of the LED material and cannot be checked with SPICE.

## Sources

The form of the circuit is from [the "Pulsed-light sensor" of Lessons in Electric Circuits Vol. VI (Experiments) ch.5](https://www.ibiblio.org/kuphaldt/electricCircuits/Exper/EXP_5.html)
(Tony R. Kuphaldt. An LED between the base and the emitter of an NPN, with headphones on the collector). In this exercise the power supply is changed to 5 V, the transistor to a 2SC1815
and the load to 10 kΩ, the light source is an LED blinked by W1 of the AD3, and the figures and text were redrawn.

See also: [LEDs as light sensors (Wikipedia)](https://en.wikipedia.org/wiki/LEDs_as_light_sensors), [Light-emitting diode (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/発光ダイオード)
