---
book: circuits
chapter: 9
id: 9-10
title: Superheterodyne (6 Transistors, IF 455 kHz)
tier: 200
source: 自作
board: BB
era: 古
ja: ee17f25168792b1e7705b0e620f88bad493d1c3e
---

# 9-10 Superheterodyne (6 Transistors, IF 455 kHz)

The radios of 9-3 and 9-9 amplify and detect at the frequency of the wanted station itself (the straight method), so if you add tanks to sharpen the tuning, it is hard to move them all together.
A **superheterodyne** first **converts** the received radio wave **to a fixed frequency (the intermediate frequency, IF = 455 kHz)** and then amplifies it.
The IF is the same whatever the station, so tuned stages fixed at 455 kHz (IFTs, intermediate frequency transformers) can be stacked to gain amplification and selectivity.
You build the classic of Japanese transistor radios of the Showa era, the 6-transistor superhet, at 5 V.
The breakdown is the frequency converter (Q1), 2 IF amplifier stages (Q2, Q3), the audio driver (Q4) and the push-pull output (Q5, Q6). The detector diode (D1) is not counted.
The AM signal from W1 of the Analog Discovery goes in, and Spectrum shows the collector of Q1 (Fig. 7) and the oscilloscope shows before and after detection (Fig. 8).

## Schematic

The schematic is split into 3 sheets in signal order. Terminals with the same name (IF, IFB, AF) connect to each other.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/circuit/10-superheterodyne-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Frequency converter, LO and mixer in 1 transistor
parts:
  W1: sine 2,5 2,7 l=$\mathrm{W1}$
  GW1: ground 2,7
  Cw: capacitor 2,3 4,3 10p
  VC1a: capacitor-var 5,3 5,7 l=$\mathrm{VC}_{1a}$
  GVa: ground 5,7
  T1: transformer 7,5
  VCC: vcc 9,6 5V
  R1: resistor 9,6 9,8 33k
  R2: resistor 8,8 8,10 10k
  GR2: ground 8,10
  Cb: capacitor 6,8 6,10 0.01u
  GCb: ground 6,10
  Q1: npn 11,5
  Re: resistor 11,8 11,10 1k
  GRe: ground 11,10
  Cc2: capacitor 12,8 13,8 0.01u
  T2: transformer 15,5
  VCC: vcc 15,3 5V
  Cp: capacitor 17,7 17,9 270p
  VC1b: capacitor-var 17,9 17,11 l=$\mathrm{VC}_{1b}$
  GVb: ground 17,11
  T3: transformer 20,5
  Ci1: capacitor 18,4 18,7 180p l=$\mathrm{C}$
  IF: port 22,4
  IFB: port 22,7
wires:
  - 2,5 -- 2,3
  - 4,3 -- 5,3
  - 5,3 -| T1.A1
  - T1.A2 |- 5,7
  - T1.B1 -| 10,5
  - 10,5 -- Q1.B
  - T1.B2 -| 8,8
  - 6,8 -- 8,8
  - 8,8 -- 9,8
  - Q1.E -- 11,8
  - 11,8 -- 12,8
  - 13,8 -| T2.A2
  - T2.A1 -| 14,3
  - 14,3 -- 15,3
  - 15,3 -- 16,3
  - T2.B1 -| 16,3
  - T2.B2 -| 17,7
  - 17,7 -- 18,7
  - 18,7 -- 19,7
  - 19,7 -| T3.A2
  - Q1.C -- 11,1
  - 11,1 -- 19,1
  - 19,1 -- 19,4
  - 19,4 |- T3.A1
  - 18,4 -- 19,4
  - T3.B1 -| 22,4
  - T3.B2 -| 22,7
notes:
  - text 7,2 small center: bar antenna
  - text 15.5,2 small center: LO coil (red)
  - text 20,8 small center: IFT1 (yellow)
  - box 17,3 20,7 blue
  - text 19.5,2 small blue left: 180pF inside IFT
  - arrow 13,2.5 13,1 green
  - text 13,2.5 small green right: analyzer
style:
  pitch: 1.2
```

</details>

- **The local oscillator (LO) is the received frequency + 455 kHz**: f<sub>LO</sub> = f<sub>RF</sub> + f<sub>IF</sub>. For a station at 1000 kHz it is 1455 kHz. Q1 does both the LO (oscillation) and the mixer in one transistor (a self-oscillating converter)
- **Oscillation**: the primary of T2 (LO coil, red; the left winding) feeds back to the emitter of Q1 through Cc2, and the secondary (right) forms a tank with Cp and VC1b.
  If it does not oscillate, reverse the direction of one of the windings. The real part has a tapped 3-terminal winding + a 2-terminal winding; the figure simplifies it to 2 windings
- **Mixer**: the RF from T1 (bar antenna) goes into the base, and the LO into the emitter.
  V<sub>BE</sub>–I<sub>C</sub> curves exponentially, so the collector current holds,
  besides f<sub>RF</sub> and f<sub>LO</sub>, the **difference f<sub>LO</sub> − f<sub>RF</sub> = 455 kHz** and the sum (2455 kHz).
  T3 (IFT1, yellow) is tuned to 455 kHz, and only the difference passes to the next stage
- **Bias**: R1 (33 kΩ) and R2 (10 kΩ) put the base at 5 × 10/43 ≈ 1.16 V, and
  I<sub>E</sub> = (1.16 − 0.6)/1 kΩ ≈ 0.56 mA (calculated value with V<sub>BE</sub> = 0.6 V. 0.53 mA in LTspice). Keeping the current low gives less noise and gentler oscillation
- **W1 and Cw (10 pF)**: the AM signal (W1) that stands in for a broadcast goes into the tank through a small capacitance. To listen to broadcasts, remove it together with Cw
- **Tuning of the IFTs**: an IFT has a built-in tuning capacitor (around 180 pF), and L = 1/((2π (π is pi) × 455 kHz)² × 180 pF) ≈ 680 µH. Turn the core to tune it to 455 kHz.
  The dashed box is the inside of the can, with the built-in 180 pF across the primary (A1, A2). The secondary (B1, B2) is not tuned (most 7mm-square IFTs have it built in on the primary only)

### Two-gang variable capacitor and tracking

VC1a (antenna) and VC1b (LO) are a two-gang variable capacitor turning on one shaft. For the medium wave band of 531–1602 kHz, the LO moves over 986–2057 kHz.

- **The frequency ratios differ**: the antenna side is 1602/531 = 3.02 times (9.1 times in capacitance), the LO side is 2057/986 = 2.09 times (4.4 times in capacitance).
  With equal-capacitance gangs as they are, the LO turns too far and the difference cannot be kept at 455 kHz
- **Narrow it with a padder**: put Cp (padding capacitor, 270 pF) in series on the LO side to narrow how the capacitance changes,
  and align the top end with the trimmer (in parallel with VC1b) and the bottom end with the core of the coil (**tracking**)
- The next table is calculated values. With a primary of 330 µH for T1, 20 pF of stray capacitance and trimmer on the VC1a side and equal-capacitance gangs,
  the LO coil 187.25 µH, the VC1b trimmer 26.8 pF and Cp 271.5 pF were solved so that the difference is 0 at 600, 1000 and 1400 kHz
  (rounded to 187 µH and 27 pF, each row moves within 3.4 kHz; with Cp at 270 pF too, within 1.5 kHz).
  VC1 = 1/((2πf<sub>RF</sub>)² × 330 µH) − 20 pF, and f<sub>LO</sub> is the resonance of 187.25 µH with "(VC1 + 26.8 pF) in series with Cp":

| Received f<sub>RF</sub> | VC1 capacitance | LO f<sub>LO</sub> | Difference − 455 kHz |
| --- | --- | --- | --- |
| 531 kHz | 252 pF | 991.5 kHz | +5.5 kHz |
| 600 kHz | 193 pF | 1055.0 kHz | 0 |
| 800 kHz | 100 pF | 1251.2 kHz | −3.8 kHz |
| 1000 kHz | 57 pF | 1455.0 kHz | 0 |
| 1200 kHz | 33 pF | 1657.9 kHz | +2.9 kHz |
| 1400 kHz | 19 pF | 1855.0 kHz | 0 |
| 1602 kHz | 10 pF | 2045.2 kHz | −11.8 kHz |

- In the middle of the band the error is about ±4 kHz, within the IF passband (±4–5 kHz with 3 IFT stages, rough guide). At the ends of the band the sensitivity drops.
  What passes the IFTs is the station at f<sub>LO</sub> − 455 kHz, so
  **the LO decides the station, and the antenna tank decides only the sensitivity**

### Image frequency

A radio wave at **f<sub>LO</sub> + 455 kHz = f<sub>RF</sub> + 910 kHz** also differs from the LO by 455 kHz (the image).
While receiving 1000 kHz it is **1910 kHz**. Only the antenna tank (T1, VC1a) stops it; the IFTs cannot. If the Q of the tank is 50 (rough guide), the attenuation at 1910 kHz is
Q × (1910/1000 − 1000/1910) ≈ 69 times (about 37 dB), a calculated value.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/circuit/10-superheterodyne-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Two IF amplifier stages and detector
parts:
  IF: port 1,3
  IFB: port 1,7
  VCC: vcc 2,5 5V
  R3: resistor 2,5 2,7 33k
  R4: resistor 2,7 2,9 10k
  GR4: ground 2,9
  Cb2: capacitor 4,7 4,9 0.01u
  GCb2: ground 4,9
  Q2: npn 6,3
  Re2: resistor 6,6 6,8 1k
  GRe2: ground 6,8
  Ce2: capacitor 8,6 8,8 0.01u
  GCe2: ground 8,8
  T4: transformer 10,3
  Ci2: capacitor 8,2 8,4 180p l=$\mathrm{C}$
  VCC: vcc 9,1 5V
  R6: resistor 11,7 11,9 10k
  GR6: ground 11,9
  Cb3: capacitor 13,7 13,9 0.01u
  GCb3: ground 13,9
  VCC: vcc 15,5 5V
  R5: resistor 15,5 15,7 22k
  Q3: npn 17,3
  Re3: resistor 17,6 17,8 1k
  GRe3: ground 17,8
  Ce3: capacitor 19,6 19,8 0.01u
  GCe3: ground 19,8
  T5: transformer 21,3
  Ci3: capacitor 19,2 19,4 180p l=$\mathrm{C}$
  VCC: vcc 20,1 5V
  GT5: ground 22,6
  CH2: voltmeter 24,4 24,6 l=$\mathrm{CH2}$
  GCH2: ground 24,6
  D1: diode 25,3 27,3 1N60
  Cd: capacitor 28,3 28,5 0.01u
  GCd: ground 28,5
  CH1: voltmeter 31,3 31,5 l=$\mathrm{CH1}$
  GCH1: ground 31,5
  VR: potentiometer 34,3 34,5 l=$\mathrm{VR}$
  GVR: ground 34,5
  AF: port 36,4
wires:
  - 1,3 -- Q2.B
  - 1,7 -- 2,7
  - 2,7 -- 4,7
  - Q2.E -- 6,6
  - 6,6 -- 8,6
  - Q2.C -- 6,2
  - 6,2 -- 7,2
  - 7,2 |- 8,4
  - 8,4 |- T4.A2
  - T4.A1 -| 8,2
  - T4.A1 -| 9,1
  - T4.B1 -| 16,3
  - 16,3 -- Q3.B
  - T4.B2 -| 11,7
  - 11,7 -- 13,7
  - 13,7 -- 15,7
  - Q3.E -- 17,6
  - 17,6 -- 19,6
  - Q3.C -- 17,2
  - 17,2 -- 18,2
  - 18,2 |- 19,4
  - 19,4 |- T5.A2
  - T5.A1 -| 19,2
  - T5.A1 -| 20,1
  - T5.B1 -| 23,3
  - 23,3 -- 24,3
  - 24,3 -- 25,3
  - 24,3 -- 24,4
  - T5.B2 -| 22,6
  - 27,3 -- 28,3
  - 28,3 -- 31,3
  - 31,3 -- 34,3
  - VR.w -| 36,4
notes:
  - text 34,6 small center: 10kΩ (A)
  - text 9,5 small center: IFT2 (white)
  - box 8,2 10,4 blue
  - text 10.5,1 small blue left: 180pF inside IFT
  - text 20,5 small center: IFT3 (black)
  - box 19,2 21,4 blue
  - text 21.5,1 small blue left: 180pF inside IFT
style:
  pitch: 1.1
```

</details>

- **IF amplifiers**: Q2 and Q3 are common emitter. Q2 is biased by R3 (33 kΩ), R4 (10 kΩ) and Re2 (1 kΩ) to the same I<sub>E</sub> ≈ 0.56 mA as Q1.
  Q3 has its base at 5 × 10/32 ≈ 1.56 V from R5 (22 kΩ) and R6 (10 kΩ), and I<sub>E</sub> = (1.56 − 0.6)/1 kΩ ≈ 0.96 mA (calculated value).
  Ce2 and Ce3 (0.01 µF, 35 Ω at 455 kHz) put the emitters at GND for AC
- The DC for each base comes in through the secondary of the IFT, and the bottom end of the secondary (IFB) is dropped to AC ground by Cb2 and Cb3
- **IFT colors**: LO coil red, IFT1 yellow, IFT2 white, IFT3 black. The turns ratio differs from stage to stage, so do not swap them out of color order
- **Detection**: D1 (1N60, germanium) takes out the envelope of the secondary of IFT3. Cd (0.01 µF, 35 Ω at 455 kHz) drops the IF, and
  its time constant of 100 µs with VR (10 kΩ) meets the condition for following 1 kHz at 30% modulation (τ (tau) < √(1 − m²)/(m·2πf) ≈ 506 µs)
- The AGC (9-25) that feeds the detector DC back to the base of Q2 is left out (turn VR down for strong stations)

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/circuit/10-superheterodyne-3.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 Audio amplifier, 1 driver and 2 push-pull transistors
parts:
  AF: port 1,8
  C1: ecap 3,8 2,8 10u
  Rb2: resistor 4,8 4,11 22k
  GRb2: ground 4,11
  Q4: npn 7,8
  Re4: resistor 7,10 7,12 100
  GRe4: ground 7,12
  VCC: vcc 9,1 5V
  R7: resistor 9,1 9,3 680
  D2: diode 9,3 9,5 1N4148
  D3: diode 9,5 9,7 1N4148
  Q5: npn 11,3
  VCC: vcc 11,1 5V
  Q6: pnp 11,7
  GQ6: ground 11,10
  Rf: resistor 8,13 10,13 30k
  C2: ecap 13,5 15,5 220u
  SP: speaker 17,5 17,7 l=$\mathrm{SP}$
  GSP: ground 17,7
wires:
  - 1,8 -- 2,8
  - 3,8 -- 4,8
  - 4,8 -- 6,8
  - 6,8 -- Q4.B
  - Q4.E -- 7,10
  - Q4.C -- 7,7
  - 7,7 -- 9,7
  - 9,7 -- Q6.B
  - 9,3 -- Q5.B
  - Q5.C -- 11,1
  - Q6.C -- 11,10
  - Q5.E -- 11,5
  - 11,5 -- Q6.E
  - 11,5 -- 12,5
  - 12,5 -- 13,5
  - 12,5 -- 12,13
  - 12,13 -- 10,13
  - 8,13 -- 6,13
  - 6,13 -- 6,8
  - 15,5 -- 17,5
notes:
  - text 18,6 small left: 8Ω
  - text 11.5,3.7 small left: 2SC2120
  - text 10.9,7.7 small right: 2SA950
style:
  pitch: 1.2
```

</details>

- **Driver stage (Q4)**: current flows from R7 (680 Ω) through D2 and D3 to the collector of Q4. If the midpoint (the emitters of Q5 and Q6) is at 2.5 V, the top of D2 is at 3.15 V and
  I = (5 − 3.15)/680 ≈ 2.7 mA. The emitter of Q4 is at 0.27 V and its base at 0.87 V (LTspice has V<sub>BE</sub> = 0.67 V and the base at 0.94 V)
- **Midpoint feedback**: Rf (30 kΩ) feeds DC from the midpoint back to the base and keeps the midpoint around 2.5 V
  (Rf carries 54 µA, the sum of the 40 µA of Rb2 and a base current of 14 µA. (2.5 − 0.87)/54 µA ≈ 30 kΩ, a calculated value with hFE = 200)
- **Push-pull (Q5, Q6)**: the NPN Q5 takes the upper half and the PNP Q6 the lower half. The 1.3 V of D2 and D3 lifts the 2 V<sub>BE</sub>s and reduces crossover distortion (2-10)
- **Output**: when the midpoint swings ±1.5 V, up to 1.5/8 ≈ 190 mA flows into 8 Ω, about 1.5²/(2 × 8) ≈ 0.14 W (calculated value). In LTspice it tops out at about 2.5 Vpp (±1.25 V, about 0.1 W) (taken to be set by the current margin on the driver side).
  The 2SC1815 (150 mA) is not enough, so Q5 and Q6 are the 2SC2120 and 2SA950 (800 mA).
  The low-frequency cutoff of C2 (220 µF) and 8 Ω is 1/(2π × 8 Ω × 220 µF) ≈ 90 Hz
- At full volume the output stage momentarily draws about 190 mA, right at the guide for the AD3 Supplies on USB power (200 mA at 5 V), so **power it from USB 5 V or batteries**. Connect the GND of the AD and the radio together

## Wiring diagram

The 180 pF in the dashed boxes of the schematic is inside the IFT can and has no pins, so it is not drawn. The IFTs (T3, T4, T5) are inserted as 4-pin parts A1, A2, B1, B2
(the check netlist of the schematic has 3 more parts, Ci1 to Ci3, but they only sit across the 2 terminals of the primary, so the connections are the same).
The circuit is split over 3 breadboards, and the 3 lines IF, IFB and AF and +5 V and GND are connected with wires (the boxes such as "To Fig. 5 board" are the other ends).
All 3 boards use the same 5 V, and the top and bottom rails are linked at the right end (columns 29 and 30; columns 62 and 63 in Fig. 5).
Only one pin or wire per hole. Red is +5 V, black is GND, orange is a link within the breadboard, green is a signal going in or out.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/breadboard/10-superheterodyne-1.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 4 Frequency converter breadboard, Q1
board: half
parts:
  PWR:
    type: device
    at: top
    label: Power 5V
    pins: [+5V, GND]
  BAR:
    type: device
    at: top
    label: Bar antenna T1
    pins: [A1, A2, B2, B1]
  AD:
    type: device
    at: bottom
    label: Analog Discovery
    pins: [GND, W1]
  VC1:
    type: device
    at: bottom
    label: 2-gang VC1
    pins: [A, E, B]
  NEXT:
    type: device
    at: bottom
    label: To Fig. 5 board
    pins: [IF, IFB]
  Cw: capacitor/ceramic h2 h4 10p
  R1: resistor b7 b9 33k
  Q1: transistor c11(B) c12(C) c13(E) 2SC1815
  R2: resistor g7 g5 10k
  Cb: capacitor/ceramic i7 i5 0.01u cap=right
  Re: resistor g13 g15 1k
  Cc2: capacitor/ceramic i13 i17 0.01u
  T2: transformer h17(A2) h18(A1) h19(B1) h20(B2)
  Cp: capacitor/ceramic g20 g22 270p cap=above
  T3: transformer h23(A2) h24(A1) h25(B1) h26(B2)
wires:
  - PWR.+5V -- +t1 red
  - PWR.GND -- -t2 black
  - AD.GND -- -b1 black
  - AD.W1 -- j2 green
  - BAR.A1 -- a4 yellow
  - BAR.A2 -- -t5 black
  - BAR.B2 -- a7 yellow
  - BAR.B1 -- a11 yellow
  - e4 -- f4 yellow
  - VC1.A -- j4 yellow
  - VC1.E -- -b9 black
  - VC1.B -- j22 yellow
  - +t9 -- a9 red
  - e7 -- f7 orange
  - -b5 -- j5 black
  - e13 -- f13 orange
  - -b15 -- j15 black
  - +b18 -- j18 red
  - +b19 -- j19 red
  - i20 -- i23 blue
  - d19 -- d24 orange
  - b12 -- b19 orange
  - e24 -- f24 orange
  - NEXT.IF -- j25 green
  - NEXT.IFB -- j26 green
  - +t29 -- +b29 red
  - -t30 -- -b30 black
```

</details>

- The upper block is the base side of Q1 and the lower block the emitter and the LO. Q1 is in row c (column 11 B, column 12 C, column 13 E)
- Column 4 is the antenna tuning, and W1 comes in through Cw. The AD and VC1 are placed below, and GND and E of VC1 go to the bottom − rail
- T2 is h17 to h20 (A2, A1, B1, B2). The emitter feeds back to A2 through Cc2, and B2 goes through Cp to B of VC1 (`j22`)
- The secondary of T3 (columns 25 and 26) goes to IF and IFB of the next breadboard. To view it on the spectrum analyzer, go from a free hole of the collector (a12) through 10 kΩ and 0.01 µF

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/breadboard/10-superheterodyne-2.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 5 IF amplifier and detector breadboard, Q2 Q3 D1
board: full
parts:
  PREV:
    type: device
    at: top
    label: From Fig. 4 board
    pins: [IFB, IF]
  PWR:
    type: device
    at: top
    label: Power 5V
    pins: [+5V, GND]
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, 1-, 2-, 2+, 1+]
  NEXT:
    type: device
    at: bottom
    label: To Fig. 6 board
    pins: [AF]
  R3: resistor b2 b5 33k
  R4: resistor g2 g4 10k
  Cb2: capacitor/ceramic i2 i4 0.01u
  Q2: transistor c7(B) c8(C) c9(E) 2SC1815
  Re2: resistor g9 g11 1k
  Ce2: capacitor/ceramic i9 i11 0.01u
  T4: transformer h13(A2) h14(A1) h15(B1) h16(B2)
  R5: resistor c16 c18 22k
  R6: resistor g16 g19 10k
  Cb3: capacitor/ceramic i16 i19 0.01u
  Q3: transistor c20(B) c21(C) c22(E) 2SC1815
  Re3: resistor g22 g24 1k
  Ce3: capacitor/ceramic i22 i24 0.01u
  T5: transformer h26(A2) h27(A1) h28(B1) h29(B2)
  D1: diode b28(A) b31(K) 1N60
  Cd: capacitor/ceramic g31 g33 0.01u
  VR: potentiometer d35(1) d36(W) d37(3) 10k
wires:
  - PWR.+5V -- +t9 red
  - PWR.GND -- -t10 black
  - AD.GND -- -t14 black
  - AD.1- -- -t16 black
  - AD.2- -- -t17 black
  - PREV.IFB -- a2 green
  - PREV.IF -- a7 green
  - +t5 -- a5 red
  - e2 -- f2 orange
  - -b4 -- j4 black
  - e9 -- f9 orange
  - -b11 -- j11 black
  - b8 -- b13 orange
  - e13 -- f13 orange
  - +b14 -- j14 red
  - f15 -- e15 orange
  - b15 -- b20 orange
  - e16 -- f16 orange
  - +t18 -- a18 red
  - -b19 -- j19 black
  - e22 -- f22 orange
  - -b24 -- j24 black
  - b21 -- b26 orange
  - e26 -- f26 orange
  - +b27 -- j27 red
  - -b29 -- j29 black
  - f28 -- e28 orange
  - AD.2+ -- a28 pink
  - AD.1+ -- a31 purple
  - e31 -- f31 orange
  - -b33 -- j33 black
  - i31 -- i35 orange
  - f35 -- e35 orange
  - e36 -- f36 orange
  - NEXT.AF -- j36 green
  - -t37 -- a37 black
  - +t62 -- +b62 red
  - -t63 -- -b63 black
```

</details>

- Both stages have the same form as Fig. 4. Q2 is c7 to c9 and Q3 is c20 to c22 (B, C, E)
- D1 (b28 to b31) detects from B1 of T5 (column 28), and the wiper W of VR (column 36) goes to AF of the next breadboard
- Insert 2+ (CH2) of the Analog Discovery at a28 (before detection) and 1+ (CH1) at a31 (after detection). 1−, 2− and GND go to the top − rail
- The boxes are, from the left, "From Fig. 4 board", power and AD (so that the IFB and IF wires do not cross the power and GND wires)

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/breadboard/10-superheterodyne-3.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 6 Audio amplifier breadboard, Q4 Q5 Q6
board: half
parts:
  PREV:
    type: device
    at: top
    label: From Fig. 5 board
    pins: [AF]
  PWR:
    type: device
    at: top
    label: Power 5V
    pins: [+5V, GND]
  SP:
    type: device
    at: top
    label: Speaker 8Ω
    pins: ["1", "2"]
  C1: capacitor/electrolytic d4 d1 10u v=16V
  Rb2: resistor b4 b2 22k
  D3: diode a9(A) a5(K) 1N4148 cap=below:1,1
  D2: diode c13(A) c9(K) 1N4148
  R7: resistor b13 b17 680
  Q4: transistor g4(B) g5(C) g6(E) 2SC1815
  Re4: resistor j6 j9 100
  Q5: transistor g13(B) g14(C) g15(E) 2SC2120 cap=below:3,1
  Q6: transistor g21(B) g22(C) g23(E) 2SA950
  Rf: resistor a19 a23 30k
  C2: capacitor/electrolytic b23 b27 220u v=16V
wires:
  - PWR.+5V -- +t3 red
  - PWR.GND -- -t4 black
  - PREV.AF -- a1 green
  - -t2 -- a2 black
  - e4 -- f4 orange
  - e5 -- f5 orange
  - -b9 -- i9 black
  - e13 -- f13 orange
  - +b14 -- j14 red
  - +t17 -- a17 red
  - d5 -- d21 orange [v10]
  - e21 -- f21 orange
  - -b22 -- j22 black
  - i15 -- i23 orange
  - e23 -- f23 orange
  - c19 -- a4 orange [v-30]
  - SP.1 -- a27 green
  - SP.2 -- -t28 black
  - +t29 -- +b29 red
  - -t30 -- -b30 black
```

</details>

- Q4 (g4 to g6), Q5 (g13 to g15) and Q6 (g21 to g23) are in the lower block, and the bias and diodes in the upper block
- From the midpoint (column 23) through C2 (b23 to b27) to the speaker. Rf (a19 to a23) goes back to the base (column 4) with the wire c19 to a4
- The boxes are, from the left, "From Fig. 5 board", power and speaker (so that the AF wire does not cross the power wires)

## Instrument settings

Use only the Analog Discovery (W1, CH1, CH2). The frequencies to look at go up to 3 MHz, so the tinySA is not needed (10 MHz or less is the Analog Discovery).

| Item | Setting |
| --- | --- |
| W1 (Wavegen) | Sine 1 MHz, amplitude 100 mV, Modulation set to AM (1 kHz Sine, 30%) |
| Connecting W1 | through Cw (10 pF) to the top of the primary of T1 (VC1a) (Fig. 1) |
| Tuning | turn VC1 to where the 1 kHz on CH1 is largest (f<sub>LO</sub> = 1455 kHz) |
| CH2 (Scope) | secondary of IFT3 (before D1). 500 mV/div, DC coupling |
| CH1 (Scope) | detector output (top of VR). 100 mV/div, DC coupling |
| Time base and trigger | 200 µs/div, rising edge of CH1 at 0.4 V |
| Connecting Spectrum | move CH2 to the collector of Q1. Go through 10 kΩ and 0.01 µF in series, and put 51 Ω across the CH2 input (between 2+ and 2−). About 1/200 of the collector reaches the input |
| Spectrum settings | 0–3 MHz, 8192 samples (resolution about 0.9 kHz), Flat Top window, vertical axis dBm (50 Ω), Top −30 dBm |

- Do not connect CH2 directly to the collector. The capacitance of the input and the wire (several tens of pF) adds to the tuning capacitance of IFT1 and detunes it.
  The 10 kΩ isolates it, and the 51 Ω makes the input capacitance ineffective. Do not touch the LO tank (T2, VC1b) with a probe either (the LO shifts)

## Instrument screen

### Viewing on the Analog Discovery Spectrum

The levels are rough guides. At the collector of Q1 the IF is taken as 50 mV, the LO 300 mV, the RF 2.3 mV and the sum 2 mV<sub>p</sub>, and the 10 kΩ + 51 Ω divider (about 1/197) is applied.

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/spectrum/10-superheterodyne.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 7 Collector of Q1, receiving 1000kHz
device: ad3
sweep: 0-3MHz
samples: 8192
window: flattop
unit: dBm
ref: -30dBm
signal:
  - sine 455kHz -61.9dBm
  - sine 1000kHz -88.7dBm
  - sine 1455kHz -46.4dBm
  - sine 2455kHz -89.9dBm
markers: [455k, 1000k, 1455k, 2455k]
```

</details>

- The markers are 1 = IF (455 kHz), 2 = RF (1000 kHz), 3 = LO (1455 kHz), 4 = sum (2455 kHz)
- **The LO is the largest** (the winding puts it strongly on the collector too). The RF and the sum are outside the tuning of IFT1 and small
- Change the frequency of W1 and retune with VC1: the RF, LO and sum move together, but the 455 kHz IF does not move
- Even with W1 changed to 1910 kHz (the image), an IF appears at 455 kHz if VC1 is left as it is. It is about 37 dB below the 1000 kHz case (calculated value)

### Viewing on the oscilloscope

The levels are rough guides (peak 0.5 V at the secondary of IFT3, with the forward voltage of D1 taken as 0.1 V).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/scope/10-superheterodyne.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 8 CH2 IFT3 secondary, CH1 detector output
time: 200us/div
trigger: ch1 rising 0.4V
ch1: {wave: sine 1kHz 0.15V offset 0.4V, range: 100mV/div, position: -6div}
ch2: {wave: = 0.5V * (1 + 0.3 * sin(2 * pi * 1kHz * t)) * sin(2 * pi * 455kHz * t), range: 500mV/div, position: 2.5div}
measure: [vmax, vmin, freq]
```

</details>

- CH2 is the 455 kHz IF. At 200 µs/div a single period (2.2 µs) cannot be seen, and it looks like **a band whose envelope swells at 1 kHz** (crest 0.5 × 1.3 = 0.65 V, trough 0.5 × 0.7 = 0.35 V)
- CH1 is the detector output. A 1 kHz sine wave tracing the envelope rides on DC

## Values to check

Measure DC between the point and GND on the DC voltage range of a multimeter.

| What to check | Expected value |
| --- | --- |
| emitter voltage of Q1 and Q2 | about 0.56 V (I<sub>E</sub> ≈ 0.56 mA, calculated value) |
| emitter voltage of Q3 | about 0.96 V (I<sub>E</sub> ≈ 0.96 mA, calculated value) |
| output midpoint (emitters of Q5 and Q6) | about 2.5 V (calculated value) |
| LO when receiving 1000 kHz | 1455 kHz (marker 3 of Fig. 7) |
| IF | 455 kHz (marker 1 of Fig. 7, Freq of CH2 in Fig. 8). Does not move when VC1 is turned |
| image frequency (receiving 1000 kHz) | 1910 kHz. Heard about 37 dB weaker than 1000 kHz (calculated value with Q = 50) |
| tracking error in the middle of the band (600–1400 kHz) | within ±4 kHz (calculated value) |
| envelope of the secondary of IFT3 (CH2) | crest 0.65 V, trough 0.35 V, modulation depth 30% (rough guide, Fig. 8) |
| detector output (CH1) | 1 kHz, 0.25–0.55 V (rough guide, Fig. 8) |
| remove W1 and receive broadcasts | louder than 9-3, and less mixing with adjacent stations (selectivity of 3 IFT stages) |

## Verification with LTspice

The DC operating point and the audio stage are in `sim/10-superheterodyne.cir`. The windings are 0 Ω at DC, and the values were read from a transient analysis (30 ms, average of the last 10 ms).
The 2SC1815 is the same substitute model as in 9-25, and the 2SC2120 and 2SA950 are assumed models with hFE = 200 (not measured).
The tracking table, the L of the IFT, the image attenuation and the detector time constant were solved from the formulas in Python.

<details><summary>Results table</summary>

| Item | Calculated value in the text | Value from LTspice or the formulas | Verdict |
| --- | --- | --- | --- |
| emitter voltage of Q1 and Q2 | 0.56 V | 0.527 V (hFE 250, V<sub>BE</sub> 0.63 V) | Agrees (difference in the assumed V<sub>BE</sub>) |
| emitter voltage of Q3 | 0.96 V | 0.904 V | Agrees (same as above) |
| base and emitter of Q4 | 0.87 V, 0.27 V | 0.94 V, 0.27 V | Agrees |
| driver current (R7) | 2.7 mA | 2.69 mA | Agrees |
| output midpoint | 2.5 V | 2.54 V | Agrees |
| output swing | ±1.5 V, 0.14 W | tops out at about ±1.25 V, about 0.1 W | Corrected (the maximum guide was added) |
| tracking table | 187 µH, 27 pF, 271.5 pF | with rounded values, +0.5, −0.3 and −2.1 kHz at 600, 1000 and 1400 kHz. With 187.25 µH, 26.8 pF and 271.52 pF all rows of the table match | Corrected (number of digits of the part values) |
| effect of setting Cp to 270 pF | within 0.5 kHz | 0.7–1.4 kHz | Corrected (within 1.5 kHz) |
| L of the IFT | 680 µH | 679.7 µH | Agrees |
| image attenuation (Q = 50) | 69 times, 37 dB | 69.3 times, 36.8 dB | Agrees |
| upper limit of the detector time constant | 506 µs | 506.1 µs (RC is 100 µs) | Agrees |
| low-frequency cutoff of the output | 90 Hz | 90.4 Hz | Agrees |

</details>

The levels of Fig. 7 and Fig. 8 are "rough guides" set by the coupling. The single transistor doing both LO and mixing, the reception of broadcasts and the sensitivity of the bar antenna are out of scope.

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| Q1–Q4 | NPN transistor | 2SC1815 |
| Q5 | NPN transistor (output) | 2SC2120 |
| Q6 | PNP transistor (output) | 2SA950 |
| T1 | bar antenna (primary about 330 µH + coupling winding) | for medium wave |
| T2 | LO coil (red) | for 455 kHz superhets |
| T3, T4, T5 | IFT (yellow, white, black) | 455 kHz, around 180 pF built into the primary (no separate capacitor needed) |
| VC1a, VC1b | two-gang polyvaricon (with trimmers) | equal capacitance about 260 pF × 2 |
| Cp | padding capacitor | 270 pF |
| Cw | ceramic capacitor (W1 injection) | 10 pF |
| D1 | germanium diode | 1N60 |
| D2, D3 | silicon diode | 1N4148 |
| R1, R3 | resistor | 33 kΩ |
| R2, R4, R6 | resistor | 10 kΩ |
| R5, Rb2 | resistor | 22 kΩ |
| Re, Re2, Re3 | resistor | 1 kΩ |
| Re4 | resistor | 100 Ω |
| R7 | resistor | 680 Ω |
| Rf | resistor | 30 kΩ |
| VR | variable resistor (volume) | 10 kΩ (A taper) |
| Cb, Cb2, Cb3, Cc2, Ce2, Ce3, Cd | ceramic capacitor | 0.01 µF |
| C1 | electrolytic capacitor | 10 µF |
| C2 | electrolytic capacitor | 220 µF |
| SP | speaker | 8 Ω, 0.2 W or more |
| — | power supply | 5 V (USB or batteries). V+ of the Analog Discovery is not used |

VC1 was calculated as an equal-capacitance two-gang capacitor. With a two-gang capacitor of different capacitances (for superhets), the shape of the plates on the LO side does the tracking, so Cp is shorted.

## Sources

Original work. The intermediate frequency of 455 kHz and the color coding of the IFTs and LO coil follow the custom of Japanese medium wave superhets.
The maximum collector current of the 2SC2120 and 2SA950 (800 mA) is from the Toshiba datasheets, and
the AM modulation of the Analog Discovery Wavegen and the power supply limits are from [Digilent's document](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf).
