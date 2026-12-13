---
book: analog-discovery
chapter: 8
id: 8-4
title: RC low-pass, theory against measurement (1 MHz and 10 MHz)
tier: 50
source: 自作 (計器の操作は Digilent の Using the Network Analyzer)
board: BB
ja: f3630cda9aebf2a1eb142050d3daf3f1f190975e
---

# 8-4 RC low-pass, theory against measurement (1 MHz and 10 MHz)

Apply the two parasitics checked in 8-1 to 8-3 (the capacitance between rows and the inductance of the jumper)
to a real RC low-pass, and see **how far the measured values move away from the theoretical ones**.
Choosing a high-impedance circuit, R = 10 kΩ and C = 10 pF (ideal corner 1.59 MHz),
puts the capacitance between rows from 8-2 (a few pF) in the same order as C itself, so the deviation stands out. On top of that,
**the AD3 CH2 input (1 MΩ ∥ 24 pF)** that reads the output sits in parallel with C1. This is a capacitance of the instrument,
not a parasitic of the breadboard, but in this circuit it is more than twice C1, so count it in from the start.

This chapter measures the basis of the rough guide for the breadboard (3 MHz or below), so this exercise sweeps past 3 MHz on purpose, up to 10 MHz.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/circuit/04-rc-lowpass-deviation.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 RC low-pass and the stray capacitance in parallel
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [GND, 1-, 2-, 2+, W1, 1+]
  R1: resistor 3,3 6,3 10k
  C1: capacitor 9,3 12,3 10p
  Cstray: capacitor 9,6 12,6 2.5p l=$\mathrm{C_{stray}}$
  G1: ground 14,3
wires:
  - AD.W1 -| 3,3
  - AD.1+ -| 3,3
  - AD.1- -| 14,3
  - 6,3 -- 9,3
  - 6,3 -- 9,6
  - AD.2+ -| 9,3
  - AD.2- -| 14,3
  - 12,3 -- 14,3
  - 12,6 -- 14,3
  - AD.GND -| 14,3
```

</details>

- C<sub>stray</sub> is **the stray capacitance between rows** measured in 8-2. It sits in parallel with C1 (10 pF), so
  the capacitance that acts on the breadboard side is 10 + 2.5 = 12.5 pF: **25% more than the theoretical value** even before counting the input capacitance
- 1+ is the input (W1), 2+ the output (the midpoint of R and C). 1− and 2− are GND
- **One more capacitance not drawn in the figure is the 24 pF input capacitance of 2+** (AD3 specification). It sits in parallel with
  C1 and C<sub>stray</sub>, so the effective capacitance becomes 10 + 24 + 2.5 = 36.5 pF

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/breadboard/04-rc-lowpass-deviation.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery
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

- The wire between R1 (column 10) and C1 (column 15) also becomes **the "next row" of 8-2** as it is.
  No stray capacitance is drawn in this figure. **It is there even if you do not draw it**, and that is the limit of
  the breadboard itself
- 1+ is before R1 (column 5), 2+ is the midpoint of R1 and C1 (column 15)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Network | Sweep 100 kHz–10 MHz, 101 points, amplitude 1 V, Reference = CH1, DUT = CH2 |
| Display | S21 Log Mag and phase |

10 MHz is above the bandwidth of the AD3 2×15 header used directly (9 MHz at −3 dB, 5-8), so this exercise
measures **with the BNC adapter fitted** (Scope 30+ MHz, Wavegen 12 MHz at −3 dB). The reading is a ratio to CH1,
so as long as the two channels have the same bandwidth, the effect of the bandwidth is small (rough guide).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/scope/04-rc-lowpass-deviation.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 At 1 MHz CH2 is 0.40×, 66° late (theory 0.85×)
time: 200ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 1MHz 1V, range: 500mV/div}
ch2: {wave: sine 1MHz 0.4V phase -66.4deg, range: 500mV/div}
cursors: [250ns, 434ns]
measure: [vpp]
```

</details>

Fig. 3 shows one point, 1 MHz, as a time waveform on the scope, calculated with the measured-equivalent capacitance (36.5 pF) (measure with the BNC adapter fitted).
The CH2 Vpp is 0.80 V (0.40 times the 2.00 V input = −7.97 dB), and the 184 ns between the cursors is a lag of 66.4° of the 1 µs period.
With the theory of 10 pF alone, CH2 would be 0.85 times (Vpp 1.69 V) and 32.1° late; with the input capacitance and the capacitance between rows added, CH2 is visibly smaller and later.

## Values to check

Calculated values. The ideal corner (C = 10 pF only) is f<sub>c</sub> = 1/(2πRC) (π is pi) = **1.59 MHz**.
Adding the 24 pF AD3 input capacitance (34 pF) gives **468 kHz**, and adding C<sub>stray</sub> as well,
the measured-equivalent corner (36.5 pF) is **436 kHz**.

| Frequency | Theory (10 pF only) | With input capacitance (34 pF) | Measured-equivalent (36.5 pF) |
| --- | --- | --- | --- |
| 1 MHz | −1.45 dB, −32.1° | −7.45 dB, −64.9° | −7.97 dB, −66.4° |
| 10 MHz | −16.07 dB, −81.0° | −26.60 dB, −87.3° | −27.22 dB, −87.5° |

The effect of C<sub>stray</sub> alone (the difference between 34 pF and 36.5 pF) is about 0.5 dB at 1 MHz and about 0.6 dB at 10 MHz.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/graph/04-rc-lowpass-deviation.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Corner falls from 1.59 MHz to 436 kHz
x: Frequency Hz log 100k..10M
y:
  - Gain dB -30..0
  - Phase deg -90..0
lines:
  Theory 10 pF gain dB: -10*log10(1+(2*pi*x*10k*10p)^2)
  Input 34 pF gain dB: -10*log10(1+(2*pi*x*10k*34p)^2)
  Meas.-eq. 36.5 pF gain dB: -10*log10(1+(2*pi*x*10k*36.5p)^2)
  Theory 10 pF phase deg: -deg(atan(2*pi*x*10k*10p))
  Meas.-eq. 36.5 pF phase deg: -deg(atan(2*pi*x*10k*36.5p))
notes:
  - mark 1M
  - mark 10M
  - level -3dB
```

</details>

**Most of the deviation is the input capacitance of the instrument (24 pF); the parasitic of the breadboard (2.5 pF) is a small part on top of it.**
Even so, the method of 8-2 (the difference between plugged and unplugged) can isolate the 2.5 pF alone.

**The inductance of the jumper (8-3) hardly matters here.** Against the high impedance of R = 10 kΩ,
a series reactance of a few tens of nH (a few ohms even at 10 MHz) is
small enough to ignore. **Whether a parasitic matters is decided by its ratio to the circuit's own
impedance**: high-impedance circuits are weak against stray capacitance, and low-impedance circuits
(such as amplifier stages like 9-1) are weak against stray inductance.

## Verification with LTspice

`sim/04-rc-lowpass-deviation.cir` runs an AC analysis with the capacitance on R1 10 kΩ swept (10 pF / 34 pF / 36.5 pF / 34.3 pF) (the capacitances are the assumptions in the text).

<details><summary>Results table</summary>

| Capacitance | Value in the text (1 MHz, 10 MHz) | LTspice | Result |
| --- | --- | --- | --- |
| 10 pF (theory) | −1.45 dB, −32.1° / −16.07 dB, −81.0° | −1.445 dB, −32.1° / −16.072 dB, −81.0° | Match |
| 34 pF (with input capacitance) | −7.45 dB, −64.9° / −26.60 dB, −87.3° | −7.454 dB, −64.9° / −26.603 dB, −87.3° | Match |
| 36.5 pF (measured-equivalent) | −7.97 dB, −66.4° / −27.22 dB, −87.5° | −7.965 dB, −66.4° / −27.218 dB, −87.5° | Match |
| Corner (10 / 34 / 36.5 pF) | 1.59 MHz / 468 kHz / 436 kHz | 1.592 MHz / 468.1 kHz / 436.0 kHz | Match |

</details>

## Sources

Original work. The AD3 input capacitance (1 MΩ ∥ 24 pF) is from Digilent's
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf).
The instrument names and operation follow Digilent's
[Using the Network Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-network-analyzer).
