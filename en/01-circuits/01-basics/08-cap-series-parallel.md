---
book: circuits
chapter: 1
id: 1-8
title: Capacitors in Series and Parallel, Comparing Time Constants
tier: 100
board: BB
source: 自作
ja: 36c2f4a623a95b75727e062aea789ca478b9b1e3
---

# 1-8 Capacitors in Series and Parallel, Comparing Time Constants

Resistors add in series and add as reciprocals in parallel (1-2), but the capacitance of capacitors (1-3) works
**the other way round**. In parallel the capacitances add, and in series they add as reciprocals (1/C = 1/C1 + 1/C2) and **get smaller**.
Combine the same two capacitors in parallel and in series, charge them through the same resistor, and
compare how the time constant τ (tau) = RC of 1-3 changes.

## Schematic

Parallel (C1 = C2 = 100 µF in parallel gives 200 µF).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/circuit/08-cap-series-parallel-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Charging capacitors in parallel
parts:
  V1: vsource 2,2 2,4 5
  G0: ground 2,4
  S1: switch 3,2 5,2
  R1: resistor 5,2 7,2 1k
  C1: ecap 7,2 7,4 100u
  C2: ecap 10,2 10,4 100u
  G1: ground 7,4
wires:
  - 2,2 -- 3,2
  - 7,2 -- 10,2
  - 7,4 -- 10,4
style:
  grid: on
  pitch: 1.2
```

</details>

Series (C1 = C2 = 100 µF in series gives 50 µF).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/circuit/08-cap-series-parallel-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Charging capacitors in series
parts:
  V1: vsource 2,2 2,4 5
  G0: ground 2,4
  S1: switch 3,2 5,2
  R2: resistor 5,2 7,2 1k
  C3: ecap 7,2 7,4 100u
  C4: ecap 7,4 7,6 100u
  G2: ground 7,6
wires:
  - 2,2 -- 3,2
style:
  grid: on
  pitch: 1.2
```

</details>

`R1` = `R2` = 1 kΩ (the same resistor is used).

- Parallel: C<sub>par</sub> = C1 + C2 = **200 µF**, τ<sub>par</sub> = R × C<sub>par</sub>
  = 1 kΩ × 200 µF = **0.20 seconds**
- Series: C<sub>ser</sub> = (C1×C2)/(C1+C2) = **50 µF**, τ<sub>ser</sub> = 1 kΩ × 50 µF
  = **0.05 seconds** (1/4 of parallel)

Apply the same rule as in 1-3 (63% at 1τ, 95% at 3τ, almost fully charged at 5τ) to these two
time constants. **The series connection has the smaller capacitance, so with the same resistor it charges
4 times faster**. The lesson of 1-3, "the larger the capacitance, the longer it takes", can be confirmed
just as it is with series and parallel connections.

## Wiring diagram

Building Fig. 1 (parallel) on a breadboard gives Fig. 3. The switch `S1` of the schematic is a push button on the breadboard, which
connects only while it is pressed.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/breadboard/08-cap-series-parallel-1.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 3 C1 and C2 in parallel, charged while pressed
board: half
parts:
  S1: button @ e5
  R1: resistor g7 g12 1k
  C1: capacitor/electrolytic h12(+) h15(-) 100uF v=16V
  C2: capacitor/electrolytic h18(+) h21(-) 100uF v=16V
  PS:
    type: device
    at: top
    label: Power supply 5V
    pins: [+5V, GND]
wires:
  - PS.+5V -- +t1 red
  - PS.GND -- -t2 black
  - +t5 -- a5 red
  - -t28 -- -b28 black
  - j15 -- -b15 black
  - f12 -- f18 orange
  - j21 -- -b21 black
```

</details>

The push button `S1` straddles the gap at `e5`. A red wire comes down from the + rail to the upper pins (the upper half of column 5),
and pressing the button puts 5 V on the lower pins (the lower half of column 7). `R1` runs from `g7` in that column 7 to
`g12` in column 12. `C1` has + in `h12` and − (the striped side) in `h15`, and `C2` has + in `h18` and
− in `h21`. Joining columns 12 and 18 with the orange wire (`f12` to `f18`) connects the two + pins,
which puts the capacitors in parallel. Both − pins go down to the bottom − rail with black wires, and the black wire in column 28 joins the top and bottom − rails.

For Fig. 2 (series), remove `C2` and the orange wire from the same breadboard and replug as in Fig. 4.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/breadboard/08-cap-series-parallel-2.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 4 Charging C3 and C4 in series
board: half
parts:
  S1: button @ e5
  R2: resistor g7 g12 1k
  C3: capacitor/electrolytic h12(+) h15(-) 100uF v=16V
  C4: capacitor/electrolytic f15(+) f18(-) 100uF v=16V
  PS:
    type: device
    at: top
    label: Power supply 5V
    pins: [+5V, GND]
wires:
  - PS.+5V -- +t1 red
  - PS.GND -- -t2 black
  - +t5 -- a5 red
  - -t28 -- -b28 black
  - j18 -- -b18 black
```

</details>

In Fig. 4, − of `C3` (`h15`) and + of `C4` (`f15`) meet in the lower half of the same column 15. This is the point between the two
capacitors. From column 18 of − of `C4` (`f18`), a black wire goes down to the − rail.
Before charging again, discharge by connecting + and − of `C` through a 1 kΩ resistor for a few seconds.

### Viewing the charging curve with the Analog Discovery

τ = 0.05 seconds is too fast for the eye to follow, so the charging curve is viewed with the Analog Discovery (AD).
Remove the push button and the supply, feed a 0 V ↔ 5 V square wave from W1 of the AD, and make the circuit charge and discharge
repeatedly (while W1 is at 0 V, it discharges through the same `R`). Fig. 5 is the parallel case.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/breadboard/08-cap-series-parallel-3.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 5 Analog Discovery on C1 and C2 in parallel
board: half
parts:
  R1: resistor c5 c10 1k
  C1: capacitor/electrolytic d10(+) d13(-) 100uF v=16V
  C2: capacitor/electrolytic b10(+) b16(-) 100uF v=16V
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, 1+, W1, 1-, 2+, 2-]
wires:
  - AD.GND -- -t3 black
  - AD.W1 -- b5 yellow
  - AD.1+ -- a5 orange
  - AD.1- -- -t7 black
  - AD.2+ -- a10 blue
  - AD.2- -- -t12 black
  - a13 -- -t13 black
  - a16 -- -t16 black
```

</details>

`R1` is in the upper half of columns 5 and 10. W1 (yellow) and 1+ of CH1 (orange) go into column 5, the input, and 2+ of CH2 (blue) into
column 10, where + of the capacitors is. `C1` has + in `d10` and − in `d13`, `C2` has + in `b10` and
− in `b16`, and the two − pins go to the top − rail with black wires. GND, 1− and 2− of the AD also go to the top − rail.
To view the series case, remove `C2` and replug in the same form as Fig. 4: − of `C1` (column 13) and + of `C2` in the same column,
and − of `C2` to the − rail with a black wire.

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Square, **0.5 Hz** (half period 1 second = 5τ of parallel), Amplitude 2.5 V, Offset 2.5 V (0 V ↔ 5 V) |
| Scope | 1 V/div on both CH1 and CH2, time 200 ms/div, Trigger: CH1 rising 2.5 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/scope/08-cap-series-parallel-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 6 Parallel (200 µF, τ 0.20 s), 63 % at 1τ
time: 200ms/div
trigger: ch1 rising 2.5V
ch1: {wave: square 0.5Hz 2.5V offset 2.5V, range: 1V/div, position: -3div}
ch2: {wave: ch1 | rc 200ms, range: 1V/div, position: -3div}
cursors: [0, 200ms]
measure: [vmax, rise]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/scope/08-cap-series-parallel-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 7 Series (50 µF, τ 0.05 s), rises 4 times faster
time: 200ms/div
trigger: ch1 rising 2.5V
ch1: {wave: square 0.5Hz 2.5V offset 2.5V, range: 1V/div, position: -3div}
ch2: {wave: ch1 | rc 50ms, range: 1V/div, position: -3div}
cursors: [0, 50ms]
measure: [vmax, rise]
```

</details>

Fig. 6 and Fig. 7 are shown side by side at the same 200 ms/div. At cursor X2, CH2 is about 3.16 V in both
(5 V × 0.63), and the time it takes to get there differs by a factor of 4: 0.20 seconds and 0.05 seconds. In Fig. 7, X1 and X2 are
close together, so their labels overlap. Read the values in the table of readings under the figure.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| R1, R2 | Resistor (1/4 W) | 1 kΩ |
| C1, C2, C3, C4 | Electrolytic capacitor | 100 µF (16 V or more) |
| S1 | Push button (charges only while pressed) | — |
| — | Power supply | 5 V (USB) |

## Values to check

| Elapsed time | Charge of parallel (τ = 0.20 seconds) | Charge of series (τ = 0.05 seconds) |
| --- | --- | --- |
| 0.05 seconds | about 22% (calculated value) | about 63% (1τ) |
| 0.20 seconds (1τ<sub>par</sub>) | about 63% | about 98% (4τ) |
| 0.60 seconds (3τ<sub>par</sub>) | about 95% | almost 100% |
| 1.00 seconds (5τ<sub>par</sub>) | about 99% (almost fully charged) | almost 100% |
| Time for CH2 to reach 3.16 V (63%) (cursors in Fig. 6 and Fig. 7) | about 0.20 seconds | about 0.05 seconds |
| Rise of CH2 (10 to 90 %, Fig. 6 and Fig. 7) | about 0.44 seconds (2.2τ, calculated value) | about 0.11 seconds (2.2τ, calculated value) |

After the same wait of 1 second, the series pair (50 µF) is long since fully charged, while the parallel pair (200 µF) has only just reached
99%. **Even with the same parts, "the time it takes to charge" differs greatly between series and parallel**.

## Verification with LTspice

`sim/08-cap-series-parallel.cir` runs a transient analysis charging the parallel pair (100 µF × 2) and the series pair (100 µF × 2) through 1 kΩ (5 V).

<details><summary>Results table</summary>

| Elapsed time | Parallel charge (text) | Parallel (LTspice) | Series charge (text) | Series (LTspice) | Result |
| --- | --- | --- | --- | --- | --- |
| 0.05 seconds | about 22 % | 22.1 % | about 63 % | 63.2 % | Match |
| 0.20 seconds | about 63 % | 63.2 % | about 98 % | 98.2 % | Match |
| 0.60 seconds | about 95 % | 95.0 % | almost 100 % | 100 % | Match |
| 1.00 seconds | about 99 % | 99.3 % | almost 100 % | 100 % | Match |

</details>

The time for CH2 to reach 3.16 V is 0.200 seconds for parallel and 0.050 seconds for series. Rise (10 to 90 %) is 2.2 times τ (0.44 seconds, 0.11 seconds), as the RC formula says.

## Sources

Original work.

See also: [Capacitor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/コンデンサ), [Time constant (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/時定数), [Lessons in Electric Circuits Vol. I Chapter 13, Capacitors](https://www.ibiblio.org/kuphaldt/electricCircuits/DC/DC_13.html)
