---
book: analog-discovery
chapter: 4
id: 4-13
title: Thermal Noise of a Resistor and 1/f Noise (Amplified)
tier: 200
source: 自作 (オペアンプの雑音の値は TI の TL07x のデータシート)
board: BB
ja: f0346b1a15e01954dc9dfb7cf088d9601fa30b43
---

# 4-13 Thermal Noise of a Resistor and 1/f Noise (Amplified)

Even with no current flowing, a resistor puts out a **thermal noise** (Johnson noise) voltage across its ends. Its size, as a noise density, is
e<sub>R</sub> = √(4kTR) (k is the Boltzmann constant, T the absolute temperature). At 27 °C, 100 kΩ (Ω is ohm) gives 40.7 nV/√Hz,
too small to see directly with the Scope of the AD3. So it is raised by two stages of a TL072 (101 times each, 10201 times = 80.2 dB in all),
and Spectrum checks that **changing the resistor raises the floor as √R**.

The op amp doing the raising also has noise. The input voltage noise of the new die of the TL07x is 37 nV/√Hz at 1 kHz and 21 nV/√Hz at 10 kHz
(typical values from the datasheet), larger at lower frequencies. This is **1/f noise** (noise whose power is inversely proportional to frequency),
and it shows as a floor that rises toward the left. The thermal noise of a resistor is flat regardless of frequency (white), so the two can be told apart by shape.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/circuit/13-thermal-noise.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Two TL072 stages (101 each) raise R noise 10201 times
parts:
  RD: resistor 2,4 2,6 100k
  G1: ground 2,6
  U1B: opamp 6,3 +up TL072
  Rg1: resistor 4,4 4,5.5 1k
  Cg1: ecap 4,5.5 4,7 47u
  G2: ground 4,7
  Rf1: resistor 5,4 8,4 100k
  U1A: opamp 12,3 +up TL072
  Rg2: resistor 10,4 10,5.5 1k
  Cg2: ecap 10,5.5 10,7 47u
  G3: ground 10,7
  Rf2: resistor 11,4 14,4 100k
  M1: voltmeter 17,3 17,6 l=$\mathrm{CH1}$
  G4: ground 17,6
wires:
  - U1B.+ -| 2,4
  - 4,4 |- U1B.-
  - 4,4 -- 5,4
  - 8,4 -- 9,4 -- 9,3
  - U1B.out -- 9,3
  - U1A.+ -| 9,3
  - 10,4 |- U1A.-
  - 10,4 -- 11,4
  - 14,4 -- 15,4 -- 15,3
  - U1A.out -- 15,3 -- 17,3
notes:
  - text 7,8: U1 is a TL072 (dual). Supplies +5 V and -5 V
spice:
  U1B: vp=5 vn=-5
  U1A: vp=5 vn=-5
```

</details>

- Put the resistor under test, RD, between the + input of the first stage (U1B) and GND. Swap RD among 0 Ω (a wire), 10 kΩ, 100 kΩ and 1 MΩ
- The gain is 1 + Rf/Rg = 1 + 100 kΩ / 1 kΩ = 101 times. Cg (47 µF; µ is micro) in series with Rg makes the DC gain 1 time,
  so the input offset voltage (a few mV) is not multiplied by 10201. The corner of Rg and Cg is 1 / (2π (π is pi) × 1 kΩ × 47 µF) = 3.4 Hz
- The second stage takes the output of the first stage as it is. The gain-bandwidth of the TL072, 5.25 MHz, divided by 101 gives a bandwidth of 52 kHz per stage

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/breadboard/13-thermal-noise.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard (top half stage 1, bottom stage 2)
board: half
parts:
  U1: dip8 @ e14 TL072
  Rf1: resistor b16 b21 100k
  RD: resistor d17 d25 100k
  Rg1: resistor d16 d8 1k
  Cg1: capacitor/electrolytic b8 -t8 47u v=16V
  Rf2: resistor g14 g9 100k
  Rg2: resistor h15 h21 1k
  Cg2: capacitor/electrolytic i21 -b21 47u v=16V
  AD:
    type: device
    at: top
    label: AD3 (Supplies)
    pins: [V+, GND]
  SC:
    type: device
    at: bottom
    label: AD3 (V−, Scope)
    pins: [V-, 1+, 1-]
wires:
  - AD.V+ -- +t2 red
  - AD.GND -- -t3 black
  - -t1 -- -b1 black
  - SC.V- -- +b2 blue
  - +t14 -- a14 red
  - j17 -- +b17 blue
  - a25 -- -t25 black
  - a21 -- a15 green
  - c15 -- c12 orange
  - e12 -- f12 orange
  - j12 -- j16 orange
  - i9 -- i15 white
  - SC.1+ -- h14 yellow
  - SC.1- -- -b12 black
```

</details>

- The power supply is the Supplies of the AD3. V+ (+5 V) goes from the top + rail to pin 8 (VCC+), and V− (−5 V) from the bottom + rail to pin 4 (VCC−) (blue). GND joins the top and bottom − rails with one column
- The top half is the first stage (the second amplifier, pins 5–7). RD lies flat from column 17 (2IN+) to column 25, and column 25 goes to the − rail. Rf1 is between column 16 (2IN−) and column 21, and a green wire returns column 21 to column 15 (2OUT)
- The output of the first stage (column 15) goes out to column 12 on an orange wire, crosses the gap, and enters column 16 (1IN+) of the bottom half
- The bottom half is the second stage (the first amplifier, pins 1–3). Rf2 is between column 14 (1OUT) and column 9, and a white wire returns column 9 to column 15 (1IN−). The 1+ of Scope (yellow) is at column 14

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = +5 V, V− = −5 V, Master Enable |
| Scope | CH1: DC, Range on the ±2.5 V side (about 500 mV/div) |
| Spectrum | Source: Channel 1. Start 0 Hz, Stop 10 kHz, 8192 FFT points, Window: Hann (looking at a noise floor, so a narrow peak matters more than the amplitude reading, 4-3). Unit: dBm. Set Average to about 16 so the scattered floor is easier to read (4-5) |

With RD at 1 MΩ, it easily picks up the 50 Hz / 60 Hz of the mains (depending on the region) and its harmonics. Cover the board with a metal can or
aluminum foil (connected to GND) and keep the wires short. Even if lines stand up, you can read the floor away from them, at the frequencies where you read it (1–10 kHz).

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/spectrum/13-thermal-noise.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 RD 100 kΩ, floor −46.6 dBm at 5 kHz (RBW 4.69 Hz)
device: ad3
sweep: 0-10kHz
samples: 8192
window: hann
unit: dBm
ref: -20dBm
floor: -46.6dBm
markers: [5kHz]
```

</details>

Fig. 3 draws the floor as a flat line (the calculated value at 5 kHz). In a measurement, the 1/f noise of the op amp is added below 3 kHz and the floor rises toward the left (Fig. 5).

**Calibration**: check the gain of 10201 times by feeding W1 through a divider of 10 kΩ and 10 Ω in place of RD (W1 → 10 kΩ → 2IN+, 2IN+ → 10 Ω → GND).
With W1 at Sine 1 kHz, Amplitude 0.1 V, 0.1 V × 10 / 10010 = 99.9 µV goes into 2IN+, and an amplitude of 1.02 V comes out on CH1.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/scope/13-thermal-noise.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 Calibration, 99.9 µV in, 1.02 V out (10201×)
time: 500us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1.019V, range: 500mV/div}
measure: [vpp, freq]
```

</details>

Fig. 4 does not draw the noise. In practice the output noise with the 10 Ω divider (about 50 mV RMS) rides on the waveform, so remove it with the Average of Scope (4-5) before reading.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | JFET-input op amp (dual) | TL072 (DIP8) |
| RD | resistor under test (metal film) | swap among 0 Ω (a wire), 10 kΩ, 100 kΩ and 1 MΩ |
| Rf1, Rf2 | resistor | 100 kΩ |
| Rg1, Rg2 | resistor | 1 kΩ |
| Cg1, Cg2 | electrolytic capacitor | 47 µF (+ on the Rg side) |
| — | calibration divider | 10 kΩ and 10 Ω (inserted in place of RD only for calibration) |
| — | power supply | ±5 V (Supplies of the AD3. The TL072 draws 1.13 mA per amplifier, so 10 V × 2.3 mA = 23 mW) |

## Values to check

Input-referred noise density (calculated values, 27 °C). The op-amp voltage noise e<sub>n</sub> joins 37 nV/√Hz (1 kHz) and 21 nV/√Hz (10 kHz) by
e<sub>n</sub>² = (18.4 nV)² + (1015 nV)² × (1 Hz / f) (1/f corner at about 3 kHz, an assumption).
Also included are the input current noise 80 fA/√Hz × RD, the thermal noise of Rf ∥ Rg (990 Ω) 4.05 nV/√Hz, and the corner of RD with a stray capacitance of 5 pF at the + input (an assumption).

| RD | Thermal noise √(4kTR) | Input-referred total (1 kHz) | Total (5 kHz) | One bin at CH1 (5 kHz, Hann, RBW 4.69 Hz) |
| --- | --- | --- | --- | --- |
| 0 Ω | 0 | 37.2 nV/√Hz | 23.7 nV/√Hz | −52.70 dBm |
| 10 kΩ | 12.9 nV/√Hz | 39.4 nV/√Hz | 27.0 nV/√Hz | −51.57 dBm |
| 100 kΩ | 40.7 nV/√Hz | 55.7 nV/√Hz | 47.8 nV/√Hz | −46.60 dBm (Fig. 3) |
| 1 MΩ | 128.7 nV/√Hz | 156 nV/√Hz | 152 nV/√Hz | −36.57 dBm |

From dBm to density: e = √(P × 50 Ω ÷ RBW) ÷ gain. −46.60 dBm is P = 10^(−4.66) mW = 21.9 nW, and
√(21.9 nW × 50 Ω ÷ 4.69 Hz) = 483 µV/√Hz. The gain at 5 kHz is 10107 times, 0.9% less than 10201 because of the 52 kHz bandwidth of each stage, so ÷ 10107 = 47.8 nV/√Hz.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/04-spectrum/graph/13-thermal-noise.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 5 Input noise density, op-amp 1/f below 3 kHz
x: Frequency Hz log 10..10k
y: Input noise density nV/√Hz log 10..1000
lines:
  RD 0Ω nV/√Hz: sqrt(354.3 + 1.031M / x)
  RD 100kΩ nV/√Hz: sqrt(354.3 + 1.031M / x + 1721)
  RD 1MΩ nV/√Hz: sqrt(354.3 + 1.031M / x + 22970 / (1 + (x / 31.8k)^2))
notes:
  - mark 100
  - mark 1k
```

</details>

What it shows:

- **Thermal noise goes as √R.** Ten times the resistance gives √10 = 3.16 times (+10 dB). The difference between the floors of 100 kΩ and 1 MΩ at 5 kHz is 10.0 dB (−46.60 → −36.57 dBm).
  0 Ω and 10 kΩ hardly differ — the 12.9 nV/√Hz thermal noise of 10 kΩ is buried in the op-amp noise (23 nV/√Hz at 5 kHz)
- **1/f noise is on the op-amp side.** With RD at 0 Ω you get the lowest line of Fig. 5, which at 100 Hz is 2.8 times the value at 1 kHz (103 nV/√Hz).
  With RD at 1 MΩ the thermal noise wins and the line is nearly flat
- At 1 MΩ the current noise 80 fA/√Hz × 1 MΩ = 80 nV/√Hz is also added, and the total (156 nV/√Hz) is larger than the thermal noise (128.7 nV/√Hz).
  When you measure the thermal noise of a high resistance, current noise matters even with a JFET input, which has small current noise
- A carbon-film resistor carrying DC also puts out 1/f noise of its own (excess noise). Metal film has little. This circuit passes no DC through RD, so RD produces no 1/f noise

## Verification with LTspice

`sim/13-thermal-noise.cir` solves Fig. 1 with .noise, with RD changed to 1 Ω, 10 kΩ, 100 kΩ and 1 MΩ. The op amp is an assumed model (first-order lag, GBW 5.25 MHz)
with the **white part of the input voltage noise, 18.4 nV/√Hz**, the current noise 80 fA/√Hz and a stray capacitance of 5 pF added (not the TL072 model itself; 1/f is not included).
The comparison is with the output noise density (1 kHz) calculated under the same white assumption.

<details><summary>Results table</summary>

| RD | Calculation in the text (white only, output) | LTspice (output, 1 kHz) | Verdict |
| --- | --- | --- | --- |
| 1 Ω | 192 µV/√Hz | 191.9 µV/√Hz | Agrees |
| 10 kΩ | 233 µV/√Hz | 232.5 µV/√Hz | Agrees |
| 100 kΩ | 465 µV/√Hz | 464.2 µV/√Hz | Agrees |
| 1 MΩ | 1557 µV/√Hz | 1555.6 µV/√Hz | Agrees |

</details>

The 1/f part (37 nV/√Hz → the total at 1 kHz) was added by arithmetic from the two points of the datasheet. The output RMS value (1 Hz to 1 MHz) is about 250 mV with RD at 1 MΩ,
within the ±2.5 V range (calculated value).

## Sources

Original work. The op-amp noise, gain-bandwidth and current values are typical values for the new die from TI's [TL07x datasheet (SLOS080W)](https://www.ti.com/lit/ds/symlink/tl071.pdf).
The instrument operation is from Digilent's [WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual).

See also: [Thermal noise (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/熱雑音), [Pink noise (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ピンクノイズ)
