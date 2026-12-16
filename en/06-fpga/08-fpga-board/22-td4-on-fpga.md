---
book: fpga
chapter: 8
id: 8-22
title: Running the TD4 on an FPGA — TD4.v unchanged, with a divided 5 Hz as its clock
tier: 100
source: 自作 (TD4.v は Soft-FPGA-TD4 のもの。元は asfdrwe の simpleTD4、MIT ライセンス)
board: BB
device: FPGA
ja: ef1abfebd6b38ef85fd0cb8a42e2918e4b393a90
---

# 8-22 Running the TD4 on an FPGA — TD4.v unchanged, with a divided 5 Hz as its clock

> [!WARNING]
> **This exercise has not been built on hardware.** It was run in Verilator to check the values, and synthesis, place-and-route and bitstream generation
> were run on a PC. Programming and the checks with the DIP switch, the LEDs and the AD3 have not been run.
> The "Values to check" are simulation values and calculated values, not measured values.

8-6 put the gates of 1-1 on the Tang Nano 20K without changing the Verilog. This exercise puts the 4-bit CPU TD4 of 5-8 on it
**without changing a single line of `TD4.v`**. The top level and the constraints file take over the role of the Pico 2 main loop (clock, reset, pins), as in the table of 8-6.
To build with the Tang Nano 9K, open "Building it with the Tang Nano 9K" at the end of the exercise (8-2).

## Schematic and wiring diagram

The circuit and the parts are the same as in 8-6 (the schematic is Fig. 1 of 8-6). The constraints file is `sim/22-td4-on-fpga-20k.cst`. The wiring diagram, the wiring of 8-6 with batteries added, is drawn here (Fig. 1).
The 4 lines of the DIP switch are `in_port` of the TD4, DIO3–DIO0 of the AD3 read `out`, and DIO4 reads `td4_clk` (header position 09, IO28).

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/22-td4-on-fpga-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 1 AD3 on header 01, 02, 05, 08, 09, DIP on 10-13
board: full
parts:
  U1: tang-nano-20k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  D1: schottky b1 b5 1N5819 cap=above
  SW1: dip-switch4 @ e33 r180
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO3, DIO2, DIO1, DIO0, DIO4, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - -t38 -- -b38 black
  - a33 -- -t33 black
  - a34 -- -t34 black
  - a35 -- -t35 black
  - a36 -- -t36 black
  - j19 -- j36 yellow [v24]
  - j20 -- j35 orange [v17]
  - j21 -- j34 yellow [v10]
  - j22 -- j33 orange [v3]
  - AD.DIO3 -- j10 green
  - AD.DIO2 -- j11 green
  - AD.DIO1 -- j14 green
  - AD.DIO0 -- j17 green
  - AD.DIO4 -- j18 purple
  - AD.GND -- -b25 black
```

</details>

- The 20K is inserted from column 10 (Fig. 2 of 8-3). The 5 lines to the AD3 are on header positions 01, 02, 05, 08 and 09, as in 8-6, and the DIP switch is further on, on IO25, IO26, IO29, IO30 (positions 10–13), in columns 33–36
- IO75 (position 03) of the 20K is wired on the board to the BL616 boot select (BOOT), so it is not used (8-2). IO85 (position 04) is shared with the TF card slot, so it is skipped too
- Header positions 06 and 07 of the 20K (IO15, IO16) are also connected to the board LEDs, so they are not used for signals going outside (8-25)
- The battery wiring is the same as in 8-3 (D<sub>1</sub> stops reverse current when USB and the batteries are connected at the same time. Whether it runs on power fed into `5V` is not verified). It sits in columns 1–9 on the left.
  Red is only for the + from the batteries to the board's `5V` (column 10). Do not run a wire from the upper + rail to an IO pin
- The 5 Hz TD4 also runs on batteries away from the PC. Only programming uses the USB-C cable

Neither `top_td4` nor `TD4.v` changes. They are wrapped in `sim/22-td4-on-fpga-20k.v` (`top20k`), which inverts the 20K button (1 when pressed) (8-25).
The pin lines of the 20K constraints file `sim/22-td4-on-fpga-20k.cst` (the `IO_PORT` lines for pull-ups and so on are left out):

```text
IO_LOC "clk" 4;
IO_LOC "btn" 88;
IO_PORT "btn" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "sw_n[3]" 25;
IO_LOC "sw_n[2]" 26;
IO_LOC "sw_n[1]" 29;
IO_LOC "sw_n[0]" 30;
IO_LOC "led_n[0]" 15;
IO_LOC "led_n[1]" 16;
IO_LOC "led_n[2]" 17;
IO_LOC "led_n[3]" 18;
IO_LOC "out[3]" 73;
IO_LOC "out[2]" 74;
IO_LOC "out[1]" 77;
IO_LOC "out[0]" 27;
IO_LOC "td4_clk" 28;
```

### Building it with the Tang Nano 9K

<details><summary>Wiring diagram, pin table, constraints file and synthesis results for the 9K (Fig. 4)</summary>

On the 9K (8-2), the schematic is Fig. 3 of 8-6 and the constraints file is `td4.cst` (`sim/06-same-verilog-on-fpga-td4.cst`). The 9K uses `top_td4` as the top level directly (its button gives 0 when pressed, so no wrapper is needed).

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/22-td4-on-fpga-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 4 With the Tang Nano 9K, batteries and D1 in columns 1-5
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
  SW1: dip-switch4 @ e37 r180
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO3, DIO2, DIO1, DIO0, DIO4, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
  - -t42 -- -b42 black
  - a37 -- -t37 black
  - a38 -- -t38 black
  - a39 -- -t39 black
  - a40 -- -t40 black
  - j26 -- j40 yellow [v24]
  - j27 -- j39 orange [v17]
  - j28 -- j38 yellow [v10]
  - j29 -- j37 orange [v3]
  - AD.DIO3 -- j10 green
  - AD.DIO2 -- j11 green
  - AD.DIO1 -- j12 green
  - AD.DIO0 -- j13 green
  - AD.DIO4 -- j14 purple
  - AD.GND -- -b19 black
```

</details>

- The placement and wire colors are the same as Fig. 4 of 8-6. The DIP switch is in columns 37–40, with yellow and orange wires from FPGA IO51, IO53, IO54, IO55 (positions 17–20)
- The batteries and D<sub>1</sub> sit in columns 1–5 on the left. Red is only for the + from the batteries to the board's `5V` (column 27)

| Signal | 20K | 9K |
| --- | --- | --- |
| Clock `clk` (27 MHz) | pin 4 | pin 52 |
| Button (S1) | pin 88 (`btn`, 1 when pressed. Inverted by the wrapper and passed to `rst_n`) | pin 4 (`rst_n`, 0 when pressed) |
| `out[3]`–`out[0]` (DIO3–DIO0 of the AD3) | IO73, IO74, IO77, IO27 (header positions 01, 02, 05, 08) | IO38, IO37, IO36, IO39 (header positions 01–04) |
| `td4_clk` (DIO4 of the AD3) | IO28 (header position 09) | IO25 (header position 05) |
| `sw_n[3]`–`sw_n[0]` (DIP switch) | IO25, IO26, IO29, IO30 (header positions 10–13) | IO51, IO53, IO54, IO55 (header positions 17–20) |
| `led_n[0]`–`led_n[3]` (board LEDs) | pins 15, 16, 17, 18 | pins 10, 11, 13, 14 |

- **IO25 of the 9K is header position 05, a different pin from IO25 of the 20K (header position 10).** The same number is in a different place, so insert by the "header pin" in the table
- The board clock (pin 52), push button (pin 4) and LEDs (pins 10, 11, 13, 14) follow `led/src/9K_LED_project.cst` of Sipeed's TangNano-9K-example

Synthesis and place-and-route on the 9K were run with the 9K commands of 8-4 (yosys 0.33, nextpnr 0.11.1-54, gowin_pack. Programming not run).

```bash
# bash on WSL2
yosys -p "read_verilog top_td4.v blink.v TD4.v; synth_gowin -top top_td4 -json top_td4.json; stat"
nextpnr-himbaechel --json top_td4.json --write pnr_td4.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=td4.cst --freq 27
gowin_pack -d GW1N-9C -o top_td4.fs pnr_td4.json
openFPGALoader -b tangnano9k top_td4.fs
```

| Circuit | Synthesis result (yosys 0.33) | Estimated maximum frequency (nextpnr) |
| --- | --- | --- |
| `top_td4` (9K) | LUT 50 (LUT1 25, LUT2 8, LUT3 8, LUT4 9), FF 35 (DFFC 4, DFFCE 8, DFFR 22, DFFRE 1), ALU 30 | 156.94 MHz for the 27 MHz clock, 249.88 MHz for the TD4 clock |

Synthesized with yosys 0.70+16, the 9K also gives LUT 28 (LUT1 8, LUT2 1, LUT3 5, LUT4 14), ALU 29, FF 35, and LUT4 62 as nextpnr counts.
The estimated maximum frequencies are 207.34 MHz for `div.clk` and 182.25 MHz for `cpu.clock` (the clock names change with the version too).

</details>

## Logic diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/plantuml/22-td4-on-fpga.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 2 top_td4 holds TD4.v unchanged and only matches the clock and the polarity of inputs and outputs

rectangle "Pin 4\n27 MHz" as CLK
rectangle "Push button on pin 88\n(1 when pressed; top20k inverts it,\nso rst_n is 0 when pressed)" as BTN
rectangle "DIP switch\nsw_n[3:0] (0 when ON)" as SW
rectangle "blink\nBLINK_HZ = 5" as DIV #FFF8E1
rectangle "NOT × 4" as INV #E6F4EA
rectangle "TD4\n(TD4.v of Soft-FPGA-TD4)" as CPU #FFF8E1
rectangle "NOT × 4" as INV2 #E6F4EA
rectangle "Board LEDs\nled_n[3:0] (lit by 0)" as LED
rectangle "Header out[3:0]\n→ DIO3–DIO0 of the AD3" as OUT
rectangle "Header td4_clk\n→ DIO4 of the AD3" as TCK

CLK --> DIV : clk
BTN --> DIV : rst (inverted)
BTN --> CPU : reset_n
SW --> INV
INV --> CPU : in_port
DIV --> CPU : clock (5 Hz)
DIV --> TCK
CPU --> INV2 : out_port
INV2 --> LED
CPU --> OUT : out_port
@enduml
```

</details>

## Verilog

`TD4.v` is `verilator-TD4/TD4.v` of Soft-FPGA-TD4, and `blink.v` is the one from 2-7, both used as they are (not copied here).

### top_td4.v — TD4

```verilog
// Top level that puts the TD4 on the Tang Nano (same for the 9K and the 20K; the 20K wraps it in top20k). TD4.v stays as in Soft-FPGA-TD4, unchanged
module top_td4 #(
    parameter CLK_HZ = 27_000_000
) (
    input        clk,       // the board's 27 MHz (pin 4 on the 20K, pin 52 on the 9K)
    input        rst_n,     // push button. 0 resets (20K: pin 88 inverted by top20k; 9K: pin 4)
    input  [3:0] sw_n,      // DIP switch. 0 when ON (pulled up inside the FPGA)
    output [3:0] led_n,     // board LEDs. Lit by 0
    output [3:0] out,       // out_port also goes to the header. Read by the AD3
    output       td4_clk    // the TD4 clock. Read by the AD3
);
    wire       slow;
    wire [3:0] out_port;

    // run the blink of 2-7 at 5 Hz as the TD4 clock (a 200 ms period, the same as the Pico 2 inverting every 100 ms)
    blink #(.CLK_HZ(CLK_HZ), .BLINK_HZ(5)) div (.clk(clk), .rst(~rst_n), .led(slow));

    /* verilator lint_off PINCONNECTEMPTY */    // pc_out, op and alu_data do not go to pins
    TD4 cpu (.clock(slow), .reset_n(rst_n), .in_port(~sw_n), .out_port(out_port),
             .pc_out(), .op(), .alu_data());
    /* verilator lint_on PINCONNECTEMPTY */

    assign led_n   = ~out_port;
    assign out     = out_port;
    assign td4_clk = slow;
endmodule
```

**The divided signal (`slow`) is used directly as the TD4 clock.** This is the style that 2-17 says "do not do".
`TD4.v` has no clock enable input, so to put it on unchanged there is no other way.
At 5 Hz there is no worry about timing, but in a fast circuit rewrite it with a clock enable (2-5).

### top20k — the 20K wrapper

```verilog
// Wrapper that puts the top_td4 of 8-22 on the Tang Nano 20K. The 20K button gives 1 when pressed, so it is inverted into rst_n (8-25).
// Neither top_td4 (sim/06-same-verilog-on-fpga-td4.v) nor TD4.v changes
module top20k (
    input        clk,       // pin 4. The board's 27 MHz
    input        btn,       // pin 88. Board push button S1 (1 when pressed)
    input  [3:0] sw_n,      // DIP switch. IO25, IO26, IO29, IO30 (positions 10-13). 0 when ON
    output [3:0] led_n,     // board LEDs (pins 15-18). Lit by 0
    output [3:0] out,       // IO73, IO74, IO77, IO27 (positions 01, 02, 05, 08). DIO3-DIO0 of the AD3
    output       td4_clk    // IO28 (position 09). DIO4 of the AD3
);
    // For the first 8 clocks after programming, reset even if S1 is not pressed (2-18)
    reg [3:0] por;
    initial por = 4'd0;
    always @(posedge clk) if (!por[3]) por <= por + 1'b1;
    wire rst_i = btn || !por[3];

    top_td4 u (.clk(clk), .rst_n(~rst_i), .sw_n(sw_n), .led_n(led_n), .out(out), .td4_clk(td4_clk));
endmodule
```

### lint

```bash
# bash on WSL2
verilator --lint-only -Wall --no-timing top_td4.v blink.v TD4.v
verilator --lint-only --no-timing TD4.v
```

- Linting only `TD4.v` without `-Wall` gives 0 warnings (with `--no-timing`, as in Soft-FPGA-TD4)
- With `-Wall`, there are 9 in `TD4.v` (5 `ASSIGNDLY` for ignoring the `#1` delays, 2 `PROCASSINIT` for assigning to variables with initial values,
  2 `SYNCASYNCNET` for mixing with the asynchronous reset) and 1 `SYNCASYNCNET` on `slow` in `top_td4.v`, 10 in total.
  The ones in `TD4.v` are not fixed (putting it on unchanged is the point of the exercise). The one on `slow` refers to "using a divided signal as a clock" above

## Run it (simulation)

Set `CLK_HZ` to 10 so the TD4 clock inverts every other clock, and look at the sequence of `out`.

```verilog
// with CLK_HZ = 10, the TD4 clock (the 5 Hz divider) inverts every other clock, and the sequence of out is shown
module tb_td4;
    reg clk = 0;
    reg rst_n = 0;
    wire [3:0] led_n;
    wire [3:0] out;
    wire       td4_clk;
    integer n = 0;

    top_td4 #(.CLK_HZ(10)) u (.clk(clk), .rst_n(rst_n), .sw_n(4'b1111),
                              .led_n(led_n), .out(out), .td4_clk(td4_clk));

    always #1 clk = ~clk;

    always @(posedge td4_clk) if (rst_n) begin
        #2 $display("after TD4 clock %2d: pc=%h out=%b", n, u.cpu.pc, out);
        n = n + 1;
        if (n == 12) $finish;
    end

    initial #5 rst_n = 1;
endmodule
```

```bash
# bash on WSL2
verilator --binary --timing -Wno-fatal --top-module tb_td4 tb_td4.v top_td4.v blink.v TD4.v
./obj_dir/Vtb_td4 | grep after
```

```text
after TD4 clock  0: pc=1 out=0011
after TD4 clock  1: pc=2 out=0110
after TD4 clock  2: pc=3 out=1100
after TD4 clock  3: pc=4 out=1000
after TD4 clock  4: pc=5 out=1000
after TD4 clock  5: pc=6 out=1100
after TD4 clock  6: pc=7 out=0110
after TD4 clock  7: pc=8 out=0011
after TD4 clock  8: pc=9 out=0001
after TD4 clock  9: pc=0 out=0001
after TD4 clock 10: pc=1 out=0011
after TD4 clock 11: pc=2 out=0110
```

- The ROM of `TD4.v` holds an LED pattern of 9 `OUT` instructions followed by `JMP 0000` back to the start. One round takes 10 clocks
- This ROM does not read the input port, so moving the DIP switch does not change the pattern. The DIP switch matters when the ROM is replaced with a program that uses `IN` (10-1)
- `TD4.v` has a `$monitor`, so the simulation also prints a line every clock (removed with `grep` above). yosys ignores it in synthesis

## Synthesis and place-and-route

The three steps were run with the 20K commands of 8-25 (yosys 0.70+16, nextpnr-himbaechel 0.11.1-63, gowin_pack. Programming not run).

```bash
# bash on WSL2
yosys -p "read_verilog top20k.v top_td4.v blink.v TD4.v; synth_gowin -family gw2a -top top20k -json top20k.json; stat"
nextpnr-himbaechel --json top20k.json --write pnr_td4.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=22-td4-on-fpga-20k.cst --freq 27
gowin_pack -d GW2A-18C -o top20k.fs pnr_td4.json
openFPGALoader -b tangnano20k top20k.fs
```

| Circuit | Synthesis result (yosys 0.70+16) | Estimated maximum frequency (nextpnr) |
| --- | --- | --- |
| `top20k` | LUT 32 (LUT1 9, LUT2 7, LUT3 7, LUT4 9), FF 39 (DFFC 4, DFFCE 8, DFFR 22, DFFRE 1, DFF 1, DFFE 3), ALU 33. As nextpnr counts: LUT4 72, ALU 40, DFF 39, IOB 15 | 334.90 MHz for the 27 MHz clock, 390.02 MHz for the TD4 clock |

- Of the FFs of `top20k`, the 23 DFFR and DFFRE are `blink` (the 22-bit counter and `slow`), the 12 DFFC and DFFCE are the TD4, and the remaining 4 (DFF and DFFE) are `por`, the automatic reset
- The TD4 registers are A, B, OUT and PC at 4 bits each plus 1 carry bit, 17 bits, but synthesis gave 12.
  The ROM contents are fixed, and yosys appears to have removed registers that affect nothing. How they disappeared is read from the report in 8-23
- The TD4 clock is used at 5 Hz, over 80 million times slower than the estimated maximum frequency. There is no worry about timing
- The OS's yosys 0.33 has no `-family` option for `synth_gowin` and cannot synthesize for the 20K (8-25)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO0–DIO4. The DIO is 3.3 V. Share GND (0-4) |
| Bus | `OUT` from DIO3 (high) to DIO0 (low), shown in binary |
| Time base | 250 ms/div (2.5 s window). One round of 10 clocks (2 s) fits |
| Sampling | 1 kS/s. Much faster than the fastest change to watch (the switching every 100 ms of the 5 Hz clock) |
| Trigger | rising edge of DIO4 (`td4_clk`). Aligned with the clock that jumps back to the start with `JMP` (t = 0 in the figure below) |

## Expected Logic screen

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/logic/22-td4-on-fpga.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 TD4 out steps on 5 Hz edges, 10 clocks (2 s) a round
device: ad3
time: 250ms/div
start: -150ms
sample: 1kHz
signals:
  td4_clk: dio4 clock 5Hz
  out3: dio3 pattern 0000111100000 bit 200ms from -200ms
  out2: dio2 pattern 0001100110000 bit 200ms from -200ms
  out1: dio1 pattern 0011000011001 bit 200ms from -200ms
  out0: dio0 pattern 1110000001111 bit 200ms from -200ms
buses:
  OUT: out3..out0 bin
cursors: [150ms, 2150ms]
trigger: td4_clk rising at 0s
```

</details>

- The rising edge at t = 0 is the clock that executes `JMP 0000`. `OUT` stays at 0001, and from the next rising edge (200 ms) it goes 0011 → 0110 → 1100 → 1000
- The cursors are in the middle of L of the clock (150 ms after the rising edge), 10 clocks apart. ΔX (delta X) is the 2 s of one round
- The sequence of values is the same as the Verilator table above (`after TD4 clock 0` onward)

## Values to check

Simulation values and calculated values. Not measured on hardware.

| Item | Value to check | Where it comes from |
| --- | --- | --- |
| Period of `td4_clk` | 200 ms (5 Hz) (calculated value) | `HALF` of `blink` = 27 000 000 / 10 = 2 700 000 clocks |
| Sequence of `OUT` | 0011 → 0110 → 1100 → 1000 → 1000 → 1100 → 0110 → 0011 → 0001 → 0001 | simulation of the TD4 |
| Time of one round (ΔX) | 2.000 s (10 clocks) (calculated value) | same |
| Lines of Verilog changed from the Pico 2 | 0 lines (`TD4.v`) | what was written |

When built on hardware, compare the Logic figures side by side to see whether the sequence of `OUT` is the same as that of 5-8 on the Pico 2.
The sequence should be the same, and only the time step should differ (`sleep_ms` in the main loop on the Pico 2, the 27 MHz crystal on the FPGA).

## Verification by simulation (including items out of scope)

The `top_td4.v` and `tb_td4.v` of the text and the 20K wrapper `sim/22-td4-on-fpga-20k.v` with `sim/22-td4-on-fpga-20k.cst` were run again with Verilator 5.042, Yosys 0.33, Yosys 0.70+16 and nextpnr-himbaechel 0.11.1-63.
`blink.v` is from 2-7, and `TD4.v` is `verilator-TD4/TD4.v` of Soft-FPGA-TD4 (commit b74bed1).
`top_td4.v` and `tb_td4.v` are in `sim/06-same-verilog-on-fpga-td4.v` `sim/06-same-verilog-on-fpga-td4-tb.v`, the same as 8-6.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`TD4.v`, `--no-timing`, without `-Wall`) | 0 warnings | 0 | Agrees |
| lint (`top_td4.v blink.v TD4.v`, `-Wall`) | 10 (ASSIGNDLY 5, PROCASSINIT 2, SYNCASYNCNET 3) | the same 10. 1 is on `slow` in `top_td4.v` | Agrees |
| Sequence of `out` of the TD4 (12 clocks) | 0011 0110 1100 1000 1000 1100 0110 0011 0001 0001 0011 0110 | same. pc is 1–9, 0, 1, 2 | Agrees |
| The 4 patterns of Fig. 3 | 13 each for `out3`–`out0` | same when read again from the sequence above | Agrees |
| Synthesis of `top20k` (0.70+16) | LUT 32 (9, 7, 7, 9), FF 39 (DFFC 4, DFFCE 8, DFFR 22, DFFRE 1, DFF 1, DFFE 3), ALU 33 | same | Agrees |
| nextpnr `top20k` | LUT4 72, ALU 40, DFF 39, IOB 15, 334.90 MHz, 390.02 MHz | same (`u.clk`, `u.cpu.clock`). 4,618,782 bytes with `gowin_pack -d GW2A-18C` | Agrees |
| 9K synthesis of `top_td4` (0.33) | LUT 50 (25, 8, 8, 9), FF 35 (DFFC 4, DFFCE 8, DFFR 22, DFFRE 1), ALU 30 | same | Agrees |
| 9K nextpnr `top_td4` (`json` of 0.33) | 156.94 MHz for the 27 MHz clock, 249.88 MHz for the TD4 clock | same (`div.clk` 156.94, `slow` 249.88. Usage LUT4 86, ALU 36, DFF 35, IOB 15) | Agrees |
| 9K nextpnr `top_td4` (`json` of 0.70+16) | LUT 28 (8, 1, 5, 14), ALU 29, FF 35, LUT4 62, 207.34 MHz, 182.25 MHz | same (`div.clk`, `cpu.clock`) | Agrees |

The 20K place and route was run again after moving the pins off IO75 (position 03) and 4 (IO85) (the same layout as 8-6). The estimated maximum frequencies changed from 385.06 MHz and 406.67 MHz to 353.86 MHz and 338.29 MHz (the placement changed); the resources used and the bitstream size stayed the same.
On 2026-12-15 the automatic reset (`por`) was added to `top20k` and `initial` to `blink`, and the run was repeated. On the 20K, LUT4 grew from 62 to 72 and DFF from 35 to 39. The resources used on the 9K did not change.

Numbers not checked: the measurements with the DIP switch, the LEDs and the AD3 on hardware (20K and 9K).

## Sources

Original work.

- The TD4 Verilog and how to run it on the Pico 2: `verilator-TD4/TD4.v` and `main.cpp` of [tommie-jp/Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4).
  TD4.v is originally from [asfdrwe/simpleTD4](https://github.com/asfdrwe/simpleTD4) (MIT license). The README of simpleTD4
  gives steps for running it on the first Sipeed Tang Nano (the model before the Tang Nano 9K)
- The 20K board's clock (pin 4), push button (pin 88) and LEDs (pins 15–18): 8-25 (Sipeed's [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example))
- The 9K board's clock (pin 52), push button (pin 4) and LEDs (pins 10, 11, 13, 14): `led/src/9K_LED_project.cst` of Sipeed's [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example)
