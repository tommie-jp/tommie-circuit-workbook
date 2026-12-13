---
book: analog-discovery
chapter: 2
id: 2-28
title: Viewing a 30 MHz sine over BNC (perfboard)
tier: 200
source: 自作
board: PF
ja: 2107517c3e238a6f4262d671fc9f8d3ba29dbc5a
---

# 2-28 Viewing a 30 MHz sine over BNC (perfboard)

With the BNC adapter attached, the AD3 Scope has a bandwidth of 30 MHz or more (9 MHz with the supplied wires; 0-5). In
this exercise you make a 30 MHz sine at that upper limit and **feed it into CH1 over a coaxial cable and BNC**. Wavegen
goes up to 12 MHz, so 30 MHz is made by a crystal oscillator (a square wave), and a third-order low-pass removes the
harmonics to make it a sine.

30 MHz is outside the range of the breadboard (3 MHz or less), so the circuit is soldered on a perfboard (the PF mark in
this book is a rough guide up to 10 MHz, but this exercise puts 30 MHz on PF as planned; leaded parts work as they are up to
30 MHz). The measuring path is also a 50 Ω coaxial cable with a termination, not the supplied wires. You look at three things here.

- Capturing 30 MHz at 125 MS/s gives only 4.17 samples per period. Does it still look like a sine?
- At the edge of the bandwidth, the amplitude looks slightly lower
- If the harmonics of the square wave (90 MHz, 150 MHz) remain, they exceed the Nyquist frequency of 62.5 MHz and **fold back** (aliasing, 2-16). That is why it is made a sine before going in

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/28-30mhz-sine-bnc.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 30 MHz oscillator square wave to sine, 50 Ω into CH1
parts:
  U1: dip8 4,5
  VCC: vcc 5,1.5 5V
  G1: ground 3,8
  C1: capacitor 1.5,2.5 1.5,4.5 100n
  G2: ground 1.5,4.5
  C2: capacitor 7,4 9,4 100n
  R1: resistor 9,4 12,4 470
  R2: resistor 12,4 12,7 56
  G3: ground 12,7
  C3: capacitor 13.5,4 13.5,7 82p
  G4: ground 13.5,7
  L1: inductor 13.5,4 16.5,4 390n
  C4: capacitor 16.5,4 16.5,7 82p
  G5: ground 16.5,7
  J1: sma 19,4
  G6: ground 19,5.5
  RT: resistor 21,4 21,7 50
  G7: ground 21,7
wires:
  - 5,1.5 -- 5,2.5
  - U1.8 -| 5,2.5
  - 1.5,2.5 -- 3,2.5 -- 5,2.5
  - U1.1 -| 3,2.5
  - U1.4 -| 3,8
  - U1.5 -| 7,4
  - 12,4 -- 13.5,4
  - 16.5,4 -- J1.1
  - J1.2 -- 19,5.5
  - J1.1 -- 21,4
notes:
  - text 4.6,6.6 center: 30 MHz crystal osc.
  - text 21,7.8 center: BNC 50 Ω term. (CH1 input)
```

</details>

- U1 is a 30 MHz crystal oscillator that runs on 5 V (a metal can the size of an 8-pin DIP). The figure is drawn with a
  typical pinout (pin 1 OE (output enable) or NC, pin 4 GND, pin 5 OUT, pin 8 VCC).
  **The pinout differs by part number, so check the datasheet of the one you have** (connecting OE to VCC enables the output)
- C2 (100 nF) blocks DC, and R1 (470 Ω) and R2 (56 Ω) lower the amplitude. R1 and R2 in parallel are 470 × 56 / 526 = 50.0 Ω,
  so the signal source seen from the low-pass is 50 Ω. The oscillator output current stays within ±2.5 V / about 500 Ω ≈ ±5 mA
- C3, L1 and C4 are a 50 Ω third-order Butterworth low-pass (cutoff 40 MHz). C = 1/(2π × 40 MHz × 50 Ω) (π (pi)) = 79.6 pF → 82 pF,
  L = 2 × 50 Ω / (2π × 40 MHz) = 398 nH → 390 nH (both E12)
- J1 is an SMA at the edge of the board. An SMA-BNC coaxial cable (about 50 cm) goes to CH1 of the BNC adapter. **Put a BNC
  50 Ω termination (feedthrough) at the CH1 input** (RT in the figure). The Scope input is 1 MΩ, so without the
  termination the low-pass load is not 50 Ω and the signal reflects at the end of the coaxial cable

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/perfboard/28-30mhz-sine-bnc.svg)

<details><summary>Figure source (perf fence)</summary>

```perf
# Perfboard wiring diagram (tommie-fence perf fence)
board:
  size: 7x5cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
unused: [U1.2, U1.3, U1.6, U1.7]
title: Fig. 2 Perfboard, component side (yellow, AD3 V+ and GND)
parts:
  U1: dip8 c13
  C1: capacitor a16 a13 100n
  C2: capacitor g13 j13 100n
  R1: resistor k13 n13 470
  R2: resistor o13 o9 56
  C3: capacitor p13 p11 82p
  L1: inductor q13 t13 390n
  C4: capacitor u13 u11 82p
  J1: sma/female-edge x13 y14
wires:
  - c13 -- c16 red
  - c10 -- b10 red
  - b10 -- b16 red
  - a16 -- b16 red
  - b16 -- c16 red
  - a13 -- a6 black
  - f10 -- f6 black
  - a6 -- b6 black
  - b6 -- f6 black
  - f6 -- o6 black
  - o6 -- p6 black
  - p6 -- u6 black
  - u6 -- x6 black
  - f13 -- g13 orange
  - j13 -- k13 orange
  - n13 -- o13 orange
  - o13 -- p13 orange
  - p13 -- q13 orange
  - t13 -- u13 orange
  - u13 -- x13 orange
  - o9 -- o6 black
  - p11 -- p6 black
  - u11 -- u6 black
  - y12 -- x12 black
  - x12 -- x6 black
notes:
  - mark b16 yellow
  - mark b6 yellow
  - text b17 red large bold center: AD3 V+
  - text b5 red large bold center: GND
  - parts
```

</details>

The 5×7 cm board is used sideways (columns A to X × rows 1 to 18, A1 at the lower left).

- U1 occupies columns C to F, rows 10 to 13 (pin 1 at C10). Pin 8 (C13) goes to the + line of row 16, pin 1 (C10) also goes up column B to +, and pin 4 (F10) goes to the GND line of row 6
- C1 (100 nF) is A16 to A13, the bypass right next to VCC
- The signal runs left to right along row 13: pin 5 (F13) → C2 → R1 → (R2 and C3 down to GND) → L1 → (C4 to GND) → J1 (center conductor at X13)
- The outer arm of J1 (Y12) goes through X12 to the GND line
- Clip the AD3 Supplies with alligator clips to B16 (V+, 5 V) and B6 (GND) at the yellow dots. CH1 is connected from J1 by the coaxial cable, so it is not clipped to the board

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, Master Enable (the oscillator current is about 10 to 20 mA as a rough guide, within the rough guide of 1 W for the USB-powered Supplies) |
| Connection | Attach the BNC adapter; J1 → SMA-BNC coaxial cable → 50 Ω termination → CH1 |
| Scope (CH1) | DC, 50 mV/div, Time 10 ns/div, Trigger rising edge of CH1 at 0 V |
| Sampling | Fastest (125 MS/s; set the system clock to 125 MHz, 2-10) |
| Measurements | Vpp and Frequency |

Fig. 3 is the screen you should see (an ideal sine, calculated values).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/28-30mhz-sine-bnc.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 30 MHz on CH1 (about 0.30 Vpp, period 33.3 ns)
time: 10ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 30MHz 150mV, range: 50mV/div}
cursors: [0, 33.33ns]
measure: [vpp, freq]
```

</details>

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Crystal oscillator (5 V, the size of an 8-pin DIP) | 30 MHz (check the pinout in the datasheet) |
| C1, C2 | Ceramic capacitor | 100 nF (104) |
| R1 | Resistor (1/4 W) | 470 Ω |
| R2 | Resistor (1/4 W) | 56 Ω |
| C3, C4 | Ceramic capacitor (C0G) | 82 pF (820) |
| L1 | Inductor (axial leads) | 390 nH (one whose self-resonance is well above 100 MHz) |
| J1 | SMA connector (female, edge-mount) | — |
| — | SMA-BNC coaxial cable (50 Ω), BNC 50 Ω termination (feedthrough) | accessories on the instrument side |
| — | Power supply | V+ of the Analog Discovery 3 (5 V) |

The power in R1 is about (2.5 V)² / 526 Ω × 470/526 ≈ 11 mW, far below half of 1/4 W.

## Values to check

Calculated values. The 0 to 5 V square wave of the oscillator becomes ±2.5 V through C2, 56/526 = 0.106 times through R1
and R2, and 1/2 by the division with the termination in the passband of the low-pass. The amplitude of the fundamental of
a square wave is 4/π × 2.5 V = 3.18 V, so the amplitude of the 30 MHz sine is
3.18 V × 0.106 × 1/2 × (low-pass loss at 30 MHz, 0.89) ≈ **0.15 V (0.30 Vpp)**.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Frequency of CH1 | 30.00 MHz (a crystal, so about ±50 ppm; rough guide) | the frequency is read correctly even at the edge of the bandwidth |
| Vpp of CH1 | 0.30 Vpp. At the edge of the Scope bandwidth it should look like 0.21 to 0.30 Vpp (taking the −3 dB point to be a little above 30 MHz) | at the edge of the bandwidth the amplitude cannot be trusted. Comparing at a lower frequency (for example with a 10 MHz oscillator) shows how much it dropped |
| samples per period | 4.17 at 125 MS/s (every 8 ns) | joining only the sample points with lines gives an angular wave. If WaveForms interpolates between samples, it looks like a sine (rough guide) |
| remaining third harmonic (90 MHz) | about 4 % of the fundamental (−29 dB). At 125 MS/s it folds back to 125 − 90 = **35 MHz** | the sine shape is slightly distorted and the shape seems to wobble from period to period. Without the low-pass, 1/3 (33 %) of the square wave folds back and the waveform falls apart |
| remaining fifth harmonic (150 MHz) | about 0.4 % of the fundamental. Folds back to 150 − 125 = 25 MHz | smaller than the third, nearly invisible to the eye |
| with the termination removed | the amplitude rises to nearly double, and the shape and size change with the length of the coaxial cable | a 50 Ω system has the designed amplitude and shape only when it is terminated |

**30 MHz is the upper limit the AD3 can show, so keep the amplitude numbers as rough guides.** Use it to check the
frequency and whether the waveform is there; to measure amplitude and harmonics correctly, use Spectrum (Chapter 4), or
the tinySA and NanoVNA (the NanoVNA and tinySA book).

## Verification with LTspice

`sim/28-30mhz-lpf.cir` (transient analysis, a 0/5 V, 30 MHz square wave with 2 ns rise, an output resistance of 20 Ω
assumed) and `sim/28-30mhz-lpf-ac.cir` (.ac of the same circuit) solve the circuit through the 50 cm coaxial cable (an
ideal 50 Ω line), the 50 Ω termination and the 1 MΩ ∥ 24 pF of CH1. The bandwidth of Scope itself is not included.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| passband gain of the low-pass (1 MHz, including R1, R2 and the termination) | 0.106 × 1/2 = 0.053 | 0.0532 | Agrees |
| −3 dB frequency | 40 MHz (design) | 37.7 MHz | Close (because of rounding to 82 pF and 390 nH, and the 24 pF of CH1) |
| gain at 30 MHz (relative to 1 MHz) | 0.89 | 0.888 (0.0472 / 0.0532) | Agrees |
| attenuation at 90 MHz and 150 MHz (relative to 1 MHz) | −21 dB and −34 dB for a third-order Butterworth | −19.7 dB and −39.4 dB | Close (because of the coaxial cable and the 24 pF) |
| Vpp at the termination | 0.30 Vpp | 0.287 Vpp | Agrees (slightly lower because of the 20 Ω output resistance of the oscillator) |
| distortion (sum of harmonics 2 to 5) | about 4 % from the third | 3.7 % (−28.7 dB) | Agrees |

</details>

The fold-back frequencies (35 MHz, 25 MHz) are the arithmetic of |n × 30 MHz − 125 MHz|.

## Sources

Original work. The Scope bandwidth (30 MHz or more with the BNC adapter) and the maximum of 125 MS/s are from Digilent's
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf).

See also: [Butterworth filter (Wikipedia)](https://en.wikipedia.org/wiki/Butterworth_filter), [Aliasing (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/エイリアシング)
