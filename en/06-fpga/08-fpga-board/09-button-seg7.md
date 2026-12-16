---
book: fpga
chapter: 8
id: 8-9
title: Connecting a push button and a 7-segment display
tier: 100
source: 自作
board: BB
device: FPGA
ja: 11786400af5165ccbb83e309ce046ea352480499
---

# 8-9 Connecting a push button and a 7-segment display

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog was run in Verilator to check the values, and synthesis, place-and-route and bitstream generation
> were run on a PC. Programming and the checks with the button, the 7-segment display and the AD3 have not been run.
> The "Values to check" are calculated values and simulation values, not measured values.

**Connect a push button (input) and a 7-segment display to the breadboard.** Each press advances the digit 0 → 1 → 2 … → F. The circuit joins the three parts below. Only the top level `top_btn_seg` is new.

| Part | Exercise | Role |
| --- | --- | --- |
| `debounce` | 6-3 | removes contact bounce, and makes `press` 1 for just one clock per press |
| `seg7_decoder` | 1-8 | turns a 4-bit number into a–g (lit by 1) |
| 4-bit counter | 2-4 | advances by 1 at each `press` |

The push button goes between the input pin and GND. Released, the pull-up inside the FPGA (`PULL_MODE=UP`) gives 1. Pressed, it gives 0. No external pull-up is needed (8-5).
The board is the Tang Nano 20K. To build it with the Tang Nano 9K, open "Building it with the Tang Nano 9K" at the end of the exercise (8-2).

## Logic diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/plantuml/09-button-seg7.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Debounce the push button, count presses in 4 bits, and turn them into a–g of the 7-segment display

rectangle "IO28\npush button (0 when pressed)" as BTN
rectangle "debounce\nN = 27 000 000 / 50\n(taken after 20 ms)" as DB #FFF8E1
rectangle "n (4 bits)\n+ 1 at each press" as CNT #FFF8E1
rectangle "seg7_decoder\n(1-8)" as DEC #E6F4EA
rectangle "7 pins\nIO77, 27, 49, 72, 71, 74, 73" as SEG
rectangle "7 × 330 Ω resistors\n→ 7-segment 5161AS" as LED

BTN --> DB : btn_n
DB --> CNT : press
CNT --> DEC : d[3:0]
DEC --> SEG : seg[6:0]
SEG --> LED
@enduml
```

</details>

## Verilog

`debounce.v` is the one from 6-3 and `seg7_decoder.v` the one from 1-8, as they are (not copied here).

```verilog
// Each press of the push button advances the 7-segment digit by one (0 to F. After F comes 0)
module top_btn_seg #(
    parameter CLK_HZ = 27_000_000
) (
    input        clk,       // The board's 27 MHz
    input        rst_n,     // Reset (reset at 0). On the 20K, top_btn_seg_20k inverts the board's S1 and passes it in
    input        btn_n,     // Push button on the breadboard (0 when pressed)
    output [6:0] seg        // {g, f, e, d, c, b, a}. Lit by 1
);
    wire press;

    /* verilator lint_off PINCONNECTEMPTY */
    debounce #(.N(CLK_HZ / 50)) db (       // 1/50 s = 20 ms
        .clk(clk), .rst(~rst_n), .btn_n(btn_n), .clean_n(), .press(press));
    /* verilator lint_on PINCONNECTEMPTY */

    reg [3:0] n;
    always @(posedge clk)
        if (!rst_n)     n <= 4'h0;
        else if (press) n <= n + 4'h1;

    seg7_decoder dec (.d(n), .seg(seg));
endmodule
```

- The board's push button S1 (pin 88) is the reset. The push button on the breadboard counts
- The 7-segment display is **common cathode**, lit by a 1 in `seg` (for common anode, `~seg`. 1-8)
- `debounce` takes a value once it has stayed the same for `N` clocks. For 20 ms, `N` = 27 000 000 / 50 = 540 000

The push button S1 on the 20K board gives 1 when pressed, so `top_btn_seg` is used as it is, and a top level that passes `~rst` to the reset matches the polarity (written as in 8-25).

```verilog
// Top level for the Tang Nano 20K. Uses top_btn_seg of 8-9 as it is, and only matches the polarity of the board button (8-25)
module top_btn_seg_20k (
    input        clk,       // pin 4. The board's 27 MHz
    input        rst,       // pin 88. Board push button S1 (1 when pressed)
    input        btn_n,     // IO28 (header position 09). Push button on the breadboard (0 when pressed)
    output [6:0] seg        // {g, f, e, d, c, b, a}. Lit by 1
);
    // For the first 8 clocks after programming, reset even if S1 is not pressed (2-18)
    reg [3:0] por;
    initial por = 4'd0;
    always @(posedge clk) if (!por[3]) por <= por + 1'b1;
    wire rst_i = rst || !por[3];

    top_btn_seg u (.clk(clk), .rst_n(~rst_i), .btn_n(btn_n), .seg(seg));
endmodule
```

The constraints file `top.cst` (a–g are `seg[0]`–`seg[6]`).

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst" 88;
IO_PORT "rst" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "btn_n" 28;
IO_PORT "btn_n" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "seg[0]" 77;
IO_PORT "seg[0]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[1]" 27;
IO_PORT "seg[1]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[2]" 49;
IO_PORT "seg[2]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[3]" 72;
IO_PORT "seg[3]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[4]" 71;
IO_PORT "seg[4]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[5]" 74;
IO_PORT "seg[5]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[6]" 73;
IO_PORT "seg[6]" IO_TYPE=LVCMOS33 DRIVE=8;
```

- All header pins of the 20K are 3.3 V (8-2). The numbers are FPGA pin numbers (8-5)
- The 5 lines from the lower row (g, f, a, b and the button) use header positions 01, 02, 05, 08 and 09, and the 3 lines from the upper row (c, d, e) use positions 23, 24 and 29 of the upper row
- IO75 (position 03) is wired on the board to the BL616 boot select (BOOT), so it is not used (8-2). IO85 (position 04) is shared with the TF card slot, so it is skipped too. Upper-row IO52, IO53 (positions 21 and 22) are the HDMI EDID lines, pulled up on the board, and positions 25–28 are 3V3, GND, the WS2812 (IO79) and the BL616 (IO86), so they are not used (8-2)
- Header positions 06 and 07 and 15–18 (IO15–IO20) are also connected to the board LEDs, so they are not used (8-25)
- The reset is read with `PULL_MODE=DOWN`. It is 0 while not pressed, so no reset is applied (8-25)

```bash
# bash on WSL2
verilator --lint-only -Wall top_btn_seg.v debounce.v seg7_decoder.v
```

The lint gives 0 warnings.

## Run it (simulation)

Set the clock to 1 kHz (`CLK_HZ` = 1000, `N` = 20) and press 3 times. Each press bounces 3 times, is held for 100 ms, and bounces on release too. The value is read 200 ms after each press.

```verilog
`timescale 1us / 100ns
// 1 kHz clock. Puts in 3 bouncing presses and checks that seg advances by one per press
module tb_btn_seg;
    reg clk = 1'b0;
    reg rst_n = 1'b0;
    reg btn_n = 1'b1;
    wire [6:0] seg;

    top_btn_seg #(.CLK_HZ(1000)) dut (.clk(clk), .rst_n(rst_n), .btn_n(btn_n), .seg(seg));

    always #500 clk = ~clk;                       // 1 kHz

    task press_with_bounce;
        begin
            btn_n = 1'b0; #700;  btn_n = 1'b1; #600;
            btn_n = 1'b0; #500;  btn_n = 1'b1; #900;
            btn_n = 1'b0;                          // held from here
            #100000;                               // 100 ms
            btn_n = 1'b1; #600; btn_n = 1'b0; #700; btn_n = 1'b1; // bounces on release too
            #100000;
            $display("%8.1f ms  n=%h  seg=%b", $realtime / 1000.0, dut.n, seg);
        end
    endtask

    integer i;
    initial begin
        #3000 rst_n = 1'b1;
        $display("%8.1f ms  n=%h  seg=%b", $realtime / 1000.0, dut.n, seg);
        for (i = 0; i < 3; i = i + 1) press_with_bounce;
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_btn_seg tb.v top_btn_seg.v debounce.v seg7_decoder.v
./obj_dir/Vtb_btn_seg
```

```text
     3.0 ms  n=0  seg=0111111
   207.0 ms  n=1  seg=0000110
   411.0 ms  n=2  seg=1011011
   615.0 ms  n=3  seg=1001111
```

Each press advanced `n` by 1, and `seg` became 0–3 of the table of 1-8 (`0111111` `0000110` `1011011` `1001111`).

### Without debouncing

`top_raw`, which drops `debounce` and counts the falling edges as they are, was run with the same presses (the two-stage input of `btn_n` is the same).

```verilog
// A circuit for comparison. Does not remove contact bounce, and counts the falling edges of btn_n as they are
module top_raw (
    input        clk,
    input        rst_n,
    input        btn_n,
    output [6:0] seg
);
    reg [2:0] sync;
    reg [3:0] n;
    wire press = sync[2] & ~sync[1];

    always @(posedge clk)
        if (!rst_n) begin
            sync <= 3'b111;
            n    <= 4'h0;
        end else begin
            sync <= {sync[1:0], btn_n};
            if (press) n <= n + 4'h1;
        end

    seg7_decoder dec (.d(n), .seg(seg));
endmodule
```

```text
     3.0 ms  n=0  seg=0111111
   207.0 ms  n=2  seg=1011011
   411.0 ms  n=4  seg=1100110
   615.0 ms  n=6  seg=1111101
```

Each press advanced it by 2. **The bounce at the start of the press is counted as a separate press.** This is often what is behind "the button is flaky" on hardware (it is not always 2: the bounce changes with how you press).

## Synthesis and place-and-route

The same three steps as 8-4 were run with the 20K settings (programming not run. yosys 0.70+16, nextpnr-himbaechel 0.11.1-63).

```bash
# bash on WSL2
yosys -p "read_verilog top_btn_seg_20k.v top_btn_seg.v debounce.v seg7_decoder.v; synth_gowin -family gw2a -top top_btn_seg_20k -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

| Where to look | yosys 0.70+16 (`-family gw2a`) |
| --- | --- |
| LUT (LUT1–4) | 65 (LUT1 20, LUT2 4, LUT3 7, LUT4 34) |
| MUX2_LUT | 30 (MUX2_LUT5 22, MUX2_LUT6 7, MUX2_LUT7 1) |
| ALU | 28 |
| FF | 39 |
| LUT4 of nextpnr (LUT + ALU) | 99 / 20,736 |
| IOB of nextpnr | 10 / 384 |
| Estimated maximum frequency (nextpnr) | 321.13 MHz (PASS at 27 MHz) |

- Of the 39 FFs, `por` (the automatic reset) has 4, `debounce` has 24 (the 20-bit count + the two input stages + `clean_n` and `clean_d`), `n` has 4, and the remaining **7 are
  the outputs of `seg7_decoder`** (7 of the 8 `DFF` cells from synthesis). yosys added FFs that were not written to the output of `seg7_decoder`. They only delay by one clock and cannot be seen (8-8)
- The 10 IOBs are 3 inputs (`clk` `rst` `btn_n`) and 7 outputs (`seg`)
- `top.fs` is 4,618,782 bytes (gowin_pack), the same size as in 8-4
- Programming (line 4) has **not been run**

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/09-button-seg7-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 7 pins drive the display via resistors, button IO28
parts:
  U1: tang-nano-20k 6,6
  SG: port 4.5,3.75
  SF: port 4.5,4
  SA: port 4.5,4.75
  SB: port 4.5,5.5
  BTN: port 4.5,5.75
  SC: port 7.5,6.5
  SD: port 7.5,7.75
  SE: port 7.5,8
  G0: ground 7.8,4.7
  SA: port 11,1.6
  R3: resistor 11,1.6 12.5,1.6 330
  SB: port 11,2.3
  R4: resistor 11,2.3 12.5,2.3 330
  SC: port 11,3
  R7: resistor 11,3 12.5,3 330
  SD: port 11,3.7
  R6: resistor 11,3.7 12.5,3.7 330
  SE: port 11,4.4
  R5: resistor 11,4.4 12.5,4.4 330
  SF: port 11,5.1
  R2: resistor 11,5.1 12.5,5.1 330
  SG: port 11,5.8
  R1: resistor 11,5.8 12.5,5.8 330
  DS1: seg7 18,6 5161AS
  G1: ground 15,8.6
  BTN: port 11,7.4
  SW1: button 11,8 11,9.4
  G2: ground 11,9.4
  AD:
    type: device
    at: 1,2.5
    label: AD3
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, DIO6, DIO7, GND]
    turn: mirror
  BTN: port 2.5,1.5
  SG: port 2.5,1.75
  SF: port 2.5,2
  SA: port 2.5,2.25
  SB: port 2.5,2.5
  SE: port 2.5,2.75
  SD: port 2.5,3
  SC: port 2.5,3.25
  G3: ground 2.5,4.2
wires:
  - U1.IO73 -- 4.5,3.75
  - U1.IO74 -- 4.5,4
  - U1.IO77 -- 4.5,4.75
  - U1.IO27 -- 4.5,5.5
  - U1.IO28 -- 4.5,5.75
  - U1.IO49 -- 7.5,6.5
  - U1.IO72 -- 7.5,7.75
  - U1.IO71 -- 7.5,8
  - U1.GND39 -| 7.8,4.7
  - 12.5,1.6 -- 16.8,1.6 -- 16.8,5.03 -| DS1.a
  - 12.5,2.3 -- 16.5,2.3 -- 16.5,5.28 -| DS1.b
  - 12.5,3 -- 16.2,3 -- 16.2,5.53 -| DS1.c
  - 12.5,3.7 -- 15.9,3.7 -- 15.9,5.78 -| DS1.d
  - 12.5,4.4 -- 15.6,4.4 -- 15.6,6.03 -| DS1.e
  - 12.5,5.1 -- 15.3,5.1 -- 15.3,6.28 -| DS1.f
  - 12.5,5.8 -- 15,5.8 -- 15,6.53 -| DS1.g
  - DS1.COM1 -| 15,8.6
  - 11,7.4 -- 11,8
  - AD.DIO0 |- 2.5,1.5
  - AD.DIO1 |- 2.5,1.75
  - AD.DIO2 |- 2.5,2
  - AD.DIO3 |- 2.5,2.25
  - AD.DIO4 |- 2.5,2.5
  - AD.DIO5 |- 2.5,2.75
  - AD.DIO6 |- 2.5,3
  - AD.DIO7 |- 2.5,3.25
  - AD.GND |- 2.5,3.5 -- 2.5,4.2
```

</details>

- **Ports with the same name (open circle and name) are connected to each other.** `SA` on U1 connects to `SA` on the left of R3
- Segments a–g run from IO77, IO27, IO49, IO72, IO71, IO74 and IO73 through R1–R7 to a–g of DS1
- `COM1` of DS1 (the common cathode) goes to GND. `COM2` is connected to `COM1` inside the part
- The push button SW1 is between IO28 (`BTN`) and GND
- The AD3 reads the button on DIO0, and g, f, a, b, e, d and c on DIO1–DIO7, on the FPGA side of the resistors
- The board GND is `GND39` (position 39). The clock (pin 4) and the reset push button S1 (pin 88) are connected on the board

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | The FPGA board. Power and programming from USB-C (after programming it can also run on batteries) |
| DS1 | 5161AS (0.56 inch, 1 digit, 7 segments, common cathode, red) | 1 | Display |
| R1–R7 | 330 Ω, E24, 1/4 W | 7 | Set the current of each segment |
| SW1 | Tactile switch (4 pins) | 1 | The counting button |
| — | Breadboard (full, 63 columns) | 1 | |
| — | Jumper wires | about 28 | 3 of them for the battery + |
| BAT | 3 AA batteries and a battery box (4.5 V) | 1 | The power supply when running away from the PC (8-3). Insert its leads into the breadboard |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | Stops the USB 5 V from flowing into the batteries (8-3) |
| AD | Analog Discovery 3 | 1 | Logic reads 8 lines |

The supply is **3.3 V** (the FPGA pins. 5 V destroys them. 0-3), not the default 5 V. Only the battery's approximately 4.2 V reaches the upper + rail, and it goes into the board's `5V` pin (8-3).

### Resistor value

Take the forward voltage V<sub>F</sub> of the red LED as **2.0 V (rough guide, not checked in the 5161AS datasheet)**.

- Current of one segment = (3.3 V − 2.0 V) ÷ 330 Ω = 3.9 mA (calculated value)
- Showing 8 puts 7 × 3.9 mA = 27 mA into COM1 (calculated value). That is more than a single board LED, so keep the GND wire thick and short
- `DRIVE=8` in the constraints file sets 8 mA per pin (8-5), and 3.9 mA is within it.
  **How many mA the whole FPGA can carry has not been checked.** Check the Gowin documents before making the resistors smaller

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/09-button-seg7-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 Display, resistors, AD3 on 1 board, battery-ready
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
  SW1: button @ e31
  R4: resistor e34 f34 330 cap=above
  R3: resistor e35 f35 330 cap=above:0,-1
  R2: resistor e36 f36 330 cap=above:0,-2
  R1: resistor e37 f37 330 cap=right
  DS1: seg7 @ b46
  R5: resistor e52 f52 330 cap=right
  R6: resistor e54 f54 330 cap=right
  R7: resistor e56 f56 330 cap=right
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO4, DIO3, DIO2, DIO1, DIO0, DIO7, DIO6, DIO5, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - a31 -- -t31 black
  - a48 -- -t48 black
  - j18 -- j33 purple [v12]
  - j17 -- j34 blue [v22]
  - j14 -- j35 blue [v32]
  - j11 -- j36 blue [v42]
  - j10 -- j37 blue [v52]
  - a27 -- a52 orange [v-63]
  - a26 -- a54 orange [v-71]
  - a21 -- a56 orange [v-79]
  - a34 -- a50 yellow [v-49]
  - a35 -- a49 yellow [v-41]
  - a36 -- a47 yellow
  - a37 -- a46 yellow
  - g52 -- g46 white
  - h54 -- h47 white
  - i56 -- i49 white
  - -t63 -- -b63 black
  - AD.DIO4 -- i34 green [v-28, h52, v-98, h-90]
  - AD.DIO3 -- i35 green [v-16, h32, v-130, h-90]
  - AD.DIO2 -- h36 green [v-20, h12, v-146, h-90]
  - AD.DIO1 -- g37 green [v-20, h-8, v-166, h-90]
  - AD.DIO0 -- g33 green
  - AD.DIO7 -- d56 green [v-46, h226, v-216]
  - AD.DIO6 -- c54 green [v-36, h206, v-246]
  - AD.DIO5 -- b52 green [v-26, h186, v-276]
  - AD.GND -- -b61 black [v-16, h196]
```

</details>

- The Tang Nano 20K is inserted at `@ b10`, as in 8-3, leaving columns 1–9 on the left for the batteries and the diode. Positions 01–20 are taken from the lower row (row j), positions 21–40 from the upper row (row a)
- The board covers up to near column 30, so the push button starts at column 31
- The resistors stand across the gap. R1–R4 have the wire from header positions 01, 02, 05 and 08 (blue) below and go from above to the upper pins of the 7-segment display (yellow). R5–R7 are the other way round (orange from upper-row positions 23, 24 and 29, and white from below to the lower pins of the display)
- Purple goes from IO28 (position 09, `j18`) to the push button (`j33`)
- R1–R4 are placed in the reverse order of the upper pins of the display (g, f, a, b), so the yellow wires nest
- The 7-segment display (DS1) also straddles the gap. Its upper pins (g, f, COM2, a, b) are taken from row a, its lower pins (e, d, COM1, c, dp) from rows g to i
- Black only for GND. The FPGA GND (position 39, `a11`), the push button and COM2 go to the upper − rail. Red only for the + from the batteries to the board's `5V`
- The battery wiring is the same as "Running on batteries" in 8-3. The battery + goes to `a1`, the − to the upper − rail (column 3), from the cathode column (`a5`) of D<sub>1</sub> (`b1`–`b5`) to the upper + rail, and from the + rail down to `5V` (`a10`). D<sub>1</sub> stops reverse current when USB and the batteries are connected at the same time. Programming needs USB-C, so the batteries are for counting away from the PC after programming. Whether it runs on power fed into the `5V` pin has not been checked
- **Do not run a wire from the + rail (about 4.2 V) to an FPGA IO, a resistor or the display** (the IO is 3.3 V. 0-3)
- The green wires of the AD3 go to the FPGA side of the resistors: DIO1–DIO4 to R1–R4 (`i34`–`g37`, lower part), DIO5–DIO7 to R5–R7 (`b52`–`d56`, upper part), and DIO0 (the button) to the lower part of column 33 of the push button (`g33`). The AD3 GND goes to the lower − rail, and the upper and lower − rails are joined at column 63. The DIO0 wire crosses the bundle of blue wires (there is no other way through)
- The display side of the resistors sits at the LED voltage (around 2 V), which does not reach H for Logic, so it is not read
- The signals change only when the button is pressed, and stay within 3 MHz

### Building it with the Tang Nano 9K

<details><summary>9K schematic, wiring diagram, pin table, constraints file and synthesis results (Fig. 5, Fig. 6)</summary>

The 9K is also inserted from column 10 (`@ b10`), leaving columns 1–9 on the left for the batteries and the diode. The board covers up to column 36, so the push button starts at column 37. Compared with Fig. 3 of the 20K, R1–R4 move 9 columns to the right, and the display and R5–R7 only 4.
On the 9K, `top_btn_seg` takes the board button (pin 4, 0 when pressed) directly as `rst_n`, so the wrapper (`top_btn_seg_20k`) is not needed.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/09-button-seg7-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 5 Tang Nano 9K. Display via resistors, button to IO25
parts:
  U1: tang-nano-9k 6,6
  SG: port 4.5,3.24
  SF: port 4.5,3.49
  SA: port 4.5,3.74
  SB: port 4.5,3.99
  BTN: port 4.5,4.24
  SC: port 7.5,7.99
  SD: port 7.5,8.24
  SE: port 7.5,8.49
  G0: ground 7.5,9.3
  SA: port 11,1.6
  R3: resistor 11,1.6 12.5,1.6 330
  SB: port 11,2.3
  R4: resistor 11,2.3 12.5,2.3 330
  SC: port 11,3
  R7: resistor 11,3 12.5,3 330
  SD: port 11,3.7
  R6: resistor 11,3.7 12.5,3.7 330
  SE: port 11,4.4
  R5: resistor 11,4.4 12.5,4.4 330
  SF: port 11,5.1
  R2: resistor 11,5.1 12.5,5.1 330
  SG: port 11,5.8
  R1: resistor 11,5.8 12.5,5.8 330
  DS1: seg7 18,6 5161AS
  G1: ground 15,8.6
  BTN: port 11,9.5
  SW1: button 11,10.5 11,12.5
  G2: ground 11,12.5
  AD:
    type: device
    at: 1,2.5
    label: AD3
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, DIO6, DIO7, GND]
    turn: mirror
  BTN: port 2.5,1.5
  SG: port 2.5,1.75
  SF: port 2.5,2
  SA: port 2.5,2.25
  SB: port 2.5,2.5
  SE: port 2.5,2.75
  SD: port 2.5,3
  SC: port 2.5,3.25
  G3: ground 2.5,4.2
wires:
  - U1.IO38 |- 4.5,3.24
  - U1.IO37 |- 4.5,3.49
  - U1.IO36 |- 4.5,3.74
  - U1.IO39 |- 4.5,3.99
  - U1.IO25 |- 4.5,4.24
  - U1.IO49 |- 7.5,7.99
  - U1.IO31 |- 7.5,8.24
  - U1.IO32 |- 7.5,8.49
  - U1.GND |- 7.5,8.74 -- 7.5,9.3
  - 12.5,1.6 -- 16.8,1.6 -- 16.8,5.03 -| DS1.a
  - 12.5,2.3 -- 16.5,2.3 -- 16.5,5.28 -| DS1.b
  - 12.5,3 -- 16.2,3 -- 16.2,5.53 -| DS1.c
  - 12.5,3.7 -- 15.9,3.7 -- 15.9,5.78 -| DS1.d
  - 12.5,4.4 -- 15.6,4.4 -- 15.6,6.03 -| DS1.e
  - 12.5,5.1 -- 15.3,5.1 -- 15.3,6.28 -| DS1.f
  - 12.5,5.8 -- 15,5.8 -- 15,6.53 -| DS1.g
  - DS1.COM1 -| 15,8.6
  - 11,9.5 -- 11,10.5
  - AD.DIO0 |- 2.5,1.5
  - AD.DIO1 |- 2.5,1.75
  - AD.DIO2 |- 2.5,2
  - AD.DIO3 |- 2.5,2.25
  - AD.DIO4 |- 2.5,2.5
  - AD.DIO5 |- 2.5,2.75
  - AD.DIO6 |- 2.5,3
  - AD.DIO7 |- 2.5,3.25
  - AD.GND |- 2.5,3.5 -- 2.5,4.2
```

</details>

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/09-button-seg7-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 6 Tang Nano 9K. Display, resistors and AD3 on one board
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
  SW1: button @ e37
  R4: resistor e43 f43 330 cap=left
  R3: resistor e44 f44 330 cap=above:0,-1
  R2: resistor e45 f45 330 cap=above:0,-2
  R1: resistor e46 f46 330 cap=right
  DS1: seg7 @ b50
  R5: resistor e56 f56 330 cap=right
  R6: resistor e58 f58 330 cap=right
  R7: resistor e60 f60 330 cap=below:-0.5,1
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO4, DIO3, DIO2, DIO1, DIO0, GND, DIO7, DIO6, DIO5]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
  - a37 -- -t37 black
  - a52 -- -t52 black
  - -t63 -- -b63 black
  - j14 -- j39 purple [v12]
  - j13 -- j43 blue [v22]
  - j12 -- j44 blue [v65]
  - j11 -- j45 blue [v73]
  - j10 -- j46 blue [v81]
  - a31 -- a56 orange [v-63]
  - a30 -- a58 orange [v-71]
  - a29 -- a60 orange [v-79]
  - a43 -- a54 yellow [v-49]
  - a44 -- a53 yellow [v-41]
  - a45 -- a51 yellow
  - a46 -- a50 yellow
  - g56 -- g50 white
  - h58 -- h51 white
  - i60 -- i53 white
  - AD.DIO4 -- i43 green [v-28, h91, v-98, h-73]
  - AD.DIO3 -- i44 green [v-20, h62, v-126, h-64]
  - AD.DIO2 -- h45 green [v-12, h33, v-154, h-55]
  - AD.DIO1 -- g46 green [v-8, h4, v-178, h-46]
  - AD.DIO0 -- g39 green [v-20, h-24, v-247, h-168, v101, h-30]
  - AD.GND -- -b60 black [v-46, h158]
  - AD.DIO7 -- d60 green [v-36, h137, v-226]
  - AD.DIO6 -- c58 green [v-26, h110, v-256]
  - AD.DIO5 -- b56 green [v-16, h83, v-286]
```

</details>

| Signal | 20K pin | 20K header (hole) | 9K pin | 9K header |
| --- | --- | --- | --- | --- |
| `seg[6]` (g) | IO73 | position 01 (`j10`) | IO38 | position 01 |
| `seg[5]` (f) | IO74 | position 02 (`j11`) | IO37 | position 02 |
| `seg[0]` (a) | IO77 | position 05 (`j14`) | IO36 | position 03 |
| `seg[1]` (b) | IO27 | position 08 (`j17`) | IO39 | position 04 |
| `btn_n` | IO28 | position 09 (`j18`) | IO25 | position 05 |
| `seg[4]` (e) | IO71 | position 23 (`a27`) | IO32 | position 27 |
| `seg[3]` (d) | IO72 | position 24 (`a26`) | IO31 | position 28 |
| `seg[2]` (c) | IO49 | position 29 (`a21`) | IO49 | position 29 |
| `clk` | 4 | on the board (8-25) | 52 | on the board |
| Reset | 88 (S1, 1 when pressed) | on the board (8-25) | 4 (**0 when pressed**) | on the board |

The constraints file `top.cst` for the 9K. The top level is `top_btn_seg`, and the reset is named `rst_n`.

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "btn_n" 25;
IO_PORT "btn_n" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "seg[0]" 36;
IO_PORT "seg[0]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[1]" 39;
IO_PORT "seg[1]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[2]" 49;
IO_PORT "seg[2]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[3]" 31;
IO_PORT "seg[3]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[4]" 32;
IO_PORT "seg[4]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[5]" 37;
IO_PORT "seg[5]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[6]" 38;
IO_PORT "seg[6]" IO_TYPE=LVCMOS33 DRIVE=8;
```

- All 9K pins used are 3.3 V (the 1.8 V IO79–IO86 (BANK3) are not used. 0-3). The HDMI pins IO68–IO77 are avoided too
- In the 9K wiring diagram (Fig. 6), positions 01–24 are taken from the lower row (row j), positions 25–48 from the upper row (row a)
- The FPGA GND (position 26, `a32`), the push button and COM2 go to the upper − rail. The upper and lower − rails are joined at column 63 on the right end
- The battery wiring is the same as Fig. 4 of 8-3. The battery + goes to `a1`, the − to the upper − rail (column 3), from the cathode column (`a5`) of D<sub>1</sub> (`c1` is the anode, `c5` the cathode) to the upper + rail, and from the + rail down to `5V` (`a27`)
- The green AD3 wires: DIO1–DIO4 go to the FPGA side of R1–R4 (`i43`–`g46`), DIO5–DIO7 to the FPGA side of R5–R7 (`b56`–`d60`), and DIO0 (the button) to the lower half of column 39 of the push button (`g39`). The AD3 GND goes to the lower − rail (column 60)
- The green AD3 wires are taken from the FPGA side of the resistors. The pin order of the box is chosen so the wires do not cross, and differs from the real one
- The commands are the same as in the 9K subsection of 8-4 (`synth_gowin -top top_btn_seg`, `GW1NR-LV9QN88PC6/I5`, `GW1N-9C`, `-b tangnano9k`)

| Where to look | yosys 0.33 | yosys 0.69 |
| --- | --- | --- |
| LUT (LUT1–4) | 39 | 45 |
| MUX2_LUT | 10 | 24 |
| ALU | 24 | 24 |
| FF | 35 | 35 |
| LUT4 of nextpnr (LUT + ALU) | 67 / 8,640 | 73 / 8,640 |
| IOB of nextpnr | 10 / 276 | 10 / 276 |
| Estimated maximum frequency (nextpnr) | 126.39 MHz (PASS at 27 MHz) | 167.73 MHz (PASS at 27 MHz) |

- nextpnr is 0.11.1-54. `top.fs` is 2,069,320 bytes. Programming has not been run
- The reset push button (pin 4) returns the digit to 0

</details>

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO0–DIO7. The DIO is 3.3 V. Share GND (0-4) |
| Bus | `SEG` in the order g (DIO1), f (DIO2), e (DIO5), d (DIO6), c (DIO7), b (DIO4), a (DIO3), shown in binary |
| Time base | 5 ms/div (50 ms window). From 5 ms before the trigger |
| Sampling | 100 kS/s. 50 times the fastest change (the button bounce, about 0.5 ms) |
| Trigger | falling edge of DIO0 (the button). Wait in Single mode |

## Expected Logic screen

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/logic/09-button-seg7.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 Press, 20 ms later 0 (0111111) turns to 1 (0000110)
device: ad3
time: 5ms/div
start: -5ms
sample: 100kHz
signals:
  BTN: dio0 edges -5ms=1 0s=0 600us=1 1.3ms=0 1.9ms=1 2.6ms=0
  g:   dio1 edges -5ms=0
  f:   dio2 edges -5ms=1 22.6ms=0
  a:   dio3 edges -5ms=1 22.6ms=0
  b:   dio4 edges -5ms=1
  e:   dio5 edges -5ms=1 22.6ms=0
  d:   dio6 edges -5ms=1 22.6ms=0
  c:   dio7 edges -5ms=1
buses:
  SEG: g f e d c b a bin
cursors: [2.6ms, 22.6ms]
trigger: BTN falling at 0s
```

</details>

- The button falls at 0 s, bounces 3 times, and is held from 2.6 ms (the bounce is an example. A real one differs at every press)
- The digit changes 20 ms of `debounce` after the button is held. The cursors are at 2.6 ms and 22.6 ms, and ΔX (delta X) is 20 ms
- a, d, e and f change (1 → 0). b and c stay 1, and g stays 0

## Values to check

Simulation values and calculated values. Not measured on hardware.

| Item | Value to check | Where it comes from |
| --- | --- | --- |
| From the button held to the digit change (ΔX) | 20 ms (rough guide) | `N` / 27 MHz = 540 000 / 27 000 000 (calculated value) |
| Advance of the digit per press | one (0 → 1 → 2 → 3) | simulation (with bounce) |
| `SEG` (g to a, binary) | 0 → 0111111, 1 → 0000110, 2 → 1011011, 3 → 1001111 | simulation. The table of 1-8 |
| Without debouncing | one press advances by 2 (changes with the bounce) | simulation of `top_raw` |
| Current of one segment | 3.9 mA (rough guide) | (3.3 − 2.0) V ÷ 330 Ω. V<sub>F</sub> is a rough guide |
| H on the FPGA side of the resistors | around 3.3 V (rough guide) | LVCMOS33 output |
| Amount used | LUT4 99, FF 39, IOB 10 (yosys 0.70+16) | nextpnr |

On hardware, press about 10 times and add the maximum and minimum number of bounces on DIO0. The reset push button S1 (pin 88) returns the digit to 0.

## Verification by simulation (including items out of scope)

The Verilog of the text, `debounce.v` and `seg7_decoder.v` were run again with Verilator 5.042, Verilator 5.053, Yosys 0.33, Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63 and gowin_pack.
The files are `sim/09-button-seg7.v` `sim/09-button-seg7-raw.v` `sim/09-button-seg7-tb.v` `sim/09-button-seg7-raw-tb.v`
(`-raw-tb.v` is `tb_btn_seg` with only the circuit name changed to `top_raw`). The 20K wrapper and constraints are `sim/09-button-seg7-20k.v` `sim/09-button-seg7-20k.cst`, the 9K constraints `sim/09-button-seg7.cst`.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, `top_btn_seg`) | 0 warnings | 0 | Agrees |
| lint (`-Wall`, with the 20K `top_btn_seg_20k` added) | (not stated) | only the file-name warning `DECLFILENAME` (another module inside `seg7_decoder.v`) | Agrees |
| Debounced circuit | n = 0, 1, 2, 3, seg = 0111111, 0000110, 1011011, 1001111 (3.0, 207.0, 411.0, 615.0 ms) | same | Agrees |
| Circuit without debouncing | n = 0, 2, 4, 6 | same | Agrees |
| Synthesis (20K, 0.70+16, `-family gw2a`) | LUT 65, MUX2_LUT 30, ALU 28, FF 39 | same (LUT1 20, LUT2 4, LUT3 7, LUT4 34, MUX2_LUT5 22, MUX2_LUT6 7, MUX2_LUT7 1, FFs DFF 8, DFFE 3, DFFR 20, DFFRE 4, DFFS 3, DFFSE 1) | Agrees |
| nextpnr (20K) | LUT4 99, IOB 10, 321.13 MHz | same (ALU 34, DFF 39, PASS at 27 MHz) | Agrees |
| Size of `top.fs` (20K) | 4,618,782 bytes | same | Agrees |
| Synthesis (9K, 0.33) | LUT 39, MUX 10, ALU 24, FF 35 | same (7 DFFs of the FFs are for `seg`) | Agrees |
| Synthesis (9K, 0.70+16) | the 0.69 column (LUT 45, MUX2_LUT 24, ALU 24, FF 35) | same | Agrees |
| nextpnr (9K, `json` of 0.33) | LUT4 67, IOB 10, 126.39 MHz | same | Agrees |
| nextpnr (9K, `json` of 0.70+16) | LUT4 73, IOB 10, 167.73 MHz | same | Agrees |
| Size of `top.fs` (9K) | 2,069,320 bytes | same | Agrees |

The 20K place and route was run again after moving `seg[0]` to pin 77, `seg[1]` to pin 27 and `btn_n` to pin 28. The estimated maximum frequency changed from 372.86 MHz to 383.14 MHz (the placement changed), and the other numbers stayed the same.
After that, `seg[3]` and `seg[4]` were moved off IO53, IO52 (positions 22 and 21, the HDMI EDID lines), and `seg[2]` to `seg[4]` were rearranged onto IO49, IO72, IO71 (positions 29, 24 and 23). The run again changed 383.14 MHz to 428.45 MHz, and the other numbers stayed the same.
On 2026-12-15 the automatic reset (`por`) was added to `top_btn_seg_20k` and the run was repeated. LUT4 grew from 71 to 99 and DFF from 35 to 39, and 428.45 MHz became 321.13 MHz.

Numbers not checked: the number of bounces of the real button.

## Sources

Original work.

- `debounce`: 6-3. `seg7_decoder`: 1-8. Pin numbers and how to write the constraints: 8-5
- Pin order of the 5161AS (notch to the left, the lower 5 pins are e, d, COM, c, dp and the upper 5 pins g, f, COM, a, b): the `seg7` table of tommie-fence
  (`docs/01-syntax.md` of breadboard-fence)
- The 20K board's reset push button S1 (pin 88) and clock (pin 4): the constraints files of Sipeed's [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) (`hdmi/src/hdmi.cst`, `led/blink_leds/src/blink_leds.cst`)
- The 9K board's reset push button (pin 4) and clock (pin 52): the constraints files of Sipeed's [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example)
