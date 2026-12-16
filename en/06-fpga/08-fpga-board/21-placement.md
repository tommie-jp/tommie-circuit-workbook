---
book: fpga
chapter: 8
id: 8-21
title: Seeing the placement in a figure
tier: 200
source: 自作
board: BB
device: FPGA
ja: 2092b9533e21d0605f95612515415de00d096f0b
---

# 8-21 Seeing the placement in a figure

> [!WARNING]
> **This exercise needs no hardware.** Synthesis (yosys 0.70+16) and place-and-route (nextpnr-himbaechel 0.11.1-179, OSS CAD Suite) were actually run on a PC.
> The figures are drawn from their output, not from measurement. This exercise does not program the board.

8-1 said that place-and-route is "the step that decides where in the FPGA the LUTs and FFs go and which switches are turned on".
This exercise draws that "where they went" as a figure and reads it. The circuit is the three dividers of 8-13 (`top_div`).

There are no Analog Discovery 3 settings and no `logic` figure (an exercise that reads tool output, with the same signal shapes as 8-13).
The wiring diagram shows the wiring for programming and checking with the constraints file that moves the pins (Fig. 1. Not built).

## Where the placement is written

In the `pnr.json` written by `--write` of nextpnr, each cell has an attribute `NEXTPNR_BEL` that gives where it was placed, such as `X25Y21/LUT3`.
`X` and `Y` are the address of a **tile** inside the FPGA (a small group of LUTs and FFs. 8-1). The Tang Nano 9K's FPGA has X from 0 to 46 and Y from 0 to 28.
The part after `/` says which LUT or FF inside the tile.

`sim/21-placement-map.py` is a short program that reads this attribute and draws by putting characters in a grid of tiles.

```bash
# bash on WSL2
yosys -p "read_verilog top_div.v clkdiv.v; synth_gowin -top top_div -json d.json"
nextpnr-himbaechel --json d.json --write pnr.json --device GW1NR-LV9QN88PC6/I5 \
    --vopt family=GW1N-9C --vopt cst=top.cst --freq 27 --seed 1
python3 21-placement-map.py pnr.json
```

The characters: `3` is the 3 MHz divider (`d3m`), `1` is 1 MHz (`d1m`), `k` is 100 kHz (`d100k`), `*` is a tile holding two or more groups, `P` is a pin, and `.` is a tile with nothing placed.
**Y has 0 at the top** (nextpnr's coordinates as they are).

## Placement of the dividers of 8-13 (seed 1)

```text
     0         1         2         3         4      
     01234567890123456789012345678901234567890123456
Y0   ...............................................
Y1   ...............................................
Y2   ...............................................
Y3   ...............................................
Y4   P..............................................
Y5   ...............................................
Y6   ...............................................
Y7   ...............................................
Y8   ...............................................
Y9   ...............................................
Y10  ...............................................
Y11  ...............................................
Y12  ...............................................
Y13  ...............................................
Y14  ...............................................
Y15  ...............................................
Y16  ..............................................P
Y17  ...............................................
Y18  ...............................................
Y19  ...............................................
Y20  ...............................................
Y21  ...............................................
Y22  .........................kkk133................
Y23  .........................kk*133................
Y24  .........................kk*11*................
Y25  ...............................................
Y26  ...............................................
Y27  ...............................................
Y28  ............................P.P................
tile count: 3=4 1=4 k=7 *=3
```

- Of the 47 × 29 tiles, the placed cells gathered in 3 rows toward the lower right, X 25–30 and Y 22–24. That is less than 1 % of the FPGA
- There are 4 `P`. X0Y4 is the reset push button (pin 4), X46Y16 is the 27 MHz clock (pin 52), and X28 and X30 of Y28 are the 3 outputs (pins 38, 37, 36. Two of them are two ports of the same tile)
- **The dividers were placed near the output pins (Y28).** nextpnr places connected cells so that the wires between them are short. They did not move toward the clock pin (X46). That reads as the clock reaching everything through dedicated lines that distribute it (global lines) (the nextpnr log said `'d100k.clk' net was routed using global resources only.`)
- There are 3 `*`. Cells of different groups in the same tile still remain separate circuits, because their connections are kept apart by routing

## Changing the seed

The same circuit was placed again with `--seed 2`. Only Y16–28 are shown.

```text
     0         1         2         3         4      
     01234567890123456789012345678901234567890123456
Y16  ..............................................P
Y17  ...............................................
Y18  ...............................................
Y19  ...............................................
Y20  ......................kkkk.....................
Y21  ......................kkkk33...................
Y22  ......................k..113...................
Y23  .........................11*...................
Y24  ...............................................
Y25  ...............................................
Y26  ...............................................
Y27  ...............................................
Y28  ............................P.P................
tile count: 3=3 1=4 k=9 *=1
```

- The cluster moved to X 22–27, Y 20–23. **The placement is not unique.** nextpnr searches for places using random numbers, and a different seed gives a different answer
- The estimated maximum frequency is 105.33 MHz for seed 1 and 110.83 MHz for seed 2. A different placement changes the wire lengths, and the delays change too (what lies behind "variation with the seed" in 8-18). LUT4 75 and DFF 21 are the same

## Moving the pins

The circuit was placed (seed 1) with the constraints file `sim/21-placement-other-pins.cst`, which moves the 3 outputs from pins 38, 37, 36 to pins 25, 26, 27 (also 3.3 V pins). Only Y16–28 are shown.

```text
     0         1         2         3         4      
     01234567890123456789012345678901234567890123456
Y16  ..............................................P
Y17  ...............................................
Y18  ...............................................
Y19  ...............................................
Y20  ...............................................
Y21  ...............................................
Y22  ....kkkkk......................................
Y23  ...3.kkk.......................................
Y24  ...311k........................................
Y25  ...33111.......................................
Y26  ...............................................
Y27  ...............................................
Y28  .......P..P....................................
tile count: 3=4 1=5 k=9 *=0
```

- The output pins moved to X7 and X10 of Y28, and the divider cluster **followed the pins** to the lower left, X 3–8 and Y 22–25
- The estimated maximum frequency is 99.96 MHz, 5 % lower than seed 1 with the original pins (105.33 MHz). Changing only the seed moves it by about as much, so this one run does not show that the pin location affects speed
- **The pin assignment of the constraints file (8-5) decides not only the pins but also where the logic inside goes.** In a larger circuit, scattering the pins on distant edges makes the wires longer and can make it slower

### Programming the circuit with the moved pins

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/21-placement.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 1 Outputs on pins 25-27, so AD3 goes to header positions 05-07
board: full
parts:
  U1: tang-nano-9k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  D1: schottky c1 c5 1N5819 cap=above
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, DIO1, DIO2, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
  - -t39 -- -b39 black
  - AD.GND -- -b19 black
  - AD.DIO0 -- j14 green
  - AD.DIO1 -- j15 yellow
  - AD.DIO2 -- j16 orange
```

</details>

- Pins 25, 26 and 27 of `sim/21-placement-other-pins.cst` are FPGA pin numbers, which are header positions 05, 06 and 07 (columns 14–16 of the lower row). Starting from j10–j12 of Fig. 6 of 8-13, only the AD3 wires need to be moved
- The battery wiring is the same as in 8-3 (D<sub>1</sub> stops reverse current when USB and the batteries are connected at the same time. Whether it runs on power fed into `5V` is not verified)
- Even with a different placement, the three frequencies should come out the same as in 8-13 (**not checked**). The speed estimate is 99.96 MHz, with margin over 27 MHz
- No figure for the Tang Nano 20K. The character figures above use the tile addresses of the 9K's FPGA (GW1NR-9) (X 0–46, Y 0–28), and the 20K's FPGA (GW2AR-18) differs even in the size of the grid. To make the same figures for the 20K, draw them again from the 20K place-and-route output

## The figure the tool draws

nextpnr has an option, `--placed-svg`, that writes the placement result as an SVG.

```bash
# bash on WSL2
nextpnr-himbaechel ... --seed 1 --placed-svg placed.svg
```

Run here, it gave a figure with the LUTs and FFs of all tiles as small boxes, with only the used ones in red (2.2 MB). The red boxes gathered toward the lower right, at the same place as in the character figure of seed 1.
Use the tool's figure to zoom in on screen, and the character figures above to read on a page of this book.
There is also an on-screen tool opened with `--gui` (the nextpnr GUI), but it has not been tried on this PC.

## Values to check

Tool output (not measured values).

| Item | Value to check | Where it comes from |
| --- | --- | --- |
| Placement of the dividers (seed 1) | X 25–30, Y 22–24 | `NEXTPNR_BEL` in `pnr.json` |
| Same (seed 2) | X 22–27, Y 20–23 | same |
| With the pins at 25–27 | X 3–8, Y 22–25 | same |
| Tiles of the output pins | X28Y28, X30Y28 (pins 38–36), X7Y28, X10Y28 (pins 25–27) | same |
| Estimated maximum frequency | 105.33 MHz (seed 1), 110.83 MHz (seed 2), 99.96 MHz (pins changed, seed 1) | nextpnr |

## Verification by simulation

There is no new Verilog. `sim/13-divide-for-breadboard.v` `sim/13-divide-for-breadboard-clkdiv.v` `sim/13-divide-for-breadboard.cst` of 8-13 and
`sim/21-placement-other-pins.cst` `sim/21-placement-map.py` of this exercise were run again with Yosys 0.70+16, nextpnr-himbaechel 0.11.1-179 and gowin_pack.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| The three character figures | as in the text | same as the output of `21-placement-map.py` | Agrees |
| Maximum frequency, LUT4 and DFF | 105.33, 110.83, 99.96 MHz, LUT4 75, DFF 21 | same | Agrees |
| Placement when written with `--placed-svg` | same as seed 1 | the character figure did not differ by a single character | Agrees |
| Bitstream with the pins changed | `gowin_pack` passes | passed | Agrees |

The place-and-route numbers of 8-13 (LUT4 75, maximum frequency) are the same as the 9K table of 8-13 (8-13 uses the default without `--seed`, 102.38 MHz).

## Sources

Original work.

- Place-and-route, `--placed-svg` and `--seed`: [nextpnr](https://github.com/YosysHQ/nextpnr) (the descriptions in `nextpnr-himbaechel --help`)
- The watched circuit and the constraints file: 8-13
