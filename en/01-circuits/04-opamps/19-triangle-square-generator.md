---
book: circuits
chapter: 4
id: 4-19
title: Triangle and square wave generator (integrator + Schmitt)
tier: 200
source: 自作
ja: b6ab59bff2cf53ff1769762b267227d0d8be1566
---

# 4-19 Triangle and square wave generator (integrator + Schmitt)

The integrator of 4-6 put out a triangle wave when fed a square wave. The output of the Schmitt trigger of 4-8 jumped when the input went above the upper threshold,
and jumped back when it went below the lower threshold. **Feed the integrator output to the Schmitt trigger and return the Schmitt output to the integrator**, and
the two keep driving each other with no signal from outside. While the Schmitt output is High the integrator ramps down; when it jumps Low at the lower threshold, the integrator ramps up.
It is an oscillator circuit whose integrator output is a **triangle wave** and whose Schmitt output is a **square wave**, the basic form of a function generator.

In this exercise you build it with the two op amps of an MCP6002 and check that a triangle wave (±1.25 V) and a square wave (±2.5 V) of about 1 kHz come out at the same time.
The frequency is f = R2 / (4 × R1 × R × C). It is set only by R, C and the ratio of R1 and R2, and does not depend on the supply voltage.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/circuit/19-triangle-square-generator.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Integrator (U1) and Schmitt (U2) in a loop
parts:
  VP: vsource vp mid 2.5
  VN: vsource mid vm 2.5
  G1: ground 22,2.5
  R: resistor 2,4 5,4 10k
  C: capacitor 5,2 9,2 47n
  U1: opamp 7,4.38 +down
  GU1: ground 6,6
  R1: resistor 10,4.38 12,4.38 10k
  R2: resistor 12,2 17,2 20k
  U2: opamp 15,4.76 +up
  GU2: ground 14,6.5
  TRI: port 10,6.5 out
  SQ: port 19,4.76 out
points:
  vp: 21,1
  mid: 21,2.5
  vm: 21,4
wires:
  - mid -- 22,2.5
  - 5,4 -| U1.-
  - 5,4 -- 5,2
  - 9,2 -- 9,4.38
  - 6,6 |- U1.+
  - U1.out -- 9,4.38 -- 10,4.38
  - 10,4.38 -- 10,6.5
  - 12,4.38 -| U2.+
  - 12,4.38 -- 12,2
  - 17,2 -- 17,4.76
  - 14,6.5 |- U2.-
  - U2.out -- 17,4.76 -- 19,4.76
  - 17,4.76 -- 17,8 -- 2,8 -- 2,4
style:
  grid: on
  pitch: 1.2
spice:
  U1: vp=2.5 vn=-2.5
  U2: vp=2.5 vn=-2.5
```

</details>

- VP and VN at the upper right are the ±2.5 V supply. Set V+ of the AD3 Supplies to 2.5 V and V− to −2.5 V (the reason is in the parts table)
- **U1 is the integrator of 4-6** (R = 10 kΩ, C = 47 nF). While its input (SQ) is +2.5 V, TRI falls with a slope of 2.5 V / (R × C) = 5.3 V/ms; while it is −2.5 V, TRI rises with the same slope
- **U2 is a Schmitt trigger fed from the + input side** (4-8 fed the − input, so the direction is the opposite). The + input is the voltage dividing TRI and SQ through R1 (10 kΩ) and R2 (20 kΩ),
  and SQ jumps when this crosses 0 V (the − input). The thresholds are **TRI = ∓2.5 V × R1 / R2 = ∓1.25 V**
- How the loop moves: SQ is +2.5 V → TRI falls → when TRI reaches −1.25 V, SQ jumps to −2.5 V → TRI rises → at +1.25 V, SQ returns to +2.5 V
- The triangle wave goes up and down 2.5 Vpp at 5.3 V/ms, so a half period is 0.47 ms and **f = R2 / (4 × R1 × R × C) = 20 k / (4 × 10 k × 10 kΩ × 47 nF) ≈ 1.06 kHz**.
  The swing of SQ (the supply) acts equally on the slope and on the thresholds, so it cancels out of the formula
- To change the frequency, change R or C. To change the triangle amplitude, change the ratio R1 / R2 (the frequency changes with it)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/breadboard/19-triangle-square-generator.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (integrator on top, Schmitt below)
board: half
parts:
  AD3:
    type: device
    at: top
    label: AD3 (Supplies +2.5V, Scope)
    pins: [V+, GND, 2+, 1+, 1-, 2-]
  SV:
    type: device
    at: bottom
    label: AD3 (Supplies −2.5V)
    pins: [V-]
  U1: dip8 @ e12 MCP6002
  C: capacitor c14 c9 47n
  R: resistor d14 d19 10k
  R1: resistor g9 g14 10k cap=left
  R2: resistor i14 i19 20k
wires:
  - AD3.V+ -- +t2 red
  - AD3.GND -- -t3 black
  - AD3.1+ -- a19 white
  - AD3.2+ -- a13 orange
  - AD3.1- -- -t29 black
  - AD3.2- -- -t30 black
  - SV.V- -- j15 blue
  - -t1 -- -b1 black
  - a12 -- +t12 red
  - a15 -- -t15 black
  - b13 -- b9 orange
  - e9 -- f9 orange
  - e19 -- f19 white
  - h12 -- h19 white
  - j13 -- -b13 black
notes:
  - text below: Red rail +2.5V, blue rails GND (top and bottom). −2.5V goes from V− straight to pin 4
```

</details>

- AD3 V+ (+2.5 V) goes to the top red rail and GND to the top blue rail; the bottom blue rail gets GND through a black wire in column 1. **−2.5 V is not put on a rail: it goes from AD3 V− (blue) straight to pin 4 (column 15)** (as in 4-16).
  The current is about 1 mA
- The MCP6002 spans columns 12 to 15. **The circuit on the upper-block side (pin 5–7) is U1 (integrator) and the lower-block side (pin 1–3) is U2 (Schmitt).** pin 8 (column 12) gets +2.5 V through `a12 → +t12`
- **Integrator (top)**: the + input (pin 5, column 15) goes to GND through `a15 → -t15`. From the − input (pin 6, column 14), C (row c) goes to column 9 and R (row d) to column 19.
  The output TRI (pin 7, column 13) is connected to column 9 (the other end of C) by orange `b13 → b9`
- **TRI goes down**: orange `e9 → f9` takes it down to column 9 of the lower block, and R1 (row g) takes it to the + input of U2 (pin 3, column 14)
- **Schmitt (bottom)**: the − input (pin 2, column 13) goes to GND through `j13 → -b13`. R2 (row i) sits between column 14 and column 19, and the output SQ (pin 1, column 12) goes to column 19 by white `h12 → h19`.
  Column 19 goes up to the upper block by white `e19 → f19` and becomes the other end of R (the integrator input)
- Scope 1+ (white) goes to column 19 for SQ (`a19`), and 2+ (orange) to column 13 for TRI (`a13`)

## Instrument settings

Use the Scope of the Analog Discovery 3 (AD3) as the oscilloscope. This exercise shows a triangle wave and a square wave of about 1 kHz side by side, far lower than 10 MHz.
No input signal is needed (W1 is not used). Oscillation starts when the power is turned on.

| Setting | Value |
| --- | --- |
| Supplies | V+ 2.5 V, V− −2.5 V |
| Scope CH1 (SQ, column 19) | DC, 1 V/div |
| Scope CH2 (TRI, column 13) | DC, 500 mV/div |
| Time | 200 µs/div (two periods of 1 kHz) |
| Trigger | CH1, rising edge, 0 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/scope/19-triangle-square-generator.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CH2 falls while CH1 is High and rises while Low
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: square 1.04kHz 2.475V, range: 1V/div}
ch2: {wave: ch1 | integrate 470us | invert, range: 500mV/div}
cursors: [0, 481us]
measure: [vpp, freq]
```

</details>

In Fig. 3, CH1 (SQ) is a ±2.5 V (5 divisions) square wave and CH2 (TRI) a ±1.25 V (5 divisions) triangle wave. Cursor X1 (0 µs) is the moment SQ rises, and TRI is exactly at the upper threshold, +1.25 V.
X2 (481 µs) is the moment SQ falls, and TRI is at the lower threshold, −1.25 V. ΔX (Δ is delta) is a half period (481 µs), and the frequency is 1.04 kHz (drawn with the LTspice value).
While SQ is High, TRI falls, and while it is Low, TRI rises (because the integrator inverts).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1, U2 | Op amps (the two in one MCP6002; rail-to-rail) | MCP6002 |
| R | Resistor (integrator) | 10 kΩ |
| C | Film capacitor (integrator) | 47 nF |
| R1 | Resistor (Schmitt, input side) | 10 kΩ |
| R2 | Resistor (Schmitt feedback; R1 / R2 sets the triangle amplitude) | 20 kΩ |
| — | Power supply | ±2.5 V (AD3 Supplies; V+ = +2.5 V, V− = −2.5 V). **It is not ±5 V because the supply voltage of the MCP6002 is limited to 6 V.** The output swings from supply to supply (rail-to-rail), so the square wave heights are an even ±2.5 V and the triangle wave is centered on 0 V |
| — | Instrument | AD3 Scope 1+/2+ (SQ and TRI), multimeter |

Built with an LM358, the output swings only up to V+ − 1.5 V at the top but close to V− at the bottom, so the upper and lower heights of the square wave differ.
The thresholds and the slopes differ between up and down, the triangle wave shifts away from 0 V, and the duty cycle of the square wave moves away from 50 %.

## Values to check

The values in the table are calculated values and LTspice readings. Read the frequency with Frequency in the Scope Measurements.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| SQ height | ±2.5 V (4.95 Vpp) | rail-to-rail output, about 25 mV inside the supply |
| TRI peak and valley | ±1.25 V (2.5 Vpp) | threshold = ±2.5 V × R1 / R2 |
| TRI slope | about 5.3 V/ms | 2.5 V / (R × C) |
| frequency | about 1.06 kHz (calculated), 1.04 kHz (LTspice) | f = R2 / (4 R1 R C). It is a little lower because SQ takes about 8 µs to jump at the MCP6002 slew rate (0.6 V/µs) |
| SQ duty cycle | 50 % | because the upper and lower heights are equal |
| frequency with C changed to 100 nF | about 0.5 kHz | f is inversely proportional to C |
| TRI with R2 changed to 39 kΩ | ±0.64 V, frequency about 2.1 kHz | the amplitude is proportional to R1 / R2 and the frequency to R2 / R1 |

Pass the triangle wave through a circuit that rounds its peaks with diodes and you get a wave close to a sine wave. Commercial function generator ICs (such as the ICL8038) also make a triangle wave and a square wave by charging and discharging a capacitor and switching thresholds, then shape it into a sine wave.

## Verification with LTspice

`sim/19-triangle-square-generator.cir` runs Fig. 1 as a 20 ms transient analysis and reads the last 10 ms (the initial value of TRI is set to 1 V to start it).
The op amp is a simple one-pole model (GBW 1 MHz, slew rate 0.6 V/µs, output up to 25 mV from the supply). It is an **assumption** modeled on the MCP6002, not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| SQ height | ±2.5 V | ±2.475 V | Match |
| TRI peak and valley | ±1.25 V | +1.256 V, −1.256 V | Match |
| period | about 0.94 ms (calculated) | 0.963 ms (1.04 kHz) | Close (2 % longer because of the slew rate) |
| half period | about 0.47 ms | 0.481 ms (duty cycle 50 %) | Close (same reason) |
| SQ rise (−2 V to +2 V) | about 7 µs | 6.7 µs | Match (4 V / 0.6 V/µs) |

</details>

## Sources

Original work.

See also: [Function generator (Wikipedia)](https://en.wikipedia.org/wiki/Function_generator), [Microchip MCP6002 datasheet](https://ww1.microchip.com/downloads/en/DeviceDoc/MCP6001-1R-1U-2-4-1-MHz-Low-Power-Op-Amp-DS20001733L.pdf)
