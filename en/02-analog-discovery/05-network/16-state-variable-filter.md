---
book: analog-discovery
chapter: 5
id: 5-16
title: State-variable filter
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: 5a873d4e75532efa2a2f1e3e2f4ee7dd599066a9
---

# 5-16 State-variable filter

The Sallen-Key of 5-15 makes a second-order low-pass filter with one op amp, but f<sub>0</sub> and Q are set by a combination of R, C and K,
and it has only one output, the low-pass. The **state-variable filter** (KHN type) turns a second-order differential equation
directly into a circuit with three op amps, one summer and two integrators, and puts out **high-pass (HP), band-pass (BP) and low-pass (LP) all at once**.
f<sub>0</sub> is set only by the R and C of the integrators and Q only by the divider of R<sub>3</sub> and R<sub>4</sub>, without interfering with each other.

Move the CH2 of Network to HP, BP and LP in turn and sweep three times, and check that the three shapes line up
around the same f<sub>0</sub> (1.59 kHz).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/circuit/16-state-variable-filter.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 State-variable filter (HP, BP and LP at once)
parts:
  V1: sine 1,3 1,5 l=$\mathrm{W1}$
  M1: voltmeter 3,3 3,5 l=$\mathrm{CH1}$
  G1: ground 1,5
  G2: ground 3,5
  R1: resistor 3,3 6,3 10k l=$\mathrm{R_1}$
  U1: opamp 8,5 +down
  R5: resistor 6,3 10,3 10k l=$\mathrm{R_5}$
  R2: resistor 9,1 13,1 10k l=$\mathrm{R_2}$
  R3: resistor 7,8 11,8 15k l=$\mathrm{R_3}$
  R4: resistor 7,8 7,10 1k l=$\mathrm{R_4}$
  G3: ground 7,10
  R6: resistor 10,5 13,5 10k l=$\mathrm{R_6}$
  U2: opamp 15,5 +down
  C1: capacitor 13,3 17,3 10n l=$\mathrm{C_1}$
  G4: ground 14,7
  R7: resistor 17,5 19,5 10k l=$\mathrm{R_7}$
  U3: opamp 21,5 +down
  C2: capacitor 19,3 23,3 10n l=$\mathrm{C_2}$
  G5: ground 20,7
  HP: port 10,6.5 out
  BP: port 18,6.5 out
  LP: port 25,5 out
wires:
  - 1,3 -- 3,3
  - 6,3 |- U1.-
  - U1.out -- 10,5
  - 10,5 -- 10,3
  - 6,3 -- 6,1 -- 9,1
  - 13,1 -- 23,1 -- 23,3
  - U1.+ -| 7,8
  - 11,8 -- 17,8 -- 17,5
  - 10,5 -- 10,6.5
  - 13,5 |- U2.-
  - 13,5 -- 13,3
  - U2.+ -| 14,7
  - U2.out -- 17,5
  - 17,5 -- 17,3
  - 17,6.5 -- 18,6.5
  - 19,5 |- U3.-
  - 19,5 -- 19,3
  - U3.+ -| 20,7
  - U3.out -- 23,5
  - 23,5 -- 23,3
  - 23,5 -- 25,5
spice:
  U1: vp=5 vn=-5
  U2: vp=5 vn=-5
  U3: vp=5 vn=-5
```

</details>

- U1 is the summer. HP = −(V<sub>in</sub> + LP) + 3 × (R<sub>4</sub>/(R<sub>3</sub> + R<sub>4</sub>)) × BP (with R<sub>1</sub> = R<sub>2</sub> = R<sub>5</sub> = 10 kΩ)
- U2 and U3 are inverting integrators (R = 10 kΩ, C = 10 nF). BP = −HP/(sRC), LP = −BP/(sRC). **f<sub>0</sub> = 1/(2πRC) = 1.59 kHz** (π is pi)
- Put the three together and LP/V<sub>in</sub> = −1/(s'² + s'/Q + 1) (s' = sRC), a second-order low-pass filter, with **Q = (R<sub>3</sub> + R<sub>4</sub>)/(3R<sub>4</sub>)**.
  R<sub>3</sub> = 15 kΩ and R<sub>4</sub> = 1 kΩ give Q = 5.33; changing R<sub>3</sub> to 2 kΩ gives Q = 1.00
- The divided BP goes into the + input of U1. Into the − input its sign would be reversed, the damping would be negative, and the circuit would oscillate

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/breadboard/16-state-variable-filter.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and AD3 (R3 15 kΩ, CH2 on BP)
board: full
parts:
  UA: dip8 @ f8 r180 LM358
  UB: dip8 @ f20 r180 LM358
  R1: resistor h3 h9 10k
  R5: resistor g9 g10 10k cap=below
  R4: resistor g8 g6 1k cap=left
  R6: resistor h10 h21 10k
  C1: capacitor g21 g22 10n cap=right
  R3: resistor j22 j8 15k
  R7: resistor c25 c22 10k
  C2: capacitor b22 b23 10n cap=right
  R2: resistor a23 a14 10k
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [1+, W1, V-, 2+, V+, GND, 1-, 2-]
wires:
  - -b1 -- -t1 black
  - a10 -- a11 green
  - a9 -- -t9 black
  - d8 -- d20 purple
  - i11 -- +b11 red
  - j6 -- -b6 black
  - i20 -- -b20 black
  - j23 -- +b23 red
  - b21 -- -t21 black
  - h22 -- h25 yellow
  - g25 -- d25 yellow
  - b14 -- b4 white
  - c4 -- g4 white
  - i4 -- i9 white
  - AD.1+ -- i3 orange
  - AD.W1 -- j3 yellow
  - AD.2+ -- i22 blue
  - AD.V+ -- +b28 red
  - AD.GND -- -b30 black
  - AD.1- -- -b31 black
  - AD.2- -- -b32 black
  - AD.V- -- c20 purple
```

</details>

- Plug in two LM358s, both **turned around (`r180`)**. This way one amplifier in the lower block has "+ input, − input, output, V+"
  in that order from the left, and the signal flows from left to right. The lower half of UA (columns 8 to 11) is U1 (summer), the lower half of UB (columns 20 to 23) is U2 (first integrator),
  and the upper half of UB (columns 20 to 23) is U3 (second integrator). The amplifier in the upper half of UA is not used, so it is made a follower with its + input tied to GND
- Lower block: column 9 is the summing point (the − input of U1, where the three resistors R<sub>1</sub>, R<sub>5</sub> and R<sub>2</sub> meet), column 10 is HP, column 8 is the + input of U1
  (R<sub>3</sub>, R<sub>4</sub>). Column 21 is the − input of U2, and column 22 is BP
- Upper block: column 22 is the − input of U3, and column 23 is LP. BP goes out from column 22 to column 25 on a yellow wire, crosses the gap and enters column 22 (upper) through R<sub>7</sub>
- The feedback from LP goes from R<sub>2</sub> (row a) along a white wire around to column 4 on the left, crosses the gap and enters column 9 (the summing point) in row i.
  From BP to the + input of U1, R<sub>3</sub> (the long resistor in row j) returns to column 8. R<sub>4</sub> spans column 8 to column 6, and the black wire at column 6 goes to GND
- V+ goes from the bottom + rail to column 11 (UA) and column 23 (UB). V− goes from the AD3 into column 20 in the upper half of UB, and the purple wire (row d) distributes it to column 8 in the upper half of UA
- **Holes for CH2**: HP is `i10`, BP is `i22` (in the figure), LP is `d23`. Sweep each time you move it

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, V− = −5 V. Turn on Master Enable |
| Wavegen | W1: Amplitude 0.1 V, Offset 0 V (0.53 V<sub>p</sub> at the Q = 5.33 peak) |
| Network | Start 100 Hz, Stop 20 kHz, Log, Steps 201, Reference: Channel 1. Three sweeps, with CH2 moved to HP, BP and LP |
| Overlay | Keep each sweep result as a Reference (reference trace) before the next sweep, and the three traces can be overlaid on one screen (rough guide) |

Fig. 3 is the time waveform at f<sub>0</sub> (calculated, Q = 5.33). BP is in phase with the input and 5.33 times larger. At the same frequency LP leads by 90° and HP lags by 90°
(both 5.33 times).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/scope/16-state-variable-filter.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 f0 1.59 kHz, Q 5.33, BP (CH2) in phase, 5.33×
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1.5915kHz 0.1V, range: 50mV/div}
ch2: {wave: sine 1.5915kHz 0.533V, range: 200mV/div}
measure: [vpp, phase]
```

</details>

CH1 is at 50 mV/div and CH2 at 200 mV/div.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| UA, UB | Op amp (two in the package; three amplifiers are used, and one is parked as a follower) | LM358 × 2 |
| R<sub>1</sub>, R<sub>2</sub>, R<sub>5</sub> | Resistor (1/4 W, summer) | 10 kΩ each |
| R<sub>6</sub>, R<sub>7</sub> | Resistor (1/4 W, integrator) | 10 kΩ each |
| C<sub>1</sub>, C<sub>2</sub> | Film capacitor (103, integrator) | 10 nF each |
| R<sub>3</sub> | Resistor (1/4 W, sets Q) | swap between 15 kΩ (Q = 5.33) and 2 kΩ (Q = 1.00) |
| R<sub>4</sub> | Resistor (1/4 W, sets Q) | 1 kΩ |
| — | Power supply | ±5 V (AD3 Supplies). The three outputs swing around 0 V, so dual supplies |
| — | Instrument | AD3 W1, Scope 1+ (input) and 2+ (moved to HP, BP, LP) |

## Values to check

Calculated values (ideal op amp). With x = f/f<sub>0</sub> and D = √((1 − x²)² + (x/Q)²),
|LP| = 1/D, |BP| = x/D, |HP| = x²/D.

| Output | Low frequencies | f<sub>0</sub> (1.59 kHz) | High frequencies | Phase at f<sub>0</sub> (against the input) |
| --- | --- | --- | --- | --- |
| LP | 1 time (0 dB) | Q times (5.33 times, 14.5 dB) | −40 dB/dec | +90° |
| BP | +20 dB/dec | Q times (5.33 times, 14.5 dB), the peak | −20 dB/dec | 0° |
| HP | +40 dB/dec | Q times (5.33 times, 14.5 dB) | 1 time (0 dB) | −90° |
| BP (Q = 1.00) | +20 dB/dec | 1 time (0 dB), the peak | −20 dB/dec | 0° |

The −3 dB width of BP is f<sub>0</sub>/Q = 298 Hz (Q = 5.33) and 1.59 kHz (Q = 1.00).

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/graph/16-state-variable-filter.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Q 5.33, all 14.5 dB at f0, Q 1 BP lower, wider
x: Frequency Hz log 100..20k
y: Gain dB -40..20
lines:
  LP (Q 5.33) dB: 20*log10(1/sqrt((1-(x/1.5915k)^2)^2+(x/1.5915k/5.333)^2))
  BP (Q 5.33) dB: 20*log10((x/1.5915k)/sqrt((1-(x/1.5915k)^2)^2+(x/1.5915k/5.333)^2))
  HP (Q 5.33) dB: 20*log10((x/1.5915k)^2/sqrt((1-(x/1.5915k)^2)^2+(x/1.5915k/5.333)^2))
  BP (Q 1.00) dB: 20*log10((x/1.5915k)/sqrt((1-(x/1.5915k)^2)^2+(x/1.5915k)^2))
notes:
  - mark 1.5915k
```

</details>

What it shows:

- **The three outputs reach the same height at f<sub>0</sub> (Q times)**, and only their phases differ, by 90° each. LP and HP are mirror shapes above and below f<sub>0</sub>
- **Changing Q does not move f<sub>0</sub>.** Change R<sub>3</sub> from 15 kΩ to 2 kΩ and the BP peak drops from 14.5 dB to 0 dB and
  widens from 298 Hz to 1.59 kHz, but stays at 1.59 kHz. In the Sallen-Key of 5-15, raising Q also changed the low-frequency gain K;
  here the low-frequency gain of LP stays at 1
- **Q can be read directly from the height of the BP peak (Q times).** BP has a phase of 0° at f<sub>0</sub>, so f<sub>0</sub> is where the Network phase crosses 0°
- If it does not work, check one stage at a time: U2 and U3 on their own are integrators (gain 1 and phase +90° at 1.59 kHz). Remove the feedback (R<sub>2</sub>, R<sub>3</sub>) and
  the summer and the integrators can be measured separately with Network
- Raise f<sub>0</sub> ten times to 15.9 kHz and the finite GBW of the op amp lifts Q, so the peak comes out higher (Q enhancement).
  With an LM358 (GBW about 1 MHz) keep f<sub>0</sub> below 10 kHz as a rough guide (even at the 1.59 kHz of this exercise, Q is lifted by about 4 %, as the section below shows)

## Verification with LTspice

`sim/16-state-variable-filter.cir` runs an AC analysis of Fig. 1 with R<sub>3</sub> stepped between 15 kΩ and 2 kΩ.
The op amp is a first-order model (DC gain 100 dB, GBW 1 MHz; an assumption taken from the LM358's typical values, not a measurement).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Result |
| --- | --- | --- | --- |
| Low-frequency gain of LP (100 Hz) | 1 time | 1.004 times (Q 5.33), 1.002 times (Q 1.00) | Match |
| High-frequency gain of HP (100 kHz) | 1 time | 0.959 times (lower by the effect of the GBW) | Match (effect of the GBW) |
| BP, LP, HP at f<sub>0</sub> (Q 5.33) | 5.33 times each | 5.564, 5.555, 5.572 times | Match (the GBW lifts Q by 4 %) |
| BP peak (Q 5.33) | 5.33 times | 5.566 times | Match (same reason) |
| BP at f<sub>0</sub> (Q 1.00) | 1.00 time | 1.008 times | Match |

</details>

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Network section).
See also: [State variable filter (Wikipedia)](https://en.wikipedia.org/wiki/State_variable_filter)
