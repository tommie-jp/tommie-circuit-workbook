---
book: fpga
chapter: 5
id: 5-21
title: How many times faster does optimization make it
tier: 200
source: 自作
board: BB
device: PICO
ja: ba622f2e744c0a24c80499a5c818bbe7483502a7
---

# 5-21 How many times faster does optimization make it

> [!WARNING]
> **This exercise has not been built on hardware.** Seven `.uf2` files were built, and their sizes, the model time in the emulator (picoemu) and the time on a PC were obtained, but nothing has been written to a Pico 2.
> **How many times faster it is on real Pico 2 hardware is not measured** (fill in the empty cells after measuring). The picoemu and PC numbers are a rough idea of how they compare, not hardware values.

In 5-6 we saw that one clock of the Soft-FPGA gets longer with the size of the circuit. Without changing the circuit, there are two ways to make it faster: **optimization when turning it into C++ and into machine code**, and **where the instructions are read from**.
In this exercise the same circuit is built in seven ways, and the length of one clock is compared with the measuring method of 5-5.

| Decision | Content |
| --- | --- |
| Circuit | `many` of 5-6 (256 32-bit counters, `-GN=256`). The computation is heavy, so differences from optimization show easily |
| Main loop | the same form as `clock55.cpp` of 5-5. CLK (GP16) inverts every clock, AUX (GP17) every 1000 clocks |
| How to compare | take AUX period ÷ 2000 as the mean time for one clock (the same as 5-5) |

## The seven builds compared

| Name | gcc | Verilator | Location | What it shows |
| --- | --- | --- | --- | --- |
| `opt521` (reference) | `-O2` | default (`-O1`) | flash | `add_soft_fpga` of 5-1 as it is |
| `opt521_o0` | `-O0` | default | flash | unoptimized machine code |
| `opt521_os` | `-Os` | default | flash | machine code that favors size |
| `opt521_o3` | `-O3` | default | flash | machine code that favors speed |
| `opt521_v0` | `-O2` | `-O0` | flash | optimization turned off when Verilator writes the C++ |
| `opt521_v3` | `-O2` | `-O3` | flash | strong Verilator optimization |
| `opt521_ram` | `-O2` | default | RAM | everything is copied to RAM at startup and nothing is read from flash |

The Pico 2 normally reads instructions from the external flash (XIP). Instructions not in the cache are fetched from flash, which is slow. `copy_to_ram` copies the program into RAM at startup.
The default Verilator optimization is `-O1` (the `-O` entry of the Verilator user's guide).

## Why there are no figures

No schematic or wiring diagram is given. The breadboard of Fig. 1 and Fig. 2 of 5-5 is used as it is, and only the program changes.

## Parts

The same as 5-5. The supply is 3.3 V (the Pico 2 GPIO; why 5 V is not applied is in 0-3).

## Pico 2 program

The working folder and `board.h` stay as in 5-5, and `many.v` as in 5-6. For building, see ["Build it" in 5-1](01-verilator-on-pico.md#build-it).

`opt521.cpp`:

```cpp
// 5-21 How many times faster does optimization make it — run many (N = 256) idle with the measuring method of 5-5
#include "board.h"
#include "Vmany.h"

int main() {
    board_init();
    static Vmany top;

    top.rst = 1;                    // reset for only 1 clock and stop at clk = 0
    top.clk = 0; top.eval();
    top.clk = 1; top.eval();
    top.clk = 0; top.eval();
    top.rst = 0;

    unsigned n = 0;
    while (true) {
        gpio_put(PIN_CLK, 1);
        top.clk = 1; top.eval();    // rising edge: the 256 counters advance
        put_leds(top.sum >> 28);    // sum[31:28] to the LEDs
        gpio_put(PIN_CLK, 0);
        top.clk = 0; top.eval();    // falling edge
        if (++n == 1000) {          // invert AUX every 1000 clocks
            n = 0;
            gpio_xor_mask(1u << PIN_AUX);
        }
    }
}
```

At the end of `verilate.sh`, add two lines with different Verilator optimization. The class name is the same `Vmany`; only the output folder differs.

```bash
# bash on WSL2
verilator --cc --no-timing --no-trace -Wall --prefix Vmany -GN=256 -O0 --Mdir v_many_vo0 many.v
verilator --cc --no-timing --no-trace -Wall --prefix Vmany -GN=256 -O3 --Mdir v_many_vo3 many.v
```

Add the following at the end of `CMakeLists.txt`. `add_soft_fpga` adds `-O2`, so another `-O` added after it is the one that takes effect.

```cmake
add_soft_fpga(opt521     opt521.cpp many)       # reference
add_soft_fpga(opt521_o0  opt521.cpp many)
target_compile_options(opt521_o0 PRIVATE -O0)
add_soft_fpga(opt521_os  opt521.cpp many)
target_compile_options(opt521_os PRIVATE -Os)
add_soft_fpga(opt521_o3  opt521.cpp many)
target_compile_options(opt521_o3 PRIVATE -O3)
add_soft_fpga(opt521_v0  opt521.cpp many_vo0)   # Verilator -O0
add_soft_fpga(opt521_v3  opt521.cpp many_vo3)   # Verilator -O3
add_soft_fpga(opt521_ram opt521.cpp many)
pico_set_binary_type(opt521_ram copy_to_ram)    # copy everything to RAM, then run
```

All seven built with the steps of 5-1. **They have not been run on hardware.**

| Name | `.uf2` (bytes) | text (bytes) |
| --- | --- | --- |
| `opt521` | 94 720 | 51 020 |
| `opt521_o0` | 171 520 | 89 508 |
| `opt521_os` | 89 600 | 48 468 |
| `opt521_o3` | 97 792 | 52 628 |
| `opt521_v0` | 96 256 | 51 780 |
| `opt521_v3` | 94 720 | 51 020 |
| `opt521_ram` | 94 208 | 50 912 |

`opt521_v3` is the same size as the reference, and the C++ that Verilator wrote did not differ by a single character from `-O1` (for this circuit `-O3` adds no optimization).

## Instrument settings

The instrument is the Logic of the AD3. Write the seven `.uf2` files one at a time and measure with the same settings.

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO1 (AUX). A sampling rate at which two AUX periods fit in the window (32 768 samples). Fig. 1 is 50 kHz, 50 ms/div |
| Trigger | Rising edge of DIO1 |
| Cursors | In the middle of two consecutive H levels. ΔX (delta) ÷ 2000 is the mean time for one clock |
| `opt521_o0` | one clock is long (about 20 times by the rough idea below), so widen the window to about 5 s |

## Expected Logic screen

Fig. 1 draws the reference (`opt521`) with the picoemu model value (105.8 µs per clock). **It is not a hardware value.** What to see is how to read it (ΔX ÷ 2000).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/logic/21-optimize-speed.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 One AUX period is 2000 clocks (picoemu)
device: ad3
time: 50ms/div
start: -50ms
sample: 50kHz
signals:
  AUX: dio1 clock 4.7259Hz
cursors: [52.9ms, 264.5ms]
trigger: AUX rising at 0s
```

</details>

- ΔX = 211.6 ms ÷ 2000 = 105.8 µs is one clock (the picoemu model value)

## Values to check

The picoemu column is time counted with a per-instruction cycle model (no flash wait). The PC column is the ratio of times for running the same `many` on the local PC (x86-64). **Neither is a Pico 2 measurement.**

| Name | One clock in picoemu | Times faster than the reference (picoemu) | Times faster (PC) | One clock on the Pico 2 (measured) | Times faster (measured) |
| --- | --- | --- | --- | --- | --- |
| `opt521` (reference) | 105.8 µs | 1 | 1 | (measure and write) µs | 1 |
| `opt521_o0` | 2154.5 µs | 0.049 (20 times slower) | 0.26 | (measure and write) µs | (measure and write) |
| `opt521_os` | 125.2 µs | 0.85 | 0.99 | (measure and write) µs | (measure and write) |
| `opt521_o3` | 100.7 µs | 1.05 | 1.00 | (measure and write) µs | (measure and write) |
| `opt521_v0` | 119.1 µs | 0.89 | 0.92 | (measure and write) µs | (measure and write) |
| `opt521_v3` | 105.8 µs | 1 (same C++) | 1.00 | (measure and write) µs | (measure and write) |
| `opt521_ram` | 105.8 µs | 1 (picoemu has no flash wait) | — | (measure and write) µs | (measure and write) |

Things worth looking at:

- **Turning optimization off (`-O0`) makes it slower by an order of magnitude.** Above the reference `-O2`, even `-O3` is expected to gain less than 10 %. When speed is short, the first thing to check is whether optimization is on
- `-Os` cuts text by 5 %, and in picoemu one clock is 18 % longer. It fits more easily in the flash cache, so on hardware the difference may shrink (expected)
- The effect of `copy_to_ram` does not show in picoemu. On hardware the wait for flash reads should disappear, and **this column alone can only be known by measuring**
- All of these are differences of tens of percent; halving the circuit (5-6) almost doubles the clock. Optimization is no substitute for the size of the circuit

## Verification by simulation (including items out of scope)

| What | Tool | What came out |
| --- | --- | --- |
| lint | Verilator 5.048 (`verilate.sh`, `-Wall`) | no warnings for `-O0`, `-O1` or `-O3` |
| Build and size | the Docker images of the text (Verilator 5.048 in `sfa-dev:local`, Pico SDK 2.2.0 and `arm-none-eabi-gcc` 13.2.1 in `wb-pico-sdk`) | the size table above |
| Verilator `-O3` | `diff` | the C++ of `v_many` and `v_many_vo3` are the same. `v_many_vo0` differs |
| picoemu time | picoemu (version in [5-2](02-counter-led.md#verification-with-the-emulator-picoemu)), 100 million instructions | `python3 sim/21-optimize-speed-emu.py ./picoemu <folder of .uf2 files>` gives the mean interval between CLK rising edges. The values in the table above |
| PC time | the local Verilator 5.042 and g++ (x86-64), 200 000 clocks with sim/21-optimize-speed-pc.cpp, 3 runs | reference (`-O1`, `-O2`) 1278–1291 ns, gcc `-O0` 4973–5018 ns, `-Os` 1290–1293 ns, `-O3` 1276–1293 ns, Verilator `-O0` 1380–1452 ns, `-O3` 1274–1304 ns. The ratios use the middle value |
| Circuit answer | the 6 PC builds | `sum` after 200 000 clocks is `03194000` in every case |

What could not be checked:

- The time for one clock on real Pico 2 hardware (for all seven). In particular the effect of `copy_to_ram` (neither picoemu nor the PC has a flash wait)
- How well the picoemu time matches hardware. The picoemu ratios are close to ratios of instruction counts, while hardware ratios change with the cache and the flash

## Sources

Original work. gcc's `-O` is from [GCC Optimize Options](https://gcc.gnu.org/onlinedocs/gcc/Optimize-Options.html), Verilator's `-O` from the execution section of the [Verilator User's Guide](https://veripool.org/guide/latest/), and `copy_to_ram` from `pico_set_binary_type` of Raspberry Pi's Pico SDK.
The circuit `many.v` is from 5-6 and the measuring method from 5-5.

See also: [Raspberry Pi Pico SDK (GitHub)](https://github.com/raspberrypi/pico-sdk)
