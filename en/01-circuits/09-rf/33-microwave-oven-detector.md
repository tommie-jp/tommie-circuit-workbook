---
book: circuits
chapter: 9
id: 9-33
title: Microwave Oven Detector — Detect 2.45 GHz with a Diode, Amplify the 50/60 Hz Keying and Light an LED
tier: 200
source: 自作
era: 今
board: [CB, PF]
ja: 4462afbd67821644b982a3bde0b35e4b8d89aa0d
---

# 9-33 Microwave Oven Detector — Detect 2.45 GHz with a Diode, Amplify the 50/60 Hz Keying and Light an LED

Build a detector whose LED lights only while a microwave oven is running. The very weak 2.45 GHz signal leaking from the door is detected with a half-wave dipole and
a Schottky diode (1SS154), and the detector output is amplified about 800 times with an MCP6002.
It has the same skeleton as the receiver of 9-31 (tuning → detection → comparator → LED), with 2 differences. It selects the frequency by **the length of the antenna**
instead of a tuned circuit, and because the detector output is less than 1 mV, it inserts **a stage that amplifies only AC**.

- **What to go by**: 2.45 GHz is the same band as Wi-Fi, so frequency alone cannot tell them apart. In a transformer-type microwave oven
  the magnetron oscillates only in half of each supply cycle, so the signal **is keyed at 50 Hz or 60 Hz**. This keying is amplified and decided on
- **What the reader measures is 50 Hz**: 2.45 GHz exists only inside the small detector board (Fig. 4); beyond it everything is visible on the oscilloscope of the Analog Discovery 3 (AD3).
  Even without a microwave oven, feeding in the square wave of W1 divided by 1000 lets you check the amplifier and the decision on a desk (Fig. 6)
- Why it is in the Intermediate tier: it handles 2.45 GHz, and the detector has a surface-mount diode soldered onto a small board

> [!WARNING]
> **Do not put the detector inside the microwave oven** (metal sparks). Do not tamper with the oven to run it with the door open. Use it only outside the door.
> This is a project that tells you "whether it is running", **not an instrument that measures the amount of leakage**. Do not judge safety by whether the LED lights.

## Overall structure

The flow of the signal from the microwave oven to the LED. The frames are the 2 boards, and the numbers below are rough guides to the frequency and size of the signal at that point.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/plantuml/33-microwave-oven-detector.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "Microwave oven\nmagnetron 2.45 GHz\noscillates in half of each supply cycle\n(keyed at 50 / 60 Hz)" as OVEN #FFF8E1

package "Small detector board (Fig. 4, copper-clad board)" {
  rectangle "Dipole\nantenna\narms 28mm × 2" as ANT
  rectangle "Detector\n1SS154\n(bias 2.4 µA)" as DET
}

package "Low-frequency part (Fig. 5, perfboard)" {
  rectangle "AC amplifier\nMCP6002 unit 1\nabout 800x, 27–307 Hz" as AMP
  rectangle "Peak hold\n1N4148, 1 µF\n(about 0.8 s)" as HOLD
  rectangle "Comparator\nMCP6002 unit 2\nVR1, hysteresis" as CMP
  rectangle "LED" as LED #FFF8E1
}

rectangle "Test signal\nW1 of the AD3\n50 Hz square wave / 1000" as TEST
rectangle "Battery 3 V\n(2x AA)" as BAT

OVEN ..> ANT : signal leaking from the door edge\n(through the air, 10–40cm)
ANT --> DET : 2.45 GHz
DET --> AMP : IN, RTN (twisted pair)\n50 / 60 Hz, under 1 mV
AMP --> HOLD : 50 / 60 Hz\n0.1–1 V
HOLD --> CMP : DC\n(HOLD)
CMP --> LED : lights on H
TEST ..> DET : test on the desk\n(in series with RTN)
BAT --> AMP : power 3 V
@enduml
```

</details>

- 2.45 GHz passes only through the antenna and the detector; beyond that there is only 50 / 60 Hz and DC. This is also where the circuit is split into 2 boards
- The dotted lines are things that come from outside the boards: the signal of the microwave oven (through the air), and the test signal (AD3) fed in place of the microwave oven

### Overall picture

A single figure of how the microwave oven, the detector, the battery and the AD3 are placed, with the wiring of the low-frequency part. The low-frequency part (340 Hz or less) can be built on a breadboard.
The detector (2.45 GHz) cannot be inserted in a breadboard, so build it on the small board of Fig. 4 and carry the 2 wires IN and RTN, twisted together, to the breadboard
(the reason is in "Wiring diagram"). To finish it with solder, use the perfboard of Fig. 5.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/breadboard/33-microwave-oven-detector.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 1 Overall (oven, detector, breadboard LF part)
board: full
parts:
  BAT:
    type: device
    at: top
    label: 2x AA (3 V)
    pins: ["+", "-"]
  OVEN:
    type: device
    at: bottom
    label: Microwave oven
    pins: [RF]
  DET:
    type: device
    at: bottom
    label: Detector (Fig. 4)
    pins: [ANT, IN, RTN]
  SC:
    type: device
    at: bottom
    label: AD3 Scope CH2
    pins: [2+, 2-]
  AD:
    type: device
    at: bottom
    label: AD3 (W1, Scope CH1)
    pins: [1+, W1, 1-, GND]
  U1: dip8 @ e30 MCP6002
  D2: diode g26(A) g22(K) 1N4148
  C5: capacitor h22 h19 1u
  R7: resistor j22 -b22 1M
  R6: resistor i31 i26 1M cap=left
  C4: capacitor j31 j26 470p cap=left
  R5: resistor g31 g34 1k cap=right
  C3: capacitor/electrolytic i41 i34 10u cap=left
  C2: capacitor/film g37 g44 0.1u cap=above:-2,0
  R4: resistor j37 j41 1M
  R3: resistor h44 h41 470k cap=right
  Rt1: resistor h48 h51 100k
  Rt2: resistor i48 i45 100
  Rs: resistor a22 a26 100k cap=above
  Rh: resistor b31 b26 4.7M cap=left
  C7: capacitor d30 d27 0.1u cap=left
  R8: resistor a31 a34 330 cap=above
  LED: led c34(A) c35(K) red cap=below:-2,0
  R9: resistor a41 +t41 100k cap=right
  C6: capacitor/electrolytic b41 b44 10u cap=right
  R10: resistor c41 c44 100k cap=right
  VR1: potentiometer e37(1) e36(W) e35(3) 10k
wires:
  - BAT.+ -- +t3 red
  - BAT.- -- -t4 black
  - -t1 -- -b1 black
  - OVEN.RF -- DET.ANT
  - DET.IN -- j44 green
  - DET.RTN -- j48 gray
  - j45 -- -b45 black
  - j19 -- -b19 black
  - f22 -- e22 purple
  - h30 -- h26 blue
  - h32 -- h37 green
  - j33 -- -b33 black
  - f41 -- e41 orange
  - SC.2+ -- f26 blue
  - SC.2- -- -b32 black
  - AD.W1 -- j51 yellow
  - AD.1+ -- i51 orange
  - AD.1- -- -b54 black
  - AD.GND -- -b55 black
  - a27 -- -t27 black
  - a30 -- +t30 red
  - c33 -- c26 white
  - b32 -- b36 brown
  - a35 -- -t35 black
  - a44 -- -t44 black
  - a37 -- +t37 red
```

</details>

- The 2 rails at the top are the battery's +3 V (red) and GND (blue). The blue rail at the bottom is joined to the top GND by the black wire in column 1 (the red rail at the bottom is not used)
- U1 (MCP6002) is in columns 30–33. Row f below is PIN 1–4 (amplifier), and row e above is PIN 8–5 (decision). The lower half is the amplifier; the upper half is the decision, the LED and the VREF divider
- **VREF is column 41**. Column 41 below (C3, R4, R3) and column 41 above (R9, C6, R10) are joined by a short orange wire across the gap
- **HOLD is column 22**. Column 22 below (D2, C5, R7) and column 22 above (Rs) are joined by a short purple wire
- The gray line between the microwave oven and the detector is not a wire; it stands for **the signal traveling through the air**. Point the dipole of the detector at the door edge, 10–40 cm away
- For the test on the desk, connect W1, CH1 and CH2 of the AD3; when trying it with the microwave oven, remove all the AD3 wires (hum comes in through USB)

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/circuit/33-microwave-oven-detector-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Detector and amp (dipole, 1SS154, MCP6002 unit 1)
parts:
  TEST: port 1,7 in
  Rt1: resistor 2,7 4,7 100k
  Rt2: resistor 7,7 7,9 100
  GRt2: ground 7,9
  ANTA: antenna 5,4
  ANTB: antenna 8,4
  D1: schottky 8,4 5,4 1SS154
  R2: resistor 5,4 5,7 10k
  R1: resistor 8,4 10,4 10k
  C1: capacitor 10,4 10,7 33p
  R3: resistor 11.5,5 11.5,9 470k
  C2: capacitor 12,4 14,4 0.1u
  R4: resistor 15,5 15,9 1M
  U1A: opamp 18.5,4.21 +up
  R6: resistor 16.5,6 20.5,6 1M
  C4: capacitor 16.5,7 20.5,7 470p
  R5: resistor 16.5,7 16.5,8.5 1k
  C3: ecap 16.5,8.5 16.5,10 10u
  P1: port 22,4.21 out
  VCC: vcc 24,6 3V
  R9: resistor 24,6 24,9 100k
  R10: resistor 24,10 24,12 100k
  GR10: ground 24,12
  C6: ecap 25.5,10 25.5,12 10u
  GC6: ground 25.5,12
wires:
  - 1,7 -- 2,7
  - 4,7 -- 5,7 -- 7,7 -- 10,7
  - 10,4 -- 11.5,4 -- 12,4
  - 11.5,4 -- 11.5,5
  - 11.5,9 -- 11.5,10
  - 14,4 -- 15,4 -| U1A.+
  - 15,4 -- 15,5
  - 15,9 -- 15,10
  - 16.5,6 |- U1A.-
  - 16.5,6 -- 16.5,7
  - 20.5,6 -- 20.5,7
  - U1A.out -- 20.5,4.21 -- 22,4.21
  - 20.5,4.21 -- 20.5,6
  - 11.5,10 -- 24,10 -- 25.5,10
  - 24,9 -- 24,10
notes:
  - text 17,2.6 blue: "MCP6002 PIN 3:+ PIN 2:- PIN 1:out"
  - text 18.5,10.5 blue: "VREF (about 1.4 V)"
  - text 8,7.5 blue: "RTN"
  - text 10.2,3.5 blue: "IN"
spice:
  U1A: vp=3 vn=0
```

</details>

- **Antenna**: arm A and arm B are a dipole of 28 mm of tinned wire each. The wavelength λ (lambda) of 2.45 GHz is 122 mm, and the total length of 58 mm is a little shorter than a half wavelength
  (it is usual to shorten it to about 0.95 times for the capacitance at the wire ends)
- **Detection**: D1 sits between the arms. R1 and R2 (10 kΩ) are high resistances at 2.45 GHz and pass only DC and 50 Hz without disturbing the antenna.
  C1 (33 pF) sends the remaining RF to the return wire RTN
- **Bias**: R3 (470 kΩ) passes a forward current from VREF into D1: (1.38 − 0.18) V / (470 + 20) kΩ **≈ 2.4 µA**.
  Even a Schottky bends weakly near 0 V, and a point with a little current flowing moves the voltage with a smaller signal. Here D1 looks like a resistance of about 11 kΩ (26 mV / 2.4 µA).
  **Taking it from VREF instead of VCC** keeps the wobble of the battery voltage when the LED lights out of the input of the 1000-times stage (VREF is smoothed by C6)
- **Amplifier**: U1A is a non-inverting amplifier. The AC gain is 1 + R6/R5 = **1001 times**, and for DC C3 blocks it and the gain is 1 (the offset is not amplified).
  The high end is set by C4 and R6 at **339 Hz**, and the low end by R5 and "C3 and C6 in series, 5 µF" at **about 32 Hz** (because VREF at the bottom of C3 is grounded only through C6).
  The gain at 50 Hz is 835 times in LTspice
- **Test input**: the return wire RTN goes down to GND through Rt2 (100 Ω). A voltage fed into TEST becomes 1/1001 through Rt1 and Rt2 and enters in series with the detector.
  With W1 removed, Rt2 is the same as a 100 Ω wire

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/circuit/33-microwave-oven-detector-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 Peak hold and decision (MCP6002 unit 2, LED, battery)
parts:
  P1: port 1,4 in
  D2: diode 2,4 4,4 1N4148
  C5: capacitor 5,4 5,6.5 1u
  GC5: ground 5,6.5
  R7: resistor 6.5,4 6.5,6.5 1M
  GR7: ground 6.5,6.5
  Rs: resistor 7.5,4 9.5,4 100k
  U1B: opamp 13,4.21 +up
  Rh: resistor 10.5,2.5 15,2.5 4.7M
  VCC: vcc 9,6 3V
  VR1: potentiometer 9,6 9,8.5 l=$\mathrm{VR1}$
  GVR1: ground 9,8.5
  R8: resistor 15.5,4.21 17.5,4.21 330
  LED: led 18.5,4.21 18.5,6.5 l=$\mathrm{LED}$
  GLED: ground 18.5,6.5
  VCC: vcc 21,3.5 3V
  BT1: battery 21,3.5 21,6 3V l=$\mathrm{BT1}$
  GBT1: ground 21,6
  C7: capacitor 22.5,3.5 22.5,6 0.1u
wires:
  - 1,4 -- 2,4
  - 4,4 -- 5,4 -- 6.5,4 -- 7.5,4
  - 9.5,4 -- 10.5,4 -| U1B.+
  - 10.5,4 -- 10.5,2.5
  - 15,2.5 -- 15,4.21
  - U1B.out -- 15,4.21 -- 15.5,4.21
  - 17.5,4.21 -- 18.5,4.21
  - VR1.w -| U1B.-
  - 21,3.5 -- 22.5,3.5
  - 21,6 -- 22.5,6
notes:
  - text 12,7.6 blue: "MCP6002 PIN 5:+ PIN 6:- PIN 7:out"
  - text 12,8.2 blue: "PIN 8:+3 V PIN 4:GND"
  - text 5.5,3.5 blue: "HOLD"
  - text 7.4,7.4 blue: "10 kΩ"
spice:
  U1B: vp=3 vn=0
```

</details>

- **Peak hold**: D2 and C5 (1 µF) remember the peaks of the amplifier output. The discharge is through R7 in parallel with Rs + Rh, 0.83 MΩ, and the time constant τ (tau) is **0.83 seconds**
- **Decision**: U1B is a comparator. When HOLD exceeds the voltage of VR1, PIN 7 goes H and the LED lights. With no signal, HOLD is
  VREF − the forward voltage of D2 ≈ **1.09 V**, so set VR1 a little above it (about 1.2 V)
- **Hysteresis**: Rs (100 kΩ) and Rh (4.7 MΩ) lift PIN 5 by 3 V × 100 k / 4.8 M **≈ 62 mV** when it is lit. The LED does not flicker at the boundary
- The LED current is (3.0 − 1.9) V / 330 Ω **≈ 3.4 mA**
- The power supply is **3 V from 2 AA batteries** (a departure from the standard 5 V). The circuit amplifies 50 Hz 800 times, so with an AC adapter or USB power, hum would light it

## Wiring diagram

The detector (Fig. 4) is built on a small piece of copper-clad board and the low-frequency part (Fig. 5) on a perfboard, joined by 2 wires (IN, RTN) twisted together.

**Why the detector is not built on a breadboard or perfboard**: at 2.45 GHz, 2 pF looks like about 32 Ω. The capacitance between neighboring columns or lands
shorts the gap of the dipole, and pins of a few mm are not negligible against the length of the antenna (28 mm). The low-frequency part is 340 Hz or less, so a perfboard is enough.

### Small detector board (copper-clad board)

![Copper-clad board dimension drawing](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/copper/33-microwave-oven-detector.svg)

<details><summary>Figure source (copper fence)</summary>

```copper
# Copper-clad board dimension drawing (tommie-fence copper fence)
board:
  size: 30x22mm
  ground: none
title: Fig. 4 Small detector board (single-sided, component side)
copper:
  B: pad 11.6,5.9 5.2x2mm
  NC: pad 13.2,3.3 2x1.6mm
  A: pad 18.4,5 5.2x2mm
  IN: pad 11.6,16 6x4mm
  RTN: pad 18.4,16 6x4mm
parts:
  D1: ic3/sot346 15,5 r270 mirror 1SS154
  R1: resistor 10.5,5.9 10.5,15 10k
  R2: resistor 19.5,5 19.5,15 10k
  C1: capacitor/1608 15,16 33p
  ARMB:
    type: device
    at: -18,5.5
    label: Arm B 28mm
    pins: B
    face: right
  ARMA:
    type: device
    at: 48,5.5
    label: Arm A 28mm
    pins: A
    face: left
  NEXT:
    type: device
    at: 15,34
    label: To board of Fig. 5
    pins: IN RTN
    face: top
wires:
  - ARMB.B -- 9.5,5.5 gray
  - ARMA.A -- 20.5,5.5 gray
  - NEXT.IN -- 11.6,17 green
  - NEXT.RTN -- 18.4,17 black
```

</details>

- Cut a single-sided copper-clad board to 30×22 mm and cut grooves with a cutter knife to leave 5 islands. **Do not use a double-sided board with copper on the back** (the copper on the back kills the antenna)
- Place D1 (1SS154, SC-59) with the marking `BA` up and **the side with 2 pins on the left**. The top left pin 1 is NC (island NC; connect it to nothing), the bottom left pin 2 is the anode (island B),
  and the right pin 3 is the cathode (island A)
- Solder the tinned wires of arm B and arm A to island B and island A, and run them straight out 28 mm to the left and right. Bring R1 and R2 down at right angles to the arms
- C1 is a 1608 chip (CH characteristic). Mount it across the 0.8 mm gap between island IN and island RTN
- D1 in the figure is drawn as a 3-pin IC shape (`ic3`) (pin 2 → island B, pin 3 → island A)

### Low-frequency part (perfboard)

**Range check**: voltage 3 V, current the LED's 3.4 mA, signal 340 Hz or less. It fits on one 5×7 cm board (18×24 holes, 1.6 mm FR-4). The figure is seen from the component side.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/perfboard/33-microwave-oven-detector.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
board:
  size: 5x7cm
  h: 1.6mm
  material: FR-4
  slots: on
title: Fig. 5 Low-frequency part (component side)
parts:
  BAT:
    type: device
    at: -c6
    label: 2x AA (3 V)
    pins: + -
  SC:
    type: device
    at: -c11
    label: AD3 Scope CH2
    pins: 2+ 2-
  DET:
    type: device
    at: z2
    label: From Fig. 4
    pins: IN RTN
  AD:
    type: device
    at: z6
    label: AD3 (W1, Scope CH1)
    pins: 1+ W1 GND 1-
  U1: dip8 k10 r90 MCP6002
  R9: resistor b5 f5 100k
  R10: resistor b2 f2 100k
  C6: capacitor/electrolytic e3 d3 10u
  C7: capacitor d8 a8 0.1u
  R5: resistor l3 i3 1k
  C3: capacitor/electrolytic h3 h2 10u
  R6: resistor i7 i4 1M
  C4: capacitor j7 j4 470p
  R4: resistor m6 m2 1M
  C2: capacitor/film o6 o4 0.1u
  R3: resistor q4 q1 470k
  Rt2: resistor t6 p6 100
  Rt1: resistor t5 x5 100k
  D2: diode g11 g14 1N4148
  R7: resistor c14 c18 1M
  C5: capacitor e16 e18 1u
  Rs: resistor q17 q13 100k
  Rh: resistor l12 p12 4.7M
  R8: resistor l11 i11 330
  LED: led i14 i15 red i=3.4mA vf=1.8V
  VR1: potentiometer/trimmer l15 m14 n15 10k
wires:
  - BAT.+ -- b6 red
  - b5 -- b6 red
  - b6 -- b7 red
  - b7 -- d7 red
  - d7 -- d8 red
  - d8 -- d10 red
  - d10 -- k10 red
  - k10 -- k15 red
  - k15 -- l15 red
  - BAT.- -- a7 black
  - a2 -- a3 black
  - a3 -- a7 black
  - a7 -- a8 black
  - a8 -- a12 black
  - a12 -- a18 black
  - a2 -- b2 black
  - d3 -- a3 black
  - a18 -- c18 black
  - c18 -- e18 black
  - e18 -- n18 black
  - n18 -- w18 black
  - w7 -- w8 black
  - w8 -- w9 black
  - w9 -- w18 black
  - n7 -- p7 black
  - p7 -- w7 black
  - p6 -- p7 black
  - w8 -- x8 black
  - AD.GND -- x8 black
  - i15 -- i16 black
  - i16 -- n16 black
  - n15 -- n16 black
  - n16 -- n18 black
  - SC.2- -- a12 black
  - w9 -- x9 black
  - AD.1- -- x9 black
  - f1 -- f2 orange
  - f2 -- f3 orange
  - f3 -- f5 orange
  - f3 -- e3 orange
  - f1 -- h1 orange
  - h1 -- h2 orange
  - h1 -- m1 orange
  - m1 -- q1 orange
  - m2 -- m1 orange
  - i3 -- h3 white
  - l3 -- l4 yellow
  - l4 -- l5 yellow
  - l5 -- l7 yellow
  - i4 -- j4 yellow
  - j4 -- l4 yellow
  - k7 -- j7 blue
  - j7 -- i7 blue
  - i7 -- h7 blue
  - h7 -- g7 blue
  - g7 -- g11 blue
  - SC.2+ -- g11 blue
  - m7 -- m6 green
  - m6 -- o6 green
  - o4 -- q4 green
  - q4 -- r4 green
  - r4 -- r2 green
  - DET.IN -- r2 green
  - DET.RTN -- t3 gray
  - t3 -- t5 gray
  - t5 -- t6 gray
  - AD.W1 -- x7 yellow
  - x7 -- x6 yellow
  - x6 -- x5 yellow
  - AD.1+ -- x6 orange
  - g14 -- g16 purple
  - g16 -- g17 purple
  - c14 -- g14 purple
  - e16 -- g16 purple
  - g17 -- q17 purple
  - n10 -- n11 white
  - n11 -- q11 white
  - q11 -- q12 white
  - q12 -- q13 white
  - p12 -- q12 white
  - l10 -- l11 pink
  - l11 -- l12 pink
  - i11 -- i14 pink
  - m10 -- m14 brown
```

</details>

- The black strip in row a at the top is GND. The red +3 V strip runs along row b to column 7, goes down to row d, and in column 10 goes down to PIN 8 of U1 (k10). GND goes down column 18 at the right end and comes round along row w to PIN 4 of U1 (n7)
- Stand C7 (0.1 µF) in column 8, with the upper pin on the GND strip (a8) and the lower pin on the +3 V strip (d8)
- The orange in column 1 at the left is VREF. It is made by R9, R10 and C6 (top left) and distributed to the ends of C3, R4 and R3
- U1 (MCP6002) straddles columns 7 and 10. The left side is PIN 1–4 from the top, and the right side is PIN 8–5 from the top
- **Wires cross at 2 places** (the half circles in the figure; cross over with insulated wire): the amplifier output (blue) crosses the +3 V of column 10 at g10, and the GND of the LED and VR1 (black) crosses the HOLD (purple) of column 17 at n17.
  In addition, R8 crosses the +3 V wire of row k, and Rh crosses the PIN 6 wire of row m, with their part bodies.
  PIN 5, 6 and 7 are in this order and Rh returns from PIN 7 to PIN 5, so the crossings cannot be made 0
- The boxes outside the board are the battery and CH2 of the AD3 at the top, and the detector (Fig. 4) and the AD3 (W1, CH1) at the bottom. The + wires of the battery and CH2 each cross the GND strip of row a at one point
- **Connect the AD3 only for the test on the desk**. 50 Hz hum comes in through USB, so when trying it with the microwave oven, remove the AD3 wires
- To look at HOLD, move 2+ of CH2 to c14 (the left pin of R7)

Together, the netlists of Fig. 4 and Fig. 5 give the same connections as Fig. 2 and Fig. 3 (IN and RTN are the wires between the 2 boards).

## Instrument settings

The test on the desk. The microwave oven is not used; W1 is fed in place of the detector output. The power stays on the battery.

| Instrument | Setting |
| --- | --- |
| Wavegen W1 | Square, 50 Hz, Amplitude 500 mV, Offset 0 V (±0.5 V). Rt1 and Rt2 make it about ±0.5 mV |
| Scope CH1 | W1 (TEST). 500 mV/div |
| Scope CH2 | PIN 1 of U1 (amplifier output). 500 mV/div |
| Scope time base | 5 ms/div, trigger on the rising edge of CH1 at 0 V |

## Instrument screen

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/scope/33-microwave-oven-detector.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 6 Test square wave W1 (CH1) and amp output (CH2)
time: 5ms/div
trigger: ch1 rising 0V
ch1: {wave: square 50Hz 0.5V, range: 500mV/div, position: 2div}
ch2: {wave: ch1 | gain 0.944 | hp 5.5ms | rc 0.6ms | offset 1.38V, range: 500mV/div, position: -4div}
measure: [vmax, vmin, vpp, freq]
```

</details>

CH2 swings about ±0.6 V around 1.38 V (VREF) at each jump of the square wave and comes back in a few ms. The flat parts slope because the low end (about 30 Hz) is cut,
and the corners are rounded because of the 339 Hz high end. The figure is an approximation matched to the LTspice waveform with a first-order high-pass (τ = 5.5 ms) and low-pass (τ = 0.6 ms).

## Values to check

LTspice values (not measured on hardware).

| Measure | Expected value |
| --- | --- |
| VREF (between R9 and R10) | 1.38 V (lower than 1.5 V because R3 draws 2.4 µA) |
| DC at IN | 0.23 V (0.18 V of D1 + 0.05 V of R1 and R2) |
| Amplifier output CH2, W1 = ±0.5 V | Maximum 1.98 V, minimum 0.78 V (1.20 Vpp), 50 Hz |
| HOLD, W1 = 0 / ±0.1 / ±0.2 / ±0.5 V | 1.09 / 1.14 / 1.26 / 1.57 V |
| LED, VR1 = 1.2 V | Off with W1 at ±0.1 V, on at ±0.2 V (the boundary is about 0.4 mVpp at IN) |
| Right after power-on | The LED lights for about 3 seconds and settles in about 5 seconds (charging of C3 and C6) |
| Stop W1 | The LED goes off in about 1 second (τ = 0.83 seconds) |

**Adjustment and field use**: where there is no signal, turn VR1 and stop a little past the position where the LED goes off. Put a cup of water in the microwave oven and run it,
and look for where the LED lights near the door edge while changing the direction of the dipole. **The distance at which it lights has not been measured**. The leakage limit is 5 mW/cm² at 5 cm from the surface; in the BfS measurements the average is about 1 % of that, and 30 cm away it drops to 5–10 % of the surface value.
The estimate is that this circuit lights from about 0.1 % of the limit, so 10–40 cm is a rough guide (an estimate that assumes the efficiency of the antenna and detector, with a spread of ±10 dB). The following have not been checked.

- **It may also light near a Wi-Fi router**. The beacons are short pulses about every 0.1 seconds, and their harmonics fall in 30–340 Hz
- **Inverter-type microwave ovens** may respond weakly, as some models have shallow keying (a model that pulses at 100 / 120 Hz, twice the mains frequency, falls within the band)
- If it lights by mistake, move it away from the AC cord and lower R6 to 470 kΩ (the gain is about half)

## Verification with LTspice

The decks are `sim/33-microwave-oven-detector.cir` (time waveform) and `sim/33-microwave-oven-detector-ac.cir` (gain and bandwidth).
The 2.45 GHz detection itself is out of scope; a 50 Hz square wave was fed into TEST. The 1SS154 is an assumption made from the I<sub>F</sub>–V<sub>F</sub> curve of the datasheet
(I<sub>S</sub> = 2 nA, n = 1, R<sub>S</sub> = 10 Ω), and the MCP6002 is a first-order model with a GBW of 1 MHz; neither are measured values.

<details><summary>Results table</summary>

| Item | Calculated value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Bias current of D1 | 2.4 µA | 2.44 µA (voltage of D1 0.184 V) | Agrees |
| VREF | — | 1.378 V | Written in the table |
| Peak gain | 1001 times | 904 times (91 Hz). 835 times at 50 Hz, 870 times at 60 Hz, 902 times at 100 Hz | The two ends of the band are close, so the peak drops. The text was changed to "about 800 times" |
| Bandwidth (−3 dB) | 32–339 Hz | 27–307 Hz | Almost agrees |
| TEST to IN | 1/1001 | 0.923/1000 (the divider of R3 and D1 enters) | Agrees |
| Amplifier output, W1 = ±0.5 V | — | Maximum 1.979 V, minimum 0.777 V | Fig. 6 is 1.99 V, 0.772 V (approximation) |
| Boundary where the LED lights | — | Off at W1 = ±0.1 V, on at ±0.2 V (VR1 = 1.2 V) | Written in the table |
| LED current | 3.4 mA | 3.45 mA (the LED model is an assumption) | Agrees |

</details>

Values from calculation only: hysteresis 62 mV, HOLD time constant 0.83 seconds, λ = 122 mm. The path from signal strength to detector voltage, and the distance at which it lights, are out of scope.

## Parts

| Part | Value / part number | Notes |
| --- | --- | --- |
| D1 | 1SS154 (Schottky, SC-59) | For detection in the UHF to S band. Terminal capacitance 0.8 pF. A 1N4148 or 1N60 cannot replace it (larger capacitance, long pins) |
| D2 | 1N4148 | |
| U1 | MCP6002 (DIP8) | Works from 1.8 V, rail-to-rail input and output. An LM358 at 3 V can only raise its output to 1.5 V |
| R1, R2 / R3 / R5 / R8 | 10 kΩ / 470 kΩ / 1 kΩ / 330 Ω | |
| R4, R6, R7 / Rh | 1 MΩ / 4.7 MΩ | |
| R9, R10, Rs, Rt1 / Rt2 | 100 kΩ / 100 Ω | |
| C1 | 33 pF (1608, CH characteristic) | |
| C2 / C5 / C7 | 0.1 µF (film) / 1 µF / 0.1 µF | C2 is film because a multilayer ceramic picks up vibration |
| C3, C6 / C4 | 10 µF (electrolytic) / 470 pF | Both ends of C3 are at the same potential, so either direction is fine |
| VR1 | Trimmer potentiometer 10 kΩ | |
| LED | Red LED (V<sub>F</sub> about 1.9 V) | |
| Power supply | 2 AA batteries and a battery box (3 V) | The reason for not using 5 V is above (hum) |
| Antenna | 2 pieces of 28 mm tinned wire | |
| Boards | Single-sided copper-clad board 30×22 mm, perfboard 5×7 cm | |

## Sources

Original work. The pin order of the 1SS154 (1 = NC, 2 = anode, 3 = cathode), the marking `BA` and the terminal capacitance are from
[the Toshiba datasheet (1SS154, 2007-11-01)](https://akizukidenshi.com/goodsaffix/1SS154.pdf), and the pin order of the MCP6002 from
[the Microchip datasheet (DS20001733L)](https://ww1.microchip.com/downloads/en/DeviceDoc/MCP6001-1R-1U-2-4-1-MHz-Low-Power-Op-Amp-DS20001733L.pdf).

See also: [トランジスタ技術 2026 年 12 月号「2.4 GHz レクテナの製作」(PDF of the opening pages)](https://toragi.cqpub.co.jp/wp-content/uploads/2612p122.pdf) (Transistor Gijutsu, December 2026, "Building a 2.4 GHz rectenna"; the trigger for building this. The circuit is different),
[BfS (German Federal Office for Radiation Protection) Microwave ovens](https://www.bfs.de/EN/topics/emf/hff/sources/microwave/microwave.html) (leakage limit 5 mW/cm², the average of measurements, how it falls off with distance)
