---
book: circuits
chapter: 1
id: 1-13
title: A Reference Voltage from a Zener
tier: 200
source: 自作
board: BB
ja: c076ccc6d0303ecdedcad9dea0e89c7ebeebe71a
---

# 1-13 A Reference Voltage from a Zener

As seen in 1-4, a diode does not pass current in the reverse direction. But as the reverse voltage is raised,
current suddenly starts to flow at a certain voltage, and beyond that the voltage hardly changes even as the current rises. This voltage is called the **zener voltage** V<sub>Z</sub>, and
a diode made to use it on purpose is a **zener diode**. Combined with one resistor, it gives an almost constant **reference voltage**
even when the input voltage fluctuates (a shunt-type constant-voltage circuit). The series regulator of 5-2, and the inside of a three-terminal regulator (5-3),
build their references from this property of "starting to conduct at a fixed voltage".

In this exercise you pass current through a 5.1 V zener via a resistor R<sub>1</sub> and measure three things.

1. **Even when the input fluctuates, the output hardly fluctuates**. The ratio of the fluctuations is set by the divider of R<sub>1</sub> and the **dynamic resistance** r<sub>Z</sub> of the zener (the change in voltage for a change in current, ΔV / ΔI)
2. **When the load draws current, the zener current drops**, and the smaller the current, the larger r<sub>Z</sub> becomes and the larger the fluctuation
3. When the current through the zener becomes almost 0, it no longer works as a reference (it goes back to being a plain voltage divider)

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/circuit/13-zener-reference.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Zener shunt regulator, W1 below battery adds ripple
parts:
  W1: sine 2,6 2,8 l=$\mathrm{W1}$
  B1: battery 2,4 2,6 9
  G1: ground 2,8
  M2: voltmeter 4,4 4,8 l=$\mathrm{CH2}$
  G2: ground 4,8
  R1: resistor 4,4 6,4 680
  DZ: zener 7,6 7,4 5V1
  G3: ground 7,6
  RL: resistor 9,4 9,6 2.2k
  G4: ground 9,6
  M1: voltmeter 11,4 11,6 l=$\mathrm{CH1}$
  G5: ground 11,6
wires:
  - 2,4 -- 4,4
  - 6,4 -- 7,4
  - 7,4 -- 9,4
  - 9,4 -- 11,4
style:
  grid: on
  pitch: 1.2
```

</details>

The input is a 9 V battery (006P), with its − sitting on W1 of the Analog Discovery 3 (AD3) Wavegen. With W1 set to a 100 Hz, 1 Vpp sine wave,
the input fluctuates between 8.5 and 9.5 V (standing in for the ripple of a rectified supply). `DZ` is reversed, with its cathode (the striped side) up. CH2 views the input and CH1 the output.

- **Zener current**: I<sub>Z</sub> = (9 V − V<sub>Z</sub>) / 680 Ω − (the load current). With no load, (9 − 4.85) / 680 ≈ **6.1 mA**
- **V<sub>Z</sub>**: the 1N5231B is specified as 5.1 V (±5 %) at 20 mA. At 6 mA it is lower, about **4.85 V** (calculated value; the same estimate as in 5-2)
- **Ratio of fluctuations**: output fluctuation / input fluctuation ≈ r<sub>Z</sub> / (R<sub>1</sub> + r<sub>Z</sub>). With r<sub>Z</sub> ≈ 20 Ω, 20 / 700 ≈ 1/35, so
  1 Vpp at the input becomes about **29 mVpp** at the output
- **With a load connected**: 2.2 kΩ draws 4.8 V / 2.2 kΩ ≈ 2.2 mA, so I<sub>Z</sub> drops to about 4 mA, and with 1 kΩ to about 1.5 mA
- **Losses**: DZ dissipates 4.85 V × 6.1 mA ≈ 30 mW (1/16 of a 0.5 W part), and R<sub>1</sub> (4.15 V)² / 680 Ω ≈ 25 mW (1/10 of 1/4 W)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/breadboard/13-zener-reference.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Battery − to W1, regulated output after R1
board: half
parts:
  B1: battery c6(+) c3(-) 9V
  R1: resistor b6 b11 680
  DZ: zener -t11 a11 1N5231B cap=left
  RL: resistor c11 c16 2.2k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, W1, 2+, 2-, 1+, 1-]
wires:
  - AD.GND -- -t1 black
  - AD.W1 -- a3 yellow
  - AD.2+ -- a6 blue
  - AD.2- -- -t8 black
  - e11 -- e14 orange
  - AD.1+ -- a14 orange
  - AD.1- -- -t18 black
  - a16 -- -t16 black
```

</details>

- **Column 3**: W1 (yellow) and the − of the battery (the black wire of the battery snap). **Column 6**: the + of the battery and 2+ of CH2. Do not use a red wire for the battery + (it does not go into a + rail, so the red that marks the supply is not used)
- **Column 11 is the output**: `R1` (680 Ω) runs from column 6 to column 11. `DZ` is plugged vertically with its anode on the top − rail and its cathode (stripe) on column 11
- The load `RL` runs from column 11 to column 16, and column 16 goes to the − rail. Remove it for no load. 1+ of CH1 is on column 14 (carried from column 11 with the orange wire)
- The circuit GND (the top − rail) is the GND of the AD3. The battery has no GND anywhere; it floats on top of W1

The current flowing from the battery into W1 is about 6.3 mA, within the roughly 10 mA of W1.

## Instrument settings

The instruments are the AD3 Wavegen and Scope. How much smaller the input fluctuation becomes at the output is compared on the time waveforms.

| Item | Value |
| --- | --- |
| Wavegen W1 | Sine wave, 100 Hz, amplitude 0.5 V (1 Vpp), offset 0 V |
| Scope CH1 (output) | 10 mV/div, Offset −4.85 V (subtracts the DC of the output and puts only the fluctuation in the middle of the screen) |
| Scope CH2 (input) | 200 mV/div, Offset −9 V |
| Time | 5 ms/div (five periods of 100 Hz) |
| Trigger | CH2 rising, at the center of the fluctuation (0 V after subtracting the Offset) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/01-basics/scope/13-zener-reference.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 1 Vpp in (CH2), 29 mVpp out (CH1, 20 times zoom)
time: 5ms/div
trigger: ch2 rising 0V
ch1: {wave: sine 100Hz 29mVpp, range: 10mV/div}
ch2: {wave: sine 100Hz 1Vpp, range: 200mV/div}
measure: [vpp, freq]
```

</details>

Fig. 3 is with no load. On both channels the DC (4.85 V and 9 V) is subtracted with Offset, so 0 on the screen is the center of the fluctuation.
CH1 is magnified 20 times relative to CH2; at the same scale the output would be an almost flat line. The output fluctuates in the same direction as the input (in phase).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| DZ | Zener diode (0.5 W) | 5.1 V (1N5231B or similar. A part rated 5.1 V at 20 mA) |
| R1 | Resistor (1/4 W) | 680 Ω |
| RL | Resistor (1/4 W) | 2.2 kΩ. Also 1 kΩ (a heavier load) |
| B1 | Power supply | 9 V battery (006P) and snap — to make a 5.1 V zener work, the input must be well above 5.1 V. At 5 V no current flows |
| — | Fluctuation | W1 of the AD3 (100 Hz, 1 Vpp) |

## Values to check

Read DC values with a multimeter with W1 stopped (set to 0 V), and the fluctuation on CH1 with the settings of Fig. 3.

| Measure | Expected value (calculated value) | What it shows |
| --- | --- | --- |
| Output voltage (no load) | about 4.85 V | A part rated 5.1 V at 20 mA is about 0.25 V lower at 6 mA |
| Voltage across R1 → I<sub>Z</sub> | about 4.15 V → 6.1 mA | With no load, all of the R1 current goes to the zener |
| Fluctuation (no load) | about 29 mVpp | About 1/35 of the 1 Vpp input. r<sub>Z</sub> ≈ 20 Ω |
| Output, fluctuation (RL 2.2 kΩ) | about 4.80 V, 32 mVpp | I<sub>Z</sub> drops to 4 mA and r<sub>Z</sub> rises |
| Output, fluctuation (RL 1 kΩ) | about 4.74 V, 46 mVpp | I<sub>Z</sub> is 1.5 mA. Close to the limit of use as a reference |

**Changing the battery to change the input voltage itself**: with 6 V (four AA batteries), the output with no load is about 4.75 V, only 0.1 V lower.
But with RL 1 kΩ it falls to 3.57 V. This is just the divider 6 V × 1 k / (680 + 1 k); no current reaches the zener.
**Choose R<sub>1</sub> so that at least 1 mA of I<sub>Z</sub> remains even with the lowest input and the heaviest load** — that is how a shunt regulator is designed.

**It moves with temperature**: the temperature coefficient in the datasheet is +0.03 %/K for the 1N5231 (about +1.5 mV per 1 °C). A 3.3 V part (1N5226) is −0.07 %/K, the opposite direction,
and it approaches 0 around 5 to 6 V. Pinch DZ with your fingers to warm it, and you can see the average of CH1 rise slightly (read it at 10 mV/div).

## Verification with LTspice

`sim/13-zener-reference.cir` runs a .tran (20 to 60 ms) with 100 Hz, 1 Vpp added to the input of Fig. 1, and reads the average and the fluctuation of the output for three loads.
The .dc sweeping the input voltage from 4 to 12 V is `sim/13-zener-reference-dc.cir`. DZ is a model matched to "5.1 V at 20 mA, dynamic resistance 17 Ω", the same as in 5-2 (an assumption, not a measurement).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Output, I<sub>Z</sub> (no load) | about 4.85 V, 6.1 mA | 4.85 V, 6.11 mA | Match |
| Fluctuation (no load) | about 29 mVpp | 28.9 mVpp | Match |
| Output, fluctuation, I<sub>Z</sub> (2.2 kΩ) | 4.80 V, 32 mVpp, 4 mA | 4.80 V, 31.8 mVpp, 3.99 mA | Match |
| Output, fluctuation, I<sub>Z</sub> (1 kΩ) | 4.74 V, 46 mVpp, 1.5 mA | 4.74 V, 46.2 mVpp, 1.53 mA | Match |
| Input 6 V (no load / 1 kΩ) | 4.75 V / 3.57 V | 4.75 V / 3.57 V | Match |
| Output change for input 9 → 10 V (no load) | small | +28 mV (4.847 → 4.875 V) | Match (the same as the fluctuation ratio of 1/35) |

</details>

The V<sub>Z</sub> of a real part varies by ±5 % (4.85 to 5.36 V at 20 mA), so after building, measure the output and reread the values in the table from that measurement.

## Sources

Original work.

See also: [Zener diode (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ツェナーダイオード), [1N5221 to 1N5267 datasheet (Vishay, 85588)](https://www.vishay.com/docs/85588/1n5221.pdf)
