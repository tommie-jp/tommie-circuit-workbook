---
book: fpga
chapter: 5
id: 5-13
title: Getting the Verilator runtime through on the Pico — what to cut and what to replace
tier: 100
source: 自作
board: —
device: PICO
ja: 6213bab77ac1dc72e0457f083d11dbb2066124db
---

# 5-13 Getting the Verilator runtime through on the Pico — what to cut and what to replace

> [!WARNING]
> **This exercise has not been run on hardware.** What was checked is the Verilator conversion and the Pico SDK build (that a `.uf2` is produced) in Docker on a PC,
> and a reading of the runtime source. Where the text says "on the Pico 2 this would happen", that is from reading the source and has not been checked on hardware.

This exercise has no wiring diagram and no Analog Discovery 3 figure. It is only built on a PC; nothing is assembled.

In 5-1, four places were changed to get the Verilator runtime (`verilated.cpp`) through the Pico SDK.
This exercise revisits why those four are needed, **one runtime role at a time**, and describes how to find the cut places again after a Verilator version upgrade.
What happens when the Verilog contains `$display`, `$finish` or `$readmemh`, checked by building, is split off into 5-26.

## Roles of the runtime and how the Pico handles them

The C++ that Verilator generates holds only the circuit computation (`eval()`). The **surrounding jobs** — formatting for `$display`, `$finish`, file reading and writing,
multiple threads and waveform recording — are taken on by the runtime (`verilated.cpp`).
The surrounding jobs are written assuming Linux on a PC, so how to handle each must be decided to get through on the Pico 2.

| Role | What the runtime does | Handling on the Pico | Method |
| --- | --- | --- | --- |
| Threads | `std::mutex`, `std::condition_variable`, thread pool | Not used (the Pico 2 Soft-FPGA runs on one thread) | Insert `stub_mutex.h` at the top of every C++ file and replace them with types that do nothing |
| Text formatting and output | Formats `$display` and the like and outputs with `printf` | Used as it is. Output goes to stdio (UART0 on GP0 and GP1 by default). Output to USB is 5-14 | Call `stdio_init_all()`. Without it nothing comes out |
| Files | `$readmemh` and `$fopen` call `fopen` | **Not available.** The Pico has no file system | Replace `$readmemh` with an `initial` statement (5-26) |
| Exit | `$finish` sets `gotFinish`. `$stop` and `$fatal` call `std::exit(1)` | For `$finish`, the main loop checks `gotFinish()` and stops. For `exit`, `_exit` is an infinite loop (from reading the source) | The program checks `gotFinish()` (5-26) |
| Waveform recording | Writing VCD and FST for `--trace` | **Not used.** Generate with `--no-trace` | The option in `verilate.sh` of 5-1. With tracing on, compilation fails (below) |
| Time | `clock_gettime`, `sc_time_stamp` | Not used | `stub_mutex.h` provides `clock_gettime` in a form that returns 0 |
| Exceptions and type information | `dynamic_cast`, the exception mechanism | Enable RTTI; replace exceptions with functions that do nothing | `PICO_CXX_ENABLE_RTTI`, `cxx_minimal.cpp` |
| Checks and diagnostics | Thread-count check, diagnostic messages with string streams (`<sstream>`) | Cut (not needed to run) | `verilated.cpp` of Soft-FPGA-Reversi |

### What was cut — the difference between `verilated.cpp` of Soft-FPGA-Reversi and Verilator 5.048

The `verilated.cpp` taken in 5-1 (commit `5be3b16` of Soft-FPGA-Reversi) and the `verilated.cpp` of Verilator 5.048 in `sfa-dev` were compared with `diff`.

```bash
# bash on WSL2
docker run --rm sfa-dev:local cat /usr/local/share/verilator/include/verilated.cpp > orig_verilated.cpp
diff orig_verilated.cpp verilated.cpp
```

There are 5 differences, 50 lines counting the `<` and `>` lines together. All of them are places that **build the runtime's diagnostic and check strings**, and none touches the circuit computation.

| Place (line) | Original | Change | Reason |
| --- | --- | --- | --- |
| `#include <iostream>` and `<sstream>` (62, 66) | Standard library I/O | Removed | Pulls in C++ locales and so on, making the `.uf2` larger (the difference of 600 576 bytes vs 92 160 bytes in "Values to check" of 5-1) |
| Thread-count check (3126) | Stops if the model has more threads than the context | Check removed | On the Pico 2, `hardware_concurrency()` returns 0 and trips the check (row 3 of the table in 5-1) |
| Argument diagnostic `fail` (3295) | Builds the message with `std::stringstream` | Fixed message | Not reached, because `Verilated::commandArgs()` is not called |
| SystemC time-precision diagnostic (3576) | Builds the message with `std::ostringstream` | Fixed message | SystemC is not used |

The line numbers are those of 5.048. The two places that use `<sstream>` (3295, 3576) only build messages for abnormal termination.

## No waveform recording

`--no-trace` in `verilate.sh` was changed to `--trace`, `p_none` of 5-26 was converted again, and it was built with the Pico SDK.
**Compilation failed.** `verilated_vcd_c.h` needs `VerilatedTrace` and `VerilatedTracePrefixType`,
but `stub_mutex.h` pretends `verilated_trace.h` has been read and leaves it empty, so the types are not found.

Look at waveforms on the PC (0-6). On the Pico 2, either put the signals you want to see on GPIO and view them in Logic (5-5 to 5-12), or print them as text over USB serial (5-14).

## When the Verilator version goes up

After upgrading the Verilator in `sfa-dev`, find the cut places again in this order.

1. Extract the runtime of the new Verilator and `diff` it with `verilated.cpp` of Soft-FPGA-Reversi (the command above).
   If the differences are only of the four kinds in the table of 5-1, copy those lines over again
2. Rewrite the target version at the top of `stub_mutex.h`. Check with `grep` whether `verilated.cpp` now needs more symbols
   from `verilated_threads.h` and `verilated_trace.h`
3. Rebuild `blink` of 5-1 and `p_none`, `p_disp` and `p_rom2` of 5-26, and check that they link
4. Write it to the Pico 2 and check that the LED blinking of 5-2 works (needs hardware)

## Values to check

**Not run on hardware.** The table shows values from building in Docker on a PC (Verilator 5.048, Pico SDK 2.2.0).

| What to check | Command | Output |
| --- | --- | --- |
| Building after conversion with `--trace` | `cmake --build` | Compile error (`VerilatedTrace` is an incomplete type) |
| `diff` of 5-1 | `diff orig_verilated.cpp verilated.cpp` | 5 places, 50 lines. Only diagnostic messages and checks |

## Verification by simulation (including items out of scope)

`p_none.v` of 5-26 (`sim/13-runtime-trim-none.v`) was converted with `--trace` and built with the Pico SDK, the `diff` of `verilated.cpp` was taken again,
and `newlib_interface.c` of the Pico SDK was read. The build used the Docker images of the text (Verilator 5.048 in `sfa-dev:local`, Pico SDK 2.2.0 in `wb-pico-sdk`, `arm-none-eabi-gcc` 13.2.1).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| Build with `--trace` | compile error (`VerilatedTrace` is an incomplete type) | `invalid use of incomplete type 'class VerilatedTrace<...>'` and `'VerilatedTracePrefixType' was not declared` | Agrees |
| `_exit` and `_open` | `_exit` is an infinite loop of `__breakpoint()`, `_open` returns −1 | As in `newlib_interface.c` | Agrees |
| `diff` of `verilated.cpp` | 5 places, 50 lines, at lines 62, 66, 3126, 3295, 3576 | The `diff` between `verilated.cpp` of 5.048 in `sfa-dev` and `verilated.cpp` of commit `5be3b16` has 5 places and 50 lines (`62c62,67`, `66d70`, `3126,3133c3130,3136`, `3295,3302c3298,3302`, `3576,3584c3576,3580`) | Agrees |

Not verified:

- The hang at `exit` on the Pico 2 (hardware). Only from reading the source

## Sources

Original work. The runtime mechanism is from the [Verilator User's Guide](https://veripool.org/guide/latest/) and `verilated.cpp` and `verilated.h` of Verilator 5.048.
`_exit`, `_open` and the default UART of the Pico SDK are from `pico_clib_interface/newlib_interface.c` and `boards/pico2.h` of Pico SDK 2.2.0.
The `verilated.cpp` and `stub_mutex.h` modified for the Pico are from [tommie-jp/Soft-FPGA-Reversi](https://github.com/tommie-jp/Soft-FPGA-Reversi) (commit `5be3b16`).
