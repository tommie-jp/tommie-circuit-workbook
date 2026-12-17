---
book: fpga
chapter: 9
id: 9-4
title: Measuring propagation delay — a ring oscillator of inverters
tier: 100
source: 自作
board: BB
device: FPGA
ja: 3d3748d75271802e0f73ebc950eda4a047ebba74
---

# 9-4 Measuring propagation delay — a ring oscillator of inverters

> [!WARNING]
> **This has not been built on a breadboard and measured with the AD3.** The delay of one inverter stage (propagation delay) was measured
> by putting the rings of the text and a counting circuit inside a Tang Nano 20K (2026-12-17, "Values measured on hardware"). The 9K was not measured.
> The delay in the model of Fig. 4 is **a placeholder value put in on purpose**.

In 9-3 you read the delays estimated by the place-and-route tool. In this exercise you measure the **delay of one inverter stage** inside the FPGA yourself.
The delay is too fast for the AD3 to see a single transition. So **an odd number of inverters is connected in a ring** to make it oscillate, and the delay of one stage is worked back from the frequency.

## Overview

- Connect an odd number of inverters in a ring. If some output is 1, after one trip around it is 0, after another it is 1 again, and it keeps oscillating (a **ring oscillator**)
- With the delay of one stage t<sub>pd</sub>, a change takes N × t<sub>pd</sub> to go around once. One period is two trips, 1 → 0 and 0 → 1, so
  **period = 2 × N × t<sub>pd</sub>** and frequency f = 1 ÷ (2 × N × t<sub>pd</sub>)
- The frequency is inversely proportional to the number of stages N. Measuring with N = 3, 5, 7, 9 also checks whether t<sub>pd</sub> is a constant independent of N
- The delay of one stage is the sum of **the delay inside the LUT and the delay of the routing from that LUT to the next** ("logic" and "routing" of 9-3).
  Routing changes with placement, so even for the same N the value can change with each place-and-route
- The ring frequency should exceed the 3 MHz allowed on the breadboard, so a counter of 10 FFs (each dividing by 2, asynchronously)
  divides it to 1/1024 before it goes out. Multiply the frequency read by the AD3 by 1024 to get the ring frequency

| Item | Value in this exercise |
| --- | --- |
| Ring stages N | 3, 5, 7, 9 (changed with `chparam`) |
| Divider stages K | 10 (1/1024) |
| Signal brought out | `div_out` (ring frequency ÷ 1024) |
| Delay of one stage | period ÷ (2 × N), with ring frequency = outside frequency × 1024. 0.51–0.74 ns on the 20K (measured) |

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/plantuml/04-ring-oscillator.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 A ring of N inverters divided to 1/1024, from IO73 to the AD3

rectangle "en\n(IO77)" as EN #E8F0FE
rectangle "ring of N stages\n1 NAND + N-1 inverters" as RING #FFF8E1
rectangle "10 FFs\n(each divides by 2)" as DIV #E6F4EA
rectangle "div_out\n(IO73)" as OUT #F3E5F5

EN --> RING : oscillates only while 1
RING --> DIV : ring frequency f
DIV --> OUT : f / 1024
@enduml
```

</details>

## Verilog

### The ring (ring.v)

The synthesis tool removes redundant logic such as "invert → invert", and the ring too was reduced to 2 LUTs ("It gets removed" below).
So Gowin LUTs are placed directly. A `LUT1` with `INIT` `2'b01` is an inverter, and a `LUT2` with `INIT` `4'b0111` is a NAND.
Placed LUTs are neither removed nor merged.

```verilog
// ring.v  Ring oscillator made of an odd number of inverters in a ring. Oscillates only while en is 1
// Places one Gowin LUT (LUT1, LUT2) directly per stage. The synthesis tool does not remove or merge placed LUTs

`ifdef VERILATOR
/* verilator lint_off DECLFILENAME */
// The simulator has no Gowin primitives, so models that do the same job are placed here (not read by the synthesis tool)
module LUT1 #(parameter [1:0] INIT = 2'b00) (input wire I0, output wire F);
    assign F = INIT[I0];
endmodule
module LUT2 #(parameter [3:0] INIT = 4'b0000) (input wire I0, input wire I1, output wire F);
    assign F = INIT[{I1, I0}];
endmodule
/* verilator lint_on DECLFILENAME */
`endif

module ring #(
    parameter N = 5            // number of stages (odd)
) (
    input  wire en,
    output wire y              // output of the last stage of the ring
);
    /* verilator lint_off UNOPTFLAT */    // the ring is circular combinational logic. That is the point
    wire [N-1:0] w;                       // output of each stage
    /* verilator lint_on UNOPTFLAT */

    // Only stage 1 is a NAND (with en = 0, w[0] stops at 1). INIT = 4'b0111 is F = ~(I0 & I1)
    LUT2 #(.INIT(4'b0111)) nand0 (.I0(w[N-1]), .I1(en), .F(w[0]));

    genvar i;
    generate
        for (i = 1; i < N; i = i + 1) begin : stage
            // INIT = 2'b01 is F = ~I0 (inverter)
            LUT1 #(.INIT(2'b01)) inv (.I0(w[i-1]), .F(w[i]));
        end
    endgenerate

    assign y = w[N-1];
endmodule
```

- Only stage 1 is a NAND so that the ring can be held still while `en` is 0 (`w[0]` stops at 1 and the ring does not run)
- N must be odd. With an even N the ring settles in one of 2 stable states and does not oscillate
- `/* verilator lint_off UNOPTFLAT */` deliberately turns off the "circular combinational logic" warning. Remove it and run `-Wall` lint, and the following appears

```text
%Warning-UNOPTFLAT: ring.v:22:18: Signal unoptimizable: Circular combinational logic: 'top_ring.r.w[0]'
```

### The divider (half.v) and the top level (top_ring.v)

```verilog
// half.v  One FF that toggles on each rising edge of its input. The output is 1/2 the input frequency
module half (
    input  wire clk,
    output reg  q
);
    initial q = 1'b0;

    always @(posedge clk)
        q <= ~q;
endmodule
```

```verilog
// top_ring.v  Divides the ring oscillator by 2^K and brings it out
module top_ring #(
    parameter N = 5,           // number of ring stages (odd)
    parameter K = 10           // number of divider stages (output is ring frequency / 2^K)
) (
    input  wire en,            // pin 77. Oscillates only while 1 (DIO1 of the AD3)
    output wire div_out        // pin 73. Read with DIO0 of the AD3
);
    wire y;
    wire [K:0] c;              // c[0] is the ring output. c[j] is 1/2 of c[j-1]

    ring #(.N(N)) r (.en(en), .y(y));
    assign c[0] = y;

    genvar j;
    generate
        for (j = 0; j < K; j = j + 1) begin : div
            half h (.clk(c[j]), .q(c[j+1]));
        end
    endgenerate

    assign div_out = c[K];
endmodule
```

The constraints file `ring.cst`. How to write it is in 8-5.

```text
IO_LOC "en" 77;
IO_PORT "en" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "div_out" 73;
IO_PORT "div_out" IO_TYPE=LVCMOS33 DRIVE=8;
```

```bash
# bash on WSL2
verilator --lint-only -Wall top_ring.v ring.v half.v
```

Lint passed with 0 warnings (Verilator 5.042).

Verilator has no delays, so this ring does not oscillate in it. Checking the formula with a model that has delays added with `#` is split off into 9-15.

## Synthesis and place-and-route

3 of the 4 steps for the 20K in 8-25 were run (yosys 0.70+16, nextpnr 0.11.1-179 and gowin_pack from the OSS CAD Suite. Programming not done).

```bash
# bash on WSL2
yosys -p "read_verilog top_ring.v ring.v half.v; chparam -set N 5 top_ring; \
          synth_gowin -family gw2a -top top_ring -json r5.json; stat"
nextpnr-himbaechel --json r5.json --write pr5.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=ring.cst --ignore-loops
gowin_pack -d GW2A-18C -o r5.fs pr5.json
```

| Stages N | LUT1 | LUT2 | DFF | LUT4 count in nextpnr |
| --- | --- | --- | --- | --- |
| 3 | 12 | 1 | 10 | 13 |
| 5 | 14 | 1 | 10 | 15 |
| 7 | 16 | 1 | 10 | 17 |
| 9 | 18 | 1 | 10 | 19 |

- The LUT1 count is (N − 1) + 10: the N − 1 inverters of the ring plus the 10 LUT1s that invert the inputs of the divider FFs
- The one LUT2 is the NAND of the ring
- nextpnr uses 2 IOBs (`en` and `div_out`)
- **Without `--ignore-loops`, nextpnr stops.** It lists the parts of the ring under `Found 1 combinational loops:` and ends with `ERROR: Timing analysis failed due to combinational loops.`
  In an ordinary circuit a loop is a mistake, so the notice is welcome. In this exercise the loop is made on purpose, so the tool is told to ignore it
- The 10 `Max frequency` lines at the end say how fast each FF of the divider can run (940.73–1030.93 MHz on the 20K), **not the frequency of the ring**.
  The ring is a loop of combinational logic, not a path from FF to FF, so its delay does not appear in this report

### It gets removed

When `ring.v` was written without placing LUTs directly, as `assign w[i] = ~w[i-1];` with `(* keep *)`, and passed through yosys,
the 5-stage ring was reduced to 2 `LUT2`s (a NAND and an AND), and the first divider FF became one clocked on the inverted edge (`DFFN`).
Adding `(* keep *)` gave the same result (checked with a K = 8 version).
To keep the ring, place LUTs directly or keep the module boundaries (`keep_hierarchy`).
Keeping the boundaries added input and output buffers for each module, so this exercise places LUTs directly.

## Schematic

DIO0 (Logic) of the AD3 reads `div_out` on IO73, and DIO1 (Static IO output) sets `en` on IO77 (header position 05) to 1.
IO75 (position 03) is not used, because on the board it goes to the boot selection (BOOT) of the BL616 (8-2).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/circuit/04-ring-oscillator-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 DIO0 reads div_out (IO73), DIO1 sets en (IO77) to 1
parts:
  AD:
    type: device
    at: 4,4.25
    label: AD3
    pins: [DIO0, DIO1, GND]
    turn: mirror
  U1: tang-nano-20k 8,6
  G1: ground 5.5,5.2
  G2: ground 10.5,5
wires:
  - AD.DIO0 -| 5,3.75
  - U1.IO73 -- 5,3.75
  - AD.DIO1 -| 6,4.75
  - U1.IO77 -- 6,4.75
  - AD.GND -| 5.5,5.2
  - U1.GND39 -| 10.5,5
```

</details>

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA board. Power and programming over USB-C |
| — | breadboard (half, 30 columns) | 1 | |
| — | jumper wires | 8 | 3 for GND, 2 for DIO, 3 for the battery + |
| BAT | 3 AA batteries and a battery box (4.5 V) | 1 | power supply when running away from the PC (8-3) |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | stops the USB 5 V from flowing into the batteries |
| AD | Analog Discovery 3 | 1 | DIO0 read with Logic, DIO1 set to 1 with Static IO |

The supply is **3.3 V** (the FPGA pins), not the default 5 V. 5 V would destroy it (0-3).
Set the AD3 DIO to **3.3 V** (0-4).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/breadboard/04-ring-oscillator-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 DIO0 (i10) reads div_out, DIO1 (i14) sets en to 1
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
    label: AD3 Logic/Static IO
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
  - AD.DIO1 -- i14 blue
```

</details>

- The placement and the GND wires are the same as 8-3. IO73 is header position 01 (i10) and IO77 is position 05 (i14)
- The ring signal (tens to hundreds of MHz, presumably) stays inside the FPGA. Only the 1/1024 `div_out` comes out to the breadboard, at 3 MHz or less
- The battery wiring is the same as 8-3 (D<sub>1</sub> stops reverse current when USB and the batteries are connected at the same time).
  **Whether the board runs when powered through the `5V` pin has not been checked** (8-3). Programming needs the USB-C cable
- On the 20K, `5V` is position 40 (column 10) and `GND` is position 39 (column 11)

### Building it with the Tang Nano 9K

<details><summary>Schematic, wiring diagram, pin map and constraints file for the 9K (Fig. 5, Fig. 6)</summary>

On the 9K (8-2), use the same placement as Fig. 4 of 8-3 (`@ b10` on a full breadboard, with the batteries and diode in columns 1–9 on the left), and connect DIO0 to header position 01 (j10) and DIO1 to position 03 (j12). The header position for DIO1 differs from the 20K (05).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/circuit/04-ring-oscillator-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 5 On the 9K, DIO0 reads IO38, DIO1 sets IO36 to 1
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
  - AD.DIO1 -| 5.5,3.72
  - U1.IO36 |- 5.5,3.72
  - AD.GND -| 3.5,4.8
  - U1.GND -| 10.5,9
```

</details>

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/breadboard/04-ring-oscillator-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 6 On the 9K, DIO0 to IO38 (position 01), DIO1 to IO36 (position 03)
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
    label: AD3 Logic/Static IO
    pins: [DIO0, DIO1, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
  - -t39 -- -b39 black
  - AD.GND -- -b15 black
  - AD.DIO0 -- j10 green
  - AD.DIO1 -- j12 blue
```

</details>

| Signal | 20K pin | 9K pin |
| --- | --- | --- |
| `div_out` (DIO0) | IO73 (position 01) | IO38 (position 01) |
| `en` (DIO1) | IO77 (position 05) | IO36 (position 03) |

Only the 2 `IO_LOC` lines change in the constraints file. This circuit does not use the board's clock, buttons or LEDs. The file is `sim/04-ring-oscillator.cst`.

```text
IO_LOC "en" 36;
IO_LOC "div_out" 38;
```

Synthesis and place-and-route went through with the 3 steps of 8-4 (yosys 0.70+16, nextpnr 0.11.1-179. Programming not done).

```bash
# bash on WSL2
yosys -p "read_verilog top_ring.v ring.v half.v; chparam -set N 5 top_ring; \
          synth_gowin -top top_ring -json r5.json; stat"
nextpnr-himbaechel --json r5.json --write pr5.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=ring.cst --ignore-loops
gowin_pack -d GW1N-9C -o r5.fs pr5.json
```

- The counts of LUT1, LUT2 and DFF after synthesis and the LUT4 count in nextpnr (N = 3, 5, 7, 9) were the same as on the 20K. The `Max frequency` of the divider FFs is 420.34–448.23 MHz, and here too the frequency of the ring does not appear
- The 9K has a different FPGA family (GW1NR-9), so **neither the delay of one stage nor the ring frequency is necessarily the same as on the 20K**. Measure and write it in
- On the 9K, `5V` is position 31 (column 27) and `GND` is position 26 (column 32), in different places from the 20K (8-3)
- **`IO79`–`IO86` in the right row are 1.8 V**, so they are not used for the wires of this exercise (0-3). IO36 and IO38 are 3.3 V
- The board name for programming is `tangnano9k` (not run)

</details>

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Static IO | DIO1 as output, set to 1 (H). DIO at 3.3 V (0-4) |
| Logic | enable DIO0. Common GND (0-4) |
| Time base | about 1/5 of one period of `div_out` per division (a window of about 10 periods) |
| Sampling | 125 MS/s (the upper limit of the AD3 Logic). It must read in steps of 1/50 of a `div_out` period or finer |
| Trigger | rising edge of DIO0 |

## Expected Logic screen

The figure below is **an example for the model (9-15) with 0.5 ns per stage and N = 5**: the ring runs at 200 MHz and `div_out` at 195.3 kHz (period 5.12 µs).
On the hardware one stage took 0.51–0.74 ns, and with 5 stages `div_out` was 153–191 kHz.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/logic/04-ring-oscillator.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 Model (0.5 ns, N = 5), div_out 195.3 kHz
device: ad3
time: 2us/div
sample: 50MHz
signals:
  div_out: dio0 clock 195.3kHz
cursors: [1.28us, 6.4us]
trigger: div_out rising at 0s
```

</details>

The cursors are placed one period apart in the middle of H (1.28 µs after the rising edge). ΔX (Δ, delta) is the period of `div_out` and 1/ΔX the frequency.
Reading 10 periods apart reduces the effect of the 8 ns step to 1/10.

## Values to check

The formulas and the model values.

| Item | Value | Where it came from |
| --- | --- | --- |
| Period | 2 × N × t<sub>pd</sub> | formula |
| Frequency of `div_out` | 1 ÷ (2 × N × t<sub>pd</sub>) ÷ 1024 | formula |
| Delay of one stage t<sub>pd</sub> | 1 ÷ (2 × N × 1024 × frequency of `div_out`) | worked back from the measured frequency |
| Period of the model (0.5 ns per stage, N = 5) | 5.000 ns | simulation value |
| `div_out` of the model | 195.3 kHz (calculated value) | 200 MHz ÷ 1024 |
| Estimate of the ring frequency | none (only those of the divider FFs appear) | nextpnr output |

### Values measured on hardware

Twelve copies of `top_ring` (3 each of N = 3, 5, 7, 9) were put in a Tang Nano 20K and made to oscillate one at a time, and the rising edges of `div_out`
were counted for 0.25 seconds each with the 27 MHz of the board (`npm run fpga:hw -- 9-4`, 2026-12-17). With 5 different placement seeds (`--seed`), that is 15 rings per number of stages, 60 in all.

| Stages N | Frequency of `div_out` | Ring frequency (× 1024) | Delay of one stage t<sub>pd</sub> | Its mean | Estimate by the tool |
| --- | --- | --- | --- | --- | --- |
| 3 | 221–321 kHz | 226–329 MHz | 0.51–0.74 ns | 0.59 ns | 0.50–0.75 ns |
| 5 | 153–191 kHz | 157–195 MHz | 0.51–0.64 ns | 0.58 ns | 0.52–0.67 ns |
| 7 | 99–128 kHz | 102–131 MHz | 0.55–0.70 ns | 0.59 ns | 0.55–0.78 ns |
| 9 | 74–98 kHz | 76–100 MHz | 0.55–0.73 ns | 0.62 ns | 0.56–0.78 ns |

- **One stage takes 0.51–0.74 ns.** The means are nearly the same for every N, 0.58–0.62 ns, so the delay is proportional to the number of stages
- **Even for the same N, the delay differs by up to almost 1.5 times with the place.** What differs is mostly the routing. In the estimate the inside of a LUT is always about 0.45 ns, while the routing varies from 0.06 to 0.34 ns
- The estimate by the tool is the sum, along the ring, of the LUT and routing delays (middle values) that nextpnr writes out with `--sdf`.
  Ring by ring, the measured value was 2.5 % shorter than the estimate on average, with differences of −10 to +4 %. With the slowest value for the LUT (about 0.55 ns), the measured value is 13–21 % shorter
- While one ring keeps running for about a second, its frequency moves by only about 0.1 %. After running other rings and coming back, it sometimes jumped by about 1 %.
  The levels of the stopped circuits around it change, which probably affects the routing delay (not confirmed)
- These are the values of one board. Room temperature and supply voltage were not measured, and the waveform on the pin was not observed

When you measure with the AD3, see whether the result falls within the ranges of this table.

- If a larger N gives a smaller t<sub>pd</sub>,
  suspect that the first divider FF cannot keep up with the speed of the ring. The N = 9 value is more trustworthy
- Even for the same N the value can change with each place-and-route. Redo it 2–3 times with different `--seed` values and compare
- The delay changes with supply voltage and temperature. Also write down the room temperature on the day of measurement
- The Logic reading is limited by its 8 ns step, so **read 10 periods together**

## Verification by simulation (including items out of scope)

`ring.v` `half.v` `top_ring.v` of the text were extracted and run again with Verilator 5.042 and Yosys 0.70+16.
The files are `sim/04-ring-oscillator.v` `sim/04-ring-oscillator-half.v` `sim/04-ring-oscillator-top.v`. The model is checked in 9-15.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`top_ring.v` `ring.v` `half.v`) | 0 warnings | 0 | Agrees |
| lint with `lint_off UNOPTFLAT` removed | UNOPTFLAT warning | UNOPTFLAT (`top_ring.r.w[0]`) | Agrees |
| LUT1 after synthesis (N = 3, 5, 7, 9. 20K with `-family gw2a`, and 9K) | 12, 14, 16, 18 | the same for both | Agrees |
| LUT2 and DFF after synthesis | 1, 10 | 1, 10 for both | Agrees |
| `div_out` of Fig. 4 | 200 MHz ÷ 1024 = 195.3 kHz | as calculated (model value) | Agrees |
| LUT4 count in nextpnr (N = 3, 5, 7, 9. 20K and 9K) | 13, 15, 17, 19 | the same for both. IOB 2 on the 20K | Agrees |
| nextpnr without `--ignore-loops` | stops with `ERROR: Timing analysis failed due to combinational loops.` | same (20K, N = 5) | Agrees |
| `Max frequency` with `--ignore-loops` (N = 3, 5, 7, 9) | 10 lines for the divider FFs. 940.73–1030.93 MHz on the 20K, 420.34–448.23 MHz on the 9K | same (PASS at 12.00 MHz) | Agrees |
| "It gets removed" (`assign w[i] = ~w[i-1];` with `(* keep *)`, K = 8. 20K with `-family gw2a`, and 9K) | the ring LUTs are only 2 LUT2s, the first divider stage is `DFFN` | LUT2 2, DFFN 1 for both (plus DFF 7, LUT1 8) | Agrees |
| 20K `gowin_pack -d GW2A-18C` (N = 5) | a bitstream is produced (programming not done) | the `.fs` was produced (4,618,824 bytes) | Agrees |
| 9K `gowin_pack` (N = 5) | a bitstream is produced (programming not done) | the `.fs` was produced | Agrees |

Place-and-route was run with Yosys 0.70+16 and nextpnr-himbaechel 0.11.1-179 from the OSS CAD Suite.
The constraints files are `sim/04-ring-oscillator-20k.cst` for the 20K and `sim/04-ring-oscillator.cst` for the 9K. The "It gets removed" version was made by rewriting `ring` with `assign` and `(* keep *)` `wire`s (not kept).
Numbers not checked: the waveform of `div_out` on the pin, and the delay of one stage on the 9K (needs hardware).

## Sources

Original work.

- Measuring delay with a ring oscillator is the standard method for CMOS circuits. The formula is checked with a model in 9-15
- How to read the LUT `INIT` (inverter `2'b01`, NAND `4'b0111`): the LUT `INIT` values output by yosys's `synth_gowin`
  (`01` for `LUT1`, `0111` for the NAND `LUT2`), confirmed by running it
- How to invoke the tools (nextpnr `--device` and `--vopt family`, gowin_pack `-d GW2A-18C` and `-d GW1N-9C`): the README and `examples/Makefile` of [Apicula](https://github.com/YosysHQ/apicula) (8-4, 8-25)
