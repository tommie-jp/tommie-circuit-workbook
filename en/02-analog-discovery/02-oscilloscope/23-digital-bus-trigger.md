---
book: analog-discovery
chapter: 2
id: 2-23
title: Triggering on digital channels (a bus value)
tier: 200
source: 自作
board: BB
ja: 12501f9e46547ba4dec88bbe5205ca62d8d9d443
---

# 2-23 Triggering on digital channels (a bus value)

Besides its two analog channels, Scope can add digital channels (DIO) and line them up on the same time axis (the MSO of
2-8). The added digital channels **can also be the trigger source**. In 7-7 the Logic instrument used a bus value as the
condition; here **the Scope trigger is set to a combination of DIO values (a bus) to catch the analog waveform at that moment**.

The subject is the 4-bit counter 74HC393 and a simple D/A conversion that combines its outputs into one voltage with four
resistors (a binary-weighted resistor DAC). CH1 shows a staircase from 0 to 3.3 V, and DIO0 to DIO3 show the "number" of
the step. Trigger on "the moment the number becomes 15", and the top step of the staircase stops at the same place every
time. Triggering on the CH1 level could give the same picture, but only because the step voltages are known; in a circuit
whose number cannot be decided from an analog value (such as a pair of address and data), only the bus value can aim at it.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/circuit/23-digital-bus-trigger.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 4 bits of 74HC393 to one voltage by resistor weights
parts:
  W1: square 2,6 2,8 1.65 l=$\mathrm{W1}$
  G1: ground 2,8
  U1: ic 8,6 74HC393
  VCC: vcc 8,2.5 3.3V
  G2: ground 6,9.5
  G3: ground 7.5,9.5
  RD: resistor 11,8 11,10 10k
  RC: resistor 13,8 13,10 20k
  RB: resistor 15,8 15,10 39k
  RA: resistor 17,8 17,10 82k
  DIO3: port 12,7 out
  DIO2: port 14,7 out
  DIO1: port 16,7 out
  DIO0: port 18,7 out
  M1: voltmeter 19.5,10 19.5,12 l=$\mathrm{CH1}$
  G4: ground 19.5,12
wires:
  - 2,6 -| U1.1CLK
  - U1.2CLK -| 6,9.5
  - U1.VCC |- 8,2.5
  - U1.GND |- 7.5,9
  - U1.1CLR -| 8,9
  - U1.2CLR -| 8.5,9
  - 7.5,9 -- 8,9 -- 8.5,9
  - 7.5,9 -- 7.5,9.5
  - U1.1QD -| 11,7
  - 11,7 -- 11,8
  - U1.1QC -| 13,7
  - 13,7 -- 13,8
  - U1.1QB -| 15,7
  - 15,7 -- 15,8
  - U1.1QA -| 17,7
  - 17,7 -- 17,8
  - 11,7 -- 12,7
  - 13,7 -- 14,7
  - 15,7 -- 16,7
  - 17,7 -- 18,7
  - 11,10 -- 13,10 -- 15,10 -- 17,10 -- 19.5,10
style:
  grid: on
```

</details>

- W1 (a 1 kHz square wave from 0 to 3.3 V; the 1.65 V in the figure is the amplitude, and the offset is also 1.65 V) goes to
  1CLK of the 74HC393. 1CLR is at GND (keeps counting). The 74HC393 is a 4-bit binary counter that **advances by one on the
  falling edge of CLK**, and 1QA is the least significant bit
- The unused second counter has 2CLK and 2CLR tied to GND (do not leave CMOS inputs floating)
- 1QA to 1QD go straight to DIO0 to DIO3 (the arrows in the figure). The same four lines are combined at OUT through resistors RA to RD, and CH1 watches OUT
- Set V+ of the Supplies to 3.3 V for the power supply. The DIO inputs are 3.3 V CMOS, so the counter also runs at 3.3 V to match the H voltage (the same reason as in 7-7)

**Binary-weighted resistor DAC**: The voltage of OUT approaches 3.3 V by the sum of the reciprocals (conductances) of the
resistors of the H bits divided by the sum over all of them. With RD (1QD, the most significant bit) 10 kΩ, RC 20 kΩ,
RB 40 kΩ and RA 80 kΩ, the weights are exactly 8 : 4 : 2 : 1, and for number n, OUT = 3.3 V × n / 15. 40 kΩ and 80 kΩ are
not in E24, so they are rounded to the nearest 39 kΩ and 82 kΩ, and the expected values are recalculated with these
("Values to check"). The resistance seen from OUT is the four in parallel, 5.3 kΩ. The 1 MΩ of CH1 lowers it by 0.5 %.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/breadboard/23-digital-bus-trigger.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 74HC393 and 4 weight resistors with AD3
board: half
parts:
  U1: dip14 @ e12 74HC393
  RA: resistor g14 g6 82k cap=above
  RB: resistor h15 h6 39k cap=below:0,1
  RC: resistor g16 g24 20k cap=above
  RD: resistor h17 h24 10k cap=below:0,1
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [V+, GND, W1, DIO0, DIO1, DIO2, DIO3, 1+, 1-]
wires:
  - AD.V+ -- +b8 red
  - AD.GND -- -b9 black
  - +b2 -- +t2 red
  - -b3 -- -t3 black
  - a12 -- +t12 red
  - a13 -- -t13 black
  - a14 -- -t14 black
  - j13 -- -b13 black
  - j18 -- -b18 black
  - i6 -- i24 blue
  - AD.W1 -- j12 yellow
  - AD.DIO0 -- j14 green
  - AD.DIO1 -- j15 green
  - AD.DIO2 -- j16 green
  - AD.DIO3 -- j17 green
  - AD.1+ -- j24 orange
  - AD.1- -- -b26 black
```

</details>

U1 (74HC393) occupies columns 12 to 18. Pin 1 (1CLK) is f12 at the lower left, and 1CLK, 1CLR, 1QA to 1QD and GND line up
in the lower block. The four counter outputs are in adjacent columns, so the resistors are split left and right: RA and RB
of 1QA and 1QB go to column 6 on the left, and RC and RD of 1QC and 1QD go to column 24 on the right. Columns 6 and 24 are
joined by the blue wire in row i, and column 24 is OUT (1+ of CH1). DIO0 to DIO3 plug into row j of columns 14 to 17 from
below. In the upper block, VCC (e12) goes to the + rail and 2CLK and 2CLR go to the − rail. The top and bottom rails are joined at columns 2 and 3.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 3.3 V, Master Enable |
| Wavegen (W1) | Square wave, 1 kHz, amplitude 1.65 V, offset 1.65 V (0 to 3.3 V) |
| Scope (CH1) | DC, 500 mV/div, Time 2 ms/div (one round of the staircase, 16 ms, fits on one screen) |
| Scope digital channels | Add DIO0 to DIO3 and group the four into a Bus (DIO3 is the most significant bit, decimal display) |
| Trigger | Set the source to Digital and the condition to Bus = 15 (DIO0 to DIO3 all H). Mode is Normal |

How to add digital channels and how to write the trigger condition look different between WaveForms versions (rough guide;
the add field in the Channels of Scope and the Source of Trigger). The condition may be a row of "H, L, rising, falling,
either" per bit; in that case choosing H for all four means the same thing.

Fig. 3 is the screen CH1 should show, and Fig. 4 shows the digital channels at the same moment (on the Scope screen the
digital channels line up below CH1; here they are drawn separately). For drawing, the trigger of Fig. 3 is the rising edge
of CH1 at 3.2 V. CH1 crosses 3.2 V upward only at one place, 14→15, so the picture is the same as triggering on Bus = 15.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/scope/23-digital-bus-trigger.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CH1 at bus 15, 3.30 V at 0 ms, 0 V 1 ms later
time: 2ms/div
trigger: ch1 rising 3.2V
ch1: {wave: "= 3.3V * (0.0649 * step(sin(2 * pi * 500Hz * t)) + 0.1365 * step(cos(2 * pi * 250Hz * t)) + 0.2662 * step(sin(pi / 4 - 2 * pi * 125Hz * t)) + 0.5324 * step(sin(pi / 8 - 2 * pi * 62.5Hz * t)))", range: 500mV/div, position: -3div}
cursors: [-0.5ms, 0.5ms]
measure: [vmax, vmin, period]
```

</details>

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/02-oscilloscope/logic/23-digital-bus-trigger.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 DIO0 to DIO3 and the bus value (MSB is DIO3)
device: ad3
time: 2ms/div
start: 0.5ms
axis: ms
signals:
  CLK: clock 1kHz
  Q: dio0..dio3 counter on CLK falling start 5 wrap 16
buses:
  Bus: Q3..Q0 dec
cursors: [10ms, 11ms]
trigger: Q0 rising at 10.5ms
```

</details>

The horizontal axis of Fig. 4 is the time from the left edge of the window, and t = 0 of Fig. 3 corresponds to 10.5 ms in
Fig. 4 (the T mark). Cursors X1 and X2 in both Fig. 3 and Fig. 4 are 0.5 ms before and 0.5 ms after the trigger (numbers 14 and 15).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Dual 4-bit binary counter | 74HC393 (DIP14) |
| RD | Resistor (1/4 W) | 10 kΩ (1QD, weight 8) |
| RC | Resistor (1/4 W) | 20 kΩ (1QC, weight 4) |
| RB | Resistor (1/4 W) | 39 kΩ (1QB, weight 2; 40 kΩ rounded to E24) |
| RA | Resistor (1/4 W) | 82 kΩ (1QA, weight 1; 80 kΩ rounded to E24) |
| — | Power supply | V+ of the Analog Discovery 3 (3.3 V; not 5 V, because the DIO inputs are 3.3 V) |

The current through a resistor is at most 3.3 V / 10 kΩ = 0.33 mA and the power about 1 mW, far below half of 1/4 W.

## Values to check

Calculated values. OUT = 3.3 V × (n<sub>A</sub>/82 kΩ + n<sub>B</sub>/39 kΩ + n<sub>C</sub>/20 kΩ + n<sub>D</sub>/10 kΩ) ÷ (1/82 kΩ + 1/39 kΩ + 1/20 kΩ + 1/10 kΩ)
(n<sub>A</sub> and the others are 0 or 1 for each bit).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| CH1 just before the trigger (number 14) | 3.09 V (ideal 3.3 × 14/15 = 3.08 V) | even with rounded resistors the error is less than a tenth of one step (0.22 V) |
| CH1 just after the trigger (number 15) | 3.30 V (3.28 V with the 1 MΩ of CH1) | the top step stops at t = 0 every time |
| height of one step | about 0.21 to 0.24 V (ideal 0.22 V) | because RB of weight 2 is rounded to 39 kΩ, only the steps where 1QB changes are slightly taller |
| step from number 7 to 8 | 1.54 V → 1.76 V | a step where all four change at once also rises by just one step (monotonically increasing) |
| period of the staircase | 16 ms (16 clocks of 1 kHz) | the trigger comes once every 16 ms. Making Time faster does not change where it stops |
| trigger position and CLK | the trigger is just after the falling edge of W1 (a few tens of ns late) | the 74HC393 counts on the falling edge, typically 15 ns from CLK to QA (at 4.5 V; longer at 3.3 V) |

**Be careful in choosing the trigger value.** The 74HC393 is a ripple counter: a change of a lower bit moves the next bit.
From 7 (0111) to 8 (1000), QA, QB and QC go L in turn before QD goes H, and on the way the values 6, 4 and 0 appear for a
few ns each (the delays in the datasheet are typically 15 ns from CLK to QA and 32 ns to QD; at 4.5 V, 50 pF load).
**With Bus = 0 as the condition, the trigger can also fire on these intermediate zeros (at the changes 1→2, 3→4 and
7→8)** (rough guide; it depends on whether one falls between the 8 ns samples). That screen stops in the middle of the
staircase, and the display jumps now and then. 15 never appears as an intermediate value: it comes from 14 (1110) with
only QA changing, so using it as the condition does not trigger by mistake. A synchronous counter (such as the 74HC161)
changes its bits together, so this worry is small.

## Verification with LTspice

`sim/23-bus-trigger-dac.cir` makes the 4 bits of number n (0 to 15) ideal voltage sources of 0 V / 3.3 V (the output
resistance of the 74HC393 assumed to be 0), connects RA to RD and the 1 MΩ of CH1, and reads OUT with `.dc`. The counter
behavior and the trigger condition were checked by arithmetic.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| OUT at number 1 | 0.214 V | 0.213 V | Agrees |
| OUT at number 7 / 8 | 1.54 V / 1.76 V | 1.535 V / 1.748 V | Agrees (0.5 % lower because of the 1 MΩ) |
| OUT at number 14 | 3.09 V | 3.069 V | Agrees (same) |
| OUT at number 15 | 3.30 V (3.28 V with 1 MΩ) | 3.283 V | Agrees |

</details>

Arithmetic: the counter advances by one on each falling edge of 1 kHz, so 15 comes once every 16 ms and lasts just 1 ms.
This agrees with the readings of Fig. 3 (X1 3.09 V, X2 3.30 V, period 16.00 ms). The intermediate values were counted by
writing out the order in which the run of ones from the bottom turns to zeros on the change from n to n + 1 (0 appears on
the way at three places, 1→2, 3→4 and 7→8; 15 at none).

## Sources

Original work.

See also: [SN74HC393 datasheet (Texas Instruments)](https://www.ti.com/lit/ds/symlink/sn74hc393.pdf), [Digital-to-analog converter (Wikipedia)](https://en.wikipedia.org/wiki/Digital-to-analog_converter) (the Binary-weighted section)
