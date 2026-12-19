---
book: fpga
chapter: 11
id: 11-3
title: Writing a TD4 program — a timer
tier: 200
source: 自作 (TD4.v は Soft-FPGA-TD4 (tommie-jp) の TD4.v、元は asfdrwe の simpleTD4 (MIT))
board: BB
device: PICO
ja: 28483a9cff7014adbc3da6a9e08c1b17519a064d
---

# 11-3 Writing a TD4 program — a timer

> [!WARNING]
> **This exercise has not been built on hardware.** The Pico 2 program was checked as far as a `.uf2` build; it has not been flashed and run.
> The clock counts in "Values to check" were counted by Verilator on a PC, and the times are calculated from those counts and the design period; they are not measured.
> The 1 kHz fast mode was also counted in picoemu (an RP2350 emulator). The real 3 minutes and how the LEDs look have not been checked.

In 5-8 the TD4 ran the program that was in its ROM. In this exercise you **write a program yourself**.
The subject is the classic TD4 **ramen timer**: after 3 minutes it lights all the LEDs. At 1 minute and 2 minutes it adds one LED each.

The TD4 has no clock and no timer. All it has is "one instruction per clock". So time is set by
**time = number of instructions executed × clock period**.
The program sets the number of instructions and the repeating timer of 5-7 sets the period. In this exercise a loop counts up instructions
and the period is chosen to match. Verilator runs the design to count whether the number of instructions follows the formula.

The TD4 instructions and `TD4.v` are as in 5-8. 11-1 looked at what each part does, and 11-2 at what each instruction does.

## Decisions

| Item | Decision | Reason |
| --- | --- | --- |
| Making time | A 2-instruction loop of `ADD A,0001` and `JNC`, wrapped in an outer loop of `ADD B,0001` and `JNC` | There are only two registers, A and B, so a double loop is the longest |
| 1-minute marks | Three double loops in a row with an `OUT` between them | Fits exactly in the 16 addresses of the ROM |
| Clock | Half period 55 080 µs (1 clock 110.16 ms, about 9.08 Hz) | The 3-minute loops take 1634 clocks, so the period is set to 180 s ÷ 1634 |
| Fast mode | Power up with SW4 ON for a half period of 500 µs (1 kHz, as in 5-7) | Check it without waiting 3 minutes. At 1 kHz 1 clock = 1 ms, so the time in ms is the instruction count |
| End mark | GP17 (AUX) goes H when OUT becomes 1111 | A marker for measuring the 3 minutes with the AD3 Logic |
| Circuit | Same as 5-8 (4 LEDs, DIP switch, AD3) | An exercise that changes only the program and the period |

## How the program works

### Inner loop — 32 clocks

```text
0: ADD A,0001
1: JNC 0000
```

A starts at 0. `ADD A,0001` adds 1 each time, and up to 15 there is no carry, so `JNC` jumps back to address 0.
On the 16th addition A wraps from 15 to 0 and a carry comes out. `JNC` does not jump and goes on to address 2.

One pass is 2 instructions and there are 16 passes, so **2 × 16 = 32 clocks**. On exit A is back at 0.

### Outer loop — 544 clocks

```text
0: ADD A,0001
1: JNC 0000
2: ADD B,0001
3: JNC 0000
```

After the inner loop, `ADD B,0001` adds 1 to B, and if there is no carry `JNC 0000` goes back to the head of the inner loop.
A is back at 0, so the inner loop takes 32 clocks every time. B also wraps to 0 on the 16th time, gives a carry and leaves to address 4.

One pass is 32 + 2 = 34 clocks and there are 16 passes, so **34 × 16 = 544 clocks**. On exit A and B are both 0.

### Three in a row — 1634 clocks

Three of these loops are put in a row with an `OUT` between them. The loops start at different addresses, so only the `JNC` targets change.

| Mark | Contents | Clocks | Clock at which OUT changes |
| --- | --- | --- | --- |
| First minute | the loop at addresses 0–3 | 544 | — |
| 1 minute up | `OUT 0001` at address 4 + the loop at addresses 5–8 | 1 + 544 | clock 544 |
| 2 minutes up | `OUT 0011` at address 9 + the loop at addresses A–D | 1 + 544 | clock 1 089 |
| 3 minutes up | `OUT 1111` at address E, stop with `JMP 1111` at address F | 1 | clock 1 634 |

The rising edge that executes the first instruction counts as clock 0. `OUT 1111` executes at clock 544 + 545 + 545 = **1634**.
`JMP 1111` at address F jumps to itself, so the TD4 stops there and the LEDs stay at 1111.

### Choosing the clock

At the 10 Hz of 5-8, 1634 clocks are 163.4 s, 16.6 s short of 3 minutes.
The number of instructions cannot grow: the ROM uses all 16 addresses, and the length of the double loop is fixed at 16 (A and B are 4 bits).
So the period is adjusted instead.

T = 180 s ÷ 1634 = 110.159 ms. The half period is 55 079.6 µs; the timer takes whole µs, so it is **55 080 µs**.
Then 3 minutes become 1634 × 110.160 ms = **180.001 s** (1 ms long). At 1 minute it is 544 × 110.160 ms = 59.927 s, and at 2 minutes 1089 × 110.160 ms = 119.964 s.

The marks are not exactly 60 s because only the first loop has no `OUT` and is 1 clock shorter.
The intervals between marks (545 clocks) are all 60.037 s.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/plantuml/03-td4-timer.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
title Fig. 1 Three double loops in a row, with OUT written between them
start
:Reset (A = B = OUT = 0);
repeat
  repeat
    :ADD A,0001;
  repeat while (JNC: no carry?) is (up to 16 times)
  :ADD B,0001;
repeat while (JNC: no carry?) is (up to 16 times)
:OUT 0001 (clock 544);
:Same loop (544 clocks);
:OUT 0011 (clock 1089);
:Same loop (544 clocks);
:OUT 1111 (clock 1634);
:Stop at JMP 1111;
stop
@enduml
```

</details>

## Schematic

Fig. 2 and Fig. 3 are the same as in 5-8. In this exercise the AD3 reads GP17 (AUX) on DIO1 as the 3-minute mark.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/circuit/03-td4-timer.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Pico 2, 4 LEDs, DIP switch and AD3 Logic (as in 5-8)
parts:
  U1: pico2 8,8 mirror
  R1: resistor 13,2 15,2 330
  D1: led 15,2 17,2
  R2: resistor 13,3.2 15,3.2 330
  D2: led 15,3.2 17,3.2
  R3: resistor 13,4.4 15,4.4 330
  D3: led 15,4.4 17,4.4
  R4: resistor 13,5.6 15,5.6 330
  D4: led 15,5.6 17,5.6
  G1: ground 17.6,6.4
  G3: ground 10.2,7.6
  SW1: dip-switch4 13,10
  G2: ground 15.4,11.2
  AD:
    type: device
    at: 2,10.8
    label: AD3
    pins: [DIO5, DIO4, DIO3, DIO2, GND, DIO1, DIO0]
    turn: mirror
wires:
  - U1.GP2 -| 10,2
  - 10,2 -- 13,2
  - U1.GP3 -| 10.5,3.2
  - 10.5,3.2 -- 13,3.2
  - U1.GP4 -| 11,4.4
  - 11,4.4 -- 13,4.4
  - U1.GP5 -| 11.5,5.6
  - 11.5,5.6 -- 13,5.6
  - 17,2 -- 17.6,2 -- 17.6,3.2
  - 17,3.2 -- 17.6,3.2 -- 17.6,4.4
  - 17,4.4 -- 17.6,4.4 -- 17.6,5.6
  - 17,5.6 -- 17.6,5.6 -- 17.6,6.4
  - U1.GND8 -| 10.2,7.6
  - U1.GP10 -| 9.8,9.4
  - 9.8,9.4 |- SW1.A1
  - U1.GP11 -| 10,9.8
  - 10,9.8 |- SW1.A2
  - U1.GP12 -| 10.2,10.2
  - 10.2,10.2 |- SW1.A3
  - U1.GP13 -| 10.4,10.6
  - 10.4,10.6 |- SW1.A4
  - SW1.B1 -| 15.4,9.4
  - SW1.B2 -| 15.4,9.8
  - SW1.B3 -| 15.4,10.2
  - SW1.B4 -| 15.4,10.6
  - 15.4,9.4 -- 15.4,9.8 -- 15.4,10.2 -- 15.4,10.6 -- 15.4,11.2
  - AD.DIO5 -- U1.GP21
  - AD.DIO4 -- U1.GP20
  - AD.DIO3 -- U1.GP19
  - AD.DIO2 -- U1.GP18
  - AD.GND -- U1.GND23
  - AD.DIO1 -- U1.GP17
  - AD.DIO0 -- U1.GP16
notes:
  - text 9,12.6: GP10-GP13 use the Pico 2 internal pull-ups (L when ON)
style:
  pitch: 1.2
```

</details>

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/breadboard/03-td4-timer.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 3 LEDs left, DIP switch right, AD3 on top (as in 5-8)
board: full
parts:
  U1: pico2 @ g15
  R4: resistor g3 c3 330
  D4: led b3(A) b4(K) red i=3.9mA vf=2.0V
  R3: resistor g6 c6 330
  D3: led b6(A) b7(K) red i=3.9mA vf=2.0V
  R2: resistor g9 c9 330
  D2: led b9(A) b10(K) red i=3.9mA vf=2.0V
  R1: resistor g12 c12 330
  D1: led b12(A) b13(K) red i=3.9mA vf=2.0V
  SW1: dip-switch4 @ e37 r180
  AD:
    type: device
    at: top
    label: AD3 Logic
    pins: [DIO5, DIO4, DIO3, DIO2, GND, DIO1, DIO0]
wires:
  - j22 -- -b22 black
  - -t1 -- -b1 black
  - a4 -- -t4 black
  - a7 -- -t7 black
  - a10 -- -t10 black
  - a13 -- -t13 black
  - h18 -- h12 yellow
  - i19 -- i9 yellow
  - j20 -- j6 yellow
  - j21 -- j3 yellow [v15]
  - a37 -- -t37 black
  - a38 -- -t38 black
  - a39 -- -t39 black
  - a40 -- -t40 black
  - h31 -- h37 blue
  - i30 -- i38 blue
  - j29 -- j39 blue
  - j28 -- j40 blue [v15]
  - AD.DIO5 -- a28 green
  - AD.DIO4 -- a29 green
  - AD.DIO3 -- a30 green
  - AD.DIO2 -- a31 green
  - AD.GND -- -t32 black
  - AD.DIO1 -- a33 orange
  - AD.DIO0 -- a34 white
```

</details>

- The left LED is the lowest bit (OUT0). After 1 minute the leftmost lights, after 2 minutes the two on the left, after 3 minutes all 4
- **SW4 is the switch at the left end of the breadboard** (as in 5-8, the right end is SW1). For fast mode, set SW4 ON and then power up the Pico 2 (plug the USB in again). Changing it while running has no effect
- The AD3 reads DIO0 (CLK), DIO1 (AUX, the 3-minute mark) and DIO2–DIO5 (copies of OUT0–OUT3)

## Parts

Same as 5-8 (Pico 2, four 330 Ω resistors, four red LEDs, a 4-way DIP switch, a full-size breadboard, AD3).
Power is the 5 V of the USB, from which the Pico 2 makes 3.3 V. The GPIO is 3.3 V (0-3).

## Verilog

Replace the 16 lines inside `initial` of the `TD4.v` of 5-8 with the following. Do not change the other lines.

```verilog
        rom[4'b0000] = 8'b0000_0001; // ADD A,0001   minute 1: inner loop that adds to A 16 times
        rom[4'b0001] = 8'b1110_0000; // JNC 0000
        rom[4'b0010] = 8'b0101_0001; // ADD B,0001   outer loop (16 times)
        rom[4'b0011] = 8'b1110_0000; // JNC 0000
        rom[4'b0100] = 8'b1011_0001; // OUT 0001     1 minute up
        rom[4'b0101] = 8'b0000_0001; // ADD A,0001   minute 2
        rom[4'b0110] = 8'b1110_0101; // JNC 0101
        rom[4'b0111] = 8'b0101_0001; // ADD B,0001
        rom[4'b1000] = 8'b1110_0101; // JNC 0101
        rom[4'b1001] = 8'b1011_0011; // OUT 0011     2 minutes up
        rom[4'b1010] = 8'b0000_0001; // ADD A,0001   minute 3
        rom[4'b1011] = 8'b1110_1010; // JNC 1010
        rom[4'b1100] = 8'b0101_0001; // ADD B,0001
        rom[4'b1101] = 8'b1110_1010; // JNC 1010
        rom[4'b1110] = 8'b1011_1111; // OUT 1111     3 minutes up. Light them all
        rom[4'b1111] = 8'b1111_1111; // JMP 1111     stop here
```

- The machine code comes from the instruction table of 5-8. `JNC` is `1110` and `JMP` is `1111`; the low 4 bits are the target address
- The three loops have the same shape; only the `JNC` targets (0000, 0101, 1010) differ
- No `MOV A,0000` is needed at the head of a loop because A and B are both back at 0 when the previous loop exits.
  What returns A and B to 0 is the reset and the carry on the 16th pass

The modified `TD4.v` gave 0 warnings in lint (`verilator --lint-only -Wall`).

## Pico 2 program

The working folder is shared with 5-5, and `board.h` and `verilate.sh` stay as in 5-5. `TD4.v` is the one with the ROM above.
For how to build, see ["Build it" in 5-1](../05-soft-fpga-pico/01-verilator-on-pico.md#build-it).
Add the following line at the end of `CMakeLists.txt`.

```cmake
add_soft_fpga(td4_113 td4_113.cpp td4)
```

`td4_113.cpp`:

```cpp
// 11-3 Writing a TD4 program — a ramen timer
#include "board.h"
#include "VTD4.h"

constexpr int64_t HALF_US_TIMER = 55080;  // half period 55.08 ms → 1 clock 110.16 ms. 1634 clocks give 180 s
constexpr int64_t HALF_US_FAST  = 500;    // SW4 ON: half period 500 µs → 1 kHz (as in 5-7). 1634 clocks give 1.634 s

static VTD4 top;
static unsigned g_count = 0;              // number of calls (half periods)

static bool on_half(repeating_timer_t*) {
    const unsigned clk = (g_count & 1u) ? 0u : 1u;   // rising → falling → …
    top.reset_n = (g_count < 2) ? 0 : 1;             // reset for the first clock
    top.in_port = 0;                                 // this program does not use IN
    top.clock = clk;
    top.eval();
    gpio_put(PIN_CLK, clk);
    put_leds(top.out_port);                          // OUT → LEDs
    gpio_put(PIN_AUX, top.out_port == 0xFu);         // H after 3 minutes (marker for timing with the AD3)
    g_count++;
    return true;
}

int main() {
    board_init();
    sleep_ms(10);                                    // wait for the internal pull-ups to settle
    const bool fast = (read_sw() & 0x1u) != 0;       // power up with SW4 ON to run fast
    repeating_timer_t timer;
    add_repeating_timer_us(-(fast ? HALF_US_FAST : HALF_US_TIMER), on_half, nullptr, &timer);
    while (true) tight_loop_contents();
}
```

- Three things changed from `td4_58.cpp` of 5-8: the half period (`HALF_US_TIMER`), reading SW4 at start-up to choose the half period, and the end mark on AUX
- The half period is chosen **only once, at start-up**, because the period of a repeating timer stays at the value given to `add_repeating_timer_us`
- Bit 0 of `read_sw()` is SW4 (`board.h` of 5-5). It is 1 when ON
- A negative period is, as in 5-7, "the interval between the starts of the calls". If `eval()` is well shorter than the half period, the period does not depend on the computing time (5-7, 5-9).
  The TD4 `eval()` is expected to fit in 500 µs; it was not measured (exercise 5-9 measures it)

The folder shared with 5-5 was built from empty and gave `build/td4_113.uf2` (96 256 bytes). **It has not been run on hardware.**

## Run it

1. Set SW4 ON and plug in the USB (fast mode). In about 1.6 s the LEDs go to 1, 2 and 4 lit and stop with all 4 lit. Check the 1 kHz counts with the AD3
2. Unplug the USB, set SW4 OFF and plug it in again. It becomes the 3-minute timer
3. To measure again, reset the Pico 2 (plug the USB in again). The TD4 is stopped at address F, and there is no other way back

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic (fast mode) | Enable DIO0 (CLK), DIO1 (AUX), DIO2–DIO5 (OUT0–OUT3). Sampling 10 kHz, 200 ms/div (2 s window) |
| Logic (3 minutes) | Same DIO. Sampling 100 Hz, 20 s/div (200 s window). The buffer is 20 000 samples and fits in the 32 768 of the AD3 |
| Bus | Group DIO5, DIO4, DIO3, DIO2 in this order (high bit first) into one bus and view it in hex |
| Trigger | Rising edge of DIO1 (AUX). Put the trigger position to the right of the window to keep the 1.8 s before it (190 s for 3 minutes) |
| Cursors | X1 where OUT becomes 1, X2 at the rising edge of AUX. ΔX (delta X) is 1090 clocks |

The fast-mode CLK is 1 kHz, so sampling at 10 kHz puts 10 samples in a period. The 3-minute CLK (about 9.08 Hz) also gets 11 samples per period at 100 Hz sampling.

## Expected Logic screen

Time 0 is the CLK rising edge that executes the first instruction (the rising edge after reset). The clock counts at which OUT changes were counted by Verilator; the times are those counts times the design period.

### Fast mode (SW4 ON, 1 kHz)

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/logic/03-td4-timer-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 1 kHz, LEDs step at 0.544, 1.089, 1.634 s
device: ad3
time: 200ms/div
start: -200ms
sample: 10kHz
signals:
  AUX: dio1 edges 0s=0 1.634s=1
  MON0: dio2 edges 0s=0 0.544s=1
  MON1: dio3 edges 0s=0 1.089s=1
  MON2: dio4 edges 0s=0 1.634s=1
  MON3: dio5 edges 0s=0 1.634s=1
buses:
  OUT: MON3 MON2 MON1 MON0 hex
cursors: [0.544s, 1.634s]
trigger: AUX rising at 1.634s
```

</details>

- CLK (DIO0) is not in the figure. Its changes every 1 ms are too fine for a 2 s window and look like a filled band on the real screen too. Read the counts from the times of OUT and AUX, not from CLK
- ΔX = 1.090 s is the 1090 clocks from 1 minute up (clock 544) to 3 minutes up (clock 1634). One clock is 1 ms, so the time in ms is the instruction count

### 3-minute timer (SW4 OFF)

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/logic/03-td4-timer-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 5 Half period 55.08 ms, LEDs at 59.9, 120, 180 s
device: ad3
time: 20s/div
start: -10s
sample: 100Hz
signals:
  AUX: dio1 edges 0s=0 180.001s=1
  MON0: dio2 edges 0s=0 59.927s=1
  MON1: dio3 edges 0s=0 119.964s=1
  MON2: dio4 edges 0s=0 180.001s=1
  MON3: dio5 edges 0s=0 180.001s=1
buses:
  OUT: MON3 MON2 MON1 MON0 hex
cursors: [59.927s, 180.001s]
trigger: AUX rising at 180.001s
```

</details>

- CLK (DIO0) is left out of the figure. The 200 s window holds 1 816 periods, which do not show as a line
- ΔX = 120.074 s is 1090 clocks × 110.16 ms. It is exactly 110.16 times the 1.090 s of Fig. 4

## Values to check

The clock counts were counted by Verilator and picoemu. The times are count × design period. None were measured on hardware.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| CLK period in fast mode | 1.000 ms (design value) | SW4 selected the 500 µs half period |
| Fast mode, times at which OUT becomes 1, 3, F | 0.544 s, 1.089 s, 1.634 s (clocks 544, 1089, 1634, Verilator values) | instructions run as the loop formulas (32, 544, 545) say |
| Fast mode, ΔX (OUT = 1 to AUX) | 1.090 s = 1090 clocks (calculated value) | two loops (544 × 2) and two `OUT` |
| CLK period of the 3-minute timer | 110.16 ms (about 9.078 Hz, design value) | half period 55 080 µs |
| 3 minutes, times at which OUT becomes 1, 3, F | 59.927 s, 119.964 s, 180.001 s (calculated value) | time = number of instructions × period |
| 3 minutes, ΔX | 120.074 s (calculated value) | 110.16 times the fast-mode ΔX |
| After OUT = F | the 4 LEDs stay lit. AUX also stays H (Verilator value) | it stops at `JMP 1111` at address F |
| If run at 10 Hz (the period of 5-8) | the 4 light at 163.4 s (calculated value) | with the same instruction count, the period changes the time |

If the crystal is off by 20 ppm (the example value of 5-12), the 3 minutes are off by 180 s × 20 ppm = 3.6 ms. That is the same order as the 1 ms from rounding the half period to whole µs, and does not matter for ramen (estimate).

## Verification by simulation (including items out of scope)

Run with the local Verilator 5.042. The test is `bash sim/03-td4-timer-run.sh`, which does the following 3 things in order.

1. Check with `diff` that `sim/03-td4-timer.v` is the same as `sim/08-td4.v` of 5-8 except for the 16 ROM lines, and lint it
2. Run `TD4.v` with `sim/03-td4-timer-tb.cpp`, count the clocks after reset until OUT changes, and compare with the formulas of the text (32, 544, 1089, 1634)
3. Extract `td4_113.cpp` of the text and `board.h` of 5-5 from the Markdown and run them on a PC with the same stand-in GPIO and timer as 5-8 (`05-soft-fpga-pico/sim/pcstub`) (`sim/03-td4-timer-pc.cpp`).
   Virtual time is "number of timer calls × half period", and it runs twice, with SW4 OFF and ON

```text
PASS same as TD4.v of 5-8 except for the 16 ROM lines
PASS lint (-Wall) 0 warnings
PASS OUT becomes 1 at clock 544 (formula: 544)
PASS OUT becomes 3 at clock 1089 (formula: 1089)
PASS OUT becomes F at clock 1634 (formula: 1634)
PASS 1000 clocks after OUT 1111, PC = F and OUT = F unchanged
ALL PASS
```

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`TD4.v`) | 0 warnings | 0 warnings (Verilator 5.042. Also passed `-Wall` with 5.048 in the build Docker image) | Agrees |
| Clocks at which OUT becomes 1, 3, F | 544, 1089, 1634 (formula) | 544, 1089, 1634 | Agrees |
| After OUT = F | stops | 1000 clocks with PC = F and OUT = F unchanged | Agrees |
| LED times with SW4 OFF | 59.927, 119.964, 180.001 s | 59.927 040, 119.964 240, 180.001 440 s (= 544, 1089, 1634 × 110 160 µs) | Agrees |
| AUX with SW4 OFF | 180.001 s | 180.001 440 s | Agrees |
| Half period, LEDs, AUX with SW4 ON | 500 µs, 0.544, 1.089, 1.634 s | 500 µs, 0.544, 1.089, 1.634 s, AUX 1.634 s | Agrees |
| Number of LED changes | 3 | 3 in both | Agrees |
| `.uf2` size | 96 256 bytes | 96 256 bytes (Verilator 5.048 of `sfa-dev:local`, Pico SDK 2.2.0 of `wb-pico-sdk`. text of `arm-none-eabi-size` 51 704 bytes) | Agrees |

### Verification with the emulator (picoemu)

`td4_113.uf2` was loaded into picoemu (as in 5-2: `b83786f` of `danish9661/pico-emulator` with `05-soft-fpga-pico/sim/picoemu-m33.patch` applied, in the Docker image `wb-picoemu`) and run for 400 million instructions on the Cortex-M33 with SW4 ON.
The check is `python3 -I sim/03-td4-timer-picoemu.py --picoemu picoemu --uf2 td4_113.uf2`. The 3-minute version was not run because 180 s in the emulator take too long (it was checked with the PC stand-ins).

| Item | Value in the text | picoemu result | Verdict |
| --- | --- | --- | --- |
| Rising edges at which the LEDs become 1, 3, F | clocks 544, 1089, 1634 (546, 1091, 1636 counting the reset edges) | 546, 1091, 1636 | Agrees |
| Rising edge at which AUX goes H | 1636 | 1636 | Agrees |
| Number of LED changes | 3 | 3 (watched up to 5 327 clocks) | Agrees |
| CLK period | 1 ms | 1 000 µs (model time of picoemu) | Agrees |
| Real 3 minutes, how the LEDs look | (calculated value, expectation) | — | Out of scope (real time, hardware) |

What could not be checked:

- The real length of the 3 minutes (measure with the AD3). Whether `eval()` fits in 500 µs (5-9)
- That the LEDs are seen to grow from the left (hardware)

## Verification with the program

`td4_113.cpp` of the text was run on a PC and compared with the same quantities as the tables of the text (LED change times, AUX time, half period). **It has not been run on hardware.**

| Checked | Result | Tool |
| --- | --- | --- |
| SW4 OFF: times at which the LEDs become 1, 3, F | 59.927, 119.964, 180.001 s. AUX at 180.001 s | C++: the stand-in GPIO and timer of 5-8 (`sim/03-td4-timer-pc.cpp`) |
| SW4 ON: the same | 0.544, 1.089, 1.634 s. AUX at 1.634 s | C++: as above, and picoemu (Cortex-M33, compared by clock counts) |

This program calls the C++ that Verilator generates (`VTD4.h`), so it cannot be built in layer A of `tests/pico/` (Pico SDK mocks + gcc).
As in the exercises of Chapter 5, it was checked with the stand-ins in the exercise's `sim/` and picoemu. There is no MicroPython version (it cannot call Verilator's C++; 5-1).

Not checked: the waveforms on the AD3, the wiring, the real 3 minutes

## Sources

- [Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4) — `verilator-TD4/TD4.v` and `main.cpp` (pin assignment)
- [simpleTD4](https://github.com/asfdrwe/simpleTD4) (asfdrwe, MIT) — the origin of `TD4.v`
- The TD4 and the ramen timer as a subject come from Kaoru Tonami, 『CPU の創りかた』 ("How to build a CPU", Mainichi Communications, 2003). The program and the choice of clock in this exercise are original; the book's program is not copied
