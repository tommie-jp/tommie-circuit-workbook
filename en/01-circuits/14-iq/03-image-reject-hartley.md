---
book: circuits
chapter: 14
id: 14-3
title: Image Rejection — the Phasing Method (Hartley)
tier: 200
board: BB
source: 自作
era: 古
ja: b9d5bdfab6fac1d446367023beca63d2ab8fb72c
---

# 14-3 Image Rejection — the Phasing Method (Hartley)

In the superheterodyne of 9-10, with the LO at 498 kHz and the IF at 49.8 kHz, **both 547.8 kHz above the LO and 448.2 kHz below it become the same 49.8 kHz**.
One is the station you want to receive, and the other is called the **image** (the shadow station). A single mixer cannot tell them apart (9-12), and 9-10 removed one of them with the tuned circuit in front of the mixer.

With the I/Q mixer of 14-2, **which of the two IF waves was ahead in phase** told whether RF was above or below the LO.
**Once you know above from below, you can remove just one side**. Shift the IF of I and Q by 90° once more and add them: one side adds up in the same direction,
and the other side cancels in opposite directions. This is image rejection by the **phasing method**, the form Hartley devised in the nineteen-twenties.
It removes the image by phase alone, without a tuned circuit. In this exercise, the side below the LO (448.2 kHz) is kept and the side above (547.8 kHz) is removed.

- **The first half is the same** I/Q mixer as in 14-2 (the LO network is the 680 Ω and 470 pF of 14-1). The output of U1, driven by the LO from the high-pass side (+45°), is **I**,
  and the output of U2, from the low-pass side (−45°), is **Q**. RF (W2) goes into both U1 and U2
- What differs from 14-2 is that the output is taken from **one side only (PIN 4)**. PIN 4 gets 470 pF to GND to reduce the sum components around 1 MHz
  (with the internal 1.5 kΩ, fc ≈ 226 kHz. At 49.8 kHz it is 0.98 times, the same for I and Q, so the phase difference does not change)
- I and Q are received by MCP6002 voltage followers (U3), so that the load of the next network does not change the SA612 outputs.
  The GBW of the MCP6002 is about 1 MHz, so it is not used where the 498 kHz LO passes. What passes here is mainly the 49.8 kHz IF
- After the DC is blocked with 1 µF, the signals go through the **90° network for the IF** (R 6.8 kΩ, C 470 pF, fc = 1/(2π·6.8 kΩ·470 pF) (π is pi) = 49.80 kHz).
  **I is on the low-pass side** at −45°, and **Q on the high-pass side** at +45°. The amplitudes are equal only at fc, 49.8 kHz (14-1)
- Finally the inverting summer of U4B adds them (output = −(I side + Q side)). U4A buffers a 10 kΩ and 10 kΩ divider to make **VREF = 2.5 V**.
  It is a stand-in GND for handling AC on a single 5 V supply (the form of 4-11); the + input of the summer and the lower end of the 6.8 kΩ in the Q-side network return here

## Why only the lower side remains

The LO of I is on the high-pass side (+45°) and the LO of Q on the low-pass side (−45°), so the LO of I leads the LO of Q by 90°.
The difference component of the multiplication turns in the direction of RF − LO if RF is above the LO and LO − RF if below, so as seen in 14-2,
**if RF is above (547.8 kHz), Q leads I by 90°; if below (448.2 kHz), Q lags by 90°**.

- Below (448.2 kHz): Q is I delayed by 90°. I is on the low-pass side at −45°, and Q on the high-pass side advances by +45°, so Q is −90° + 45° = **−45°**.
  The I side is also −45°, so the two add up **in the same phase** (amplitude 0.707 + 0.707 = 1.41 times)
- Above (547.8 kHz): Q is I advanced by 90°. Q is +90° + 45° = **+135°**, and the I side is −45°. The difference is **180°**, and with equal amplitudes they **cancel**
- Swap I and Q (swap the low-pass and high-pass sides of the network), and the side that remains is swapped too: the upper side (547.8 kHz) remains

The depth of cancellation depends on how well the amplitudes and phases of the two match; with ±5 % parts, expect **about 25 to 35 dB**.
The effect of part spread, and the procedure for reading the depth with Spectrum and adjusting it with VR1, are in 14-9.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/circuit/03-image-reject-hartley.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Image rejection by the phasing method (W1 LO, W2 RF)
parts:
  U3A: opamp 25,10.4 +up
  U3B: opamp 25,20.4 +up
  C13: capacitor 28,10.4 30,10.4 1u
  R3: resistor 31,10.4 34,10.4 6.8k
  C14: capacitor 35,10.4 35,12.3 470p
  G17: ground 35,12.3
  M1: voltmeter 31,11.3 31,13.3 l=$\mathrm{CH1}$
  VREF: port 31,13.3
  C15: capacitor 28,20.4 30,20.4 1u
  C16: capacitor 31,20.4 34,20.4 470p
  R4: resistor 35,20.4 35,22.3 6.8k
  VREF: port 35,22.3
  R7: resistor 36,10.4 39,10.4 100k
  R8: resistor 36,20.4 38,20.4 91k
  VR1: resistor-var 38,20.4 40,20.4 20k l=$\mathrm{VR1}$
  R9: resistor 42,10.4 45,10.4 100k
  U4B: opamp 44,15.3 +down
  VREF: port 43,19
  M2: voltmeter 49,16.3 49,18.3 l=$\mathrm{CH2}$
  VREF: port 49,18.3
  VCC: vcc 32,23 5V
  R5: resistor 32,23 32,25 10k
  R6: resistor 32,25 32,27 10k
  G11: ground 32,27
  U4A: opamp 39,25.3 +up
  VREF: port 43,25.3
  VCC: vcc 4,28 5V
  C9: capacitor 4,28 4,30 100n
  C10: capacitor 7,28 7,30 100n
  C18: capacitor 10,28 10,30 100n
  C19: capacitor 13,28 13,30 100n
  G13: ground 4,30
  G14: ground 7,30
  G15: ground 10,30
  G16: ground 13,30
  W2: sine 1,8 1,10 l=$\mathrm{W2}$
  G4: ground 1,10
  C5: capacitor 5,8 6,8 10n
  C6: capacitor 5,18 6,18 10n
  U1: ic 16,10 SA612
  VCC: vcc 16,7 5V
  G6: ground 16,13
  C7: capacitor 11,11 11,12 10n
  G5: ground 11,12
  C11: capacitor 19,10 19,12 470p
  G7: ground 19,12
  U2: ic 16,20 SA612
  VCC: vcc 16,17 5V
  G9: ground 16,23
  C8: capacitor 11,21 11,22 10n
  G8: ground 11,22
  C12: capacitor 19,20 19,22 470p
  G10: ground 19,22
  W1: sine 5,14 5,16 l=$\mathrm{W1}$
  G1: ground 5,16
  C2: capacitor 8,14 9,14 470p
  R2: resistor 10,14 10,15 680
  G2: ground 10,15
  C3: capacitor 12,14 13,14 10n
  R1: resistor 7,14 7,16 680
  C1: capacitor 7,16 7,17 470p
  G3: ground 7,17
  C4: capacitor 9,19 9,20 10n
wires:
  - U3A.out -- 27,10.4 -- 28,10.4
  - 27,10.4 -- 27,12 -- 24,12
  - 24,12 |- U3A.-
  - U3B.out -- 27,20.4 -- 28,20.4
  - 27,20.4 -- 27,22 -- 24,22
  - 24,22 |- U3B.-
  - 30,10.4 -- 31,10.4
  - 31,10.4 -- 31,11.3
  - 34,10.4 -- 35,10.4 -- 36,10.4
  - 30,20.4 -- 31,20.4
  - 34,20.4 -- 35,20.4 -- 36,20.4
  - 39,10.4 -- 40,10.4 -- 42,10.4
  - 40,10.4 -- 40,15 -- 40,20.4
  - 40,15 -| U4B.-
  - U4B.+ -| 43,19
  - 45,10.4 -- 47,10.4 -- 47,15.3
  - U4B.out -- 47,15.3 -- 49,15.3 -- 49,16.3
  - 32,25 -- 35,25
  - 35,25 -| U4A.+
  - U4A.out -- 41,25.3 -- 43,25.3
  - 41,25.3 -- 41,27 -- 38,27
  - 38,27 |- U4A.-
  - 4,28 -- 13,28
  - 1,8 -- 3,8
  - 3,8 -- 5,8
  - 3,8 -- 3,18
  - 3,18 -- 5,18
  - 6,8 -- 13,8
  - U1.IN_A -| 13,8
  - 6,18 -- 13,18
  - U2.IN_A -| 13,18
  - U1.IN_B -| 11,11
  - U2.IN_B -| 11,21
  - U1.GND |- 16,13
  - U2.GND |- 16,23
  - U1.VCC |- 16,7
  - U2.VCC |- 16,17
  - 5,14 -- 7,14
  - 7,14 -- 8,14
  - 9,14 -- 10,14
  - 10,14 -- 12,14
  - U1.OSC_B -| 13,14
  - 7,16 -- 9,16
  - 9,16 -- 9,19
  - 9,20 -- 9,24
  - 9,24 -- 13,24
  - U2.OSC_B -| 13,24
  - U1.OUT_A -| 19,10
  - 19,10 -| U3A.+
  - U2.OUT_A -| 19,20
  - 19,20 -| U3B.+
notes:
  - text 27,10 small center: I
  - text 27,20 small center: Q
  - text 32.5,8.5 small center: I on low-pass side (-45°)
  - text 32.5,18.5 small center: Q on high-pass side (+45°)
  - text 45,13 small left: Summer
  - text 41,23 small center: VREF 2.5 V
  - text 8.5,27.5 small center: Bypass caps (power pins of U1 to U4)
  - text 24,28 small center: U3, U4 are MCP6002 (PIN 8 to +5 V, PIN 4 to GND)
  - text 10,13 small center: LO_I (+45°)
  - text 8.5,15.5 small center: LO_Q (-45°)
style:
  pitch: 1
spice:
  U3A: vp=5 vn=0
  U3B: vp=5 vn=0
  U4B: vp=5 vn=0
  U4A: vp=5 vn=0
```

</details>

`+5V` in Fig. 1 is V+ (5 V) of Supplies on the AD3. W1 and W2 are also the Wavegen of the AD3.

- **In the middle left is the 90° network for the LO** (the same as 14-1). From W1, C2 (470 pF) → R2 (680 Ω) is the high-pass side, LO_I (+45°), and R1 (680 Ω) → C1 (470 pF) is the low-pass side, LO_Q (−45°).
  Each goes through C3 and C4 (10 nF) to PIN 6 of U1 and U2 (the base of the oscillator transistor). W1 is 0.5 Vpp (amplitude 0.25 V), and
  the network output is 0.354 Vpp, enough for the 200 mVpp or more that the SA612 requires of an external LO
- **RF (W2)** goes through C5 and C6 (10 nF) to PIN 1 of U1 and U2. PIN 2 goes down to GND for AC only through C7 and C8 (10 nF) (the same single-ended input as in 9-12)
- The same arrangement as 14-2 (RF from above the IC, the LO from below). The LO_Q wire and the RF wire to U2 cross at one point (no dot, not connected)
- **Only PIN 4 is used for the output**. PIN 5 is not used (left open). PIN 7 is also left open. PIN 4 sits at about 4 V DC, and the MCP6002 has rail-to-rail inputs, so it accepts it as it is
- U3A and U3B (the two sections of the MCP6002) are followers. C13 and C15 (1 µF) block the DC before the IF network
- **I-side network**: R3 (6.8 kΩ) in series, C14 (470 pF) to GND. **Q-side network**: C16 (470 pF) in series, R4 (6.8 kΩ) to VREF.
  C14 is a capacitor and passes no DC, so its lower end may go to GND (for AC, the buffered VREF and GND both look like the same 0 V).
  R4 passes DC, so it returns to VREF, the same as the − input of the summer (VREF in DC). Returned to GND, DC would flow through R4 → R8 and move the center of the output away from 2.5 V
- **Summer (U4B)**: R7 (100 kΩ), R8 (91 kΩ) + VR1 (a 20 kΩ trimmer used as a variable resistor), R9 (100 kΩ). With VR1 at 9 kΩ the Q side is also 100 kΩ, and the gain is 1 for both I and Q.
  The DC of the output is VREF, 2.5 V
- **Where to measure**: CH1 is I after C13 (1+), CH2 is the summer output (2+). For both, connect 1− and 2− to VREF and view **the difference from VREF**.
  The scope inputs of the AD3 are differential (9-12), so only the AC with the 2.5 V DC subtracted appears on the screen. The inputs are about 1 MΩ and hardly load the network

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/breadboard/03-image-reject-hartley.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On a full breadboard (U1, U2 SA612; U3, U4 MCP6002)
board: full
parts:
  AD:
    type: device
    at: top
    label: AD3 (Supplies 5 V, W1, W2)
    pins: [V+, GND, W2, W1]
  SC:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [1+, 1-, 2-, 2+]
  U1: dip8 @ e13 SA612
  U2: dip8 @ e27 SA612
  U3: dip8 @ e38 MCP6002
  U4: dip8 @ e52 MCP6002
  C9: capacitor/ceramic +t12 -t12 100n
  C10: capacitor/ceramic +t31 -t31 100n
  C18: capacitor/ceramic +t37 -t37 100n
  C19: capacitor/ceramic +t51 -t51 100n
  C5: capacitor/ceramic i11 i13 10n
  C7: capacitor/ceramic h14 h15 10n
  C11: capacitor/ceramic j16 -b16 470p
  C3: capacitor/ceramic b15 b18 10n
  R2: resistor a18 -t18 680
  C2: capacitor/ceramic c18 c22 470p
  R1: resistor b22 b25 680
  C1: capacitor/ceramic a25 -t25 470p
  C4: capacitor/ceramic c25 c29 10n
  C6: capacitor/ceramic i23 i27 10n
  C8: capacitor/ceramic h28 h29 10n
  C12: capacitor/ceramic j30 -b30 470p
  C13: capacitor/ceramic h38 h42 1u
  R3: resistor f42 f45 6.8k
  C14: capacitor/ceramic j45 -b45 470p
  R7: resistor g45 g50 100k
  R9: resistor g53 g57 100k cap=right
  C15: capacitor/ceramic a39 a43 1u
  C16: capacitor/ceramic d43 d46 470p
  R4: resistor a46 a48 6.8k
  R8: resistor c46 c49 91k
  VR1: potentiometer/trimmer b49 b50 b51 20k
  R6: resistor a55 -t55 10k
  R5: resistor c55 c58 10k
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - -t63 -- -b63 black
  - +t13 -- a13 red
  - +t27 -- a27 red
  - +t38 -- a38 red
  - +t52 -- a52 red
  - +t58 -- a58 red
  - j15 -- -b15 black
  - j29 -- -b29 black
  - j41 -- -b41 black
  - j55 -- -b55 black
  - AD.W2 -- a11 yellow
  - e11 -- f11 yellow
  - d11 -- d17 yellow
  - e17 -- f17 yellow
  - h17 -- h23 yellow
  - AD.W1 -- a22 green
  - g16 -- g40 orange
  - i30 -- i32 blue
  - f32 -- e32 blue
  - c32 -- c41 blue
  - i38 -- i39 gray
  - b39 -- b40 gray
  - SC.1+ -- j42 orange
  - SC.1- -- j48 white
  - f48 -- e48 white
  - i48 -- i54 white
  - d48 -- d53 white
  - b53 -- b54 gray
  - f50 -- e50 purple
  - j50 -- j53 purple
  - h52 -- h57 brown
  - SC.2+ -- j57 brown
  - SC.2- -- j54 white
```

</details>

- The breadboard is a full one (63 columns). With 4 ICs it does not fit on a half. The two top rails are +5 V (the outer red one) and GND (the inner blue one).
  The bottom blue GND rail is joined to the top GND by a black wire at column 63. The bottom red rail is not used. If the rails of your full breadboard are split in the middle, bridge the break with a wire
- **IC orientation**: all 4 have the notch on the left, PIN 1 at the lower left (row f). The lower row is PIN 1 to 4 and the upper row PIN 8 to 5.
  The body shows the pin numbers and names

- **Power**: PIN 8 of each IC goes to the + rail by a red wire, and PIN 3 of the SA612 and PIN 4 of the MCP6002 go to the bottom GND rail by black wires.
  The bypass capacitors C9, C10, C18 and C19 (100 nF) plug straight in between the + rail and the GND rail
- **LO (W1, green)**: goes into a22. From column 22, C2 (c18 to c22) is the high-pass side to column 18 (LO_I), and R2 (680 Ω) goes from column 18 to the GND rail.
  C3 (b15 to b18) goes to PIN 6 of U1 (top of column 15). R1 (b22 to b25) is the low-pass side to column 25 (LO_Q), and C1 (470 pF) goes from column 25 to the GND rail.
  C4 (c25 to c29) goes to PIN 6 of U2 (top of column 29)
- **RF (W2, yellow)**: goes into a11, and down to the lower half through e11 to f11. C5 (i11 to i13) goes to PIN 1 of U1. To U2 it goes round by yellow wires d11 to d17 → e17 to f17 → h17 to h23, and C6 (i23 to i27) goes to PIN 1 of U2
- **Lower row of U1**: C7 (h14 to h15) takes PIN 2 to the column of PIN 3 (GND). C11 (470 pF) goes from the column of PIN 4 (column 16) to the bottom GND rail.
  **I** goes by an orange wire g16 to g40 to PIN 3 of U3 (VINA+)
- **Lower row of U2**: C8 (h28 to h29) and C12 (470 pF) are the same as for U1. **Q** goes by blue wires i30 to i32 → f32 to e32 → c32 to c41 to PIN 5 of U3 (VINB+, top of column 41)
- **U3**: the short gray wires are the follower feedback (i38 to i39 for PIN 1 and 2 at the bottom, b39 to b40 for PIN 7 and 6 at the top).
  I goes C13 (h38 to h42) → column 42 (1+ of CH1) → R3 (f42 to f45) → column 45 (the node of the I-side network) → C14 (470 pF) to the GND rail.
  Q goes C15 (a39 to a43) → column 43 → C16 (d43 to d46) → column 46 (the node of the Q-side network) → R4 (a46 to a48) to column 48 (VREF)
- **VREF (white)**: PIN 7 of U4 (top of column 53) is VREF. A white wire d48 to d53 goes to the top of column 48, e48 to f48 to the lower half, and a white wire i48 to i54 to PIN 3 of U4 (the + of the summer).
  The divider is R5 (c55 to c58, with column 58 to +5 V by a red wire) and R6 (column 55 to the GND rail); column 55 is PIN 5 of U4
- **Summer (purple)**: R7 (g45 to g50) goes from the I-side node to column 50. Column 50 goes by j50 to j53 to PIN 2 of U4 (the − of the summer), and by e50 to f50 to the upper half.
  The Q side goes R8 (c46 to c49) → pin 1 of VR1 (column 49). The middle pin of VR1 (column 50) is the − of the summer, and pin 3 (column 51) is not used.
  R9 (g53 to g57) is the feedback, and the output (PIN 1 of U4, column 52) goes by a brown wire h52 to h57 to column 57 (row h below R9; it also misses j54, the hole for 2− of the AD3)
- **AD3**: the top box is Supplies and Wavegen, the bottom box is Scope. 1+ goes to column 42 (I), 2+ to column 57 (output), 1− to j48 (bottom of column 48, the same column as i48), 2− to j54 (bottom of column 54, the same column as i54; both are VREF)
- The highest frequencies are the 547.8 kHz RF and the sum of about 1 MHz inside the SA612, within the 3 MHz or below that a breadboard handles.
  The current is about 5 mA for the two SA612, 1 mA or less for the two MCP6002, and 0.25 mA for the divider. V+ of the AD3 is enough

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1, U2 | double-balanced mixer IC | SA612A (NE612A), DIP8 |
| U3, U4 | op amp (dual, rail-to-rail) | MCP6002, DIP8 |
| R1, R2 | resistor (90° network for the LO) | 680 Ω |
| C1, C2 | ceramic capacitor (90° network for the LO, C0G) | 470 pF (471) |
| C3, C4, C5, C6 | ceramic capacitor (LO and RF coupling) | 10 nF (103) |
| C7, C8 | ceramic capacitor (PIN 2 to GND for AC) | 10 nF (103) |
| C11, C12 | ceramic capacitor (cuts the high frequencies at PIN 4) | 470 pF (471) |
| C13, C15 | ceramic capacitor (blocks DC) | 1 µF (105) |
| R3, R4 | resistor (90° network for the IF) | 6.8 kΩ |
| C14, C16 | ceramic capacitor (90° network for the IF, C0G) | 470 pF (471) |
| R5, R6 | resistor (VREF divider) | 10 kΩ |
| R7, R9 | resistor (summer) | 100 kΩ |
| R8 | resistor (Q side of the summer) | 91 kΩ |
| VR1 | trimmer (gain matching of the Q side) | 20 kΩ |
| C9, C10, C18, C19 | ceramic capacitor (power supply bypass) | 100 nF (104) |
| — | signal source, instrument, power supply | Analog Discovery 3 (W1, W2, Scope, Spectrum, V+ 5 V) |

- The better the R and C of the 90° networks match, the deeper the cancellation. Use ±1 % metal film resistors and C0G (NP0) capacitors, whose value moves little with temperature.
  Even with ±5 % parts, picking ones with close values (measured with a multimeter or with Impedance on the AD3) makes it deeper

## Instrument settings

Only the Analog Discovery 3 is used. LO and RF are below 1 MHz, so W1 and W2 can make them, and Scope can show the 49.8 kHz IF. Reading the rejection in dB with Spectrum is in 14-9.

| Item | Setting |
| --- | --- |
| Supplies | V+ = 5 V (V− not used) |
| Wavegen W1 (LO) | Sine, 498 kHz, amplitude 0.25 V (0.5 Vpp), offset 0 V |
| Wavegen W2 (RF) | Sine, switch between 448.2 kHz (below the LO) and 547.8 kHz (above the LO). Amplitude 10 mV (the same as 9-12), offset 0 V |
| Scope | CH1 = I (after C13), CH2 = output. 1− and 2− to VREF. Both 20 mV/div, 5 µs/div (2.5 periods of 49.8 kHz), trigger on the rising edge of CH1 at 0 V |

## Instrument screen

The numbers are calculated values (rough guides). The IF at PIN 4 is expected to be 10 mV × 7.08 × 0.707 = **50.1 mV<sub>p</sub>**, from the conversion gain of 17 dB in 9-12 (7.08 times, one output side, per sideband, typical value in the datasheet)
and the LO dropping to 0.707 times through the LO network (the same estimate as 14-2).
The 470 pF at PIN 4 makes it 0.98 times, so **I (CH1) is 48.9 mV<sub>p</sub>**. Below (448.2 kHz), the I side and the Q side are each 0.683 times
(the network's 0.707 times drops slightly under the 100 kΩ load of the summer) and add up in the same direction, so the output is **48.9 mV × 1.37 = 66.9 mV<sub>p</sub>**.
Above (547.8 kHz) it is drawn at **2.1 mV**, assuming a drop of 30 dB with ±5 % parts.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/scope/03-image-reject-hartley-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 W2 448.2 kHz (below LO) — 49.8 kHz remains on CH2
time: 5us/div
trigger: ch1 rising 0V
ch1: {wave: sine 49.8kHz 48.9mV, range: 20mV/div}
ch2: {wave: sine 49.8kHz 66.9mV phase 136.9deg, range: 20mV/div}
measure: [vpp, freq]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/scope/03-image-reject-hartley-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 W2 547.8 kHz (above LO) — CH2 is nearly flat
time: 5us/div
trigger: ch1 rising 0V
ch1: {wave: sine 49.8kHz 48.9mV, range: 20mV/div}
ch2: {wave: sine 49.8kHz 2.1mV, range: 20mV/div}
measure: [vpp, freq]
```

</details>

- Fig. 3 and Fig. 4 have the same scale (both 20 mV/div, 5 µs/div). I on CH1 stays at the same 97.8 mVpp when W2 is switched; only the output (CH2) drops from 134 mVpp to 4.2 mVpp
- The output in Fig. 3 appears 136.9° ahead of I. This is the −43.1° of the I-side network plus the 180° of the inverting summer (calculated value for an ideal op amp). In LTspice with the 1 MHz GBW of the MCP6002, it lags by about 8° more, to 128.6°
- The phase of the residue in Fig. 4 depends on how the parts are off, so the figure draws it at 0°. Its size also depends on the parts, and adjusting VR1 makes it smaller (14-9)
- The time waveforms alone do not tell from which frequency the 49.8 kHz came. What they show is that switching W2 changes the size of the output

## Values to check

Calculated values. The size of the IF is a **rough guide** from the conversion gain in 9-12, and the rejection in dB comes from a calculation with the network parts spread (14-9).

| What to check | Expected value |
| --- | --- |
| Size of I (CH1) | 97.8 mVpp (48.9 mV<sub>p</sub>, rough guide). The same when W2 is switched between 448.2 kHz and 547.8 kHz |
| Output (CH2) with W2 = 448.2 kHz (below the LO) | 49.8 kHz, 134 mVpp (66.9 mV<sub>p</sub>, −13.5 dBm, rough guide). 1.37 times I |
| Output (CH2) with W2 = 547.8 kHz (above the LO) | 49.8 kHz, about 4 mVpp (−43.6 dBm). **25 to 35 dB** lower than at 448.2 kHz (rough guide for ±5 % parts) |
| Swap the two outputs of U3 (I and Q) | the side that remains is swapped. 49.8 kHz stands at 547.8 kHz and vanishes at 448.2 kHz |
| Stop W1 | 49.8 kHz vanishes (nothing to multiply with) |
| DC of the output | 2.5 V, the same as VREF (0 V on CH2, which is the difference from VREF) |

## Verification with LTspice

The deck is `sim/03-image-reject-hartley.cir` (transient analysis. The LO network, the SA612 outputs, the MCP6002, the IF network and the inverting summer follow the schematic).
**The SA612 is a multiplier model, an assumption, not measured**: the peak of the IF at PIN 4 is taken as 70.8 mV × (LO peak ÷ 0.25 V) (for RF 10 mV; the rough guide of the 17 dB conversion gain in 9-12), the output as 1.5 kΩ, and the PIN 6 input as 10 kΩ.
**The MCP6002 is a first-order model with a GBW of 1 MHz** (open-loop gain 100 k, pole at 10 Hz), also not measured.
The check of the rejection depth (ideal parts, parts off value) is in 14-9.

<details><summary>Results table</summary>

| What was checked | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| I (CH1) with W2 = 448.2 kHz | 48.9 mV<sub>p</sub> (rough guide) | 47.2 mV<sub>p</sub> | Within the rough guide (below) |
| Output (CH2) with W2 = 448.2 kHz | 66.9 mV<sub>p</sub>, 1.37 times I | 64.0 mV<sub>p</sub>, 1.357 times I | Within the rough guide (below) |
| Phase of the output (relative to I) | 136.9° (−43.1° + 180°) | 128.6° | Corrected (below) |
| Through the network (I side 0.683 times ∠−43.1°) | 1.37 times with the summer | 1.367 times ∠136.9° by equation (ideal op amp) | Agrees |
| 470 pF at PIN 4 | 0.98 times, fc ≈ 226 kHz | 0.98 times, 226 kHz by equation | Agrees |

</details>

- **Phase 136.9° → 128.6°**: 136.9° is the value for an ideal op amp. With the 1 MHz GBW of the MCP6002, the closed-loop pole of the inverting summer with a noise gain of 2 is at 500 kHz, which lags by about 8° at 49.8 kHz (128.5° by equation too). Fig. 3 keeps the calculated 136.9°, and a note was added to the text
- The difference in amplitude (48.9 → 47.2 mV, 66.9 → 64.0 mV) is because LTspice includes the 10 kΩ load of PIN 6 (network output 0.707 → 0.683 times), as in 14-2. The input resistance of PIN 6 has not been checked on a real part, so the numbers in the figures are left as rough guides and not changed

## Sources

Original work. Image rejection by the phasing method (shifting I and Q by 90° and adding them) follows the idea of R. V. L. Hartley's U.S. patent [US 1,666,206](https://patents.google.com/patent/US1666206A/en) (1928).
The pinout of the SA612A, the conversion gain (typical 17 dB), the external LO of 200 mVpp or more and the 1.5 kΩ output come from the NXP SA612A datasheet;
the pinout of the MCP6002, its rail-to-rail input and output and the 1 MHz GBW come from the Microchip [MCP6001/2/4 datasheet](https://ww1.microchip.com/downloads/en/DeviceDoc/MCP6001-1R-1U-2-4-1-MHz-Low-Power-Op-Amp-DS20001733L.pdf).
The rejection in dB is a calculated value from spreading the R and C of the networks and from an LTspice model with the multiplication written as an equation.
