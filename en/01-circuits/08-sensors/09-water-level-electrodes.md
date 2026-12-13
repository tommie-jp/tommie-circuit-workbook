---
book: circuits
chapter: 8
id: 8-9
title: Water Level and Soil Moisture (Electrodes)
tier: 100
source: 自作
board: BB
era: 古
ja: b242a9c37795ad5b15fbbb28f52c4a1cf3023161
---

# 8-9 Water Level and Soil Moisture (Electrodes)

Build a circuit that turns on an LED when it is immersed in water (or when the soil becomes moist).
Insert two bare electrodes in water or soil, and the resistance between the electrodes gets smaller the more moisture there is
(because ions in tap water or soil carry current). With the same voltage-divider idea as the CdS cell of 8-1,
the resistance between the electrodes can be turned into a voltage. For a water level sensor, line up the electrodes at the height of the water surface;
for a soil moisture sensor, just insert them in the soil. The same circuit serves both.
Stainless steel wire or copper wire with the insulation stripped is fine for the electrodes.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/circuit/09-water-level-electrodes.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Lower electrode resistance turns the transistor ON
parts:
  VCC: vcc 2,3 5V
  RS: resistor-var 2,3 2,5
  R1: resistor 2,5 2,7 10k
  G1: ground 2,7
  Q1: npn 5,5 2SC1815
  VCC: vcc 3,2 5V
  R2: resistor 3,2 5,2 330
  D1: led 5,2 5,4
  G2: ground 5,6
wires:
  - 2,5 -- Q1.B
  - 5,4 -- Q1.C
  - Q1.E -- 5,6
style:
  grid: on
  pitch: 1.2
```

</details>

- RS is the resistance between the two electrodes (the water or the soil), drawn in Fig. 1 with the symbol of a variable resistor. The midpoint of its divider with R1 (fixed 10 kΩ)
  connects to the base of Q1. The lower the resistance between the electrodes (the more moisture), the closer the midpoint voltage comes to
  +5 V. When it exceeds V<sub>BE</sub> of Q1 (about 0.7 V), Q1 turns ON and
  D1 lights. Top and bottom are the reverse of the CdS cell of 8-1, but the idea is the same
- If DC flows through the electrodes all the time, electrolysis slowly dissolves them (electrolytic corrosion),
  or oxide forms on their surface and changes the resistance. This figure uses the DC method,
  chosen for simplicity, and many cheap water level sensor boards on the market use the same method, but
  it is not suited to use left on for a long time. Proper products avoid electrolytic corrosion by driving the electrodes with AC or
  pulses to bring the DC component close to zero (a 555 or a microcontroller sends a square wave of a few hundred Hz to the electrodes,
  and the result is rectified and read)
- The absolute value of the resistance varies greatly with the electrode spacing and the water quality (the amount of ions it contains),
  so it is a good idea to measure it and choose the value of R1 again to suit the electrodes

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/breadboard/09-water-level-electrodes.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Electrodes, divider, transistor and LED
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Supplies)
    pins: [V+, GND]
  ELEC:
    type: device
    at: top
    label: Electrodes (two, in water or soil)
    pins: [E1, E2]
  R1: resistor b6 b10 10k
  Q1: transistor h6(B) h7(C) h8(E) 2SC1815
  R2: resistor i12 i16 330
  D1: led g16(A) g7(K) red i=9mA vf=2.0V
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - +t30 -- +b30 red
  - -t29 -- -b29 black
  - ELEC.E2 -- +t20 red
  - ELEC.E1 -- a6 yellow
  - a10 -- -t10 black
  - e6 -- f6 green
  - j8 -- -b8 black
  - j12 -- +b12 red
```

</details>

- The 5 V supply is V+ of the Supplies on the Analog Discovery 3 (AD3) (set it to 5 V in WaveForms and turn the output on). Connect V+ to the top + rail and GND to the top − rail, and carry them over to the bottom rails with the two wires at the right end
- The electrodes are not inserted in the breadboard: connect one (E2, red wire) to the + rail and the other (E1, yellow wire) to column 6. Column 6 is the midpoint of the divider RS–R1, and the right end (column 10) of R1 (columns 6→10) goes down to the − rail with a black wire. The green wire carries column 6 to the base of Q1 (column 6) in the lower block
- Seen with its flat face toward you, Q1 (2SC1815) has E, C, B from the left. In Fig. 2 it is inserted with the round face toward the back, so it reads B (column 6), C (column 7), E (column 8) from the left: match the pin names in the figure against the real pins. The emitter (column 8) goes to the − rail with a black wire
- The left end of R2 (columns 12→16) (column 12) goes to the + rail with a red wire. The right end (column 16) is the anode of D1, and the cathode of D1 (column 7) is the collector of Q1. The longer pin of the LED is the anode (the column 16 side)
- The current is about 9 mA while D1 is lit, and the divider draws 5 V ÷ 12 kΩ ≈ 0.4 mA in tap water. The total fits within the book's guide for the AD3 Supplies on USB power (1 W for both rails, 200 mA at 5 V) and within the 500 mA of the breadboard. It is 5 V DC, so no dangerous voltage appears on the electrodes or in the water you touch (to avoid electrolytic corrosion, power it only during the experiment)

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| RS | Electrodes (two, inserted in water or soil) | The resistance varies greatly with moisture and water quality (rough guide in the table below) |
| R1 | Resistor | 10 kΩ |
| Q1 | NPN transistor | 2SC1815 |
| R2 | Resistor | 330 Ω |
| D1 | LED (red) | V<sub>F</sub> ≈ 2.0 V |
| — | Power supply | 5 V (V+ of the Supplies on the AD3. About 9 mA) |
| — | Instrument | Supplies (V+ = 5 V) of the Analog Discovery 3. The midpoint voltage is read with a multimeter |

## Instrument settings

The only instrument is the Supplies (V+ = 5 V) of the Analog Discovery 3, and the midpoint voltage of the divider is read with a multimeter. This exercise has no oscilloscope figure — what you read is only a DC voltage set by the resistance between the electrodes, a quantity that does not change with time, so multimeter readings are enough.

## Values to check

The values in the table are calculated values and rough guides. The resistance between the electrodes uses the typical rough guides of a few kΩ in tap water and a few MΩ in dry soil
(it varies greatly with the electrode spacing and area and with the water quality).
The midpoint voltage is 5 V × 10 kΩ / (R<sub>S</sub> + 10 kΩ), the value with Q1 not connected. When Q1 turns ON, it is held to about 0.7 V.
The resistance between the electrodes can be measured with the resistance range of the multimeter after removing them from the circuit (the electrodes corrode slowly even while you measure).

| State | Resistance between the electrodes (rough guide) | Midpoint voltage of the divider | Q1 and LED |
| --- | --- | --- | --- |
| Dry | About 1 MΩ or more | About 0.05 V or less | OFF (dark) |
| Moist soil | About 50 kΩ | About 0.8 V | Near the switching point |
| Immersed in tap water | About 2 kΩ | About 4.2 V | ON (lit) |
| Immersed in salt water (many ions) | A few hundred Ω or less | About 4.9 V | ON (fully lit) |

In this book, power it only during the experiment and turn the power off when you are done.
As long as it is not left on for a long time, the effect of electrolytic corrosion stays small even with DC drive.

## Verification with LTspice

`sim/09-water-level-electrodes.cir` solves Fig. 1 at DC with the electrode resistance R<sub>S</sub> stepped through 300 Ω / 2 kΩ / 50 kΩ / 1 MΩ. Q1 is a substitute model for the 2SC1815, and the LED is the same assumed model as in 1-1 (not measured).

<details><summary>Results table</summary>

| R<sub>S</sub> | Midpoint in the text (without Q1) | LTspice midpoint (with Q1) | LED current (LTspice) | Verdict |
| --- | --- | --- | --- | --- |
| 1 MΩ (dry) | About 0.05 V | 0.05 V | 0 | Agrees (OFF) |
| 50 kΩ (moist soil) | About 0.8 V | 0.68 V | 4.5 mA | Agrees (near the switching point) |
| 2 kΩ (tap water) | About 4.2 V | 0.78 V | 8.8 mA | Agrees (ON. Q1 holds it in the 0.7 V range) |
| 300 Ω (salt water) | About 4.9 V | 1.14 V | 8.8 mA | Agrees (ON. 14 mA flows into the base, and r<sub>bb′</sub> raises V<sub>BE</sub> to 1.1 V) |

</details>

"Without Q1" is the arithmetic 5 V × 10 kΩ / (R<sub>S</sub> + 10 kΩ). When the base current is large, as at 300 Ω, a real circuit puts a resistor in series with R<sub>S</sub> to limit the current.

## Sources

Original work.

See also: [Level sensor (Wikipedia)](https://en.wikipedia.org/wiki/Level_sensor)
