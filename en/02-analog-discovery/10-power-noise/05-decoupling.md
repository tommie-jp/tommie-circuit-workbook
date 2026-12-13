---
book: analog-discovery
chapter: 10
id: 10-5
title: The effect of decoupling
tier: 200
source: 自作 (計器の操作は Digilent の Using the Network Analyzer)
board: BB
ja: 116fcbced3b011a4506476220dacecee816e2fc3
---

# 10-5 The effect of decoupling

Reducing the noise on a supply line (the ripple of 10-1, the switching noise of 10-6) before it reaches an IC's supply pin is also a job of decoupling.
"RC decoupling", with 100 Ω (ohms) in the supply of each amplifier stage and an electrolytic capacitor after it, is a standard in audio circuits.
A resistor and a capacitor form a first-order low-pass filter, and above the corner f<sub>c</sub> = 1/(2πRC) (π is pi) the noise falls by 20 dB per factor of 10.
But a real capacitor has an ESR (equivalent series resistance), and the fall stops at some point.

In this exercise W1 stands in for a noisy supply, and while different capacitors are plugged into VCC after R1 (100 Ω), **Network** sweeps
the gain from W1 (CH1) to VCC (CH2) from 10 Hz to 1 MHz. Following the load sinking seen in time (5-14 of the circuits book) and
the placement seen through the impedance at one point (8-9), here **how many dB the supply noise is reduced** is seen against frequency.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/circuit/05-decoupling.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Noisy supply (W1) through R1 and capacitors to VCC
parts:
  W1: sine 2,3 2,6 l=$\mathrm{W1}$
  M1: voltmeter 4,3 4,6 l=$\mathrm{CH1}$
  R1: resistor 5,3 7,3 100
  C2: ecap 9,3 9,6 100u
  C3: capacitor 12,3 12,6 10u
  C1: capacitor 15,3 15,6 0.1u
  M2: voltmeter 18,3 18,6 l=$\mathrm{CH2}$
  G1: ground 2,6
wires:
  - 2,3 -- 4,3 -- 5,3
  - 7,3 -- 9,3 -- 12,3 -- 15,3 -- 18,3
  - 2,6 -- 4,6 -- 9,6 -- 12,6 -- 15,6 -- 18,6
notes:
  - text 12,1 center: C1, C2, C3 are swapped to compare
style:
  grid: on
  pitch: 1.2
```

</details>

- W1 stands in for the noisy supply. A sine wave of 0.5 V amplitude rides on an Offset of 1 V (so the electrolytic capacitor always sees a forward voltage). The current through R1 is 5 mA or less
- R1 (100 Ω) is the decoupling resistor, and VCC is the point corresponding to the IC's supply pin. CH1 is W1 and CH2 is VCC
- C1 (a 0.1 µF (microfarad) ceramic), C2 (a 100 µF electrolytic) and C3 (a 10 µF ceramic) are plugged in and out in the combinations of the table below. There is no DC load (the DC voltage drop was seen in 5-14)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/breadboard/05-decoupling.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Top red rail is VCC, C1–C3 across the rails
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, W1, 1+, 2+, 1-, 2-]
  R1: resistor c4 c8 100
  C2: capacitor/electrolytic +t13(+) -t13(-) 100uF v=16V
  C3: capacitor +t17 -t17 10uF
  C1: capacitor +t21 -t21 0.1uF
wires:
  - AD.GND -- -t2 black
  - AD.W1 -- a4 green
  - AD.1+ -- b4 orange [h10]
  - AD.2+ -- +t25 yellow
  - AD.1- -- -t27 black
  - AD.2- -- -t29 black
  - a8 -- +t8 red
```

</details>

- W1 (green) and 1+ (orange) go to column 4. From column 8, after R1 (columns 4–8), cross to the top red rail. **The top red rail is VCC**, and the top blue rail is GND
- C2 (+ on the red rail), C3 and C1 are plugged between the rails (columns 13, 17 and 21). When comparing, plug them in and out one at a time
- 2+ goes to the red rail, and 1−, 2− and the AD3's GND to the blue rail. The current is 5 mA or less, and the sweep goes up to 1 MHz (inside 3 MHz)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Network | Start 10 Hz, Stop 1 MHz, Log, Steps 100 (rough guide). Wavegen on W1, Amplitude 0.5 V, Offset 1 V. Reference is CH1 |
| Combinations compared | (1) none (2) C1 0.1 µF (3) C2 100 µF (4) C2 + C3 (100 µF + 10 µF). Sweep each combination and keep the lines on the screen to overlay them (rough guide) |

Drawing as a time waveform how much of a 10 kHz noise remains on VCC gives Fig. 3 (calculated).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/scope/05-decoupling.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 10 kHz left, 0.42 V (0.1 µF), 1.7 mV (100 µF)
time: 20us/div
trigger: ch1 rising 1V
ch1: {wave: sine 10kHz 0.5V offset 1V, range: 200mV/div, position: -4div}
ch2: {wave: ch1 | rc 10us, range: 200mV/div, position: -4div}
ch3: {wave: sine 10kHz 1.7mV phase -28deg, range: 1mV/div}
measure: [vpp, avg]
```

</details>

CH2 is with C1 (0.1 µF) alone. The time constant 100 Ω × 0.1 µF = 10 µs is short compared with 10 kHz, and the noise is hardly reduced.
CH3 is the swing with C2 (100 µF, ESR assumed 0.3 Ω) (the part without the 1 V DC, on a scale of 1 mV/div). The 0.5 V of noise becomes 1.7 mV, about 1/300.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/10-power-noise/graph/05-decoupling.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Gain W1 to VCC, electrolytic alone stops at −50 dB
x: Frequency Hz log 10..1M
y: Gain dB -90..0
lines:
  C1 0.1µF dB:
    - 10 0
    - 1k -0.02
    - 3k -0.15
    - 10k -1.45
    - 30k -6.58
    - 100k -16.1
    - 300k -25.5
    - 1M -36.1
  C2 100µF dB:
    - 10 -1.45
    - 30 -6.60
    - 120 -17.6
    - 300 -25.5
    - 1k -35.8
    - 3k -44.3
    - 10k -49.4
    - 30k -50.3
    - 100k -50.5
    - 300k -50.4
    - 1M -50.3
  C2 + C3 10µF dB:
    - 10 -1.70
    - 30 -7.26
    - 120 -18.5
    - 300 -26.4
    - 1k -36.7
    - 3k -45.2
    - 10k -50.3
    - 30k -52.2
    - 100k -57.4
    - 300k -66.6
    - 1M -83.7
notes:
  - mark 120
  - mark 10k
  - mark 100k
```

</details>

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1 | Resistor (1/4 W) | 100 Ω (decoupling resistor) |
| C1 | Ceramic capacitor (104) | 0.1 µF |
| C2 | Electrolytic capacitor (16 V) | 100 µF (ESR assumed about 0.3 Ω; it varies several times between types) |
| C3 | Multilayer ceramic capacitor (106) | 10 µF |
| — | Power supply | not used (W1 stands in for the noisy supply) |
| — | Instruments | AD3 Wavegen (W1) and Network (CH1 = W1, CH2 = VCC) |

## Values to check

Calculated. The ESR and ESL (equivalent series inductance, including the leads and the breadboard) of the capacitors are assumed to be 0.3 Ω and 10 nH for the electrolytic and 5 mΩ and 3 nH for the ceramics.

| Combination | Corner (−3 dB) | 120 Hz | 10 kHz | 100 kHz | What it shows |
| --- | --- | --- | --- | --- | --- |
| C1 0.1 µF | 15.9 kHz | 0 dB | −1.5 dB | −16 dB | the corner is high, and the supply ripple (120 Hz) is not reduced even by 1 dB |
| C2 100 µF | 15.9 Hz | −17.6 dB | −49 dB | −50.5 dB | past 1 kHz it stops at the ESR. The floor is 20 log₁₀(0.3 Ω / 100 Ω) ≈ −50.5 dB |
| C2 + C3 | 15 Hz | −18.5 dB | −50 dB | −57 dB | C3, with its small ESR, takes over the high frequencies; −84 dB at 1 MHz |

- **The large electrolytic takes the low frequencies, and the ceramic with its small ESR takes the high frequencies.** The reason for putting the two side by side can be read from how the two lines of Fig. 4 separate
- Adding 0.1 µF to the electrolytic changes almost nothing below 1 MHz (the reactance of 0.1 µF is 16 Ω at 100 kHz, larger than the electrolytic's 0.3 Ω). 0.1 µF takes effect from a few MHz up, outside the range of this board
- A larger R1 lowers the corner, but the IC's current drops the DC (1 V at 10 mA). This combination suits amplifiers drawing a few mA
- Beyond −80 dB the swing is 0.5 V × 10<sup>−84/20</sup> ≈ 30 µV, close to the floor of the AD3's Network (rough guide). The ESL of the ceramic and the inductance of the breadboard also start to matter around here
- The ESR of an electrolytic changes greatly with temperature. It rises when cold, and the floor becomes shallower

## Verification with LTspice

`sim/05-decoupling.cir` runs an AC analysis of Fig. 1. The parameter `k` switches between the four combinations. The ESR and ESL are the assumptions above.

<details><summary>Results table</summary>

| Item | Number in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Corner of C1 | 15.9 kHz | 15.9 kHz (−1.45 dB at 10 kHz) | agrees |
| C2 at 120 Hz | −17.6 dB | −17.6 dB | agrees |
| Floor of C2 (100 kHz) | −50.5 dB | −50.5 dB | agrees |
| C2 + C3 at 100 kHz and 1 MHz | −57 dB, −84 dB | −57.4 dB, −83.7 dB | agrees (ESR and ESL are assumptions) |
| Amplitudes of CH2 and CH3 in Fig. 3 | 0.42 V, 1.7 mV | 0.423 V, 1.70 mV | agrees |

</details>

## Sources

Original work. The instrument names and operations are from Digilent's [Using the Network Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-network-analyzer).
See also: [Decoupling capacitor (Wikipedia)](https://en.wikipedia.org/wiki/Decoupling_capacitor), [Equivalent series resistance (Wikipedia)](https://en.wikipedia.org/wiki/Equivalent_series_resistance)
