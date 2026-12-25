---
book: analog-discovery
chapter: 9
id: 9-2
title: GBW and slew rate of an op amp
tier: 50
source: 自作 (計器の操作は Digilent の Using the Network Analyzer)
board: BB
ja: 51db5c1b02c6d55b7d40f6f264a4c14ee28ce124
---

# 9-2 GBW and slew rate of an op amp

Build a non-inverting amplifier with an LM358 (gain 11), measure its −3 dB bandwidth with **Network** and check the
GBW (gain-bandwidth product). Then feed in **a square wave from Wavegen** and watch the rise of the output level off
at the slew rate. The aim of this exercise is to tell which of the two limits (bandwidth and slew rate) acts in the
same circuit.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/circuit/02-opamp-gbw-slew-rate.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 LM358 non-inverting amp (single supply, gain 11)
parts:
  AD:
    type: device
    at: 2,6
    label: Analog Discovery
    pins: [2+, V+, W1, 1+, 1-, 2-, GND]
    turn: mirror
  R1: resistor 11,3 11,5 100k
  R2: resistor 11,5 11,7 100k
  Cin: capacitor 6,5 8,5 1u
  U1: opamp 14,5.35 +up LM358
  Rf: resistor 17,7 13,7 10k
  Rg: resistor 13,7 13,9 1k
  Cg: capacitor 13,9 13,11 10u
  G1: ground 13,11
  G2: ground 11,7
  G3: ground 5,8
wires:
  - AD.V+ -| 5,3
  - 5,3 -- 11,3
  - AD.W1 -| 6,5
  - 8,5 -- 9,5 -- 11,5
  - AD.1+ -| 9,5
  - 11,5 -| U1.+
  - U1.- -| 13,7
  - U1.out -| 17,7
  - AD.2+ -| 4,2
  - 4,2 -- 18,2 -- 18,7
  - 17,7 -- 18,7
  - AD.GND -| 4,8
  - AD.2- -| 5,8
  - AD.1- -| 6,8
  - 4,8 -- 5,8 -- 6,8
style:
  pitch: 1.2
spice:
  U1: vp=5 vn=0
```

</details>

- R1 and R2 (100 kΩ (kilohms)) make the **Vcc/2 bias**, and Cin (1 µF (microfarad)) is the coupling capacitor that
  adds only the AC of W1
- Cg (10 µF) takes Rg (1 kΩ) to GND for AC only. The DC feedback gain stays at 1 (DC of Vout = DC of V+ = Vcc/2),
  and **only the AC gain is 1 + Rf/Rg = 11**
- 1+ is the input (the bias point), 2+ is the output. With a single supply, 1− and 2− can stay on GND
  (only the AC component is looked at)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/breadboard/02-opamp-gbw-slew-rate.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery
board: half
parts:
  U1: dip8 @ e12 r180 LM358
  Cin: capacitor/ceramic a5 a8 1u
  R1: resistor c3 c8 100k
  R2: resistor d8 d12 100k
  Rf: resistor h17 h20 10k
  Rg: resistor i20 i24 1k
  Cg: capacitor/electrolytic g24(+) g27(-) 10uF v=16V
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [W1, V+, GND, 1-, 1+, 2+, 2-]
wires:
  - AD.V+ -- +t7 red
  - AD.GND -- -t9 black
  - AD.W1 -- b5 yellow
  - AD.1+ -- a13 orange
  - AD.1- -- -t10 black
  - AD.2+ -- a17 gray
  - AD.2- -- -t19 black
  - a3 -- +t3 red
  - b8 -- b13 orange
  - a12 -- -t12 black
  - b15 -- b17 gray
  - c14 -- c20 green
  - e17 -- f17 gray
  - e20 -- f20 green
  - j12 -- -b12 black
  - g13 -- g14 green
  - j15 -- +b15 red
  - j27 -- -b27 black
  - +t29 -- +b29 red
  - -t30 -- -b30 black
```

</details>

- The LM358 (`U1`) is placed with `r180` so that pins 1–4, the ones in use, line up in the upper block:
  4=GND (e12), 3=IN1+ (e13), 2=IN1− (e14), 1=OUT1 (e15). 8=VCC (f15) goes to +b
- The unused second amplifier is not left floating but **made a follower so that its input is fixed**: a green wire
  shorts 7=OUT2 (f14) and 6=IN2− (f13) (`g13 -- g14`), and 5=IN2+ (f12) goes to GND (`j12 -- -b12`). Left floating,
  it can oscillate or draw extra current (the same in 9-3 to 9-5)
- The divider and coupling capacitor (R1, R2, Cin) are built in the upper block on the left **so that they do not
  overlap the body of the chip**, and an orange wire (`b8 -- b13`) bridges the node (column 8) to 3=IN1+. The GND end
  of R2 goes into column 12, the same as 4=GND
- The feedback parts (Rf, Rg, Cg) are built in the lower block on the right. 1=OUT1 goes down to column 17 through
  `b15 -- b17` and `e17 -- f17` across the gap, 2=IN1− goes down to column 20 through `c14 -- c20` and `e20 -- f20`,
  and Rf sits between them. The top and bottom rails are joined at columns 29 and 30

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, turn on Master Enable |
| Network (GBW measurement) | Sweep 100 Hz–1 MHz, 101 points, amplitude 20 mV, Reference = CH1, DUT = CH2 |
| Wavegen (slew rate measurement) | W1: Square, 1 kHz, Amplitude 82 mV (equivalent to a 1.8 Vpp output), Offset 0 V. The output swings up only to about Vcc − 1.5 V = 3.5 V (9-3), so keep it within ±0.9 V of the 2.5 V bias |
| Scope (slew rate measurement) | Read the rise time of CH2 in Measurements |

One rising edge of the square wave is magnified at 5 µs/div. CH2 is the output slanted by the slew rate
(0.3 V/µs), and CH3 is, for comparison, "the output set by the 90.9 kHz bandwidth alone" (first-order low-pass,
τ (tau) = 1/(2π (π is pi) × 90.9 kHz) = 1.75 µs). CH2 and CH3 share 500 mV/div, and the input CH1, with 1/11 of the
amplitude, is at 50 mV/div.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/scope/02-opamp-gbw-slew-rate.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CH2 ramps 1.8 V in 6 µs, CH3 (bandwidth) 3.85 µs
time: 5us/div
trigger: ch1 rising 0V at -3div
ch1: {wave: square 1kHz 82mV, range: 50mV/div}
ch2: {wave: "= clip(-0.9V + 0.3V / 1us * t, -0.9V, 0.9V)", range: 500mV/div}
ch3: {wave: ch1 | gain 11 | rc 1.75us, range: 500mV/div}
cursors: [0, 6us]
measure: [vpp, rise]
```

</details>

The Rise (10–90 %) of CH2 reads 4.8 µs. The time to swing the full 1.8 V (cursors at 0 and 6 µs) is 6 µs, and this
is what "actual rise time" in the table of values to check means. The Rise of CH3 matches the 3.85 µs of 0.35/BW.

## Values to check

Calculated values. Typical values of the LM358: GBW ≈ 1 MHz, slew rate SR ≈ 0.3 V/µs (typical values from the
datasheet).

| Item | Calculated value | What it shows |
| --- | --- | --- |
| AC gain Av = 1 + Rf/Rg | 11 times (20.8 dB) | set only by the ratio of the feedback resistors |
| Expected −3 dB bandwidth = GBW / Av | 90.9 kHz | with a constant GBW, the higher the gain, the narrower the bandwidth |
| Rise time set by the bandwidth alone (0.35/BW) | 3.85 µs | with an infinite slew rate, the output should change by 1.8 V in this time |
| Slope needed (1.8 V / 3.85 µs) | 0.47 V/µs | **above the SR of the LM358 (0.3 V/µs)** |
| Actual rise time (ΔV (Δ is delta) / SR = 1.8 V / 0.3 V/µs) | **6 µs** | 1.6 times slower than the bandwidth predicts — **the slew rate is acting** |

**Even at a gain of 11, an output step larger than 1.2 V (= 0.3 V/µs × 3.85 µs) is slew limited.** When the
bandwidth predicted from the GBW does not match the actual rise, turn the amplitude down to remove the effect of the
slew rate, then measure the bandwidth alone again.

The graph draws by calculation the gain that Network shows (a first-order pole at a GBW of 1 MHz, with the low-end
corner of Cg and Rg included).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/graph/02-opamp-gbw-slew-rate.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Gain 20.8 dB, −3 dB at 90.9 kHz (calculated)
x: Frequency Hz log 100..1M
y: Gain dB 0..25
lines:
  Calculated dB: 20*log10(sqrt((1+10k*1k/(1k^2+(1/(2*pi*x*10u))^2))^2+(10k*(1/(2*pi*x*10u))/(1k^2+(1/(2*pi*x*10u))^2))^2)) - 10*log10(1+(x/90.9k)^2)
notes:
  - level 17.8dB
  - mark 1k
  - mark 90.9k
```

</details>

What it shows:

- The flat part from 1 kHz to 10 kHz is the 20.8 dB of 1 + Rf/Rg. It is about 0.1 dB lower at 100 Hz because the
  1/(2πfC) of Cg (10 µF) adds to Rg
- At a gain of 11, the usable bandwidth out of the 1 MHz GBW goes only up to 90.9 kHz

## Verification with LTspice

`sim/02-opamp-gbw-slew-rate.cir` (bandwidth) and `sim/02-opamp-slew-rate.cir` (rise) solve Fig. 1.
The op amp is a simple one-pole model (GBW 1 MHz, SR 0.3 V/µs, output limited at V+ − 1.5 V and V− + 0.1 V; the typical values of the LM358 put in as an **assumption**, not measured).
The input is a ±82 mV square wave (output ±0.9 V, bias 2.5 V).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| AC gain | 11 times (20.8 dB) | 20.8 dB (flat above 1 kHz) | Agrees |
| −3 dB bandwidth | 90.9 kHz | 90.9 kHz | Agrees (as put in the model: GBW 1 MHz ÷ 11) |
| Rise from the bandwidth alone (10–90 %) | 3.85 µs | 3.72 µs (with SR set to 10 V/µs) | Agrees |
| Rise (SR 0.3 V/µs) | 4.8 µs (10–90 %, straight line), 6 µs (full swing) | 5.4 µs (10–90 %), 7.8 µs (1.65–3.35 V) | Slew limiting confirmed. About 10 % longer: the rounding of the bandwidth adds to the straight 4.8 µs |
| Output swing | ±0.9 V | 1.57–3.42 V (±0.92 V) | Agrees |

</details>

## Sources

Original work. Instrument names and operation follow Digilent's
[Using the Network Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-network-analyzer).
The GBW and slew rate of the LM358 are typical values from the manufacturer's datasheet.
