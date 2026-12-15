---
book: circuits
chapter: 5
id: 5-13
title: Solar cell + supercapacitor
tier: 200
source: 自作
era: 今
ja: d59665c9df5a1fc147f8ff4ac4e01dccc5b0c902
---

# 5-13 Solar cell + supercapacitor

Store electricity from a solar cell by day and light an LED when it gets dark. This exercise builds the heart of a solar garden light with a **supercapacitor** (electric double-layer capacitor, 1 F) in place of a battery.
A supercapacitor can be charged and discharged hundreds of thousands of times, and since it uses no chemical reaction it ages slowly. On the other hand, it stores far less energy than a battery of the same size,
and its voltage keeps falling as it discharges. This exercise shows these properties in the voltage waveforms of charging and discharging.

There are three things to see.

1. **A solar cell is nearly a constant-current source.** It delivers a current close to its short-circuit current (assumed about 60 mA), nearly the same as the voltage rises. Charging 1 F with 60 mA raises the voltage in a straight line by about 60 mV per second
   (ΔV (Δ is delta) = I × Δt ÷ C)
2. **Stop overcharging.** The supercapacitor is rated 5.5 V. To keep the open-circuit voltage of the solar cell (about 6 V) from being applied continuously, a 5.1 V zener diode DZ clamps it
3. **The discharge falls exponentially.** With a load of an LED and 220 Ω (ohms), the time constant is about 220 Ω × 1 F = 220 s, and the voltage falls toward the forward voltage of the LED (about 1.85 V)

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/circuit/13-solar-supercap.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Solar cell charges a supercapacitor to light an LED
parts:
  PV1: solar 2,3 2,7 l=$\mathrm{PV1}$
  M2: voltmeter 4,3 4,7 l=$\mathrm{CH2}$
  D1: schottky 4,3 7,3 1N5819
  DZ: zener 8,7 8,3 5.1V
  C1: ecap 10,3 10,7 1F
  M1: voltmeter 12,3 12,7 l=$\mathrm{CH1}$
  SW1: switch 12,3 15,3
  R1: resistor 15,3 15,5 220
  D2: led 15,5 15,7 red
  G1: ground 2,7
wires:
  - 2,3 -- 4,3
  - 2,7 -- 4,7 -- 8,7 -- 10,7 -- 12,7 -- 15,7
  - 7,3 -- 8,3 -- 10,3 -- 12,3
style:
  grid: on
  pitch: 1.2
```

</details>

- PV1 is a small solar panel (5 V class. Assumed open-circuit voltage about 6 V and short-circuit current about 60 mA. The values under a desk lamp change with the panel and the distance)
- D1 (1N5819, Schottky) blocks reverse current. When it gets dark the panel becomes just a string of diodes, and the charge in C1 tries to flow back into the panel. D1 stops that.
  Its forward voltage is about 0.3 V, lower than an ordinary silicon diode, so little of the stored voltage is lost
- DZ (5.1 V, 1 W) protects C1 from exceeding its 5.5 V rating. When C1 is full, almost all the panel current flows into DZ (about 49 mA × 5.1 V ≈ 0.25 W, less than half of the 1 W rating)
- C1 is a 5.5 V, 1 F supercapacitor. It has + and − sides, so do not plug it in reversed
- Turn SW1 on and current flows from C1 through R1 (220 Ω) into the red LED (about 13.5 mA at 5.1 V)
- CH1 is the voltage of C1, and CH2 is the voltage of the panel (before D1)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/breadboard/13-solar-supercap.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard build (the solar panel is off the board)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Scope)
    pins: [2+, 2-, 1+, 1-]
  PV:
    type: device
    at: top
    label: Solar panel PV1
    pins: ["-", "+"]
  D1: schottky b4(A) b8(K) 1N5819
  DZ: zener a10(K) -t10 5.1V
  C1: capacitor/electrolytic c12(+) -t13 1F cap=below v=5.5V
  SW1: switch c16 c19
  R1: resistor b19 b23 220
  D2: led c23(A) c26(K) red i=13.5mA vf=1.9V
wires:
  - d8 -- d10 orange
  - e10 -- e12 orange
  - d12 -- d16 orange
  - a26 -- -t26 black
  - PV.+ -- a4 red
  - PV.- -- -t2 black
  - AD.2+ -- d4 yellow
  - AD.2- -- -t6 black
  - AD.1+ -- e16 green
  - AD.1- -- -t17 black
```

</details>

- The panel sits off the board. Its + (red) goes to column 4 (`a4`) and − (black) to the upper blue rail. D1 runs from column 4 to column 8 (`b4`–`b8`; the striped side is the cathode, in column 8)
- Columns 8, 10, 12 and 16 are joined by orange wires (`d8`–`d10`, `e10`–`e12`, `d12`–`d16`). This is the node of the C1 voltage
- DZ has its cathode (stripe) in column 10 (`a10`) and its anode on the blue rail. C1 has + in column 12 (`c12`) and − on the blue rail
- After SW1 (columns 16 to 19) come R1 (`b19`–`b23`) and D2 (`c23`–`c26`), and the cathode of D2 goes to the blue rail
- Only Scope of the AD3 is used. 2+ goes to the panel + (column 4) and 1+ to the C1 voltage (column 16). 1− and 2− go to the blue rail

The largest current through the breadboard is the 60 mA of the panel, within the range of the breadboard (200 mA per hole).

## Instrument settings

The only instrument is Scope on the AD3 (the panel is the power supply). The waveform is long, so set the Scope Mode to Screen and record while the screen scrolls.

1. Empty C1 before starting. Turn SW1 on and wait until the LED goes out, then hold 100 Ω across C1 for about a minute
2. Set Scope to DC coupling, CH1 and CH2 both at 1 V/div, 0 V one division from the bottom (−4 div), time base 60 s/div. Trigger on CH1 rising at 5 mV
3. Point the panel at a desk lamp or window light, and charging starts (t = 0)
4. At 120 seconds, cover the panel with your hand or a box and turn SW1 on at the same time. Then wait until 600 seconds

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/05-power-supplies/scope/13-solar-supercap.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Charging (0–120 s), then light blocked, LED discharge
time: 60s/div
trigger: ch1 rising 5mV at -5div
ch1: {wave: "= min(5.09V, 59.5mV * max(t / 1s, 0)) * (1 - step(t - 120s)) + (1.85V + 3.24V * exp(-(t - 120s) / 220s)) * step(t - 120s)", range: 1V/div, position: -4div}
ch2: {wave: "= (min(5.09V, 59.5mV * max(t / 1s, 0)) + 0.31V) * (1 - step(t - 120s))", range: 1V/div, position: -4div}
cursors: [33.6s, 348.7s]
measure: [vmax]
notes:
  - text 90s 5.09V: DZ stops it at 5.1 V
  - text 350s 3V: C1 lights the LED
```

</details>

Fig. 3 is the ideal (calculated) screen, drawn to match the LTspice result below (the panel is an assumed model). Read it as follows.

- 0–90 s: CH1 rises almost in a straight line. At X1 (33.6 s) it is 2.0 V. The slope is about 60 mV/s, exactly the panel current ÷ 1 F. CH2 is above CH1 by the 0.3 V of D1
- After 90 s: DZ takes effect and CH1 stops at 5.09 V. The panel current now goes into DZ instead of C1
- 120 s: when the panel is covered CH2 (panel) drops to 0 V, but thanks to D1 CH1 does not. SW1 lights the LED, and CH1 falls exponentially. At X2 (348.7 s) it is 3.0 V
- About 2.3 V at 600 s. The LED becomes quite dim around 2.5 V (490 s, current 2.6 mA)

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| PV1 | Solar panel (small) | 5 V class (assumed open-circuit voltage about 6 V, short-circuit current about 60 mA) |
| D1 | Schottky diode | 1N5819 |
| DZ | Zener diode (1 W) | 5.1 V (such as 1N4733A. With a 0.5 W part, the 0.25 W when C1 is full exceeds half the rating) |
| C1 | Supercapacitor (electric double-layer capacitor) | 1 F, 5.5 V, with an ESR of 1 Ω or less (coin types often have an ESR of tens of Ω and do not suit this exercise) |
| SW1 | Slide switch | — |
| R1 | Resistor (1/4 W) | 220 Ω (loss about 32 mW at 5.1 V) |
| D2 | LED (red, 5 mm) | V<sub>F</sub> ≈ 1.85–2.0 V |
| — | Instrument | Scope on the AD3 (1+ = C1, 2+ = panel) |

The power supply is the panel; Supplies on the AD3 is not used (charging by light is the subject of this exercise).

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Charging slope (CH1, 0–60 s) | about 60 mV/s (34 s to 2.0 V) | Panel current ÷ C. The panel is close to a constant-current source |
| Time to reach 5.0 V | about 93 s | Above 4 V the panel current falls a little and the slope flattens (56 mA at 4 V) |
| Full voltage (CH1) | 5.09 V | DZ stops it short of the 5.5 V rating |
| Panel voltage (CH2, when full) | about 5.4 V | C1 + the 0.3 V forward voltage of D1 |
| LED current right after covering | 13.5 mA ((5.01 − 2.03) ÷ 220 Ω, LTspice voltages 1 s later) | C1 takes the place of a battery |
| Time to fall to 3.0 V | 229 s (after covering) | Exponential fall with a time constant of about 220 s |
| Energy stored in C1 | ½ × 1 F × 5.09² ≈ 13 J | Far less than an AA alkaline battery (thousands of J) |

To make it a garden light, add a mechanism that turns the LED on automatically by the light level (the circuit of 8-18 that uses a solar cell as a light sensor). Building it as a finished project is 12-10.

## Verification with LTspice

`sim/13-solar-supercap.cir` runs Fig. 1 for 600 seconds. From 0 to 120 s the panel is a 60 mA current source + a diode with an open-circuit voltage of 6.0 V (assumption);
at 120 s the current goes to 0 and SW1 turns on. C1 is 1 F + an ESR of 0.5 Ω, DZ is an assumption fitted to the 1N4733A as "5.1 V at 49 mA, dynamic resistance 7 Ω", and D1 is the 1N5819 model.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Times to reach 2.0 V, 4.0 V, 5.0 V | 34 s, 69 s, 93 s | 33.6 s, 68.9 s, 92.5 s | The text values are LTspice readings |
| Charging current (at 10 s and at 4 V) | 60 mA, 56 mA | 59.0 mA, 55.6 mA | Agrees |
| Full voltage | 5.09 V | 5.089 V | Agrees |
| DZ current (when full) | about 49 mA | 48.4 mA | Agrees |
| Panel voltage (when full) | about 5.4 V | 5.40 V | Agrees |
| LED current right after covering | 13.5 mA | 13.5 mA | Agrees |
| Times to fall to 3.0 V and 2.5 V | 348.7 s, 490 s | 348.7 s, 489.7 s | The text values are LTspice readings |
| Voltage at 600 s | about 2.3 V | 2.27 V | Agrees |

</details>

The discharge curve of Fig. 3 is approximated by 1.85 V + 3.24 V × e<sup>−t/220 s</sup> (the time of 3.0 V matches LTspice; at 2.5 V it is 0.05 V low).
The current of a real panel changes greatly with the light, so read the charging times again from your measured values.

## Sources

Original work.

See also: [Electric double-layer capacitor (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/電気二重層コンデンサ), [Solar cell (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/太陽電池), [Schottky barrier diode (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ショットキーバリアダイオード)
