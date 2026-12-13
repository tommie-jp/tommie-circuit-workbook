---
book: analog-discovery
chapter: 7
id: 7-20
title: Telling the families apart by quiescent current — measuring the supply current of a 74LS00 and a 74HC00 with a shunt
tier: 200
source: 自作 (計器の操作は Digilent の Using the Oscilloscope)
board: BB
ja: 0ac862c73c031927f4bfb99e504010e3574255b6
---

# 7-20 Telling the families apart by quiescent current — measuring the supply current of a 74LS00 and a 74HC00 with a shunt

The 74LS00 (TTL, bipolar) and the 74HC00 (CMOS) are both quad NANDs with the same pinout and the same function, and they are hard to tell apart when the marking cannot be read.
The difference shows clearly in the **quiescent current** I<sub>CC</sub>, the current that flows when the inputs are held still. In the LS, current keeps flowing through resistors and transistors, so it is in mA.
The HC passes µA (microamperes) or less as long as its inputs are tied to the supply or to GND. Put a **shunt** R1 (a small resistor for measuring current) on the GND side,
read the voltage across R1 with **Scope** and convert it to a current with I = V / R1. Swap the two ICs in the same holes, measure both, and tell the family from the difference in order of magnitude.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/circuit/20-quiescent-current-ls-hc.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Shunt R1 on the GND side turns current into voltage
parts:
  AD:
    type: device
    at: 2,6
    label: AD3
    turn: mirror
    pins: [V+, 1+, 1-, GND]
  P1: vcc 11.6,2.5 5V
  U1: dip14 10,6 74HC00
  R1: resistor 7,7.2 7,9.2 47
  G1: ground 4,9.2
wires:
  - AD.V+ -| 5,2.5
  - 5,2.5 -- 8.4,2.5 -- 11.6,2.5
  - U1.1 -| 8.4,4.8
  - U1.2 -| 8.4,5.2
  - U1.4 -| 8.4,6
  - U1.5 -| 8.4,6.4
  - 8.4,6.4 -- 8.4,6 -- 8.4,5.2 -- 8.4,4.8 -- 8.4,2.5
  - U1.14 -| 11.6,4.8
  - U1.13 -| 11.6,5.2
  - U1.12 -| 11.6,5.6
  - U1.10 -| 11.6,6.4
  - U1.9 -| 11.6,6.8
  - 11.6,6.8 -- 11.6,6.4 -- 11.6,5.6 -- 11.6,5.2 -- 11.6,4.8 -- 11.6,2.5
  - U1.7 -| 7,7.2
  - AD.1+ -| 6,7.2
  - 6,7.2 -- 7,7.2
  - AD.1- -| 4.5,9.2
  - AD.GND -| 4,9.2
  - 4,9.2 -- 4.5,9.2 -- 7,9.2
notes:
  - text 5.2,2.1 blue: All 8 inputs to V+ (state H)
  - text 1,10.6 small left: "74LS00 has the same pinout. R1 is 47 Ω for LS, 10 kΩ for HC"
style:
  grid: on
  pitch: 1.2
```

</details>

- **Put the shunt on the GND side (between pin 7 and GND).** With Scope 1+ of the AD3 on pin 7 and 1− on GND,
  1+ is read where its voltage is nearly 0 V. On the supply side (pin 14) both inputs would float near 5 V,
  and the common-mode error (25 mV for a CMRR of ±0.5 %) and the 5 µA flowing into the 1 MΩ (megaohm) input of 1− would mix into the measured current
- **Tie all 8 inputs directly to the supply or the GND of the IC.** State H is V+ (as drawn), state L is the pin 7 node (the top of R1).
  In state L the current flowing out of the LS inputs (I<sub>IL</sub>, at most 0.4 mA per input) also returns to the pin 7 node and passes through R1,
  so R1 carries exactly the I<sub>CC</sub> of the datasheet (the current into pin 14). If the inputs go to the GND of the AD3, this part does not pass through R1
- **Do not leave the inputs floating.** When an HC input floats, it sits at an in-between voltage, the upper and lower transistors both turn on a little, µA to mA flow,
  and the difference between the families is lost (rough guide)
- This exercise looks at the quiescent current, so no bypass capacitor is fitted (fitting one would not change the DC reading)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/breadboard/20-quiescent-current-ls-hc.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery 3 (state H)
board: half
parts:
  U1: dip14 @ e10 74HC00
  R1: resistor h16 h20 47
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [V+, 1+, GND, 1-]
wires:
  - AD.V+ -- +b3 red
  - +b2 -- +t2 red
  - a10 -- +t10 red
  - a11 -- a12 yellow
  - b12 -- b14 yellow
  - a14 -- a15 yellow
  - j10 -- j11 yellow
  - i11 -- i13 yellow
  - j13 -- j14 yellow
  - c11 -- c8 yellow
  - d8 -- g8 yellow
  - h8 -- h10 yellow
  - a8 -- +t8 orange
  - g16 -- g18 blue
  - AD.1+ -- j18 blue
  - j20 -- -b20 black
  - AD.GND -- -b22 black
  - AD.1- -- -b23 black
```

</details>

U1 sits at e10 (pin 1 at f10). The inputs, pins 13, 12, 10 and 9 in the upper row (a11–a12, b12–b14, a14–a15), and
pins 1, 2, 4 and 5 in the lower row (j10–j11, i11–i13, j13–j14), are gathered with yellow wires and cross the gap in column 8, left of the IC, to form one node.
**A single orange wire switches the state**: for state H plug its end into +t8 (V+), for state L into h16 (the pin 7 column, the top of R1).
R1 (h16–h20) runs from the pin 7 column to −b. 1+ goes to j18 through g16–g18; GND and 1− go to −b.
V+ crosses from the lower +b to the upper +t in column 2. The 74LS00 and the 74HC00 are swapped in the same holes of U1; for the HC also change R1 to 10 kΩ.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5.0 V, turn on Master Enable |
| Scope | CH1 (1+, 1−) only. Range 20 mV/div (LS) or 5 mV/div (HC), Time 10 ms/div. Trigger Auto (it does not trigger on DC). Add Average in Measure. Average about 16 times in Average mode |
| Zero point | Remove U1 (current 0), read the CH1 Average and subtract that value from every later reading |

The accuracy of the AD3 Scope is ±10 mV ± 0.5 % in the ranges of 0.5 V/div and below, so **the zero offset can be larger than the few mV of the HC.**
Take the reading with the IC removed as zero and use the difference. The resolution is 0.336 mV (in the same range), which is 34 nA with R1 = 10 kΩ.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/scope/20-quiescent-current-ls-hc.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 74LS00, state H (output L) — 112.8 mV = 2.4 mA
time: 10ms/div
trigger: ch1 rising 50mV
ch1: {wave: dc 112.8mV, range: 20mV/div, position: -3div}
measure: [avg]
```

</details>

The current is DC and does not change with time, so the trace is one flat line. In state L (output H) it drops to 37.6 mV (0.8 mA).
With the HC fitted and R1 = 10 kΩ, the reading after subtracting the zero point is below 1 mV (below 0.1 µA) (rough guide).

## Parts

| Part | Value / part number | Note |
| --- | --- | --- |
| U1 | 74LS00 (SN74LS00N) and 74HC00 (SN74HC00N) | Swap them in the same holes. Both are DIP14 with the same pinout. The figure is drawn with the 74HC00 |
| R1 | 47 Ω (for the LS) / 10 kΩ (for the HC) | The shunt. 0.21 V and 0.9 mW at the LS maximum of 4.4 mA, 20 mV at the HC maximum of 2 µA |
| Power supply | 5 V (V+ of the AD3 Supplies) | The supply range of the LS is 4.75–5.25 V. At most 4.4 mA × 5 V = 22 mW, within the 1 W rough guide of the Supplies on USB power |
| Wires | Jumper wires | The single orange wire switches the state |

## Values to check

Calculated values. The currents are datasheet values (TI SN74LS00 for the LS, SN74HC00 for the HC), and the voltage across R1 is I × (R1 in parallel with the 1 MΩ Scope input).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Voltage across R1, 74LS00, state H (output L) | 112.8 mV (I<sub>CCL</sub> typ 2.4 mA). 206.8 mV at the maximum of 4.4 mA | The LS draws more current with its outputs L |
| Voltage across R1, 74LS00, state L (output H) | 37.6 mV (I<sub>CCH</sub> typ 0.8 mA). 75 mV at the maximum of 1.6 mA | The current changes by a factor of 3 with the output state |
| Voltage across R1 (10 kΩ), 74HC00, states H and L | at most 19.8 mV (I<sub>CC</sub> at most 2 µA, 25 °C). In practice below 1 mV (rough guide) | Nearly 0 in either state, 3 to 4 orders of magnitude below the LS |
| Voltage across the IC (LS, maximum current) | 5 − 0.21 = 4.79 V | It drops by the voltage across R1 but stays above the LS minimum of 4.75 V |

**How to tell them apart**: if tens to a hundred mV appear with 47 Ω, it is an LS (bipolar). If not, change R1 to 10 kΩ; if the reading still does not reach a mV, it is an HC (CMOS).
The LS current changes with the output state, the HC current does not. **If it does not work** (near 0 with the LS): touch Scope 1+ to each column and check by voltage
that wires reach the pin 14 and pin 7 columns and that the orange wire is plugged into column 8 of the input node.

## Verification with LTspice

`02-analog-discovery/07-logic/sim/20-quiescent-current.cir`. The IC is replaced by a current source of supply current I<sub>CC</sub>
(assumption: the datasheet value flows as it is), R1 and the 1 MΩ Scope input are put in parallel, and the circuit is solved with `.op`.

<details><summary>Results table</summary>

| Value in the text | LTspice | Verdict |
| --- | --- | --- |
| LS, 2.4 mA, 47 Ω gives 112.8 mV | 112.79 mV | agrees |
| LS, 0.8 mA, 47 Ω gives 37.6 mV | 37.60 mV | agrees |
| LS, 4.4 mA, 47 Ω gives 206.8 mV, 4.79 V across the IC | 206.79 mV, 5 − 0.207 = 4.793 V | agrees |
| HC, 2 µA, 10 kΩ gives 19.8 mV (1 % taken by the 1 MΩ) | 19.80 mV (1.980 µA in R1) | agrees |

</details>

## Sources

Original work. Instrument names and operation from Digilent's
[Using the Oscilloscope](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope).
I<sub>CCH</sub>, I<sub>CCL</sub>, I<sub>IL</sub> and the supply range from the [TI SN74LS00 datasheet](https://www.ti.com/lit/ds/symlink/sn74ls00.pdf),
the HC I<sub>CC</sub> from the [TI SN74HC00 datasheet](https://www.ti.com/lit/ds/symlink/sn74hc00.pdf). Scope accuracy, resolution, 1 MΩ input and CMRR from
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf).
