---
book: fpga
chapter: 6
id: 6-3
title: Debouncing a push button
tier: 50
source: 自作
board: BB
device: PICO
ja: 5fc5cf92aafbb585b538852de4060de699b66df5
---

# 6-3 Debouncing a push button

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passes the Verilator lint and was checked in a simulation on a PC
> with a bouncing press, a clean press and a short glitch. Programming the Pico 2 and measuring with the AD3 have not been done.
> The button bounce in Fig. 4 is **a shape placed as an example**, not a measured waveform.

The contacts of a push button make and break several times at the moment it is pressed. This is called contact bounce.
If the input is read while it bounces, one press looks like several.

This exercise writes a circuit in Verilog that **accepts the button value once it has stayed the same for 20 ms**, and compares the result before and after debouncing on LEDs.

- D1 (green): toggles every time the raw input changes 1 → 0. A bounce makes it change two or three times, and it can end up off even though the button was pressed
- D2 (yellow): toggles on every press after debouncing. One press always changes it exactly once
- D3 (red): the debounced value. Lit only while the button is held. It lights about 20 ms after the press

The breadboard is the same as in 6-2 (only the roles of the LEDs change). As in 6-2, the clock is fixed at **1 kHz** with the method of 5-7.
20 ms is 20 clocks.

## State diagram

The debouncer is a small state machine that holds "the value accepted now" (`clean_n`) and "how many clocks a different value has lasted" (`cnt`).

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/plantuml/03-debounce.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"

[*] --> Released : reset
Released --> Released : input is 1 (cnt to 0)\nor 0 for under 20 clocks
Released --> Pressed : input stays 0\nfor 20 clocks (press to 1)
Pressed --> Pressed : input is 0 (cnt to 0)\nor 1 for under 20 clocks
Pressed --> Released : input stays 1\nfor 20 clocks
@enduml
```

</details>

- The state is the single bit `clean_n` (1 = released, 0 = pressed). `cnt` is data attached to the state, in the same role as `timer` in 6-1
- When the input goes back to the same value as the present state, `cnt` starts counting again from 0. While the button bounces, it never reaches 20
- On the clock that moves to the pressed state, `press` is 1 for one clock only

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/circuit/03-debounce.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Button on GP0, results on LEDs at GP15, GP14, GP16
parts:
  U1: pico2 4,6 mirror
  RAW: port 6.5,9.8
  CLN: port 6.5,9.4
  BTN: port 6.5,2.2
  HLD: port 1.5,9.8
  G0: ground 1.5,3.4
  RAW: port 8.5,3
  D1: led 8.5,3 8.5,5 green
  R1: resistor 8.5,5 8.5,7 330
  G1: ground 8.5,7
  CLN: port 11,3
  D2: led 11,3 11,5 yellow
  R2: resistor 11,5 11,7 330
  G2: ground 11,7
  HLD: port 13.5,3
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
  RAW: port 18,8.17
  CLN: port 18,8.58
  HLD: port 18,9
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

- The circuit is the same as in 6-2. Instead of drawn wires, ports with the same name are connected
- `RAW` is D1 (toggled by the raw input), `CLN` is D2 (toggled after debouncing), `HLD` is D3 (the debounced value) and `BTN` is the push button
- The push button is between GP0 and GND. GP0 is pulled up inside the Pico 2 (6-2). Released it reads 1, pressed it reads 0
- The AD3 reads the button voltage (the bouncing input) with DIO3 and the signals of the 3 LEDs with DIO0–DIO2

## Parts

The same as 6-2.

| Part | Value or part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | 1 | runs the Soft-FPGA. Powered from USB |
| D1–D3 | 5 mm LED, green, yellow, red | 1 each | raw input, after debouncing, while held |
| R1–R3 | 330 Ω, E24, 1/4 W | 3 | set the LED current |
| SW1 | tactile switch (4 pins) | 1 | the button whose bounce is watched |
| — | breadboard (full, 63 columns) | 1 | |
| AD | Analog Discovery 3 | 1 | measures 4 lines with Logic |

The supply is 3.3 V (the Pico 2 GPIO). It departs from the book's default 5 V because 5 V on a Pico 2 pin damages it (0-3).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/breadboard/03-debounce.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 The breadboard of 6-2, button bounce on AD3 DIO3
board: full
parts:
  MCU: pico2 @ h5
  SW1: button @ e1
  D1: led f30(A) f32(K) green i=3.9mA vf=2.1V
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

- The same wiring as Fig. 3 of 6-2. D1 (column 30) is GP15, D2 (column 36) GP14, D3 (column 42) GP16 and the button (column 3) GP0
- DIO3 of the AD3 (purple) goes into column 3 of the button and watches the bouncing input as it is. DIO0–DIO2 (green) go to the columns of the 3 LEDs
- Power comes from the USB of the Pico 2. The current through the breadboard is 15 mA or less for the 3 LEDs (an estimate)

## Verilog

### debounce.v — removing the bounce

```verilog
// Take the push button (0 when pressed) through 2 stages and accept a value once it has lasted N clocks.
// Set press to 1 for one clock only at the moment of the press
module debounce #(
    parameter N = 20                 // how many clocks before a value is accepted (20 ms at 1 kHz)
) (
    input      clk,
    input      rst,
    input      btn_n,
    output reg clean_n,              // debounced value (0 when pressed)
    output     press
);
    localparam W = $clog2(N);
    localparam [W-1:0] LAST = N[W-1:0] - 1'b1;

    reg [1:0]   sync;                // takes an input that changes regardless of the clock through 2 stages
    reg [W-1:0] cnt;                 // how many clocks a value different from clean_n has lasted
    reg         clean_d;             // clean_n one clock earlier

    always @(posedge clk)
        if (rst) begin
            sync    <= 2'b11;
            cnt     <= {W{1'b0}};
            clean_n <= 1'b1;
        end else begin
            sync <= {sync[0], btn_n};
            if (sync[1] == clean_n)
                cnt <= {W{1'b0}};            // back to the same value, so count again
            else if (cnt == LAST) begin
                clean_n <= sync[1];          // lasted N clocks, so accept it
                cnt     <= {W{1'b0}};
            end else
                cnt <= cnt + 1'b1;
        end

    always @(posedge clk)
        if (rst) clean_d <= 1'b1;
        else     clean_d <= clean_n;

    assign press = clean_d & ~clean_n;       // 1 only on the clock where it changed 1 -> 0
endmodule
```

- The 2 stages of `sync` receive the button signal, which changes regardless of the clock (9-2). Only the second stage `sync[1]` is used
- `cnt` is the number of clocks on which `sync[1]` differs from `clean_n`. It goes back to 0 when the value returns. After `N` in a row, `clean_n` is changed
- `press` is 1 only on the clock where `clean_n` changes from 1 to 0. Holding the button gives it only once
- `N` is a `parameter`, so it can be set in milliseconds for any clock (`CLK_HZ / 50` in `debounce_top` below)

### debounce_top.v — top level for the Pico 2

```verilog
// Toggle an LED on every press. D1 uses the raw input, D2 the input after debouncing
module debounce_top #(
    parameter CLK_HZ = 1000
) (
    input      clk,
    input      rst,
    input      btn_n,       // GP0. 0 when pressed
    output reg led_raw,     // GP15 (D1). Toggles on every falling edge of the raw input
    output reg led_clean,   // GP14 (D2). Toggles on every press
    output     led_hold     // GP16 (D3). The debounced value, 1 while held
);
    wire clean_n;
    wire press;

    debounce #(.N(CLK_HZ / 50)) u_db (      // 1/50 s = 20 ms
        .clk(clk), .rst(rst), .btn_n(btn_n), .clean_n(clean_n), .press(press));

    // The raw input also goes through 2 stages before its falling edge is detected (same number of stages as D2)
    reg [2:0] raw;
    always @(posedge clk)
        if (rst) raw <= 3'b111;
        else     raw <= {raw[1:0], btn_n};
    wire raw_fall = raw[2] & ~raw[1];

    always @(posedge clk)
        if (rst) begin
            led_raw   <= 1'b0;
            led_clean <= 1'b0;
        end else begin
            if (raw_fall) led_raw   <= ~led_raw;
            if (press)    led_clean <= ~led_clean;
        end

    assign led_hold = ~clean_n;
endmodule
```

- The D1 side also goes through 2 stages before its falling edge is detected. The only difference from D2 is whether "it lasted 20 clocks" is checked
- The clock button of 12-4 (`button.v`) is written another way: it reads twice, 10 ms apart. Both share the idea of "ignoring changes that last only a short time"

The Verilator lint passes for both with no warnings (`verilator --lint-only -Wall --top-module debounce_top debounce_top.v debounce.v`, checked).

### Pico 2 pin assignment

Built in the same way as 6-2 (5-3 and 5-7; the model is `verilator-TD4/main.cpp` of Soft-FPGA-TD4).

| Verilog | Pico 2 | Direction | Setting |
| --- | --- | --- | --- |
| `clk` | (no pin) | — | changed 0 → 1 and evaluated by a timer interrupt every 1 ms (5-7) |
| `rst` | (no pin) | — | 1 only for the first clock after start-up |
| `btn_n` | GP0 | input | enable the internal pull-up |
| `led_raw` | GP15 | output | D1 |
| `led_clean` | GP14 | output | D2 |
| `led_hold` | GP16 | output | D3 |

The Soft-FPGA reads GP0 only once every 1 ms. A bounce shorter than 1 ms may not be read at all.
How many times D1 toggles depends on how the shape of the bounce lines up with the times of reading.

## Run it — simulation on a PC

With the clock at 1 kHz (rising edges at 0.5 ms, 1.5 ms, 2.5 ms and so on), feed in these three:

1. Press at 10 ms with 3.1 ms of bounce (opens at 10.8 ms, closes at 11.6 ms, opens at 12.2 ms, held from 13.1 ms). Release at 200 ms
2. Press without bounce at 400 ms, release at 600 ms
3. A glitch that goes L for only 5 ms from 800 ms (a short disturbance, not a press)

```verilog
`timescale 1us / 100ns
// With a 1 kHz clock, feed a bouncing press, a clean press and a 5 ms glitch.
// Print the times at which the outputs change, and check that press appears only twice (the bouncing press and the clean press)
module tb_debounce;
    reg clk;
    reg rst;
    reg btn_n;
    wire led_raw, led_clean, led_hold;

    debounce_top #(.CLK_HZ(1000)) dut (
        .clk(clk), .rst(rst), .btn_n(btn_n),
        .led_raw(led_raw), .led_clean(led_clean), .led_hold(led_hold));

    // rising clock edges at 0.5 ms, 1.5 ms, 2.5 ms ...
    initial begin
        clk = 1'b0;
        #500;
        forever begin clk = 1'b1; #500; clk = 1'b0; #500; end
    end

    integer presses = 0;
    always @(posedge clk) if (dut.press) presses = presses + 1;

    always @(led_raw or led_clean or led_hold)
        if (!rst) $display("%8.1f ms  raw=%b clean=%b hold=%b", $realtime / 1000.0, led_raw, led_clean, led_hold);

    initial begin
        rst = 1'b1; btn_n = 1'b1;
        #2000 rst = 1'b0;                                  // release the reset at 2 ms
        // bouncing press: press at 10 ms, bouncing for 3.1 ms
        #8000  btn_n = 1'b0;   // 10.0 ms
        #800   btn_n = 1'b1;   // 10.8
        #800   btn_n = 1'b0;   // 11.6
        #600   btn_n = 1'b1;   // 12.2
        #900   btn_n = 1'b0;   // 13.1 (held from here)
        // release at 200 ms, bouncing for 1.4 ms
        #186900 btn_n = 1'b1;  // 200.0
        #700   btn_n = 1'b0;   // 200.7
        #700   btn_n = 1'b1;   // 201.4
        // clean press: press at 400 ms, release at 600 ms
        #198600 btn_n = 1'b0;  // 400.0
        #200000 btn_n = 1'b1;  // 600.0
        // L for only 5 ms (glitch): 800 ms
        #200000 btn_n = 1'b0;  // 800.0
        #5000   btn_n = 1'b1;  // 805.0
        #100000;
        $display("press %0d", presses);
        if (presses == 2) $display("PASS");
        else              $display("FAIL");
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_debounce tb_debounce.v debounce_top.v debounce.v
./obj_dir/Vtb_debounce
```

```text
    12.5 ms  raw=1 clean=0 hold=0
    15.5 ms  raw=0 clean=0 hold=0
    34.5 ms  raw=0 clean=0 hold=1
    35.5 ms  raw=0 clean=1 hold=1
   221.5 ms  raw=0 clean=1 hold=0
   402.5 ms  raw=1 clean=1 hold=0
   421.5 ms  raw=1 clean=1 hold=1
   422.5 ms  raw=1 clean=0 hold=1
   621.5 ms  raw=1 clean=0 hold=0
   802.5 ms  raw=0 clean=0 hold=0
press 2
PASS
```

`press` appeared twice; neither the bouncing press nor the glitch gave an extra one (run with Verilator 5.042).

- Bouncing press: D1 (`raw`) came on at 12.5 ms and went off at 15.5 ms. One press toggled it twice, back to the same off state as before the press
- With the same press, D3 (`hold`) changed once at 34.5 ms and D2 (`clean`) once at 35.5 ms. That is a delay of 24.5 ms counted from the press at 10 ms
- With the clean press (400 ms), D1 changed at 402.5 ms (the 2 receiving stages) and D3 at 421.5 ms (20 more clocks)
- The 5 ms glitch (800 ms) toggled D1, but D2 and D3 did not change. An L shorter than 20 ms is not taken as a press

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | enable DIO3 (button), DIO0 (D1), DIO1 (D2) and DIO2 (D3). DIO at 3.3 V. Common GND (0-4) |
| Time base | 5 ms/div (50 ms over 10 divisions). Sampling at 500 kS/s (25,000 samples in 50 ms, within the 32 768 samples per line of the AD3) |
| Trigger | falling edge of DIO3 (the first change of the press). Show 5 ms before the trigger |

A single bounce can last only a few µs. 500 kS/s reads every 2 µs, so a shorter bounce is missed.
For a closer look, shrink the time base to 500 µs/div, raise the sampling to 5 MS/s, and look only at the 5 ms right after the press.

## Expected Logic screen

The button bounce is drawn exactly as the example shape fed to the simulation (opens twice within 3.1 ms of the press).
The number and length of real bounces differ from button to button. The times of D1–D3 are the values of the simulation with this bounce.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/logic/03-debounce.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 D1 toggles back, D2 once after 25 ms (example)
device: ad3
time: 5ms/div
start: 5ms
sample: 500kHz
signals:
  BTN: dio3 edges 0s=1 10ms=0 10.8ms=1 11.6ms=0 12.2ms=1 13.1ms=0
  D1: dio0 edges 0s=0 12.5ms=1 15.5ms=0
  D2: dio1 edges 0s=0 35.5ms=1
  D3: dio2 edges 0s=0 34.5ms=1
cursors: [14ms, 40ms]
trigger: BTN falling at 10ms
```

</details>

- X1 (14 ms) is right after the bounce ends. D1 is 1 (it came on at 12.5 ms), and D2 and D3 are still 0
- At X2 (40 ms), D1 is back to 0 (it went off at 15.5 ms), and D2 and D3 are 1. The button was pressed once, so D2 is the correct one
- The times are those for a Pico 2 run at 1 kHz. The 34.5 ms of D3 is the press at 10 ms plus the 2 receiving stages (2 ms) plus 20 clocks after the bounce stops

## Values to check

Simulated values. Not measured on hardware. On hardware, press the button 10 times and count the toggles of D1 and D2,
read the length of the button bounce and the delay of D3 in Logic, and add them to the table.

| What to look at | Simulation | Hardware (measure and fill in) |
| --- | --- | --- |
| toggles of D2 for one press | 1 | |
| toggles of D1 for one press | 2 with the bouncing press (depends on the bounce) | |
| clean press, from the press until D3 lights | 21.5 ms (2 receiving stages + 20 clocks; calculated 21–22 ms) | |
| bouncing press, from the press until D3 lights | 24.5 ms (21.4 ms from the last bounce) | |
| does a 5 ms glitch change D2 or D3 | no | |
| length of the button bounce (from the press to the last change) | 3.1 ms (the example fed to the simulation) | |

The 21–22 ms spread is because the press can line up with the rising clock edge differently, by up to one clock.

## Verification by simulation (including items out of scope)

`debounce.v`, `debounce_top.v` and the test `tb_debounce` of the text were extracted and run again with Verilator 5.042.
The sources are `sim/03-debounce.v`, `sim/03-debounce-top.v` and `sim/03-debounce-tb.v`.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`--top-module debounce_top`, `-Wall`) | no warnings | 0 warnings | Agrees |
| times at which the outputs change (10 lines) | 12.5, 15.5, 34.5, 35.5, 221.5, 402.5, 421.5, 422.5, 621.5, 802.5 ms | all 10 lines the same (and the same `raw`, `clean`, `hold`) | Agrees |
| count of `press` | 2 (`PASS`) | 2, `PASS` | Agrees |
| bouncing press, until D3 lights | 24.5 ms (10 → 34.5 ms) | 34.5 − 10 = 24.5 ms | Agrees |
| clean press, until D3 lights | 21.5 ms (400 → 421.5 ms) | 21.5 ms | Agrees |
| toggles of D2 | 1 even with the bouncing press | only once, at 35.5 ms | Agrees |
| toggles of D1 | 2 with the bouncing press (12.5, 15.5 ms) | 2 | Agrees |
| 5 ms glitch | D2 and D3 do not change | they do not change (only D1 toggles, at 802.5 ms) | Agrees |

What could not be checked:

- programming the Pico 2 and measuring with the AD3. The button bounce of Fig. 4 is a shape placed as an example, as the text says; real bounce was not measured
- how the bounce looks when "the Soft-FPGA reads GP0 only once every 1 ms" (the reading times of the main loop are not in the PC simulation)

## Sources

Original work. The idea of debouncing is the same as `button.v` of 12-4. The way of running Verilog on the Pico 2 is
`verilator-TD4/main.cpp` of [tommie-jp/Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4).
