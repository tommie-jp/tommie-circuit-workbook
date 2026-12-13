---
book: circuits
chapter: 8
id: 8-14
title: Capacitive Touch — Change of Oscillation Frequency
tier: 200
source: 自作
board: BB
era: 今
ja: 7c7d1b1a021bcfacdb00edc3a9bfd3ee243fec58
---

# 8-14 Capacitive Touch — Change of Oscillation Frequency

The touch switch of 8-3 **connected** two electrodes with a finger and drove a transistor with the current through the skin.
The touch of a smartphone screen or an elevator button has its electrode under an insulator, and no current flows.
Instead, it uses the fact that **the capacitance of the electrode increases when a finger comes near**. The human body is a conductor with about 100 pF (picofarads) of capacitance to earth,
and when a finger approaches the electrode, the capacitance from the electrode through the finger to earth is added to the capacitance of the electrode.

The change of capacitance is small, tens of pF, and cannot be seen at DC. So the electrode is placed in parallel with the C of the 40106 RC oscillation of 3-8.
The frequency is 1 / (0.81 × R × C), so **when C increases, the frequency drops**. Turning capacitance into frequency and counting it is
the basic form of the touch inputs of microcontrollers and of touch sensor ICs.

In this exercise the same oscillator is built twice. One is the reference (no electrode), and the electrode is connected to the other.
The two outputs are shown side by side on the oscilloscope of the Analog Discovery 3 (AD3), and you see the frequency of one of them drop by about 20 % only while you touch it.
The reference is there to subtract the part where the two move together with temperature or supply voltage, leaving only the part due to the finger (real touch ICs also compare against a reference).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/circuit/14-capacitive-touch.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Two 40106 RC oscillators (A reference, B electrode)
parts:
  RfA: resistor 3,2 5,2 1M
  C1: capacitor 3,4 3,6 100p
  GC1: ground 3,6
  U1E: not 4,4 CD40106B
  U1F: not 7,4 CD40106B
  M1: voltmeter 9,4 9,6 l=$\mathrm{CH1}$
  GM1: ground 9,6
  RfB: resistor 3,8 5,8 1M
  C2: capacitor 3,10 3,12 100p
  GC2: ground 3,12
  CT: capacitor 1.6,9 1.6,11 30p l=$C_{\mathrm{T}}$
  GCT: ground 1.6,11
  U1A: not 4,10 CD40106B
  U1B: not 7,10 CD40106B
  M2: voltmeter 9,10 9,12 l=$\mathrm{CH2}$
  GM2: ground 9,12
  VDD: vcc 12,2 5V
  C3: capacitor 12,2 12,4 100n
  GC3: ground 12,4
wires:
  - 3,2 -- 3,4 -- U1E.in
  - 5,2 -- 5,4
  - U1E.out -- 5,4 -- U1F.in
  - U1F.out -- 9,4
  - 3,8 -- 3,9 -- 3,10 -- U1A.in
  - 1.6,9 -- 3,9
  - 5,8 -- 5,10
  - U1A.out -- 5,10 -- U1B.in
  - U1B.out -- 9,10
notes:
  - text 1,7 blue left: "CT is the finger touching the electrode (equivalent circuit)"
  - text 11,6 blue left: "C3 is between PIN 14 (VDD) and PIN 7 (VSS) of U1"
style:
  grid: on
  pitch: 1.2
```

</details>

- **Oscillator A (U1E, U1F)**: the same form as 3-8, with Rf changed to 1 MΩ (megohm) and C to 100 pF. If the thresholds are typical (V<sub>T+</sub> 2.9 V and V<sub>T−</sub> 1.9 V at 5 V),
  the period is 0.81 × R × C. Besides the 100 pF part, the capacitance of the wiring and of the 40106 input (stray capacitance) is in parallel with C. **Assuming** the stray capacitance is 10 pF,
  T = 0.812 × 1 MΩ × 110 pF ≈ 89 µs (microseconds), and the frequency is about **11.2 kHz**.
- **Oscillator B (U1A, U1B)**: the same parts as A, with the electrode connected to the top of C2 (the input of U1A). Untouched, it runs at about 11.2 kHz, the same as A.
- **When touched** (CT), the capacitance of the finger is in parallel with C2. **Assuming** CT is 30 pF, C becomes 140 pF, the period about 114 µs and the frequency about **8.8 kHz** (about 21 % lower).
- C is made as small as 100 pF so that the tens of pF of a finger make a large relative change. With C at 10 nF (3-8), 30 pF would be only 0.3 % and hard to tell apart.
  In exchange the period becomes shorter, so Rf is raised to 1 MΩ to bring it back to around 10 kHz.
- U1F and U1B are buffers (as in 3-8). Touching the oscilloscope probe (the AD3 input is 1 MΩ and a little over 10 pF) directly to the C point of the oscillator
  adds the probe capacitance to C and changes the frequency. Looking at the buffer output does not affect the oscillation.
- U1 is a single 40106, and 4 of its 6 circuits are used. The circuit names (A–F) are the terminal names of the TI CD40106B: the inputs are A–F and the outputs G–L.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/breadboard/14-capacitive-touch.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Two oscillators on one 40106 (top A, bottom B)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Supplies, CH1)
    pins: [V+, GND, 1+, 1-]
  U1: dip14 @ e12 CD40106B
  C3: capacitor/ceramic c9 c12 100n
  RfA: resistor b16 b20 1M
  C1: capacitor/ceramic c20 c24 100p
  C2: capacitor/ceramic h4 h8 100p
  RfB: resistor i8 i13 1M
  PAD:
    type: device
    at: bottom
    label: Touch electrode (2 cm copper tape + vinyl tape)
    pins: [PAD]
  SC:
    type: device
    at: bottom
    label: Analog Discovery 3 (CH2)
    pins: [2+, 2-]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - -t1 -- -b1 black
  - +t12 -- a12 red
  - a9 -- -t9 black
  - j18 -- -b18 black
  - d15 -- d20 yellow
  - a24 -- -t24 black
  - c16 -- c13 green
  - a17 -- -t17 black
  - j16 -- -b16 black
  - g12 -- g8 blue
  - j4 -- -b4 black
  - g13 -- g14 orange
  - AD.1+ -- a14 yellow
  - AD.1- -- -t27 black
  - PAD.PAD -- j8 white
  - SC.2+ -- j15 blue
  - SC.2- -- -b22 black
```

</details>

- 5 V goes from V+ of the AD3 Supplies to the top + rail. Join the top and bottom − rails at the left end.
- Insert the **40106** across the gap with the notch to the left. PIN 14 (VDD) goes to the + rail and PIN 7 (VSS, column 18 lower) to the − rail. C3 is in columns 9–12 (upper), next to PIN 14.
- **Oscillator B (lower block, same layout as 3-8)**: extend PIN 1 (A, column 12) to column 8 with a blue wire, and connect C2 (columns 4–8) and RfB (columns 8–13).
  Join PIN 2 (G, column 13) and PIN 3 (B, column 14) with an orange wire. PIN 4 (H, column 15) is the buffer output. **Insert the electrode wire in `j8` of column 8**.
- **Oscillator A (upper block)**: extend PIN 11 (E, column 15 upper) to column 20 with a yellow wire, and connect C1 (columns 20–24, column 24 to the − rail) and RfA (columns 16–20).
  Carry PIN 10 (K, column 16) to PIN 13 (F, column 13) with a green wire. PIN 12 (L, column 14) is the buffer output.
- **Unused inputs**: PIN 5 (C, column 16 lower) and PIN 9 (D, column 17 upper) go to the − rail. The unused outputs (PIN 6 I, PIN 8 J) are left unconnected.
- **Electrode**: cut copper tape (or aluminum foil if you have none) into a 2 cm square, stick it on cardboard and cover it with vinyl tape (so that the finger does not touch the metal directly).
  Solder a wire to the copper tape or hold it with an alligator clip, and run it to `j8` in 10 cm or less. With a long wire, its capacitance and a hand near the wire also move the frequency.
- On the oscilloscope, insert 1+ in the output of A (`a14` upper) and 2+ in the output of B (`j15` lower).
- The current is a few mA or less for the 40106 (the 10 kHz switching and 5 µA into the 1 MΩ of the oscilloscope input). This fits easily within the AD3 Supplies and the range of the breadboard.

## Instrument settings

The instrument is the AD3. Set V+ of the Supplies to 5 V. On Scope, CH1 goes on A (reference) and CH2 on B (electrode), horizontal 50 µs/div, vertical 2 V/div for both
(CH1 placed at the top, CH2 at the bottom). Trigger on a rising edge of CH1 at 2.5 V. Show Frequency for both in Measurements.
The two oscillate independently, so the CH2 wave appears to drift relative to CH1. Read the frequency from the numbers in Measurements.

The screen you should see (with a finger touching the electrode. Calculated values that **assume** 10 pF of stray capacitance and 30 pF of finger capacitance, not measured).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/08-sensors/scope/14-capacitive-touch.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Touched, B (CH2) runs about 20 % below A (CH1)
time: 50us/div
trigger: ch1 rising 2.5V at -4div
ch1: {wave: pulse 11.14kHz 2.5V offset 2.5V duty 52.1%, range: 2V/div, position: 1div}
ch2: {wave: pulse 8.76kHz 2.5V offset 2.5V duty 52.1%, range: 2V/div, position: -3.5div}
measure: [freq, period, duty]
cursors: [0, 114.2us]
```

</details>

- Untouched, CH1 and CH2 are both about 11.1 kHz (a few % apart from the spread of the parts. The difference is much smaller than the change on touching).
- Touch the electrode and only CH2 drops to about 8.8 kHz. The difference between cursors X1 and X2 (114 µs) is one period of B while touched.
- Even with the finger about 1 cm away from the electrode, the frequency drops a little (the closer the distance, the larger the capacitance). It responds even through the vinyl tape because
  it senses capacitance, not current.
- **Watch your other hand**: if your other hand touches something connected to the GND of the AD3 (the case of the PC), the capacitance from the finger to earth looks larger, and the change increases.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | CMOS hex Schmitt inverter (4 circuits used) | 40106 (TI CD40106B or similar) |
| RfA, RfB | Resistor (1/4 W, for the oscillator) | 1 MΩ |
| C1, C2 | Ceramic capacitor (for the oscillator. CH or C0G characteristic, which drifts little with temperature, is better) | 100 pF (101) |
| C3 | Multilayer ceramic capacitor (decoupling) | 0.1 µF (104) |
| — | Touch electrode | 2 cm square of copper tape or aluminum foil + vinyl tape, wire 10 cm or less |
| — | Power supply | 5 V (V+ of the AD3 Supplies, about 1 mA) |

## Values to check

The frequencies are calculated values. The stray capacitance and the finger capacitance are assumptions and change with the wiring, the size of the electrode and how you touch. The spread of the thresholds also moves them by a few %.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Frequency of A (CH1) | About 11.1 kHz | f = 1 / (0.81 × 1 MΩ × (100 + 10) pF). The stray capacitance is part of C too |
| Frequency of B, untouched (CH2) | About 11.1 kHz (within a few % of A) | The same parts give the same frequency |
| Frequency of B, touched | About 8.8 kHz (about 21 % lower) | The finger capacitance (assumed 30 pF) is in parallel with C2 |
| Period of B while touched | About 114 µs | 0.81 × 1 MΩ × 140 pF |
| Duty cycle (both) | About 52 % | While the buffer output is H, the output of U1E or U1A is L (discharge, 0.423 × RC). The inverse of the U1 output of 3-8 (48 %) |
| Finger capacitance worked back | (f<sub>A</sub> ÷ f<sub>B</sub> − 1) × 110 pF | The ratio of the two frequencies gives the finger capacitance in pF |

## Verification with LTspice

`sim/14-capacitive-touch.cir` solves oscillators A and B at the same time, with CT of B stepped between 0 and 30 pF. The 40106 is replaced with the SCHMITT of LTspice
(V<sub>T+</sub> 2.9 V, V<sub>T−</sub> 1.9 V), and 10 pF of stray capacitance is placed in parallel with both C (assumption).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Frequency of A | About 11.2 kHz (calculated 11.19 kHz) | 11.14 kHz | Agrees (lower by the 0.1 µs switching delay) |
| Frequency of B, untouched | Same as A | 11.14 kHz | Agrees |
| Frequency of B, touched (CT 30 pF) | About 8.8 kHz (calculated 8.79 kHz) | 8.76 kHz | Agrees (−21.4 %) |
| Top and bottom of the C2 voltage | 2.9 V and 1.9 V | 2.90 V and 1.90 V | Agrees (swings between the thresholds) |

</details>

The finger capacitance of 30 pF is an assumption and changes a lot with the size of the electrode, the thickness of the vinyl tape and the capacitance between the body and earth. Once measured,
write in the text the value worked back with the equation in the last row of "Values to check".

## Sources

Original work. The thresholds are from the Texas Instruments [CD40106B datasheet](https://www.ti.com/lit/ds/symlink/cd40106b.pdf) (typical V<sub>T+</sub> and V<sub>T−</sub> at 5 V, as in 3-8).

See also: [Capacitive sensing (Wikipedia)](https://en.wikipedia.org/wiki/Capacitive_sensing)
