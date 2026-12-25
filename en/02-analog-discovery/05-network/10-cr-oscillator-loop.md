---
book: analog-discovery
chapter: 5
id: 5-10
title: Measuring the feedback path of a CR oscillator by breaking the loop
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
ja: b17fc08b9b7527708d201890eb2a0911a1faced3
---

# 5-10 Measuring the feedback path of a CR oscillator by breaking the loop

An oscillator circuit oscillates when "the signal that has gone once around the loop is exactly the same as the original signal (gain 1, phase 0°)"
(the Barkhausen criterion). Build a CR phase-shift oscillator, **deliberately break the feedback path at one point**,
inject a signal there with Wavegen, and measure with Network how the signal has changed when it comes back
after one trip around the loop. This is a first taste, with an oscillator, of the same "break the loop and measure" idea
as intermediate exercise 5-17 (the phase margin of an amplifier).

What you look at is the frequency response of the gain and phase once around the loop, so the figure is a graph, not an oscilloscope screen.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/circuit/10-cr-oscillator-loop.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 CR phase-shift oscillator (S1 breaks the loop)
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
  G2: ground 3,3
  Rin: resistor 5,1 7,1 10k l=$\mathrm{R_{in}}$
  U1: opamp 9,3 +down
  G3: ground 8,5
  Rf: resistor 7,1 11,1 300k l=$\mathrm{R_f}$
  C1: capacitor 11,1 15,1 10n l=$\mathrm{C_1}$
  R1: resistor 15,1 15,3 10k l=$\mathrm{R_1}$
  G4: ground 15,3
  C2: capacitor 15,1 19,1 10n l=$\mathrm{C_2}$
  R2: resistor 19,1 19,3 10k l=$\mathrm{R_2}$
  G5: ground 19,3
  C3: capacitor 19,1 23,1 10n l=$\mathrm{C_3}$
  Rt: resistor 23,1 23,3 10k l=$\mathrm{R_t}$
  G7: ground 23,3
  M2: voltmeter 25,1 25,3 l=$\mathrm{CH2}$
  G6: ground 25,3
  S1: switch 5,6 7,6
wires:
  - 1,1 -- 3,1
  - 3,1 -- 5,1
  - 7,1 |- U1.-
  - U1.+ -| 8,5
  - U1.out -| 11,1
  - 23,1 -- 24,1 -- 25,1
  - 24,1 -- 24,6
  - 24,6 -- 7,6
  - 5,6 -- 5,1
spice:
  U1: vp=5 vn=-5
```

</details>

- U1 is an inverting amplifier (R<sub>in</sub> = 10 kΩ, R<sub>f</sub> = 300 kΩ, gain = −R<sub>f</sub>/R<sub>in</sub> = −30).
  U1.+ is at GND
- C1, R1, C2, R2 and C3 form the **phase-shift network**. All C = 10 nF and R = 10 kΩ (R<sub>1</sub>, R<sub>2</sub> and
  R<sub>in</sub> are the three resistors of this network). Ideally these three stages
  delay the phase by exactly 180° at one particular frequency and reduce the amplitude to 1/29
  (the basis of the calculation in "Values to check" below)
- **S1 is the break in the feedback path.** Closed, the loop "U1 output → phase-shift network → R<sub>in</sub> → U1 input"
  is closed and the circuit oscillates by itself (this exercise does not let it oscillate). **Open it**, inject
  W1 (watched by CH1) on the R<sub>in</sub> side instead, and compare it with the response on the phase-shift network side (CH2)
- **R<sub>t</sub> (10 kΩ) stands in for the load at the break.** While the loop is closed, node C
  (the far end of C<sub>3</sub>) sends current through R<sub>in</sub> into the virtual ground (0 V) of U1.
  Opening S1 removes this load, node C is left open, and both the amplitude and the phase of the phase-shift network
  change (to about ×0.11 and +124° at 649.7 Hz, which does not match the table below). So
  the same 10 kΩ as R<sub>in</sub> goes to GND to reproduce the load of the closed loop.
  **To make it actually oscillate, close S1 and remove R<sub>t</sub>**

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/breadboard/10-cr-oscillator-loop.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery
board: full
parts:
  U1: dip8 @ f5 LM358
  Rin: resistor h6 h10 10k
  Rf: resistor i6 i5 300k
  C1: capacitor g5 g18 10n
  R1: resistor i18 i21 10k
  C2: capacitor h18 h28 10n
  R2: resistor i28 i31 10k
  C3: capacitor g28 g38 10n
  Rt: resistor h38 h41 10k
  S1: switch f10 f38
  AD:
    type: device
    at: bottom
    label: Analog Discovery
    pins: [V+, V-, W1, 1+, GND, 1-, 2-, 2+]
wires:
  - -b1 -- -t1 black
  - +b2 -- +t2 red
  - +t5 -- a5 red
  - a6 -- a7 green
  - a8 -- -t8 black
  - j7 -- -b7 black
  - i10 -- i12 yellow
  - j21 -- -b21 black
  - j31 -- -b31 black
  - j41 -- -b41 black
  - AD.V+ -- +b6 red
  - AD.V- -- j8 purple
  - AD.W1 -- j10 yellow
  - AD.1+ -- j12 orange
  - AD.GND -- -b14 black
  - AD.1- -- -b16 black
  - AD.2- -- -b18 black
  - AD.2+ -- j38 blue
```

</details>

- U1 (LM358) is placed as in 5-6, using only the first amplifier. Pin 1 = OUT1 (f5) is the feedback point of R<sub>f</sub>,
  pin 2 = IN1− (f6) takes R<sub>in</sub> and R<sub>f</sub>, and pin 3 = IN1+ (f7) goes to GND. **The unused side**
  is fixed as a follower, as in 5-6 (`a6--a7`, `a8--(-t8)`)
- The AD is placed on the bottom strip (almost everything it connects to is in the lower block). V+ goes from the bottom + rail
  over the red wire at column 2 (`+b2--(+t2)`) to the top + rail and into pin 8 (`a5`)
- IN1+ (j7), the GND ends of R<sub>1</sub>, R<sub>2</sub> and R<sub>t</sub>, and the GND, 1− and 2− of the AD go to **the bottom − rail**.
  The top − rail (pin 5's GND) is joined to the bottom − rail by the black wire at column 1 (`-t1--(-b1)`).
  Without it, pin 5 of the unused side would float away from GND
- The column-10 end of R<sub>in</sub> (columns 6 to 10) is X (the W1 injection point, CH1 and S1). **R<sub>f</sub> (columns 5 to 6)
  is the feedback resistor joining IN1− and OUT1.** Up to here the idea is the same as 5-6. X takes two wires, W1 and CH1,
  so a short yellow wire (`i10--i12`) extends it to column 12 and CH1 (1+) goes there
- The phase-shift network is laid out to the right one stage at a time, with gaps: C1 (columns 5 to 18) → node A
  (column 18, where R1 and C2 branch off) → R1 (columns 18 to 21, to the bottom rail at column 21) →
  C2 (columns 18 to 28) → node B (column 28, where R2 and C3 branch off) → R2 (columns 28 to 31,
  to the bottom rail at column 31) → C3 (columns 28 to 38) → node C (column 38). **Holes in the same column are connected
  even in different rows**, so the branches need no wires
- S1 (columns 10 to 38, row f) is the break in the feedback path: a single link joining X (column 10) and node C (column 38) directly.
  **Measure with it open** (closed, the circuit oscillates by itself)
- R<sub>t</sub> (columns 38 to 41, to the bottom rail at column 41) stands in for the load on node C
  (pull it out when you close S1 to make the circuit oscillate)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, V− = −5 V. Turn on Master Enable |
| Wavegen | W1: Sine, Amplitude 30 mV (Network sweeps the frequency) |
| Network | Start 300 Hz, Stop 1 kHz, Log, Steps 101, Reference: Channel 1. Sweep **with S1 left open** |

## Values to check

Calculated values. Solving the circuit equations for the transfer function of the phase-shift network (C = 10 nF, R = 10 kΩ, three stages; the R of the third stage
is R<sub>in</sub>, replaced during the measurement by its stand-in R<sub>t</sub>) gives
**a phase delay of exactly 180° and an amplitude of 1/29 at f₀ = 1/(2πRC√6) ≈ 649.7 Hz** (π is pi)
(exactly the condition of the CR phase-shift oscillator often seen in textbooks).
The amplifier gain is −30 (R<sub>f</sub>/R<sub>in</sub> = 30).

| Frequency | Phase-shift network alone (amplitude, phase) | Loop gain (amplifier × phase-shift network) |
| --- | --- | --- |
| 300 Hz | ×0.0055 (−45.2 dB), −139.9° | −15.7 dB, +40.1° |
| 500 Hz | ×0.0195 (−34.2 dB), −165.2° | −4.7 dB, +14.8° |
| **649.7 Hz (f₀)** | **×0.0345 (1/29), −180.0°** | **+0.29 dB, 0.0°** |
| 800 Hz | ×0.0520 (−25.7 dB), +167.8° | +3.9 dB, −12.2° |
| 1 kHz | ×0.0775 (−22.2 dB), +154.7° | +7.3 dB, −25.3° |

Fig. 3 shows the loop gain measured with S1 open (−30 × phase-shift network) and the gain of the phase-shift network alone.
The phase of the network alone wraps around at ±180° and the line jumps, so only the phase of the loop gain is drawn.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/05-network/graph/10-cr-oscillator-loop.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 3 At 649.7 Hz loop gain is 0 dB and phase is 0°
x: Frequency Hz log 300..1k
y:
  - Gain dB -50..10
  - Phase deg -30..45
lines:
  Loop gain dB: 20*log10(30*(x/1591.5)^3/sqrt((1-6*(x/1591.5)^2)^2+(5*x/1591.5-(x/1591.5)^3)^2))
  Network alone gain dB: 20*log10((x/1591.5)^3/sqrt((1-6*(x/1591.5)^2)^2+(5*x/1591.5-(x/1591.5)^3)^2))
  Loop gain phase deg: 90-deg(atan2(5*x/1591.5-(x/1591.5)^3, 1-6*(x/1591.5)^2))
notes:
  - level 0dB
  - level 0deg
  - mark 500
  - mark 649.7
  - mark 800
```

</details>

What it shows:

- **At f₀ = 649.7 Hz the phase of the loop gain crosses 0°, and the gain is just above 0 dB (+0.29 dB).** That the gain of the CH2/CH1 ratio
  crosses 0 dB and the phase crosses 0° (a multiple of 360°) at **the same frequency**
  is exactly the condition for this circuit to oscillate at f₀
- **R<sub>f</sub> = 300 kΩ (30 times R<sub>in</sub>) gives the required 29 times a small margin
  (30/29 ≈ 1.03 times, +0.29 dB).** At exactly 29 times the loop gain is
  exactly 1, and part tolerances or temperature could stop the oscillation. **To make it actually oscillate, keep it
  slightly above 1**; the amplitude finally tops out at the saturation of the amplifier
  (in this exercise S1 stays open, so it does not oscillate)
- **The phase-shift network alone attenuates to exactly 1/29 and delays by 180° at f₀.** Together with the
  −180° of the amplifier (inverting), one trip around is 360° (= 0°). These numbers are what lies behind the
  standard rule of the CR phase-shift oscillator, "three CR stages give 180°"

## Verification with LTspice

`sim/10-cr-oscillator-loop.cir` solves Fig. 1. The op amp is an ideal inverting amplifier with a gain of 10<sup>6</sup> (R<sub>in</sub> 10 kΩ, R<sub>f</sub> 300 kΩ), and the phase-shift network is three stages of C 10 nF and R 10 kΩ, the last R being R<sub>t</sub>. It reads the loop gain (CH2 / CH1) with S1 open.

<details><summary>Results table</summary>

| Frequency | Value in the text (loop gain, phase) | LTspice | Result |
| --- | --- | --- | --- |
| 300 Hz | −15.7 dB, +40.1° | −15.69 dB, +40.06° | Match |
| 500 Hz | −4.7 dB, +14.8° | −4.67 dB, +14.83° | Match |
| 649.7 Hz (f₀) | +0.29 dB, 0.0° | +0.293 dB, +0.004° | Match |
| 800 Hz | +3.9 dB, −12.2° | +3.87 dB, −12.20° | Match |
| 1 kHz | +7.3 dB, −25.3° | +7.33 dB, −25.32° | Match |
| Frequency where the phase crosses 0° | 649.7 Hz | 649.7 Hz (+0.29 dB) | Match |

</details>

## Sources

Original work. The instrument names and operation follow Digilent's
[WaveForms Reference Manual](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(the Network section). The f₀ = 1/(2πRC√6) and the amplitude of 1/29 of the CR phase-shift oscillator are the derivation
from the circuit equations often used in textbooks (checked by the author).
