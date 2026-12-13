---
book: analog-discovery
chapter: 2
id: 2-26
title: Time difference between two channels — gate propagation delay
tier: 200
source: 自作
board: BB
ja: 01c6527dd80e400e5803c5ae56b4249998ab6b77
---

# 2-26 Time difference between two channels — gate propagation delay

A logic gate takes a little time from a change of its input to the change of its output. This is the **propagation
delay** t<sub>pd</sub>: for the 74HC04 (six inverters in a package) it is typically 9 ns at 4.5 V (datasheet, 50 pF load).
One sample of the AD3 Scope is 8 ns, so measuring a single stage is hard. So **six stages are connected in series, five
stages' worth is measured at once as the time difference between two channels, and the result is divided by 5**.

To read the time difference between two channels correctly, the two waveforms need **the same shape**. Here CH1 is the
output of the first stage and CH2 the output of the sixth. Both are 74HC04 outputs, so their rising and falling speeds are
the same, and through paths of the same bandwidth they are rounded by the same amount. If you compare W1 (the input) with
an output, the slow edge of W1 and the fast edge of the output are rounded into different shapes, and the time difference shifts.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/26-gate-propagation-delay.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Six 74HC04 inverters in series (CH1 1st, CH2 6th)
parts:
  W1: square 2,3 2,5 2.5 l=$\mathrm{W1}$
  G1: ground 2,5
  U1A: not 4,3 74HC04
  U1B: not 6.5,3 74HC04
  U1C: not 9,3 74HC04
  U1D: not 11.5,3 74HC04
  U1E: not 14,3 74HC04
  U1F: not 16.5,3 74HC04
  M1: voltmeter 5.25,4 5.25,6 l=$\mathrm{CH1}$
  G2: ground 5.25,6
  M2: voltmeter 18.5,4 18.5,6 l=$\mathrm{CH2}$
  G3: ground 18.5,6
wires:
  - 2,3 -- U1A.in
  - U1A.out -- 5.25,3 -- U1B.in
  - 5.25,3 -- 5.25,4
  - U1B.out -- U1C.in
  - U1C.out -- U1D.in
  - U1D.out -- U1E.in
  - U1E.out -- U1F.in
  - U1F.out -| 18.5,4
```

</details>

- W1 is a 1 MHz square wave from 0 to 5 V (the 2.5 V in the figure is the amplitude, and the offset is also 2.5 V). It goes to 1A of the 74HC04
- The six stages are connected in order, 1Y → 2A → … → 6Y. CH1 is 1Y (output of the first stage) and CH2 is 6Y (output of
  the sixth stage). 1Y is the input inverted, and 6Y, inverted six times, has the same direction as the input, so **the falling edge of CH1 pairs with the rising edge of CH2**
- The power supply of the 74HC04 (pin 14 VCC = V+ 5 V of the Supplies, pin 7 GND) is not drawn. All six gates are used, so there is no floating input

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/breadboard/26-gate-propagation-delay.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 With AD3 (six 74HC04 stages in a chain)
board: half
parts:
  U1: dip14 @ e10 74HC04
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [GND, V+, 2+, W1, 1+, 1-, 2-]
wires:
  - AD.GND -- -b5 black
  - AD.V+ -- +b6 red
  - +b2 -- +t2 red
  - a10 -- +t10 red
  - j16 -- -b16 black
  - g11 -- g12 white
  - g13 -- g14 white
  - h15 -- h18 white
  - g18 -- d18 white
  - c18 -- c15 white
  - b16 -- b13 white
  - c14 -- c11 white
  - d12 -- d8 blue
  - e8 -- f8 blue
  - AD.2+ -- j8 blue
  - AD.W1 -- j10 yellow
  - AD.1+ -- j11 orange
  - AD.1- -- -b20 black
  - AD.2- -- -b22 black
```

</details>

U1 (74HC04) occupies columns 10 to 16. Pin 1 (1A) is f10 at the lower left. The lower block has 1A, 1Y, 2A, 2Y, 3A, 3Y
and GND, and the upper block has, from the right, 4Y, 4A, 5Y, 5A, 6Y, 6A and VCC.

- 1Y→2A (g11–g12) and 2Y→3A (g13–g14) are neighbors joined by white wires in the lower block
- 3Y→4A are the lower and upper halves of the same column 15, but the wire goes round to the right so as not to cross over the IC: h15→h18, across the gap at column 18 (g18–d18), c18→c15
- 4Y→5A (b16–b13) and 5Y→6A (c14–c11) are white wires in the upper block
- 6Y (column 12) goes by the blue wire d12→d8, across the gap at column 8 (e8–f8), and from j8 to CH2 (2+)
- W1 is on j10 (1A) and CH1 (1+) on j11 (1Y). V+ goes from the bottom + rail to the top + rail at column 2, and from a10 to VCC

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, Master Enable |
| Wavegen (W1) | Square wave, 1 MHz, amplitude 2.5 V, offset 2.5 V (0 to 5 V) |
| Scope | CH1 and CH2 both DC, 1 V/div, Time 20 ns/div, Trigger falling edge of CH1 at 2.5 V, fastest sampling |
| Averaging | Average 16 to 64 times (2-14). Keeps the position of the 50 % points from wandering |
| How to read | Put vertical cursors on the 50 % (2.5 V) points of CH1 and CH2 and read ΔX (delta X). If the Measurements of WaveForms have an item for the delay between two channels, that works too (rough guide; the name differs between versions) |
| Calibration | **First plug CH1 and CH2 into the same point (1Y) and read ΔX** (the offset between channels, skew). Subtract this value from the real ΔX |

Fig. 3 draws it with 8 ns per stage, through the path of the supplied wires (9 MHz, first order with τ (tau) = 17.7 ns).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/26-gate-propagation-delay.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CH1 fall to CH2 rise, about 40 ns (5 stages)
time: 20ns/div
trigger: ch1 falling 2.5V at -3div
ch1: {wave: square 1MHz 2.5V offset 2.5V | delay 8ns | invert | offset 5V | rc 17.7ns, range: 1V/div, position: -3div}
ch2: {wave: square 1MHz 2.5V offset 2.5V | delay 48ns | rc 17.7ns, range: 1V/div, position: -3div}
cursors: [0, 40ns]
measure: [vmax, vmin]
```

</details>

Both traces are rounded by the same 17.7 ns, so the difference between the 50 % points stays at exactly five stages (40 ns).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Inverter × 6 | 74HC04 (DIP14) |
| — | Power supply | V+ of the Analog Discovery 3 (5 V) |

## Values to check

Calculated values. The datasheet t<sub>pd</sub> is typically 9 ns and at most 19 ns at V<sub>CC</sub> = 4.5 V with a 50 pF
load (25 °C), and typically 8 ns at 6 V. The load here is the input of the next stage (typically 3 pF) plus a few pF of
the breadboard, much lighter than 50 pF, and the supply is 5 V, so each stage should come out somewhat shorter than typical (5 to 9 ns as a rough guide).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| ΔX of CH1 and CH2 plugged into the same point (skew) | close to 0 ns (within a few ns as a rough guide) | if the two channels' paths are the same, no difference appears. Subtract whatever appears from the real measurement |
| CH1 falling 50 % → CH2 rising 50 % | 25 to 45 ns (40 ns in Fig. 3) | the delay of five stages, 2 to 6 |
| t<sub>pd</sub> per stage = ΔX ÷ 5 | 5 to 9 ns (8 ns in Fig. 3) | shorter than the datasheet typical 9 ns (50 pF) because of the lighter load |
| rough upper limit per stage | not above 19 ns (max., 50 pF) × 5 = 95 ns | if above, suspect the wiring capacitance or the supply voltage |
| with V+ lowered to 3.3 V | each stage gets longer (between typically 45 ns at 2 V and 9 ns at 4.5 V) | the delay of CMOS changes a lot with the supply voltage |
| pair of CH1 rising and CH2 falling | may differ a little from the pair above | t<sub>PLH</sub> and t<sub>PHL</sub> are not necessarily the same (the datasheet takes the larger as t<sub>pd</sub>) |

**Measuring five stages at once gets past the wall of 8 ns per sample**. 40 ns is about five samples wide, and with
averaging it can be read to about 1 ns (rough guide). If the channel paths differ (a BNC adapter on one only, a long wire
on one only), the difference in bandwidth turns straight into a time difference. As the LTspice table below shows, a pair
of 9 MHz and 30 MHz comes out 8 ns off.

## Verification with LTspice

There is no model of the 74HC04, so the delay itself was checked by arithmetic (5 stages × 8 ns = 40 ns,
40 ns ÷ 5 = 8 ns). `sim/26-gate-delay-scope.cir` replaces 1Y and 6Y with ideal pulses 40 ns apart (8 ns edges, the
datasheet typical t<sub>t</sub>), makes the input paths of CH1 and CH2 first-order low-passes, and reads the difference of
the 50 % points (the path model is assumed).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| true delay (5 stages) | 40 ns | 40.0 ns | Agrees |
| difference read with both channels at 9 MHz (τ = 17.7 ns) | 40 ns (kept if matched) | 40.0 ns | Agrees |
| difference read with only CH2 at 30 MHz (τ = 5.3 ns) | comes out about 8 ns shorter | 31.7 ns (−8.3 ns) | Agrees |

</details>

## Sources

Original work. The values of t<sub>pd</sub> and t<sub>t</sub> are from the Switching Characteristics of the [SN74HC04 datasheet (Texas Instruments, SCLS078H)](https://www.ti.com/lit/ds/symlink/sn74hc04.pdf).

See also: [Propagation delay (Wikipedia)](https://en.wikipedia.org/wiki/Propagation_delay)
