---
book: circuits
chapter: 4
id: 4-20
title: Feedback stability — capacitive load and phase compensation
tier: 200
source: 自作
ja: d0b599cb1805d3c353dfa42b5c8bb163a10368eb
---

# 4-20 Feedback stability — capacitive load and phase compensation

The voltage follower of 4-1 looks like an all-purpose circuit that puts out the same voltage as its input into any load. But connect a **capacitor** to its output (a long cable,
the input of another IC, a capacitor for removing noise) and the output overshoots and rings at the corners of a square wave, and in bad cases it oscillates. The cause is the **delay** in the feedback.

An op amp returns its output to the − input to cancel the difference from the input. If the cancelling signal comes back late, the correction overshoots,
then corrects the other way, again and again (unlike the positive feedback of the Schmitt trigger in 4-8, even negative feedback rings when the delay is large).
The op amp output has an internal resistance (the open-loop output resistance, R<sub>O</sub>; about 300 Ω at 1 MHz for the LM358B, typical value in the datasheet),
and this forms an RC low-pass with the load capacitance C<sub>L</sub> that delays the feedback signal further.
**The less margin there is for delay (the phase margin)**, the larger the overshoot. In the figures of the TI LM358B datasheet, at a gain of 1 with a 0 pF load the phase margin is about 58°
and the overshoot about 8 %; with 330 pF the phase margin is about 33° and the overshoot about 40 %.

The standard fix is to **isolate the capacitance with one resistor R<sub>iso</sub> between the output and the capacitor** (one kind of phase compensation). The feedback is taken before R<sub>iso</sub> (at the op amp output),
so the capacitance is outside the feedback loop and does not add delay. In this exercise you build the same follower twice with the two op amps of an LM358: one drives 470 pF directly,
the other drives 470 pF through 1 kΩ, and you compare the corners of a square wave side by side. It is the last exercise of the Intermediate chapter, and checks "why the circuits so far work without ringing".

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/circuit/20-capacitive-load.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Two followers with CL, U1 direct, U2 through Riso
parts:
  VP: vsource vp mid 5
  VN: vsource mid vm 5
  G1: ground 17,2.5
  W1: square 2,5 2,7 0.1 l=$\mathrm{W1}$
  GW: ground 2,7
  U1: opamp 7,3.38 +up
  CL1: capacitor 11,3.38 11,5.4 470p
  GC1: ground 11,5.4
  U2: opamp 7,8.38 +up
  Riso: resistor 9,8.38 12,8.38 1k
  CL2: capacitor 12,8.38 12,10.4 470p
  GC2: ground 12,10.4
  A: port 13,3.38 out
  C: port 14,8.38 out
points:
  vp: 16,1
  mid: 16,2.5
  vm: 16,4
wires:
  - mid -- 17,2.5
  - 2,5 -- 4,5
  - 4,5 -- 4,3
  - 4,3 -| U1.+
  - 4,5 -- 4,8
  - 4,8 -| U2.+
  - U1.out -- 9,3.38 -- 11,3.38 -- 13,3.38
  - 9,3.38 -- 9,4.6 -- 6,4.6
  - 6,4.6 |- U1.-
  - U2.out -- 9,8.38
  - 9,8.38 -- 9,9.6 -- 6,9.6
  - 6,9.6 |- U2.-
  - 12,8.38 -- 14,8.38
style:
  grid: on
  pitch: 1.2
spice:
  U1: vp=5 vn=-5
  U2: vp=5 vn=-5
```

</details>

- VP and VN at the upper right are the ±5 V supply. They are made with V+ and V− of the AD3 Supplies, as in 4-1
- **U1** is the follower of 4-1 with C<sub>L1</sub> (470 pF) connected directly to its output. The low-pass of R<sub>O</sub> and C<sub>L1</sub> is inside the feedback loop
- **U2** has R<sub>iso</sub> (1 kΩ) between the output and C<sub>L2</sub> (470 pF), and the feedback is taken before R<sub>iso</sub>.
  Seen from the op amp, the load is "1 kΩ + 470 pF", which looks like a 1 kΩ resistor at high frequencies, so the delay hardly increases.
  C (the top of C<sub>L2</sub>) is the wave after the first-order low-pass of R<sub>iso</sub> and C<sub>L2</sub> (τ (tau) = 0.47 µs), and it rises without overshoot
- The price of R<sub>iso</sub>: when current flows to the load, the voltage drops across R<sub>iso</sub> (1 V for 1 mA DC). When there is a heavy load besides the capacitance,
  take the feedback from C and add a small capacitor from the op amp output to the − input (compensation inside the feedback)
- W1 is a small ±0.1 V (0.2 Vpp) square wave. A larger one gets its corners rounded by the slew rate (about 0.3 V/µs for the LM358), and the size of the overshoot can no longer be read

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/breadboard/20-capacitive-load.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (CL direct below, Riso on top)
board: half
parts:
  AD3:
    type: device
    at: top
    label: AD3 (Supplies +5V, W1, Scope 2)
    pins: [V+, GND, W1, 2+, 2-]
  SC:
    type: device
    at: bottom
    label: AD3 (Supplies −5V, Scope 1)
    pins: [1+, V-, 1-]
  U1: dip8 @ e14 LM358
  CL1: capacitor j14 -b14 470p cap=left
  Riso: resistor b15 b20 1k
  CL2: capacitor a20 -t20 470p cap=left
wires:
  - AD3.V+ -- +t2 red
  - AD3.GND -- -t3 black
  - AD3.W1 -- a17 yellow
  - AD3.2+ -- a21 green
  - AD3.2- -- -t28 black
  - SC.1+ -- i14 orange
  - SC.V- -- j17 blue
  - SC.1- -- -b28 black
  - -t1 -- -b1 black
  - a14 -- +t14 red
  - g14 -- g15 white
  - c15 -- c16 white
  - d17 -- d22 yellow
  - e22 -- f22 yellow
  - g22 -- g16 yellow
  - c20 -- c21 green
notes:
  - text below: Red rail +5V, blue rails GND (top and bottom). −5V goes from V− straight to pin 4
```

</details>

- The top and bottom blue rails are both GND (joined by a black wire in column 1). **−5 V is not put on a rail: it goes from AD3 V− straight to pin 4 (column 17)** (as in 4-16).
  This lets both C<sub>L1</sub> and C<sub>L2</sub> go to GND by the shortest path. The current is a few mA
- The LM358 spans columns 14 to 17. **The circuit on the lower-block side (pin 1–3) is U1 (C<sub>L</sub> direct) and the upper-block side (pin 5–7) is U2 (through R<sub>iso</sub>).** pin 8 (column 14) gets +5 V through `a14 → +t14`
- **W1 (yellow) goes to column 17** (the + input of U2, pin 5). Yellow `d17 → d22`, `e22 → f22` and `g22 → g16` also deliver it to column 16 of the lower block (the + input of U1, pin 3)
- **U1 (bottom)**: white `g14 → g15` returns the output (pin 1, column 14) to the − input (pin 2). C<sub>L1</sub> goes from column 14 to the bottom blue rail, with its pins cut short. Scope 1+ (orange) goes to column 14 (`i14`)
- **U2 (top)**: white `c15 → c16` returns the output (pin 7, column 15) to the − input (pin 6), and R<sub>iso</sub> (row b) goes to column 20. C<sub>L2</sub> goes from column 20 to the top blue rail.
  Green `c20 → c21` brings column 20 out to column 21, where Scope 2+ goes in
- The Scope probe wire also has a capacitance of a few tens of pF. Connecting 1+ to column 14 adds it to C<sub>L1</sub>, so keep the wire short

## Instrument settings

Use the Scope of the Analog Discovery 3 (AD3) as the oscilloscope. This exercise reads the shape of a ringing of about 1 µs, and the ringing frequency (about 0.6 MHz) is far lower than 10 MHz.
W1 is a 10 kHz, ±0.1 V square wave. CH1 watches the output of U1 and CH2 the top of C<sub>L2</sub> (C).

| Setting | Value |
| --- | --- |
| Wavegen W1 | Square, 10 kHz, amplitude 0.1 V, offset 0 V |
| Scope CH1 (U1 output, column 14) | DC, 50 mV/div |
| Scope CH2 (C, column 21) | DC, 50 mV/div |
| Time | 1 µs/div. Put the trigger point 1 division from the left |
| Trigger | CH2, rising edge, 0 V |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/04-opamps/scope/20-capacitive-load.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CH1 (CL direct) rings 43 %, CH2 (Riso) does not
time: 1us/div
trigger: ch2 rising 0V at -4div
ch1: {wave: square 10kHz 0.1V | lc 640kHz 1.9, range: 50mV/div, position: 0div}
ch2: {wave: square 10kHz 0.1V | rc 0.4us, range: 50mV/div, position: 0div}
cursors: [0.52us, 2.15us]
measure: [vmax, vmin]
```

</details>

Fig. 3 is an expected picture matched to the LTspice waveforms (CH1 is approximated by a second-order low-pass and CH2 by a first-order low-pass). When CH1 rises from −0.1 V to +0.1 V,
its first peak overshoots to about 0.186 V (43 % of the 0.2 V step), and it settles over about 10 µs while ringing with a period of about 1.6 µs. CH2 approaches 0.1 V without overshoot.
Cursors X1 (0.52 µs) and X2 (2.15 µs) are the first and second peaks of CH1. The gap between them is the ringing period, and the frequency is about 0.6 MHz (a little below the 1 MHz bandwidth of the op amp).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1, U2 | Op amps (the two in one LM358) | LM358 (the capacitive-load figures in the datasheet are for the LM358B) |
| C<sub>L1</sub>, C<sub>L2</sub> | Ceramic capacitors (capacitive load; the capacitance of a few meters of cable) | 470 pF each (C0G) |
| R<sub>iso</sub> | Resistor (isolates the capacitance) | 1 kΩ |
| — | Signal source | 10 kHz, ±0.1 V square wave |
| — | Power supply | ±5 V (AD3 Supplies; V+ = +5 V, V− = −5 V) |
| — | Instrument | AD3 W1 (signal source) and Scope 1+/2+ (U1 output and C) |

## Values to check

The values in the table are LTspice readings (a model whose response to a capacitive load is matched to the TI LM358B figures; see the section below). Real LM358 parts differ in bandwidth by the suffix of the part number (none or B) and by maker,
so the size of the overshoot may differ from the table by about 2 times. Check the direction: **more C<sub>L</sub> gives more overshoot, and R<sub>iso</sub> removes it**.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| overshoot of the U1 output (C<sub>L1</sub> 470 pF) | about 43 % (peak about 0.19 V) | the phase margin shrinks and it rings |
| ringing frequency of U1 | about 0.6 MHz | near the frequency at which the feedback loop comes close to 360° of delay around one trip |
| with C<sub>L1</sub> removed | about 8 % | from the op amp's own phase margin (about 58°) |
| with C<sub>L1</sub> increased to 1 nF | about 54 % | the larger the capacitance, the more delay |
| C (top of C<sub>L2</sub>, R<sub>iso</sub> 1 kΩ) | overshoot 0 %, rise about 0.9 µs (10 % to 90 %) | the capacitance is outside the loop. In exchange it is slower by R<sub>iso</sub> × C<sub>L2</sub> |
| with R<sub>iso</sub> at 100 Ω and 470 Ω | overshoot about 35 % and 14 % | too small does not isolate enough. Make it larger than R<sub>O</sub> (a few hundred Ω) |

## Verification with LTspice

`sim/20-capacitive-load.cir` runs Fig. 1 as a transient analysis, sweeping C<sub>L1</sub> from 1 pF to 1 nF and R<sub>iso</sub> from 100 Ω to 2.2 kΩ.
The op amp is a model with two poles and an open-loop output resistance (GBW 1.2 MHz, second pole 1.33 MHz, R<sub>O</sub> 800 Ω; an **assumption**, not a measurement).
R<sub>O</sub> and the second pole were chosen to fit the figure in the TI LM358B datasheet (small-signal overshoot against capacitance at a gain of 1).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| overshoot (C<sub>L</sub> 0 pF, 160 pF, 330 pF) | datasheet figure about 8 %, 28 %, 40 % | 8.3 %, 26.6 %, 37.4 % | Match (the model was fitted to this figure) |
| overshoot (C<sub>L1</sub> 470 pF) | about 43 % | 42.9 % (peak 0.186 V, 1.2 µs after the step) | Match |
| overshoot (C<sub>L1</sub> 1 nF) | about 54 % | 54.3 % | Match |
| ringing period | about 1.6 µs | 1.6 µs (peaks at 11.2 µs and 12.9 µs) | Match |
| overshoot of C (R<sub>iso</sub> 1 kΩ) | 0 % | 0 %, 1.7 µs to settle within 2 % | Match |
| rise of C (R<sub>iso</sub> 1 kΩ) | about 0.9 µs | 0.90 µs | Match |
| overshoot with R<sub>iso</sub> 100 Ω, 470 Ω, 2.2 kΩ | about 35 %, 14 %, 0 % | 35.5 %, 14.3 %, 0 % (rise 2.2 µs at 2.2 kΩ) | Match |

</details>

## Sources

Original work.

See also: [TI LM358 datasheet](https://www.ti.com/lit/ds/symlink/lm358.pdf) (Figures 5-25 and 5-27, capacitive-load overshoot and phase margin of the LM358B), [Phase margin (Wikipedia)](https://en.wikipedia.org/wiki/Phase_margin)
