---
book: analog-discovery
chapter: 10
id: 10-3
title: PSRR of a regulator
tier: 200
source: 自作 (値の目安は TI LM340 のデータシート、計器の操作は Digilent の Using the Network Analyzer)
board: BB
ja: 41da78224cebd90dc5c1312846fcd33e0c2ca650
---

# 10-3 PSRR of a regulator

After the smoothing of 10-2 there is usually a three-terminal regulator. How much the regulator reduces, at its output, the ripple left on its input is called
**PSRR** (Power Supply Rejection Ratio; Ripple Rejection in datasheets).
It is the ratio of the input ripple amplitude v<sub>in</sub> to the ripple leaking to the output v<sub>out</sub>, in dB: PSRR = 20 log₁₀(v<sub>in</sub> / v<sub>out</sub>).
The 7805 datasheet (TI LM340) gives 80 dB at 120 Hz (typical). That is 1/10,000.

In this exercise a small sine wave from W1 of the AD3 is added to the input of the 7805 of 5-3 of the circuits book, and **Network** sweeps the ratio of the input (CH1) to the output (CH2)
from 10 Hz to 100 kHz. The gain (CH2 / CH1) that Network gives is −PSRR as it is.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/circuit/03-psrr.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 W1 ripple added at the 7805 input, ratio to output
parts:
  W1: sine 2,1 2,3 l=$\mathrm{W1}$
  G1: ground 2,3
  R3: resistor 3,1 5,1 150
  C3: ecap 7,4 7,1 100u
  VP: vsource 3,4 3,6 5
  VM: vsource 3,6 3,8 5
  G2: ground 2,6
  R1: resistor 4,4 6,4 100
  C1: capacitor 8,4 8,8 0.33u
  M1: voltmeter 11,4 11,8 l=$\mathrm{CH1}$
  U1: regulator 13,4 7805
  C2: capacitor 15,4 15,8 0.1u
  R2: resistor 17,4 17,8 1k
  M2: voltmeter 19,4 19,8 l=$\mathrm{CH2}$
wires:
  - 2,1 -- 3,1
  - 5,1 -- 7,1
  - 3,4 -- 4,4
  - 6,4 -- 7,4 -- 8,4 -- 11,4 -- U1.in
  - 3,6 -- 2,6
  - U1.out -- 15,4 -- 17,4 -- 19,4
  - U1.gnd -- 13,8
  - 3,8 -- 8,8 -- 11,8 -- 13,8 -- 15,8 -- 17,8 -- 19,8
style:
  grid: on
  pitch: 1.2
```

</details>

- V<sub>P</sub> and V<sub>M</sub> are V+ (+5 V) and V− (−5 V) of the AD3's Supplies. As in 5-3, **the GND of the 7805 goes to V−**,
  making the input V+ − V− = 10 V. The 7805 needs about 2 V between input and output, so the AD3's 5 V alone cannot run it
- R1 (100 Ω (ohms)) separates the input supply from the point where the ripple is added. The output impedance of V+ is nearly 0 Ω, so without R1 the ripple of W1 would be
  absorbed by V+ and would not appear on the input. The input current of the 7805 (5 mA of output + about 5 mA of quiescent current) drops 1 V, so the input is 9 V
- W1 adds the sine wave to the input through R3 (150 Ω) and C3 (100 µF (microfarads)). C3 blocks DC, and R3 keeps the current of W1 at 1 V ÷ 150 Ω ≈ 6.7 mA or less
- C1 (0.33 µF) and C2 (0.1 µF) are the values the datasheet puts on the input and the output. R2 (1 kΩ) is a 5 mA load
- CH1 is the input of the 7805 and CH2 the output. Both are read differentially with 1− and 2− on V− (the AD3's Scope has differential inputs)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/breadboard/03-psrr.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Bottom red rail V+, blue rail V− (7805 GND)
board: half
parts:
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [V+, V-, W1, 1+, 2+, 1-, 2-]
  U1: regulator/to220 f15 f16 f17 7805
  R3: resistor f4 f8 150
  C3: capacitor/electrolytic i11(+) i8(-) 100uF v=16V
  R1: resistor g7 g11 100
  C1: capacitor i15 i16 0.33uF cap=left
  C2: capacitor g16 g17 0.1uF cap=right
  R2: resistor i17 i21 1k
wires:
  - AD.V+ -- +b1 red
  - AD.V- -- -b2 black
  - AD.W1 -- j4 green
  - AD.1+ -- j15 orange
  - AD.2+ -- j17 yellow
  - AD.1- -- -b24 black
  - AD.2- -- -b26 black
  - +b7 -- j7 red
  - h11 -- h15 orange
  - j16 -- -b16 black
  - j21 -- -b21 black
```

</details>

- The 7805 (TO-220), with the printed face toward you, is IN, GND, OUT from the left. Plug its pins into f15–f17 of the lower block (the body sticks out over the gap)
- V+ (red) goes to the bottom red rail and V− (black) to the bottom blue rail. The bottom blue rail is the GND of the 7805 (V−), and 1− and 2− go here too
- R1 runs from the red rail (column 7) to column 11. An orange wire joins column 11 to IN in column 15. C3 has + in column 11 and − in column 8, and goes through R3 (columns 4–8) to W1 (column 4)
- C1 goes between IN and GND (columns 15 and 16) and C2 between GND and OUT (columns 16 and 17), right below the pins. R2 runs from OUT to column 21, and column 21 goes to the blue rail
- The current is about 10 mA, within the range of the breadboard (200 mA per hole). The sweep goes up to 100 kHz, inside 3 MHz

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = +5 V, V− = −5 V (turn both on; V− may come first or last) |
| Network | Start 10 Hz, Stop 100 kHz, Log, Steps 100 (rough guide). Wavegen on W1, Amplitude 1 V, Offset 0 V. Reference is CH1 |
| Scope range (inside Network) | CH1 is 0.4 V<sub>p</sub> on 9 V DC, CH2 tens of µV on 5 V. Both are read together with the DC, so both on the 50 V range (rough guide) |
| Time (inside Network) | If the reading wobbles at low frequencies, increase the periods per point (Periods) or the averaging (rough guide) |

First check the DC voltages with Scope. If CH1 is about 9 V and CH2 about 5 V, the 7805 is working.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/scope/03-psrr.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 1 kHz added, CH1 swings, CH2 looks flat
time: 500us/div
trigger: ch1 rising 9V
ch1: {wave: sine 1kHz 0.4V offset 9V, range: 2V/div, position: -3div}
ch2: {wave: dc 5V, range: 2V/div, position: -3div}
measure: [vpp, avg]
```

</details>

Fig. 3 shows the input and the output at the same 2 V/div scale (calculated). CH1 swings 0.8 Vpp on top of 9 V, and CH2 looks like a flat 5 V.
The ripple leaking to the output is about 40 µV, less than 1/10,000 of one Scope division. **Network reads a size that cannot be seen in the time waveform
by picking out only the sweep frequency (adding up only the components at the same frequency).** That is why PSRR is measured with Network, not with Scope.

The Network screen draws the gain (CH2 / CH1) in dB. The expected line is Fig. 4.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/graph/03-psrr.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Gain CH2/CH1, −81 dB low, shallower above 2 kHz
x: Frequency Hz log 10..300k
y: Gain dB -90..-30
lines:
  Model (LTspice) dB:
    - 10 -81.0
    - 120 -81.0
    - 300 -80.9
    - 1k -80.0
    - 3k -75.9
    - 10k -66.9
    - 30k -57.5
    - 100k -46.9
    - 300k -36.7
  Datasheet (1 A) dB:
    - 100 -81
    - 1k -76
    - 10k -67
    - 100k -49
notes:
  - mark 120
  - mark 10k
  - mark 100k
```

</details>

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Three-terminal regulator (TO-220) | 7805 (LM7805 or similar) |
| R1 | Resistor (1/4 W) | 100 Ω (10 mW dissipated) |
| R2 | Resistor (1/4 W) | 1 kΩ (5 mA load, 25 mW dissipated) |
| R3 | Resistor (1/4 W) | 150 Ω (limits the current of W1) |
| C1 | Ceramic capacitor (334) | 0.33 µF |
| C2 | Ceramic capacitor (104) | 0.1 µF |
| C3 | Electrolytic capacitor (16 V) | 100 µF (+ toward the 7805 input. The input is +4 V as seen from the AD3's GND) |
| — | Power supply | 10 V between V+ and V− of the AD3. The 7805 needs about 2 V between input and output and does not run on 5 V |
| — | Instruments | AD3 Supplies (V+, V−), Wavegen (W1), Network (CH1 = input, CH2 = output) |

## Values to check

Calculated. The 7805 is a model matched to Figure 5 (Ripple Rejection) and Figure 7 (Output Impedance) of the TI LM340 datasheet (assumption; see the LTspice section below).
The datasheet figures are drawn at an output of 1 A, unlike the 5 mA of this exercise. Real numbers change with the part and the current, so read the numbers in the table as rough guides.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| DC of CH1 (input) | 9.0 V | R1 drops 100 Ω × 10 mA = 1 V |
| DC of CH2 (output) | 5.0 V | the 7805 is working |
| Input ripple (amplitude of CH1) | 0.40 V (up to 1 kHz), 0.25 V (10 kHz), 32 mV (100 kHz) | at high frequencies C1 absorbs it and it gets smaller. The ratio is divided by CH1, so it is not thrown off |
| Gain (CH2/CH1) at 120 Hz | **−81 dB** (PSRR 81 dB) | the datasheet gives 80 dB (typical), 62 dB (LM7805 minimum) |
| Gain at 10 kHz | −67 dB | it becomes shallower from about 2 kHz, because the gain of the internal error amplifier falls with frequency |
| Gain at 100 kHz | −47 dB | 34 dB worse than at 120 Hz (about 50 times more ripple leaks) |
| Output ripple | 36 µV (120 Hz), 145 µV (100 kHz) | a size that cannot be seen in the Scope time waveform |

- **The ripple is 120 Hz in 60 Hz regions and 100 Hz in 50 Hz regions** (10-1). The line of Fig. 4 is flat around there, so read 81 dB in either region
- At −80 dB the output is only 36 µV, close to the floor of the AD3's Network (where noise makes the reading wobble) (rough guide). If the reading stops around −70 dB and wobbles, that is the floor,
  not the value of the 7805. In that case compare from 10 kHz up (where the output exceeds 100 µV)
- The noise of a switching supply (10-6) is at tens to hundreds of kHz. As Fig. 4 shows, the 7805 suppresses only about 50 dB there, so
  even with a linear regulator after a switching supply, the high-frequency noise remains (10-7)
- Narrowing the difference between the 7805's input and output below 2 V makes the PSRR fall sharply. Compare with V+ lowered to 4 V (input 7 V) to see it

## Verification with LTspice

`sim/03-psrr.cir` runs an AC analysis of Fig. 1 (the DC operating point is in `sim/03-psrr-op.cir`). The inside of the 7805 is not built in SPICE; it is a model matched to the datasheet figures (assumption):
it outputs the input ripple lowered by 81 dB and increases the leakage at 20 dB/dec above 2 kHz. The output impedance is 8 mΩ and 0.32 µH (in parallel with 1.2 Ω), and the quiescent current is 5 mA.
What LTspice checked is how much the injection circuit (R1, R3, C1, C3) puts on the input and whether the model matches the figures, not the values of the 7805 itself.

<details><summary>Results table</summary>

| Item | Number in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Input DC | 9.0 V (10 mA) | 9.00 V (10.0 mA) | agrees |
| Input ripple at 120 Hz, 10 kHz, 100 kHz | 0.40 V, 0.25 V, 32 mV | 0.399 V, 0.251 V, 32.1 mV | agrees |
| Current of W1 (maximum) | 6.7 mA or less | 6.67 mA (1 MHz) | agrees |
| Gain at 120 Hz | −81 dB | −81.0 dB | model (datasheet 80 dB) |
| Gain at 10 kHz | −67 dB | −66.9 dB | model (datasheet about −67 dB) |
| Gain at 100 kHz | −47 dB | −46.9 dB | model (datasheet about −49 dB; 2 dB shallower) |
| Output ripple at 120 Hz, 100 kHz | 36 µV, 145 µV | 35.6 µV, 145 µV | agrees |

</details>

## Sources

Original work. The rough values of PSRR and output impedance are from the table in section 6.5 and Figures 5 and 7 of the [TI LM340 / LM7805 datasheet (SNOSBT0L)](https://www.ti.com/lit/ds/symlink/lm340.pdf).
The instrument names and operations are from Digilent's [Using the Network Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-network-analyzer).
