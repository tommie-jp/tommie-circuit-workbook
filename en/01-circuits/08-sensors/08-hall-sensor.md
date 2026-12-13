---
book: circuits
chapter: 8
id: 8-8
title: Hall Sensor (Magnet)
tier: 100
source: 自作
board: BB
ja: 71dac7c856bfdfed3ac9f2e5fc7d1514f307f71a
---

# 8-8 Hall Sensor (Magnet)

Build a circuit that turns on an LED when a magnet comes near.
A Hall element is a part that turns the strength of a magnetic field into a voltage. A **Hall switch IC** such as the A3144
adds an amplifier and a comparator to a Hall element, and is finished to the point where it switches ON/OFF inside when a magnet comes near.
So it needs no voltage divider like the CdS cell of 8-1. It is the magnetic version of the interrupted-light detection of 8-5.
It is used to detect the opening and closing of doors and the rotation of motors.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/circuit/08-hall-sensor.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 A magnet nearby turns the LED on
parts:
  VCC: vcc 2,3 5V
  U1:
    type: ic3
    model: A3144
    at: 4,4
    label: A3144
    pins: [VCC, GND, OUT]
  G1: ground 4,5
  VCC: vcc 5,2 5V
  R1: resistor 5,2 7,2 330
  D1: led 7,2 7,4
wires:
  - 2,3 |- U1.VCC
  - U1.GND -- 4,5
  - 7,4 -- U1.OUT
style:
  grid: on
  pitch: 1.2
```

</details>

- OUT of the A3144 is open collector and active low (it goes L when it detects).
  Open collector means an output that is the collector of the internal transistor itself, and is either pulled to GND or connected to nothing
  (high impedance). Bring the S pole of a magnet near the front face (the face with the part number printed on it) and
  the internal transistor turns ON and pulls OUT to GND. Without a magnet, OUT is left floating
- A floating OUT by itself does nothing, so the circuit makes a current path
  +5 V → R1 → D1 → OUT. Without a magnet, OUT is high impedance, no current
  flows, and the LED is dark. When a magnet comes near, OUT goes to GND, current flows through R1 and D1,
  and the LED lights
- The direction of the magnet matters. Many A3144 parts react only when the S pole faces the front face,
  and do not react to the N pole or to a magnet held parallel to the face

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/breadboard/08-hall-sensor.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Building the A3144 and LED
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Supplies)
    pins: [V+, GND]
  U1: ic3 b8(VCC) b9(GND) b10(OUT) A3144
  R1: resistor b13 b17 330
  D1: led e17(A) e10(K) red i=8.5mA vf=2.0V
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - +t8 -- a8 red
  - -t9 -- a9 black
  - +t13 -- a13 red
```

</details>

- The 5 V supply is V+ of the Supplies on the Analog Discovery 3 (AD3) (set it to 5 V in WaveForms and turn the output on). Connect V+ to the top + rail and GND to the top − rail. The bottom rails are not used
- U1 (A3144, UA = a 3-pin package smaller than TO-92), with the printed face (front) toward you, has VCC, GND, OUT from the left. Insert it in columns 8, 9, 10, and run short wires from VCC (column 8) to the + rail in red and from GND (column 9) to the − rail in black
- The left end of R1 (columns 13→17) (column 13) goes to the + rail with a red wire. The right end (column 17) is the anode of D1, and the cathode of D1 (column 10) is in the same column as OUT of U1, so it connects to OUT in Fig. 1. The magnet is outside the breadboard and is not drawn
- The current is about 8.5 mA while D1 is lit, and the supply current of the A3144 itself is a few mA (a rough guide from the datasheet). The total fits within the book's guide for the AD3 Supplies on USB power (1 W for both rails, 200 mA at 5 V) and within the 500 mA of the breadboard

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Hall switch IC (A3144, UA package) | Operate point (B<sub>op</sub>) rough guide 90–175 G, release point (B<sub>rp</sub>) rough guide −25 to +25 G |
| R1 | Resistor | 330 Ω |
| D1 | LED (red) | V<sub>F</sub> ≈ 2.0 V |
| — | Power supply | 5 V (V+ of the Supplies on the AD3. About 8.5 mA plus the supply current of the A3144) |
| — | Instrument | Supplies (V+ = 5 V) of the Analog Discovery 3. OUT is read with a multimeter |

## Instrument settings

The only instrument is the Supplies (V+ = 5 V) of the Analog Discovery 3, and the OUT voltage is read with a multimeter. This exercise has no oscilloscope figure — what you read is only two voltages of OUT as the magnet comes near (without the magnet and when ON), quantities that do not change with time, so multimeter readings are enough.

## Values to check

The values in the table are calculated values or typical values from the datasheet. The gauss (G) is a unit of magnetic flux density: 1 mT = 10 G.
Measure the OUT voltage between OUT and GND with the DC voltage range of the multimeter (without a magnet you see about 3 V through the LED).

| Distance to the magnet | Flux density at the surface (rough guide) | OUT of U1 | D1 |
| --- | --- | --- | --- |
| Far (flux density 30 G or less) | Below the operate point | High impedance | Dark |
| Near the operate point (90–175 G) | Switches ON here | GND (about 0.2 V or less, when saturated) | Starts to light |
| Close (flux density 300 G or more) | Well above the operate point | GND | Fully lit |
| Moved away after once turning ON | Does not return to OFF until it falls to the release point (lower than the operate point) | — | Hysteresis (seen in 4-8). A device that prevents rapid repeated ON/OFF near the operate point (chattering) |
| Current of D1 (when ON) | About 8.5 mA (= (5 − 2.0 − 0.2) / 330 Ω) | — | Calculated value |

## Verification with LTspice

The inside of the A3144 (the Hall element and the hysteresis) is outside the scope of SPICE, so `sim/08-hall-sensor.cir` replaces the open collector of OUT with "a 0.2 V voltage source (magnet present) / open (absent)" and solves only the LED side.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Current of D1 (when ON) | About 8.5 mA | 8.5 mA | Agrees |
| Current of D1 (when OFF) | 0 (dark) | 0 | Agrees |

</details>

The operate point and the release point (in gauss) are datasheet values and cannot be checked with SPICE.

## Sources

Original work.

See also: [Hall effect (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ホール効果), [Hall-effect sensor (Wikipedia)](https://en.wikipedia.org/wiki/Hall-effect_sensor)
