---
book: circuits
chapter: 2
id: 2-13
title: Schmitt Trigger (2 Transistors)
tier: 200
source: 自作
era: 古
ja: 122f704fe5335c3d5d98f5541b9057b2dcfa6280
---

# 2-13 Schmitt Trigger (2 Transistors)

A **Schmitt trigger** is a circuit that turns a slowly changing voltage, or a voltage with noise on it, into a clean two-level signal.
The voltage at which it switches (the threshold) differs between rising and falling, and the output does not move for wobbles smaller than that difference (the **hysteresis**).
Today one gate of a 74HC14 or 40106 (3-8) does the job, but the idea inside is the same as this two-transistor circuit.

In this circuit Q1 and Q2 **share the emitter resistor `RE`**, and only one of them carries current at a time.

- When the input is low: Q1 is off, and Q2 is on through the divider `R1`/`R2`. The current of Q2 flows in `RE`, lifting the emitter to about 2.5 V.
  For Q1 to turn on, the input has to rise V<sub>BE</sub> above this emitter (about 3.1 V)
- When the input passes about 3.1 V, Q1 starts to conduct, its collector falls and pulls down the base of Q2. As the current of Q2 falls, the voltage across `RE` falls,
  and V<sub>BE</sub> of Q1 grows further. Through this **positive feedback**, Q1 on and Q2 off swap in an instant
- On the way back, the base of Q2 is set by the collector of Q1, so Q2 does not come back until the input is lowered to about 1.8 V

In this exercise, feed a 0–5 V triangle wave from W1 of the AD3 and read with the oscilloscope cursors that the output (collector of Q2) rises at 3.0 V and falls at 1.8 V.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/circuit/13-schmitt-2tr.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Emitter-coupled Schmitt trigger (Q1, Q2 share RE)
parts:
  VCC: vcc 7,2 5V
  RC1: resistor 7,2 7,5 2.2k
  Q1: npn 7,7
  R1: resistor 7,5 10,5 10k
  R2: resistor 10,7 10,9 22k
  G2: ground 10,9
  Q2: npn 14,7
  RC2: resistor 14,2 14,5 470
  RE: resistor 12,11 12,13 1k
  G3: ground 12,13
  W1: triangle 1,7 1,10 l=$\mathrm{W1}$
  M1: voltmeter 3,7 3,10 l=$\mathrm{CH1}$
  G1: ground 1,10
  RB: resistor 3,7 5,7 10k
  OUT: port 16,5
  M2: voltmeter 17,5 17,7 l=$\mathrm{CH2}$
  G4: ground 17,7
wires:
  - 7,2 -- 14,2
  - 7,5 -- Q1.C
  - 10,5 -- 10,7
  - 10,7 -- Q2.B
  - 14,5 -- Q2.C
  - Q1.E -- 7,11
  - Q2.E -- 14,11
  - 7,11 -- 12,11
  - 12,11 -- 14,11
  - 1,7 -- 3,7
  - 1,10 -- 3,10
  - 5,7 -- Q1.B
  - 14,5 -- 16,5
  - 16,5 -- 17,5
style:
  grid: on
  pitch: 1.2
```

</details>

The power supply in Fig. 1 is V+ (5 V) of the AD3. W1 goes into the base of Q1 through `RB` (10 kΩ). `RB` limits the base current when the input is high and Q1 saturates.
CH1 reads W1 and CH2 reads the output (collector of Q2).

- **When Q1 is off**: the base of Q2 sees the divider of `RC1` + `R1` (12.2 kΩ) and `R2` (22 kΩ), whose Thévenin equivalent is 5 × 22 / 34.2 ≈ 3.22 V, 7.9 kΩ.
  Subtracting the base current of Q2 gives V<sub>B2</sub> ≈ **3.14 V**, the emitter about 2.49 V and I<sub>E</sub> ≈ **2.5 mA**.
  The output is 5 − 0.47 kΩ × 2.5 mA ≈ **3.83 V** (Low)
- **Upper threshold V<sub>T+</sub>**: where the base of Q1 catches up with the base of Q2, about **3.1 V** (the drop across `RB` is small because the base current is a few µA)
- **When Q2 is off**: the output is pulled up to 5 V by `RC2` (High). The collector of Q1 is set by the Thévenin equivalent of `RC1` and `R1` + `R2` (32 kΩ), 4.68 V, 2.06 kΩ
- **Lower threshold V<sub>T−</sub>**: with input V<sub>in</sub>, the emitter is at V<sub>in</sub> − 0.65 V and the current of Q1 is (V<sub>in</sub> − 0.65) / 1 kΩ.
  Solving for where the base of Q2, 0.6875 × (4.68 − 2.06 × (V<sub>in</sub> − 0.65)), equals V<sub>in</sub> gives V<sub>in</sub> ≈ **1.7 V**
- The hysteresis is about 1.2 to 1.4 V. If the noise on the input is smaller than this, the output switches only once

The Low of the output is as high as 3.8 V because the emitter of Q2 is lifted by `RE`. The weakness of this form is that "the output does not go down to 0 V".
To drive logic, receive it with one more transistor switch (2-1), or use a 74HC14.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/breadboard/13-schmitt-2tr.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Schmitt trigger (emitters joined in row h)
board: half
parts:
  RB: resistor d5 d10 10k
  RC1: resistor a9 +t9 2.2k
  R1: resistor b9 b14 10k
  R2: resistor a14 -t14 22k
  Q1: transistor g8 g9 g10 2SC1815
  Q2: transistor g12 g13 g14 2SC1815
  RE: resistor j8 -b8 1k
  RC2: resistor j13 +b13 470
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Supplies, W1, CH1)
    pins: [V+, GND, 1+, W1, 1-]
  AD1:
    type: device
    at: bottom
    label: Analog Discovery 3 (CH2)
    pins: [2+, 2-]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - AD.1+ -- a4 blue
  - e4 -- e5 blue
  - AD.W1 -- a5 yellow
  - AD.1- -- -t7 black
  - e10 -- f10 white
  - e9 -- f9 green
  - e14 -- f14 white
  - h8 -- h12 orange [v-10]
  - AD1.2+ -- i13 blue
  - AD1.2- -- -b17 black
  - +t30 -- +b30 red
  - -t29 -- -b29 black
```

</details>

Fig. 2 puts the resistors in the upper block and the two transistors in the lower block. 5 V goes from V+ (red) of the AD3 to the top + rail.
**The bottom rails are connected to the top rails by the wires at columns 29 and 30**.

- **Input**: W1 (yellow) goes into `a5`, and 1+ of CH1 (blue) goes from `a4` through `e4`–`e5` to the same column. A white wire carries the right end of `RB` (`d5`–`d10`) to column 10 below (B of Q1)
- **Q1, Q2**: both have E, C, B with the flat face toward you. Q1 is in columns 8–10 and Q2 in columns 12–14
- **Collector of Q1 (column 9)**: column 9 of the upper block holds `RC1` from the + rail and `R1` (`b9`–`b14`) lying to the right. A green wire joins the upper and lower blocks
- **Base of Q2 (column 14)**: the right end of `R1` and `R2` to the − rail. A white wire carries it to column 14 below
- **Common emitter**: the orange wire `h8`–`h12` connects E of Q1 (column 8) and E of Q2 (column 12), and `RE` goes from column 8 to the bottom − rail
- **Output (column 13)**: `RC2` goes to the bottom + rail, and 2+ of CH2 goes into `i13`

## Instrument settings

The instrument is the AD3 oscilloscope (to read the input voltage at the moment of switching from the waveform and the cursors). Set W1 to Triangle, 100 Hz, Amplitude 2.5 V, Offset 2.5 V (0–5 V).
Set CH1 and CH2 both to 1 V/div with Offset −3 V and the time base to 1 ms/div, trigger on CH1 rising at 2.5 V, and move the trigger point to the left edge of the screen.
Place cursors X1 and X2 just after the steps of CH2 and read the value of CH1.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/scope/13-schmitt-2tr.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CH2 rises above 3.0 V on CH1, falls below 1.8 V
time: 1ms/div
trigger: ch1 rising 2.5V at -5div
ch1: {wave: triangle 100Hz 2.5V offset 2.5V, range: 1V/div, position: -3div}
ch2: {wave: "= 3.83V + 1.17V * step(t - 2.99ms) * step(8.19ms - t)", range: 1V/div, position: -3div}
cursors: [0.5ms, 5.7ms]
measure: [vmax, vmin]
```

</details>

In Fig. 3, X1 is just after CH2 rises, and CH1 is 3.00 V. X2 is just after CH2 falls, and CH1 is 1.80 V. Rising and falling switch at points 1.2 V apart.
CH2 takes only the two levels 3.83 V and 5.00 V, and nothing in between. In the XY view of WaveForms (CH1 horizontal, CH2 vertical) the hysteresis appears as a square loop.
To check the resistance to noise, set W1 to Custom and add a 0.5 Vpp sine wave (a few kHz) to the triangle wave. CH2 switches only once each way per period.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| RB | Resistor (1/4 W) | 10 kΩ |
| RC1 | Resistor (1/4 W) | 2.2 kΩ |
| R1 | Resistor (1/4 W) | 10 kΩ |
| R2 | Resistor (1/4 W) | 22 kΩ |
| RC2 | Resistor (1/4 W) | 470 Ω (2.9 mW at 2.5 mA) |
| RE | Resistor (1/4 W) | 1 kΩ (6.3 mW at 2.5 mA) |
| Q1, Q2 | NPN transistor | 2SC1815 |
| — | Power supply | V+ of the AD3 (5 V, about 2 mA) |

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Emitter (column 8) with the input at 0 V | about 2.5 V | the current of Q2 lifts `RE` |
| Low / High of the output (CH2) | about 3.8 V / 5.0 V | the Low does not go down to 0 V |
| Input at which it switches on the way up (CH1 at X1) | about 3.0 V | V<sub>T+</sub> ≈ the base voltage of Q2 |
| Input at which it switches on the way down (CH1 at X2) | about 1.8 V | V<sub>T−</sub> is set by the collector of Q1 |
| Hysteresis | about 1.2 V | noise smaller than this width does not shake the output |

## Verification with LTspice

`sim/13-schmitt-2tr.cir` runs a transient analysis with a 0–5 V, 100 Hz triangle wave and reads the input voltage at the moment the output crosses the midpoint between high and low.
Q1 and Q2 are the same 2SC1815 substitute model as in 2-3 (an assumption; not a measurement).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Upper threshold V<sub>T+</sub> | about 3.1 V (estimate) | 2.99 V | Close (positive feedback starts as soon as Q1 begins to conduct) |
| Lower threshold V<sub>T−</sub> | about 1.7 V (estimate) | 1.81 V | Close |
| Low / High of the output | about 3.83 V / 5.0 V | 3.83 V / 5.00 V | Match |
| Emitter with the input low | about 2.49 V | 2.47 V | Match |
| Current through `RB` with the input at 5 V | small | 0.26 mA | Match (within the 10 mA of W1) |

</details>

The cursors and the threshold values in the title of Fig. 3 follow the LTspice values (3.0 V and 1.8 V).

## Sources

Original work. The Schmitt trigger is a circuit published by O. H. Schmitt in 1938, and the emitter-coupled two-transistor form is its classic form.

See also: [Schmitt trigger (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/シュミットトリガ), [Schmitt trigger (Wikipedia)](https://en.wikipedia.org/wiki/Schmitt_trigger)
