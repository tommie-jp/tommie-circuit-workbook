---
book: circuits
chapter: 4
id: 4-8
title: Schmitt trigger (hysteresis)
tier: 100
board: BB
source: 自作
ja: 75c616d2ea47a39b2e1d2dd5945dec0e2d45ef62
---

# 4-8 Schmitt trigger (hysteresis)

4-4 noted that the comparator has no feedback, so the LED can flicker when the light sits right at the threshold.
**Feed part of the output back to the + input** and the threshold splits into two
(hysteresis), and the flicker stops. Feeding back to the + input pushes any change of the output further in the same direction
(positive feedback, the opposite of the negative feedback of 4-1). The CdS circuit of 4-4 is fixed by adding just two resistors.
In this exercise you check that the CdS resistance at the threshold differs between turning on and turning off.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/circuit/08-schmitt-trigger.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Schmitt trigger (CdS + hysteresis)
parts:
  VP: vsource vp mid 5
  VN: vsource mid vm 5
  G1: ground 3,3.5
  CDS1: photoresistor 4,1 4,3 l=$\mathrm{CDS1}$
  RFIX: resistor 4,4 4,6 10k
  VR1: potentiometer 6,1 6,3 10k l=$\mathrm{VR1}$
  Rref: resistor 7,3 9,3 10k
  Rh: resistor 12,2 9,2 100k
  U1: opamp 11,4 +up
  R1: resistor 13,4 15,4 220
  D1: led 15,4 15,6 red
  DP: diode 18,6 18,4 1N4148
  GD1: ground 15,6
points:
  vp: 2,1
  vm: 2,6
  mid: 2,3.5
wires:
  - mid -- 3,3.5
  - 2,1 -- 4,1 -- 6,1
  - 2,6 -- 4,6
  - 4,6 -- 6,6 -- 6,3
  - 4,3 -- 4,4
  - 4,4 -- 10,4 |- U1.-
  - VR1.w |- 7,3
  - 9,2 -- 9,3
  - 9,3 |- U1.+
  - U1.out -- 12,4 -- 13,4
  - 12,2 -- 12,4
  - 15,4 -- 18,4
  - 15,6 -- 18,6
style:
  grid: on
  pitch: 1.2
spice:
  U1: vp=5 vn=-5
```

</details>

- VP and VN on the left are the ±5 V supply. They are made with V+ and V− of the AD3 Supplies, as in 4-1 and 4-4
- The − input (the voltage divider of the CdS cell and RFIX) is the same as in 4-4. The wiper of VR1 makes the reference voltage
  for the threshold, but it goes **to the + input through Rref (10 kΩ)** (in 4-4 it was connected directly)
- **Rh (100 kΩ, positive feedback from the output to the + input) is new.** The voltage at the + input is
  the "reference voltage of VR1" and the "output voltage" divided by Rref and Rh,
  so **the threshold at the + input itself moves depending on whether the output is High or Low**
- When the output is High (+3.5 V) the threshold shifts above the reference voltage, and when it is Low (−4.5 V)
  it shifts below. **Once the circuit has decided it is dark, it does not switch back until the light goes well
  past the threshold.** This is the effect of hysteresis, and the LED no longer flickers even when the CdS resistance
  wavers right at the threshold

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/breadboard/08-schmitt-trigger.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Building it on the breadboard
# Top rails: +5V (red) and GND (blue). Bottom red rail: +5V (carried over at column 1). Bottom blue rail: −5V (V−)
board: half
parts:
  AD3:
    type: device
    at: top
    label: AD3 Supplies ±5V
    pins: [V+, GND, V-]
  SC:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [2+, 1+, 1-, 2-]
  U1: dip8 @ e12 LM358
  CDS1: photoresistor i16 i13
  RFIX: resistor h13 h9 10k
  VR1: potentiometer b26(1) b27(W) b28(3) 10k
  Rref: resistor c27 c23 10k
  Rh: resistor d11 d23 100k
  R1: resistor c11 c9 220
  D1: led b9(A) b6(K) red i=6.8mA vf=2.0V
  DP: diode d6(A) d9(K) 1N4148
wires:
  - AD3.V+ -- +t2 red
  - AD3.GND -- -t3 black
  - AD3.V- -- -b4 blue
  - +t1 -- +b1 red
  - +t12 -- a12 red
  - +t26 -- a26 red
  - e28 -- g28 blue
  - j28 -- -b28 blue
  - e23 -- g14 orange
  - j15 -- -b15 blue
  - j9 -- -b9 blue
  - j16 -- +b16 red
  - g12 -- g11 orange
  - f11 -- e11 orange
  - a6 -- -t6 black
  - SC.1+ -- j13 orange
  - SC.2+ -- j12 green
  - SC.1- -- -t29 black
  - SC.2- -- -t30 black
notes:
  - text below: Top red +5V, blue GND. Bottom red +5V, blue −5V (V−)
```

</details>

- Fig. 2 is the breadboard of 4-4 with Rref and Rh added. The AD3 Supplies at the top left correspond to VP and VN in Fig. 1 (the ±5 V supply). V+ goes to the top red rail,
  GND to the top blue rail, and V− runs down the left edge of the breadboard into the bottom blue rail (the bottom red rail gets +5 V from the red wire in column 1).
  Pin 8 (column 12) goes to +5 V through `+t12 → a12`, and pin 4 (column 15) to −5 V through `j15 → -b15`
- **The divider node of the CdS cell (column 13) and RFIX (column 13) is IN− (pin 2).** The other end of the CdS cell (column 16) goes to the bottom red rail (+5 V)
- From the wiper of VR1 (column 27), the signal goes through Rref (10 kΩ, columns 27 to 23) and the orange wire `e23 → g14` into IN+ (pin 3, column 14)
- **Rh (100 kΩ) spans from column 11 of the output (upper block) to column 23 of IN+.** This feeds part of the output back to the + input (positive feedback).
  The output (pin 1, column 12) goes up to column 11 of the upper block through `g12 → g11` and a wire across the gap, then through R1 (220 Ω) and D1 (LED) to GND (column 6).
  DP (1N4148) is in inverse parallel with D1 (as in 4-4; it shares columns 6 and 9 with D1)
- The Scope is drawn as a separate box (AD3 Scope) below the breadboard. 1+ (orange) goes to column 13, the − input (`j13`), and 2+ (green) to column 12, the output (`j12`).
  1− and 2− (black) return to the top blue rail (GND)
- The AD3 current is the same as in 4-4. The +5 V side draws about 7 mA for the LED plus a few mA, and the −5 V side at most about 17 mA, within the rough guide for the USB-powered Supplies (1 W for both rails, 200 mA at 5 V)

## Instrument settings

Use the Analog Discovery 3 (AD3) Scope as the oscilloscope. Watch the − input (CH1) and the output (CH2) while you slowly cover the CdS cell with your hand and uncover it.
The voltage moves slowly in this exercise, far slower than 10 MHz (the time span is 1 second). Set VR1 to its midpoint (reference voltage 0 V).

| Setting | Value |
| --- | --- |
| Scope CH1 (− input, column 13) | DC, 1 V/div |
| Scope CH2 (output, column 12) | DC, 2 V/div |
| Time | 100 ms/div. Set Mode to Single or Screen, cover the CdS cell with your hand, and uncover it over 1 second |
| Trigger | CH1, falling edge, +1 V (just after you start covering) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/scope/08-schmitt-trigger.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 − input (CH1) down and up, two thresholds
time: 100ms/div
trigger: ch1 falling 0.999V at -5div
ch1: {wave: "= 1V - 10V * (t / 1s) + 20V * ((t - 0.3s) / 1s) * step(t - 0.3s) | clip -2V 1V", range: 1V/div}
ch2: {wave: = -4.5V + 8V * (step(t - 0.141s) - step(t - 0.532s)), range: 2V/div}
cursors: [141ms, 532ms]
measure: [vmax, vmin]
```

</details>

Fig. 3 is an expected picture that assumes the − input falls and rises in straight lines; a real CdS cell changes smoothly. CH1 falls from +1 V (the trigger point at the left edge) to −2 V in 0.3 seconds and comes back at the same slope.
On the way down, CH2 jumps from −4.5 V to +3.5 V where CH1 crosses −0.41 V (cursor X1, 0.141 s). On the way up, CH2 returns only after CH1 passes +0.32 V (X2, 0.532 s).
The cursors are placed at the instants CH2 jumps, so the CH2 readings are values in the middle of the jump. Read CH1 (−0.41 V and +0.32 V).
The 0.73 V difference between the switching voltages is what hysteresis looks like on this screen.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Op amp (one of two in the package, used as a comparator) | LM358 |
| CDS1 | Cadmium sulfide cell (CdS) | about 1 kΩ in light / about 200 kΩ in the dark (typical) |
| RFIX | Resistor | 10 kΩ |
| VR1 | Trimmer potentiometer (threshold adjustment) | 10 kΩ |
| Rref | Resistor (reference voltage side) | 10 kΩ |
| Rh | Resistor (positive feedback, sets the hysteresis width) | 100 kΩ |
| R1 | Resistor (LED current limit) | 220 Ω |
| D1 | LED (red, 5 mm) | V<sub>F</sub> ≈ 2.0 V |
| DP | Protection diode (in inverse parallel with D1, for the same reason as 4-4) | 1N4148 |
| — | Power supply | ±5 V (AD3 Supplies; V+ = +5 V, V− = −5 V) |
| — | Instrument | AD3 Scope 1+/2+ (− input and output), multimeter |

## Values to check

As in 4-4, change little by little how much of the CdS cell you cover with your hand, measure the voltages of the + and − inputs with a multimeter,
and find where the LED turns on and where it turns off. The values in the table are calculated, with VR1 at its midpoint (reference voltage 0 V). As in 4-4,
the output is assumed to be **+3.5 V (High) / −4.5 V (Low)**.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Threshold at the + input (output High) | about +0.32 V | 0 + 3.5 × Rref/(Rh+Rref) = 3.5 × 10/110 |
| Threshold at the + input (output Low) | about −0.41 V | 0 + (−4.5) × 10/110 |
| Hysteresis width (difference of the + input thresholds) | about 0.73 V | 0.32 − (−0.41) |
| CdS resistance at which the LED turns on as it gets dark | about 11.8 kΩ or more | the CdS value at which the − input falls to −0.41 V (the threshold with the output Low), worked back from the divider equation |
| CdS resistance at which the LED turns off as it gets light | about 8.8 kΩ or less | the CdS value at which the − input rises to +0.32 V (the threshold with the output High), worked back from the same equation |

The values in the table ignore the output resistance of the VR1 wiper (2.5 kΩ at the midpoint). Including it makes Rref look like 12.5 kΩ:
the thresholds become +0.39 V / −0.50 V and the CdS resistances about 8.6 kΩ or less / 12.2 kΩ or more, a change within 10 %.

**Between 8.8 kΩ and 11.8 kΩ is a dead band where "whether the LED stays on or stays off depends on its previous state."**
Without feedback, as in 4-4, this dead band is zero and the LED flickers right at the threshold.
The smaller Rh is (the stronger the positive feedback), the wider the dead band,
and the larger Rh is, the closer the circuit comes to the comparator of 4-4 without feedback.

## Verification with LTspice

`sim/08-schmitt-trigger.cir` runs Fig. 1 as a transient analysis (the CdS cell is swept 5–15 kΩ and back in 20 seconds, and the switching points are read).
The op amp is a simple one-pole model. The output High is **assumed** to be 3.5 V, and Low −4.5 V since it sinks 17 mA (an assumption modeled on the LM358, not a measurement).
The output resistance of the VR1 wiper was run two ways: 0 Ω (the calculation in the table) and 2.5 kΩ (the real value at the midpoint).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Threshold at the + input (output High) | about +0.32 V | +0.318 V (+0.389 V with the 2.5 kΩ wiper) | Match (the latter equals +0.39 V in the text) |
| Threshold at the + input (output Low) | about −0.41 V | −0.409 V (−0.500 V likewise) | Match (the latter equals −0.50 V in the text) |
| CdS at which the LED turns on as it gets dark | about 11.8 kΩ or more | 11.82 kΩ (12.2 kΩ likewise) | Match |
| CdS at which the LED turns off as it gets light | about 8.8 kΩ or less | 8.78 kΩ (8.6 kΩ likewise) | Match |

</details>

## Sources

Original work.

See also: [Schmitt trigger (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/シュミットトリガ), [TI LM358 datasheet](https://www.ti.com/lit/ds/symlink/lm358.pdf)
