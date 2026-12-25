---
book: circuits
chapter: 4
id: 4-17
title: Comparator IC (LM393, open collector)
tier: 200
source: 自作
era: 今
ja: 0235764a6fb9708132a7d622514338ff53fd1842
---

# 4-17 Comparator IC (LM393, open collector)

4-4 and 4-8 used an op amp (LM358) as a comparator. An op amp is made to be used with negative feedback,
so its output is slow to come out of saturation: on the LM358 the output takes about 10 µs to move from 0 V to 3.5 V (slew rate 0.3 V/µs).
**An IC made only for comparing (a comparator)** is designed to be used without feedback, and the response time of the LM393 is about 1.3 µs (typical value in the datasheet).
The other difference is the form of the output. The LM393 output is **open collector** (only the collector of the output transistor comes out;
it can pull down to GND but cannot lift up to +). Making it High is the job of an external **pull-up resistor**.

An output that uses a pull-up has these properties.

- **You choose the High voltage by where the pull-up goes.** Even with a 5 V supply, a pull-up to 3.3 V hands the signal to 3.3 V logic (level shifting)
- Outputs can be tied directly together (**wired AND**: Low if any one is Low). The window comparator of 4-18 uses this
- The falling edge is fast because the transistor pulls it down, but **the rising edge is set by how fast the pull-up resistor charges the wiring capacitance**

In this exercise you compare with 2.5 V using one half of an LM393, and check on the oscilloscope that the output rise is delayed by the time constant pull-up resistor × capacitance while the fall is fast.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/circuit/17-lm393-open-collector.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 LM393 compares with 2.5 V (open collector + pull-up)
parts:
  VCC: vcc 4,1 5V
  R1: resistor 4,1 4,4 10k
  R2: resistor 4,4 4,6 10k
  GR2: ground 4,6
  W1: square 2,7 2,9 0.5 l=$\mathrm{W1}$
  GW: ground 2,9
  U1: opamp 9,4.38 +up LM393
  Rpu: resistor 12,1 12,4.38 10k
  CL: capacitor 14,4.38 14,6.4 1n
  GCL: ground 14,6.4
  OUT: port 16,4.38 out
wires:
  - 4,1 -- 12,1
  - 4,4 -| U1.+
  - 2,7 -- 6,7
  - 6,7 |- U1.-
  - U1.out -- 12,4.38 -- 14,4.38 -- 16,4.38
style:
  grid: on
  pitch: 1.2
spice:
  U1: vp=5 vn=0
```

</details>

- U1 is one half of an LM393 (drawn with the same triangle as an op amp). The supply is a single 5 V supply, and the working input range of the LM393 is from GND to 5 V − 1.5 V = 3.5 V (25 °C)
- **The + input is the 2.5 V reference** (R1 and R2, a voltage divider of 10 kΩ and 10 kΩ). W1 (a square wave of ±0.5 V around 2.5 V, 1 kHz) goes to the − input.
  When the − input goes above 2.5 V, the output transistor turns on and the output is Low; when it goes below, the transistor turns off and the output is High
- **Rpu (10 kΩ) makes the High.** While Low, 5 V / 10 kΩ = 0.5 mA flows in Rpu and the LM393 sinks it (it can sink 21 mA, typical value)
- **CL (1 nF) stands in for the capacitance of the wiring and of the input of the next circuit.** On the rising edge the output approaches 5 V with τ (tau) = Rpu × CL = 10 µs.
  On the falling edge the LM393 output transistor discharges CL with several mA or more, so it takes less than 1 µs
- The triangle in the figure is the same as an op amp, but the output has only two states: "pull down to GND" or "let go". So **without a pull-up resistor it never goes High**

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/breadboard/17-lm393-open-collector.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (fix the inputs of the unused half)
board: half
parts:
  AD3:
    type: device
    at: bottom
    label: AD3 (Supplies 5V, W1, Scope)
    pins: [V+, GND, 2+, W1, 1+, 1-, 2-]
  U1: dip8 @ e12 LM393
  R1: resistor g14 g19 10k cap=right
  R2: resistor h14 h9 10k cap=right
  Rpu: resistor g12 g6 10k cap=above
  CL: capacitor i12 i8 1n
wires:
  - AD3.V+ -- +b2 red
  - AD3.GND -- -b3 black
  - AD3.2+ -- j12 green
  - AD3.W1 -- j13 yellow
  - AD3.1+ -- j16 yellow
  - AD3.1- -- -b22 black
  - AD3.2- -- -b23 black
  - +b1 -- +t1 red
  - -b4 -- -t4 black
  - j15 -- -b15 black
  - a12 -- +t12 red
  - a14 -- +t14 red
  - a15 -- -t15 black
  - j19 -- +b19 red
  - j9 -- -b9 black
  - j6 -- +b6 red
  - j8 -- -b8 black
  - i13 -- i16 yellow
notes:
  - text below: Top and bottom, red rail +5V, blue rail GND (single supply)
```

</details>

- A single 5 V supply. The AD3 is placed below: V+ goes to the bottom red rail and GND to the bottom blue rail. A red wire in column 1 and a black wire in column 4 carry them to the top rails. The current is about 1 mA, within the rough guide for the USB-powered Supplies (1 W for the two rails, 200 mA at 5 V)
- The LM393 spans columns 12 to 15. **The circuit on the lower-block side (pin 1–3) is used.** pin 8 (column 12) gets +5 V through `a12 → +t12`, and pin 4 (column 15) goes to GND through `j15 → -b15`
- **The unused circuit on the upper-block side (pin 5–7)** has its + input (pin 5, column 15) fixed to GND and its − input (pin 6, column 14) fixed to +5 V. Its output settles Low,
  and floating inputs cannot make the output move on its own (oscillate and shake the supply). The output (pin 7) is connected to nothing, so no current flows
- **The 2.5 V reference**: R1 (row g) goes from the + input (pin 3, column 14) to column 19, and column 19 gets +5 V through `j19 → +b19`. R2 (row h) goes from column 14 to column 9, and column 9 goes to GND through `j9 → -b9`
- W1 (yellow) goes to the − input (pin 2, column 13) at `j13`. The yellow wire `i13 → i16` brings it out to column 16, where Scope 1+ goes in
- **Output (pin 1, column 12)**: Rpu (row g) goes to column 6, and column 6 gets +5 V through `j6 → +b6`. CL (row i) sits between column 12 and column 8, and column 8 goes to GND through `j8 → -b8`. Scope 2+ (green) is at `j12`

## Instrument settings

Use the Scope of the Analog Discovery 3 (AD3) as the oscilloscope. This exercise reads rise and fall times of a few µs to a few tens of µs, far slower than 10 MHz.
W1 is a 1 kHz square wave (2.0 V to 3.0 V). CH1 watches the − input and CH2 the output. Trigger at the moment the input falls (the moment the output rises) and zoom in.

| Setting | Value |
| --- | --- |
| Wavegen W1 | Square, 1 kHz, amplitude 0.5 V, offset 2.5 V (2.0 V to 3.0 V) |
| Scope CH1 (− input, column 16) | DC, 1 V/div |
| Scope CH2 (output, column 12) | DC, 1 V/div |
| Time | 5 µs/div. Put the trigger point 1 division from the left |
| Trigger | CH1, falling edge, 2.5 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/scope/17-lm393-open-collector.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Input below 2.5 V, CH2 rises slowly with 10 µs
time: 5us/div
trigger: ch1 falling 2.5V at -4div
ch1: {wave: = 3V - 1V * step(t), range: 1V/div, position: -3div}
ch2: {wave: = 5V * step(t - 1.3us) * (1 - exp(-(t - 1.3us) / 10us)), range: 1V/div, position: -3div}
cursors: [2.35us, 24.3us]
measure: [vmax, vmin]
```

</details>

Fig. 3 shows the input falling from 3.0 V to 2.0 V at t = 0. The output starts to rise after the LM393 response time (about 1.3 µs) and approaches 5 V on an exponential curve with a time constant of 10 µs.
Cursors X1 (2.35 µs) and X2 (24.3 µs) are where the output passes 0.5 V (10 %) and 4.5 V (90 %). The gap between them is the rise time, 2.2 × τ = 22 µs.
Trigger again on the rising edge (of the input) with the same settings and the output drops from 5 V to 0 V within one division: the fall is much faster.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Comparator (one of two in the package; the other has its inputs fixed) | LM393 |
| R1, R2 | Resistors (2.5 V reference) | 10 kΩ each |
| Rpu | Resistor (pull-up) | 10 kΩ (swap for 1 kΩ to compare) |
| CL | Ceramic capacitor (stands in for the capacitance of the wiring and the next input) | 1 nF |
| — | Signal source | 1 kHz square wave (2.0 V to 3.0 V) |
| — | Power supply | 5 V (V+ of the AD3 Supplies) |
| — | Instrument | AD3 W1 (signal source), Scope 1+/2+ (− input and output), multimeter |

## Values to check

The values in the table are calculated values and LTspice readings (the response time is an **assumption** of 1.3 µs, the typical value in the datasheet).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| + input (reference) | 2.50 V | a voltage divider of 10 kΩ and 10 kΩ |
| output Low | about 0.01 V (Rpu 10 kΩ) | it sinks only 0.5 mA, so the voltage across the transistor is very small |
| output High | 5.0 V | exactly the voltage the pull-up goes to |
| rise (10 % to 90 %, Rpu 10 kΩ) | about 22 µs | 2.2 × Rpu × CL |
| fall (90 % to 10 %) | 1 µs or less | the transistor discharges CL directly |
| from the input falling to the output reaching 2.5 V | about 8 µs | response time 1.3 µs + 0.69 × τ |
| rise with Rpu at 1 kΩ | about 2.2 µs | 10 times faster, but it sinks 5 mA while Low, and the Low voltage rises to 0.13 V |
| High with the pull-up going to 3.3 V | 3.3 V | a 5 V circuit can hand the signal to a 3.3 V microcontroller (level shifting) |

Choose the pull-up resistor as a trade-off between speed (small resistance) and supply current (large resistance). For one microcontroller input, 4.7 kΩ–10 kΩ is common.

## Verification with LTspice

`sim/17-lm393-open-collector.cir` runs Fig. 1 as a transient analysis with Rpu at two values, 10 kΩ and 1 kΩ.
The LM393 is a behavioral model (the input difference decides 0 / 1, response time about 1.3 µs, and an open-collector output that pulls to GND through 27 Ω). It is an **assumption** built from the typical values in the datasheet, not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| output Low (Rpu 10 kΩ / 1 kΩ) | about 0.01 V / 0.13 V | 0.013 V / 0.131 V | Match |
| output High | 5.0 V | 5.000 V | Match |
| rise (Rpu 10 kΩ / 1 kΩ) | about 22 µs / 2.2 µs | 22.0 µs / 2.20 µs | Match |
| fall | 1 µs or less | 0.07 µs | Match (set by the 27 Ω of the model; the real part is set by the current it can sink and is a little slower) |
| until the output reaches 2.5 V (Rpu 10 kΩ) | about 8 µs | 8.25 µs | Match |
| current sunk while Low (Rpu 10 kΩ / 1 kΩ) | 0.5 mA / 5 mA | 0.50 mA / 4.87 mA | Match |

</details>

## Sources

Original work.

See also: [TI LM393 datasheet](https://www.ti.com/lit/ds/symlink/lm393.pdf), [Open collector (Wikipedia)](https://en.wikipedia.org/wiki/Open_collector), [Comparator (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/コンパレータ)
