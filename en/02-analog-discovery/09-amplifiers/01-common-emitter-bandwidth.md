---
book: analog-discovery
chapter: 9
id: 9-1
title: Gain and bandwidth of a common-emitter amplifier (NA)
tier: 50
source: 自作 (計器の操作は Digilent の Using the Network Analyzer)
board: BB
ja: 7a09a49721dbe2b58cd86b7fbe0e641abb7349c0
---

# 9-1 Gain and bandwidth of a common-emitter amplifier (NA)

Build a common-emitter amplifier with a 2SC1815 and measure its gain and bandwidth with **Network** (the network
analyzer). With the emitter resistor Re left unbypassed, the gain hardly depends on hFE and is easy to calculate.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/circuit/01-common-emitter-bandwidth.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Common-emitter amplifier
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [2+, V+, W1, 1+, GND, 1-, 2-]
  Q1: npn 11,6 2SC1815
  R1: resistor 9,3 9,6 39k
  R2: resistor 9,6 9,9 12k
  Rc: resistor 14,3 14,6 1k
  Re: resistor 17,6 17,9 220
  Cin: capacitor 3,6 9,6 1u
wires:
  - AD.V+ -| 9,3
  - 9,3 -- 14,3
  - AD.W1 -| 3,6
  - AD.1+ -| 3,6
  - 9,6 |- Q1.B
  - 14,6 |- Q1.C
  - 17,6 -- 15,6 -- 15,7 -- 11,7 -- Q1.E
  - AD.2+ -| 20,5 -| 14,6
  - AD.GND -| 2.5,9
  - AD.1- -| 2.5,9
  - AD.2- -| 2.5,9
  - 2.5,9 -- 9,9
  - 9,9 -- 17,9
```

</details>

- R1 and R2 (39 kΩ (kilohms) and 12 kΩ) divide the voltage for the base. Re (220 Ω, not bypassed) gives negative
  feedback at the emitter. Rc (1 kΩ) is the collector load
- 1+ is ahead of Cin (W1), 2+ is on the collector (the output). 1− and 2− are on GND
- Cin (1 µF (microfarad)) is the coupling capacitor that blocks DC

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/breadboard/01-common-emitter-bandwidth.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery
board: half
parts:
  Cin: capacitor/ceramic c16 c20 1u
  R1: resistor b24 b20 39k
  Rc: resistor d26 d21 1k
  Q1: transistor g20(B) g21(C) g22(E) 2SC1815
  R2: resistor h20 h15 12k
  Re: resistor h22 h27 220
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, W1, 1+, 1-, 2+, 2-]
wires:
  - AD.V+ -- +t12 red
  - AD.GND -- -t13 black
  - AD.W1 -- a16 yellow [h-10]
  - AD.1+ -- b16 orange [h10]
  - AD.1- -- -t18 black
  - AD.2+ -- a21 gray
  - AD.2- -- -t23 black
  - a24 -- +t24 red
  - a26 -- +t26 red
  - e20 -- f20 orange
  - e21 -- f21 gray
  - j15 -- -b15 black
  - j27 -- -b27 black
  - -t28 -- -b28 black
```

</details>

- The real pin order of `Q1` is E, C, B looking at the flat face. To insert it as in the figure, B, C, E from the left
  (g20, g21, g22), **turn the flat face to the back (toward rows a–e)**
- **The body of the transistor takes up several columns of the lower block**, so the coupling, divider and load parts
  (Cin, R1, Rc) go in the upper block, and short wires across the gap (`e20 -- f20`, `e21 -- f21`) carry the base
  (column 20) and the collector (column 21) to Q1 in the lower block. R2 and Re sit on row h of the lower block on
  either side of Q1, and their GND ends go down to −b (the top and bottom − rails are joined at column 28)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, turn on Master Enable |
| Network | Sweep 10 Hz–1 MHz, 101 points, amplitude 50 mV, Reference = CH1, DUT = CH2 |

**Keep the amplitude small** (50 mV) so that the input swing at the base stays in the linear region.

To look at the midband waveform on the oscilloscope instead of Network, set Wavegen W1 to a 10 kHz sine wave with an
amplitude of 50 mV. The collector sits at 2.83 V DC, and CH2 should block that and show 100 mV/div. The inputs on the
AD3's own pins (the 2×15 header) are DC coupled only, and at the fine scales of 0.5 V/div and below, the Offset that
cancels DC can move only ±2.5 V. So fit the **BNC adapter** to the AD3 and set the CH1 jumper to DC and the CH2 jumper
to AC (AC coupling, which removes components below about 1.6 Hz). Touch the core of a BNC cable (one with clips at
the end) to the points for 1+ and 2+, and the shield to GND.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/scope/01-common-emitter-bandwidth.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 At 10 kHz, CH2 is CH1 times 4.3, inverted
time: 20us/div
trigger: ch1 rising 0V
ch1: {wave: sine 10kHz 50mV, range: 20mV/div}
ch2: {wave: sine 10kHz 0.216V phase 180deg, range: 100mV/div}
measure: [vpp]
```

</details>

Fig. 3 shows calculated values (midband gain 4.32, output in opposite phase to the input). CH1 is at 20 mV/div and
CH2 at 100 mV/div, so the CH1 wave looks taller, but the Vpp is 0.10 V on CH1 and 0.43 V on CH2: 4.3 times.

## Values to check

Calculated values, assuming Vcc = 5 V and hFE = 200.

| Item | Calculated value | What it shows |
| --- | --- | --- |
| Base voltage Vb | 1.18 V | divider 5 × 12k/51k (a simple approximation; the base current makes it a little lower in practice) |
| Emitter current Ie | 2.17 mA | (Vb − 0.7) / Re |
| Collector voltage Vc | 2.83 V | Vcc − Ie × Rc (a midway potential leaves room for the swing) |
| Midband gain Av = Rc / (Re + re′) | 4.32 times (12.7 dB) | re′ = 25 mV / Ie ≈ 11.5 Ω |
| Low-end −3 dB (set by Cin and the input impedance) | about 21 Hz | well below the audio band |
| High-end −3 dB (set by Rc and the 24 pF input capacitance of the AD3) | about 6.63 MHz (= 1 / (2π (π is pi) × 1 kΩ × 24 pF), ignoring Rc ∥ the transistor's output side) | **the load capacitance of the breadboard and the probe sets the upper limit** (continuing Chapter 8) |

**The gain is set almost by Rc / Re and is hardly affected by the spread of hFE.** The upper limit is far below the
transistor's own f<sub>T</sub> (80 MHz class for the 2SC1815) because the tens of pF of the oscilloscope and the
breadboard act on the 1 kΩ at the collector.

The input impedance is R1 ∥ R2 ∥ hFE (Re + re′) ≒ 7.66 kΩ, and together with Cin (1 µF) it puts the low-end −3 dB at
20.8 Hz. The high end is 6.63 MHz from Rc and 24 pF. The graph shows the calculated gain with these two corners.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/graph/01-common-emitter-bandwidth.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Midband 12.7 dB, −3 dB at 20.8 Hz and 6.63 MHz
x: Frequency Hz log 1..100M
y: Gain dB -20..20
lines:
  Calculated dB: 12.71 + 20*log10((x/20.8)/sqrt(1+(x/20.8)^2)) - 10*log10(1+(x/6.63M)^2)
notes:
  - band 10 1M: Network sweep (10 Hz to 1 MHz)
  - level 9.7dB
  - mark 20.8
  - mark 1k
  - mark 6.63M
```

</details>

What it shows:

- The Network sweep (10 Hz–1 MHz) contains only the low-end corner. The high-end 6.63 MHz is outside the sweep, and
  at 1 MHz the gain is down by only 0.10 dB
- The flat midband (100 Hz–1 MHz) is the 12.7 dB of Rc / (Re + re′)

## Verification with LTspice

`sim/01-common-emitter-bandwidth.cir` (AC) and `sim/01-common-emitter-op.cir` (DC) solve Fig. 1.
Q1 uses the same 2SC1815 model as `09-rf/sim/agc.cir` (IS, VAF, IKF, RB, CJE, CJC, TF; BF is swept over 120, 200 and 400), and the 24 pF input capacitance of the AD3 is attached to the output.
**The model is an assumption, not a measured value**.

<details><summary>Results table</summary>

| Item | Value in the text (hFE 200) | LTspice (BF 200) | Verdict |
| --- | --- | --- | --- |
| Base voltage V<sub>b</sub> | 1.18 V (simple approximation) | 1.09 V | lower by the base current and V<sub>BE</sub>, as the text notes |
| Emitter current I<sub>e</sub> | 2.17 mA | 1.96 mA | about 10 % less than the text, which takes V<sub>BE</sub> as 0.7 V (the model's V<sub>BE</sub> is 0.66 V) |
| Collector voltage V<sub>c</sub> | 2.83 V | 3.05 V | same reason. Plenty of room for a ±1 V swing |
| Midband gain (10 kHz) | 4.32 times (12.7 dB) | 4.24 times (12.5 dB) | Agrees (the smaller I<sub>e</sub> makes r<sub>e</sub>′ larger) |
| Low-end −3 dB | about 21 Hz | 20.8 Hz | Agrees |
| High-end −3 dB | about 6.63 MHz | 6.2 MHz | Agrees (lower in the model by the 2 pF collector-base capacitance acting at a gain of 4) |
| Gain at 1 MHz | down by only 0.10 dB | down by 0.11 dB (12.43 dB) | Agrees |
| Midband gain at hFE 120 and 400 | nearly constant regardless of hFE | 12.46 dB and 12.60 dB | Agrees (0.15 dB apart) |

</details>

## Sources

Original work. Instrument names and operation follow Digilent's
[Using the Network Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-network-analyzer).
