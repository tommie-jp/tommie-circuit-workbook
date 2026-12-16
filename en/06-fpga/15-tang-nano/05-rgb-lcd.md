---
book: fpga
chapter: 15
id: 15-5
title: Drive a 40-Pin RGB LCD — 480 × 272 with a 9 MHz Dot Clock
tier: 200
source: 自作
board: BB
device: FPGA
ja: 21c482162d0aba35599a77d3645ac9455b462ba4
---

# 15-5 Drive a 40-Pin RGB LCD — 480 × 272 with a 9 MHz Dot Clock

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passed the Verilator lint, ran for 2 screens in Icarus Verilog with the scan counted,
> and every visible pixel was compared with a separately made picture. yosys synthesis, nextpnr place-and-route and `gowin_pack` bitstream generation passed for both the Tang Nano 20K and the 9K on a local PC.
> **Programming the board, and whether the picture appears on the LCD, have not been checked.** The scan counts are the values of Sipeed's example and were not checked against the LCD datasheet.

The Tang Nano 20K has a socket for a 40-pin flat cable. Connect a 4.3-inch, 480 × 272-pixel LCD there, and the FPGA pins
can send **the 16 color wires side by side as they are**. No encoder or PLL like the HDMI of 8-19 is needed.

In this exercise you show a test picture of 4 bands, red, green, blue and white, that get brighter from left to right. One pixel is 16 bits of **RGB565** (red 5 bits, green 6 bits, blue 5 bits).
The Tang Nano 9K has the same socket. To build with the 9K, open "Building it with the Tang Nano 9K" at the end of the exercise (8-2).

The Analog Discovery 3 is not used (the dot clock is 9 MHz, beyond the 3 MHz for signals taken onto a breadboard (8-13)). The wiring diagram shows only the wiring that runs the board on batteries (Fig. 4) (the LCD plugs into the board's socket, so it is not in the figure).
The screen figures are one screen dumped from the simulation (Fig. 3) and the scan waveforms (Fig. 1, Fig. 2).

## Differences from HDMI

| | HDMI (8-19) | 40-pin RGB LCD (this exercise) |
| --- | --- | --- |
| how color is sent | each 8-bit color becomes 10-bit TMDS, sent in order on one differential pair | one bit on each of 16 wires, **side by side** |
| line speed | 252 Mbps | 9 MHz (111 ns per pixel) |
| number of wires | 4 differential pairs (8 pins) | 20 pins: 16 color, 1 dot clock, 1 `de`, 2 sync |
| dedicated FPGA circuits | PLL, `CLKDIV`, `OSER10`, differential outputs | none (ordinary output pins only) |
| marking the visible area | told by the kind of code | the visible area is while the `de` wire is 1 |
| screen | 640 × 480, 60 Hz | 480 × 272, 54 Hz |

You could say speed is bought with the number of wires. The LCD uses 16 pins' worth, and in return the circuit needs only the timing part of 8-19.

## Pins

The numbers from Sipeed's example (`rgb_lcd/lcd_480_272/cross_bar/src/lcd.cst` of TangNano-20K-example). The two other constraint files in the same example set have the same numbers for the pins they list (`color_bar` omits the 2 sync wires, `color_bar_1` omits `de`).

| Signal | FPGA pin on the 20K | Role |
| --- | --- | --- |
| `lcd_clk` | 77 | dot clock. The LCD takes in the color on its edge |
| `lcd_de` | 48 | 1 in the visible area |
| `lcd_hsync`, `lcd_vsync` | 25, 26 | horizontal and vertical sync |
| `lcd_r[0]` to `[4]` | 42, 41, 40, 39, 38 | red 5 bits |
| `lcd_g[0]` to `[5]` | 37, 36, 35, 34, 33, 32 | green 6 bits |
| `lcd_b[0]` to `[4]` | 31, 30, 29, 28, 27 | blue 5 bits |

- **The upper 3 red wires and the lower 5 green wires (pins 33 to 40) are the same pins as the HDMI wires** (the 20K constraint file of 8-19). The LCD and HDMI cannot be used at the same time.
  Unplug the HDMI cable when using the LCD
- These 20 include pins that also come out on the header (pins 25 to 31, 41, 42, 48 and 77). With the LCD connected, connect nothing to the same pins on the header
- Only green has 6 bits because the human eye is most sensitive to differences in the brightness of green. It is the standard way of splitting 16 bits among 3 colors
- There is no backlight on/off pin in the constraint file of Sipeed's example. Whether it lights without doing anything is **not verified**

## Scan timing

| Direction | Back porch | Visible | Front porch | Total |
| --- | --- | --- | --- | --- |
| horizontal (pixels) | 30 | 480 | 50 | 560 |
| vertical (rows) | 5 | 272 | 20 | 297 |

- The numbers are **the values of Sipeed's example (`rgb_lcd/lcd_480_272/color_bar/src/lcd_timing.v` of TangNano-20K-example)**. The 9K example (`lcd_4.3/src/VGA_timing.v`) has the same values.
  They are not the values of the LCD datasheet. Sipeed's example counts one too many at the end of its counter, making one row 561 pixels. This exercise uses 560, as in the table
- One screen is 560 × 297 = 166,320 pixels. Divided into 9 MHz that is 18.48 ms, **54.11 Hz**
- This LCD is used with the position decided by `de` (the comment in Sipeed's example says "SYNC-DE MODE"). `hsync` and `vsync` are 1 only during the front porch.
  Sipeed's example has `hsync` in the same form and leaves `vsync` at 0. **Whether the LCD looks at the sync wires is not verified**

## Making 9 MHz — choosing to divide

27 MHz ÷ 3 = 9 MHz, which divides evenly. There are 2 ways to make it.

| Way | What it is | Good points | Watch out for |
| --- | --- | --- | --- |
| **a `tick` once every 3 clocks (this exercise)** | the circuit runs at 27 MHz as it is and advances the pixel only in the `tick` clock (2-5). `lcd_clk` goes out as a flip-flop output | the clock stays one. No PLL needed, and it simulates as it is | the high and low times of `lcd_clk` are 2 : 1 |
| `rPLL` (Sipeed's example) | a PLL makes 9 MHz, and the circuit runs on it | high and low times are equal | needs PLL settings. For the 20K, `gowin_pll` answers `IDIV_SEL` 2, `FBDIV_SEL` 0, `ODIV_SEL` 64 (VCO 576 MHz) |

This exercise chose `tick`. It is the form of 8-13, "do not use a divided signal as a clock; keep one clock", so the time between the color and `lcd_clk` **is decided by a number of clocks**.

```verilog
    reg [1:0] phase;            // 0 → 1 → 2 → 0. Which clock within the pixel
    assign tick = (phase == 2'd2);

    // Values right after programming. The circuit starts here even if the reset (S1) is never pressed (2-18)
    initial begin phase = 2'd0; lcd_clk = 1'b0; x = 10'd0; y = 10'd0; end

    always @(posedge clk)
        if (rst) begin
            phase   <= 2'd0;
            lcd_clk <= 1'b0;
            x       <= 10'd0;
            y       <= 10'd0;
        end else begin
            phase   <= tick ? 2'd0 : phase + 2'd1;
            lcd_clk <= (phase != 2'd2);          // 0 during phase 0, 1 during phases 1 and 2
            if (tick) begin
                if (x == H_TOTAL - 10'd1) begin
                    x <= 10'd0;
                    y <= (y == V_TOTAL - 10'd1) ? 10'd0 : y + 10'd1;
                end else
                    x <= x + 10'd1;
            end
        end
```

The color and `de` are output anew in the `tick` clock. `lcd_clk` falls to 0 in the same clock and rises to 1 in the next.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/logic/05-rgb-lcd-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 Color and de change 37 ns before the edge
device: generic
time: 40ns/div
start: -100ns
signals:
  lcd_clk: edges -100ns=0 -74.07ns=1 0ns=0 37.04ns=1 111.11ns=0 148.15ns=1 222.22ns=0 259.26ns=1
  lcd_de:  edges -100ns=0 0ns=1
cursors: [0ns, 37.04ns]
trigger: lcd_de rising at 0s
```

</details>

- The color and `de` change 37 ns before the rising edge of `lcd_clk` and do not move until 74 ns after it. If the LCD takes in the color on the rising edge of `lcd_clk`, there is 37 ns of margin before (setup) and 74 ns after (hold)
- **Whether the LCD takes in on the rising or falling edge, and whether a 2 : 1 high-low ratio is acceptable, are not verified** (the datasheet was not checked).
  For an LCD that takes in on the falling edge, it would coincide with the color changing. In that case change the expression for `lcd_clk` to `(phase == 2'd0)` or similar to shift the edge
- The times are counts of 27 MHz clocks (37.04 ns); the wiring delay beyond the pins is not included

## Making the picture

`lcd_pattern` in `sim/05-rgb-lcd-top.v`. It makes 16 bits from the position within the visible area, `px` (0 to 479) and `py` (0 to 271).

```verilog
    wire [4:0] ramp5 = px[8:4];                  // one step per 16 pixels (0 to 29). Red and blue are 5 bits
    wire [5:0] ramp6 = px[8:3];                  // one step per 8 pixels (0 to 59). Green is 6 bits
    wire       edge_px = (px == 10'd0) || (px == 10'd479) || (py == 10'd0) || (py == 10'd271);

    always @*
        if (edge_px)           rgb = 16'hFFFF;                 // white border
        else if (py < 10'd68)  rgb = {ramp5, 6'd0, 5'd0};      // red band
        else if (py < 10'd136) rgb = {5'd0, ramp6, 5'd0};      // green band (steps twice as fine as red)
        else if (py < 10'd204) rgb = {5'd0, 6'd0, ramp5};      // blue band
        else                   rgb = {ramp5, ramp6, ramp5};    // white band (3 colors at the same brightness)
```

- Red and blue get one step brighter every 16 pixels, green every 8 pixels. **If only the green band shows steps twice as fine, all 6 green wires are connected**
- If vertical stripes drop out every other one within a band, one wire of that color is broken or shorted to its neighbor. The stripe width tells which bit (every 16 pixels is `[0]`, every 32 pixels `[1]`)
- The 1-pixel white border at the edge is for seeing whether the visible 480 × 272 fits the LCD edges exactly. If one side of the border is missing, the porch count is off by one in that direction

## Run it (simulation)

`sim/05-rgb-lcd-tb.v` reads the wires on the rising edge of `lcd_clk`, as the LCD does, and runs 2 screens while counting. The visible pixels are dumped as 4 hex digits,
and `sim/05-rgb-lcd-compare.py` compares them one pixel at a time with the same picture made in Python.

```bash
# bash on WSL2
iverilog -g2012 -o tb 05-rgb-lcd-tb.v 05-rgb-lcd-top.v 05-rgb-lcd-timing.v
vvp tb
python3 05-rgb-lcd-compare.py frame.txt screen.png
```

```text
dot clock: period 111.11 ns (9.000 MHz), high width 74.08 ns
one screen 166320 pixels (vsync interval 166320 pixels), visible pixels 130560, visible rows 272, rows not 480 pixels 0
hsync: 14850 pixels at 1 (297 rising edges, 50 pixels each), rows with vsync at 1: 20
frame rate 54.111 Hz
minimum setup 37.04 ns, minimum hold 74.08 ns
mismatch 0 of 130560 pixels
red steps 31, green steps 61, blue steps 31
```

- The visible pixels are 130,560 = 480 × 272. Every one of the 272 rows is exactly 480 pixels
- The step counts are the 30 steps of a band (60 for green) plus one step for the white of the border: 0 to 29 and 31, 0 to 59 and 63
- **All 130,560 pixels matched the picture made in Python**

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/logic/05-rgb-lcd-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 One visible row, de 480 px then hsync 50 px
device: generic
time: 8us/div
start: -6us
signals:
  lcd_de:    edges -6us=0 0s=1 53.333us=0 62.222us=1
  lcd_hsync: edges -6us=1 -3.333us=0 53.333us=1 58.889us=0
cursors: [0s, 62.222us]
trigger: lcd_de rising at 0s
```

</details>

After the 480 pixels where `de` is 1, `hsync` is 1 for 50 pixels. The cursors' ΔX (Δ is delta) is one row, 62.22 µs (microseconds), and 1/ΔX is 16.07 kHz (the horizontal frequency). The times are calculated values, pixel counts divided by 9 MHz, and the pixel counts were counted in the simulation.

![Fig. 3 One screen dumped from the simulation (480 × 272). Red, green, blue and white bands from the top](../../../06-fpga/15-tang-nano/05-rgb-lcd-screen.png)

Fig. 3 is the 16 bits the test dumped, widened to 8 bits per color and made into a PNG by `05-rgb-lcd-compare.py` (Pillow). The tints differ from a real LCD.

## Synthesis and place-and-route

Passed with yosys 0.70+16, nextpnr-himbaechel 0.11.1-179 and `gowin_pack` (Apicula 0.37.dev29) (programming not run).
`top_lcd` and `lcd_timing` are the same as for the 9K, without changing a line. The 20K's button reads 1 when pressed, so the design is wrapped in `top20k` (`sim/05-rgb-lcd-20k.v`), which inverts it and passes it to `rst_n` (8-25).
The constraint file is `sim/05-rgb-lcd-20k.cst`.

```bash
# bash on WSL2
yosys -p "read_verilog 05-rgb-lcd-top.v 05-rgb-lcd-timing.v 05-rgb-lcd-20k.v; synth_gowin -family gw2a -top top20k -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=05-rgb-lcd-20k.cst --freq 27
gowin_pack -d GW2A-18C -o top_lcd.fs pnr.json
```

| What to look at | Value | 8-19 (HDMI) |
| --- | --- | --- |
| LUT4 (nextpnr) | 180 / 20,736 | 335 |
| ALU | 100 | 178 |
| DFF | 42 | 70 |
| IOB | 22 (20 LCD wires plus clock and button) | 10 |
| rPLL, CLKDIV, OSER10 | 0 | 1, 1, 3 |
| estimated maximum clock frequency | 148.41 MHz (PASS at 27 MHz) | 147.41 MHz |

(The 8-19 column is from "Building it with the Tang Nano 20K" in 8-19)

- The pins doubled and the dedicated circuits went to 0. "Speed is bought with the number of wires" from the table above shows in the numbers
- LUT4 is fewer than the 9K's 285. Even with the same Verilog, yosys maps it differently for each device (the reason was not investigated)
- `DRIVE` in the constraint file is 8 mA. Sipeed's example uses 24 mA, and nextpnr passed 24 too. Which suits a 9 MHz flat cable is decided by looking at the waveform on hardware (8-17)

## Running on batteries

Fig. 4 is the wiring that runs the programmed Tang Nano 20K on 3 AA batteries (4.5 V). The LCD's flat cable plugs into the board's socket (not drawn).

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/breadboard/05-rgb-lcd-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 4 Tang Nano 20K on 3 AA batteries
board: half
parts:
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  U1: tang-nano-20k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  D1: schottky b1 b5 1N5819 cap=above
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
```

</details>

- Placement and battery wiring are the same as "Running on batteries" in 8-3 (`@ b10`). The battery + goes into column 1 (`a1`), through the Schottky diode D<sub>1</sub> (1N5819; `b1` is the anode, the cathode on the striped side is `b5`) to
  the top + rail (from `a5`). From the + rail a red wire goes down to the board's `5V` (position 40, column 10).
  The battery − goes to the top − rail, and the board's `GND` (position 39, column 11) also goes to the − rail
- **D<sub>1</sub> stops the 5 V of USB from flowing into the batteries when the USB cable and the batteries are connected at the same time** (the same idea as putting one in VSYS of the Pico 2 in 11-11 of the circuits book).
  The 4.5 V of the batteries drops about 0.3 V in D<sub>1</sub>, so about 4.2 V reaches `5V` (calculated value). With USB connected, its 5 V is higher, so the board takes power from USB
- **Whether the board runs on power fed into the `5V` pin, and whether the board's internal supplies (3.3 V and others) come up from 4.2 V, has not been checked**.
  If it does not run, change to 4 NiMH cells (4.8 V) or power it from USB-C
- Only the board's current (expected around 100 mA; not measured) flows through the breadboard, within the breadboard's limits (200 mA per hole, 500 mA in total)
- **The LCD backlight current is not verified, and neither is whether batteries are enough.** If it is dim or does not light, compare by powering from USB-C

### Building it with the Tang Nano 9K

<details><summary>Pin table, synthesis results, wiring diagram and programming for the 9K (Fig. 5)</summary>

On the 9K (8-2), the same `top_lcd` is used as the top level as it is. The button reads 0 when pressed, so no wrapper is needed. The pin numbers are from Sipeed's example (`lcd_4.3/src/Tang_nano_9K_LCD.cst` of TangNano-9K-example), and the constraint file is `sim/05-rgb-lcd.cst`.

| Signal | FPGA pin on the 9K | Role |
| --- | --- | --- |
| `lcd_clk` | 35 | dot clock. The LCD takes in the color on its edge |
| `lcd_de` | 33 | 1 in the visible area |
| `lcd_hsync`, `lcd_vsync` | 40, 34 | horizontal and vertical sync |
| `lcd_r[0]` to `[4]` | 75, 74, 73, 72, 71 | red 5 bits |
| `lcd_g[0]` to `[5]` | 70, 69, 68, 57, 56, 55 | green 6 bits |
| `lcd_b[0]` to `[4]` | 54, 53, 51, 42, 41 | blue 5 bits |

- **The 5 red wires and the lower 3 green wires (pins 68 to 75) are the same pins as the HDMI wires** (the constraint file of 8-19). The LCD and HDMI cannot be used at the same time.
  Sipeed's page says "the HDMI pins have pull-ups", and whether this affects the LCD colors is **not verified**
- To make 9 MHz with the 9K's PLL, `gowin_pll` answers `IDIV_SEL` 2, `FBDIV_SEL` 0, `ODIV_SEL` 48 (VCO 432 MHz). This exercise makes it with `tick`, so it is not used

```bash
# bash on WSL2
yosys -p "read_verilog 05-rgb-lcd-top.v 05-rgb-lcd-timing.v; synth_gowin -top top_lcd -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=05-rgb-lcd.cst --freq 27
gowin_pack -d GW1N-9C -o top_lcd.fs pnr.json
```

| What to look at | Value | 8-19 (HDMI) |
| --- | --- | --- |
| LUT4 (nextpnr) | 285 / 8,640 | 336 |
| ALU | 102 | 178 |
| DFF | 42 | 55 |
| IOB | 22 (20 LCD wires plus clock and button) | 10 |
| rPLL, CLKDIV, OSER10 | 0 | 1, 1, 3 |
| estimated maximum clock frequency | 87.15 MHz (PASS at 27 MHz) | 81.17 MHz |

- nextpnr for the 9K also passed the `DRIVE=24` constraint
- Programming is `openFPGALoader -b tangnano9k` (8-4; not run). `lcd_clk` is pin 35, which also comes out on the header

Fig. 5 is the wiring that runs the 9K on batteries.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/breadboard/05-rgb-lcd-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 5 Tang Nano 9K on 3 AA batteries
board: full
parts:
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  U1: tang-nano-9k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  D1: schottky c1 c5 1N5819 cap=above
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - -t32 -- a32 black
```

</details>

- The 9K is long (24 columns), so a full breadboard is used. The board is inserted from column 10, leaving columns 1 to 9 on the left for the batteries and D<sub>1</sub>. D<sub>1</sub> is at `c1` (anode) and `c5` (cathode)
- The red wire goes down from the + rail to the board's `5V` (position 31, column 27), and the board's `GND` (position 26, column 32) goes to the − rail. `5V` and `GND` are in different places from the 20K
- The role of D<sub>1</sub>, and the fact that running from the `5V` pin and whether batteries are enough for the backlight have not been checked, are the same as for the 20K

</details>

## Parts

| Part | Value, part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA board. Programmed through USB-C. Powered from USB-C or batteries (Fig. 4). Can also be built with the 9K (Fig. 5) |
| — | 3 AA batteries and a battery box | 1 | 4.5 V. For running with USB unplugged |
| D<sub>1</sub> | 1N5819 (Schottky, 1 A, 40 V) | 1 | stops the 5 V of USB from flowing into the batteries |
| — | breadboard (half, 30 columns) | 1 | holds the batteries and D<sub>1</sub>. Full for the 9K (Fig. 5) |
| — | 4.3-inch RGB LCD (480 × 272, 40-pin flat cable) | 1 | the size Sipeed's example uses. Part number **not verified** |

How the board's socket supplies power to the LCD and its backlight, and whether the current is enough from the USB 5 V, are **not verified** (the board schematic has not been read).

## Procedure for checking on hardware

1. Unplug the HDMI cable. Plug the LCD's flat cable into the socket (check the direction with the photo on Sipeed's page)
2. Program `top_lcd.fs` with `openFPGALoader -b tangnano20k` (8-4). See whether the 4 bands and the white border of Fig. 3 appear. The result is "measure and fill in"
3. If nothing appears, check in this order: whether the backlight is lit (the LCD side), whether `lcd_clk` is coming out (pin 77 also comes out on header position 05. **Do not take 9 MHz onto the breadboard**; put the oscilloscope probe directly on the pin)
4. If the picture is shifted sideways or rolls, suspect the scan counts; if the colors are wrong, suspect the pins using the stripe reading of "Making the picture". If the screen flickers, try changing which edge of `lcd_clk` is used

## Values to check

Simulation and synthesis values. The hardware column has not been measured.

| Item | Value to check | Where it came from |
| --- | --- | --- |
| dot clock | 9.000 MHz (period 111.11 ns, high width 74.07 ns) | simulation |
| pixels per screen, visible pixels | 166,320, 130,560 | (same) |
| time of one row | 62.22 µs (horizontal 16.07 kHz) | calculated value (560 ÷ 9 MHz) |
| frame rate | 54.11 Hz | simulation (9 MHz ÷ 166,320) |
| setup, hold (when taken in on the rising edge) | 37.04 ns, 74.07 ns | (same) (delays beyond the pins are separate) |
| picture mismatch | 0 (130,560 pixels) | (same) |
| resources used | LUT4 180, DFF 42, IOB 22, no PLL (LUT4 285 on the 9K) | nextpnr |
| whether the picture of Fig. 3 appears on the LCD | "measure and fill in" | hardware |

## Verification by simulation

Run with Verilator 5.042 (lint; 5.053 for the 20K wrapper), Icarus Verilog 12.0, Yosys 0.70+16, nextpnr-himbaechel 0.11.1-179 and gowin_pack (Apicula 0.37.dev29).
The files are `sim/05-rgb-lcd-timing.v` (`lcd_timing`), `sim/05-rgb-lcd-top.v` (`top_lcd` and `lcd_pattern`), `sim/05-rgb-lcd.cst`, `sim/05-rgb-lcd-20k.v` (the 20K wrapper `top20k`), `sim/05-rgb-lcd-20k.cst`, `sim/05-rgb-lcd-tb.v` and `sim/05-rgb-lcd-compare.py`.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, `top_lcd`) | 0 warnings | 0 | Agrees |
| dot clock | 9.000 MHz, high width 74.07 ns | period 111.11 ns, high width 74.08 ns (time rounding) | Agrees |
| scan counts | 166,320 per screen, 130,560 visible, 272 rows | the same. 0 rows not 480 pixels | Agrees |
| syncs | hsync 50 pixels per row, vsync 20 rows | the same | Agrees |
| frame rate | 54.11 Hz | 54.111 Hz | Agrees |
| setup, hold | 37.04 ns, 74.07 ns | 37.04 ns, 74.08 ns | Agrees |
| mismatch with the picture | 0 | 0 / 130,560. Steps: red 31, green 61, blue 31 | Agrees |
| lint (`-Wall`, `top20k`) | 0 warnings | 0 (`DECLFILENAME`, file name differing from module name, turned off) | Agrees |
| synthesis and place-and-route (20K) | LUT4 180, ALU 100, DFF 42, IOB 22, 148.41 MHz | the same | Agrees |
| bitstream (20K) | `gowin_pack -d GW2A-18C` passes | passed (4,618,824 bytes) | Agrees |
| synthesis and place-and-route (9K) | LUT4 285, ALU 102, DFF 42, IOB 22, 87.15 MHz | the same | Agrees |
| constraint `DRIVE=24` | nextpnr passes it on both the 20K and the 9K | passed | Agrees |
| bitstream (9K) | `gowin_pack` passes | passed (2,069,362 bytes) | Agrees |
| PLL values for 9 MHz (20K) | 2, 0, 64 (VCO 576 MHz) | the same as the output of `gowin_pll -d "GW2AR-18 C8/I7" -i 27 -o 9` (the tool says "untested"; not synthesized with these values) | Agrees |
| PLL values for 9 MHz (9K) | 2, 0, 48 (VCO 432 MHz) | the same as the output of `gowin_pll -d "GW1NR-9 C6/I5" -i 27 -o 9` (not synthesized with these values) | Agrees |

Numbers not checked: programming, the picture on the LCD, which edge the LCD takes in on and how it treats the sync wires, the backlight (hardware and the LCD datasheet needed).

## Sources

Original work. The scan counts and pin numbers are the values of Sipeed's examples (the Verilog was rewritten, not copied).

- 9K LCD pins, scan counts and making 9 MHz with a PLL: `src/Tang_nano_9K_LCD.cst`, `src/VGA_timing.v` and `src/TOP.v` of [lcd_4.3 of TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example/tree/main/lcd_4.3) by Sipeed
- How to connect the LCD and the values for a 5-inch LCD: Sipeed's [Tang Nano 9K RGB screen example](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/examples/rgb_screen.html)
- The note on pull-ups on the HDMI pins: Sipeed's [Tang Nano 9K page](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
- 20K LCD pins: [lcd.cst of TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example/blob/main/rgb_lcd/lcd_480_272/cross_bar/src/lcd.cst) by Sipeed.
  The same numbers were also checked in [tang_nano_20K_LCD.cst of color_bar](https://github.com/sipeed/TangNano-20K-example/blob/main/rgb_lcd/lcd_480_272/color_bar/src/tang_nano_20K_LCD.cst) and
  [rgb_lcd.cst of color_bar_1](https://github.com/sipeed/TangNano-20K-example/blob/main/rgb_lcd/lcd_480_272/color_bar_1/src/rgb_lcd.cst) (only the pins they list)
- 20K scan counts: [lcd_timing.v of color_bar](https://github.com/sipeed/TangNano-20K-example/blob/main/rgb_lcd/lcd_480_272/color_bar/src/lcd_timing.v) in the same example set
- That the 20K has the 40-pin socket and HDMI: Sipeed's [Tang Nano 20K page](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- 20K LCD pins: [lcd.cst of TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example/blob/main/rgb_lcd/lcd_480_272/cross_bar/src/lcd.cst) by Sipeed
