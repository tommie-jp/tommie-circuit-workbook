---
book: fpga
chapter: 8
id: 8-10
title: Making a clock with the PLL
tier: 100
source: 自作
board: BB
device: FPGA
ja: b12dcee8ebc3e64b7835843147fb84854fbb9a4d
---

# 8-10 Making a clock with the PLL

> [!WARNING]
> **On a real Tang Nano 20K, only the frequencies counted inside the FPGA have been checked** (2026-12-16, "Results on hardware" below).
> Measuring the pin waveform with the AD3, the light of the LED, running from batteries and a real Tang Nano 9K have not been checked.
> The "Values to check" are calculated values and tool values, not values measured with the AD3.

The Tang Nano 20K has only a 27 MHz crystal. Other frequencies are made by the **PLL** inside the FPGA (a circuit that outputs the clock multiplied or divided by an integer). There are 2 PLLs (`rPLL: 1/2` in the nextpnr report).
To build with the Tang Nano 9K, open "Building it with the Tang Nano 9K" at the end of the exercise (8-2).

Make a **2 MHz square wave**. Dividing 27 MHz by an integer does not give 2 MHz (27 ÷ 2 = 13.5), so the PLL first makes 108 MHz (4 times), which is then divided by 54. 2 MHz is within the range of the breadboard (3 MHz or lower).

## Finding the PLL settings

The Gowin PLL (`rPLL`) sets its output with 3 division ratios. The 20K's FPGA (GW2AR-18) and the 9K's FPGA (GW1NR-9) use the same primitive name (`rPLL`) and the same parameter names; the usable ranges differ.

```text
CLKOUT = FCLKIN × (FBDIV_SEL + 1) ÷ (IDIV_SEL + 1)
VCO    = CLKOUT × ODIV_SEL
```

`IDIV_SEL` is the input divider, `FBDIV_SEL` the feedback divider (the multiplier) and `ODIV_SEL` the output divider. `VCO` is the frequency of the oscillator inside the PLL, and it must lie in a fixed range. The values are found with `gowin_pll` from the OSS CAD Suite (a tool of Apicula).

```bash
# bash on WSL2
gowin_pll -d "GW2AR-18 C8/I7" -i 27 -o 108 -f pll108.v -m pll108
```

`-d` is `GW2AR-18 C8/I7` from the `gowin_pll -l` list. The list marks this part "untested" (the authors of the tool have not tried it on hardware), but these settings gave 108 MHz on the 20K at hand ("Results on hardware" below). The `pll108.v` it writes is as follows (the file is `sim/10-pll-pll108-20k.v`).

```verilog
module pll108(
        input  clock_in,
        output clock_out,
        output locked
    );

    rPLL #(
        .FCLKIN("27.0"),
        .IDIV_SEL(0), // -> PFD = 27.0 MHz (range: 3-500 MHz)
        .FBDIV_SEL(3), // -> CLKOUT = 108.0 MHz (range: 3.90625-625 MHz)
        .ODIV_SEL(8) // -> VCO = 864.0 MHz (range: 500-1250 MHz)
    ) pll (.CLKOUTP(), .CLKOUTD(), .CLKOUTD3(), .RESET(1'b0), .RESET_P(1'b0), .CLKFB(1'b0), .FBDSEL(6'b0), .IDSEL(6'b0), .ODSEL(6'b0), .PSDA(4'b0), .DUTYDA(4'b0), .FDLY(4'b0),
        .CLKIN(clock_in), // 27.0 MHz
        .CLKOUT(clock_out), // 108.0 MHz
        .LOCK(locked)
    );

endmodule
```

- 108 MHz = 27 MHz × (3 + 1) ÷ (0 + 1), and the VCO is 108 × 8 = 864 MHz
- The `range` in the comments is the range the tool holds: input (PFD) 3–500 MHz, output (CLKOUT) 3.90625–625 MHz, VCO 500–1250 MHz
- `LOCK` (`locked`) becomes 1 when the PLL is stable

### Only some frequencies can be made (from 27 MHz with `gowin_pll`)

The results requested with `-d "GW2AR-18 C8/I7"` are listed below (produced on 2026-12-14 with `gowin_pll` from the OSS CAD Suite).

| Requested frequency | Frequency made | `IDIV_SEL` | `FBDIV_SEL` | `ODIV_SEL` | VCO |
| --- | --- | --- | --- | --- | --- |
| 54 MHz | 54.000 MHz | 0 | 1 | 16 | 864 MHz |
| 108 MHz | 108.000 MHz | 0 | 3 | 8 | 864 MHz |
| 100 MHz | **100.286 MHz** | 6 | 25 | 8 | 802.29 MHz |
| 50 MHz | **50.143 MHz** | 6 | 12 | 16 | 802.29 MHz |
| 2 MHz | **4.500 MHz** | 5 | 0 | 112 | 504 MHz |
| 600 MHz | **594.000 MHz** | 0 | 21 | 2 | 1188 MHz |

- **100 MHz cannot be made.** The nearest, 100.286 MHz, is off by 0.29 %, which matters for a UART baud rate and the like. Compare the requested value with the value made
- 2 MHz is below the lower limit of the PLL output (3.90625 MHz), and the tool returned 4.500 MHz. This is why the clock is made 108 MHz first and then divided

## Logic diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/plantuml/10-pll.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The PLL turns 27 MHz into 108 MHz, divided by 54 to 2 MHz on IO73. locked drives the LED

rectangle "pin 4\n27 MHz oscillator" as CLK
rectangle "rPLL\n× 4\n(pll108)" as PLL #FFF8E1
rectangle "div2m\ntoggles every 27 clocks\n(divide by 54)" as DIV #FFF8E1
rectangle "IO73\n2 MHz → AD3" as OUT
rectangle "pin 15\nboard LED (lit at 0)" as LED

CLK --> PLL : clock_in (27 MHz)
PLL --> DIV : clock_out (108 MHz)
PLL --> DIV : locked (inverted, as rst)
DIV --> OUT : out
PLL --> LED : locked (inverted)
@enduml
```

</details>

## Verilog

`pll108.v` is the `gowin_pll` output as it is. The new files are `div2m.v` and `top_pll.v`. These two are the same for the 9K and the 20K; only `pll108.v` and the constraint file change with the board.

```verilog
// Divide the 108 MHz clock by 54 to make 2 MHz (50 %). Toggle every 27 clocks
module div2m (
    input  clk,       // 108 MHz from the PLL
    input  rst,       // hold at 0 while 1 (the PLL's locked, inverted)
    output reg out
);
    reg [4:0] cnt;    // 0 to 26

    always @(posedge clk)
        if (rst) begin
            cnt <= 5'd0;
            out <= 1'b0;
        end else if (cnt == 5'd26) begin
            cnt <= 5'd0;
            out <= ~out;
        end else begin
            cnt <= cnt + 5'd1;
        end
endmodule
```

```verilog
// Turn 27 MHz into 108 MHz with the PLL and put out the 2 MHz from dividing by 54. locked goes to the board LED (lit at 0)
module top_pll (
    input  clk,        // pin 4 on the 20K. The board's 27 MHz
    output out_2m,     // IO73 on the 20K. Out to the breadboard, measured with the AD3
    output led_n       // pin 15 on the 20K. Lit once the PLL has locked
);
    wire clk108;
    wire locked;

    pll108 pll (.clock_in(clk), .clock_out(clk108), .locked(locked));

    div2m div (.clk(clk108), .rst(~locked), .out(out_2m));

    assign led_n = ~locked;
endmodule
```

- The output toggles every 27 clocks, so the period is 54 clocks. The half period is a whole number of clocks, so the duty cycle is 50 %.
  At 54 MHz the half period would be 13.5 clocks, which does not divide evenly. This is why 108 MHz was chosen
- `locked`, which changes independently of the clock, is connected to the reset of `div2m`. The circuit only puts out 2 MHz, so it is left as it is
- No button is used, so no wrapper (`top_*_20k`) to match the button polarity (the 20K reads 1 when pressed. 8-25) is needed

The constraint file `top.cst` has 3 entries: the clock, the LED and IO73 (the file is `sim/10-pll-20k.cst`).

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "out_2m" 73;
IO_PORT "out_2m" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "led_n" 15;
IO_PORT "led_n" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
```

### Lint and simulation

```bash
# bash on WSL2
verilator --lint-only -Wall div2m.v
```

`div2m.v` and `top_pll.v` give 0 warnings. With `pll108.v` added, warnings appear for the unconnected outputs (`CLKOUTP` and others) and unused parameters,
and the run stops with the error `Cannot find file containing module: 'rPLL'` (MODMISSING), because there is no model of `rPLL` (a Gowin primitive).
**The inside of the PLL cannot be simulated.** Only `div2m` is checked, run with a clock that stands for 108 MHz.

```verilog
// Run div2m with the 108 MHz clock and count the clocks between changes of out
module tb_div2m;
    reg clk = 1'b0;
    reg rst = 1'b1;
    wire out;
    integer n = 0;
    integer last = 0;
    integer toggles = 0;
    reg prev = 1'b0;

    div2m dut (.clk(clk), .rst(rst), .out(out));

    always #1 clk = ~clk;            // 1 period = 2 time units

    always @(posedge clk) begin
        n <= n + 1;
        prev <= out;
        if (out != prev && toggles < 6) begin
            $display("out=%b  %0d clocks since the last change", out, n - last);
            last <= n;
            toggles <= toggles + 1;
        end
    end

    initial begin
        #10 rst = 1'b0;
        #1000 $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_div2m tb.v div2m.v
./obj_dir/Vtb_div2m
```

```text
out=1  32 clocks since the last change
out=0  27 clocks since the last change
out=1  27 clocks since the last change
out=0  27 clocks since the last change
out=1  27 clocks since the last change
out=0  27 clocks since the last change
```

The first 32 include the wait for the reset; after that the output toggles every 27 clocks. At 108 MHz, 27 clocks are 250 ns, so the period is 500 ns and the frequency 2 MHz (calculated value).

## Synthesis and place-and-route

The same 3 steps as in 8-4 were run (programming not done). The part names follow "The 4 steps" in 8-25. The clock given to place-and-route is the PLL output, 108 MHz.

```bash
# bash on WSL2
yosys -p "read_verilog top_pll.v pll108.v div2m.v; synth_gowin -family gw2a -top top_pll -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 108
gowin_pack -d GW2A-18C -o top.fs pnr.json
```

| Item | Result (yosys 0.70+16, nextpnr-himbaechel 0.11.1-179) |
| --- | --- |
| cells in `stat` | rPLL 1, ALU 5, DFFR 5, DFFRE 1, LUT1 7, LUT4 2, MUX2_LUT5 3, MUX2_LUT6 1 |
| nextpnr utilization | IOB 3 / 66, LUT4 15 / 20,736, ALU 6 / 15,552, DFF 6 / 15,552, **rPLL 1 / 2** |
| rPLL settings in `pnr.json` | `FCLKIN` 27.0, `IDIV_SEL` 0, `FBDIV_SEL` 3, `ODIV_SEL` 8 |
| estimated maximum frequency for 108 MHz | 569.15 MHz (PASS at 108.00 MHz) |

- The rPLL in `pnr.json` held the 3 settings from `gowin_pll` as they were
- The cell counts are the same as on the 9K. What differs is `ODIV_SEL` (4 on the 9K) and the size of the FPGA (the denominators of the utilization)
- For the 27 MHz input (`pll.clock_in`), the nextpnr report only says `net was routed`. The words seen on the 9K, "routed with dedicated clock routing only" (`using global resources only`), do not appear
- PASS is an estimate after routing, and the maximum value changes when the run is repeated (8-4)

## Schematic

The connections are the same as in 8-3. Only IO73 is measured.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/10-pll-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 AD3 DIO0 reads the 2 MHz on Tang Nano 20K IO73
parts:
  AD:
    type: device
    at: 4,4
    label: AD3
    pins: [DIO0, DIO1, GND]
    turn: mirror
  U1: tang-nano-20k 8,6
  G1: ground 5.5,5
  G2: ground 10.5,5
wires:
  - AD.DIO0 -- U1.IO73
  - AD.GND -| 5.5,5
  - U1.GND39 -| 10.5,5
```

</details>

The board LED (pin 15) and the clock (pin 4) are connected on the board and do not come out to the header. `DIO1` is not used.
IO73 is a 3.3 V pin. All header pins of the 20K are 3.3 V (8-2).

## Parts

| Symbol | Part / value | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA board. Power and programming over USB-C (after programming it can also run on batteries) |
| — | Breadboard (half, 30 columns) | 1 | The board covers columns 10–29; the batteries and D<sub>1</sub> go in columns 1–9 on the left |
| — | Jumper wires | 7 | 3 for GND, 1 for IO73, 3 for the battery + |
| BAT | 3 AA batteries and a battery box (4.5 V) | 1 | Power for running away from the PC (8-3). Its leads plug into the breadboard |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | Stops the 5 V of USB from flowing into the batteries (8-3) |
| AD | Analog Discovery 3 | 1 | Logic measures IO73 |

The supply is **3.3 V**, not the default 5 V (the FPGA pins. 5 V destroys them. 0-3).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/10-pll-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 Wired as in 8-3, IO73 (i10) to DIO0, battery-ready
board: half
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
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, DIO1, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - -t30 -- -b30 black
  - AD.GND -- -b27 black
  - AD.DIO0 -- i10 green
```

</details>

- Placement and wire colors are the same as in Fig. 2 of 8-3 (`@ b10`). IO73 is header position 01 (column 10 of the lower rows, i10)
- The battery wiring is the same as "Running on batteries" in 8-3. D<sub>1</sub> blocks reverse current when USB and the batteries are connected at the same time. Programming needs USB-C, so the batteries are for running the board away from the PC after programming. Whether it runs when powered through the `5V` pin has not been checked
- 108 MHz exceeds the range (3 MHz or lower), so it is not put out on a pin (8-13)

### Building it with the Tang Nano 9K

<details><summary>Schematic, wiring diagram, pin table, PLL settings and synthesis results for the 9K (Fig. 5, Fig. 6)</summary>

On the 9K (8-2), placement and battery wiring are the same as in "Building it with the Tang Nano 9K" in 8-3 (`@ b10` on a full breadboard, with the batteries and the diode in columns 1–9 on the left). The 2 MHz goes out on IO38 (position 01).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/10-pll-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 5 AD3 DIO0 reads the 2 MHz on Tang Nano 9K IO38
parts:
  AD:
    type: device
    at: 1,3.8
    label: AD3
    pins: [DIO0, DIO1, GND]
    turn: mirror
  U1: tang-nano-9k 8,6
  G1: ground 3.5,4.8
  G2: ground 10.5,9.3
wires:
  - AD.DIO0 -| 5,3.24
  - U1.IO38 |- 5,3.24
  - AD.GND -| 3.5,4.8
  - U1.GND |- 10.5,8.74 -- 10.5,9.3
```

</details>

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/10-pll-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 6 Built with the Tang Nano 9K, IO38 (j10) to DIO0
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
    pins: [DIO0, DIO1, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
  - -t39 -- -b39 black
  - AD.GND -- -b13 black
  - AD.DIO0 -- j10 green
```

</details>

| Signal | 20K | 9K | 9K header |
| --- | --- | --- | --- |
| `clk` (27 MHz) | 4 | 52 | on the board (8-25) |
| `out_2m` | 73 (IO73) | 38 (IO38) | position 01 (column 10 of the lower rows, j10) |
| `led_n` | 15 | 10 | board LED (8-25. Lit at 0) |

The 9K constraint file is as follows (the file is `sim/10-pll.cst`).

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "out_2m" 38;
IO_PORT "out_2m" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "led_n" 10;
IO_PORT "led_n" PULL_MODE=UP DRIVE=8;
```

**The PLL settings change too.** The 9K's FPGA (GW1NR-9) has a VCO range of 400–1200 MHz (PFD 3–400 MHz, CLKOUT 3.125–600 MHz), which differs from the 20K's ranges.
Made with `gowin_pll -d "GW1NR-9 C6/I5" -i 27 -o 108 -f pll108.v -m pll108` (the list marks it "tested on TangNano9K Board"), `IDIV_SEL` 0 and `FBDIV_SEL` 3 stay the same and `ODIV_SEL` becomes 4 (VCO 432 MHz).
432 MHz is outside the 20K's VCO range (500–1250 MHz), so the 9K and 20K versions of `pll108.v` cannot be swapped. The file is `sim/10-pll-pll108.v`.
`top_pll.v` and `div2m.v` do not change.

Results requested from `gowin_pll` for the 9K:

| Requested frequency | Frequency made | `IDIV_SEL` | `FBDIV_SEL` | `ODIV_SEL` | VCO |
| --- | --- | --- | --- | --- | --- |
| 54 MHz | 54.000 MHz | 0 | 1 | 8 | 432 MHz |
| 108 MHz | 108.000 MHz | 0 | 3 | 4 | 432 MHz |
| 100 MHz | **100.286 MHz** | 6 | 25 | 4 | 401.14 MHz |
| 50 MHz | **50.143 MHz** | 6 | 12 | 8 | 401.14 MHz |
| 2 MHz | **3.375 MHz** | 7 | 0 | 128 | 432 MHz |
| 600 MHz | **594.000 MHz** | 0 | 21 | 2 | 1188 MHz |

For the 9K, synthesis and place-and-route are run with the part names changed.

```bash
# bash on WSL2
yosys -p "read_verilog top_pll.v pll108.v div2m.v; synth_gowin -top top_pll -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=top.cst --freq 108
gowin_pack -d GW1N-9C -o top.fs pnr.json
```

| Item | 9K result (yosys 0.70+16, nextpnr 0.11.1-179) |
| --- | --- |
| cells in `stat` | the same as the 20K (rPLL 1, ALU 5, DFFR 5, DFFRE 1, LUT1 7, LUT4 2, MUX2_LUT5 3, MUX2_LUT6 1) |
| nextpnr utilization | IOB 3 / 71, LUT4 15 / 8,640, ALU 6 / 6,480, DFF 6 / 6,480, **rPLL 1 / 2** |
| rPLL settings in `pnr.json` | `FCLKIN` 27.0, `IDIV_SEL` 0, `FBDIV_SEL` 3, `ODIV_SEL` 4 |
| estimated maximum frequency for 108 MHz | 245.88 MHz (PASS at 108.00 MHz) |

- The 27 MHz input (`pll.clock_in`) was routed with dedicated clock routing only (nextpnr report)
- **`IO79`–`IO86` (BANK3) in the right-hand row are 1.8 V**, so they are not used for the lines measured in this book (0-3). IO38 is 3.3 V
- The board name is `tangnano9k` (`openFPGALoader -b tangnano9k`. Not run)

</details>

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO0. DIO at 3.3 V. Common GND (0-4) |
| Time base | 500 ns/div (window 5 µs). Several periods fit |
| Sampling | 50 MS/s. 12 samples in the fastest change (half period 250 ns) |
| Trigger | rising edge of DIO0 |

## Expected Logic screen

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/logic/10-pll.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 IO73, 500 ns square wave, H and L 250 ns each
device: ad3
time: 500ns/div
start: -500ns
sample: 50MHz
signals:
  out_2m: dio0 clock 2MHz
cursors: [250ns, 750ns]
trigger: out_2m rising at 0s
```

</details>

The cursors are in the middle of H (250 ns after the rising edge), one period apart. ΔX (Δ is delta) is the period and 1/ΔX the frequency.

## Values to check

Calculated values and tool values. Not measured with the AD3.

| Item | Value to check | Where it comes from |
| --- | --- | --- |
| PLL output | 108 MHz (27 MHz × 4) | `gowin_pll` output |
| `IDIV_SEL`, `FBDIV_SEL`, `ODIV_SEL` | 0, 3, 8 | (same) |
| VCO | 864 MHz (inside 500–1250 MHz) | (same) |
| period of the 2 MHz (ΔX) | 500 ns (calculated value) | 27 clocks × 2 ÷ 108 MHz |
| frequency (1/ΔX) | 2.000 MHz (rough guide) | (same). In practice it is off by the crystal's error (ppm) |
| width of H | 250 ns (rough guide) | 27 clocks ÷ 108 MHz |
| board LED | lights after the PLL locks (rough guide) | `led_n = ~locked` |
| nextpnr utilization | rPLL 1 / 2, LUT4 15, DFF 6 | place-and-route output |

When it is measured with the AD3, add ΔX. At 50 MS/s the step is 20 ns, so seeing the frequency error in ppm needs a measurement over a long interval (5-12, 12-4).

## Verification by simulation (including items out of scope)

The files in the text were run again with Verilator 5.042, Yosys 0.70+16, nextpnr-himbaechel 0.11.1-179, gowin_pack and `gowin_pll`. The files are `sim/10-pll-div2m.v` `sim/10-pll.v` `sim/10-pll-pll108-20k.v` `sim/10-pll-20k.cst` `sim/10-pll-tb.v` (for the 9K, `sim/10-pll-pll108.v` `sim/10-pll.cst`).

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (`div2m.v`, `-Wall`) | 0 warnings | 0 | Agrees |
| lint (`top_pll.v pll108.v div2m.v`) | warnings for unconnected outputs in `pll108.v` | 3 PINCONNECTEMPTY. Stops with the MODMISSING error, as there is no `rPLL` model | Agrees |
| changes of `div2m` | 32 clocks, then every 27 clocks | the same | Agrees |
| PLL settings (27 MHz × 4 = 108 MHz, VCO 864 MHz) | IDIV 0, FBDIV 3, ODIV 8 | checked with the equation (27 × (3 + 1) ÷ (0 + 1) = 108, 108 × 8 = 864) | Agrees |
| `gowin_pll` table (`GW2AR-18 C8/I7`, 54, 108, 100, 50, 2, 600 MHz) | frequency made and IDIV, FBDIV, ODIV, VCO | all 6 rows the same (including 100.286, 50.143, 4.500, 594.000 MHz. 2026-12-14) | Agrees |
| 20K synthesis (`-family gw2a`) | rPLL 1, ALU 5, DFFR 5, DFFRE 1, LUT1 7, LUT4 2, MUX2_LUT5 3, MUX2_LUT6 1 | the same (0.70+16) | Agrees |
| 20K nextpnr utilization (`GW2AR-LV18QN88C8/I7`) | IOB 3 / 66, LUT4 15 / 20,736, ALU 6 / 15,552, DFF 6 / 15,552, rPLL 1 / 2 | the same | Agrees |
| 20K rPLL settings in `pnr.json` | `FCLKIN` 27.0, `IDIV_SEL` 0, `FBDIV_SEL` 3, `ODIV_SEL` 8 | the same | Agrees |
| 20K routing of `pll.clock_in` | `net was routed` | `'pll.clock_in' net was routed.` | Agrees |
| 20K maximum frequency for 108 MHz | 569.15 MHz (PASS at 108.00 MHz) | 569.15 MHz (621.50 MHz estimated before routing) | Agrees |
| 20K size of `top.fs` | (not stated) | 1,360 lines, 4,618,824 bytes | Passed |
| 9K `gowin_pll` table (`GW1NR-9 C6/I5`) | the 6 rows in the 9K subsection | all 6 rows the same (including 100.286, 50.143, 3.375, 594.000 MHz) | Agrees |
| 9K synthesis and place-and-route (`GW1NR-LV9QN88PC6/I5`) | same cell counts as the 20K, IOB 3 / 71, LUT4 15 / 8,640, ALU 6 / 6,480, DFF 6 / 6,480, rPLL 1 / 2, `ODIV_SEL` 4 | the same | Agrees |
| 9K routing of `pll.clock_in` | routed with dedicated clock routing only | `net was routed using global resources only` | Agrees |
| 9K maximum frequency for 108 MHz | 245.88 MHz (PASS at 108.00 MHz) | 245.88 MHz | Agrees |
| 9K size of `top.fs` | (not stated) | 2,069,362 bytes | Agrees |

The inside of the PLL cannot be simulated, so whether 108 MHz actually comes out is checked on hardware.

## Results on hardware

On 2026-12-16 the automatic hardware test ([`tests/fpga-hw/`](../../../tests/fpga-hw/README.md) (in Japanese), `npm run fpga:hw -- 8-10`) was run on a Tang Nano 20K.
The `top_pll` of the text and a second PLL with the same settings were put in the FPGA, and the clocks that came out were counted against the board's 27 MHz, 1 second at a time.

| Where to look | Expected | Hardware |
| --- | --- | --- |
| PLL output | 108 MHz | 108,000,000 Hz |
| `top_pll` output | 2 MHz | 2,000,000 Hz |
| `locked` | stays high | stayed high (dropped 0 times) |
| width of H and L of the 2 MHz (counted with the 108 MHz of the second PLL, 2026-12-17) | 27 clocks (250 ns) | always 27 clocks, both H and L, over 12 reprogrammings |
| Broken on purpose: 4 times changed to 3 times | 81 MHz, 1.5 MHz | 81,000,000 Hz, 1,500,000 Hz (the test failed) |

**The numbers come out round because the 27 MHz crystal was taken as exact.** The PLL output is a whole multiple of the same crystal, so if the crystal is off, both are off together and this way of counting cannot show it.
Separately, 1 second counted with the board's 27 MHz was compared with the time of a time server (NTP) for about 10 minutes (2026-12-17). The difference was within 5 ppm (the one board at hand, room temperature).

The widths of H and L were counted after waiting about 1 ms from the rise of `locked`. Without the wait, waves of 23 to 28 clocks were sometimes mixed in. **Right after programming, the width of the PLL output is irregular.**

Not checked: the pin waveform (the AD3 measurement), and the light of the LED.

## Sources

Original work.

- PLL settings and ranges (20K: PFD 3–500 MHz, CLKOUT 3.90625–625 MHz, VCO 500–1250 MHz. 9K: PFD 3–400 MHz, CLKOUT 3.125–600 MHz, VCO 400–1200 MHz), and the list marking `GW2AR-18 C8/I7` "untested" and `GW1NR-9 C6/I5` as tested on the TangNano9K:
  output of `gowin_pll` (a tool of [Apicula](https://github.com/YosysHQ/apicula)) in the OSS CAD Suite. The 20K ranges agree with Table 3-20 of Gowin's [GW2AR series of FPGA Products Data Sheet (DS226)](https://cdn.gowinsemi.com.cn/DS226E.pdf) (DS226-2.7E) (column C8/I7: PFD 3–500 MHz, VCO 500–1250 MHz, output 3.90625–625 MHz). **The 9K ranges are not checked against Gowin documents**
- Meaning of the `rPLL` parameters (`IDIV_SEL`, `FBDIV_SEL`, `ODIV_SEL`, with `ODIV_SEL` taking 2, 4, 8, 16 … 128): comments in yosys `share/yosys/gowin/cells_sim.v`
- That there are 2 PLLs: `rPLL: 1/2` from nextpnr (both the 20K and the 9K). For the 9K it is also in the table in 8-2 (Sipeed's [Tang Nano 9K page](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html))
- Tang Nano 20K pinout: Sipeed's [Tang Nano 20K page](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
