---
book: etc
chapter: 2
id: 2-6
title: Seconds counter — two 74HC163 ICs count 00 to 59 and give a carry to the minutes
tier: 300
source: 自作
board: BB
ja: 5079291b8bfaa908a666e85b61a8e4a0d16dd542
---

# 2-6 Seconds counter — two 74HC163 ICs count 00 to 59 and give a carry to the minutes

> [!WARNING]
> **This exercise has not yet been verified with a real circuit.** The schematic, wiring diagrams, waveforms and numbers were made from the design by calculation and estimate, not built and measured.

It counts the one-second TICK of [05-oscillator.md](05-oscillator.md) (2-5) to make the seconds 00 to 59.
Two 74HC163 ICs (4-bit synchronous counters) are used; the ones digit wraps around at 0 to 9 and the tens digit at 0 to 5.
At the clock where 59 becomes 00 it puts out **ENMU** (the signal that advances the ones digit of the minutes). The minute and hour counters repeat the same shape,
and the whole becomes a clock in [07-clock.md](07-clock.md) (2-7). What is new in this exercise is **the wraparound and carry of synchronous counters**.

## Wraparound and carry — all made with LOAD

When LOAD is L, the 74HC163 loads its data inputs at the rising clock edge, regardless of the enables.
So both the wraparound (seconds 59 → 00 and so on) and the reset (on the hour and when setting) are **made with LOAD**. All the data inputs are GND, so it always loads 0.

- Wraparound: when "the digit is at its maximum and enabled", LOAD goes L and 0 is loaded.
- Reset (on the hour and when setting): RS (ACC or SET) also pulls the same LOAD L.

When building this exercise alone, connect RS to GND.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/circuit/06-seconds.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Seconds counter (unit 2)
parts:
  U21: ic 12,8 74HC163
  GND1: ground 8.4,6.5 r90
  TICK: port 8.4,8.75 in
  CLK: port 8.4,9.5 in
  VCC: vcc 11.5,4.6 5V
  LDSU: port 15.6,5.7 in
  GND2: ground 12,10.6
  SU0: port 15.6,7 out
  SU1: port 15.6,7.5 out
  SU2: port 15.6,8 out
  SU3: port 15.6,8.5 out
  U22: ic 12,19 74HC163
  GND3: ground 8.4,17.5 r90
  ENST: port 8.4,19.75 in
  CLK: port 8.4,20.5 in
  VCC: vcc 11.5,15.6 5V
  LDST: port 15.6,16.7 in
  GND4: ground 12,21.6
  ST0: port 15.6,18 out
  ST1: port 15.6,18.5 out
  ST2: port 15.6,19 out
  ST3: port 15.6,19.5 out
  U33A: and 23,6
  SU3: port 19.5,5.25 in
  SU0: port 19.5,6.75 in
  SU9: port 26,6 out
  U33B: and 23,9.4
  SU9: port 19.5,8.65 in
  TICK: port 19.5,10.15 in
  ENST: port 26,9.4 out
  U42A: nor 23,12.8
  RS: port 19.5,12.05 in
  ENST: port 19.5,13.55 in
  LDSU: port 26,12.8 out
  U33C: and 23,17
  ST2: port 19.5,16.25 in
  ST0: port 19.5,17.75 in
  ST5: port 26,17 out
  U33D: and 23,20.4
  ST5: port 19.5,19.65 in
  ENST: port 19.5,21.15 in
  ENMU: port 26,20.4 out
  U42B: nor 23,23.8
  RS: port 19.5,23.05 in
  ENMU: port 19.5,24.55 in
  LDST: port 26,23.8 out
wires:
  - U21.A -| 9.5,6.5
  - U21.B -| 9.5,7
  - U21.C -| 9.5,7.5
  - U21.D -| 9.5,8
  - 9.5,6.5 -- 9.5,7
  - 9.5,7 -- 9.5,7.5
  - 9.5,7.5 -- 9.5,8
  - 9.5,6.5 -- 8.4,6.5
  - U21.ENP -| 9.5,8.5
  - U21.ENT -| 9.5,9
  - 9.5,8.5 -- 9.5,8.75
  - 9.5,8.75 -- 9.5,9
  - 9.5,8.75 -- 8.4,8.75
  - U21.CLK -| 8.4,9.5
  - 11.5,5.2 -| U21.VCC
  - 12,5.2 -| U21.CLR
  - 11.5,5.2 -- 12,5.2
  - 11.5,5.2 -- 11.5,4.6
  - U21.LOAD |- 15.6,5.7
  - 12,10.6 -| U21.GND
  - U21.QA -| 15.6,7
  - U21.QB -| 15.6,7.5
  - U21.QC -| 15.6,8
  - U21.QD -| 15.6,8.5
  - U22.A -| 9.5,17.5
  - U22.B -| 9.5,18
  - U22.C -| 9.5,18.5
  - U22.D -| 9.5,19
  - 9.5,17.5 -- 9.5,18
  - 9.5,18 -- 9.5,18.5
  - 9.5,18.5 -- 9.5,19
  - 9.5,17.5 -- 8.4,17.5
  - U22.ENP -| 9.5,19.5
  - U22.ENT -| 9.5,20
  - 9.5,19.5 -- 9.5,19.75
  - 9.5,19.75 -- 9.5,20
  - 9.5,19.75 -- 8.4,19.75
  - U22.CLK -| 8.4,20.5
  - 11.5,16.2 -| U22.VCC
  - 12,16.2 -| U22.CLR
  - 11.5,16.2 -- 12,16.2
  - 11.5,16.2 -- 11.5,15.6
  - U22.LOAD |- 15.6,16.7
  - 12,21.6 -| U22.GND
  - U22.QA -| 15.6,18
  - U22.QB -| 15.6,18.5
  - U22.QC -| 15.6,19
  - U22.QD -| 15.6,19.5
  - 19.5,5.25 |- U33A.a
  - 19.5,6.75 |- U33A.b
  - U33A.out -- 26,6
  - 19.5,8.65 |- U33B.a
  - 19.5,10.15 |- U33B.b
  - U33B.out -- 26,9.4
  - 19.5,12.05 |- U42A.a
  - 19.5,13.55 |- U42A.b
  - U42A.out -- 26,12.8
  - 19.5,16.25 |- U33C.a
  - 19.5,17.75 |- U33C.b
  - U33C.out -- 26,17
  - 19.5,19.65 |- U33D.a
  - 19.5,21.15 |- U33D.b
  - U33D.out -- 26,20.4
  - 19.5,23.05 |- U42B.a
  - 19.5,24.55 |- U42B.b
  - U42B.out -- 26,23.8
notes:
  - text 13.5,4.1 small left: U21 74HC163 (seconds, ones)
  - text 13.5,15.1 small left: U22 74HC163 (seconds, tens)
  - text 21.9,5.4 tiny center: "1"
  - text 21.9,6.6 tiny center: "2"
  - text 23.7,5.6 tiny center: "3"
  - text 21.9,8.8 tiny center: "4"
  - text 21.9,10 tiny center: "5"
  - text 23.7,9 tiny center: "6"
  - text 21.9,12.2 tiny center: "2"
  - text 21.9,13.4 tiny center: "3"
  - text 23.7,12.4 tiny center: "1"
  - text 21.9,16.4 tiny center: "9"
  - text 21.9,17.6 tiny center: "10"
  - text 23.7,16.6 tiny center: "8"
  - text 21.9,19.8 tiny center: "12"
  - text 21.9,21 tiny center: "13"
  - text 23.7,20 tiny center: "11"
  - text 21.9,23.2 tiny center: "5"
  - text 21.9,24.4 tiny center: "6"
  - text 23.7,23.4 tiny center: "4"
  - text 3,27.5 small left: 74HC08 and 74HC02 have PIN 14 +5V, PIN 7 GND
style:
  pitch: 1
```

</details>

- U33A means the ones digit of the seconds is 9 (SU3 and SU0). U33B means TICK has come at 9 (ENST), which advances the tens digit by one. At the same time U42A makes the ones digit load 0 (LDSU is L).
- U33C means the tens digit is 5. U33D means ENST has come at 5 (ENMU), which advances the ones digit of the minutes by one. U42B makes the tens digit load 0.
- The ones digit counts on TICK, the tens digit on ENST; the data inputs of both are GND.
- **RS comes from the window check of 2-7** (it returns the seconds to 00 on the hour and when setting). When building this exercise alone, connect RS to GND.

## Wiring diagram

The only frequency on the breadboard is the 8 Hz clock, within the rough guide of 3 MHz or less. The current is only the quiescent current of the logic, a few mA or less (estimate).
The four ICs are all wired to one another, and drawn on one board the wires overlap and cannot be followed, so it is split over **two half boards: the counter board (Fig. 2) and the gate board (Fig. 3)**.
Wires between the boards are passed by the names of the box terminals (join the same names). Insert 0.1 µF beside the supply of each IC (not drawn in the figure).

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/breadboard/06-seconds-1.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Seconds counter, two 74HC163 (ones, tens)
board: half
parts:
  PS:
    type: device
    at: top
    label: Power 5V
    pins: [+5V, GND]
  AT1:
    type: device
    at: top
    label: AD3 (Logic)
    pins: [DIO1, DIO2, DIO3, DIO4]
  OT:
    type: device
    at: top
    label: From 2-5
    pins: [TICK]
  GT1:
    type: device
    at: top
    label: To Fig. 3
    pins: [LDSU, SU0, SU3]
  AT2:
    type: device
    at: top
    label: AD3 (Logic)
    pins: [DIO5, DIO6, DIO7]
  GT2:
    type: device
    at: top
    label: To Fig. 3
    pins: [ENST, LDST, ST0, ST2]
  OB:
    type: device
    at: bottom
    label: From 2-5 board
    pins: [CLK, TICK]
  GB:
    type: device
    at: bottom
    label: Gate board (Fig. 3)
    pins: [ENST]
  U21: dip16 @ e3 74HC163
  U22: dip16 @ e17 74HC163
wires:
  - PS.+5V -- +t1 red
  - PS.GND -- -t1 black
  - +t28 -- +b28 red
  - -t29 -- -b29 black
  - a3 -- +t3 red
  - j3 -- +b3 red
  - j5 -- -b5 black
  - j6 -- -b6 black
  - j7 -- -b7 black
  - j8 -- -b8 black
  - j10 -- -b10 black
  - a17 -- +t17 red
  - j17 -- +b17 red
  - j19 -- -b19 black
  - j20 -- -b20 black
  - j21 -- -b21 black
  - j22 -- -b22 black
  - j24 -- -b24 black
  - OB.CLK -- i4 white
  - OB.CLK -- i18 white
  - OB.TICK -- i9 green
  - AT1.DIO1 -- b5 yellow
  - AT1.DIO2 -- b6 yellow
  - AT1.DIO3 -- b7 yellow
  - AT1.DIO4 -- b8 yellow
  - OT.TICK -- b9 green
  - GT1.LDSU -- b10 purple
  - d5 -- d12 yellow
  - c8 -- c13 yellow
  - GT1.SU0 -- b12 yellow
  - GT1.SU3 -- b13 yellow
  - AT2.DIO5 -- b19 blue
  - AT2.DIO6 -- b20 blue
  - AT2.DIO7 -- b21 blue
  - GT2.ENST -- b23 orange
  - GT2.LDST -- b24 purple
  - d19 -- d25 blue
  - c21 -- c26 blue
  - GT2.ST0 -- b25 blue
  - GT2.ST2 -- b26 blue
  - GB.ENST -- i23 orange
```

</details>

- **Orientation of the 74HC163 ICs**: both have the notch on the left. U21 (ones digit) is in columns 3 to 10, U22 (tens digit) in columns 17 to 24.
  The upper row carries VCC, RCO, QA to QD, ENT and LOAD (pins 16 to 9), the lower row CLR, CLK, A to D, ENP and GND (pins 1 to 8)
- **Supply**: CLR and VCC to the + rail, A to D and GND to the − rail. The top and bottom rails are joined at the right end (columns 28 and 29)
- **Inputs**: CLK (white) of both comes from the board of 2-5. TICK (green) goes to both ENP (bottom) and ENT (top) of U21, ENST (orange) to both ENP and ENT of U22. LOAD (purple) comes from the gate board
- **Outputs**: QA to QD go to DIO1 to DIO7 of the AD3 (yellow = ones digit of the seconds, blue = tens digit). SU0, SU3, ST0 and ST2, which go to the gate board, are first moved to free columns with `d5` to `d12` and so on, so that two wires are not inserted in the same column as the AD3 wire

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/breadboard/06-seconds-2.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 3 Seconds gates, 74HC08, 74HC02 (carry, LOAD)
board: half
parts:
  PS:
    type: device
    at: top
    label: Power 5V
    pins: [+5V, GND]
  CT:
    type: device
    at: top
    label: Counter board (Fig. 2)
    pins: [ST0, ST2]
  CB:
    type: device
    at: bottom
    label: Counter board (Fig. 2)
    pins: [SU3, SU0, ENST, LDSU, LDST]
  OB:
    type: device
    at: bottom
    label: From 2-5 board
    pins: [TICK]
  NB:
    type: device
    at: bottom
    label: 2-7 board, AD3
    pins: [RS, ENMU, DIO8]
  U33: dip14 @ e3 74HC08
  U42: dip14 @ e14 74HC02
wires:
  - PS.+5V -- +t1 red
  - PS.GND -- -t1 black
  - +t28 -- +b28 red
  - -t29 -- -b29 black
  - a3 -- +t3 red
  - j9 -- -b9 black
  - a14 -- +t14 red
  - j20 -- -b20 black
  - a16 -- -t16 black
  - a17 -- -t17 black
  - a19 -- -t19 black
  - a20 -- -t20 black
  - CB.SU3 -- j3 yellow
  - CB.SU0 -- j4 yellow
  - OB.TICK -- j7 green
  - h5 -- h6 yellow
  - g8 -- g11 orange
  - e11 -- f11 orange
  - c11 -- c4 orange
  - h8 -- h16 orange
  - CB.ENST -- i8 orange
  - CB.ENST -- j8 orange
  - CT.ST0 -- b7 blue
  - CT.ST2 -- b8 blue
  - d9 -- d5 blue
  - a6 -- a12 gray
  - e12 -- f12 gray
  - g12 -- g19 gray
  - CB.LDSU -- j14 purple
  - NB.RS -- j15 brown
  - CB.LDST -- j17 purple
  - NB.RS -- j18 brown
  - NB.ENMU -- h19 gray
  - NB.DIO8 -- j19 gray
```

</details>

- **Orientation of the ICs**: U33 (74HC08) is in columns 3 to 9, U42 (74HC02) in columns 14 to 20. Both have the notch on the left
- **Carry**: SU9 (1Y of U33) goes to 2A by `h5` to `h6`. ENST (2Y of U33, bottom of column 8) goes to 4B (top) by `g8` to `g11`, `e11` to `f11` across the gap and `c11` to `c4`, and to 1B of U42 by `h8` to `h16`.
  ST5 (3Y of U33) goes to 4A by `d9` to `d5`. ENMU (4Y of U33, top of column 6) goes to 2B of U42 by `a6` to `a12`, `e12` to `f12` and `g12` to `g19`
- **LOAD**: 1Y (LDSU) and 2Y (LDST) of U42 go to the counter board. RS comes from the board of 2-7 (GND for this exercise alone)
- C and D of U42 (PIN 8, 9, 11, 12) are used by the minute counter of 2-7. In this exercise, connect them to the − rail (remove them in 2-7)

| Wire name | Schematic | Breadboard |
| --- | --- | --- |
| CLK, TICK | from 2-5 | `i4` `i18` (CLK), `i9` `b9` (TICK) of Fig. 2. `j7` (TICK) of Fig. 3 |
| SU0, SU3 | QA, QD of U21 → 1B, 1A of U33 | `b12` `b13` of Fig. 2 → `j4` `j3` of Fig. 3 |
| ST0, ST2 | QA, QC of U22 → 3B, 3A of U33 | `b25` `b26` of Fig. 2 → `b7` `b8` of Fig. 3 |
| ENST | 2Y of U33 → ENP, ENT of U22, 4B of U33, 1B of U42 | `i8` `j8` of Fig. 3 → `i23` `b23` of Fig. 2 |
| LDSU, LDST | 1Y, 2Y of U42 → LOAD of U21, U22 | `j14` `j17` of Fig. 3 → `b10` `b24` of Fig. 2 |
| ENMU | 4Y of U33 → 2B of U42, the minutes of 2-7 | `h19` of Fig. 3 (to 2-7), `j19` (DIO8 of the AD3) |

## Instrument settings

The instrument is the logic analyzer (Logic) of the Analog Discovery 3 (AD3). The seconds digits are logic signals, so look at the sequence of highs and lows and their times, not the shape of the voltage
(this exercise has no oscilloscope figure. See the clock waveform in Fig. 4 of 2-5).

| Instrument | Setting |
| --- | --- |
| Supplies | V+ at 5 V |
| Logic | DIO0 = CLK, DIO1 to DIO4 = SU0 to SU3, DIO5 to DIO7 = ST0 to ST2, DIO8 = ENMU. Sampling 1 kHz, trigger on the rising edge of ENMU |

## Instrument screen

The next figure is **the expected screen calculated from the design**, not measured.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/logic/06-seconds.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 Seconds 59 to 00, ENMU carry (calc.)
device: ad3
window: 5s
sample: 1kHz
signals:
  CLK: dio0 clock 8Hz
  TICK: pattern 00000001 bit 125ms repeat
  SU: dio1..dio4 counter on CLK rising sequence 7 7 7 7 7 7 7 7 8 8 8 8 8 8 8 8 9 9 9 9 9 9 9 9 0 0 0 0 0 0 0 0 1 1 1 1 1 1 1 1 2
  ST: dio5..dio7 counter on CLK rising sequence 5 5 5 5 5 5 5 5 5 5 5 5 5 5 5 5 5 5 5 5 5 5 5 5 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
  ENMU: dio8 edges 0s=0 2.875s=1 3s=0
buses:
  Sec1: SU3..SU0 dec
  Sec10: ST2..ST0 dec
cursors: [2.9375s, 3.46875s]
trigger: ENMU rising
```

</details>

The seconds go from 59 to 00, and ENMU gives the carry to the minutes.

## Values to check

Readings of Fig. 4 (calculated). Check them with the logic analyzer.

| Where to look | Value to check | Reading by check |
| --- | --- | --- |
| sequence of the ones digit of the seconds (Sec1) | 7 → 8 → 9 → 0 → 1, one per second | 7@0 s, 8@1 s, 9@2 s, 0@3 s, 1@4 s |
| H length of ENMU | 0.125 seconds (one clock). The clock where the seconds are 59 and TICK is H | ENMU of Fig. 4 (2.875 to 3 s) |
| cursor X1 (2.938 s, just before the carry) | seconds 59, ENMU H | Sec1 9, Sec10 5, ENMU 1 |
| cursor X2 (3.469 s, after the carry) | seconds 00, ENMU L | Sec1 0, Sec10 0, ENMU 0 |

- The digits change only at the rising edge of CLK after the one clock in which TICK was H. In the clock where ENMU is H, the seconds go from 59 to 00. In 2-7, the ones digit of the minutes goes +1 at the same clock.

## Parts

| Part | Quantity | Note |
| --- | --- | --- |
| 74HC163 | 2 | U21 (ones digit of the seconds), U22 (tens digit) |
| 74HC08 | 1 | U33 (2-input AND, four gates) |
| 74HC02 | 1 | U42 (2-input NOR). Two gates are used in this exercise |
| 0.1 µF ceramic capacitor | 4 | beside the supply of each IC |
| breadboard | 2 | half |

## Verification with LTspice

This exercise is about the logic of synchronous counters and gates, with no analog circuit to calculate. It is out of scope for SPICE (the digit sequence was checked by the readings of `logic-fence check` for Fig. 4).

## Sources

Original work. See also: [TI SN74HC163 datasheet (SCLS298D)](https://www.ti.com/lit/ds/symlink/sn74hc163.pdf),
[TI SN74HC08 datasheet (SCLS081J)](https://www.ti.com/lit/ds/symlink/sn74hc08.pdf),
[TI SN74HC02 datasheet (SCLS076G)](https://www.ti.com/lit/ds/symlink/sn74hc02.pdf).
