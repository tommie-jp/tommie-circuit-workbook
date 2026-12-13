---
book: fpga
chapter: 5
id: 5-23
title: Choosing how to build with the Pico SDK — the other procedure and where thread_local lives
tier: 100
source: 自作
board: —
device: PICO
ja: 241ed5e4c2c7cb8c7f8dcdadb41e395f5181b399
---

# 5-23 Choosing how to build with the Pico SDK — the other procedure and where thread_local lives

> [!WARNING]
> **This exercise has not been run on hardware.** It goes as far as building on the PC with Docker and checking the size and sections of the `.uf2`.

This exercise has no wiring diagram and no Analog Discovery 3 figure. It only builds on a PC, and nothing is assembled.

In 5-1, one procedure was chosen for building Verilator's C++ with the Pico SDK, and the build followed it.
This exercise explains why that procedure was chosen, by comparing it with the other procedure.
It then explains why `pico_tls.cpp` of 5-1 places the storage for `thread_local` in its own array. The files and commands are as in 5-1.

## Why this procedure was chosen

Chapter 5 was first written with two procedures. The other one copied the runtime of Verilator 5.042 installed on the PC with one line removed by `sed`,
supplied `PRIu64` in a homemade `pico_compat.h`, and replaced `thread_local` with an empty word. Both built as far as the `.uf2`.
This book chose the procedure in the table of 5-1 for the following reasons.

- The tool versions can be pinned. Verilator runs in the `sfa-dev` Docker of 0-2 (5.048) and the Pico SDK in the `wb-pico-sdk` Docker (2.2.0, `arm-none-eabi-gcc` 13.2.1).
  The version of Verilator installed on a PC differs from person to person
- Only one file is written by hand, `pico_tls.cpp`. The other three are just copied from Soft-FPGA-Reversi
  (Soft-FPGA-Reversi uses xPack `arm-none-eabi-gcc` 15.2.1, so it does not write the functions of `pico_tls.cpp` itself)
- It follows something that runs on the Pico 2. Soft-FPGA-Reversi runs the Verilator 5.048 runtime on the Pico 2
- It does not change the meaning of `thread_local`. Replacing it with an empty word changes how the runtime holds its variables. `pico_tls.cpp` only returns one storage location, and `thread_local` stays as it is
- Check 3 in the table of 5-1 is removed. In the other procedure this check remained (whether it stops on the Pico 2 was not checked)

## Why the thread_local storage is placed in an array

The area is placed in its own array `tls_area` because, if `__tls_base` (the start of `.tbss`) of the linker script of Pico SDK 2.2.0 (`memmap_default.ld`) is used as it is,
**`.tbss` and `.bss` overlap at the same addresses**. `.tbss` is the template for TLS, and the linker does not reserve space for it.
In the overlapping range, variables in `.bss` and `thread_local` variables use the same place and overwrite each other.
The `blink` of 5-1 ran in the emulator (the check of 5-2). A `.uf2` holding five circuits, as in 5-6, corrupted the `thread_local` variables in the overlap and
stopped at Verilator's startup check (where `VerilatedSyms` checks the marker of `VerilatedContext`). Switching to the array made 5-6 run too.
The size of the array is the sum of 8 bytes required by the ARM convention and the 0x44 bytes of `.tbss`;
check with `arm-none-eabi-readelf -S build/blink_pico.elf` that `.tdata` is 0 bytes and `.tbss` is 0x44 bytes before using it. If these change, fix the size of the array.

## Values to check

Values obtained by typing in the working folder of 5-1. Not run on the Pico 2.

| What to check | What to type | What came out |
| --- | --- | --- |
| Without `pico_tls.cpp` | `cmake --build build` | at link time, `undefined reference to '__aeabi_read_tp'` (item 4 in the table of 5-1) |
| Where `thread_local` lives | `arm-none-eabi-readelf -S build/blink_pico.elf` | `.tdata` is 0 bytes, `.tbss` is 0x44 bytes (fits in the 8 + 0x44 bytes of the array `tls_area`) |
| `.uf2` of the other procedure | `ls -l build/blink_pico.uf2` | 600 576 bytes (92 160 bytes with the procedure of 5-1) |

With the other procedure (a copy of `verilated.cpp` of Verilator 5.048 in `sfa-dev` with only one line removed), the `.uf2` of the same `blink` was 600 576 bytes (599 040 bytes with Verilator 5.042).
Most of the difference is the C++ standard library (string formatting, locales and so on) that the runtime pulls in through `<iostream>` and `<sstream>`.
Both fit in the flash of the Pico 2 (4 MB). Trimming the runtime is covered in 5-13.

## Verification by simulation (including items out of scope)

With the same Docker images as 5-1 (`sfa-dev:local` with Verilator 5.048, `wb-pico-sdk` with Pico SDK 2.2.0 and `arm-none-eabi-gcc` 13.2.1),
the build was redone from the working folder of 5-1.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| Without `pico_tls.cpp` | at link time, `undefined reference to '__aeabi_read_tp'` | the same error | Agrees |
| Where `thread_local` lives | `.tdata` 0 bytes, `.tbss` 0x44 bytes | `.tdata` 0, `.tbss` 0x44 | Agrees |
| `.uf2` of the other procedure | 599 040 bytes (with Verilator 5.042) | 600 576 bytes, text 303 896, bss 6 460 (with Verilator 5.048) | Close (version difference) |

The other procedure applied only the `sed` that removes one line to `verilated.cpp` of `sfa-dev`, and was built with `pico_compat.h` and `stub_mutex.h` of Soft-FPGA-TD4.
Changing Verilator from 5.042 to 5.048 made it 0.3 % larger.

What could not be checked:

- Writing to the Pico 2 and running it (hardware)
- Whether, with the other procedure, check 3 in the table of 5-1 stops on the Pico 2

## Sources

Original work. The procedure of 5-1 follows `firmware/src/` of [tommie-jp/Soft-FPGA-Reversi](https://github.com/tommie-jp/Soft-FPGA-Reversi) (commit `5be3b16`).
`stub_mutex.h` of the other procedure is from [tommie-jp/Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4).
The linker script `memmap_default.ld` is from version 2.2.0 of [raspberrypi/pico-sdk](https://github.com/raspberrypi/pico-sdk).
