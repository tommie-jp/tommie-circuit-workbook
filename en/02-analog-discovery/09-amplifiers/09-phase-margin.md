---
book: analog-discovery
chapter: 9
id: 9-9
title: Phase margin (breaking the loop)
tier: 200
source: 自作 (計器の操作は Digilent の Using the Network Analyzer)
board: BB
ja: c941004098dee050f91107ebbba311dd682ae0f7
---

# 9-9 Phase margin (breaking the loop)

Whether a feedback amplifier is unlikely to oscillate is decided by the **loop gain** T = Aβ (β is beta; the product
of the op amp's open-loop gain A and the feedback factor β). At the frequency f<sub>c</sub> where |T| is 1 (0 dB), how
far the phase of T is from −180° — this is the **phase margin** (PM). The smaller it is, the more the step response
overshoots and rings, and at 0 the circuit oscillates.

To measure T, break the feedback loop at one point, inject from one side and receive on the other. Here the loop is
**regarded as broken at the op amp input**. The op amp multiplies the input difference V<sub>e</sub> = V<sub>+</sub>
− V<sub>−</sub> by A, and that is multiplied by β and returns to V<sub>−</sub> (the feedback V<sub>fb</sub>).
So **V<sub>fb</sub> / V<sub>e</sub> = Aβ = T**. The AD3 Scope has differential inputs, so with CH1 across the + and −
inputs, it reads V<sub>e</sub> directly. T can be measured with the circuit still closed (and the DC operating point
unchanged).

The subject is the LM358 non-inverting amplifier of 9-2 (gain 11). Adding Cp at the feedback point fb puts a second
pole in β and reduces the phase margin. This exercise puts numbers, through Network, on the "why it rings" of 4-20
of the circuits book (capacitive load and phase compensation).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/circuit/09-phase-margin.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Cp added at fb, CH1 is error Ve, CH2 is Vfb
parts:
  AD:
    type: device
    at: 1,2
    turn: mirror
    label: Analog Discovery
    pins: [2+, 1-, 1+, V+, W1, 2-, GND]
  Cin: capacitor 6,6 8,6 1u
  R1: resistor 8,4 8,6 100k
  R2: resistor 9,6 9,8 100k
  U1: opamp 13,6.35 +up LM358
  Rf: resistor 18,8 16,8 10k
  Rg: resistor 12,8 12,10 1k
  Cg: capacitor 12,10 12,12 10u
  Cp: capacitor 14.5,8 14.5,10 2.2n
  G1: ground 9,8
  G2: ground 12,12
  G3: ground 14.5,10
  G4: ground 4,12
wires:
  - AD.V+ -| 8,4
  - AD.W1 -| 6,6
  - 8,6 -- 9,6
  - 9,6 -- 10,6
  - AD.1+ -| 10,6
  - 10,6 -| U1.+
  - U1.- -| 12,8
  - 12,8 -- 14.5,8
  - 14.5,8 -- 16,8
  - U1.out -| 18,8
  - AD.1- -| 16.5,3
  - 16.5,3 -- 16.5,7
  - 16.5,7 -- 16,7
  - 16,7 -- 16,8
  - AD.2+ -| 17,3.5
  - 17,3.5 -- 17,7
  - 17,7 -- 16.5,7
  - AD.2- -| 4,12
  - AD.GND -| 4,12
style:
  pitch: 1.2
spice:
  U1: vp=5 vn=0
```

</details>

- R1, R2, Cin, Rf, Rg and Cg are the same as 9-2 (AC gain 1 + Rf / Rg = 11, DC gain 1)
- Cp (2.2 nF) goes from fb to GND. Together with the resistance seen from fb, Rf ∥ Rg = 909 Ω (ohms), it puts a pole
  in β at 1 / (2π (pi) × 909 Ω × 2.2 nF) = 79.6 kHz
- CH1 is differential, with 1+ on the + input and 1− on fb (the − input), and reads V<sub>e</sub>. CH2 has 2+ on fb and
  2− on GND and reads V<sub>fb</sub>

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/breadboard/09-phase-margin.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard and Analog Discovery (9-2 layout plus Cp)
board: half
parts:
  U1: dip8 @ e12 r180 LM358
  Cin: capacitor/ceramic a5 a8 1u
  R1: resistor c3 c8 100k
  R2: resistor d8 d12 100k
  Rf: resistor h17 h20 10k
  Rg: resistor i20 i24 1k
  Cg: capacitor/electrolytic g24(+) g27(-) 10uF v=16V
  Cp: capacitor/ceramic j20 -b20 2.2n
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [W1, V+, GND, 1+, 1-, 2+, 2-]
wires:
  - AD.V+ -- +t7 red
  - AD.GND -- -t9 black
  - AD.W1 -- b5 yellow
  - AD.1+ -- a13 orange
  - AD.1- -- a14 white
  - AD.2+ -- a20 purple
  - AD.2- -- -t22 black
  - a3 -- +t3 red
  - b8 -- b13 orange
  - a12 -- -t12 black
  - b15 -- b17 gray
  - c14 -- c20 green
  - e17 -- f17 gray
  - e20 -- f20 green
  - j12 -- -b12 black
  - g13 -- g14 green
  - j15 -- +b15 red
  - j27 -- -b27 black
  - +t29 -- +b29 red
  - -t30 -- -b30 black
```

</details>

- From the layout of 9-2, three instrument wires are changed and one Cp is added. 1+ (orange) is on column 13 of
  3=IN1+, 1− (white) on column 14 of 2=IN1−, and 2+ (purple) on column 20 of fb in the upper block (connected to
  2=IN1− through `c14 -- c20`)
- Cp goes straight from column 20 of fb in the lower block (j20) to the bottom − rail. It is the same column 20 as Rf
  and Rg, so the fb wire does not need to be extended
- The follower of the unused second amplifier, the supply and the rail jumpers are the same as 9-2

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, turn on Master Enable |
| Network | Sweep 10 kHz–1 MHz, 101 points, amplitude 20 mV, Reference = CH1 (V<sub>e</sub>), DUT = CH2 (V<sub>fb</sub>), average 4 times (rough guide) |
| Wavegen and Scope (step response) | W1: Square, 2 kHz, Amplitude 5 mV. On the Scope, set CH2 to AC coupling with the BNC adapter (as in 9-1), and move CH1 so that 1+ is on W1 and 1− on GND |

The Gain that Network draws is |T|, and the Phase is the phase of T. **Add 180° to the Phase at the frequency where the
Gain crosses 0 dB to get the phase margin.** The sweep does not go below 10 kHz because the larger |T| is, the smaller
V<sub>e</sub> becomes (1 / |1 + T| of W1), and below the 2 mV at 10 kHz it becomes hard to read.
With the amplitude at 20 mV, the output stays within 2.5 V ± 0.5 V even at the peak with Cp 10 nF (2.3 times in the
closed loop).

Also look at the step response of the closed loop. The smaller the phase margin, the larger the overshoot.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/scope/09-phase-margin.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Step (Cp 2.2 nF), fb overshoots 19 % (calc.)
time: 5us/div
trigger: ch1 rising 0V at -4div
ch1: {wave: square 2kHz 5mV, range: 2mV/div}
ch2: {wave: ch1 | lc 85.06kHz 1.069, range: 2mV/div}
cursors: [0, 6.65us]
measure: [vpp, vmax]
```

</details>

Fig. 3 shows calculated values for Cp 2.2 nF. From the two poles of T, the closed loop becomes a second-order
low-pass (f<sub>0</sub> = √(90.9 kHz × 79.6 kHz) = 85.1 kHz, Q = √(90.9 / 79.6) = 1.07), and it overshoots a 10 mV
step by 1.9 mV (19 %). The peak is at 6.65 µs (microseconds), at cursor X2. CH2, AC coupled, shows only the AC part of
fb: the wave at the feedback point (gain 1), not the output with a gain of 11.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Op amp | LM358 (the second amplifier is made a follower so that its input is fixed) |
| R1, R2 | Resistor (1/4 W) | 100 kΩ (2.5 V bias for the + input) |
| Cin | Multilayer ceramic capacitor | 1 µF (105) |
| Rf | Resistor (1/4 W) | 10 kΩ |
| Rg | Resistor (1/4 W) | 1 kΩ |
| Cg | Electrolytic capacitor | 10 µF (makes the DC gain 1) |
| Cp | Multilayer ceramic capacitor | 2.2 nF (222). Swap in 10 nF (103) for comparison |
| — | Power supply | V+ of the Analog Discovery (5 V) |

## Values to check

Calculated values, assuming the LM358 is a single pole with a GBW of 1 MHz (as in 9-2). T = (90.9 kHz / jf) ×
1 / (1 + jf / f<sub>p</sub>), f<sub>p</sub> = 1 / (2π × 909 Ω × Cp).

| Cp | f<sub>p</sub> | f<sub>c</sub> (\|T\| = 0 dB) | Phase at f<sub>c</sub> | Phase margin | Step overshoot |
| --- | --- | --- | --- | --- | --- |
| none | — | 90.9 kHz | −90.0° | 90.0° | 0 % |
| 2.2 nF | 79.6 kHz | 68.8 kHz | −130.8° | 49.2° | 19 % |
| 10 nF | 17.5 kHz | 38.0 kHz | −155.3° | 24.7° | 49 % |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/09-amplifiers/graph/09-phase-margin.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Loop gain T (CH2/CH1), PM is phase at 0 dB vs −180°
x: Frequency Hz log 10k..1M
y:
  - Gain dB -40..30
  - Phase deg -180..-90
lines:
  No Cp dB: 20*log10(90909/x)
  Cp 2.2 nF dB: 20*log10(90909/x) - 10*log10(1+(x/79577)^2)
  Cp 10 nF dB: 20*log10(90909/x) - 10*log10(1+(x/17507)^2)
  Phase no Cp deg: -90 + 0*x
  Phase Cp 2.2 nF deg: -90 - atan(x/79577)*180/pi
  Phase Cp 10 nF deg: -90 - atan(x/17507)*180/pi
notes:
  - level 0dB
  - mark 38.0k
  - mark 68.8k
  - mark 90.9k
```

</details>

- The larger Cp, the lower f<sub>c</sub>, and the closer the phase there gets to −180°. A phase margin of 45° is often
  used as a design guide; 2.2 nF is just above it, 10 nF far below
- A real LM358 also has poles above 1 MHz, which add a few degrees of lag even at f<sub>c</sub> = 90.9 kHz (rough
  guide). That is why a measured phase margin comes out a few degrees smaller than the table
- The input capacitances of CH1 and CH2 (24 pF each) also hang on fb and add about 48 pF to Cp. That is 2 % of
  2.2 nF and lowers f<sub>p</sub> by 2 %

## Verification with LTspice

`sim/09-phase-margin.cir` (AC) and `sim/09-phase-margin-step.cir` (step response, 10 mV step) solve Fig. 1, run with Cp at 1 pF (equivalent to none), 2.2 nF and 10 nF.
The op amp is the same one-pole general model as 9-2 (GBW 1 MHz, SR 0.3 V/µs). **It is an assumption, not a measured value**.
T is read as the complex value V(fb) / (V(+ input) − V(fb)), and the phase margin is found from the angle of the real and imaginary parts of T at f<sub>c</sub>.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| f<sub>c</sub> (none, 2.2 nF, 10 nF) | 90.9, 68.8, 38.0 kHz | 90.9, 68.8, 38.0 kHz | Agrees |
| Phase margin (none, 2.2 nF, 10 nF) | 90.0, 49.2, 24.7° | 90.0, 49.2, 24.7° | Agrees |
| \|T\| at 20 kHz (2.2 nF) | 4.4 times (12.9 dB) | 4.41 times | Agrees |
| Closed-loop peak (2.2 nF, 10 nF) | 1.20 times, 2.3 times | 1.21, 2.33 times | Agrees |
| Step overshoot (none, 2.2 nF, 10 nF) | 0, 19, 49 % | 0.5, 19.5, 50.0 % | Agrees |

</details>

With a 40 mV step, the overshoot at 10 nF fell to 43 % (the error voltage is large and the model's slew rate limits
it). This is why the step in Fig. 3 is 10 mV.

## Sources

Original work. Instrument names and operation follow Digilent's
[Using the Network Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-network-analyzer).
The GBW of the LM358 is a typical value from the manufacturer's [datasheet](https://www.ti.com/lit/ds/symlink/lm358.pdf).
See also: [Negative feedback (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/負帰還)
