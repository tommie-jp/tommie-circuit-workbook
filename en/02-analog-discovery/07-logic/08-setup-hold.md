---
book: analog-discovery
chapter: 7
id: 7-8
title: Measuring setup and hold time
tier: 100
source: 自作 (計器の操作は Digilent の Using the Logic Analyzer)
board: BB
ja: 4205328ec38e6aa98d0de3d93974d7dba8e16300
---

# 7-8 Measuring setup and hold time

A D flip-flop captures D correctly only if D is settled for a time **before** (setup time) and **after**
(hold time) the rising edge of Clock. Feed a CD4013B (a CMOS D flip-flop) with Clock and Data made by
Patterns, and check with Logic how far the change of D must lead the rising edge of Clock to be captured correctly.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/circuit/08-setup-hold.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Clock and Data from Patterns into a CD4013B
parts:
  AD:
    type: device
    at: 3,3.05
    label: Analog Discovery
    pins: [V+, DIO2, DIO0, DIO1, GND]
    turn: mirror
  VCC: vcc 4,2 3.3V
  G1: ground 4,5
  U1: dip14 10,4 CD4013B
  G2: ground 9,4 r90
  G3: ground 9,4.48 r90
  VCC: vcc 11,3 3.3V
  G5: ground 12,5
wires:
  - AD.V+ -| 4,2
  - AD.GND -| 4,5
  - AD.DIO2 -| 7,2.8
  - 7,2.8 |- U1.1
  - AD.DIO0 -| 6,3.05
  - 6,3.05 |- U1.3
  - AD.DIO1 -| 5,3.3
  - 5,3.3 |- U1.5
  - U1.4 -| 9,4
  - U1.6 -| 9,4.48
  - U1.7 -| 9,4.48
  - U1.14 -| 11,3
  - U1.11 -| 12,5
  - U1.10 -| 12,5
  - U1.9 -| 12,5
  - U1.8 -| 12,5
style:
  grid: on
```

</details>

- The CD4013B (`U1`) holds two D flip-flops. Only the first one is used
  (3=CLOCK1, 5=D1, 1=Q1). **14=VDD is 3.3 V** (to match the H level of the DIO pins,
  for the same reason as the CD4017 in 7-2: with VDD at 5 V, an H of 3.3 V does not reach VIH (rough guide 70% of VDD ≈ 3.5 V)).
  7=VSS is GND
- 4=RESET1 and 6=SET1 (the asynchronous inputs of the flip-flop in use) and 8=SET2, 9=D2, 10=RESET2,
  11=CLOCK2 (the inputs of the unused second flip-flop) are all tied to GND, so that no CMOS input
  floats
- Feed the Patterns clock (DIO0) to 3=CLOCK1 and the data (DIO1) to 5=D1, and watch 1=Q1 with
  Logic (DIO2). 2=Q1-bar, 12=Q2-bar and 13=Q2 (all outputs) can be left unconnected

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/breadboard/08-setup-hold.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 The breadboard and the Analog Discovery
board: half
parts:
  U1: dip14 @ e5 CD4013B
  AD:
    type: device
    at: bottom
    label: Analog Discovery
    pins: [DIO2, DIO0, DIO1, V+, GND]
wires:
  - AD.V+ -- +b13 red
  - AD.GND -- -b16 black
  - AD.DIO0 -- j7 yellow
  - AD.DIO1 -- j9 white
  - AD.DIO2 -- j5 gray
  - j8 -- -b8 black
  - j10 -- -b10 black
  - j11 -- -b11 black
  - a5 -- +t5 red
  - a8 -- -t8 black
  - a9 -- -t9 black
  - a10 -- -t10 black
  - a11 -- -t11 black
  - +t20 -- +b20 red
  - -t21 -- -b21 black
```

</details>

- With `dip14 @ e5`, 1=Q1 (f5) to 7=VSS (f11) run left to right along the lower block, and 8=SET2
  (e11) to 14=VDD (e5) come back right to left along the upper block
- Connect DIO0 of Patterns to 3=CLOCK1 (f7), DIO1 to 5=D1 (f9) and DIO2 to 1=Q1 (f5),
  each from a free hole in row j
- 4=RESET1 (f8), 6=SET1 (f10) and 7=VSS (f11) are in the lower block, so they go from row j to -b.
  8=SET2 (e11), 9=D2 (e10), 10=RESET2 (e9) and 11=CLOCK2 (e8) are in the upper block, so they go
  from row a to -t, and columns 20 and 21 bridge the top and bottom rails
- 14=VDD (e5) goes from a5 to +t5. V+ of the AD goes straight into the bottom rail (+b13), so
  do not forget the bridge between the top and bottom rails (`+t20 -- +b20`)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 3.3 V, turn Master Enable on |
| Patterns | DIO0 = Clock (for CLOCK1, 1 kHz). DIO1 = Custom (for D1. Draw a waveform that switches H⇄L once around the rising edge of Clock, at a sample rate of 100 MHz (10 ns steps)) |
| Logic | Enable DIO0–DIO2. Set Rate to 100 MHz (10 ns steps), the same as Patterns, and read the time difference with the cursors. 100 MHz is the default system clock of the AD3; the DIO maximum is 125 MS/s (adjustable from 50 to 125 MHz) |

Patterns and Logic share the same master clock, so the setup time can be set freely in 10 ns steps by
choosing how many samples the Data transition is shifted from the rising edge of Clock.

Drawn with ideal edges, Data switching 100 ns before the rising edge of Clock looks like this.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/scope/08-setup-hold.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Data (CH2) changes 100 ns before Clock (CH1)
time: 50ns/div
trigger: ch1 rising 1.65V
ch1: {wave: = 3.3V * step(t), range: 1V/div, position: 0.5div}
ch2: {wave: = 3.3V * step(t + 100ns), range: 1V/div, position: -3.5div}
cursors: [-100ns, 0]
```

</details>

Both traces are at the same 1 V/div, separated up and down.

## Values to check

The minimum setup time in the CD4013B datasheet (Recommended Operating Conditions) is 40 ns at VDD = 5 V,
20 ns at VDD = 10 V and 15 ns at VDD = 15 V: the lower the voltage, the longer it must be.
**There is no row for 3.3 V, and 3.3 V needs longer than the 40 ns of 5 V**
(from the slope that halves it from 5 V to 10 V, take it as some tens of ns to 100 ns; rough guide).
The minimum hold time is very short, 2–5 ns regardless of voltage (the value in Electrical Characteristics: Dynamic).

| Time Data leads the rising edge of Clock | Behavior of Q1 | What it shows |
| --- | --- | --- |
| 1000 ns | always captures the new value of D | ample margin even at 3.3 V |
| 100 ns | captures it almost always | the upper end of the rough guide for the time needed at 3.3 V. It starts to get risky from here |
| 40 ns (the datasheet minimum at 5 V) | sometimes misses | the boundary at 5 V, but not enough at 3.3 V |
| 10 ns | keeps the old value or becomes unstable (prediction, not the same every time) | a setup violation: Clock arrives before D has settled, and D is not captured correctly |

Shorten the Patterns delay in 10 ns steps and measure the time at which captures start to fail: that gives the
setup time of this particular chip at 3.3 V.

**The hold side needs only 2–5 ns minimum, so it is hard to violate on purpose with the 10 ns steps of Patterns.**
In practice, hold violations matter mainly in fast circuits with long wiring or varying clock delays.
They rarely occur in slow CMOS logic like this.

## Verification with LTspice (not applicable)

The setup time of the CD4013B is read from the datasheet (40 ns at 5 V and so on), and there is no 3.3 V value in the documents at hand, so the text also treats it as a rough guide. It is not simulated in SPICE (no logic IC models are used). The arithmetic: at the 100 MHz of Patterns one sample is 10 ns, and a 100 ns lead is 10 samples.

## Sources

Original work. Instrument names and operation from Digilent's
[Using the Logic Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-logic-analyzer).
The setup and hold time ratings are from the Texas Instruments CD4013B datasheet
(Recommended Operating Conditions / Electrical Characteristics: Dynamic).
