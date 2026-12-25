---
book: etc
chapter: 2
id: 2-11
title: Building the clock on perfboards — three boards for the window check and the synchronization and setting
tier: 300
scale: large
source: 自作
board: PF
ja: 66d71fe4bb9a4920bc5ed38199ee19af1aea45a3
---

# 2-11 Building the clock on perfboards — three boards for the window check and the synchronization and setting

> [!WARNING]
> **This exercise has not yet been verified with a real circuit.** The wiring diagrams were made from the design, not built and measured. When you build it, check each board as you go.

An exercise for keeping the clock of [2-7](07-clock.md) by soldering, after running it on breadboards. The window check of 2-7 (unit 6, two breadboards) and
the synchronization and setting (unit 7, one board) become three perfboards with the same circuits (Figs. 1 to 3).

This exercise has no schematic, Analog Discovery 3 or oscilloscope figure — the circuit and the way of measuring are those of 2-7, and this exercise only moves the same circuit onto boards (the schematics are Figs. 4 and 5 of 2-7, and how the on-the-hour reset looks is Fig. 11 of 2-7).
It is Advanced (large-scale) for the same reason as 2-7: the three boards have nine ICs.

## How the boards are divided

Boards are a permanent build, so if you build it all, divide the whole into several boards as follows.
The two window-check boards and the synchronization and setting each become one board in this division, and the oscillator and divider becomes the board of Fig. 2b of 2-5.
The counters (U21 to U26), gates (U33 to U35, U42) and display (U27 to U32) are not drawn (the wiring is in the wiring tables of 2-7). To put them on boards, make one board per unit for the seconds, minutes and hours counters with their gates, and one board for the six-digit display, and join the boards by signal names.
The +1 buttons (Fig. 10 of 2-7) have few parts, so they can be moved onto 5×7 cm in the arrangement of Fig. 10 (not drawn).

The perfboards were tried in stock order (5×7 → 7×9 → 9×15 cm), and the first one that holds the layout was chosen. The thickness and material are not stated, so it is 1.6 mm FR-4.
The figures are not seen from the solder side; they show the layout and wiring seen from the component side, with the wires run on the solder side.
The check notices that unused output pins are not connected are turned off, because the build is correct that way (`style: check: off`).

## Wiring diagram

### Window check 1/2

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/perfboard/11-clock-perfboard-1.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
title: Fig. 1 Window check on a perfboard 1/2 (unit 6)
board:
  size: 9x7cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
points:
  MT_0: x16
  MT_1: y16
  ST_0: aa16
  ST_1: ab16
  XA: ac16
  ENHT: o16
  O_8: p16
  CMB: r16
  SETN: d16
  SYD_1: e16
  SYD: f16
  H_23: w13
  ENH: x13
  WH: y13
  MT_5: z13
  MU_9: aa13
  NSY: m13
  O_2: n13
  MT_2: p13
  X: d13
  W_59: e13
  P: f13
  ACC: h13
  VCC: a21
  GND: a8
parts:
  U37: dip14 c16 74HC08
  U40: dip14 m16 74HC32
  U36: dip14 w16 74HC08
wires:
  - i13 -- i8 black
  - s13 -- s8 black
  - ac13 -- ac8 black
  - GND -- i8 black
  - i8 -- s8 black
  - s8 -- ac8 black
  - ac8 -- ad8 black
  - VCC -- c21 red
  - c21 -- c16 red
  - c21 -- m21 red
  - m21 -- w21 red
  - m21 -- m16 red
  - w21 -- w16 red
  - w21 -- ad21 red
  - s16 -- u16 blue
  - u16 -- u12 blue
  - ENH -- x12 blue
  - u12 -- x12 blue
  - l17 -- l10 orange
  - l17 -- n17 orange
  - n17 -- n16 orange
  - WH -- y10 orange
  - l10 -- y10 orange
  - c13 -- c9 green
  - ab13 -- ab9 green
  - c9 -- ab9 green
  - v17 -- z17 purple
  - v17 -- v11 purple
  - z17 -- z16 purple
  - q13 -- q11 purple
  - q11 -- v11 purple
  - g13 -- g12 yellow
  - o13 -- o12 yellow
  - g12 -- o12 yellow
  - h16 -- ACC pink
  - g19 -- t19 brown
  - g19 -- g16 brown
  - t19 -- t12 brown
  - r13 -- r12 brown
  - r12 -- t12 brown
  - i18 -- q18 white
  - i18 -- i16 white
  - q18 -- q16 white
style:
  check: off
notes:
  - mark x16 yellow
  - mark y16 yellow
  - mark aa16 yellow
  - mark ab16 yellow
  - mark ac16 yellow
  - mark o16 yellow
  - mark p16 yellow
  - mark r16 yellow
  - mark d16 yellow
  - mark e16 yellow
  - mark f16 yellow
  - mark w13 yellow
  - mark x13 yellow
  - mark y13 yellow
  - mark z13 yellow
  - mark aa13 yellow
  - mark m13 yellow
  - mark n13 yellow
  - mark p13 yellow
  - mark d13 yellow
  - mark e13 yellow
  - mark f13 yellow
  - mark h13 yellow
  - parts
```

</details>

Fig. 1 builds the same circuit as Fig. 7 (breadboard) of [2-7](07-clock.md) on a perfboard. The three ICs U36, U40 and U37 are placed in one row on a 9×7 cm (31 columns × 26 rows) perfboard. On 5×7 cm (24 × 18) three ICs do not fit side by side. On 7×9 cm laid horizontally, the upper and lower supply strips and the signal paths fit.

- The supply (red) runs in the upper strip (row 21), GND (black) in the lower strip (row 8), with branches from pin 14 (VCC) of each IC going up and from pin 7 (GND) going down, in the one column right beside the IC.
- The ICs are placed from the left in the order U37, U40, U36. 2Y (pin 6) and 3A (pin 9) of U37 are joined by a short wire running under the body on the solder side (pins of the same IC). Joined outside, the wire of 3Y (pin 8) between them would have to cross it.
- A few crossings between signals remain. With the pin order of these three ICs, no arrangement of the ICs lets the signals be routed without crossing (many arrangements were tried, and the one with the fewest was chosen). There are no crossings between + and GND. At crossings, the side drawn with a half circle is made with insulated wire.
- The yellow dots are signal pins that leave the perfboard. Solder a wire directly to that pin. The names of the signals are in the next table (the names are not written in the figure). They are the same signals as the upper and lower boxes (links to other boards) of the breadboard figure.
- Unused output pins are not connected anywhere.

| Signal | Marked pin |
| --- | --- |
| MT0 | pin 13 4B of U36 |
| MT1 | pin 12 4A of U36 |
| ST0 | pin 10 3B of U36 |
| ST1 | pin 9 3A of U36 |
| XA | pin 8 3Y of U36 |
| ENHT | pin 12 4A of U40 |
| O8 | pin 11 4Y of U40 |
| CMB | pin 9 3A of U40 |
| SETN | pin 13 4B of U37 |
| SYD1 | pin 12 4A of U37 |
| SYD | pin 11 4Y of U37 |
| H23 | pin 1 1A of U36 |
| ENH | pin 2 1B of U36 |
| WH | pin 3 1Y of U36 |
| MT5 | pin 4 2A of U36 |
| MU9 | pin 5 2B of U36 |
| NSY | pin 1 1A of U40 |
| O2 | pin 2 1B of U40 |
| MT2 | pin 4 2A of U40 |
| X | pin 2 1B of U37 |
| W59 | pin 3 1Y of U37 |
| P | pin 4 2A of U37 |
| ACC | pin 6 2Y of U37 |

### Window check 2/2

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/perfboard/11-clock-perfboard-2.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
title: Fig. 2 Window check on a perfboard 2/2 (unit 6)
board:
  size: 9x7cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
points:
  MU_1: g16
  MU_2: h16
  W_59: o16
  O_2: p16
  XA: q16
  ST_2: r16
  X: s16
  MT_2: c13
  MT_1: d13
  MT_0: f13
  MU_3: g13
  MU_0: n13
  LDHU: w13
  SET: x13
  O_8: y13
  LDHT: z13
  WH: ab13
  VCC: a21
  GND: a8
parts:
  U38: dip14 c16 74HC32
  U39: dip14 m16 74HC32
  U43: dip14 w16 74HC02
wires:
  - ab16 -- ac16 black
  - ac16 -- ad16 black
  - ad16 -- ad13 black
  - i13 -- i8 black
  - s13 -- s8 black
  - ac13 -- ad13 black
  - ac13 -- ac8 black
  - GND -- i8 black
  - i8 -- s8 black
  - s8 -- ac8 black
  - ac8 -- ad8 black
  - VCC -- c21 red
  - c21 -- c16 red
  - c21 -- m21 red
  - m21 -- w21 red
  - m21 -- m16 red
  - w21 -- w16 red
  - w21 -- ad21 red
  - b17 -- b12 blue
  - b17 -- e17 blue
  - e17 -- e16 blue
  - e13 -- e12 blue
  - b12 -- e12 blue
  - d16 -- d14 orange
  - d14 -- h14 orange
  - h14 -- h13 orange
  - i16 -- k16 green
  - k16 -- k13 green
  - k13 -- m13 green
  - a18 -- a11 purple
  - a18 -- f18 purple
  - f18 -- f16 purple
  - p13 -- p11 purple
  - a11 -- p11 purple
  - o14 -- o13 yellow
  - o14 -- q14 yellow
  - q14 -- q13 yellow
  - z17 -- z16 pink
  - z17 -- ae17 pink
  - ae17 -- ae11 pink
  - r13 -- r11 pink
  - r11 -- ae11 pink
  - s17 -- X brown
  - s17 -- y17 brown
  - y17 -- y16 brown
  - n18 -- n16 white
  - n18 -- x18 white
  - x18 -- x16 white
  - SET -- x12 gray
  - aa13 -- aa12 gray
  - x12 -- aa12 gray
style:
  check: off
notes:
  - mark g16 yellow
  - mark h16 yellow
  - mark o16 yellow
  - mark p16 yellow
  - mark q16 yellow
  - mark r16 yellow
  - mark s16 yellow
  - mark c13 yellow
  - mark d13 yellow
  - mark f13 yellow
  - mark g13 yellow
  - mark n13 yellow
  - mark w13 yellow
  - mark x13 yellow
  - mark y13 yellow
  - mark z13 yellow
  - mark ab13 yellow
  - parts
```

</details>

Fig. 2 builds the same circuit as Fig. 8 (breadboard) of [2-7](07-clock.md) on a perfboard. The three ICs U38, U39 and U43 are placed in one row on a 9×7 cm (31 columns × 26 rows) perfboard. On 5×7 cm (24 × 18) three ICs do not fit side by side. On 7×9 cm laid horizontally, the upper and lower supply strips and the signal paths fit.

- The supply (red) runs in the upper strip (row 21), GND (black) in the lower strip (row 8), with branches from pin 14 (VCC) of each IC going up and from pin 7 (GND) going down, in the one column right beside the IC.
- The ICs are placed from the left in the order U38, U39, U43. 2Y (pin 6) and 4B (pin 13) of U38, and 1Y (pin 3) and 2B (pin 5) of U39, are joined by short wires running under the body on the solder side (pins of the same IC). Joined outside, the wires of the pins between them would have to cross.
- The three wires that join U39 and U43 (2Y and 4A, 3Y and 4B, 4B and 4Y) cannot be routed without crossing, because the pin orders do not match. Those are the only crossings between signals; the rest are where a signal crosses a supply branch. There are no crossings between + and GND. At crossings, the side drawn with a half circle is made with insulated wire.
- The yellow dots are signal pins that leave the perfboard. Solder a wire directly to that pin. The names of the signals are in the next table (the names are not written in the figure). They are the same signals as the upper and lower boxes (links to other boards) of the breadboard figure.
- Unused output pins are not connected anywhere.

| Signal | Marked pin |
| --- | --- |
| MU1 | pin 10 3B of U38 |
| MU2 | pin 9 3A of U38 |
| W59 | pin 12 4A of U39 |
| O2 | pin 11 4Y of U39 |
| XA | pin 10 3B of U39 |
| ST2 | pin 9 3A of U39 |
| X | pin 8 3Y of U39 |
| MT2 | pin 1 1A of U38 |
| MT1 | pin 2 1B of U38 |
| MT0 | pin 4 2A of U38 |
| MU3 | pin 5 2B of U38 |
| MU0 | pin 2 1B of U39 |
| LDHU | 1 of U43 |
| SET | 2 of U43 |
| O8 | 3 of U43 |
| LDHT | 4 of U43 |
| WH | 6 of U43 |

### Synchronization and setting

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/02-radio-clock/perfboard/11-clock-perfboard-3.svg)

<details><summary>Figure source (perfboard fence)</summary>

```perfboard
# Perfboard wiring diagram (tommie-fence perfboard fence)
title: Fig. 3 Synchronized flag and setting on a perfboard (unit 7)
board:
  size: 15x9cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
points:
  NSY: z21
  SET: x18
  SETN: y18
  ACC: ao18
  SYD_1: ap18
  RS: as18
  SYD: ae18
  CLK: af18
  VCC: a25
  GND: a11
parts:
  R15: resistor c17 c21 100k
  C15: capacitor/electrolytic e17 e14 10u v=16V
  R14: resistor i17 i21 10k
  S14: switch k17 k14
  C14: capacitor/ceramic m17 m15 1u
  U45: dip14 t21 CD40106B
  U44: dip14 ad21 74HC74
  U41: dip14 an21 74HC32
wires:
  - ap23 -- aw23 black
  - ap23 -- ap21 black
  - aw23 -- aw11 black
  - u22 -- u21 black
  - u22 -- w22 black
  - w22 -- w21 black
  - w22 -- aa22 black
  - aa22 -- aa18 black
  - af21 -- ag21 black
  - ag21 -- ag20 black
  - ao21 -- ap21 black
  - ag20 -- aj20 black
  - aj20 -- aj18 black
  - z18 -- z11 black
  - z18 -- aa18 black
  - aj18 -- aj11 black
  - at18 -- at11 black
  - m15 -- m14 black
  - e14 -- e11 black
  - k14 -- k11 black
  - k14 -- m14 black
  - GND -- e11 black
  - e11 -- k11 black
  - k11 -- z11 black
  - z11 -- aj11 black
  - aj11 -- at11 black
  - at11 -- aw11 black
  - aw11 -- bb11 black
  - VCC -- c25 red
  - c25 -- c21 red
  - c25 -- i25 red
  - i25 -- i21 red
  - i25 -- t25 red
  - t25 -- t21 red
  - t25 -- ae25 red
  - ae25 -- bb25 red
  - ae25 -- ae22 red
  - ae22 -- ae21 red
  - ae22 -- ah22 red
  - ah22 -- an22 red
  - ah22 -- ah21 red
  - an22 -- an21 red
  - ad21 -- ad18 red
  - ad21 -- ae21 red
  - ae21 -- ae19 red
  - ae19 -- ag19 red
  - ag19 -- ag18 red
  - t18 -- t17 blue
  - i17 -- k17 blue
  - k17 -- m17 blue
  - m17 -- t17 blue
  - v18 -- v12 orange
  - c17 -- e17 orange
  - e17 -- g17 orange
  - g17 -- g12 orange
  - g12 -- v12 orange
  - y23 -- y21 green
  - y23 -- ab23 green
  - ab23 -- ab17 green
  - ah18 -- ah17 green
  - an18 -- an17 green
  - ab17 -- ah17 green
  - ah17 -- an17 green
  - ACC -- ao17 purple
  - aq18 -- aq17 purple
  - ao17 -- aq17 purple
  - at21 -- au21 yellow
  - au21 -- au17 yellow
  - SET -- x16 yellow
  - ar18 -- ar17 yellow
  - ar17 -- ar16 yellow
  - ar17 -- au17 yellow
  - x16 -- ar16 yellow
  - h24 -- as24 pink
  - h24 -- h13 pink
  - as24 -- as21 pink
  - u18 -- u13 pink
  - h13 -- u13 pink
  - ar22 -- av22 brown
  - ar22 -- ar21 brown
  - av22 -- av15 brown
  - w18 -- w15 brown
  - w15 -- av15 brown
style:
  check: off
notes:
  - mark z21 yellow
  - mark x18 yellow
  - mark y18 yellow
  - mark ao18 yellow
  - mark ap18 yellow
  - mark as18 yellow
  - mark ae18 yellow
  - mark af18 yellow
  - parts
```

</details>

Fig. 3 builds the same circuit as Fig. 9 (breadboard) of [2-7](07-clock.md) on a perfboard. The RC of the set button and power-on reset (R14, S14, C14, R15, C15) is on the left and U45, U44 and U41 on the right, on a 15×9 cm (54 columns × 33 rows) perfboard. The 5×7 cm and 7×9 cm boards do not fit, because the parts and three ICs need about 40 holes.

- The supply (red) runs in the strip along the top edge (row 25), GND (black) in the strip along the bottom edge (row 11). From pin 14 (VCC) of each IC a branch goes up and from pin 7 (GND) a branch goes down, in the one column right beside the IC. R14 and R15 stand vertically from the upper strip, and S14, C14 and C15 to the lower strip.
- On U44 (74HC74), the pins connected to +5 V (pins 1, 4, 10, 13, 14) and the pins connected to GND (pins 7, 11, 12) alternate. Joining them outside would cross the + and GND wires, so 1CLR (pin 1) and VCC (pin 14), 1PRE (pin 4) and 2CLR (pin 13), and 2CLK (pin 11) and GND (pin 7) are joined by short wires running under the body on the solder side (pins of the same IC). 2D (pin 12) and 2CLK are neighboring pins joined by a short wire.
- A few crossings between signals remain (many arrangements were tried, and the one with the fewest was chosen). There are no crossings between + and GND. At crossings, the side drawn with a half circle is made with insulated wire.
- The yellow dots are signal pins that leave the perfboard. Solder a wire directly to that pin. The names of the signals are in the next table (the names are not written in the figure). They are the same signals as the upper and lower boxes (links to other boards) of the breadboard figure.
- Unused output pins are not connected anywhere.

| Signal | Marked pin |
| --- | --- |
| NSY | pin 8 J of U45 |
| SET | pin 5 C of U45 |
| SETN | pin 6 I of U45 |
| ACC | pin 2 1B of U41 |
| SYD1 | pin 3 1Y of U41 |
| RS | pin 6 2Y of U41 |
| SYD | 2 of U44 |
| CLK | 3 of U44 |

- The RC of the set button and power-on reset is on the left and the ICs on the right. PON and BTN go into U41 on the perfboard.
- The signals that go out are SET (setting), SETN, RS, SYD1 (to U37D of Fig. 1) and NSY (to the not-synchronized LED). The signals that come in are ACC, SYD and CLK.

## Values to check

For all three boards, the `check` netlist was compared to confirm that the nets are the same as the breadboard figures of 2-7 (Figs. 7 to 9) (not built on hardware).
After building, check the "Values to check" of 2-7 (the on-the-hour reset of Fig. 11) by the same procedure. Before soldering, check with a multimeter that + and GND are not shorted.

## Sources

Original work. The sources of the circuit and parts are as in the sources of [2-7](07-clock.md).
See also: [TI SN74HC74 datasheet (SCLS094F)](https://www.ti.com/lit/ds/symlink/sn74hc74.pdf), [TI CD40106B datasheet](https://www.ti.com/lit/ds/symlink/cd40106b.pdf).
