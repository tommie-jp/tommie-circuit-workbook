---
book: fpga
chapter: 9
id: 9-6
title: Seeing metastability
tier: 200
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-17
ja: 407767f7210f2a83a288d36c1743bade0e9e81e5
---

# 9-6 Seeing metastability

> [!WARNING]
> **This has not been built on a breadboard and measured with the AD3.** The monitor circuit counted disagreements inside a Tang Nano 20K
> (2026-12-17, "Counted on hardware"). The input came not from the AD3 but from a clock with a separate crystal on the board (MS5351). Nothing was counted on the 9K.
> **A model with assumed values** of metastability was run with Icarus Verilog.
> The window of 100 ps and τ (tau) of 50 ps in the model are chosen values, not values of the GW2AR-18 (the FPGA of the Tang Nano 20K).

In 9-1 we wrote that when D changes inside the window, there is a time when Q is neither 0 nor 1 (metastability),
and in 9-2 we used 2 FF stages to prepare for it. This exercise looks at how long that "undecided time" is and
how often it survives to the second stage, in two ways: a model and a monitor circuit.
To build with the Tang Nano 9K, open "Building it with the Tang Nano 9K" at the end of the exercise (8-2).

- **Model** (simulation): see in numbers how the time until Q settles grows as D moves closer to the middle of the window
- **Monitor circuit** (hardware): receive the first-stage output with 2 FFs at the same time and count how often the two disagree.
  A disagreement is a sign that the first stage had still not settled after 1 clock

The answer first. Waiting 1 clock at 27 MHz, a disagreement is **practically never seen**. The aim of this exercise is to confirm that it is not seen,
and to be able to say in numbers why.

## Overview

- A metastable FF settles like something rolling off a balance point between 0 and 1.
  It rolls off exponentially: **the probability that it is still undecided falls as e<sup>−t/τ</sup> with the waiting time t**. τ is a time constant set by how the FF is made
- The closer D is to the middle of the window, the closer to the balance point it starts rolling, so the longer it takes to settle.
  The model takes the extra time for a change x away from the middle as τ × ln((window width / 2) ÷ x). Even when x becomes a tenth, the time grows by only τ × ln 10 = 115 ps
- A rough guide to the mean time between metastable states surviving to the second stage (MTBF, mean time between failures) is the following equation. Here too the waiting time t is in the exponent

```text
MTBF = e^(t/τ) ÷ (W × f_clk × f_data)
  W      width of the window (s)
  f_clk  clock frequency (27 MHz)
  f_data number of input changes per second (2 × 10^6 for a 1 MHz square wave)
```

- The waiting time t is 1 clock minus the delay of the path from the first stage to the second. The place-and-route estimate below gave 33.91 ns, even taken short
- Neither breadboard wires nor an oscilloscope can see ps events. **Only the count can be seen**, so an FF counts the disagreements and stretches each one to a length the AD3 can read (2.43 ms)

## Logic diagram

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/circuit/06-metastable.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 FFa and FFb both take FF1, XOR shows a mismatch
parts:
  IN: port 1,5 in
  U1:
    type: ic3
    at: 4,5
    label: FF1
    pins: [D, CLK, Q]
  UA:
    type: ic3
    at: 8,3
    label: FFa
    pins: [D, CLK, Q]
    turn: r180 mirror
  UB:
    type: ic3
    at: 8,7
    label: FFb
    pins: [D, CLK, Q]
  X1: xor 13,5
  UE:
    type: ic3
    at: 16,5
    label: FFe
    pins: [D, CLK, Q]
  CLK: port 1,9 in
  Q: port 19,3 out
  ERR: port 19,5 out
wires:
  - 1,5 -- U1.D
  - U1.Q -- 5.8,5
  - 5.8,5 -- 5.8,3 -- UA.D
  - 5.8,5 -- 5.8,7 -- UB.D
  - UA.Q -- 10.5,3
  - 10.5,3 -- 19,3
  - 10.5,3 |- X1.a
  - UB.Q -- 10.5,7
  - 10.5,7 |- X1.b
  - X1.out -- UE.D
  - UE.Q -- 19,5
  - 1,9 -- 16,9
  - 4,9 -- U1.CLK
  - 8,9 -- UB.CLK
  - 16,9 -- UE.CLK
  - 2,9 -- 2,1 -- 8,1 -- UA.CLK
style:
  pitch: 1.2
```

</details>

The output `q` of FFa plays the role of the second stage of 9-2, and the circuit inside uses it. FFb, the XOR and FFe are parts for the monitor only.
FFa is drawn upside down (the CLK pin on top). The CLK wire crosses the IN wire on the left, but they are not connected (no dot).

## Verilog

```verilog
// meta_detect.v (excerpt)  Receive the first-stage output with 2 FFs and watch for a disagreement
    reg  r1;               // first stage. May break the window
    wire ra, rb;           // two second stages

    dff1 fa (.clk(clk), .d(r1), .q(ra));
    dff1 fb (.clk(clk), .d(r1), .q(rb));

    always @(posedge clk) begin
        r1  <= d_async;
        err <= ra ^ rb;    // mark of a disagreement
    end

    assign q = ra;
```

- **If you write 2 FFs with the same input, the synthesis tool merges them into 1.** Then `ra ^ rb` is taken as always 0 and the whole monitor disappears.
  Even with `ra` and `rb` written as plain `reg` with `(* keep *)`, the Yosys result had 3 fewer FFs (`rb`, `err`, `seen`) and the monitor was gone
- So inside `dff1`, a Gowin `DFF` is placed directly with `(* keep *)`, for synthesis only (`ifdef SYNTHESIS`.
  In simulation it is a plain `always`). The full text is `sim/06-metastable.v`
- The top level `top_meta` (`sim/06-metastable-top.v`) sets a 16-bit counter to 0xFFFF when `err` becomes 1, and
  holds `err_out` at 1 while it counts down to 0 (65535 clocks = 2.43 ms). The on-board LED (pin 15) stays lit once any disagreement has occurred

The pins are the same as in 9-2. IO77 (header position 05) is the input (from DIO2 of the AD3), IO74 is `sync_out` (to DIO1), IO73 is `err_out` (to DIO0).
The constraints are `sim/06-metastable-20k.cst` (`sim/02-sync-two-ff-20k.cst` of 9-2 with pin 15 for `led_n` added).

## Synthesis and place-and-route

The 3 20K steps of 8-25 were run with Yosys 0.70+16, nextpnr-himbaechel 0.11.1-179 and gowin_pack (Apicula 0.37.dev29) of the OSS CAD Suite (the board was not programmed).

```bash
# bash on WSL2
yosys -p "read_verilog top_meta.v meta_detect.v; synth_gowin -family gw2a -top top_meta -json m.json; stat"
nextpnr-himbaechel --json m.json --write pm.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=meta-20k.cst --freq 27
gowin_pack -d GW2A-18C -o m.fs pm.json
```

- Synthesis gave DFF 20 and DFFE 1 (`r1`, `ra`, `rb`, `err`, the 16 of `hold`, `seen`). **Both `ra` and `rb` remained**. The Gowin `DFF` in `dff1` can also be placed on the 20K family (GW2A)
- `Max frequency` is 319.80 MHz (slowest path 3.13 ns, the subtraction of `hold`). Every FF-to-FF path is 3.13 ns or less, so
  the paths from `r1` to `ra` and `rb` are also 3.13 ns or less
- The time the first stage can wait to settle is at least 37.04 − 3.13 = 33.91 ns

## Looking at it with the model

`meta_ff` in `sim/06-metastable-model.v` is a model of a D-FF that sets Q to X when D changes inside the window (100 ps before the rising edge),
and settles only after the extra time of the equation above. It uses the X of the 4-valued logic (0, 1, X, Z) of Icarus Verilog
as the mark of "undecided" (Verilator is 2-valued and has no X. 3-11). A change before the middle settles to the new value, after the middle to the old value.

The testbench `sim/06-metastable-tb.v` toggles D just before the 27 MHz rising edge and moves the time of the toggle closer to the middle.
Behind the first-stage model it places two second stages that, as in 9-2, wait 1 clock before receiving.

```bash
# bash on WSL2
iverilog -g2012 -Wall -o meta.out meta_ff.v tb_meta.v
vvp -n meta.out
```

```text
D toggled 200.00000 ps before rising edge 2 (150.00000 ps from the middle of the window)
D toggled  90.00000 ps before rising edge 4 ( 40.00000 ps from the middle of the window)
  Q1 went to X, took    11.2 ps extra and settled to 0
D toggled  70.00000 ps before rising edge 6 ( 20.00000 ps from the middle of the window)
  Q1 went to X, took    45.8 ps extra and settled to 1
D toggled  51.00000 ps before rising edge 8 (  1.00000 ps from the middle of the window)
  Q1 went to X, took   195.6 ps extra and settled to 0
D toggled  50.01000 ps before rising edge 10 (  0.01000 ps from the middle of the window)
  Q1 went to X, took   425.9 ps extra and settled to 1
D toggled  49.99900 ps before rising edge 12 ( -0.00100 ps from the middle of the window)
  Q1 went to X, took   541.0 ps extra and settled to 1
second-stage disagreements: 0
MTBF rough guide (W = 100 ps, τ = 50 ps, f_clk = 27 MHz, f_data = 2e6 /s)
  waiting time to settle   0.50 ns: log10(MTBF/s) =    0.61
  waiting time to settle   1.00 ns: log10(MTBF/s) =    4.95
  waiting time to settle   2.00 ns: log10(MTBF/s) =   13.64
  waiting time to settle  33.91 ns: log10(MTBF/s) =  290.81
```

## Simulated waveforms

Drawn from the VCD (simulation values). Q1 stays at X for at most 0.54 ns, which is too short to show as a line at this scale (56 ns/div).
The edges of Q1 in the figure are the times when it left X and settled.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/logic/06-metastable-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 At 463 ns Q1 wavers, keeps 1, then takes 0
device: generic
time: 56ns/div
signals:
  CLK: pattern 01 bit 18.5185ns repeat
  D:   edges 0s=0 92.392ns=1 166.576ns=0 240.670ns=1 314.763ns=0 388.838ns=1 462.913ns=0
  Q1:  edges 0s=0 93.093ns=1 167.178ns=0 241.286ns=1 315.510ns=0 389.814ns=1 500.499ns=0
  Q:   edges 0s=0 129.630ns=1 203.703ns=0 277.777ns=1 351.851ns=0 425.925ns=1 537.036ns=0
  ERR: low
cursors: [490ns, 527ns]
```

</details>

## Values to check (values obtained by running the simulation)

| Where D was toggled (from the middle of the window) | Extra time taken | Value settled to |
| --- | --- | --- |
| 150 ps before (outside the window) | 0 (no X) | new value |
| 40 ps | 11.2 ps | new value (0) |
| 20 ps | 45.8 ps | new value (1) |
| 1 ps | 195.6 ps | new value (0) |
| 0.01 ps (10 fs) | 425.9 ps | new value (1) |
| 0.001 ps after the middle | 541.0 ps | **old value (1)**. The next rising edge (500.5 ns) took in 0 |

- Each time the distance from the middle becomes a hundredth, the extra time grows by only 230 ps (τ × ln 100). Even at 1 fs from the middle it settled in 0.54 ns
- The second stage (Q) waits 1 clock (37 ns) before receiving, so it did not disagree in any of the 6 cases (0 times)
- At cursor X1 = 490 ns in Fig. 2, D = 0, Q1 = 1, Q = 1. At X2 = 527 ns, Q1 = 0, Q = 1. The change missed at rising edge 12
  was taken at edge 13. **Even when it wavers, the value is only 1 clock late and is not corrupted** (the 2-stage synchronizer of 9-2 at work)

Rough guide to the MTBF (from the model's assumed values W = 100 ps, τ = 50 ps).

| Waiting time t | log10(MTBF / s) | MTBF |
| --- | --- | --- |
| 0.5 ns | 0.61 | about 4 seconds |
| 1 ns | 4.95 | about 25 hours |
| 2 ns | 13.64 | about 1.4 million years |
| 33.91 ns (the second stage in this exercise) | 290.81 | 10<sup>290</sup> seconds (the age of the universe is of the order of 10<sup>17</sup> seconds) |

Each 0.5 ns added to the waiting time multiplies the MTBF by e<sup>10</sup> ≈ 20 000. That is why a synchronizer that waits 1 clock until the second stage works.
Conversely, if a faster clock cuts the waiting time below 1 ns, disagreements start to appear often enough for the monitor circuit to count them (rough guide).

## Schematic and wiring diagram

The schematic is Fig. 3 of 9-2 as it is (IO77 ← DIO2, IO74 → DIO1, IO73 → DIO0). The wiring diagram is also the same as Fig. 4 of 9-2; only the bitstream you program changes.
Fig. 3 shows it again with the battery wiring drawn in.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/breadboard/06-metastable-1.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 As in 9-2, IO73→DIO0, IO74→DIO1, IO77←DIO2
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
    label: AD3 Logic/Patterns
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
  - AD.DIO2 -- i14 blue
```

</details>

- Placement is the same as Fig. 2 of 8-3 (`@ b10`). DIO0 and DIO1 go to positions 01 and 02 of the bottom row (IO73, IO74, `i10`, `i11`), and DIO2 to IO77 (position 05, `i14`). IO75 (position 03) is not used, because on the board it goes to the boot selection (BOOT) of the BL616 (8-2)
- The battery wiring is the same as in 8-3 (D<sub>1</sub> stops reverse current when USB and the batteries are connected at the same time).
  **Whether the board runs when fed from the `5V` pin has not been checked** (8-3). Programming needs the USB-C cable
- The on-board LED (pin 15) is on the board itself and needs no wiring

### Building it with the Tang Nano 9K

<details><summary>Wiring diagram, pin table, constraints and synthesis results for the 9K (Fig. 5)</summary>

On the 9K (8-2), the schematic is Fig. 6 of 9-2 (IO36 ← DIO2, IO37 → DIO1, IO38 → DIO0), and the wiring diagram is the same as Fig. 7 of 9-2. Fig. 5 shows it with the battery wiring drawn in.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/breadboard/06-metastable-2.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 5 With the 9K, IO38→DIO0, IO37→DIO1, IO36←DIO2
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
    label: AD3 Logic/Patterns
    pins: [DIO0, DIO1, DIO2, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
  - -t39 -- -b39 black
  - AD.GND -- -b15 black
  - AD.DIO0 -- j10 green
  - AD.DIO1 -- j11 yellow
  - AD.DIO2 -- j12 blue
```

</details>

- The parts are the same as for the 20K, with U1 replaced by a Sipeed Tang Nano 9K (GW1NR-9) and the breadboard by a full one (63 columns)

| Signal | 20K pin | 9K pin |
| --- | --- | --- |
| `clk` (the board's 27 MHz) | 4 (8-25) | 52 |
| `err_out` (DIO0) | IO73 (position 01) | IO38 (position 01) |
| `sync_out` (DIO1) | IO74 (position 02) | IO37 (position 02) |
| `async_in` (DIO2) | IO77 (position 05) | IO36 (position 03) |
| `led_n` (on-board LED, lit at 0) | 15 (8-25) | 10 |

Only the 5 `IO_LOC` lines change in the constraints file. The file is `sim/06-metastable.cst` (`sync2.cst` of 9-2 with pin 10 for `led_n` added).

```text
IO_LOC "clk" 52;
IO_LOC "async_in" 36;
IO_LOC "sync_out" 37;
IO_LOC "err_out" 38;
IO_LOC "led_n" 10;
```

For the 9K, synthesis and place-and-route are run with the part names changed.

```bash
# bash on WSL2
yosys -p "read_verilog top_meta.v meta_detect.v; synth_gowin -top top_meta -json m.json; stat"
nextpnr-himbaechel --json m.json --write pm.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=meta.cst --freq 27
gowin_pack -d GW1N-9C -o m.fs pm.json
```

- Synthesis gives DFF 20 and DFFE 1, the same as the 20K. Both `ra` and `rb` remained
- `Max frequency` is 142.65 MHz (slowest path 7.01 ns), so the first stage can wait at least 37.04 − 7.01 = 30.03 ns to settle
- With a waiting time of 30.03 ns, the MTBF guide is log10(MTBF / s) = 257.10 (with the model's assumed values W = 100 ps, τ = 50 ps). Only 3.88 ns shorter than the 33.91 ns of the 20K, it makes the MTBF guide less than 1/10<sup>33</sup>. That is still far longer than the age of the universe (of the order of 10<sup>17</sup> seconds)
- The 9K and the 20K use different FPGA families, so τ and the window width (the assumed values of this exercise) are not necessarily the same either

</details>

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA board. Power and programming over USB-C |
| — | Breadboard (half, 30 columns) | 1 | as in 9-2 |
| — | Jumper wire | 9 | as in 9-2 (3 for GND, 3 for DIO, 3 for the battery +) |
| BAT | 3 AA batteries and battery box (4.5 V) | 1 | Power supply for running away from the PC (8-3) |
| D<sub>1</sub> | 1N5819 (Schottky diode) | 1 | Stops the USB 5 V from flowing into the batteries |
| AD | Analog Discovery 3 | 1 | DIO2 is Patterns (output), DIO0 and DIO1 are Logic (input) |

The supply is **3.3 V** (the FPGA pins), not the book's default 5 V. 5 V on an FPGA pin would destroy it (0-3). Set the AD3 DIO to 3.3 V (0-4).

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Patterns | DIO2 as Clock 1 MHz, duty cycle 50 %. Runs on the AD3's internal clock, unrelated to the FPGA's 27 MHz (as in 9-2) |
| Logic | Enable DIO0 (`err_out`) only. DIO at 3.3 V |
| Time base | 300 ms/div (3 s window) |
| Sampling | 10 kS/s (1 sample is 100 µs). A stretched `err_out` (2.43 ms) spans 24 samples. 3 s is 30 000 samples, which fits in one capture of 32 768 samples |
| Trigger | none (Repeated keeps capturing windows). If disagreements occur, stop at the rising edge of DIO0 (Single) |

## Expected Logic screen

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/logic/06-metastable-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 err_out never goes to 1 in 3 s (MTBF guide 10^290 s)
device: ad3
time: 300ms/div
sample: 10kHz
signals:
  err_out: dio0 low
cursors: [500ms, 2.5s]
```

</details>

## Values to check

Calculated values and values from the tools. Not measured with the AD3. The disagreements counted on hardware are in the next section, "Counted on hardware".

| Item | Value to check | Where it comes from |
| --- | --- | --- |
| Time the first stage can wait | 33.91 ns or more | 37.04 ns − 3.13 ns (nextpnr estimate) |
| Number of disagreements | 0 (MTBF guide 10<sup>290</sup> seconds) | calculated value (τ and W are assumed values) |
| Number of disagreements (hardware) | 0 (27 MHz, 400 million edges) | counted inside the 20K ("Counted on hardware"). When watching with the AD3, check that the on-board LED does not light and that `err_out` never shows a 1 |
| Delay of `sync_out` | 37.04–74.07 ns (as in 9-2) | calculated value |

If the count is 0, it does not contradict the model's guide. If even one appears, suspect a wiring mistake first
(`async_in` floating, GND not common) rather than too short a waiting time. To shorten the waiting time, raise the clock with the PLL of 8-10.
Even at 594 MHz no disagreement appeared (next section).

### Counted on hardware

Two copies of `meta_detect` were put in a Tang Nano 20K: one at 27 MHz as in the text, the other at 594 MHz (27 MHz × 22) from the PLL.
The input was the square wave of the clock chip MS5351 on the board (15-9; a crystal separate from the board's 27 MHz), fed from pin 11 to both at once.
The disagreements and the edges of the second stage were counted and sent to the PC over the board's USB serial (`npm run fpga:hw -- 9-6 9-6-long`, 2026-12-17).
`meta_detect` is unchanged from the text.

| Clock | Time the first stage can wait (estimate) | Input | Counted for | Edges of the second stage | Disagreements |
| --- | --- | --- | --- | --- | --- |
| 27 MHz | 33.91 ns or more | 1 MHz | 5 seconds | 9,999,949 | 0 |
| 27 MHz | same | 10 MHz | 20 seconds + 600 seconds | 12.4 billion | 0 |
| 594 MHz | 0.89 ns | 1 MHz | 5 seconds | 9,999,950 | 0 |
| 594 MHz | same | 10 MHz | 20 seconds + 600 seconds | 12.4 billion | 0 |

- **At 27 MHz there was not a single disagreement, as the text answers.** The number of edges agreed with twice the input frequency × the seconds to within 0.001 %, so every edge reached the second stage
- One period at 594 MHz is 1.684 ns. The path delay from the first stage to the second is 0.795 ns with the slow values of nextpnr's SDF (FF clock-to-output 0.231 ns, routing 0.155 ns, LUT 0.370 ns, setup 0.035 ns and others), so the waiting time is 0.89 ns.
  Adding the typical values gives 0.97 ns
- With the model's assumed values in the text (window 100 ps, τ 50 ps), the expected disagreements while taking 10 MHz for 10 minutes at 594 MHz were about 14 for a waiting time of 0.89 ns, and about 2.5 for 0.97 ns.
  The actual count was 0, so the assumed values seem pessimistic for this FPGA. But the expectation changes 5-fold with a 0.1 ns difference in the waiting time. The real waiting time is not known, so the values of τ and the window width could not be determined
- The PLL output goes up to 625 MHz (8-10). Going above 594 MHz shortens the waiting time by less than 0.1 ns
- The disagreements on the 594 MHz side were counted with an FF that toggles on each one, taken in at 27 MHz. Two disagreements within one 27 MHz clock count as one. This time the count was 0, so nothing was missed
- Whether the monitor really counts was checked with a broken circuit where FFb takes the input directly instead of the first stage. A disagreement appeared at every input change: in 20 seconds at 10 MHz, 398.66 million on the 27 MHz side and 394.04 million on the 594 MHz side

## Verification by simulation

The files are `sim/06-metastable.v`, `sim/06-metastable-top.v`, `sim/06-metastable-20k.cst`, `sim/06-metastable.cst`, `sim/06-metastable-model.v`, `sim/06-metastable-tb.v`.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (Verilator 5.042, `-Wall`, `top_meta` and `meta_detect`) | 0 warnings | 0 (in `sim/` the file names differ, so `-Wno-DECLFILENAME` was added) | Agrees |
| model (Icarus Verilog 12.0, `-Wall`) | the `text` in the text | the same lines came out | Agrees |
| times in Fig. 2 | edges of D, Q1 and Q | VCD values (in 1 fs steps) rounded to 1 ps | Agrees |
| synthesis (Yosys 0.70+16, 20K) | DFF 20, DFFE 1 | same | Agrees |
| place-and-route (20K, nextpnr-himbaechel 0.11.1-179, `--freq 27`) | 319.80 MHz, slowest path 3.13 ns | same (PASS at 27.00 MHz). LUT4 43, ALU 18, DFF 21, IOB 5 | Agrees |
| model MTBF (waiting time 33.91 ns) | log10 = 290.81 | same (Icarus Verilog 14.0 devel) | Agrees |
| `gowin_pack` (20K) | a bitstream is made | the `.fs` was made (not programmed) | Agrees |
| 9K synthesis (Yosys 0.70+16) | DFF 20, DFFE 1 | same. With `ra` and `rb` as plain `reg` with `(* keep *)`, 18 FFs (DFF 2, DFFE 16) and `rb`, `err`, `seen` disappeared | Agrees |
| 9K place-and-route | 142.65 MHz, slowest path 7.01 ns | same (PASS at 27.00 MHz). LUT4 43, ALU 18, DFF 21 | Agrees |
| 9K model MTBF (waiting time 30.03 ns) | log10 = 257.10 | same (run with the testbench value changed to 30.03) | Agrees |

Numbers not checked: the real τ and window width of the GW2AR-18 and the GW1NR-9 (not in the datasheets; on the 20K no disagreement appeared even at 594 MHz, so they could not be determined), the number of disagreements on a real 9K, and `err_out` seen with the AD3.

## Sources

Original work. The form of the MTBF equation (the waiting time in the exponent, divided by the window width, the clock and the number of input changes) is the standard equation found in explanations of metastability.

See also: [Metastability (electronics) (Wikipedia)](https://en.wikipedia.org/wiki/Metastability_(electronics)), [Icarus Verilog](https://steveicarus.github.io/iverilog/), [Apicula](https://github.com/YosysHQ/apicula)
