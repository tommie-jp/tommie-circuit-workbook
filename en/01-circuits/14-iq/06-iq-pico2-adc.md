---
book: circuits
chapter: 14
id: 14-6
title: Reading I/Q with a Microcontroller — Computing Phase and Magnitude with the Pico 2 ADC
tier: 300
source: 自作
board: BB
era: 今
ja: 645d72fb226029b089207c49d7e52d22b1948942
---

# 14-6 Reading I/Q with a Microcontroller — Computing Phase and Magnitude with the Pico 2 ADC

The Tayloe detector of 14-5 brought the RF down to two low-frequency signals around the LO, **I and Q**.
Which of the two leads tells whether the RF is above or below the LO, and their size tells how strong the RF is.
So far these were read by eye on the oscilloscope. In this exercise I and Q are **read with the ADC of the Raspberry Pi Pico 2, and
phase, frequency and magnitude are computed from equations**. From here on, detection and demodulation are computation. This is the entrance to software-defined radio (SDR).

**Treat I and Q as one complex number.** Writing I and Q at time t as z = I + jQ, z is one point on a plane.
If the difference between the RF and the LO is Δf (delta f), the point turns Δf times a second at a constant radius (the same as the XY circle of 2-5). So

- **Phase** φ (phi) = atan2(Q, I) (the direction of the point). Read it continuously and join the 2π (pi) jumps (unwrap) into one quantity
- **Frequency** Δf = (1/2π) × dφ/dt (how fast the direction changes). **The direction of rotation (the sign) says whether the RF is above or below**
- **Magnitude** A = √(I² + Q²) (the radius of the circle). It comes out constant whatever the phase

With one signal (I only), the cosine does not change with the sign of Δf, and the amplitude swings together with the phase, so these three cannot be separated.
Only with both can they be computed.

**Watch the sign.** With the same wiring as 14-5 (1Q → S0, 2Q → S1, I = A0 − A3, Q = A1 − A2),
**Q leads I by 90°** when the RF is above the LO (499 kHz). Since I = cos ωt (omega) and Q = −sin ωt,
I + jQ = e<sup>−jωt</sup> turns in the **negative direction**, and atan2(Q, I) decreases.
So the program uses **atan2(−Q, I)** so that above comes out positive (+1.000 kHz).
Swapping I and Q, or swapping the S0 and S1 wires, reverses the sign.

**What changed in this exercise** (from 14-5):

- **The power supply is the Pico 2's 3V3 (3.3 V).** The Pico 2 ADC reads only 0–3.3 V, so
  the 74HC74, the 74HC4052 and the op-amps all run from the same 3.3 V and the outputs stay within this range.
  The W1 square wave is also 0–3.3 V, and the DC bias of W2 is 1.65 V
- **I and Q are each turned into one voltage by an MCP6002 differential amplifier (gain 2).** The ADC reads one voltage at a time against GND, so
  the difference (A0 − A3) is converted to one voltage centered on 1.65 V. The output is 1.65 V ± 2 × (A0 − A3)
- **The differential amplifier resistors are 100 kΩ (kilohms) / 200 kΩ (not 10 kΩ / 20 kΩ).**
  A Tayloe capacitor is connected to the switch for only a quarter of each period, and for the rest of the time the input resistors of the differential amplifier drain its charge.
  The effective resistance on the switch side is 4 × (1 kΩ + R<sub>on</sub>) ≈ 4.4 kΩ, so a 10 kΩ input cannot be ignored.
  A time-domain calculation of the switch and RC (R<sub>on</sub> 100 Ω) gave a 1 kHz I amplitude of 0.434 V with no load,
  0.307 V (−3.0 dB) with 10 kΩ / 20 kΩ, and **0.417 V (−0.35 dB) with 100 kΩ / 200 kΩ**.
  The input current of the MCP6002 is in the pA range, so even resistors around 100 kΩ cause no error

**Why read at 500 kS/s.** The RP2350 has only one ADC, and it reads ADC0 (I) and ADC1 (Q) **alternately**
(round robin). The total rate is 48 MHz ÷ 96 = **500 kS/s**, and the gap between I and Q is **2 µs (microseconds)**.
For 1 kHz I/Q, 2 µs is **0.72°** (360° × 1 kHz × 2 µs), and the circle hardly distorts.
Then every 10 samples are averaged, giving **25 kS/s each for I and Q** (the average also acts as a low-pass filter with a 40 µs window).
If the time from reading I to reading Q is long, that time becomes a phase error as it is. For example, a gap of 250 µs is 90° at 1 kHz;
Q then has the same shape as I, and the circle collapses into a line (the above/below distinction disappears).
**Read alternately and fast, then reduce the rate by averaging**: that is the trick to reading I/Q correctly. Reading is left to DMA (a mechanism that moves ADC values to memory without going through the CPU),
and the CPU only computes on the 2000 values that arrive every 4 ms.

**Relation to the RTL-SDR.** A cheap USB SDR (RTL-SDR) also sends exactly this stream of I and Q numbers to the PC
(8 bit, 2.4 million pairs per second, for example). SDR software on the PC demodulates AM and FM with the same calculation as the atan2 and √(I² + Q²) written here.
This exercise writes that calculation from scratch at a reachable speed (25 kS/s).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/circuit/06-iq-pico2-adc-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Tayloe detector (3.3 V, A0 to A3 go to Fig. 2)
parts:
  P1: vcc 6,5 3.3V
  U1: ic 8,8 74HC74
  G2: ground 8,10
  W1: square 3.5,10 3.5,12 l=$\mathrm{W1}$
  G1: ground 3.5,12
  U2: ic 35,8 74HC4052
  P1: vcc 35,4 3.3V
  G3: ground 34,12
  G4: ground 38.5,10
  C1: capacitor 19.5,12 19.5,14 10n
  G5: ground 19.5,14
  C2: capacitor 23.5,12 23.5,14 10n
  G6: ground 23.5,14
  C3: capacitor 27.5,12 27.5,14 10n
  G7: ground 27.5,14
  C4: capacitor 31.5,12 31.5,14 10n
  G8: ground 31.5,14
  X1:
    type: device
    at: 15,17
    pins: [A0, A1, A2, A3]
    turn: mirror
  R1: resistor 39,8 41,8 1k
  W2: sine 42,8 42,10 l=$\mathrm{W2}$
  G9: ground 42,10
  P1: vcc 3,18 3.3V
  C5: capacitor 3,18 3,20 100n
  G10: ground 3,20
  P1: vcc 7,18 3.3V
  C6: capacitor 7,18 7,20 100n
  G11: ground 7,20
wires:
  - 6,5 -- 9,5
  - 7,5 |- U1.VCC
  - 7.5,5 |- U1.1PRE
  - 8,5 |- U1.1CLR
  - 8.5,5 |- U1.2PRE
  - 9,5 |- U1.2CLR
  - U1.GND |- 8,10
  - U1.1CLK -| 3.5,8
  - 3.5,8 -- 3.5,9
  - U1.2CLK -| 3.5,9
  - 3.5,9 -- 3.5,10
  - U1./2Q -| 11,9
  - 11,9 -- 11,14 -- 1,14 -- 1,7.5
  - 1,7.5 -| U1.1D
  - U1.1Q -| 11.5,7.5
  - 11.5,7.5 -- 13,7.5
  - 13,7.5 -- 13,20
  - 11.5,7.5 -- 11.5,2 -- 2,2 -- 2,8.5
  - 2,8.5 -| U1.2D
  - U1.2Q -| 12,8.5
  - 12,8.5 -- 12,21
  - 13,20 -| U2.S0
  - 12,21 -| U2.S1
  - U2.VCC |- 35,4
  - 34,12 |- U2.GND
  - U2.VEE |- 34.5,12
  - U2.E |- 35,12
  - 34,12 -- 35,12
  - U2.BN -| 38.5,10
  - U2.A0 -| 18,6.5
  - 18,6.5 -- 18,12
  - U2.A1 -| 22,7
  - 22,7 -- 22,12
  - U2.A2 -| 26,7.5
  - 26,7.5 -- 26,12
  - U2.A3 -| 30,8
  - 30,8 -- 30,12
  - 18,12 -- 19.5,12
  - 22,12 -- 23.5,12
  - 26,12 -- 27.5,12
  - 30,12 -- 31.5,12
  - X1.A0 -| 18,12
  - X1.A1 -| 22,12
  - X1.A2 -| 26,12
  - X1.A3 -| 30,12
  - U2.AN -| 39,8
  - 41,8 -- 42,8
notes:
  - text 4,11 small left: 1.992 MHz (0 - 3.3 V)
  - text 43,9 small left: 499 kHz
  - text 43,10 small left: DC 1.65 V
  - text 15,19 small center: To the differential amps of Fig. 2
  - text 5,21 small center: Bypass (C5 for U1, C6 for U2)
  - text 25,19.5 small center: LO 0° (S0)
  - text 25,22 small center: LO 90° (S1)
style:
  pitch: 1
```

</details>

The schematic is split into two figures. Fig. 1 is the Tayloe detector, and Fig. 2 is the differential amplifiers for I and Q and the Pico 2.
The box X1 at the lower left of Fig. 1 and the box X2 at the left of Fig. 2 are not parts; they show that the four wires A0–A3 continue across the figures.

- **Right**: W2 (RF) goes through R1 (1 kΩ) to AN (PIN 13) of U2 (74HC4052). W2 is 0.5 Vpp with a DC level of 1.65 V,
  which biases it to the middle of the 3.3 V supply without extra parts. A0–A3 go to GND through C1–C4 (10 nF) (as in 14-5)
- U2 is drawn as a box with its pins arranged by function (channels on the left, the common AN on the right, GND, VEE, E, S0 and S1 at the bottom).
  This box cannot be mirrored, and the common AN is on the right, so **the RF enters from the right and flows to C1–C4 on the left**
- **Left**: W1 (1.992 MHz, a 0–3.3 V square wave) clocks the two flip-flops of the 74HC74 at the same time.
  In the Johnson counter with 1D ← /2Q and 2D ← 1Q, (Q1, Q2) cycles 00 → 10 → 11 → 01.
  Since **S0 ← 1Q and S1 ← 2Q**, (S1, S0) goes 00 → 01 → 11 → 10, and the selected outputs are **A0 → A1 → A3 → A2** (0°, 90°, 180°, 270°).
  This is not number order. So **I = A0 − A3, Q = A1 − A2** (as in 14-5). The two feedback wires go around the top and bottom of the box,
  so wires cross in two places (a crossing without a dot is not connected)
- C5 and C6 (100 nF) are the bypass capacitors for the supplies of U1 and U2

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/circuit/06-iq-pico2-adc-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 I and Q differential amps to the Pico 2 ADC
parts:
  X2:
    type: device
    at: 4,6.75
    pins: [A0, A3, A1, A2]
    turn: mirror
  R2: resistor 9,6 11,6 100k
  R4: resistor 9,8 11,8 100k
  R3: resistor 11,4 11,6 200k
  VREF: vcc 11,4 1.65V
  U3A: opamp 13,7 +up MCP6002
  R5: resistor 11,9 14,9 200k
  R6: resistor 9,15 11,15 100k
  R8: resistor 9,17 11,17 100k
  R7: resistor 11,13 11,15 200k
  VREF: vcc 11,13 1.65V
  U4A: opamp 13,16 +up MCP6002
  R9: resistor 11,18 14,18 200k
  M1: voltmeter 18,7 18,9 l=$\mathrm{CH1}$
  G1: ground 18,9
  M2: voltmeter 18,16 18,18 l=$\mathrm{CH2}$
  G2: ground 18,18
  U5:
    type: device
    at: 25,11
    label: Pico 2
    pins: [3V3, GP26, GP27, GND]
  P1: vcc 23.5,8 3.3V
  G3: ground 23.5,13
  P1: vcc 3,21 3.3V
  R10: resistor 3,21 3,23 10k
  R11: resistor 3,23 3,25 10k
  G4: ground 3,25
  U4B: opamp 7,23 +down MCP6002
  VREF: vcc 9,21 1.65V
  U3B: opamp 13,23 +down MCP6002
  G5: ground 11,24
  P1: vcc 19,21 3.3V
  C7: capacitor 19,21 19,23 100n
  G6: ground 19,23
  P1: vcc 22,21 3.3V
  C8: capacitor 22,21 22,23 100n
  G7: ground 22,23
wires:
  - X2.A0 -| 9,6
  - X2.A3 -| 8,8
  - 8,8 -- 9,8
  - X2.A1 -| 7,15
  - 7,15 -- 9,15
  - X2.A2 -| 6,17
  - 6,17 -- 9,17
  - U3A.+ -| 11,6
  - U3A.- -| 11,8
  - 11,8 -- 11,9
  - 14,9 -- 14,7
  - U3A.out -- 14,7
  - U4A.+ -| 11,15
  - U4A.- -| 11,17
  - 11,17 -- 11,18
  - 14,18 -- 14,16
  - U4A.out -- 14,16
  - 14,7 -- 18,7
  - 18,7 -- 22,7
  - U5.GP26 -| 22,7
  - 14,16 -- 18,16
  - 18,16 -- 22.5,16
  - U5.GP27 -| 22.5,16
  - U5.3V3 -| 23.5,8
  - U5.GND -| 23.5,13
  - 3,23 -- 5,23
  - U4B.+ -| 5,23
  - U4B.- -| 6,21
  - 6,21 -- 9,21
  - 9,21 -- 9,23
  - U4B.out -- 9,23
  - U3B.+ -| 11,24
  - U3B.- -| 12,21
  - 12,21 -- 15,21
  - 15,21 -- 15,23
  - U3B.out -- 15,23
notes:
  - text 4,4 small center: From C1 - C4 of Fig. 1
  - text 20,6.5 small center: I (ADC0)
  - text 20,15.5 small center: Q (ADC1)
  - text 7,25 small center: U4B makes VREF (+1.65 V)
  - text 20.5,24 small center: Bypass (C7 for U3, C8 for U4)
  - text 17,25 small left: U3, U4 (MCP6002) supply - PIN 8 is +3.3V, PIN 4 is GND
  - text 17,26 small left: U3B unused (+ to GND, - to output)
style:
  pitch: 1
spice:
  U3A: vp=3.3 vn=0
  U4A: vp=3.3 vn=0
  U4B: vp=3.3 vn=0
  U3B: vp=3.3 vn=0
```

</details>

- **Top**: U3A is the differential amplifier for I. R2 (100 kΩ) and R3 (200 kΩ) set the + input to (2·A0 + VREF)/3, and
  with R4 (100 kΩ) and R5 (200 kΩ) the output = **VREF + 2 × (A0 − A3)**. The output goes to **GP26 (ADC0)** of the Pico 2
- **Bottom**: U4A is the differential amplifier for Q. It has the same form as I, and its output = VREF + 2 × (A1 − A2) goes to **GP27 (ADC1)**.
  Both I and Q flow from left to right into the Pico 2 at the right end
- **Lower left**: VREF (+1.65 V) is 3.3 V halved by R10 and R11 (10 kΩ each) and given a low output resistance by the voltage follower U4B.
  It feeds R3 and R7 (200 kΩ). U3B is not used, so its + goes to GND and its − to its output so that it idles
- **Power**: everything comes from the Pico 2's **3V3 (PIN 36)**. The MCP6002 runs from 1.8 to 6 V and the 74HC from 2 to 6 V.
  C7 and C8 (100 nF) are the bypass capacitors for the supplies of U3 and U4
- CH1 and CH2 are the AD3 Scope. They view the ADC inputs (GP26, GP27) against GND

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/breadboard/06-iq-pico2-adc-1.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 3 Main breadboard (Pico 2 is in Fig. 4)
board: full
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [W1, W2, GND]
  PI:
    type: device
    at: bottom
    label: To GP26 in Fig. 4
    pins: [I]
  PQ:
    type: device
    at: bottom
    label: To GP27 in Fig. 4
    pins: [Q]
  PP:
    type: device
    at: bottom
    label: To 3V3, GND in Fig. 4
    pins: [3V3, GND]
  U1: dip14 @ e2 74HC74
  U2: dip16 @ e12 r180 74HC4052
  U3: dip8 @ e30 MCP6002
  U4: dip8 @ e50 MCP6002
  R1: resistor i9 i16 1k cap=left
  C1: capacitor/ceramic j15 -b15 10n
  C2: capacitor/ceramic j17 -b17 10n
  C3: capacitor/ceramic j18 -b18 10n
  C4: capacitor/ceramic j14 -b14 10n
  R4: resistor g23 g31 100k
  R2: resistor i22 i32 100k
  R5: resistor j30 j31 200k
  R3: resistor h32 h38 200k cap=above
  R8: resistor g43 g51 100k
  R6: resistor i42 i52 100k cap=left
  R9: resistor j50 j51 200k
  R7: resistor h52 h58 200k cap=above
  R10: resistor d55 d60 10k
  R11: resistor a55 -t55 10k
  C5: capacitor/ceramic +t11 -t11 100n
  C6: capacitor/ceramic +b21 -b21 100n
  C7: capacitor/ceramic +t29 -t29 100n
  C8: capacitor/ceramic +t49 -t49 100n
wires:
  - +t63 -- +b63 red
  - -t62 -- -b62 black
  - a2 -- +t2 red
  - a3 -- +t3 red
  - a6 -- +t6 red
  - j2 -- +b2 red
  - j5 -- +b5 red
  - j8 -- -b8 black
  - AD.W1 -- a5 green
  - c5 -- i4 green [h-70, v136, h50]
  - j6 -- j13 blue [v-10, h140]
  - b4 -- g13 blue [h130, v130, h50]
  - d7 -- h12 purple [h50, v96, h50]
  - a8 -- j3 white [v10, h-150, v176, h50]
  - AD.W2 -- a9 yellow
  - e9 -- f9 yellow
  - AD.GND -- -t26 black
  - a12 -- -t12 black
  - a13 -- -t13 black
  - a14 -- -t14 black
  - a17 -- -t17 black
  - j19 -- +b19 red
  - h14 -- h23 orange [v10, h180]
  - h15 -- h22 orange
  - g17 -- c21 brown [v10, h80]
  - g18 -- b20 pink [h40]
  - c21 -- c42 brown
  - b20 -- b43 pink
  - d42 -- f42 brown
  - d43 -- f43 pink
  - a30 -- +t30 red
  - j33 -- -b33 black
  - d31 -- d32 gray
  - a33 -- -t33 black
  - a50 -- +t50 red
  - j53 -- -b53 black
  - c51 -- c52 gray
  - c55 -- c53 gray
  - a60 -- +t60 red
  - d51 -- f38 gray [v-10, h-260]
  - b51 -- i58 gray [h170]
  - h30 -- PI.I orange [v10, h70]
  - h50 -- PQ.Q brown [v10, h70]
  - PP.3V3 -- +b60 red
  - PP.GND -- -b61 black
notes:
  - text: Both rails - red = +3.3V (3V3 of the Pico 2 in Fig. 4), blue = GND
```

</details>

- The breadboard is **full (63 columns)**. There are many parts, so the Pico 2 is plugged into a separate half breadboard in Fig. 4
  and connected by four jumper wires, I, Q, 3V3 and GND (the three boxes at the bottom of Fig. 3)
- **Power**: 3V3 of the Pico 2 in Fig. 4 goes to the bottom + rail of Fig. 3 (red), and GND to the − rail (black).
  The top and bottom rails are joined at column 63 (+, red) and column 62 (−, black). **Every + rail in Fig. 3 is +3.3 V** (not 5 V)
- **U1 (74HC74)** is in columns 2–8. VCC, 2CLR and 2PRE (top row) and 1CLR and 1PRE (bottom row) go to the + rail, and GND (bottom of column 8) to the − rail.
  W1 (green) plugs into 2CLK (top of column 5, `a5`), and a green wire also carries it to 1CLK (bottom of column 4, `i4`). /2Q (top of column 8, `a8`) goes by white to 1D (bottom of column 3, `j3`).
  The green and white wires go around the outside left of U1 down to the lower half (white on the outside). 1Q (bottom of column 6) goes by blue to S0 (`j6` → `j13`) and to 2D (`g13` → `b4`),
  and 2Q (top of column 7, `d7`) goes by purple to S1 (`h12`). The two wires to 2D and S1 cross the gap in the spaces on either side of column 10 between U1 and U2 (they do not pass under an IC)
- **U2 (74HC4052)** is plugged into columns 12–19 **reversed (notch on the right)**. The signal pins (S1, S0, A3, A0, AN, A1, A2) are then in the bottom row,
  and GND, VEE, E and BN are in the top row, so they drop short to the top − rail. VCC (bottom of column 19) goes to the bottom + rail.
  B0–B3 are not used (left open; the B side of the switch only connects to BN = GND)
- **RF**: W2 (yellow) enters column 9 at the top (`a9`), and the yellow wire e9–f9 carries it to column 9 at the bottom. R1 (1 kΩ, i9 to i16) takes it to AN (column 16). C1–C4 (103) go from row j of the A0, A3, A1 and A2 columns to the − rail
- **Differential amplifier for I (lower half of U3, columns 30–33)**: A3 (column 14) is carried by orange to column 23 and through R4 (g23 to g31) to VINA−.
  A0 (column 15) is carried by orange to column 22 and through R2 (i22 to i32) to VINA+. R5 (j30 to j31) is plugged in **standing up** between VOUTA and VINA−.
  R3 (h32 to h38) goes from VINA+ to VREF (column 38)
- **Differential amplifier for Q (lower half of U4, columns 50–53)**: A1 (column 17, brown, `g17`) and A2 (column 18, pink, `g18`) cross the gap at columns 21 and 20 just right of U2,
  run along rows c and b of the upper half, and come down to the lower half at columns 42 and 43. The orange wires of A3 and A0 run below them (A0 on row h, A3 between rows h and i), so they do not cross. R6 (i42 to i52) goes to VINA+ and R8 (g43 to g51) to VINA−. R9 stands at j50 to j51. R7 (h52 to h58) goes to VREF (column 58)
- **VREF**: the midpoint of R10 (d55 to d60, column 60 is the + rail) and R11 (from a55 to the − rail) goes to VINB+ of U4.
  VOUTB of U4 (top of column 51) is connected to VINB− to make a follower, and two gray wires leave VOUTB. One goes around the right to column 58 (R7),
  and the other runs left between rows c and d of the upper half and comes down to column 38 (R3).
  The upper half of U3 (VINB+ to the − rail, VOUTB connected to VINB−) is not used
- **Outputs**: VOUTA of U3 (column 30) goes by orange to GP26 of the Pico 2, and VOUTA of U4 (column 50) by brown to GP27. Both come down to the right of columns 33 and 53, avoiding R2 and R6
- **Why a breadboard is acceptable**: the highest frequency is W1 at 1.992 MHz, within the breadboard's 3 MHz or less.
  The current is a few mA for the four ICs, far from the Pico 2's 3V3 (300 mA maximum) and from the breadboard's 500 mA

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/breadboard/06-iq-pico2-adc-2.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 4 Pico 2 on a separate breadboard (USB power from a PC)
board: half
parts:
  BB:
    type: device
    at: top
    label: From the breadboard of Fig. 3
    pins: [GND, 3V3, Q, I]
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Scope)
    pins: [1+, 2+, 1-, 2-]
  U5: pico2 @ i5
  W1:
    type: usb-cable
    from: U5.USB
wires:
  - b9 -- +t9 red
  - a7 -- -t7 black
  - BB.GND -- -t3 black
  - BB.3V3 -- +t4 red
  - BB.Q -- a13 brown
  - BB.I -- a14 orange
  - AD.2+ -- c13 brown [h-10]
  - AD.1+ -- b14 orange [h10]
  - AD.1- -- -t27 black
  - AD.2- -- -t28 black
notes:
  - text: GP26 (ADC0) is I, GP27 (ADC1) is Q. Red rail is +3.3V (3V3 OUT)
```

</details>

- The Pico 2 is powered from the PC's USB, and the program output is also received over this USB serial port. GND38 (PIN 38) goes to the − rail and 3V3 (PIN 36) to the + rail
- Plug in the Pico 2 so that its pins are in rows d and i, leaving rows a–c at the top free. I and Q from Fig. 3 plug into row a of GP26 (PIN 31, column 14) and GP27 (PIN 32, column 13),
  and 1+ of the AD3 goes to `b14` and 2+ to `c13` (entering from the right so they do not cross the wires from Fig. 3). 1− and 2− go to GND
- **Power-up order**: connect the Pico 2's USB first (after the 3.3 V is up), then turn on W1 and W2 of the AD3.
  Feeding W1 and W2 into an unpowered 74HC74 and 74HC4052 makes current flow into the supply side through the input protection diodes

## Parts

| Symbol | Part | Value, part number | Notes |
| --- | --- | --- | --- |
| U1 | D flip-flop ×2 | 74HC74 | Johnson counter giving two signals at 1/4 frequency and 90° apart |
| U2 | Analog multiplexer (4 channels ×2) | 74HC4052 | Only the A side is used. B0–B3 open, BN, E and VEE to GND |
| U3, U4 | Op-amp (dual, rail-to-rail) | MCP6002 (DIP-8) | U3A = I, U4A = Q, U4B = VREF, U3B unused |
| U5 | Microcontroller board | Raspberry Pi Pico 2 | Powers everything from 3V3. On a separate half breadboard (Fig. 4) |
| R1 | Resistor | 1 kΩ | Same as 14-5 |
| R2, R4, R6, R8 | Resistor | 100 kΩ | Metal film ±1 % recommended (note below) |
| R3, R5, R7, R9 | Resistor | 200 kΩ (E24) | Same as above |
| R10, R11 | Resistor | 10 kΩ | Divider for VREF |
| C1–C4 | Ceramic capacitor | 10 nF (103) | NP0/C0G preferred. The better the four capacitances match, the better the I and Q amplitudes match |
| C5–C8 | Ceramic capacitor | 100 nF (104) | Bypass for each IC |
| — | Signal source, instruments | Analog Discovery 3 | W1, W2 and Scope. Supplies is not used |

- **The power supply is 3.3 V** (not the default 5 V), to keep the outputs within the range of the Pico 2 ADC (0–3.3 V)
- The gain of the differential amplifiers, and how well the I and Q gains match, are set by the ratios of R2–R9. With ±5 % resistors the I and Q gains differ by a few percent,
  the circle is slightly squashed, and the magnitude A swings at 2f (the average phase and the frequency do not change). With ±1 % it is almost invisible
- A mismatch in the common-mode (1.65 V DC) resistors only shifts the DC level of the output, which the program subtracts

## Instrument settings

The Analog Discovery 3 (AD3) makes W1 (clock) and W2 (RF), and Scope views the ADC inputs. The I/Q is a low 1 kHz, so the AD3 oscilloscope shows it well enough,
and the Pico 2 prints the computed answer to the USB serial port. Enter the WaveForms amplitude (Amplitude) as **peak**.

| Item | Setting |
| --- | --- |
| Supplies | Not used (power comes from the Pico 2's 3V3). AD3 GND to the − rail of Fig. 3 |
| Wavegen W1 (clock) | Square, **1.992 MHz**, amplitude 1.65 V, offset 1.65 V (0–3.3 V), Symmetry 50 % |
| Wavegen W2 (RF) | Sine, **499 kHz** (then 497 kHz), amplitude 0.25 V (0.5 Vpp), offset 1.65 V |
| Scope (time) | CH1 = GP26 (I), CH2 = GP27 (Q), both referenced to GND. 250 mV/div, 1.65 V centered with the offset. 200 µs/div, trigger on the rising edge of CH1 at 1.65 V |
| Scope (XY) | X = CH1, Y = CH2. Same 250 mV/div |

- The LO is 1.992 MHz ÷ 4 = **498.000 kHz**. With W2 = 499 kHz the difference is **+1.000 kHz**, with 497 kHz it is **−1.000 kHz**.
  W1 and W2 are made from the same clock in the AD3, so the difference comes out exact down to the 1 Hz digit
- Keep W2 inside the 3.3 V supply (1.65 V ± 0.25 V). The 74HC4052 switch passes only voltages within 0–3.3 V

### Program

C/C++ (Pico SDK) is listed first and MicroPython second. Both print "difference frequency (signed), magnitude (Vpp)"
to the USB serial port every 0.5 s. To observe AM and FM, the C/C++ version also prints
the minimum to maximum magnitude over the 0.5 s, and the minimum to maximum of the frequency measured every 1 ms.

**C/C++ (Pico SDK)**. `iqread.c`. It runs alternate reading of ADC0 and ADC1 at 500 kS/s, and two DMA channels write alternately into two buffers
(while one is being computed, the other is being written).

```c
#include <stdio.h>
#include <math.h>
#include "pico/stdlib.h"
#include "hardware/adc.h"
#include "hardware/dma.h"
#include "hardware/irq.h"

#define NAVG        10                 // number of samples averaged per channel
#define PAIRS       1000               // 1 block = 1000 pairs (4 ms)
#define BLOCK_LEN   (2 * PAIRS)        // ordered ADC0, ADC1, ADC0, ...
#define FS          25000.0f           // I and Q sample rate after averaging (per channel)
#define LSB_V       (3.3f / 4096.0f)   // one ADC step
#define GAIN        2.0f               // gain of the differential amplifier
#define DC_ALPHA    (1.0f / 2500.0f)   // track the DC (the VREF reading) over 0.1 s
#define SEG         25                 // instantaneous frequency every 25 samples (1 ms)
#define REPORT      125                // print every 125 blocks = 0.5 s

static uint16_t buf[2][BLOCK_LEN];
static int dma_ch[2];
static volatile int ready = -1;        // number of the block just finished

static void dma_isr(void) {
    for (int k = 0; k < 2; k++) {
        if (dma_channel_get_irq0_status(dma_ch[k])) {
            dma_channel_acknowledge_irq0(dma_ch[k]);
            dma_channel_set_write_addr(dma_ch[k], buf[k], false);  // get ready for its next turn
            ready = k;
        }
    }
}

static void start_adc_dma(void) {
    adc_init();
    adc_gpio_init(26);                 // ADC0 = I
    adc_gpio_init(27);                 // ADC1 = Q
    adc_select_input(0);               // start from ADC0
    adc_set_round_robin(0x03);         // ADC0 and ADC1 alternately
    adc_fifo_setup(true, true, 1, false, false);
    adc_set_clkdiv(0);                 // 48 MHz ÷ 96 = 500 kS/s (total)

    dma_ch[0] = dma_claim_unused_channel(true);
    dma_ch[1] = dma_claim_unused_channel(true);
    for (int k = 0; k < 2; k++) {
        dma_channel_config c = dma_channel_get_default_config(dma_ch[k]);
        channel_config_set_transfer_data_size(&c, DMA_SIZE_16);
        channel_config_set_read_increment(&c, false);
        channel_config_set_write_increment(&c, true);
        channel_config_set_dreq(&c, DREQ_ADC);
        channel_config_set_chain_to(&c, dma_ch[1 - k]);   // when done, start the other one
        dma_channel_configure(dma_ch[k], &c, buf[k], &adc_hw->fifo, BLOCK_LEN, false);
        dma_channel_set_irq0_enabled(dma_ch[k], true);
    }
    irq_set_exclusive_handler(DMA_IRQ_0, dma_isr);
    irq_set_enabled(DMA_IRQ_0, true);
    dma_channel_start(dma_ch[0]);
    adc_run(true);
}

int main(void) {
    stdio_init_all();
    start_adc_dma();

    float dc_i = 2048.0f, dc_q = 2048.0f;
    float phi_prev = 0.0f, dphi_sum = 0.0f, seg_sum = 0.0f;
    float amp_sum = 0.0f, amp_min = 1e9f, amp_max = 0.0f;
    float f_min = 1e9f, f_max = -1e9f;
    int count = 0, seg_n = 0, blocks = 0;

    while (true) {
        while (ready < 0) tight_loop_contents();
        const uint16_t *p = buf[ready];
        ready = -1;

        for (int n = 0; n < BLOCK_LEN; n += 2 * NAVG) {
            uint32_t si = 0, sq = 0;
            for (int m = 0; m < 2 * NAVG; m += 2) {
                si += p[n + m] & 0x0FFF;          // ADC0 (I)
                sq += p[n + m + 1] & 0x0FFF;      // ADC1 (Q), 2 µs after I
            }
            float i = si / (float)NAVG, q = sq / (float)NAVG;
            dc_i += (i - dc_i) * DC_ALPHA;        // subtract the VREF reading
            dc_q += (q - dc_q) * DC_ALPHA;
            i = (i - dc_i) * LSB_V / GAIN;        // back to the voltage at the Tayloe output
            q = (q - dc_q) * LSB_V / GAIN;

            // With the 1Q->S0, 2Q->S1 wiring, Q leads I by 90° when the RF is above the LO.
            // I + jQ turns in the negative direction, so use -Q as the imaginary part to make "above" positive.
            float phi = atan2f(-q, i);
            float d = phi - phi_prev;
            if (d > (float)M_PI) d -= 2.0f * (float)M_PI;
            if (d < -(float)M_PI) d += 2.0f * (float)M_PI;
            phi_prev = phi;
            dphi_sum += d;
            seg_sum += d;

            float a = sqrtf(i * i + q * q);      // radius of the circle = amplitude of I (peak)
            amp_sum += a;
            if (a < amp_min) amp_min = a;
            if (a > amp_max) amp_max = a;
            count++;

            if (++seg_n == SEG) {                // instantaneous frequency every 1 ms (to see FM)
                float f = seg_sum / (2.0f * (float)M_PI) * FS / SEG;
                if (f < f_min) f_min = f;
                if (f > f_max) f_max = f;
                seg_sum = 0.0f;
                seg_n = 0;
            }
        }

        if (++blocks == REPORT) {
            float f_khz = dphi_sum / (2.0f * (float)M_PI) * FS / count / 1000.0f;
            printf("%+.3f kHz  %.2f Vpp  (amp %.2f..%.2f Vpp, f %+.2f..%+.2f kHz)\n",
                   f_khz, 2.0f * amp_sum / count, 2.0f * amp_min, 2.0f * amp_max,
                   f_min / 1000.0f, f_max / 1000.0f);
            dphi_sum = amp_sum = 0.0f;
            amp_min = 1e9f; amp_max = 0.0f;
            f_min = 1e9f; f_max = -1e9f;
            count = blocks = 0;
        }
    }
}
```

Put `pico_sdk_import.cmake` (copy it from `external/` of the SDK) and `CMakeLists.txt` in the same folder.

```cmake
cmake_minimum_required(VERSION 3.13)
set(PICO_BOARD pico2 CACHE STRING "Board type")
include(pico_sdk_import.cmake)
project(iqread C CXX ASM)
pico_sdk_init()
add_executable(iqread iqread.c)
target_link_libraries(iqread pico_stdlib hardware_adc hardware_dma)
pico_enable_stdio_usb(iqread 1)
pico_add_extra_outputs(iqread)
```

```sh
# bash on WSL2
cmake -B build -DPICO_BOARD=pico2
cmake --build build
```

Copy `build/iqread.uf2` to the drive of the Pico 2 connected by USB while holding the BOOTSEL button (as in 9-16).

- `adc_set_round_robin(0x03)` reads ADC0 → ADC1 → ADC0 … alternately, and `adc_set_clkdiv(0)` selects the fastest rate (500 kS/s).
  The FIFO values are ordered starting from ADC0, so the even-numbered ones are I and the odd-numbered ones Q
- The two DMA channels (`dma_ch[0]`, `dma_ch[1]`) each start the other when they finish (`chain_to`). Blocks of 2000 values arrive every 4 ms without gaps
- The DC (the VREF reading, about 2048) is tracked with a 0.1 s time constant and subtracted. Because of this, **a signal near 0 Hz (W2 = 498.000 kHz) disappears** (table below)
- The differences of `atan2f(-q, i)` are joined (adding or subtracting 2π past ±π) and summed; the sum over 0.5 s ÷ 2π ÷ 0.5 s is the frequency.
  At 25 kS/s, up to ±12.5 kHz the point does not turn more than half a circle between samples, so the direction is never mistaken
- The magnitude √(I² + Q²) is the radius of the circle = the peak of I. It is doubled and printed as Vpp. It is converted to a voltage with the ADC step (3.3 V ÷ 4096) and divided by the gain of 2 to get back to **the voltage at the Tayloe output (A0 − A3)**

The C/C++ program was confirmed to build as far as the `.uf2` with `PICO_BOARD=pico2` in this environment. **It has not yet been tested on hardware.**

**MicroPython**. From MicroPython, ADC DMA and 500 kS/s alternate reading are not easy to use. So 2000 pairs are collected in a loop that
**calls `read_u16()` for I and then Q back to back**, and the calculation is done after collecting (not while reading).
The time taken per pair is measured on the spot with `ticks_us()` and used in the frequency calculation.

```python
from machine import ADC, Pin
import array, math, time

adc_i = ADC(Pin(26))           # ADC0 = I
adc_q = ADC(Pin(27))           # ADC1 = Q
N = 2000                       # number of pairs collected at once
GAIN = 2.0                     # gain of the differential amplifier
V_PER = 3.3 / 65535            # read_u16() is 0 to 65535

bi = array.array('H', bytes(2 * N))
bq = array.array('H', bytes(2 * N))

def capture():
    ri = adc_i.read_u16
    rq = adc_q.read_u16
    t0 = time.ticks_us()
    for n in range(N):
        bi[n] = ri()
        bq[n] = rq()           # 10 to 20 µs after I (rough guide)
    return time.ticks_diff(time.ticks_us(), t0) / N   # time per pair (µs)

while True:
    dt_us = capture()
    mi = sum(bi) / N           # subtract the DC (the VREF reading) as the block average
    mq = sum(bq) / N
    prev = 0.0
    total = 0.0
    amp = 0.0
    for n in range(N):
        i = (bi[n] - mi) * V_PER / GAIN
        q = (bq[n] - mq) * V_PER / GAIN
        phi = math.atan2(-q, i)        # increases when the RF is above the LO
        if n:
            d = phi - prev
            if d > math.pi:
                d -= 2 * math.pi
            elif d < -math.pi:
                d += 2 * math.pi
            total += d
        prev = phi
        amp += math.sqrt(i * i + q * q)
    f = total / (2 * math.pi) / ((N - 1) * dt_us * 1e-6)
    print('%+.3f kHz  %.2f Vpp  (%.1f us/pair)' % (f / 1000, 2 * amp / N, dt_us))
```

- **The gap (skew) between reading I and Q is long.** One `read_u16()` takes a few to a dozen or so µs, so
  Q is read **about 10 to 20 µs** after I (rough guide, not measured in this environment). At 1 kHz that is an error of **3.6 to 7.2°**,
  5 to 10 times the 2 µs (0.72°) of C/C++
- If the skew is constant, the slope of the phase (the frequency) does not change. But I and Q are no longer 90° apart, so the circle becomes a slightly tilted ellipse,
  and the magnitude A swings by a few percent at 2 kHz (the average is still correct). To look closely at an AM envelope, use C/C++
- One pair takes a few tens of µs, so capture runs at tens of thousands of pairs per second. It reads only while collecting and not while computing, so it is not suited to demodulating continuous audio.
  Think of the MicroPython version as a simple one "for looking at the numbers"

The MicroPython program has not been run (not verified).

## Instrument screen

Calculated values (a time-domain solution of the switch and RC). W2 = 499 kHz, 0.5 Vpp, with R<sub>on</sub> taken as 100 Ω.
I and Q at the Tayloe output are 0.417 V<sub>p</sub> (1 kHz), doubled by the differential amplifier to **1.65 V ± 0.834 V (1.67 Vpp)** at the ADC input.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/scope/06-iq-pico2-adc-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 5 ADC input (W2 499 kHz) — Q (CH2) leads I by 250 µs
time: 200us/div
trigger: ch1 rising 1.65V
ch1: {wave: sine 1kHz 0.834V offset 1.65V, range: 250mV/div, position: -6.6div}
ch2: {wave: sine 1kHz 0.834V offset 1.65V phase 90deg, range: 250mV/div, position: -6.6div}
cursors: [-250us, 0]
measure: [vpp, avg, freq, phase]
```

</details>

- CH1 (GP26 = I) and CH2 (GP27 = Q) are the same 1 kHz, 1.67 Vpp, average 1.65 V. They sit in the middle of the 0–3.3 V ADC range
- CH2 passes the same point 250 µs (90°) **earlier** than CH1. This is the sign that "the RF is above the LO", and the program prints +1.000 kHz.
  With W2 at 497 kHz, CH2 **lags** by 250 µs and −1.000 kHz is printed

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/scope/06-iq-pico2-adc-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 6 XY (X is I, Y is Q) — 0.834 V circle, 1000 turns/s
view: xy
ch1: {wave: sine 1kHz 0.834V offset 1.65V, range: 250mV/div, position: -6.6div}
ch2: {wave: sine 1kHz 0.834V offset 1.65V phase 90deg, range: 250mV/div, position: -6.6div}
xy: ch1 ch2
```

</details>

- A circle centered on (1.65 V, 1.65 V). The program subtracts this center (VREF) and computes the direction φ and the radius A of the point
- The direction of rotation cannot be seen on a still screen (check which leads on the time screen of Fig. 5). If the circle is squashed, the gain or phase of I and Q do not match

## Values to check

Calculated values (a time-domain solution of the switch and RC, with R<sub>on</sub> 100 Ω and the load of the 100 kΩ / 200 kΩ differential amplifier included).
"Output" is the value the C/C++ program prints to the USB serial port; the magnitude is the Vpp at the Tayloe output (A0 − A3).

| What to check | Expected value |
| --- | --- |
| ADC input (CH1, CH2, W2 499 kHz) | 1 kHz, 1.67 Vpp (0.82–2.48 V), average 1.65 V (Fig. 5) |
| Which leads, CH2 or CH1 (W2 499 kHz) | CH2 (Q) leads by 250 µs (+90°). At 497 kHz it lags by 250 µs |
| Output (W2 499 kHz) | `+1.000 kHz  0.83 Vpp` |
| Output (W2 497 kHz) | `-1.000 kHz  0.83 Vpp` (only the sign changes) |
| Output (W2 500 kHz, 502 kHz) | `+2.000 kHz  0.76 Vpp`, `+4.000 kHz  0.59 Vpp` (falls with the Tayloe low-pass corner of about 3.6 kHz) |
| Output (W2 498.000 kHz) | the magnitude approaches 0 and the frequency is undefined. I and Q become DC, and the program subtracts them along with VREF |
| Time difference between reading I and Q (C/C++) | 2 µs (0.72° at 1 kHz) |
| Time difference between reading I and Q (MicroPython) | 10 to 20 µs (rough guide, not measured. 3.6 to 7.2° at 1 kHz) |
| AM: WaveForms AM (100 Hz, 50 %) on W2 at 499 kHz | `+1.000 kHz`, magnitude 0.42 to 1.25 Vpp (0.83 Vpp × (1 ± 0.5)). The swing of the magnitude is the 100 Hz tone (envelope) |
| FM: WaveForms FM (100 Hz, deviation ±1 kHz) on W2 at 500 kHz | `+2.000 kHz`, frequency every 1 ms +1.00 to +3.00 kHz. The swing of the frequency (dφ/dt) is the 100 Hz tone. The magnitude swings a little, 0.68 to 0.83 Vpp, but does not affect the frequency |
| Swap I and Q (or swap the S0 and S1 wires) | the sign of the output reverses (−1.000 kHz at 499 kHz) |

- AM rides on the magnitude √(I² + Q²), and FM on the slope of the phase dφ/dt. **From the same I and Q, both AM and FM can be demodulated just by changing the equation**.
  The AM of 9-7 took out the envelope from one signal, but here the magnitude comes out correctly even when the center frequency is off by 1 kHz
- The slope detection of 9-13 turned FM into AM on the slope of a resonant circuit before detecting it. Here the frequency itself (dφ/dt) is computed, so there is no slope distortion
- The FM example is centered at +2 kHz so that a ±1 kHz swing does not cross 0 Hz (where the DC is subtracted)
- The output numbers are ideal. In a real circuit the magnitude moves by a few percent with ADC noise (a few steps) and resistor and capacitor mismatch (rough guide).
  The frequency is set by the difference between W1 and W2, and the error of the Pico 2's crystal (tens of ppm) affects it by 0.1 Hz or less relative to 1 kHz

## Verification with LTspice

The deck is `sim/06-iq-pico2-adc.cir` (transient analysis; the Tayloe detector and the differential amplifier for I). **The 74HC4052 is a voltage-controlled switch model (on-resistance 100 Ω), an assumption, not a measurement**. The MCP6002 is taken as an ideal op-amp.
3.3 V, W2 is 0.25 V<sub>p</sub> on 1.65 V, R1 is 1 kΩ and C1–C4 are 10 nF. Δf at four points: 497, 499, 500 and 502 kHz.

<details><summary>Results table</summary>

| What to check | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Amplitude of I (1 kHz, no amplifier) | 0.434 V (no load) | 0.432 V | Agrees (0.5 % difference) |
| Amplitude of I (100 kΩ / 200 kΩ load) | 0.417 V (−0.35 dB) | 0.415 V (ratio to no amplifier −0.35 dB) | Agrees |
| Amplitude of I (10 kΩ / 20 kΩ load) | 0.307 V (−3.0 dB) | 0.305 V (ratio −3.0 dB) | Agrees |
| ADC input (499 kHz) | 1.65 V ± 0.834 V (1.67 Vpp) | 1.65 V ± 0.829 V (1.66 Vpp) | Agrees |
| Which leads, Q or I | at 499 kHz Q leads by 90°, at 497 kHz it lags by 90° | +90.0°, −90.0° (no amplifier) | Agrees |
| Output magnitude at 499 / 500 / 502 kHz | 0.83 / 0.76 / 0.59 Vpp | 0.83 / 0.76 / 0.59 Vpp | Agrees |
| Low-pass corner | about 3.6 kHz (1 / (2π · 4 · 1100 Ω · 10 nF)) | 0.392 V at 500 kHz (0.907 times the 1 kHz value), 0.300 V at 502 kHz | Agrees |

</details>

- The LTspice absolute values are 0.5 % lower than the text because of differences in the switch model and the switching gap. The ratios (−0.35 dB, −3.0 dB) and which leads are the same as the text, so the numbers were not changed
- The amplifier load was applied to I only (Q has no load). In this model the load on I makes the phase relative to Q look about 0.6° off (4.6° with 10 kΩ / 20 kΩ). In the real circuit Q has the same amplifier, so this difference does not appear
- **Out of scope**: the ADC reading (12 bit, 2 µs gap), the sign of atan2, the behavior of the program and the MicroPython time difference depend on software and measurement and cannot be checked by circuit calculation. That 1 LSB of the ADC = 3.3 V ÷ 4096 = 0.8 mV and that 2 µs is 0.72° at 1 kHz were checked by arithmetic

## Verification with the program

The program from the text was run on a PC, and the same quantities as in the text's table were compared (`npm run pico:test`, `npm run pico`). **It has not yet been tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| DMA setup | 2 channels, 2000 samples per block, 16 bit, chained to each other | C: mock of the Pico SDK |
| Phase advance calculation | given I and Q +1.000 kHz above the LO (0.5 V, gain 2), it prints `+1.000 kHz  1.00 Vpp` | C: mock of the Pico SDK; MicroPython: stub of `machine` |

Not checked: the actual ADC sample interval (in C, set by the DMA; in MicroPython, assumed to be 10 µs per read), noise, the quadrature accuracy of I and Q

## Sources

Original work. The idea of treating I/Q as a complex number and getting the phase with atan2 and the magnitude with √(I² + Q²) follows the general equations of quadrature detection.
The switch-and-capacitor quadrature detector is the form D. Tayloe published around 2001 (the Tayloe detector), and the circuit is 14-5 moved to 3.3 V.
The pinout and supply voltage of the 74HC4052 come from the [TI CD74HC4052 datasheet](https://www.ti.com/lit/ds/symlink/cd74hc4052.pdf),
the 74HC74 from the [TI SN74HC74 datasheet](https://www.ti.com/lit/ds/symlink/sn74hc74.pdf),
the supply voltage (1.8–6 V), rail-to-rail operation, GBW (1 MHz) and input current of the MCP6002 from the [Microchip MCP6002 product page and datasheet](https://www.microchip.com/en-us/product/MCP6002),
the RP2350 ADC (12 bit, 96 cycles at 48 MHz = 500 kS/s, round robin, FIFO and DMA) from the
[RP2350 datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf),
the Pico 2 pins (GP26 = ADC0, GP27 = ADC1, 3V3 OUT) from the [Pico 2 datasheet](https://datasheets.raspberrypi.com/pico/pico-2-datasheet.pdf),
the Pico SDK functions from the [Raspberry Pi Pico SDK documentation (hardware_adc, hardware_dma)](https://www.raspberrypi.com/documentation/pico-sdk/hardware.html),
and MicroPython `ADC.read_u16()` from the [MicroPython quick reference for the RP2](https://docs.micropython.org/en/latest/rp2/quickref.html).
The I/Q amplitudes and the low-pass corner are calculated values from a time-domain solution of the four switches (R<sub>on</sub> 100 Ω), 1 kΩ, 10 nF and the input resistors of the differential amplifiers.
