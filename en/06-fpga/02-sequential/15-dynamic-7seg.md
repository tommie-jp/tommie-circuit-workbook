---
book: fpga
chapter: 2
id: 2-15
title: Multiplexed driving of a 7-segment display
tier: 200
source: 自作
board: BB
device: PICO
ja: a3cc679216ea45c2ca261fd5e0fa1db1636c4e32
---

# 2-15 Multiplexed driving of a 7-segment display

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passes Verilator lint and a self-checking test that runs 10,000 seconds (10 000 000 clocks) of PC simulation.
> The Pico 2 program was confirmed to build up to the `.uf2`, but it has not been written to a board and run. The 7-segment display lighting, the AD3 measurements and how the ghosting looks have not been checked.
> The "Values to check" are design values, simulation values and calculated values, not measured values.

Lighting four digits separately needs 8 lines × 4 digits = 32 lines. The 4-digit 7-segment display OSL40562-LR connects the segments (a–g, dp) of the four digits inside,
and only 12 pins come out: 8 segments and one common cathode per digit (DIG1–DIG4).
So **only one digit is lit at a time, and the lit digit is switched quickly in turn** (multiplexed driving). The eye averages fast blinking, so all four digits appear lit at once.

With the Soft-FPGA on the Pico 2, the decimal counter of 2-9 is extended to four digits and shows 0000–9999. The clock is **fixed at 1 kHz** by the timer of 5-7,
and **the lit digit moves by one on every clock**. Each digit is lit for 1 ms once every 4 ms (250 Hz, duty cycle 1/4).
The clock of 12-4 ([06-fpga/12-projects/04-clock.md](../12-projects/04-clock.md)) uses the same method and the same circuit. Ghosting and its cure are in 2-20.

| Decision | Content | Reason |
| --- | --- | --- |
| Clock | 1 kHz (repeating timer of 5-7, half period 500 µs) | If the Soft-FPGA clock is not fixed, it changes with the size of the circuit (5-6). Both the second and the digit switching are set by clock counts |
| Digit switching | Move one digit every clock (1 ms). DIG1 → DIG2 → DIG3 → DIG4 → DIG1 | Each digit runs at 250 Hz. Flicker becomes visible below a few tens of hertz |
| Number shown | Count 0000–9999, one step per second. After 9999 comes 0000 | Chain four `bcd_digit` of 2-9. Every digit shows a different numeral |
| 7-segment display | OSL40562-LR (0.56 inch, 4 digits, common cathode, red) | Same as 12-4 |
| Digit common (cathode) | Pulled to GND by an NPN transistor 2SC1815. Base resistor 1 kΩ | Up to eight segments' worth of current gathers in one digit, so one Pico 2 pin does not sink it (same as 12-4) |
| Segment resistors | 220 Ω | 4–6 mA per segment at 3.3 V (estimate). Same as 12-4 |
| Writing the pins | Write all 12 with one `gpio_put_masked` | Segments and digits change at the same instant (a skew causes ghosting, 2-20) |
| Power supply | From the Pico 2 USB | The 7-segment display is lit by the 3.3 V of the Pico 2 GPIO. The only power rail used is GND |

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/circuit/15-dynamic-7seg.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 12 Pico 2 pins light a 4-digit 7-seg via R and NPN
parts:
  U1: pico2 5,6
  SA: port 3.5,6.5
  SF: port 3.5,7
  SB: port 3.5,7.25
  DRV3: port 3.5,7.5
  DRV4: port 3.5,7.75
  DRV2: port 3.5,8.25
  DRV1: port 3.5,8.5
  SG: port 6.5,7
  SC: port 6.5,7.25
  SDP: port 6.5,7.5
  SD: port 6.5,7.75
  SE: port 6.5,8.25
  G0: ground 7,9
  DS1: seg7x4 16,6 OSL40562-LR
  SA: port 11,1.6
  R1: resistor 11,1.6 12.5,1.6 220
  SB: port 11,2.3
  R2: resistor 11,2.3 12.5,2.3 220
  SC: port 11,3
  R3: resistor 11,3 12.5,3 220
  SD: port 11,3.7
  R4: resistor 11,3.7 12.5,3.7 220
  SE: port 11,4.4
  R5: resistor 11,4.4 12.5,4.4 220
  SF: port 11,5.1
  R6: resistor 11,5.1 12.5,5.1 220
  SG: port 11,5.8
  R7: resistor 11,5.8 12.5,5.8 220
  SDP: port 11,6.5
  R8: resistor 11,6.5 12.5,6.5 220
  DIG1: port 14.5,6.63
  DIG2: port 14.5,6.88
  DIG3: port 14.5,7.13
  DIG4: port 14.5,7.38
  DRV1: port 7.1,10.5
  R9: resistor 7.1,10.5 8.6,10.5 1k
  Q1: npn 9.5,10.5 2SC1815
  DIG1: port 9.5,9.5
  G1: ground 9.5,11.5
  DRV2: port 10.6,10.5
  R10: resistor 10.6,10.5 12.1,10.5 1k
  Q2: npn 13,10.5 2SC1815
  DIG2: port 13,9.5
  G2: ground 13,11.5
  DRV3: port 14.1,10.5
  R11: resistor 14.1,10.5 15.6,10.5 1k
  Q3: npn 16.5,10.5 2SC1815
  DIG3: port 16.5,9.5
  G3: ground 16.5,11.5
  DRV4: port 17.6,10.5
  R12: resistor 17.6,10.5 19.1,10.5 1k
  Q4: npn 20,10.5 2SC1815
  DIG4: port 20,9.5
  G4: ground 20,11.5
  AD:
    type: device
    at: 1,2
    label: AD3
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, GND]
    turn: mirror
  DRV1: port 2.5,1.25
  DRV2: port 2.5,1.5
  DRV3: port 2.5,1.75
  DRV4: port 2.5,2
  SA: port 2.5,2.25
  SF: port 2.5,2.5
  G5: ground 2.5,3.1
wires:
  - U1.GP9 -- 3.5,6.5
  - U1.GP10 -- 3.5,7
  - U1.GP11 -- 3.5,7.25
  - U1.GP12 -- 3.5,7.5
  - U1.GP13 -- 3.5,7.75
  - U1.GP14 -- 3.5,8.25
  - U1.GP15 -- 3.5,8.5
  - U1.GP21 -- 6.5,7
  - U1.GP20 -- 6.5,7.25
  - U1.GP19 -- 6.5,7.5
  - U1.GP18 -- 6.5,7.75
  - U1.GP17 -- 6.5,8.25
  - U1.GND23 -- 7,8 -- 7,9
  - 12.5,1.6 -- 14.8,1.6 -- 14.8,4.63 -| DS1.a
  - 12.5,2.3 -- 14.6,2.3 -- 14.6,4.88 -| DS1.b
  - 12.5,3 -- 14.4,3 -- 14.4,5.13 -| DS1.c
  - 12.5,3.7 -- 14.2,3.7 -- 14.2,5.38 -| DS1.d
  - 12.5,4.4 -- 14,4.4 -- 14,5.63 -| DS1.e
  - 12.5,5.1 -- 13.8,5.1 -- 13.8,5.88 -| DS1.f
  - 12.5,5.8 -- 13.6,5.8 -- 13.6,6.13 -| DS1.g
  - 12.5,6.5 -- 13.4,6.5 -- 13.4,6.38 -| DS1.dp
  - 14.5,6.63 -| DS1.DIG1
  - 14.5,6.88 -| DS1.DIG2
  - 14.5,7.13 -| DS1.DIG3
  - 14.5,7.38 -| DS1.DIG4
  - 8.6,10.5 -- Q1.B
  - 9.5,9.5 -- Q1.C
  - Q1.E -- 9.5,11.5
  - 12.1,10.5 -- Q2.B
  - 13,9.5 -- Q2.C
  - Q2.E -- 13,11.5
  - 15.6,10.5 -- Q3.B
  - 16.5,9.5 -- Q3.C
  - Q3.E -- 16.5,11.5
  - 19.1,10.5 -- Q4.B
  - 20,9.5 -- Q4.C
  - Q4.E -- 20,11.5
  - AD.DIO0 |- 2.5,1.25
  - AD.DIO1 |- 2.5,1.5
  - AD.DIO2 |- 2.5,1.75
  - AD.DIO3 |- 2.5,2
  - AD.DIO4 |- 2.5,2.25
  - AD.DIO5 |- 2.5,2.5
  - AD.GND |- 2.5,2.75 -- 2.5,3.1
```

</details>

- The segments (a–g, dp) are anodes shared by the four digits. Only the DIGk of the digit to light is pulled to GND by its transistor
- `DRV1`–`DRV4` are `dig[3]`–`dig[0]` of the Verilog. The cathode of a digit set to 1 goes to GND
- **Terminals with the same name (an open circle and a name) are connected.** `SA` at pin 12 (GP9) of U1 connects to `SA` at the left of R1
- The pins were assigned in the order that keeps breadboard wires from crossing, so the GP numbers do not follow the order a–g ("Pico 2 pins" below)
- The AD3 reads `DRV1`–`DRV4` on DIO0–DIO3 and segments a and f on DIO4 and DIO5
- The dot (dp) line is also connected, but this exercise does not light it (12-4 uses it for the seconds dot)

## Parts

| Part | Value, part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | 1 | Runs the Soft-FPGA. Powered from USB |
| DS1 | OSL40562-LR (0.56 inch 4-digit 7-segment, common cathode, red) | 1 | Display |
| R1–R8 | 220 Ω (E24), 1/4 W | 8 | Set the current of segments a–g and dp |
| Q1–Q4 | 2SC1815 (NPN) | 4 | Pull the cathodes of DIG1–DIG4 to GND |
| R9–R12 | 1 kΩ (E24), 1/4 W | 4 | Set the base current of the transistors |
| — | Breadboard (full, 63 columns) | 1 | |
| — | Jumper wires | about 40 | |
| AD | Analog Discovery 3 | 1 | Measures with Logic |

The supply is **3.3 V**, not the default 5 V (the Pico 2 GPIO. 5 V destroys it. 0-3).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/breadboard/15-dynamic-7seg.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 Built on one breadboard, power via USB to the Pico 2
board: full
parts:
  U1: pico2 @ g2
  R2: resistor e28 f28 220 cap=left
  Q3: transistor f29(B) e30(C) f30(E) 2SC1815
  R11: resistor j29 j27 1k
  Q2: transistor f31(E) e32(C) f32(B) 2SC1815
  R10: resistor g32 g33 1k shift=up cap=left
  R6: resistor e34 f34 220 cap=left
  R1: resistor e35 f35 220 cap=below
  Q1: transistor f36(E) e37(C) f37(B) 2SC1815
  R9: resistor h37 h38 1k
  R7: resistor e39 f39 220 cap=below:0.5,0
  R3: resistor e40 f40 220 cap=above:0.5,-0.5
  R8: resistor e41 f41 220 cap=above:0,0.5
  R4: resistor e42 f42 220 cap=above:1,-0.5
  R5: resistor e43 f43 220 cap=right
  DS1: seg7x4 @ b52
  Q4: transistor h58(E) h59(C) h60(B) 2SC1815 cap=left:0,-1
  R12: resistor g60 g63 1k
  AD:
    type: device
    at: bottom
    label: AD3
    pins: [DIO4, DIO5, DIO2, DIO1, DIO0, GND, DIO3]
wires:
  - a20 -- a22 yellow
  - a19 -- a23 black [v-8]
  - a18 -- a24 orange [v-13]
  - a17 -- a25 brown [v-18]
  - a16 -- a26 orange [v-23]
  - a15 -- a27 brown [v-28]
  - e23 -- f23 black
  - b22 -- b43 yellow [v-10, h420]
  - c24 -- c42 orange [v-10, h360]
  - b25 -- b41 brown [h320]
  - c26 -- c40 orange [h280]
  - d27 -- d39 brown [h240]
  - a28 -- a57 yellow [v-28]
  - a30 -- a56 white [v-23]
  - a32 -- a55 white [v-18]
  - a34 -- a54 gray [v-13]
  - a35 -- a53 yellow [v-8]
  - a37 -- a52 white
  - h13 -- h35 yellow [v10, h440]
  - h15 -- h34 gray
  - i16 -- i28 yellow [v10, h240]
  - i17 -- i27 blue
  - j18 -- i63 blue [v24, h230, v-34, h670]
  - j20 -- i33 blue [v12, h170, v-32, h90]
  - j21 -- j22 blue
  - g22 -- g38 blue [v10, h320]
  - g23 -- g30 black
  - j30 -- -b30 black
  - j31 -- -b31 black
  - j36 -- -b36 black
  - g43 -- g52 orange
  - g42 -- g53 brown [v10, h220]
  - h41 -- h54 orange
  - h40 -- h55 yellow [v10, h300]
  - i39 -- h56 gray [h340]
  - i59 -- i57 white
  - j58 -- -b58 black
  - AD.DIO4 -- j13 orange
  - AD.DIO5 -- j15 gray
  - AD.DIO2 -- j17 green
  - AD.DIO1 -- j33 green
  - AD.DIO0 -- j38 green
  - AD.GND -- -b45 black
  - AD.DIO3 -- j63 green
notes:
  - text: Power from the Pico 2 USB (5 V), pins 3.3 V, GND (−) rail only
```

</details>

- The Pico 2 faces its USB to the left and straddles the gap (`@ g2`). Pins 1–20 are the lower row and 40–21 the upper row; wires leave the upper row from row a and the lower row from rows h–j
- The 7-segment display (DS1) also straddles the gap (`@ b52`). Its body sticks out 7 columns to each side, so the upper pins are taken from row a and the lower pins from rows g–j
- The segment resistors (columns 39–43) stand vertically across the gap
- The Pico 2 GND (pin 23) is boxed in by segment wires, so a black arc carries it to column 23 and down. The emitters of Q1–Q4 all go to the lower − rail
- Q1–Q3 have only the collector in the upper half (row e). Nested arcs above row a carry them to the upper pins of the 7-segment display
- Wire colors: black is GND only. Blue is Pico 2 → base resistor, white is collector → DIG, yellow, gray, orange and brown are segments, and the AD3 digit lines (DIO0–DIO3) are green. Red and the upper rail are not used
- The AD3 connects DIO4, DIO5 and DIO2 to the lower row of the Pico 2, and DIO1, DIO0 and DIO3 to the inputs of the base resistors (all in row j). GND goes to the lower − rail
- The current is at most about 50 mA in one line (collector) and under 0.1 A in all (estimate). The signals are at 1 kHz or below, within the range (3 MHz or below)

### Pico 2 pins

| Verilog | Pico 2 | Net | Goes to |
| --- | --- | --- | --- |
| `seg[0]` (a) | GP9 (pin 12) | SA | R1 → a of DS1 |
| `seg[1]` (b) | GP11 (pin 15) | SB | R2 → b |
| `seg[2]` (c) | GP20 (pin 26) | SC | R3 → c |
| `seg[3]` (d) | GP18 (pin 24) | SD | R4 → d |
| `seg[4]` (e) | GP17 (pin 22) | SE | R5 → e |
| `seg[5]` (f) | GP10 (pin 14) | SF | R6 → f |
| `seg[6]` (g) | GP21 (pin 27) | SG | R7 → g |
| `seg[7]` (dp) | GP19 (pin 25) | SDP | R8 → dp |
| `dig[3]` | GP15 (pin 20) | DRV1 | R9 → Q1 → DIG1 (leftmost) |
| `dig[2]` | GP14 (pin 19) | DRV2 | R10 → Q2 → DIG2 |
| `dig[1]` | GP12 (pin 16) | DRV3 | R11 → Q3 → DIG3 |
| `dig[0]` | GP13 (pin 17) | DRV4 | R12 → Q4 → DIG4 (rightmost) |
| `clk` `rst` | (no pin) | — | Driven by the timer interrupt (5-7). Reset is the first clock after start-up |

## Verilog

There are four modules, one module per file. Three are reused as they are from earlier exercises.

| File | Content | From |
| --- | --- | --- |
| `tick.v` | Counts `CLK_HZ` and sets `en` to 1 for one clock at the rate `TICK_HZ` | 12-4 |
| `bcd_digit.v` | One decimal digit. Returns to 0 after 9 and outputs `carry` | 2-9 |
| `seg7.v` | Converts 0–9 to a–g (1 lights, `{g, f, e, d, c, b, a}`) | 2-9 |
| `dyn7seg.v` | The body of this exercise | shown below |

`dyn7seg.v`:

```verilog
// dyn7seg.v — a 4-digit decimal counter, lighting one digit per clock in turn
module dyn7seg #(
    parameter CLK_HZ = 1000,     // 1 kHz set by the timer of 5-7
    parameter BLANK  = 0         // 1: blank everything for one clock before switching digits (ghosting cure)
) (
    input         clk,
    input         rst,
    output [7:0]  seg,           // {dp, g, f, e, d, c, b, a}. 1 lights
    output [3:0]  dig,           // only the digit at 1 lights. dig[3] is the leftmost (DIG1)
    output [15:0] value          // 4-digit BCD {thousands, hundreds, tens, ones}. Watched by the test
);
    // a signal that is 1 for one clock per second (2-5, 2-7)
    wire en_sec;
    tick #(.CLK_HZ(CLK_HZ), .TICK_HZ(1)) t_sec (.clk(clk), .rst(rst), .en(en_sec));

    // count 0000-9999. The carry of the lower digit drives en of the upper digit (2-9)
    wire [3:0] d0, d1, d2, d3;
    wire       c0, c1, c2;

    bcd_digit u0 (.clk(clk), .rst(rst), .en(en_sec), .q(d0), .carry(c0));
    bcd_digit u1 (.clk(clk), .rst(rst), .en(c0),     .q(d1), .carry(c1));
    bcd_digit u2 (.clk(clk), .rst(rst), .en(c1),     .q(d2), .carry(c2));
    /* verilator lint_off PINCONNECTEMPTY */    // after 9999 comes 0000. The carry of the thousands digit is unused
    bcd_digit u3 (.clk(clk), .rst(rst), .en(c2),     .q(d3), .carry());
    /* verilator lint_on PINCONNECTEMPTY */

    // number of the digit to light, pos (0 is leftmost). With BLANK = 1, the clock after a lit one is dark: all off
    reg [1:0] pos;
    reg       dark;

    always @(posedge clk)
        if (rst) begin
            pos  <= 2'd0;
            dark <= 1'b0;
        end else if (BLANK == 0) begin
            pos  <= pos + 2'd1;             // next digit every clock
        end else begin
            dark <= ~dark;                  // lit and off, one clock each
            if (!dark) pos <= pos + 2'd1;   // move to the next digit while off
        end

    // pick the numeral of digit pos and convert it to a-g
    reg [3:0] shown;
    always @(*)
        case (pos)
            2'd0:    shown = d3;
            2'd1:    shown = d2;
            2'd2:    shown = d1;
            default: shown = d0;
        endcase

    wire [6:0] abc;
    seg7 dec (.d(shown), .seg(abc));

    assign seg   = dark ? 8'd0 : {1'b0, abc};          // the dot (dp) is unused
    assign dig   = dark ? 4'd0 : (4'b1000 >> pos);
    assign value = {d3, d2, d1, d0};
endmodule
```

- The `carry` of the lower digit connects to `en` of the upper digit (the two digits of 2-9 extended to four). `en` of the ones digit is `en_sec`, once per second
- `pos` is the number of the digit to light (0 is the leftmost, DIG1). With `BLANK = 0` it advances by 1 every clock, and after 3 comes 0 (two bits wrap naturally)
- `shown` (the numeral of digit `pos`) is converted to a–g by `seg7` and output on `seg`. `dig` is 1 only for digit `pos`
- `seg` and `dig` are both set only by `pos` (and `dark`), so **they change together on the same clock edge**
- `BLANK = 1` is the cure for ghosting (2-20). The main exercise (the same behavior as the clock of 12-4) is `BLANK = 0`
- `value` is an exit for the test to watch the 4-digit BCD (not brought out to pins)

Lint gives 0 warnings for both `BLANK = 0` and `BLANK = 1` (Verilator 5.042).

```bash
# WSL2 bash
verilator --lint-only -Wall --top-module dyn7seg dyn7seg.v tick.v bcd_digit.v seg7.v
verilator --lint-only -Wall -GBLANK=1 --top-module dyn7seg dyn7seg.v tick.v bcd_digit.v seg7.v
```

## Run it — simulation on a PC

With `CLK_HZ` at 1000, one clock is taken as 1 ms, and the non-blanking version (`u`, `BLANK = 0`) and the blanking version (`b`, `BLANK = 1`) run side by side.
`check` gives the verdict (3-3), and on every clock the test also counts whether the pattern of the lit digit appears on `seg`.

```verilog
// with CLK_HZ = 1000 (1 clock = 1 ms), run the non-blanking (u) and blanking (b) versions side by side
module tb_dyn7seg;
    reg clk = 0;
    reg rst = 1;
    wire [7:0]  seg,   seg_b;
    wire [3:0]  dig,   dig_b;
    wire [15:0] value, value_b;
    integer errors = 0;

    dyn7seg #(.CLK_HZ(1000), .BLANK(0)) u (.clk(clk), .rst(rst), .seg(seg),   .dig(dig),   .value(value));
    dyn7seg #(.CLK_HZ(1000), .BLANK(1)) b (.clk(clk), .rst(rst), .seg(seg_b), .dig(dig_b), .value(value_b));

    always #1 clk = ~clk;                    // 1 period = 2 time units, taken as 1 ms

    task ms(input integer n);
        repeat (n) @(posedge clk);
    endtask

    task check(input ok, input [8*28-1:0] what);
        if (!ok) begin
            $display("NG %0s", what);
            errors = errors + 1;
        end else
            $display("ok %0s", what);
    endtask

    // a-g of 0-9 (same table as seg7 of 2-9)
    function [7:0] pat(input [3:0] n);
        case (n)
            4'd0: pat = 8'h3f;  4'd1: pat = 8'h06;  4'd2: pat = 8'h5b;  4'd3: pat = 8'h4f;
            4'd4: pat = 8'h66;  4'd5: pat = 8'h6d;  4'd6: pat = 8'h7d;  4'd7: pat = 8'h07;
            4'd8: pat = 8'h7f;  4'd9: pat = 8'h6f;  default: pat = 8'h00;
        endcase
    endfunction

    // does seg show the pattern of the numeral of the digit lit by dig now?
    function shows_right(input [3:0] dg, input [7:0] sg, input [15:0] v);
        case (dg)
            4'b1000: shows_right = (sg == pat(v[15:12]));
            4'b0100: shows_right = (sg == pat(v[11:8]));
            4'b0010: shows_right = (sg == pat(v[7:4]));
            4'b0001: shows_right = (sg == pat(v[3:0]));
            4'b0000: shows_right = (sg == 8'h00);       // while blanked, seg is 0 too
            default: shows_right = 1'b0;                // two digits must never light at once
        endcase
    endfunction

    // while running, check at the end of every clock
    integer bad = 0, bad_b = 0;
    always @(negedge clk) if (!rst) begin
        if (!shows_right(dig,   seg,   value))   bad   = bad + 1;
        if (!shows_right(dig_b, seg_b, value_b)) bad_b = bad_b + 1;
    end

    // in n clocks, the number of clocks each digit was lit
    integer on1, on2, on3, on4, on1b, on2b, on3b, on4b, k;
    task count_on(input integer n);
        begin
            on1 = 0; on2 = 0; on3 = 0; on4 = 0; on1b = 0; on2b = 0; on3b = 0; on4b = 0;
            for (k = 0; k < n; k = k + 1) begin
                @(negedge clk);
                if (dig[3])   on1  = on1  + 1;
                if (dig[2])   on2  = on2  + 1;
                if (dig[1])   on3  = on3  + 1;
                if (dig[0])   on4  = on4  + 1;
                if (dig_b[3]) on1b = on1b + 1;
                if (dig_b[2]) on2b = on2b + 1;
                if (dig_b[1]) on3b = on3b + 1;
                if (dig_b[0]) on4b = on4b + 1;
            end
        end
    endtask

    reg [3:0] d_seq [0:7];
    reg [3:0] b_seq [0:7];
    integer i;
    initial begin
        ms(3); @(negedge clk); rst = 0;   // release on a falling clock edge

        // the digit sequence for 8 clocks from the release
        for (i = 0; i < 8; i = i + 1) begin
            d_seq[i] = dig; b_seq[i] = dig_b;
            @(negedge clk);
        end
        $display("dig   : %b %b %b %b %b %b %b %b", d_seq[0], d_seq[1], d_seq[2], d_seq[3], d_seq[4], d_seq[5], d_seq[6], d_seq[7]);
        $display("dig_b : %b %b %b %b %b %b %b %b", b_seq[0], b_seq[1], b_seq[2], b_seq[3], b_seq[4], b_seq[5], b_seq[6], b_seq[7]);
        check(d_seq[0] == 4'b1000 && d_seq[1] == 4'b0100 && d_seq[2] == 4'b0010 && d_seq[3] == 4'b0001
              && d_seq[4] == 4'b1000, "1 clock per digit");
        check(b_seq[0] == 4'b1000 && b_seq[1] == 4'b0000 && b_seq[2] == 4'b0100 && b_seq[3] == 4'b0000
              && b_seq[4] == 4'b0010 && b_seq[6] == 4'b0001, "blank between digits");

        // in 4000 clocks (4 s), the number of clocks each digit was lit
        count_on(4000);
        $display("on (BLANK=0): %0d %0d %0d %0d of 4000", on1, on2, on3, on4);
        $display("on (BLANK=1): %0d %0d %0d %0d of 4000", on1b, on2b, on3b, on4b);
        check(on1 == 1000 && on2 == 1000 && on3 == 1000 && on4 == 1000, "duty 1/4");
        check(on1b == 500 && on2b == 500 && on3b == 500 && on4b == 500, "duty 1/8 with blank");

        // the count: +1 every 1 s after the reset is released
        // 8 + 4000 = 4008 ms since release. Advance to 215.5 s for 0215
        ms(215_500 - 4008);
        $display("value at 215.5 s: %h / %h", value, value_b);
        check(value == 16'h0215 && value_b == 16'h0215, "count 0215");

        ms(1000 * 9784);                 // 9999.5 s
        $display("value at 9999.5 s: %h", value);
        check(value == 16'h9999, "count 9999");
        ms(1000);                        // 10000.5 s
        $display("value at 10000.5 s: %h", value);
        check(value == 16'h0000, "wrap to 0000");

        $display("wrong pattern clocks: %0d / %0d", bad, bad_b);
        check(bad == 0 && bad_b == 0, "seg matches dig");

        if (errors == 0) $display("PASS");
        else             $display("FAIL: %0d", errors);
        $finish;
    end
endmodule
```

```bash
# WSL2 bash
verilator --binary --timing --top-module tb_dyn7seg tb_dyn7seg.v dyn7seg.v tick.v bcd_digit.v seg7.v
./obj_dir/Vtb_dyn7seg
```

```text
dig   : 1000 0100 0010 0001 1000 0100 0010 0001
dig_b : 1000 0000 0100 0000 0010 0000 0001 0000
ok 1 clock per digit
ok blank between digits
on (BLANK=0): 1000 1000 1000 1000 of 4000
on (BLANK=1): 500 500 500 500 of 4000
ok duty 1/4
ok duty 1/8 with blank
value at 215.5 s: 0215 / 0215
ok count 0215
value at 9999.5 s: 9999
ok count 9999
value at 10000.5 s: 0000
ok wrap to 0000
wrong pattern clocks: 0 / 0
ok seg matches dig
PASS
```

All ok and `PASS` (Verilator 5.042. 10 000 000 clocks take about 2 seconds on the PC used).

- The `dig` line: the lit digit moves DIG1 → DIG2 → DIG3 → DIG4 one per clock and goes around in 4 clocks. `dig_b` (the blanking version) is in 2-20
- The `on` lines: of 4000 clocks, each digit is lit for 1000 clocks (1/4). The blanking version lights each for 500 clocks (1/8)
- `0215` at 215.5 s, `9999` at 9999.5 s, and back to `0000` one second later
- `wrong pattern clocks` is the number of clocks in which the lit digit showed a wrong pattern or two digits lit at once. It is 0 for both versions

## Pico 2 program

The program is C++ (Pico SDK). It calls the C++ that Verilator generates, so it is not written in MicroPython (5-1).
The structure is the same as 5-7: an interrupt every 500 µs computes rising and falling edges in turn. The pin assignment differs from 5-5–5-8, so a pin table is written instead of `board.h`.

### Files for the working folder

| File | Content | From |
| --- | --- | --- |
| `dyn7seg.v` `tick.v` `bcd_digit.v` `seg7.v` | The circuit | "Verilog" above |
| `seg215.cpp` | Main loop and interrupt | shown below |
| `seg215b.cpp` | Two lines that build the blanking version (2-20) | shown below |
| `verilate.sh` | Steps that turn the Verilog into C++ | shown below |
| `CMakeLists.txt` | Build settings | The one from 5-1. Replace the last line with the two lines below |
| `pico_tls.cpp` `stub_mutex.h` `cxx_minimal.cpp` `verilated.cpp` | Parts of the Verilator runtime | Same as 5-1 |

`seg215.cpp`:

```cpp
// 2-15 multiplexed 7-segment display — fixed at 1 kHz by the timer of 5-7, lighting one digit per clock
#include "pico/stdlib.h"
#ifdef USE_BLANK
#include "Vdyn7seg_blank.h"
using Model = Vdyn7seg_blank;       // version that blanks one clock between digits (seg215b.cpp)
#else
#include "Vdyn7seg.h"
using Model = Vdyn7seg;
#endif

constexpr int64_t HALF_US = 500;    // half period 500 µs -> clock 1 kHz (5-7)

// pins that output seg[0]-seg[7] (a b c d e f g dp)
constexpr uint SEG_PIN[8] = {9, 11, 20, 18, 17, 10, 21, 19};
// pins that output dig[0]-dig[3] (DRV4 DRV3 DRV2 DRV1). dig[3] is DIG1 (leftmost)
constexpr uint DIG_PIN[4] = {13, 12, 14, 15};

static Model top;
static unsigned g_clk = 0;
static uint32_t g_mask = 0;          // mask of the 12 pins

// pack seg and dig into the values of the 12 pins
static uint32_t to_pins(unsigned seg, unsigned dig) {
    uint32_t v = 0;
    for (int i = 0; i < 8; i++) if ((seg >> i) & 1u) v |= 1u << SEG_PIN[i];
    for (int i = 0; i < 4; i++) if ((dig >> i) & 1u) v |= 1u << DIG_PIN[i];
    return v;
}

static bool on_half(repeating_timer_t*) {
    g_clk ^= 1u;                     // rising and falling edges in turn
    top.clk = g_clk;
    top.eval();
    if (g_clk) gpio_put_masked(g_mask, to_pins(top.seg, top.dig));   // write all 12 at once
    return true;
}

int main() {
    for (uint p : SEG_PIN) g_mask |= 1u << p;
    for (uint p : DIG_PIN) g_mask |= 1u << p;
    gpio_init_mask(g_mask);
    gpio_set_dir_out_masked(g_mask);
    for (uint p : SEG_PIN) gpio_set_drive_strength(p, GPIO_DRIVE_STRENGTH_8MA);
    for (uint p : DIG_PIN) gpio_set_drive_strength(p, GPIO_DRIVE_STRENGTH_8MA);

    top.rst = 1;                     // reset for one clock only
    top.clk = 0; top.eval();
    top.clk = 1; top.eval();
    top.rst = 0;

    repeating_timer_t timer;
    add_repeating_timer_us(-HALF_US, on_half, nullptr, &timer);   // negative period: interval between call starts (5-7)

    while (true) tight_loop_contents();
}
```

`seg215b.cpp`:

```cpp
// blanking version of 2-15. Builds seg215.cpp with Vdyn7seg_blank
#define USE_BLANK
#include "seg215.cpp"
```

- After `eval()` on the rising edge, **all 12 pins are written with one `gpio_put_masked`**. On the falling edge the outputs do not change, so nothing is written
- The drive strength is 8 mA (`gpio_set_drive_strength`). With the default 4 mA, the 4–6 mA (estimate) of one segment pulls the H voltage down
- The main loop does nothing (there are no inputs)

`verilate.sh`:

```bash
#!/bin/sh
# turn the Verilog into C++ (type inside the sfa-dev container)
set -e
rm -rf vlinc && cp -r /usr/local/share/verilator/include vlinc   # runtime headers
V="dyn7seg.v tick.v bcd_digit.v seg7.v"
verilator --cc --no-timing --no-trace -Wall --top-module dyn7seg --prefix Vdyn7seg       -GCLK_HZ=1000           --Mdir v_dyn7seg       $V
verilator --cc --no-timing --no-trace -Wall --top-module dyn7seg --prefix Vdyn7seg_blank -GCLK_HZ=1000 -GBLANK=1 --Mdir v_dyn7seg_blank $V
```

Replace the last line of `CMakeLists.txt` (`add_soft_fpga(blink_pico …)`) with the following two lines.

```cmake
add_soft_fpga(seg215  seg215.cpp  dyn7seg)
add_soft_fpga(seg215b seg215b.cpp dyn7seg_blank)
```

The commands to type are the two lines of ["Build it" in 5-1](../05-soft-fpga-pico/01-verilator-on-pico.md#build-it) as they are.

Building with the steps of 5-1 produced `build/seg215.uf2` and `build/seg215b.uf2` (both 95 744 bytes)
(`sfa-dev:local` with Verilator 5.048, `wb-pico-sdk` with Pico SDK 2.2.0. The lint in `verilate.sh` also gave no warnings). `arm-none-eabi-size` gives text 51 576 bytes.
**It has not been run on hardware.** Writing the `.uf2` follows the same steps as 0-2.

## Instrument settings

| Instrument | Settings |
| --- | --- |
| Logic | Connect DIO0–DIO3 to `DRV1`–`DRV4` (before the base resistors), DIO4 to segment a (`SA`) and DIO5 to f (`SF`). DIO at 3.3 V. Share GND (0-4) |
| Digit switching (Fig. 3) | Time base 1 ms/div (10 ms window), sample rate 100 kHz. Trigger on the rising edge of DIO0 (`DRV1`). Cursors at 0.5 ms and 4.5 ms (the middle of the DIG1 H) |

The sample rate is far higher than 4 times the fastest change (the 1 ms digit switching).

## Expected Logic screen

215 s after the reset, while `0215` is shown (design values and the values of the test above).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/logic/15-dynamic-7seg.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 Digits lit 1 ms each, a and f show 0215
device: ad3
time: 1ms/div
start: -1ms
sample: 100kHz
signals:
  DRV1: dio0 pattern 01000100010 bit 1ms from -1ms
  DRV2: dio1 pattern 00100010001 bit 1ms from -1ms
  DRV3: dio2 pattern 00010001000 bit 1ms from -1ms
  DRV4: dio3 pattern 10001000100 bit 1ms from -1ms
  SA: dio4 pattern 11101110111 bit 1ms from -1ms
  SF: dio5 pattern 11001100110 bit 1ms from -1ms
cursors: [0.5ms, 4.5ms]
trigger: DRV1 rising at 0s
```

</details>

- Each digit is lit for 1 ms once every 4 ms (duty cycle 1/4). The 4 ms between the cursors is the period, and 1/ΔX (Δ is delta) = 250 Hz
- Of `DRV1`–`DRV4`, exactly one is H at every instant
- `SA` and `SF` follow the numeral of the lit digit. The `0` of DIG1 has both a and f at 1, the `2` of DIG2 has only a at 1, the `1` of DIG3 has both at 0, and the `5` of DIG4 has both at 1
- `SA` and `SF` change at the same times as `DRV`. A skew causes ghosting (2-20)

## Values to check

Design values, simulation values and calculated values. Not measured on hardware.

| Item | Value | Where it comes from |
| --- | --- | --- |
| Clock | 1.000 kHz (half period 500 µs) | design value (timer of 5-7) |
| Digit switching interval | 1 clock = 1 ms | the `dig` line of the test |
| Period at which one digit is lit | 4 ms (250 Hz), duty cycle 1/4 | the `on` lines of the test, cursors of Fig. 3 |
| Clocks with two digits lit at once | 0 | `wrong pattern clocks` of the test |
| Clocks with a pattern different from the lit digit | 0 | (same) |
| Display at 215.5 s | `0215` | test |
| After 9999 | `0000` (after 10 000 s) | test |
| Current of one segment (while lit) | 4–6 mA (estimate) | calculation below |
| Current gathered in one digit ("8." with all eight lit) | 30–50 mA (estimate) | (same) |
| Base current of the 2SC1815 | about 2.6 mA (estimate) | (3.3 − 0.75) / 1 kΩ |

The segment current is estimated as in 12-4: (pin H − LED forward voltage − saturation voltage) / 220 Ω. The H voltage is 2.9–3.3 V with 8 mA drive (estimate, not verified in the RP2350 documentation), the forward voltage is 1.8–2.3 V from the OSL40562-LR table (at 20 mA; lower at 5 mA), and the saturation voltage is about 0.1 V.
(2.9 − 1.9 − 0.1) / 220 = 4.1 mA, (3.3 − 1.9 − 0.1) / 220 = 5.9 mA. On hardware, measure the voltage across the 220 Ω and write it here.

- Each digit is lit only 1/4 of the time, so even at 5 mA the average is about 1.5 mA. If it is dim, change 220 Ω to 150 Ω (6–9 mA, inside the 20 mA maximum of the table)
- While "8." is lit, about 45 mA (estimate) leaves the Pico 2 pins for the eight segments and one base. The total GPIO current limit of the RP2350 is not verified, so check it in the Raspberry Pi documentation before building
- The 30–50 mA of one digit is inside the 150 mA maximum collector current of the 2SC1815. It needs up to about 18 times the 2.6 mA base current, well below the minimum hFE of 70, so the transistor saturates

What has not been checked: lighting on the Pico 2, and whether the `.uf2` keeps up with the 500 µs interrupt (measure the compute time by the width of BUSY in 5-7).

## Verification by simulation

The tool is Verilator 5.042. The circuit is in `sim/15-dynamic-7seg.v` and the testbench in `sim/15-dynamic-7seg-tb.v`. `tick.v` is from 12-4; `bcd_digit.v` and `seg7.v` are from 2-9. The `.uf2` was not rebuilt in this environment. The patterns of Fig. 3 (and of Fig. 1 of 2-20) were compared with `dig` and `seg` read out after 215.5 s by `sim/15-dynamic-7seg-fig-tb.v`.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`BLANK` = 0 and 1) | 0 warnings | 0 warnings for both | Agrees |
| Test result | all ok and `PASS` | same. 10,000 seconds (10 000 000 clocks) take about 2.1 seconds | Agrees |
| Sequence of `dig` | 1000 0100 0010 0001 … | same | Agrees |
| `dig_b` of the blanking version | 1000 0000 0100 0000 … | same | Agrees |
| Number of lit clocks | 1000 (non-blanking), 500 (blanking) | same | Agrees |
| Value | 0215 at 215.5 s, 9999 at 9999.5 s, 0000 at 10000.5 s | same | Agrees |
| `DRV4` of Fig. 3 | `00001000100` | `10001000100`. The start of the window (−1 ms) is a DIG4 clock, but only `DRV4` was 0. The figure was fixed | Fixed |
| `DRV1`–`DRV3`, `SA`, `SF` of Fig. 3 | a and f of 0215 | match (the figure of the blanking version is in 2-20) | Agrees |
| Pin table and Fig. 1 | GP numbers and DRV, SA–SG | the netlist, the pin table and `seg215.cpp` match | Agrees |

What could not be checked: rebuilding the `.uf2` (95 744 bytes), and lighting on the Pico 2, whether the interrupt keeps up with 500 µs, and the currents (these need hardware). The current estimates (4.1–5.9 mA, base 2.55 mA) were only recalculated from the formulas.

## Sources

Original work.

- Circuit and values of the 4-digit 7-segment display, transistors and resistors: 12-4 ([06-fpga/12-projects/04-clock.md](../12-projects/04-clock.md))
- Decimal counter and 7-segment decoder: 2-9 ([06-fpga/02-sequential/09-decimal-counter.md](09-decimal-counter.md))
- Repeating timer that fixes the clock: 5-7 ([06-fpga/05-soft-fpga-pico/07-clock-timer.md](../05-soft-fpga-pico/07-clock-timer.md)). `pico_time` (`add_repeating_timer_us`) and `hardware_gpio` (`gpio_put_masked`, `gpio_set_drive_strength`) of the Pico SDK
- Pinout and forward voltage of the OSL40562-LR: OptoSupply datasheet (Akizuki Denshi Tsusho [https://akizukidenshi.com/goodsaffix/OSL40562-LR.pdf](https://akizukidenshi.com/goodsaffix/OSL40562-LR.pdf))
- Maximum ratings and hFE of the 2SC1815: Toshiba datasheet
