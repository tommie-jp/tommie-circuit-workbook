---
book: circuits
chapter: 2
id: 2-2
title: Emitter Follower
tier: 50
source: 自作
board: BB
ja: 71aa50b306762f906edb1eb33b264c77fe74f08d
---

# 2-2 Emitter Follower

This circuit connects the collector directly to the supply and takes the output from the emitter. **It leaves the voltage almost
unchanged (a gain of about 1) and increases only the current it can deliver.** In this exercise you feed in a 1 kHz sine wave from W1
and use the oscilloscope to confirm that a wave of almost the same size appears at the output.

It is used when a signal source that cannot supply much current has to drive a load with a low resistance.
Calling the quantity that acts like a resistance to AC impedance (unit Ω), the circuit is a "bridge"
between a high-impedance signal source and a low-impedance load.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/circuit/02-emitter-follower.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Emitter follower, driven by W1, compare CH2 and CH1
parts:
  VCC: vcc 8,2 5V
  R1: resistor 6,2 6,4 22k
  R2: resistor 6,5 6,7 10k
  G2: ground 6,7
  Q1: npn 8,4
  CIN: ecap 6,5 4,5 10u
  W1: sine 2,5 2,7 l=$\mathrm{W1}$
  M2: voltmeter 4,5 4,7 l=$\mathrm{CH2}$
  G5: ground 4,7
  RE: resistor 8,6 8,8 1k
  G3: ground 8,8
  COUT: ecap 8,6 11,6 10u
  RL: resistor 11,6 11,8 1k
  G4: ground 11,8
  OUT: port 11,6
  M1: voltmeter 13,6 13,8 l=$\mathrm{CH1}$
wires:
  - 6,2 -- 8,2
  - 8,2 -- Q1.C
  - 6,4 -- Q1.B
  - 6,4 -- 6,5
  - Q1.E -- 8,6
  - 2,5 -- 4,5
  - 2,7 -- 4,7
  - 11,6 -- 13,6
  - 11,8 -- 13,8
style:
  grid: on
  pitch: 1.2
```

</details>

The `+5V` in Fig. 1 is the supply output V+ of the Analog Discovery. `R1` (22 kΩ) and `R2` (10 kΩ) divide the voltage to bias the base, and `RE` (1 kΩ) sets the emitter potential.
`CIN` and `COUT` are coupling capacitors that block DC and pass only the signal.

- Open-circuit voltage of the divider (with the base disconnected): 5 V × 10k/(22k+10k) ≈ **1.56 V**.
  The resistance when the divider is replaced by a source and one resistor (the equivalent internal resistance) is 22 kΩ ∥ 10 kΩ ≈ 6.9 kΩ
- The base current (about 5.5 µA, assuming hFE = 150) flowing through 6.9 kΩ lowers the voltage, so the actual Vb ≈ **1.52 V**
- Emitter voltage: Ve = Vb − 0.7 ≈ **0.83 V**, Ie = Ve / RE ≈ **0.83 mA**
- Vce = 5 − 0.83 = **about 4.2 V**. The transistor is not saturated; it is in the range where the collector current follows the base current in proportion (the active region).
  The collector is tied directly to the supply, so the dissipation in the transistor is Vce×Ic ≈ 3.4 mW
- Voltage gain: Av = (RE ∥ RL) / (RE ∥ RL + re). re is a value that corresponds to a small resistance inside the emitter,
  re = 26 mV / Ie ≈ 26 mV / 0.83 mA ≈ 31.3 Ω (26 mV is the thermal voltage V<sub>T</sub> at room temperature).
  For AC, `RL` is also connected to the emitter through `COUT`, so RE ∥ RL = 1 kΩ ∥ 1 kΩ = 500 Ω.
  Av ≈ 500 / 531.3 ≈ **0.94 times** (not inverted)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/breadboard/02-emitter-follower.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Emitter follower (W1 and CH2 on input, CH1 on output)
# 5V goes from V+ of the AD to the top + rail (the bottom rails are not used)
board: half
parts:
  R1: resistor b5 b10 22k
  R2: resistor a10 -t10 10k
  CIN: capacitor/electrolytic d4(-) d10(+) 10uF v=16V
  Q1: transistor e10(B) e12(C) e14(E) 2SC1815
  RE: resistor a14 -t14 1k
  COUT: capacitor/electrolytic b14(+) b18(-) 10uF v=16V
  RL: resistor a18 -t18 1k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, 2+, W1, 2-, 1+, 1-]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - AD.2+ -- a3 blue
  - e3 -- e4 blue
  - AD.W1 -- a4 yellow
  - AD.2- -- -t7 black
  - AD.1+ -- c18 orange
  - AD.1- -- -t21 black
  - +t5 -- a5 red
  - +t12 -- a12 red
```

</details>

All the parts are plugged into the upper half. `Q1` faces the same way as in 2-1 (flat face toward the back), with its pins spread one column apart. For the 5 V, set V+ to 5 V in the WaveForms Supplies
and bring it to the left end of the top + rail (`+t1`) with a red wire. This circuit draws only about 1 mA, so V+ is enough.

- **Base (column 10)**: the right end of `R1`, the top end of `R2`, the + side of `CIN` and B of `Q1` are all in the same column,
  so no wire is needed. The left end of `R1` (column 5) goes to +5 V with a red wire
- **Collector (column 12)**: a red wire goes straight to the +5 V rail
- **Emitter (column 14)**: `RE` and the + side of `COUT` are in the same column
- **Input (column 4)**: the − side of `CIN`. Plug W1 (yellow) into `a4`; plug 2+ (blue) of CH2 into `a3`
  and carry it across with `e3`–`e4`
- **Output (column 18)**: the − side of `COUT` and `RL`. Plug 1+ (orange) of CH1 into `c18`
- Connect GND, 2− and 1− (black) of the AD to the top − rail (columns 2, 7 and 21)

## Viewing on the oscilloscope

Set W1 to a 1 kHz, 0.5 Vpp sine wave (Amplitude 250 mV in WaveForms), and overlay CH2 (input) and CH1 (output) at the same 100 mV/div.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/02-transistors/scope/02-emitter-follower.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Input (CH2) and output (CH1), in phase
time: 200us/div
trigger: ch2 rising 0V
ch1: {wave: sine 1kHz 0.47Vpp, range: 100mV/div}
ch2: {wave: sine 1kHz 0.5Vpp, range: 100mV/div}
measure: [vpp, freq, phase]
```

</details>

CH1 in Fig. 3 is about 0.94 times CH2 (0.47 Vpp), and the peaks and troughs of the two traces almost coincide. The cutoff frequency of the coupling capacitor (10 µF) and 1 kΩ
is about 16 Hz, so at 1 kHz the phase shift is only about 1°, which cannot be seen on the screen. If you raise the input to 1 Vpp, only the bottom of the output is flattened. When the output goes down, the current in Q1 falls; once it reaches 0, only `RE` and `RL` remain, and the output cannot go below −Ie × (RE ∥ RL) ≈ −0.83 mA × 500 Ω ≈ −0.42 V (calculated).

## Viewing the frequency response with a VNA

Viewing the transmission (S21) and the input (S11) from 50 kHz to 100 MHz with a 50 Ω VNA (LiteVNA64) is in a side note, [2-2 the emitter follower on the VNA (in Japanese)](../../../01-circuits/02-transistors/02-emitter-follower-vna/README.md). S21 is about +1.5 dB at low frequencies (above 1 even though the voltage gain is below 1: impedance conversion) and falls from a few MHz (calculated).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1 | Resistor (1/4 W) | 22 kΩ |
| R2 | Resistor (1/4 W) | 10 kΩ |
| RE, RL | Resistor (1/4 W) | 1 kΩ |
| CIN, COUT | Electrolytic capacitor | 10 µF |
| Q1 | NPN transistor | 2SC1815 |
| — | Power supply | V+ of the Analog Discovery (5 V) |

## Values to check

Measure the DC voltages (base, emitter, collector) with the multimeter's DC voltage range, referenced to GND, with W1 stopped.

| What to measure | Expected value | What it tells you |
| --- | --- | --- |
| Base voltage (the R1/R2 divider point) | about 1.5 to 1.6 V | Matches the divider calculation |
| Emitter voltage | about 0.83 V | One diode drop (0.6 to 0.7 V) below the base |
| C-E voltage of Q1 | about 4.2 V | Operating stably in the active region |
| Output (across RL) with a 0.5 Vpp AC input | about 0.47 Vpp, in phase | The voltage passes almost unchanged and is not inverted |
| Output with the input raised to 1 Vpp | flattened at about +0.47 V on top and about −0.42 V at the bottom (calculated) | The current it can pull downward is limited to Ie (0.83 mA). The swing limit is Ie × (RE ∥ RL) |

## Verification with LTspice

`sim/02-emitter-follower.cir` gave the operating point and the AC gain of Fig. 1. Q1 is a substitute model for the 2SC1815 (the same IS, BF, VAF and IKF as `09-rf/sim/agc.cir`,
with a capacitance and TF added to put f<sub>T</sub> around 40 MHz (C<sub>π</sub> ≈ 125 pF). It was made from rough guides, so it is an assumption, not a measurement).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Base voltage | about 1.52 V | 1.54 V | Match |
| Emitter voltage and I<sub>E</sub> | 0.83 V, 0.83 mA | 0.90 V, 0.90 mA | Close (the model's V<sub>BE</sub> is 0.64 V; the text estimated with 0.7 V) |
| Voltage gain (1 kHz, R<sub>L</sub> = 1 kΩ) | 0.94 times | 0.94 times (−0.51 dB) | Match |
| Output (1 kHz, 0.5 Vpp input; the same model switched to a transient analysis) | about 0.47 Vpp | 0.469 Vpp (+0.236 V / −0.232 V) | Match |
| Output (1 kHz, 1 Vpp input; same as above) | about +0.47 V on top, about −0.42 V at the bottom | +0.468 V / −0.434 V (2.9 % distortion) | Match (the model's I<sub>E</sub> is 0.90 mA, so the bottom limit is 0.02 V deeper) |

</details>

The emitter voltage is 0.07 V higher because of the difference in the model's V<sub>BE</sub>, which is within 10 %. On a real 2SC1815 too, V<sub>BE</sub> moves between 0.6 and 0.7 V depending on the unit and the temperature,
so read it as "about 0.8 to 0.9 V".

## Sources

Original work.

See also: [Common collector (Wikipedia)](https://ja.wikipedia.org/wiki/エミッタフォロワ), [Lessons in Electric Circuits Vol. III, Chapter 4: Bipolar junction transistors](https://www.ibiblio.org/kuphaldt/electricCircuits/Semi/SEMI_4.html)
