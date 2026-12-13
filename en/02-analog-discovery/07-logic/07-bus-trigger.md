---
book: analog-discovery
chapter: 7
id: 7-7
title: Triggering on a bus value
tier: 100
source: 自作 (計器の操作は Digilent の Using the Logic Analyzer)
board: BB
ja: 2a4e0677d3eccbd7509bc6ae3e4e21d1fd33a785
---

# 7-7 Triggering on a bus value

The Trigger of Logic has three modes: Simple (a condition on each channel separately, H, L, rising or falling),
Pulse and Protocol. The "rising edge of DIO0" used in 7-1 is a one-line trigger in Simple. **In Protocol mode you can
make a Bus from several DIO lines and trigger at the moment the Bus takes a given value.** Here, with the same
Pattern + CD4017 circuit as 7-2, the trigger is on the **value** of a Bus made of DIO1–DIO3 (Q0–Q2), which pinpoints
"which Q the 4017 is putting out now".

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/circuit/07-bus-trigger.svg)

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

The circuit is the same as 7-2 (**16=VDD, 8=GND, 13=CE and 15=MR tied to GND so that it always
counts**. DIO0 of Pattern goes to 14=CLK, and 3=Q0, 2=Q1 and 4=Q2 are observed on DIO1–DIO3).
**VDD is fed from V+ of Supplies set to 3.3 V** (for the same reason as 7-2 —
the H of DIO is fixed at 3.3 V, and at 5 V it does not reach VIH).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/breadboard/07-bus-trigger.svg)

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

The wiring is also the same as 7-2 (16=VDD (e12) goes to the supply through +t. 13=CE and 15=MR (upper block) are
tied to GND through -t, and 8=GND (lower block) goes to -b. 3=Q0, 2=Q1 and 4=Q2 go from the free row of the lower block
to DIO1–DIO3. DIO0 of Pattern reaches 14=CLK (upper block) through `g10 -- d10` and `b10 -- b14`).

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 3.3 V, turn on Master Enable |
| Pattern | DIO0 = Clock, 100 Hz, Duty 50% (the same as 7-2) |
| Logic | Select DIO1–DIO3 and make Bus1 (3 bit). **Make DIO1 the least significant bit (the convention of this book. DIO1=Q0=bit0, DIO2=Q1=bit1, DIO3=Q2=bit2)**. Set the Trigger mode to Protocol/Bus and the condition to Bus1 = `2` (`010` in binary, only Q1 H) |

Drawn as voltages, Q0 (DIO1) and Q1 (DIO2) at the moment of the trigger on Bus1 = `2` look as follows.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/scope/07-bus-trigger.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Q1 (CH2) rises as Q0 (CH1) falls, H for 10 ms
time: 5ms/div
trigger: ch2 rising 1.65V
ch1: {wave: pulse 10Hz 1.65V offset 1.65V duty 10% phase 36deg, range: 1V/div, position: 0.3div}
ch2: {wave: pulse 10Hz 1.65V offset 1.65V duty 10%, range: 1V/div, position: -3.5div}
cursors: [0, 10ms]
```

</details>

The two traces use the same 1 V/div and are placed one above the other (overlapped, H and L are hard to tell apart).

## Values to check

Calculated values. The Pattern clock is 100 Hz (the same as 7-2).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Interval between triggers on Bus1 becoming `2` (only Q1 H) | once every 100 ms | the 4017 is decimal — Q1 rises only once per round (10 clocks = 100 ms) |
| Waveform at the moment of the trigger | Q1 (DIO2) rises right after Q0 (DIO1) falls | it catches the moment the value of Bus1 changes from `1` to `2` |
| From the trigger point until Bus1 next becomes `4` (only Q2 H) | 10 ms later | it moves to the next Q every clock (10 ms) |

**With a trigger on an edge only, as in 7-1 and 7-2, the only way to tell which of the 10 Qs it stopped on is to count
the waveforms. A trigger on the Bus value calls up "the moment Q1 rises" in one shot.** This is the same idea as
catching "the moment a given address appears" on a bigger bus (for example the address bus of a microcontroller) —
it is used a lot when debugging complex circuits.

## Verification with LTspice (not applicable)

Checked by arithmetic on the behavior of the 4017. It moves to the next Q every 10 ms clock, Q1 (Bus = 2) rises once every 10 clocks = 100 ms, and from Q1 to Q2 is 10 ms. These agree with the values in the text.

## Sources

Original work. Instrument names and operation follow Digilent's
[Using the Logic Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-logic-analyzer).
The Bus trigger is based on the WaveForms reference manual (the Logic Analyzer chapter).
