---
book: fpga
chapter: 6
id: 6-13
title: Moving the time-signal state machine to Verilog — three 440 Hz beeps, then 880 Hz
tier: 200
source: 自作
board: BB
device: PICO
ja: 74d6b2b10f497abdfa5620add0d0d7ea4fff66b0
---

# 6-13 Moving the time-signal state machine to Verilog — three 440 Hz beeps, then 880 Hz

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog was checked in a simulation on a PC, and the Pico 2 program was checked up to building the `.uf2`.
> Programming the Pico 2, lighting the LED and measuring with the AD3 have not been done. The "Values to check" are simulated values, not measured ones.

[2-4 of 05-etc](../../../05-etc/02-radio-clock/04-state-machine.md) (Japanese only) designed, with 12 74HC ICs (4 units), a circuit that recognizes the radio time signal (440 Hz warning beeps three times one second apart, then 880 Hz on the hour) and puts out a pulse on the hour.
This exercise rewrites the same design as one Verilog file and runs it on the Soft-FPGA of the Pico 2.

The only thing the rewrite changes is the clock. 2-4 ran every IC on an 8 Hz clock.
The Soft-FPGA of this book is fixed at **1 kHz** with the method of 5-7, so it makes a tick `tick` that is 1 only once every 125 clocks,
and every flip-flop of the 2-4 circuit is written to "act only on a rising edge with `tick`". It then moves in the same order as the circuit running at 8 Hz.

| Unit of 2-4 | IC | Verilog |
| --- | --- | --- |
| (8 Hz clock) | Q12 of CD4040 | `div` runs from 0 to 124, `tick = (div == 124)` |
| 1 synchronizer and edge detector | 74HC74, 74HC04, 74HC08 | `a1` `a2` `b1` `b2` and `e440 = a1 & ~a2` |
| 2 interval timer and window | 74HC163, 74HC08, 74HC02 | `tm` (4 bits), `w`, `to` |
| 3 conditions that move the state | 74HC86, 74HC08, 74HC32, 74HC02 | the next-state `always @(*)` |
| 4 state register and output | 74HC163, 74HC08 | `st` and `assign out` |

The meanings of the signals (E440, W, TO, ST) and the state diagram are used as in 2-4. They are not repeated in this exercise.

## Verilog

The contents of `sim/13-time-signal.v`. The "state movements" table of 2-4 was copied, from the top down, into `if` and `case`.

```verilog
// Time-signal state machine (the design of 05-etc 2-4 moved to Verilog).
// With an 8 Hz tick made by dividing the 1 kHz clock by 125, it moves the same as the 8 Hz clocked circuit of 2-4
module time_signal #(
    parameter DIV = 125                // 1 kHz / 125 = 8 Hz
) (
    input        clk,                  // 1 kHz (fixed with 5-7)
    input        rst,
    input        t440,                 // 1 while 440 Hz is heard (from outside; changes regardless of the clock)
    input        t880,                 // 1 while 880 Hz is heard
    output       out,                  // on-the-hour pulse (0.125 s)
    output [1:0] state,                // ST (S0-S3)
    output [3:0] timer                 // interval timer TM
);
    reg [6:0] div;
    wire      tick = (div == DIV - 1);
    always @(posedge clk)
        if (rst || tick) div <= 7'd0;
        else             div <= div + 7'd1;

    // synchronizer and edge detector: sample at 8 Hz, delay one more stage, and turn only the rising edge into a one-tick pulse
    reg a1, a2, b1, b2;
    always @(posedge clk)
        if (rst)       {a1, a2, b1, b2} <= 4'b0000;
        else if (tick) {a1, a2, b1, b2} <= {t440, a1, t880, b1};
    wire e440 = a1 & ~a2;
    wire e880 = b1 & ~b2;

    // interval timer: load 2 on E440, otherwise count (wraps in 4 bits)
    reg  [3:0] tm;
    wire       w  = (tm >= 4'd8) && (tm <= 4'd10);   // window: 7-9 ticks after the last E440
    wire       to = (tm == 4'd11);                   // timeout: 10 ticks or more
    always @(posedge clk)
        if (rst)       tm <= 4'd0;
        else if (tick) tm <= e440 ? 4'd2 : tm + 4'd1;

    // state ST: how many warning beeps have been heard
    localparam [1:0] S0 = 2'd0, S1 = 2'd1, S2 = 2'd2, S3 = 2'd3;
    reg [1:0] st, next;
    always @(*) begin
        next = st;
        if (e440)
            case (st)
                S1, S2:  next = w ? st + 2'd1 : S1;   // inside the window, advance; outside, count again
                S3:      next = S0;                   // a fourth 440 Hz is not in the sequence
                default: next = S1;                   // S0
            endcase
        else if (e880 || to)
            next = S0;                                // back to waiting, on the hour (S3 inside the window) or not
    end
    always @(posedge clk)
        if (rst)       st <= S0;
        else if (tick) st <= next;

    assign out   = (st == S3) && e880 && w;
    assign state = st;
    assign timer = tm;
endmodule
```

- `tick` is 1 only once in 125 clocks of the 1 kHz clock. `a1`, `tm` and `st` change only inside `else if (tick)`. This is a way of making a slow circuit on a single clock without dividing the clock (an enable)
- "Load 2 on E440", which went into LOAD of the 74HC163 in 2-4, became the one line `tm <= e440 ? 4'd2 : tm + 4'd1`
- The priority order of the 2-4 table (E440 → E880 → timeout) is set by the order of the `if`s
- `e440`, `e880` and `out` last for all 125 clocks of a `tick` period. They become pulses as long as one clock of the 8 Hz of 2-4 (0.125 s)

The Verilator lint passes with no warnings (`verilator --lint-only -Wall time_signal.v`, checked).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/circuit/13-time-signal.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 T440, T880 from AD3 into GP2, GP3, hour pulse on GP15
parts:
  U1: pico2 4,6 mirror
  T440: port 6.5,3.4
  T880: port 6.5,3.8
  ST1: port 6.5,4.2
  ST0: port 6.5,4.6
  OUT: port 6.5,9.8
  G0: ground 1.5,3.4
  OUT: port 10,3
  D1: led 10,3 10,5 red
  R1: resistor 10,5 10,7 330
  G1: ground 10,7
  AD:
    type: device
    at: 16.5,6
    label: AD3
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, GND]
  T440: port 14.5,5.17
  T880: port 14.5,5.58
  OUT: port 14.5,6
  ST1: port 14.5,6.42
  ST0: port 14.5,6.83
  G2: ground 14.5,7.8
wires:
  - U1.GP2 |- 6.5,3.4
  - U1.GP3 |- 6.5,3.8
  - U1.GP4 |- 6.5,4.2
  - U1.GP5 |- 6.5,4.6
  - U1.GP15 |- 6.5,9.8
  - U1.GND38 |- 1.5,3 -- 1.5,3.4
  - AD.DIO0 |- 14.5,5.17
  - AD.DIO1 |- 14.5,5.58
  - AD.DIO2 |- 14.5,6
  - AD.DIO3 |- 14.5,6.42
  - AD.DIO4 |- 14.5,6.83
  - AD.GND |- 14.5,7.25 -- 14.5,7.8
style:
  pitch: 1.2
  grid: on
```

</details>

- Instead of drawn wires, ports with the same name are connected
- DIO0 and DIO1 of the AD3 are Patterns (outputs). In place of T440 and T880 of the time-signal detector (05-etc 2-3), they put out H at set times. DIO2–DIO4 are Logic (inputs) and read the on-the-hour pulse and the state ST
- `ST1` and `ST0` are pins only for watching the state from outside. They have no LEDs
- The detector of 2-3 runs on 5 V. To connect the real T440 and T880 to the Pico 2, put the level shifter of 8-20 in between (no 5 V on a Pico 2 pin)

## Parts

| Part | Value or part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | 1 | runs the Soft-FPGA. Powered from USB |
| D1 | 5 mm LED, red | 1 | on-the-hour pulse (lights for 0.125 s) |
| R1 | 330 Ω, E24, 1/4 W | 1 | sets the LED current |
| — | breadboard (full, 63 columns) | 1 | |
| — | jumper wires | about 10 | |
| AD | Analog Discovery 3 | 1 | puts out T440 and T880 with Patterns and measures 3 lines with Logic |

The supply is 3.3 V (the Pico 2 GPIO). It departs from the book's default 5 V because 5 V on a Pico 2 pin damages it (0-3).
The LED current is (3.3 V − 2.0 V) ÷ 330 Ω ≈ 3.9 mA (a calculated value, taking the LED forward voltage as 2.0 V).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/breadboard/13-time-signal.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 DIO0, DIO1 into GP2, GP3; read GP4, GP5, GP15
board: full
parts:
  MCU: pico2 @ h5
  D1: led f30(A) f32(K) red i=3.9mA vf=2.0V
  R1: resistor j32 -b32 330
  AD:
    type: device
    at: bottom
    label: AD3 Patterns/Logic
    pins: [DIO0, DIO1, DIO3, DIO4, DIO2, GND]
wires:
  - j7 -- -b7 black
  - i24 -- i30 white
  - AD.DIO0 -- j8 blue
  - AD.DIO1 -- j9 blue
  - AD.DIO3 -- j10 green
  - AD.DIO4 -- j11 green
  - AD.DIO2 -- j30 green
  - AD.GND -- -b50 black
```

</details>

- The Pico 2 goes in at `@ h5` with its USB to the left (as in 6-2). In the lower row of pins (row h), pin 3 GND is in column 7, pins 4–7 (GP2–GP5) in columns 8–11, and pin 20 GP15 in column 24
- GND goes from pin 3 (column 7) to the lower − rail. The 330 Ω resistor of the LED and the GND of the AD3 also go into the lower − rail
- The two Patterns wires of the AD3 (blue) go to the columns of GP2 and GP3, and the three Logic wires (green) to the columns of GP4 and GP5 and to column 30 of the LED anode, all in row j
- Power comes from the USB of the Pico 2. The signals only change on 8 Hz ticks, within the limits of a breadboard

## Pico 2 program

Built in the same way as 6-18 (5-3 and 5-7).

| Verilog | Pico 2 | Direction | Setting |
| --- | --- | --- | --- |
| `clk` | (no pin) | — | 0 and 1 are put in alternately and evaluated by a timer interrupt every 500 µs (5-7). 1 kHz |
| `rst` | (no pin) | — | 1 only for the first 2 clocks after start-up |
| `t440` | GP2 | input | no pull (the AD3 holds it at 0 or 1) |
| `t880` | GP3 | input | (same) |
| `state[1]` `state[0]` | GP4, GP5 | output | read with Logic |
| `out` | GP15 | output | D1 |
| `timer` | (no pin) | — | not used |

`time_signal_pico.cpp`:

```cpp
// 6-13 time-signal state machine — run time_signal fixed at 1 kHz with the repeating timer of 5-7
#include "pico/stdlib.h"
#include "Vtime_signal.h"

constexpr uint PIN_T440 = 2;       // GP2: H while 440 Hz is heard (driven by DIO0 of the AD3)
constexpr uint PIN_T880 = 3;       // GP3: 880 Hz (DIO1 of the AD3)
constexpr uint PIN_ST1  = 4;       // GP4: upper bit of state ST
constexpr uint PIN_ST0  = 5;       // GP5: lower bit of state ST
constexpr uint PIN_OUT  = 15;      // GP15: on-the-hour pulse (D1)
constexpr int64_t HALF_US = 500;   // half period 500 µs -> 1 kHz clock

static VerilatedContext ctx;
static Vtime_signal top{&ctx};
static unsigned g_clk = 0;

static bool on_half(repeating_timer_t*) {
    g_clk ^= 1u;
    if (g_clk) {                                // read once, just before the rising edge
        top.t440 = gpio_get(PIN_T440);
        top.t880 = gpio_get(PIN_T880);
    }
    top.clk = g_clk;
    top.eval();
    gpio_put(PIN_OUT, top.out);
    gpio_put(PIN_ST1, (top.state >> 1) & 1u);
    gpio_put(PIN_ST0, top.state & 1u);
    return true;                                // call again
}

int main() {
    for (uint p : {PIN_T440, PIN_T880}) {
        gpio_init(p);
        gpio_set_dir(p, GPIO_IN);               // the AD3 holds them at 0 or 1, so no pull
    }
    for (uint p : {PIN_ST1, PIN_ST0, PIN_OUT}) {
        gpio_init(p);
        gpio_set_dir(p, GPIO_OUT);
    }

    // hold the reset for 2 clocks
    top.t440 = 0;
    top.t880 = 0;
    top.rst = 1;
    for (int i = 0; i < 2; i++) {
        top.clk = 0; top.eval();
        top.clk = 1; top.eval();
    }
    top.rst = 0;

    repeating_timer_t timer;
    add_repeating_timer_us(-HALF_US, on_half, nullptr, &timer);   // negative period: interval between call starts (5-7)
    while (true) tight_loop_contents();
}
```

- With the AD3 removed, GP2 and GP3 float and noise can move the state. Connect the AD3 and start Patterns before watching
- `t440` and `t880` go through 2 flip-flop stages inside the Verilog, so they may change regardless of the clock (9-2)

The build follows the same steps as 6-18, with the last line of `CMakeLists.txt` and `verilate.sh` replaced by the following.

```cmake
add_soft_fpga(time_signal_pico time_signal_pico.cpp time_signal)
```

`verilate.sh`:

```bash
#!/bin/sh
# Turn the Verilog into C++ (type this inside the sfa-dev container)
set -e
rm -rf vlinc && cp -r /usr/local/share/verilator/include vlinc
verilator --cc --no-timing --no-trace -Wall --prefix Vtime_signal --top-module time_signal --Mdir v_time_signal \
  time_signal.v
```

Built from an empty folder, it produced `build/time_signal_pico.uf2` (95 232 bytes). `time_signal_pico.cpp` gave no warnings. **It has not been run on hardware.**

## Run it — simulation on a PC

The test `sim/13-time-signal-tb.v` checks two things with a 1 kHz clock:

1. It feeds the same inputs as Figs. 1–3 of 2-4 (a correct time signal, 440 Hz four times, the second one late at 1.5 s) and compares ST and TM on every 0.125 s tick, one tick at a time, with the sequences in the figures of 2-4.
   The first 2 ticks of TM are not compared. 2-4 puts a tick at 0 s, while here the first tick is at 0.125 s, so the counts start one apart
2. With the start of the time signal shifted from 0 to 120 ms in 5 ms steps, 25 cases, does exactly one on-the-hour pulse appear? It also measures the delay from the start of 880 Hz to the pulse

```bash
# bash on WSL2
iverilog -g2012 -o tb sim/13-time-signal.v sim/13-time-signal-tb.v && vvp -n tb
```

```text
figure 1 of 2-4: 33 ticks, ST differs 0, TM differs 0, pulses 1 (first at 3125 ms)
figure 2 of 2-4: 41 ticks, ST differs 0, TM differs 0, pulses 0 (first at -1 ms)
figure 3 of 2-4: 37 ticks, ST differs 0, TM differs 0, pulses 0 (first at -1 ms)
phase 0..120 ms step 5 (25 runs): runs without exactly one pulse 0
delay from 880 Hz onset to pulse: 5..125 ms
```

- For all three inputs, the ST and TM sequences did not differ from the calculation of 2-4 by a single tick. Only the correct time signal gives a pulse (3.125 s); the other two do not
- Shifted to 25 different phases, there is always exactly one pulse
- From the start of 880 Hz to the pulse is 5–125 ms. Sampling is at 8 Hz, so it varies by one tick depending on where the start falls. In 12-4, which sets the seconds of a clock, this delay becomes an error in the time

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Patterns | DIO0 (T440) and DIO1 (T880) as outputs. Type Custom, 40 ms per bit, repeating 100 bits (4 s). DIO0 is H on bits 1–5, 26–30 and 51–55 (0.04–0.24 s, 1.04–1.24 s, 2.04–2.24 s), and DIO1 is H on bits 76–95 (3.04–3.84 s). Outputs at 3.3 V (0-4) |
| Logic | enable DIO2 (OUT), DIO3 (ST1) and DIO4 (ST0), and show DIO0 and DIO1 on the same screen. Common GND (0-4) |
| Time base | 400 ms/div (4 s over 10 divisions). Sampling at 1 kS/s (4000 samples in 4 s) |
| Trigger | rising edge of DIO0 (T440). Show 40 ms before the trigger |

The fastest change is the 0.125 s on-the-hour pulse, and 1 kS/s is 125 times that. With the start of the 4 s Patterns repeat (the trigger) set at 0 s, the times line up with Fig. 3.

## Expected Logic screen

The times of simulation 1 (the correct time signal) are copied. 880 Hz stops at 3.84 s to fit in the 4 s Patterns repeat (the stop time does not affect the pulse).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/logic/13-time-signal.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 ST steps 1, 2, 3, then the pulse after 880 Hz
device: ad3
time: 400ms/div
start: 0s
sample: 1kHz
signals:
  T440: dio0 edges 0s=0 40ms=1 240ms=0 1040ms=1 1240ms=0 2040ms=1 2240ms=0
  T880: dio1 edges 0s=0 3040ms=1 3840ms=0
  OUT: dio2 edges 0s=0 3125ms=1 3250ms=0
  ST1: dio3 edges 0s=0 1250ms=1 3250ms=0
  ST0: dio4 edges 0s=0 250ms=1 1250ms=0 2250ms=1 3250ms=0
buses:
  State: ST1 ST0 dec
cursors: [3040ms, 3125ms]
trigger: T440 rising at 40ms
```

</details>

- ST becomes 1 on the tick after the first 440 Hz (0.25 s), 2 after the second (1.25 s) and 3 after the third (2.25 s). The same times as Fig. 1 of 2-4
- X1 (3.04 s) is the start of 880 Hz, and X2 (3.125 s) the rising edge of the on-the-hour pulse. ΔX = 85 ms is the wait until 880 Hz is sampled on the 3.125 s tick
- The pulse lasts 0.125 s, and ST goes back to 0 on the same 3.25 s tick

## Values to check

Simulated values. Not measured on hardware. On hardware, read the changes of ST and the time of the pulse in Logic and add them to the table.

| What to look at | Simulation | Hardware (measure and fill in) |
| --- | --- | --- |
| times at which ST becomes 1, 2, 3 | 0.25, 1.25, 2.25 s | |
| rising edge of the on-the-hour pulse (X2 of Fig. 3) | 3.125 s | |
| width of the on-the-hour pulse | 125 ms (one tick) | |
| from the start of 880 Hz to the pulse (ΔX of Fig. 3) | 85 ms (for this input). 5–125 ms depending on when it starts | |
| 440 Hz four times, the second one late | no pulse | |
| LED current | about 3.9 mA (calculated) | |
| size for the Tang Nano 9K (`synth_gowin`) | FF 17, LUT 23 | |

On hardware, the times depend on the accuracy of the clock fixed in 5-7. If one clock is off from 1.000 ms, the 0.125 s tick is off by the same ratio.

## Verification by simulation (including items out of scope)

`time_signal` in the text is a copy of `sim/13-time-signal.v`, and the test is `sim/13-time-signal-tb.v`. The sequences of Figs. 1–3 of 2-4 were copied into the test as hexadecimal numbers.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`verilator --lint-only -Wall`) | no warnings | 0 | Agrees |
| test (Icarus Verilog 12.0) | the 5 lines of the text | the same 5 lines | Agrees |
| the same test (Verilator 5.042, `--binary --timing`) | the same 5 lines | the same 5 lines | Agrees |
| size (`yosys -p "read_verilog 13-time-signal.v; synth_gowin -top time_signal; stat"`) | FF 17, LUT 23 | DFFR 7, DFFRE 10, LUT1 10, LUT2 6, LUT4 7 (plus ALU 14 and MUX2_LUT5–7 10) | Agrees |
| `.uf2` build (Verilator 5.048 of `sfa-dev:local`, Pico SDK 2.2.0 of `wb-pico-sdk`) | 95 232 bytes | 95 232 bytes. 0 warnings in the `.cpp` | Agrees |

What could not be checked:

- programming the Pico 2, measuring with the AD3 Patterns and Logic, and the accuracy of one clock on hardware
- a check with picoemu (5-2). It was not run for this exercise
- the behavior with the real time signal (the output of the detector of 05-etc 2-3). The caution of 2-4 (a T440 H shorter than 0.125 s can be missed) applies to this Verilog too

## Sources

Original work. The design is the time-signal state machine of [2-4 of 05-etc](../../../05-etc/02-radio-clock/04-state-machine.md) (Japanese only); this exercise copies it into Verilog.
The method of fixing the clock at 1 kHz is 5-7, and the Pico 2 build is 5-1 and 6-18.
The way of running Verilog on the Pico 2 is `verilator-TD4/main.cpp` of [tommie-jp/Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4).
