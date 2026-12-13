---
book: fpga
chapter: 6
id: 6-17
title: Running the 99-second timer on the Pico 2 — the Soft-FPGA main loop and a fixed clock
tier: 100
source: 自作
board: BB
device: PICO
ja: 7fdb3abb2c7e64cb7640495b964a1556d47c774a
---

# 6-17 Running the 99-second timer on the Pico 2 — the Soft-FPGA main loop and a fixed clock

> [!WARNING]
> **This exercise has not been built on hardware.**
> The Pico 2 program was checked up to building the `.uf2`, but it has not been programmed and run. Lighting the 7-segment displays, the buzzer sound and measuring with the AD3 have not been done.
> The "Values to check" are design values and simulated values, not measured ones.

The 99-second timer `timer99`, designed in [6-7](07-timer-99s.md) and checked in a simulation on a PC, is put on the Soft-FPGA of the Pico 2 and run.
The clock is fixed at **1 kHz (1 clock = 1 ms)** with the repeating timer of 5-7. Once it runs, the AD3 Logic measures the 1 second and the buzzer sound.

## Schematic and wiring diagram

The circuit and the parts are as in [6-19](19-timer-99s-wiring.md) (Fig. 1 of 6-19 is the schematic, Fig. 2 the wiring diagram, and the parts are in the "Parts" table of 6-19). It is the same circuit as the previous exercise, so it is not repeated here.
As in Fig. 2 of 6-19, the AD3 reads `SEC` (GP14) with DIO0, `BZ` (GP15) with DIO1 and `SS` (GP1) with DIO2.

## Pico 2 program

How to build it is in 5-1 (the build tools) and 5-7 (fixing the clock at 1 kHz with a repeating timer). In an empty working folder, put `timer99.v`, `key_repeat.v` and `seg7dec.v` of [6-7](07-timer-99s.md#verilog) and `debounce.v` of [6-3](03-debounce.md) (copy the code blocks of the text for both), and the following files.

| File | Contents | From |
| --- | --- | --- |
| `main.cpp` | main loop and pin assignment | shown below |
| `verilate.sh` | steps that turn the Verilog into C++ | shown below |
| `CMakeLists.txt` | build settings | the one of 5-1. Replace the last line with the line below |
| `pico_tls.cpp` `stub_mutex.h` `cxx_minimal.cpp` `verilated.cpp` | parts that run the Verilator C++ on the Pico 2 | the same as 5-1 |

`main.cpp`:

```cpp
// 6-7 99-second timer — run timer99.v at 1 kHz from a repeating timer interrupt (5-7)
#include "pico/stdlib.h"
#include "Vtimer99.h"

constexpr int64_t HALF_US = 500;              // half period 500 µs -> 1 kHz clock

constexpr uint PIN_PLUS = 0;                  // "+" (0 when pressed)
constexpr uint PIN_SS   = 1;                  // "start/stop" (0 when pressed)
constexpr uint PIN_SEC  = 14;                 // 1-second mark (DIO0 of the AD3)
constexpr uint PIN_BZ   = 15;                 // piezo sounder (DIO1 of the AD3)
//                              a   b   c   d   e   f   g
constexpr uint PIN_TENS[7] = {  4,  5, 18, 17, 16,  3,  2 };   // tens place (DS1)
constexpr uint PIN_ONES[7] = {  8,  9, 21, 20, 19,  7,  6 };   // ones place (DS2)

static VerilatedContext ctx;
static Vtimer99 top{&ctx};
static unsigned g_clk = 0;

static void out_init(uint pin) {
    gpio_init(pin);
    gpio_set_dir(pin, GPIO_OUT);
    gpio_put(pin, 0);
}

static void in_init(uint pin) {
    gpio_init(pin);
    gpio_set_dir(pin, GPIO_IN);
    gpio_pull_up(pin);                        // no external resistor (6-2)
}

static void put_outputs() {
    for (int i = 0; i < 7; i++) {
        gpio_put(PIN_TENS[i], (top.seg_tens >> i) & 1u);
        gpio_put(PIN_ONES[i], (top.seg_ones >> i) & 1u);
    }
    gpio_put(PIN_SEC, top.sec);
    gpio_put(PIN_BZ, top.buzzer);
}

static bool on_half(repeating_timer_t*) {
    g_clk ^= 1u;                              // rising and falling edges in turn
    if (g_clk) {                              // read the buttons before the rising edge
        top.btn_plus_n = gpio_get(PIN_PLUS);
        top.btn_ss_n   = gpio_get(PIN_SS);
    }
    top.clk = g_clk;
    top.eval();
    put_outputs();
    return true;                              // call again
}

int main() {
    for (int i = 0; i < 7; i++) { out_init(PIN_TENS[i]); out_init(PIN_ONES[i]); }
    out_init(PIN_SEC);
    out_init(PIN_BZ);
    in_init(PIN_PLUS);
    in_init(PIN_SS);

    // hold the reset for 2 clocks
    top.btn_plus_n = 1;
    top.btn_ss_n   = 1;
    top.rst = 1;
    for (int i = 0; i < 2; i++) {
        top.clk = 0; top.eval();
        top.clk = 1; top.eval();
    }
    top.rst = 0;
    top.clk = 0; top.eval();

    repeating_timer_t timer;
    // a negative period means "from one call start to the next". The length of the computation does not shift the period
    add_repeating_timer_us(-HALF_US, on_half, nullptr, &timer);

    while (true)
        tight_loop_contents();
}
```

- An interrupt every 500 µs changes `clk` between 0 and 1 and calls `eval()` (5-7). The clock is 1 kHz, and one second of `timer99` is 1000 rising edges
- The buttons are read before the rising edge. They are read only once per ms, but that is enough because `debounce` checks whether a value lasts 20 ms (6-3)
- The segments put bits 0–6 (a–g) of `seg_tens` and `seg_ones` out one by one on the GPIO pins of the table

| Verilog | Pico 2 | Direction | Setting |
| --- | --- | --- | --- |
| `clk` | (no pin) | — | 0 and 1 are put in alternately and evaluated by a timer interrupt every 500 µs (5-7). 1 kHz |
| `rst` | (no pin) | — | 1 only for the first 2 clocks after start-up |
| `btn_plus_n` | GP0 | input | enable the internal pull-up. SW1 |
| `btn_ss_n` | GP1 | input | enable the internal pull-up. SW2 |
| `seg_tens[0]`–`[6]` (a–g) | GP4, GP5, GP18, GP17, GP16, GP3, GP2 | output | DS1 (tens place) |
| `seg_ones[0]`–`[6]` (a–g) | GP8, GP9, GP21, GP20, GP19, GP7, GP6 | output | DS2 (ones place) |
| `sec` | GP14 | output | DIO0 of the AD3 |
| `buzzer` | GP15 | output | BZ1 and DIO1 of the AD3 |
| `o_state` `o_count` | (no pin) | — | not used |

The segment order jumps around so that, on the breadboard, wires can run from the upper and lower rows of the Pico 2 to the lower and upper pins of the 7-segment displays without crossing (Fig. 2 of 6-19).

`verilate.sh` (type it inside `sfa-dev:local`):

```bash
#!/bin/sh
# Turn the Verilog into C++ (type this inside the sfa-dev container)
set -e
rm -rf vlinc && cp -r /usr/local/share/verilator/include vlinc
verilator --cc --no-timing --no-trace -Wall --prefix Vtimer99 --top-module timer99 --Mdir v_timer99 \
  timer99.v debounce.v key_repeat.v seg7dec.v
```

The last line of `CMakeLists.txt`:

```cmake
add_soft_fpga(timer99_pico main.cpp timer99)
```

The build is the same two lines as "Building" in 5-1. Typed from an empty folder, it gave the following. **It has not been run on hardware.**

| What to check | Result |
| --- | --- |
| conversion to C++ and lint (`sh verilate.sh`) | no warnings. `Verilator 5.048` in the Verilation Report |
| build (`cmake --build build`) | no errors. No warnings from `main.cpp` |
| size of the `.uf2` | `build/timer99_pico.uf2` is 97 280 bytes |
| size of the program (`arm-none-eabi-size`) | text 52 456 bytes, bss 2 840 bytes |

## Instrument settings

The instrument is the AD3 Logic. What is to be seen is the sequence of zeros and ones and their times, not the shape of a voltage, so Logic was chosen.

| Instrument | Setting |
| --- | --- |
| Logic | enable DIO0 (`SEC`), DIO1 (`BZ`) and DIO2 (`SS`). DIO at 3.3 V. Common GND (0-4) |
| Viewing the 1 second (Fig. 1) | time base 1 s/div (10 s over 10 divisions). Sampling at 1 kS/s (10,000 samples in 10 s, within the 32 768 samples per line of the AD3). Trigger on the falling edge of DIO2 (where start is pressed). Show 1 s before the trigger |
| Viewing the buzzer sound (Fig. 2) | time base 1 ms/div (10 ms over 10 divisions). Sampling at 100 kS/s. Trigger on the rising edge of DIO1. Show 3 ms before the trigger |

The fastest change is the 0.1 s for which the button was held in Fig. 1, and the toggle every 1 ms in Fig. 2. In both, the sampling is much faster than 4 times that.

## Expected Logic screen

The simulated times are copied as they are. For Fig. 1, the time left is 10 s or more, and the button is taken as pressed for 0.1 s without bounce.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/logic/17-timer-99s-pico-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 Counts 22.5 ms after the press, SEC 0.5 s per 1 s
device: ad3
time: 1s/div
start: -1s
sample: 1kHz
signals:
  SEC: dio0 edges -1s=0 22.5ms=1 522.5ms=0 1022.5ms=1 1522.5ms=0 2022.5ms=1 2522.5ms=0 3022.5ms=1 3522.5ms=0 4022.5ms=1 4522.5ms=0 5022.5ms=1 5522.5ms=0 6022.5ms=1 6522.5ms=0 7022.5ms=1 7522.5ms=0 8022.5ms=1 8522.5ms=0
  SS: dio2 edges -1s=1 0s=0 100ms=1
cursors: [272.5ms, 1272.5ms]
trigger: SS falling at 0s
```

</details>

- X1 (272.5 ms) and X2 (1.2725 s) are at the middle of the 1 of `SEC` in the first and second seconds. ΔX (delta X) is 1.000 s and 1/ΔX is 1.000 Hz
- `SEC` becomes 1 22.5 ms after start is pressed, and after that it is 1 for 0.5 s every 1 s. The display goes down by 1 every 1 s after this rising edge
- On hardware, the 1 s depends on the accuracy of the clock fixed in 5-7. If one clock is off from 1.000 ms, the 1 s is off by the same ratio

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/logic/17-timer-99s-pico-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 At 0, BZ toggles every 1 ms, 2 ms = 500 Hz
device: ad3
time: 1ms/div
start: -3ms
sample: 100kHz
signals:
  SEC: dio0 low
  BZ: dio1 pattern 0001010101 bit 1ms from -3ms
cursors: [500us, 2.5ms]
trigger: BZ rising at 0s
```

</details>

- t = 0 is the first rising edge of `BZ`. `RING` was entered 1 ms before that (the clock where `01` became `00`), and `SEC` stays 0 because it is the second half of the last second of `RUN`
- X1 (0.5 ms) and X2 (2.5 ms) are at the middles of two successive ones. ΔX is 2.000 ms and 1/ΔX is 500.0 Hz
- After this, `BZ` sounds for 0.5 s and rests for 0.5 s. At 1 s/div the 1 ms toggles are too fine and fill in solid, so the sounding and resting periods are given in the table instead of a figure

## Values to check

Design values and simulated values. Not measured on hardware. On hardware, read the following values in Logic and add them to the table. For the other values, the long press and the stop at 99 are in 6-7, and the current in the "Values to check" of 6-19.

| What to look at | Design value or simulation | Where it came from | Hardware (measure and fill in) |
| --- | --- | --- | --- |
| period of `SEC` | 1.000 s (1000 clocks), 1 for 0.5 s | test of 6-7, Fig. 1 | |
| from pressing start until counting begins | 22.5 ms (pressed without bounce) | short test of 6-7, Fig. 1 | |
| buzzer square wave | 500 Hz (period 2 ms, toggles every 1 ms) | test of 6-7, Fig. 2 | |
| sounding and resting periods | 0.5 s each (250 periods per second) | test of 6-7 | |

## Verification by simulation (including items out of scope)

The `.uf2` was built again with the Docker images of the text (Verilator 5.048 of `sfa-dev:local` and `wb-pico-sdk`), with the same steps as 6-6.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| size of the `.uf2` | 97 280 bytes | 97 280 bytes | Agrees |
| size of the program | text 52 456, bss 2 840 bytes | text 52 456, bss 2 840 bytes | Agrees |

### Verification with the emulator (picoemu)

`timer99_pico.uf2` was loaded into picoemu (`b83786f` of `danish9661/pico-emulator` with `sim/picoemu-m33.patch` applied; procedure in [5-2](../05-soft-fpga-pico/02-counter-led.md#verification-with-the-emulator-picoemu)) and run on the Cortex-M33. The inputs were given with `-script` (in ms steps).
The check is `python3 sim/picoemu-check.py --picoemu ./picoemu --uf2 <folder with the .uf2 files> 6-17`. picoemu is a functional model, so real time (period, jitter, frequency) was left out of scope.

| Item | Value in the text | picoemu result | Verdict |
| --- | --- | --- | --- |
| display in the setting state | start is ignored at 00. "+" 3 times gives 03, held for 2 s gives 20 | 00, 03, 20 | Agrees |
| while running | 15 at 5.5 s, stays 15 when stopped, still 15 3 s later | 15, 15, 15 | Agrees |
| period and H width of `SEC` | 1000 ms, 500 ms | 1000 ms, 500 ms (excluding the 3.68 s while stopped) | Agrees |
| time of entering `RING`, and the buzzer | `RING` at 26 394 ms, first buzzer rising edge 1 ms later | first buzzer rising edge at 26 395 ms. Display 00 after 15 s | Agrees |
| buzzer | 250 rising edges per second, period 2 ms, sounding 0.5 s and resting 0.5 s | 250, 2.0 ms, 5 periods of 50 per 100 ms → 5 periods of rest | Agrees |
| back to `SET` after 30 s, stop at 99 | as in the test | this check ran only up to 56 s (last buzzer at 55.9 s). The stop at 99 was not run | Not checked |

What could not be checked:

- programming the Pico 2, lighting the 7-segment displays, the buzzer sound, and measuring with the AD3

## Sources

Original work.

- The way of running Verilog on the Pico 2 is `verilator-TD4/main.cpp` of [tommie-jp/Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4), and the build steps are
  from [tommie-jp/Soft-FPGA-Reversi](https://github.com/tommie-jp/Soft-FPGA-Reversi) (5-1)
- The repeating timer is `pico_time` of Raspberry Pi's Pico SDK (`add_repeating_timer_us`, 5-7)
