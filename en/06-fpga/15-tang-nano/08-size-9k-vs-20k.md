---
book: fpga
chapter: 15
id: 15-8
title: See the Size Difference in Numbers — the Same Designs Synthesized for the 9K and the 20K
tier: 200
source: 自作
board: BB
device: FPGA
ja: 6dc043856480001090b0a8e6d9aa3762585c5c6f
---

# 15-8 See the Size Difference in Numbers — the Same Designs Synthesized for the 9K and the 20K

> [!WARNING]
> **This exercise has not been built on hardware.** Four designs went through synthesis, place-and-route and bitstream generation for both the Tang Nano 9K and the 20K on a local PC.
> Programming and operation on the 20K have not been checked. The maximum frequencies are the tools' estimates, not measured values.

The Tang Nano 20K has 2.4 times the LUTs of the 9K (8-2). So what changes when the same circuit is put on it?
In this exercise you choose 4 designs from earlier exercises, synthesize and place-and-route them for both boards **without changing the Verilog**, and line up the resources used and the maximum frequency.

What you learn, first:

- **The amount used (number of LUTs, flip-flops and block RAMs) is almost the same.** The same circuit needs the same number of parts. Only the size of the container (the denominator) changes
- **The estimated maximum frequency is 1.7 to 2.0 times higher on the 20K.** The speed grades differ
- **Some primitives cannot be moved as they are.** The HDMI differential outputs have different primitive names on the 9K and the 20K

There is no Analog Discovery 3 or Logic figure (this exercise compares synthesis and place-and-route reports and has no signal to measure). The wiring diagrams show only the wiring that runs the 2 boards on batteries (Fig. 1, Fig. 2).

## The 4 designs compared

| Design | Original exercise | What is in it |
| --- | --- | --- |
| blink | 8-4 (8-25 for the 20K) | one 24-bit counter |
| echo | 8-26 | UART transmit and receive |
| hdmi | 8-19 | PLL, screen scan, 3 TMDS encoders, 10-bit serializing (OSER10) |
| rv | 11-17 | PicoRV32 (a RISC-V CPU), 4 KB of RAM, UART transmit |

## Moving to the 20K

As seen in 8-25, the 20K has different pin numbers for the clock, LEDs and USB serial, and its button is 1 when pressed.
To avoid rewriting the 9K top levels, **a wrapper that puts the whole 9K top inside and only inverts the button** was written. Here is the one for echo (hdmi and rv have the same form).

```verilog
// echo of 8-26. The copies sent to the AD3 (rxd_mon, txd_mon) are not connected on the 20K
module top20k (
    input  clk,        // pin 4. 27 MHz
    input  btn,        // pin 88. S1 (1 when pressed)
    input  rxd,        // pin 70. PC → FPGA
    output txd,        // pin 69. FPGA → PC
    output err_n       // pin 15. LED (lit at 0)
);
    /* verilator lint_off PINCONNECTEMPTY */
    top u (.clk(clk), .rst_n(~btn), .rxd(rxd), .txd(txd), .err_n(err_n), .rxd_mon(), .txd_mon());
    /* verilator lint_on PINCONNECTEMPTY */
endmodule
```

The constraint file on the 20K side changes the pin numbers to the 20K ones.

| Signal | 9K | 20K |
| --- | --- | --- |
| clock (27 MHz) | pin 52 | pin 4 |
| button | pin 4 (0 when pressed, `PULL_MODE=UP`) | pin 88 (1 when pressed, `PULL_MODE=DOWN`) |
| USB serial (FPGA → PC, PC → FPGA) | pins 17, 18 | pins 69, 70 |
| LEDs | from pin 10 | from pin 15 |
| HDMI clock (p, n) | pins 69, 68 | pins 33, 34 |
| HDMI data 0, 1, 2 (p, n) | pins 71, 70 / 73, 72 / 75, 74 | pins 35, 36 / 37, 38 / 39, 40 |

For rv, `uart_tx`, `pin0` and `dbg_trap`, which went to the header on the 9K (11-17), were assigned to the board's USB serial (pin 69) and LEDs (pins 15, 16) on the 20K.

### Only HDMI changes primitive names

hdmi did not pass with just the wrapper and constraint file. Place-and-route passes, but bitstream generation stops.

```text
Exception: X23Y54/IOBA (tmds_clk_p_OBUF_O) cannot be placed - location is a True LVDS pin
```

There are 2 kinds of differential output.

| Primitive | What it is | `IO_TYPE` in the constraints | Board that uses it |
| --- | --- | --- | --- |
| `ELVDS_OBUF` | drives 2 ordinary outputs in opposite directions to look differential | `LVDS25E` | 9K (8-19) |
| `TLVDS_OBUF` | the differential output circuit inside the FPGA | `LVDS25` | 20K |

The pins connected to the 20K's HDMI socket are `TLVDS_OBUF` pins. The constraint file of Sipeed's 20K example also says `LVDS25`.
So, on the 20K side only, `ELVDS_OBUF` in `top_hdmi` was rewritten to `TLVDS_OBUF` (2 places in the source, 4 primitives. The pin names `I`, `O`, `OB` are the same).
**Even with the same Verilog, the primitive connected to a pin is decided by the board's wiring.** The PLL settings (`IDIV_SEL` = 2, `FBDIV_SEL` = 13, `ODIV_SEL` = 4)
came out the same for both devices from `gowin_pll`, so they were used as they are (VCO 504 MHz, just above the 20K's lower limit of 500 MHz).

Whether the rewritten 20K HDMI shows a picture is **not checked**. In this exercise it was only taken through to a bitstream to compare the numbers.

## Run it

The 4 designs × 2 boards run in one script.

```bash
# bash on WSL2
PICORV32=<where picorv32.v is> sh sim/08-size-run.sh
```

The commands for one are the same as 8-4 and 8-25. For the 20K, 3 places change.

```bash
# bash on WSL2
yosys -p "read_verilog -DWRAP_ECHO top.v echo_top.v uart_tx.v uart_rx.v wrap20k.v; \
          synth_gowin -family gw2a -top top20k -json echo-20k.json; stat"
nextpnr-himbaechel --json echo-20k.json --write echo-20k-pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C \
    --vopt cst=echo-20k.cst --freq 27
gowin_pack -d GW2A-18C -o echo-20k.fs echo-20k-pnr.json
```

- `-DWRAP_ECHO` selects echo from the wrapper file (the 3 wrappers are separated by `ifdef`)
- Place-and-route results move with the random seed that decides the placement (`--seed`). The script runs 4 times, with no seed and seeds 1, 2 and 3, to get the range of the maximum frequency

## Running on batteries

Fig. 1 and Fig. 2 are the wiring that runs a programmed board on 3 AA batteries (4.5 V). The `5V` and `GND` pins are in different places on the 2 boards, so they are drawn in 2 figures.
The form of the wiring is the same: the board is inserted from column 10, leaving columns 1 to 9 on the left for the batteries and the diode.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/breadboard/08-size-9k-vs-20k-1.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 1 Tang Nano 9K on 3 AA batteries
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

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/breadboard/08-size-9k-vs-20k-2.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Tang Nano 20K on 3 AA batteries
board: full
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
  D1: schottky c1 c5 1N5819 cap=above
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
```

</details>

- The battery + goes into column 1 (`a1`), through the Schottky diode D<sub>1</sub> (1N5819; `c1` is the anode, the cathode on the striped side is `c5`) to
  the top + rail (from `a5`). From the + rail a red wire goes down to the board's `5V` (column 27 for position 31 on the 9K, column 10 for position 40 on the 20K).
  The battery − goes to the top − rail, and the board's `GND` also goes to the − rail (column 32 for position 26 on the 9K, column 11 for position 39 on the 20K)
- **D<sub>1</sub> stops the 5 V of USB from flowing into the batteries when the USB cable and the batteries are connected at the same time** (the same idea as putting one in VSYS of the Pico 2 in 11-11 of the circuits book).
  The 4.5 V of the batteries drops about 0.3 V in D<sub>1</sub>, so about 4.2 V reaches `5V` (calculated value). With USB connected, its 5 V is higher, so the board takes power from USB
- The USB-C cable is needed only for programming (left of the figure)
- **Whether the board runs on power fed into the `5V` pin, and whether the board's internal supplies (3.3 V and others) come up from 4.2 V, has not been checked** (the board schematic has not been read).
  If it does not run, change to 4 NiMH cells (4.8 V) or power it from USB-C
- Only the board's current (expected around 100 mA; not measured) flows through the breadboard, within the board's limits (200 mA per hole, 500 mA in total)

## Values to check — resources used

The numbers of nextpnr's `Device utilisation` (the run with no seed). The ( ) is the share of the container.

| Design | Board | LUT4 | Flip-flops (DFF) | Carry (ALU) | Block RAM | IOB |
| --- | --- | --- | --- | --- | --- | --- |
| blink | 9K | 42 (0.5 %) | 25 (0.4 %) | 26 | 0 | 4 |
| blink | 20K | 40 (0.2 %) | 25 (0.2 %) | 26 | 0 | 3 |
| echo | 9K | 120 (1.4 %) | 79 (1.2 %) | 38 | 0 | 7 |
| echo | 20K | 133 (0.6 %) | 79 (0.5 %) | 38 | 0 | 5 |
| hdmi | 9K | 336 (3.9 %) | 55 (0.8 %) | 178 | 0 | 10 |
| hdmi | 20K | 335 (1.6 %) | 70 (0.5 %) | 178 | 0 | 10 |
| rv | 9K | 2,077 (24.0 %) | 820 (12.7 %) | 398 | 2 (7.7 % of 26) | 5 |
| rv | 20K | 2,111 (10.2 %) | 819 (5.3 %) | 398 | 2 (4.3 % of 46) | 5 |
| container size | 9K | 8,640 | 6,480 | 6,480 | 26 | 276 |
| container size | 20K | 20,736 | 15,552 | 15,552 | 46 | 384 |

- **The counts are almost the same, and the shares become 1/2.4.** The LUT4 difference is 1 to 13 (34 for rv, 1.6 %). The synthesis tool chooses slightly different structures for each family
- **The ALU count is the same for all 4.** The number of adder digits is decided by the Verilog
- Only hdmi's flip-flops differ, 55 and 70, by 15. How the synthesis table (`stat`) counts was not traced, so the reason is **unknown**
- echo and blink have fewer IOBs on the 20K because the wires to the AD3 (`rxd_mon`, `txd_mon`, `blink_out`) are not connected on the 20K
- Counting LUTs only, the PicoRV32 of rv would fit 4 times in the 9K and 9 times in the 20K (8,640 ÷ 2,077 and 20,736 ÷ 2,111. Routing gets congested, so the real number that fits is smaller; an estimate)
- Besides the table, hdmi uses 1 PLL (of 2 on the 20K) and 3 OSER10

## Values to check — maximum frequency and .fs

The maximum frequency is nextpnr's estimate (`Max frequency`, the value after routing). It is given as the range over the 4 runs: no seed and seeds 1, 2, 3.

| Design | Clock looked at | 9K | 20K | Ratio (no-seed run) |
| --- | --- | --- | --- | --- |
| blink | 27 MHz | 153 to 171 MHz | 276 to 303 MHz | 1.78 times |
| echo | 27 MHz | 193 to 220 MHz | 343 to 394 MHz | 1.96 times |
| hdmi | pixel 25.2 MHz | 83 to 85 MHz | 144 to 158 MHz | 1.73 times |
| rv | 27 MHz | 74 to 84 MHz | 148 to 156 MHz | 1.97 times |

| | 9K | 20K |
| --- | --- | --- |
| `.fs` size (blink, echo, hdmi) | 2,069,320 bytes | 4,618,782 bytes |
| `.fs` size (rv) | 3,556,680 bytes | 7,261,470 bytes |

- **With the same circuit the 20K is estimated 1.7 to 2.0 times faster.** The end of the part number is the speed grade: C6/I5 for the 9K, C8/I7 for the 20K
- Changing the seed moves the result by about 10 % even on the same board. **Do not judge which board is better, or whether a way of writing is better, from one number** (9-3)
- The hdmi report shows only the pixel clock; the 126 MHz clock five times faster (the fast side of OSER10) does not appear in the report
- The `.fs` holds settings for the whole container, so the 3 small circuits are the same size. Only rv is larger, because lines for the block RAM contents (the program) are added
- Every design meets 27 MHz (25.2 MHz for hdmi) on both boards. **For just running these 4, the 9K is enough**

## Which to choose

From the numbers of this exercise, 3 things can be said. The difference in memory (the 9K's PSRAM and the 20K's SDRAM) is covered in 15-2 and 15-3.

| Condition | Board that suits | Basis |
| --- | --- | --- |
| running the circuits of chapters 8 to 12 of this book | 9K | even the largest, rv, uses 24 % of the LUTs. The figures and procedures are written for the 9K |
| a CPU larger than PicoRV32, or a CPU with several peripherals | 20K | the same rv takes only 10 % of the LUTs |
| running the same circuit at a faster clock | 20K | the estimated maximum frequency is 1.7 to 2.0 times |

## Verification by simulation

`sim/08-size-run.sh` was run with Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63 and gowin_pack (Apicula 0.35.dev3) of OSS CAD Suite.
The files are `sim/08-size-run.sh` (script), `sim/08-size-wrap20k.v` (the 3 wrappers), `sim/08-size-echo-20k.cst`, `sim/08-size-hdmi-20k.cst` and `sim/08-size-rv-20k.cst`.
The original designs are read as they are from `sim/` of the original exercises (blink for the 20K is `sim/25-port-to-9k-20k.v` and `.cst` of 8-25).
Tests of the circuits' behavior are in the original exercises (8-4, 8-25, 8-26, 8-19, 11-17); none were added in this exercise.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, echo and rv wrappers) | (not stated) | 0 warnings (rv excludes the inside of PicoRV32 with `lint.vlt` of 11-16) | supplementary |
| lint (hdmi wrapper) | (not stated) | **not run** (it needs models of the Gowin primitives; checked by synthesis passing) | — |
| resources used (8 rows) | the table above | the same (copied from the script output) | Agrees |
| maximum frequency (8 rows × 4 runs) | the ranges in the table above | blink 170.97, 153.44, 167.62, 167.79 / 303.49, 278.01, 283.69, 276.09; echo 192.72, 219.73, 202.92, 210.66 / 378.07, 386.85, 393.70, 342.82; hdmi 83.37, 84.21, 83.02, 84.93 / 144.15, 148.99, 151.98, 158.20; rv 75.64, 73.84, 74.87, 83.65 / 148.65, 148.26, 149.63, 156.40 MHz (9K / 20K; no seed, 1, 2, 3) | Agrees |
| `.fs` size | the table above | the same | Agrees |
| 20K hdmi left with `ELVDS_OBUF` | `gowin_pack` stops | stopped with `cannot be placed - location is a True LVDS pin` | Agrees |
| 20K hdmi with `TLVDS_OBUF` and `LVDS25` | passes | the `.fs` was made (the p and n pins each written with `IO_LOC`) | Agrees |
| PLL settings | the same for both devices | `gowin_pll -d "GW1NR-9 C6/I5"` and `-d "GW2AR-18 C8/I7"` give the same 3 values for 27 MHz → 126 MHz | Agrees |
| the 9K numbers and the original exercises | the same as 8-4, 8-26, 11-17 | blink LUT4 42, 170.97 MHz; echo LUT4 120, 192.72 MHz; rv LUT4 2,077, 75.64 MHz, the same as the tables of the original exercises | Agrees |

Not checked: programming and operation on hardware (either board), whether the 20K HDMI shows a picture, the direction of the 20K button (8-25), the maximum frequency on hardware.

## Sources

Original work. The designs are the originals of 8-4, 8-19, 8-26 and 11-17. PicoRV32 is [YosysHQ/picorv32](https://github.com/YosysHQ/picorv32) (ISC license).

- 20K specifications and pins: Sipeed's [Tang Nano 20K page](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html) and
  `hdmi/src/hdmi.cst` (HDMI pins 33 to 40 and `IO_TYPE=LVDS25`), `uart/src/top.cst` and `led/blink_leds/src/blink_leds.cst` of [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example)
- 9K specifications and pins: Sipeed's [Tang Nano 9K page](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html) and [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example)
- How to pass the device name, and the table of supported primitives (`rPLL`, `OSER10`, block RAM): `examples/Makefile` of [Apicula](https://github.com/YosysHQ/apicula) and
  [Supported primitives](https://github.com/YosysHQ/apicula/wiki/Supported-primitives) in its wiki
- Tools: [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build)
