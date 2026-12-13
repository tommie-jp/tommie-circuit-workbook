---
book: circuits
chapter: 10
id: 10-5
title: D Flip-Flop (4013) and T Flip-Flop
tier: 100
board: BB
source: 自作
ja: 1c22f73933e57f811abfd6818e36a6e1c696d9ed
---

# 10-5 D Flip-Flop (4013) and T Flip-Flop

In the RS latch of 10-2, the output followed the input the whole time the button was held. A flip-flop (FF)
takes in its input only at the rising edge of the clock (the moment it changes from L to H), and at all other times
it holds its output even when the input changes. Because it copies a value only at a set moment, it becomes a
building block of counters and registers (10-6).

This exercise uses a D flip-flop IC (CD4013, two circuits in one package). One circuit is used as it is,
as a D-FF (it copies the value of D to Q at the rising edge of the clock), and the other is turned into a
T-FF (Q inverts each time a clock arrives) by wiring Q̄ back to D.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/circuit/05-d-flip-flop.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 D-FF and a T-FF with Q-bar feedback (CD4013)
parts:
  U1: ic 15,8 CD4013B
  VCC: vcc 6,1 5V
  SWD: switch 6,1 6,3 l=$\mathrm{SW}_\mathrm{D}$
  RpdD: resistor 6,3 6,5 10k l=$R_\mathrm{pdD}$
  GD: ground 6,5
  VCC: vcc 3,1 5V
  SWC1: button 3,1 3,3 l=$\mathrm{SW_{C1}}$
  RpdC1: resistor 3,3 3,5 10k l=$R_\mathrm{pdC1}$
  GC1: ground 3,5
  VCC: vcc 3,11 5V
  SWC2: button 3,11 3,13 l=$\mathrm{SW_{C2}}$
  RpdC2: resistor 3,13 3,15 10k l=$R_\mathrm{pdC2}$
  GC2: ground 3,15
  VCC: vcc 15,3 5V
  GU1: ground 15,12
  GS1: ground 10,8
  GS2: ground 12.5,10
  RQ1: resistor 25,10 25,11 1k l=$R_\mathrm{Q1}$
  DQ1: led 25,11 25,12 red l=$D_\mathrm{Q1}$
  GQ1: ground 25,12
  RQ2: resistor 22,10 22,11 1k l=$R_\mathrm{Q2}$
  DQ2: led 22,11 22,12 red l=$D_\mathrm{Q2}$
  GQ2: ground 22,12
wires:
  # FF1 (D-FF): D1 and CLOCK1 come in from the left
  - U1.D1 -| 8,3
  - 8,3 -- 6,3
  - U1.CLOCK1 -| 4,3
  - 4,3 -- 3,3
  # FF2 (T-FF): Q-bar 2 goes back to D2; CLOCK2 comes from the button on the left
  - U1./Q2 -| 17,14
  - 17,14 -- 11,14 -- 11,8.5
  - U1.D2 -| 11,8.5
  - U1.CLOCK2 -| 4,13
  - 4,13 -- 3,13
  # Unused SET and RESET go to GND
  - U1.SET1 -| 10,7.5
  - U1.RESET1 -| 10,8
  - 10,8 -- 10,7.5
  - U1.SET2 -| 12.5,10
  - U1.RESET2 -| 12.5,10
  # Power
  - 15,3 |- U1.VDD
  - U1.VSS |- 15,12
  # Outputs
  - U1.Q1 -| 25,10
  - U1.Q2 -| 22,10
notes:
  - text 25,13 blue center: Q1
  - text 22,13 blue center: Q2
style:
  grid: on
  pitch: 1.2
```

</details>

- FF1 (D-FF): SWD sets D1 (PIN 5). Pressing SWC1 (CLK1, PIN 3) makes CLK1 rise from
  0 V to +5 V, and the value of D1 at that instant is copied to Q1 (PIN 1). While the button is held
  or after it is released, changing D1 does not move Q1 (it is held until the next rising edge)
- FF2 (T-FF): Q̄2 (PIN 12) is wired back to D2 (PIN 9). Each time CLK2 (PIN 11)
  rises, Q2 (PIN 13) takes in the opposite of its present value, so it inverts. Each press of SWC2
  turns DQ2 on, then off, and so on. Q2 makes one round trip for two clocks, so
  the frequency is halved (divide by 2). Inside the 4040 of 10-4, 12 of these T-FFs are chained
- The CD4013 (U1) in Fig. 1 is drawn as a box with the pins arranged by function. Inputs (D, CLOCK, SET, RESET) are on the left,
  outputs (Q, Q̄) on the right, VDD (PIN 14) at the top and VSS (PIN 7) at the bottom. The PIN numbers are written inside the box.
  The inputs of FF1 (D1, CLOCK1) and of FF2 (D2, CLOCK2) both come in from the left.
  Only the feedback wire from Q̄2 to D2 goes around under the box and crosses the CLOCK2 wire at one point
- The series resistors RQ1 and RQ2 for the LEDs are 1 kΩ. As in 10-1, the output of a 5 V CD4000-series gate can source
  only a few mA (in the TI CD4013B datasheet, I<sub>OH</sub> is a minimum of 1.6 mA at an output of 2.5 V).
  With 1 kΩ the LED current is 1.5 to 2.2 mA (the rough guide worked out in 10-1). If the LEDs are too dim, use high-brightness LEDs
- On the CD4013, RESET (PIN 4, 10) and SET (PIN 6, 8) act when H (they force Q to 0 or 1).
  They are not used here, so both are tied to GND to disable them
- At the instant a button is pressed, its contacts bounce many times in quick succession, turning on and off again and again
  (contact bounce). If a button is connected straight to CLK, one press can make Q appear to invert
  two or more times. To get one clean pulse, add the debounce circuit of 10-9

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/breadboard/05-d-flip-flop.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Building it on the breadboard (CD4013 D-FF and T-FF)
board: half
parts:
  PS:
    type: device
    at: top
    label: AD3
    pins: [V+, GND, 2+, W1, 1+, 1-, 2-]
  U1: dip14 @ e8 CD4013B
  RQ2: resistor b9 b6 1k
  DQ2: led d6(A) d3(K) red i=2.2mA vf=1.8V
  RQ1: resistor i8 i5 1k
  DQ1: led g5(A) g2(K) red i=2.2mA vf=1.8V
  SWC1: button @ e17
  RpdC1: resistor i17 i20 10k
  SWC2: button @ e21
  RpdC2: resistor b21 b25 10k
  SWD: switch g25 g29
  RpdD: resistor i25 i28 10k
wires:
  - PS.V+ -- +t1 red
  - PS.GND -- -t2 black
  - -t1 -- -b1 black
  - +t30 -- +b30 red
  - a8 -- +t8 red
  - a12 -- -t12 black
  - a14 -- -t14 black
  - a3 -- -t3 black
  - d10 -- d13 orange
  - c11 -- c21 yellow
  - a17 -- +t17 red
  - j23 -- +b23 red
  - a25 -- -t25 black
  - j11 -- -b11 black
  - j13 -- -b13 black
  - j14 -- -b14 black
  - j2 -- -b2 black
  - g17 -- g10 yellow
  - j20 -- -b20 black
  - h12 -- h25 blue
  - j29 -- +b29 red
  - j28 -- -b28 black
  - PS.2+ -- a9 blue
  - PS.W1 -- a11 yellow
  - PS.1+ -- a21 yellow
  - PS.1- -- -t28 black
  - PS.2- -- -t29 black
```

</details>

- The power supply is Supplies on the Analog Discovery 3 (AD3, the USB instrument used in 0-3), with V+ set to 5 V.
  Connect V+ of the AD3 to the top red rail (column 1) and GND to the top blue rail (column 2).
  The bottom rails are joined to the top rails by blue at column 1 and by red at column 30 (the right end)
- U1 (CD4013) occupies columns 8 to 14. The notch is on the left, PIN 1 is at the lower left (row f, column 8) and PIN 14 (VDD) at the upper left (row e, column 8).
  The lower row is PIN 1 to 7 (the pins of FF1 and VSS), the upper row is PIN 14 to 8 (VDD and the pins of FF2)
- Power: PIN 14 (upper side of column 8) goes to +5 V and PIN 7 (lower side of column 14) to GND. The unused RESET and SET pins,
  PIN 4 (lower side of column 11), PIN 6 (lower side of column 13), PIN 10 (upper side of column 12) and PIN 8 (upper side of column 14), go to GND
- FF1 (D-FF): column 26 of SWD (g23 to g26) goes to +5 V, and column 23 is carried by a blue wire to PIN 5 (D1, lower side of column 12).
  RpdD (10 kΩ) pulls column 23 down to GND. SWC1 (button, column 17) has its upper row at +5 V,
  and its lower row is carried by a yellow wire to PIN 3 (CLK1, lower side of column 10). RpdC1 (10 kΩ) pulls the lower row down to GND.
  Q1 (PIN 1, lower side of column 8) goes to GND through RQ1 (1 kΩ) and DQ1
- FF2 (T-FF): an orange wire brings PIN 12 (Q̄2, upper side of column 10) back to PIN 9 (D2, upper side of column 13).
  CLK2 (PIN 11, upper side of column 11) is carried by a yellow wire to the upper row of SWC2 (button, column 22). The lower row of SWC2 is at +5 V,
  and RpdC2 (10 kΩ) pulls the upper row down to GND. Q2 (PIN 13, upper side of column 9) goes to GND through RQ2 (1 kΩ) and DQ2
- In Fig. 2, W1 and 1+ of the AD3 plug into the CLK2 column (column 11, and column 22 joined to it by the yellow wire), and 2+ into the Q2 column (column 9).
  1− and 2− (black) go to the top blue rail (GND). While W1 is plugged in, do not press SWC2 (pressing it connects the W1 output to +5 V)
- The current through the breadboard is about 2 mA × 2 for the two LEDs, 5 V ÷ 10 kΩ = 0.5 mA × 3 for the three pull-down resistors (when the buttons and switch are closed),
  and a few µA for the CD4013 itself, about 6 mA in total. This is within the breadboard limits (200 mA per hole, 500 mA for the whole breadboard) and within
  the book's guide for V+ of the AD3 on USB power (1 W for both rails, 200 mA at 5 V)

## Instrument settings

The instruments are Supplies (the power supply), Wavegen (the clock source) and Scope (the oscilloscope) on the AD3. The interval between button presses is set by a human hand
and cannot be frozen on the oscilloscope, so to view the waveform, feed the W1 clock into CLK2 instead of SWC2.
Check that **Q2 inverts at each rising edge of the clock and its period is twice the clock period** (divide by 2).

| Item | Value |
| --- | --- |
| Power | V+ of Supplies at 5 V; V− is not used |
| W1 | Square, 100 Hz, Amplitude 2.5 V, Offset 2.5 V (0 to 5 V). Do not press SWC2 |
| CH1 (1+) | CLK2 (the same point as W1, PIN 11). 1 V/div, 0 V one division up from the bottom |
| CH2 (2+) | Q2 (PIN 13). Same 1 V/div and same 0 V position as CH1 |
| 1−, 2− | GND |
| Time range | 5 ms/div |
| Trigger | Rising edge of CH1, 1.8 V. Place the trigger point one division from the left |
| Measurements | Frequency, Vmax, Vmin |
| Cursors | Place X1 inside a High of the clock (2.5 ms) and X2 two periods later (22.5 ms). The reciprocal of ΔX (Δ is delta) = 20 ms is the frequency of Q2 |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/scope/05-d-flip-flop.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Clock (CH1) and Q2 (CH2), Q2 halves the frequency
time: 5ms/div
trigger: ch1 rising 1.8V at -4div
ch1: {wave: square 100Hz 2.5V offset 2.5V duty 50%, range: 1V/div, position: -3div}
ch2: {wave: square 50Hz 2V offset 2V, range: 1V/div, position: -3div}
cursors: [2.5ms, 22.5ms]
measure: [freq, vmax, vmin]
```

</details>

- CH1 (the clock) in Fig. 3 swings between 0 V and 5 V at 100 Hz (period 10 ms).
  CH2 (Q2) swaps between 0 V and about 4 V at each rising edge of the clock (0, 10 ms, 20 ms, ...). It does not move at the falling edges
- From the cursor ΔX = 20 ms, 1/ΔX = 50 Hz. This is half the clock, and one period of Q2 is two clock periods
- The High level of Q2 is about 4 V while sourcing about 2 mA into the LED (the rough guide in 10-1, for a typical part). The D-FF side (Q1)
  can be viewed the same way by moving W1 to CLK1 and switching D1 with SWD

## Values to check

| Action | Q1 (DQ1) | Q2 (DQ2) |
| --- | --- | --- |
| Close SWD (D1 = 1) and press SWC1 | changes to lit (1) | — |
| Open SWD (D1 = 0) and press SWC1 | changes to off (0) | — |
| Press SWC1 again without changing SWD | does not change (holds the previous value) | — |
| Only switch SWD (do not press SWC1) | does not change | — |
| Press SWC2 once | — | inverts (off→lit or lit→off) |
| Press SWC2 once more | — | inverts again (back to where it was) |

Q2 of the T-FF completes one cycle only after CLK2 is pressed twice. If pulses at a fixed interval
(for example the output of the 555 in 3-2) go into CLK2, Q2 swings at half their frequency.

## Verification with LTspice

In `sim/05-d-flip-flop.cir`, the CD4013 is replaced by a rising-edge D-FF made of 6 NAND gates (ideal NAND gates built from B sources plus a delay), and the actions of Fig. 1 are applied in order (FF2 is a T-FF with Q-bar fed back to D).

<details><summary>Results table</summary>

| Action | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Initial (D = 0, no clock) | Q1 = 0 | Q1 = 0 V | Agrees |
| Set D = 1 and apply one clock | Q1 changes to 1 | Q1 = 5 V | Agrees |
| Wait for a clock without changing D / only set D to 0 | does not change | Q1 = 5 V | Agrees |
| Clock with D = 0 | Q1 changes to 0 | Q1 = 0 V | Agrees |
| Second clock with D still 0, only set D back to 1 | does not change | Q1 = 0 V | Agrees |
| First / second clock into the T-FF | inverts / inverts again | Q2 = 5 V / 0 V | Agrees |

</details>

## Sources

Original work.

See also: [CD4013B datasheet](https://www.ti.com/lit/ds/symlink/cd4013b.pdf), [Flip-flop (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/フリップフロップ)
