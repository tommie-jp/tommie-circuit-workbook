---
book: analog-discovery
chapter: 5
id: 5-17
title: Phase margin (breaking the loop)
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: e0e1c325fe7a422233d4bcac6fedcf8e08a99ada
---

# 5-17 Phase margin (breaking the loop)

In 5-14 the feedback margin was inferred indirectly from the height of the peak in the frequency response of a follower with a capacitive load.
In this exercise the feedback loop is broken at one point and **Network measures directly the gain T once around the loop (the loop gain)**.
At the frequency where |T| is 1 (0 dB), how many degrees the phase still has before −180° is the **phase margin**.
5-10 did the same by breaking the feedback path of an oscillator.

An amplifier saturates unless its DC operating point is held, so the loop is **closed for DC only and broken for AC**.
1 MΩ from the output back to the − input keeps the DC feedback, and W1 is injected into the − input through 1 µF. Above a few kHz the 1 µF makes the W1 side
a low impedance, so W1 sets the voltage of the − input, and the AC coming back through the 1 MΩ is negligible.
With CH1 on the − input and CH2 on the output, the ratio CH2/CH1 is −A(f) × (the effect of the output RC) = −T.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/circuit/17-phase-margin.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Loop broken for AC only (Rdc closes DC, Cinj injects)
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  G1: ground 1,3
  Cinj: capacitor 1,1 4,1 1u l=$\mathrm{C_{inj}}$
  M1: voltmeter 4,1 4,3 l=$\mathrm{CH1}$
  G2: ground 4,3
  U1: opamp 11,3 +down
  G3: ground 10,5
  Rdc: resistor 9,1 13,1 1M l=$\mathrm{R_{dc}}$
  CL: capacitor 15,3 15,5 470p l=$\mathrm{C_L}$
  G4: ground 15,5
  M2: voltmeter 17,3 17,5 l=$\mathrm{CH2}$
  G5: ground 17,5
wires:
  - 4,1 -- 9,1
  - 9,1 |- U1.-
  - U1.+ -| 10,5
  - U1.out -- 13,3
  - 13,3 -- 13,1
  - 13,3 -- 15,3 -- 17,3
spice:
  U1: vp=5 vn=-5
```

</details>

- U1 is the same LM358 follower as in 5-14, with C<sub>L</sub> on its output (470 pF; also removed or changed to 1 nF). Only the feedback wire differs
- The corner frequency of R<sub>dc</sub> (1 MΩ) and C<sub>inj</sub> (1 µF) is 1/(2π × 1 MΩ × 1 µF) = 0.16 Hz (π is pi). At 10 kHz in the sweep, the reactance of C<sub>inj</sub>
  is 16 Ω, five orders of magnitude below 1 MΩ
- The measured ratio is H = CH2/CH1 = −T. **The phase of H at the frequency where |H| = 1 is the phase margin itself** (the phase of T + 180°)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/breadboard/17-phase-margin.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery 3 (CL 470 pF)
board: half
parts:
  U1: dip8 @ f8 LM358
  Rdc: resistor g8 g9 1M cap=left
  CL: capacitor j8 -b8 470p cap=left
  Cinj: capacitor h4 h9 1u
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [W1, 2+, 1+, V-, V+, GND, 1-, 2-]
wires:
  - -b1 -- -t1 black
  - a9 -- a10 green
  - a11 -- -t11 black
  - +t8 -- a8 red
  - j10 -- -b10 black
  - AD.W1 -- j4 yellow
  - AD.2+ -- i8 blue
  - AD.1+ -- i9 orange
  - AD.V- -- j11 purple
  - AD.V+ -- +b22 red
  - +b24 -- +t24 red
  - AD.GND -- -b26 black
  - AD.1- -- -b27 black
  - AD.2- -- -b28 black
```

</details>

- Starting from Fig. 2 of 5-14, replace the white feedback wire (between pins 1 and 2) with R<sub>dc</sub> (1 MΩ), and bring W1 into pin 2 (IN1−, column 9) through C<sub>inj</sub> (1 µF)
- CH1 (1+) is at column 9 (− input) and CH2 (2+) at column 8 (output). C<sub>L</sub> goes from column 8 to the bottom − rail
- Pin 3 (IN1+, column 10) is at GND. The unused second amplifier is made a follower to fix its input (as in 5-6)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, V− = −5 V. Turn on Master Enable |
| Wavegen | W1: Amplitude 5 mV, Offset 0 V |
| Network | Start 10 kHz, Stop 3 MHz, Log, Steps 201, Reference: Channel 1. Plenty of averaging (the signal is small) |
| What to read | Put a cursor at the frequency where the gain crosses 0 dB and read the phase there |

W1 is kept small at 5 mV because the loop gain is large at low frequencies. At 10 kHz |T| = 120 times (41.6 dB), so
the output is 0.6 V<sub>p</sub>. Starting below 10 kHz makes the output too large; if you lower the start, lower W1 in proportion.

Fig. 3 is the time waveform at the 0 dB frequency (861 kHz with C<sub>L</sub> 470 pF; calculated). CH1 and CH2 have the same amplitude, and CH2 leads by 26°.
This 26° is the phase margin.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/scope/17-phase-margin.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CL 470 pF at 861 kHz, |T| 1, CH2 26° ahead (margin)
time: 200ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 861kHz 5mV, range: 2mV/div}
ch2: {wave: sine 861kHz 5mV phase 26.4deg, range: 2mV/div}
measure: [vpp, phase]
```

</details>

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Op amp (two in the package; the first one is used) | LM358 |
| R<sub>dc</sub> | Resistor (1/4 W, DC feedback) | 1 MΩ |
| C<sub>inj</sub> | Film capacitor (105, injection) | 1 µF |
| C<sub>L</sub> | Ceramic capacitor (C0G, capacitive load) | swap between 470 pF (471) and 1 nF (102) |
| — | Power supply | ±5 V (AD3 Supplies). Dual supplies to run around an input of 0 V |
| — | Instrument | AD3 W1, Scope 1+ (− input) and 2+ (output) |

## Values to check

Calculated values. The op amp model is the same as in 5-14 (GBW 1.2 MHz, second pole 1.63 MHz, R<sub>O</sub> 270 Ω; an assumption). C<sub>L</sub> includes the 24 pF of CH2.

| Load | 0 dB frequency | Phase margin | Peak seen in 5-14 |
| --- | --- | --- | --- |
| no C<sub>L</sub> (24 pF) | 1.02 MHz | 56° | +0.70 dB |
| C<sub>L</sub> 470 pF | 861 kHz | **26°** | +7.27 dB |
| C<sub>L</sub> 1 nF | 700 kHz | **16°** | +11.5 dB |
| R<sub>iso</sub> 1 kΩ + 470 pF (C<sub>L</sub> beyond R<sub>iso</sub>) | 857 kHz | 58° | no peak |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/graph/17-phase-margin.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Loop gain and phase, phase at 0 dB is 56°, 26°, 16°
x: Frequency Hz log 10k..3M
y:
  - Gain dB -20..45
  - Phase deg -60..100
lines:
  CL 24 pF dB:
    - 10k 41.58
    - 20k 35.56
    - 50k 27.60
    - 100k 21.57
    - 200k 15.50
    - 300k 11.90
    - 500k 7.21
    - 700k 3.94
    - 1M 0.19
    - 1.5M -4.62
    - 2M -8.45
    - 3M -14.45
  CL 470 pF dB:
    - 10k 41.58
    - 20k 35.56
    - 50k 27.59
    - 100k 21.54
    - 200k 15.38
    - 300k 11.63
    - 500k 6.51
    - 700k 2.66
    - 1M -2.11
    - 1.5M -8.72
    - 2M -14.23
    - 3M -23.03
  CL 1 nF dB:
    - 10k 41.58
    - 20k 35.56
    - 50k 27.57
    - 100k 21.44
    - 200k 15.00
    - 300k 10.85
    - 500k 4.77
    - 700k 0.00
    - 1M -5.84
    - 1.5M -13.52
    - 2M -19.59
    - 3M -28.88
  Riso 1 kΩ + 470 pF dB:
    - 10k 41.58
    - 20k 35.55
    - 50k 27.54
    - 100k 21.34
    - 200k 14.81
    - 300k 10.81
    - 500k 5.65
    - 700k 2.17
    - 1M -1.72
    - 1.5M -6.61
    - 2M -10.46
    - 3M -16.44
  CL 24 pF (phase) deg:
    - 10k 89.6
    - 20k 89.3
    - 50k 88.1
    - 100k 86.3
    - 200k 82.5
    - 300k 78.9
    - 500k 71.8
    - 700k 65.1
    - 1M 56.1
    - 1.5M 43.9
    - 2M 34.5
    - 3M 21.6
  CL 470 pF (phase) deg:
    - 10k 89.2
    - 20k 88.3
    - 50k 85.8
    - 100k 81.7
    - 200k 73.5
    - 300k 65.5
    - 500k 50.2
    - 700k 36.4
    - 1M 18.5
    - 1.5M -4.1
    - 2M -20.0
    - 3M -39.8
  CL 1 nF (phase) deg:
    - 10k 88.7
    - 20k 87.3
    - 50k 83.3
    - 100k 76.6
    - 200k 63.8
    - 300k 52.0
    - 500k 32.0
    - 700k 16.2
    - 1M -1.6
    - 1.5M -21.6
    - 2M -34.8
    - 3M -50.6
notes:
  - level 0dB
  - mark 1.017M
  - mark 861k
  - mark 700k
```

</details>

What it shows:

- **Adding C<sub>L</sub> lowers the 0 dB frequency a little and cuts the phase margin a lot.** The gain line hardly changes, but
  the pole of R<sub>O</sub> and C<sub>L</sub> (1.19 MHz with 470 pF) shaves off the phase near 0 dB only
- **The phase margin and the peak of 5-14 correspond one to one.** 56° gives +0.7 dB, 26° gives +7.3 dB, 16° gives +11.5 dB.
  The rough guide is a phase margin of 45° or more (a peak of +2 dB or less, square-wave overshoot up to about 20 %)
- With R<sub>iso</sub> inserted the phase margin is back at 58°, because the loop sees the load as a 1 kΩ resistor
- The Network phase display wraps around at ±180°. With C<sub>L</sub> 1 nF the phase goes below 0° near 3 MHz. Read only at the 0 dB point
- At low frequencies (1 kHz and below) |T| exceeds 60 dB, and even a 5 mV injection takes the output close to saturation. To read the phase margin,
  a sweep over one or two decades around where the loop gain crosses 0 dB is enough

## Verification with LTspice

`sim/17-phase-margin.cir` runs an AC analysis of Fig. 1. The op amp is the same linear model as in 5-14 (an assumption, not a measurement).
C<sub>L</sub> was stepped through 24 pF, 494 pF, 1.024 nF and R<sub>iso</sub> 1 kΩ + 494 pF, and the 0 dB point of H = V(output)/V(− input) was read.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| \|H\| at 10 kHz | 120 times (41.6 dB) | 119.96 times | Match |
| 0 dB frequency and phase (24 pF) | 1.02 MHz, 56° | 1.017 MHz, 55.7° | Match |
| 0 dB frequency and phase (470 pF) | 861 kHz, 26° | 860.6 kHz, 26.4° | Match |
| 0 dB frequency and phase (1 nF) | 700 kHz, 16° | 700.2 kHz, 16.2° | Match |
| 0 dB frequency and phase (R<sub>iso</sub> 1 kΩ) | 857 kHz, 58° | 856.7 kHz, 58.2° | Match |

</details>

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Network section). The phase margin of the LM358B is the typical value from the [TI LM358 datasheet](https://www.ti.com/lit/ds/symlink/lm358.pdf).
See also: [Phase margin (Wikipedia)](https://en.wikipedia.org/wiki/Phase_margin)
