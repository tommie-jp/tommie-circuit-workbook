---
book: analog-discovery
chapter: 5
id: 5-14
title: Capacitive load and peaking of a voltage follower
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: a292ee0c72d00df24d7021700291a1f652cfd5f8
---

# 5-14 Capacitive load and peaking of a voltage follower

Connect a capacitor to the output of a voltage follower and the output overshoots and rings at the corners of a square wave (4-20 of the Circuits book showed the time waveform).
Looked at in frequency, the same thing raises a **peak (peaking)** in the frequency response of a follower whose gain should be 1.
The ringing frequency and the peak frequency are nearly the same, and the higher the peak, the longer the ringing lasts.

The cause is that the internal output resistance R<sub>O</sub> of the op amp (the open-loop output resistance) and the load capacitance C<sub>L</sub> form a low-pass filter
that delays the feedback signal. When the margin for delay (the phase margin) shrinks, the feedback can no longer cancel fully and a peak appears.
In this exercise the C<sub>L</sub> of an LM358 follower is changed three ways and swept with Network, and finally R<sub>iso</sub> (an isolating resistor) removes the peak.
Measuring the phase margin itself by breaking the loop is 5-17.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/circuit/14-follower-capacitive-load.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Follower with Riso and CL (Riso 0 Ω drives CL)
parts:
  V1: sine 1,2 1,4 l=$\mathrm{W1}$
  M1: voltmeter 3,2 3,4 l=$\mathrm{CH1}$
  G1: ground 1,4
  G2: ground 3,4
  U1: opamp 6,3 +up
  Riso: resistor 8,3 11,3 1k l=$\mathrm{R_{iso}}$
  CL: capacitor 11,3 11,5 470p l=$\mathrm{C_L}$
  G3: ground 11,5
  M2: voltmeter 13,3 13,5 l=$\mathrm{CH2}$
  G4: ground 13,5
wires:
  - 1,2 -- 3,2
  - 3,2 -- 4,2 |- U1.+
  - U1.out -- 8,3
  - 8,3 -- 8,4.6 -- 4,4.6
  - 4,4.6 |- U1.-
  - 11,3 -- 13,3
spice:
  U1: vp=5 vn=-5
```

</details>

- U1 is a follower with a gain of 1. The feedback is taken from the output of U1 (before R<sub>iso</sub>)
- **For measurements A to C, replace R<sub>iso</sub> with a 0 Ω jumper** and change C<sub>L</sub> between 0 (removed), 470 pF and 1 nF.
  **For measurement D, put R<sub>iso</sub> = 1 kΩ back**, with C<sub>L</sub> = 470 pF. CH2 always measures at the top of C<sub>L</sub> (C)
- The 24 pF input capacitance of CH2 (AD3 specification, 1 MΩ ∥ 24 pF) adds to C<sub>L</sub>. Even with C<sub>L</sub> removed, the 24 pF remains

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/breadboard/14-follower-capacitive-load.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery 3 (measurement D)
board: half
parts:
  U1: dip8 @ f8 LM358
  Riso: resistor i8 i3 1k cap=above
  CL: capacitor j3 -b3 470p cap=right
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [2+, 1+, W1, V-, V+, GND, 1-, 2-]
wires:
  - -b1 -- -t1 black
  - a9 -- a10 green
  - a11 -- -t11 black
  - +t8 -- a8 red
  - g8 -- g9 white
  - AD.V- -- j11 purple
  - AD.W1 -- i10 yellow
  - AD.1+ -- j10 orange
  - AD.2+ -- h3 blue
  - AD.V+ -- +b22 red
  - +b24 -- +t24 red
  - AD.GND -- -b26 black
  - AD.1- -- -b27 black
  - AD.2- -- -b28 black
```

</details>

- Make the first amplifier of U1 (LM358) a follower. Join pin 1 OUT1 (column 8) and pin 2 IN1− (column 9) with a short white wire, and
  plug W1 and CH1 (1+) into pin 3 IN1+ (column 10). The unused second amplifier is made a follower as in 5-6, with its input fixed to GND
- R<sub>iso</sub> goes from column 8 left to column 3 (C). The output is taken out to the left so that it does not pass over the input columns 10 and 11. C<sub>L</sub> goes from column 3 to the bottom − rail, with its pins cut short. CH2 (2+) is at column 3
- For measurements A to C, pull out R<sub>iso</sub> and plug a 0 Ω jumper wire into the same holes (`i8`, `i3`). When changing C<sub>L</sub>, plug the new one into the same holes too
- V− goes from the V− of the AD3 straight into pin 4 (column 11); V+ goes over the red wire at column 24 to the top + rail and into pin 8 (`a8`)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, V− = −5 V. Turn on Master Enable |
| Wavegen | W1: Amplitude 10 mV, Offset 0 V |
| Network | Start 10 kHz, Stop 3 MHz, Log, Steps 201, Reference: Channel 1. Raise Average to a few |

W1 is kept small at 10 mV so that, even at the top of the peak, the slope of the output stays well below the slew rate of the LM358 (about 0.3 V/µs).
At the 1 nF peak (3.75 times, 733 kHz) it is 2π × 733 kHz × 37.5 mV ≈ 0.17 V/µs (π is pi). Above this, the top of the peak is clipped and reads low.
The wires on the 2×15 header are fine (the sweep limit of 3 MHz is inside the 9 MHz input bandwidth).

Fig. 3 is the time waveform at the top of the peak of measurement B, 933 kHz (calculated). The output swells to 2.31 times the input and lags by 97°.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/scope/14-follower-capacitive-load.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CL 470 pF at 933 kHz, CH2 is 2.31× input, 97° late
time: 200ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 933kHz 10mV, range: 10mV/div}
ch2: {wave: sine 933kHz 23.1mV phase -97deg, range: 10mV/div}
measure: [vpp, phase]
```

</details>

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Op amp (two in the package; the first one is used) | LM358 |
| C<sub>L</sub> | Ceramic capacitor (capacitive load, C0G) | swap between 470 pF (471) and 1 nF (102) |
| R<sub>iso</sub> | Resistor (1/4 W, isolates the capacitance) | 1 kΩ (a 0 Ω jumper wire for measurements A to C) |
| — | Power supply | ±5 V (AD3 Supplies). Dual supplies to run the follower around an input of 0 V |
| — | Instrument | AD3 W1, Scope 1+ (input) and 2+ (C) |

## Values to check

Calculated values. The op amp model is GBW 1.2 MHz, a second pole at 1.63 MHz and R<sub>O</sub> 270 Ω (an assumption; see the section below). C<sub>L</sub> is calculated with the 24 pF of CH2 added.

| Measurement | Load | Peak height | Peak frequency | −3 dB point | Phase margin (model, measured in 5-17) |
| --- | --- | --- | --- | --- | --- |
| A | no C<sub>L</sub> (24 pF) | +0.70 dB | about 0.9 MHz | 1.68 MHz | 56° |
| B | C<sub>L</sub> 470 pF | **+7.27 dB (2.31 times)** | 933 kHz | 1.41 MHz | 26° |
| C | C<sub>L</sub> 1 nF | **+11.5 dB (3.75 times)** | 733 kHz | 1.10 MHz | 16° |
| D | R<sub>iso</sub> 1 kΩ + 470 pF (at C) | no peak (0 dB) | — | 358 kHz | 58° (the capacitance has moved outside the loop) |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/graph/14-follower-capacitive-load.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 More CL, higher and lower peak, Riso 1 kΩ removes it
x: Frequency Hz log 10k..3M
y: Gain dB -30..15
lines:
  CL 24 pF (CH2 only) dB:
    - 10k 0.00
    - 30k 0.00
    - 100k 0.02
    - 200k 0.07
    - 300k 0.15
    - 400k 0.25
    - 500k 0.37
    - 600k 0.50
    - 650k 0.56
    - 700k 0.61
    - 733k 0.64
    - 770k 0.67
    - 800k 0.68
    - 850k 0.70
    - 900k 0.70
    - 933k 0.68
    - 970k 0.65
    - 1M 0.62
    - 1.1M 0.43
    - 1.2M 0.11
    - 1.4M -0.92
    - 1.7M -3.14
    - 2M -5.62
    - 2.5M -9.49
    - 3M -12.79
  CL 470 pF dB:
    - 10k 0.00
    - 30k 0.01
    - 100k 0.08
    - 200k 0.30
    - 300k 0.70
    - 400k 1.28
    - 500k 2.09
    - 600k 3.15
    - 650k 3.78
    - 700k 4.48
    - 733k 4.98
    - 770k 5.54
    - 800k 6.00
    - 850k 6.69
    - 900k 7.17
    - 933k 7.27
    - 970k 7.14
    - 1M 6.82
    - 1.1M 4.75
    - 1.2M 2.09
    - 1.4M -2.74
    - 1.7M -8.26
    - 2M -12.51
    - 2.5M -18.08
    - 3M -22.55
  CL 1 nF dB:
    - 10k 0.00
    - 30k 0.01
    - 100k 0.14
    - 200k 0.58
    - 300k 1.37
    - 400k 2.61
    - 500k 4.51
    - 600k 7.40
    - 650k 9.27
    - 700k 11.01
    - 733k 11.49
    - 770k 10.87
    - 800k 9.61
    - 850k 7.01
    - 900k 4.50
    - 933k 3.01
    - 970k 1.48
    - 1M 0.35
    - 1.1M -2.90
    - 1.2M -5.56
    - 1.4M -9.86
    - 1.7M -14.83
    - 2M -18.83
    - 2.5M -24.24
    - 3M -28.68
  Riso 1 kΩ + 470 pF (C) dB:
    - 10k -0.00
    - 30k -0.03
    - 100k -0.33
    - 200k -1.19
    - 300k -2.31
    - 400k -3.51
    - 500k -4.70
    - 600k -5.85
    - 650k -6.42
    - 700k -6.99
    - 733k -7.37
    - 770k -7.80
    - 800k -8.15
    - 850k -8.74
    - 900k -9.35
    - 933k -9.76
    - 970k -10.23
    - 1M -10.61
    - 1.1M -11.94
    - 1.2M -13.32
    - 1.4M -16.18
    - 1.7M -20.40
    - 2M -24.30
    - 2.5M -29.93
    - 3M -34.65
notes:
  - mark 933k
  - mark 733k
  - level -3dB
```

</details>

What it shows:

- **The larger C<sub>L</sub>, the higher the peak and the lower its frequency.** The closer the pole of R<sub>O</sub> and C<sub>L</sub> (1/(2π × 270 Ω × 494 pF) = 1.19 MHz with 470 pF,
  576 kHz with 1 nF) comes to the frequency where the loop gain is 1 (about 1 MHz), the greater the delay
- **The peak height tells the phase margin.** Treated as a second-order system, a peak of +7.3 dB means a phase margin of around 26°, and +11.5 dB around 16°.
  Below a phase margin of 45° the peak starts to exceed +2 dB, and the overshoot of a square wave exceeds 20 % (4-20 of the Circuits book)
- **Inserting R<sub>iso</sub> 1 kΩ removes the peak** (measurement D). Instead, on the C side the bandwidth drops because of the first-order low-pass filter of R<sub>iso</sub> and C<sub>L</sub>
  (1/(2π × 1 kΩ × 494 pF) = 322 kHz, which becomes 358 kHz with the 270 Ω of R<sub>O</sub> added)
- The peak of measurement A (+0.7 dB) comes from the LM358's own phase margin (about 58°, typical value from the TI datasheet) and the 24 pF of CH2.
  If wires or a 10:1 probe change the capacitance, the peak of A also changes a little (5-20)

## Verification with LTspice

`sim/14-follower-capacitive-load.cir` runs an AC analysis of Fig. 1. The op amp is a linear model with two poles and an open-loop output resistance
(GBW 1.2 MHz, second pole 1.63 MHz, R<sub>O</sub> 270 Ω). The second pole and R<sub>O</sub> are an **assumption** chosen to match the phase margin in TI's LM358B datasheet
(about 58° at a gain of 1 with 0 pF, about 33° with 330 pF), not a measurement.
C<sub>L</sub> was stepped through 24 pF, 494 pF and 1.024 nF, and R<sub>iso</sub> through 0.001 Ω and 1 kΩ.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Peak and −3 dB point of A | +0.70 dB, 1.68 MHz | 1.084 times (+0.70 dB), 1.684 MHz | Match |
| Peak, frequency and −3 dB point of B | +7.27 dB, 933 kHz, 1.41 MHz | 2.311 times (+7.27 dB), 933 kHz, 1.413 MHz | Match |
| Phase at the peak of B (Fig. 3) | −97° | −97.1° | Match |
| Peak, frequency and −3 dB point of C | +11.5 dB, 733 kHz, 1.10 MHz | 3.755 times (+11.49 dB), 733 kHz, 1.104 MHz | Match |
| Peak and −3 dB point at C of D | no peak, 358 kHz | 1.000 times, 358.3 kHz | Match |
| Peak at the U1 output in D | (small) | 1.078 times (+0.65 dB) | For reference |

</details>

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Network section). The input capacitance of CH2 is from Digilent's
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf).
The phase margin and output resistance of the LM358B are typical values from the [TI LM358 datasheet](https://www.ti.com/lit/ds/symlink/lm358.pdf).
