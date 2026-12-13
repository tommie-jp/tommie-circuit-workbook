---
book: analog-discovery
chapter: 7
id: 7-2
title: Driving a counter from the pattern generator
tier: 50
source: 自作 (計器の操作は Digilent の Using the Logic Analyzer)
board: BB
ja: fdc75b373be5bc2d105e8b29cfe675de4fd0ff8d
---

# 7-2 Driving a counter from the pattern generator

**Pattern** (the pattern generator) is an instrument that puts out any logic waveform on the DIO lines.
In 7-1 the 555 oscillation drove the CD4017. Here **Pattern makes the clock directly**, and Logic (the logic analyzer)
captures Q0–Q2 at the same time. With no oscillator circuit, the wiring is simpler.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/circuit/02-pattern-counter.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Pattern makes the clock that drives the 4017
parts:
  U2: dip16 5,4 CD4017 r180
  VCC: vcc 2,3 3.3V
  G4: ground 4,4.12 r90
  G5: ground 4,4.6 r90
  G6: ground 7,3.16 r270
  AD:
    type: device
    at: 11,4.24
    label: Analog Discovery
    pins: [V+, DIO0, DIO3, DIO1, DIO2, GND]
  VCC: vcc 10,2 3.3V
  G7: ground 10,6
wires:
  - 3,1 |- U2.14
  - 3,1 -- 9,1
  - 9,1 |- AD.DIO0
  - U2.13 -| 4,4.12
  - U2.15 -| 4,4.6
  - U2.16 -| 2,3
  - U2.8 -| 7,3.16
  - AD.V+ -| 10,2
  - AD.GND -| 10,6
  - U2.4 -| AD.DIO3
  - U2.3 -| AD.DIO1
  - U2.2 -| AD.DIO2
style:
  grid: on
```

</details>

- 16=VDD, 8=GND. **13=CE and 15=MR are tied to GND** so that it always counts
- DIO0 of Pattern goes to 14=CLK. 3=Q0, 2=Q1 and 4=Q2 are observed on DIO1–DIO3 of Logic
- **VDD (pin 16) is fed from V+ of Supplies set to 3.3 V.** The output High of `DIO` is fixed at 3.3 V (LVCMOS3V3).
  With the CD4017 at 5 V it does not reach VIH (the lowest level read as H, 3.5 V in the datasheet), and the clock can become unstable.
  With VDD also at 3.3 V, VIH of the CD4017 drops (rough guide 70% VDD ≈ 2.3 V) and the clock is read as H reliably

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/breadboard/02-pattern-counter.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 The breadboard and the Analog Discovery
board: half
parts:
  U2: dip16 @ e12 CD4017
  AD:
    type: device
    at: bottom
    label: Analog Discovery
    pins: [V+, GND, DIO0, DIO2, DIO1, DIO3]
wires:
  - AD.V+ -- +b8 red
  - AD.GND -- -b9 black
  - AD.DIO0 -- j10 yellow
  - d10 -- g10 yellow
  - b10 -- b14 yellow
  - AD.DIO1 -- j14 white
  - AD.DIO2 -- j13 gray
  - AD.DIO3 -- j15 purple
  - j19 -- -b19 black
  - a12 -- +t12 red
  - a13 -- -t13 black
  - a15 -- -t15 black
  - +t22 -- +b22 red
  - -t23 -- -b23 black
```

</details>

The column of 16=VDD (e12) goes to the supply through +t. 13=CE and 15=MR (upper block) are tied to GND through -t,
and 8=GND (lower block) goes to -b. The AD sits below the breadboard, V+ and GND go into the bottom rails,
and columns 22 and 23 bridge them to the top rails. 3=Q0, 2=Q1 and 4=Q2 go from the free row (j) of the lower block
to DIO1–DIO3 of Logic. For 14=CLK (upper block), DIO0 of Pattern goes into the free column 10 (j10), crosses the gap
(`g10 -- d10`) and continues by `b10 -- b14` (so that no wire covers the body of the DIP).

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 3.3 V (to match the High of `DIO`), turn on Master Enable |
| Pattern | DIO0 = Clock, 100 Hz, Duty 50% |
| Logic | Enable DIO0–DIO3. Rate well above 100 Hz (about 10 kS/s) |

Pattern and Logic share the same 16 DIO lines. Set them apart: **DIO0 is an output (Pattern),
DIO1–DIO3 are inputs (Logic)**.

With the clock (CH1) and Q0 (CH2) on Scope of the AD, the waveforms seen on Logic can be checked as voltages.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/scope/02-pattern-counter.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Q0 (CH2) is H for 1 of 10 clock (CH1) periods
time: 20ms/div
trigger: ch2 rising 1.65V at -4div
ch1: {wave: square 100Hz 1.65V offset 1.65V, range: 1V/div, position: 0.5div}
ch2: {wave: pulse 10Hz 1.65V offset 1.65V duty 10%, range: 1V/div, position: -3.5div}
cursors: [0, 100ms]
measure: [period, duty]
```

</details>

The two traces use the same 1 V/div and are placed one above the other (overlapped, H and L are hard to tell apart).

## Values to check

Calculated values. The Pattern clock is set to 100 Hz (period 10 ms).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Period of DIO0 (clock) | 10 ms | as set in Pattern |
| Time DIO1 (Q0) is High | once every 10 ms | High for just one clock period |
| Period with which DIO1–DIO3 go High in turn | 100 ms (10 ms × 10) | the 4017 is decimal — one round takes 10 clocks |
| Delay from the clock rising edge to the Q change | a few hundred ns (about 0.3 µs at 5 V in the datasheet, longer at 3.3 V; rough guide). On Logic at 10 kS/s (100 µs steps) it looks like 0 | the 4017 changes in step with the rising edge of CLK |

**It is the same 4017 behavior as 7-1, but the clock is the exact 100 Hz of Pattern rather than the 555 oscillation**,
so the period does not vary and the screen is easy to read.

## Verification with LTspice (not applicable)

An exercise on the behavior of a logic IC. The check is by arithmetic. Clock 100 Hz (period 10 ms), one round of the 4017 is 10 clocks = 100 ms. These agree with the values in the text.

## Sources

Original work. Instrument names and operation follow Digilent's
[Using the Logic Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-logic-analyzer)
(the Pattern Generator section).
