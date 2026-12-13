---
book: analog-discovery
chapter: 4
id: 4-14
title: Two Tones, a First Look at Intermodulation (IMD)
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 9544fecae9dc2f9cd266d11955114337a5430317
---

# 4-14 Two Tones, a First Look at Intermodulation (IMD)

Feed an amplifier two tones of different frequencies at the same time (f<sub>1</sub> = 10 kHz, f<sub>2</sub> = 11 kHz), and if the circuit is even slightly nonlinear,
the sum and difference frequencies of the two appear at the output. This is **intermodulation (IMD)**.

- **2nd order** (IM2): f<sub>2</sub> − f<sub>1</sub> = 1 kHz and f<sub>1</sub> + f<sub>2</sub> = 21 kHz. They are far from the two tones, so a filter can remove them
- **3rd order** (IM3): 2f<sub>1</sub> − f<sub>2</sub> = 9 kHz and 2f<sub>2</sub> − f<sub>1</sub> = 12 kHz. They appear **right next to the two tones**, so a filter cannot remove them

9-4 measures IMD in an op-amp amplifier. As a first step toward it, this exercise makes IMD with the exponential nonlinearity of a one-transistor stage (2SC1815),
and checks that **lowering the input by 6 dB lowers IM2 by about 12 dB and IM3 by about 18 dB or more** (they move by the order times the input change).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/circuit/14-two-tone-imd.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 W1 and W2 summed via 1 kΩ into a CE stage (2SC1815)
parts:
  V1: sine 1,2 1,4 l=$\mathrm{W1}$
  G1: ground 1,4
  R1: resistor 1,2 3,2 1k
  V2: sine 1,6 1,8 l=$\mathrm{W2}$
  G2: ground 1,8
  R2: resistor 1,6 3,6 1k
  M2: voltmeter 4,6 4,8 l=$\mathrm{CH2}$
  G3: ground 4,8
  C1: ecap 5,4 3,4 10u
  VCC: vcc 5,1 5V
  RB1: resistor 5,1 5,4 47k
  RB2: resistor 5,4 5,7 10k
  G4: ground 5,7
  Q1: npn 7,4 2SC1815
  VCC: vcc 9,1 5V
  RC: resistor 9,1 9,3 1k
  RE: resistor 7,6 7,8 100
  CE: ecap 9,6 9,8 100u
  G5: ground 7,8
  C2: ecap 9,3 11,3 10u
  M1: voltmeter 11,3 11,5 l=$\mathrm{CH1}$
  G6: ground 11,5
wires:
  - 3,2 -- 3,4
  - 3,6 -- 3,4
  - 3,6 -- 4,6
  - 5,4 -- Q1.B
  - Q1.C |- 9,3
  - Q1.E |- 7,6
  - 7,6 -- 9,6
  - 7,8 -- 9,8
```

</details>

- W1 and W2 are added through 1 kΩ (kilohm) each (the same as 4-6). CH2 looks at the summing point. The transistor input (RB1 ∥ RB2 ∥ h<sub>ie</sub>, about 2.6 kΩ) loads
  the summing point, so each tone at the summing point is a little less than half the amplitude of W (4.23 mV for W at 10 mV)
- The divider of RB1 and RB2 puts the base at 0.82 V, and the emitter current is about 1.7 mA (0.17 V across RE, 100 Ω). CE (100 µF; µ is micro)
  shorts RE at 10 kHz, so for AC it is a pure common-emitter stage. The gain is about 60 times
- **The nonlinearity is made large on purpose.** Without bypassing RE, feedback makes the IMD much smaller ("What it shows")

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/breadboard/14-two-tone-imd.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Top half amplifier, bottom half two-tone sum
board: half
parts:
  Q1: transistor e12(B) e16(C) e20(E) 2SC1815
  RB1: resistor +t8 b8 47k
  RB2: resistor a12 -t12 10k
  C1: capacitor/electrolytic d8 g8 10u v=16V
  RC: resistor +t16 b16 1k
  C2: capacitor/electrolytic c16 c13 10u v=16V
  RE: resistor b20 -t20 100
  CE: capacitor/electrolytic d20 d26 100u v=16V
  R1: resistor h3 h8 1k
  R2: resistor i13 i8 1k
  AD:
    type: device
    at: top
    label: AD3 (Supplies, CH1)
    pins: [V+, GND, 1+, 1-]
  WG:
    type: device
    at: bottom
    label: AD3 (Wavegen, CH2)
    pins: [W1, 2+, 2-, W2]
wires:
  - AD.V+ -- +t2 red
  - AD.GND -- -t3 black
  - -t1 -- -b1 black
  - c8 -- c12 white
  - a26 -- -t26 black
  - AD.1+ -- a13 yellow
  - AD.1- -- -t29 black
  - WG.W1 -- j3 yellow
  - WG.W2 -- j13 orange
  - WG.2+ -- j8 blue
  - WG.2- -- -b10 black
```

</details>

- The power supply is V+ (5 V) of the Supplies of the AD3. Q1, a 2SC1815, has its pins spread four holes apart, with B, C and E in columns 12, 16 and 20
- RB1 goes from the + rail to column 8, and a white wire takes column 8 to the base (column 12). C1 goes from column 8 across the gap to column 8 of the bottom half (the summing point), with + on the base side
- The bottom half is the two-tone sum. W1 (yellow) from column 3 through R1 and W2 (orange) from column 13 through R2 gather at column 8, and CH2 (2+, blue) is also at column 8
- C2 goes from C (column 16) to column 13, with + on the C side. CH1 (1+, yellow) is taken from column 13

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, Master Enable |
| Wavegen | W1: Sine 10 kHz, Amplitude 10 mV. W2: Sine 11 kHz, Amplitude 10 mV. Then set both to 5 mV |
| Scope | CH1: 200 mV/div (output), CH2: 5 mV/div (summing point). Time 500 µs/div. Trigger: CH1 |
| Spectrum | Source: Channel 1 (then Channel 2). Start 0 Hz, Stop 25 kHz, 8192 FFT points, Window: Flat-top. Unit: dBm |

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/14-two-tone-imd.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 Output, IM3 beside the tones, IM2 far away
device: ad3
sweep: 0-25kHz
samples: 8192
window: flattop
unit: dBm
ref: 10dBm
floor: -100dBm
signal:
  - sine 10kHz 250mV
  - sine 11kHz 250mV
  - sine 9kHz 0.289mV
  - sine 12kHz 0.298mV
  - sine 1kHz 14.9mV
  - sine 21kHz 15.0mV
  - sine 20kHz 7.49mV
  - sine 22kHz 7.49mV
markers: [10kHz, 9kHz, 12kHz, 1kHz]
```

</details>

The line heights in Fig. 3 are the LTspice values (table below). 20 kHz and 22 kHz are the 2nd harmonics of each tone (2f<sub>1</sub>, 2f<sub>2</sub>).
Switch to CH2 (the summing point) and only the two tones at 10 and 11 kHz stand at −37.47 dBm, with no IMD lines (adding through resistors is linear).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/scope/14-two-tone-imd.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 Output in time, the sum beats at 1 kHz (f₂ − f₁)
time: 500us/div
trigger: ch1 rising 0V
ch1: {wave: "= 250mV * sin(2 * pi * 10kHz * t) + 250mV * sin(2 * pi * 11kHz * t)", range: 200mV/div}
ch2: {wave: "= 4.23mV * sin(2 * pi * 10kHz * t) + 4.23mV * sin(2 * pi * 11kHz * t)", range: 5mV/div}
cursors: [0, 1ms]
measure: [vpp]
```

</details>

The beat period of 1 ms (the cursor spacing) is f<sub>2</sub> − f<sub>1</sub> = 1 kHz. IMD (about 0.1% of the amplitude) cannot be seen on the Scope screen, so read it with Spectrum.
CH2 is the sum of the two tones at Vpp 16.9 mV, and CH1 is Vpp 1.00 V (about 60 times). Fig. 4 is the ideal sum of the two tones and does not draw the distortion.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| Q1 | NPN transistor | 2SC1815 |
| R1, R2 | resistor (adds the two tones) | 1 kΩ |
| RB1, RB2 | resistor (base divider) | 47 kΩ, 10 kΩ |
| RC | resistor (collector load) | 1 kΩ |
| RE | resistor (emitter) | 100 Ω (Ω is ohm) |
| C1, C2 | electrolytic capacitor (coupling) | 10 µF |
| CE | electrolytic capacitor (bypass for RE) | 100 µF |
| — | power supply | 5 V (V+ of the Supplies of the AD3. The current drawn is about 2.2 mA) |

## Values to check

LTspice values (the 2SC1815 is an assumed model, section below). dBc is the difference from one fundamental (10 kHz).

| Line | Frequency | With W at 10 mV | dBc | With W at 5 mV | Drop for 6 dB lower input |
| --- | --- | --- | --- | --- | --- |
| fundamentals f<sub>1</sub>, f<sub>2</sub> | 10, 11 kHz | −2.04 dBm (250 mV) | 0 | −8.04 dBm | 6.0 dB |
| IM3 | 9 kHz | −60.77 dBm | −58.7 dBc | −81.99 dBm | 21.2 dB |
| IM3 | 12 kHz | −60.52 dBm | −58.5 dBc | −82.67 dBm | 22.2 dB |
| IM2 | 1 kHz | −26.53 dBm | −24.5 dBc | −38.55 dBm | 12.0 dB |
| IM2 | 21 kHz | −26.48 dBm | −24.4 dBc | −38.50 dBm | 12.0 dB |
| 2nd harmonic | 20, 22 kHz | −32.51 dBm | −30.5 dBc | −44.5 dBm | 12.0 dB |
| one tone at the summing point (CH2) | 10, 11 kHz | −37.47 dBm (4.23 mV) | — | −43.50 dBm | 6.0 dB |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/graph/14-two-tone-imd.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 5 Fundamental moves with slope 1, IM3 with slope 3
x: Tone power at the base dBm -50..-30
y: Output power dBm -110..10
lines:
  Fundamental (slope 1) dBm: x + 35.43
  IM3 (slope 3) dBm: 3 * x + 51.77
  LTspice fundamental dBm:
    - -43.50 -8.04
    - -37.47 -2.04
  LTspice IM3 dBm:
    - -43.50 -82.33
    - -37.47 -60.65
notes:
  - mark -37.47
```

</details>

The slope-3 line is drawn to match LTspice at the point for W at 10 mV (−37.47 dBm).

What it shows:

- **IM2 grows as the square of the input and IM3 as the cube.** In dB, lowering the input by 1 dB lowers IM2 by 2 dB and IM3 by 3 dB. In LTspice, lowering it by 6 dB lowered IM2 by 12.0 dB
  and IM3 by 21–22 dB. IM3 drops by more than 18 dB because higher orders such as the 5th overlap the 3rd-order lines and partly cancel them (a rough guide for this model)
- **IM3 sits 1 kHz from the two tones and cannot be separated by a filter.** This is why, when two strong stations are close together in a receiver, stations that do not exist are heard between or outside them.
  The intersection of the extended slope-1 and slope-3 lines is IP3 (the third-order intercept point), used in 9-4 and Chapter 9
- Remove the bypass of RE (CE) and the gain drops to about 8.5 times; even with W raised to 40 mV, IM3 stays about 80 dB below the fundamental (−78 to −83 dBc) (LTspice). Emitter feedback reduces distortion
- The limit on the measuring side is the SFDR of 4-12. First check on CH2 that the two tones of Wavegen itself show no IMD, and take the difference as the IMD of the circuit

## Verification with LTspice

`sim/14-two-tone-imd.cir` runs Fig. 1 as a transient analysis (10 kHz and 11 kHz, W at 10 mV and 5 mV) and takes the FFT of the 20 ms from 2 to 22 ms (lines at integer multiples of 1 kHz fall exactly on bins).
The 2SC1815 is the same assumed model as `09-rf/sim/agc.cir` of 01-circuits (BF = 250). **Not measured**.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| base voltage | 0.82 V | 0.822 V | Agrees |
| emitter current | about 1.7 mA | 1.70 mA (0.170 V across RE) | Agrees |
| collector voltage | about 3.3 V | 3.31 V | Agrees |
| gain (fundamental) | about 60 times | 250 mV ÷ 4.23 mV = 59.1 times | Agrees |
| IM3 (9 kHz, W at 10 mV) | −58.7 dBc | −60.77 dBm (fundamental −2.04 dBm) | Agrees |
| slope of IM2 | 12 dB for 6 dB | 12.0 dB | Agrees |
| slope of IM3 | 18 dB or more for 6 dB | 21.2, 22.2 dB | Agrees (more than the theoretical 18 dB, see the note above) |

</details>

Rough hand calculation: emitter current 0.17 V ÷ 100 Ω = 1.7 mA, g<sub>m</sub> = 1.7 mA ÷ 25.9 mV = 65.6 mS, gain g<sub>m</sub> × RC = 66 times
(the 59 times of LTspice is smaller by the base spreading resistance). A rough guide for IM2 is input amplitude ÷ (2 × 25.9 mV) = 4.23 ÷ 51.8 = −21.8 dBc (LTspice −24.5 dBc).

## Sources

Original work. The names and operation of the instruments are from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Wavegen and Spectrum sections). The pin order of the 2SC1815 is from the documents in `datasheets.md`.

Reference: [Intermodulation (Wikipedia)](https://en.wikipedia.org/wiki/Intermodulation), [Third-order intercept point (Wikipedia)](https://en.wikipedia.org/wiki/Third-order_intercept_point)
