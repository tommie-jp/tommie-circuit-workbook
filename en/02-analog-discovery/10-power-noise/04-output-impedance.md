---
book: analog-discovery
chapter: 10
id: 10-4
title: Output impedance versus frequency
tier: 200
source: 自作 (値の目安は TI LM340 のデータシート、計器の操作は Digilent の Using the Network Analyzer)
board: BB
ja: f1c3912c98902a06129da317d8906ca6b4480529
---

# 10-4 Output impedance versus frequency

The output of a regulator tries to hold its voltage even when the load current changes. How well it holds is expressed by the **output impedance** Z<sub>out</sub>.
If the output swings by Δv when the load current is swung by Δi (Δ is delta), Z<sub>out</sub> = Δv / Δi. The 7805 datasheet (TI LM340) gives 8 mΩ (milliohms) at 1 kHz, and
in Figure 7 it rises in proportion to frequency above 10 kHz and reaches 1 Ω at 1 MHz. This is because the gain of the internal error amplifier falls at high frequencies and can no longer correct fully;
the output looks like an inductor. The sinking in the load transient response of 10-2 is also set by the product of this Z<sub>out</sub> and the change in load current.

In this exercise a small AC current is fed from W1 through R4 (100 Ω) into the output of the board of 10-3, and **Network** sweeps the ratio of the voltage across R4 (CH1 = current) to
the output (CH2 = swing) from 100 Hz to 1 MHz. CH1 is across R4, so the current is i = v<sub>1</sub> / 100 Ω, and the output swing is v<sub>2</sub> = i × Z<sub>out</sub>.
So **Z<sub>out</sub> = 100 Ω × v<sub>2</sub> / v<sub>1</sub>**. To convert Network's gain (dB) to Ω, Z<sub>out</sub> = 100 Ω × 10<sup>(dB/20)</sup>.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/circuit/04-output-impedance.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 W1 current into the 7805 output through R4
parts:
  VP: vsource 3,4 3,6 5
  VM: vsource 3,6 3,8 5
  G2: ground 2,6
  R1: resistor 4,4 6,4 100
  C1: capacitor 8,4 8,8 0.33u
  U1: regulator 11,4 7805
  C2: capacitor 14,4 14,8 0.1u
  R2: resistor 16,4 16,8 1k
  M2: voltmeter 18,4 18,8 l=$\mathrm{CH2}$
  R4: resistor 20,4 22,4 100
  M1: voltmeter 22,2 20,2 l=$\mathrm{CH1}$
  C4: capacitor 23,4 25,4 10u
  W1: sine 26,4 26,6 l=$\mathrm{W1}$
  G1: ground 26,6
wires:
  - 3,4 -- 4,4
  - 3,6 -- 2,6
  - 6,4 -- 8,4 -- U1.in
  - U1.out -- 14,4 -- 16,4 -- 18,4 -- 20,4
  - 20,4 -- 20,2
  - 22,2 -- 22,4 -- 23,4
  - 25,4 -- 26,4
  - U1.gnd -- 11,8
  - 3,8 -- 8,8 -- 11,8 -- 14,8 -- 16,8 -- 18,8
style:
  grid: on
  pitch: 1.2
```

</details>

- The input side (V<sub>P</sub>, V<sub>M</sub>, R1, C1, 7805) is the same as 10-3. R3 and C3, which added the input ripple, are removed
- W1 has its DC blocked by C4 (10 µF (microfarads)) and pushes and pulls current into the output through R4 (100 Ω). With a W1 amplitude of 0.5 V the current is 5 mA (amplitude) or less
- CH1 reads across R4 differentially (1+ on the C4 side, 1− on the output). CH2 is between the output and V−
- The output is nearly 0 V as seen from the AD3's GND (the −5 V of V− plus the 5 V of the 7805), so the DC across C4 is small. Use a non-polarized multilayer ceramic for C4
- C2 (0.1 µF) and R2 (1 kΩ) stay connected to the output. What is measured is the impedance seen from the output terminal with them and the 7805 side by side

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/breadboard/04-output-impedance.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 10-3 without R3 and C3, R4 and C4 added
board: half
parts:
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [V+, V-, 2+, 1-, 1+, W1, 2-]
  U1: regulator/to220 f15 f16 f17 7805
  R1: resistor g7 g11 100
  C1: capacitor i15 i16 0.33uF cap=left
  C2: capacitor g16 g17 0.1uF cap=right
  R2: resistor f20 f25 1k
  R4: resistor i20 i24 100
  C4: capacitor h24 h28 10uF
wires:
  - AD.V+ -- +b1 red
  - AD.V- -- -b2 black
  - AD.2+ -- j17 yellow
  - AD.1- -- j20 blue
  - AD.1+ -- j24 orange
  - AD.W1 -- j28 green
  - AD.2- -- -b30 black
  - +b7 -- j7 red
  - h11 -- h15 orange
  - j16 -- -b16 black
  - h17 -- h20 yellow
  - j25 -- -b25 black
```

</details>

- Remove R3 and C3 from Fig. 2 of 10-3. Move R2 to f20–f25 and join OUT (column 17) to column 20 with a yellow wire
- Add R4 (columns 20–24) and C4 (columns 24–28). W1 goes to column 28, 1+ to column 24, 1− to column 20 (output), 2+ to column 17 and 2− to the blue rail (V−)
- For the comparison with an electrolytic capacitor added (the third case in the table below), plug the + of a 100 µF electrolytic into a free hole in column 20 (g20) and the − into the blue rail

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = +5 V, V− = −5 V (same as 10-3) |
| Network | Start 100 Hz, Stop 1 MHz, Log, Steps 100 (rough guide). Wavegen on W1, Amplitude 0.5 V, Offset 0 V. Reference is CH1 |
| Reading | convert the gain (CH2/CH1) in dB to Ω with Z<sub>out</sub> = 100 Ω × 10<sup>(dB/20)</sup> (the Network screen stays in dB. Convert the exported CSV by the procedure of 11-4) |

Drawing the two components Network picks out at 100 kHz as time waveforms gives Fig. 3 (calculated. CH2 is only the swing with the 5 V DC removed, not something Scope shows directly).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/scope/04-output-impedance.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 100 kHz, CH2 1.04 mV vs CH1 0.5 V, 76° ahead
time: 2us/div
trigger: ch1 rising 0V
ch1: {wave: sine 100kHz 0.5V, range: 200mV/div}
ch2: {wave: sine 100kHz 1.04mV phase 76deg, range: 500uV/div}
measure: [vpp, phase]
```

</details>

The amplitude of CH2 is 4.99 mA × 0.208 Ω = 1.04 mV. CH2 leads CH1 because the output looks like an inductor (the voltage of an inductor leads its current by 90°; with the resistive part it is 76°).

The expected Z<sub>out</sub> is Fig. 4.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/graph/04-output-impedance.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Zout rises above 10 kHz, 0.24 Ω with electrolytic
x: Frequency Hz log 100..1M
y: Output impedance Ω log 0.01..2
lines:
  C2 0.1µF Ω:
    - 100 0.0179
    - 1k 0.0190
    - 3k 0.0244
    - 10k 0.0379
    - 30k 0.0704
    - 100k 0.208
    - 300k 0.606
    - 600k 1.07
    - 1M 1.20
  No C2 Ω:
    - 100 0.0179
    - 1k 0.0190
    - 3k 0.0244
    - 10k 0.0379
    - 30k 0.0703
    - 100k 0.206
    - 300k 0.552
    - 600k 0.871
    - 1M 1.05
  C2 + 100µF electrolytic Ω:
    - 100 0.0179
    - 1k 0.0190
    - 3k 0.0244
    - 10k 0.0362
    - 30k 0.0643
    - 100k 0.153
    - 300k 0.226
    - 600k 0.239
    - 1M 0.240
notes:
  - mark 1k
  - mark 100k
  - mark 1M
```

</details>

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1, R1, R2, C1, C2 | same as 10-3 | 7805, 100 Ω, 1 kΩ, 0.33 µF, 0.1 µF |
| R4 | Resistor (1/4 W) | 100 Ω (current-sense resistor. 0.13 mW dissipated) |
| C4 | Multilayer ceramic capacitor (106) | 10 µF (blocks DC. 160 Ω at 100 Hz) |
| — | Electrolytic capacitor (16 V; added for the comparison) | 100 µF (ESR assumed about 0.3 Ω) |
| — | Power supply | 10 V between V+ and V− of the AD3 (for the same reason as 10-3) |
| — | Instruments | AD3 Supplies, Wavegen (W1), Network (CH1 = across R4, CH2 = output) |

## Values to check

Calculated. The 7805 is the same model as 10-3 (an assumption matched to Figure 7 of the datasheet).

| Frequency | Gain (CH2/CH1) | Z<sub>out</sub> (C2 0.1 µF) | What it shows |
| --- | --- | --- | --- |
| 100 Hz–1 kHz | −75 dB | 18–19 mΩ | to the datasheet's 8 mΩ is added the part of the input swing through R1 that leaks past the PSRR (81 dB) (100 Ω ÷ 11,000 ≈ 9 mΩ) |
| 10 kHz | −68 dB | 38 mΩ | above here it rises in proportion to frequency |
| 100 kHz | −54 dB | 0.21 Ω | the output looks like an inductor (equivalent to 0.32 µH) |
| 1 MHz | −38 dB | 1.2 Ω (a peak of 1.21 Ω at 871 kHz) | resonance of C2 (0.1 µF) and the inductance. Without C2, 1.05 Ω |

- **0.1 µF has almost no effect below 1 MHz** (it overlaps the No C2 line of Fig. 4). The reactance of 0.1 µF is as much as 16 Ω at 100 kHz, so placing it beside a Z<sub>out</sub> of 0.2 Ω changes nothing
- Adding a 100 µF electrolytic gives 0.15 Ω at 100 kHz, and above that **it levels off at 0.24 Ω**, set by the electrolytic's ESR (0.3 Ω in parallel with the 7805's Z<sub>out</sub>).
  What lowers Z<sub>out</sub> at high frequencies is the ESR of a large capacitor, not 0.1 µF (decoupling is in 10-5)
- The 18 mΩ at low frequencies is an output swing of about 0.09 mV (5 mA × 18 mΩ). It is close to the floor of the AD3's Network (rough guide), so if the reading wobbles, compare from 10 kHz up
- Applied to the load switching of 10-2 (a 24 mA step), the sinking after the 7805 is 24 mA × 19 mΩ ≈ 0.5 mV. The 427 mV of rectification and smoothing alone almost disappears

## Verification with LTspice

`sim/04-output-impedance.cir` runs an AC analysis of Fig. 1. The 7805 is the same model as 10-3 (assumption), and the ESR of the electrolytic is 0.3 Ω (assumption). `.step` switches between the three cases.

<details><summary>Results table</summary>

| Item | Number in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Z<sub>out</sub> at 1 kHz | 19 mΩ | 19.0 mΩ | agrees (model) |
| Z<sub>out</sub> at 100 kHz (C2, none, electrolytic) | 0.21, 0.21, 0.15 Ω | 0.208, 0.206, 0.153 Ω | agrees (model) |
| Peak of Z<sub>out</sub> (C2) | 1.21 Ω at 871 kHz | 1.21 Ω at 871 kHz | agrees |
| Z<sub>out</sub> at 1 MHz (electrolytic) | 0.24 Ω | 0.240 Ω | agrees |
| Amplitude of CH1 at 1 kHz (W1 0.5 V) | 0.49 V | 0.494 V (0.987 V with W1 at 1 V) | agrees |

</details>

## Sources

Original work. The rough values of the output impedance are from the table and Figure 7 of the [TI LM340 / LM7805 datasheet (SNOSBT0L)](https://www.ti.com/lit/ds/symlink/lm340.pdf).
The instrument names and operations are from Digilent's [Using the Network Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-network-analyzer).
