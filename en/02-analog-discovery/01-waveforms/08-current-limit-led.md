---
book: analog-discovery
chapter: 1
id: 1-8
title: Setting the LED current with the supply voltage and a series resistor
tier: 100
source: 自作
board: BB
ja: 39bb9a47652c42cfbc913cc08fa55ddc51c659a4
---

# 1-8 Setting the LED current with the supply voltage and a series resistor

As checked in 0-2, **the Supplies screen shows no Current Limit in mA**
(the Supplies description in the AD3 Reference Manual gives only the upper limit of the power of the whole AD3,
Max Power, and a temperature limit. It has not been checked on the screen of the real instrument).
What Supplies (Positive Supply / Negative Supply) lets you set is
**Master Enable, the individual Enables, the output voltage (+0.5 to +5 V and −0.5 to −5 V) and Tracking**.
There is no current limit in mA that could protect an LED. What the AD3 protects is its own internal parts
(with an external 5 V supply attached, 800 mA and 2.4 W per supply channel; on USB alone, 5.5 W for the whole instrument is recommended),
far above the rating of an LED (20 mA). **It protects the AD3 itself, not the LED**, and
the LED is destroyed before the limit acts.

**So there is no way to protect an LED without a resistor.** In this exercise, as in 0-2,
a **series resistor**, the same as in 1-1 of the circuits book, sets the
LED current. Then, using the fact that Supplies can change its **output voltage**,
check how the current changes when the voltage changes with the same resistor. It shows that what the real
instrument can do is not "limit the current directly" but "set the current by the combination of voltage
and resistance".

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/circuit/08-current-limit-led.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 LED on V+ through a series resistor
parts:
  V1: vsource 1,1 1,3 5
  R1: resistor 1,1 3,1 330
  D1: led 3,1 5,1 v=VF
  G1: ground 1,3
wires:
  - 5,1 -- 1,3
```

</details>

V+ (Supplies) → R1 (330 Ω (ohm)) → LED → GND. Without R1, the forward resistance of the LED is very
small, so a large current flows and may destroy the LED or the AD3 itself. **Do not try this on the real
instrument**.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/breadboard/08-current-limit-led.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 LED on V+ through a resistor, on the breadboard
board: half
parts:
  R1: resistor b5 b8 330
  D1: led c8(A) c10(K) red i=9.1mA vf=2.0V
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, 1+, 1-, GND]
wires:
  - AD.V+ -- a5 red
  - AD.1+ -- a8 orange
  - a10 -- -t10 black
  - AD.1- -- -t12 black
  - AD.GND -- -t14 black
```

</details>

The far end of R1 (columns 5–8), column 8, is the anode of the LED. CH1 (`1+` / `1-`) reads across the LED
(column 8 and GND) and shows the forward voltage of the LED directly.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | Enable V+ and change the voltage as in the table below. Master Enable |
| Scope (CH1) | DC, Range about ±3 V |

No oscilloscope waveform figure is given. CH1 looks at the DC voltage across the LED, which does not change with time, so the CH1 reading is enough.

## Values to check

Assume the LED V<sub>F</sub> ≈ 2.0 V (as in 0-2). Current = (V+ − V<sub>F</sub>) ÷ 330 Ω.

| V+ setting | Expected value (calculated) | What it shows |
| --- | --- | --- |
| 5 V | CH1 ≈ 2.0 V, current ≈ **9.1 mA** (= (5 − 2.0) / 330), LED power ≈ 18 mW (= 2.0 V × 9.1 mA; separate from the 45.5 mW that V+ uses in 0-2) | With the resistor and 5 V, it is well within the LED rating (20 mA) |
| 3 V | CH1 ≈ 2.0 V (almost unchanged), current ≈ **3.0 mA** (= (3 − 2.0) / 330) | **Lowering the voltage lowers the current with the same resistor**. This is the way the real instrument can "adjust the current" |
| Lower it to about 2.0 V | The current approaches almost 0 mA | When V+ falls below V<sub>F</sub>, the LED hardly lights |

Calculating the current as V+ moves over 2–5 V gives a straight line of slope 1/330 Ω above
V<sub>F</sub> (2.0 V).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/01-waveforms/graph/08-current-limit-led.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 3 R1 = 330 Ω, V+ varied — 3.0 mA at 3 V, 9.1 mA at 5 V
x: V+ setting V 1.5..5.5
y: LED current mA 0..12
lines:
  Calculated (V_F = 2.0 V) mA: max(x-2.0,0)/330*1000
notes:
  - mark 2
  - mark 3
  - mark 5
```

</details>

With no Current Limit in mA, **there is no situation where the resistor can be left out**. The LED
current is set by the combination of voltage and series resistor, as checked here.

## Verification with LTspice (not applicable)

Checked by DC arithmetic, assuming the LED V<sub>F</sub> is 2.0 V. The current is (5 − 2.0) / 330 = 9.09 mA at V+ = 5 V (LED power 2.0 V × 9.09 mA = 18.2 mW) and (3 − 2.0) / 330 = 3.03 mA at 3 V. This agrees with the values in the text (9.1 mA, 18 mW, 3.0 mA). The real V<sub>F</sub> moves a little with the current (check it on the real instrument).

## Sources

Original work. The Supplies operations (Master Enable, Positive Supply, Negative Supply,
Voltage, Tracking) are from Digilent's
[Using the Power Supplies](https://digilent.com/reference/test-and-measurement/guides/waveforms-supplies).
The Supplies voltage ranges, 800 mA and 2.4 W per channel and the 5.5 W on USB power are from
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
and the
[Reference Manual](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf)
(the Power Supplies section). That there is no Current Limit in mA is a judgment from the fact that these two documents
give only power and temperature limits; **whether the setting exists has not been checked on the real instrument**.
