---
book: fpga
chapter: 15
id: 15-1
title: Lighting the RGB LED (WS2812) on the 20K Board — the Circuit of 7-12 at 27 MHz
tier: 200
source: 自作
board: BB
device: FPGA
ja: 36770c81803e174a50bdf45243db7289544bb037
---

# 15-1 Lighting the RGB LED (WS2812) on the 20K Board — the Circuit of 7-12 at 27 MHz

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passed the Verilator lint, the colors were read back in a simulation on a PC,
> and synthesis, place-and-route and bitstream generation for the Tang Nano 20K went through with Yosys, nextpnr and gowin_pack.
> Programming the board and the color of the LED have not been checked. The "Values to check" are calculated values and simulation values.

The Tang Nano 20K board carries one RGB LED (WS2812) that receives its color over one wire, connected to **pin 79** of the FPGA.
In 7-12 a WS2812B and a 74HCT125 were added to the Tang Nano 9K on a breadboard; on the 20K the same transmitter circuit can be tried **without adding anything**.

- The transmitter circuit `ws2812_tx` of 7-12 is used **unchanged**. The oscillator of the 20K is 27 MHz, the same as the 9K, so the `parameter` values can stay at their defaults
- Only the top level is new. 7-12 switched between the three colors red, green and blue. This exercise **moves the color smoothly around one cycle** (red → yellow → green → cyan → blue → magenta → red)
- The buttons work the opposite way from the 9K (on the 20K a press gives 1), so the NOT on the reset is not needed (8-25)

The Analog Discovery 3 is not included (it works with the LED on the board alone, and no wire has to leave the header). The wiring diagram shows only the wiring that runs the board from batteries (Fig. 2).

## Timing

The times that `ws2812_tx` makes are the same as in 7-12. One clock at 27 MHz is 37.04 ns.

| Symbol | Meaning | WS2812B datasheet value | Clocks | Time | Difference from the center |
| --- | --- | --- | --- | --- | --- |
| T0H | high time for a 0 | 0.40 µs ± 150 ns | 11 | 407 ns | +7 ns |
| T1H | high time for a 1 | 0.80 µs ± 150 ns | 22 | 815 ns | +15 ns |
| T0L | low time for a 0 | 0.85 µs ± 150 ns | 23 | 852 ns | +2 ns |
| T1L | low time for a 1 | 0.45 µs ± 150 ns | 12 | 444 ns | −6 ns |
| 1 bit | T0H + T0L, T1H + T1L | 1.25 µs ± 600 ns | 34 | 1259 ns | +9 ns |
| RES | low time that latches the color | 50 µs or more | 8100 | 300 µs | — |

**The part number of the LED on the 20K board has not been verified** (the name in the Sipeed example is `ws2812`). The datasheet values in the table are those of the WS2812B, as in 7-12.
Members of the WS2812 family differ a little in their timing rules by part number, so if no color appears, first check the part number and the documents of the LED on the board.

Whether the supply voltage of the LED and the 3.3 V output of the FPGA are enough for a 1 at the LED's input has not been checked either.
The Sipeed example drives it directly from pin 79, so this exercise puts nothing in between either.

## Turning the color

The color is set by two numbers: the **segment** (`seg`, 0–5) and the **position within the segment** (`lvl`, 0–30).
Within one segment only one of the three colors goes up or down one step at a time; the other two stay at 31 or 0.

| Segment | Color change | Red | Green | Blue |
| --- | --- | --- | --- | --- |
| 0 | red → yellow | 31 | goes up | 0 |
| 1 | yellow → green | goes down | 31 | 0 |
| 2 | green → cyan | 0 | 31 | goes up |
| 3 | cyan → blue | 0 | goes down | 31 |
| 4 | blue → magenta | goes up | 0 | 31 |
| 5 | magenta → red | 31 | 0 | goes down |

- The color that goes up is `lvl`, the color that goes down is `31 − lvl`. After the last position of a segment (`lvl` = 30) comes step 0 of the next segment. That is the target color of the previous segment
- One cycle is 6 × 31 = 186 steps. With 435 484 clocks (16.129 ms) per step, one cycle is 3.000 s
- The maximum brightness is 31 (about 1/8 of 255). The LED on the board is seen close to the eyes, so it is dimmed. The sum of the three colors moves between 31 and 62

## Verilog

`ws2812_tx` is used as the original of 7-12 (`06-fpga/07-serial/sim/12-ws2812.v`) without changes (not copied here). The top level `top.v` is new.

```verilog
// Top level for the Tang Nano 20K. Turns the color of the WS2812 on the board (pin 79) smoothly: red → yellow → green → cyan → blue → magenta → red.
// The sender is ws2812_tx of 7-12 (unchanged). The color is set by 6 segments (seg) and 31 steps within a segment (lvl)
module top #(
    parameter STEP = 435_484           // clocks per step (16.129 ms at 27 MHz; 6 × 31 steps make 3 s)
) (
    input  clk,                        // pin 4. The 27 MHz of the board
    input  rst,                        // pin 88. Button S1 (1 when pressed)
    input  hold,                       // pin 87. Button S2 (1 when pressed). Holds the color while pressed
    output din                         // pin 79. DIN of the WS2812 on the board
);
    localparam integer W = $clog2(STEP);
    reg  [W-1:0] tcnt;
    reg  [2:0]   seg;                  // 0–5. Which two colors we are between
    reg  [4:0]   lvl;                  // 0–30. Position within the segment
    reg          start;
    // Values right after programming. The circuit starts here even if the reset (S1) is never pressed (2-18)
    initial begin tcnt = {W{1'b0}}; seg = 3'd0; lvl = 5'd0; start = 1'b0; end
    wire         busy;

    // The rising color is lvl, the falling color is 31 - lvl, a still color is 31 or 0 (brightness up to about 1/8 of 255)
    wire [7:0] up   = {3'b000, lvl};
    wire [7:0] down = {3'b000, 5'd31 - lvl};
    reg  [7:0] r, g, b;
    always @(*)
        case (seg)
            3'd0:    begin r = 8'd31; g = up;    b = 8'd0;  end   // red → yellow
            3'd1:    begin r = down;  g = 8'd31; b = 8'd0;  end   // yellow → green
            3'd2:    begin r = 8'd0;  g = 8'd31; b = up;    end   // green → cyan
            3'd3:    begin r = 8'd0;  g = down;  b = 8'd31; end   // cyan → blue
            3'd4:    begin r = up;    g = 8'd0;  b = 8'd31; end   // blue → magenta
            default: begin r = 8'd31; g = 8'd0;  b = down;  end   // magenta → red
        endcase

    /* verilator lint_off PINCONNECTEMPTY */
    ws2812_tx u_tx (.clk(clk), .rst(rst), .start(start), .grb({g, r, b}), .dout(din), .busy(busy), .done());
    /* verilator lint_on PINCONNECTEMPTY */

    always @(posedge clk)
        if (rst) begin
            tcnt <= {W{1'b0}}; seg <= 3'd0; lvl <= 5'd0; start <= 1'b0;
        end else begin
            start <= !busy && !start;              // when a send is done, send the current color again (about every 331 µs)
            if (hold)
                tcnt <= {W{1'b0}};
            else if (tcnt == STEP[W-1:0] - 1'b1) begin
                tcnt <= {W{1'b0}};
                if (lvl == 5'd30) begin            // on the 31st step go to the next segment (step 0 of the next segment is the end color of this one)
                    lvl <= 5'd0;
                    seg <= (seg == 3'd5) ? 3'd0 : seg + 3'd1;
                end else
                    lvl <= lvl + 5'd1;
            end else
                tcnt <= tcnt + 1'b1;
        end
endmodule
```

- The WS2812 receives green, red, blue in that order, so the colors are concatenated as `{g, r, b}`
- The color changes only once every 16 ms, but it is sent about every 331 µs. The same color is sent about 48 times. If one send is corrupted by noise, the next send corrects it
- While S2 is pressed, `tcnt` is held at 0, so the color stops there. Stop at a color you want to see and you can count the three color values

The constraint file `top.cst`.

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst" 88;
IO_PORT "rst" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "hold" 87;
IO_PORT "hold" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "din" 79;
IO_PORT "din" IO_TYPE=LVCMOS33 DRIVE=8;
```

Pin 4 (clock), pins 88 and 87 (buttons, `PULL_MODE=DOWN`) and pin 79 (WS2812) are the same numbers as in the Sipeed examples (the `.cst` of `led`, `hdmi` and `ws2812` in TangNano-20K-example).

## Run it (simulation)

The testbench (`sim/01-ws2812-onboard-tb.v`) reads the same way as 7-12: a high pulse on `din` longer than 0.6 µs is read as 1, and the bits are put back into 24 bits.
One step is shortened to `STEP = 10000` clocks (370 µs) to run a whole cycle, and `hold` is set to 1 for 5 ms starting at 20 ms.

```bash
# bash on WSL2
iverilog -g2012 -s tb_ws2812_onboard -o tb 01-ws2812-onboard-tb.v 01-ws2812-onboard-top.v 12-ws2812.v
vvp tb
```

```text
color   0: G R B = 00 1f 00 (0.030 ms)
color   1: G R B = 01 1f 00 (0.690 ms)
color   2: G R B = 02 1f 00 (1.021 ms)
color  31: G R B = 1f 1f 00 (11.590 ms)
color  62: G R B = 1f 00 00 (28.436 ms)
color  93: G R B = 1f 00 1f (39.997 ms)
color 124: G R B = 00 00 1f (51.558 ms)
color 155: G R B = 00 1f 1f (63.118 ms)
color 186: G R B = 00 1f 00 (74.348 ms)
high width of 0 407.4-407.4 ns, high width of 1 814.8-814.8 ns, bit period 1259.3-1259.3 ns, reset low at least 300.53 us
frames 234, colors 194, steps not equal to 1: 0, changes during hold: 0, sum of the three colors 31-62
```

- Every 31 colors it passes a corner: red → yellow (G and R both 0x1f) → green → cyan → blue → magenta, and at color 186 it is back at red
- Between neighboring colors exactly one of the three colors differs, by 1, everywhere (also at the segment boundaries)
- While `hold` was 1 for 5 ms, the color did not change. That is why the time of color 62 is 5 ms later than 31 steps (11.5 ms)
- The times are the end of the frame that was read. After the color changes, it waits up to 331 µs for the next frame

## Synthesis and place-and-route

The three steps went through with the 20K commands of 8-25 (programming not run).

```bash
# bash on WSL2
yosys -p "read_verilog top.v 12-ws2812.v; synth_gowin -family gw2a -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

| Item | Result (Yosys 0.70+16, nextpnr-himbaechel 0.11.1-179) |
| --- | --- |
| LUT (LUT1–4) | 128 |
| MUX2_LUT5–8 | 27 |
| ALU | 42 |
| FF (DFFR, DFFRE) | 72 |
| nextpnr LUT4 | 174 / 20,736 |
| nextpnr IOB | 4 / 66 |
| nextpnr estimate of the maximum frequency | 215.89 MHz (PASS at 27 MHz) |
| size of `top.fs` | 4,618,824 bytes |

It uses less than 1 % of the 20,736 LUTs. The estimate of the maximum frequency moves with each placement.

## Expected waveform

The transitions of the first frame of the simulation (red: G 0x00, R 0x1f, B 0x00) are copied. The first rising edge is 0 s.
**This is not a measurement screen.** Pin 79 also appears on header position 27 (`2812_DIN` in the Sipeed pinout), but it has not been measured on hardware, so there is no figure that connects the AD3.
The frame of the figure matches the Logic settings of 7-12 (4 µs/div, 100 MS/s).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/logic/01-ws2812-onboard.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 Red (G 0x00, R 0x1f, B 0x00), bits 12-16 long
device: ad3
time: 4us/div
start: -1us
sample: 100MHz
signals:
  din: dio0 edges -1us=0 0s=1 407.4ns=0 1259.3ns=1 1666.7ns=0 2518.5ns=1 2925.9ns=0 3777.8ns=1 4185.2ns=0 5037ns=1 5444.4ns=0 6296.3ns=1 6703.7ns=0 7555.6ns=1 7963ns=0 8814.8ns=1 9222.2ns=0 10074.1ns=1 10481.5ns=0 11333.3ns=1 11740.7ns=0 12592.6ns=1 13000ns=0 13851.9ns=1 14666.7ns=0 15111.1ns=1 15925.9ns=0 16370.4ns=1 17185.2ns=0 17629.6ns=1 18444.4ns=0 18888.9ns=1 19703.7ns=0 20148.1ns=1 20555.6ns=0 21407.4ns=1 21814.8ns=0 22666.7ns=1 23074.1ns=0 23925.9ns=1 24333.3ns=0 25185.2ns=1 25592.6ns=0 26444.4ns=1 26851.9ns=0 27703.7ns=1 28111.1ns=0 28963ns=1 29370.4ns=0
cursors: [14259.3ns, 15518.5ns]
trigger: din rising at 0s
```

</details>

- 24 rising edges line up every 1259.3 ns. Only bits 12–16, the lower 5 bits of R's 0x1f = 0001 1111, have the long 815 ns high
- X1 and X2 are inside the highs of bits 12 and 13. ΔX (delta X) is one bit, 1259.3 ns, and 1/ΔX is 794 kHz

## Running on batteries

Fig. 2 is the wiring that runs the programmed Tang Nano 20K from three AA batteries (4.5 V). The LED is on the board, so no other wire is needed.
The figure draws the RGB LED while it is red, as in Fig. 1 (the real LED cycles through colours, and is dimmer than drawn because the values are held to 31).

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/breadboard/01-ws2812-onboard.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Tang Nano 20K on three AA batteries
board: full
parts:
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  U1: tang-nano-20k @ b10 rgb=red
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

- The battery + goes into column 1 (`a1`), then through the Schottky diode D<sub>1</sub> (1N5819; `c1` is the anode, the cathode on the striped side is `c5`)
  to the top + rail (from `a5`). A red wire runs down from the + rail to `5V` of the board (position 40, column 10).
  The battery − goes to the top − rail, and `GND` of the board (position 39, column 11) also goes to the − rail
- **D<sub>1</sub> stops the 5 V of USB from flowing into the batteries when the USB cable and the batteries are connected at the same time** (the same idea as on the VSYS of the Pico 2 in 11-11 of the circuits book).
  The 4.5 V of the batteries drops by about 0.3 V in D<sub>1</sub>, and about 4.2 V reaches `5V` (calculated value). With USB connected, the 5 V of USB is higher, so the board takes its power from USB
- The board is inserted from column 10, leaving columns 1–9 on the left free for the batteries and D<sub>1</sub>. The USB-C cable is needed only for programming (left of the figure)
- **Whether the board runs on power fed into the `5V` pin, and whether the board's internal supplies (3.3 V and others) come up at 4.2 V, has not been checked** (the board schematic has not been read).
  If it does not run, change to four NiMH cells (4.8 V) or power it from USB-C
- Only the board current (expected around 100 mA, not measured) flows through the breadboard, within the board's limits (200 mA per hole, 500 mA in total)

## Values to check

Calculated values and simulation values. Not checked on hardware.

| Item | Value to check | Hardware (write what you see) |
| --- | --- | --- |
| color of the LED | moves without breaks: red → yellow → green → cyan → blue → magenta → red | |
| time for one cycle | 3.000 s (186 steps × 435 484 clocks; time 10 cycles with a clock for 30 s) | |
| while S2 is pressed | the color stops. On release it continues from there | |
| press and release S1 | on release it starts from red (nothing is sent while pressed) | |
| T0H, T1H, bit period | 407 ns, 815 ns, 1259 ns | — |
| reset low | 300 µs or more (shortest in the simulation 300.53 µs) | — |

While S1 is pressed, `ws2812_tx` sends nothing. The WS2812 keeps the last color it received, so the LED is expected to stay lit in the previous color (not verified).
Starting from red after release shows that the reset worked.

## Verification by simulation

With Verilator 5.042 (lint), Icarus Verilog 12.0 (test), Yosys 0.70+16, nextpnr-himbaechel 0.11.1-179 and gowin_pack (Apicula 0.37.dev29),
`sim/01-ws2812-onboard-top.v`, `sim/01-ws2812-onboard.cst`, `sim/01-ws2812-onboard-tb.v` and `sim/12-ws2812.v` of 7-12 were run.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`, `top`) | 0 warnings | 0 | Agrees |
| T0H, T1H, period | 407.4, 814.8, 1259.3 ns | same | Agrees |
| shortest reset low | 300.53 µs | 300.53 µs | Agrees |
| corner colors (every 31) | yellow, green, cyan, blue, magenta, red | G R B = 1f1f00, 1f0000, 1f001f, 00001f, 001f1f, 001f00 | Agrees |
| difference to the neighboring color | one color by 1 | times not 1: 0 | Agrees |
| during `hold` | no change | changes: 0 | Agrees |
| sum of the three colors | 31–62 | 31–62 | Agrees |
| synthesis | LUT 128, MUX 27, ALU 42, FF 72 | same | Agrees |
| place-and-route | LUT4 174, IOB 4, 215.89 MHz | same (the frequency moves with each placement) | Agrees |
| bitstream | 4,618,824 bytes | same | Agrees |

Not checked: programming, the color and brightness of the LED, the part number, supply voltage and input-high voltage of the LED on the board, and the waveform seen on header position 27 (pin 79).
One cycle of 3.000 s is calculated from the default value of `STEP`; the simulation was run with `STEP` shortened.

## Sources

Original work. `ws2812_tx` is the original of 7-12.

- Pin 79 (WS2812), pin 4 (clock), pins 88 and 87 (buttons): Sipeed [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example),
  [`ws2812/src/ws2812.cst`](https://github.com/sipeed/TangNano-20K-example/blob/main/ws2812/src/ws2812.cst), `led/blink_leds/src/blink_leds.cst`, `hdmi/src/hdmi.cst`
- Board specifications and the header position of pin 79 (pinout): Sipeed [Tang Nano 20K page](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- WS2812B timing and the GRB order: Worldsemi [WS2812B datasheet](https://cdn-shop.adafruit.com/datasheets/WS2812B.pdf) (Adafruit's copy)
- The 20K commands (`--device`, `family=GW2A-18C`): `examples/Makefile` of [Apicula](https://github.com/YosysHQ/apicula)
