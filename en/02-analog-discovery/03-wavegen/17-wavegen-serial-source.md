---
book: analog-discovery
chapter: 3
id: 3-17
title: Using the signal generator as a serial signal source (instead of Patterns)
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 36615af0d1767aeece93467eb21efb2fdc6612a9
---

# 3-17 Using the signal generator as a serial signal source (instead of Patterns)

A serial (UART) signal is usually put out from a DIO by Patterns (the pattern generator). But the DIO output is fixed at 0 V / 3.3 V (specification).
When you want a signal that uses a **negative voltage** like RS-232, a 5 V or 12 V swing, or deliberately slowed edges, write
one frame as a sequence of voltages in the Wavegen **Custom** (3-4), and it becomes a signal source of any shape within ±5 V.
Here W1 puts out an 'A' at ±5 V in the RS-232 polarity (1 is negative, 0 is positive), one 2SC1815 stage converts it to 0 V / 3.3 V into DIO0,
and the Logic UART decoder checks that it comes back as 'A'.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/circuit/17-wavegen-serial-source.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 2SC1815 turns plus/minus 5 V serial into 3.3 V logic
parts:
  V1: square 1,4 1,6 l=$\mathrm{W1}$
  M1: voltmeter 3,4 3,6 l=$\mathrm{CH1}$
  R1: resistor 3,4 5,4 10k
  D1: diode 5,6 5,4 1N4148
  Q1: npn 7,4 2SC1815
  VCC: vcc 7,1 3.3V
  R2: resistor 7,1 7,3 4.7k
  M2: voltmeter 9,3 9,6 l=$\mathrm{CH2}$
  DIO: port 11,3 out
  G1: ground 1,7
wires:
  - 1,4 -- 3,4
  - 5,4 -- 6,4
  - 6,4 -- Q1.B
  - 7,3 -- Q1.C
  - 7,3 -- 9,3 -- 11,3
  - Q1.E -- 7,6
  - 1,6 -- 1,7 -- 3,7 -- 5,7 -- 7,7 -- 9,7
  - 3,6 -- 3,7
  - 5,6 -- 5,7
  - 7,6 -- 7,7
  - 9,6 -- 9,7
```

</details>

- V1 (W1) is one Custom frame. R1 (10 kΩ) sets the base current. When W1 is +5 V, I<sub>B</sub> = (5 − 0.7) / 10 kΩ = 0.43 mA, Q1 saturates
  and the collector is about 0 V. When it is −5 V, Q1 turns off and R2 (4.7 kΩ) pulls the collector up to 3.3 V. The W1 polarity comes out inverted
- D1 (1N4148) stops the base at about −0.6 V when W1 is −5 V. The emitter-base reverse breakdown voltage of the 2SC1815 is 5 V (datasheet); without the guard it would sit exactly at the limit
- The collector (port DIO) goes to DIO0. CH1 is W1, CH2 is the collector. The 3.3 V is V+ of the Supplies

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/breadboard/17-wavegen-serial-source.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 One 2SC1815 stage (collector to DIO0 and 2+)
board: half
parts:
  Q1: transistor e14 e15 e16 2SC1815 cap=below
  R1: resistor c16 c22 10k
  D1: diode b16(K) b19(A) 1N4148 cap=above
  R2: resistor b10 b15 4.7k cap=above
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 1-, 2-, V+, 2+, DIO0, 1+, W1]
wires:
  - AD.GND -- -t2 black
  - AD.1- -- -t3 black
  - AD.2- -- -t4 black
  - a10 -- +t10 red
  - a14 -- -t14 black
  - a19 -- -t19 black
  - AD.V+ -- +t8 red
  - AD.2+ -- c15 blue
  - AD.DIO0 -- d15 purple
  - AD.1+ -- b22 orange
  - AD.W1 -- a22 yellow
```

</details>

- Insert Q1 (2SC1815) into columns 14, 15 and 16 of row e with the flat face toward you. From the left, E, C, B. E (column 14) goes to the − rail
- R1 goes from column 22 (W1, 1+) to column 16 (B). D1 has its cathode (stripe) in column 16 (B) and its anode in column 19, and column 19 goes to the − rail
- R2 goes from column 15 (C) to column 10, and column 10 to the + rail (V+ 3.3 V). DIO0 (purple) and 2+ (blue) are taken from column 15

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| Q1 | NPN transistor | 2SC1815 (GR or Y) |
| R1 | Resistor (base) | 10 kΩ |
| R2 | Resistor (collector pull-up) | 4.7 kΩ |
| D1 | Small-signal diode | 1N4148 |
| — | Power supply | 3.3 V (V+ of the AD3 Supplies, matched to the DIO logic voltage) |
| — | Instrument | Analog Discovery 3 (W1, Scope CH1 and CH2, Logic DIO0) |

## Instrument settings

'A' is 0x41 = 0100 0001. UART sends the LSB (least significant bit) first, so the sequence of logic ones and zeros is
idle 1 → start 0 → 1 0 0 0 0 0 1 0 → stop 1. W1 inverts this and puts out a 1 as −5 V and a 0 as +5 V.

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Custom, one period of 20 bits (from the start: start, 8 data, stop, 10 idle). A 200-point CSV with 10 points per bit (values +1 / −1). **Frequency 480 Hz** (9600 ÷ 20), Amplitude 5 V, Offset 0 V |
| Supplies | V+ 3.3 V on |
| Scope | CH1: Range 2 V/div, CH2: Range 1 V/div, position −3 div. Time 200 µs/div, trigger CH1 rising edge 0 V, position −4 div |
| Logic | DIO0 as input. Interpreter (decoder) UART, 9600 bit/s, 8 bit, no parity, 1 stop bit (8N1) |

Of the 20 bits in one period, the last 10 are idle (−5 V), so there is a 1 ms gap between frames and each one lines up on the start edge.
Whether WaveForms makes steps between the points or joins them with straight lines is **not verified**. With 10 points per bit, either way the edge width stays under 10 % of a bit.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/scope/17-wavegen-serial-source.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 W1 ±5 V (CH1) inverted to 0 V / 3.3 V (CH2)
time: 200us/div
trigger: ch1 rising 0V at -4div
ch1: {wave: = -5V + 10V * (step(t) * step(104.17us - t) + step(t - 208.33us) * step(729.17us - t) + step(t - 833.33us) * step(937.5us - t)), range: 2V/div}
ch2: {wave: = 1.66V - 0.324 * ch1, range: 1V/div, position: -3div}
cursors: [52us, 156us]
measure: [vmax, vmin]
```

</details>

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/logic/17-wavegen-serial-source.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 The UART on DIO0 decodes to 'A' (0x41)
device: ad3
time: 200us/div
start: -200us
sample: 1MHz
signals:
  RXD: dio0 pattern 10100000101 bit 104.17us from -104.17us
decode:
  Serial: uart RXD baud 9600 8N1 ascii
cursors: [52us, 156us]
trigger: RXD falling at 0s
```

</details>

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| CH1 high / low | +5.00 V / −5.00 V | Amplitude 5 V multiplies the Custom values ±1 |
| CH2 low (W1 at +5 V) | about 0.04 V | Q1 saturates. Well below the DIO low limit of 0.8 V (specification) |
| CH2 high (W1 at −5 V) | about 3.28 V | divider of R2 and the DIO 1 MΩ pull-down (specification). Well above the high minimum of 2.0 V |
| Width of one bit | 104.17 µs (9600 bit/s) | 480 Hz × 20 bits = 9600. The cursors are in the middle of the start bit (52 µs) and of d0 (156 µs) |
| Most negative base voltage | about −0.55 V | D1 stops it. Well away from the reverse breakdown voltage of 5 V |
| W1 current | ±0.44 mA | far below the limit of 30 mA (3-5) |
| Logic decoder | 'A' (0x41), one character every 1 ms | what was put out inverted is inverted again by the transistor and back to the original |

Gains and losses of using the Wavegen instead of Patterns:

- **Gain**: the voltage is free within ±5 V (negative voltages, 5 V logic, in-between voltages). You can slow the edges with Custom points,
  or deliberately add noise (3-7) to test how robust the receiver is
- **Loss**: only two lines, W1 and W2 (the DIO has 16). The speed is also limited by the 12 MHz bandwidth (3-15) and the number of points.
  Writing one frame into a CSV yourself takes effort, and the CSV has to be remade each time the character changes (making it with Script (1-5) is easier)

## Verification with LTspice

`sim/17-wavegen-serial-source.cir` runs a transient analysis of the circuit of Fig. 1 with W1 as the ±5 V 'A' frame (piecewise-linear, 1 µs edges).
The 2SC1815 is the same approximate model as in other exercises, and DIO0 is 1 MΩ and 10 pF (the capacitance is an assumption); not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| CH2 low | about 0.04 V | 0.038 V | Match |
| CH2 high | about 3.28 V | 3.285 V | Match |
| Most negative base voltage | about −0.55 V | −0.548 V | Match |
| W1 current | ±0.44 mA | +0.434 / −0.445 mA | Match |
| Edge delay (time of crossing 1.65 V) | under 1 % of a bit | falling 0.71 µs, rising 0.56 µs | Match (0.7 % of 104 µs) |

</details>

The decoded 'A' is checked with the reading of the logic fence (Fig. 4. Sequence 1010000010 1 → 0x41).

## Sources

Original work. Instrument names and operation from Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the sections on the Wavegen Custom and the Logic Interpreter). The DIO logic voltages and the 1 MΩ pull-down are from
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
(the Digital Channels table).
See also: [RS-232 (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/RS-232)
