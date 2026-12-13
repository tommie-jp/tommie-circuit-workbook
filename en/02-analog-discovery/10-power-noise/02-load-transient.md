---
book: analog-discovery
chapter: 10
id: 10-2
title: Load transient response
tier: 100
source: 自作 (計器の操作は Digilent の Using the Oscilloscope と Using the Waveform Generator)
board: BB
ja: f06aec9795ea7f87fea6dbd70a3126fd8d5129f1
---

# 10-2 Load transient response

To the same bridge rectifier and smoothing circuit as 10-1, add **one more load switched on and off by a 2N7000**
(470 Ω (ohms)). Scope's time axis shows how far the voltage of the smoothing capacitor
sinks and how the ripple grows at the instant this load is suddenly added. The AD supplies no
power to this circuit (as in 10-1); it only watches.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/circuit/02-load-transient.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Bridge rectifier, smoothing, switchable extra load
parts:
  V1: sine 4,2 4,6 12.7
  D1: diode 4,2 6,4 1N4007
  D2: diode 4,6 6,4 1N4007
  D3: diode 2,4 4,2 1N4007
  D4: diode 2,4 4,6 1N4007
  Csmooth: capacitor 8,4 8,9 470u
  Rload: resistor 10,4 10,9 1k
  Radd: resistor 12,4 14,4 470
  Q1: nmos-e 15,6.3 mirror 2N7000
  Rg: resistor 19,6.5 17,6.5 1k
  Rgpd: resistor 17,6.5 17,9 100k
  AD:
    type: device
    at: 22,6
    label: Analog Discovery
    pins: [1+, 2+, W2, 1-, GND, 2-]
wires:
  - 6,4 -- 8,4
  - 8,4 -- 10,4
  - 10,4 -- 11,4
  - 11,4 -- 12,4
  - 14,4 -| Q1.D
  - 2,4 -- 2,9
  - 2,9 -- 8,9
  - 8,9 -- 10,9
  - 10,9 -- 15,9
  - Q1.S |- 15,9
  - 15,9 -- 17,9
  - 17,9 -- 20,9
  - Q1.G -| 17,6.5
  - AD.1+ -| 20.5,2 -- 11,2 -- 11,4
  - AD.2+ -| 17,6.5
  - AD.W2 -| 19,6.5
  - AD.1- -| 20,9
  - AD.GND -| 20,9
  - AD.2- -| 20,9
```

</details>

- Radd (470 Ω, **rated 1 W**: while Q1 is on, nearly V<sub>DC</sub> (11.3 V) is across it and
  P ≈ V²/R ≈ 0.27 W, so a 1/4 W part is not enough) and Q1 (2N7000) in series, in parallel with
  Rload, form the **switchable extra load**. The G of Q1 is opened and closed by W2 (a 0–5 V square wave)
- **The supply is a 9 V AC adapter, not 5 V**. This exercise applies a load change to the rectifier and smoothing circuit of 10-1, so
  an AC supply is needed
- Rg (1 kΩ) limits the gate current, and Rgpd (100 kΩ) is the gate pull-down
  (it keeps the gate from floating while W2 is not running)
- 1+ is the output voltage (across Rload), and 2+ is the gate of Q1 (for checking the switch timing)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/breadboard/02-load-transient.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD (10-1 plus the extra load)
board: half
parts:
  ADP:
    type: device
    at: top
    label: AC adapter 9V
    pins: ["~1", "~2"]
  D1: diode/do41 c6(A) c10(K)
  D2: diode/do41 d14(A) d10(K)
  D3: diode/do41 b3(A) b6(K)
  D4: diode/do41 b17(A) b14(K)
  Rload: resistor i10 i6 1k
  Csmooth: capacitor/electrolytic g10(+) g14(-) 470uF v=25V
  Radd: resistor b30 b26 470
  Q1: transistor g24(S) g25(G) g26(D) 2N7000
  Rg: resistor b21 b25 1k
  Rgpd: resistor d25 d18 100k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, W2, 1+, 1-, 2+, 2-]
wires:
  - ADP.~1 -- a6 orange
  - ADP.~2 -- a14 yellow
  - a3 -- -t3 black
  - a17 -- -t17 black
  - e10 -- f10 red
  - a10 -- +t10 red
  - j14 -- -b14 black
  - j6 -- -b6 black
  - -t16 -- -b16 black
  - a30 -- +t30 red
  - e24 -- f24 black
  - e25 -- f25 blue
  - e26 -- f26 purple
  - a24 -- -t24 black
  - a18 -- -t18 black
  - AD.GND -- -t20 black
  - AD.W2 -- a21 green
  - AD.1+ -- +t22 red
  - AD.1- -- -t23 black
  - AD.2+ -- a25 blue
  - AD.2- -- -t27 black
```

</details>

- Q1 (2N7000) is a TO-92. **Facing the flat side, left to right, S, G, D** (the same physical order as 2-5 of the circuits
  book) go into g24, g25 and g26, and all three are raised to the upper block by short wires across the gap.
  Radd spans from D (column 26) to columns 26–30 (its DC+ side goes to the top + rail), and
  S (column 24) goes down to the top − rail. G (column 25) is the node of Rg (from column 21, W2) and Rgpd
  (from column 18, the − rail), and 2+ reads here too
  Note: **check on the real part. The figure in onsemi's 2007 edition says S G D and the table in the 2022 edition says D G S; they disagree. The pin names in this textbook's figures follow the 2007 edition (S G D). Check the real part with a multimeter**
- The rectifier, Rload and Csmooth are placed as in 10-1 (DC+ from column 10 to the top + rail, DC− on
  the top − rail). GND, 1− and 2− of the AD and S of Q1 are gathered on that − rail, and 1+ reads
  DC+ on the + rail. The same polarity as 10-1
- Radd, Q1, Rg and Rgpd are added on the right (columns 18–30)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W2: Square, **2 Hz**, Offset 2.5 V, amplitude 2.5 V (a 0–5 V switch) |
| Scope | CH1 = across Rload (output voltage), CH2 = gate of Q1. Trigger = rising edge of CH2, Single or Normal |
| Time axis | about 50 ms/div (a range that shows part of the 500 ms period of 2 Hz) |

The settled output before the switch (CH1) and after it (CH3) is shown side by side with the time axis shrunk to 5 ms/div (the length the model needs to
settle; 6 periods of ripple fit).
The two states, Q1 off (τ (tau) = 1 kΩ × 470 µF (microfarads)) and Q1 on (τ = 320 Ω × 470 µF), were
calculated with a model of 9 V<sub>rms</sub>, 60 Hz full-wave rectification and a capacitor input (the two states are
overlaid at the same 100 mV/div; this is not the instant of switching itself. CH3 is only a temporary
place for overlaying, separate from CH2, which watches the gate).
Vertically, the 11 V of DC is subtracted (Scope Offset set to −11 V) and the trace is magnified.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/scope/02-load-transient.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Q1 on (CH3), ripple about 3×, lower trough (model)
time: 5ms/div
trigger: ch1 falling
ch1: {wave: sine 60Hz 12.73V | abs | offset -1.4V | peak 470ms | offset -11V, range: 100mV/div, position: 0div}
ch3: {wave: sine 60Hz 12.73V | abs | offset -1.4V | peak 150.4ms | offset -11V, range: 100mV/div, position: 0div}
measure: [vpp, vmin]
```

</details>

The model's ripple is 188 mVpp with Q1 off and 553 mVpp with it on, about 10 % smaller than the
201 and 628 mV of the table below, and the difference of the troughs (the difference of Vmin), 365 mV, is also smaller than the ΔV (Δ is delta) of 427 mV below.
The table's I/(f<sub>ripple</sub>·C) is an approximation that takes the discharge to last a whole
period, while in reality charging starts before the peak and the discharge time is shorter.
The approximation can be taken as an estimate on the high side.

## Values to check

Calculated. The same V<sub>DC</sub> ≈ 11.3 V as 10-1 (the peak of 9 V<sub>rms</sub> minus two diode
drops), C = 470 µF, ripple frequency 120 Hz (60 Hz regions. In 50 Hz regions it is
100 Hz and every value below becomes 1.2 times larger).

| State | Load resistance | Average current | Ripple (peak-to-peak, 120 Hz) |
| --- | --- | --- | --- |
| Q1 off (Rload only) | 1 kΩ | 11.3 mA | about 201 mV (same as 10-1) |
| Q1 on (Rload ∥ Radd) | 320 Ω | 35.4 mA | about 628 mV |

**In 50 Hz regions (100 Hz)** it is about 240 mV with Q1 off and about 753 mV with Q1 on
(only f<sub>ripple</sub> changes from 120 to 100 Hz at the same current).

The **extra sinking** at the instant Q1 turns on can be calculated by putting the added current (35.4 − 11.3 =
24.1 mA) straight into the ripple formula.

ΔV ≈ ΔI / (f<sub>ripple</sub> × C) = 24.1 mA / (120 Hz × 470 µF) ≈ **427 mV**
(about 513 mV in 50 Hz regions at 100 Hz).

**At the instant Q1 turns on, the output sinks to the new
lower level within one ripple period (about 8.3 ms), and from then on it swings with the larger ripple (about 628 mVpp)
on top of that level.** This supply has no regulator, so it never "returns to the original voltage";
**it stays at the new (lower) average**. There should also be an extra drop from the winding resistance,
but the internal impedance of the transformer is unknown, so it is not quantified (a note to avoid adding
assumptions). The transient response with a regulator in between is covered as a continuation of 10-3 (PSRR).

## Verification with LTspice

In LTspice (a generic 1N4007 model, V1 at 12.7 V<sub>p</sub> and 60 Hz, with 474 Ω in parallel, adding Q1's on-resistance of about 4 Ω),
the ripple is 165 mVpp with Q1 off and 494 mVpp with it on, the difference of the troughs is 374 mV, and the average falls from 11.02 V to 10.81 V (the average current rises from 11.0 mA to 33.8 mA).
The model above (188 and 553 mVpp, a trough difference of 365 mV) has a ripple a little more than 10 % larger than LTspice, and the trough difference nearly agrees.
The table's 201 and 628 mV and the 427 mV are all estimates on the high side (the deck is `sim/01-ripple-fft.cir`: the same circuit as 10-1 with Radd added).

## Sources

Original work. The instrument names and operations are from Digilent's
[Using the Oscilloscope](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope)
and
[Using the Waveform Generator](https://digilent.com/reference/test-and-measurement/guides/waveforms-waveform-generator).
