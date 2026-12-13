---
book: circuits
chapter: 9
id: 9-11
title: Comparing Diode Detection and Transistor Detection
tier: 200
source: 自作
board: BB
ja: f06a0db3bebe05f5b947d8697b42fc6fb81ae444
---

# 9-11 Comparing Diode Detection and Transistor Detection

Compare two ways of **detection**, taking the sound out of an AM radio wave: the **diode detection** of the germanium radio of 9-2,
and **transistor detection**, which detects with the bend of the base-emitter junction of a transistor and amplifies at the same time.
Make **the same AM test signal** (carrier 100 kHz, tone 1 kHz, modulation depth 50 %) with W1 of the Analog Discovery (AD),
and measure the size and distortion of the output for a weak input and a strong input.

The conclusion first. **With a weak input, transistor detection gives a sound about 660 times larger;
with a strong input, diode detection gives a much cleaner sound.** Which part of the detection curve
is in use decides this difference.

- **Square-law and linear detection**: the current of a diode grows exponentially with voltage. While the input is small
  (a few tens of mV or less for germanium), only the square term at the head of the exponential acts, and the output is proportional to
  **the square of the input** (square-law detection). When the input is large enough, the diode charges C only at the peaks of the carrier,
  and the output **traces the envelope (the outline of the amplitude) as it is** (linear detection)
- **Square-law detection distorts**: if the envelope is A(1 + m sin ωt (ω is omega)), its square is
  A²(1 + m²/2 + 2m sin ωt − (m²/2) cos 2ωt). The ratio of the double tone (2ω) to the tone (ω) is
  **m/4**. With a modulation depth m = 50 %, this is **12.5 %** second-order distortion. This is the same for a diode and
  for a transistor
- **Transistor detection**: bias the base of a 2SC1815 slightly forward (collector current
  about 0.094 mA), and put the carrier on the base. The collector current is an exponential function of V<sub>BE</sub>,
  I<sub>C</sub> ∝ exp(V<sub>BE</sub>/26 mV), so square-law detection happens just as in a diode.
  The difference is that the change of that current is **turned into a voltage by the 22 kΩ collector resistor**, so it is
  amplified greatly together with the detection
- **Transistor detection swings to the limits with a strong input**: when the carrier amplitude is many times 26 mV,
  the current grows by orders of magnitude at the peaks of the envelope and falls to almost 0 at the troughs. The collector voltage goes back and forth between 0.6 V (saturation) and
  5 V (cutoff), and the sound is crushed to nearly a square wave

**Method of calculation**: the values below are calculated values found by solving the diode equation I = I<sub>S</sub>(exp(V/(n V<sub>T</sub>)) − 1)
(as an equivalent of the 1N60, saturation current I<sub>S</sub> = 0.5 µA, ideality factor n = 1.2) and
the transistor equation I<sub>C</sub> = I<sub>S</sub> exp(V<sub>BE</sub>/V<sub>T</sub>) with steps finer than 1 µs.
V<sub>T</sub> = 25.85 mV is the thermal voltage at room temperature (kT/q). The distortion factor (THD) is the ratio of the tones at 2 to 5 times (harmonics) to the 1 kHz of the output.

## Schematic

### Diode detection

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/circuit/11-detector-comparison-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Diode detection, D1 detects W1 AM, CH2 vs CH1
parts:
  W1: sine 2,3 2,5 l=$\mathrm{W1}$
  GW: ground 2,5
  M2: voltmeter 4,3 4,5 l=$\mathrm{CH2}$
  G2: ground 4,5
  D1: diode 5,3 8,3 1N60
  C1: capacitor 10,3 10,5 10n
  GC: ground 10,5
  R1: resistor 12,3 12,5 10k
  GR: ground 12,5
  M1: voltmeter 14,3 14,5 l=$\mathrm{CH1}$
  G1: ground 14,5
wires:
  - 2,3 -- 4,3
  - 4,3 -- 5,3
  - 8,3 -- 10,3
  - 10,3 -- 12,3
  - 12,3 -- 14,3
style:
  pitch: 1.2
```

</details>

- The same form as the detector of the germanium radio of 9-2. **No bias is applied** (no trick of passing DC to sit on
  the knee, as in 9-3). This is to see the bend of the diode itself
- The time constant of the load C1 (10 nF) ∥ R1 (10 kΩ) is **100 µs**. It is well longer than the carrier period of 10 µs
  (little discharge between peaks) and shorter than the tone period of 1 ms. The upper limit for following the envelope of modulation depth m is
  √(1 − m²)/(2π (π is pi) f<sub>m</sub> m) = 0.866/(2π × 1 kHz × 0.5) ≈ **276 µs**, and 100 µs is
  inside it (the "diagonal clipping", where the output is left behind by the envelope at the troughs, does not occur)

### Transistor detection

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/circuit/11-detector-comparison-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Transistor detection at base, amplified at collector
parts:
  VCC: vcc 5,1 5V
  R1: resistor 5,1 5,4 68k
  R2: resistor 5,4 5,6 18k
  G2: ground 5,6
  RC: resistor 7,1 7,3 22k
  Q1: npn 7,4
  CIN: capacitor 5,4 3,4 0.1u
  W1: sine 1,4 1,6 l=$\mathrm{W1}$
  M2: voltmeter 3,4 3,6 l=$\mathrm{CH2}$
  G4: ground 3,6
  RE: resistor 7,6 7,8 4.7k
  G3: ground 7,8
  CE: capacitor 9,6 9,8 100u
  CC: capacitor 11,3 11,5 2.2n
  GC: ground 11,5
  M1: voltmeter 14,3 14,5 l=$\mathrm{CH1}$
  G5: ground 14,5
wires:
  - 5,1 -- 7,1
  - 1,4 -- 3,4
  - 1,6 -- 3,6
  - 5,4 -- Q1.B
  - 7,3 -- Q1.C
  - 7,3 -- 11,3
  - 11,3 -- 14,3
  - Q1.E -- 7,6
  - 7,6 -- 9,6
  - 7,8 -- 9,8
notes:
  - text 7.5,4.7 small left: 2SC1815
style:
  pitch: 1.2
```

</details>

`+5V` is the power output V+ of the AD (set to 5 V in Supplies of WaveForms). The form is the same as the
common-emitter amplifier of 2-3, with only the values changed for detection.

- **Operating point**: the divider of R1 and R2 gives V<sub>B</sub> = 5 V × 18k/86k ≈ **1.05 V**.
  V<sub>E</sub> ≈ 1.05 − 0.61 ≈ 0.44 V, I<sub>C</sub> ≈ 0.44 V / 4.7 kΩ ≈ **0.094 mA**.
  V<sub>C</sub> = 5 − 0.094 mA × 22 kΩ ≈ **2.93 V**. The current is cut to 1/10 of 2-3 (0.93 mA),
  to use it where the bend of V<sub>BE</sub>–I<sub>C</sub> acts
- **CE (100 µF) passes both the carrier and the tone**. The emitter voltage does not move even at the tone period,
  and the carrier on the base swings V<sub>BE</sub> as it is. At DC, on the other hand, RE acts, so
  the average collector current is held at 0.094 mA (only for changes slower than RE × CE = 0.47 s)
- **CC (2.2 nF) drops the carrier**. RC × CC = 48 µs; the 1 kHz tone almost passes
  (−0.4 dB), and what is left of the 100 kHz becomes about 1/30
- **The output is inverted**. The larger the envelope, the more collector current, and the lower V<sub>C</sub>
- CH1 looks at the collector with **DC coupling**, so that the operating point (about 2.9 V) and the upper and lower ends where it swings to the limits
  (0.6 V and 5 V) can be read on the screen

## Wiring diagram

Build the two detectors separately. Move W1 and CH1 and CH2 of the AD to the circuit being measured.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/breadboard/11-detector-comparison-1.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 3 Diode detector, W1 and CH2 col 5, CH1 col 10
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, 2+, W1, 2-, 1-, 1+]
  D1: diode c5(A) c10(K) 1N60
  C1: capacitor/ceramic b10 b13 10n
  R1: resistor d10 d17 10k
wires:
  - AD.GND -- -t2 black
  - AD.W1 -- a5 yellow
  - AD.2+ -- b5 blue
  - AD.2- -- -t7 black
  - AD.1+ -- a10 orange
  - AD.1- -- -t9 black
  - a13 -- -t13 black
  - a17 -- -t17 black
```

</details>

- **Input (column 5)**: insert W1 (yellow) in `a5` and 2+ of CH2 (blue) in `b5`. The anode of D1 is also in the same column (`c5`)
- **Output (column 10)**: the cathode of D1 (`c10`, the striped side), the left pin of C1 (`b10`) and the left pin of R1 (`d10`) are in the same column.
  Insert 1+ of CH1 (orange) in `a10`
- The right pin of C1 (column 13) and the right pin of R1 (column 17) go to the upper − rail (GND) by black wires
- GND, 2− and 1− (black) of the AD also go to the upper − rail. This circuit does not use the power supply

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/breadboard/11-detector-comparison-2.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 4 Transistor detector, W1 and CH2 col 5, CH1 col 20
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, 2+, W1, 2-, 1-, 1+]
  R1: resistor b3 b9 68k shift=down
  R2: resistor c9 c13 18k
  RC: resistor b15 b20 22k
  Q1: transistor e19(B) e20(C) e21(E) 2SC1815 cap=below
  CIN: capacitor/ceramic d5 d9 0.1u
  RE: resistor a21 -t21 4.7k cap=right
  CE: capacitor/electrolytic b21(+) b29(-) 100uF v=16V
  CC: capacitor/ceramic c20 c23 2.2n cap=right
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - AD.W1 -- a5 yellow
  - AD.2+ -- b5 blue
  - AD.2- -- -t7 black
  - AD.1+ -- a20 orange
  - AD.1- -- -t12 black
  - +t3 -- a3 red
  - a13 -- -t13 black
  - e9 -- d19 orange [v10]
  - +t15 -- a15 red
  - a23 -- -t23 black
  - a29 -- -t29 black
```

</details>

The same layout as the breadboard of 2-3, with the values changed for detection and CC added. 5 V goes from V+ of the AD (red) to the upper + rail.

- **Q1 is in the upper block** (`e19` B, `e20` C, `e21` E)
- **Input (column 5)**: W1 (yellow) in `a5`, 2+ of CH2 (blue) in `b5`. CIN (0.1 µF) bridges from column 5 to column 9
- **Base (column 9)**: the bottom end of R1, the top end of R2 and the right pin of CIN. One orange wire (`e9`–`d19`) goes to B of Q1
- **Collector (column 20)**: the bottom end of RC (`b20`), the left pin of CC (`c20`) and C of Q1 (`e20`). Insert 1+ of CH1 (orange) in `a20`.
  The right pin of CC (column 23) goes to the − rail by a black wire
- **Emitter (column 21)**: RE is inserted vertically to the − rail, and the + side of CE is in the same column. The − side of CE (column 29) goes to the − rail
- GND, 2− and 1− (black) of the AD go to the upper − rail

## Instrument settings

Only the Analog Discovery is used. The carrier is 100 kHz and the tone 1 kHz; both waveforms can be seen on the oscilloscope (10 MHz or less), and the AM modulation of W1 can make the test signal.

| Instrument | Setting |
| --- | --- |
| Supplies | V+ at 5 V (Fig. 2 only) |
| Wavegen (W1) | Modulation. Carrier: Sine 100 kHz, Offset 0 V. AM: Sine 1 kHz, Index 50 %. Amplitude 20 mV (40 mVpp) for the weak input, 1 V (2 Vpp) for the strong input |
| Scope | CH2 = input (W1), CH1 = detector output. Both DC coupled. Time 200 µs/div, trigger on the rising edge of CH1 (falling edge for Fig. 8 only). The vertical ranges are the values written under the screens of Figs. 5–8 |
| For the weak input | Average about 16 times. The output of Fig. 1 is under 1 mVpp and easily buried in noise |

Move the same W1 settings between the inputs of Fig. 1 and Fig. 2 (do not connect the two circuits at the same time).

## Instrument screen

Four screens: the two detectors with a weak input and a strong input. CH2 (input) is the expression of the generator, and CH1 (output) is
made by passing that CH2 through the detection operations.

- Diode, weak input (Fig. 5): the square expression (`ch2 * ch2`) smoothed by an RC of 100 µs
- Diode, strong input (Fig. 7): subtract the forward voltage (about 0.25 V), charge at the peaks and discharge in 100 µs (`peak`)
- Transistor (Figs. 6 and 8): multiply the exponential of the collector current exp((V<sub>in</sub> − ΔV (Δ is delta))/25.85 mV) by 22 kΩ,
  and smooth it with an RC of 48 µs. ΔV is the rise of the emitter that holds the average current at 0.094 mA
  (4 mV for the weak input, 1.213 V for the strong input). The strong input is an approximation that limits the peaks of the current at about 1.8 mA
  (40 V worth across 22 kΩ) and cuts V<sub>C</sub> at 0.6 V (saturation)

### Weak input (carrier 20 mV)

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/scope/11-detector-comparison-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 5 Diode, weak input — output under 1mVpp
time: 200us/div
trigger: ch1 rising 0.46mV
ch2: {wave: "= 20mV * (1 + 0.5 * sin(2 * pi * 1kHz * t)) * sin(2 * pi * 100kHz * t)", range: 20mV/div, position: 2.5div}
ch1: {wave: "= 2.05 * (20mV * (1 + 0.5 * sin(2 * pi * 1kHz * t)) * sin(2 * pi * 100kHz * t))^2 / 1V | rc 100us", range: 200uV/div, position: -3.5div}
measure: [vpp, avg, freq]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/scope/11-detector-comparison-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 6 Transistor, weak input — about 0.66Vpp, inverted
time: 200us/div
trigger: ch1 rising 2.91V
ch2: {wave: "= 20mV * (1 + 0.5 * sin(2 * pi * 1kHz * t)) * sin(2 * pi * 100kHz * t)", range: 20mV/div, position: 2.5div}
ch1: {wave: "= 5V - min(2.07V * exp((20mV * (1 + 0.5 * sin(2 * pi * 1kHz * t)) * sin(2 * pi * 100kHz * t) - 4mV) / 25.85mV), 40V) | rc 48us", range: 200mV/div, position: -16.25div}
measure: [vpp, avg]
```

</details>

### Strong input (carrier 1 V)

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/scope/11-detector-comparison-3.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 7 Diode, strong input — traces the envelope
time: 200us/div
trigger: ch1 rising 0.76V
ch2: {wave: "= 1V * (1 + 0.5 * sin(2 * pi * 1kHz * t)) * sin(2 * pi * 100kHz * t)", range: 1V/div, position: 2.5div}
ch1: {wave: = 1V * (1 + 0.5 * sin(2 * pi * 1kHz * t)) * sin(2 * pi * 100kHz * t) | offset -0.25V | clip 0V | peak 100us, range: 500mV/div, position: -4div}
measure: [vpp, avg, freq]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/scope/11-detector-comparison-4.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 8 Transistor, strong input — slams between 0.6V and 5V
time: 200us/div
trigger: ch1 falling 2.8V
ch2: {wave: "= 1V * (1 + 0.5 * sin(2 * pi * 1kHz * t)) * sin(2 * pi * 100kHz * t)", range: 1V/div, position: 2.5div}
ch1: {wave: "= 5V - min(2.07V * exp((1V * (1 + 0.5 * sin(2 * pi * 1kHz * t)) * sin(2 * pi * 100kHz * t) - 1.213V) / 25.85mV), 40V) | rc 48us | clip 0.6V 5V", range: 1V/div, position: -4div}
measure: [vpp, avg, freq]
```

</details>

## Values to check

Calculated values. The input is the AM of W1 (carrier 100 kHz, tone 1 kHz, modulation depth 50 %).

| Input (carrier amplitude) | Detection | Output tone (1 kHz amplitude) | Output Vpp | Output DC | Distortion factor (THD) |
| --- | --- | --- | --- | --- | --- |
| 20 mV (40 mVpp) | Diode (Fig. 5) | 0.41 mV | About 0.70 mVpp | About 0.46 mV | About 10 % (second order) |
| 20 mV (40 mVpp) | Transistor (Fig. 6) | 0.27 V | About 0.66 Vpp | About 2.85 V | About 13 % |
| 1 V (2 Vpp) | Diode (Fig. 7) | 0.46 V | About 1.02 Vpp | About 0.72 V | About 1 % |
| 1 V (2 Vpp) | Transistor (Fig. 8) | 2.6 V (fundamental) | About 4.40 Vpp | About 3.56 V | About 53 % |

- **The ratio of the outputs for the weak input is about 660** (0.27 V / 0.41 mV). Transistor detection is larger because it turns the change of current of square-law detection
  into a voltage across 22 kΩ. With the 0.41 mV of diode detection,
  a crystal earphone will hardly sound
- The distortion for the weak input is **10–13 % for both**, close to the m/4 = 12.5 % of square-law detection
  (in the waveforms of Figs. 5 and 6, the peaks are sharper than the troughs)
- **For the strong input, the diode gives 1 % and the transistor 53 %**. The diode traces a line about 0.25 V below the envelope (0.5–1.5 V),
  and the output tone is almost the same as the 0.5 V amplitude of the input envelope.
  The transistor sticks at saturation (0.6 V) near the peaks of the envelope and at cutoff (5 V) near the troughs
- Raising the input 50 times from 20 mV to 1 V makes the diode output about 1,100 times larger (0.41 mV → 0.46 V),
  and the transistor output about 10 times larger (0.27 V → 2.6 V). **The diode is square-law where the signal is weak (low sensitivity),
  and the transistor flattens where it is strong**. At 0.1 V in between, the diode gives 15 mV (15 % distortion) and
  the transistor 2.3 V (30 % distortion), right where the two weak points swap (in LTspice the transistor gives 2.1 V, 20 % distortion)
- Real radios combine the two. They amplify the high frequency before detection and **hand the diode a large enough
  carrier** (the two-transistor radio of 9-9, the superheterodyne of 9-10), or, as in 9-3,
  pass DC through the diode to sit on the knee

## Verification with LTspice

The decks are `sim/11-detector-diode.cir` (Fig. 1) and `sim/11-detector-transistor.cir` (Fig. 2). The AM of W1 is made with an expression voltage source
(carrier 100 kHz, tone 1 kHz, modulation depth 50 %), and the 1 kHz component and the harmonics at 2 to 5 times were counted from the two periods of 4–6 ms.
The diode has the same I<sub>S</sub> = 0.5 µA, n = 1.2 as the equation in the text. The transistor is the same 2SC1815 substitute model as 9-25
(IS = 2 × 10<sup>−14</sup>, BF = 250, VAF = 100, RB = 30 Ω, CJE = 8 pF, CJC = 2 pF, TF = 2 ns). They are assumptions made from rough guides, not measured values.
For transistor detection, the DC takes RE × CE = 0.47 s to settle, so the emitter voltage was given at several points with .ic,
the point where the average current through CE is 0 was searched for, and the waveform at that point was read.

<details><summary>Results table</summary>

| Input | Detection | Calculated value in the text (tone amplitude, DC, distortion factor) | LTspice | Verdict |
| --- | --- | --- | --- | --- |
| 20 mV | Diode | 0.41 mV, 0.46 mV, about 10 % | 0.41 mV, 0.51 mV, 10.2 % | Agrees |
| 20 mV | Transistor | 0.27 V, 2.85 V, about 13 % | 0.278 V, 2.82 V, 12.6 % (operating point V<sub>C</sub> 2.93 V, I<sub>C</sub> 0.094 mA) | Agrees |
| 0.1 V | Diode | 15 mV, about 15 % | 14.6 mV, 14.8 % | Agrees |
| 0.1 V | Transistor | 2.3 V, about 30 % | 2.11 V, 20 % | Close (about 10% smaller, with less distortion) |
| 1 V | Diode | 0.46 V, 0.72 V, about 1 % | 0.46 V, 0.76 V, 1.0 % | Agrees |
| 1 V | Transistor | 2.6 V, 3.56 V, about 53 % | 2.36 V, 3.39 V, 40 % (V<sub>C</sub> is 0.68–5.0 V) | Close (the same flattened shape. The distortion factor is 40–53 % from the difference in approximation) |
| Ratio of outputs for the weak input | | About 660 | About 680 (0.278 V / 0.41 mV) | Agrees |

</details>

For transistor detection with the strong input, the approximation in the text set the rise of the emitter at 1.213 V, but the point where the average current balances in LTspice was
about 0.66 V (0.47 V for the weak input). The loudness of the tone and the look of the flattening are close, so the conclusion (with a strong input the diode is cleaner) does not change.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| D1 | Germanium diode | 1N60 |
| C1 | Ceramic capacitor | 10 nF |
| R1 (Fig. 1) | Resistor (1/4 W) | 10 kΩ |
| R1 (Fig. 2) | Resistor (1/4 W) | 68 kΩ |
| R2 | Resistor (1/4 W) | 18 kΩ |
| RC | Resistor (1/4 W) | 22 kΩ |
| RE | Resistor (1/4 W) | 4.7 kΩ |
| CIN | Ceramic capacitor | 0.1 µF |
| CC | Ceramic capacitor | 2.2 nF |
| CE | Electrolytic capacitor | 100 µF |
| Q1 | NPN transistor | 2SC1815 |
| — | Signal source, oscilloscope, power supply | Analog Discovery (W1, CH1 and CH2, V+ 5 V) |

## Sources

Original work.
The distortion of square-law detection (m/4) and the condition for an RC load to follow the envelope (time constant ≤ √(1 − m²)/(ω<sub>m</sub> m)) are
textbook results of AM detection (for example, [Envelope detector — Wikipedia](https://en.wikipedia.org/wiki/Envelope_detector)).
