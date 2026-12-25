---
book: circuits
chapter: 4
id: 4-18
title: Window comparator
tier: 200
source: 自作
ja: 5a43cfc1c148e3a02ba7763c8bf59321c3aed949
---

# 4-18 Window comparator

The comparator of 4-17 says only one of two things: "above or below the threshold". To know **"inside or outside a set range (window)"**,
as for a battery voltage or a temperature, use two comparators. One checks whether the input is above the lower threshold V<sub>L</sub>,
the other whether it is below the upper threshold V<sub>H</sub>, and **the output is High only when both hold**.
The LM393 output is open collector, so tying the two outputs directly together gives "Low if either is Low" (wired AND) (4-17).

In this exercise you make a window with V<sub>L</sub> = 1.25 V and V<sub>H</sub> = 2.5 V, and check that the output is High only while the W1 triangle wave (0.5 V to 3.0 V) is inside the window,
and that it goes Low and the LED lights when the wave leaves the window.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/circuit/18-window-comparator.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Window comparator, U1B off below VH, U1A off above VL
parts:
  VCC: vcc 2,1 5V
  R1: resistor 2,1 2,3 20k
  R2: resistor 2,3 2,7.8 10k
  R3: resistor 2,7.8 2,10 10k
  GR3: ground 2,10
  W1: triangle 5,4.6 5,6.6 1.25 l=$\mathrm{W1}$
  GW: ground 5,6.6
  U1B: opamp 10,3.38 +up LM393
  U1A: opamp 10,7.38 +up LM393
  Rpu: resistor 14,1 14,5.4 10k
  D1: led 16,1 16,3 red
  R4: resistor 16,3 16,5.4 1k
  OUT: port 18,5.4 out
wires:
  - 2,1 -- 14,1 -- 16,1
  - 2,3 -| U1B.+
  - 2,7.8 -| U1A.-
  - 5,4.6 -- 7,4.6
  - 7,4.6 |- U1B.-
  - 7,4.6 |- U1A.+
  - U1B.out -- 12,3.38
  - U1A.out -- 12,7.38
  - 12,3.38 -- 12,5.4 -- 12,7.38
  - 12,5.4 -- 14,5.4 -- 16,5.4 -- 18,5.4
notes:
  - text 3,2.7 blue: VH
  - text 3,7.5 blue: VL
style:
  grid: on
  pitch: 1.2
spice:
  U1B: vp=5 vn=0
  U1A: vp=5 vn=0
```

</details>

- U1A and U1B are the two comparators in one LM393 (drawn with the same triangle as an op amp). The supply is a single 5 V supply (as in 4-17)
- **The thresholds come from the three resistors on the left.** It is a voltage divider 5 V − R1 (20 kΩ) − R2 (10 kΩ) − R3 (10 kΩ) − GND:
  V<sub>H</sub> = 5 × 20/40 = **2.5 V** and V<sub>L</sub> = 5 × 10/40 = **1.25 V**. Both are taken from one divider, so the window width is also proportional to the supply
- **U1B** has V<sub>H</sub> on its + input and W1 on its − input. When W1 is below 2.5 V its output transistor is off (lets go); when above, it pulls Low
- **U1A** has W1 on its + input and V<sub>L</sub> on its − input. When W1 is above 1.25 V it lets go; when below, it pulls Low
- The two outputs are tied together and go to 5 V through Rpu (10 kΩ). **The output is High only when both let go (1.25 V < W1 < 2.5 V)**, and Low when either pulls
- D1 (red LED) and R4 (1 kΩ) go from 5 V to the output. When the output is Low (outside the window), (5 − 2.0 − 0.1) / 1 kΩ ≈ 3 mA flows and the LED lights. Inside the window the voltage across them disappears and it goes out
- The top of W1 is 3.0 V to keep it inside the range where the LM393 input works correctly (up to 5 V − 1.5 V = 3.5 V)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/breadboard/18-window-comparator.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (the two outputs join in column 11)
board: half
parts:
  AD3:
    type: device
    at: top
    label: AD3 (Supplies 5V, W1, Scope)
    pins: [V+, GND, 2+, W1, 1+, 1-, 2-]
  U1: dip8 @ e14 LM393
  R1: resistor b22 b27 20k cap=right
  R2: resistor c22 c25 10k
  R3: resistor a25 -t25 10k
  Rpu: resistor c11 c7 10k cap=above
  R4: resistor d11 d5 1k
  D1: led +t4 a4 red i=3mA vf=2.0V
wires:
  - AD3.V+ -- +t2 red
  - AD3.GND -- -t3 black
  - AD3.2+ -- a15 green
  - AD3.W1 -- a16 yellow
  - AD3.1+ -- a19 yellow
  - AD3.1- -- -t29 black
  - AD3.2- -- -t30 black
  - a14 -- +t14 red
  - -t1 -- -b1 black
  - j17 -- -b17 black
  - a27 -- +t27 red
  - a7 -- +t7 red
  - b4 -- b5 white
  - d17 -- d22 orange
  - c16 -- c19 yellow
  - e19 -- f19 yellow
  - g19 -- g16 yellow
  - e25 -- f25 blue
  - h25 -- h15 blue
  - g14 -- g11 green
  - f11 -- e11 green
  - b11 -- b15 green
notes:
  - text below: Top red rail +5V, blue rails GND (top and bottom)
```

</details>

- A single 5 V supply. AD3 V+ goes to the top red rail and GND to the top blue rail. The bottom blue rail gets GND through a black wire in column 1. The current is the 3 mA of the LED plus a few mA, within the rough guide for the USB-powered Supplies (1 W for the two rails, 200 mA at 5 V)
- The LM393 spans columns 14 to 17. **The circuit on the lower-block side (pin 1–3) is U1A and the upper-block side (pin 5–7) is U1B.** pin 8 (column 14) gets +5 V through `a14 → +t14`, and pin 4 (column 17) goes to GND through `j17 → -b17`
- **Thresholds (upper right)**: R1 (row b, 20 kΩ) sits between column 27 (+5 V through `a27 → +t27`) and column 22 (V<sub>H</sub>), R2 (row c, 10 kΩ) between column 22 and column 25 (V<sub>L</sub>), and R3 goes from column 25 to GND.
  V<sub>H</sub> goes by orange `d17 → d22` to the + input of U1B (pin 5, column 17). V<sub>L</sub> goes down to the lower block by blue `e25 → f25`, and by `h25 → h15` to the − input of U1A (pin 2, column 15)
- **W1 (yellow) goes to column 16** (the − input of U1B, pin 6). Yellow `c16 → c19`, `e19 → f19` and `g19 → g16` also deliver it to column 16 of the lower block (the + input of U1A, pin 3)
- **Joining the two outputs**: the output of U1A (pin 1, column 14) goes up to column 11 of the upper block by green `g14 → g11` and `f11 → e11`, and green `b11 → b15` connects it to the output of U1B (pin 7, column 15)
- From column 11, Rpu (row c) goes to column 7 (+5 V through `a7 → +t7`) and R4 (row d) to column 5. D1 goes from the top red rail (+5 V, anode) to column 4 (cathode), and white `b4 → b5` connects it to R4
- Scope 1+ (yellow) goes to column 19 for W1 (`a19`), and 2+ (green) to column 15 for the output (`a15`)

## Instrument settings

Use the Scope of the Analog Discovery 3 (AD3) as the oscilloscope. This exercise looks at a 100 Hz triangle wave against the thresholds, far slower than 10 MHz.
W1 is a 100 Hz triangle wave from 0.5 V to 3.0 V. CH1 watches W1 and CH2 the output.

| Setting | Value |
| --- | --- |
| Wavegen W1 | Triangle, 100 Hz, amplitude 1.25 V, offset 1.75 V (0.5 V to 3.0 V) |
| Scope CH1 (W1, column 19) | DC, 1 V/div. Put 0 V 4 divisions below the center |
| Scope CH2 (output, column 15) | DC, 2 V/div. Put 0 V 4 divisions below the center |
| Time | 1 ms/div (one period of 100 Hz) |
| Trigger | CH1, rising edge, 1.25 V. Put the trigger point 1.5 divisions from the left |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/scope/18-window-comparator.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CH2 is High only while CH1 is 1.25–2.5 V
time: 1ms/div
trigger: ch1 rising 1.25V at -3.5div
ch1: {wave: triangle 100Hz 1.25V offset 1.75V, range: 1V/div, position: -4div}
ch2: {wave: "= 0.1V + 4.9V * step(ch1 - 1.25V) * step(2.5V - ch1)", range: 2V/div, position: -4div}
cursors: [1.25ms, 3.5ms]
measure: [vmax, vmin]
```

</details>

Fig. 3 shows one period (10 ms). t = 0 (the trigger) is where CH1 crosses 1.25 V going up. CH2 rises there from 0.1 V to 5 V, and falls 2.5 ms later when CH1 goes above 2.5 V.
On the way down it is also High only for the 2.5 ms from 2.5 V to 1.25 V. Cursor X1 (1.25 ms) is inside the window (CH1 1.88 V, CH2 5 V), and X2 (3.5 ms) is at the peak of the triangle wave (CH1 3.0 V, CH2 0.1 V).
While the output is High (inside the window) the LED is off, and while it is Low (outside the window) the LED is on.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1A, U1B | Comparators (the two in one LM393) | LM393 |
| R1 | Resistor (makes the upper threshold) | 20 kΩ |
| R2, R3 | Resistors (make the window width and the lower threshold) | 10 kΩ each |
| Rpu | Resistor (common pull-up of the two outputs) | 10 kΩ |
| D1 | LED (red, 5 mm; lights outside the window) | V<sub>F</sub> ≈ 2.0 V |
| R4 | Resistor (LED current) | 1 kΩ |
| — | Signal source | 100 Hz triangle wave (0.5 V to 3.0 V) |
| — | Power supply | 5 V (V+ of the AD3 Supplies) |
| — | Instrument | AD3 W1 (signal source), Scope 1+/2+ (W1 and output), multimeter |

## Values to check

Read V<sub>H</sub> and V<sub>L</sub> with the multimeter, and the switching voltages and times with the oscilloscope. The values in the table are calculated values and LTspice readings.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| V<sub>H</sub> (column 22) | 2.50 V | 5 × 20 / 40 |
| V<sub>L</sub> (column 25) | 1.25 V | 5 × 10 / 40 |
| W1 at which the output rises to High | 1.25 V | U1A lets go (U1B has already let go) |
| W1 at which the output falls to Low | 2.50 V | U1B starts to pull |
| High time in one period | 2.5 ms × 2 = 5.0 ms (50 %) | window width 1.25 V / triangle swing 2.5 V. Once on the way up and once on the way down |
| output Low | about 0.1 V | it sinks the 0.5 mA of Rpu and the 3 mA of the LED |
| LED current (outside the window) | about 3.0 mA | (5 − 2.0 − 0.1) / 1 kΩ |

Instead of W1, connect a voltage divider made with a trimmer potentiometer and turn it slowly: the LED switches at 1.25 V and 2.5 V. The LED flickers right at a threshold
for the same reason as in 4-8, and adding hysteresis removes it (return a large resistor from the output to the + input).

## Verification with LTspice

`sim/18-window-comparator.cir` runs Fig. 1 as a transient analysis. The LM393 is the same behavioral model as in 4-17 (response time about 1.3 µs,
open-collector output that pulls to GND through 27 Ω; an **assumption**, not a measurement), and D1 is a stand-in model of a red LED.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| V<sub>H</sub>, V<sub>L</sub> | 2.50 V, 1.25 V | 2.500 V, 1.250 V | Match |
| W1 at which it rises to High | 1.25 V | 1.251 V | Match |
| W1 at which it falls to Low | 2.50 V | 2.501 V | Match |
| switching times (from the bottom of the triangle wave) | 1.5, 4.0, 6.0, 8.5 ms | 1.50, 4.00, 6.00, 8.50 ms | Match |
| output Low | about 0.1 V | 0.093 V | Match |
| LED current (outside the window) | about 3.0 mA | 2.96 mA | Match |

</details>

## Sources

Original work.

See also: [TI LM393 datasheet](https://www.ti.com/lit/ds/symlink/lm393.pdf), [Comparator (Wikipedia)](https://en.wikipedia.org/wiki/Comparator) (the Window detector section)
