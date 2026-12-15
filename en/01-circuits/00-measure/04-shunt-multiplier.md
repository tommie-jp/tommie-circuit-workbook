---
book: circuits
chapter: 0
id: 0-4
title: A Homemade Meter — Shunts and Multipliers
tier: 100
board: BB
source: 自作
era: 古
ja: 568bfd343b4ce9fda3b2b33c1b38e54b9bfaa5e9
---

# 0-4 A Homemade Meter — Shunts and Multipliers

Inside a commercial multimeter there is often just a **galvanometer** with one resistor added.
A galvanometer is a part that only does one thing: its needle swings to the end of the scale at a fixed small current (the full-scale current).
Add a **shunt** in parallel and it becomes an ammeter; add a **multiplier** in series and it becomes a voltmeter.
Here you calculate and build what is inside the ideal ammeter and voltmeter used in 0-1. Knowing how the internal
resistance of an instrument changes the value it measures gives you a lead when, in later chapters, you doubt the reading of a multimeter or an oscilloscope.

The galvanometer has a full-scale current I<sub>g</sub> = 1 mA and an internal resistance R<sub>g</sub> = 100 Ω
(values common in cheap multimeters of the past).

## Schematic

A shunt makes an ammeter with a 10 mA range, which is inserted into a 5 V, 510 Ω circuit to measure the current.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/00-measure/circuit/04-shunt-multiplier-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Ammeter made with a shunt
parts:
  V1: vsource 2,2 2,4 5
  R1: resistor 2,2 4,2 510
  GA: galvanometer 4,2 4,4
  RS: resistor 6,2 6,4 11
  G1: ground 4,4
wires:
  - 4,2 -- 6,2
  - 2,4 -- 4,4 -- 6,4
style:
  grid: on
  pitch: 1.2
```

</details>

The shunt needed for a 10 mA range is **R<sub>s</sub> = I<sub>g</sub>R<sub>g</sub> / (I<sub>max</sub> − I<sub>g</sub>)
= (1 mA × 100 Ω) / 9 mA ≈ 11.1 Ω**. Resistors are sold in fixed series of values (the **E series**).
The E24 series divides one decade into 24 steps (1.0, 1.1, 1.2, 1.3, 1.5 …), and the E12 series takes every other one of them
(1.0, 1.2, 1.5 …). This book picks resistors from E24. With the E24 value of 11 Ω (1/4 W is enough),
the actual full scale is I<sub>g</sub> + I<sub>g</sub>R<sub>g</sub>/R<sub>s</sub> = 1 mA + (1 mA×100 Ω)/11 Ω
≈ 1 mA + 9.09 mA = **10.1 mA** (calculated value. The range can still be labeled "10 mA".
This value does not depend on the supply voltage).

- Internal resistance of the ammeter: R<sub>g</sub>∥R<sub>s</sub> = (100×11)/(111) ≈ **9.91 Ω**
- Power dissipated in `R1` (510 Ω): about (9.62 mA)² × 510 Ω ≈ **0.047 W**. That is about 19% of the
  rating of a 1/4 W resistor (0.25 W), so an ordinary 1/4 W resistor handles it with room to spare
- Current when the meter is inserted into the test circuit (5 V, R1 = 510 Ω):
  I = 5 V / (510 + 9.91) ≈ **9.62 mA**. This is slightly less than the ideal value without the meter, 5 V/510 Ω ≈ 9.80 mA.
  The current drops because the internal resistance of the ammeter is added to the circuit.
  The voltage across the ammeter (9.62 mA × 9.91 Ω ≈ 95 mV) is called the **burden voltage**
- Needle deflection: 9.62 / 10.1 ≈ **95 %** (almost full scale)

The ammeter is far from ideal (0 Ω), but its internal resistance (about 9.9 Ω) is small enough compared with the
resistance being measured (510 Ω) that its effect on the measurement is small (about 2%).

Next, a multiplier makes a voltmeter with a 5 V range, which measures across R2 of the same 5 V, 10 kΩ + 10 kΩ
voltage divider as in 0-1 (Fig. 2).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/00-measure/circuit/04-shunt-multiplier-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Voltmeter made with a multiplier (on the 0-1 divider)
parts:
  V1: vsource 2,2 2,5 5
  G1: ground 2,5
  R1: resistor 4,2 6,2 10k
  R2: resistor 6,2 9,2 10k
  GA: galvanometer 6,4 7.5,4
  RV: resistor 7.5,4 9,4 4.7k
wires:
  - 2,2 -- 4,2
  - 6,2 -- 6,4
  - 9,2 -- 9,4 -- 9,5
  - 2,5 -- 9,5
style:
  grid: on
  pitch: 1.2
```

</details>

The multiplier needed for a 5 V range is **R<sub>v</sub> = V<sub>max</sub>/I<sub>g</sub> − R<sub>g</sub>
= 5 V/1 mA − 100 Ω = 4900 Ω**. With the nearby 4.7 kΩ (a value that is also in the E12 series), the actual
full scale is I<sub>g</sub> × (R<sub>v</sub> + R<sub>g</sub>) = 1 mA × 4.8 kΩ = **4.8 V**
(calculated value. Slightly less than the "5 V" label, but a voltage of 5 V or less still stays within
the range).

The internal resistance of this voltmeter is R<sub>v</sub> + R<sub>g</sub> = **4.8 kΩ**. In 0-1 an ideal
voltmeter (infinite resistance) was used, so the voltage across R2 came out at the calculated 2.5 V. This
homemade voltmeter has an internal resistance lower than R2 (10 kΩ), so connecting it
**changes the thing being measured a great deal**.

- R2 in parallel with the voltmeter (4.8 kΩ): R2∥R<sub>meter</sub> = (10k×4.8k)/14.8k ≈ **3.24 kΩ**
- Total resistance of the circuit: R1 + 3.24k ≈ **13.2 kΩ**, current: 5 V / 13.2 kΩ ≈ **0.378 mA**
- Value shown by the voltmeter: 0.378 mA × 3.24 kΩ ≈ **1.22 V** (needle deflection 1.22/4.8 ≈ 26%)

Against the true value of 2.5 V in 0-1, it reads less than half. A change in the measured value itself caused by
connecting the instrument is called the **loading effect**. The sensitivity of this homemade meter is 1/I<sub>g</sub> = 1000 Ω/V,
and the internal resistance of a range is only 1000 Ω/V × full scale. The lower the full scale of a range, the smaller
its internal resistance, and when it is small compared with the resistance of the circuit being measured, **the reading is far off**.
A modern digital multimeter (input resistance of several MΩ or more) hardly disturbs a voltage divider, so
it does not show an error as large as this homemade meter does.

## Wiring diagram

The galvanometer `GA` is not a part that plugs into a breadboard, so it is drawn as a box outside the breadboard and connected to the breadboard with two wires.
The 5 V supply is V+ of Supplies on the Analog Discovery 3 (AD3) (set it to 5 V in WaveForms and turn the output on).
In both Fig. 3 and Fig. 4 the current is 10 mA or less, within the limits of the breadboard (200 mA per hole, 500 mA for the whole breadboard) and of the AD3 supply (the guide on USB power is 1 W for both rails, 200 mA at 5 V).

Fig. 3 is the ammeter of Fig. 1. The lower end of `R1` (column 10) collects the upper end of `RS` and + of `GA`, and the lower end of `RS` (column 14) collects − of `GA`, in the same columns, which puts them in parallel.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/00-measure/breadboard/04-shunt-multiplier-1.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 3 RS and GA in parallel, in series with R1
board: half
parts:
  R1: resistor b5 b10 510
  RS: resistor c10 c14 11
  GA:
    type: device
    at: bottom
    label: Galvanometer GA (1 mA, 100 Ω)
    pins: ["+", "-"]
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - +t5 -- a5 red
  - a14 -- -t14 black
  - GA.+ -- d10 orange
  - GA.- -- d14 gray
```

</details>

Fig. 4 is the voltmeter of Fig. 2. Across `R2` (columns 10 and 15) of the same voltage divider (`R1`, `R2`) as in 0-1,
it places `GA` and the multiplier `RV` in series. + of `GA` goes to column 10 and − of `GA` to column 12, and `RV` is plugged from column 12 to column 15.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/00-measure/breadboard/04-shunt-multiplier-2.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 4 GA and multiplier RV in series, across R2
board: half
parts:
  R1: resistor b5 b10 10k
  R2: resistor c10 c15 10k
  RV: resistor e12 e15 4.7k
  GA:
    type: device
    at: bottom
    label: Galvanometer GA (1 mA, 100 Ω)
    pins: ["+", "-"]
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - +t5 -- a5 red
  - a15 -- -t15 black
  - GA.+ -- d10 orange
  - GA.- -- d12 gray
```

</details>

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| GA | Galvanometer (I<sub>g</sub> = 1 mA, R<sub>g</sub> = 100 Ω) | — |
| RS | Shunt (for the ammeter) | 11 Ω |
| RV | Multiplier (for the voltmeter) | 4.7 kΩ |
| R1 (Fig. 1) | Resistor (1/4 W) | 510 Ω |
| R1, R2 (Fig. 2) | Resistor (1/4 W) | 10 kΩ |
| — | Power supply | V+ of the Analog Discovery 3 (5 V) |

## Instrument settings

The instruments for this exercise are only the homemade galvanometer meter and the AD3 (Supplies) as the power supply.
There is no oscilloscope figure. Both the current and the voltage are DC values that do not change over time, so the needle deflection of the galvanometer (or the reading of a multimeter you have) is enough.
Use a multimeter you have in place of `GA` on a mA range in Fig. 3, and in place of `GA` and `RV` in series on a DC V range in Fig. 4, and compare the readings.

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Current in Fig. 1 (reading of the homemade ammeter) | about 9.6 mA (95% of the 10.1 mA full scale) | As the shunt calculation says. About 2% different from the ideal 9.8 mA |
| Current through GA and through RS in Fig. 1 | GA ≈ 0.95 mA, RS ≈ 8.7 mA (calculated values) | The shunt carries 8 to 9 times the current of the galvanometer |
| Voltmeter reading in Fig. 2 | about 1.2 V | Much lower than the true value of 2.5 V in 0-1 (loading effect, calculated value) |
| Fig. 2 with RV changed to 100 kΩ | about 2.4 V (calculated value, internal resistance 100.1 kΩ) | The internal resistance is now much larger than what is measured, and the reading approaches the true 2.5 V |

## Verification with LTspice

`sim/04-shunt-multiplier.cir` solves Fig. 1 and Fig. 2. The galvanometer is represented by a resistor R<sub>g</sub> = 100 Ω (an ideal needle).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Current in Fig. 1 (through R1) | about 9.62 mA | 9.62 mA | Match |
| Current through GA in Fig. 1 | ≈ 0.95 mA | 0.953 mA | Match |
| Current through RS in Fig. 1 | ≈ 8.7 mA | 8.66 mA | Match |
| Voltmeter reading in Fig. 2 (RV = 4.7 kΩ) | about 1.2 V | 1.22 V | Match |
| Fig. 2 with RV = 100 kΩ | about 2.4 V | 2.38 V | Match |

</details>

## Sources

Original work.

See also: [Shunt (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/分流器), [Multiplier (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/倍率器), [Lessons in Electric Circuits Vol. I Chapter 8, DC metering circuits](https://www.ibiblio.org/kuphaldt/electricCircuits/DC/DC_8.html)
