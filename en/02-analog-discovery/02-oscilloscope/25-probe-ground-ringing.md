---
book: analog-discovery
chapter: 2
id: 2-25
title: Ringing from the probe ground lead
tier: 200
source: 自作
board: BB
ja: 91a7eb148611838dc93f5556369c590ff80c6e14
---

# 2-25 Ringing from the probe ground lead

A 10:1 probe has a GND lead of about 15 cm with an alligator clip at its tip. The lead forms a loop and so has
**inductance**, which makes a series resonant circuit with the **input capacitance** at the probe tip. When you measure a
fast edge, a damped oscillation (ringing) that is not in the circuit appears on the screen. The cause is not the circuit
but the way the probe is attached.

The real values are rough guides: a 15 cm lead loop is about 150 nH (10 nH per cm), and the capacitance at the tip of a
10:1 probe is 10 to 15 pF. The resonance is f<sub>0</sub> = 1/(2π√(LC)) (π (pi)) = 1/(2π√(150 nH × 12 pF)) ≈ **119 MHz**.
This is above the bandwidth of the AD3 Scope (30 MHz or more with the BNC adapter), so on the AD3 the ringing itself is
hardly visible and becomes a hump rounded off by the bandwidth. So in this exercise you build on the breadboard **a model
with L and C replaced by 22 µH and 220 pF**, and watch the same effect at about 1/55 of the speed (2.2 MHz). The
characteristic impedance √(L/C) is about 110 Ω for the real thing and about 300 Ω for the model, the same order of magnitude.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/25-probe-ground-ringing.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 GND lead and probe C modeled by 22 µH and 220 pF
parts:
  W1: square 2,2 2,5 1 l=$\mathrm{W1}$
  G1: ground 2,5
  M2: voltmeter 4,2 4,5 l=$\mathrm{CH1}$
  G4: ground 4,5
  RD: resistor 5.5,2 8.5,2 620
  L1: inductor 9.5,2 12.5,2 22u
  C1: capacitor 14,2 14,5 220p
  G2: ground 14,5
  M1: voltmeter 16,2 16,5 l=$\mathrm{CH2}$
  G3: ground 16,5
wires:
  - 2,2 -- 4,2 -- 5.5,2
  - 8.5,2 -- 9.5,2
  - 12.5,2 -- 14,2 -- 16,2
notes:
  - text 11,1.2 center: stands in for GND lead
  - text 14,5.8 center: stands in for probe C
```

</details>

- W1 (a 50 kHz square wave from 0 to 2 V; the 1 V in the figure is the amplitude, and the offset is also 1 V) is the
  fast-edged signal source. The "true signal" to measure is the output of W1, seen directly on CH1
- L1 (22 µH) stands in for the GND lead and C1 (220 pF) for the capacitance at the probe tip. CH2 reads across C1, that
  is, "the voltage the probe shows". The CH2 input (1 MΩ ∥ 24 pF, 2-9) is also in parallel with C1, so the total capacitance is 244 pF
- RD is the damping resistor. First connect a wire in place of RD (0 Ω), then insert 620 Ω

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/breadboard/25-probe-ground-ringing.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 With AD3 (a wire for RD gives no damping)
board: half
parts:
  RD: resistor d5 d10 620
  L1: inductor c10 c15 22u
  C1: capacitor e15 e18 220p
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 1-, 1+, W1, 2+, 2-]
wires:
  - AD.W1 -- a5 yellow
  - b5 -- b3 white
  - AD.1+ -- a3 orange
  - AD.2+ -- a15 blue
  - a18 -- -t18 black
  - AD.GND -- -t1 black
  - AD.1- -- -t2 black
  - AD.2- -- -t20 black
```

</details>

W1 is on column 5 (a5). A white wire carries column 5 to column 3, and CH1 (1+) plugs into a3 of column 3 (watching the
same point as W1). RD is d5 to d10, L1 c10 to c15 and C1 e15 to e18, with column 18 going to the − rail. CH2 (2+) is on
column 15 (a15). GND, 1− and 2− go to the top − rail. Remove RD and join d5 to d10 with a wire for the 0 Ω case.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen (W1) | Square wave, 50 kHz, amplitude 1 V, offset 1 V (0 to 2 V) |
| Scope | CH1 and CH2 both DC, 1 V/div, Time 1 µs/div, Trigger rising edge of CH1 at 1 V, trigger position one division from the left |
| Cursors | Put vertical cursors on the first and second peaks of CH2 and read the time difference (the period of the oscillation) |

Figs. 3 and 4 are the screens expected with RD = 0 Ω and 620 Ω, drawn as a second-order low-pass (resonance 2.17 MHz, Q = 33 and 0.48).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/25-probe-ground-ringing-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 RD 0 Ω - overshoot to 3.9 V, rings at 2.17 MHz
time: 1us/div
trigger: ch1 rising 1V at -4div
ch1: {wave: square 50kHz 1V offset 1V, range: 1V/div, position: -3div}
ch2: {wave: ch1 | lc 2.17MHz 33, range: 1V/div, position: -3div}
cursors: [0.23us, 0.69us]
measure: [vmax, vmin]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/25-probe-ground-ringing-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 RD 620 Ω - 2 V without overshoot (near critical)
time: 1us/div
trigger: ch1 rising 1V at -4div
ch1: {wave: square 50kHz 1V offset 1V, range: 1V/div, position: -3div}
ch2: {wave: ch1 | lc 2.17MHz 0.48, range: 1V/div, position: -3div}
measure: [vmax, rise]
```

</details>

In Fig. 3 a small wobble remains even before the step. The oscillation started by the previous falling edge has not died
out in 10 µs, because the decay time constant 2L/R (R is the total series resistance, 9 Ω) is 4.9 µs.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| L1 | Inductor (axial leads) | 22 µH (stands in for the GND lead) |
| C1 | Ceramic capacitor | 220 pF (221; stands in for the capacitance at the probe tip) |
| RD | Resistor (1/4 W) | 620 Ω (replace with a wire for 0 Ω) |

No power supply is used (it runs on W1 alone). The peak current is 2 V ÷ 300 Ω ≈ 6.7 mA, within the 30 mA that W1 can deliver without distortion (3-5).

## Values to check

Calculated values. L = 22 µH, C = 220 pF + 24 pF = 244 pF, √(L/C) = 300 Ω. The series loss is 9 Ω in total: the output
resistance of W1, 1.5 Ω (the example reading of 3-5), and the loss of L1 at 2.2 MHz (with Q assumed to be 40,
2π × 2.17 MHz × 22 µH / 40 = 7.5 Ω).

| Measure | RD = 0 Ω (wire) | RD = 150 Ω (for reference) | RD = 620 Ω |
| --- | --- | --- | --- |
| damping ratio ζ (zeta) = R / (2√(L/C)) | 0.015 | 0.27 | 1.05 |
| CH2 peak (2 V step) | about 3.9 V (95 % overshoot) | about 2.84 V (42 %) | 2.00 V (no overshoot) |
| period of the oscillation (cursors) | 0.46 µs (2.17 MHz) | 0.48 µs | does not oscillate |
| remainder after 10 µs | about ±0.25 V | not visible | not visible |
| CH1 (W1 itself) | a clean step from 0 to 2 V | same | same |

- **CH1 is clean, yet only CH2 rings**. The true signal does not ring. The ringing is made by the way the probe is attached (L and C)
- **L and C decide the ringing frequency**: making L smaller (a shorter lead) raises the frequency and lowers √(L/C), which also changes how it rings.
  On a real probe, replacing the 15 cm lead with the spring at the tip (about 1 cm, about 10 nH) gives f<sub>0</sub> ≈ 459 MHz, pushing it outside the bandwidth of the oscilloscope
- **Damping with a resistor stops the ringing** (Fig. 4). But the rise becomes slower (about 0.26 µs for 10→90 %, the
  reading of Fig. 4). On a real probe, the right fix is to keep GND short rather than to add resistance
- When you look at a real fast edge (a few ns of 74HC) on the AD3, the 119 MHz ringing is cut off by the bandwidth, but
  instead a small hump may appear at the top of the step. Before blaming the circuit for the hump, check whether it changes when GND is made short

## Verification with LTspice

`sim/25-ground-lead-ringing.cir` solves Fig. 1 (output resistance of W1 1.5 Ω, loss of L1 7.5 Ω, CH2 input
1 MΩ ∥ 24 pF; the Q of L1 is assumed). RD is swept over 0, 150 and 620 Ω, and the peak and period are read on the first step from 0 to 2 V.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| peak at RD = 0 Ω | about 3.9 V | 3.89 V | Agrees |
| period of the oscillation at RD = 0 Ω | 0.46 µs (2.17 MHz) | 0.460 µs (2.17 MHz) | Agrees |
| peak / period at RD = 150 Ω | about 2.84 V / 0.48 µs | 2.84 V / 0.477 µs | Agrees |
| peak at RD = 620 Ω | 2.00 V (no overshoot) | 2.00 V | Agrees |
| remainder after 10 µs at RD = 0 Ω | about ±0.25 V | 2.25 V (+0.25 V from 2 V) | Agrees |

</details>

The peak read in Fig. 3 (3.98 V) is higher than 3.89 V because the figure is drawn in the repeating steady state, where
the remainder of the oscillation from the previous falling edge overlaps. The resonances of the real probe (119 MHz and
459 MHz) are the arithmetic of f<sub>0</sub> = 1/(2π√(LC)).

## Sources

Original work.

See also: [RLC circuit (Wikipedia)](https://en.wikipedia.org/wiki/RLC_circuit), [Test probe (Wikipedia)](https://en.wikipedia.org/wiki/Test_probe) (the Oscilloscope probes section)
