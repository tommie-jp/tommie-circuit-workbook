---
book: fpga
chapter: 15
id: 15-4
title: Frame Buffer — a 160 × 120 Picture in Block RAM, Sent to HDMI
tier: 200
source: 自作
board: BB
device: FPGA
ja: 3a7de8d2ab872b0e15b4d00db20634d41afa1489
---

# 15-4 Frame Buffer — a 160 × 120 Picture in Block RAM, Sent to HDMI

> [!WARNING]
> **This exercise has not been built on hardware.** The part that reads the picture and turns it into TMDS passed the Verilator lint, ran for 4 screens in Icarus Verilog,
> and every pixel that came out was compared with the original picture. The top level, with the PLL, OSER10 and differential outputs, went through yosys synthesis, nextpnr place-and-route and `gowin_pack` bitstream generation
> for both the Tang Nano 20K and the 9K on a local PC.
> **Programming the board, and whether the picture appears on a monitor, have not been checked.** The hardware column of "Values to check" says "measure and fill in".

The color bars of 8-19 **computed** the color from the screen position `x` on the spot. The pictures you can compute are about stripes and checkerboards; circles, characters and points drawn later cannot be shown.

So the picture is **put in memory**. Each pixel on the screen gets one word of memory, read out in step with the scan and sent. This memory is called a **frame buffer**.
Writing to the memory changes the screen, so a circuit that draws only has to think about "what color to write at which address".

In this exercise a picture of 160 × 120 pixels, 3 bits per pixel, is put in the block RAM inside the FPGA of the Tang Nano 20K (8-11), stretched 4 times and shown on the 640 × 480 screen of 8-19.
The scan timing (`video_timing`), the TMDS encoder (`tmds_encoder`) and the top level with the PLL and `OSER10` are the originals of 8-19, used as they are (not copied here).
To build with the Tang Nano 9K, open "Building it with the Tang Nano 9K" at the end of the exercise (8-2).

The Analog Discovery 3 is not used (the HDMI wires run at 252 Mbps, beyond the AD3's Logic; the same as 8-19). The wiring diagram shows the wiring that runs the board on batteries and plugs in the HDMI cable (Fig. 3).
The screen figure is one screen dumped from the simulation (Fig. 2).

## Why 160 × 120

| Picture size | One pixel | Memory needed | In the Tang Nano 20K's block RAM (828 kbit) |
| --- | --- | --- | --- |
| 640 × 480 | 3 bits | 921.6 kbit | does not fit |
| 320 × 240 | 3 bits | 230.4 kbit | fits (uses about 30 %) |
| **160 × 120** | **3 bits** | **57.6 kbit** | **fits (5 of 46)** |

- 3 bits are one bit each for red, green and blue: 8 colors. The same 8 colors as the color bars of 8-19 come out
- Holding a full 640 × 480, the same as the screen, needs memory outside the FPGA: the SDRAM in the package on the 20K (15-3), or the PSRAM, also in the package, on the 9K (15-2).
  Only the read and write procedure grows; the mechanism of this exercise, "make an address from the coordinates and read it", is the same
- The external memory differs between the 20K and the 9K, but this exercise does not use it. The picture is in block RAM, so the same Verilog fits on both the 20K and the 9K ("Synthesis and place-and-route" below)

## How it works

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/plantuml/04-framebuffer-hdmi.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Make an address from the coordinates and read the RAM. Delay the syncs by the same 1 clock as the RAM

rectangle "video_timing (8-19)\nx 0–799, y 0–524" as TM
rectangle "make the address\n(y ÷ 4) × 160 + (x ÷ 4)" as AD #E6F4EA
rectangle "fb_ram\n19 200 words × 3 bits\n(block RAM)" as RAM #FFF8E1
rectangle "delay 1 clock\n(3 FFs)" as DL #E6F4EA
rectangle "tmds_encoder × 3 (8-19)" as ENC
rectangle "fb_pen\nwrites 1 pixel per frame" as PEN #FFF8E1

TM --> AD : x, y
AD --> RAM : raddr
RAM --> ENC : rgb (1 clock later)
TM --> DL : de, hsync, vsync
DL --> ENC : syncs aligned to the same clock as the color
PEN --> RAM : we, waddr, wdata
TM --> PEN : end of the visible area
@enduml
```

</details>

### Making the address from the coordinates

To stretch the picture 4 times, divide the screen coordinates by 4. In binary that is **just dropping the lower 2 bits**, and no divider is needed.
The 4 pixels `x` = 80 to 83 on the screen all read column 20 of the picture, so one pixel of the picture becomes a 4 × 4 square on the screen.

The address is "row number × pixels per row + column number". 160 = 128 + 32, so the multiplication becomes **the sum of 2 shifts**.

```verilog
    wire [7:0] fx = x[9:2];          // 0 to 159 (in the visible area)
    wire [7:0] fy = y[9:2];          // 0 to 119
    // address = fy × 160 + fx. 160 = 128 + 32, so the multiplication becomes the sum of 2 shifts
    wire [14:0] raddr = {fy[6:0], 7'd0} + {2'd0, fy[6:0], 5'd0} + {7'd0, fx};
```

### Matching the RAM's 1-clock delay

Block RAM outputs the value at **the clock after** it is given the address (8-11). The color of the address given in the clock of `x` = 80 comes out in the clock of `x` = 81.
On the other hand, `de`, `hsync` and `vsync` are decided from `x` on the spot. Pass them to the encoder as they are, and **only the color is one pixel late**.

| Clock | `x` | `raddr` | `rgb` from the RAM | `de` as it is | `de` delayed 1 clock |
| --- | --- | --- | --- | --- | --- |
| n | 0 | 160 | (left over from the previous row) | 1 | 0 |
| n + 1 | 1 | 160 | color of `x` = 0 | 1 | 1 |
| n + 2 | 2 | 160 | color of `x` = 1 | 1 | 1 |

(The row `y` = 4. Values printed one clock at a time in the simulation)

The fix is **to delay the side that is not delayed by the same amount**. Pass the 3 sync signals through one stage of flip-flops.

```verilog
    // The RAM outputs the color 1 clock late. Delay de, hsync and vsync by 1 clock too, aligning them to the same clock as the color
    reg [2:0] sync_d;
    always @(posedge clk) sync_d <= {vsync, hsync, de};
```

The whole screen is 1 clock (40 ns) late, but the color and syncs are late together, so nothing changes as far as the monitor can see.
When you add a stage to a circuit, delay the signals running alongside by the same number of stages. It is the same rule as for pipelines (2-19).

### The frame buffer

```verilog
module fb_ram #(
    parameter INIT = "04-framebuffer-image.hex"
) (
    input             clk,
    input             we,          // in a clock where this is 1, write wdata to waddr
    input      [14:0] waddr,
    input      [2:0]  wdata,
    input      [14:0] raddr,
    output reg [2:0]  rdata        // comes out the clock after raddr is given
);
    reg [2:0] mem [0:19199];       // 160 × 120 = 19 200 words

    initial $readmemh(INIT, mem);

    always @(posedge clk) begin
        if (we) mem[waddr] <= wdata;
        rdata <= mem[raddr];
    end
endmodule
```

- A RAM with separate read and write ports (10-13). It can be written at another address even while the screen is reading
- The initial picture is loaded with `$readmemh` (8-24). `sim/04-framebuffer-image.py` makes a file of 19,200 lines with one hex digit per line.
  The picture is a white border at the edge, color bars at the top, a circle in the middle, a diagonal line and a checkerboard at the bottom
- Synthesized, this array became 5 block RAMs (`DPB`) 4 bits wide (5 of 4,096 words hold 19,200 words)

### The writing side — the pen

`fb_pen` is a point that moves diagonally over the picture and bounces at the edges. **Once per frame it writes white (7) at its current address and moves one pixel.**
It never erases, so its trail stays as a white line. In 60 frames it moves 60 pixels, about a third of the screen width per second.

The write is done in the first clock after the visible area ends (`x` = 0, `y` = 480). If the picture is rewritten while the screen is being read,
a moving object can show the old picture in the top half and the new one in the bottom half. **Finishing rewrites in the invisible part (the vertical blank)** is the standard practice.
This RAM can read and write at the same time, so writing just one pixel mid-screen would not disturb it, but the standard form is kept.

## Run it (simulation)

`sim/04-framebuffer-tb.v` runs the pixel-clock part without the PLL and `OSER10` (`fb_core`) for 4 screens.
It turns the 10-bit TMDS back into the original 8 bits and dumps the colors of the visible pixels to a file, one screen at a time. `sim/04-framebuffer-compare.py`
compares all 307,200 pixels, one by one, with the original picture stretched 4 times.

```bash
# bash on WSL2
python3 04-framebuffer-image.py > 04-framebuffer-image.hex
iverilog -g2012 -o tb 04-framebuffer-tb.v 04-framebuffer-core.v 04-framebuffer-ram.v \
    ../../08-fpga-board/sim/19-hdmi-timing.v ../../08-fpga-board/sim/19-hdmi-tmds.v
vvp tb
python3 04-framebuffer-compare.py . screen.png
```

```text
ALIGN = 1: in one screen (420000 clocks), de 307200 clocks, hsync 0 for 50400 clocks, vsync 0 for 1600 clocks
3 screens dumped, colors other than 0x00 or 0xFF: 0, writes during the 4 screens: 4
screen 1: 0 of 307200 pixels mismatch, 16 pixels differ from the initial picture
screen 2: 0 of 307200 pixels mismatch, 32 pixels differ from the initial picture
screen 3: 0 of 307200 pixels mismatch, 48 pixels differ from the initial picture
```

- The scan counts are the same as 8-19 (307,200 visible pixels, `hsync` 96 clocks × 525 rows, `vsync` 2 rows). Delaying the syncs does not change the counts
- **In all 3 screens, all 307,200 pixels matched the expected picture.** The expected picture is the initial picture with the pen points added
- The pixels that differ from the initial picture grow by 16 per screen. When the pen writes one pixel of the picture, 4 × 4 = 16 pixels change on the screen
- The one screen right after reset is not compared, because a value that entered the sync delay during reset shows up in the first pixel

![Fig. 2 The first screen dumped from the simulation (640 × 480). The white dot at the top left of the checkerboard at the bottom is the pen's first pixel](../../../06-fpga/15-tang-nano/04-framebuffer-screen.png)

Fig. 2 is the first screen the test dumped, made into a PNG by `04-framebuffer-compare.py` (Pillow). The diagonal line is one picture pixel wide, a staircase of 4 pixels on the screen.

### What happens without delaying the syncs

Set `ALIGN` of `fb_core` to 0, and the syncs go to the encoder without delay. The same test gives this.

```text
screen 1: 4944 of 307200 pixels mismatch, 4952 pixels differ from the initial picture
```

The whole picture shifted one pixel to the right, and the 4,944 pixels at the edges where the color changes mismatched. At the left end of each row, the color of the previously read address appears for one pixel.
A one-pixel shift is easy to miss by eye. A **test that compares every pixel** finds it in one run.

## Synthesis and place-and-route

Passed with yosys 0.70+16, nextpnr-himbaechel 0.11.1-179 and `gowin_pack` (Apicula 0.37.dev29) (programming not run).
`fb_core`, `fb_ram` and the initial picture are the same as for the 9K, without changing a line. On the 20K only two things around the top level change (8-19, 8-25).

- The pins of the 20K's HDMI port are true differential (True LVDS) pins, so `ELVDS_OBUF` in `top_fb` is rewritten to `TLVDS_OBUF` (2 places; replaced with `sed`)
- The 20K's button reads 1 when pressed, so the design is wrapped in `top20k` (`sim/04-framebuffer-20k.v`), which inverts it and passes it to `rst_n`. The PLL values (126 MHz) passed unchanged from the 9K

The constraint file is the same as the 20K one of 8-19 (`sim/04-framebuffer-20k.cst`). `$readmemh` looks for the file in the current directory, so type these where `04-framebuffer-image.hex` is.

```bash
# bash on WSL2
sed 's/ELVDS_OBUF/TLVDS_OBUF/g' 04-framebuffer-top.v > 04-framebuffer-top-tlvds.v
yosys -p "read_verilog 04-framebuffer-top-tlvds.v 04-framebuffer-20k.v 04-framebuffer-core.v 04-framebuffer-ram.v \
    19-hdmi-timing.v 19-hdmi-tmds.v; synth_gowin -family gw2a -top top20k -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=04-framebuffer-20k.cst --freq 27
gowin_pack -d GW2A-18C -o top_fb.fs pnr.json
```

| What to look at | This exercise | 8-19 (color bars) |
| --- | --- | --- |
| LUT4 (nextpnr) | 431 / 20,736 | 335 |
| ALU | 196 | 178 |
| DFF | 111 | 70 |
| **BSRAM (block RAM)** | **5 / 46** | 0 |
| OSER10 (`IOLOGICO`), rPLL, CLKDIV | 3, 1, 1 | 3, 1, 1 |
| IOB | 10 | 10 |
| estimated maximum pixel clock frequency | 128.39 MHz | 147.41 MHz |
| bitstream (`.fs`) size | 7,261,512 bytes | 4,618,824 bytes |

(The 8-19 column is from "Building it with the Tang Nano 20K" in 8-19. Rerun with the same tools, it gave the same values)

- **nextpnr's `BSRAM: 5/46` is the sign that the picture went into block RAM.** Had it been built from LUTs, 19,200 words × 3 bits would add thousands of LUTs
- The `.fs` is about 2.6 MB larger than 8-19's. This is taken to be the initial contents of the block RAM. **Whether the initial picture is in it correctly was not checked from the bitstream**
- The estimated maximum frequency moves with each placement. The clock used is 25.2 MHz, and both are fast enough

## Running on batteries

Fig. 3 is the wiring that runs the programmed Tang Nano 20K on 3 AA batteries (4.5 V) and connects it to a monitor with an HDMI cable.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/breadboard/04-framebuffer-hdmi-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 Tang Nano 20K on 3 AA batteries, HDMI to a monitor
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
  W2:
    type: hdmi-cable
    from: U1.HDMI
  D1: schottky b1 b5 1N5819 cap=above
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
```

</details>

- **The HDMI cable (W<sub>2</sub>) goes into the HDMI port (Type A, the normal size) at the end of the board opposite the USB-C.** It is the thick cable running to the right of the figure; plug its other end into the monitor's HDMI input. The USB-C (W<sub>1</sub>, left of the figure) is needed only for programming
- Placement and battery wiring are the same as "Running on batteries" in 8-3 (`@ b10`). The battery + goes into column 1 (`a1`), through the Schottky diode D<sub>1</sub> (1N5819; `b1` is the anode, the cathode on the striped side is `b5`) to
  the top + rail (from `a5`). From the + rail a red wire goes down to the board's `5V` (position 40, column 10).
  The battery − goes to the top − rail, and the board's `GND` (position 39, column 11) also goes to the − rail
- **D<sub>1</sub> stops the 5 V of USB from flowing into the batteries when the USB cable and the batteries are connected at the same time** (the same idea as putting one in VSYS of the Pico 2 in 11-11 of the circuits book).
  The 4.5 V of the batteries drops about 0.3 V in D<sub>1</sub>, so about 4.2 V reaches `5V` (calculated value). With USB connected, its 5 V is higher, so the board takes power from USB
- **Whether the board runs on power fed into the `5V` pin, and whether the board's internal supplies (3.3 V and others) come up from 4.2 V, has not been checked**.
  If it does not run, change to 4 NiMH cells (4.8 V) or power it from USB-C
- Nothing is connected to the signal pins of the headers
- Only the board's current (expected around 100 mA; not measured) flows through the breadboard, within the breadboard's limits (200 mA per hole, 500 mA in total)

### Building it with the Tang Nano 9K

<details><summary>Synthesis results, wiring diagram and programming for the 9K (Fig. 4)</summary>

On the 9K (8-2), the same `top_fb` is used as the top level as it is. The pins of the HDMI port are driven by `ELVDS_OBUF`, which imitates a differential output with resistors, and the button reads 0 when pressed, so no wrapper is needed.
The constraint file is the same as the 9K one of 8-19 (`sim/04-framebuffer.cst`). The 9K's block RAM is 468 kbit (26 blocks); the 160 × 120 picture fits in 5. A 320 × 240 picture would use half.

```bash
# bash on WSL2
yosys -p "read_verilog 04-framebuffer-top.v 04-framebuffer-core.v 04-framebuffer-ram.v \
    19-hdmi-timing.v 19-hdmi-tmds.v; synth_gowin -top top_fb -json top.json"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=04-framebuffer.cst --freq 27
gowin_pack -d GW1N-9C -o top_fb.fs pnr.json
```

| What to look at | This exercise | 8-19 (color bars) |
| --- | --- | --- |
| LUT4 (nextpnr) | 442 / 8,640 | 336 |
| ALU | 196 | 178 |
| DFF | 96 | 55 |
| **BSRAM (block RAM)** | **5 / 26** | 0 |
| OSER10 (`IOLOGICO`), rPLL, CLKDIV | 3, 1, 1 | 3, 1, 1 |
| IOB | 10 | 10 |
| estimated maximum pixel clock frequency | 68.96 MHz | 81.17 MHz |
| bitstream (`.fs`) size | 3,556,722 bytes | 2,069,362 bytes |

- On the 9K too, `BSRAM` is 5, the same number as on the 20K. The `.fs` is about 1.5 MB larger than 8-19's
- Programming is `openFPGALoader -b tangnano9k` (8-4; not run). The push button that returns the pen to its starting position is on pin 4 (reads 0 when pressed)

Fig. 4 is the wiring that runs the 9K on batteries and connects it to a monitor with an HDMI cable.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/breadboard/04-framebuffer-hdmi-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 4 Tang Nano 9K on 3 AA batteries, HDMI to a monitor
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
  W2:
    type: hdmi-cable
    from: U1.HDMI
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
- From the + rail a red wire goes down to the board's `5V` (position 31, column 27), and the board's `GND` (position 26, column 32) goes to the − rail. `5V` and `GND` are in different places from the 20K
- The HDMI port is at the end opposite the USB-C on the 9K too. The role of D<sub>1</sub>, and the fact that running from the `5V` pin has not been checked, are the same as for the 20K

</details>

## Parts

| Part | Value, part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA board. Programmed through USB-C. Powered from USB-C or batteries (Fig. 3). Can also be built with the 9K (Fig. 4) |
| — | 3 AA batteries and a battery box | 1 | 4.5 V. For running with USB unplugged |
| D<sub>1</sub> | 1N5819 (Schottky, 1 A, 40 V) | 1 | stops the 5 V of USB from flowing into the batteries |
| — | breadboard (half, 30 columns) | 1 | holds the batteries and D<sub>1</sub>. Full for the 9K (Fig. 4) |
| W<sub>2</sub> | HDMI cable (Type A – Type A) | 1 | from the board's HDMI port (the end opposite the USB-C) to the monitor (Fig. 3) |
| — | monitor with an HDMI input | 1 | one that can show 640 × 480 at 60 Hz |

## Procedure for checking on hardware

1. Plug the HDMI cable into the port at the end of the board opposite the USB-C and into the monitor input (Fig. 3). First program the color bars of 8-19 and check that they appear on the monitor. If not, the cause is on the 8-19 side (PLL, pins, monitor)
2. Program `top_fb.fs` with `openFPGALoader -b tangnano20k` (8-4). See whether the picture of Fig. 2 appears. The result is "measure and fill in"
3. See whether a white dot moves from the bottom left toward the bottom right, bounces at the bottom edge and leaves a line. Pressing the push button on pin 88 (S1) returns the pen to its starting position (the drawn line does not disappear; the RAM is not cleared by reset)
4. If the picture appears but only the pen does not move, suspect `fb_pen`; if the picture is shifted one pixel sideways, the sync delay; if the picture is noise, the initial value file

## Values to check

Simulation and synthesis values. The hardware column has not been measured.

| Item | Value to check | Where it came from |
| --- | --- | --- |
| picture address | (y ÷ 4) × 160 + (x ÷ 4). 0 to 19,199 | calculation |
| mismatch between picture and screen | 0 (307,200 pixels × 3 screens) | simulation |
| screen pixels changed by one pen write | 16 (4 × 4) | (same) |
| mismatch without delaying the syncs | 4,944 pixels | (same) |
| pen speed | one picture pixel per frame (4 screen pixels). 60 pixels in 60 frames | calculated value (60.00 Hz, 8-19) |
| block RAM | 5 / 46 (5 / 26 on the 9K) | nextpnr |
| whether the picture of Fig. 2 appears on the monitor and the pen moves | "measure and fill in" | hardware |

## Verification by simulation

Run with Verilator 5.042 (lint; 5.053 for the 20K wrapper), Icarus Verilog 12.0, Yosys 0.70+16, nextpnr-himbaechel 0.11.1-179 and gowin_pack (Apicula 0.37.dev29).
The files are `sim/04-framebuffer-ram.v` (`fb_ram`), `sim/04-framebuffer-core.v` (`fb_core` and `fb_pen`), `sim/04-framebuffer-top.v`, `sim/04-framebuffer.cst`,
`sim/04-framebuffer-20k.v` (the 20K wrapper `top20k`), `sim/04-framebuffer-20k.cst`,
`sim/04-framebuffer-tb.v`, `sim/04-framebuffer-image.py`, `sim/04-framebuffer-image.hex` and `sim/04-framebuffer-compare.py`. The scan and encoder are `sim/19-hdmi-timing.v` and `sim/19-hdmi-tmds.v` of 8-19.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, `fb_core`) | 0 warnings | 0 | Agrees |
| lint (`top_fb`, with models of the Gowin primitives) | 0 warnings in our own Verilog | 0 (warnings only inside the models that come with yosys) | Agrees |
| scan counts | de 307,200, hsync 0 for 50,400, vsync 0 for 1,600 clocks | the same | Agrees |
| mismatch with the picture (3 screens) | 0, 0, 0 | the same | Agrees |
| pixels differing from the initial picture | 16, 32, 48 | the same | Agrees |
| mismatch with `ALIGN` = 0 | 4,944 | 4,944 (4,952 and 4,960 for screens 2 and 3) | Agrees |
| table of the delay (row `y` = 4) | the color of `x` = 0 comes out in the clock of `x` = 1 | checked by printing one clock at a time | Agrees |
| lint (`top20k`, `top_fb` changed to `TLVDS_OBUF`, with models of the Gowin primitives) | 0 warnings in our own Verilog | 0 (warnings only inside the models) | Agrees |
| synthesis and place-and-route (20K) | LUT4 431, ALU 196, DFF 111, BSRAM 5, IOLOGICO 3, rPLL 1, CLKDIV 1, IOB 10, 128.39 MHz | the same (5 `DPB` in yosys's table) | Agrees |
| bitstream (20K) | `gowin_pack -d GW2A-18C` passes | passed (7,261,512 bytes) | Agrees |
| synthesis and place-and-route (9K) | LUT4 442, ALU 196, DFF 96, BSRAM 5, IOLOGICO 3, rPLL 1, CLKDIV 1, IOB 10, 68.96 MHz | the same (5 `DPB`, 4 bits wide, in yosys's table) | Agrees |
| bitstream (9K) | `gowin_pack` passes | passed (3,556,722 bytes) | Agrees |
| the same test on the synthesized netlist | — | not done (the `DPB` model that comes with yosys is an empty box) | out of scope |

Numbers not checked: programming, the picture on the monitor, whether the initial contents of the block RAM match the picture on hardware (hardware needed).

## Sources

Original work. The scan, TMDS and top-level form are the originals of 8-19.

- HDMI pins, 126 MHz and 25.2 MHz, and how to use `OSER10`: [hdmi of TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example/tree/main/hdmi) by Sipeed (the same as 8-19; no Verilog copied)
- Amount of block RAM on the 20K (828 kbit, 46 blocks) and board specifications: Sipeed's [Tang Nano 20K page](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- HDMI pins of the 20K: [hdmi.cst of TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example/blob/main/hdmi/src/hdmi.cst) by Sipeed
- Amount of block RAM on the 9K (468 kbit) and board specifications: Sipeed's [Tang Nano 9K page](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
- Block RAM primitives the open tools can handle (`DPB`, `SDPB` and so on): Apicula's [Supported primitives](https://github.com/YosysHQ/apicula/wiki/Supported-primitives)
