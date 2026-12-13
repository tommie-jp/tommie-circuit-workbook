---
book: analog-discovery
chapter: 8
id: 8-7
title: Building the same circuit on perfboard to compare
tier: 100
source: 自作 (計器の操作は Digilent の Using the Network Analyzer)
board: [ BB, PF ]
ja: dd9d89975e63dec55010ea548b0f93df6a44c5c3
---

# 8-7 Building the same circuit on perfboard to compare

Rebuild the RC low-pass measured in 8-4 (R = 10 kΩ, C = 10 pF) **on perfboard with exactly the same values**.
On perfboard every hole is independent; unlike a breadboard, where long metal strips
run side by side, parasitics such as the capacitance between rows are small in principle.
With the same circuit and the same measurement, compare how much the parasitic part changes when the board changes.
The AD3 CH2 input capacitance (24 pF) that reads the output sits equally on both boards, so count it in first
as the common base (8-4).

This chapter measures the basis of the rough guide for the breadboard (3 MHz or below), so this exercise sweeps past 3 MHz on purpose, up to 10 MHz.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/circuit/07-perfboard-comparison.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 RC low-pass (the same circuit on either board)
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [GND, 1-, 2-, 2+, W1, 1+]
  R1: resistor 3,3 6,3 10k
  C1: capacitor 9,3 12,3 10p
  G1: ground 14,3
wires:
  - AD.W1 -| 3,3
  - AD.1+ -| 3,3
  - AD.1- -| 14,3
  - 6,3 -- 9,3
  - AD.2+ -| 9,3
  - AD.2- -| 14,3
  - 12,3 -- 14,3
  - AD.GND -| 14,3
```

</details>

R = 10 kΩ and C = 10 pF are exactly the same values as 8-4. 1+ is the input (W1), 2+ the output
(the midpoint of R and C). The circuit itself does not depend on the board.

## Wiring diagram (breadboard)

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/breadboard/07-perfboard-comparison.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery (same layout as 8-4)
board: half
parts:
  R1: resistor c5 c10 10k
  C1: capacitor/ceramic c15 c20 10p
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, W1, 1+, 1-, 2+, 2-]
wires:
  - AD.W1 -- a5 yellow [h-10]
  - AD.GND -- -t1 black
  - AD.1+ -- b5 white [h10]
  - e10 -- e15 blue
  - AD.1- -- -t11 black
  - AD.2+ -- a15 gray
  - AD.2- -- -t18 black
  - a20 -- -t20 black
```

</details>

Exactly the same layout as 8-4 (R1 on columns 5–10, C1 on columns 15–20). The wire across the midpoint of R1 and C1
(column 10 → column 15) brings in the stray capacitance to the neighboring rows as it is.

## Wiring diagram (perfboard)

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/perfboard/07-perfboard-comparison.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board: 16x10
title: Fig. 3 Perfboard and Analog Discovery
parts:
  R1: resistor f3 f7 10k
  C1: capacitor/ceramic f8 f11 10p
  AD:
    type: device
    at: -c3
    label: Analog Discovery
    pins: [W1, 1+, 2+, GND, 1-, 2-]
wires:
  - AD.W1 -- a3 yellow
  - a3 -- d3 yellow
  - d3 -- f3 yellow
  - AD.1+ -- a4 white
  - a4 -- d4 white
  - d4 -- d3 white
  - AD.2+ -- a5 gray
  - a5 -- e5 gray
  - e5 -- e7 gray
  - e7 -- f7 gray
  - f7 -- f8 gray
  - AD.GND -- a6 black
  - a6 -- b6 black
  - b6 -- b7 black
  - AD.1- -- a7 black
  - a7 -- b7 black
  - b7 -- b8 black
  - AD.2- -- a8 black
  - a8 -- b8 black
  - b8 -- b11 black
  - b11 -- f11 black
```

</details>

- The AD pins are lined up right above the perfboard (columns 3–8), and each goes straight down to row a.
  The order groups the signals (W1, 1+, 2+) on the left and the grounds (GND, 1−, 2−) on the right so that no wires cross (this is not the real order; find the pins by name)
- The wire joining the midpoint of R1 (row f, columns 3–7) and C1 (row f, columns 8–11) is a single shortest wire
  that only crosses to the next hole (f7 → f8). Unlike the breadboard, there is **no section that runs alongside a long metal strip**,
  so there is hardly any worry about parasitics on the neighbor
- The grounds (1−, 2−, AD.GND) are bundled on row b and wired together to the other pin of C1 (f11).
  On this perfboard the holes are independent, so nothing is connected unless you run a wire
  (there is no assumption like the breadboard's "the same column is connected automatically")

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Network | Sweep 100 kHz–10 MHz, 101 points, amplitude 1 V, Reference = CH1, DUT = CH2 |
| Display | S21 Log Mag and phase |

10 MHz is above the bandwidth of the AD3 2×15 header used directly (9 MHz at −3 dB, 5-8), so this exercise
measures **with the BNC adapter fitted** (Scope 30+ MHz, Wavegen 12 MHz at −3 dB). The reading is a ratio to CH1,
so as long as the two channels have the same bandwidth, the effect of the bandwidth is small (rough guide).
The instrument is the Network analyzer of the Analog Discovery 3 (Wavegen and Scope together, with the BNC adapter).
Looking at one point, 1 MHz, on the Scope gives this.

Fig. 4 shows the 1 MHz screen for the perfboard equivalent (34.3 pF).
ωRC (ω is omega) = 2π (π is pi) × 1 MHz × 10 kΩ × 34.3 pF = 2.155, the gain is 1/√(1 + 2.155²) = 0.421 (−7.52 dB), and the phase is −atan(2.155) = −65.1°.
With an amplitude of 1 V on CH1 (the W1 input), the CH2 amplitude is 0.421 V.
The breadboard equivalent (36.5 pF) gives 0.40 V and −66.4°, a waveform almost impossible to tell apart from Fig. 4
(the 0.45 dB difference is as in the table).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/scope/07-perfboard-comparison.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 Perfboard at 1 MHz, CH2 0.42 V, 65.1° behind CH1
time: 500ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 1MHz 1V, range: 500mV/div}
ch2: {wave: sine 1MHz 0.421V phase -65.1deg, range: 500mV/div}
measure: [vpp, phase]
```

</details>

## Values to check

Calculated values. The ideal corner (C = 10 pF only) is 1.59 MHz (the same as 8-4).
The 24 pF AD3 input capacitance sits on both boards (common).
The breadboard side is the measured equivalent of 8-4 (10 + 2.5 + 24 = 36.5 pF, corner 436 kHz).
On the perfboard side, **the capacitance between neighboring pads takes the place of the capacitance between rows**. With no long section
running side by side, it is estimated to be an order smaller, and 0.3 pF (**assumption, rough guide**) is added for 34.3 pF
(10 + 0.3 + 24, corner 464 kHz).

| Frequency | Theory (10 pF only) | Breadboard equivalent (36.5 pF) | Perfboard equivalent (34.3 pF) |
| --- | --- | --- | --- |
| 1 MHz | −1.45 dB, −32.1° | −7.97 dB, −66.4° | −7.52 dB, −65.1° |
| 10 MHz | −16.07 dB, −81.0° | −27.22 dB, −87.5° | −26.68 dB, −87.3° |

The difference between the two boards is about 0.45 dB at 1 MHz and about 0.5 dB at 10 MHz. Both are much smaller than
the difference from the theoretical value (10 pF only), 6–11 dB.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/graph/07-perfboard-comparison.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 5 Input 24 pF is the common base, the board adds little
x: Frequency Hz log 100k..10M
y: Gain dB -30..0
lines:
  Theory 10 pF dB: -10*log10(1+(2*pi*x*10k*10p)^2)
  breadboard 36.5 pF dB: -10*log10(1+(2*pi*x*10k*36.5p)^2)
  perfboard 34.3 pF dB: -10*log10(1+(2*pi*x*10k*34.3p)^2)
notes:
  - mark 1M
  - mark 10M
  - level -3dB
```

</details>

**Perfboard has smaller board parasitics than breadboard.** The estimate of the board parasitic drops
from 2.5 pF to 0.3 pF (assumption), to about 1/8. However, **in this circuit the input capacitance of the instrument
(24 pF) is much larger**, so on the Network curve the difference between the boards shows as only about 0.5 dB.
To see the difference between the boards more clearly, switch to a measurement with a smaller input capacitance (a 10:1 probe, for example),
or isolate only the parasitic with the plug/unplug difference of 8-2. To measure even more accurately, the wiring has to be
run with coaxial connectors as in 8-8.
An exercise that measures the capacitance between perfboard wires in a 50 Ω system and compares it with the breadboard is 4-16 of the NanoVNA book.

## Verification with LTspice

Solved with `sim/04-rc-lowpass-deviation.cir` (the same circuit as 8-4 with the capacitance swept; 34.3 pF = perfboard equivalent, 36.5 pF = breadboard equivalent) (the capacitances are the assumptions in the text).

<details><summary>Results table</summary>

| Capacitance | Value in the text (1 MHz, 10 MHz) | LTspice | Result |
| --- | --- | --- | --- |
| 36.5 pF (breadboard equivalent) | −7.97 dB, −66.4° / −27.22 dB, −87.5° | −7.965 dB, −66.4° / −27.218 dB, −87.5° | Match |
| 34.3 pF (perfboard equivalent) | −7.52 dB, −65.1° / −26.68 dB, −87.3° | −7.516 dB, −65.1° / −26.679 dB, −87.3° | Match |
| Corner (34.3 pF) | 464 kHz | 464.0 kHz | Match |
| Difference between the two boards | 0.45 dB at 1 MHz, 0.5 dB at 10 MHz | 0.45 dB, 0.54 dB | Match |

</details>

## Sources

Original work. The instrument names and operation follow Digilent's
[Using the Network Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-network-analyzer).
