---
book: analog-discovery
chapter: 9
id: 9-4
title: Two-tone IMD (Wavegen 2 ch + FFT)
tier: 100
source: 自作 (計器の操作は Digilent の Using the Waveform Generator と Using the Spectrum Analyzer)
board: BB
ja: 0d08a16c6b6313b771b26233132a824b9d07f222
---

# 9-4 Two-tone IMD (Wavegen 2 ch + FFT)

Put out two sine waves of nearby frequencies on W1 and W2, add them with resistors, and feed them into the same LM358
non-inverting amplifier as in 9-2. **If the amplifier is even slightly nonlinear**, the FFT of the output shows not
only the two original frequencies (the fundamentals) but also **intermodulation (IMD) products** made from their
combinations. Third-order intermodulation appears right next to the fundamentals, so a filter cannot remove it — this
is the entrance to the distortion that radios and mixers dislike.

What is looked at is the frequency content of the output, so the figure is a spectrum graph, not an oscilloscope
screen.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/circuit/04-two-tone-imd.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 W1 and W2 summed by resistors into the amplifier
parts:
  AD:
    type: device
    at: 2,6
    label: Analog Discovery
    pins: [2+, V+, W1, W2, 1+, 1-, 2-, GND]
    turn: mirror
  Rsuma: resistor 6,5 8,5 10k
  Rsumb: resistor 10,7 8,7 10k
  Cin: capacitor 10,5 12,5 1u
  R1: resistor 14,3 14,5 100k
  R2: resistor 14,5 14,7 100k
  U1: opamp 17,5.35 +up LM358
  Rf: resistor 20,7 16,7 10k
  Rg: resistor 16,7 16,9 1k
  Cg: capacitor 16,9 16,11 10u
  G1: ground 16,11
  G2: ground 14,7
  G3: ground 5,8
wires:
  - AD.W1 -| 6,5
  - AD.W2 -| 8,7
  - 8,5 -- 10,5
  - 10,7 -- 10,5
  - AD.V+ -| 5,3
  - 5,3 -- 14,3
  - 12,5 -- 13,5 -- 14,5
  - AD.1+ -| 7,9
  - 7,9 -- 13,9 -- 13,5
  - 14,5 -| U1.+
  - U1.- -| 16,7
  - U1.out -| 20,7
  - AD.2+ -| 4,2
  - 4,2 -- 21,2 -- 21,7
  - 20,7 -- 21,7
  - AD.GND -| 4,8
  - AD.2- -| 5,8
  - AD.1- -| 6,8
  - 4,8 -- 5,8 -- 6,8
style:
  pitch: 1.2
spice:
  U1: vp=5 vn=0
```

</details>

- Rsuma and Rsumb (10 kΩ (kilohms) each) are the resistors that add W1 and W2. **At the summing point each amplitude
  is halved** (a divider of equal resistors), so set the amplitude on the Wavegen side to twice the target
- The amplifier itself is the same LM358 non-inverting amplifier (gain 11) as in 9-2 and 9-3
- 1+ is the bias point at the input, 2+ is the output

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/breadboard/04-two-tone-imd.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery
board: half
parts:
  Rsuma: resistor b3 b7 10k
  Rsumb: resistor d7 d4 10k
  Cin: capacitor/ceramic a7 a10 1u
  U1: dip8 @ e14 r180 LM358
  R1: resistor e13 e10 100k
  R2: resistor c10 c14 100k
  Rf: resistor h19 h22 10k
  Rg: resistor i22 i26 1k
  Cg: capacitor/electrolytic g26(+) g29(-) 10uF v=16V
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [W1, W2, V+, GND, 1-, 1+, 2+, 2-]
wires:
  - AD.V+ -- +t7 red
  - AD.GND -- -t9 black
  - AD.W1 -- a3 yellow
  - AD.W2 -- a4 green
  - AD.1+ -- a15 orange
  - AD.1- -- -t11 black
  - AD.2+ -- a17 gray
  - AD.2- -- -t19 black
  - a13 -- +t13 red
  - a14 -- -t14 black
  - b10 -- b15 orange
  - b17 -- b19 gray
  - c16 -- c22 blue
  - e19 -- f19 gray
  - e22 -- f22 blue
  - j14 -- -b14 black
  - g15 -- g16 green
  - j17 -- +b17 red
  - j29 -- -b29 black
  - +t30 -- +b30 red
  - -t1 -- -b1 black
```

</details>

- The far ends of Rsuma (W1 side, column 3) and Rsumb (W2 side, column 4) meet at column 7. This is the node where
  the two sine waves are added, and through Cin (columns 7–10) it enters the same bias point as in 9-2 (column 10,
  to 3=IN1+ through `b10 -- b15`)
- Placing the chip with `r180` and building the feedback parts (Rf, Rg, Cg) in the lower block on the right is the
  same as 9-2. Rsuma and Rsumb added on the left move the chip two columns to the right (e14)
- The unused second amplifier of the LM358 is fixed as a follower as in 9-2 (7=OUT2 and 6=IN2− shorted by
  `g15 -- g16`, 5=IN2+ to GND by `j14 -- -b14`)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, turn on Master Enable |
| Wavegen | W1: Sine 10 kHz, W2: Sine 11 kHz. Both at an amplitude of 40 mV (the resistors halve it, so 20 mV of each actually reaches the input) |
| Spectrum | Range 0–20 kHz, Flat-top window (to read amplitudes correctly), show CH2 (output) |

## Values to check

Calculated values. The fundamentals are 10 kHz and 11 kHz, as set on W1 and W2. The frequencies of the third-order
intermodulation products follow from the formulas 2f1 − f2 and 2f2 − f1 (calculated values, independent of the sweep
settings).

| Frequency | What appears | Origin |
| --- | --- | --- |
| 9 kHz | one of the IM3 products | 2×10k − 11k |
| 10 kHz | fundamental (W1) | — |
| 11 kHz | fundamental (W2) | — |
| 12 kHz | one of the IM3 products | 2×11k − 10k |

**The absolute size of IM3 is set by the nonlinearity peculiar to the LM358 and can only be checked by measurement,
but the "slope" when the input changes follows from theory.** Assuming a weak nonlinearity (a polynomial up to third
order), the amplitude of the fundamentals is proportional to the input (slope 1) and the amplitude of IM3 to the cube
of the input (slope 3). **Doubling the input amplitude (6 dB up) raises the fundamentals by 6 dB but IM3 by 18 dB** —
the basic way to read a two-tone IMD measurement is that IM3 grows fast as the input goes up. The closer you get to
the 1 dB compression point of 9-3, the more this slope breaks down (the nonlinearity gets stronger).

The height of IM3 itself is decided only by measurement, so the figure draws only "how they grow when the input goes
up" (both as increases relative to the present input taken as 0 dB).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/graph/04-two-tone-imd.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 3 Input +6 dB gives fundamental +6 dB, IM3 +18 dB
x: Input increase dB 0..12
y: Output increase dB 0..40
lines:
  Fundamental (slope 1) dB: x
  IM3 (slope 3) dB: 3*x
notes:
  - mark 6
```

</details>

What it shows:

- The gap between the two lines (fundamental vs IM3) narrows by 2 dB for every 1 dB of input
- When the measured IM3 starts to leave this slope of 3, you are nearing the compression of 9-3

## Verification with LTspice

This exercise is out of scope for LTspice. What we want to check is the height of the IM3 made by the weak nonlinearity of the LM358, but a simple SPICE model is perfectly linear until the output reaches 3.5 V,
and gives no IM3 (only the distortion after clipping). Even the manufacturer's detailed model does not include the spread between real parts.
The frequencies and the slope can be checked by arithmetic.

- Frequencies: 2 × 10 kHz − 11 kHz = 9 kHz, 2 × 11 kHz − 10 kHz = 12 kHz (as in the table of the text)
- Slope: the third-order term is the cube of the input, so 6 dB more input gives 18 dB more (as in Fig. 3 of the text)

## Sources

Original work. Instrument names and operation follow Digilent's
[Using the Waveform Generator](https://digilent.com/reference/test-and-measurement/guides/waveforms-waveform-generator)
and
[Using the Spectrum Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-spectrum-analyzer).
