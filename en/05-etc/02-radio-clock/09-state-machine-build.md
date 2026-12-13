---
book: etc
chapter: 2
id: 2-9
title: Building the time-signal state machine on boards — wiring diagrams of the four units and testing with the AD3
tier: 300
source: 自作
board: [BB, PF]
ja: 0814a491d563781f613b7573c4cf7ef52fd366a8
---

# 2-9 Building the time-signal state machine on boards — wiring diagrams of the four units and testing with the AD3

> [!WARNING]
> **The wiring diagrams of this exercise (breadboard and perfboard) have not yet been verified with a real circuit.** The wiring copies the connections of the schematics and was compared through the check netlist, but has not been built and checked. The numbers (timing) were also made by calculation and simulation, and it is not certain that they work correctly.

The state machine circuit designed in [04-state-machine.md](04-state-machine.md) (2-4) is built on boards split into four units,
and only the state machine is tested with the Analog Discovery 3. The schematics (Figs. 4 to 7 of 2-4), the parts and the timing calculations (Figs. 1 to 3 of 2-4) are in 2-4
and are not repeated here. This exercise has no schematic — it would be a repeat of the schematics of 2-4.

## Wiring diagram

The four units are built one each on four full-size (63-column) breadboards. **The wiring copies the pin connections of the schematics (Figs. 4 to 7 of 2-4) onto the boards as they are**, and the check netlist was compared with the schematics.
Between boards, terminals with the same name are joined by wires. The supply (5 V) and GND are common to the four boards.

- Wire colors: red is only +, black is only GND, yellow is CLK, orange is a signal exchanged with off-board, green is a signal within the board.
- Put one 0.1 µF beside each IC, between the top + rail and − rail.
- Tie the inputs of unused gates to GND. Pull the unused PRE and CLR of the 74HC74 (PIN 1, 4, 10, 13) up to +5 V. Both are drawn as wires from the rails.
- On a full-size board the rails are sometimes split in the middle. That is why there are rail-bridging wires (red and black) in the middle of the figures.
- For the 74HC74, 74HC86 and 74HC02 the drawing tool has no table of pin names, so the pins appear only as numbers. Read the pin names together with the PIN numbers in the schematic of each unit (Figs. 4 to 7 of 2-4).
- There are many wires. Where you cannot read them, check the connections pin by pin with the check netlist (`breadboard-fence check`).

The terminals exchanged with off-board are as follows. The upper and lower boxes show the side where the wires leave.

| Unit | Board | Inputs | Outputs |
| --- | --- | --- | --- |
| 1 | Figs. 1, 1b | T440, T880, CLK | E440, NE440, E880 |
| 2 | Figs. 2, 2b | NE440, CLK | W, TO |
| 3 | Figs. 3, 3b | W, QA, QB, NE440, E440, E880, TO, S3, PON | LOADN, EN, CLRN |
| 4 | Figs. 4, 4b | LOADN, CLRN, EN, CLK, E880, W | QA, QB, S3, OUT |

The same four units can also be built on perfboards. Right after the breadboard figures (Figs. 1 to 4) are Figs. 1b to 4b of the same circuits.

### How to read the perfboard figures (Figs. 1b to 4b)

- The figures are seen from the component side. Wiring is done on the solder side. The thickness and material are not stated, so it is 1.6 mm FR-4
- Boards were tried in stock order (5×7 → 7×9 → 9×15 cm), and the first board that holds the layout and wiring was chosen. Unit 4 is 5×7 cm (`7x5cm`, horizontal), unit 2 is 7×9 cm, units 1 and 3 are 9×15 cm (`15x9cm`, horizontal). The ICs of unit 2 fit on 5×7 cm, but with the supply and the other wires run it was too crowded and the wiring did not fit. Units 1 and 3 have four ICs, and even on 7×9 cm the wires tangled until they could not be followed, so they are 9×15 cm. The board was made larger rather than crammed
- Wire colors: red is only +, black is only GND, yellow is CLK. The other signal wires only change color to be easy to follow; the colors have no meaning
- Where wires cross, at the half circles in the figure, cross with insulated wire. Do not lay bare wires over each other. There are many crossings, so before soldering, go one wire at a time against the check netlist
- Put one 0.1 µF beside each IC, between the supply (+) and GND wires. The inputs of unused gates go to GND, and the unused PRE and CLR of the 74HC74 to +5 V (the same as the breadboards)
- For the off-board 5 V supply and the signals exchanged with the other units, wires are drawn from the box pins to holes on the board. Connect the soldered leads there
- Unused outputs (/Q of the 74HC74, QC, QD and RCO of the 74HC163, outputs of unused gates of the 74HC04 and 74HC08) and connections closed within one IC (2Y and 3B of the 74HC08) make the ERC say "not connected". This is intended, so they are given names starting with `NC_` in `points:` (these names do not appear in the figure)
- Range check: the voltage is 5 V, the clock 8 Hz, the tone signals 440 Hz and 880 Hz, within the range of a perfboard (12 V or less, 10 MHz or less)
- The reason for also building on perfboards rather than only breadboards is that this is a clock, powered for a long time, so it can also be built by soldering without contact wobble

### Figs. 1 and 1b: unit 1 (synchronization and edge detection)

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/breadboard/09-state-machine-build-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 1 Sync and edge detection on a breadboard (unit 1)
board: full
parts:
  PS:
    type: device
    at: top
    label: Power 5V
    pins: [+5V, GND]
  LINKT:
    type: device
    at: top
    label: Units (top)
    pins: [CLK, E880, E440, NE440]
  LINKR:
    type: device
    at: top
    label: Units (top, right)
    pins: [CLK, T440]
  LINKB:
    type: device
    at: bottom
    label: Units (bottom)
    pins: [T880, CLK]
  U6: dip14 @ e5 l=74HC74
  U8: dip14 @ e18 r180 74HC08
  U7: dip14 @ e35 r180 74HC04
  U5: dip14 @ e46 r180 l=74HC74
  C1: capacitor/ceramic +t13 -t13 100n
  C2: capacitor/ceramic +t26 -t26 100n
  C3: capacitor/ceramic +t39 -t39 100n
  C4: capacitor/ceramic +t55 -t55 100n
wires:
  - PS.+5V -- +t1 red
  - PS.GND -- -t1 black
  - +t31 -- +t33 red
  - -t31 -- -t34 black
  - +b31 -- +b33 red
  - -b31 -- -b33 black
  - +t60 -- +b60 red
  - -t60 -- -b60 black
  - +t5 -- a5 red
  - +t6 -- a6 red
  - +t9 -- a9 red
  - +b5 -- j5 red
  - +b8 -- j8 red
  - -b11 -- j11 black
  - -t18 -- a18 black
  - -b19 -- j19 black
  - -b20 -- j20 black
  - -b22 -- j22 black
  - -b23 -- j23 black
  - +b24 -- j24 red
  - -t35 -- a35 black
  - -b36 -- j36 black
  - -b38 -- j38 black
  - -b40 -- j40 black
  - +b41 -- j41 red
  - -t46 -- a46 black
  - +t49 -- a49 red
  - +t52 -- a52 red
  - +b48 -- j48 red
  - +b51 -- j51 red
  - +b52 -- j52 red
  - LINKT.CLK -- a8 yellow
  - LINKT.E880 -- a19 orange
  - LINKT.E440 -- a29 orange
  - LINKT.NE440 -- a36 orange
  - LINKR.CLK -- a50 yellow
  - LINKR.T440 -- a51 orange
  - LINKB.T880 -- j6 orange
  - LINKB.CLK -- j7 yellow
  - LINKB.CLK -- j49 yellow [h10, v-27]
  - h9 -- h3 green
  - e3 -- f3 green
  - c3 -- c7 green
  - b7 -- b21 green
  - c10 -- c14 blue
  - e14 -- f14 blue
  - i14 -- i26 blue
  - g26 -- g33 blue
  - e33 -- f33 blue
  - b33 -- b39 blue
  - c38 -- c32 purple
  - e32 -- f32 purple
  - j32 -- j25 purple
  - h25 -- h16 purple
  - e16 -- f16 purple
  - c16 -- c20 purple
  - c22 -- c29 orange
  - d29 -- d37 orange
  - b40 -- b43 brown
  - e43 -- f43 brown
  - h43 -- h28 brown
  - e28 -- f28 brown
  - b28 -- b23 brown
  - j47 -- j44 gray
  - e44 -- f44 gray
  - c44 -- c41 gray
  - b48 -- b54 pink
  - e54 -- f54 pink
  - h54 -- h50 pink
  - i50 -- i27 pink
  - e27 -- f27 pink
  - a27 -- a24 pink
```

</details>

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/perfboard/09-state-machine-build-1.svg)

<details><summary>Figure source (perf fence)</summary>

```perf
# Perfboard wiring diagram (tommie-fence perf fence)
title: Fig. 1b Sync and edge detection on a perfboard (unit 1)
board:
  size: 15x9cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
points:
  NC_U6_6: j12
  NC_U6_8: k15
  NC_U7_8: am15
  NC_U7_10: ak15
  NC_U7_12: ai15
  NC_U8_8: ax15
  NC_U8_11: au15
  NC_U5_8: ab15
  NC_U5_6: aa12
parts:
  PS:
    type: device
    at: az-1
    label: Power 5V
    pins: [GND, +5V]
  LINKT:
    type: device
    at: aa36
    label: Units
    pins: [CLK, T440, NE440, E440, E880]
  LINKB:
    type: device
    at: p-1
    label: Units
    pins: [T880, CLK]
  U8: dip14 ar15 74HC08
  U5: dip14 v15 74HC74
  U7: dip14 ag15 74HC04
  U6: dip14 e15 74HC74
  C1: capacitor/ceramic l16 l14 100n
  C2: capacitor/ceramic ac16 ac14 100n
  C3: capacitor/ceramic ag17 ai17 100n
  C4: capacitor/ceramic ar17 at17 100n
wires:
  - PS.GND -- az1 black
  - PS.+5V -- ba1 red
  - LINKT.CLK -- aa33 yellow
  - LINKT.T440 -- ab33 blue
  - LINKT.NE440 -- ac33 purple
  - LINKT.E440 -- ad33 blue
  - LINKT.E880 -- ae33 brown
  - LINKB.T880 -- p1 green
  - LINKB.CLK -- q1 yellow
  - e15 -- e30 red
  - e15 -- f15 red
  - e15 -- d15 red
  - d15 -- d12 red
  - d12 -- e12 red
  - i15 -- i16 red
  - i16 -- i30 red
  - h12 -- h13 red
  - h13 -- e13 red
  - e13 -- e12 red
  - l16 -- i16 red
  - v15 -- v30 red
  - v15 -- w15 red
  - v15 -- u15 red
  - u15 -- u12 red
  - u12 -- v12 red
  - z15 -- z16 red
  - z16 -- z30 red
  - y12 -- y13 red
  - y13 -- v13 red
  - v13 -- v12 red
  - ac16 -- z16 red
  - ag15 -- ag17 red
  - ag17 -- ag30 red
  - ar15 -- ar17 red
  - ar17 -- ar30 red
  - ba1 -- ba30 red
  - e30 -- i30 red
  - i30 -- v30 red
  - v30 -- z30 red
  - z30 -- ag30 red
  - ag30 -- ar30 red
  - ar30 -- ba30 red
  - k12 -- l12 black
  - l12 -- l4 black
  - l14 -- l12 black
  - ab12 -- ac12 black
  - ac12 -- ac4 black
  - ac14 -- ac12 black
  - ah16 -- ai16 black
  - ai16 -- aj16 black
  - aj16 -- al16 black
  - al16 -- an16 black
  - ah15 -- ah16 black
  - aj15 -- aj16 black
  - al15 -- al16 black
  - an16 -- an12 black
  - am12 -- an12 black
  - an12 -- an4 black
  - ai17 -- ai16 black
  - as16 -- at16 black
  - at16 -- av16 black
  - av16 -- aw16 black
  - aw16 -- ay16 black
  - as15 -- as16 black
  - at15 -- at16 black
  - av15 -- av16 black
  - aw15 -- aw16 black
  - ay16 -- ay12 black
  - ax12 -- ay12 black
  - ay12 -- ay4 black
  - at17 -- at16 black
  - az1 -- az4 black
  - l4 -- ac4 black
  - ac4 -- an4 black
  - an4 -- ay4 black
  - ay4 -- az4 black
  - f12 -- f1 green
  - f1 -- p1 green
  - n33 -- aa33 yellow
  - n33 -- n18 yellow
  - h18 -- h15 yellow
  - h18 -- n18 yellow
  - n18 -- n10 yellow
  - x12 -- x10 yellow
  - n10 -- x10 yellow
  - ab33 -- ab32 blue
  - t32 -- t11 blue
  - t32 -- ab32 blue
  - w12 -- w11 blue
  - t11 -- w11 blue
  - g15 -- g14 orange
  - g14 -- i14 orange
  - i14 -- i12 orange
  - i12 -- i3 orange
  - au12 -- au3 orange
  - i3 -- au3 orange
  - aa15 -- aa13 pink
  - aa13 -- ae13 pink
  - ae13 -- ae12 pink
  - ae12 -- ag12 pink
  - af18 -- ao18 purple
  - af18 -- af13 purple
  - ao18 -- ao11 purple
  - af13 -- ah13 purple
  - ah13 -- ah12 purple
  - as12 -- as11 purple
  - ao11 -- as11 purple
  - x19 -- x15 green
  - x19 -- ap19 green
  - ap19 -- ap12 green
  - x15 -- x14 green
  - x14 -- z14 green
  - z14 -- z12 green
  - ap12 -- ar12 green
  - ad33 -- ad32 blue
  - ad32 -- aq32 blue
  - aq32 -- aq13 blue
  - aq13 -- at13 blue
  - at13 -- at12 blue
  - ak12 -- ak10 blue
  - at12 -- at10 blue
  - ak10 -- at10 blue
  - j17 -- m17 orange
  - j17 -- j15 orange
  - m17 -- m9 orange
  - ai12 -- ai9 orange
  - m9 -- ai9 orange
  - ae33 -- az33 brown
  - az33 -- az11 brown
  - aw12 -- aw11 brown
  - aw11 -- az11 brown
  - aj12 -- aj9 white
  - av12 -- av9 white
  - aj9 -- av9 white
  - y17 -- ad17 yellow
  - y17 -- y15 yellow
  - ad17 -- ad1 yellow
  - g12 -- g2 yellow
  - g2 -- q2 yellow
  - q2 -- q1 yellow
  - q1 -- ad1 yellow
  - ac33 -- ac31 purple
  - ac31 -- ae31 purple
  - ae31 -- ae14 purple
  - ae14 -- al14 purple
  - al14 -- al12 purple
```

</details>

- Fig. 1b: a 9×15 cm perfboard laid horizontally (54 columns × 33 rows). The + strip runs at the top (row 30) and the GND strip at the bottom (row 4), and the ICs are placed in one row from the left, U6 at `e15`, U5 at `v15`, U7 at `ag15` and U8 at `ar15`, all facing the same way (not rotated). 1Q→2D and 1PRE→1CLR of the 74HC74 are joined under the body (solder side). The columns between the ICs fill up with vertical wires, so the four wires that cross to the next IC (A5 `aa13` to `ae13`, B1 `af13` to `ah13`, NE440 `ae14` to `al14`, E440 `aq13` to `at13`) also run under the bodies on the solder side. The routes of the signal wires and the order of the pins of the other-unit boxes were chosen to reduce crossings (the + and GND strips and the supply wires to each IC divide the board, so some wires cross them). The check netlist is the same as Fig. 1

- The ICs are two 74HC74 (U5, U6), a 74HC04 (U7) and a 74HC08 (U8). CLK goes to the CLK pins of the four flip-flops (PIN 3, 11), one wire each from CLK of the box.

### Figs. 2 and 2b: unit 2 (interval timer and window)

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/breadboard/09-state-machine-build-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 Interval timer and window on a breadboard (unit 2)
board: full
parts:
  PS:
    type: device
    at: top
    label: Power 5V
    pins: [+5V, GND]
  LINKT:
    type: device
    at: top
    label: Units (top)
    pins: [W, NE440]
  LINKB:
    type: device
    at: bottom
    label: Units (bottom)
    pins: [TO, CLK]
  U11: dip14 @ e5 r180 l=74HC02
  U10: dip14 @ e13 r180 74HC08
  U9: dip16 @ e23 74HC163
  C1: capacitor/ceramic +t10 -t10 100n
  C2: capacitor/ceramic +t18 -t18 100n
  C3: capacitor/ceramic +t26 -t26 100n
wires:
  - PS.+5V -- +t1 red
  - PS.GND -- -t1 black
  - +t2 -- +b2 red
  - -t3 -- -b3 black
  - +t31 -- +t33 red
  - -t31 -- -t33 black
  - +b31 -- +b33 red
  - -b31 -- -b33 black
  - -t5 -- a5 black
  - -t6 -- a6 black
  - -t7 -- a7 black
  - -b5 -- j5 black
  - -b6 -- j6 black
  - -b8 -- j8 black
  - -b9 -- j9 black
  - +b11 -- j11 red
  - -t13 -- a13 black
  - -b17 -- j17 black
  - -b18 -- j18 black
  - +b19 -- j19 red
  - +t23 -- a23 red
  - +t29 -- a29 red
  - +b23 -- j23 red
  - -b25 -- j25 black
  - +b26 -- j26 red
  - -b27 -- j27 black
  - -b28 -- j28 black
  - +b29 -- j29 red
  - -b30 -- j30 black
  - LINKT.W -- a14 orange
  - LINKT.NE440 -- a30 orange
  - LINKB.TO -- j13 orange
  - LINKB.CLK -- j24 yellow
  - b25 -- b19 green
  - c26 -- c18 green
  - b11 -- b15 green
  - c10 -- c17 green
  - a10 -- a12 green
  - d12 -- g12 green
  - i12 -- i14 green
  - b27 -- b31 green
  - d31 -- g31 green
  - i31 -- i22 green
  - j22 -- j20 green
  - h20 -- h4 green
  - d4 -- g4 green
  - b4 -- b9 green
  - c28 -- c32 green
  - d32 -- g32 green
  - h32 -- h21 green
  - d21 -- g21 green
  - a21 -- a16 green
  - i21 -- i15 green
```

</details>

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/perfboard/09-state-machine-build-2.svg)

<details><summary>Figure source (perf fence)</summary>

```perf
# Perfboard wiring diagram (tommie-fence perf fence)
title: Fig. 2b Interval timer and window on a perfboard (unit 2)
board:
  size: 7x9cm
  h: 1.6mm
  material: FR-4
  slots: on
points:
  NC_U11_4: i9
  NC_U11_10: f10
  NC_U11_13: f7
  NC_U10_11: r13
  NC_U9_15: h23
parts:
  PS:
    type: device
    at: -c17
    label: Power 5V
    pins: [+5V, GND]
  LINKT:
    type: device
    at: -c5
    label: Units
    pins: [W, NE440]
  LINKB:
    type: device
    at: -c25
    label: Units
    pins: [CLK, TO]
  U11: dip14 f6 74HC02
  U9: dip16 h24 r180 74HC163
  U10: dip14 r16 r180 74HC08
  C1: capacitor/ceramic g15 g13 100n
  C2: capacitor/ceramic t18 t16 100n
  C3: capacitor/ceramic e15 e13 100n
wires:
  - PS.+5V -- a17 red
  - PS.GND -- a18 black
  - LINKT.W -- a5 purple
  - LINKT.NE440 -- a6 orange
  - LINKB.CLK -- a25 yellow
  - LINKB.TO -- a26 brown
  - a17 -- c17 red
  - c17 -- c15 red
  - a18 -- d18 black
  - d18 -- d17 black
  - d19 -- d18 black
  - e18 -- g18 red
  - e21 -- g21 red
  - e24 -- g24 red
  - g18 -- g21 red
  - g21 -- g24 red
  - g24 -- h24 red
  - h18 -- g18 red
  - f8 -- g8 black
  - f9 -- g9 black
  - f11 -- g11 black
  - f12 -- g12 black
  - g8 -- g9 black
  - g9 -- g11 black
  - g11 -- g12 black
  - g12 -- h12 black
  - h12 -- i12 black
  - i11 -- h11 black
  - i10 -- h10 black
  - h10 -- h11 black
  - h11 -- h12 black
  - i10 -- o10 black
  - t14 -- v14 black
  - v14 -- v25 black
  - v25 -- d25 black
  - d25 -- d22 black
  - e13 -- g13 black
  - t16 -- t14 black
  - o8 -- o10 black
  - o8 -- t8 black
  - g13 -- i13 black
  - d19 -- d22 black
  - d19 -- e19 black
  - e19 -- e20 black
  - t8 -- t14 black
  - t14 -- r14 black
  - i12 -- i13 black
  - r14 -- r15 black
  - d17 -- e17 black
  - d22 -- e22 black
  - g15 -- e15 red
  - g15 -- i15 red
  - t18 -- t24 red
  - t18 -- r18 red
  - i15 -- i18 red
  - f6 -- c6 red
  - h18 -- i18 red
  - c15 -- e15 red
  - c15 -- c6 red
  - r16 -- r18 red
  - h24 -- t24 red
  - h22 -- o22 blue
  - o16 -- o22 blue
  - a23 -- a25 yellow
  - a23 -- e23 yellow
  - a5 -- n5 purple
  - n5 -- n11 purple
  - n11 -- o11 purple
  - h21 -- n21 white
  - n15 -- n21 white
  - n15 -- o15 white
  - i6 -- m6 pink
  - m6 -- m12 pink
  - m12 -- o12 pink
  - a6 -- a16 orange
  - a16 -- h16 orange
  - h16 -- h17 orange
  - h20 -- j20 blue
  - i8 -- j8 blue
  - j8 -- j20 blue
  - a26 -- u26 brown
  - r10 -- u10 brown
  - u10 -- u26 brown
  - i7 -- l7 orange
  - l7 -- l14 orange
  - l14 -- o14 orange
  - o14 -- q14 orange
  - q11 -- r11 orange
  - q11 -- q14 orange
  - h19 -- m19 green
  - m13 -- m19 green
  - m13 -- o13 green
  - o13 -- p13 green
  - p9 -- s9 green
  - p9 -- p13 green
  - r12 -- s12 green
  - s9 -- s12 green
```

</details>

- Fig. 2b: a 7×9 cm perfboard (26 columns × 31 rows). The ICs are U11 at `f6`, U9 at `h24` and U10 at `r16` (U9 and U10 rotated 180 degrees). +5 V is distributed from the top row `c` to VCC of U11 and ENT of U9, and passes through U9 from VCC (`h24`) on to U10. GND runs from the strip in row `d` above U9 down column 25 at the right edge to U10, and from U10 up column 10 to U11. The + and GND wires do not cross. The wires that run under the bodies on the solder side are all connections within one IC: CLR, B, ENP and ENT of U9 to VCC, the inputs of the unused gates of U11 to GND, and 1Y→3A and 2A→3B of U10. Because of the pin order, the 2A→3B (QD) wire of U10 crosses the QC, 1Y and TO wires. The other crossings are where a signal crosses a supply branch. The check netlist is the same as Fig. 2

- Of the data inputs of the 74HC163 (U9), only B (PIN 4) is +5 V and A, C, D (PIN 3, 5, 6) are GND, so it loads the value 2. CLR (PIN 1), ENP (PIN 7) and ENT (PIN 10) are +5 V.

### Figs. 3 and 3b: unit 3 (conditions that move the state)

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/breadboard/09-state-machine-build-3.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 State-moving conditions on a breadboard (unit 3)
board: full
parts:
  PS:
    type: device
    at: top
    label: Power 5V
    pins: [+5V, GND]
  LINKT:
    type: device
    at: top
    label: Units (top)
    pins: [PON, CLRN, TO, E880, LOADN, NE440, EN, E440, W, QB, QA]
  LINKB:
    type: device
    at: bottom
    label: Units (bottom)
    pins: [S3]
  U15: dip14 @ e3 r180 l=74HC02
  U14: dip14 @ e12 r180 74HC32
  U13: dip14 @ e21 r180 74HC08
  U12: dip14 @ e34 r180 l=74HC86
  C1: capacitor/ceramic +b10 -b10 100n
  C2: capacitor/ceramic +b19 -b19 100n
  C3: capacitor/ceramic +b28 -b28 100n
  C4: capacitor/ceramic +b41 -b41 100n
wires:
  # supply and rails
  - PS.+5V -- +t1 red
  - PS.GND -- -t1 black
  - +t30 -- +t32 red
  - -t30 -- -t32 black
  - +b30 -- +b32 red
  - -b30 -- -b32 black
  - +t44 -- +b44 red
  - -t44 -- -b44 black
  # supply and unused inputs of U15 74HC02
  - -t3 -- a3 black
  - -t4 -- a4 black
  - -t5 -- a5 black
  - -b3 -- j3 black
  - -b4 -- j4 black
  - -b6 -- j6 black
  - -b7 -- j7 black
  - +b9 -- j9 red
  # U14 74HC32
  - -t12 -- a12 black
  - -b16 -- j16 black
  - -b17 -- j17 black
  - +b18 -- j18 red
  # U13 74HC08
  - -t21 -- a21 black
  - -b25 -- j25 black
  - -b26 -- j26 black
  - +b27 -- j27 red
  # U12 74HC86
  - -t34 -- a34 black
  - -t36 -- a36 black
  - -t37 -- a37 black
  - -b35 -- j35 black
  - -b36 -- j36 black
  - -b38 -- j38 black
  - -b39 -- j39 black
  - +b40 -- j40 red
  # wires to the other units
  - LINKT.PON -- a7 orange
  - LINKT.CLRN -- a9 orange
  - LINKT.TO -- a14 orange
  - LINKT.E880 -- a15 orange
  - LINKT.LOADN -- a16 orange
  - LINKT.NE440 -- a18 orange
  - LINKT.EN -- a22 orange
  - LINKT.E440 -- a24 orange
  - LINKT.W -- a27 orange
  - LINKT.QB -- a39 orange
  - LINKT.QA -- a40 orange
  - LINKB.S3 -- j22 orange
  # E440 to pin 10 of U13 (crosses down at column 28)
  - c24 -- c28 orange
  - d28 -- g28 orange
  - h28 -- h23 orange
  # U14 3Y (pin 8) → U15 1A (pin 2) (crosses up at column 10)
  - i12 -- i10 green
  - g10 -- d10 green
  - c10 -- c8 green
  # U14 2Y (pin 6) → U14 3A (pin 9) (crosses down at column 11)
  - c13 -- c11 green
  - d11 -- g11 green
  - h11 -- h13 green
  # U13 3Y (pin 8) → U14 3B (pin 10)
  - i21 -- i14 green
  # U13 1Y (pin 3) → U14 1B (pin 2), U13 2B (pin 5)
  - c17 -- c23 green
  - b23 -- b25 green
  # U12 1Y (pin 3) → U13 1B (pin 2)
  - b26 -- b38 green
```

</details>

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/perfboard/09-state-machine-build-3.svg)

<details><summary>Figure source (perf fence)</summary>

```perf
# Perfboard wiring diagram (tommie-fence perf fence)
title: Fig. 3b State-moving conditions on a perfboard (unit 3)
board:
  size: 15x9cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
points:
  NC_U15_10: aw20
  NC_U15_13: at20
  NC_U15_4: av17
  U14_9_6: aj20
  NC_U14_11: ah20
  NC_U12_8: i20
  NC_U12_11: f20
  NC_U12_6: h17
  NC_U13_11: t20
parts:
  PS:
    type: device
    at: az36
    label: Power 5V
    pins: [+5V, GND]
  LINKT:
    type: device
    at: r-1
    label: Units
    pins: [E440, QA, QB, W, EN, NE440, LOADN, E880, TO, CLRN, PON]
  LINKB:
    type: device
    at: v36
    label: Units
    pins: [S3]
  U12: dip14 c20 74HC86
  U13: dip14 q20 74HC08
  U14: dip14 ae20 74HC32
  U15: dip14 as20 74HC02
  C1: capacitor/ceramic c22 d22 100n
  C2: capacitor/ceramic q22 r22 100n
  C3: capacitor/ceramic ae22 af22 100n
  C4: capacitor/ceramic as22 au22 100n
wires:
  - PS.+5V -- az33 red
  - PS.GND -- ba33 black
  - LINKT.E440 -- r1 blue
  - LINKT.QA -- s1 pink
  - LINKT.QB -- t1 green
  - LINKT.W -- u1 pink
  - LINKT.EN -- v1 green
  - LINKT.NE440 -- w1 blue
  - LINKT.LOADN -- x1 purple
  - LINKT.E880 -- y1 brown
  - LINKT.TO -- z1 white
  - LINKT.CLRN -- aa1 blue
  - LINKT.PON -- ab1 orange
  - LINKB.S3 -- v33 orange
  - az33 -- az30 red
  - az30 -- as30 red
  - as30 -- ae30 red
  - ae30 -- q30 red
  - q30 -- c30 red
  - c30 -- c22 red
  - c22 -- c20 red
  - q30 -- q22 red
  - q22 -- q20 red
  - ae30 -- ae22 red
  - ae22 -- ae20 red
  - as30 -- as22 red
  - as22 -- as20 red
  - d22 -- d20 black
  - r22 -- r20 black
  - af22 -- af20 black
  - au22 -- au20 black
  - ba33 -- ba9 black
  - ba9 -- ay9 black
  - ay9 -- ak9 black
  - ak9 -- w9 black
  - w9 -- i9 black
  - i9 -- i17 black
  - w9 -- w17 black
  - ak9 -- ak17 black
  - ay9 -- ay17 black
  - d20 -- d19 black
  - e20 -- e19 black
  - g20 -- g19 black
  - h20 -- h19 black
  - d19 -- e19 black
  - e19 -- g19 black
  - g19 -- h19 black
  - h19 -- i19 black
  - i19 -- i18 black
  - i18 -- i17 black
  - f17 -- f18 black
  - g17 -- g18 black
  - f18 -- g18 black
  - g18 -- i18 black
  - r20 -- r19 black
  - s20 -- s19 black
  - r19 -- s19 black
  - s19 -- w19 black
  - w19 -- w17 black
  - af20 -- af19 black
  - ag20 -- ag19 black
  - af19 -- ag19 black
  - ag19 -- ak19 black
  - ak19 -- ak17 black
  - au20 -- au19 black
  - av20 -- av19 black
  - ax20 -- ax19 black
  - au19 -- av19 black
  - av19 -- ax19 black
  - ax19 -- ay19 black
  - ay20 -- ay19 black
  - ay19 -- ay18 black
  - ay18 -- ay17 black
  - aw17 -- aw18 black
  - ax17 -- ax18 black
  - aw18 -- ax18 black
  - ax18 -- ay18 black
  - t17 -- t18 blue
  - t18 -- u18 blue
  - u18 -- u20 blue
  - aj17 -- aj20 purple
  - r1 -- r2 blue
  - r2 -- b2 blue
  - b2 -- b24 blue
  - b24 -- u24 blue
  - u24 -- u20 blue
  - s1 -- s3 pink
  - s3 -- c3 pink
  - c3 -- c17 pink
  - t1 -- t4 green
  - t4 -- d4 green
  - d4 -- d17 green
  - u1 -- u5 pink
  - u5 -- q5 pink
  - q5 -- q17 pink
  - v1 -- v17 green
  - e17 -- e16 white
  - e16 -- r16 white
  - r16 -- r17 white
  - s17 -- s15 brown
  - s15 -- u15 brown
  - u15 -- u17 brown
  - u15 -- af15 brown
  - af15 -- af17 brown
  - w1 -- w8 blue
  - w8 -- ae8 blue
  - ae8 -- ae17 blue
  - x1 -- x7 purple
  - x7 -- ag7 purple
  - ag7 -- ag17 purple
  - y1 -- y6 brown
  - y6 -- ah6 brown
  - ah6 -- ah17 brown
  - z1 -- z5 white
  - z5 -- ai5 white
  - ai5 -- ai17 white
  - aa1 -- aa4 blue
  - aa4 -- as4 blue
  - as4 -- as17 blue
  - ab1 -- ab3 orange
  - ab3 -- au3 orange
  - au3 -- au17 orange
  - v33 -- v20 orange
  - w20 -- w24 yellow
  - w24 -- ai24 yellow
  - ai24 -- ai20 yellow
  - ak20 -- ak21 green
  - ak21 -- al21 green
  - al21 -- al16 green
  - al16 -- at16 green
  - at16 -- at17 green
```

</details>

- Fig. 3b: a 9×15 cm perfboard laid horizontally (54 columns × 33 rows). The ICs are U12 at `c20`, U13 at `q20`, U14 at `ae20` and U15 at `as20`, placed in one horizontal row in the order of the signal flow, all facing the same way (not rotated). The + strip runs at the top (row 30) and the GND strip at the bottom (row 9); VCC (top left) of each IC joins the upper strip and GND (bottom right) the lower strip with short branches. The S3 box is at the top, the other boxes at the bottom. The wires that run under the bodies on the solder side are all connections within one IC: the inputs of the unused gates of all four to GND, 2A→3B (E440) of U13, and 2Y→3A of U14. Signals cross each other where a wire from another IC comes to a pin lying between two pins that go to the same box (1B of U13 and U14, 1A of U15). The other crossings are where a signal crosses a supply branch. The check netlist is the same as Fig. 3

- The ICs are a 74HC86 (U12), a 74HC08 (U13), a 74HC32 (U14) and a 74HC02 (U15). There are nine inputs and three outputs. In Fig. 3 the inputs come from the upper box and only S3 from the lower box. Fig. 3b is the reverse: S3 from the upper box, the others from the lower box.

### Figs. 4 and 4b: unit 4 (state register and output)

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/breadboard/09-state-machine-build-4.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 4 State register and output on a breadboard (unit 4)
board: half
parts:
  PS:
    type: device
    at: top
    label: Power 5V
    pins: [+5V, GND]
  LINKT:
    type: device
    at: top
    label: Units (top)
    pins: [EN, CLK, CLRN, S3, OUT]
  LINKB:
    type: device
    at: bottom
    label: Units (bottom)
    pins: [LOADN, QB, QA, E880, W]
  U16: dip16 @ e5 r180 74HC163
  U17: dip14 @ e16 74HC08
  C1: capacitor/ceramic +b14 -b14 100n
  C2: capacitor/ceramic +t14 -t14 100n
wires:
  - PS.+5V -- +t1 red
  - PS.GND -- -t1 black
  - -t25 -- -b25 black
  - +t26 -- +b26 red
  - -t5 -- a5 black
  - -t7 -- a7 black
  - -t8 -- a8 black
  - -t9 -- a9 black
  - +t10 -- a10 red
  - j12 -- +b12 red
  - +t16 -- a16 red
  - -t17 -- a17 black
  - -t18 -- a18 black
  - j22 -- -b22 black
  - LINKT.EN -- a3 orange
  - c3 -- c6 orange
  - d3 -- g3 orange
  - h3 -- h6 orange
  - LINKT.CLK -- a11 yellow
  - LINKT.CLRN -- a12 orange
  - LINKB.LOADN -- j5 orange
  - LINKB.QB -- j9 orange
  - LINKB.QA -- j10 orange
  - h10 -- h16 orange
  - i9 -- i17 orange
  - j18 -- j15 orange
  - g15 -- d15 orange
  - c15 -- c21 orange
  - LINKT.S3 -- a21 orange
  - LINKT.OUT -- a22 orange
  - LINKB.E880 -- j19 orange
  - LINKB.W -- j20 orange
  - h21 -- h23 green
  - g23 -- d23 green
  - b23 -- b20 green
```

</details>

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/perfboard/09-state-machine-build-4.svg)

<details><summary>Figure source (perf fence)</summary>

```perf
# Perfboard wiring diagram (tommie-fence perf fence)
title: Fig. 4b State register and output on a perfboard (unit 4)
board:
  size: 7x5cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
points:
  NC_U16_11: f8
  NC_U16_12: g8
  NC_U16_15: j8
  U17_6_10: s8
  NC_U17_11: q11
parts:
  PS:
    type: device
    at: v21
    label: Power 5V
    pins: [+5V, GND]
  LINKT:
    type: device
    at: m21
    label: Units
    pins: [EN, CLK, CLRN, S3, OUT]
  LINKB:
    type: device
    at: j-1
    label: Units
    pins: [LOADN, QB, QA, E880, W]
  U16: dip16 k8 r180 74HC163
  U17: dip14 n11 74HC08
  C1: capacitor/ceramic i12 h12 100n
  C2: capacitor/ceramic n12 o12 100n
wires:
  - PS.+5V -- v18 red
  - v18 -- v14 red
  - v14 -- n14 red
  - n14 -- l14 red
  - l14 -- i14 red
  - n14 -- n12 red
  - n12 -- n11 red
  - i14 -- i12 red
  - i12 -- i11 red
  - l14 -- l8 red
  - l8 -- k8 red
  - PS.GND -- w18 black
  - w18 -- w3 black
  - w3 -- t3 black
  - t3 -- c3 black
  - t3 -- t8 black
  - c3 -- c11 black
  - c11 -- d11 black
  - f11 -- f12 black
  - g11 -- g12 black
  - h11 -- h12 black
  - f12 -- g12 black
  - g12 -- h12 black
  - f12 -- d12 black
  - d12 -- d11 black
  - o11 -- o12 black
  - p11 -- p12 black
  - o12 -- p12 black
  - p12 -- u12 black
  - u12 -- u8 black
  - u8 -- t8 black
  - e11 -- e8 purple
  - p8 -- p9 green
  - p9 -- s9 green
  - s9 -- s11 green
  - s8 -- s7 gray
  - s7 -- v7 gray
  - v7 -- v13 gray
  - v13 -- r13 gray
  - r13 -- r11 gray
  - LINKT.EN -- m18 purple
  - m18 -- m17 purple
  - m17 -- e17 purple
  - e17 -- e11 purple
  - LINKT.CLK -- n18 yellow
  - n18 -- n16 yellow
  - n16 -- j16 yellow
  - j16 -- j11 yellow
  - LINKT.CLRN -- o18 blue
  - o18 -- o15 blue
  - o15 -- k15 blue
  - k15 -- k11 blue
  - LINKT.S3 -- p18 green
  - p18 -- p16 green
  - p16 -- s16 green
  - s16 -- s11 green
  - LINKT.OUT -- q18 orange
  - q18 -- q17 orange
  - q17 -- t17 orange
  - t17 -- t11 orange
  - LINKB.LOADN -- j1 green
  - j1 -- j5 green
  - j5 -- d5 green
  - d5 -- d8 green
  - LINKB.QB -- k1 white
  - k1 -- k6 white
  - h8 -- h6 white
  - h6 -- k6 white
  - k6 -- o6 white
  - o6 -- o8 white
  - LINKB.QA -- l1 orange
  - l1 -- l7 orange
  - i8 -- i7 orange
  - i7 -- l7 orange
  - l7 -- n7 orange
  - n7 -- n8 orange
  - LINKB.E880 -- m1 brown
  - m1 -- m5 brown
  - m5 -- q5 brown
  - q5 -- q8 brown
  - LINKB.W -- n1 pink
  - n1 -- n4 pink
  - n4 -- r4 pink
  - r4 -- r8 pink
```

</details>

- Fig. 4b: a 5×7 cm perfboard laid horizontally (24 columns × 18 rows). The ICs are U16 at `k8` (rotated 180 degrees) and U17 at `n11` (not rotated). The + strip runs at the top (row 14) and the GND strip at the bottom (row 3); VCC of U16 (bottom right) goes up column 12 to the + strip, and VCC of U17 (top left) joins the upper strip. The wires that run under the bodies on the solder side are all connections within one IC: ENP→ENT (EN) of U16 and 1Y→3A (S3) of U17. Signals cross each other where QA and QB are lined up the same way on U16 and U17, and where 2Y→3B of U17 runs around outside the body so that OUT and 3A cross it. The other crossings are where a signal crosses a supply branch. The check netlist is the same as Fig. 4

- Of the data inputs of the 74HC163 (U16), only A (PIN 3) is +5 V and B to D are GND, so it loads the value 1. ENP (PIN 7) and ENT (PIN 10) take EN through one wire.

## Testing with the Analog Discovery 3

**The instrument is one Analog Discovery 3 (AD3).** The supply is V+ of Supplies (5 V), the clock is Wavegen W1, T440 is Wavegen W2, and the Scope looks at 2 channels (T440 and OUT).
The whole block has 13 74HC ICs running slowly at 8 Hz, so the current is under 1 mA as a rough guide, within the rough guide for the USB-powered Supplies (1 W for the two rails, 200 mA at 5 V).
T880 is made H after the third T440 by touching the +5 V wire with a push button. The DIO of the AD3 are 3.3 V outputs, which do not reach the minimum H of 3.5 V of the 74HC (5 V), so they are not used.
The real T440 and T880 are made by the detection circuit ([03-detect.md](03-detect.md)). Here the state machine alone can be tested without it.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/breadboard/09-state-machine-build-5.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 5 AD3 and the terminals of boards 1 to 4
board: half
parts:
  S1: switch d8 d12
  R1: resistor b8 b10 10k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND, W1, W2, "1+", "2+", "1-", "2-"]
  LINK:
    type: device
    at: bottom
    label: Boards 1 to 4
    pins: [CLK, T440, T880, OUT, GND, +5V]
wires:
  - AD.V+ -- +t2 red
  - AD.GND -- -t3 black
  - LINK.+5V -- +t26 red
  - LINK.GND -- -t25 black
  - AD.W1 -- a4 yellow
  - LINK.CLK -- e4 yellow
  - AD.W2 -- a6 orange
  - AD.1+ -- a7 orange
  - c6 -- c7 orange
  - LINK.T440 -- e6 orange
  - LINK.T880 -- e8 green
  - a10 -- -t10 black
  - a12 -- +t12 red
  - AD.2+ -- a14 blue
  - LINK.OUT -- e14 blue
  - AD.1- -- -t16 black
  - AD.2- -- -t18 black
```

</details>

Fig. 5 shows the test hookup.

- The supply (5 V and GND) of boards 1 to 4 and the signals between the four breadboards are as in the earlier figures. The AD3 connects to the CLK, T440 and T880 inputs of board 1 and the OUT output of board 4
- The push button S1 (column 12) connects to +5 V and passes it to T880 (column 8). R1 (10 kΩ) is a pull-down that keeps T880 L when the button is not pressed

| Instrument | Setting |
| --- | --- |
| Supplies | V+ = 5 V, turn on Master Enable |
| Wavegen | W1: Square, 8 Hz, Amplitude 2.5 V, Offset 2.5 V (0 to 5 V). W2: Pulse, 1 Hz, Amplitude 2.5 V, Offset 2.5 V, Duty 20 % (width 0.2 s), Burst count 3 (only three pulses, one second apart) |
| Scope | CH1 = T440, CH2 = OUT. 500 ms/div, Trigger on the rising edge of CH1, Mode Normal (measure single shots). The first T440 is t = 0 |

Fig. 6 is the expected screen when T880 is touched after three T440 pulses, the same times as Fig. 1 of 2-4 (calculated) seen on CH1 and CH2.
**OUT goes H for just one clock (0.125 seconds), at 3.125 to 3.25 seconds after T880.** If a fourth T440 is put out, or the interval is made 1.5 seconds, OUT does not appear (Figs. 2 and 3 of 2-4).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/scope/09-state-machine-build.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 6 Three T440 (CH1), then one OUT pulse (CH2)
time: 500ms/div
trigger: ch1 rising 2.5V at -5div
ch1: {wave: "= 5V * (step(t - 40ms) - step(t - 240ms) + step(t - 1.04s) - step(t - 1.24s) + step(t - 2.04s) - step(t - 2.24s))", range: 2V/div, position: 1div}
ch2: {wave: "= 5V * (step(t - 3.125s) - step(t - 3.25s))", range: 2V/div, position: -3div}
cursors: [1.5s, 3.2s]
measure: [vmax, vmin]
```

</details>

## Values to check

Readings of Fig. 6 (the expected screen) and the timing calculations of 2-4. All are calculated, not measured.

| Item | Value to check | Basis |
| --- | --- | --- |
| T440 (CH1) | 0 to 5 V, H of width 0.2 seconds three times, one second apart | Wavegen W2 (Pulse 1 Hz, Duty 20 %, Burst 3) |
| position of OUT (CH2) | 3.125 to 3.25 seconds (the first T440 is t = 0) | Fig. 6, Fig. 1 of 2-4 |
| width of OUT | 0.125 seconds (one 8 Hz clock) | Fig. 6. CH2 5.00 V at cursor X2 (3.2 seconds), 0 V at X1 (1.5 seconds) |
| height of OUT | 0 to 5 V | Vmax and Vmin of Fig. 6 |
| when a fourth T440 is put out | OUT does not appear | Fig. 2 of 2-4 |
| when the second interval is made 1.5 seconds | OUT does not appear | Fig. 3 of 2-4 |
| supply current (13 74HC ICs) | under 1 mA (rough guide) | slow operation at 8 Hz. Within the rough guide of 200 mA for Supplies |

- If OUT does not appear, isolate the units one board at a time. Check, in order, whether E440 and E880 of unit 1 are one-clock pulses, and whether W of unit 2 is H only from 0.875 to 1.125 seconds after the previous E440 ("Design policy" of 2-4)

## Sources

Original work. See also: [TI SN74HC74 datasheet (SCLS094F)](https://www.ti.com/lit/ds/symlink/sn74hc74.pdf),
[TI SN74HC04 datasheet (SCLS078H)](https://www.ti.com/lit/ds/symlink/sn74hc04.pdf),
[TI SN74HC08 datasheet (SCLS081J)](https://www.ti.com/lit/ds/symlink/sn74hc08.pdf),
[TI SN74HC163 datasheet (SCLS298D)](https://www.ti.com/lit/ds/symlink/sn74hc163.pdf),
[TI SN74HC02 datasheet (SCLS076G)](https://www.ti.com/lit/ds/symlink/sn74hc02.pdf),
[TI SN74HC86 datasheet (SCLS100F)](https://www.ti.com/lit/ds/symlink/sn74hc86.pdf),
[TI SN74HC32 datasheet (SCLS200F)](https://www.ti.com/lit/ds/symlink/sn74hc32.pdf).
