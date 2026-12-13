---
book: circuits
chapter: 10
id: 10-6
title: Shift Register (74HC595)
tier: 100
board: BB
source: 自作
era: 今
ja: 04c79346964872965b49760172750cdadab82663
---

# 10-6 Shift Register (74HC595)

A shift register is a chain of the flip-flops of 10-5 that moves its contents one stage along to the next
on each clock. The 74HC595 is an IC that takes in one bit each time a shift clock is applied, and puts them all
on its outputs at once at the instant a separate "latch clock" is applied. With only 3 microcontroller pins
(data, shift clock and latch clock) it adds many bits of output, so it is often used
to light many LEDs or to line up seven-segment displays (10-7).
This exercise sends the clocks by hand with buttons and watches the bits go in one at a time.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/circuit/06-shift-register.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Sending bits into a 74HC595 by hand
parts:
  U1: ic 14,8 74HC595
  VCC: vcc 14,4 5V
  GND: ground 14,12
  VCC: vcc 10,3 5V
  SER: switch 10,3 10,5 l=$\mathrm{SER}$
  RpdS: resistor 10,5 8,5 10k l=$R_\mathrm{pdS}$
  GS: ground 8,5
  VCC: vcc 4,6 5V
  SRCLK: button 4,6 4,8 l=$\mathrm{SRCLK}$
  RpdCLK: resistor 4,8 4,10 10k l=$R_\mathrm{pdCLK}$
  GCLK: ground 4,10
  VCC: vcc 6,11 5V
  RCLK: button 8,11 6,11 l=$\mathrm{RCLK}$
  RpdRCLK: resistor 8,11 8,13 10k l=$R_\mathrm{pdRCLK}$
  GRCLK: ground 8,13
  RD: resistor 17,11 17,12 330
  DD: led 17,12 17,13 red
  GD: ground 17,13
  RC: resistor 19.5,11 19.5,12 330
  DC: led 19.5,12 19.5,13 red
  GC: ground 19.5,13
  RB: resistor 22,11 22,12 330
  DB: led 22,12 22,13 red
  GB: ground 22,13
  RA: resistor 24.5,11 24.5,12 330
  DA: led 24.5,12 24.5,13 red
  GA: ground 24.5,13
wires:
  # Power: VCC and SRCLR (no clear) to +5V, GND and OE (outputs always on) to GND
  - U1.VCC |- 14,4
  - U1.SRCLR |- 14.5,4
  - 14,4 -- 14.5,4
  - U1.GND |- 14,11
  - U1.OE |- 14.5,11
  - 14.5,11 -- 14,11 -- 14,12
  # Inputs: SER from the switch above, SRCLK from the left, RCLK from below
  - U1.SER -| 10,5
  - U1.SRCLK -| 4,8
  - U1.RCLK -| 8,11
  # Outputs: QA to QD to the LEDs (QA at the far right)
  - U1.QA -| 24.5,11
  - U1.QB -| 22,11
  - U1.QC -| 19.5,11
  - U1.QD -| 17,11
notes:
  - text 17,14 blue center: QD
  - text 19.5,14 blue center: QC
  - text 22,14 blue center: QB
  - text 24.5,14 blue center: QA
  - text 1,16 small left: "SRCLK is the shift clock, RCLK is the latch clock"
  - text 1,17 small left: "Leave QE-QH and the serial output (PIN 9) open"
style:
  grid: on
  pitch: 1.2
```

</details>

- SER (PIN 14) is the serial input (an input that receives one bit at a time on a single wire). With the switch SER
  closed it sends in a 1; with it open it sends in a 0 (through the pull-down RpdS)
- At each rising edge of SRCLK (PIN 11), the value of SER at that moment is taken into the head of the internal
  shift register (the QA stage), and the bits already there move one place back
- At the rising edge of RCLK (PIN 12), the contents of the shift register are copied all at once to the output
  latch. Until RCLK is pressed, QA to QH do not change however many SRCLK pulses are sent.
  Half-finished values during sending never appear on the LEDs: that is the value of the 74HC595, which separates shifting from output
- SRCLR̄ (PIN 10) is the clear input that sets the whole shift register to 0. It is active low (10-2), so
  it is tied to +5 V to disable it. OĒ (PIN 13) is the input that decides whether the outputs are driven; it is also
  active low, so it is tied to GND to keep the outputs always enabled
- LEDs are attached only to QA to QD (PIN 15, 1, 2, 3). Continuing the same way with QE to QH (PIN 4 to 7)
  would show all 8 bits (left out because Fig. 1 has no room)
- The 74HC595 in Fig. 1 is drawn as a box with the pins arranged by function (inputs on the left, outputs on the right, power at the top, GND at the bottom).
  The PIN numbers are written inside the box. So that the output wires do not cross, the LEDs are in the order QA, QB, QC, QD from the right
- The 74HC595 is a fast IC, so it also counts the contact bounce of a button (10-5) as clocks.
  One press can advance it by two or more bits. When the results do not match the table, suspect this.
  To make it reliable, add the debounce circuit of 10-9 to SRCLK and RCLK

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/breadboard/06-shift-register.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Breadboard, 74HC595 (DIO0-2 in, DIO3-6 QA-QD)
board: full
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND, DIO6, DIO5, DIO4, DIO3, DIO0, DIO1, DIO2]
  U1: dip16 @ e34 74HC595
  RA: resistor c35 c32 330
  DA: led b32(A) b29(K) red i=9.1mA vf=2.0V
  RB: resistor c27 c24 330
  DB: led b24(A) b21(K) red i=9.1mA vf=2.0V
  RC: resistor c19 c16 330
  DC: led b16(A) b13(K) red i=9.1mA vf=2.0V
  RD: resistor c11 c8 330
  DD: led b8(A) b5(K) red i=9.1mA vf=2.0V
  SER: switch h44 h47
  RpdS: resistor i44 i41 10k
  SRCLK: button @ e50
  RpdCLK: resistor c52 c55 10k
  RCLK: button @ e56
  RpdRCLK: resistor c56 c59 10k cap=right
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - -t1 -- -b1 black
  - +t3 -- +b3 red
  - a34 -- +t34 red
  - a40 -- +t40 red
  - a37 -- -t37 black
  - j41 -- -b41 black
  - g34 -- g27 orange
  - g27 -- e27 orange
  - h35 -- h19 orange
  - h19 -- e19 orange
  - i36 -- i11 orange
  - i11 -- e11 orange
  - a29 -- -t29 black
  - a21 -- -t21 black
  - a13 -- -t13 black
  - a5 -- -t5 black
  - d36 -- d44 yellow
  - d44 -- g44 yellow
  - c39 -- c50 yellow
  - b38 -- b56 yellow
  - j47 -- +b47 red
  - j50 -- +b50 red
  - j56 -- +b56 red
  - a55 -- -t55 black
  - a59 -- -t59 black
  - AD.DIO6 -- a11 green
  - AD.DIO5 -- a19 green
  - AD.DIO4 -- a27 green
  - AD.DIO3 -- a35 green
  - AD.DIO0 -- a44 blue
  - AD.DIO1 -- a50 blue
  - AD.DIO2 -- a56 blue
```

</details>

- The breadboard is a full-size one. The current stays well within the breadboard limits of 200 mA per hole and 500 mA for the whole breadboard (see the Parts section below)
- U1 (74HC595) occupies columns 34 to 41. PIN 1 (QB) is at the lower left and PIN 16 (VCC) at the upper left. VCC and SRCLR go to +5 V, GND and OE to GND.
  For the outputs, QB, QC and QD (PIN 1 to 3) in the lower row are led to the left by orange wires and carried to the LED columns at the top. QA (PIN 15) goes straight from the upper row to its LED
- The inputs run to the right on yellow wires. SER (PIN 14) goes to the switch SER at column 44, SRCLK (PIN 11) to the button at column 50, and RCLK (PIN 12) to the button at column 56.
  The lower pin of each button goes to +5 V and the upper pin to the signal and a 10 kΩ pull-down, so pressing it gives a 1
- The AD3 is placed at the top. V+ (red) goes to +5 V and GND (black) to GND. DIO0 to 2 (blue) are SER, SRCLK and RCLK; DIO3 to 6 (green) go to the columns of QA to QD
- While the signals come in from DIO0 to 2 of the AD3, do not touch the buttons or the switch (pressing one connects a DIO straight to +5 V)

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | 8-bit shift register | 74HC595 (DIP-16) |
| DA to DD | LED (red) | 5 mm, V<sub>F</sub> about 2.0 V |
| RA to RD | resistor (1/4 W), LED current limiting | 330 Ω × 4 |
| RpdS, RpdCLK, RpdRCLK | resistor (1/4 W), pull-down | 10 kΩ × 3 |
| SER | slide switch | 1 |
| SRCLK, RCLK | tactile switch | 2 |
| — | power supply, signal source, instruments | Analog Discovery 3 (see Instrument settings below) |

Current estimate. One LED takes (5 V − 2.0 V) ÷ 330 Ω ≈ 9.1 mA (an upper-limit calculated value, assuming the 74HC output does not drop).
Four LEDs take 36 mA, the pull-downs 0.5 mA each or 1.5 mA for three, and the IC itself a few µA, so the total is under 40 mA.
This is within the guide for Supplies of the AD3 on USB power (1 W for both rails, 200 mA at 5 V) and within the breadboard limits.

## Instrument settings

The instruments are Supplies (+5 V), Patterns (the signal source for SER, SRCLK and RCLK) and Logic (to watch QA to QD) on the AD3. Pressing buttons by hand gives uneven intervals,
and the order in which the bits advance one by one cannot be frozen. So Patterns sends the clocks and Logic watches all 7 lines at once.
This circuit moves in time and only whether each level is 0 or 1 matters, so a logic analyzer screen is used rather than an oscilloscope.

| Item | Value |
| --- | --- |
| Supplies | V+ at 5 V, turn on Master Enable |
| Patterns | DIO0 (SER) = always 1, DIO1 (SRCLK) = Clock 500 Hz, Duty 25%, DIO2 (RCLK) = a pulse that is 1 for only 0.5 ms, 1 ms after SRCLK (period 2 ms) |
| Logic | Show DIO0 to 6. Group DIO3 to 6 into one bus (QD QC QB QA, binary). Sampling 100 kHz, time 0.8 ms/div (8 ms in all) |
| Trigger | Rising edge of DIO1 (SRCLK), at time 0 |
| Cursors | X1 = 2.75 ms (after the second SRCLK, before RCLK), X2 = 7.75 ms (after the fourth RCLK) |

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/10-logic/logic/06-shift-register.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 SRCLK, RCLK 4 times, ones fill from QA (calc.)
device: ad3
time: 800us/div
sample: 100kHz
signals:
  SER:   dio0 high
  SRCLK: dio1 clock 500Hz duty 25%
  RCLK:  dio2 edges 0s=0 1ms=1 1.5ms=0 3ms=1 3.5ms=0 5ms=1 5.5ms=0 7ms=1 7.5ms=0
  QA:    dio3 edges 0s=0 1ms=1
  QB:    dio4 edges 0s=0 3ms=1
  QC:    dio5 edges 0s=0 5ms=1
  QD:    dio6 edges 0s=0 7ms=1
buses:
  Q: QD QC QB QA bin
cursors: [2.75ms, 7.75ms]
trigger: SRCLK rising at 0s
```

</details>

- Fig. 3 is an ideal waveform made by calculation, not a measurement (the output delay is a few tens of ns and cannot be seen on this time axis). SRCLK rises at 0, 2, 4 and 6 ms,
  and RCLK rises 1 ms later, at 1, 3, 5 and 7 ms
- At cursor X1 (2.75 ms), SRCLK has been sent twice but RCLK only once, so Q stays at 0001. Only what has been latched appears on the LEDs
- At cursor X2 (7.75 ms), after the fourth latch, Q = 1111. The staircase in which QA becomes 1 at 1 ms, QB at 3 ms, QC at 5 ms and QD at 7 ms matches the 4 rows of the table in "Values to check" below

## Values to check

An example that sets SER to 1 (switch closed), presses SRCLK once, releases it and then presses RCLK
once, and repeats this 4 times. SER is assumed to stay at 1 every time (the switch stays closed).

| Action | Shift register contents (newest on the left) | QA QB QC QD after RCLK |
| --- | --- | --- |
| Start | 0000 | 0 0 0 0 |
| 1st SRCLK → RCLK | 1000 | **1** 0 0 0 |
| 2nd SRCLK → RCLK | 1100 | **1 1** 0 0 |
| 3rd SRCLK → RCLK | 1110 | **1 1 1** 0 |
| 4th SRCLK → RCLK | 1111 | **1 1 1 1** |

If SER is opened (0) partway and SRCLK is pressed, a 0 enters the head of the shift register and
the older bits move one place back. Pressing RCLK puts that sequence on the LEDs.
After 8 SRCLK pulses, the first bit sent in reaches the last stage (QH, PIN 7). The same value
also appears on QH' (PIN 9, the serial output that passes it to the next IC). Connect this to SER of the next 74HC595
and you can keep sending 16 bits, 24 bits and so on. On the 9th SRCLK, that bit is pushed out of this register and lost.

## Verification with LTspice

In `sim/06-shift-register.cir`, the 74HC595 is represented by 4 stages (shift register) + 4 stages (storage) of D-FFs made of 6 NAND gates each. SRCLK → RCLK was applied 4 times with SER = 1, then once more with SER = 0.

<details><summary>Results table</summary>

| Action | QA QB QC QD (text) | QA QB QC QD (LTspice) | Verdict |
| --- | --- | --- | --- |
| 1st SRCLK → RCLK | 1 0 0 0 | 1 0 0 0 | Agrees |
| 2nd | 1 1 0 0 | 1 1 0 0 | Agrees |
| 3rd | 1 1 1 0 | 1 1 1 0 | Agrees |
| 4th | 1 1 1 1 | 1 1 1 1 | Agrees |
| 5th with SER = 0 | a 0 enters the head and the older bits move back | 0 1 1 1 | Agrees |

</details>

## Sources

Original work.

See also: [Texas Instruments SN74HC595 datasheet](https://www.ti.com/lit/ds/symlink/sn74hc595.pdf), [Shift register (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/シフトレジスタ)
