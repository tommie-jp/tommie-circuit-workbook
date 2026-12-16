---
book: fpga
chapter: 8
id: 8-7
title: Comparing the speed of the Soft-FPGA and an FPGA with the AD3
tier: 50
source: 自作
board: BB
device: FPGA
ja: 9f49af4fdbddf6d9fae70d8f46cfdc050ee43258
---

# 8-7 Comparing the speed of the Soft-FPGA and an FPGA with the AD3

> [!WARNING]
> **This exercise has not been built on hardware.** The counter was run in Verilator to check the numbers, and synthesis, place-and-route and bitstream generation
> were run on a PC. Programming and the measurement with the AD3 have not been run. **The speed of the Soft-FPGA (5-5) has not been measured either**, so
> this exercise does not state "how many times faster". It goes into the table after measuring.

This is the high point of the book. The same Verilog runs where it is imitated by computation (the Soft-FPGA on the Pico 2) and where it is laid out as a circuit (the Tang Nano 20K),
and the same Logic of the AD3 measures **how many clocks it advances per second** in each.

The subject is the 8-bit counter of 2-4. The same circuit whose Pico 2 clock was measured in 5-5 runs on the FPGA with a 27 MHz clock.
To build with the Tang Nano 9K, open "Building it with the Tang Nano 9K" at the end of the exercise (8-2). The 9K oscillator is also 27 MHz, so the values to check do not change except for the estimate of the maximum frequency.

| | Soft-FPGA on the Pico 2 (5-5) | Tang Nano 20K |
| --- | --- | --- |
| How one clock advances | the CPU calls `eval()` and computes the whole circuit in turn | at the rising edge of the 27 MHz oscillator, all FFs take in their values at once |
| What sets the length of one clock | the computing time. The larger the circuit, the longer (5-6) | the oscillator period (37.04 ns). If the circuit delay is shorter than that, the size of the circuit does not change it |
| What the AD3 measures | the period of the clock pin (5-5) | the period of bit 3 of the counter (`count[3]`) |

## Why measure bit 3

The 27 MHz clock itself and bit 0 of the counter (13.5 MHz) are not taken out to the breadboard.
The rule is that a signal taken out to the breadboard is 3 MHz or below (README. How to take out a fast clock is in 8-13).

Bit k of the counter repeats 0 and 1 with a period of 2^(k+1) clocks (2-4). The frequencies when it runs at 27 MHz are these (calculated values).

| Bit | Period (clocks) | Frequency | Out to the breadboard? |
| --- | --- | --- | --- |
| `count[0]` | 2 | 13.5 MHz | no |
| `count[1]` | 4 | 6.75 MHz | no |
| `count[2]` | 8 | 3.375 MHz | no (above 3 MHz) |
| `count[3]` | 16 | 1.6875 MHz | **yes** (IO73 → DIO0) |
| `count[4]` | 32 | 0.84375 MHz | yes (IO74 → DIO1) |

Multiplying the frequency of `count[3]` by 16 gives the FPGA clock frequency.
`count[4]` has half the frequency of `count[3]`. It is taken out to see that the counter counts (bit 4 changes each time bit 3 goes from 1 to 0).

## Logic diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/plantuml/07-speed-soft-vs-fpga.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The counter of 2-4 runs at 27 MHz, and only bits 3 and 4 go to pins

rectangle "Pin 4\n27 MHz" as CLK
rectangle "Pin 88\npush button S1 (1 when pressed)" as BTN
rectangle "counter (2-4)\nW = 8" as CNT #FFF8E1
rectangle "Pin 73 (IO73)\nq3 = count[3]" as Q3
rectangle "Pin 74 (IO74)\nq4 = count[4]" as Q4

CLK --> CNT : clk
BTN --> CNT : rst
CNT --> Q3
CNT --> Q4
@enduml
```

</details>

## Verilog

`counter.v` is the one from 2-4 as it is (not copied here). Only the top level is written.

```verilog
// Runs the counter of 2-4 on the Tang Nano 20K at 27 MHz as is, and sends bits 3 and 4 to the breadboard
module top_count (
    input  clk,        // pin 4. The board's 27 MHz
    input  rst,        // pin 88. Board push button S1 (1 when pressed)
    output q3,         // pin 73 (header position 01). 27 MHz / 16 = 1.6875 MHz
    output q4          // pin 74 (header position 02). 27 MHz / 32 = 0.84375 MHz
);
    // For the first 8 clocks after programming, reset even if S1 is not pressed (2-18)
    reg [3:0] por;
    initial por = 4'd0;
    always @(posedge clk) if (!por[3]) por <= por + 1'b1;
    wire rst_i = rst || !por[3];

    /* verilator lint_off UNUSEDSIGNAL */    // only bits 3 and 4 go out
    wire [7:0] count;
    /* verilator lint_on UNUSEDSIGNAL */

    counter #(.W(8)) u (.clk(clk), .rst(rst_i), .count(count));

    assign q3 = count[3];
    assign q4 = count[4];
endmodule
```

The constraints file `count.cst`.

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst" 88;
IO_PORT "rst" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "q3" 73;
IO_PORT "q3" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "q4" 74;
IO_PORT "q4" IO_TYPE=LVCMOS33 DRIVE=8;
```

The 20K button gives 1 when pressed, so it goes into the `rst` of `counter` without inversion and is read with `PULL_MODE=DOWN` (8-4).

```bash
# bash on WSL2
verilator --lint-only -Wall top_count.v counter.v
```

The lint gives 0 warnings.

### Checking the number of clocks

Verilator counted after how many clocks `q3` and `q4` change.

```verilog
// counts after how many clocks q3 and q4 change
module tb_count;
    reg clk = 0;
    reg rst = 1;
    wire q3, q4;
    integer cycles = 0, last3 = 0, last4 = 0, n3 = 0, n4 = 0;
    reg p3 = 0, p4 = 0;

    top_count u (.clk(clk), .rst(rst), .q3(q3), .q4(q4));

    always #1 clk = ~clk;

    always @(posedge clk) if (!rst) begin
        cycles <= cycles + 1;
        p3 <= q3;
        p4 <= q4;
        if (q3 !== p3 && n3 < 4) begin $display("q3=%b at clock %0d (%0d clocks)", q3, cycles, cycles - last3); last3 <= cycles; n3 <= n3 + 1; end
        if (q4 !== p4 && n4 < 3) begin $display("q4=%b at clock %0d (%0d clocks)", q4, cycles, cycles - last4); last4 <= cycles; n4 <= n4 + 1; end
    end

    initial begin
        #21 rst = 0;    // longer than the 8-clock automatic reset inside top_count
        #200 $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_count tb_count.v top_count.v counter.v
./obj_dir/Vtb_count
```

```text
q3=1 at clock 8 (8 clocks)
q3=0 at clock 16 (8 clocks)
q4=1 at clock 16 (16 clocks)
q3=1 at clock 24 (8 clocks)
q3=0 at clock 32 (8 clocks)
q4=0 at clock 32 (16 clocks)
q4=1 at clock 48 (16 clocks)
```

`q3` changes every 8 clocks (period 16 clocks) and `q4` every 16 clocks (period 32 clocks).
`q4` changes on the same clock where `q3` goes from 1 to 0.

### Synthesis and place-and-route

The same three steps as 8-4 were run (yosys 0.70+16, nextpnr 0.11.1-63, gowin_pack. Programming not run).

```bash
# bash on WSL2
yosys -p "read_verilog top_count.v counter.v; synth_gowin -family gw2a -top top_count -json top_count.json; stat"
nextpnr-himbaechel --json top_count.json --write pnr_count.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=count.cst --freq 27
gowin_pack -d GW2A-18C -o top_count.fs pnr_count.json
openFPGALoader -b tangnano20k top_count.fs
```

- The synthesized result is 9 FFs (5 DFFR, 3 DFFE, 1 DFF), 9 ALUs, 3 LUT1s and 2 LUT2s. Of the FFs, 5 are the counter and 4 are `por`, the automatic reset. Of the 8 bits of the counter, yosys removed the upper 3 bits (`count[7:5]`) that do not go to a pin
- In the place-and-route estimate, this counter runs up to **634.52 MHz** (LUT4 17, ALU 12, DFF 9, IOB 4). 27 MHz is about 1/20 of that, so there is no worry about timing
- The TD4 of 8-22 also runs, in the 20K place-and-route estimate, with its TD4 clock up to 390.02 MHz. Unlike the Soft-FPGA, even the TD4 runs at the full 27 MHz

## Schematic

The connection is the same as in 8-3.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/07-speed-soft-vs-fpga-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 DIO0 reads q3 (IO73), DIO1 reads q4 (IO74)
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
  - AD.DIO1 -- U1.IO74
  - AD.GND -| 5.5,5
  - U1.GND39 -| 10.5,5
```

</details>

The board clock (pin 4) and push button (pin 88) are connected to the FPGA on the board and do not appear on the header.

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | The FPGA board. Power and programming from USB-C (after programming it can also run on batteries) |
| — | Breadboard (half, 30 columns) | 1 | |
| — | Jumper wires | 8 | 3 for GND, 2 for DIO, 3 for the battery + |
| BAT | 3 AA batteries and a battery box (4.5 V) | 1 | The power supply when running away from the PC (8-3). Insert its leads into the breadboard |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | Stops the USB 5 V from flowing into the batteries (8-3) |
| AD | Analog Discovery 3 | 1 | Logic measures q3 and q4 |
| — | Raspberry Pi Pico 2 with the wiring of 5-5 | 1 set | The other side of the comparison. As in exercise 5-5 |

The supply is **3.3 V** (the FPGA pins), not the book's default 5 V, because 5 V on an FPGA pin destroys it (0-3).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/07-speed-soft-vs-fpga-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 Wired as in 8-3, q3 (i10) to DIO0, q4 (i11) to DIO1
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
  - AD.DIO1 -- i11 yellow
```

</details>

- The placement and wire colors are the same as in 8-3. `q3` is on IO73 (position 01, i10) and `q4` on IO74 (position 02, i11)
- The faster `q3` is 1.6875 MHz, within the range of the breadboard (3 MHz or below)
- The Soft-FPGA on the Pico 2 is measured on a separate breadboard with the wiring of exercise 5-5. The AD3 is moved over
- The battery wiring is the same as "Running on batteries" in 8-3. D<sub>1</sub> stops reverse current when USB and the batteries are connected at the same time. Whether it runs on power fed into the `5V` pin has not been checked

### Building it with the Tang Nano 9K

<details><summary>Schematic, wiring diagram, pin table, top_count.v and constraints file, commands and results for the 9K (Fig. 5, Fig. 6)</summary>

The placement of the 9K and the battery wiring are the same as Fig. 4 of 8-3. `q3` and `q4` go to IO38, IO37 (positions 01 and 02), the same as on the 20K.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/circuit/07-speed-soft-vs-fpga-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 5 With the 9K, DIO0 reads q3 (IO38), DIO1 q4 (IO37)
parts:
  AD:
    type: device
    at: 1,3.8
    label: AD3
    pins: [DIO0, DIO1, GND]
    turn: mirror
  U1: tang-nano-9k 8,6
  G1: ground 3.5,4.8
  G2: ground 10.5,9
wires:
  - AD.DIO0 -| 5,3.24
  - U1.IO38 |- 5,3.24
  - AD.DIO1 -| 5.5,3.48
  - U1.IO37 |- 5.5,3.48
  - AD.GND -| 3.5,4.8
  - U1.GND |- 10.5,8.52 -- 10.5,9
```

</details>

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/breadboard/07-speed-soft-vs-fpga-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 6 With the 9K, q3 (j10) to DIO0, q4 (j11) to DIO1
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
  - AD.GND -- -b14 black
  - AD.DIO0 -- j10 green
  - AD.DIO1 -- j11 yellow
```

</details>

| Signal | 20K | 9K | Where it changes |
| --- | --- | --- | --- |
| `clk` (27 MHz) | pin 4 | pin 52 | on the board |
| Button | pin 88 (S1, 1 when pressed). Name `rst` | pin 4 (**0 when pressed**). Name `rst_n` | on the board. `top_count.v` changes too |
| `q3` | pin 73 (header position 01, i10) | pin 38 (header position 01, j10) | header |
| `q4` | pin 74 (header position 02, i11) | pin 37 (header position 02, j11) | header |

The 9K `top_count.v` takes the button as `input rst_n` and passes `.rst(~rst_n)` (the same as the 9K subsection of 8-4). The other lines are the same. The constraints file `count.cst` is as follows.

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "q3" 38;
IO_PORT "q3" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "q4" 37;
IO_PORT "q4" IO_TYPE=LVCMOS33 DRIVE=8;
```

```bash
# bash on WSL2
yosys -p "read_verilog top_count.v counter.v; synth_gowin -top top_count -json top_count.json; stat"
nextpnr-himbaechel --json top_count.json --write pnr_count.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=count.cst --freq 27
gowin_pack -d GW1N-9C -o top_count.fs pnr_count.json
openFPGALoader -b tangnano9k top_count.fs
```

- Synthesis (yosys 0.33) gives 5 FFs (DFFR), 5 ALUs and 5 LUT1s
- In the place-and-route estimate (nextpnr 0.11.1-54), this counter runs up to 295.60 MHz. 27 MHz is about 1/10 of that
- The TD4 of 8-22, in the 9K place-and-route estimate, runs with its TD4 clock up to 249.88 MHz
- Programming (`-b tangnano9k`) has not been run. `IO79`–`IO86` (BANK3) in the right row of the 9K are 1.8 V, so they are not used (0-3). IO38 and IO37 are 3.3 V
- The calculated values in the FPGA column of the comparison table (592.6 ns, 37.04 ns, 27.000 MHz) are the same on the 9K

</details>

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO0 and DIO1. The DIO is 3.3 V. Share GND (0-4) |
| Time base | 400 ns/div (4 µs window). A little over 6 periods of `q3` and a little over 3 periods of `q4` fit |
| Sampling | 100 MS/s. About 60 times the fastest change to watch (`q3` at 1.6875 MHz). 1 sample = 10 ns |
| Trigger | rising edge of DIO0 (`q3`) |

When measuring the Soft-FPGA of 5-5, choose the time base and sampling again to suit the period of the Soft-FPGA clock (the settings of exercise 5-5).

## Expected Logic screen

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/logic/07-speed-soft-vs-fpga.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 q3 is 27 MHz / 16 (1.6875 MHz), q4 is half
device: ad3
time: 400ns/div
start: -200ns
sample: 100MHz
signals:
  q3: dio0 clock 1.6875MHz
  q4: dio1 pattern 00110011001100110 bit 296.3ns from -296.3ns
cursors: [148.1ns, 740.7ns]
trigger: q3 rising at 0s
```

</details>

The cursors sit in the middle of H of `q3`, one period apart. ΔX (delta X) is one period of `q3` (16 clocks), and 1/ΔX times 16 is the clock frequency.
`q4` changes where `q3` falls (the same as the Verilator result).

## Comparing

Fill in this table after measuring. **The Soft-FPGA column copies the values measured in 5-5.** In this book, neither has been measured yet.

| Item | Soft-FPGA on the Pico 2 (5-5) | Tang Nano 20K (this exercise) |
| --- | --- | --- |
| Measured period | period of the clock pin of 5-5 (measure and write) | ΔX of `q3` (calculated value 592.6 ns) |
| Time of one clock | value of 5-5 (measure and write) | ΔX ÷ 16 (calculated value 37.04 ns) |
| Clock frequency | value of 5-5 (measure and write) | 1/ΔX × 16 (calculated value 27.000 MHz) |
| How many times faster | — | FPGA frequency ÷ Soft-FPGA frequency (write after measuring) |
| Period spread (minimum to maximum) | with the method of 5-10 (measure and write) | with the same method (measure and write) |
| When the circuit grows | slower (5-6) | no change (as long as it runs below the estimated maximum frequency) |

- **Get "how many times" by dividing the two measured numbers.** Do not write a desk estimate
- The FPGA period cannot be read finer than the sampling of the AD3 (10 ns steps). 592.6 ns reads as 590 ns or 600 ns. Reading with the cursors 10 periods apart (5926 ns) instead of one period cuts the effect of the steps to 1/10
- On the FPGA, the period spread is set by the crystal oscillator. If the spread is smaller than 10 ns, the Logic of the AD3 cannot see it. Then write "within the 10 ns step"

## Values to check

Calculated values and tool estimates. Not measured on hardware.

| Item | Value to check | Where it comes from |
| --- | --- | --- |
| Period of `q3` (ΔX) | 592.6 ns (calculated value) | 16 clocks ÷ 27 MHz |
| Frequency of `q3` (1/ΔX) | 1.6875 MHz (calculated value) | 27 MHz ÷ 16 |
| FPGA clock | 27.000 MHz (calculated value) | 1/ΔX × 16 |
| Period of `q4` | 1185.2 ns (calculated value) | 32 clocks ÷ 27 MHz |
| Maximum frequency of this counter | 634.52 MHz (nextpnr estimate) | place-and-route output |
| How many times faster than the Soft-FPGA | write after measuring | the "Comparing" table above |

## Verification by simulation (including items out of scope)

The `top_count.v` and `tb_count.v` of the text and the `counter.v` of 2-4 were run again with Verilator 5.042, Verilator 5.053, Icarus Verilog 14.0 (devel), Yosys 0.33, Yosys 0.70+16 and nextpnr-himbaechel 0.11.1-63.
The 20K files are `sim/07-speed-soft-vs-fpga-20k.v` `sim/07-speed-soft-vs-fpga-20k.cst` `sim/07-speed-soft-vs-fpga-20k-tb.v`. The 9K files are `sim/07-speed-soft-vs-fpga.v` `sim/07-speed-soft-vs-fpga.cst` `sim/07-speed-soft-vs-fpga-tb.v`.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, 20K, Verilator 5.053) | 0 warnings | 0 | Agrees |
| Transitions of `q3` (20K) | every 8 clocks (clock 8, 16, 24, 32) | same (Icarus Verilog) | Agrees |
| Transitions of `q4` (20K) | every 16 clocks (clock 16, 32, 48), on the same clock as `q3` falls | same | Agrees |
| `q4` pattern of Fig. 4 | 00110011001100110 (296.3 ns/bit) | same when read again from the transitions above | Agrees |
| Synthesis (20K, 0.70+16, `-family gw2a`) | FF 9 (DFFR 5, DFFE 3, DFF 1), ALU 9, LUT1 3, LUT2 2 | same | Agrees |
| nextpnr (20K) | 634.52 MHz (PASS at 27 MHz), LUT4 17, ALU 12, DFF 9, IOB 4 | same. `.fs` 4,618,782 bytes | Agrees |
| 390.02 MHz of the TD4 of 8-22 (20K) | 390.02 MHz | the same value checked in the table of 8-22 | Agrees |
| lint (`-Wall`, 9K, Verilator 5.042) | 0 warnings | 0 | Agrees |
| Transitions of `q3` and `q4` (9K) | same as the 20K | same (Verilator) | Agrees |
| Synthesis (9K, 0.33) | DFFR 5, ALU 5, LUT1 5 | same | Agrees |
| Synthesis (9K, 0.70+16) | (not stated) | DFFR 5, ALU 5, LUT1 2 (LUT1 5 → 2 with the version) | Agrees (version difference) |
| nextpnr maximum frequency (9K, `json` of 0.33) | 295.60 MHz | 295.60 MHz (PASS at 27 MHz. LUT4 11, ALU 6, DFF 5) | Agrees |
| nextpnr maximum frequency (9K, `json` of 0.70+16) | (not stated) | 283.61 MHz (LUT4 8, ALU 6, DFF 5) | Close (version difference) |
| 249.88 MHz of the TD4 of 8-22 (9K) | 249.88 MHz | the same value checked in the table of 8-22 | Agrees |

Numbers not checked: the speed ratio to the Soft-FPGA (not measured in the text either) and the AD3 measurement (they need the hardware).

## Sources

Original work.

- Counter: `counter.v` of 2-4. How to measure the Soft-FPGA: exercises 5-5, 5-6 and 5-10
- Synthesis to place-and-route with the open tools: the Tang Nano 20K commands in `examples/Makefile` of [Apicula](https://github.com/YosysHQ/apicula) and the Tang Nano 9K commands in its README (8-4)
- Upper limit of the AD3 Logic sampling (125 MS/s): the `ad3` column of the logic-fence cheat sheet
