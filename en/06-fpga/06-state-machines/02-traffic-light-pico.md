---
book: fpga
chapter: 6
id: 6-2
title: Traffic light — green, yellow, red and a pedestrian button
tier: 50
source: 自作
board: BB
device: PICO
ja: 5517c4dd977e3d8b4e936db4d1d582987c0b25e7
---

# 6-2 Traffic light — green, yellow, red and a pedestrian button

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passes the Verilator lint and was run for 30 seconds in a simulation on a PC.
> Programming the Pico 2, lighting the LEDs and measuring with the AD3 have not been checked.
> The "Values to check" are simulated and calculated values, not measured ones.

The traffic light drawn in the browser in 4-4 runs on the Soft-FPGA of the Pico 2 and lights LEDs on a breadboard.
The Verilog is `traffic_fsm2` of 6-1 as it is; only the lengths are changed to seconds.

- The car signal is 3 LEDs (green, yellow, red). The pedestrian lamp is the LED on the Pico 2 board (GP25)
- The pedestrian button is one push button. When it is pressed, the next yellow is followed by "pedestrian green" (WALK) instead of red
- The clock is fixed at **1 kHz (1 clock = 1 ms)** with the timer interrupt of 5-7. Unless it is fixed, the Soft-FPGA clock
  changes with the size of the circuit (5-6), and lengths set in seconds are not kept

1 clock of 1 ms is expected to be much longer than the computation of one clock for a circuit of this size (measured in 5-5 and 5-6).
Whether it is in time is checked with the method of 5-9.

## State diagram

The same as 6-1, with the lengths in seconds.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/plantuml/02-traffic-light-pico.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"

[*] --> GREEN : reset
GREEN --> YELLOW : 6 s
YELLOW --> RED : 2 s, btn_req = 0
YELLOW --> WALK : 2 s, btn_req = 1
RED --> GREEN : 4 s
WALK --> GREEN : 5 s\nclear btn_req to 0
@enduml
```

</details>

| State | Green (GP15) | Yellow (GP14) | Red (GP16) | Pedestrian (GP25) | Length |
| --- | --- | --- | --- | --- | --- |
| GREEN | 1 | 0 | 0 | 0 | 6 s |
| YELLOW | 0 | 1 | 0 | 0 | 2 s |
| RED | 0 | 0 | 1 | 0 | 4 s |
| WALK | 0 | 0 | 1 | 1 | 5 s |

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/circuit/02-traffic-light-pico.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 LEDs on GP15, GP14, GP16, push button on GP0
parts:
  U1: pico2 4,6 mirror
  GRN: port 6.5,9.8
  YEL: port 6.5,9.4
  BTN: port 6.5,2.2
  RED: port 1.5,9.8
  G0: ground 1.5,3.4
  GRN: port 8.5,3
  D1: led 8.5,3 8.5,5 green
  R1: resistor 8.5,5 8.5,7 330
  G1: ground 8.5,7
  YEL: port 11,3
  D2: led 11,3 11,5 yellow
  R2: resistor 11,5 11,7 330
  G2: ground 11,7
  RED: port 13.5,3
  D3: led 13.5,3 13.5,5 red
  R3: resistor 13.5,5 13.5,7 330
  G3: ground 13.5,7
  BTN: port 16,3
  SW1: button 16,4 16,6 l=$\mathrm{SW1}$
  G4: ground 16,6
  AD:
    type: device
    at: 19.5,9
    label: AD3
    pins: [DIO0, DIO1, DIO2, DIO3, GND]
  GRN: port 18,8.17
  YEL: port 18,8.58
  RED: port 18,9
  BTN: port 18,9.42
  G5: ground 18,10.4
wires:
  - U1.GP15 |- 6.5,9.8
  - U1.GP14 |- 6.5,9.4
  - U1.GP0 |- 6.5,2.2
  - U1.GP16 |- 1.5,9.8
  - U1.GND38 |- 1.5,3 -- 1.5,3.4
  - 16,3 -- 16,4
  - AD.DIO0 |- 18,8.17
  - AD.DIO1 |- 18,8.58
  - AD.DIO2 |- 18,9
  - AD.DIO3 |- 18,9.42
  - AD.GND |- 18,9.83 -- 18,10.4
style:
  pitch: 1.2
  grid: on
```

</details>

- Instead of drawn wires, **ports with the same name (a white circle and a name) are connected**. `GRN` from GP15 of U1 connects to `GRN` above D1 and to `GRN` on DIO0 of the AD3
- An LED lights when its GPIO is 1 (3.3 V). The 330 Ω resistor sits between the LED cathode and GND
- The push button is between GP0 and GND. GP0 is pulled up inside the Pico 2 (no external resistor). Released it reads 1, pressed it reads 0.
  It is not a pull-down because the RP2350 pull-down has a bug (erratum E9). Soft-FPGA-TD4 also reads its DIP switch with pull-ups
- The AD3 only reads 4 lines with DIO0–DIO3. It puts nothing out

## Parts

| Part | Value or part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | 1 | runs the Soft-FPGA. Powered from USB |
| D1 | 5 mm LED, green | 1 | car green |
| D2 | 5 mm LED, yellow | 1 | car yellow |
| D3 | 5 mm LED, red | 1 | car red |
| R1–R3 | 330 Ω (E24), 1/4 W | 3 | set the LED current |
| SW1 | tactile switch (4 pins) | 1 | pedestrian button |
| — | breadboard (full, 63 columns) | 1 | |
| — | jumper wires | about 15 | |
| AD | Analog Discovery 3 | 1 | measures 4 lines with Logic |

The supply is **3.3 V** (the Pico 2 GPIO), not the book's default 5 V, because 5 V on a Pico 2 pin damages it (0-3).
The LED current is (3.3 V − 2.0 V) ÷ 330 Ω ≈ 4 mA (an estimate, taking the LED forward voltage as 2.0 V).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/breadboard/02-traffic-light-pico.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 Pico 2 with 3 LEDs and a button, 4 lines to AD3 Logic
board: full
parts:
  MCU: pico2 @ h5
  SW1: button @ e1
  D1: led f30(A) f32(K) green i=3.9mA vf=2.0V
  R1: resistor j32 -b32 330
  D2: led f36(A) f38(K) yellow i=3.9mA vf=2.0V
  R2: resistor j38 -b38 330
  D3: led g42(A) g44(K) red i=3.9mA vf=2.0V
  R3: resistor j44 -b44 330
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO3, DIO0, DIO1, DIO2, GND]
wires:
  - a7 -- -t7 black
  - a1 -- -t1 black
  - -t63 -- -b63 black
  - i5 -- i3 blue
  - i24 -- i30 white
  - j23 -- j26 orange
  - h26 -- h36 orange
  - b24 -- b42 gray
  - e42 -- f42 gray
  - AD.DIO3 -- j3 purple
  - AD.DIO0 -- j30 green
  - AD.DIO1 -- j36 green
  - AD.DIO2 -- j42 green
  - AD.GND -- -b50 black
```

</details>

- The Pico 2 goes in at `@ h5` with its USB to the left (as in 0-4). In the lower row of pins (row h), pin 19 GP14 is in column 23 and pin 20 GP15 in column 24. In the upper row (row c), pin 21 GP16 is in column 24 and pin 38 GND in column 7
- Green (D1) gets GP15 over a white wire to column 30. Yellow (D2) gets GP14 over two orange wires (to column 26 in row j, then to column 36 in row h). Red (D3) gets GP16 over a gray wire to column 42 in the upper block, and a short gray wire across the gap brings it down to the lower block
- Each LED goes into rows f and g with the long pin (anode) on the left, and a 330 Ω resistor stands from the cathode column to the lower − rail (GND)
- The push button (SW1) crosses the gap at the left end. The lower side (column 3) gets a blue wire from GP0, and the upper side (column 1) a black wire to the upper − rail. Pressing the button connects the upper and lower sides
- GND goes from pin 38 of the Pico 2 (column 7) to the upper − rail. The upper and lower − rails are joined at the right end (column 63). No red wire is used (no + supply is spread on the breadboard)
- The AD3 DIO wires are green and purple, GND is black. DIO0 goes to column 30 of the green LED, DIO1 to column 36 of the yellow one, DIO2 to column 42 of the red one, and DIO3 to column 3 of the button, each in row j
- Power comes from the USB of the Pico 2. The current through the breadboard is 15 mA or less for the 3 LEDs (an estimate) and the signals are 1 Hz or slower, within the limits of a breadboard

## Verilog

`traffic_fsm2.v` of 6-1 is used as it is, plus a top level `traffic_top.v` for the Pico 2.

```verilog
// Top level for the Pico 2. The clock is fixed at CLK_HZ with the method of 5-7. Times are written in seconds
module traffic_top #(
    parameter CLK_HZ = 1000
) (
    input        clk,
    input        rst,
    input        btn_n,     // push button. 0 when pressed (pull-up inside the Pico 2)
    output       led_green,
    output       led_yellow,
    output       led_red,
    output       led_walk,
    output [1:0] o_state    // watched by the test. Not put on a pin
);
    traffic_fsm2 #(
        .W          (16),
        .GREEN_TIME (6 * CLK_HZ),
        .YELLOW_TIME(2 * CLK_HZ),
        .RED_TIME   (4 * CLK_HZ),
        .WALK_TIME  (5 * CLK_HZ)
    ) u_fsm (
        .clk   (clk),
        .rst   (rst),
        .btn   (~btn_n),
        .red   (led_red),
        .yellow(led_yellow),
        .green (led_green),
        .walk  (led_walk),
        .state (o_state)
    );
endmodule
```

- A length is "seconds × `CLK_HZ`" clocks. At 1 kHz, GREEN is 6000 clocks. The width `W` of `timer` is 16 (up to 65 535 clocks = 65 s)
- The button reads 0 when pressed, so `~btn_n` turns it into 1 before passing it on
- The pedestrian button is not debounced (contact bounce is the jitter of a few ms at the moment of pressing, 6-3). `btn_req` is a memory that is only ever set to 1, so the result is the same however many times it bounces

The Verilator lint passes with no warnings (`verilator --lint-only -Wall --top-module traffic_top traffic_top.v traffic_fsm2.v`, checked).

### Pico 2 pin assignment

How to build the Pico 2 program (the three steps of the main loop, and the clock fixed by a timer interrupt) is in 5-3 and 5-7.
A working model is `verilator-TD4/main.cpp` of [Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4);
replace the part that connects the DIP switch (input) and the LEDs (output) to GPIO with this table.

| Verilog | Pico 2 | Direction | Setting |
| --- | --- | --- | --- |
| `clk` | (no pin) | — | changed 0 → 1 and evaluated by a timer interrupt every 1 ms (5-7) |
| `rst` | (no pin) | — | 1 only for the first clock after start-up |
| `btn_n` | GP0 | input | enable the internal pull-up |
| `led_green` | GP15 | output | |
| `led_yellow` | GP14 | output | |
| `led_red` | GP16 | output | |
| `led_walk` | GP25 | output | the LED on the Pico 2 board |
| `o_state` | (no pin) | — | not used |

## Run it — simulation on a PC

With `CLK_HZ` set to 1000, run 30 seconds (30,000 clocks). The button is pressed for 0.2 s from 1.0 s.

```verilog
// Run 30 s at CLK_HZ = 1000 (1 clock = 1 ms). Press the button for 0.2 s from 1.0 s
module tb_top;
    reg clk;
    reg rst;
    reg btn_n;
    wire g, y, r, w;
    wire [1:0] st;

    traffic_top #(.CLK_HZ(1000)) dut (
        .clk(clk), .rst(rst), .btn_n(btn_n),
        .led_green(g), .led_yellow(y), .led_red(r), .led_walk(w), .o_state(st));

    integer ms;
    reg [3:0] last;
    initial begin
        clk = 1'b0; rst = 1'b1; btn_n = 1'b1;
        #1 clk = 1'b1; #1 clk = 1'b0;
        rst = 1'b0;
        last = 4'bxxxx;
        for (ms = 0; ms < 30000; ms = ms + 1) begin
            btn_n = !(ms >= 1000 && ms < 1200);
            #0.5;
            if ({g, y, r, w} !== last)
                $display("%6.3f s  green=%b yellow=%b red=%b walk=%b", ms / 1000.0, g, y, r, w);
            last = {g, y, r, w};
            #0.5 clk = 1'b1; #1 clk = 1'b0;
        end
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_top tb_top.v traffic_top.v traffic_fsm2.v
./obj_dir/Vtb_top
```

```text
 0.000 s  green=1 yellow=0 red=0 walk=0
 6.000 s  green=0 yellow=1 red=0 walk=0
 8.000 s  green=0 yellow=0 red=1 walk=1
13.000 s  green=1 yellow=0 red=0 walk=0
19.000 s  green=0 yellow=1 red=0 walk=0
21.000 s  green=0 yellow=0 red=1 walk=0
25.000 s  green=1 yellow=0 red=0 walk=0
```

In the first round the button was pressed, so yellow is followed by red plus pedestrian (8–13 s). In the second round it was not, so yellow is followed by red only (21–25 s).
Time 0 s is right after the reset (run with Verilator 5.042).

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | enable DIO0 (green), DIO1 (yellow), DIO2 (red) and DIO3 (button). DIO at 3.3 V. Common GND (0-4) |
| Time base | 3 s/div (30 s over 10 divisions). Sampling at 1 kS/s (30,000 samples in 30 s, within the 32 768 samples per line of the AD3) |
| Trigger | falling edge of DIO3 (button). Show 1 s before the trigger |

The fastest change is the 0.2 s for which the button was held. 1 kS/s is 200 times that and meets the rough guide for Logic sampling (at least 4 times the fastest change).

## Expected Logic screen

The simulated times are copied as they are. The button is taken as pressed for 0.2 s from 1.0 s.
The bounce of the button (contact bounce) is not drawn (6-3 looks at it).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/logic/02-traffic-light-pico.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 After a press, red lasts 5 s (WALK), else 4 s
device: ad3
time: 3s/div
start: -1s
sample: 1kHz
signals:
  BTN: dio3 edges 0s=1 1s=0 1.2s=1
  GREEN: dio0 edges 0s=1 6s=0 13s=1 19s=0 25s=1
  YELLOW: dio1 edges 0s=0 6s=1 8s=0 19s=1 21s=0
  RED: dio2 edges 0s=0 8s=1 13s=0 21s=1 25s=0
cursors: [10.5s, 23s]
trigger: BTN falling at 1s
```

</details>

- X1 (10.5 s) is inside WALK of the first round. RED is 1 (the pedestrian lamp is on GP25, so it does not appear in Logic)
- X2 (23 s) is inside RED of the second round. RED is 1 in both, but the lengths differ (5 s from 8 to 13 s, and 4 s from 21 to 25 s)
- GREEN is 6 s and YELLOW 2 s. The times of the changes can be read on the Logic screen

## Values to check

Simulated values. Not measured on hardware. Read the times of the changes in Logic and add them to this table.

| What to look at | Simulation | Hardware (measure and fill in) |
| --- | --- | --- |
| length of GREEN | 6.000 s (6000 clocks) | |
| length of YELLOW | 2.000 s | |
| length of RED (WALK) after a button press | 5.000 s | |
| length of RED with no button press | 4.000 s | |
| from the button press until WALK | 7.0 s (depends on when it was pressed: the rest of GREEN + 2 s of YELLOW) | |
| current of one LED | about 4 mA (estimate) | |

On hardware, the lengths depend on the accuracy of the clock fixed in 5-7. If one clock is off from 1.000 ms, the 6 s is off by the same ratio.

## Verification by simulation (including items out of scope)

`traffic_top` and the test `tb_top` of the text were extracted and run again with Verilator 5.042. `traffic_fsm2` is the one of 6-1
(`sim/01-fsm-template.v`). The sources are `sim/02-traffic-light-pico.v` (`traffic_top`) and `sim/02-traffic-light-pico-tb.v`.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`--top-module traffic_top`, `-Wall`) | no warnings | 0 warnings | Agrees |
| changes in 30 s | 7 lines at 0, 6, 8, 13, 19, 21, 25 s | all 7 lines the same (and the same lamp combinations) | Agrees |
| lengths of GREEN and YELLOW | 6 s and 2 s | 6.000 s and 2.000 s (0→6→8 s, 13→19→21 s) | Agrees |
| RED (WALK) after a button press | 5 s | 5.000 s (8→13 s) | Agrees |
| RED with no press | 4 s | 4.000 s (21→25 s) | Agrees |
| from the press until WALK | 7.0 s | pressed at 1.0 s, entered at 8.0 s = 7.0 s | Agrees |
| current of one LED | about 4 mA | (3.3 − 2.0) ÷ 330 = 3.9 mA (calculation only) | Agrees as a calculated value |

What could not be checked:

- programming the Pico 2, lighting the LEDs, the AD3 Logic screen and the accuracy of one clock on hardware (the precision of the timer of 5-7). These need hardware
- the connections of the schematic and the wiring diagram are not looked at in this check (they are within the scope of `npm run check`)

## Sources

Original work. The traffic-light state machine is `examples/02-traffic-fsm` (4-4) of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) and 6-1.
The way of running Verilog on the Pico 2 is `verilator-TD4/main.cpp` of [tommie-jp/Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4).
The RP2350 pull-down bug (E9) is in the errata of Raspberry Pi's RP2350 datasheet and in `etc/10-E9-internal-pull-down-registor.pdf` of Soft-FPGA-TD4.
