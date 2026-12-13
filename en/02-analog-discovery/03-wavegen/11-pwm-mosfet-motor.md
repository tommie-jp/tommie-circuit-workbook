---
book: analog-discovery
chapter: 3
id: 3-11
title: A motor through a MOSFET with a PWM waveform
tier: 200
source: 自作 (回路は回路の教科書の 7-2。計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: ee19c0b0c2f957b871f6d2559681711c68afba6b
---

# 3-11 A motor through a MOSFET with a PWM waveform

Use the Wavegen W1 as a PWM (pulse-width modulation) signal source and run a small DC motor through a MOSFET (2N7000).
The circuit is the same as 7-2 of the circuits book. Here the **settings on the signal source side** are worked out:
making a 0 V / 5 V square wave with Amplitude and Offset, changing the duty cycle with Symmetry,
the sound of the motor changing with the frequency, and the pitfall of the gate half opening because of **the output voltage when the Wavegen is stopped**.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/circuit/11-pwm-mosfet-motor.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 W1 PWM switches the MOSFET (CH2 is the Q1 drain)
parts:
  R3: resistor 11,1 11,3 15
  B1: battery 11,3 11,5 5
  M1: motor 5,1 5,3
  D1: diode 7,3 7,1 1N4001
  Q1: nmos-e 5,3.81 2N7000
  R1: resistor 1,4 3,4 100
  R2: resistor 3,4 3,6 10k
  PWM: square 1,4 1,6 5 l=$\mathrm{W1}$
  G1: ground 5,6
  G2: ground 3,6
  G3: ground 1,6
  G4: ground 11,5
  M2: voltmeter 9,3 9,5 l=$\mathrm{CH2}$
  G5: ground 9,5
wires:
  - 5,1 -- 7,1 -- 11,1
  - 5,3 -- 7,3 -- 9,3
  - 5,3 -- Q1.D
  - Q1.S -- 5,6
  - 3,4 -| Q1.G
style:
  pitch: 1.2
```

</details>

- W1 puts out a 0 V / 5 V square wave and switches the gate of Q1 through R1 (100 Ω). R2 (10 kΩ) is a pull-down that pulls the gate to GND
- B1 is an external 5 V power supply (an AC adapter or a bench power supply). The motor current is about 0.16 A (0.8 W) when stalled (shaft held still).
  To protect the AD3 from the back EMF and the inrush current of the motor, the AD3 is used only for W1 and the Scope
- R3 (15 Ω, 1 W) keeps the stall current inside the 0.2 A continuous rating of the 2N7000. D1 (1N4001) carries the back EMF at the moment of turn-off.
  How the values are chosen is in 7-2 of the circuits book

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/breadboard/11-pwm-mosfet-motor.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Motor and MOSFET (W1/1+ PWM, 2+ drain)
board: half
parts:
  R3: resistor/half d2 d5 15
  D1: diode b5(K) b8(A) 1N4001
  R2: resistor b9 b12 10k
  R1: resistor d9 d14 100
  Q1: transistor h8(D) h9(G) h10(S) 2N7000
  PSU:
    type: device
    at: top
    label: 5 V supply (AC adapter etc.)
    pins: ["+", "-"]
  MTR:
    type: device
    at: top
    label: DC motor RF-300CA
    pins: [M+, M-]
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [2+, W1, 1+, 1-, 2-, GND]
wires:
  - PSU.+ -- +t1 red
  - PSU.- -- -t3 black
  - +t2 -- a2 red
  - MTR.M+ -- a5 brown
  - MTR.M- -- a8 orange
  - a12 -- -t12 black
  - e8 -- f8 orange
  - e9 -- f9 green
  - j10 -- -b10 black
  - -t27 -- -b27 black
  - AD.W1 -- e14 yellow
  - AD.1+ -- c14 blue
  - AD.2+ -- j8 green
  - AD.1- -- -b17 black
  - AD.2- -- -b19 black
  - AD.GND -- -b21 black
```

</details>

- The layout is the same as Fig. 2 of 7-2 in the circuits book. W1 (yellow) and 1+ (blue) go to column 14 at the right end of R1, and 2+ (green) to column 8 at the drain of Q1
- Insert Q1 (2N7000) with its flat face toward the back (the row a side). Columns 8, 9 and 10 of row h are D, G and S.
  **Check on the real part: the 2007 onsemi figure shows S G D, while the 2022 table shows D G S, and they disagree. The pin names in the figures of this book follow the 2007 version (S G D). Check the real part with a multimeter**
- The − of the external power supply and the AD3 GND are made common by joining the top and bottom − rails at column 27

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| M1 | DC motor (a low-current type) | Mabuchi RF-300CA-11440 (0.7–5.0 V. At 2 V, 0.018 A with no load and 0.17 A stalled) |
| R3 | Resistor (limits the motor current, 1 W) | 15 Ω |
| Q1 | N-channel MOSFET | 2N7000 |
| D1 | Rectifier diode (flyback) | 1N4001 |
| R1 | Resistor (gate series) | 100 Ω |
| R2 | Resistor (gate pull-down) | 10 kΩ |
| B1 | Power supply | 5 V AC adapter or bench power supply (to protect the AD3 from the back EMF and inrush current of the motor. About 0.16 A stalled) |
| — | Instrument and PWM signal source | Analog Discovery 3 W1 and Scope (1+ = PWM, 2+ = drain of Q1) |

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1: Square, Frequency 1 kHz, **Amplitude 2.5 V, Offset 2.5 V** (swings 0 V to 5 V), **Symmetry 25 %** (the duty cycle. Change it to 50 and 75 %) |
| Scope | CH1 and CH2 both DC coupled, Range 1 V/div, position −3 div (0 to 5 V over 5 divisions), Time 500 µs/div. Trigger CH1 rising edge, 2.5 V. Show Duty and Frequency (CH1) and Average (CH2) in Measure |

Amplitude is the swing above and below Offset (3-1), so 2.5 V ± 2.5 V gives 0 V to 5 V.
5 V is inside the ±5 V output range of the Wavegen. The amplitude exceeds ±1.25 V, so W1 puts it out on the 10 Vpp range (resolution 665 µV) (specification).
The current into the gate is only 5 V ÷ 10 kΩ = 0.5 mA through R2 plus the charging and discharging of the gate capacitance, far below the 30 mA limit of W1 (3-5).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/03-wavegen/scope/11-pwm-mosfet-motor.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 25 % duty, drain (CH2) at 0.2 V while CH1 is 5 V
time: 500us/div
trigger: ch1 rising 2.5V
ch1: {wave: pulse 1kHz 2.5V offset 2.5V duty 25%, range: 1V/div, position: -3div}
ch2: {wave: "ch1 | invert | offset 5V | gain 0.96 | offset 200mV", range: 1V/div, position: -3div}
measure: [duty, freq, avg]
```

</details>

The 0.2 V on CH2 during ON is an estimate from the 4.5 Ω on-resistance of the 2N7000 with a running current of a few tens of mA (rough guide), not a measurement.
At the moment of turn-off D1 carries the back EMF, so the drain goes briefly about 0.8 V above 5 V (not drawn in Fig. 3).

## Values to check

Calculated values. The average voltage across the motor and R3 together reads from the CH2 Average as 5 V − (CH2 average).

| Symmetry | CH1 Duty | CH2 Average (rough guide) | Average across motor and R3 | Rotation |
| --- | --- | --- | --- | --- |
| 25 % | 25 % | 3.80 V (= 0.75 × 5 + 0.25 × 0.2) | 1.20 V | slow |
| 50 % | 50 % | 2.60 V | 2.40 V | about half |
| 75 % | 75 % | 1.40 V | 3.60 V | fast |

| What to try | What to expect | What it shows |
| --- | --- | --- |
| Frequency from 1 kHz → 20 kHz | the whining sound almost disappears and the rotation stays about the same | the rotation is set roughly by the average voltage. 20 kHz is the edge of the audible range (about 20 Hz–20 kHz). The current keeps circulating through D1 and the motor during OFF, so the motor current flattens without breaks and the current drawn from the power supply falls (LTspice below) |
| Lower Frequency to 20 Hz | the rotation becomes jerky | one period of 50 ms approaches the mechanical time constant of the motor, so the rotation is no longer smoothed |
| Press **Stop** while running | W1 may stay at the voltage set before stopping (depends on the Idle setting. **Not verified**) | if it stays at Offset 2.5 V, the gate is at 2.5 V |
| Gate left at 2.5 V (stalled) | the 2N7000 opens only halfway and, in the worst case, turns about 0.23 W into heat | V<sub>GS(th)</sub> varies from 0.8 to 3 V, so 2.5 V is a voltage at which it "may open". See the LTspice table below |

The voltage after Stop is set by the Wavegen Idle choice (3-6). When using it as a PWM source, choose the setting that gives 0 V on Stop and
**after pressing Stop, check on CH1 that it has returned to 0 V**. The R2 pull-down protects against the W1 wire coming loose;
it does not help when W1 keeps putting out 2.5 V (the W1 output impedance is nearly 0 Ω).

## Verification with LTspice

`sim/11-pwm-mosfet-motor.cir` and `sim/11-pwm-mosfet-motor-idle.cir` use the same model as the deck of 7-2 in the circuits book (stalled = back EMF 0, winding 11.8 Ω and 1 mH assumed,
the 2N7000 approximated as 4.5 Ω at V<sub>GS</sub> = 4.5 V), plus the case with the gate at 2.5 V DC. D1 is placed across the motor alone, as in Fig. 1. Not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Maximum stall current (100 %) | about 0.16 A | 0.161 A | Match |
| Drain peak at turn-off | 5 V + about 0.8 V | 5.83 V | Match |
| Average stalled motor current (1 kHz, 25 / 50 / 75 %) | 0.25, 0.5, 0.75 × 0.16 A = 40, 80, 120 mA | 42, 82, 122 mA | Match (proportional to the duty cycle. Slightly more, because of the part that circulates through D1 at the start of OFF) |
| Average motor current at 20 kHz (25 / 50 / 75 %) | about the same | 38, 91, 128 mA | Match (within 10 % of 1 kHz). The average power supply current falls to 12, 53, 106 mA (35, 75, 116 mA at 1 kHz). These are values for the model with the shaft held; with the motor running it is **not verified** |
| Q1 with the gate at 2.5 V (V<sub>GS(th)</sub> = 2.1 / 1.2 / 0.8 V) | about 0.23 W at most | 6.8 mA, 0.03 W / 77 mA, 0.23 W / 130 mA, 0.20 W | Match. Inside the 0.4 W power dissipation of the 2N7000, but it keeps warming |

</details>

## Sources

Original work. The circuit is 7-2 of the circuits book (PWM for a DC motor). The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Wavegen section); the output range, ranges and current are from
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf).
V<sub>GS(th)</sub> (0.8–3 V) and the on-resistance of the 2N7000 are from the [Vishay 2N7000 datasheet](https://www.vishay.com/docs/70226/70226.pdf).
