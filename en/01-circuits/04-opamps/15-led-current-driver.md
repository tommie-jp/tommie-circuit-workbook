---
book: circuits
chapter: 4
id: 4-15
title: Voltage to current (constant-current LED driver)
tier: 200
source: 自作
ja: 9252a9f24b7b33f9edc6558259e9a94a33a474c6
---

# 4-15 Voltage to current (constant-current LED driver)

In 1-1 a series resistor set the LED current. The current is (supply − V<sub>F</sub>) / R, so it changes when the LED color (V<sub>F</sub>) or the supply voltage changes.
**Let an op amp keep matching "the voltage across a resistor" to the input voltage**, and the current is set by I = V<sub>in</sub> / Rs alone,
independent of the V<sub>F</sub> of the LED and of the supply. This circuit turns a voltage into a current (V-I conversion). It is used for constant-current LED drivers,
sensor excitation, and the sending end of a 4-20 mA current loop.

In this exercise an LM358 and a 2SC1815 turn the triangle wave of W1 (0 V to 1 V) directly into the LED current (0 mA to 10 mA).
You check that the voltage across the current-sense resistor Rs has the same shape as W1, and that with two LEDs the voltage is not enough and the current tops out.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/circuit/15-led-current-driver.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 V-I converter (Rs voltage tracks input, I is Vin/Rs)
parts:
  VCC: vcc 10,1 5V
  W1: triangle 2,4 2,6 1 l=$\mathrm{W1}$
  GW: ground 2,6
  U1: opamp 5,4.4 +up
  Rb: resistor 7,4.4 9,4.4 1k
  Q1: npn 10,4.4 2SC1815
  D1: led 10,1 10,3 red
  Rs: resistor 10,6 10,8 100
  GRs: ground 10,8
  VE: port 12,6 out
wires:
  - 2,4 -- 4,4
  - 4,4 |- U1.+
  - U1.out -- 7,4.4
  - 9,4.4 -- Q1.B
  - 10,3 -- Q1.C
  - Q1.E -- 10,6
  - 10,6 -- 4,6
  - 4,6 |- U1.-
  - 10,6 -- 12,6
style:
  grid: on
  pitch: 1.2
spice:
  U1: vp=5 vn=0
```

</details>

- U1 runs on a 5 V single supply (V+ = 5 V, V− = GND). The LM358 can use both its input and its output down close to GND (4-11)
- The key point is that **the − input of U1 is taken from the emitter of Q1 (VE)**. U1 moves its output to match the − input to the + input (W1),
  and through the base of Q1 brings the emitter voltage to V<sub>in</sub>. A current of I = V<sub>in</sub> / Rs flows in Rs (100 Ω)
- The collector current of Q1 is almost the same as the emitter current (the base current is about 1/250 of it). The LED current is **V<sub>in</sub> / 100 Ω**.
  With W1 from 0 V to 1 V it is 0 mA to 10 mA. This is Q1 placed inside the feedback of the follower of 4-1, and the feedback also cancels the V<sub>BE</sub> of Q1 (about 0.7 V)
- When the V<sub>F</sub> of the LED changes, the collector-emitter voltage of Q1 changes and absorbs it. It can absorb it as long as
  **5 V − V<sub>F</sub> − V<sub>in</sub> − V<sub>CE(sat)</sub> (about 0.1 V) > 0**. With one red LED (V<sub>F</sub> about 2.0 V) there is about 1.9 V of margin at 10 mA
- Rb (1 kΩ) limits the current from the U1 output into the base. The output only rises to V<sub>in</sub> + V<sub>BE</sub> ≈ 1.75 V,
  inside the upper limit of the LM358 output (about 3.5 V)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/breadboard/15-led-current-driver.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (Rs and LED in the lower block)
board: half
parts:
  AD3:
    type: device
    at: top
    label: AD3 (Supplies 5V, W1, Scope)
    pins: [V+, GND, W1, 1+, 2+, 1-, 2-]
  U1: dip8 @ e10 LM358
  Rb: resistor b11 b17 1k
  Q1: transistor d15 d16 d17 2SC1815
  Rs: resistor j15 -b15 100 cap=left
  D1: led +b18 j18 red cap=right i=10mA vf=2.0V
wires:
  - AD3.V+ -- +t2 red
  - AD3.GND -- -t3 black
  - AD3.W1 -- a13 yellow
  - AD3.1+ -- a15 orange
  - AD3.2+ -- a16 green
  - AD3.1- -- -t26 black
  - AD3.2- -- -t27 black
  - +t1 -- +b1 red
  - -t4 -- -b4 black
  - a10 -- +t10 red
  - j13 -- -b13 black
  - c15 -- c12 orange
  - e15 -- f15 orange
  - e16 -- f16 green
  - h16 -- h18 green
  - g10 -- g11 white
  - j12 -- -b12 black
notes:
  - text below: Top and bottom, red rail +5V, blue rail GND (single supply)
```

</details>

- A 5 V single supply. V+ of the AD3 goes to the top red rail and GND to the top blue rail, and a red wire at column 1 and a black wire at column 4 bridge them to the bottom rails (as in 4-11).
  The current is at most 10 mA for the LED plus about 1 mA for the LM358, within the rough guide for the USB-powered Supplies (1 W for the two rails, 200 mA at 5 V)
- The LM358 sits in columns 10 to 13. **The amplifier on the upper-block side (pins 5–7) is used**. W1 (yellow) goes to the + input (pin 5, column 13), pin 8 (column 10) to +5 V by `a10 → +t10`, and pin 4 (column 13) to GND by `j13 → -b13`
- From the output (pin 7, column 11), Rb (row b, columns 11 to 17) goes to the base of Q1 (column 17). Q1 (2SC1815) sits with its printed face toward you: column 15 (E), column 16 (C), column 17 (B)
- **The emitter (column 15) returns to the − input (pin 6, column 12) by orange `c15 → c12`** (feedback). The emitter also goes down to the lower block by orange `e15 → f15`, and Rs (100 Ω) runs from column 15 to the bottom blue rail (GND)
- The collector (column 16) goes down to the lower block by green `e16 → f16`, and to column 18 by `h16 → h18`. D1 (red LED) goes from the bottom red rail (+5 V, anode) to column 18 (cathode)
- The amplifier on the lower-block side (pins 1–3) is not used, so its output and − input are joined by white `g10 → g11`, and its + input (column 12) goes to GND by `j12 → -b12`
- Scope 1+ (orange) goes to column 15 of the emitter (`a15`), and 2+ (green) to column 16 of the collector (`a16`). 1− and 2− go to the top blue rail (GND)

## Instrument settings

Use the Analog Discovery 3 (AD3) Scope as the oscilloscope. This exercise compares the shapes of 100 Hz triangle waves, far lower than 10 MHz.
W1 is a 100 Hz triangle wave from 0 V to 1 V. CH1 looks at the emitter (the voltage across Rs = current × 100 Ω) and CH2 at the collector.

| Setting | Value |
| --- | --- |
| Wavegen W1 | Triangle, 100 Hz, amplitude 0.5 V, offset 0.5 V (0 V to 1 V) |
| Scope CH1 (emitter, column 15) | DC, 200 mV/div. Put 0 V 2.5 divisions below the center |
| Scope CH2 (collector, column 16) | DC, 500 mV/div. Put 0 V four divisions below the center |
| Time | 2 ms/div (two periods of 100 Hz) |
| Trigger | CH1, rising edge, 0.5 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/scope/15-led-current-driver.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Rs (CH1) follows W1, collector (CH2) nearly flat
time: 2ms/div
trigger: ch1 rising 0.5V
ch1: {wave: triangle 100Hz 0.5V offset 0.5V, range: 200mV/div, position: -2.5div}
ch2: {wave: = 3.12V - 0.12 * ch1, range: 500mV/div, position: -4div}
cursors: [-2.5ms, 2.5ms]
measure: [vmax, vmin]
```

</details>

CH1 in Fig. 3 is a triangle wave from 0 V to 1 V (5 divisions), the same shape as W1. Rs is 100 Ω, so one division (200 mV) is 2 mA.
Cursor X1 (−2.5 ms) is on the trough (0 mA) and X2 (2.5 ms) on the peak (10 mA). CH2 (collector) is 5 V minus the V<sub>F</sub> of the LED:
about 3.0 V at 10 mA, and a little higher at smaller currents as V<sub>F</sub> drops (the slope in the figure is a rough guide from the LED model).
Even as the brightness of the LED changes, the shape of the current stays that of W1.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Op amp (one of two in the package; the other is not used) | LM358 |
| Q1 | NPN transistor | 2SC1815 (I<sub>C</sub> is at most 10 mA, within the 150 mA rating) |
| Rs | Resistor (current sense; I = V<sub>in</sub> / Rs) | 100 Ω (10 mW at 10 mA) |
| Rb | Resistor (limits the base current) | 1 kΩ |
| D1 | LED (red, 5 mm) | V<sub>F</sub> ≈ 2.0 V @ 10 mA |
| — | Signal source | 100 Hz triangle wave from 0 V to 1 V (the current command) |
| — | Power supply | 5 V (V+ of the AD3 Supplies) |
| — | Instrument | AD3 W1 (signal source), Scope 1+/2+ (emitter and collector), multimeter |

## Values to check

Measure with W1 as a triangle wave on the oscilloscope, and with W1 as DC (offset only) on the multimeter. The values in the table are calculated. I = V<sub>in</sub> / 100 Ω.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Emitter (voltage across Rs) | same as W1 (0 V to 1 V) | The feedback brings the emitter to V<sub>in</sub>. No V<sub>BE</sub> is left |
| LED current (W1 at DC 0.5 V) | 5.0 mA | 0.5 V / 100 Ω. Check it with the current range of the multimeter in series with the LED |
| U1 output (column 11, at 0.5 V) | about 1.2 V | V<sub>in</sub> + V<sub>BE</sub> + the drop across Rb. Only here is it off by V<sub>BE</sub> |
| Collector (at 10 mA) | about 3.0 V | 5 V − V<sub>F</sub>. Q1 takes the remaining 2 V or so |
| Current with the LED changed to green or blue | unchanged (the same at 10 mA) | The collector voltage absorbs the difference in V<sub>F</sub>. Even with blue (V<sub>F</sub> about 3 V) the margin is about 0.9 V |
| Two red LEDs in series | the current peak tops out at about 9.2 mA | Only 5 V − 2 × 2.0 V = 1 V is left, not enough for the 1 V across Rs plus V<sub>CE(sat)</sub>. The U1 output then sticks at its upper limit (about 3.5 V) |

A constant-current circuit has a "range of voltage it can deliver" (compliance voltage). A load beyond that range escapes from the side that sets the current.
With a 9 V supply, 10 mA flows even through two LEDs, but the power in Q1 (V<sub>CE</sub> × I) increases.

## Verification with LTspice

`sim/15-led-current-driver.cir` runs Fig. 1 as a transient analysis, with one LED and with two LEDs in series side by side. Q1 is the same substitute model of the 2SC1815 as in 2-3,
and D1 is a substitute model of a red LED (both are **assumptions**, not measurements). The op amp is a simple one-pole model (the output tops out at V+ − 1.5 V; an **assumption** modeled on the LM358).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Current peak (one LED, W1 = 1 V) | 10 mA | 9.99 mA | Match |
| Current at W1 = 0.5 V | 5.0 mA | 5.00 mA | Match |
| Emitter peak | 1 V | 0.999 V | Match |
| V<sub>F</sub> of the LED (10 mA) | about 2.0 V | 2.01 V | Match |
| Collector voltage (one LED) | about 3.0 V to 3.1 V | 2.99 V (10 mA) to 3.40 V (current almost 0) | Match (only at the moments when the current is almost 0 does V<sub>F</sub> drop and the voltage rise) |
| Current topping out with two red LEDs | about 9.2 mA | 9.18 mA (U1 output 3.5 V) | Match |

</details>

## Sources

Original work.

See also: [Current source (Wikipedia)](https://en.wikipedia.org/wiki/Current_source), [TI LM358 datasheet](https://www.ti.com/lit/ds/symlink/lm358.pdf)
