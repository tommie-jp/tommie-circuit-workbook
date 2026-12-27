---
book: circuits
chapter: 10
id: 10-19
title: Electronic Dice (4017 + 555)
tier: 200
source: 自作
era: 古
ja: 789575898f51e4e81284991ef3371a9ccf2cb5ca
---

# 10-19 Electronic Dice (4017 + 555)

Run the LED chaser of 10-10 (a 555 and a 4017) fast and stop it by hand, and it becomes a die. The 555 oscillates at about
690 Hz only while the button is held, and the 4017 goes round more than 100 times a second. A human hand cannot choose the instant of release, so the face it stops on is random.
A classic electronics project from long ago.

To make a die, run the 4017 as a divide-by-6 counter instead of divide-by-10. Feed Q6 (the 7th output) back to RESET (PIN 15): the moment Q6 goes H,
the counter returns to 0, so it cycles through only the 6 states Q0 to Q5. One of the 6 LEDs L1 to L6 lights, and its number is the face.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/circuit/19-dice.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 While pressed, 4017 cycles Q0-Q5, Q6 resets
parts:
  U555: ic 6,5 NE555
  VCC: vcc 3,2 5V
  R1: resistor 3,2 3,4.5 1k
  R2: resistor 3,4.5 3,6 10k
  C1: capacitor 4,6 4,8 100n
  GC1: ground 4,8
  GU555: ground 6,8
  CLK: port 10,5 out
  SW: button 8,2 8,3 l=$\mathrm{SW}$
  RPD: resistor 8,3 8,5 10k l=$R_\mathrm{PD}$
  GRPD: ground 8,5
  U2: dip16 18,6 CD4017
  VCC: vcc 20.5,4 5V
  Q6: port 20.6,5.2 in
  GINH: ground 19.6,6 r270
  CLK: port 21.4,5.6 in
  Q4: port 23.8,7.2 out
  Q5: port 15.5,4.8 out
  Q1: port 14.8,5.2 out
  Q0: port 14.1,5.6 out
  Q2: port 13.4,6 out
  Q6: port 12.7,6.4 out
  Q3: port 11.3,7.2 out
  GVSS: ground 16,7.6 r90
  Q0: port 3,10 in
  L1: led 3,10 3,11.5 red
  RL1: resistor 3,11.5 3,13 1k
  GL1: ground 3,13
  Q1: port 5,10 in
  L2: led 5,10 5,11.5 red
  RL2: resistor 5,11.5 5,13 1k
  GL2: ground 5,13
  Q2: port 7,10 in
  L3: led 7,10 7,11.5 red
  RL3: resistor 7,11.5 7,13 1k
  GL3: ground 7,13
  Q3: port 9,10 in
  L4: led 9,10 9,11.5 red
  RL4: resistor 9,11.5 9,13 1k
  GL4: ground 9,13
  Q4: port 11,10 in
  L5: led 11,10 11,11.5 red
  RL5: resistor 11,11.5 11,13 1k
  GL5: ground 11,13
  Q5: port 13,10 in
  L6: led 13,10 13,11.5 red
  RL6: resistor 13,11.5 13,13 1k
  GL6: ground 13,13
wires:
  - U555.VCC |- 6,2
  - 3,2 -- 6,2
  - 6,2 -- 8,2
  - U555.RESET |- 8,3
  - U555.DISCH -| 3,4.5
  - U555.THRES -| 4,5
  - U555.TRIG -| 4,5.5
  - 4,5 -- 4,6
  - 3,6 -- 4,6
  - U555.GND |- 6,8
  - U555.OUT -| 10,5
  - U2.VDD -| 20.5,4.8
  - 20.5,4.8 -- 20.5,4
  - U2.RESET -| 20.6,5.2
  - U2.INH -| 19.6,6
  - U2.CLOCK -| 21.4,5.6
  - U2.Q4 -| 23.8,7.2
  - U2.Q5 -| 15.5,4.8
  - U2.Q1 -| 14.8,5.2
  - U2.Q0 -| 14.1,5.6
  - U2.Q2 -| 13.4,6
  - U2.Q6 -| 12.7,6.4
  - U2.Q3 -| 11.3,7.2
  - U2.VSS -| 16,7.6
notes:
  - text 1,15 small left: "Same-name terminals connect. L1 to L6 are faces 1 to 6"
style:
  grid: on
  pitch: 1.2
```

</details>

- The 555 (U555) is the astable of 3-2, with R1 1 kΩ, R2 10 kΩ and C1 100 nF. f = 1 ÷ (0.693 × (R1 + 2 R2) × C1) = 687 Hz (calculated value).
  RESET (PIN 4) is pulled down to GND by R<sub>PD</sub> (10 kΩ); only while SW is pressed does RESET go H and the 555 oscillate.
  On release, the 555 output stops at L, and the 4017 stops on the face it has at that moment
- CLOCK INHIBIT (PIN 13) of the 4017 (U2) is tied to GND, so it always counts. Q6 (PIN 5) is connected to RESET (PIN 15).
  When Q6 goes H on the 6th clock, the counter immediately returns to 0 and Q0 goes H. Q6 is H for only an instant of about 0.1 µs, too short to see on an LED
- The LEDs on Q0 to Q5 (L1 to L6) are faces 1 to 6. CO (PIN 12) is H during Q0 to Q4 and L during Q5, so its frequency is 1/6 of the clock (watch it with the instrument)
- The series resistors for the LEDs are 1 kΩ (the same as 10-10; a CD4000-series output gives only a few mA). Only one LED lights at a time
- The minimum RESET pulse width in the datasheet is 260 ns at 5 V (TI CD4017B). When Q6 is fed back to RESET, the reset ends as
  Q6 goes L once the counter has returned to 0, so the pulse width is set by the counter's own delay. If a part behaves unreliably, put 4.7 kΩ between Q6 and RESET and 100 pF between RESET and GND to widen the pulse (rough guide)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/breadboard/19-dice.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard, 4017 cycles 1-6 while pressed
board: full
parts:
  PS:
    type: device
    at: top
    label: AD3 Supplies, Scope
    pins: [V+, GND, 1-, 2-, 1+, 2+]
  U555: dip8 @ e3 NE555
  R1: resistor b4 b1 1k
  R2: resistor c4 c8 10k
  C1: capacitor/ceramic i8 i10 100n cap=above
  SW: button @ e9
  RPD: resistor j11 -b11 10k
  U2: dip16 @ e22 CD4017
  L1: led f14(A) e14(K) red i=2.2mA vf=1.8V
  RL1: resistor a14 -t14 1k
  L2: led f17(A) e17(K) red i=2.2mA vf=1.8V
  RL2: resistor a17 -t17 1k
  L3: led f20(A) e20(K) red i=2.2mA vf=1.8V
  RL3: resistor a20 -t20 1k
  L4: led f32(A) e32(K) red i=2.2mA vf=1.8V
  RL4: resistor a32 -t32 1k
  L5: led e35(A) f35(K) red i=2.2mA vf=1.8V
  RL5: resistor j35 -b35 1k
  L6: led f38(A) e38(K) red i=2.2mA vf=1.8V
  RL6: resistor a38 -t38 1k
wires:
  - PS.V+ -- +t2 red
  - PS.GND -- -t4 black
  - +t63 -- +b63 red
  - -t62 -- -b62 black
  - a1 -- +t1 red
  - a3 -- +t3 red
  - j3 -- -b3 black
  - a5 -- a8 orange
  - d8 -- f8 orange
  - g4 -- g8 orange
  - j10 -- -b10 black
  - a9 -- +t9 red
  - j6 -- j9 green
  - h5 -- h12 blue
  - f12 -- e12 blue
  - d12 -- d24 blue
  - a22 -- +t22 red
  - a25 -- -t25 black
  - j29 -- -b29 black
  - h26 -- h30 purple
  - f30 -- e30 purple
  - b30 -- b23 purple
  - h24 -- h14 yellow
  - j23 -- j17 green
  - g25 -- g20 white
  - j28 -- j32 gray [v-10]
  - d28 -- d35 orange
  - i22 -- i38 brown
  - PS.1- -- -t5 black
  - PS.2- -- -t7 black
  - PS.1+ -- a24 blue
  - PS.2+ -- a26 white
```

</details>

- Based on the wiring of 10-10, with 6 LEDs (L1 to L3 at columns 14, 17 and 20, L4 to L6 at columns 32, 35 and 38) and Q6 fed back to RESET
- U555 occupies columns 3 to 6 and U2 (CD4017) columns 22 to 29. C1 (104) of the 555 runs from column 8 to column 10, and column 10 goes to GND
- SW (a tactile switch) straddles the center gap at columns 9 to 11. The upper column (column 9) goes to +5 V by a red wire, and the lower column is joined by a green wire to RESET of the 555 (lower side of column 6)
  and is pulled down to GND by R<sub>PD</sub> (from the lower side of column 11 to the bottom blue rail)
- Q6 (lower side of column 26) is carried by a purple wire along row h to column 30, crosses the center gap, and goes along row b to RESET (upper side of column 23). CLOCK INHIBIT (upper side of column 25) goes to the blue rail
- Only L5 has its anode at the top (row e), because the Q4 pin is on the upper row of U2 (the same as 10-10)
- Plug 1+ of the AD3 into CLOCK (column 24) and 2+ into CO (upper side of column 26). 1− and 2− go to the top blue rail
- The current is about 2 mA for one LED, about 3 mA for the NE555 and about 0.2 mA in R1 and R2, about 6 mA in total. This is within the breadboard limits and within Supplies on the AD3

## Instrument settings

The instruments are Supplies and Scope on the AD3. Hold SW down and watch the clock and CO on the same time axis to check that the counter cycles through 6 states.

| Item | Value |
| --- | --- |
| Supplies | V+ at 5 V |
| CH1 (1+) | CLOCK (column 24). 2 V/div, 0 V one division up from the bottom |
| CH2 (2+) | CO (column 26). Same scale as CH1 |
| Time | 2 ms/div; trigger on the rising edge of CH2 at 2.5 V, trigger point one division from the left |
| Measurements | Frequency, Duty |
| Cursors | X1 = 0 (rising edge of CO), X2 = 8.73 ms (next rising edge of CO, 6 clock periods) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/scope/19-dice.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Clock 687 Hz (CH1), CO 114.5 Hz (CH2), one sixth
time: 2ms/div
trigger: ch2 rising 2.5V at -4div
ch1: {wave: square 687Hz 1.7V offset 1.8V duty 52.4%, range: 2V/div, position: -3div}
ch2: {wave: pulse 114.5Hz 2.5V offset 2.5V duty 83.3%, range: 2V/div, position: -3div}
cursors: [0, 8.73ms]
measure: [freq, duty]
```

</details>

- Fig. 3 is an ideal waveform made by calculation. The H level of CH1 is about 3.5 V (the rough guide for the NE555 output, 10-10). This is barely above the input threshold of the CD4017,
  so if the counting goes wrong, switch to the TLC555 (10-10)
- CH2 (CO) is H for 5 clock periods and L for 1, a duty cycle of 83.3 %, at 1/6 of the clock frequency, 114.5 Hz
- When SW is released, the clock stops and CO also stops at the level for that face (H for 1 to 5, L for 6)

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U555 | Timer | NE555 (DIP-8) |
| U2 | Decade counter | CD4017B (DIP-16). Used as divide-by-6 with Q6 fed back to RESET |
| R1, R2 | Resistor (1/4 W), time constant of the 555 | 1 kΩ, 10 kΩ |
| C1 | Multilayer ceramic capacitor | 100 nF (104) |
| R<sub>PD</sub> | Resistor (1/4 W), holds RESET of the 555 at L | 10 kΩ |
| SW | Tactile switch | 1 |
| RL1 to RL6 | Resistor (1/4 W), LED current limiting | 1 kΩ × 6 |
| L1 to L6 | LED (red) | 5 mm × 6 |
| — | Power and instruments | Analog Discovery 3 |

## Values to check

| Item | Calculation | Where to look |
| --- | --- | --- |
| Clock frequency | 1 ÷ (0.693 × 21 kΩ × 100 nF) = 687 Hz | CH1 in Fig. 3 |
| Clock H and L | 0.762 ms, 0.693 ms (duty cycle 52.4 %) | Same |
| Time to go round the 6 faces | 6 ÷ 687 Hz = 8.73 ms | Cursors X1 and X2 |
| Frequency and duty cycle of CO | 114.5 Hz, 83.3 % | CH2 in Fig. 3 |
| Turns while pressed (for a 0.5 s press) | 687 × 0.5 ÷ 6 ≈ 57 turns | — |
| LEDs lit | Always 1 (one of L1 to L6) | LEDs |

To show the pattern of a real die (7 LEDs: center, diagonals and sides), make a group of LEDs that lights for each face.
The center lights for 1, 3 and 5; upper left and lower right for 2 to 6; upper right and lower left for 4 to 6; and the middle left and right for 6. Combine the Q outputs with 1N4148 diodes (a diode OR)
and drive the LEDs of each group with a 2SC1815. This exercise stops at 6 LEDs, which show the action of the divide-by-6 counter.
A circuit that lights 7 LEDs as real faces with 74HC D flip-flops and gates, without a 4017, is in the side note [An electronic die made of 74HC flip-flops and gates](../../../01-circuits/10-logic/19-dice-discrete/README.md) (in Japanese).

| Face | 4017 output | Center | Upper left, lower right | Upper right, lower left | Middle left and right |
| --- | --- | --- | --- | --- | --- |
| 1 | Q0 | On | | | |
| 2 | Q1 | | On | | |
| 3 | Q2 | On | On | | |
| 4 | Q3 | | On | On | |
| 5 | Q4 | On | On | On | |
| 6 | Q5 | | On | On | On |

## Verification with LTspice

`sim/19-dice.cir` represents the 5-stage Johnson counter inside the 4017 with 5 LTspice D flip-flops (DFLOP) and a decoder, and feeds Q6 back to CLR (RESET) of all stages.
The clock was sped up to 1 kHz to look only at the sequence. The 555 frequency is left as arithmetic in .meas.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Output that is H after the n-th clock (n = 0 to 5) | Q0 to Q5 | 5 V on each | Agrees |
| After the 6th, 7th and 12th clocks | Q0, Q1, Q0 (divide-by-6) | Q0, Q1, Q0 at 5 V | Agrees |
| Time Q6 is H | an instant of about 0.1 µs | 64 ns (from the DFLOP delay of 50 ns and the wiring delay; assumption) | Agrees |
| Number of Q0 to Q5 that are H at once | always 1 (0 for the instant of reset) | at most one (5 V), at least 0 (the 64 ns of Q6) | Agrees |
| 555 frequency | 687 Hz | 687.0 Hz (arithmetic) | Agrees |
| 555 H and L | 0.762 ms, 0.693 ms | 0.762 ms, 0.693 ms (arithmetic) | Agrees |
| CO frequency (1/6 of the clock) | 114.5 Hz | 114.5 Hz (arithmetic) | Agrees |

</details>

## Sources

Original work.

See also: [CD4017B datasheet](https://www.ti.com/lit/ds/symlink/cd4017b.pdf), [NE555 datasheet](https://www.ti.com/lit/ds/symlink/ne555.pdf), [Dice (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/サイコロ)
