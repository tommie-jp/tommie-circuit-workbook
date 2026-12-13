---
book: analog-discovery
chapter: 7
id: 7-15
title: Logic thresholds (3.3 V / 5 V) and the verdict
tier: 200
source: 自作 (計器の操作は WaveForms のヘルプの Wavegen・Scope・Logic)
board: BB
ja: af9dea22429c30548c69a20a42dd52d8eb9b5c43
---

# 7-15 Logic thresholds (3.3 V / 5 V) and the verdict

A digital input reads 1 when the voltage is above the **threshold** and 0 when it is below. The threshold differs with the type of IC and the supply voltage,
which is how a 3.3 V IC output fed into a 5 V IC can "happen to work". In this exercise a slow 0–5 V triangle wave from Wavegen goes into both
**a 74HC04 running at 5 V** and **DIO0 of the AD3 (Logic)**, and Scope and Logic read the voltage at which each one switches its verdict.
The values read are set beside the guaranteed values in the datasheet (V<sub>IH</sub>, V<sub>IL</sub>) to judge whether a connection is allowed.

- V<sub>IH</sub>: the input voltage above which the input always reads 1 (guaranteed lower limit). V<sub>IL</sub>: the voltage below which it always reads 0 (guaranteed upper limit)
- The voltage at which a real part switches (the threshold) is somewhere between V<sub>IL</sub> and V<sub>IH</sub>. Do not feed a voltage into that "in-between" zone, which is outside the guarantee

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/circuit/15-logic-threshold.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 A 0-5 V triangle into the 74HC04 (5 V) and AD3 DIO0
parts:
  AD:
    type: device
    at: 2,4
    label: Analog Discovery 3
    pins: [V+, W1, 1+, 2+, DIO1, DIO0, GND, 1-, 2-]
    turn: mirror
  VCC: vcc 5.5,1.5 5V
  C1: capacitor 7,1.5 7,2.5 100n
  G2: ground 7,2.5
  U1A: not 9.5,3.25 74HC04
  R1: resistor 8,4.5 8,5.5 1k
  G1: ground 5.5,7
wires:
  - AD.V+ -| 5.5,1.5
  - 5.5,1.5 -- 7,1.5
  - AD.W1 -- 6,3.25
  - AD.1+ -- 6,3.5
  - 6,3.5 -- 6,3.25
  - 6,3.25 -- 8,3.25
  - 8,3.25 -- U1A.in
  - 8,3.25 -- 8,4.5
  - AD.DIO0 -- 6.5,4.25
  - 6.5,4.25 -- 6.5,6
  - 6.5,6 -- 8,6
  - 8,6 -- 8,5.5
  - U1A.out -- 11.5,3.25
  - 11.5,3.25 -- 11.5,3.75
  - AD.2+ -- 11.5,3.75
  - AD.DIO1 -- 11.5,4
  - 11.5,4 -- 11.5,3.75
  - AD.GND -| 5.5,7
  - AD.1- -| 5.5,7
  - AD.2- -| 5.5,7
notes:
  - text 7,8 small left: "U1 is a 74HC04 (pin 14 +5V, pin 7 GND)"
  - text 7,8.5 small left: "Unused inputs 3, 5, 9, 11, 13 to GND"
style:
  grid: on
```

</details>

- Wavegen W1 goes to pin 1 (1A) of the 74HC04 and to Scope 1+. From the same point, R1 (1 kΩ (ohm)) leads to DIO0.
  R1 limits the current into DIO0 if W1 is set by mistake to swing the full ±5 V range
- The 74HC04 output (pin 2) goes to Scope 2+ and to DIO1. A 5 V H enters DIO1, but the DIO of the AD3 tolerates up to 5 V (7-9)
- The 74HC04 runs at 5 V from Supplies V+. C1 (0.1 µF (microfarad)) decouples the supply. Unused inputs are tied to GND (left floating, they sit at an in-between voltage and current flows)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/breadboard/15-logic-threshold.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (U1 is a 74HC04 at 5 V)
board: half
parts:
  U1: dip14 @ e10 74HC04
  C1: capacitor c8 -t8 100n
  R1: resistor h10 h6 1k
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [GND, 1-, 2-, DIO0, 1+, W1, DIO1, 2+, V+]
wires:
  - AD.GND -- -b2 black
  - AD.1- -- -b3 black
  - AD.2- -- -b4 black
  - AD.DIO0 -- j6 yellow
  - AD.W1 -- j10 orange
  - AD.1+ -- i10 blue
  - AD.DIO1 -- j11 white
  - AD.2+ -- i11 green
  - AD.V+ -- +b22 red
  - a10 -- +t10 red
  - d8 -- d10 red
  - a11 -- -t11 black
  - a13 -- -t13 black
  - a15 -- -t15 black
  - j12 -- -b12 black
  - j14 -- -b14 black
  - j16 -- -b16 black
  - +t27 -- +b27 red
  - -t28 -- -b28 black
```

</details>

- U1 (74HC04) spans columns 10–16 with pin 1 at the lower left (f10). Pin 14 (top of column 10) goes to the + rail and pin 7 (bottom of column 16) to the − rail.
  The unused inputs 6A, 5A, 4A (top of columns 11, 13, 15) and 2A, 3A (bottom of columns 12, 14) go to the − rail. C1 runs from column 8 to the − rail, and a red wire in row d takes it to the VCC column
- At the input, column 10 (bottom), plug in W1 (orange), 1+ (blue) and R1 (h10–h6); DIO0 (yellow) goes to column 6 of R1. At the output, column 11 (bottom), plug in DIO1 (white) and 2+ (green)
- The top and bottom rails are joined at columns 27 and 28. The AD3 pins are drawn in an order where the wires do not cross (not the order of the real device)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, turn on Master Enable |
| Wavegen W1 | Triangle, 10 Hz, Amplitude 2.5 V, Offset 2.5 V (0–5 V). **Set the Offset first, then raise the Amplitude** (so that no negative voltage is applied) |
| Scope CH1 (1+), CH2 (2+) | Input and output. Both 1 V/div, with 0 V overlaid 2.5 divisions below the center. 10 ms/div, trigger on the rising edge of CH1 at 2.5 V |
| Logic | DIO0 and DIO1. Rate 100 kHz, 10 ms/div. Trigger on the falling edge of DIO1 |
| (Also) | Setting Scope View to XY gives the **transfer characteristic**, with the input across and the output up. The threshold is the horizontal value where the vertical crosses 2.5 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/scope/15-logic-threshold.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 74HC04 output (CH2) flips at about 2.5 V
time: 10ms/div
trigger: ch1 rising 2.5V
ch1: {wave: triangle 10Hz 2.5V offset 2.5V, range: 1V/div, position: -2.5div}
ch2: {wave: = 5V / (1 + exp((ch1 - 2.5V) / 50mV)), range: 1V/div, position: -2.5div}
cursors: [-10ms, 0]
measure: [vmax, vmin, freq]
```

</details>

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/logic/15-logic-threshold.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 AD3 DIO0 reads H at about 1.5 V (DIO1 is the 74HC04)
device: ad3
time: 10ms/div
start: -50ms
sample: 100kHz
signals:
  DIO0: dio0 edges -50ms=1 -40ms=0 -10ms=1
  DIO1: dio1 edges -50ms=1 0s=0
cursors: [-10ms, 0s]
trigger: DIO1 falling at 0s
```

</details>

Fig. 3 and Fig. 4 are ideal screens made by calculation, not measurements. The threshold of the 74HC04 is set at half the supply (2.5 V) and that of DIO0 of the AD3 at 1.5 V (both rough guides;
the value for the AD3 DIO is not in the documents at hand, so measure it and rewrite this). At X2 (0 s) the triangle wave crosses 2.5 V and the 74HC04 output goes H→L (CH2 in Fig. 3, DIO1 in Fig. 4).
At X1 (1.5 V), 10 ms earlier, DIO0 already reads 1 (Fig. 4). **The same voltage reads as 0 or 1 depending on the input that reads it**.

The triangle wave is much slower than the datasheet limit on the input transition rate (500 ns/V at 4.5 V), so the 74HC04 output may oscillate finely at the switching point.
This way of driving the input is only for reading the threshold; ordinary circuits do not do it (for slow inputs use the 74HC14 Schmitt trigger; 7-17).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Inverter (6 gates) | 74HC04 (DIP-14, used at 5 V) |
| R1 | Resistor (1/4 W), protects DIO0 | 1 kΩ |
| C1 | Ceramic capacitor | 0.1 µF (104) |
| — | Power supply, signal source, instruments | Analog Discovery 3 (Supplies 5 V, Wavegen, Scope, Logic) |

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Input at which the 74HC04 (5 V) switches | about 2.5 V (rough guide, half the supply) | the CMOS threshold is proportional to the supply voltage |
| With V+ at 3.3 V | about 1.65 V (rough guide) | the same IC moves its threshold with the supply |
| Input at which AD3 DIO0 reads 1 | around 1.5 V (rough guide; measure and write it) | Logic's verdict uses 3.3 V CMOS values |
| Difference between rising and falling | almost 0 for the 74HC04 | no hysteresis (the 74HC14 has 0.4 V or more; 7-17) |
| Supply current of the 74HC04 with 3.3 V at the input | a few tens of µA (rough guide; LTspice below) | with an in-between input voltage, both P and N conduct a little |

These values are set beside the guaranteed values to judge whether a connection is allowed (V<sub>IH</sub> of the TI SN74HC04 is 3.15 V at 4.5 V and 4.2 V at 6 V; at 5 V take 0.7 × 5 V = 3.5 V).

| Driver → receiver | H out | Receiver V<sub>IH</sub> | Verdict |
| --- | --- | --- | --- |
| 74HC04 (5 V) → AD3 DIO | about 5 V | around 2 V (rough guide for 3.3 V CMOS), tolerates up to 5 V | OK |
| AD3 DIO (3.3 V) → 74HC04 (5 V) | 3.3 V | 3.5 V | **Not OK** (it happens to read at 2.5 V, but outside the guarantee. The current also rises) |
| AD3 DIO (3.3 V) → 74HC04 (3.3 V) | 3.3 V | 2.31 V (0.7 × 3.3 V) | OK (7-11 and 7-12 use this pair) |
| AD3 DIO (3.3 V) → 74HCT04 (5 V) | 3.3 V | 2.0 V (same input as TTL) | OK (the standard way from 3.3 V to 5 V) |
| 74HC04 (5 V) → a 3.3 V input that does not tolerate 5 V | 5 V | — | **Not OK** (exceeds the input limit. Needs a resistor divider or a level shifter) |

## Verification with LTspice

`sim/15-logic-threshold.cir` represents a CMOS inverter by first-order NMOS and PMOS models (thresholds ±0.8 V, matched sizes, assumed) and sweeps the input from 0 to 5 V.
The inside of the 74HC04 is not published, so this is a model for checking the shape, not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Threshold (5 V supply) | about 2.5 V | 2.50 V | agrees |
| Threshold (3.3 V supply) | about 1.65 V | 1.65 V | agrees |
| Output with 3.3 V at the input (5 V) | L (near 0 V) | 0.18 V | agrees (reads as L) |
| Supply current with 3.3 V at the input (5 V) | a few tens of µA | 42 µA | agrees (near 0 with 0 V at the input) |

</details>

The numbers of Fig. 3 and Fig. 4 were checked by arithmetic. A 10 Hz, 0–5 V triangle wave rises 1 V in 10 ms (5 V ÷ 50 ms), so the 1.5 V and 2.5 V points are 10 ms apart. This agrees with the CH1 readings at X1 and X2 in Fig. 3 (1.50 V, 2.50 V).

## Sources

Original work. Instrument names and operation from the WaveForms help (Wavegen, Scope XY, Logic). V<sub>IH</sub>, V<sub>IL</sub> and the input transition rate from the
[Texas Instruments SN74HC04 datasheet](https://www.ti.com/lit/ds/symlink/sn74hc04.pdf).

See also: [Logic level (Wikipedia)](https://en.wikipedia.org/wiki/Logic_level)
