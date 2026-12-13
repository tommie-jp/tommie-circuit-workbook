---
book: analog-discovery
chapter: 9
id: 9-15
title: Crossover distortion of a push-pull stage by FFT
tier: 200
source: 自作 (計器の操作は Digilent の Using the Spectrum Analyzer)
board: BB
ja: 9213e66f07023e581b32eee1109d6c0bb9eba911
---

# 9-15 Crossover distortion of a push-pull stage by FFT

In the class B push-pull stage of 2-10 of the circuits book (emitter followers of a 2SC1815 and a 2SA1015 placed back
to back), neither transistor conducts while the input stays within about ±0.7 V, and the output sticks at 0 V. This is
**crossover distortion**. In 2-10 the shape was viewed on the oscilloscope. Here the output of the same circuit goes
through **Spectrum** (FFT), checking with numbers that the distortion lines up as **odd harmonics** and that the share
of distortion (THD) grows as the input gets smaller.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/circuit/15-crossover-fft.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Class B push-pull (as 2-10), CH2 input, CH1 output
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [V-, 1+, V+, 2+, W1, 2-, 1-, GND]
  Q1: npn 10,4 2SC1815
  Q2: pnp 10,7 2SA1015
  RL: resistor 12,5.5 12,7.5 100
  G1: ground 12,7.5
  G2: ground 4,9
wires:
  - AD.V- -| 14,9
  - 14,9 -| Q2.C
  - AD.1+ -| 13,5.5
  - AD.V+ -| Q1.C
  - AD.2+ -| 8,5.5
  - AD.W1 -| 7.5,5.5
  - 7.5,5.5 -- 8,5.5
  - 8,5.5 -- 8.5,5.5
  - 8.5,5.5 |- Q1.B
  - 8.5,5.5 |- Q2.B
  - Q1.E -| 11,5.5
  - Q2.E -| 11,5.5
  - 11,5.5 -- 12,5.5
  - 12,5.5 -- 13,5.5
  - AD.2- -| 4,9
  - AD.1- -| 4,9
  - AD.GND -| 4,9
style:
  pitch: 1.2
```

</details>

- V+ (+5 V) and V− (−5 V) come from the Supplies of the AD3. Q1 (NPN) handles the positive half cycle, Q2 (PNP) the
  negative one
- W1 goes straight into both bases. CH2 (2+) is the input, CH1 (1+) the output (the top of RL, 100 Ω (ohms)). 1− and
  2− are on GND
- The channel assignment in the figure (CH2 on the input) follows the wiring of 2-10

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/breadboard/15-crossover-fft.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery (layout as in 2-10)
board: half
parts:
  Q1: transistor c10(B) c11(C) c12(E) 2SC1815
  Q2: transistor h10(B) h11(C) h12(E) 2SA1015
  RL: resistor a12 -t12 100
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V-, V+, GND, 2-, 2+, W1, 1+, 1-]
wires:
  - AD.V- -- -b1 purple
  - AD.V+ -- +t2 red
  - AD.GND -- -t3 black
  - AD.2- -- -t5 black
  - AD.2+ -- a7 blue
  - AD.W1 -- a8 yellow
  - AD.1+ -- a15 orange
  - AD.1- -- -t16 black
  - e7 -- e8 blue
  - b8 -- b10 yellow
  - +t11 -- a11 red
  - e10 -- f10 yellow
  - e12 -- f12 orange
  - b12 -- b15 orange
  - j11 -- -b11 purple
```

</details>

The same layout as 2-10, so no rebuilding is needed. The orientation of Q1 and Q2 and the wire colors are as explained
in 2-10.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = +5 V, V− = −5 V, turn on Master Enable |
| Wavegen | W1: Sine, **1 kHz**, Amplitude 3 V (1 V for comparison) |
| Scope | Both CH1 and CH2 at 1 V/div, 200 µs/div (µs is microseconds) |
| Spectrum | CH1, Range 0–10 kHz, Flat Top window, unit dBm. THD in Measurements |

The 100 Hz of 2-10 is raised to 1 kHz to line up harmonics up to the ninth on the 0–10 kHz screen of Spectrum.
The output is at most 2.25 V<sub>p</sub>, 23 mA in RL, and the average on each rail of the Supplies is a small 7 mA
(35 mW).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/scope/15-crossover-fft.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CH1 sticks at 0 V while CH2 is within ±0.75 V
time: 200us/div
trigger: ch2 rising 0V
ch1: {wave: "= 3V * sin(2 * pi * 1kHz * t) - clip(3V * sin(2 * pi * 1kHz * t), -0.75V, 0.75V)", range: 1V/div}
ch2: {wave: sine 1kHz 3V, range: 1V/div}
measure: [vpp, freq]
```

</details>

Fig. 3 shows calculated values with a 0.75 V dead band (for V<sub>BE</sub>) cut with sharp corners. On a real part and
in LTspice, V<sub>BE</sub> rises gradually, so the ends of the flat part are a little rounded. The output peak is
3 V − 0.75 V = 2.25 V.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/spectrum/15-crossover-fft.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 4 Odd harmonics, 3rd 19 dB down (FFT of LTspice)
device: ad3
sweep: 0-10kHz
samples: 8192
window: flattop
unit: dBm
ref: 20dBm
floor: -70dBm
signal:
  - sine 1kHz 2.053V
  - sine 3kHz 0.2377V
  - sine 5kHz 0.1306V
  - sine 7kHz 0.0690V
  - sine 9kHz 0.0351V
markers: [1kHz, 3kHz, 5kHz, 7kHz]
```

</details>

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| Q1 | NPN transistor | 2SC1815 |
| Q2 | PNP transistor | 2SA1015 |
| RL | Resistor (1/4 W, in place of a speaker) | 100 Ω (23 mA at the peak, 26 mW average) |
| — | Power supply | V+ / V− of the Analog Discovery (±5 V). A dual-supply exercise |

## Values to check

Values from an FFT of the LTspice output wave (input 3 V, 1 kHz, 10 cycles) and from the sharp-corner model. Fig. 4
draws them converted to power in 50 Ω (dBm).

| Order | LTspice amplitude | dBm | Relative to the fundamental | Sharp-corner model amplitude |
| --- | --- | --- | --- | --- |
| 1st (1 kHz) | 2.053 V | +16.25 | 0 dB | 2.058 V |
| 3rd | 0.238 V | −2.48 | −18.7 dB | 0.288 V |
| 5th | 0.131 V | −7.68 | −23.9 dB | 0.144 V |
| 7th | 0.069 V | −13.2 | −29.5 dB | 0.076 V |
| 9th | 0.035 V | −19.1 | −35.4 dB | 0.036 V |
| even orders | 2 mV or less | −43 or less | −60 dB or less | 0 |

- **Even orders hardly appear** because the positive and negative half cycles are cut into the same shape (symmetric
  distortion). If Q1 and Q2 differ in V<sub>BE</sub> or hFE, the second and fourth harmonics show up by that much. A
  large second harmonic on the real circuit is a sign of a difference between the two
- The THD at a 3 V input is 13.7 % (LTspice) and 16.2 % (sharp-corner model). **At a 1 V input it grows to 47 %
  (LTspice).** The width of the dead band does not depend on the amplitude, so the smaller the signal, the larger the
  share. This is why quiet passages of music get dirty
- The clipping of 9-5 (peaks cut off) is distortion that grows with large signals. Crossover distortion grows with
  small signals. They go in opposite directions
- The cure is in the second half of 2-10: give the two bases a difference of V<sub>BE</sub> with two diodes to make it
  class AB, or put it inside the feedback loop of an op amp

## Verification with LTspice

`sim/15-crossover-fft.cir` solves Fig. 1 by transient analysis and takes the FFT of the output (up to the ninth) for inputs of 3 V and 1 V. Q1 and Q2 use the same substitute models as 2-10
(BF 250). **It is an assumption, not a measured value**.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Output Vpp (input 3 V) | 4.50 V (sharp-corner model) | 4.51 V | Agrees |
| 3rd / 1st (input 3 V) | −18.7 dB (the sharp-corner model gives −17.1 dB) | −18.7 dB | lower by the rounding of the model's corners |
| THD (input 3 V) | 16.2 % (sharp-corner model) | 13.7 % | LTspice is lower for the same reason |
| THD (input 1 V) | 55 % (sharp-corner model) | 47 % | both larger at smaller inputs |
| Even orders | 0 | −60 dB or less | Agrees |

</details>

## Sources

Original work. Instrument names and operation follow Digilent's
[Using the Spectrum Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-spectrum-analyzer).
Reference: [Total harmonic distortion (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/全高調波歪)
