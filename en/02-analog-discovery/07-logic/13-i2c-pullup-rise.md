---
book: analog-discovery
chapter: 7
id: 7-13
title: I2C pull-ups and rise time (with the analog channels)
tier: 200
source: 自作 (計器の操作は WaveForms のヘルプの Protocol の I2C と Scope)
board: BB
ja: 2c8d7c475f7f3384634a1581601c33765271ef50
---

# 7-13 I2C pull-ups and rise time (with the analog channels)

In 7-4, Protocol read an LM75 and we looked only at the sequence of zeros and ones. The I2C lines are open drain: a device pulls them down to L,
but they return to H by **the pull-up resistor R<sub>p</sub> charging the bus capacitance C<sub>b</sub>**. So the rising edge is rounded with
the time constant τ (tau) = R<sub>p</sub> · C<sub>b</sub>. In this exercise Protocol keeps reading while
**Scope (the two analog channels)** watches the same lines; measure the rise time as R<sub>p</sub> is changed, and compare it with the upper limit of the I2C specification.

The I2C specification defines the rise time t<sub>r</sub> as the time from 30 % to 70 % of V<sub>DD</sub>, and allows up to 1000 ns in standard mode (100 kHz)
and 300 ns in fast mode (400 kHz). For first-order charging

- t<sub>r</sub> = τ · ln(0.7 ÷ 0.3) = 0.847 · R<sub>p</sub> · C<sub>b</sub>
- Lower limit of R<sub>p</sub> = (V<sub>DD</sub> − V<sub>OL</sub>) ÷ I<sub>OL</sub> = (3.3 V − 0.4 V) ÷ 3 mA ≈ 0.97 kΩ (a device at L must be able to pull 3 mA down to 0.4 V or less)

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/circuit/13-i2c-pullup-rise.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 SCL and SDA pull-ups Rp, 220 pF as bus capacitance
parts:
  AD:
    type: device
    at: 2,4
    label: Analog Discovery 3
    pins: [V+, DIO0, 2+, DIO1, 1+, GND, 1-, 2-]
    turn: mirror
  U1:
    type: device
    model: LM75
    at: 13,4.25
    label: LM75
    pins: [VS, SDA, SCL, OS, GND, A2, A1, A0]
  R1: resistor 8,1 8,2 4.7k l=$R_\mathrm{pSCL}$
  R2: resistor 6,1 6,2 4.7k l=$R_\mathrm{pSDA}$
  C1: capacitor 11,6 11,7 220p
  C2: capacitor 9,6 9,7 220p
  G1: ground 5,8
  G2: ground 12,6.5
wires:
  - AD.V+ -| 5,1
  - 5,1 -- 6,1
  - 6,1 -- 8,1
  - 8,1 -- 12,1
  - U1.VS -| 12,1
  - AD.DIO0 -- 5.5,3.5
  - 5.5,3.5 -- 5.5,3.75
  - AD.2+ -- 5.5,3.75
  - 5.5,3.75 -- 6,3.75
  - 6,2 -- 6,3.75
  - 6,3.75 -- 9,3.75
  - 9,3.75 -- U1.SDA
  - 9,3.75 -- 9,6
  - AD.DIO1 -- 6.5,4
  - AD.1+ -- 6.5,4.25
  - 6.5,4.25 -- 6.5,4
  - 6.5,4 -- 8,4
  - 8,2 -- 8,4
  - 8,4 -- 11,4
  - 11,4 -- U1.SCL
  - 11,4 -- 11,6
  - AD.GND -| 5,8
  - AD.1- -| 5,8
  - AD.2- -| 5,8
  - 5,8 -- 9,8
  - 9,7 -- 9,8
  - 9,8 -- 11,8
  - 11,7 -- 11,8
  - U1.GND -| 12,6.5
  - U1.A2 -| 12,6.5
  - U1.A1 -| 12,6.5
  - U1.A0 -| 12,6.5
notes:
  - text 6.5,9 small left: "Swap Rp for 1k, 2.2k, 4.7k, 10k (same value on SCL and SDA)"
style:
  grid: on
```

</details>

- The same LM75 as 7-4 (address 0x48), powered at 3.3 V (the same voltage as the H of the DIO pins). One R<sub>p</sub> each on SCL and SDA
- C1 and C2 (220 pF) stand in for the capacitance of a bus with long wiring or many devices. Taking the capacitance of the breadboard, the LM75 and the AD3 inputs
  as 30 pF (assumption), C<sub>b</sub> ≈ 250 pF
- 1+ goes to SCL and 2+ to SDA. Scope watches the same points as the Protocol DIO pins

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/breadboard/13-i2c-pullup-rise.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard (LM75 on a breakout board)
board: half
parts:
  U1: dip8/sop @ e10 LM75
  R2: resistor i6 i3 4.7k
  C2: capacitor j6 -b6 220p
  R1: resistor i15 i19 4.7k
  C1: capacitor j15 -b15 220p
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [V+, GND, 1-, 2-, DIO0, 2+, DIO1, 1+]
wires:
  - AD.V+ -- +b1 red
  - AD.GND -- -b2 black
  - AD.1- -- -b4 black
  - AD.2- -- -b8 black
  - AD.2+ -- j10 green
  - AD.DIO0 -- i10 yellow
  - AD.DIO1 -- j11 white
  - AD.1+ -- i11 blue
  - g10 -- g6 yellow
  - g11 -- g15 white
  - j3 -- +b3 red
  - j19 -- +b19 red
  - a10 -- +t10 red
  - a11 -- -t11 black
  - a12 -- -t12 black
  - a13 -- -t13 black
  - j13 -- -b13 black
  - +t24 -- +b24 red
  - -t25 -- -b25 black
```

</details>

- The LM75 comes only in SO-8, so mount it on a breakout board (`dip8/sop`) and insert it at e10 (same as 7-4: pin 1 SDA at f10, pin 2 SCL at f11, pin 4 GND at f13, pin 8 VS at e10)
- SDA is extended to column 6 by a yellow wire in row g, then to the + rail through R2 (i6 to i3) and to the − rail through C2 (j6). SCL is extended to column 15 by a white wire in row g, with R1 and C1 in the same arrangement
- A0–A2 (top of columns 11–13) go to the top − rail (address 0x48). The top and bottom rails are joined at columns 24 and 25
- Place the AD3 below. DIO0 (yellow) and 2+ (green) go to column 10 of SDA, DIO1 (white) and 1+ (blue) to column 11 of SCL. The pins are in an order in which no wires cross (it differs from the real one)
- When changing R<sub>p</sub>, replace R1 and R2 with the same value

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 3.3 V, turn Master Enable on |
| Protocol | I2C, SDA = DIO0, SCL = DIO1, Frequency 100 kHz. As Master, Read 2 bytes from Address 0x48, and keep reading with Repeat |
| Scope CH1 (1+) | SCL. 1 V/div, 0 V two divisions below the center |
| Scope CH2 (2+) | SDA (switch to Reference when comparing; see below) |
| Scope time base | 1 µs/div. Trigger on the CH1 rising edge at 0.99 V (30 %), with the trigger point one division from the left |
| Measurements | Rise of CH1. Setting High to 70 % and Low to 30 % gives t<sub>r</sub> as I2C defines it directly (the defaults are 90 % and 10 %) |

Protocol uses the resources of Patterns and Logic, but Scope uses separate resources, so they run at the same time. To keep the waveforms for different R<sub>p</sub> on the same screen,
add a **Reference** with Add Channel in Scope, save the current CH1, and then swap the resistors. CH2 in Fig. 3 is drawn in place of this Reference.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/scope/13-i2c-pullup-rise.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 SCL rise, 4.7 kΩ (CH1) vs 1 kΩ (CH2 Reference)
time: 1us/div
trigger: ch1 rising 0.99V at -4div
ch1: {wave: = 3.3V * step(t + 419ns) * (1 - exp(-(t + 419ns) / 1.175us)), range: 1V/div, position: -2div}
ch2: {wave: = 3.3V * step(t + 419ns) * (1 - exp(-(t + 419ns) / 250ns)), range: 1V/div, position: -2div}
cursors: [0, 996ns]
measure: [rise, vmax]
```

</details>

Fig. 3 is an ideal screen made by calculation, not a measurement (C<sub>b</sub> assumed to be 250 pF). X1 is the point where the edge crosses 30 % (0.99 V), X2 where it crosses 70 % (2.31 V), and
ΔX (Δ is delta) = 996 ns is t<sub>r</sub> for R<sub>p</sub> 4.7 kΩ. It sits **right at the edge** of the 1000 ns limit of standard mode. The 1 kΩ trace (CH2) is 212 ns.
Rise is the 10–90 % reading (2.58 µs and 549 ns). That is the value shown if High and Low of Measurements are not changed.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/graph/13-i2c-pullup-rise.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 tr (30–70 %) is proportional to Rp (Cb 250 pF)
x: Pull-up resistance kΩ log 0.2..20
y: Rise time ns log 50..5000
lines:
  Calculated ns: 0.8473 * x * 1000 * 250e-12 * 1e9
notes:
  - mark 1
  - mark 2.2
  - mark 4.7
  - mark 10
  - level 1000ns
  - level 300ns
```

</details>

Fig. 4 is the calculated line t<sub>r</sub> = 0.847 · R<sub>p</sub> · 250 pF. The vertical dashed lines are the four values to swap in, and the horizontal dashed lines are the limits of the specification.
Overlay the four measured points and see whether they lie on a line of slope 1 (proportional to R<sub>p</sub>). From them C<sub>b</sub> can be worked back (C<sub>b</sub> = t<sub>r</sub> ÷ (0.847 · R<sub>p</sub>)).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Temperature sensor | LM75 (SO-8 on a DIP breakout board, used at 3.3 V) |
| R1, R2 | Resistor (1/4 W), pull-up R<sub>p</sub> | two each of 1 kΩ, 2.2 kΩ, 4.7 kΩ, 10 kΩ (swapped in) |
| C1, C2 | Ceramic capacitor | 220 pF (221) × 2 |
| — | Power supply, instrument | Analog Discovery 3 (Supplies 3.3 V, Protocol, Scope) |

With 1 kΩ, the current through R<sub>p</sub> while the line is L is 3.3 V ÷ 1 kΩ = 3.3 mA, slightly more than the 3 mA (at 0.4 V) the I2C specification requires a device to sink.
Check with Scope that the L voltage does not rise above 0.4 V (if it does, 1 kΩ is too small). The resistor dissipates 11 mW, well within 1/4 W.

## Values to check

| Measure | Expected value (calculated with C<sub>b</sub> 250 pF) | What it shows |
| --- | --- | --- |
| t<sub>r</sub> (30–70 %) with R<sub>p</sub> 10 kΩ | about 2.1 µs | exceeds the 1000 ns limit of standard mode. Outside the specification even if Protocol can read |
| R<sub>p</sub> 4.7 kΩ | about 1.0 µs | at the edge of standard mode. The 4.7 kΩ of 7-4 was enough because the wiring had little capacitance |
| R<sub>p</sub> 2.2 kΩ | about 470 ns | ample margin for standard mode, not enough for fast mode (300 ns) |
| R<sub>p</sub> 1 kΩ | about 210 ns | fits fast mode too, but right at the 0.97 kΩ lower limit |
| Slope of the four points | proportional to R<sub>p</sub> (the line of Fig. 4) | the rise is set by RC charging |
| Falling edge | a few tens of ns or less for any R<sub>p</sub> (rough guide) | fast, because a device actively pulls the line to L |
| Voltage at L | below 0.4 V | whether R<sub>p</sub> is too small |
| t<sub>r</sub> with C1 and C2 removed (4.7 kΩ) | about 120 ns (calculated with C<sub>b</sub> taken as 30 pF) | measuring with them removed gives the real value of the assumed 30 pF |

According to the help, the I2C master of Protocol waits for SCL to actually rise to H (it supports clock stretching).
With a larger R<sub>p</sub>, the SCL period read on Scope may grow slightly beyond 10 µs (rough guide; the threshold it waits for is not documented).

## Verification with LTspice

`sim/13-i2c-pullup-rise.cir` solves the charging of R<sub>p</sub> and C<sub>b</sub> 250 pF with the open drain as an ideal switch (20 Ω on, assumed),
steps R<sub>p</sub> through 1k, 2.2k, 4.7k and 10k, and reads the time from 0.99 V to 2.31 V. The 30 pF in C<sub>b</sub> is an assumption, not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| t<sub>r</sub> (1 kΩ) | about 210 ns (Fig. 4 212 ns) | 212 ns | agrees |
| t<sub>r</sub> (2.2 kΩ) | about 470 ns (Fig. 4 466 ns) | 467 ns | agrees |
| t<sub>r</sub> (4.7 kΩ) | about 1.0 µs (Fig. 3 996 ns) | 996 ns | agrees |
| t<sub>r</sub> (10 kΩ) | about 2.1 µs (Fig. 4 2120 ns) | 2123 ns | agrees |
| 10–90 % (1 kΩ, 10 kΩ) | 549 ns, — (Rise in Fig. 3) | 550 ns, 5.50 µs | agrees (4.7 kΩ is 2.2 · τ = 2.58 µs) |

</details>

## Sources

Original work. Instrument names and operation from the WaveForms help (I2C of Protocol, Reference and Measurements of Scope) and Digilent's
[Using the Protocol Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-protocol-analyzer).
The rise time equation (0.8473 · R<sub>p</sub> · C<sub>b</sub>) and limits (1000 ns, 300 ns) are from Texas Instruments'
[I2C Bus Pullup Resistor Calculation (SLVA689)](https://www.ti.com/lit/an/slva689/slva689.pdf).

See also: [I2C (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/I2C)
