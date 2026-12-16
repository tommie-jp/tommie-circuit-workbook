---
book: fpga
chapter: 16
id: 16-1
title: Making 60 MHz and sending link pulses so a router links up — the circuit of 05-etc 5-2 with the Pico 2 replaced by a Tang Nano 20K
tier: 300
source: 回路は番外 5-2 (kingyoPiyo の Pico-10BASE-T の方式) と同じ。Verilog は自作
board: PF
device: FPGA
ja: 1bdb6337b122ca238c04dd2eed4679dd2d6dbd92
---

# 16-1 Making 60 MHz and sending link pulses so a router links up — the circuit of 05-etc 5-2 with the Pico 2 replaced by a Tang Nano 20K

> [!WARNING]
> **This exercise has not been built on hardware.** The PLL settings were found with `gowin_pll`, the link-pulse circuit was run in Verilator,
> and synthesis, place-and-route and bitstream generation were run on a PC. Programming the board, checking that the router links, and measuring with the AD3 were not done.
> The "Values to check" are calculated values and tool values, not measured values.

Chapter 5 of the extra projects in 05-etc ([5-2](../../05-etc/05-ethernet-10base-t/02-tx-link-pulse.md)) sent 10BASE-T with the PIO of a Raspberry Pi Pico 2 and two resistors.
This chapter replaces the Pico 2 of the same circuit with a Tang Nano 20K and writes the work the PIO did in Verilog.
It is built on a perfboard rather than a breadboard for the same reason as 5-2: the signal on the line is 10 MHz (the breadboard's range is up to 3 MHz).
Power comes from the USB-C (5 V) of the Tang Nano 20K, and the circuit runs at 3.3 V.
To build with the Tang Nano 9K, open "Building it with the Tang Nano 9K" at the end of the synthesis and place-and-route section (8-2).

## Aim

The first exercise **sends no frame**. It sends only the **link pulse** (NLP, 100 ns wide, every 16 ms) that is sent continuously while nothing else is sent,
and lights the LED of the router's LAN port. If the LED lights, the clock, pins, resistors and RJ45 wiring are right. Frames are added in 16-2.

Two things are new.

1. **Making 60 MHz with the PLL.** 10BASE-T uses Manchester code and sends 1 bit (100 ns) as 2 symbols (50 ns each).
   A 20 MHz tick is needed, but 20 MHz cannot be made from the board's 27 MHz (table below)
2. **Making the link pulse with a counter.** Divide 60 MHz by 3 into a 20 MHz tick (`sym_en`), and every 320,000 symbols set the line H for just 2 symbols

The router treats a partner that sends only link pulses as a 10BASE-T half-duplex device and links to it (parallel detection, 5-1).

## Why 60 MHz

The PLL output is CLKOUT = 27 MHz × (`FBDIV_SEL` + 1) ÷ (`IDIV_SEL` + 1) (8-10), and the phase comparison frequency (PFD = 27 MHz ÷ (`IDIV_SEL` + 1)) must be
3 MHz or more. 27 and 20 have no common divisor, so the only way to get an integer multiple of 20 MHz is to start from 3 MHz, 27 MHz divided by 9.
The table shows what `gowin_pll -d "GW2AR-18 C8/I7"` returned when asked for integer multiples of 20 MHz.

| Requested frequency | Frequency obtained | `IDIV_SEL` | `FBDIV_SEL` | `ODIV_SEL` | PFD | VCO |
| --- | --- | --- | --- | --- | --- | --- |
| 20 MHz | **20.25 MHz** | 3 | 2 | 32 | 6.75 MHz | 648 MHz |
| 40 MHz | **40.5 MHz** | 1 | 2 | 16 | 13.5 MHz | 648 MHz |
| 60 MHz | 60.000 MHz | 8 | 19 | 16 | 3.0 MHz | 960 MHz |
| 80 MHz | **81 MHz** | 0 | 2 | 8 | 27 MHz | 648 MHz |
| 100 MHz | **100.286 MHz** | 6 | 25 | 8 | 3.857 MHz | 802.29 MHz |
| 120 MHz | 120.000 MHz | 8 | 39 | 8 | 3.0 MHz | 960 MHz |

- **Only 60 MHz and 120 MHz come out exact.** 20.25 MHz is 1.25 % (12,500 ppm) fast. Some receiving PHYs require ±50 ppm on their reference clock
  (the DP83848C in the sources), two orders of magnitude tighter
- 60 MHz was chosen. Divided by 3 it gives the 20 MHz for transmitting, and in the receiver of 16-3 it is a clock that looks at each symbol 3 times and each bit 6 times.
  It is slower than 120 MHz, so place-and-route has more margin
- **The PFD of 3.0 MHz sits exactly on the lower limit** and has no margin (the table in DS226, the GW2AR-18 datasheet, gives 3–500 MHz, 8-10). If the LED (`led_lock_n` below) does not light, suspect this first
- The 9K (GW1NR-9) can make the same 60 MHz. Only `ODIV_SEL` differs: 8 on the 9K (VCO 480 MHz). The 20K's VCO lower limit is 500 MHz, so it gets 16 (VCO 960 MHz). The 9K table is in the subsection at the end of the synthesis and place-and-route section

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/16-ethernet-10base-t/circuit/01-link-pulse-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Link pulses from two 20K pins and two resistors
parts:
  U1: tang-nano-20k 3,6
  R1: resistor 6.5,7 8.5,7 47
  R2: resistor 6.5,8.5 8.5,8.5 47
  J1:
    type: device
    at: 11.5,7.25
    label: RJ45 (105404)
    pins: [P2, P1, P3, P6]
  LA:
    type: device
    at: 8,3.5
    label: AD3 Logic
    pins: [DIO2, DIO0, DIO1, GND]
  SC:
    type: device
    at: 12,9.75
    label: AD3 Scope
    pins: [1-, 1+]
  G1: ground 1.25,9.25
  G2: ground 6.75,5
wires:
  - U1.IO72 -| 5.5,7.75
  - 5.5,7.75 -- 5.5,7 -- 5.75,7
  - 5.75,7 -- 6.5,7
  - U1.IO71 -| 6.25,8
  - 6.25,8 -- 6.25,8.5 -- 6.5,8.5
  - J1.P2 -| 10.25,7
  - 10.25,7 -- 8.5,7
  - 8.5,8.5 -- 9.25,8.5
  - 9.25,8.5 -- 9.75,8.5
  - J1.P1 -| 9.75,8.5
  - U1.IO42 -| 4.5,4.75
  - LA.DIO2 -| 4.5,4.75
  - LA.DIO0 -| 5.75,7
  - LA.DIO1 -| 6.25,8
  - LA.GND -| 6.75,5
  - U1.GND20 -| 1.25,9.25
  - SC.1+ -| 9.25,8.5
  - SC.1- -| 10.25,7
notes:
  - text 4.5,10.75 small left: IO71 is tx_p (TX+), IO72 is tx_m (TX-), IO42 is beat
  - text 4.5,11.25 small left: Differential swing 1.70 V (3.3 V x 100 / 194, zero Rout)
```

</details>

| Part | Value | Notes |
| --- | --- | --- |
| U1 | Tang Nano 20K | IO71 = TX+ (`tx_p`), IO72 = TX− (`tx_m`), IO42 = `beat`. All header pins of the 20K are 3.3 V (8-2) |
| R1, R2 | 47 Ω | Series resistors. Same value as 5-2; the divider with the line (100 Ω) sets the swing |
| J1 | Akizuki LAN connector DIP kit ([105404](https://akizukidenshi.com/catalog/g/g105404/)) | Header pin 1 = TX+, 2 = TX−. Pins 3 and 6 (receive) are used in 16-3. Specification and continuity check in 5-1 |
| Power supply | USB-C 5 V → 3.3 V of the Tang Nano 20K | The circuit runs on the 3.3 V of the FPGA pins, so no other supply is needed |
| BAT | Three AA batteries and a battery box (4.5 V) | Power for running away from the PC ("Running on batteries" in 8-3). Solder the leads to columns B and C of the board |
| D1 | 1N5819 (Schottky diode) | Stops the USB 5 V from flowing into the batteries (8-3) |

- Set the TX+ and TX− pins to `DRIVE=24` (24 mA). By the calculation in 5-2 an H pin passes 3.3 V ÷ 194 Ω = 17 mA, so the 8 mA or 16 mA settings are not enough
- With zero pin output resistance, the differential swing on the line is 3.3 V × 100 ÷ 194 = **1.70 V** (same as the LTspice result of 5-2).
  Taking the output resistance at the 24 mA setting as 16.7 Ω or less (the estimate in 8-17), the low end is 3.3 V × 100 ÷ (194 + 33.4) = **1.45 V**.
  This is lower than the standard transmit swing (2.2–2.8 V), but the receiver accepts 585 mV or more (the UNH-IOL test specification in the sources)
- At idle both pins are L and the differential voltage is 0 V. A link pulse sets only TX+ H for 100 ns
- **The pins were chosen among those with nothing on the board.** In Sipeed's 20K schematic (v3921), IO71, IO72, IO41 and IO42 go only to the header (and the LCD connector).
  The neighbouring IO52 and IO53 are the HDMI DDC lines, with 2.2 kΩ pull-ups and a level-shifting FET on the board.
  Elsewhere, IO79 goes to the WS2812, IO49 to the LCD backlight supply, IO75, IO76 and IO86 to the USB chip (BL616; IO75 = header position 03 is its boot select), and IO51 and IO54–IO56 to the audio amplifier
- **Do not connect it to PoE (a switch that adds power to the line).** There is no pulse transformer, so 48 V would reach the FPGA pins.
  Use the "router you no longer use" from 5-1 as the partner, and do not connect to your home LAN (adding a transformer is 05-etc 5-6)

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/16-ethernet-10base-t/perfboard/01-link-pulse-1.svg)

<details><summary>Figure source (perf fence)</summary>

```perf
# Perfboard wiring diagram (tommie-fence perf fence)
title: Fig. 2 Tang Nano 20K and transmitter (9x7 cm, part side)
board:
  size: 9x7cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
style:
  check: off
parts:
  U1: tang-nano-20k e11
  J1: sip8 h24 r90 105404 blue
  R2: resistor q24 t24 47
  R1: resistor q23 t23 47
  BAT:
    type: device
    at: b-3
    label: Bat 4.5V
    pins: ["-", "+"]
  D1: schottky c2 c6 1N5819
wires:
  - h24 -- q24 white
  - t24 -- v24 white
  - v24 -- v11 white
  - h23 -- q23 green
  - t23 -- u23 green
  - u23 -- u11 green
  # Battery: + goes through D1 to 5V (position 40, e11). - goes to GND39 (position 39, f11)
  - BAT.+ -- c2 red
  - c6 -- c12 red
  - c12 -- e12 red
  - e12 -- e11 red
  - BAT.- -- b2 black
  - b2 -- b13 black
  - b13 -- f13 black
  - f13 -- f11 black
notes:
  - mark u24 orange
  - mark u23 blue
  - text l-1 black: Orange dot (U24) is scope 1+ (TX+), blue dot (U23) is 1- (TX-)
unused: [J1.P3, J1.P4, J1.P5, J1.P6, J1.P7, J1.P8]
```

</details>

- **The board of 5-2 cannot be reused.** The Tang Nano 20K has 8 pitches between its two rows of pins and does not fit where the Pico 2 (7 pitches) went.
  Start a new board of the same size (**a 7×9 cm board placed landscape as 9×7 cm**, 1.6 mm FR-4).
  A 5×7 cm board has only 24 columns even in landscape; the 20K (20 pins plus the USB-C overhang, 22 columns) fits, but there are not enough rows above it for the RJ45 and the receiver (16-3)
- Place the Tang Nano 20K with its USB-C to the left and its pins in rows 3 and 11 of columns E–X. The upper row 11 carries positions 40 to 21 from left to right, and
  **at the right end come GND26 (column S), 3V3 (column T), IO72 (column U) and IO71 (column V)**. At the left end are `5V` (column E, position 40) and GND39 (column F, position 39)
- The RJ45 sits where it did in 5-2 (header in column H, rows 24 to 17; the kit board and jack in columns A–H, rows 16–25). Put no parts or wires in that area
- The white wire from pin 1 (H24) runs along row 24, passes R2 (columns Q–T), goes down column V and reaches IO71 (`v11`).
  The green wire from pin 2 (H23) runs along row 23, passes R1 (columns Q–T), goes down column U and reaches IO72 (`u11`).
  **The two wires do not cross** (in 5-2 one crossing was needed because of the order of GP16 and GP17. The FPGA lets you choose pins, so they were chosen not to cross)
- **The two transmit wires use the pins just right of 3V3 and GND26.** Pins 1 and 2 of the RJ45 (transmit) are above pins 3 and 6 (receive), so the two transmit wires enclose the
  receiver circuit from outside. The 3.3 V and GND pins fall inside the enclosure, so the supply of the receiver added in 16-3 does not cross the transmit wires
- The orange and blue dots (`u24`, `u23`) are where the scope's 1+ and 1− go (the far end of the resistors, on the line side). The logic analyzer's DIO0–DIO2 go directly on the Tang Nano 20K's
  IO72, IO71 and IO42 (column I, row 11) pins, and its GND on position 26 (column S, row 11)
- Columns I–T of rows 12–22 are left empty. That is where the receiver circuit of 16-3 (100 Ω termination and 74HC14) goes
- The battery wiring follows the same idea as "Running on batteries" in 8-3. The batteries sit below the board. The + goes into C2, through D1 (1N5819; C2 is the anode, the striped cathode is C6),
  up column C, right along row 12 to E12, and down column E to `5V` (E11). The − goes into B2, up column B, right along row 13 to F13, and down column F to GND39 (F11).
  **No wire is crossed** (columns B and C are free to the left of the 20K's USB-C).
  Red is used only for the wire from the batteries to `5V`; it is not run to any FPGA IO (about 4.2 V, calculated value).
  D1 blocks reverse current when USB and the batteries are connected at the same time. Whether the board runs when fed from `5V` has not been checked (8-3)
- The unused pins of the Tang Nano 20K make ERC complain endlessly, so the check is turned off with `style: check: off`. The two wires that matter were confirmed in the check's netlist.
  The frequency is 10 MHz or less and the voltage is 3.3 V, within the range of a perfboard. Keep the two wires from R1 and R2 to the RJ45 short

## Verilog

`pll60.v` is the output of `gowin_pll -d "GW2AR-18 C8/I7" -i 27 -o 60 -m pll60 -f pll60.v` as it is (the same form as `pll108.v` in 8-10, with
`IDIV_SEL` 8, `FBDIV_SEL` 19, `ODIV_SEL` 16; the file is `sim/01-link-pulse-pll60-20k.v`). The new files are `nlp_tx.v` and `top_nlp_20k.v`.
`nlp_tx.v` is the same for the 9K and the 20K; only one PLL value and the pin numbers of the top level change with the board.

```verilog
// Divide 60 MHz by 3 into a 20 MHz symbol tick, and send a link pulse (NLP) every 16 ms.
// A symbol is 2 bits: 00 = idle (differential 0 V), 01 = LOW (TX- is H), 10 = HIGH (TX+ is H). Same convention as 05-etc 5-2
module nlp_tx #(
    parameter INTERVAL_SYM = 320000   // Link pulse interval. 320,000 symbols x 50 ns = 16 ms
) (
    input      clk,      // 60 MHz from the PLL
    input      rst,      // stopped while 1
    output reg tx_p,     // TX+
    output reg tx_m,     // TX-
    output reg beat      // toggles every 32 link pulses (about 1 Hz on an LED)
);
    reg [1:0]  phase;    // 0, 1, 2. 2 is the end of a symbol
    reg [18:0] sym;      // 0 to INTERVAL_SYM - 1
    reg [4:0]  count;    // counts link pulses

    wire       sym_en = (phase == 2'd2);
    wire       last   = (sym == INTERVAL_SYM - 1);
    wire [1:0] symbol = (sym < 19'd2) ? 2'b10 : 2'b00;   // HIGH only for the first 2 symbols (100 ns)

    always @(posedge clk)
        if (rst) begin
            phase <= 2'd0;
            sym   <= 19'd0;
            count <= 5'd0;
            beat  <= 1'b0;
            tx_p  <= 1'b0;
            tx_m  <= 1'b0;
        end else begin
            phase <= sym_en ? 2'd0 : phase + 2'd1;
            if (sym_en) begin
                {tx_p, tx_m} <= symbol;
                sym <= last ? 19'd0 : sym + 19'd1;
                if (last) begin
                    count <= count + 5'd1;
                    if (count == 5'd31) beat <= ~beat;
                end
            end
        end
endmodule
```

- `phase` divides 60 MHz by 3, and `sym_en` is 1 only once every 3 clocks. **Instead of dividing the clock to make another clock,
  the logic stays on the same 60 MHz and "acts only once in 3 cycles"** (a clock enable, Chapter 9). The receiver of 16-3 can run on the same 60 MHz
- `tx_p` and `tx_m` come from flip-flops on the same clock, so the two change at the same instant. This corresponds to `out pins, 2` of the PIO in 5-2
- The 2-bit symbol convention (`00` `01` `10`) is the same as 5-2. When frames are added in 16-2, only Manchester symbols need to be added to the `symbol` expression
- `beat` is a line for measuring. The link pulse width (100 ns) and interval (16 ms) differ by a factor of 160,000, and the AD3's Logic cannot capture both in one shot ("Instrument settings" below)

```verilog
// Top level that sends the link pulses of 16-1 on the Tang Nano 20K. Only the pin numbers differ from top_nlp (9K)
module top_nlp_20k (
    input  clk,        // pin 4. The board's 27 MHz
    output tx_p,       // IO71 (header position 23). Through R2 (47 ohm) to RJ45 pin 1
    output tx_m,       // IO72 (header position 24). Through R1 (47 ohm) to RJ45 pin 2
    output beat,       // IO42 (header position 36). Toggles every 32 link pulses. Line for measuring the interval
    output led_lock_n, // pin 15. Board LED. Lights when the PLL locks
    output led_beat_n  // pin 16. Board LED. Shows the same as beat
);
    wire clk60;
    wire locked;
    reg  [1:0] rst_sync = 2'b11;   // take locked through 2 FFs on 60 MHz before using it as reset

    pll60 pll (.clock_in(clk), .clock_out(clk60), .locked(locked));

    always @(posedge clk60)
        rst_sync <= {rst_sync[0], ~locked};

    nlp_tx nlp (.clk(clk60), .rst(rst_sync[1]), .tx_p(tx_p), .tx_m(tx_m), .beat(beat));

    assign led_lock_n = ~locked;
    assign led_beat_n = ~beat;
endmodule
```

- The LEDs of the 20K (pins 15–20) also light on 0 (8-2), so `led_lock_n` and `led_beat_n` keep the same sense as on the 9K. The file is `sim/01-link-pulse-20k.v`

The constraint file `top.cst`. Only the two TX pins are `DRIVE=24` (LVCMOS33 on the GW2AR-18 also offers 4–24 mA, 8-17). The file is `sim/01-link-pulse-20k.cst`.

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "tx_p" 71;
IO_PORT "tx_p" IO_TYPE=LVCMOS33 DRIVE=24;
IO_LOC "tx_m" 72;
IO_PORT "tx_m" IO_TYPE=LVCMOS33 DRIVE=24;
IO_LOC "beat" 42;
IO_PORT "beat" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "led_lock_n" 15;
IO_PORT "led_lock_n" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "led_beat_n" 16;
IO_PORT "led_beat_n" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
```

### Lint and simulation

```bash
# bash on WSL2
verilator --lint-only -Wall nlp_tx.v
verilator --binary --timing --top-module tb_nlp tb.v nlp_tx.v
./obj_dir/Vtb_nlp
```

`nlp_tx.v` gives 0 warnings. The inside of the PLL cannot be simulated (8-10), so only `nlp_tx` was run on a clock standing in for 60 MHz,
and the clocks between edges were counted (the testbench is `sim/01-link-pulse-tb.v`).

```text
Falling edge: width 6 clocks
Rising edge: 960000 clocks after the previous rising edge
Falling edge: width 6 clocks
Rising edge: 960000 clocks after the previous rising edge
Falling edge: width 6 clocks
beat toggles: 30720000 clocks after the previous toggle (link pulse 64)
beat toggles: 30720000 clocks after the previous toggle (link pulse 96)
Clocks with TX- at H: 0
```

One clock at 60 MHz is 16.67 ns, so 6 clocks are 100 ns, 960,000 clocks are 16 ms, and 30,720,000 clocks are 512 ms (calculated values).

## Synthesis and place-and-route

Same procedure as 8-4, with the device names from "the four commands" in 8-25. The clock given to place-and-route is the PLL output, 60 MHz. The programming step on line 4 was **not run**.

```bash
# bash on WSL2
yosys -p "read_verilog top_nlp_20k.v pll60.v nlp_tx.v; synth_gowin -family gw2a -top top_nlp_20k -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 60
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

| Item | Result |
| --- | --- |
| Resources used (nextpnr) | IOB 6 / 384, LUT4 82 / 20,736, ALU 46 / 15,552, DFF 30 / 15,552, **rPLL 1 / 2** |
| rPLL settings in `pnr.json` | `FCLKIN` 27.0, `IDIV_SEL` 8, `FBDIV_SEL` 19, `ODIV_SEL` 16 |
| Estimated maximum frequency of the 60 MHz clock | 346.50 MHz (PASS at 60.00 MHz) |
| Size of `top.fs` | 4,618,782 bytes |

### Building it with the Tang Nano 9K

<details><summary>Schematic, wiring diagram, pin table, PLL table, top level, constraints and synthesis results for the 9K (Fig. 6, Fig. 7)</summary>

On the 9K (8-2) the circuit and the board size (9×7 cm landscape) are the same, and the RJ45, R1, R2 and the white and green transmit wires use the same holes.
What differs is where the Tang Nano 9K goes, the pins used, and where the batteries sit (top right).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/16-ethernet-10base-t/circuit/01-link-pulse-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 6 With the 9K, IO32 and IO31 send via two resistors
parts:
  U1: tang-nano-9k 3,6
  R1: resistor 6.5,7 8.5,7 47
  R2: resistor 6.5,8.5 8.5,8.5 47
  J1:
    type: device
    at: 11.5,7.25
    label: RJ45 (105404)
    pins: [P2, P1, P3, P6]
  LA:
    type: device
    at: 8,3.5
    label: AD3 Logic
    pins: [DIO2, DIO0, DIO1, GND]
  SC:
    type: device
    at: 12,9.75
    label: AD3 Scope
    pins: [1-, 1+]
  G1: ground 4.5,9.75
  G2: ground 6.75,5
wires:
  - U1.IO31 -| 5.5,8.25
  - 5.5,8.25 -- 5.5,7 -- 5.75,7
  - 5.75,7 -- 6.5,7
  - U1.IO32 -| 6.25,8.5
  - 6.25,8.5 -- 6.5,8.5
  - J1.P2 -| 10.25,7
  - 10.25,7 -- 8.5,7
  - 8.5,8.5 -- 9.25,8.5
  - 9.25,8.5 -- 9.75,8.5
  - J1.P1 -| 9.75,8.5
  - U1.IO48 -| 4.5,7.75
  - LA.DIO2 -| 4.5,7.75
  - LA.DIO0 -| 5.75,7
  - LA.DIO1 -| 6.25,8.5
  - LA.GND -| 6.75,5
  - U1.GND -| 4.5,9.75
  - SC.1+ -| 9.25,8.5
  - SC.1- -| 10.25,7
notes:
  - text 4.5,10.75 small left: IO32 is tx_p (TX+), IO31 is tx_m (TX-), IO48 is beat
  - text 4.5,11.25 small left: Differential swing 1.70 V (3.3 V x 100 / 194, zero Rout)
```

</details>

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/16-ethernet-10base-t/perfboard/01-link-pulse-2.svg)

<details><summary>Figure source (perf fence)</summary>

```perf
# Perfboard wiring diagram (tommie-fence perf fence)
title: Fig. 7 Tang Nano 9K and transmitter (9x7 cm, part side)
board:
  size: 9x7cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
style:
  check: off
parts:
  U1: tang-nano-9k c11
  J1: sip8 h24 r90 105404 blue
  R2: resistor q24 t24 47
  R1: resistor q23 t23 47
  BAT:
    type: device
    at: ab30
    label: Bat 4.5V
    pins: + -
  D1: schottky ab22 ab18 1N5819
wires:
  - h24 -- q24 white
  - t24 -- x24 white
  - x24 -- x11 white
  - h23 -- q23 green
  - t23 -- w23 green
  - w23 -- w11 green
  # Battery: + goes through D1 to 5V (position 31, t11). - goes to GND (position 26, y11)
  - BAT.+ -- ab22 red
  - ab18 -- t18 red
  - t18 -- t11 red
  - y11 -- y13 black
  - y13 -- ac13 black
  - BAT.- -- ac13 black
notes:
  - mark u24 orange
  - mark u23 blue
  - text l-1 black: Orange dot (U24) is scope 1+ (TX+), blue dot (U23) is 1- (TX-)
unused: [J1.P3, J1.P4, J1.P5, J1.P6, J1.P7, J1.P8]
```

</details>

| Signal | 20K pin (header number) | 9K pin (header number) |
| --- | --- | --- |
| `tx_p` (TX+) | IO71 (23) | IO32 (27) |
| `tx_m` (TX−) | IO72 (24) | IO31 (28) |
| `beat` | IO42 (36) | IO48 (30) |
| `clk` (the board's 27 MHz) | 4 | 52 |
| `led_lock_n`, `led_beat_n` (board LEDs) | 15, 16 | 10, 11 |
| `5V` (battery +) | position 40 | position 31 |
| GND | position 39 (batteries), position 26 (measuring) | position 26 |

- Place the Tang Nano 9K with its USB-C to the left and its pins in rows 2 and 11 of columns C–Z (Fig. 7). The 9K has 9 pitches between its two rows of pins, and its 24 pins plus the overhang at both ends take 28 columns.
  The upper row 11 carries positions 48 to 25 from left to right, and **at the right end come IO48 (column U), IO49 (column V), IO31 (column W), IO32 (column X), GND (column Y) and 3V3 (column Z)**
- **Columns D–K of row 11 (IO86–IO79) are 1.8 V pins.** Connect nothing to them (8-5). Columns L–S (IO77–IO70) are shared with the HDMI connector and are not used either
- On the 9K the two transmit wires (columns W and X) are the rightmost signal pins. IO48 and IO49 inside the enclosure are kept for receiving (16-3) and for measuring.
  The 3V3 and GND pins (columns Z and Y) are outside the transmit pins, so when 16-3 feeds the receiver, its supply crosses the two transmit wires
- The batteries sit at the top right. The + goes into AB22, through D1 (AB22 is the anode, AB18 the cathode), left along row 18 (it crosses the two transmit wires in columns W and X, so use insulated wire),
  and down column T to `5V` (T11). The − goes into AC13, left along row 13 to Y13, and down column Y to GND (Y11).
  Rows 11–18 of column T carry the red battery wire, so the parts of 16-3 avoid this column
- The 9K `pll60.v` is the output of `gowin_pll -d "GW1NR-9 C6/I5" -i 27 -o 60 -m pll60 -f pll60.v` (`IDIV_SEL` 8, `FBDIV_SEL` 19, `ODIV_SEL` 8; the file is `sim/01-link-pulse-pll60.v`).
  The PFD range is 3–400 MHz (DS117, the GW1NR-9 datasheet), so the 3.0 MHz of 60 MHz sits on the lower limit here too

The table of `gowin_pll -d "GW1NR-9 C6/I5"` for the 9K. Only `ODIV_SEL` and VCO of 60, 100 and 120 MHz differ from the 20K table.

| Requested frequency | Frequency obtained | `IDIV_SEL` | `FBDIV_SEL` | `ODIV_SEL` | PFD | VCO |
| --- | --- | --- | --- | --- | --- | --- |
| 20 MHz | **20.25 MHz** | 3 | 2 | 32 | 6.75 MHz | 648 MHz |
| 40 MHz | **40.5 MHz** | 1 | 2 | 16 | 13.5 MHz | 648 MHz |
| 60 MHz | 60.000 MHz | 8 | 19 | 8 | 3.0 MHz | 480 MHz |
| 80 MHz | **81 MHz** | 0 | 2 | 8 | 27 MHz | 648 MHz |
| 100 MHz | **100.286 MHz** | 6 | 25 | 4 | 3.857 MHz | 401.14 MHz |
| 120 MHz | 120.000 MHz | 8 | 39 | 4 | 3.0 MHz | 480 MHz |

The 9K top level `top_nlp` (the file is `sim/01-link-pulse.v`). `nlp_tx` does not change by a single line.

```verilog
// Turn 27 MHz into 60 MHz with the PLL and send link pulses on IO32 (TX+) and IO31 (TX-)
module top_nlp (
    input  clk,        // pin 52. The board's 27 MHz
    output tx_p,       // IO32. Through R2 (47 Ω) to RJ45 pin 1
    output tx_m,       // IO31. Through R1 (47 Ω) to RJ45 pin 2
    output beat,       // IO48. Toggles every 32 link pulses. Line for measuring the interval
    output led_lock_n, // pin 10. Lights when the PLL is locked
    output led_beat_n  // pin 11. Shows the same as beat on an LED
);
    wire clk60;
    wire locked;
    reg  [1:0] rst_sync = 2'b11;   // pass locked through 2 FFs on 60 MHz before using it as reset

    pll60 pll (.clock_in(clk), .clock_out(clk60), .locked(locked));

    always @(posedge clk60)
        rst_sync <= {rst_sync[0], ~locked};

    nlp_tx nlp (.clk(clk60), .rst(rst_sync[1]), .tx_p(tx_p), .tx_m(tx_m), .beat(beat));

    assign led_lock_n = ~locked;
    assign led_beat_n = ~beat;
endmodule
```

The 9K constraint file (the file is `sim/01-link-pulse.cst`):

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "tx_p" 32;
IO_PORT "tx_p" IO_TYPE=LVCMOS33 DRIVE=24;
IO_LOC "tx_m" 31;
IO_PORT "tx_m" IO_TYPE=LVCMOS33 DRIVE=24;
IO_LOC "beat" 48;
IO_PORT "beat" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "led_lock_n" 10;
IO_PORT "led_lock_n" PULL_MODE=UP DRIVE=8;
IO_LOC "led_beat_n" 11;
IO_PORT "led_beat_n" PULL_MODE=UP DRIVE=8;
```

For the 9K, run synthesis and place-and-route with the device names changed.

```bash
# bash on WSL2
yosys -p "read_verilog top_nlp.v pll60.v nlp_tx.v; synth_gowin -top top_nlp -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=top.cst --freq 60
gowin_pack -d GW1N-9C -o top.fs pnr.json
openFPGALoader -b tangnano9k top.fs
```

| Item | Result |
| --- | --- |
| Resources used (nextpnr) | IOB 6 / 276, LUT4 82 / 8,640, ALU 46 / 6,480, DFF 30 / 6,480, **rPLL 1 / 2** |
| rPLL settings in `pnr.json` | `FCLKIN` 27.0, `IDIV_SEL` 8, `FBDIV_SEL` 19, `ODIV_SEL` 8 |
| Estimated maximum frequency of the 60 MHz clock | 144.68 MHz (PASS at 60.00 MHz) |

For the instrument settings and the values to check, read the pin and LED numbers through the table above (the logic analyzer's GND is Y11).

</details>

## Instrument settings

The instrument is the Analog Discovery 3. Pin H and L levels are viewed with Logic (3.3 V, 125 MS/s), and the differential waveform on the line with Scope (BNC adapter board, 1 MΩ, differential input).
Both signals are 10 MHz or less, within range.

| Item | Setting |
| --- | --- |
| Logic (width, Fig. 3) | DIO1 = IO71 (`tx_p`), DIO0 = IO72 (`tx_m`), GND = GND of the Tang Nano 20K (position 26). 125 MS/s (8 ns). Trigger on the rising edge of DIO1 |
| Logic (interval, Fig. 4) | DIO2 = IO42 (`beat`). 1 kS/s. Trigger on the rising edge of DIO2 |
| Scope ch1 (Fig. 5) | 1+ on the far end of R2 (TX+), 1− on the far end of R1 (TX−). GND not connected. 500 mV/div, 0 V one division from the bottom |
| Scope trigger and time base | Normal, ch1 rising 0.85 V. 100 ns/div |

- **Capture the width and the interval separately.** The AD3's Logic holds up to 32,768 samples per channel, so at 125 MS/s it captures 262 µs.
  Capturing the 16 ms interval in one shot would mean dropping to about 1 MS/s, where a 100 ns pulse falls between samples
- So the interval is measured with `beat`. `beat` toggles every 32 link pulses, so its period is 64 pulses = 1.024 s. The measured period divided by 64 is the interval

### Expected Logic screen

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/16-ethernet-10base-t/logic/01-link-pulse-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 Link pulse — only tx_p is H for 100 ns
device: ad3
time: 100ns/div
sample: 125MHz
signals:
  tx_p: dio1 pulse 300ns 100ns
  tx_m: dio0 low
cursors: [350ns, 450ns]
trigger: tx_p rising at 300ns
```

</details>

X1 (350 ns) is inside the pulse and X2 (450 ns) after the pulse has ended. ΔX (delta) = 100 ns is the same length as the pulse width.
At 125 MS/s, 100 ns is 12 or 13 samples, and the width can be read in 8 ns steps.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/16-ethernet-10base-t/logic/01-link-pulse-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 beat toggles every 32 pulses — period 1.024 s
device: ad3
time: 200ms/div
start: -200ms
sample: 1kHz
signals:
  beat: dio2 clock 0.9765625Hz
cursors: [256ms, 1.28s]
trigger: beat rising at 0s
```

</details>

The cursors are in the middle of H (256 ms after the rising edge), one period apart. ΔX is the period (1.024 s); divided by 64 it gives 16.0 ms.

### Expected Scope screen

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/16-ethernet-10base-t/scope/01-link-pulse.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 5 Link pulse on the line — 100 ns wide, 1.7 V
time: 100ns/div
trigger: ch1 rising 0.85V at -3div
ch1: {wave: pulse 62.5Hz 0.85V offset 0.85V duty 0.000625%, range: 500mV/div, position: -3div}
cursors: [0, 100ns]
measure: [vmax, vmin]
```

</details>

It is drawn as an ideal rectangle. The real pulse has rounded corners, and its swing is estimated to fall between 1.45 and 1.70 V (Schematic section; 1.7 V assumes zero output resistance).
The shape after the partner's pulse transformer (swinging negative before returning, 5-1) can only be seen on the router side.

## Values to check

Calculated values and tool values. Not measured on hardware.

| What | Value | Basis |
| --- | --- | --- |
| PLL output | 60.000 MHz (PFD 3.0 MHz, VCO 960 MHz; VCO 480 MHz on the 9K) | output of `gowin_pll` |
| Board LED (pin 15) | lights after the PLL locks | `led_lock_n = ~locked` |
| Board LED (pin 16) | blinks at about 1 Hz (toggles every 0.512 s) | `beat` |
| Link pulse width (ΔX of Fig. 3 and Fig. 5) | 100 ns (6 clocks) | "width 6 clocks" from the testbench |
| Link pulse interval | 16.0 ms (960,000 clocks). The standard is 16 ms ± 8 ms | the testbench, and ΔX of Fig. 4 ÷ 64 |
| Period of `beat` (ΔX of Fig. 4) | 1.024 s (1/ΔX is 0.977 Hz) | 30,720,000 clocks × 2 |
| Differential swing on the line (Vmax of Fig. 5) | 1.45–1.70 V (estimate) | 3.3 V × 100 ÷ (194 to 227) |
| LED of the router's LAN port | lights (10 Mb/s, half duplex) | parallel detection, after receiving link pulses for a while |
| Resources used (nextpnr) | LUT4 82, DFF 30, rPLL 1 / 2 (same on the 9K) | place-and-route output |

The real frequency and interval are off by the error (ppm) of the board's oscillator. Even when the router's LED lights, nothing arrives in this exercise (no frame is sent).

## When it does not work

Checking from the top down narrows the cause to one place.

1. **The pin-15 LED does not light** — the PLL is not locked. The PFD sits exactly on the lower limit, so suspect this first.
   If the LED lights after replacing `pll60.v` with the 20K `pll108.v` from 8-10 (PFD 27 MHz), the problem is the PLL setting.
   Another way to make 60 MHz in that case (make 180 MHz and use the divide-by-3 output `CLKOUTD3`, PFD 9 MHz) has not been tried in this exercise
2. **Pin 15 lights but pin 16 does not blink** — `nlp_tx` is not running. Look at the reset (`rst_sync`)
3. **Pin 16 blinks but the pulse of Fig. 3 does not appear on IO71** — check the pin numbers in the constraint file (they are FPGA pin numbers, 8-5)
4. **The pulse appears on IO71 but not at the far end of R2 (Fig. 5)** — check the resistors and the wiring to the RJ45. Check continuity of RJ45 pins 1 and 2 as in 5-1
5. **Fig. 5 appears but the router's LED does not light** — check for TX+ and TX− swapped (the pulse goes negative), the cable, and whether the partner's port accepts 10 Mb/s.
   If all of that is right and it still does not light, suspect too little swing and lower R1 and R2 to 33 Ω (the pin current rises, so keep the 24 mA setting)

## Verification by simulation (including items out of scope)

The files of the text and of the 9K subsection were run with Verilator 5.053, Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63, gowin_pack (Apicula 0.35.dev3) and `gowin_pll` (OSS CAD Suite).
They are in `sim/01-link-pulse-nlp.v` `sim/01-link-pulse-tb.v`; for the 20K `sim/01-link-pulse-20k.v` `sim/01-link-pulse-pll60-20k.v` `sim/01-link-pulse-20k.cst`;
for the 9K `sim/01-link-pulse.v` `sim/01-link-pulse-pll60.v` `sim/01-link-pulse.cst`.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| Lint (`nlp_tx.v`, `-Wall`) | 0 warnings | 0 (the warning about file name versus module name was turned off with `-Wno-DECLFILENAME`) | Agrees |
| Lint (top level together with `pll60.v`) | (not stated) | 3 warnings about unused outputs in `pll60.v`. Stops with MODMISSING because there is no `rPLL` model (same as 8-10) | Out of scope |
| Link pulse width | 100 ns | 6 clocks | Agrees |
| Link pulse interval | 16 ms | 960,000 clocks | Agrees |
| Interval between `beat` toggles | 512 ms | 30,720,000 clocks | Agrees |
| TX− goes H | never | 0 clocks | Agrees |
| `gowin_pll` table (GW2AR-18 C8/I7) | 6 rows | all 6 rows the same (2026-12-14) | Agrees |
| 20K synthesis (`-family gw2a`) | (not stated) | LUT1 15, LUT2 6, LUT3 1, LUT4 14, MUX2_LUT5 9, ALU 42, DFF 30 (DFFR 2, DFFRE 26, DFFS 2), rPLL 1 | Reference |
| 20K resources used (nextpnr, `GW2AR-LV18QN88C8/I7`) | IOB 6, LUT4 82, ALU 46, DFF 30, rPLL 1 / 2 | same | Agrees |
| 20K rPLL settings in `pnr.json` | `IDIV_SEL` 8, `FBDIV_SEL` 19, `ODIV_SEL` 16 | same | Agrees |
| 20K maximum frequency of the 60 MHz clock | 346.50 MHz | 346.50 MHz (PASS at 60.00 MHz; the same on two runs) | Agrees |
| 20K `top.fs` | 4,618,782 bytes | same | Agrees |
| `gowin_pll` table (GW1NR-9 C6/I5, 9K subsection) | 6 rows | all 6 rows the same | Agrees |
| 9K resources used (nextpnr) | IOB 6, LUT4 82, ALU 46, DFF 30, rPLL 1 / 2 | same | Agrees |
| 9K rPLL settings in `pnr.json` | `IDIV_SEL` 8, `FBDIV_SEL` 19, `ODIV_SEL` 8 | same | Agrees |
| 9K maximum frequency of the 60 MHz clock | 144.68 MHz | 144.68 MHz (PASS at 60.00 MHz) | Agrees |
| Differential swing on the line (zero output resistance) | 1.70 V | same circuit and values as the LTspice run of 05-etc 5-2 (1.701 V) | Checked in 5-2 |

Not checked: that 60 MHz actually comes out (the inside of the PLL cannot be simulated; `gowin_pll` lists the GW2AR-18 as "untested"), the pin output resistance and the swing on the line, that the router links, and the AD3 measurements.
That the 20K pins (IO71, IO72, IO42) have nothing on the board was only read from the text of Sipeed's schematic (v3921), not checked on a real board.

## Sources

The circuit carries over from 05-etc 5-2 the method of [kingyoPiyo/Pico-10BASE-T](https://github.com/kingyoPiyo/Pico-10BASE-T) (MIT License): sending directly through two 47 Ω resistors. The Verilog is original work.

- [10BASE-T FPGA interface on fpga4fun.com](https://www.fpga4fun.com/10BASE-T.html) — an earlier example of sending 10BASE-T from two FPGA pins. It makes the link pulse with a 20 MHz clock and a counter. This exercise reworks it from 60 MHz to suit the 27 MHz board
- [GW2AR series of FPGA Products Data Sheet (DS226)](https://cdn.gowinsemi.com.cn/DS226E.pdf) — the PLL ranges of the 20K (PFD 3–500 MHz, VCO 500–1250 MHz, 8-10) and the LVCMOS33 output drive strengths (4, 8, 12, 16, 24 mA, 8-17)
- [GW1NR series of FPGA Products Data Sheet (DS117)](http://cdn.gowinsemi.com.cn/DS117E.pdf) — the PLL ranges of the 9K (PFD 3–400 MHz, VCO 400–1200 MHz, CLKOUT 3.125–600 MHz) and the LVCMOS33 output drive strengths (4, 8, 12, 16, 24 mA)
- [Sipeed's Tang Nano 20K schematic (v3921)](https://dl.sipeed.com/shareURL/TANG/Nano_20K/2_Schematic) — what the header pins connect to on the board (the DDC pull-ups on IO52 and IO53, the WS2812 on IO79, the LCD backlight on IO49, the BL616 on IO75, IO76 and IO86, the audio on IO51 and IO54–IO56).
  The 20K clock (pin 4) and LEDs (pins 15–20) come from the constraint files of Sipeed's [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) (8-25)
- `gowin_pll` of [Apicula](https://github.com/YosysHQ/apicula) — the PLL settings. It holds a table with the same ranges as the datasheet
- [UNH-IOL 10BASE-T MAU test suite (v5.1)](https://www.iol.unh.edu/sites/default/files/testsuites/ethernet/CL14_MAU/MAU_Test_Suite_v5.1.pdf) — link pulse interval (16 ms ± 8 ms), transmit swing (2.2–2.8 V), and the swing a receiver accepts (585 mV–3.1 V). A test document quoting the values of clause 14 of IEEE 802.3; the standard itself was not read
- [DP83848C datasheet (Texas Instruments)](https://www.ti.com/lit/ds/symlink/dp83848c.pdf) — the accuracy a PHY requires of its reference clock (25 MHz ± 50 ppm) and the link pulse width (100 ns)
