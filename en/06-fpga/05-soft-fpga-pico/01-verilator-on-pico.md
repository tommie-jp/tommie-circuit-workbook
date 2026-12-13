---
book: fpga
chapter: 5
id: 5-1
title: How Verilog runs on the Pico 2 — building Verilator's C++ with the Pico SDK
tier: 50
source: 自作
board: —
device: PICO
ja: 8d342072714debaf539ea4acc47d9fffb95d970f
---

# 5-1 How Verilog runs on the Pico 2 — building Verilator's C++ with the Pico SDK

> [!WARNING]
> **This exercise is not yet tested on hardware.** On a PC we checked the Verilog lint and that a `.uf2` for the Pico 2 is built.
> Writing it to the Pico 2 and running it is 5-2, and that result has not been measured yet either.

This exercise has no wiring diagram and no Analog Discovery 3 figure. It is only built on a PC; nothing is assembled.

Chapter 4 ran Verilator's C++ in the browser. Chapter 5 runs it on the CPU of the Raspberry Pi Pico 2. No FPGA is used. The Pico 2 CPU computes the circuit's behavior one clock at a time and puts the result on the GPIO.
This approach is called Soft-FPGA
([Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4) ran it first with the 4-bit CPU TD4).

This exercise builds `blink.v` of 2-7 (a circuit that divides the clock and blinks an LED) for the Pico 2.

## How it works

Verilator turns one Verilog module into one C++ class. `blink.v` becomes a class called `Vblink`.

- The input and output ports become member variables of the class (`top.clk` `top.rst` `top.led`)
- Calling `top.eval()` computes the circuit once with the current inputs and updates the outputs and the flip-flop values
- The clock is just another input. Set `clk` to 0 and call `eval()`, set it to 1 and call `eval()`: two calls make one rising edge,
  and the circuit advances one clock

```cpp
while (true) {
    top.clk = 0; top.eval();   // falling edge
    top.clk = 1; top.eval();   // rising edge: the counter advances by 1
    gpio_put(PIN_LED, top.led);
}
```

The main loop of the Pico 2 repeats this. So **the clock frequency is set by how fast the main loop goes around once**.
The time for one pass depends on the amount of computation in `eval()` and on the GPIO reads and writes, and is not known until it is measured (how to measure it is 5-5).

## Figure

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/plantuml/01-verilator-on-pico.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Verilog to C++ with Verilator, then to a Pico 2 .uf2 with the Pico SDK

rectangle "blink.v\n(Verilog of 2-7)" as V #FFF8E1
rectangle "Verilator 5.048\n(sfa-dev Docker)\nverilate.sh" as VL #E8F0FE
rectangle "v_blink/Vblink*.cpp\ncircuit computation (eval)" as G #FFF8E1
rectangle "verilated.cpp\nVerilator runtime\n(copy from Soft-FPGA-Reversi)" as RT #FFF8E1
rectangle "main.cpp\nmain loop: eval and GPIO" as M #FFF8E1
rectangle "Pico SDK 2.2.0\n(wb-pico-sdk Docker)\nstub_mutex.h, cxx_minimal.cpp\npico_tls.cpp" as SDK #E8F0FE
rectangle "blink_pico.uf2" as U #E6F4EA
rectangle "Pico 2\nCPU computes the circuit\nand outputs on GP14" as P #E6F4EA

V --> VL
VL --> G
G --> SDK
RT --> SDK
M --> SDK
SDK --> U
U --> P : copy with\nBOOTSEL
@enduml
```

</details>

- From `blink.v` to the C++ (`v_blink/`) is the same as Chapter 4. From the Pico SDK rightward is the part for the Pico 2
- Verilator runs in Docker on the PC. Only the C++ that Verilator wrote and the runtime run inside the Pico 2
- Every exercise of Chapter 5 uses this procedure. From 5-2 on, only the parts that change per exercise are written

## Where the Pico SDK build fails, and how to fix it

The C++ that Verilator writes and its runtime (`verilated.cpp`) are meant for Linux on a PC. Built with the Pico SDK as they are, they stop at the points below. The fixes follow
`firmware/src/` of [Soft-FPGA-Reversi](https://github.com/tommie-jp/Soft-FPGA-Reversi), which runs on the Pico 2; only `pico_tls.cpp` (row 4) was added by this book.

| # | Where it stops | Cause | Fix |
| --- | --- | --- | --- |
| 1 | `'mutex' in namespace 'std' does not name a type` | The C++ of the Pico SDK has no `std::mutex` | Insert `stub_mutex.h` (defines a `mutex` that does nothing) at the top of every C++ file with `-include` |
| 2 | `condition_variable_any` and others in `verilated_threads.h` are missing | The runtime includes the threading machinery | The same `stub_mutex.h` marks `verilated_threads.h` and `verilated_trace.h` as already included and provides only the needed types as empty shells. No line of `verilated.cpp` is removed |
| 3 | Stops right after start with "VerilatedContext thread count mismatch" | On the Pico 2 the thread count is 0 and trips a runtime check | Use the `verilated.cpp` of Soft-FPGA-Reversi (a version with this check and `<iostream>`, `<sstream>` removed) |
| 4 | `undefined reference to '__aeabi_read_tp'` at link time | The function that returns the `thread_local` storage is missing from the newlib of Ubuntu's `arm-none-eabi-gcc` 13.2.1 | Add it in `pico_tls.cpp` (below. The difference from Soft-FPGA-Reversi is in 5-23) |

Also, Verilator's C++ uses `dynamic_cast`, so `CMakeLists.txt` enables RTTI (`PICO_CXX_ENABLE_RTTI`).
`cxx_minimal.cpp` replaces the C++ exception machinery with functions that do nothing, which makes the `.uf2` smaller.

`stub_mutex.h` and `verilated.cpp` are for Verilator 5.048; when the Verilator of `sfa-dev` is upgraded, adapt them again (5-13).
The reasons for choosing this procedure are in 5-23.

## Files

Put the following in an empty working folder.

| File | Contents | From |
| --- | --- | --- |
| `blink.v` | Verilog of 2-7 | 2-7 |
| `main.cpp` | Main loop | Given below |
| `verilate.sh` | Steps that turn the Verilog into C++ | Given below |
| `CMakeLists.txt` | Build settings | Given below |
| `pico_tls.cpp` | Row 4 of the table above | Given below |
| `stub_mutex.h` `cxx_minimal.cpp` | Rows 1 and 2 of the table above, and the replacement of the exception machinery | `firmware/src/` of Soft-FPGA-Reversi |
| `verilated.cpp` | Row 3 of the table above | `firmware/src/verilator-runtime/` of Soft-FPGA-Reversi |
| `pico_sdk_import.cmake` | Settings that load the Pico SDK | Copied inside the container at build time (below) |

Take the three files of Soft-FPGA-Reversi from the commit this book checked (`5be3b16`).

```bash
# bash on WSL2
R=https://raw.githubusercontent.com/tommie-jp/Soft-FPGA-Reversi/5be3b16ef907e9ce9c3b622187ad32672e432831/firmware/src
curl -fsSLO $R/stub_mutex.h
curl -fsSLO $R/cxx_minimal.cpp
curl -fsSLO $R/verilator-runtime/verilated.cpp
```

`main.cpp`:

```cpp
// Run blink.v of 2-7 on the Pico 2. The LED is on GP14
#include "pico/stdlib.h"
#include "Vblink.h"

#define PIN_LED 14

int main() {
    gpio_init(PIN_LED);
    gpio_set_dir(PIN_LED, GPIO_OUT);

    VerilatedContext ctx;
    Vblink top{&ctx};

    // Hold reset for 2 clocks
    top.rst = 1;
    for (int i = 0; i < 2; i++) {
        top.clk = 0; top.eval();
        top.clk = 1; top.eval();
    }
    top.rst = 0;

    while (true) {
        top.clk = 0; top.eval();   // falling edge
        top.clk = 1; top.eval();   // rising edge: the counter advances by 1
        gpio_put(PIN_LED, top.led);
    }
}
```

`verilate.sh` (typed inside `sfa-dev:local`):

```bash
#!/bin/sh
# Turn the Verilog into C++ (type inside the sfa-dev container)
set -e
rm -rf vlinc && cp -r /usr/local/share/verilator/include vlinc   # runtime headers
verilator --cc --no-timing --no-trace -Wall --prefix Vblink -GCLK_HZ=100000 --Mdir v_blink blink.v
```

- The first line copies the runtime headers (`include/`) to `vlinc/`. The Pico SDK side reads them
- The second line is the conversion. `--prefix` is the class name and `--Mdir` the folder for the C++. `-GCLK_HZ=100000` is a provisional value used in 5-2
- Because of `-Wall`, a single lint warning stops it. `--no-timing` means simulation-only constructs such as `#` delays are not used; `--no-trace` leaves out the waveform-recording machinery

`CMakeLists.txt`:

```cmake
cmake_minimum_required(VERSION 3.13)
set(PICO_BOARD pico2 CACHE STRING "Board type")
include(pico_sdk_import.cmake)
project(soft_fpga C CXX ASM)
set(CMAKE_CXX_STANDARD 17)
set(PICO_CXX_ENABLE_RTTI 1)          # the C++ that Verilator writes uses dynamic_cast
pico_sdk_init()

set(VL_INC ${CMAKE_SOURCE_DIR}/vlinc)              # Verilator include (copied from sfa-dev)
set(VL_RUNTIME ${CMAKE_SOURCE_DIR}/verilated.cpp)  # verilated.cpp of Soft-FPGA-Reversi
set_source_files_properties(${VL_RUNTIME} PROPERTIES COMPILE_FLAGS "-w")

# add_soft_fpga(name main-loop.cpp circuit ...)
# A circuit name M points to the folder v_M where verilate.sh wrote the C++
function(add_soft_fpga NAME MAIN)
    set(SRCS ${MAIN} cxx_minimal.cpp pico_tls.cpp ${VL_RUNTIME})
    set(DIRS "")
    foreach(M ${ARGN})
        file(GLOB GEN ${CMAKE_SOURCE_DIR}/v_${M}/V*.cpp)
        list(APPEND SRCS ${GEN})
        list(APPEND DIRS ${CMAKE_SOURCE_DIR}/v_${M})
        set_source_files_properties(${GEN} PROPERTIES COMPILE_FLAGS "-w")
    endforeach()
    add_executable(${NAME} ${SRCS})
    target_include_directories(${NAME} PRIVATE ${CMAKE_SOURCE_DIR} ${DIRS})
    target_include_directories(${NAME} SYSTEM PRIVATE ${VL_INC} ${VL_INC}/vltstd)
    # C++ sources read stub_mutex.h first (stands in for mutex and others the Pico lacks)
    target_compile_options(${NAME} PRIVATE -O2 -Wall -Wextra
        $<$<COMPILE_LANGUAGE:CXX>:-include ${CMAKE_SOURCE_DIR}/stub_mutex.h>)
    target_link_libraries(${NAME} pico_stdlib)
    pico_add_extra_outputs(${NAME})
endfunction()

# Below this line changes per exercise
add_soft_fpga(blink_pico main.cpp blink)
```

- `add_soft_fpga` puts the main loop, `cxx_minimal.cpp`, `pico_tls.cpp`, the runtime and the circuit's C++ into one `.uf2`. An exercise that uses two or more circuits lists the circuit names after it (5-6 and others)
- `-include` is the same as writing `#include` on the first line of the source. The files need no editing each time Verilator writes them again.
  The C++ that Verilator wrote and the runtime are built with `-w` so they give no warnings

`pico_tls.cpp`:

```cpp
// pico_tls.cpp — adds __aeabi_read_tp, missing from Ubuntu's arm-none-eabi-gcc (newlib)
// The Verilator runtime uses thread_local. The Pico 2 has one thread, so
// both cores get the same TLS area. The area is our own array.
// The linker script's __tls_base overlaps the start of .bss, so it is not used.
// ARM TLS starts at "thread pointer + 8", so an 8-byte gap is put at the front.
// Check with readelf that .tdata is empty (no thread_local with an initial value) and
// that .tbss is 0x44 bytes before using this.
alignas(8) static char tls_area[8 + 0x44];

extern "C" void* __aeabi_read_tp(void) {
    return tls_area;
}
```

Why the storage is our own array, and how to check the size of the array, are in 5-23.

## Build it

In the working folder, type the two lines below. The first goes from Verilog to C++ (`sfa-dev:local`), the second from C++ to `.uf2` (`wb-pico-sdk`). Both are containers made in 0-2.

```bash
# bash on WSL2
docker run --rm --user "$(id -u):$(id -g)" -v "$PWD":/work -w /work sfa-dev:local sh verilate.sh
docker run --rm --user "$(id -u):$(id -g)" -v "$PWD":/work -w /work wb-pico-sdk \
  bash -c 'cp /opt/pico-sdk/external/pico_sdk_import.cmake . && cmake -S . -B build -DPICO_BOARD=pico2 && cmake --build build -j8'
```

It is done when `build/blink_pico.uf2` exists. Writing it to the Pico 2 is the same as 0-2 (hold BOOTSEL while plugging in USB, then copy to the drive that appears).

The README rule is to give both C/C++ and MicroPython, but this chapter is written in C++ only. MicroPython cannot call Verilator's C++.

## Values to check

Values obtained by typing the steps above from an empty folder (not run on the Pico 2).

| What to check | What to type | Output |
| --- | --- | --- |
| Conversion to C++ and lint | `sh verilate.sh` (inside `sfa-dev:local`) | No warnings. `Verilator 5.048` in the Verilation Report. Five C++ files such as `Vblink.cpp` in `v_blink/` |
| Build | `cmake --build build` | No errors or warnings |
| Size of the `.uf2` | `ls -l build/blink_pico.uf2` | 92 160 bytes |
| Size of the program | `arm-none-eabi-size build/blink_pico.elf` | text 49 828 bytes, bss 2 388 bytes |
| Breakdown | `arm-none-eabi-size` per `.o` | The circuit (`v_blink/Vblink*.o`) is about 1.6 KB of text in total. The runtime (`verilated.cpp.o`) is about 64 KB of text; the unused parts drop out at link time |

The C-only `blink.uf2` of 0-2 was 12 800 bytes. Most of the size is in the runtime, not the circuit.
With the other procedure, the `.uf2` of the same `blink` was 600 576 bytes (5-23). Trimming the runtime is 5-13.

## Verification by simulation (including items out of scope)

With the Docker images of the text (Verilator 5.048, Pico SDK 2.2.0 with `arm-none-eabi-gcc` 13.2.1) and the eight files of "Files", we rebuilt from an empty folder and compared with "Values to check".

| Item | Result | Verdict |
| --- | --- | --- |
| Conversion to C++ (`-Wall`) | No warnings, `Verilator 5.048 2026-04-26 rev v5.048`, five C++ files | Agrees |
| Build | No errors | Agrees |
| Size of the `.uf2` | 92 160 bytes | Agrees |
| Size of the program | text 49 828, bss 2 388 bytes | Agrees |
| Text of the circuit `.o` files | 1 567 bytes (48 + 172 + 219 + 508 + 620) | Agrees |
| Text of the runtime (`verilated.cpp.o`) | 64 013 bytes | Agrees |

What could not be checked:

- Writing to the Pico 2 and running it (hardware). Continued in 5-2

## Sources

Original work. The way to build with the Pico SDK (`stub_mutex.h`, `cxx_minimal.cpp`, a `verilated.cpp` for the Pico, RTTI) follows
`firmware/CMakeLists.txt`, `firmware/src/` and `doc/07-Picoビルド.md` of [tommie-jp/Soft-FPGA-Reversi](https://github.com/tommie-jp/Soft-FPGA-Reversi) (commit `5be3b16`).
The Soft-FPGA approach and the idea of inserting with `-include` come from `verilator-TD4/` and `etc/92-FAQ.md` of [tommie-jp/Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4).
`eval()` and the model class are from the [Verilator User's Guide](https://veripool.org/guide/latest/).
The Pico SDK is version 2.2.0 of [raspberrypi/pico-sdk](https://github.com/raspberrypi/pico-sdk).
