---
book: analog-discovery
chapter: 5
id: 5-6
title: Gain and bandwidth (GBW) of a non-inverting op amp amplifier
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 04ad681eb6fb8104e991e34780f342439ec1754f
---

# 5-6 Gain and bandwidth (GBW) of a non-inverting op amp amplifier

The **gain-bandwidth product (GBW)** of an op amp is the relation "gain × bandwidth ≈ constant".
Change the gain of a non-inverting amplifier and measure with Network how the bandwidth (−3 dB point) moves.
Use an LM358 (GBW ≈ 1 MHz, typical value from the datasheet).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/circuit/06-non-inverting-gbw.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Non-inverting amplifier
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
  G2: ground 3,3
  U1: opamp 6,2 +up
  Rin: resistor 7,3 7,4 1k
  G3: ground 7,4
  Rf: resistor 7,3 9,3 10k
  M2: voltmeter 10,2 10,4 l=$\mathrm{CH2}$
  G4: ground 10,4
wires:
  - 1,1 -- 3,1
  - 3,1 -- 5,1 |- U1.+
  - U1.- -| 5,3 -- 7,3
  - U1.out -- 9,2 -- 10,2
  - 9,3 -- 9,2
spice:
  U1: vp=5 vn=-5
```

</details>

Gain A<sub>v</sub> = 1 + R<sub>f</sub> / R<sub>in</sub>. The figure shows R<sub>f</sub> = 10 kΩ
(A<sub>v</sub> = 11). **Swap R<sub>f</sub> for 100 kΩ and A<sub>v</sub> = 101.**
Keep the W1 Amplitude at 20 mV (so that the output stays away from the supply rails).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/breadboard/06-non-inverting-gbw.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery
board: half
parts:
  U1: dip8 @ f8 LM358
  Rin: resistor i9 i4 1k
  Rf: resistor g9 g8 10k
  AD:
    type: device
    at: bottom
    label: Analog Discovery
    pins: [2+, 1+, V-, W1, GND, 1-, 2-, V+]
wires:
  - -b1 -- -t1 black
  - j4 -- -b4 black
  - a9 -- a10 green
  - a11 -- -t11 black
  - +t8 -- a8 red
  - AD.2+ -- j8 blue
  - AD.1+ -- j10 orange
  - AD.V- -- j11 purple
  - i10 -- i12 yellow
  - AD.W1 -- j12 yellow
  - AD.GND -- -b14 black
  - AD.1- -- -b15 black
  - AD.2- -- -b16 black
  - AD.V+ -- +b18 red
  - +b20 -- +t20 red
```

</details>

- U1 (LM358) holds two amplifiers. The first one is used (pin 1 OUT, pin 2 IN−, pin 3 IN+,
  pin 4 V−). Of pins 5 to 8, pin 8 is V+ and pins 5 to 7 are the unused amplifier (pin 5 IN2+, pin 6 IN2−, pin 7 OUT2)
- **On the unused side, short pin 7 (OUT2) to pin 6 (IN2−) and tie pin 5 (IN2+) to GND**
  (`a9 -- a10` and `a11 -- -t11`). Making it a follower fixes its input and prevents oscillation and undefined behavior
- Pin 3 (IN1+, the + in the schematic above) takes W1 and CH1, pin 1 (OUT1) takes CH2, pin 2 (IN1−) takes
  R<sub>in</sub>, and R<sub>f</sub> spans pins 1 and 2. Pin 3 (column 10) needs two wires, W1 and CH1, so
  a short yellow wire (`i10 -- i12`) extends it to column 12 and W1 goes there
- The AD is placed on the bottom strip (most of what it connects to is in the lower block). V+ goes from the bottom + rail
  over the red wire at column 20 to the top + rail and into pin 8 (`a8`). GND goes to the bottom − rail, and
  the black wire at column 1 (`-b1 -- -t1`) joins it to the top − rail (pin 5's GND is there)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, V− = −5 V. Turn on Master Enable (as in 1-1) |
| Wavegen | W1: Amplitude 20 mV |
| Network | Start 1 kHz, Stop 1 MHz, Log, Steps 101, Reference: Channel 1 |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/scope/06-non-inverting-gbw.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Gain 11, at 1 kHz CH2 is 11 × CH1 (20 → 220 mV)
time: 500us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 20mV, range: 10mV/div}
ch2: {wave: sine 1kHz 220mV, range: 100mV/div}
measure: [vpp]
```

</details>

Fig. 3 is the screen at 1 kHz, well below the bandwidth (calculated). CH1 is at 10 mV/div and CH2 at 100 mV/div, a scale ten times larger, so
even though the waves look the same height, CH2 is 11 times CH1. The Vpp is 0.04 V on CH1 and 0.44 V on CH2. With R<sub>f</sub> at 100 kΩ, CH2 grows to 2.02 V<sub>p</sub>.

## Values to check

Calculated values. With GBW ≈ 1 MHz (typical value from the LM358 datasheet),
**bandwidth (−3 dB) ≈ GBW / A<sub>v</sub>**.

| R<sub>f</sub> | Gain A<sub>v</sub> | DC gain (dB) | Expected bandwidth (−3 dB) |
| --- | --- | --- | --- |
| 10 kΩ | 11 | 20.8 dB | 90.9 kHz |
| 100 kΩ | 101 | 40.1 dB | 9.90 kHz |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/graph/06-non-inverting-gbw.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Gain 11 → 101 moves −3 dB from 90.9 kHz to 9.90 kHz
x: Frequency Hz log 1k..1M
y: Gain dB 0..60
lines:
  Av = 11 dB: 20*log10(11/sqrt(1+(x*11/1M)^2))
  Av = 101 dB: 20*log10(101/sqrt(1+(x*101/1M)^2))
  Open loop (GBW 1 MHz) dB: 20*log10(1M/x)
notes:
  - mark 9.90k
  - mark 90.9k
```

</details>

What it shows (Fig. 4):

- Once each line starts to fall from its flat part, it follows the open-loop line (GBW ÷ f).
  The band edge is where the "flat gain line" and the "GBW line" cross
- The marks read 37.1 dB on the Av = 101 line at 9.90 kHz (40.1 − 3) and 17.8 dB on the Av = 11 line at 90.9 kHz (20.8 − 3)

What it shows:

- **Ten times the gain gives almost 1/10 of the bandwidth.** 90.9 kHz → 9.90 kHz,
  almost exactly 1/10 (within the range where the approximation of a constant GBW holds)
- The output amplitude is at most 20 mV × 101 ≈ 2.02 V<sub>p</sub> at A<sub>v</sub> = 101.
  The dV/dt it needs from the slew rate is 2π × 9.9 kHz × 2.02 V ≈ 0.126 V/µs (π is pi),
  within the slew rate of the LM358 (about 0.3 V/µs): the waveform is measured without being rounded off
- If the measured bandwidth comes out lower than this calculated value, the sample may have a GBW below the datasheet's typical value,
  or the stray capacitance of the breadboard (Chapter 8) may be at work

## Verification with LTspice

`sim/06-non-inverting-gbw.cir` solves Fig. 1. The op amp is a first-order model (DC gain 100 dB, GBW = 1 MHz; an assumption taken from the LM358's typical values, not a measurement). R<sub>in</sub> = 1 kΩ, R<sub>f</sub> = 10 kΩ / 100 kΩ.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Low-frequency gain (R<sub>f</sub> 10 kΩ) | 20.8 dB (×11) | 20.83 dB (1 kHz) | Match |
| −3 dB point (R<sub>f</sub> 10 kΩ) | 90.9 kHz | 90.9 kHz | Match |
| Low-frequency gain (R<sub>f</sub> 100 kΩ) | 40.1 dB (×101) | 40.03 dB (1 kHz; 0.06 dB low because the loop gain, 1 MHz / 1 kHz = 1000, is finite) | Match |
| −3 dB point (R<sub>f</sub> 100 kΩ) | 9.90 kHz | 10.0 kHz (the point 3 dB below the 1 kHz value of 40.03 dB; the closed-loop pole is at 9.91 kHz) | Match |
| Gain at 10 kHz with 100 kΩ | 37.1 dB (mark in Fig. 4) | 37.03 dB | Match |

</details>

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Network section). The GBW of the LM358 is the typical value from the datasheet.
