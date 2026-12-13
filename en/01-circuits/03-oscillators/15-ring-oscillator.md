---
book: circuits
chapter: 3
id: 3-15
title: Ring oscillator (3 inverter stages)
tier: 200
source: 自作
ja: 03bad7f10bf6d9cd70ed8c0f589fb6651f159311
---

# 3-15 Ring oscillator (3 inverter stages)

Connect **an odd number of inverters (NOT) in a ring** and it oscillates by itself. If the output of the first stage is High, the second stage is Low and the third is High,
and that output comes back to the input of the first stage and makes it Low. It cannot settle in any state, and the change keeps going around the ring. This is a ring oscillator.
With an even number, going once around the ring just brings the same direction back, and it stops (it becomes a latch).

- **The period is set by the total delay**: let t<sub>d</sub> be the time a change takes to pass one stage (the propagation delay) and N the number of stages. One period is the change going around the ring twice (High→Low→High), so
  T = 2 × N × t<sub>d</sub>, f = 1 / (2N t<sub>d</sub>)
- **A ring of the IC alone is too fast**: the propagation delay of the CD4069UB at 5 V is typically 55 ns, 110 ns maximum (datasheet, 50 pF load). Three stages alone give f ≈ 1 / (6 × 55 ns) ≈ 3 MHz.
  The 74HC04 is typically 9 ns near 5 V, so about 18 MHz, beyond the range of the breadboard (3 MHz or less). The delay inside the IC varies with the part and the temperature, so the frequency is not well defined
- **Put an R and a C in each stage to set the delay**: the output of a stage charges C (1 nF) through R (10 kΩ; Ω is ohm), and that voltage is the input of the next stage.
  The time for the voltage of C to cross the threshold of the next stage (half the supply, 2.5 V) is about 100 times the delay of the IC, and the frequency is set by R and C

In this exercise you build a ring oscillator with R and C from three inverters of a CD4069UB, and measure the frequency and the delay of one stage on the oscilloscope.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/03-oscillators/circuit/15-ring-oscillator.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Ring oscillator (3 CD4069UB stages, R and C each)
parts:
  U1A: not 3,3 CD4069UB
  R1: resistor 4,3 6,3 10k
  C1: capacitor 6,3 6,5 1n
  G1: ground 6,5
  M1: voltmeter 4,4 4,6 l=$\mathrm{CH1}$
  G2: ground 4,6
  M2: voltmeter 10,4 10,6 l=$\mathrm{CH2}$
  G3: ground 10,6
  U1B: not 9,3 CD4069UB
  R2: resistor 10,3 12,3 10k
  C2: capacitor 12,3 12,5 1n
  G4: ground 12,5
  U1C: not 14,3 CD4069UB
  R3: resistor 15,3 17,3 10k
  C3: capacitor 17,3 17,5 1n
  G5: ground 17,5
wires:
  - U1A.out -- 4,3
  - 4,3 -- 4,4
  - 6,3 -- U1B.in
  - U1B.out -- 10,3
  - 10,3 -- 10,4
  - 12,3 -- U1C.in
  - U1C.out -- 15,3
  - 17,3 -- 18,3
  - 18,3 -- 18,7
  - 18,7 -- 1,7
  - 1,7 -- 1,3
  - 1,3 -- U1A.in
notes:
  - text 9,7.6 small: "PIN 14 (VDD) to +5V, PIN 7 (VSS) and PIN 9, 11, 13 to GND"
style:
  grid: on
```

</details>

- Fig. 1 shows the three inverters U1A, U1B, U1C (inside the same CD4069UB) and R1–R3 and C1–C3 of each stage. The wire after C3 runs around the bottom back to the input of U1A, closing the ring
- The CD4069UB is an unbuffered inverter (UB), so its output does not misbehave easily even when the input changes slowly. The 74HC04 (buffered) requires input transitions within 500 ns at 4.5 V
  (recommended operating conditions in the datasheet), so it is not suited to the inputs of this exercise, which take several µs (µ is micro) to change
- CH1 is the output of the first stage (pin 2), CH2 is the output of the second stage (pin 4)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/03-oscillators/breadboard/15-ring-oscillator.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard build (R to next column, C down)
board: half
parts:
  AD:
    type: device
    at: top
    label: AD3 Supplies 5V
    pins: [V+, GND]
  SC:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [1-, 1+, 2+, 2-]
  U1: dip14 @ e12 CD4069UB
  R1: resistor g13 g14 10k cap=left
  C1: capacitor j14 -b14 1n
  R2: resistor g15 g16 10k cap=right
  C2: capacitor j16 -b16 1n
  R3: resistor i17 i12 10k cap=right
  C3: capacitor j12 -b12 1n
wires:
  - AD.V+ -- +t2 red
  - AD.GND -- -t3 black
  - -t1 -- -b1 black
  - +t12 -- a12 red
  - a13 -- -t13 black
  - a15 -- -t15 black
  - a17 -- -t17 black
  - j18 -- -b18 black
  - SC.1+ -- j13 orange
  - SC.2+ -- j15 green
  - SC.1- -- -b10 black
  - SC.2- -- -b20 black
```

</details>

In Fig. 2 the CD4069UB sits across the gap in columns 12–18 (notch to the left, pin 1 at the lower left, `f12`). The three inverters on the lower side are used (pins 1→2, 3→4, 5→6).

- The power comes from Supplies of the AD3 (V+ set to 5 V). Pin 14, VDD (`e12`), goes to the upper + rail, and pin 7, VSS (`f18`), to the lower − rail. The upper and lower − rails are joined in column 1
- **Tie the inputs of the unused inverters (pins 9, 11, 13) to GND** (black wires to the upper − rail). Left floating, an input sits at an in-between voltage, and the current rises or the output wobbles. The outputs (pins 8, 10, 12) are left unconnected
- R1 (`g13`–`g14`) goes from the column of pin 2 to the column of pin 3, and R2 (`g15`–`g16`) from pin 4 to pin 5, each bridging to the next column. R3 (`i17`–`i12`) returns from pin 6 to pin 1
- C1–C3 stand vertically from the input column of each stage (columns 14, 16, 12) to the lower − rail
- Scope 1+ (orange) goes to the column of pin 2 (`j13`), 2+ (green) to the column of pin 4 (`j15`). 1− and 2− go to the lower − rail

## Instrument settings

Use Scope of the AD3 as the oscilloscope. This exercise looks at the period of a 31 kHz square wave and at the delay from stage to stage, far slower than 10 MHz.

| Setting | Value |
| --- | --- |
| Scope CH1 (output of the first stage, pin 2) | DC, 2 V/div, 0 V at the center |
| Scope CH2 (output of the second stage, pin 4) | DC, 2 V/div, 0 V at the bottom edge |
| Time | 10 µs/div (about 3 periods in 100 µs) |
| Trigger | CH1, rising, 2.5 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/03-oscillators/scope/15-ring-oscillator.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Stage 1 (CH1), stage 2 (CH2), ~31 kHz, 5.4 µs late
time: 10us/div
trigger: ch1 rising 2.5V
ch1: {wave: square 30.98kHz 2.4V offset 2.5V, range: 2V/div, position: 0div}
ch2: {wave: ch1 | delay 5.38us | invert | offset 5V, range: 2V/div, position: -4div}
cursors: [0, 5.38us]
measure: [freq, vmax, vmin, duty]
```

</details>

Fig. 3 is an expected waveform drawn from the LTspice values, not a measurement. CH2 falls 5.4 µs (the cursor spacing) after CH1 rises. This is the delay of one stage, t<sub>d</sub>, and
6 times it (32.3 µs) is one period. The output is High and Low 50 % each. The two waves use the same scale (2 V/div); only the 0 V position is shifted up and down so that they do not overlap.

Look between R and C (the input of each stage, for example the column of pin 3) with CH2, and you see not a square wave but a wave that rises and falls along exponential curves between 1.0 V and 4.0 V.
It is 1.5 V above and below the threshold of 2.5 V, and it turns around the moment the next stage switches.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | CMOS inverter (unbuffered, 6 circuits) | CD4069UB |
| R1, R2, R3 | Resistor | 10 kΩ |
| C1, C2, C3 | Ceramic capacitor | 1 nF (102) |
| — | Power supply | 5 V (V+ of Supplies on the AD3) |
| — | Instrument | Scope 1+/2+ of the AD3 |

## Values to check

The delay of one stage is the time for the voltage of C, charging from 1.0 V (where the previous switch happened) toward the output's 4.9 V, to reach the threshold of 2.5 V.
With the time constant τ (tau) = 11 µs of C and 11 kΩ, which is R plus the output resistance of the IC (about 1 kΩ, an assumption):

t<sub>d</sub> ≈ τ × ln((4.9 − 1.0) / (4.9 − 2.5)) = 11 µs × ln(1.63) ≈ **5.3 µs**, f = 1 / (6 × 5.3 µs) ≈ **31 kHz**

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Oscillation frequency (CH1) | about 31 kHz | 1 / (2 × 3 × t<sub>d</sub>). One hundredth of a ring of the IC alone (about 3 MHz) |
| Delay of one stage (rising edge of CH1 to falling edge of CH2) | about 5.4 µs | Set by R and C. One sixth of the period |
| High fraction of the output | about 50 % | All three stages have the same R and C, so rising and falling take the same time |
| Swing at the input of each stage (between R and C) | about 1.0–4.0 V | The same amount above and below the threshold (2.5 V) |
| With C1–C3 changed to 2.2 nF | about 14 kHz | The frequency is inversely proportional to C (2.2 times C gives 1/2.2) |

The threshold of the CD4069UB is near half the supply and differs a little from part to part, so the frequency may be off by about 10 % (rough guide). With five stages (add two inverters),
the frequency becomes 3/5. While the input of a CD4069UB is near half the supply, current flows inside from the supply to GND, so the supply current of this circuit is higher than when it is quiet (a few mA as a rough guide).

## Verification with LTspice

`sim/15-ring-oscillator.cir` runs Fig. 1 as a transient analysis, and the frequency, High fraction, delay of one stage and swing at each point were read.
The CD4069UB is a behavioral model (threshold 2.5 V, gain about 25, output resistance 1 kΩ, input capacitance 10 pF) placed from the datasheet values; it is an assumption, not a measurement.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Frequency (C 1 nF) | about 31 kHz | 30.98 kHz | Agrees |
| Frequency (C 2.2 nF) | about 14 kHz | 14.16 kHz | Agrees (1/2.19 of 1 nF) |
| Delay of one stage (C 1 nF) | about 5.3–5.4 µs | 5.38 µs | Agrees |
| Delay of one stage (C 2.2 nF) | about 12 µs | 11.8 µs | Agrees |
| High fraction of the output | about 50 % | 50.0 % | Agrees |
| Output swing | 0.1–4.9 V | 0.10–4.90 V | Agrees (by the output resistance placed in the model) |
| Swing at the input of each stage | about 1.0–4.0 V | 1.00–4.00 V | Agrees |

</details>

## Sources

Original work.

See also: [Ring oscillator (Wikipedia)](https://en.wikipedia.org/wiki/Ring_oscillator), [CD4069UB datasheet (Texas Instruments, SCHS054E)](https://www.ti.com/lit/ds/symlink/cd4069ub.pdf), [SN74HC04 datasheet (Texas Instruments, SCLS078H)](https://www.ti.com/lit/ds/symlink/sn74hc04.pdf)
