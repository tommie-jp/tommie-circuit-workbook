---
book: circuits
chapter: 9
id: 9-25
title: AGC — Lower the Gain Automatically So the Volume Does Not Jump on a Strong Station
tier: 200
source: 自作
board: BB
ja: d08f024fdcdd748b1e401edb135ca0bc0160ccca
---

# 9-25 AGC — Lower the Gain Automatically So the Volume Does Not Jump on a Strong Station

> **All values come from simulation (LTspice) and were not measured on hardware.** The 2SC1815 uses the same substitute model as Chapter 4 of 05-etc
> (an assumption made from the rough guide of h<sub>FE</sub> about 250 and f<sub>T</sub> about 80 MHz). The spread of h<sub>FE</sub> in real parts changes the input at which it starts to act.

In a radio, the strength of the signal at the antenna differs by more than 1,000 times between a strong nearby station and a weak distant one. With a fixed amplifier gain,
the amplifier stage clips on a strong station and the sound breaks up, and if you set the volume for a weak station, a strong station is too loud.
So **measure the size of the output and lower the gain of the amplifier stage automatically according to that size**. This is **AGC** (Automatic Gain Control,
also called AVC). In this exercise, add AGC to a one-stage 2SC1815 amplifier, swing the input by 50 dB from 1 mV to 300 mV, and measure with the Analog Discovery 3 (AD3)
how well the output is held constant and how fast the gain drops.

The conclusion first. **Even when the input becomes 300 times (49.5 dB) larger, the output becomes only 44 times (32.9 dB) larger: 16.6 dB is held down. Without AGC the output
saturates at 4.4 Vpp. The gain drops in about 20 ms and recovers in about 40 ms.**

- **How AGC works**: The output of the amplifier stage goes through the capacitor C<sub>C</sub> into a **voltage-doubler detector**. D1 clamps the peaks at about 0.5 V, D2 stores the troughs
  in C<sub>G</sub>, and the larger the output, the **lower** the voltage of G. G **sets the potential of the base** through R2, so when G drops, the base drops,
  the collector current falls, and the gain (g<sub>m</sub>) falls. The larger the output, the lower the gain: this is negative feedback
- **Nothing happens on a weak signal (delayed AGC)**: D1 and D2 do not conduct until the forward voltage (about 0.5 V each) is exceeded, so G does not move until the output exceeds about 0.6 Vpp.
  G waits at 0.25 V through R<sub>B</sub>. It holds down only strong stations without lowering the gain for weak ones, a property a radio's AGC
  needs
- **Time constant longer than the audio**: C<sub>G</sub> smooths the voltage of G, and **the recovery time (roughly R<sub>B</sub> ∥ (R2 + R1) × C<sub>G</sub> ≈ 4.4 kΩ × 10 µF ≈ 44 ms)** is much longer than the period of the audio (1 ms at 1 kHz).
  If it followed the audio waveform, the audio would be squashed. The time to drop is short (about 21 ms) because D2 charges C<sub>G</sub> quickly
- **Why build it at 100 kHz**: A radio's AGC works at the IF (455 kHz) or in the medium wave band (0.5–1.6 MHz), but the principle does not depend on the carrier frequency. **Within the range of the breadboard
  (3 MHz or less), 100 kHz goes straight into the AD3 oscilloscope**, so 100 kHz was chosen (as in 9-11)

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/circuit/25-agc.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 One-stage amp with AGC (output size pulls G down)
parts:
  VCC: vcc 5,1 5V
  R1: resistor 5,1 5,4 68k
  R2: resistor 5,4 5,7 15k
  RC: resistor 7,1 7,3 2.2k
  Q1: npn 7,4
  CIN: capacitor 3,4 5,4 100n
  W1: sine 1,4 1,6 l=$\mathrm{W1}$
  M2: voltmeter 3,4 3,6 l=$\mathrm{CH2}$
  G1: ground 3,6
  RE1: resistor 7,6 7,8 100
  RE2: resistor 7,8 7,11 390
  CE: ecap 10,8 10,11 10u
  G2: ground 7,11
  G3: ground 10,11
  COUT: capacitor 13,3 16,3 100n
  M1: voltmeter 18,3 18,5 l=$\mathrm{CH1}$
  G4: ground 18,5
  CC: capacitor 13,6 13,10 10n
  D1: diode 13,10 16,10 1N4148
  G5: ground 16,10
  D2: diode 13,14 13,10 1N4148
  RB: resistor 5,14 5,17 4.7k
  G6: ground 5,17
  CG: ecap 8,14 8,17 10u
  G7: ground 8,17
wires:
  - 5,1 -- 7,1
  - 1,4 -- 3,4
  - 1,6 -- 3,6
  - 5,4 -- Q1.B
  - 7,3 -- Q1.C
  - 7,3 -- 13,3
  - Q1.E -- 7,6
  - 7,8 -- 10,8
  - 13,3 -- 13,6
  - 16,3 -- 18,3
  - 5,7 -- 5,14
  - 5,14 -- 8,14
  - 8,14 -- 13,14
notes:
  - text 7.5,4.7 small left: 2SC1815
  - text 4.5,13 small left: G
style:
  pitch: 1.0
```

</details>

- **Operating point** (calculated): the divider of R1, R2 and R<sub>B</sub> gives V<sub>B</sub> = **1.07 V**, V<sub>E</sub> = 0.435 V, I<sub>C</sub> = (5 V − 3.05 V) / 2.2 kΩ ≈ **0.89 mA**,
  V<sub>C</sub> = **3.05 V**. G at rest is **0.255 V** (because the about 54 µA through R2 flows through R<sub>B</sub>)
- **Gain** (calculated): for a weak input, R<sub>C</sub> / (r<sub>e</sub> + R<sub>E1</sub>) = 2.2 kΩ / (29 Ω + 100 Ω) ≈ **17 times** (r<sub>e</sub> = 26 mV / 0.89 mA).
  R<sub>E2</sub> is shorted for AC by C<sub>E</sub> (10 µF). **The 100 Ω of R<sub>E1</sub> is current feedback (emitter degeneration) and makes the signal across base and emitter smaller**.
  With it at 0 Ω (the whole 470 Ω of R<sub>E</sub> shorted by C<sub>E</sub>), the audio modulation depth with a 10 mV input fell from 0.5 to about 0.23 (0.48 with R<sub>E1</sub> at 100 Ω; table below)
- **Connecting the bottom of R2 to G instead of GND** is the heart of this AGC. When G moves from 0.255 V to −0.27 V, V<sub>B</sub> drops from 1.07 V to 0.66 V
  (dV<sub>B</sub> / dG ≈ R1 / (R1 + R2) = 0.82)
- **Detector**: C<sub>C</sub> (10 nF) passes only the AC of the output. D1 clamps the peaks at the right of C<sub>C</sub> (A) at about 0.5 V, and D2 stores in G a level one step (the forward voltage of D2) above the trough potential.
  G ≈ 2 V<sub>F</sub> − 2 V<sub>pk</sub> (V<sub>pk</sub> is the peak value of the output, V<sub>F</sub> the forward voltage), and AGC starts to act from V<sub>pk</sub> ≈ 0.3 V (0.6 Vpp), where G falls below 0.255 V at rest
- **Output**: C<sub>OUT</sub> (100 nF) removes the DC. Together with the input of AD3 CH1 (about 1 MΩ) it is a 1.6 Hz high-pass, and 100 kHz passes straight through

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/breadboard/25-agc.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 AGC amp (W1, CH2 to col 5, CH1 to col 29)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND, W1, 2+, 2-, 1-, 1+]
  R1: resistor b3 b9 68k shift=down
  CIN: capacitor/ceramic d5 d9 100n
  R2: resistor c9 c13 15k
  RC: resistor b15 b20 2.2k
  Q1: transistor d19(B) d20(C) d21(E) 2SC1815
  RE1: resistor b21 b25 100
  RE2: resistor a25 -t25 390
  CE: capacitor/electrolytic c25(+) c28(-) 10uF v=16V
  D2: diode g13(A) g17(K) 1N4148
  CC: capacitor/ceramic h17 h20 10n cap=below:0.5,0
  D1: diode i17(A) i14(K) 1N4148 cap=below:1,0
  COUT: capacitor/ceramic g20 g24 100n
  RB: resistor a13 -t13 4.7k
  CG: capacitor/electrolytic h13(+) h9(-) 10uF v=16V
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - -t30 -- -b30 black
  - AD.W1 -- a5 yellow
  - AD.2+ -- b5 blue [v40, h-73]
  - AD.2- -- -t11 black
  - AD.1+ -- g29 orange
  - f24 -- f29 green
  - AD.1- -- -t16 black
  - +t3 -- a3 red
  - +t15 -- a15 red
  - e9 -- e19 orange [v-10]
  - e13 -- f13 green
  - e20 -- f20 green
  - a28 -- -t28 black
  - j9 -- -b9 black
  - j14 -- -b14 black
```

</details>

- **Amplifier stage (upper block)**: the same layout as Fig. 4 of 9-11. The 5 V goes from V+ of the AD (red) to the top + rail. **Q1 is at `d19` (B), `d20` (C), `d21` (E)**
  (the 2SC1815 has E, C, B from the left with the flat face toward you. Mind the direction when inserting it)
- **Base (column 9)**: the bottom of R1, the left of R2 and the right of C<sub>IN</sub> are in the same column. One orange wire goes to the B column of Q1 (`e19`). **The right of R2 (column 13) is G**:
  stand R<sub>B</sub> from `a13` to the top − rail, and carry column 13 across to the lower block with a green wire
- **AGC (lower block)**: column 13 is G (anode of D2 `g13`, + side of C<sub>G</sub> `h13`), column 17 is A (cathode of D2 `g17`, C<sub>C</sub> `h17`, anode of D1 `i17`).
  The collector is carried to column 20 with a green wire, connecting C<sub>OUT</sub> (column 20 → column 24) and C<sub>C</sub> (column 17 → column 20). The − side of C<sub>G</sub> (`h9`) and the cathode of D1 (`i14`)
  go down to the bottom rail (−) with black wires from `j9` and `j14` in the same columns. **Match the direction of D1 and D2 (the stripe is the cathode)**
- **CH1 is column 29** (carried from column 24 with a green wire). Look here for the output. **To look at G, move the orange wire to `b13`** (Fig. 5)
- The − of the top and bottom rails are joined by the black wire in column 30. GND, 2− and 1− of the AD also go to −
- At 100 kHz the wires do not need to be short. As in 9-11, mind **the + direction of the 10 µF electrolytic capacitors**

## Instrument settings

Only the AD3 is used. The 100 kHz signal is visible as a waveform on the oscilloscope (10 MHz or less), and the AM modulation of W1 can also make a stepped input.

| Instrument | Setting |
| --- | --- |
| Supplies | V+ at 5 V |
| Wavegen (W1) | Fig. 3 and Fig. 4: Sine 100 kHz, Offset 0 V, Amplitude 5 mV (Fig. 3) and 100 mV (Fig. 4). Fig. 5: Modulation. Carrier Sine 100 kHz, 55 mV, AM **Square 2 Hz, Index 82 %** (the amplitude goes back and forth between 10 mV and 100 mV, 250 ms each). Audio depth: AM Sine 1 kHz, Index 50 %, Carrier 100 kHz |
| Scope | Fig. 3 and Fig. 4: CH2 = input (W1), CH1 = output (column 29). DC coupling, time 20 µs/div, trigger on the rising edge of CH2. Fig. 5: CH1 = G (column 13), DC coupling, time 100 ms/div, range 100 mV/div, trigger on the falling edge of CH1 at 0.2 V |
| For a weak input | Average about 16 times. Even with a 5 mV input the output is 160 mVpp and is not buried in noise |

The Amplitude of W1 is the peak value (one side). CH2 of Fig. 3 and Fig. 4 is set to the same 20 µs/div in both figures (you can also see that input and output are opposite in phase).

## Instrument screen

CH2 (input) is the expression of W1, and CH1 (output) is a sine wave of the calculated amplitude (phase inverted). Fig. 5 draws the voltage of G as exponentials with the two time constants
(21 ms to drop, 41 ms to recover) for the stepped input.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/scope/25-agc-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Weak input (5 mV), no AGC action, gain about 32
time: 20us/div
trigger: ch2 rising
ch2: {wave: sine 100kHz 5mV, range: 2mV/div, position: 1.45div}
ch1: {wave: sine 100kHz 80.8mV phase 180deg, range: 50mV/div, position: -2.35div}
measure: [vpp, freq]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/scope/25-agc-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 Strong input (100 mV), output stops at 1.13 Vpp
time: 20us/div
trigger: ch2 rising
ch2: {wave: sine 100kHz 100mV, range: 50mV/div, position: 2div}
ch1: {wave: sine 100kHz 565mV phase 180deg, range: 500mV/div, position: -2.3div}
measure: [vpp, freq]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/scope/25-agc-3.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 5 Voltage of G, drops in 21 ms, recovers in 41 ms
time: 100ms/div
trigger: ch1 falling 0.2V
ch1: {wave: "= -0.054V + 0.308V * step(t + 254ms) * (1 - exp(-(t + 254ms) / 41ms)) - 0.308V * step(t + 4ms) * (1 - exp(-(t + 4ms) / 21ms)) + 0.308V * step(t - 246ms) * (1 - exp(-(t - 246ms) / 41ms))", range: 100mV/div, position: -1div}
cursors: [17ms, 287ms]
measure: [vmax, vmin, vpp]
```

</details>

## Values to check

Calculated values. The input is the sine of W1 (peak value), and the output is the Vpp seen at the right of C<sub>OUT</sub>.

| Input (peak value) | With AGC | Without AGC | G relative to rest (with AGC) |
| --- | --- | --- | --- |
| 1 mV | 0.032 Vpp | 0.033 Vpp | 0.255 V |
| 5 mV (Fig. 3) | 0.16 Vpp | 0.16 Vpp | 0.255 V |
| 10 mV | 0.32 Vpp | 0.33 Vpp | 0.254 V |
| 20 mV | 0.57 Vpp | 0.65 Vpp | 0.240 V |
| 50 mV | 0.89 Vpp | 1.61 Vpp | 0.113 V |
| 100 mV (Fig. 4) | 1.13 Vpp | 3.09 Vpp | −0.054 V |
| 200 mV | 1.30 Vpp | 4.33 Vpp | −0.181 V |
| 300 mV | 1.43 Vpp | 4.39 Vpp | −0.270 V |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/graph/25-agc.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 6 Input and output, AGC shrinks 50 dB of input to 33 dB
x: Input peak value mV log 1..300
y: Output Vpp 0..5
lines:
  With AGC Vpp:
    - 1 0.0324
    - 2 0.0648
    - 5 0.1616
    - 10 0.3191
    - 20 0.5673
    - 50 0.8858
    - 100 1.130
    - 200 1.3047
    - 300 1.4265
  Without AGC Vpp:
    - 1 0.0325
    - 2 0.0651
    - 5 0.1627
    - 10 0.3252
    - 20 0.6496
    - 50 1.6083
    - 100 3.086
    - 200 4.3306
    - 300 4.3923
notes:
  - mark 20
```

</details>

- **AGC starts to act at around 20 mV** (the dashed line in Fig. 6). Up to here the two lines overlap, and at 20 mV they begin to part: 0.57 Vpp with AGC and 0.65 Vpp without.
  This is where the peak value of the output exceeds about 0.3 V (0.6 Vpp), where the two diodes begin to conduct
- **The effect is about shrinking a 50-fold input to 33-fold**: from an input of 1 mV → 300 mV (49.5 dB), the output with AGC goes 0.0324 → 1.43 Vpp (32.9 dB),
  and without AGC it saturates at 4.39 Vpp. That the AGC is not perfect (the output keeps rising a little) is the nature of **proportional control**: the only way to move G is for the output to rise.
  A radio places several amplifier stages before the AGC to deepen the effect
- **Time constants**: when the input goes 10 times up from 10 mV to 100 mV, G goes from 0.254 V to −0.054 V. It reaches 63 % (0.060 V) in about **21 ms**.
  Going back from 100 mV to 10 mV, it reaches 63 % (0.140 V) in about **41 ms**. Right after the step, the output dips once from around 1.1 Vpp to about 1.0 Vpp and returns to 1.13 Vpp (without AGC it would exceed 3 Vpp). Right after going back, the output falls to 0.29 Vpp and stays weak for the several tens of ms until the gain recovers (then 0.32 Vpp)
- **Audio depth**: AM (carrier 100 kHz, audio 1 kHz, modulation depth 50 %) was fed in and the modulation depth of the output (read from the maximum and minimum) was compared. A weak input is unchanged, but **on a strong input
  AGC cuts the audio depth**:

  | Input carrier | 5 mV | 10 mV | 20 mV | 50 mV |
  | --- | --- | --- | --- | --- |
  | With AGC | 0.50 | 0.48 | 0.37 | 0.17 |
  | Without AGC | 0.50 | 0.50 | 0.50 | 0.49 |

  The time constant of G (about 41 ms) is much longer than the period of the audio (1 ms), so the AGC is not following the shape of the audio. That it still cuts the depth is thought to come from an added effect where, with a large carrier, rectification at the base shifts the average current,
  but **this cause has not been isolated**. When checking on hardware, see that the audio depth is kept with inputs of 20 mV or less

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1 | Resistor (1/4 W) | 68 kΩ |
| R2 | Resistor (1/4 W) | 15 kΩ |
| R<sub>B</sub> | Resistor (1/4 W) | 4.7 kΩ |
| R<sub>C</sub> | Resistor (1/4 W) | 2.2 kΩ |
| R<sub>E1</sub> | Resistor (1/4 W) | 100 Ω |
| R<sub>E2</sub> | Resistor (1/4 W) | 390 Ω |
| C<sub>IN</sub>, C<sub>OUT</sub> | Ceramic capacitor | 100 nF |
| C<sub>C</sub> | Ceramic capacitor | 10 nF |
| C<sub>E</sub>, C<sub>G</sub> | Electrolytic capacitor | 10 µF |
| D1, D2 | Switching diode | 1N4148 |
| Q1 | NPN transistor | 2SC1815 |
| — | Signal source, oscilloscope, power supply | Analog Discovery 3 (W1, CH1 and CH2, V+ 5 V) |

## Verification with LTspice

**How it was calculated**: the values in the text come from LTspice transient analyses (maximum step 250 ns), run for 0.3 s per input, reading the Vpp of the output over the last 10 ms.
The time constants were read from the voltage of G for a stepped input (10 mV → 100 mV → 10 mV, 250 ms each). The values without AGC have C<sub>C</sub> set to 1 pF to remove the detector.
The models are the same 2SC1815 substitute as in Chapter 4 of 05-etc (IS = 2 × 10<sup>−14</sup>, BF = 250, VAF = 100, RB = 30 Ω, CJE = 8 pF, CJC = 2 pF, TF = 2 ns) and
the 1N4148 (IS = 2.52 nA, N = 1.752, RS = 0.568 Ω). The decks are `sim/agc.cir`, `sim/agc-step.cir` and `sim/agc-am.cir`.

## Sources

Original work. The idea of AGC and delayed AGC follow standard receiver textbook material
(e.g. [Automatic gain control — Wikipedia](https://en.wikipedia.org/wiki/Automatic_gain_control)).
