---
book: analog-discovery
chapter: 5
id: 5-15
title: Q of a Sallen-Key low-pass filter
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: ddda4a5f072bfbbc746f7d3048c47ec498cce38c
---

# 5-15 Q of a Sallen-Key low-pass filter

A second-order low-pass filter describes its shape near the cutoff with a single number, **Q**. At Q = 0.5 it falls gently, like two stacked RC stages;
at 0.71 (Butterworth) it stays flat and bends at −3 dB; above 1 a peak rises just below f<sub>0</sub>.
4-10 of the Circuits book set Q by the ratio of the two capacitors (gain 1). This exercise uses the same value for every R and every C and
builds the **equal-component form**, where the op amp gain K sets Q. In theory Q = 1/(3 − K): raise K from 1 to 2.5 and Q rises from 0.5 to 2.

Reading Q with Network comes down to one procedure: **the frequency where the phase is −90° is f<sub>0</sub>**, and the gain there divided by the low-frequency gain K is Q.
For a second-order low-pass filter, |H(f<sub>0</sub>)| = K · Q holds exactly.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/circuit/15-sallen-key-q.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Sallen-Key LPF (equal R and C, gain K set by Rf, Rg)
parts:
  V1: sine 1,3 1,5 l=$\mathrm{W1}$
  M1: voltmeter 3,3 3,5 l=$\mathrm{CH1}$
  G1: ground 1,5
  G2: ground 3,5
  R1: resistor 3,3 6,3 10k l=$\mathrm{R_1}$
  R2: resistor 6,3 9,3 10k l=$\mathrm{R_2}$
  C2: capacitor 9,3 9,5 10n l=$\mathrm{C_2}$
  G3: ground 9,5
  C1: capacitor 6,3 6,1 10n l=$\mathrm{C_1}$
  U1: opamp 12,3.25 +up
  Rf: resistor 14,3.25 14,6 10k l=$\mathrm{R_f}$
  Rg: resistor 14,6 14,8 10k l=$\mathrm{R_g}$
  G4: ground 14,8
  M2: voltmeter 16,3.25 16,5.25 l=$\mathrm{CH2}$
  G5: ground 16,5.25
wires:
  - 1,3 -- 3,3
  - 9,3 -| U1.+
  - 6,1 -- 15,1 -- 15,3.25
  - U1.out -- 14,3.25 -- 16,3.25
  - 14,6 -- 10,6
  - 10,6 |- U1.-
spice:
  U1: vp=5 vn=-5
```

</details>

- R<sub>1</sub> = R<sub>2</sub> = 10 kΩ, C<sub>1</sub> = C<sub>2</sub> = 10 nF. f<sub>0</sub> = 1/(2πRC) = **1.59 kHz** (π is pi), and f<sub>0</sub> does not move when K changes
- Gain K = 1 + R<sub>f</sub>/R<sub>g</sub>. Keep R<sub>g</sub> = 10 kΩ and swap R<sub>f</sub> between 0 Ω (jumper), 5.6 kΩ, 10 kΩ and 15 kΩ (the figure shows 10 kΩ)
- C<sub>1</sub> is positive feedback from the output back to the earlier node. The larger K, the stronger this return near f<sub>0</sub>, and the higher Q.
  **At K = 3 (R<sub>f</sub> = 20 kΩ) Q is infinite and the circuit oscillates.** Do not put 20 kΩ or more in for R<sub>f</sub>

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/breadboard/15-sallen-key-q.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery 3 (Rf 10 kΩ)
board: half
parts:
  U1: dip8 @ f15 LM358
  R1: resistor i25 i21 10k
  R2: resistor h21 h17 10k
  C1: capacitor g15 g21 10n cap=right
  C2: capacitor j17 -b17 10n cap=left
  Rf: resistor h16 h15 10k cap=left
  Rg: resistor i16 i12 10k cap=below:-1,0
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [2+, V-, V+, W1, 1+, GND, 1-, 2-]
wires:
  - -b1 -- -t1 black
  - +t15 -- a15 red
  - a16 -- a17 green
  - a18 -- -t18 black
  - AD.2+ -- j15 blue
  - j12 -- -b12 black
  - AD.V- -- j18 purple
  - AD.V+ -- +b20 red
  - +b10 -- +t10 red
  - AD.W1 -- j25 yellow
  - AD.1+ -- h25 orange
  - AD.GND -- -b27 black
  - AD.1- -- -b28 black
  - AD.2- -- -b29 black
```

</details>

- U1 (LM358) is at columns 15 to 18: pin 1 OUT1 (column 15), pin 2 IN1− (column 16), pin 3 IN1+ (column 17), pin 4 V− (column 18).
  The unused second amplifier is made a follower as in 5-6 (pins 6 and 7 shorted, pin 5 to GND) to fix its input
- The + input of the LM358 (column 17) is on the right, so the signal flows **from right to left**: column 25 (W1, CH1) → R<sub>1</sub> → column 21 (the earlier node) →
  R<sub>2</sub> → column 17 (+ input). This way R<sub>2</sub> does not span the output (column 15) and the − input (column 16).
  C<sub>2</sub> goes from column 17 to the bottom − rail, and C<sub>1</sub> returns from column 21 to column 15 (the output) in row g
- R<sub>f</sub> is between column 15 (output) and column 16 (− input); R<sub>g</sub> spans column 16 to column 12, and the black wire at column 12 takes it to the bottom − rail. To change R<sub>f</sub>, plug the new one into `h15` and `h16`.
  For R<sub>f</sub> = 0 Ω use a jumper wire
- CH2 (2+) is at column 15 (`j15`). V− goes from the V− of the AD3 straight into pin 4 (column 18); V+ goes over the red wire at column 10 to the top + rail and into pin 8 (`a15`)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, V− = −5 V. Turn on Master Enable |
| Wavegen | W1: Amplitude 0.2 V, Offset 0 V |
| Network | Start 100 Hz, Stop 10 kHz, Log, Steps 201, Reference: Channel 1. Show the phase as well |
| Cursor | Put a cursor on the point where the phase is −90° and read its frequency (f<sub>0</sub>) and gain |

W1 is 0.2 V so that even at the K = 2.5 peak (5.16 times) the output stays within 1.03 V<sub>p</sub>, far from the output range of the LM358 (down to about 1.5 V below +5 V).

Fig. 3 is the time waveform at f<sub>0</sub> with K = 2.5 (calculated). The output is 5 times the input (K · Q = 2.5 × 2) and lags by exactly 90°.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/scope/15-sallen-key-q.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 K 2.5 at 1.59 kHz, CH2 is 5× input, 90° late
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1.5915kHz 0.2V, range: 100mV/div}
ch2: {wave: sine 1.5915kHz 1V phase -90deg, range: 500mV/div}
measure: [vpp, phase]
```

</details>

CH1 is at 100 mV/div and CH2 at 500 mV/div, a scale five times larger. The waves look the same height, but CH2 is 5 times CH1.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Op amp (two in the package; the first one is used) | LM358 |
| R<sub>1</sub>, R<sub>2</sub> | Resistor (1/4 W) | 10 kΩ each |
| C<sub>1</sub>, C<sub>2</sub> | Film capacitor (103). C0G if ceramic | 10 nF each |
| R<sub>g</sub> | Resistor (1/4 W) | 10 kΩ |
| R<sub>f</sub> | Resistor (1/4 W, swapped) | 0 Ω (jumper wire), 5.6 kΩ, 10 kΩ, 15 kΩ |
| — | Power supply | ±5 V (AD3 Supplies). Dual supplies to run around an input of 0 V |
| — | Instrument | AD3 W1, Scope 1+ (input) and 2+ (output) |

## Values to check

Calculated values (ideal op amp). f<sub>0</sub> = 1.59 kHz, Q = 1/(3 − K).

| R<sub>f</sub> | K (low-frequency gain) | Q | Gain at f<sub>0</sub> (−90°) | Peak |
| --- | --- | --- | --- | --- |
| 0 Ω | 1 (0 dB) | 0.50 | 0.50 times (−6.02 dB) | none |
| 5.6 kΩ | 1.56 (3.86 dB) | 0.69 | 1.08 times (0.70 dB) | none (nearly Butterworth) |
| 10 kΩ | 2 (6.02 dB) | 1.00 | 2.00 times (6.02 dB) | 2.31 times (7.27 dB) at 1.13 kHz |
| 15 kΩ | 2.5 (7.96 dB) | 2.00 | 5.00 times (14.0 dB) | 5.16 times (14.3 dB) at 1.49 kHz |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/graph/15-sallen-key-q.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 K 1 → 2.5 raises Q 0.5 → 2, a peak rises below f0
x: Frequency Hz log 100..10k
y: Gain dB -30..16
lines:
  K 1 (Q 0.50) dB: 20*log10(1/sqrt((1-(x/1.5915k)^2)^2+(x/1.5915k/0.5)^2))
  K 1.56 (Q 0.69) dB: 20*log10(1.56/sqrt((1-(x/1.5915k)^2)^2+(x/1.5915k*1.44)^2))
  K 2 (Q 1.0) dB: 20*log10(2/sqrt((1-(x/1.5915k)^2)^2+(x/1.5915k)^2))
  K 2.5 (Q 2.0) dB: 20*log10(2.5/sqrt((1-(x/1.5915k)^2)^2+(x/1.5915k/2)^2))
notes:
  - mark 1.5915k
```

</details>

What it shows:

- **f<sub>0</sub> (1.59 kHz) does not move for any K.** The point where the phase is −90° is always the same, so reading f<sub>0</sub> from the phase is reliable
- **Q is the gain at f<sub>0</sub> ÷ the low-frequency gain.** For K = 2.5, 14.0 dB − 7.96 dB = 6.0 dB (2 times), so Q = 2. In dB a subtraction does it
- **The higher the Q, the more sensitive it is to part errors.** Since Q = 1/(3 − K), a 5 % error in R<sub>f</sub> at K = 2.5 puts K at 2.43–2.58
  and moves Q over 1.74–2.35, about ±15 %. If the peak height does not match the calculation, first recalculate K from the measured values of R<sub>f</sub> and R<sub>g</sub>
- The equal-component form sets f<sub>0</sub> and Q separately (f<sub>0</sub> by R and C, Q by K). In return, the low-frequency gain is also K.
  If you want a gain of 1, use the form of 4-10 of the Circuits book (Q set by the ratio of the Cs)

## Verification with LTspice

`sim/15-sallen-key-q.cir` runs an AC analysis of Fig. 1 with R<sub>f</sub> stepped through 0.001 Ω, 5.6 kΩ, 10 kΩ and 15 kΩ.
The op amp is the same first-order model as in 5-6 (DC gain 100 dB, GBW 1 MHz; an assumption taken from the LM358's typical values, not a measurement).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Low-frequency gain (10 Hz) | 1, 1.56, 2, 2.5 | 1.000, 1.560, 2.000, 2.500 | Match |
| Frequency at −90° (f<sub>0</sub>) | 1.59 kHz | 1588, 1586, 1584, 1582 Hz | Match (0.2–0.6 % low because of the GBW) |
| Gain at f<sub>0</sub> ÷ K (= Q) | 0.50, 0.69, 1.00, 2.00 | 0.500, 0.694, 1.000, 1.999 | Match |
| Peak at K = 2 | 2.31 times | 2.314 times | Match |
| Peak and its frequency at K = 2.5 | 5.16 times, 1.49 kHz | 5.187 times, 1.48 kHz | Match |

</details>

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Network section).
See also: [Sallen–Key topology (Wikipedia)](https://en.wikipedia.org/wiki/Sallen%E2%80%93Key_topology)
