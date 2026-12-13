---
book: analog-discovery
chapter: 9
id: 9-12
title: PSRR
tier: 200
source: 自作 (計器の操作は Digilent の Using the Network Analyzer)
board: BB
ja: 5c12093e0b03ce962a9719eea2ae60dd98fdc7cf
---

# 9-12 PSRR

When the supply of an op amp wobbles, part of it turns into an input error voltage and appears at the output. How
well it rejects the wobble is called the **PSRR** (power supply rejection ratio), expressed as the ratio of the supply
wobble ΔV<sub>S</sub> to the input-referred error ΔV<sub>os</sub> (Δ is delta).

PSRR = 20 log<sub>10</sub>(ΔV<sub>S</sub> / ΔV<sub>os</sub>) [dB]

ΔV<sub>os</sub> is multiplied by the noise gain of the amplifier (1 + Rf / Rg for a non-inverting one) on its way to
the output. With a PSRR of 80 dB only 1/10,000 of the supply wobble turns into input, but in a circuit with a gain of
101, 1/100 appears at the output.

How to measure: **power the V+ pin of the op amp from W1 of the AD3, and put a small sine wave on 4.4 V DC on W1**.
The LM358 draws only 0.7 mA for both amplifiers (typical value in the datasheet, 1.2 mA maximum), which W1 can supply.
Reading the ratio of the supply wobble (CH1) to the output wobble (CH2) with Network gives the PSRR for each frequency.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/circuit/12-psrr.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Wobble LM358 V+ with W1, measure what leaks out
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [W1, 1+, 2+, V+, 1-, 2-, GND]
  U1: dip8 12,7 LM358
  R1: resistor 6,5 6,7.4 33k
  R2: resistor 6,7.4 6,9.5 22k
  Cb: capacitor 7.75,7.4 7.75,9.5 10u
  Rf: resistor 9.6,4.5 9.6,7 100k
  Rg: resistor 9.6,8 9.6,9.5 1k
  Cg: capacitor 9.6,9.5 9.6,11 10u
wires:
  - AD.W1 -| 14.5,6.6
  - 14.5,6.6 -- 14,6.6
  - AD.1+ -| 14,6.6
  - 14,6.6 -- U1.V+
  - AD.2+ -| 9.6,4.5
  - U1.OUT1 -| 10.8,4.5
  - 10.8,4.5 -- 9.6,4.5
  - 9.6,7 -- U1.IN1-
  - 9.6,7 -- 9.6,8
  - AD.1- -| 5,5
  - AD.V+ -| 6,5
  - 5,5 -- 6,5
  - 6,7.4 -- 7.75,7.4
  - 7.75,7.4 -- U1.IN1+
  - U1.OUT2 -- U1.IN2-
  - U1.IN2+ -| 14,11
  - U1.V- -| 10.85,11
  - AD.2- -| 3,11
  - AD.GND -| 3,11
  - 6,9.5 -- 6,11
  - 7.75,9.5 -- 7.75,11
  - 3,11 -- 6,11
  - 6,11 -- 7.75,11
  - 7.75,11 -- 9.6,11
  - 9.6,11 -- 10.85,11
  - 10.85,11 -- 14,11
style:
  pitch: 1.2
```

</details>

- 8=V+ of U1 (LM358) connects only to W1. **Leave off the bypass capacitor usually put on V+** (it would absorb the
  wobble of W1; 0.1 µF (microfarad) is 160 Ω (ohms) at 10 kHz, a heavy load for W1)
- The non-inverting input (+) is at 2.0 V from V+ of the AD3 (the 5 V of Supplies) through R1 and R2 (33 kΩ and
  22 kΩ). Cb (10 µF) removes the wobble. If the bias came from W1, the wobble would enter directly through the +
  input, and you would measure the ratio of the divider instead of the PSRR
- AC gain 1 + Rf / Rg = 101, DC gain 1 through Cg (2.0 V DC at the output)
- CH1 is differential, with 1+ on 8=V+ and 1− on V+ of the AD3 (5 V). Its DC is −0.6 V, so only the wobble can be
  viewed at a fine scale. CH2 is on the output (1=OUT1) and GND
- The unused second amplifier is made a follower as in 9-2, with 5=IN2+ to GND

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/breadboard/12-psrr.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD (bottom + rail is the W1 supply)
board: half
parts:
  U1: dip8 @ e12 r180 LM358
  R1: resistor c3 c8 33k
  R2: resistor d8 d12 22k
  Cb: capacitor/electrolytic a8(+) -t8(-) 10uF v=16V
  Rf: resistor h17 h20 100k
  Rg: resistor i20 i24 1k
  Cg: capacitor/electrolytic g24(+) g27(-) 10uF v=16V
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, 1-, 2+, 2-, 1+, W1]
wires:
  - AD.V+ -- +t2 red
  - AD.GND -- -t4 black
  - AD.1- -- +t10 white
  - AD.2- -- -t19 black
  - AD.2+ -- a17 gray
  - AD.W1 -- +b29 yellow
  - AD.1+ -- +b28 orange
  - j15 -- +b15 red
  - a3 -- +t3 red
  - b8 -- b13 green
  - a12 -- -t12 black
  - b15 -- b17 gray
  - c14 -- c20 blue
  - e17 -- f17 gray
  - e20 -- f20 blue
  - j12 -- -b12 black
  - g13 -- g14 blue
  - j27 -- -b27 black
  - -t1 -- -b1 black
```

</details>

- The placement of U1 and the feedback parts (Rf, Rg, Cg) are the same as 9-2. 8=V+ (f15) goes to **the bottom +
  rail** through `j15 -- +b15`. Only W1 (yellow) feeds the bottom + rail, which is not connected to V+ of the AD3 (do
  not join the top and bottom + rails)
- 1+ (orange) also goes into the bottom + rail. 1− (white) is on the top + rail (V+ of the AD3)
- Bias of the non-inverting input: R1 (c3 to c8), R2 (d8 to d12) and Cb (from a8 to the top − rail) sit in the upper
  block on the left, and a green wire (`b8 -- b13`) takes column 8 to 3=IN1+
- The top and bottom − rails are joined at column 1

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V (used only for the bias), turn on Master Enable |
| Wavegen (W1 powers U1) | Sine, 1 kHz, Offset 4.4 V, Amplitude 0.4 V (4.0–4.8 V). **Start W1 first**, then turn on Supplies (so that the + input is never above the supply) |
| Scope | CH1 200 mV/div, CH2 2 mV/div with Offset −2.0 V (cancels the 2.0 V DC of the output), 200 µs/div, average 16 times (rough guide) |
| Network | Sweep 100 Hz–100 kHz, amplitude 0.4 V, Offset 4.4 V, Reference = CH1, DUT = CH2, plenty of averaging (the output wobble is a few mV) |

Put the Offset on W1 in Network as well (the Offset in the Wavegen field of Network; without it, the supply of U1
swings around 0 V).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/scope/12-psrr.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 0.8 Vpp supply wobble leaks 8 mVpp (80 dB, calc.)
time: 200us/div
trigger: ch1 rising -0.6V
ch1: {wave: sine 1kHz 0.4V offset -0.6V, range: 200mV/div, position: 4.5div}
ch2: {wave: sine 1kHz 4.04mV, range: 2mV/div, position: -1.5div}
measure: [vpp, freq]
```

</details>

Fig. 3 shows calculated values with a PSRR of 80 dB (1 kHz). Output wobble = 0.4 V × 101 / 10,000 = 4.04 mV. The
scales of CH1 and CH2 differ by a factor of 100 (because the wobbles differ by a factor of 100). Read the ratio of
Vpp, not of the heights. The phase is not drawn (measure it on the real part).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Op amp | LM358 (the second amplifier is a follower) |
| R1, R2 | Resistor (1/4 W) | 33 kΩ, 22 kΩ (puts the + input at 2.0 V) |
| Cb | Electrolytic capacitor | 10 µF (removes the wobble from the + input) |
| Rf, Rg | Resistor (1/4 W) | 100 kΩ, 1 kΩ (AC gain 101) |
| Cg | Electrolytic capacitor | 10 µF (makes the DC gain 1) |
| — | Power supply | U1 from W1 (4.4 V ± 0.4 V, above the 3 V minimum operating voltage of U1), the bias from V+ of the AD3 (5 V) |

## Values to check

The datasheet of the LM358 gives a DC PSRR of 100 dB typical and 65 dB minimum (V<sub>S</sub> = 5–30 V). A graph
against frequency appears in the same datasheet only for the LM358B, where the positive supply side (PSRR+) is flat at
about 80 dB up to 10 kHz (read from the graph for V<sub>S</sub> = 36 V; rough guide). Here the calculation uses two
values, 80 dB and 100 dB.

| Item | PSRR 80 dB | PSRR 100 dB | What it shows |
| --- | --- | --- | --- |
| Output wobble at 1 kHz (amplitude) | 4.04 mV | 0.40 mV | only with the gain of 101 does it reach mV |
| Network reading (CH2 / CH1, 1 kHz) | −40.0 dB | −60.0 dB | the PSRR is minus (reading + 20 log<sub>10</sub>101 (= 40.1 dB)) |
| Reading at 10 kHz | −42.9 dB | −62.9 dB | what falls is not the PSRR but the noise gain (with a 1 MHz GBW it falls from 9.9 kHz) |

**PSRR = 20 log<sub>10</sub>(noise gain) − reading.** The noise gain falls with frequency
(101 / √(1 + (f / 9.9 kHz)<sup>2</sup>)), so at higher frequencies include it in the calculation. In a part with
100 dB, the output wobble at 1 kHz is 0.4 mV, about the same as the noise of the LM358 (40 nV/√Hz × 101, about
0.5 mV<sub>rms</sub> over a 10 kHz width). Increase the averaging of Network to read it.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/graph/12-psrr.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Network reading (CH2/CH1), PSRR from the flat part
x: Frequency Hz log 100..100k
y: Reading dB -90..-30
lines:
  PSRR 80 dB dB: 20*log10(101/sqrt(1+(x/9.9k)^2)) - 80
  PSRR 100 dB dB: 20*log10(101/sqrt(1+(x/9.9k)^2)) - 100
notes:
  - mark 1k
  - mark 9.9k
```

</details>

- Get the PSRR from the reading on the flat part (around 1 kHz). −40 dB means 80 dB, −60 dB means 100 dB
- The fall above 10 kHz comes from the bandwidth of the noise gain. To measure the PSRR at high frequencies with this
  circuit, lower the gain to widen the bandwidth
- The sense that 1/100 of the supply wobble appears at the output is the very reason for the usual bypass capacitor on
  V+

## Verification with LTspice

`sim/12-psrr.cir` solves Fig. 1 in AC. The op amp is the same one-pole general model as 9-2, and the PSRR is put in
as "an error voltage of 1e-4 × V<sub>S</sub> (80 dB) added to the + input". **The PSRR value is an assumption (a rough
guide from the datasheet graph); LTspice only checks the reasoning of the calculation (that it appears at the output
multiplied by the noise gain)**. It is not a measured value.

<details><summary>Results table</summary>

| Item | Value in the text (80 dB) | LTspice | Verdict |
| --- | --- | --- | --- |
| Output wobble at 100 Hz, 1 kHz | 4.04 mV | 3.99, 4.02 mV | Agrees (slightly low at 100 Hz because of Cg) |
| Output wobble at 10 kHz | 2.87 mV (−42.9 dB) | 2.84 mV | Agrees |
| Output wobble at 100 kHz | 0.40 mV | 0.40 mV | Agrees |

</details>

## Sources

Original work. Instrument names and operation follow Digilent's
[Using the Network Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-network-analyzer).
The PSRR, supply current and noise values are from TI's [LM358 datasheet](https://www.ti.com/lit/ds/symlink/lm358.pdf) (the electrical characteristics table of the LM358 and the CMRR and PSRR vs Frequency graph of the LM358B).
Reference: [Power supply rejection ratio (Wikipedia)](https://en.wikipedia.org/wiki/Power_supply_rejection_ratio)
