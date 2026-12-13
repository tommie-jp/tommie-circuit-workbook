---
book: analog-discovery
chapter: 8
id: 8-6
title: GND impedance of the rail
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: ad98ba6921dc998a9d613fd70ec124ae629bc90c
---

# 8-6 GND impedance of the rail

The experiments so far plugged the AD GND in anywhere, on the assumption that "the GND rail is 0 V everywhere".
Here, question that assumption and measure whether a potential difference actually appears between **two points of the same GND rail**.
In the same way as the differential current measurement of 2-4, pass a current through the rail and look at both ends
of that section with a differential input.

This chapter measures the basis of the rough guide for the breadboard (3 MHz or below), so this exercise drives 10 MHz, past 3 MHz, on purpose.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/circuit/06-rail-impedance.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Current in the GND rail, voltage across a section
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [GND, 2-, 2+, 1-, W1, 1+]
  R1: resistor 3,3 6,3 150
  Zrail: inductor 9,3 12,3 23n l=$\mathrm{Z_{rail}}$
  G1: ground 14,3
wires:
  - AD.W1 -| 3,3
  - AD.1+ -| 3,3
  - AD.1- -| 6,3
  - 6,3 -- 9,3
  - AD.2+ -| 9,3
  - AD.2- -| 12,3
  - 12,3 -- 14,3
  - AD.GND -| 14,3
```

</details>

- R1 (150 Ω) is the reference resistor that sets the current (the same idea as 6-1 to 6-3 and 8-3)
- Z<sub>rail</sub> is **not a part**. It draws the section of the GND rail up to the point where the current turns back
  (12 holes, about 3 cm) as an equivalent inductance estimated with the same empirical formula as 8-3.
  The resistive part (the resistance of the contacts and of the metal strip itself) is assumed to be small enough to ignore
  (assumption)
- CH1 (1+/1−) measures the current across R1, and CH2 (2+/2−) measures the potential difference across Z<sub>rail</sub>:
  **between two points that should both be "GND"**

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/breadboard/06-rail-impedance.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery
board: half
parts:
  R1: resistor c5 c10 150
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [1+, W1, 1-, 2+, 2-, GND]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 white
  - AD.1- -- b10 black
  - a10 -- -t10 black
  - AD.2+ -- -t11 gray
  - AD.2- -- -t23 black
  - AD.GND -- -t24 black
```

</details>

- A black jumper (`a10 -- -t10`) takes the far end of R1 (column 10) down to the top − rail (−t, the blue line).
  This is where the current flows into the rail. 1− goes to the far end of R1 (b10), and CH1 looks at
  the voltage across R1 (the current)
- AD.GND goes to the **far end** of the rail (column 24). This is where the current returns, so
  the current flows along −t from column 10 toward column 24
- CH2 straddles part of that flow: 2+ goes right next to the inflow point (−t11), 2− just before
  the return point (−t23). The 12 holes between them (about 3 cm) are the measured section of the rail.
  **If AD.GND is plugged in before the inflow point (column 3, for example), the current flows from column 10
  to column 3 and not through columns 11–23** (no potential difference appears, and nothing can be measured)
- Z<sub>rail</sub> in the schematic is this section of −t, columns 11–23. In the wiring diagram the whole of −t looks
  like one net, and that is exactly the view this exercise questions: "GND is 0 V everywhere"

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, amplitude 1 V. Two points, 1 MHz and 10 MHz |
| Scope | CH1 = across R1 (current), CH2 = across the rail section (potential difference). Measure Amplitude and phase on both |

Against the Wavegen DC current limit (30 mA is the most the AD3 can put out without distorting the waveform),
I ≈ 1 V / 150 Ω ≈ 6.7 mA leaves plenty of margin.

10 MHz is above the bandwidth of the AD3 2×15 header used directly (9 MHz at −3 dB for both Scope and Wavegen), so
fit the **BNC adapter** (Scope 30+ MHz, Wavegen 12 MHz at −3 dB). CH1 and CH2 read with
the same bandwidth, so as long as you read the ratio (potential difference to current) the effect of the bandwidth is small, but the Wavegen
amplitude drops a little at 10 MHz (the value is not in the specification and is **not verified**).

## Values to check

Calculated values. The inductance from the empirical formula, treating the rail section (12 holes, about 3 cm) as AWG22-equivalent wire,
≒ 23 nH (**assumption**: the real rail is a wide metal strip, so it is likely
smaller than this. Use it as an upper rough guide). The resistive part is ignored.

| Frequency | Current (from CH1) | Potential difference across the rail section (CH2) | What it shows |
| --- | --- | --- | --- |
| 1 MHz | 6.67 mA | about 0.96 mV | Almost negligible at low frequencies |
| 10 MHz | 6.67 mA | **about 9.6 mV** | A potential difference of several mV between two points of the "same GND" |

The screen at 10 MHz. CH2 swings only 1/100 of CH1, so it has its own V/div.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/scope/06-rail-impedance.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 10 MHz, 19 mVpp on the rail, 90° ahead of CH1
time: 50ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 10MHz 1V, range: 500mV/div}
ch2: {wave: sine 10MHz 9.64mV phase 90deg, range: 5mV/div}
measure: [vpp, freq, phase]
```

</details>

The 1 V<sub>p</sub> of CH1 divided by 150 Ω gives a current of 6.67 mA, and half the CH2 Vpp, 9.6 mV, is the potential difference of the rail.

**The GND rail is not an ideal 0 Ω conductor.** Here a current was passed on purpose to
check it, but in real circuits the same thing happens every time power supply switching noise (8-12) or a change in the
supply current of a digital circuit flows into the rail:
**between two circuits that share a GND rail, a change in the current of one creeps into the "GND" of the
other**. This is the entry point to the phenomena that become problems in 8-9 (where to place decoupling) and
8-10 (single-point grounding and loops).

## Verification with LTspice (not applicable)

Checked with the empirical formula and AC arithmetic. L (nH) = 0.2 × 30 × (ln(2 × 30 / 0.64) − 0.75) = 22.7 nH (23 nH). At 10 MHz, XL = 1.45 Ω, the current is 1 V / 150 Ω = 6.67 mA, and the potential difference is 6.67 mA × 1.45 Ω = 9.6 mV (Vpp 19 mV); at 1 MHz it is 0.96 mV. This agrees with the values in the text (as the text cautions, the rail is a wide metal strip, so the real value is smaller).

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual).
The rough guide applies the same empirical formula as 8-3 for the inductance of a jumper wire (a common approximation
for the inductance of a wire) to the rail section.
