---
book: fpga
chapter: 8
id: 8-13
title: Signals to the breadboard stay at 3 MHz or below — divide a fast clock before taking it out
tier: 100
source: 自作
board: BB
device: FPGA
ja: b08ac1d081166b70ede526f186fbaeef6e62b40e
---

# 8-13 Signals to the breadboard stay at 3 MHz or below — divide a fast clock before taking it out

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog was run in Verilator to check the values, and synthesis, place-and-route and bitstream generation
> were run on a PC. Programming and the measurement with the AD3 have not been run.
> The "Values to check" are calculated values and simulation values, not measured values.

The clock inside the Tang Nano 9K is 27 MHz, and with the PLL of 8-10 it can be 108 MHz.
Inside the FPGA, logic runs at this speed. But **a signal taken out to the breadboard and measured with the AD3 stays at 3 MHz or below**.
This is the rule for the exercises up to the Introductory tier of this book. The reason: within the stray capacitance of the breadboard and the bandwidth of the AD3 oscilloscope (9 MHz),
you measure what you built (the "tiers and frequencies" section of `.claude/skills/workbook-writing/SKILL.md`).

A signal for a pin is made by **dividing** a fast clock. This exercise makes three from 27 MHz: 3 MHz, 1 MHz and 100 kHz.

## Frequencies you can take out

Dividing 27 MHz by N gives a period of N clocks and a frequency of 27 MHz ÷ N. To be 3 MHz or below, N ≥ 9.

| N | Frequency | Clocks of H and L | Duty cycle |
| --- | --- | --- | --- |
| 9 | 3 MHz | H 4, L 5 | 44.4 % |
| 10 | 2.7 MHz | H 5, L 5 | 50 % |
| 18 | 1.5 MHz | H 9, L 9 | 50 % |
| 27 | 1 MHz | H 13, L 14 | 48.1 % |
| 54 | 500 kHz | H 27, L 27 | 50 % |
| 270 | 100 kHz | H 135, L 135 | 50 % |

- **With an odd N, H and L are not the same length.** One clock cannot be halved, so one side is a clock longer.
  3 MHz (N = 9) is H for 4 clocks (148 ns) and L for 5 clocks (185 ns)
- Taking 27 MHz straight to a pin, the Logic sampling (the AD3 limit is 125 MS/s) gets only 4.6 samples per period (125 ÷ 27 = 4.63, calculated value).
  The guide of `instrument-screen` is sampling at 4 times the fastest change or more. Here H and L each get only one sample per period
- 108 MHz is beyond the limit (125 ÷ 108 = 1.2 samples). Do not take the 108 MHz PLL output (8-10) to a pin. Divide it and use that

## Logic diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/plantuml/13-divide-for-breadboard.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The 27 MHz clock is used only inside the FPGA, and three counters divide it for the pins

rectangle "Pin 52\n27 MHz oscillator" as CLK
rectangle "clkdiv N = 9" as D1 #FFF8E1
rectangle "clkdiv N = 27" as D2 #FFF8E1
rectangle "clkdiv N = 270" as D3 #FFF8E1
rectangle "IO38\n3 MHz" as O1
rectangle "IO37\n1 MHz" as O2
rectangle "IO36\n100 kHz" as O3

CLK --> D1
CLK --> D2
CLK --> D3
D1 --> O1
D2 --> O2
D3 --> O3
@enduml
```

</details>

The three `clkdiv` are counters that all run on the 27 MHz clock (`clk`), and each output is an FF output as it is.
**Do not use a divided signal as the clock of other logic.** Only take it to a pin (2-17).

## Verilog

```verilog
// Outputs a square wave of the clock divided by N. The counter counts from 0 to N - 1 and is 1 only for the first N / 2 clocks
module clkdiv #(
    parameter N = 9
) (
    input      clk,
    input      rst,
    output reg out
);
    localparam W = $clog2(N);
    localparam [W-1:0] LAST = N[W-1:0] - 1'b1;
    localparam [W-1:0] HIGH = N[W-1:0] / 2;     // number of clocks at 1 (rounded down if N is odd)

    reg  [W-1:0] cnt;
    wire [W-1:0] nxt = (cnt == LAST) ? {W{1'b0}} : cnt + 1'b1;

    always @(posedge clk)
        if (rst) begin
            cnt <= {W{1'b0}};
            out <= 1'b1;
        end else begin
            cnt <= nxt;
            out <= (nxt < HIGH);                // decided by the next counter value (out is an FF output)
        end
endmodule
```

```verilog
// Divides 27 MHz and outputs 3 signals at frequencies fit for the breadboard (3 MHz or below)
module top_div (
    input  clk,        // pin 52. The board's 27 MHz
    input  rst_n,      // pin 4. Board push button (0 when pressed)
    output out_3m,     // IO38. 27 MHz ÷ 9   = 3 MHz
    output out_1m,     // IO37. 27 MHz ÷ 27  = 1 MHz
    output out_100k    // IO36. 27 MHz ÷ 270 = 100 kHz
);
    wire rst = ~rst_n;

    clkdiv #(.N(9))   d3m   (.clk(clk), .rst(rst), .out(out_3m));
    clkdiv #(.N(27))  d1m   (.clk(clk), .rst(rst), .out(out_1m));
    clkdiv #(.N(270)) d100k (.clk(clk), .rst(rst), .out(out_100k));
endmodule
```

- `out` is decided from `nxt` (the next counter value) and put into an FF. If the comparison of the counter value (`cnt < HIGH`) went straight to a pin,
  a glitch could appear at the moment the counter digits change. Only FF outputs go out
- During reset `out` is 1, and it starts H at counter 0. The rising edges of the three outputs line up when the reset is released
- `HIGH` is `N / 2` (rounded down), so with an odd N, H is shorter. For 50 %, use an even N

The constraints file `top.cst` has 5 pairs: the clock, the reset and the three outputs.

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "out_3m" 38;
IO_PORT "out_3m" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "out_1m" 37;
IO_PORT "out_1m" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "out_100k" 36;
IO_PORT "out_100k" IO_TYPE=LVCMOS33 DRIVE=8;
```

```bash
# bash on WSL2
verilator --lint-only -Wall top_div.v clkdiv.v
```

The lint gives 0 warnings.

## Run it (simulation)

Count the clocks one by one and total the clocks of H and L over 2700 clocks (10 times 270 clocks. 270 is the least common multiple of the three periods 9, 27 and 270).

```verilog
// runs with 1 clock = 2 time units instead of 27 MHz, and counts the clocks of H and L of out_3m, out_1m and out_100k
module tb_div;
    reg clk = 1'b0;
    reg rst_n = 1'b0;
    wire out_3m, out_1m, out_100k;
    integer n = 0;
    integer h3 = 0, l3 = 0, h1 = 0, l1 = 0, hk = 0, lk = 0;

    top_div dut (.clk(clk), .rst_n(rst_n), .out_3m(out_3m), .out_1m(out_1m), .out_100k(out_100k));

    always #1 clk = ~clk;

    always @(posedge clk) if (rst_n) begin
        if (out_3m)   h3 = h3 + 1; else l3 = l3 + 1;
        if (out_1m)   h1 = h1 + 1; else l1 = l1 + 1;
        if (out_100k) hk = hk + 1; else lk = lk + 1;
        n = n + 1;
    end

    initial begin
        #10 rst_n = 1'b1;
        // count 2700 clocks = 10 times 270 clocks (the least common multiple of the 3 periods 9, 27, 270)
        wait (n == 2700);
        $display("out_3m   : H %0d clocks, L %0d clocks (total of 2700 clocks)", h3, l3);
        $display("out_1m   : H %0d clocks, L %0d clocks", h1, l1);
        $display("out_100k : H %0d clocks, L %0d clocks", hk, lk);
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_div tb.v top_div.v clkdiv.v
./obj_dir/Vtb_div
```

```text
out_3m   : H 1200 clocks, L 1500 clocks (total of 2700 clocks)
out_1m   : H 1300 clocks, L 1400 clocks
out_100k : H 1350 clocks, L 1350 clocks
```

- 3 MHz is 300 periods, H 4 and L 5 per period (1200 ÷ 300 = 4, 1500 ÷ 300 = 5). 1 MHz is 100 periods, H 13 and L 14. 100 kHz is 10 periods, H 135 and L 135
- These match the clocks of H and L in the table above

## Synthesis and place-and-route

The same three steps as 8-4 were run (programming not run).

```bash
# bash on WSL2
yosys -p "read_verilog top_div.v clkdiv.v; synth_gowin -top top_div -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=top.cst --freq 27
gowin_pack -d GW1N-9C -o top.fs pnr.json
```

| Where to look | yosys 0.33 | yosys 0.69+274 |
| --- | --- | --- |
| LUT (LUT1–4) | 56 | 33 |
| MUX2_LUT | 4 | 12 |
| ALU | 32 | 30 |
| FF | 21 | 21 |
| LUT4 of nextpnr (LUT + ALU) | 98 / 8,640 | 75 / 8,640 |
| Estimated maximum frequency (nextpnr) | 151.38 MHz (PASS at 27 MHz) | 222.22 MHz (PASS at 27 MHz) |

There are 21 FFs: the counters of 4 + 5 + 9 bits and the 3 output FFs (4 + 5 + 9 + 3 = 21, independent of the version).

### Taking 27 MHz straight to a pin

The tools also passed a circuit with only `assign out_raw = clk;` (`top_raw`).

| Circuit | Result |
| --- | --- |
| `top_raw` (27 MHz straight to a pin) | synthesis, place-and-route and bitstream generation all **passed with no error** (IOB 2 / 276, `.fs` 2,069,320 characters) |

**The tools do not stop you from taking a signal that is too fast to the breadboard.** As with the 1.8 V pins of 8-5, you watch it yourself.
Before taking a signal to a pin, check in `top.v` that the signal sent out by `assign` is not the 27 MHz clock itself.

## Schematic

The connection is the same as in 8-3. This exercise measures the three lines IO38, IO37 and IO36.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/13-divide-for-breadboard.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 AD3 DIO0-DIO2 read IO38, IO37, IO36, GND shared
parts:
  AD:
    type: device
    at: 1,3.8
    label: AD3
    pins: [DIO0, DIO1, DIO2, GND]
    turn: mirror
  U1: tang-nano-9k 8,6
  G1: ground 3.5,5
  G2: ground 10.5,9.3
wires:
  - AD.DIO0 -| 5,3.24
  - U1.IO38 |- 5,3.24
  - AD.DIO1 -| 5.5,3.49
  - U1.IO37 |- 5.5,3.49
  - AD.DIO2 -| 6,3.74
  - U1.IO36 |- 6,3.74
  - AD.GND -| 3.5,5
  - U1.GND |- 10.5,8.74 -- 10.5,9.3
```

</details>

- The 27 MHz clock (pin 52) and the reset push button (pin 4) are connected to the FPGA on the board

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 9K (GW1NR-9) | 1 | The FPGA board. Power and programming from USB-C (after programming it can also run on batteries) |
| — | Breadboard (full, 63 columns) | 1 | |
| — | Jumper wires | 9 | 3 for GND, 3 for DIO, 3 for the battery + |
| BAT | 3 AA batteries and a battery box (4.5 V) | 1 | The power supply when running away from the PC (8-3). Insert its leads into the breadboard |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | Stops the USB 5 V from flowing into the batteries (8-3) |
| AD | Analog Discovery 3 | 1 | Logic measures IO38, IO37 and IO36 |

The supply is **3.3 V** (the FPGA pins), not the book's default 5 V, because 5 V on an FPGA pin destroys it (0-3).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/13-divide-for-breadboard-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 Wired as in 8-3, j1-j3 to DIO0-DIO2, battery-ready
board: full
parts:
  U1: tang-nano-9k @ b1
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  D1: schottky c28 c31 1N5819 cap=below:1,0
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, DIO1, DIO2, GND]
wires:
  - BAT.+ -- a28 red
  - BAT.- -- -t29 black
  - a31 -- +t31 red
  - +t18 -- a18 red
  - a23 -- -t23 black
  - -t32 -- -b32 black
  - AD.GND -- -b29 black
  - AD.DIO0 -- j1 green
  - AD.DIO1 -- j2 yellow
  - AD.DIO2 -- j3 orange
```

</details>

- The placement and wire colors are the same as in 8-3. IO38, IO37 and IO36 are pins 1, 2 and 3, in columns 1, 2 and 3 of the lower row
- The battery wiring is the same as "Running on batteries" in 8-3. D<sub>1</sub> stops reverse current when USB and the batteries are connected at the same time. Programming needs USB-C, so the batteries are for running away from the PC after programming. Whether it runs on power fed into the `5V` pin has not been checked
- The signals are 3 MHz or below. Shorter wires are better

### Building it with the Tang Nano 20K

The placement and the battery wiring are the same as Fig. 3 of 8-3 (`@ b10`, the batteries and the diode in columns 1–9 on the left). The three outputs go to header pins 1–3, the same as on the 9K, and DIO0–DIO2 are taken from row i.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/13-divide-for-breadboard-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 4 With the Tang Nano 20K, to pins 1-3 (IO73-IO75)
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
    pins: [DIO0, DIO1, DIO2, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - -t30 -- -b30 black
  - AD.GND -- -b27 black
  - AD.DIO0 -- i10 green
  - AD.DIO1 -- i11 yellow
  - AD.DIO2 -- i12 orange
```

</details>

| Signal | 9K pin (header number) | 20K pin (header number) |
| --- | --- | --- |
| `out_3m` | IO38 (pin 1) | IO73 (pin 1) |
| `out_1m` | IO37 (pin 2) | IO74 (pin 2) |
| `out_100k` | IO36 (pin 3) | IO75 (pin 3) |
| `clk` (the board's 27 MHz) | 52 | 4 |
| Reset push button | 4 (`rst_n`, 0 when pressed) | 88 (`rst`, 1 when pressed) |

The lines that change in the 20K constraints file are these (the whole file is `sim/13-divide-for-breadboard-20k.cst`).

```text
IO_LOC "clk" 4;
IO_LOC "rst" 88;
IO_PORT "rst" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "out_3m" 73;
IO_LOC "out_1m" 74;
IO_LOC "out_100k" 75;
```

- The 20K button gives 1 when pressed, so the top level names the reset input `rst` and drops the NOT of `~rst_n` (8-25). `clkdiv` does not change by a single line. The top level is `sim/13-divide-for-breadboard-20k.v` (`top_div_20k`)
- Header pins 6 and 7 of the 20K (IO15, IO16) are shared with the board LEDs, so avoid them when adding a fourth output or more, and use pin 4 (IO85), pin 5 (IO77) and pin 8 (IO27) in that order

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO0–DIO2. The DIO is 3.3 V. Share GND (0-4) |
| Time base | 200 ns/div (2 µs window). 6 periods of 3 MHz and 2 periods of 1 MHz fit |
| Sampling | 100 MS/s. 14 samples within H of 3 MHz (148 ns) |
| Trigger | rising edge of DIO0 (3 MHz) |

## Expected Logic screen

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/logic/13-divide-for-breadboard.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 5 3 MHz, 1 MHz, 100 kHz from 27 MHz, edges aligned
device: ad3
time: 200ns/div
start: -200ns
sample: 100MHz
signals:
  out_3m:   dio0 clock 3MHz duty 44%
  out_1m:   dio1 clock 1MHz duty 48%
  out_100k: dio2 clock 100kHz
cursors: [74ns, 1.074us]
trigger: out_3m rising at 0s
```

</details>

- The three signals rise together on the clock where the reset is released (t = 0). The screen is triggered on this rising edge
- The cursors are inside H (74 ns after the rising edge) and 1 µs after that. ΔX (delta X) is 1 µs and 1/ΔX is 1 MHz
- 3 MHz shows 3 periods in 1 µs, and 100 kHz stays H within this window. To see the 10 µs period of 100 kHz, make the window 20 µs (2 µs/div) or more

## Values to check

Calculated values and simulation values. Not measured on hardware.

| Item | Value to check | Where it comes from |
| --- | --- | --- |
| Period and frequency of IO38 | 333 ns, 3.000 MHz (rough guide) | 27 MHz ÷ 9 (calculated value). In practice off by the crystal error (ppm) |
| H and L of IO38 | 148 ns, 185 ns (rough guide. Duty cycle 44.4 %) | 4 clocks, 5 clocks ÷ 27 MHz (calculated value) |
| Period of IO37 | 1.000 µs (rough guide) | 27 clocks ÷ 27 MHz (calculated value) |
| H and L of IO37 | 481 ns, 519 ns (rough guide) | 13 clocks, 14 clocks (calculated value. 13 and 14 checked in simulation) |
| Period of IO36 | 10.00 µs (rough guide) | 270 clocks ÷ 27 MHz (calculated value) |
| Offset between the three rising edges | 0 (aligned. Rough guide) | during reset all three are 1, and they start counting together on the clock of release |
| Amount used | LUT4 98 (0.33) / 75 (0.69), FF 21, IOB 5 | nextpnr |

When measured on hardware, add the width of H of 3 MHz (expected 148 ns). The ΔX reading (3 periods in the 1 µs window) can be checked in the 10 ns steps of 100 MS/s.
Taking 27 MHz (or 108 MHz) to a pin and measuring it is outside the scope of this book, and belongs in a separate exercise.

## Verification by simulation

The `clkdiv.v`, `top_div.v` and `tb_div.v` of the text were run again with Verilator 5.042, Yosys 0.33, Yosys 0.70+16, nextpnr-himbaechel 0.11.1-63 and gowin_pack.
The files are `sim/13-divide-for-breadboard-clkdiv.v` `sim/13-divide-for-breadboard.v`
`sim/13-divide-for-breadboard-tb.v` `sim/13-divide-for-breadboard-raw.v` (`top_raw`).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | 0 warnings | 0 | Agrees |
| H and L of `out_3m` (2700 clocks) | 1200, 1500 | same | Agrees |
| H and L of `out_1m` | 1300, 1400 | same | Agrees |
| H and L of `out_100k` | 1350, 1350 | same | Agrees |
| Synthesis (0.33) | LUT 56, MUX2_LUT 4, ALU 32, FF 21 | same (DFFR 18, DFFS 3) | Agrees |
| `top_raw` (27 MHz straight to a pin) | synthesis passes | passed (IBUF 1, OBUF 1) | Agrees |
| Synthesis (0.70+16) | LUT 33, MUX2_LUT 12, ALU 30, FF 21 | same | Agrees |
| nextpnr (`json` of 0.33) | LUT4 98, 151.38 MHz (PASS at 27 MHz) | same (ALU 42, DFF 21, IOB 5) | Agrees |
| nextpnr (`json` of 0.70+16) | LUT4 75, 222.22 MHz | same | Agrees |
| Place-and-route and bitstream of `top_raw` | no error, IOB 2 / 276, `.fs` 2,069,320 | same (`No Fmax available` with both versions) | Agrees |
| Synthesis and place-and-route for the 20K (`sim/13-divide-for-breadboard-20k.v`, `-20k.cst`, `synth_gowin -family gw2a`, `GW2AR-LV18QN88C8/I7`, `gowin_pack -d GW2A-18C`) | passes | passed (0.70+16. Lint 0 apart from `DECLFILENAME`. LUT4 74, ALU 42, DFF 21, IOB 5, 416.84 MHz, PASS at 27 MHz, `.fs` 4,618,782 characters) | Agrees |

The numbers of the 0.69+274 column in the text were the same with the 0.70+16 used here. No numbers are left unchecked (programming and measurement of the 20K have not been run).

## Sources

Original work.

- The 3 MHz rule: the "tiers and frequencies" section of this book's `README.md`, and the table of tiers and frequencies in `.claude/skills/workbook-writing/SKILL.md`
- Sampling guide (4 times the fastest change or more): the `instrument-screen` guide. Upper limit of the AD3 Logic, 125 MS/s: the cheat sheet of the tommie-fence logic fence (`device: ad3`)
- The 27 MHz clock (pin 52) and the reset push button (pin 4): the constraints files of Sipeed's [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example)
