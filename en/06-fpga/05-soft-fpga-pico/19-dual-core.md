---
book: fpga
chapter: 5
id: 5-19
title: Running on two cores — core 1 does nothing but eval
tier: 200
source: 自作
board: BB
device: PICO
ja: 6c9ec6f417bcca56b0a4be35d2a688eaafaf5361
---

# 5-19 Running on two cores — core 1 does nothing but eval

> [!WARNING]
> **This exercise has not been built on hardware.** The Pico 2 program was built up to the `.uf2`, and the order of the lines and the toggling of AUX were checked on a PC and in the emulator (picoemu), but it has not been written to a real board.
> The length of one clock and how much longer the clock that prints text becomes have **not been measured**. The time scales of Fig. 1 and Fig. 2 are assumed.

In 5-14, printing text over USB serial added its time to one clock. The main loop of the Soft-FPGA does two jobs in turn on one core: computing the circuit and sending the text.
The RP2350 of the Pico 2 has two Cortex-M33 cores. **Core 1 runs only `eval()`, and the job of printing text goes to core 0.** The time spent printing does not enter the clock of core 1.

| Decision | Content |
| --- | --- |
| Circuit | The counter of 2-4 widened to 32 bits (`counter.v`, `-GW=32`; `counter32` of 5-5) |
| One clock | Same as 5-5. Set CLK (GP16) H and `eval()` the rising edge, set it L and `eval()` the falling edge |
| AUX (GP17) | Toggles every 1000 clocks |
| Line printed | Every 1000 clocks, `count=<value of count>` to USB serial |
| SW1 OFF (1 core) | Core 0 runs 1000 clocks and then does the `printf` itself (same form as 5-14) |
| SW1 ON (2 cores) | Core 1 runs the clock and every 1000 clocks puts `count` into the box between the cores (FIFO). Core 0 only takes it out and does the `printf` |

SW1 is read only once, at start-up. After changing it, reset the Pico 2.

## The box between the cores

The RP2350 has one FIFO in each direction that passes 32-bit values between core 0 and core 1. It is a few words deep: the description in `pico/multicore.h` of Pico SDK 2.2.0 says 4 words on the RP2350 (a comment in the register definitions of the same SDK says 8 words; either way the form of this exercise does not change).
Core 1 checks for space with `multicore_fifo_wready()` before putting a value in. **If the FIFO is full, it does not put the value in and moves on.** Even when core 0 falls behind in sending text, core 1 does not wait.
What drops out then is a line (`count=5000` followed by `count=9000`, for example); the clock does not stop.

After core 1 is started, only core 1 touches the C++ model of the circuit, `top`. Core 0 uses only the values that come out of the box.
The `pico_tls.cpp` of 5-1 returns the same `thread_local` area to both cores, so running the model on both cores would break it (this does not happen in the form of this exercise).

## Why there are no figures

There is no schematic and no wiring diagram. The breadboard of Fig. 1 and Fig. 2 of 5-5 is used as it is; only the program and the measurement change.

## Parts

Same as 5-5, plus one USB cable. The power comes from USB at 5 V, and the Pico 2 makes 3.3 V from it (GPIO is 3.3 V, 0-3).

## Pico 2 program

The work folder and `board.h` stay as in 5-5, and `counter32` stays as the line in the `verilate.sh` of 5-5. To build, see [the build steps of 5-1](01-verilator-on-pico.md).

`dual519.cpp`:

```cpp
// 5-19 Running on two cores — core 1 does only eval, core 0 prints text
#include <stdio.h>
#include "board.h"
#include "pico/multicore.h"
#include "Vcounter32.h"

constexpr uint32_t EVERY = 1000;    // one line per 1000 clocks

static Vcounter32 top;

static inline void one_clock() {    // one clock, same as 5-5
    gpio_put(PIN_CLK, 1);
    top.clk = 1; top.eval();        // rising edge: count advances by 1
    put_leds(top.count >> 4);
    gpio_put(PIN_CLK, 0);
    top.clk = 0; top.eval();        // falling edge
}

static void core1_main() {          // core 1: runs only eval
    uint32_t n = 0;
    while (true) {
        one_clock();
        if (++n == EVERY) {
            n = 0;
            gpio_xor_mask(1u << PIN_AUX);
            if (multicore_fifo_wready())    // pass count if the box has room. If full, move on without passing
                multicore_fifo_push_blocking(top.count);
        }
    }
}

int main() {
    stdio_init_all();
    board_init();
    top.rst = 1;                    // reset for one clock only, stop with clk = 0
    top.clk = 0; top.eval();
    top.clk = 1; top.eval();
    top.clk = 0; top.eval();
    top.rst = 0;

    if (read_sw() & 0x8u) {         // SW1 ON: core 1 runs the clock, core 0 only prints text
        multicore_launch_core1(core1_main);
        while (true) {
            const uint32_t c = multicore_fifo_pop_blocking();
            printf("count=%lu\n", (unsigned long)c);
        }
    }
    uint32_t n = 0;                 // SW1 OFF: core 0 does both (same form as 5-14)
    while (true) {
        one_clock();
        if (++n == EVERY) {
            n = 0;
            gpio_xor_mask(1u << PIN_AUX);
            printf("count=%lu\n", (unsigned long)top.count);
        }
    }
}
```

- `multicore_launch_core1` runs `core1_main` on core 1. Core 0 then waits for values with `multicore_fifo_pop_blocking` and prints one line when one arrives
- Counting 1000 clocks and toggling AUX are the same on both paths. So the period of AUX ÷ 2000 compares the two
- The reset ends with `clk = 0`, so `count` equals the number of rising edges. The lines run `count=1000`, `count=2000` …

Add the following 4 lines to the end of `CMakeLists.txt`. `pico_multicore` is the library that starts core 1; the last 2 lines are the same USB settings as 5-14.

```cmake
add_soft_fpga(dual519 dual519.cpp counter32)
target_link_libraries(dual519 pico_multicore)
pico_enable_stdio_usb(dual519 1)
pico_enable_stdio_uart(dual519 0)
```

To include USB, build with a Pico SDK that contains TinyUSB (typed the same way as in "Note on your build environment" of 5-14).
`build_usb/dual519.uf2` is 122 368 bytes, and `arm-none-eabi-size` gives text 64 920 and bss 7 076 bytes (Verilator 5.048, Pico SDK 2.2.0). **It has not been run on hardware.**

## Instrument settings

The instrument is Logic of the AD3. Repeat the measurement of 5-5 on the two paths.

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO0 (CLK) and DIO1 (AUX). Start at a 10 MHz sample rate |
| Trigger | Rising edge of DIO1 (look around the clock in which AUX toggles, that is, the clock that prints text) |
| Cursors | The middle of the CLK H before AUX toggles, and the middle of the next H. ΔX (delta X) is the length of that clock |
| Average | Lower the sample rate so that two periods of AUX fit in the window, and take the period of AUX ÷ 2000 as the average of one clock |
| Terminal | As in 5-14, measure both with the terminal open and with it closed |

## Expected Logic screen

In Fig. 1 and Fig. 2, **both the time scale and the longer L are assumed** (one clock is taken as 10 µs, and the L of the clock that prints text as 15 µs). Look at the difference in shape; write the numbers after measuring.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/logic/19-dual-core-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 SW1 OFF (1 core), print clock has a long L
device: ad3
time: 5us/div
start: -5us
sample: 10MHz
signals:
  CLK: dio0 edges -5us=0 0s=1 5us=0 10us=1 15us=0 20us=1 25us=0 40us=1 45us=0
  AUX: dio1 edges -5us=0 25us=1
cursors: [22.5us, 42.5us]
trigger: CLK rising at 0s
```

</details>

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/logic/19-dual-core-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 SW1 ON (2 cores), CLK period unchanged
device: ad3
time: 5us/div
start: -5us
sample: 10MHz
signals:
  CLK: dio0 clock 100kHz
  AUX: dio1 edges -5us=0 25us=1
cursors: [22.5us, 32.5us]
trigger: CLK rising at 0s
```

</details>

- Fig. 1 is the one-core form. Only in the clock where AUX toggles is the L longer, by the time of the `printf`. The cursor ΔX is longer than a normal clock
- Fig. 2 is the two-core form. Core 0 prints the text, so the CLK period does not change around the AUX toggle

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Lines on the terminal | `count=1000`, `count=2000` … (values from the PC and picoemu) | One line every 1000 clocks |
| Average of one clock with SW1 OFF (period of AUX ÷ 2000) | (write after measuring) µs | The time of the `printf` is added once every 1000 clocks |
| Length of the clock where AUX toggles with SW1 OFF (ΔX of Fig. 1) | (write after measuring) µs | The time of printing text once |
| Average of one clock with SW1 ON | (write after measuring) µs | Should be close to the value of `counter32` in 5-6 (estimate) |
| Length of the clock where AUX toggles with SW1 ON (ΔX of Fig. 2) | (write after measuring) µs | Only the time to put the value into the box. Should be almost the same as a normal clock (estimate) |
| Whether lines drop out with SW1 ON | (write after measuring) | With the terminal closed or a slow terminal, lines are skipped when core 0 cannot keep up |

Splitting the work over two cores does not make `eval()` itself faster. Only **the time that other jobs took** is gained; the difference in circuit size seen in 5-6 stays as it is.

## Verification by simulation (including items out of scope)

For the SW1 OFF path, `counter.v` was turned into C++ with `-GW=32` by Verilator 5.042 on my PC, and the `board.h` and `dual519.cpp` of the text were run on the PC for 3000 clocks with stand-in GPIO (`sim/pcstub/`)
(`sim/19-dual-core-pc.cpp`; the same `sed` as 5-5, plus a line that deletes the `pico/multicore.h` line). The two-core path cannot run on the PC stand-ins, so it was checked with picoemu.
The `.uf2` and `arm-none-eabi-size` come from a build in the Docker image of the text (the same as 5-14: Pico SDK 2.2.0 with TinyUSB).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`counter.v -GW=32`, `-Wall`) | no warnings | no warnings | Agrees |
| Lines with SW1 OFF | `count=1000`, `2000`, `3000` | all 3 lines the same. 3000 CLK rising edges, 3 AUX toggles, core 1 not started | Agrees |
| Size of the `.uf2` | 122 368 bytes, text 64 920 and bss 7 076 bytes | the same | Agrees |

### Verification with the emulator (picoemu)

In picoemu (version and steps in [5-2](02-counter-led.md#verification-with-the-emulator-picoemu)), USB CDC stops after a few lines (5-14), so a separate `.uf2` was made without the 2 USB lines of the `CMakeLists.txt` in the text, printing to UART0 (the program of the text is the same), and loaded.
The two cores ran with picoemu's `-cores 2`. The check is `python3 sim/19-dual-core-emu.py ./picoemu dual519_uart.uf2`.

| Item | Value in the text | picoemu result | Verdict |
| --- | --- | --- | --- |
| Lines with SW1 OFF | every 1000, none missing | 616 lines (`count=1000` to `count=616000`), none missing | Agrees |
| AUX with SW1 OFF | toggles every 1000 clocks | every interval between toggles has 1000 CLK rising edges | Agrees |
| Lines with SW1 ON (core 1 runs the clock) | values every 1000 | cut off after 20 s of wall-clock time with 2527 to 3015 lines (changes on every run), from `count=1000` with none missing (the box never filled; we think this is because the picoemu UART does not wait) | Agrees |
| AUX with SW1 ON | toggles every 1000 clocks | every interval between toggles has 1000 CLK rising edges. Only core 1 drove CLK | Agrees |
| Time of one clock, the longer clock, dropped lines | write after measuring | picoemu with two cores runs on threads, and the time is not even a model value | out of scope (real time) |

What could not be checked:

- The time of one clock on the two paths, how much longer the clock that prints text is, and whether lines drop out on a USB terminal (hardware)

## Sources

Original work. Starting core 1 and the FIFO follow `pico_multicore` of the Raspberry Pi Pico SDK; the depth of the FIFO is from the comments in `pico/multicore.h` and `hardware/regs/sio.h` of the same SDK. How the FIFO between the cores works is in the SIO chapter of the [RP2350 Datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf). The measurement is from 5-5, and the form of printing text from 5-14.

See also: [Raspberry Pi Pico SDK (GitHub)](https://github.com/raspberrypi/pico-sdk)
