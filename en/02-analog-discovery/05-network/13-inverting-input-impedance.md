---
book: analog-discovery
chapter: 5
id: 5-13
title: Input impedance of an inverting amplifier versus frequency
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 461af2ad3a8d72e6e3187f71807ea8df59afb6f9
---

# 5-13 Input impedance of an inverting amplifier versus frequency

We learn that the input impedance of an inverting amplifier is R<sub>in</sub>. The − input is a virtual ground (a point held at 0 V), so
the signal source sees GND beyond R<sub>in</sub>. But the virtual ground is an approximation that holds only while the open-loop gain A of the op amp
is large. The impedance seen into the − input is R<sub>f</sub>/(1 + A); as A falls with frequency,
this value rises, and the input impedance grows from R<sub>in</sub> toward R<sub>in</sub> + R<sub>f</sub>.

In this exercise one **series resistor R<sub>s</sub>** goes between the signal source and the circuit, and Network sweeps the ratio of the voltages at its two ends.
From the ratio H = Z<sub>in</sub>/(R<sub>s</sub> + Z<sub>in</sub>) comes Z<sub>in</sub> = R<sub>s</sub> · H/(1 − H) (the series-resistor method).
The op amp is an LM358 (GBW (gain-bandwidth product) ≈ 1 MHz, typical value from the datasheet), and the gain is −10.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/circuit/13-inverting-input-impedance.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Inverting amp (gain -10), Rs at the input, measure X
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
  G2: ground 3,3
  Rs: resistor 3,1 6,1 10k l=$\mathrm{R_s}$
  M2: voltmeter 6,1 6,3 l=$\mathrm{CH2}$
  G3: ground 6,3
  Rin: resistor 6,1 9,1 10k l=$\mathrm{R_{in}}$
  U1: opamp 11,3 +down
  G4: ground 10,5
  Rf: resistor 9,1 13,1 100k l=$\mathrm{R_f}$
  OUT: port 14,3 out
wires:
  - 1,1 -- 3,1
  - 9,1 |- U1.-
  - U1.+ -| 10,5
  - U1.out -| 13,1
  - U1.out -- 14,3
spice:
  U1: vp=5 vn=-5
```

</details>

- R<sub>s</sub> (10 kΩ) is a resistor for the measurement, not part of the amplifier. It has the same value as R<sub>in</sub>, so
  at low frequencies, where the virtual ground works, H = 1/2 (−6.02 dB)
- Connect CH2 to X (between R<sub>s</sub> and R<sub>in</sub>) and CH1 to W1. The Network ratio CH2/CH1 is H itself
- Gain −R<sub>f</sub>/R<sub>in</sub> = −10. OUT is connected to nothing (the output voltage is not measured)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/breadboard/13-inverting-input-impedance.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery 3
board: half
parts:
  U1: dip8 @ f8 LM358
  Rf: resistor g9 g8 100k cap=left
  Rin: resistor h9 h14 10k
  Rs: resistor i14 i19 10k
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [V-, 2+, W1, 1+, V+, GND, 1-, 2-]
wires:
  - -b1 -- -t1 black
  - a9 -- a10 green
  - a11 -- -t11 black
  - +t8 -- a8 red
  - j10 -- -b10 black
  - AD.V- -- j11 purple
  - AD.2+ -- j14 blue
  - AD.1+ -- h19 orange
  - AD.W1 -- j19 yellow
  - AD.V+ -- +b22 red
  - +b24 -- +t24 red
  - AD.GND -- -b26 black
  - AD.1- -- -b27 black
  - AD.2- -- -b28 black
```

</details>

- Use the first amplifier of U1 (LM358): pin 1 OUT1 (column 8), pin 2 IN1− (column 9), pin 3 IN1+ (column 10), pin 4 V− (column 11).
  The unused second amplifier is made a follower as in 5-6 (pins 7 and 6 shorted, pin 5 to GND) to fix its input
- R<sub>f</sub> (100 kΩ) is between columns 8 and 9, R<sub>in</sub> from column 9 to column 14 (X), and R<sub>s</sub> from column 14 to column 19 (W1).
  CH2 (2+) goes into column 14, and W1 and CH1 (1+) into column 19
- Pin 3 (column 10) goes to the bottom − rail through a black wire. V− goes from the V− of the AD3 straight into pin 4 (column 11)
- V+ goes from the bottom + rail over the red wire at column 24 to the top + rail and into pin 8 (`a8`). GND, 1− and 2− all go to the bottom − rail,
  which the black wire at column 1 joins to the top − rail

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, V− = −5 V. Turn on Master Enable |
| Wavegen | W1: Amplitude 0.2 V, Offset 0 V (X is 0.1 V<sub>p</sub> and the output at most 1 V<sub>p</sub>, far from the rails) |
| Network | Start 1 kHz, Stop 1 MHz, Log, Steps 101, Reference: Channel 1 |
| Export | Export the sweep result to CSV and work out Z<sub>in</sub> from H in a spreadsheet (the Network screen shows only the ratio) |

Fig. 3 is the time waveform at one point of the sweep, 100 kHz (calculated). The amplitude of X has grown to 0.65 of W1 (−3.76 dB),
and it **leads** W1 by 11°. With resistors only it should be 0.5 and 0°; the lead is the sign that Z<sub>in</sub> has become inductive (like a coil).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/scope/13-inverting-input-impedance.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 100 kHz, X (CH2) is 0.65 of W1, 11° ahead
time: 2us/div
trigger: ch1 rising 0V
ch1: {wave: sine 100kHz 0.2V, range: 100mV/div}
ch2: {wave: sine 100kHz 0.129V phase 11.3deg, range: 100mV/div}
measure: [vpp, phase]
```

</details>

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Op amp (two in the package; the first one is used) | LM358 |
| R<sub>in</sub> | Resistor (1/4 W) | 10 kΩ |
| R<sub>f</sub> | Resistor (1/4 W) | 100 kΩ |
| R<sub>s</sub> | Resistor (1/4 W, series resistor for the measurement) | 10 kΩ |
| — | Power supply | ±5 V (AD3 Supplies). Dual supplies so that the LM358 input works around 0 V |
| — | Instrument | AD3 W1, Scope 1+ (W1) and 2+ (X) |

## Values to check

Calculated values. The op amp is assumed to be a first-order model (DC gain 100 dB, GBW 1 MHz). The impedance seen into the − input is

Z<sub>x</sub> = R<sub>f</sub>/(1 + A) ≈ jω · R<sub>f</sub>/(2π · GBW)  (where A ≫ 1; ω is omega, π is pi)

so **the virtual ground looks like a coil of inductance L = R<sub>f</sub>/(2π · GBW) = 15.9 mH**.
The input impedance is Z<sub>in</sub> = R<sub>in</sub> + Z<sub>x</sub>. |Z<sub>x</sub>| equals R<sub>in</sub> at
f = R<sub>in</sub>/(2πL) ≈ 100 kHz, almost the same place as the closed-loop bandwidth (GBW/(1 + R<sub>f</sub>/R<sub>in</sub>) = 90.9 kHz).

| Frequency | \|Z<sub>x</sub>\| | Z<sub>in</sub> | H (without the 24 pF of CH2) | H (with 24 pF, the screen value) |
| --- | --- | --- | --- | --- |
| 1 kHz | 100 Ω | 10.0 kΩ | −6.06 dB, 0.3° | −6.06 dB, 0.2° |
| 10 kHz | 1.00 kΩ | 10.06 kΩ | −6.03 dB, 2.8° | −6.02 dB, 2.4° |
| 100 kHz | 9.95 kΩ | 14.8 kΩ ∠42° | −3.96 dB, 16.7° | −3.76 dB, 11.3° |
| 300 kHz | 28.7 kΩ | 33.0 kΩ | −1.61 dB, 12.1° | −1.54 dB, −9.6° |
| 1 MHz | 70.7 kΩ | 78.1 kΩ | −0.92 dB, 4.2° | −5.13 dB, −52.1° |
| (limit) | 100 kΩ | 110 kΩ | −0.76 dB | — |

−6.06 dB is a little below −6.02 dB because the 1 MΩ input resistance of CH2 is in parallel with Z<sub>in</sub> (1 MΩ ∥ 10 kΩ = 9.9 kΩ).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/graph/13-inverting-input-impedance.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Zin grows from 100 kHz, 24 pF spoils >300 kHz
x: Frequency Hz log 1k..1M
y:
  - H dB -7..0
  - Zin kΩ 0..90
lines:
  H (no 24 pF) dB:
    - 1k -6.06
    - 2k -6.06
    - 5k -6.05
    - 10k -6.03
    - 20k -5.92
    - 50k -5.29
    - 100k -3.96
    - 200k -2.29
    - 300k -1.61
    - 500k -1.15
    - 1M -0.92
  H (with 24 pF) dB:
    - 1k -6.06
    - 2k -6.06
    - 5k -6.05
    - 10k -6.02
    - 20k -5.91
    - 50k -5.23
    - 100k -3.76
    - 200k -1.99
    - 300k -1.54
    - 500k -2.12
    - 1M -5.13
  Zin kΩ:
    - 1k 10.00
    - 2k 10.00
    - 5k 10.02
    - 10k 10.06
    - 20k 10.24
    - 50k 11.40
    - 100k 14.79
    - 200k 23.70
    - 300k 33.03
    - 500k 50.00
    - 1M 78.10
notes:
  - level -6.02dB
  - mark 100k
```

</details>

What it shows:

- **Up to 10 kHz, Z<sub>in</sub> = R<sub>in</sub> (10 kΩ).** The textbook answer holds only at frequencies where the loop gain is large enough
- **At 100 kHz Z<sub>in</sub> is 14.8 kΩ, and at 1 MHz 78 kΩ.** Beyond the closed-loop bandwidth (90.9 kHz) the op amp can no longer hold
  the − input at 0 V, and what lies beyond R<sub>f</sub> starts to show. The phase leads because the virtual ground looks like a coil (15.9 mH)
- **The 24 pF input capacitance of CH2 (AD3 specification, 1 MΩ ∥ 24 pF) spoils the reading above 300 kHz.** At 1 MHz the reactance of the 24 pF
  is 6.6 kΩ, a decade smaller than the 78 kΩ of Z<sub>in</sub>. When you work out Z<sub>in</sub> from the CSV,
  subtract the instrument: 1/Z<sub>in</sub> = (1 − H)/(R<sub>s</sub> · H) − 1/1 MΩ − jω · 24 pF. The capacitance of the probe and the wires
  adds to it, so even after the subtraction, values above 300 kHz are only a rough guide
- Choose R<sub>s</sub> about equal to Z<sub>in</sub> and H sits near −6 dB, where a change in Z<sub>in</sub> shows most strongly in H

## Verification with LTspice

`sim/13-inverting-input-impedance.cir` solves Fig. 1. The op amp is the same first-order model as in 5-6 (DC gain 100 dB, GBW 1 MHz;
an assumption taken from the LM358's typical values, not a measurement). CH2 is 1 MΩ ∥ 24 pF, with the 24 pF stepped between 1 fF (none) and 24 pF.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Gain at 1 kHz (OUT/X) | −10 | 9.998 | Match |
| \|Z<sub>x</sub>\| at 10 kHz (virtual ground) | 1.00 kΩ (15.9 mH) | 999.9 Ω | Match |
| Z<sub>in</sub> (10 kHz, 100 kHz, 1 MHz) | 10.06 kΩ, 14.8 kΩ ∠42°, 78.1 kΩ | 10.06 kΩ, 14.79 kΩ ∠42.0°, 78.10 kΩ | Match |
| H (1 kHz) | −6.06 dB | 0.4976 (−6.06 dB) | Match |
| H (100 kHz, without / with 24 pF) | −3.96 dB 16.7° / −3.76 dB 11.3° | 0.6335 16.66° / 0.6485 11.28° | Match |
| H (300 kHz, without / with) | −1.61 dB / −1.54 dB | 0.8305 / 0.8373 | Match |
| H (1 MHz, without / with) | −0.92 dB / −5.13 dB | 0.8998 / 0.5537 | Match |

</details>

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Network section). The input impedance of CH2 (1 MΩ ∥ 24 pF) is from Digilent's
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf).
The GBW of the LM358 is the typical value from the datasheet.
