---
book: analog-discovery
chapter: 8
id: 8-3
title: Inductance of a jumper wire
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: a8fe49f34282a2beae178a1bf96b0cd0208a0ff5
---

# 8-3 Inductance of a jumper wire

8-2 measured the **capacitance** of the breadboard; this exercise measures the **inductance of the jumper wire itself** that you plug into the breadboard.
Connect a jumper wire about 5 cm long to the end of a reference resistor and take its other end to GND. Treated as one small coil,
its inductance can be measured with the reference-resistor method.

This chapter measures the basis of the rough guide for the breadboard (3 MHz or below), so this exercise drives 10 MHz, past 3 MHz, on purpose.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/circuit/03-jumper-inductance.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Reference resistor and jumper wire (end to GND)
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [GND, 2-, 2+, 1-, W1, 1+]
  Rref: resistor 3,3 6,3 2.7
  Ljumper: inductor 9,3 12,3 43n l=$\mathrm{L_{jumper}}$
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

- L<sub>jumper</sub> is **not a part but a model of the self-inductance of the jumper wire (about 5 cm)**.
  In reality it is just one piece of copper wire
- Estimated with the empirical formula L (nH) ≈ 0.2 l {ln(2l/d) − 0.75} (l and d in mm),
  a 5 cm AWG22 jumper (0.64 mm diameter) is **about 43 nH**
- Rref (2.7 Ω) is the nearest E12 value to XL at 10 MHz (about 2.7 Ω)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/breadboard/03-jumper-inductance.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery
board: half
parts:
  Rref: resistor c5 c10 2.7
  Ljumper: inductor/axial c15 c20 43nH
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, W1, 1+, 1-, 2+, 2-]
wires:
  - AD.W1 -- a5 yellow [h-10]
  - AD.GND -- -t2 black
  - AD.1+ -- b5 orange [h10]
  - e10 -- e15 blue
  - AD.1- -- a10 green
  - AD.2+ -- a15 white
  - AD.2- -- b20 gray
  - a20 -- -t20 black
```

</details>

The inductor symbol in the figure stands for **the jumper wire being measured** (no real inductor
is used). The wiring follows the same idea as 6-3.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Sine, **10 MHz**, **Amplitude 30 mV** (without turning the amplitude down, the current is too large) |
| Scope | CH1 = across Rref, CH2 = across the jumper. Range 10 mV/div on both |
| Measure | Amplitude of CH1 and CH2, Phase of CH2 relative to CH1 |

**Checking the current**: I = 30 mV / \|Rref + jXL\| ≈ 30 mV / 3.8 Ω ≈ 7.9 mA.
This is within the Wavegen DC current limit (30 mA for the AD3). 10 MHz is above the bandwidth of the AD3 2×15 header used directly
(9 MHz at −3 dB), so fit the BNC adapter (Scope 30+ MHz, Wavegen 12 MHz at −3 dB).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/scope/03-jumper-inductance.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Jumper voltage (CH2) leads current (CH1) by 90°
time: 50ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 10MHz 21.2mV, range: 10mV/div}
ch2: {wave: sine 10MHz 21.2mV phase 90deg, range: 10mV/div}
measure: [vpp, freq, phase]
```

</details>

## Values to check

Calculated values. A 5 cm jumper with L ≈ 43 nH is assumed (a measurement can differ by tens of percent from unit to unit).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| XL = 2πfL (π is pi, 10 MHz) | 2.70 Ω | The reactance predicted by the empirical formula |
| CH1 (across Rref) | 21.2 mV | I ≈ 7.9 mA |
| CH2 (across the jumper) | 21.2 mV, phase near +90° | \|Z\| ≈ 2.7 Ω → L ≈ 43 nH |
| Jumper extended to two (equivalent to 10 cm) | XL roughly 2 times or more (it grows by an extra amount with the logarithm of the length) | The longer the jumper, the less it can be ignored at high frequencies |

**A small impedance of a few ohms has a large measurement error.** Raising Average and
choosing Rref close to the expected impedance of the jumper improves the accuracy.
The same idea as 6-1 to 6-3, "match the reference resistor to the DUT in order of magnitude", works here too.

## Verification with LTspice (not applicable)

Checked with the empirical formula and AC arithmetic. L (nH) = 0.2 × 50 × (ln(2 × 50 / 0.64) − 0.75) = 43.0 nH. At 10 MHz, XL = 2π × 10 MHz × 43 nH = 2.70 Ω, the current is 30 mV / |2.7 + j2.7| = 7.85 mA, CH1 = 7.85 mA × 2.7 Ω = 21.2 mV (= 30 mV / √2), and the phase is +90°. This agrees with the values in the text.

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Impedance section). The empirical formula for the inductance of the jumper wire is a common approximation
for the inductance of a wire.
