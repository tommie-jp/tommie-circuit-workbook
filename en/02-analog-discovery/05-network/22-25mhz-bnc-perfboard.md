---
book: analog-discovery
chapter: 5
id: 5-22
title: Up to 25 MHz (BNC, perfboard)
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: PF
ja: 55ef871fc35f0cd95ca9fb9344a62e49a09918b3
---

# 5-22 Up to 25 MHz (BNC, perfboard)

As seen in 5-8, with the supplied wires (2×15 header) the input bandwidth of the AD3 tops out at 9 MHz.
Fit the **BNC adapter** and the Scope bandwidth extends to 30 MHz or more (AD3 specification), and the Network sweep gives meaningful values up to the limit
that can be chosen in WaveForms (1/4 of the system clock, 25 MHz by default). In this exercise a third-order 15 MHz low-pass filter is built on
a perfboard, connected to the AD3 with edge SMA connectors and coax, and swept up to 25 MHz.
It is above 10 MHz, so no breadboard is used (Chapter 8). The effect of the coax seen in 5-19 is no longer negligible here.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/circuit/22-25mhz-bnc-perfboard.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 50 Ω third-order LPF to the AD3 via BNC, 30 cm coax
parts:
  V1: sine 1,2 1,4 l=$\mathrm{W1}$
  G1: ground 1,4
  M1: voltmeter 3,2 3,4 l=$\mathrm{CH1}$
  G2: ground 3,4
  T1: tline 4,2 7,2 50
  R1: resistor 8,2 10,2 51
  C1: capacitor 11,2 11,4 220p
  G3: ground 11,4
  L1: inductor 11,2 14,2 1u
  C2: capacitor 14,2 14,4 220p
  G4: ground 14,4
  T2: tline 15,2 18,2 50
  Rt: resistor 19,2 19,4 50 l=$\mathrm{R_t}$
  G5: ground 19,4
  M2: voltmeter 21,2 21,4 l=$\mathrm{CH2}$
  G6: ground 21,4
wires:
  - 1,2 -- 3,2
  - 3,2 -- 4,2
  - 7,2 -- 8,2
  - 10,2 -- 11,2
  - 14,2 -- 15,2
  - 18,2 -- 19,2
  - 19,2 -- 21,2
notes:
  - text 7.5,1.5 small center: J1
  - text 14.5,1.5 small center: J2
```

</details>

- C1, L1 and C2 form a third-order Butterworth filter for a 50 Ω system (the calculated values 212 pF and 1.06 µH rounded to the E12 values 220 pF and 1.0 µH). −3 dB is at 15.4 MHz
- R1 (51 Ω) is the source resistance. W1 is set to **0 Ω** with the jumper on the BNC adapter, and the 50 Ω source is made at the entrance of the board.
  CH1 looks at W1 itself (the EMF) through the BNC T splitter on W1, so the in-band ratio is 1/2 (−6.02 dB)
- T1 and T2 are **30 cm** of 50 Ω coax (BNC–SMA). R<sub>t</sub> is a 50 Ω BNC feed-through terminator placed just before CH2. J1 and J2 are the edge SMA connectors of the board

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/perfboard/22-25mhz-bnc-perfboard.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
title: Fig. 2 LPF on a perfboard (two edge SMAs, 50 Ω system)
board:
  size: 7x5cm
  h: 1.6mm
  material: FR-4
  slots: on
  silk: board
parts:
  J1: sma/female-edge a10 011
  R1: resistor b10 e10 51
  C1: capacitor f10 f9 220p
  L1: inductor h10 p10 1u
  C2: capacitor r10 r9 220p
  J2: sma/female-edge x10 y11
wires:
  - a10 -- b10
  - e10 -- f10
  - f10 -- h10
  - p10 -- r10
  - r10 -- x10
  - 09 -- f9 black
  - f9 -- r9 black
  - r9 -- y9 black
notes:
  - text b13 red bold: from W1 (30 cm coax)
  - text p13 red bold: to CH2 (50 Ω end)
```

</details>

- A 5×7 cm perfboard is used landscape, with row 10 as the signal path and row 9 as the GND strip. J1 (left) and J2 (right) are edge SMA connectors;
  their outer metal is soldered to the GND strip of row 9 at the edge pads (column 0 and column Y)
- Cut the part pins short. C1 and C2 stand in adjacent holes from row 10 to row 9 (long pins become a few nH of inductance at 25 MHz and
  change the depth of the attenuation). L1 is a 1.0 µH axial inductor
- The AD3 is connected by coax only (the AD3 is not drawn in the board figure). 30 cm of coax runs from the T splitter on W1 to J1, and 30 cm of coax from J2 to the 50 Ω terminator on CH2

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Hardware | Fit the BNC adapter. The W1 output jumper is at 0 Ω |
| Wavegen | W1: Amplitude 0.5 V, Offset 0 V (about 100 Ω for R1 and the LPF input, a current of about 5 mA) |
| Network | Start 100 kHz, Stop 25 MHz, Log, Steps 201, Reference: Channel 1. Choose an upper limit above 9 MHz (per the specification it can be chosen up to 1/4 of the system clock, and tops out at the input bandwidth) |
| Averaging | Plenty. The Wavegen bandwidth is 12 MHz @ −3 dB with BNC, so the signal is small at 25 MHz (the ratio cancels the drop, but the noise grows; rough guide) |

Fig. 3 is the time waveform at 15 MHz (calculated). CH2 is 0.37 of CH1 (−8.6 dB) and lags by 149° because of the LPF and the two coax cables.
At 125 MS/s, 15 MHz gives 8.3 points per period, so the shape can be read even as a time waveform.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/scope/22-25mhz-bnc-perfboard.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 15 MHz, CH2 0.37×, 149° late (LPF and two coaxes)
time: 20ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 15MHz 0.5V, range: 200mV/div}
ch2: {wave: sine 15MHz 0.185V phase -149deg, range: 200mV/div}
measure: [vpp, phase]
```

</details>

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| C1, C2 | Ceramic capacitor (C0G, 221) | 220 pF each |
| L1 | Inductor (axial) | 1.0 µH, with an SRF of 100 MHz or more (rough guide) |
| R1 | Resistor (1/4 W, source resistance) | 51 Ω |
| J1, J2 | Edge SMA (female) | 2 |
| — | Perfboard | 5×7 cm, 1.6 mm FR-4, with edge pads |
| T1, T2 | BNC–SMA coax (50 Ω) | 30 cm each |
| R<sub>t</sub> | 50 Ω BNC feed-through terminator | 1 |
| — | BNC T splitter | 1 |
| — | Power supply | not used |
| — | Instrument | AD3 + BNC adapter, W1, Scope 1 and Scope 2 |

## Values to check

Calculated values with ideal L and C, lossless 50 Ω coax (delay 1.52 ns per 30 cm), and CH2 as 1 MΩ ∥ 24 pF with the 50 Ω termination (assumed).
For comparison, the table includes the S21 of the same LPF in an ideal 50 Ω system minus 6.02 dB (CH1 is the EMF, so the in-band value is −6.02 dB).

| Frequency | Ideal S21 − 6.02 dB | 30 cm coax (this exercise) | 1 m coax (for comparison) |
| --- | --- | --- | --- |
| 1 MHz | −6.02 dB | −6.11 dB | −6.10 dB |
| 10 MHz | −6.26 dB | −6.33 dB | −6.08 dB |
| −3 dB point (−9.02 dB) | 15.4 MHz | 15.5 MHz | 18.9 MHz |
| 25 MHz | −19.4 dB | −18.9 dB | **−14.7 dB** |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/graph/22-25mhz-bnc-perfboard.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 LPF to 25 MHz, 30 cm coax near ideal, 1 m swells
x: Frequency Hz log 1M..25M
y: Gain dB -25..0
lines:
  Ideal S21 − 6 dB dB:
    - 100k -6.02
    - 1M -6.02
    - 3M -6.02
    - 5M -6.02
    - 7M -6.04
    - 10M -6.26
    - 12M -6.80
    - 14M -7.90
    - 15M -8.68
    - 16M -9.59
    - 18M -11.68
    - 20M -13.93
    - 22M -16.17
    - 25M -19.35
  Coax 30 cm dB:
    - 100k -6.11
    - 1M -6.11
    - 3M -6.11
    - 5M -6.10
    - 7M -6.12
    - 10M -6.33
    - 12M -6.85
    - 14M -7.90
    - 15M -8.64
    - 16M -9.51
    - 18M -11.50
    - 20M -13.66
    - 22M -15.82
    - 25M -18.88
  Coax 1 m dB:
    - 100k -6.11
    - 1M -6.10
    - 3M -6.07
    - 5M -6.03
    - 7M -6.01
    - 10M -6.08
    - 12M -6.26
    - 14M -6.65
    - 15M -6.94
    - 16M -7.32
    - 18M -8.38
    - 20M -9.86
    - 22M -11.67
    - 25M -14.70
notes:
  - level -9.02dB
  - mark 15.4M
  - mark 25M
```

</details>

What it shows:

- **With the BNC adapter and a 50 Ω system, the shoulder and attenuation of the LPF can be read up to 25 MHz, beyond the 9 MHz wall.** At 25 MHz the gain is about 13 dB below the band
  (−13.3 dB for an ideal third-order Butterworth)
- **Above 10 MHz the length of the coax changes the reading.** With 30 cm the error at 25 MHz is about 0.5 dB, but with 1 m it swells by +4.7 dB and
  the −3 dB point moves to 18.9 MHz. In the stopband of the LPF the input reflection is large, and the length of the coax between the source (0 Ω) and R1 changes
  the voltage that reaches the board. The higher the frequency, the shorter the coax should be
- At 1 MHz it is −6.11 dB, 0.09 dB low, because R1 is 51 Ω rather than 50 Ω and because of the 1 MΩ of CH2
- To read the S21 exactly as in theory, put the 50 Ω source on the AD3 side (the 50 Ω setting of the BNC adapter jumper) and take out the incident voltage at the board entrance
  with a directional coupler, or measure with a VNA (the NanoVNA book). The AD3 Network sees only the ratio of two voltages, so it cannot separate out the reflection
- If it does not work, replace the board with an SMA through (a straight adapter), sweep, and first check that the result is flat near 0 dB. Without R1 the in-band value is 0 dB, and
  at 25 MHz the 24 pF of CH2 and the 60 cm of coax lift it by about +0.7 dB (calculated)

## Verification with LTspice

`sim/22-25mhz-bnc-perfboard.cir` runs an AC analysis of Fig. 1 with ideal L and C and lossless coax (an **assumption**). The coax delay was stepped through 1.52 ns (30 cm),
5.05 ns (1 m) and 1 fs (none), and the S21 of the same LPF in an ideal 50 Ω system was solved in the same deck.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Ideal S21 (15 MHz, 25 MHz) | −2.66 dB, −13.3 dB | 0.7364 (−2.66 dB), 0.2154 (−13.33 dB) | Match |
| 30 cm at 1 MHz and 10 MHz | −6.11 dB, −6.33 dB | 0.4950 (−6.11 dB), 0.4824 (−6.33 dB) | Match |
| 30 cm at 15 MHz | 0.37 times (Fig. 3) | 0.3698 | Match |
| 30 cm at 25 MHz | −18.9 dB | 0.1137 (−18.88 dB) | Match |
| 1 m at 25 MHz | −14.7 dB | 0.1840 (−14.70 dB) | Match |
| −9.02 dB point (30 cm, 1 m) | 15.5 MHz, 18.9 MHz | 15.45 MHz, 18.93 MHz | Match |

</details>

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Network section). The bandwidth of the BNC adapter, the output impedance of W1 (0 Ω or 50 Ω), and the upper frequency limits of Network and Impedance are from Digilent's
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf).
See also: [Butterworth filter (Wikipedia)](https://en.wikipedia.org/wiki/Butterworth_filter)
