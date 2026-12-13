---
book: fpga
chapter: 5
id: 5-16
title: Running the same Verilog in the browser and on the Pico 2 and comparing the waveforms
tier: 100
source: 自作
board: BB
device: PICO
ja: f9945a9e04abf647c508fb981a422e80e72fbc89
---

# 5-16 Running the same Verilog in the browser and on the Pico 2 and comparing the waveforms

> [!WARNING]
> **This exercise has not been built on hardware.** The Pico 2 program was checked to build as far as the `.uf2`, but it has not been written to the board and run.
> The value sequence comes from running the same circuit with Verilator on a PC, checked against the browser values of 4-3 (which were actually run and checked).
> The time scale of the Pico 2 screen is the design value set by the program (100 Hz). The measured cells are left blank.

The core of this book is **running one Verilog file in three places, the browser → the Pico 2 → a real FPGA, and comparing them**.
4-3 ran the Verilog of a clock divider in the browser soft-fpga. This exercise runs **the same `counter.v`, without changing one character,** on the Pico 2,
and puts the waveform seen on the Logic of the AD3 beside the screen of 4-3.

Two things are compared.

- **Value sequence**: how `led`, `tick` and `ticks` change. With the same Verilog, it should be **the same** wherever it runs
- **Time scale**: how many seconds one clock lasts. In the browser it is "the speed at which the page ran the circuit"; on the Pico 2 it is the timer period set in 5-7. They are **different**

## The Verilog to run

`counter.v` of 4-3 (clock divider, `DIV = 4`). The ports are `clk`, `rst` and `count[7:0]`. Only the low 4 bits of `count` go to the LEDs and the AD3.

| count bit | Name | Meaning | Pico 2 pin |
| --- | --- | --- | --- |
| `count[0]` | `led` | Toggles every DIV clocks (period 8 clocks) | GP5 (LED OUT0), GP18 (DIO2 of the AD3) |
| `count[1]` | `tick` | 1 for one clock only when `phase == DIV-1` | GP4 (LED OUT1), GP19 (DIO3) |
| `count[2]` | `ticks[0]` | Lowest bit of the number of `tick`s | GP3 (LED OUT2), GP20 (DIO4) |
| `count[3]` | `ticks[1]` | Next bit of the number of `tick`s | GP2 (LED OUT3), GP21 (DIO5) |

The full Verilog is in 4-3 and is not repeated here (to avoid two copies). Make `counter.v` by step 1 of 4-3 and put it at `div43/counter.v` in the working folder.

## The same value sequence (Verilator on a PC)

`counter.v` turned into C++ with Verilator, with `count` read at each rising edge after reset. Both the screen of 4-3 and the screen of the Pico 2 follow this sequence (the first 12 of 24 clocks).

| Rising edge | `led` | `tick` | `ticks[0]` | `ticks[1]` | `count` |
| --- | --- | --- | --- | --- | --- |
| 1 | 0 | 0 | 0 | 0 | 0 |
| 2 | 0 | 0 | 0 | 0 | 0 |
| 3 | 0 | 1 | 0 | 0 | 2 |
| 4 | 1 | 0 | 1 | 0 | 5 |
| 5 | 1 | 0 | 1 | 0 | 5 |
| 6 | 1 | 0 | 1 | 0 | 5 |
| 7 | 1 | 1 | 1 | 0 | 7 |
| 8 | 0 | 0 | 0 | 1 | 8 |
| 9 | 0 | 0 | 0 | 1 | 8 |
| 10 | 0 | 0 | 0 | 1 | 8 |
| 11 | 0 | 1 | 0 | 1 | 10 |
| 12 | 1 | 0 | 1 | 1 | 13 |

- `led` toggles on every fourth rising edge (4, 8, 12 …). `tick` rises on the edge just before (3, 7, 11 …)
- This matches the "Values to check" of 4-3: `led` toggles on edges 4, 8, 12, 16, 20 and `tick` rises on edges 3, 7, 11, 15, 19

## Schematic

Figs. 1 and 2 are the same as in 5-5. The DIP switch is not used.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/circuit/16-browser-vs-pico.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Pico 2 with 4 LEDs, a DIP switch and the AD3 Logic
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
  - text 9,12.6: GP10-GP13 use the Pico 2 internal pull-ups (ON gives L)
style:
  pitch: 1.2
```

</details>

- The wiring is the same as in 5-5. The AD3 reads DIO2 (`led`), DIO3 (`tick`), DIO4 (`ticks[0]`) and DIO5 (`ticks[1]`). DIO0 is CLK
- The LEDs (GP2–GP5) carry `count[3:0]` from the top bit down (GP2 is `ticks[1]`, GP5 is `led`)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/breadboard/16-browser-vs-pico.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 LEDs left of Pico 2, DIP switch right, AD3 on top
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

- The wiring is the same as in 5-5. The AD3 uses DIO0 (white, CLK) and DIO2–DIO5 (green)
- The LEDs are OUT0, OUT1, OUT2, OUT3 from the left (the left is the low bit). OUT0 is `led`

## Parts

The same as 5-5 (Pico 2, four 330 Ω resistors, four red LEDs, a 4-position DIP switch, a full breadboard, the AD3). The DIP switch is not used in this exercise.
The supply is 3.3 V (the GPIO of the Pico 2). 5 V is not used, for the same reason as in 0-3.

## Pico 2 program

The working folder is shared with 5-5, and `board.h` is as in 5-5. `counter.v` goes in `div43/` (because its name clashes with the `counter.v` of 2-4).

Add the following line at the end of `verilate.sh`.

```bash
# bash on WSL2
verilator --cc --no-timing --no-trace -Wall --prefix Vcounter43 --Mdir v_counter43 div43/counter.v
```

`clock516.cpp`:

```cpp
// 5-16 runs the clock divider of 4-3 (counter43.v) fixed at 100 Hz by the method of 5-7
#include "board.h"
#include "Vcounter43.h"

constexpr int64_t HALF_US = 5000;   // half period 5 ms → clock 100 Hz

static Vcounter43 top;
static unsigned g_clk = 0;

static bool on_half(repeating_timer_t*) {
    g_clk ^= 1u;
    gpio_put(PIN_CLK, g_clk);
    top.clk = g_clk;
    top.eval();
    if (g_clk) put_leds(top.count & 0xFu);    // b0 = led, b1 = tick, b2 = ticks[0], b3 = ticks[1]
    return true;
}

int main() {
    board_init();
    top.rst = 1; top.eval();                  // asynchronous reset
    top.rst = 0; top.eval();

    repeating_timer_t timer;
    add_repeating_timer_us(-HALF_US, on_half, nullptr, &timer);
    while (true) tight_loop_contents();
}
```

Add the following line at the end of `CMakeLists.txt`.

```cmake
add_soft_fpga(clock516 clock516.cpp counter43)
```

- It runs the same way as 5-7. A repeating timer with a negative period calls `eval()` on rising and falling edges in turn every half period of 5 ms (clock 100 Hz)
- The reset of `counter.v` is asynchronous (`posedge rst`), so taking `rst` from 1 to 0 and calling `eval()` is enough
- To watch the LEDs by eye, set `HALF_US` to 250 000 (half period 250 ms, clock 2 Hz) and write the program again. The period of `led` becomes 8 clocks = 4 s

`lint` passed without warnings, as in 4-3 (`--lint-only -Wall` of Verilator 5.042). The `-Wall` conversion to C++ also gave no warnings (Verilator 5.048).
Built from an empty folder by the steps of 5-1, it produced `build/clock516.uf2` (94 208 bytes) (Pico SDK 2.2.0).
`arm-none-eabi-size` gives text 50 696 bytes and bss 2 456 bytes. **It has not been run on hardware.**

## Instrument settings

The instrument is the Logic of the AD3.

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO0 (CLK) and DIO2–DIO5 (`led`, `tick`, `ticks[0]`, `ticks[1]`). Sample rate 10 kHz (the window is 3.28 s) |
| Bus | DIO5 and DIO4 as the 2 bits of `ticks`, viewed in decimal (as in 4-3) |
| Logic trigger | Rising edge of DIO0. The first rising edge after reset |
| Time base | 20 ms/div (20 clocks in a 200 ms window) |
| Cursors | X1 at 45 ms, X2 at 125 ms. Both while `led` is H. The 80 ms between them is one period of `led` |

## Expected Logic screen

Fig. 3 is the browser screen of 4-3 (drawn with one clock taken as 1 ms). Fig. 4 is the Logic when the same Verilog runs on the Pico 2 fixed at 100 Hz.
**The value sequence is the same; only the time scale differs by 10 times.** The time on the browser screen is a provisional scale; on the Pico 2 screen it is the timer design value.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/logic/16-browser-vs-pico-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 Browser (4-3), one clock taken as 1 ms
device: generic
window: 20ms
signals:
  CLK: dio0 clock 1kHz
  LED: dio1 edges 0s=0 3ms=1 7ms=0 11ms=1 15ms=0 19ms=1
  TICK: dio2 edges 0s=0 2ms=1 3ms=0 6ms=1 7ms=0 10ms=1 11ms=0 14ms=1 15ms=0 18ms=1 19ms=0
  T0: dio3 edges 0s=0 3ms=1 7ms=0 11ms=1 15ms=0 19ms=1
  T1: dio4 edges 0s=0 7ms=1 15ms=0
buses:
  Ticks: T1 T0 dec
cursors: [4.5ms, 12.5ms]
trigger: CLK rising at 0s
```

</details>

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/logic/16-browser-vs-pico-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 Pico 2, same values, 10 ms per clock (design)
device: ad3
time: 20ms/div
start: -20ms
sample: 10kHz
signals:
  CLK: dio0 clock 100Hz
  LED: dio2 edges -20ms=0 30ms=1 70ms=0 110ms=1 150ms=0 190ms=1
  TICK: dio3 edges -20ms=0 20ms=1 30ms=0 60ms=1 70ms=0 100ms=1 110ms=0 140ms=1 150ms=0 180ms=1 190ms=0
  T0: dio4 edges -20ms=0 30ms=1 70ms=0 110ms=1 150ms=0 190ms=1
  T1: dio5 edges -20ms=0 70ms=1 150ms=0
buses:
  Ticks: T1 T0 dec
cursors: [45ms, 125ms]
trigger: CLK rising at 0s
```

</details>

- In both Fig. 3 and Fig. 4, `led` goes H on the edge after the third (the fourth) and stays H for 4 clocks. Only the time differs, 1 ms and 10 ms
- `tick` rises one clock before `led` changes: at 2 ms in Fig. 3 and at 20 ms in Fig. 4 (the third rising edge in both)
- The cursor spacing is one period of `led` (8 clocks): 8 ms in Fig. 3 and 80 ms in Fig. 4
- The times in Fig. 4 are **design values without any spread**. The jitter of the CLK period on hardware is measured in 5-10

## Values to check

**The Pico 2 screen has not been measured.** The value sequence is from Verilator on a PC (it matches 4-3).

| What to compare | Browser (4-3) | Pico 2 (this exercise) | Kind |
| --- | --- | --- | --- |
| Clocks on which `led` toggles | 4th, 8th, 12th, 16th, 20th | same (Verilator values) | the browser was run and checked; the Pico 2 is the PC value |
| Clocks on which `tick` is 1 | 3rd, 7th, 11th, 15th, 19th | same (Verilator values) | (same) |
| `count` after 100 clocks | 101 (`ticks` = 25, `tick` = 0, `led` = 1) | 101 (Verilator value on a PC) | the browser value is from 4-3 |
| Time of one clock | the speed at which the page ran it; not fixed | 10.000 ms (design value) | the Pico 2 is the timer design value |
| Period of `led` (ΔX (delta), cursors of Fig. 4) | 8 clocks (the time is not fixed) | 80 ms (design value). (write the measured value) ms | the Pico 2 is to be measured |
| Spread of the CLK period | (none; the time is not fixed) | (write the measured value) µs | measured as in 5-10 |
| Order of the changes on the 4 Logic lines | `tick` → `led` and `ticks[0]` together → `ticks[1]` | same order (write the measured result) | the Pico 2 is to be measured |

In 8-6 and 8-7, the same `counter.v` runs on a real FPGA, and the fact that **the time of one clock is set by a crystal** (with a small spread) is added to the continuation of this table.

## Verification by simulation (including items out of scope)

The checks run on a PC used Verilator 5.042 on the local machine. The size of the `.uf2` was rebuilt with the Docker of the text. The `counter.v` of 4-3 was extracted, and `count` was read at each rising edge after reset
(`sim/16-browser-vs-pico-counter43.v`, `sim/16-browser-vs-pico-tb.cpp`). The `clock516.cpp` of the text was rebuilt.
The `.uf2` and `arm-none-eabi-size` values were rebuilt from the `.cpp` and `.v` of the text with the Docker images of the text (Verilator 5.048 in `sfa-dev:local`, and Pico SDK 2.2.0 with `arm-none-eabi-gcc` 13.2.1 in `wb-pico-sdk`).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | no warnings | 0 warnings | Agrees |
| `led`, `tick`, `ticks[0]`, `ticks[1]`, `count` for the first 12 clocks | as in the table of the text | all 12 rows the same | Agrees |
| Clocks on which `led` toggles and `tick` rises | 4, 8, 12 … and 3, 7, 11 … | same | Agrees |
| `count` after 100 clocks | 101 (`ticks` = 25, `tick` = 0, `led` = 1) | 101, `ticks` = 25, `tick` = 0, `led` = 1 | Agrees |
| Period of `led` at 100 Hz | 8 clocks = 80 ms | 8 clocks × 10 ms (calculated) | Agrees as a calculated value |
| Size of the `.uf2` | 94 208 bytes, text 50 696, bss 2 456 | 94 208 bytes, text 50 696, bss 2 456 | Agrees |

Not verified:

- The browser screen (4-3), and the Logic waveforms and CLK spread of the Pico 2 (hardware and browser). Only the value sequence was checked on a PC

## Sources

Original work. `counter.v` is from 4-3. The browser screen is `examples/01-counter` of [soft-fpga](https://github.com/tommie-jp/soft-fpga), and how to run it on the Pico 2 is from 5-1 and 5-7.
The value sequence was run with Verilator (on a PC).
