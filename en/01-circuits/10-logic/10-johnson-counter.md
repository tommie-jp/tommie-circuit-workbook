---
book: circuits
chapter: 10
id: 10-10
title: Johnson Counter (4017) — LED Chaser
tier: 200
source: 自作
ja: f659597562adb2312994a5f52072bd4d425dd86d
---

# 10-10 Johnson Counter (4017) — LED Chaser

The CD4017 is an IC that, on every clock, passes the one output that is H among its 10 outputs Q0 to Q9 on to the next.
Line up 10 LEDs in the order of Q and the light moves along one at a time (an LED chaser). The 555 astable from 3-2 makes the clock,
and the result is compared with the 4040 of 10-4 (which counts in binary).

Inside is a 5-stage **Johnson counter**. Like the shift register of 10-6, 5 D-FFs (10-5) are chained,
and Q̄ (the inverted output) of the last stage goes back to D of the first. The contents of the 5 stages go round 10 states: 00000 → 10000 → 11000 → 11100 → 11110 → 11111 →
01111 → 00111 → 00011 → 00001 → 00000. Only one stage changes on each clock, so
looking at two neighboring stages with a 2-input gate is enough to tell which state it is in (table below). Decoding a binary counter
needs 4-input gates; compared with that it is simple, and it produces no switching glitches (another output going H for an instant).

| State | 5 stages (D1 to D5) | Output that goes H | How it is decoded |
| --- | --- | --- | --- |
| 0 | 00000 | Q0 | D1 = 0 and D5 = 0 |
| 1 to 4 | 10000 to 11110 | Q1 to Q4 | Dk = 1 and Dk+1 = 0 |
| 5 | 11111 | Q5 | D1 = 1 and D5 = 1 |
| 6 to 9 | 01111 to 00001 | Q6 to Q9 | Dk−5 = 0 and Dk−4 = 1 |

The carry out CO (PIN 12) is the inverse of D5: H during states 0 to 4 and L during 5 to 9. Its frequency is 1/10 of the clock and its duty cycle is 50 %.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/circuit/10-johnson-counter.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 The 555 clock lights Q0 to Q9 of the 4017 in turn
parts:
  U555: ic 6,5 NE555
  VCC: vcc 3,2 5V
  R1: resistor 3,2 3,4.5 10k
  R2: resistor 3,4.5 3,6 68k
  C1: ecap 4,6 4,8 2.2u
  GC1: ground 4,8
  GU555: ground 6,8
  CLK: port 10,5 out
  U2: dip16 18,6 CD4017
  VCC: vcc 20.5,4 5V
  GRST: ground 19.6,5.2 r270
  GINH: ground 19.6,6 r270
  CLK: port 21.4,5.6 in
  CO: port 22.2,6.4 out
  Q9: port 23,6.8 out
  Q4: port 23.8,7.2 out
  Q8: port 24.6,7.6 out
  Q5: port 15.5,4.8 out
  Q1: port 14.8,5.2 out
  Q0: port 14.1,5.6 out
  Q2: port 13.4,6 out
  Q6: port 12.7,6.4 out
  Q7: port 12,6.8 out
  Q3: port 11.3,7.2 out
  GVSS: ground 16,7.6 r90
  Q0: port 3,10 in
  L0: led 3,10 3,11.5 red
  RL0: resistor 3,11.5 3,13 1k
  GL0: ground 3,13
  Q1: port 5,10 in
  L1: led 5,10 5,11.5 red
  RL1: resistor 5,11.5 5,13 1k
  GL1: ground 5,13
  Q2: port 7,10 in
  L2: led 7,10 7,11.5 red
  RL2: resistor 7,11.5 7,13 1k
  GL2: ground 7,13
  Q3: port 9,10 in
  L3: led 9,10 9,11.5 red
  RL3: resistor 9,11.5 9,13 1k
  GL3: ground 9,13
  Q4: port 11,10 in
  L4: led 11,10 11,11.5 red
  RL4: resistor 11,11.5 11,13 1k
  GL4: ground 11,13
  Q5: port 13,10 in
  L5: led 13,10 13,11.5 red
  RL5: resistor 13,11.5 13,13 1k
  GL5: ground 13,13
  Q6: port 15,10 in
  L6: led 15,10 15,11.5 red
  RL6: resistor 15,11.5 15,13 1k
  GL6: ground 15,13
  Q7: port 17,10 in
  L7: led 17,10 17,11.5 red
  RL7: resistor 17,11.5 17,13 1k
  GL7: ground 17,13
  Q8: port 19,10 in
  L8: led 19,10 19,11.5 red
  RL8: resistor 19,11.5 19,13 1k
  GL8: ground 19,13
  Q9: port 21,10 in
  L9: led 21,10 21,11.5 red
  RL9: resistor 21,11.5 21,13 1k
  GL9: ground 21,13
wires:
  - U555.VCC |- 6,2
  - U555.RESET |- 6.5,2
  - 3,2 -- 6,2 -- 6.5,2
  - U555.DISCH -| 3,4.5
  - U555.THRES -| 4,5
  - U555.TRIG -| 4,5.5
  - 4,5 -- 4,6
  - 3,6 -- 4,6
  - U555.GND |- 6,8
  - U555.OUT -| 10,5
  - U2.VDD -| 20.5,4.8
  - 20.5,4.8 -- 20.5,4
  - U2.RESET -| 19.6,5.2
  - U2.INH -| 19.6,6
  - U2.CLOCK -| 21.4,5.6
  - U2.CO -| 22.2,6.4
  - U2.Q9 -| 23,6.8
  - U2.Q4 -| 23.8,7.2
  - U2.Q8 -| 24.6,7.6
  - U2.Q5 -| 15.5,4.8
  - U2.Q1 -| 14.8,5.2
  - U2.Q0 -| 14.1,5.6
  - U2.Q2 -| 13.4,6
  - U2.Q6 -| 12.7,6.4
  - U2.Q7 -| 12,6.8
  - U2.Q3 -| 11.3,7.2
  - U2.VSS -| 16,7.6
notes:
  - text 1,15 small left: "Same-name terminals (Q0-Q9, CLK) connect. LEDs in Q order"
style:
  grid: on
  pitch: 1.2
```

</details>

- The 555 (U555) is the same astable as in 3-2. With R1 10 kΩ, R2 68 kΩ and C1 2.2 µF,
  T = 0.693 × (R1 + 2 R2) × C1 = 0.223 s, f = 4.49 Hz (calculated value). The light moves to the next LED every 0.22 s and goes round all 10 in 2.23 s
- OUT of the 555 (PIN 3) is CLOCK of the 4017 (PIN 14). The 4017 advances by one on the rising edge of the clock. The CLOCK input is a Schmitt trigger,
  so even a slowly rising clock is counted correctly (TI CD4017B datasheet)
- RESET (PIN 15) and CLOCK INHIBIT (PIN 13, which stops the clock while it is H) are both tied to GND.
  Whatever the contents are right after power-up, a mechanism inside (anti-lock gating in the datasheet) brings them back into the ring of 10 states
- The pin order of the 10 Q outputs jumps around: Q5, Q1, Q0, Q2 and so on. Fig. 1 connects them through terminals with the same name and lines up the LEDs in the order of Q
- The series resistor of each LED is 1 kΩ (on the cathode side of the LED). As in 10-4, a CD4000-series output can supply only a few mA, so the LED current is 1.5 to 2.2 mA (the rough guide in 10-1).
  Only one LED is lit at a time, so the current is that of a single LED
- CO (PIN 12) is the output that extends the count to 100 when connected to CLOCK of a second 4017. In this exercise it is only watched on the instruments

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/breadboard/10-johnson-counter.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (555 and 4017, LEDs in Q order)
board: full
parts:
  PS:
    type: device
    at: top
    label: AD3 Supplies, Scope
    pins: [V+, GND, 1-, 2-, 1+, 2+]
  U555: dip8 @ e3 NE555
  R1: resistor b4 b1 10k
  R2: resistor c4 c8 68k
  C1: capacitor/electrolytic i8 i11 2.2u v=16V
  U2: dip16 @ e22 CD4017
  L0: led f14(A) e14(K) red i=2.2mA vf=1.8V
  RL0: resistor a14 -t14 1k
  L1: led f17(A) e17(K) red i=2.2mA vf=1.8V
  RL1: resistor a17 -t17 1k
  L2: led f20(A) e20(K) red i=2.2mA vf=1.8V
  RL2: resistor a20 -t20 1k
  L3: led f32(A) e32(K) red i=2.2mA vf=1.8V
  RL3: resistor a32 -t32 1k
  L4: led e35(A) f35(K) red i=2.2mA vf=1.8V
  RL4: resistor j35 -b35 1k
  L5: led f38(A) e38(K) red i=2.2mA vf=1.8V
  RL5: resistor a38 -t38 1k
  L6: led f41(A) e41(K) red i=2.2mA vf=1.8V
  RL6: resistor a41 -t41 1k
  L7: led f44(A) e44(K) red i=2.2mA vf=1.8V
  RL7: resistor a44 -t44 1k
  L8: led e47(A) f47(K) red i=2.2mA vf=1.8V
  RL8: resistor j47 -b47 1k
  L9: led e50(A) f50(K) red i=2.2mA vf=1.8V
  RL9: resistor j50 -b50 1k
wires:
  - PS.V+ -- +t2 red
  - PS.GND -- -t4 black
  - +t63 -- +b63 red
  - -t62 -- -b62 black
  - a1 -- +t1 red
  - a3 -- +t3 red
  - j3 -- -b3 black
  - j6 -- +b6 red
  - a5 -- a8 orange
  - d8 -- f8 orange
  - g4 -- g8 orange
  - j11 -- -b11 black
  - h5 -- h12 blue
  - f12 -- e12 blue
  - d12 -- d24 blue
  - a22 -- +t22 red
  - a23 -- -t23 black
  - a25 -- -t25 black
  - j29 -- -b29 black
  - h24 -- h14 yellow
  - j23 -- j17 green
  - g25 -- g20 white
  - j28 -- j32 purple [v-10]
  - d28 -- d35 orange
  - i22 -- i38 gray
  - h26 -- h41 brown
  - g27 -- g44 pink
  - c29 -- c47 yellow
  - b27 -- b50 green
  - PS.1+ -- a24 blue
  - PS.1- -- -t5 black
  - PS.2+ -- a26 white
  - PS.2- -- -t7 black
```

</details>

- The power supply is V+ (5 V) of Supplies on the AD3. Feed it into the top red and blue rails and join them to the bottom rails at the right end (columns 62 and 63)
- U555 (NE555) occupies columns 3 to 6 and U2 (CD4017) columns 22 to 29. Both have the notch on the left, with PIN 1 at the lower left (row f)
- The 555 is wired as in 10-4, moved to the left. R1 runs from column 1 (+5 V) to column 4 (DISCH), and R2 from column 4 to column 8. Column 8 is joined to THRES (upper side of column 5) by
  an orange wire and carried across the center gap to TRIG (lower side of column 4). C1 runs from column 8 to column 11 (GND) (+ at column 8).
  RESET (lower side of column 6) goes to the bottom red rail. A blue wire carries OUT (lower side of column 5) along row h to column 12, across the center gap, and along row d to CLOCK (upper side of column 24)
- U2: VDD (upper side of column 22) goes to +5 V; RESET (upper side of column 23), INH (upper side of column 25) and VSS (lower side of column 29) go to GND
- The LEDs are lined up in the order of Q at columns 14, 17 and 20 (L0 to L2) and every third column from 32 to 50 (L3 to L9). Each LED is plugged across the center gap,
  and a 1 kΩ resistor is plugged between its column and a rail. Only L4, L8 and L9 have the anode at the top (row e) and the cathode and resistor at the bottom, because their output pins are in the upper row of U2
- So that the output wires do not overlap on any row, the wires from pins in the lower row (Q0 to Q3, Q5 to Q7) run along rows g to j, and those from pins in the upper row (Q4, Q8, Q9) along rows b to d.
  Only the purple wire of Q3 crosses between rows i and j to avoid column 29 (VSS) on row j
- Plug 1+ of the AD3 into CLOCK (column 24) and 2+ into CO (column 26). 1− and 2− go to the top blue rail. To watch with Logic (Fig. 4),
  plug DIO0 into column 24, DIO1 to DIO10 into the anode columns of L0 to L9, and DIO11 into column 26 (left out of Fig. 2)
- The current is about 2 mA for the one lit LED, about 3 mA for the NE555 itself (datasheet typical value) and a few hundred µA in R1, about 6 mA in total.
  This is within the breadboard limits and within Supplies on the AD3

## Instrument settings

The instruments are Supplies, Scope and Logic on the AD3. Scope shows that the ratio of the clock frequency to the CO frequency is 10,
and Logic shows the H moving along one line at a time.

| Item | Value |
| --- | --- |
| Supplies | V+ at 5 V |
| CH1 (1+) | CLOCK (column 24). 2 V/div, 0 V one division up from the bottom |
| CH2 (2+) | CO (column 26). Same scale as CH1 |
| Time | 500 ms/div, trigger on the rising edge of CH2 at 2.5 V, trigger point one division from the left |
| Measurements | Frequency, Duty |
| Cursors | X1 = 0 (rising edge of CO), X2 = 2.226 s (the next rising edge of CO, 10 clock periods) |
| Logic | DIO0 (CLOCK), DIO1 to DIO10 (Q0 to Q9), DIO11 (CO). Sample rate 1 kHz, 250 ms/div, trigger on the rising edge of DIO11 |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/scope/10-johnson-counter.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Clock (CH1) 4.49 Hz, CO (CH2) 0.449 Hz, duty 50 %
time: 500ms/div
trigger: ch2 rising 2.5V at -4div
ch1: {wave: square 4.49Hz 1.7V offset 1.8V duty 53.4%, range: 2V/div, position: -3div}
ch2: {wave: square 0.449Hz 2.5V offset 2.5V duty 50%, range: 2V/div, position: -3div}
cursors: [0, 2.226s]
measure: [freq, duty]
```

</details>

- Fig. 3 is the ideal waveform made by calculation. CH1 is about 3.5 V at H and about 0.1 V at L (the rough guide for the NE555 output, as in 10-4).
  CLOCK of the CD4017 needs 3.5 V to be read as H at 5 V (the guaranteed value for CD4000-series inputs), so the H of the NE555 is just barely enough.
  If it does not count or the count skips, switch to the TLC555 (same pin arrangement), whose output swings all the way to the supply
- CO swings between 0 V and 5 V, and its period is 10 clock periods, 2.226 s (0.449 Hz). Its duty cycle is 50 % whatever the duty cycle of the clock

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/logic/10-johnson-counter.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 H steps Q0 to Q9, CO is H for Q0 to Q4 (calc.)
device: ad3
time: 250ms/div
sample: 1kHz
signals:
  CLK:  dio0 clock 4.49Hz duty 53.4%
  Q0:   dio1 edges 0s=1 222.6ms=0 2226.4ms=1 2449.0ms=0
  Q1:   dio2 edges 0s=0 222.6ms=1 445.3ms=0 2449.0ms=1
  Q2:   dio3 edges 0s=0 445.3ms=1 667.9ms=0
  Q3:   dio4 edges 0s=0 667.9ms=1 890.6ms=0
  Q4:   dio5 edges 0s=0 890.6ms=1 1113.2ms=0
  Q5:   dio6 edges 0s=0 1113.2ms=1 1335.8ms=0
  Q6:   dio7 edges 0s=0 1335.8ms=1 1558.5ms=0
  Q7:   dio8 edges 0s=0 1558.5ms=1 1781.1ms=0
  Q8:   dio9 edges 0s=0 1781.1ms=1 2003.7ms=0
  Q9:   dio10 edges 0s=0 2003.7ms=1 2226.4ms=0
  CO:   dio11 edges 0s=1 1113.2ms=0 2226.4ms=1
cursors: [0s, 2226.4ms]
trigger: CO rising at 0s
```

</details>

- At any moment only one of Q0 to Q9 is H. It moves to the next on every rising edge of the clock
- The cursor ΔX (Δ is delta) = 2.226 s is 10 clock periods. At X2 the H is back at Q0

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U555 | Timer | NE555 (DIP-8) |
| U2 | Decade counter (Johnson counter + decoding) | CD4017B (DIP-16) |
| R1, R2 | Resistor (1/4 W), 555 timing | 10 kΩ, 68 kΩ |
| C1 | Aluminum electrolytic capacitor | 2.2 µF, 16 V or more |
| RL0 to RL9 | Resistor (1/4 W), LED current limiting | 1 kΩ × 10 |
| L0 to L9 | LED (red) | 5 mm × 10 |
| — | Power supply and instruments | Analog Discovery 3 |

## Values to check

| Item | Calculation | Where to look |
| --- | --- | --- |
| Clock period | 0.693 × (10 kΩ + 2 × 68 kΩ) × 2.2 µF = 0.223 s (4.49 Hz) | CH1 in Fig. 3 |
| Clock H and L times | 0.119 s and 0.104 s (duty cycle 53.4 %) | Same |
| Time for the LEDs to go round once | 10 × 0.223 s = 2.23 s | LEDs, Fig. 4 |
| CO frequency and duty cycle | 4.49 Hz ÷ 10 = 0.449 Hz, 50 % | CH2 in Fig. 3 |
| LEDs lit at the same time | always 1 | LEDs, Fig. 4 |

The 4040 of 10-4 goes round in 16 clocks, and its LEDs light in the pattern of a binary number. The 4017 goes round in 10 clocks
and lights one LED at a time. Because one output stands for "the current number", it suits jobs where each number should do something different,
such as an LED chaser or a dice (10-19).

## Verification with LTspice

In `sim/10-johnson-counter.cir`, the inside of the 4017 is modeled as 5 stages of the same 6-NAND D-FF as in 10-5 (Q̄ of the last stage fed back to the first) plus
10 two-input decoders, and a 1 kHz clock is applied to shorten the time. For the 555 period, the arithmetic is kept in .meas as in 10-4.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Output that is H after the nth clock (n = 0 to 9) | Qn | Q0 to Q9 each at 5 V | Agrees |
| After the 10th clock | back to Q0 | Q0 = 5 V | Agrees |
| Number of outputs H at the same time | always 1 | sum of the 10 outputs is 5 V at both minimum and maximum (one output's worth) | Agrees |
| CO period | 10 clock periods | 10.0 ms (10 times the 1 ms clock) | Agrees |
| Where CO goes L | 5th clock | 4.50 ms (5th rising edge) | Agrees |
| 555 period and frequency | 0.223 s, 4.49 Hz | 0.2226 s, 4.492 Hz (arithmetic) | Agrees |
| 555 H and L | 0.119 s, 0.104 s | 0.1189 s, 0.1037 s (arithmetic) | Agrees |

</details>

## Sources

Original work.

See also: [CD4017B datasheet](https://www.ti.com/lit/ds/symlink/cd4017b.pdf), [NE555 datasheet](https://www.ti.com/lit/ds/symlink/ne555.pdf), [Ring counter (Wikipedia; has a section on the Johnson counter)](https://en.wikipedia.org/wiki/Ring_counter)
