---
book: analog-discovery
chapter: 8
id: 8-1
title: S21 of a single-jumper thru from 100 kHz to 10 MHz
tier: 50
source: 自作 (計器の操作は Digilent の Using the Network Analyzer)
board: BB
ja: 6b95a1e6345362ddef2a145b1bdcfc2a5072b0c0
---

# 8-1 S21 of a single-jumper thru from 100 kHz to 10 MHz

Before measuring the limits of the breadboard, first make a **reference**. Sweep a "thru" made of nothing but
one jumper wire from 100 kHz to 10 MHz with the Network analyzer, and see how far S21 (output ÷ input)
moves away from 0 dB. If it is flat here, the limits of the breadboard come from **other causes**, measured
from 8-2 on (the capacitance between rows and the inductance of the jumper).

This chapter measures the basis of the rough guide for the breadboard (3 MHz or below), so this exercise sweeps past 3 MHz on purpose, up to 10 MHz.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/circuit/01-jumper-s21.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Single-jumper thru and load resistor
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [GND, 1-, 2-, 2+, W1, 1+]
  J1: short 3,3 6,3
  Rload: resistor 6,3 9,3 1k
  G1: ground 11,3
wires:
  - AD.W1 -| 3,3
  - AD.1+ -| 3,3
  - AD.1- -| 11,3
  - AD.2+ -| 6,3
  - AD.2- -| 11,3
  - 9,3 -- 11,3
  - AD.GND -| 11,3
```

</details>

- 1+ is on the W1 node (before the jumper), 2+ is on the far side of the jumper (the top of the load resistor).
  1− and 2− both go to GND: a single-ended measurement
- The 1 kΩ load is there so as **not to rely only on the input impedance of the scope (1 MΩ)**.
  With 1 MΩ alone, even a tiny leakage current moves the voltage

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/breadboard/01-jumper-s21.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery
board: half
parts:
  Rload: resistor c10 c15 1k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [W1, GND, 1+, 1-, 2+, 2-]
wires:
  - AD.W1 -- a5 yellow [h-10]
  - e5 -- e10 orange
  - AD.1+ -- b5 white [h10]
  - AD.2+ -- b10 gray
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
  - AD.2- -- -t12 black
  - a15 -- -t15 black
```

</details>

- The orange wire (column 5 → column 10, about 5 cm) is **the jumper being measured**. The other wires
  are connections for the measurement, and their length does not matter
- Only the jumper sits between 1+ (column 5) and 2+ (column 10). Make sure there is no other detour

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Network | Sweep 100 kHz–10 MHz, 101 points, amplitude 1 V, Reference = CH1, DUT = CH2 |
| Display | S21 Log Mag and phase |

10 MHz is above the bandwidth of the AD3 2×15 header used directly (9 MHz at −3 dB, 5-8), so this exercise
measures **with the BNC adapter fitted** (Scope 30+ MHz, Wavegen 12 MHz at −3 dB). The reading is a ratio to CH1,
so as long as the two channels have the same bandwidth, the effect of the bandwidth is small (rough guide).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/scope/01-jumper-s21.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 10 MHz through the jumper, CH2 lags only 0.15°
time: 20ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 10MHz 1V, range: 500mV/div}
ch2: {wave: sine 10MHz 1V phase -0.15deg, range: 500mV/div}
measure: [vpp, freq]
```

</details>

Fig. 3 shows one point, 10 MHz, as a time waveform on the scope (calculated; measure with the BNC adapter fitted).
CH1 (before the jumper) and CH2 (after it) are only 0.4 ns apart in a 100 ns period, and the amplitude is the same 2.00 V,
so on the screen they look like one trace. S21 of the Network analyzer stuck at 0 dB and 0° is this overlap seen as a time waveform.

## Values to check

Calculated values. The series impedance of the jumper (about 5 cm) is a few tens of mΩ of resistance
and about 43 nH of inductance (the same empirical formula as calculated in 8-3). Against the 1 kΩ load,
both are small enough to ignore.

| Frequency | S21 (calculated) | What it shows |
| --- | --- | --- |
| 100 kHz | −0.0004 dB, phase −0.0015° | The effect of the jumper's resistance and inductance is below the measurement error |
| 1 MHz | −0.0004 dB, phase −0.015° | Same as above. −0.0004 dB is the 50 mΩ resistance, flat at every frequency |
| 10 MHz | −0.0005 dB, phase −0.15° | Even at 10 MHz the deviation is below a thousandth of a dB |

**The single-jumper "thru" itself is not the weak point of the breadboard.** The weak points are the
capacitance between unused rows (8-2) and the inductance of the jumper itself
(small on its own, but it matters once it enters a low-impedance circuit; 8-3 and 8-4).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/08-breadboard-limits/graph/01-jumper-s21.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 The thru moves only −0.0005 dB, −0.15° at 10 MHz
x: Frequency Hz log 100k..10M
y:
  - S21 dB -0.001..0
  - Phase deg -0.2..0
lines:
  S21 dB: -10*log10(((1000+0.05)^2+(2*pi*x*43n)^2)/1000^2)
  Phase deg: -deg(atan2(2*pi*x*43n, 1000.05))
notes:
  - mark 1M
  - mark 10M
```

</details>

The vertical axes span only 0.001 dB and 0.2°. On the usual scale of a Bode plot (tens of dB) it would look like nothing
but a horizontal line at 0 dB. The model is the jumper's 50 mΩ and 43 nH with the 1 kΩ load.

## Verification with LTspice

`sim/01-jumper-s21.cir` runs an AC analysis of the thru made of the jumper (50 mΩ + 43 nH) and the 1 kΩ load (the parasitics are the assumptions in the text).

<details><summary>Results table</summary>

| Frequency | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| 100 kHz | −0.0004 dB, −0.0015° | −0.00044 dB, −0.0015° | Match |
| 1 MHz | −0.0004 dB, −0.015° | −0.00044 dB, −0.015° | Match |
| 10 MHz | −0.0005 dB, −0.15° | −0.00047 dB, −0.155° | Match |

</details>

## Sources

Original work. The instrument names and operation follow Digilent's
[Using the Network Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-network-analyzer).
