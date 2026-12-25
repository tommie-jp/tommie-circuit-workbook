---
book: circuits
chapter: 14
id: 14-7
title: I/Q MW Radio — Listening to NHK with a Bar Antenna, a 74HC4052 and a Pico 2
tier: 300
source: 自作
board: BB
era: 今
ja: 16aba070109a6fa49d7fceae71ceafb0213a21fe
---

# 14-7 I/Q MW Radio — Listening to NHK with a Bar Antenna, a 74HC4052 and a Pico 2

The finish of the I/Q exercises of Chapter 14. It joins the Tayloe detector of 14-5 and the Pico 2 calculation of 14-6, adds a bar antenna and
**listens to medium wave (MW) broadcasts (531–1602 kHz, every 9 kHz)**. Among the I/Q exercises, this is the only one that receives real radio waves.

The signal path is as follows.

- **Bar antenna + polyvaricon** (T1 of 9-10 and the polyvaricon of 9-2 to 9-5) tune to the neighborhood of the station, and the link winding takes the signal out
- **Tayloe detector with a 74HC4052** (the same form as 14-5) brings I and Q down to the audio band in one step
- **MCP6002 amplifiers** (10 times × 10 times for each of I and Q) bring them up to a size the ADC of the Pico 2 can read
- **Pico 2** makes the LO (PIO), reads I and Q (ADC), demodulates AM by calculation and turns it into sound with PWM
- **LM386** (5 V) drives the speaker

**The Pico 2 PIO outputs the LO directly on two pins.**

The order of the 4 phases of the Tayloe detector and the pairing of I and Q are the same as in 14-5. **Stepping (S1, S0) through 00 → 01 → 11 → 10 (Gray order) opens the outputs in the order A0 → A1 → A3 → A2**,
and **I = A0 − A3, Q = A1 − A2**.

14-5 divided a 4-times clock by 4 with a 74HC74 to make S0 and S1. Doing that at the top of the MW band, 1602 kHz,
would need a clock of 1602 × 4 = **6.4 MHz**, beyond the 3 MHz of a breadboard.
So in this exercise **the PIO of the Pico 2 (a small program-driven I/O circuit) outputs S0 (GP2) and S1 (GP3) directly at the LO frequency**.
The program is just the 4 instructions `set pins, 0` → `set pins, 1` → `set pins, 3` → `set pins, 2` repeated, one instruction per state. No 74HC74 is needed.

One PIO instruction advances in the time of the sys clock (the clock of the CPU and peripherals) divided by an integer M. Four instructions make one period, so

f<sub>LO</sub> = f<sub>sys</sub> ÷ (4 × M)

The PIO divider also has a fractional part, but **the fractional part is not used**. Dividing by a fraction makes the instruction length wobble by one clock from period to period (jitter);
the wobble makes images (spurs) on both sides of the LO, and if another station lands on an image, it interferes.

**Bringing the LO close to the station.** With sys fixed at 150 MHz and divided only by an integer M, the LO can be off from the station by nearly 30 kHz.
So the sys clock (PLL) is picked again for each station, choosing **the LO closest to the station among those at least 1 kHz away from it**.
For the 594 kHz station, sys is 142.800 MHz and M = 60, giving an LO of 595.000 kHz (Δf (delta) = station − LO = −1.000 kHz); the figures and numbers of this exercise are written for this station.
The program removes the remaining Δf by calculation. How the LO is chosen, the table of 120 stations and the reason for keeping 1 kHz or more away are split out into 14-8.

**The direction in which I and Q rotate.** With the arrangement of this exercise (the 4 phases and the I/Q pairing above), when the station is above the LO (Δf > 0),
**Q leads I by 90°**, and I + jQ = e<sup>−j2πΔf (pi) t</sup> rotates clockwise. So rotating back means multiplying by e<sup>**+**j2πΔf t</sup>.
When the frequency is taken from atan2(Q, I), the sign is reversed (to read it in the same direction as the equation of 14-6, add a −).
**Swapping I and Q, or swapping S0 and S1, reverses this direction**. The second stage of Fig. 2 inverts both I and Q,
but that only rotates by 180° and does not change the direction. √(I² + Q²) is the same in either direction.

**The front tuning (polyvaricon) and station selection (calculation) have different roles.**

The tuning of the bar antenna (polyvaricon) is a front tuning that **does not select a station but only passes the neighborhood**. Stations are selected by I/Q and calculation;
the difference in roles, and the experiment that looks at how the adjacent station (9 kHz away) drops in the I spectrum, are split out into 14-10.

- Adjust the polyvaricon by ear. After changing the station on the Pico 2, turn it to where the sound is loudest
- 9-10 moved the local oscillator and the tuning together with a 2-gang variable capacitor. This exercise makes the LO numerically, so neither a 2-gang capacitor nor tracking is needed

The core experiment of the exercise (comparing `i`, listening with I alone, with `e`, listening with √(I² + Q²)) and the Pico 2 programs (C/C++ and MicroPython) are split out into 14-8.

**Receive only — no transmitting license is needed.**

This exercise does not emit radio waves (the opposite of the caution in 9-16). The LO is a 3.3 V square wave from the PIO, and between it and the antenna there are the 74HC4052 and
100 Ω (ohms). A little LO leakage appears on the link winding, but a bar antenna is poor at transmitting, so the amount radiated is very small (rough guide; not measured).
The test signals from W1 and W2 of the AD3 are also only fed into the tank and are not radiated from the antenna.

## Schematic

The schematic is split into 3 sheets. Terminals with the same name (AN, A0 to A3, VREF, S0, S1, I, Q) are connected.
Fig. 1 and Fig. 2 run on 3.3 V (3V3 OUT of the Pico 2); only the LM386 of Fig. 3 runs on 5 V (VBUS of the Pico 2 = the 5 V of USB).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/circuit/07-iq-mw-radio-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Bar antenna and Tayloe detector (74HC4052, 3.3V)
parts:
  W1: sine 1,3 1,5 l=$\mathrm{W1}$
  GW1: ground 1,5
  Cw1: capacitor 1,3 3,3 10p
  W2: sine 1,9 1,11 l=$\mathrm{W2}$
  GW2: ground 1,11
  Cw2: capacitor 1,9 3,9 10p
  VC1: capacitor-var 5,7.1 5,9 260p l=$\mathrm{VC}_1$
  GVC: ground 5,9
  T1: transformer 8,8
  R1: resistor 10,7.1 13,7.1 100
  AN: port 13,7.1
  VCC: vcc 12,10 3.3V
  R2: resistor 12,10 12,12 10k
  R3: resistor 12,12 12,14 10k
  GR3: ground 12,14
  C1: capacitor 15,12 15,14 1u
  GC1: ground 15,14
  VREF: port 17,12
  U1: ic 26,10 74HC4052
  VCC: vcc 26,6 3.3V
  GU1: ground 25,13
  GBN: ground 29.5,12
  A0: port 22,8.5
  A1: port 22,9
  A2: port 22,9.5
  A3: port 22,10
  AN: port 30,10
  S1: port 30,14
  S0: port 30,15
  A0: port 21,17
  CA0: capacitor 21,17 21,19 22n
  GA0: ground 21,19
  A1: port 24,17
  CA1: capacitor 24,17 24,19 22n
  GA1: ground 24,19
  A2: port 27,17
  CA2: capacitor 27,17 27,19 22n
  GA2: ground 27,19
  A3: port 30,17
  CA3: capacitor 30,17 30,19 22n
  GA3: ground 30,19
  VCC: vcc 33,17 3.3V
  C3: capacitor 33,17 33,19 100n
  GC3: ground 33,19
wires:
  - 3,3 -- 3,7.1
  - 3,9 -- 3,7.1
  - 3,7.1 -- 5,7.1
  - T1.A1 -| 5,7.1
  - T1.A2 -| 5,9
  - T1.B1 -| 10,7.1
  - T1.B2 -| 10,12
  - 10,12 -- 12,12
  - 12,12 -- 15,12
  - 15,12 -- 17,12
  - U1.VCC |- 26,6
  - 22,8.5 -| U1.A0
  - 22,9 -| U1.A1
  - 22,9.5 -| U1.A2
  - 22,10 -| U1.A3
  - U1.AN -| 30,10
  - U1.BN -| 29.5,12
  - 25,13 |- U1.GND
  - U1.VEE |- 25.5,13
  - U1.E |- 26,13
  - 25,13 -- 26,13
  - U1.S1 |- 30,14
  - U1.S0 |- 30,15
notes:
  - text 8,6 small center: Bar antenna
  - text 25.5,20.7 small center: 22nF on A0 to A3 (plugged in at the Fig. 5 board input)
  - text 33,20 small center: Near U1
style:
  pitch: 1
```

</details>

- **T1 (bar antenna)** is the same MW type as T1 of 9-10 (main winding about 330 µH (microhenries) + coupling winding (link winding)).
  The main winding and VC1 (polyvaricon, 20–260 pF) tune over 531–1602 kHz. At 531 kHz, VC1 + stray capacitance ≈ 272 pF (calculated value)
- **W1 and W2 (AD3)** are the test signals. They are fed into the tank through 10 pF (Cw1, Cw2). When listening to broadcasts, remove them together with Cw1 and Cw2
- From the top of the **link winding** (B1), through **R1 (100 Ω)**, to the common terminal **AN (PIN 13)** of the 74HC4052.
  The bottom (B2) connects to **VREF (1.65 V)**. The link winding passes DC, so AN and the 4 capacitors are biased to 1.65 V (half of 3.3 V).
  VREF halves 3.3 V with R2 and R3 (10 kΩ each) and is made an AC ground by C1 (1 µF). At 600 kHz, C1 is 0.27 Ω
- **U1 (74HC4052)** runs on 3.3 V. On 5 V its H threshold would be 3.5 V, and the 3.3 V of the Pico 2 would not switch it.
  E (PIN 6, active low), VEE (PIN 7) and GND (PIN 8) go to GND. **The B side is not used** (as in 14-5, BN (PIN 3) goes to GND and B0 to B3 are left open)
- The box of U1 is drawn as in 14-5; the common AN is on the right, so the RF from R1 enters the box from the right
- **CA0 to CA3 (22 nF)** are the hold capacitors of A0 to A3. Each is charged for 1/4 of the LO period through R1 and the switch of the 74HC4052 (on-resistance about 100 Ω).
  The low-pass corner is 1/(2π · 4(R1 + R<sub>on</sub>) · C) = 1/(2π × 800 Ω × 22 nF) ≈ **9.0 kHz** (calculated value).
  It passes 7.4 kHz, the sum of the one-sided AM bandwidth of 4.5 kHz and the remaining offset Δf (up to 2.9 kHz)
- Fig. 1 draws them next to U1, but in the wiring diagram they are plugged in at the input of the Fig. 5 board (the reason is in "Wiring diagram")
- **C3 (100 nF)** is a bypass capacitor plugged in near PIN 16 and PIN 8 of U1

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/circuit/07-iq-mw-radio-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 I and Q gain (MCP6002, diff. x10, inverting x10)
parts:
  A3: port 1,4
  R10: resistor 2,4 5,4 100k
  A0: port 1,6.42
  R11: resistor 2,6.42 5,6.42 100k
  R12: resistor 8,6.42 8,8 1M
  R13: resistor 9,2 14,2 1M
  U2B: opamp 12,6 +down MCP6002
  C10: capacitor 15,6 17,6 1u
  R14: resistor 17,6 19,6 10k
  R15: resistor 19,3 24,3 100k
  U2A: opamp 22,6.42 +down MCP6002
  VREF: port 6,8
  I: port 27,6.42
  A2: port 1,13
  R20: resistor 2,13 5,13 100k
  A1: port 1,15.42
  R21: resistor 2,15.42 5,15.42 100k
  R22: resistor 8,15.42 8,17 1M
  R23: resistor 9,11 14,11 1M
  U3B: opamp 12,15 +down MCP6002
  C20: capacitor 15,15 17,15 1u
  R24: resistor 17,15 19,15 10k
  R25: resistor 19,12 24,12 100k
  U3A: opamp 22,15.42 +down MCP6002
  VREF: port 6,17
  Q: port 27,15.42
  VCC: vcc 30,3 3.3V
  C4: capacitor 30,3 30,5 100n
  GC4: ground 30,5
  VCC: vcc 33,3 3.3V
  C5: capacitor 33,3 33,5 100n
  GC5: ground 33,5
wires:
  - 1,4 -- 2,4
  - 1,6.42 -- 2,6.42
  - 1,13 -- 2,13
  - 1,15.42 -- 2,15.42
  - 5,4 -- 9,4
  - 9,4 -- 9,5.58
  - U2B.- |- 9,5.58
  - 9,4 -- 9,2
  - 14,2 -- 14,6
  - U2B.out -| 14,6
  - 14,6 -- 15,6
  - 5,6.42 -- 8,6.42
  - U2B.+ |- 8,6.42
  - 6,8 -- 8,8
  - 8,8 -- 20,8
  - U2A.+ -| 20,8
  - U2A.- |- 19,6
  - 19,6 -- 19,3
  - 24,3 -- 24,6.42
  - U2A.out -| 24,6.42
  - 24,6.42 -- 27,6.42
  - 5,13 -- 9,13
  - 9,13 -- 9,14.58
  - U3B.- |- 9,14.58
  - 9,13 -- 9,11
  - 14,11 -- 14,15
  - U3B.out -| 14,15
  - 14,15 -- 15,15
  - 5,15.42 -- 8,15.42
  - U3B.+ |- 8,15.42
  - 6,17 -- 8,17
  - 8,17 -- 20,17
  - U3A.+ -| 20,17
  - U3A.- |- 19,15
  - 19,15 -- 19,12
  - 24,12 -- 24,15.42
  - U3A.out -| 24,15.42
  - 24,15.42 -- 27,15.42
notes:
  - text 10.5,5.3 small center: "6"
  - text 10.5,6.7 small center: "5"
  - text 13.5,5.7 small center: "7"
  - text 20.5,5.7 small center: "2"
  - text 20.5,7.1 small center: "3"
  - text 23.6,6.1 small center: "1"
  - text 10.5,14.3 small center: "6"
  - text 10.5,15.7 small center: "5"
  - text 13.5,14.7 small center: "7"
  - text 20.5,14.7 small center: "2"
  - text 20.5,16.1 small center: "3"
  - text 23.6,15.1 small center: "1"
  - text 31.5,7.7 small center: Near PIN 8 and PIN 4 of U2, U3
style:
  pitch: 1
spice:
  U2B: vp=3.3 vn=0
  U2A: vp=3.3 vn=0
  U3B: vp=3.3 vn=0
  U3A: vp=3.3 vn=0
```

</details>

- I goes through U2 and Q through U3 (both MCP6002, rail-to-rail, 2 amplifiers per package). On 3.3 V they swing 0–3.3 V, so they use the full range of the Pico 2 ADC.
  The LM358 is not used because its output rises only to 1.5 V below the supply, nor the TL072, which needs ± supplies
- **The first stage is a differential amplifier (×10)**: I = 10 × (A0 − A3) + VREF. R10 and R11 are 100 kΩ, R12 and R13 are 1 MΩ.
  The input resistors are a large 100 kΩ so as not to load the 22 nF hold (125 times the 800 Ω resistance on the Tayloe side)
- **The second stage is an inverting amplifier (×−10)**: C10 (1 µF) and R14 (10 kΩ) block the DC before amplifying (corner 16 Hz).
  If the first-stage offset multiplied by 10 were multiplied by 10 again in the second stage, the output could shift by as much as 0.45 V, so it is blocked in between
- The two stages give **×100 (40 dB)**. The GBW of the MCP6002 is about 1 MHz, so a ×10 stage has a bandwidth of about 90 kHz, plenty for 7.4 kHz
- Together with the Tayloe detector, the gain from the link winding to the ADC is **×175** (1.75 × 100, +45 dB). 1 mV<sub>p</sub> on the link winding brings 175 mV to the ADC
- **The output of the bar antenna has not been measured**. It is estimated at a few hundred µV to a few mV for a nearby station (rough guide). If that is not enough, add one RF amplifier stage from 9-9
  between the link winding and R1. If it is so strong that the ADC clips (I or Q stuck at 0 V or 3.3 V), lower R15 and R25 to 22 kΩ
- The small numbers in the figure are the pin numbers of the MCP6002. The first stage is amplifier B (PIN 5, 6, 7), the second stage is amplifier A (PIN 1, 2, 3).
  Power is PIN 8 (+3.3 V) and PIN 4 (GND); plug C4 and C5 (100 nF) in near them

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/circuit/07-iq-mw-radio-3.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 3 Pico 2 (LO output, ADC, PWM) and LM386 audio
parts:
  U1: pico2 14,11 mirror
  Q: port 9,10.28
  I: port 9,10.76
  VCC: vcc 9,4 3.3V
  V5: vcc 11,4 5V
  GU1: ground 11,16
  S0: port 18,7.88
  S1: port 18,8.36
  X1:
    type: device
    model: EC11
    at: 22,13.18
    label: EC11
    pins: [A, B, C]
  GX1: ground 20.5,14
  R30: resistor 17,15.56 19,15.56 10k
  C30: capacitor 20,15.56 20,17 2.2n
  GC30: ground 20,17
  R31: resistor 22,15.56 24,15.56 10k
  C31: capacitor 26,15.56 26,17 2.2n
  GC31: ground 26,17
  C32: capacitor 27,15.56 29,15.56 1u
  VR1: potentiometer 30,15.56 30,17 l=$\mathrm{VR}_1$
  GVR: ground 30,17
  U4: ic 37,16 LM386
  GU4: ground 37,19
  GIN: ground 32.5,17
  V5: vcc 36.5,13 5V
  C33: ecap 41,16 43,16 220u
  SP1: speaker 45,16 45,18 l=$\mathrm{SP}$
  GSP: ground 45,18
  R32: resistor 40,16 40,18 10
  C34: capacitor 40,18 40,20 47n
  GC34: ground 40,20
  V5: vcc 46,10 5V
  C35: ecap 46,10 46,12 100u
  GC35: ground 46,12
wires:
  - U1.GP27 |- 9,10.28
  - U1.GP26 |- 9,10.76
  - U1.3V3 |- 9,8.36
  - 9,8.36 -- 9,4
  - U1.VBUS |- 11,6.44
  - 11,6.44 -- 11,4
  - U1.GND23 |- 11,14.6
  - 11,14.6 -- 11,16
  - U1.GP2 |- 18,7.88
  - U1.GP3 |- 18,8.36
  - U1.GP10 |- 20,12.68
  - X1.A |- 20,12.68
  - U1.GP11 |- 20,13.16
  - X1.B |- 20,13.16
  - X1.C -| 20.5,14
  - U1.GP15 |- 17,15.56
  - 19,15.56 -- 22,15.56
  - 24,15.56 -- 27,15.56
  - 29,15.56 -- 30,15.56
  - VR1.w -| 31.5,18
  - 31.5,18 -- 33.5,18
  - 33.5,18 |- U4.-INPUT
  - 32.5,17 |- U4.+INPUT
  - 37,19 |- U4.GND
  - 36.5,13 |- U4.VS
  - U4.VOUT -| 40,16
  - 40,16 -- 41,16
  - 43,16 -- 45,16
notes:
  - text 29.5,17 small right: 10 kΩ
  - text 46,13 small center: Near U4
style:
  pitch: 1
```

</details>

- **U1 (Pico 2)** is powered from the USB of the PC. **3V3 (PIN 36)** supplies the 3.3 V of Fig. 1 and Fig. 2, and **VBUS (PIN 40)** the 5 V of the LM386
- **GP2 (PIN 4) = S0, GP3 (PIN 5) = S1**. The PIO outputs the 4 states of the LO
- **GP26 (PIN 31) = ADC0 = I, GP27 (PIN 32) = ADC1 = Q**. The ADC reads 0–3.3 V with 12 bits (1 LSB = 0.8 mV)
- **GP15 (PIN 20) = PWM**. Audio comes out as 100 kHz PWM, and R30, C30, R31 and C31 (two stages of 10 kΩ and 2.2 nF, each with a corner at 7.2 kHz) drop the carrier.
  At 100 kHz one stage gives about 1/14 and two stages about 1/190 (calculated values)
- C32 (1 µF) blocks the DC, and the signal goes through VR1 (10 kΩ, volume) to -INPUT (PIN 2) of **U4 (LM386)**. +INPUT (PIN 3) goes to GND.
  Feeding -INPUT only inverts the polarity of the output; the sound is the same.
  The LM386 is used at ×20 with PIN 1 and 8 open. The output (PIN 5) goes through C33 (220 µF) to the speaker (8 Ω).
  R32 (10 Ω) and C34 (47 nF) suppress oscillation (the standard circuit of the datasheet). C35 (100 µF) is a bypass capacitor near PIN 6 (+5 V)
- **X1 (rotary encoder EC11)** has A to GP10, B to GP11 and C to GND. It uses the built-in pull-ups of the Pico 2. One click moves 9 kHz (read the same way as in 11-8)
- The LM386 works from 4 V, so it gets 5 V. USB 5 V can supply up to 500 mA, enough for the LM386 at about 100 mA maximum and the Pico 2 at a few tens of mA

## Wiring diagram

The circuit is split over 3 breadboards. Fig. 4 corresponds to Fig. 1, Fig. 5 to Fig. 2 and Fig. 6 to Fig. 3. Between breadboards,
connect pins of the same name with wires, such as those of the box "To Fig. 5 board". Red is + (3.3 V in Fig. 4 and Fig. 5, 5 V on the top rail of Fig. 6), black is GND,
white is VREF, green and blue are A0 to A3, yellow and purple are I and Q, and orange is for connections within a breadboard.

**Why a breadboard is acceptable.** The highest frequencies present are the MW from the antenna and S0 and S1 from the PIO (both 1.6 MHz or below), within the 3 MHz set by this book.
The current is about 150 mA for the Pico 2 and the LM386 (rough guide), within the 500 mA of the breadboard.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/breadboard/07-iq-mw-radio-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 4 Bar antenna and Tayloe detector (U1 is 74HC4052)
board: full
parts:
  NEXT:
    type: device
    at: top
    label: To Fig. 5
    pins: [VREF, A2, A1, A0, A3]
  PICO:
    type: device
    at: top
    label: From Fig. 6
    pins: [S0, S1, 3V3, GND]
  AD:
    type: device
    at: bottom
    label: AD3
    pins: [W1, GND, W2]
  VC1:
    type: device
    at: bottom
    label: Polyvaricon
    pins: [A, E]
  T1:
    type: device
    at: bottom
    label: Bar antenna
    pins: [A1, A2, B2, B1]
  Cw1: capacitor/ceramic h2 h9 10p
  Cw2: capacitor/ceramic f6 f9 10p
  R2: resistor h17 h15 10k
  C1: capacitor/ceramic g17 g21 1u
  R3: resistor c17 c21 10k
  R1: resistor h23 h27 100
  U1: dip16 @ e30 74HC4052
  C3: capacitor/ceramic +t29 -t29 100n
wires:
  - AD.W1 -- j2 yellow
  - AD.GND -- -b4 black
  - AD.W2 -- j6 green
  - VC1.A -- j9 orange
  - VC1.E -- -b11 black
  - T1.A1 -- j13 orange
  - i13 -- i9 orange
  - T1.A2 -- -b14 black
  - T1.B2 -- j17 white
  - T1.B1 -- j23 orange
  - j15 -- +b15 red
  - j21 -- -b21 black
  - a21 -- -t21 black
  - f17 -- e17 white
  - f27 -- e27 orange
  - c27 -- c33 orange
  - a30 -- +t30 red
  - j32 -- -b32 black
  - j35 -- -b35 black
  - j36 -- -b36 black
  - j37 -- -b37 black
  - NEXT.VREF -- a17 white
  - NEXT.A2 -- b31 green
  - NEXT.A1 -- b32 green
  - NEXT.A0 -- b34 blue
  - NEXT.A3 -- b35 blue
  - PICO.S0 -- b36 purple
  - PICO.S1 -- b37 brown
  - PICO.3V3 -- +t45 red
  - PICO.GND -- -t46 black
  - +t63 -- +b63 red
  - -t62 -- -b62 black
```

</details>

- U1 (74HC4052) straddles the gap at columns 30–37 (notch on the left, PIN 1 at the lower left, f30). The lower row is PIN 1–8, the upper row PIN 16–9
- **The antenna side is the lower half**: W1 of the AD3 (yellow, j2) enters the tank at column 9 through Cw1 (h2 to h9), and W2 (green, j6) through Cw2 (f6 to f9).
  The orange wire i9 to i13 joins A of the polyvaricon (j9) and A1 of the bar antenna (j13). E of the polyvaricon, A2 of the bar antenna and GND of the AD3 go to the bottom − rail
- **VREF is column 17**: B2 of the bar antenna (white, j17), R2 (h17 to h15, column 15 to the bottom + rail) and C1 (g17 to g21, column 21 to the bottom − rail).
  The white wire e17 to f17 carries it across to the upper column 17, which joins R3 (c17 to c21, column 21 to the top − rail) and VREF to Fig. 5 (white, a17)
- **B1 of the bar antenna** (orange, j23) goes through R1 (h23 to h27), crosses up at f27 to e27, and reaches AN (PIN 13, column 33) by the orange wire c27 to c33
- **Upper row of U1**: VCC (PIN 16, column 30) goes from a30 to the top + rail. C3 is plugged in between the top + and − rails (column 29).
  A2, A1, A0, A3 (columns 31, 32, 34, 35) go to the Fig. 5 board (green, green, blue, blue), and S0, S1 (columns 36, 37) come from GP2 and GP3 of the Fig. 6 board (purple, brown)
- **Lower row of U1**: BN (column 32), E (column 35), VEE (column 36) and GND (column 37) each go from their column to the bottom − rail. Nothing is plugged into B0, B2, B3 or B1
- 3.3 V and GND come from the Pico 2 on the Fig. 6 board (columns 45 and 46 of the top rails). The top and bottom rails are joined at the right end

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/breadboard/07-iq-mw-radio-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 5 I and Q amplifiers (left U2 is I, right U3 is Q)
board: full
parts:
  IN:
    type: device
    at: top
    label: From Fig. 4
    pins: [3V3, GND, A3, VREF, A0, A2, A1]
  OUT:
    type: device
    at: bottom
    label: To Fig. 6
    pins: [I, Q]
  C4: capacitor/ceramic +t18 -t18 100n
  CA3: capacitor/ceramic d6 d3 22n
  CA0: capacitor/ceramic d29 d32 22n
  CA2: capacitor/ceramic d36 d33 22n
  CA1: capacitor/ceramic d59 d62 22n
  C5: capacitor/ceramic +t48 -t48 100n
  U2: dip8 @ e20 MCP6002
  R10: resistor c6 c22 100k
  R11: resistor c29 c23 100k
  R13: resistor a21 a22 1M
  R12: resistor a23 a27 1M
  C10: capacitor/ceramic e16 f16 1u
  R14: resistor g16 g21 10k
  R15: resistor i20 i21 100k cap=right
  U3: dip8 @ e50 MCP6002
  R20: resistor c36 c52 100k
  R21: resistor c59 c53 100k
  R23: resistor a51 a52 1M
  R22: resistor a53 a57 1M
  C20: capacitor/ceramic e46 f46 1u
  R24: resistor g46 g51 10k cap=left
  R25: resistor i50 i51 100k cap=right
wires:
  - IN.3V3 -- +t1 red
  - IN.GND -- -t2 black
  - IN.VREF -- b27 white
  - h27 -- h57 white
  - +t20 -- a20 red
  - IN.A3 -- a6 blue
  - IN.A0 -- a29 blue
  - d21 -- d16 orange
  - e27 -- f27 white
  - g22 -- g27 white
  - j23 -- -b23 black
  - OUT.I -- j20 yellow
  - +t50 -- a50 red
  - IN.A2 -- a36 green
  - IN.A1 -- a59 green
  - d51 -- d46 orange
  - e57 -- f57 white
  - g52 -- g57 white
  - j53 -- -b53 black
  - OUT.Q -- j50 purple
  - -t63 -- -b63 black
  - a3 -- -t3 black
  - a32 -- -t32 black
  - a33 -- -t33 black
  - a62 -- -t62 black
```

</details>

- U2 (I) straddles the gap at columns 20–23, U3 (Q) at columns 50–53 (the same layout shifted by 30 columns)
- **Input**: from A3 (blue, a6) and A0 (blue, a29) of the Fig. 4 board, through R10 (c6 to c22) and R11 (c29 to c23), to − (PIN 6, column 22) and + (PIN 5, column 23) of the first stage.
  **The 22 nF holds** CA3 (d6 to d3) and CA0 (d29 to d32) are plugged into the input columns, and the columns at their other ends (columns 3 and 32) go down to the top − rail.
  Q is the same, with A2 (green, a36) and A1 (green, a59), and CA2 (d36 to d33) and CA1 (d59 to d62)
- **Why the hold capacitors are on Fig. 5**: the outputs of U1 in Fig. 4 (columns 31, 32, 34, 35) are next to each other, and capacitors plugged in there would overlap the wires to Fig. 5.
  What flows in the wires A0 to A3 is the charging current of the 22 nF, and even if the wires are 10–20 cm longer, their inductance (100–200 nH, rough guide) is about 1 Ω at 1 MHz,
  small compared with R1 + R<sub>on</sub> (200 Ω). Make the 4 wires of I and Q the same length
- **First stage**: R13 (a21 to a22, 1 MΩ) is the feedback between the output (PIN 7, column 21) and −. R12 (a23 to a27, 1 MΩ) takes + to VREF (column 27).
  VREF arrives from Fig. 4 by a white wire at b27 and is also carried to the U3 side (column 57) by the white wire h27 to h57 below the gap (columns 27 and 57 each have their upper and lower halves joined by a white wire from e to f)
- **Second stage**: from the first-stage output (column 21), the orange wire d21 to d16 goes to column 16, and C10 (1 µF) straddles the gap at e16 to f16.
  R14 (g16 to g21) goes to − of the second stage (PIN 2, below column 21). R15 (i20 to i21) is the feedback with the output (PIN 1, below column 20).
  The non-inverting input (PIN 3, below column 22) goes to VREF by the white wire g22 to g27 (the white wire e27 to f27 joins the upper and lower column 27)
- Outputs I (j20, yellow) and Q (j50, purple) go to the Fig. 6 board. Power: PIN 8 (above columns 20 and 50) to the top + rail, PIN 4 (below columns 23 and 53) to the bottom − rail.
  C4 and C5 are plugged in between the top rails

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/breadboard/07-iq-mw-radio-3.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 6 Pico 2 and LM386 (top + rail is 5V)
board: full
parts:
  PWR:
    type: device
    at: top
    label: To Fig. 4 (power)
    pins: [3V3, GND]
  IQ:
    type: device
    at: top
    label: From Fig. 5
    pins: [Q, I]
  SC:
    type: device
    at: top
    label: AD3 Scope
    pins: [2+, 1+, 1-, 2-]
  SP:
    type: device
    at: top
    label: Speaker 8Ω
    pins: ["1", "2"]
  LO:
    type: device
    at: bottom
    label: To Fig. 4 (LO)
    pins: [S0, S1]
  LA:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, DIO1, GND]
  X1:
    type: device
    model: EC11
    at: bottom
    label: Encoder EC11
    pins: [A, B, C]
  U1: pico2 @ h3
  R30: resistor i22 i26 10k
  C30: capacitor/ceramic j26 -b26 2.2n
  R31: resistor g26 g30 10k
  C31: capacitor/ceramic j30 -b30 2.2n
  C32: capacitor/ceramic h30 h33 1u
  VR1: potentiometer f33(1) f34(W) f35(3) 10k
  U4: dip8 @ e38 LM386
  C35: capacitor/electrolytic +t37 -t37 100u v=16V
  C33: capacitor/electrolytic d41 d46 220u v=16V
  R32: resistor b41 b44 10
  C34: capacitor/ceramic a44 -t44 47n
wires:
  - a3 -- +t3 red
  - a5 -- -t5 black
  - PWR.3V3 -- a7 red
  - PWR.GND -- -t8 black
  - IQ.Q -- a11 green [v10, h-56]
  - IQ.I -- a12 yellow [v20, h-96]
  - SC.2+ -- b11 pink [v30, h-142, v94]
  - SC.1+ -- b12 orange [v40, h-162, v90]
  - SC.1- -- -t24 black
  - SC.2- -- -t26 black
  - LO.S0 -- j6 purple [v-10, h15]
  - LO.S1 -- j7 brown [v-10, h-35]
  - LA.DIO0 -- i6 purple [v-20, h-86, v-104]
  - LA.DIO1 -- i7 brown [v-30, h-106, v-101]
  - LA.GND -- -b14 black
  - X1.A -- i16 blue
  - X1.B -- i17 blue
  - X1.C -- -b18 black
  - j20 -- -b20 black
  - j35 -- -b35 black
  - i34 -- i39 orange
  - j40 -- -b40 black
  - j41 -- -b41 black
  - a40 -- +t40 red
  - SP.1 -- a46 orange
  - SP.2 -- -t47 black
  - -t63 -- -b63 black
```

</details>

- U1 (Pico 2) occupies columns 3–22 (the lower row h is PIN 1–20, the upper row c is PIN 40–21). The top + rail is **5 V** (VBUS, red wire from column 3)
- 3V3 (PIN 36, column 7) goes from a7 to the Fig. 4 board (red). GND goes from GND38 (column 5) to the top − rail
- **I and Q**: from the Fig. 5 board, I (yellow) goes to a12 (GP26) and Q (green) to a11 (GP27). Plug 1+ of the AD3 Scope into b12 and 2+ into b11 (1− and 2− to GND)
- **S0 and S1**: from row j of GP2 (column 6) and GP3 (column 7) to the Fig. 4 board (purple, brown). Plug DIO0 and DIO1 of the AD3 Logic into i6 and i7 (GND to the bottom − rail)
- **Encoder**: A to i16 (GP10), B to i17 (GP11), C to the bottom − rail
- **Audio**: from GP15 (column 22) through R30 (i22 to i26), C30 (column 26 to the − rail), R31 (g26 to g30), C31 (column 30 to the − rail) and C32 (h30 to h33).
  VR1 is at f33 to f35 (column 33 is the top end, column 35 GND, column 34 the wiper). From the wiper, the orange wire i34 to i39 goes to -INPUT of the LM386 (PIN 2, below column 39)
- U4 (LM386) occupies columns 38–41. +INPUT (PIN 3, column 40) and GND (PIN 4, column 41) go to the bottom − rail, and VS (PIN 6, above column 40) to the top + rail (5 V).
  The output (PIN 5, above column 41) goes through C33 (d41 to d46, + on the left) to the speaker. R32 (b41 to b44) and C34 (column 44 to the top − rail) suppress oscillation

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| T1 | Bar antenna (MW type, main winding about 330 µH + link winding) | the same as T1 of 9-10 |
| VC1 | Polyvaricon | 20–260 pF (single gang; using one side of a 2-gang part is also fine) |
| U1 | Dual 4-channel analog multiplexer | 74HC4052 (DIP-16) |
| U2, U3 | Op amp (rail-to-rail, dual) | MCP6002 (DIP-8) |
| U4 | Audio power amplifier | LM386 (DIP-8) |
| U1 (Fig. 3) | Microcontroller board | Raspberry Pi Pico 2 |
| X1 | Rotary encoder | EC11 (with clicks). Its two rows of terminals are 14.5 mm apart and do not fit 2.54 mm holes, so connect it with wires (for plugging into holes, use the KY-040 module) |
| SP | Speaker | 8 Ω, 0.5 W |
| R1 | Resistor | 100 Ω |
| R2, R3, R14, R24, R30, R31 | Resistor | 10 kΩ |
| R10, R11, R15, R20, R21, R25 | Resistor | 100 kΩ |
| R12, R13, R22, R23 | Resistor | 1 MΩ |
| R32 | Resistor | 10 Ω |
| CA0 to CA3 | Ceramic capacitor (hold; NP0/C0G preferred) | 22 nF (223) |
| C1, C10, C20, C32 | Ceramic capacitor | 1 µF (105) |
| C3, C4, C5 | Ceramic capacitor (bypass) | 100 nF (104) |
| C30, C31 | Ceramic capacitor | 2.2 nF (222) |
| C34 | Ceramic capacitor | 47 nF (473) |
| C33 | Electrolytic capacitor (16 V) | 220 µF |
| C35 | Electrolytic capacitor (16 V) | 100 µF |
| VR1 | Potentiometer (volume) | 10 kΩ |
| Cw1, Cw2 | Ceramic capacitor (feeds the test signals; remove when listening to broadcasts) | 10 pF (100) |
| — | Instrument and test signals | Analog Discovery 3 (W1, W2, Scope, Logic, Spectrum) |

- Fig. 1 and Fig. 2 use 3.3 V instead of the default 5 V to match the 74HC4052 and MCP6002 to the GPIO and ADC of the Pico 2. Only the LM386 uses 5 V
- The LM386 is not in the book's list of standard parts. It is used because it is an 8-pin amplifier that can drive a speaker with few external parts (as in 12-6)

## Instrument settings

Only the Analog Discovery 3 (AD3) is used as the instrument. The frequencies viewed are 600 kHz or below (W1, W2 and Logic) and 10 kHz or below (I, Q), within the range of the AD3.
Write the C/C++ program of 14-8 (`iqradio.c`) to the Pico 2 beforehand. It outputs the LO and shows the selected station on the serial port.

### AD3 settings

| Item | Setting |
| --- | --- |
| Power | Pico 2 to the USB of the PC. Supplies of the AD3 is not used (3.3 V comes from 3V3 OUT of the Pico 2) |
| Wavegen W1 (test station) | Sine, 594 kHz, amplitude until the radius of the I circle is 0.2 V (a few tens of mV as a rough guide). Only for Fig. 10, Modulation AM (Sine 400 Hz, 30 %) |
| Wavegen W2 (adjacent station) | Off (the experiment with an adjacent station is 14-10) |
| Polyvaricon | where the I circle is largest (tuned to 594 kHz) |
| Logic (Fig. 7) | DIO0 = S0 (GP2), DIO1 = S1 (GP3). Sample rate 100 MHz, 500 ns/div, trigger on the rising edge of DIO0. Bus S1 S0 (decimal) |
| Scope (Fig. 8) | CH1 = I (GP26), CH2 = Q (GP27), 1− and 2− to GND. Both 100 mV/div, Offset −1.65 V. 200 µs/div, trigger on the rising edge of CH1 at 1.65 V |
| Scope XY (Fig. 9, Fig. 10) | X = CH1 (I), Y = CH2 (Q). Both 100 mV/div, Offset −1.65 V |

- The size of the test signal depends on the Q and turns of the tank, so instead of setting it by number, **set it by the amplitude of I (0.2 V)**.
  Referred to the output of the link winding, this is 0.2 V ÷ 175 ≈ **1.1 mV** (peak, calculated value)
- The Scope input (about 1 MΩ) hardly loads I and Q (the outputs of the MCP6002)

## Instrument screen

All figures are calculated values (ideal). W1 makes the station at 594 kHz, and the LO is 595.000 kHz (Δf = −1.000 kHz). The sizes of I and Q are assumed to be set to 0.2 V<sub>p</sub>.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/logic/07-iq-mw-radio.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 7 S0 and S1 from the PIO (LO 595.000 kHz)
device: ad3
time: 500ns/div
start: -500ns
sample: 100MHz
signals:
  S0: dio0 pattern 0110 bit 420.168ns repeat
  S1: dio1 pattern 0011 bit 420.168ns repeat
buses:
  Ch: S1 S0 dec
cursors: [630.252ns, 2310.924ns]
trigger: S0 rising at 420.168ns
```

</details>

- S0 is a square wave at the LO frequency (duty 50 %), and S1 is the same square wave **delayed by 1/4 period (420 ns)** from S0
- The bus at the bottom (S1 S0 in decimal) cycles **0 → 1 → 3 → 2** (the output the 74HC4052 opens goes A0 → A1 → A3 → A2)
- Cursors X1 and X2 are placed one period apart, in the middle of the state where S0 is H and S1 is L.
  **ΔX = 1.681 µs, 1/ΔX = 595.0 kHz** is the LO frequency (sys 142.8 MHz ÷ (4 × 60))
- Change the station and check that the period changes as in the table of 14-8. The AD3 Logic can capture up to 32,768 samples per channel, which is 327 µs at 100 MHz

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/scope/07-iq-mw-radio-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 8 I and Q (LO 595 kHz) — Q lags I by 250 µs
time: 200us/div
trigger: ch1 rising 1.65V
ch1: {wave: sine 1kHz 200mV offset 1.65V, range: 100mV/div, position: -16.5div}
ch2: {wave: sine 1kHz 200mV offset 1.65V phase -90deg, range: 100mV/div, position: -16.5div}
cursors: [0, 250us]
measure: [vpp, freq, phase]
```

</details>

- Both I and Q are 1.000 kHz sine waves. The difference |Δf| between the station (594 kHz) and the LO (595 kHz) comes out directly as the audio frequency (direct conversion)
- **Q lags I by 90° (250 µs)**. Q lags when the station is **below** the LO and leads when it is above.
  Cursor X1 is where I crosses 1.65 V upward, X2 where Q does the same, and **ΔX = 250.0 µs**
- Turning the encoder to 603 kHz changes the LO and Δf (table of 14-8). Check that `df` on the serial port, the frequency on Scope and whether Q leads or lags all agree

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/scope/07-iq-mw-radio-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 9 I vs Q in XY (no AM) — 0.2 V circle, 1000 turns/s
view: xy
ch1: {wave: sine 1kHz 200mV offset 1.65V, range: 100mV/div, position: -16.5div}
ch2: {wave: sine 1kHz 200mV offset 1.65V phase -90deg, range: 100mV/div, position: -16.5div}
xy: ch1 ch2
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/14-iq/scope/07-iq-mw-radio-3.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 10 AM 30 % (400 Hz) — radius swings 0.14 to 0.26 V
view: xy
ch1: {wave: = 1.65V + 0.2V * (1 + 0.3 * sin(2 * pi * 400Hz * t)) * cos(2 * pi * 1kHz * t), range: 100mV/div, position: -16.5div}
ch2: {wave: = 1.65V + 0.2V * (1 + 0.3 * sin(2 * pi * 400Hz * t)) * sin(2 * pi * 1kHz * t), range: 100mV/div, position: -16.5div}
xy: ch1 ch2
```

</details>

- Fig. 9: an unmodulated station is **a circle of radius 0.2 V**, turning 1000 times a second (Δf = 1 kHz). A still picture does not show the direction, so see the direction from which leads in Fig. 8
- Fig. 10: with AM (400 Hz, 30 %) on W1, **the radius swells and shrinks between 0.2 × (1 ± 0.3) = 0.14 and 0.26 V**.
  The turning of the circle (phase) is set by Δf and the remaining offset, and the radius (size) is the audio. √(I² + Q²) takes out the radius, so only the audio remains, whatever the turning.
  Looking at I alone is the same as viewing this picture from the side and taking its shadow; as the circle turns, the length of the shadow changes by itself. This is the picture of "I alone is not enough"
- When receiving a broadcast, it becomes a circle whose radius swells and shrinks irregularly with the voice

## Values to check

Calculated values. The sizes of I and Q are the values set with W1, and values that depend on the antenna output are rough guides.

| What to check | Expected value |
| --- | --- |
| LO frequency (Logic cursors, Fig. 7) | ΔX 1.681 µs, 1/ΔX 595.0 kHz |
| Sequence of S1 S0 (Logic bus, Fig. 7) | 0 → 1 → 3 → 2 (A0 → A1 → A3 → A2) |
| Frequency of I and Q (Scope, Fig. 8) | 1.000 kHz (= \|Δf\|) |
| Lag of Q (Scope cursors, Fig. 8) | 250.0 µs (90°). The station is below the LO, so Q lags |
| Amplitude of I and Q (Fig. 8, Fig. 9) | both 400 mVpp (set to 0.2 V). The difference between the two within 10 % as a rough guide (a large difference makes the cancellation of the adjacent station shallower) |
| Radius in XY (Fig. 10, AM 30 %) | swells and shrinks between 0.14 and 0.26 V at 400 Hz |
| Gain of the Tayloe detector | about 1.75 times the peak of the link winding (LTspice; 1.74 times with 47 nF, 1.78 times with 22 nF) |
| Low-pass corner of the Tayloe detector | about 9.0 kHz (22 nF, calculated value; 47 nF would give 4.2 kHz and cut into the AM band) |
| Gain from the link winding to the ADC | about 175 times (+45 dB) |
| Output of the bar antenna (nearby station) | a few hundred µV to a few mV (rough guide; not measured) |

## Verification with LTspice

The decks are `sim/07-tayloe.cir` (Tayloe detector, transient analysis), `sim/07-amp.cir` (the two-stage amplifier of Fig. 2, AC analysis and offset) and `sim/07-tank.cir` (tuning of the bar antenna, AC analysis).
**The 74HC4052 is a model of a voltage-controlled switch (on-resistance 100 Ω), and the MCP6002 a first-order model with a GBW of 1 MHz. Both are assumptions, not measurements**.
The link winding is modeled as a voltage source of 0.1 V<sub>p</sub> on 1.65 V DC with R1 100 Ω, and the LO at 595 kHz.

<details><summary>Results table</summary>

| What to check | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Gain of the Tayloe detector (1 kHz, 47 nF) | about 1.75 times | 1.74 times | Agrees |
| Gain of the Tayloe detector (1 kHz, 22 nF) | "the gain at 1 kHz is the same" | 1.78 times | Corrected ("the same" in the text to 1.78 times) |
| 22 nF at 8 kHz | −2.5 dB from 1 kHz (corner 9.0 kHz) | 1.34 times (−2.5 dB from 1.78 times at 1 kHz) | Agrees |
| 47 nF at 4 kHz and 8 kHz | corner 4.2 kHz cuts into the AM band | 1.30 times and 0.84 times (−2.5 dB and −6.4 dB from 1 kHz) | Agrees |
| Which of Q and I leads | with Δf > 0, Q leads I by 90° | +90.0° (1, 4, 8 kHz) | Agrees |
| First stage of Fig. 2 (differential) | ×10, bandwidth about 90 kHz | ×9.998, −3 dB between 79 and 100 kHz | Agrees |
| Two stages of Fig. 2 | ×100 (40 dB) | ×99.97, ×0.706 at the 16 Hz high-pass corner | Agrees |
| Output for an input-referred offset of 4.5 mV | "×11 in the second stage" | first-stage output −49.7 mV, final output −4.5 mV | Corrected (below) |
| Without C10 (comparison) | shifts by about 0.45 V | 0.447 V | Agrees |
| Capacitance needed for 531 kHz | VC1 + stray ≈ 272 pF | 272.2 pF (L 330 µH) | Agrees |

</details>

- **The sentence on the offset was corrected**: what remains at the final output is the second stage's own offset of about 4.5 mV; the first-stage offset (about 50 mV) is blocked by C10.
  The output shifts by 0.45 V only when C10 is shorted (this is the reason for C10)
- The following numbers were checked with arithmetic in Python (LTspice was not used): the Tayloe corner of 9.04 kHz (22 nF) and 4.23 kHz (47 nF). The PWM RC corner of 7.23 kHz, 1/13.9 for one stage and 1/195 for two stages at 100 kHz (including the load).
  The arithmetic of the PLL combinations and Δf for the 120 stations is in 14-8
- **Not applicable**: the output of the bar antenna (a few hundred µV to a few mV), the LO leakage, the actual Q of the polyvaricon and the behavior of the program (rotating back, low-pass filter, PWM) depend on the real circuit and the software, and cannot be checked by circuit calculation

## Sources

Original work. The pinout and channel selection of the 74HC4052 come from the TI CD74HC4052 datasheet, the pins and GBW of the MCP6002 from the Microchip datasheet,
the standard circuit of the LM386 (×20, the 10 Ω and 47 nF that suppress oscillation) from the TI LM386 datasheet,
the Pico 2 pins, 3V3 OUT and VBUS from the [Raspberry Pi Pico 2 datasheet](https://datasheets.raspberrypi.com/pico/pico-2-datasheet.pdf),
and the equation and ranges of the RP2350 PLL (VCO 750–1600 MHz, PD1 and PD2 1–7), the PIO instructions and divider, and the 500 kS/s and alternate reads of the ADC from the
[RP2350 datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf).
The SDK functions come from the [Raspberry Pi Pico SDK documentation](https://www.raspberrypi.com/documentation/pico-sdk/), and `rp2.StateMachine` and
`machine.freq()` of MicroPython from the MicroPython rp2 documentation. The Tayloe detector is in the form presented by D. Tayloe (2001).
The table of PLL and M and the numbers for gain and corners are calculated values, and the gain of the Tayloe detector comes from the LTspice switch model.
