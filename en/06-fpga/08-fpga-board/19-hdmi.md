---
book: fpga
chapter: 8
id: 8-19
title: Putting a picture on HDMI
tier: 200
source: 自作
board: BB
device: FPGA
ja: 2caa0f9ba7fdf038c2375053e26ecb1d0d578757
---

# 8-19 Putting a picture on HDMI

> [!WARNING]
> **This exercise has not been built on hardware.** The scan timing and the TMDS encoder passed self-checking tests run with Verilator and Icarus Verilog,
> and the top level, including the PLL, OSER10 and the differential outputs, went through yosys synthesis, nextpnr place-and-route and `gowin_pack` bitstream generation on a local PC.
> **Programming the board and whether a picture appears on a monitor have not been checked.** The hardware rows of "Values to check" say "measure and fill in".

The Tang Nano 20K has an HDMI receptacle. It is wired straight to FPGA pins, with no video IC in between.
**The FPGA makes the whole HDMI signal.** This exercise shows 8 color bars on a 640 × 480, 60 Hz screen.
To build with the Tang Nano 9K, open "Building it with the Tang Nano 9K" at the end of the exercise (8-2).

The Analog Discovery 3 is not used (one HDMI line runs at 252 Mbps, beyond the 125 MS/s of the AD3's Logic).
The screen figure is the scan timing counted in simulation (Fig. 2). The wiring diagram shows the board plugged into a breadboard so that it can also run on batteries, connected to a monitor with an HDMI cable (Fig. 3).
There is no schematic: the HDMI receptacle is connected to the FPGA on the board, and there are no parts outside the board.

## What HDMI carries

What this exercise sends is a signal of the same form as **DVI**, the base of HDMI (no sound and no extra data). A monitor with an HDMI input also shows this form (rough guide; it depends on the monitor).

| Line | Content |
| --- | --- |
| Data 0 | Blue, 8 bits. hsync and vsync in the invisible area |
| Data 1 | Green, 8 bits |
| Data 2 | Red, 8 bits |
| Clock | The pixel clock (25.2 MHz) itself |

- **The 8 bits of a pixel become a 10-bit symbol (TMDS), sent one bit after another on one line.** That is 10 bits per pixel, so one line runs at 25.2 MHz × 10 = 252 Mbps
- All 4 lines are **differential**, sent as the voltage difference between 2 wires, and the FPGA drives them with `TLVDS_OBUF` (differential output)
- Putting the 10 bits in a row on one line is done by `OSER10`, a dedicated circuit next to the pin, which outputs one bit on each edge of a clock at 5 times the pixel clock (126 MHz)

| Stage | Frequency | How it is made |
| --- | --- | --- |
| Oscillator on the board | 27 MHz | pin 4 |
| PLL | 126 MHz (5 times the pixel clock) | `rPLL`. `IDIV_SEL` 2, `FBDIV_SEL` 13, `ODIV_SEL` 4 (27 × 14 ÷ 3. VCO 504 MHz, just above the 500 MHz lower limit of the 20K). Found with `gowin_pll` (8-10) |
| Pixel clock | 25.2 MHz | `CLKDIV` divides 126 MHz by 5 |

The standard pixel clock for 640 × 480, 60 Hz is 25.175 MHz, and 25.2 MHz is 0.1 % fast. One screen is 420,000 clocks, so the screen rate is 25.2 MHz ÷ 420,000 = 60.00 Hz. Sipeed's example uses the same 126 MHz and 25.2 MHz.

## Scan timing

| Direction | Visible | Front porch | Sync | Back porch | Total |
| --- | --- | --- | --- | --- | --- |
| Horizontal (pixels) | 640 | 16 | 96 | 48 | 800 |
| Vertical (lines) | 480 | 10 | 2 | 33 | 525 |

At this resolution the syncs (`hsync` `vsync`) are negative (0 during sync). The flag that is 1 in the visible area is called `de`. `sim/19-hdmi-timing.v` is written with only 2 counters (`x` 0 to 799, `y` 0 to 524) and the comparisons in this table.

## The TMDS encoder

The content of `sim/19-hdmi-tmds.v` (excerpt). It turns the procedure of the DVI 1.0 specification straight into Verilog.

```verilog
    // stage 1: reduce the transitions
    wire [3:0] n1d = ones8(d);
    wire       use_xnor = (n1d > 4'd4) || (n1d == 4'd4 && !d[0]);
    wire [8:0] qm;
    assign qm[0] = d[0];
    genvar i;
    generate
        for (i = 1; i < 8; i = i + 1) begin : g_qm
            assign qm[i] = use_xnor ? ~(qm[i-1] ^ d[i]) : (qm[i-1] ^ d[i]);
        end
    endgenerate
    assign qm[8] = ~use_xnor;

    // stage 2: look at the difference between ones and zeros sent so far (cnt) and decide whether to invert
    wire [3:0]        n1q  = ones8(qm[7:0]);
    wire signed [5:0] diff = $signed({2'b00, n1q}) - $signed(6'd4);   // (number of ones − number of zeros) ÷ 2
    reg  signed [5:0] cnt;

    always @(posedge clk)
        if (rst) begin
            q   <= 10'd0;
            cnt <= 6'sd0;
        end else if (!de) begin
            case (ctrl)
                2'b00:   q <= 10'b1101010100;
                2'b01:   q <= 10'b0010101011;
                2'b10:   q <= 10'b0101010100;
                default: q <= 10'b1010101011;
            endcase
            cnt <= 6'sd0;
        end else if (cnt == 6'sd0 || diff == 6'sd0) begin
            q   <= {~qm[8], qm[8], qm[8] ? qm[7:0] : ~qm[7:0]};
            cnt <= qm[8] ? cnt + 2 * diff : cnt - 2 * diff;
        end else if ((cnt > 0 && diff > 0) || (cnt < 0 && diff < 0)) begin
            q   <= {1'b1, qm[8], ~qm[7:0]};
            cnt <= cnt + (qm[8] ? 6'sd2 : 6'sd0) - 2 * diff;
        end else begin
            q   <= {1'b0, qm[8], qm[7:0]};
            cnt <= cnt - (qm[8] ? 6'sd0 : 6'sd2) + 2 * diff;
        end
```

- **Stage 1 reduces the bit transitions.** It rebuilds the byte with XOR (or XNOR) against the previous bit and records which one it used in the 9th bit. For colors with many ones, XNOR gives fewer transitions
- **Stage 2 evens out the number of ones and zeros.** It remembers `cnt`, the difference between the ones and zeros sent so far, and if the difference would grow, it inverts the 8 bits before sending and records the inversion in the 10th bit.
  This keeps DC from building up on the line
- In the invisible area (`de` = 0) it sends one of 4 fixed symbols instead of a color. On the data 0 line, the choice of symbol carries `hsync` and `vsync`

## The rest of the Verilog

The color bars divide `x` into 80-pixel steps, giving 8 colors: white, yellow, cyan, green, magenta, red, blue, black (`sim/19-hdmi-video.v`. Each color's 8 bits are all 0 or all 1).
The top level `sim/19-hdmi-top.v` (`top_hdmi`) connects the PLL, `CLKDIV`, 3 `OSER10` and 4 differential outputs.
On the 20K, its `ELVDS_OBUF` is rewritten to `TLVDS_OBUF` (2 places, `sed 's/ELVDS_OBUF/TLVDS_OBUF/g'`), and it is wrapped in `sim/19-hdmi-20k.v` (`top20k`), which inverts the button.
The pins of the 20K's HDMI port are true differential (True LVDS) pins, and making the bitstream stops unless `TLVDS_OBUF` is used (15-8). One `OSER10` is written like this.

```verilog
OSER10 s (.Q(ser[c]),
          .D0(t[c][0]), .D1(t[c][1]), .D2(t[c][2]), .D3(t[c][3]), .D4(t[c][4]),
          .D5(t[c][5]), .D6(t[c][6]), .D7(t[c][7]), .D8(t[c][8]), .D9(t[c][9]),
          .PCLK(clk_px), .FCLK(clk_5x), .RESET(rst));
TLVDS_OBUF o (.I(ser[c]), .O(tmds_d_p[c]), .OB(tmds_d_n[c]));
```

The 20K constraint file `sim/19-hdmi-20k.cst` (the same as in 15-8) writes the 4 differential pairs split into `p` and `n`, one pin per line, with `IO_TYPE=LVDS25`. An excerpt (data 1 and 2 take the same form):

```text
IO_LOC "clk" 4;
IO_LOC "btn" 88;
IO_PORT "btn" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "tmds_clk_p" 33;
IO_PORT "tmds_clk_p" IO_TYPE=LVDS25 PULL_MODE=NONE DRIVE=3.5;
IO_LOC "tmds_clk_n" 34;
IO_PORT "tmds_clk_n" IO_TYPE=LVDS25 PULL_MODE=NONE DRIVE=3.5;
IO_LOC "tmds_d_p[0]" 35;
IO_LOC "tmds_d_n[0]" 36;
```

The pins are 33 and 34 for the clock, and 35/36, 37/38, 39/40 for data 0 to 2 (in the order `p`, `n`). The 20K button (pin 88) gives 1 when pressed, so the wrapper inverts it into the `rst_n` of `top_hdmi` (8-25).

```bash
# bash on WSL2
verilator --lint-only -Wall -Wno-DECLFILENAME --top-module video_core \
    19-hdmi-video.v 19-hdmi-timing.v 19-hdmi-tmds.v
```

The lint gives 0 warnings (also 0 for the 9K top level `top_hdmi`, linted together with the models of the Gowin primitives).

## Run it (simulation)

`sim/19-hdmi-tb.v` runs the pixel-clock part without the PLL and `OSER10` (`video_core`) for 2 screens.
It counts the timing within one screen, decodes each 10-bit output back to the original 8 bits inside the testbench, and compares it with the color bar color at every pixel.

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_hdmi 19-hdmi-tb.v 19-hdmi-video.v 19-hdmi-timing.v 19-hdmi-tmds.v
./obj_dir/Vtb_hdmi
```

```text
in 1 screen (420000 clocks): de 307200 clocks, visible lines 480
hsync: count of 0 50400 (525 falling edges, 96 clocks each)
vsync: count of 0 1600 clocks (2 lines)
vsync falling-edge interval: 420000 clocks
color mismatches 0, control symbol mismatches 0
max difference between ones and zeros in a line: 8 bits
```

- `de` is 307,200 clocks = 640 × 480. `hsync` is 96 clocks in every one of the 525 lines, and `vsync` is 2 lines (1,600 clocks)
- The `vsync` interval of 420,000 clocks is 16.667 ms at 25.2 MHz, 60.00 Hz (calculated value)
- **At all 307,200 pixels, the color decoded from the 10 bits matched the color bars, and the symbols in the invisible area all matched as well**
- The difference between ones and zeros in the bits sent was at most 8 bits within a line. The encoder watches the difference and inverts (without that, one white line would have 640 × 8 more ones than zeros)

## Simulated waveforms

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/logic/19-hdmi.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 One line, hsync low 96 px (3.81 µs)
device: generic
time: 4us/div
start: -2us
signals:
  de:    edges -2us=0 0s=1 25.397us=0 31.746us=1
  hsync: edges -2us=1 26.032us=0 29.841us=1
cursors: [0s, 31.746us]
trigger: de rising at 0s
```

</details>

One visible line. `de` is 1 for 640 pixels (25.40 µs); after the front porch of 16 pixels (0.63 µs), `hsync` goes to 0 for just 96 pixels (3.81 µs).
The cursor ΔX is one line, 31.75 µs, and 1/ΔX is 31.50 kHz (the horizontal frequency). The times are calculated values, pixel counts divided by 25.2 MHz; the pixel counts at the transitions were counted in simulation.

## Synthesis and place-and-route

It went through yosys 0.70+16, nextpnr-himbaechel 0.11.1-63 and `gowin_pack` (Apicula 0.35.dev3) with the 20K commands of 8-25 (the board was not programmed). As in 8-16, the newer yosys is used.

| What to look at | Value |
| --- | --- |
| LUT4 (nextpnr) | 335 / 20,736 |
| ALU | 178 |
| DFF | 70 |
| OSER10 (`IOLOGICO` in nextpnr) | 3 |
| rPLL, CLKDIV | 1 / 2, 1 / 8 |
| IOB | 10 (8 for the 4 differential pairs, 2 for the clock and the button) |
| Estimated maximum frequency of the pixel clock | 144.15 MHz (about 5 times 25.2 MHz) |

nextpnr reports PASS against `--freq 27`. The frequency actually used is 25.2 MHz, and the estimate is well above it. The 126 MHz side is used only inside `OSER10`.

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA board. Programmed over USB-C. Powered from USB-C or batteries (Fig. 3) |
| — | Breadboard (half, 30 columns) | 1 | Holds the board, the batteries and D<sub>1</sub> |
| — | Jumper wires | 5 | 3 for the battery +, 2 for GND |
| W<sub>1</sub> | USB-C cable (one that carries data) | 1 | PC to board. Needed only for programming |
| BAT | 3 AA batteries and a battery box (4.5 V) | 1 | Power for running away from the PC. Its leads plug into the breadboard |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | Stops the USB 5 V from flowing into the batteries |
| W<sub>2</sub> | HDMI cable (Type A – Type A) | 1 | From the board's receptacle (the end opposite USB-C) to the monitor |
| — | Monitor with an HDMI input | 1 | One that can show 640 × 480, 60 Hz |

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/19-hdmi-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 Tang Nano 20K, battery-ready, HDMI to a monitor
board: half
parts:
  U1: tang-nano-20k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  W2:
    type: hdmi-cable
    from: U1.HDMI
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  D1: schottky b1 b5 1N5819 cap=above
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
```

</details>

- Placement and battery wiring are the same as Fig. 2 of 8-3 (`@ b10`, batteries and D<sub>1</sub> in columns 1–9 on the left). The HDMI port is at the end opposite the USB-C, and W<sub>2</sub> extends to the right of the figure
- The idea of the battery wiring is the same as in 8-3 (D<sub>1</sub> stops backflow when USB and the batteries are connected at the same time; whether it runs when fed from `5V` is not verified). `5V` (position 40) is in column 10 and `GND` (position 39) in column 11
- Nothing connects to the signal pins of the header. The HDMI pins of the 20K (33 to 40) are not brought out to the header

### Building it with the Tang Nano 9K

<details><summary>Wiring diagram, pin table, differential outputs and constraints, synthesis results for the 9K (Fig. 4)</summary>

The 9K (8-2) also has an HDMI receptacle at the end opposite the USB-C. The board goes in from column 10, leaving columns 1–9 on the left for the batteries and D<sub>1</sub> (the wiring is the same as Fig. 4 of 15-4).

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/19-hdmi-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 4 With the 9K, HDMI port also opposite USB-C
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

- `5V` (position 31) is in column 27 and `GND` (position 26) in column 32. The parts are the same as for the 20K, with U1 replaced by a Sipeed Tang Nano 9K (GW1NR-9) and the breadboard by a full one (63 columns)
- **Header positions 23 and 24 of the 9K (IO68, IO69) are the same pins as the HDMI lines.** When you use HDMI, connect nothing to these 2 header pins

The HDMI port of the 9K connects to other FPGA pins, and **the name of the differential output primitive changes too** (15-8). The port pins of the 9K are driven by `ELVDS_OBUF`, which imitates differential output with resistors.

| Signal | 20K | 9K |
| --- | --- | --- |
| Clock `clk` (27 MHz) | pin 4 | pin 52 |
| Button (S1) | pin 88 (`btn`, 1 when pressed; inverted by the wrapper into `rst_n`) | pin 4 (`rst_n`, 0 when pressed) |
| HDMI clock (p, n) | pins 33, 34 | pins 69, 68 |
| HDMI data 0, 1, 2 (p, n) | pins 35/36, 37/38, 39/40 | pins 71/70, 73/72, 75/74 |
| Differential output primitive | `TLVDS_OBUF`, `IO_TYPE=LVDS25` | `ELVDS_OBUF`, `IO_TYPE=LVDS25E` |

On the 9K, `sim/19-hdmi-top.v` (`top_hdmi`) is the top level as it is (`ELVDS_OBUF` unchanged, no wrapper). The constraint file `sim/19-hdmi.cst` writes the 4 differential pairs in 8 lines, split into `p` and `n`, and adds `IO_TYPE=LVDS25E`.

```text
IO_LOC "tmds_d_p[0]" 71;
IO_PORT "tmds_d_p[0]" IO_TYPE=LVDS25E PULL_MODE=NONE DRIVE=8;
IO_LOC "tmds_d_n[0]" 70;
IO_PORT "tmds_d_n[0]" IO_TYPE=LVDS25E PULL_MODE=NONE DRIVE=8;
```

The constraint file of Sipeed's 9K example writes it on one line, `IO_LOC "tmds_d_p[0]" 71,70;`, but
**given this form, nextpnr stopped with `Unconstrained IO` on the `n` side**. Writing `n` on its own line made it stop again, this time trying to place a separate buffer at the same site as `p`,
and it passed only after `IO_TYPE=LVDS25E` was added (the same way as `tangnano9k.cst` in Apicula's examples).

Synthesis and place-and-route on the 9K (yosys 0.70+16, nextpnr-himbaechel 0.11.1-63):

| What to look at | Value |
| --- | --- |
| LUT4 (nextpnr) | 336 / 8,640 |
| ALU | 178 |
| DFF | 55 |
| OSER10 (`IOLOGICO` in nextpnr) | 3 |
| rPLL, CLKDIV | 1 / 2, 1 / 8 |
| IOB | 10 |
| Estimated maximum frequency of the pixel clock | 83.37 MHz |

- The PLL values (2, 13, 4) are the same on the 9K (`gowin_pll -d "GW1NR-9 C6/I5"`). The bitstream is 2,069,320 bytes
- Programming is `openFPGALoader -b tangnano9k` (not run)

</details>

## Procedure for checking on hardware

1. Build `top20k.fs` and program it with `openFPGALoader -b tangnano20k` (8-4, 8-25)
2. Connect the monitor with the HDMI cable. Check that 8 bars appear from the left, white, yellow, cyan, green, magenta, red, blue, black, each 80 pixels wide. The result: "measure and fill in"
3. If nothing appears, check in the monitor's information display that it recognizes 640 × 480, 60 Hz. If the monitor does not accept 25.2 MHz, change the PLL values to get closer to 25.175 MHz (`gowin_pll`, 8-10)

## Values to check

Simulation and synthesis values. The hardware row has not been measured.

| Item | Value to check | Where it came from |
| --- | --- | --- |
| Clocks per screen, visible pixels | 420,000, 307,200 | simulation |
| Width of hsync, vsync | 96 clocks, 2 lines | (same) |
| Screen rate | 60.00 Hz (25.2 MHz ÷ 420,000) | calculated value |
| Time per line | 31.75 µs (horizontal 31.50 kHz) | calculated value (800 ÷ 25.2 MHz) |
| Color mismatches | 0 (307,200 pixels) | simulation |
| Maximum difference between ones and zeros | 8 bits | (same) |
| Resources used | LUT4 335, OSER10 3, rPLL 1, CLKDIV 1 | nextpnr |
| Does it show on the monitor | "measure and fill in" | hardware |

## Verification by simulation

`sim/19-hdmi-timing.v` `sim/19-hdmi-tmds.v` `sim/19-hdmi-video.v`
`sim/19-hdmi-top.v` `sim/19-hdmi-tb.v` `sim/19-hdmi-20k.v` `sim/19-hdmi-20k.cst` `sim/19-hdmi.cst` were run again with Verilator 5.042, Icarus Verilog, Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63 and gowin_pack (Apicula 0.35.dev3).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`video_core`, `top_hdmi`) | 0 | 0 | Agrees |
| Tests (Verilator, Icarus Verilog) | the 6 lines above | the same from both | Agrees |
| 20K synthesis and place-and-route (`top20k`, `top_hdmi` changed to `TLVDS_OBUF`) | LUT4 335, ALU 178, DFF 70, IOLOGICO 3, rPLL 1, CLKDIV 1, IOB 10, 144.15 MHz | the same | Agrees |
| 20K bitstream | `gowin_pack -d GW2A-18C` passes | passed (4,618,782 bytes) | Agrees |
| PLL values | 2, 13, 4 for 126 MHz | the same as the output of `gowin_pll -d "GW2AR-18 C8/I7" -i 27 -o 126` and of `-d "GW1NR-9 C6/I5"` (VCO 504 MHz). Also the same as the PLL values in Sipeed's example | Agrees |
| Behavior of `OSER10` and the differential outputs | — | not simulated (the PLL and `CLKDIV` models do not produce clocks) | Not applicable |
| 9K synthesis and place-and-route | LUT4 336, ALU 178, DFF 55, IOLOGICO 3, rPLL 1, CLKDIV 1, IOB 10, 83.37 MHz | the same | Agrees |
| 3 ways of writing the 9K constraint file | one line `71,70` gives `Unconstrained IO`, adding only `n` gives a site conflict, `LVDS25E` passes | the same (all 3 run locally. Only the passing form is in `sim/`) | Agrees |
| 9K bitstream | `gowin_pack` passes | passed (2,069,320 bytes) | Agrees |

## Sources

Original work.

- TMDS encoding procedure: the DVI 1.0 specification of the Digital Display Working Group (section 3.3). Explanation: [Transition Minimized Differential Signaling (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Transition_Minimized_Differential_Signaling)
- HDMI pins, 126 MHz and 25.2 MHz, how to use `OSER10` and the differential outputs: Sipeed's [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) (`hdmi/src/hdmi.cst`, 8-25, 15-8) and [hdmi in TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example/tree/main/hdmi) (the Verilog was rewritten, not copied)
- Writing the constraint file for the open tools (`LVDS25E`): Apicula's [tangnano9k.cst](https://github.com/YosysHQ/apicula/blob/master/examples/tangnano9k.cst) and [DVI example](https://github.com/YosysHQ/apicula/tree/master/examples/DVI)
