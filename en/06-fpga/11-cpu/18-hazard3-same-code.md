---
book: fpga
chapter: 11
id: 11-18
title: Running the same machine code on the RISC-V inside the Pico 2 (Hazard3)
tier: 300
source: 自作 (走らせる機械語は 11-16 の blink。RP2350 の RISC-V のコアは Luke Wren の Hazard3)
board: BB
device: PICO
ja: a9bd24b59a09ad8117ffeee5b305451481ec368f
---

# 11-18 Running the same machine code on the RISC-V inside the Pico 2 (Hazard3)

> [!WARNING]
> **This exercise has not been built on hardware.** The Pico 2 program was built as far as a `.uf2` for both RISC-V and ARM, and on the RISC-V side of an RP2350 emulator (picoemu)
> the execution of the machine code was checked with an instruction trace. It has not been flashed and run. The output pin period and "instructions per second" are **not measured** (the blanks in the table are to be filled in by measuring). The time scale of the figure is a placeholder.

In 11-16 the Pico 2 CPU **computed the circuit** of a RISC-V CPU (PicoRV32) to run RISC-V machine code.
But the Pico 2 chip (RP2350) already contains RISC-V CPUs. It has 2 Arm Cortex-M33 cores and 2 RISC-V **Hazard3** cores, and which to use is chosen at build time.
Hazard3 executes an instruction set that includes RV32I (RV32IMAC and extensions), so the `blink` machine code of 11-16 **runs as it is**.

In this exercise the 6 words (24 bytes) of `blink` are placed as an array inside a Pico SDK program and Hazard3 executes them. The output pin period is read by the same method as 11-16 and 11-17,
and the three are put side by side: a RISC-V on the Soft-FPGA, a RISC-V on a real FPGA, and a RISC-V in silicon.

The circuit uses the same breadboard as 5-5. See [Fig. 1 and Fig. 2 of 5-5](../05-soft-fpga-pico/05-clock-measure.md)
(this exercise only adds a program to the board of an earlier exercise, so the schematic and wiring diagram are not repeated). Only GP17 (DIO1 of the AD3) and the GP4 LED are used.

## Decisions

| Item | Decision | Reason |
| --- | --- | --- |
| Machine code to run | the 6 words of `blink` from 11-16. Not a single bit is changed | `blink` gets the address as an argument, and jump targets are differences from PC. It works wherever it is placed and with any CPU's output pin (11-16) |
| Where it is placed | an initialised array (RAM). Cast to a function pointer and called | words placed in RAM are executed as instructions. No wait for reading from flash |
| Output pin address (a0) | SIO's `gpio_togl` (`&sio_hw->gpio_togl`) | a register where "the pins of the bits written as 1 toggle". The same rule as 0xFFFF_FFF4 of the frame of 11-13, so the same `sw` toggles it |
| Bits to toggle (a1) | GP17 and GP4 (`(1 << 17) \| (1 << 4)`) | out to the AD3 and the LED at once. It is an argument, so the machine code does not change |
| Count (a2) | 1000 | same as 11-16 and 11-17. One toggle is 3004 instructions |
| Build | `PICO_PLATFORM=rp2350-riscv` | this runs Hazard3. The default (Arm) build does not call the machine code and runs a loop of the same form in C |
| Power | the Pico 2 makes 3.3 V from the 5 V of the USB. The GPIO is 3.3 V (0-3) | same as 5-5 |

## Pico 2 program

`hazard118.c`:

```c
// 11-18 run the blink machine code of 11-16 as it is on the RISC-V inside the Pico 2 (Hazard3)
// calls the machine code only when built for RISC-V (PICO_PLATFORM=rp2350-riscv). Built for ARM, it runs a loop of the same form in C
#include "pico/stdlib.h"

#define PIN_AUX 17                      // to DIO1 of the AD3 (AUX of the 5-5 board)
#define PIN_LED 4                       // LED (GP4 of the 5-5 board)
#define MASK    ((1u << PIN_AUX) | (1u << PIN_LED))
#define N       1000u                   // number of inner loop passes. Same as 11-16

#ifdef __riscv
#include "hardware/structs/sio.h"
// the 6 words of the blink machine code of 11-16 (RV32I). Without const it is placed in RAM
static uint32_t blink_code[6] = {
    0x00060793,     // addi a5,a2,0
    0x00079663,     // bne  a5,zero,+12
    0x00b52023,     // sw   a1,0(a0)
    0xff5ff06f,     // jal  zero,-12
    0xfff78793,     // addi a5,a5,-1
    0xff1ff06f,     // jal  zero,-16
};
typedef void (*blink_fn)(volatile uint32_t *reg, uint32_t mask, uint32_t n);
#endif

int main(void) {
    gpio_init_mask(MASK);
    gpio_set_dir_out_masked(MASK);
#ifdef __riscv
    // a0 = address of the register where "the bits written as 1 toggle", a1 = bits to toggle, a2 = n. Never returns
    ((blink_fn)(uintptr_t)blink_code)(&sio_hw->gpio_togl, MASK, N);
#else
    bool on = false;
    while (true) {
        for (uint32_t i = N; i != 0; i--) {
            tight_loop_contents();
            __asm__ volatile ("");     // keep the empty loop from being removed
        }
        on = !on;
        gpio_put_masked(MASK, on ? MASK : 0u);
    }
#endif
}
```

- The 6 words of `blink_code` are the same words as addresses 0x14-0x28 of the disassembly in 11-16. The checking procedure compares them with `sim/16-blink.hex` from the 6th word on
- When a function is called, the arguments go into a0, a1 and a2 (the RISC-V calling convention). That is the form `blink` expects, so calling the array's address as a function is all it takes
- `blink` never returns. The Pico SDK initialisation (setting the clock to 150 MHz and so on) is done before `main`
- If an Arm-built `.uf2` called the RISC-V machine code, the Cortex-M33 would stop on an unknown instruction. It is split with `#ifdef __riscv`
- There is no MicroPython version. Executing an array of machine code cannot be checked with the PC stubs

`CMakeLists.txt`:

```cmake
cmake_minimum_required(VERSION 3.13)
set(PICO_BOARD pico2 CACHE STRING "Board type")
include(pico_sdk_import.cmake)
project(hazard118 C CXX ASM)
set(CMAKE_C_STANDARD 11)
pico_sdk_init()

add_executable(hazard118 hazard118.c)
target_compile_options(hazard118 PRIVATE -Wall -Wextra)
target_link_libraries(hazard118 pico_stdlib)
pico_add_extra_outputs(hazard118)
```

Building for RISC-V needs a GCC for RISC-V. Make the xPack GCC of 11-13 (`riscv-none-elf-gcc`) visible to the `wb-pico-sdk` container and tell it the name prefix.

```bash
# bash on WSL2
docker run --rm --user "$(id -u):$(id -g)" -v "$PWD":/work -v <where you unpacked GCC>:/gcc:ro -w /work wb-pico-sdk \
  bash -c 'cp /opt/pico-sdk/external/pico_sdk_import.cmake . && \
  cmake -S . -B build-riscv -DPICO_BOARD=pico2 -DPICO_PLATFORM=rp2350-riscv \
        -DPICO_TOOLCHAIN_PATH=/gcc -DPICO_GCC_TRIPLE=riscv-none-elf && cmake --build build-riscv -j8'
```

- Without `-DPICO_PLATFORM=rp2350-riscv` it is an Arm build (made separately in `build-arm`)
- The GCC names the Pico SDK looks for are `riscv32-unknown-elf` and `riscv32-corev-elf`. The xPack one is `riscv-none-elf`, so tell it with `PICO_GCC_TRIPLE`
- The Pico SDK compiles with `-march=rv32imac_zicsr_zifencei_zba_zbb_zbs_zbkb`. `main` contains compressed (16-bit) instructions, but the 6 words of the array stay as 32-bit RV32I instructions

`build-riscv/hazard118.uf2` (13 312 bytes, text 6 240 bytes) and `build-arm/hazard118.uf2` (12 800 bytes, text 9 992 bytes) were produced. **It has not been run on hardware.**
Flashing is the same as 0-2 (connect USB while holding BOOTSEL and copy to the drive that appears). The RISC-V `.uf2` is flashed the same way.

Disassembled, `main` prepares 3 arguments and jumps to the array in RAM.

```text
1000010a:  d00007b7  lui   a5,0xd0000
10000110:  02878513  addi  a0,a5,40      # d0000028 = gpio_togl
10000116:  3e800613  li    a2,1000
1000011a:  10000097  auipc ra,0x10000
1000011e:  01a080e7  jalr  26(ra)        # 20000134 <blink_code>
```

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | enable DIO1 (GP17). The DIO are 3.3 V, matching the Pico 2 GPIO (0-4) |
| Time base | start at 20 µs/div and adjust so that 2 to 5 periods fit. Sampling 10 MHz |
| Trigger | rising edge of DIO1 |
| Cursors | on the next 2 rising edges. ΔX (delta X) is one period = 6008 instructions |

## Expected Logic screen

**The time scale is a placeholder** (drawn with one toggle put at 30 µs; not measured).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/logic/18-hazard3-same-code.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 GP17 period is 6008 instructions (assumed)
device: ad3
time: 20us/div
start: -20us
sample: 10MHz
signals:
  GP17: dio1 edges -20us=0 0us=1 30us=0 60us=1 90us=0 120us=1 150us=0
cursors: [0us, 60us]
trigger: GP17 rising at 0s
```

</details>

- **Instructions per second = 6008 ÷ ΔX (s)**. The same reading as Fig. 1 of 11-16 and Fig. 1 of 11-17; only the time base differs
- With the placeholder value of the figure (ΔX = 60 µs) it would be 100 million instructions/s. This is a calculation on the placeholder scale, not a measured value
- The LED (GP4) has the same waveform and is too fast to see blink. It should look lit at half brightness (expected)

## Values to check

Instruction counts were counted in simulation and in picoemu. The times of Hazard3 and the Soft-FPGA are **not measured** (fill in the blanks by measuring). The FPGA column is calculated from 27 MHz.

| Item | PicoRV32 on the Soft-FPGA (11-16) | PicoRV32 on the FPGA (11-17) | Hazard3 in the Pico 2 (this exercise) |
| --- | --- | --- | --- |
| Machine code | the 6 words of `blink` | same | same |
| Instructions per toggle | 3004 | 3004 | 3004 (picoemu instruction trace) |
| Clocks per toggle | 15 019 clocks | 15 019 clocks | (fill in by measuring). Number of 150 MHz cycles |
| Output pin period | (fill in by measuring). Estimate 0.23-0.46 s | 1.1125 ms (calculated) | (fill in by measuring). Estimate 40-80 µs |
| Instructions per second | (fill in by measuring). Estimate 13 000 to 26 000 | 5.4 million (calculated) | (fill in by measuring). Estimate 75 to 150 million |
| What makes the CPU | the Cortex-M33 computes the circuit | 2 111 LUTs and 819 flip-flops (Tang Nano 20K) | dedicated circuits inside the chip |

The Hazard3 estimate **assumes** 1-2 cycles per instruction at 150 MHz (not checked). 3004 instructions are 3004-6008 cycles = 20-40 µs, and the period is twice that.
If the estimate is right, the same 24 bytes of machine code run thousands of times faster than on the Soft-FPGA and 14 to 28 times faster than on the FPGA.
The PicoRV32 on the FPGA is slower than Hazard3 because its clock is as low as 27 MHz and because its design uses 4 to 7 clocks per instruction (11-13).

On the same Pico 2, 11-16 ran RISC-V by "computing" it and this exercise ran RISC-V "as it is". The size of the difference is the price of imitating a circuit by computation.

## Verification with the program

`hazard118.c` of the text was built for both RISC-V and Arm and checked. **It has not been run on hardware.**

| Checked | Result | Tool |
| --- | --- | --- |
| Whether the 6 words of the array are the same as `blink` of 11-16 | match words 6-11 of `sim/16-blink.hex` | `sim/18-hazard3-run.sh` |
| RISC-V build | `.uf2` 13 312 bytes. `main` prepares the address of `gpio_togl` (0xD000_0028) and 1000 and jumps to 0x2000_0134 in RAM | `wb-pico-sdk` (Pico SDK 2.2.0) + xPack GCC 15.2.0, `objdump` |
| Execution on Hazard3 | enters `blink` in RAM at instruction 1830, and the following 56 085 instructions are all within the 6 words. `sw` (toggle) runs 18 times, all at intervals of 3004 instructions | picoemu `-arch rv32 -debug` instruction trace (`sim/18-hazard3-picoemu.py`) |
| Arm build (the side that does not call the machine code) | `.uf2` 12 800 bytes. GP17 and GP4 toggle at the same time | picoemu (Cortex-M33), `tests/pico/host/cases/11-18-hazard3-same-code.c` (layer A; toggles every 1000 loop passes) |

Output of `sim/18-hazard3-run.sh` (line 1) and `sim/18-hazard3-picoemu.py` (from line 2):

```text
PASS the 6 words of blink_code are the same as words 6-11 of 16-blink.hex
PASS from instruction 1830 it executes blink at address 0x20000134 in RAM
PASS the following 56085 instructions are all within the 6 words of blink, and the machine code is the same as that of 11-16
PASS sw (toggle) 18 times. Interval [3004] instructions (expected 3004)
ALL PASS
```

picoemu is the same version as 5-2 (Docker `wb-picoemu`). On the RISC-V side, writes to `gpio_togl` did not appear in the GPIO trace (`-gpio-trace`).
So **the pin changes were not checked**. What was checked is that the Hazard3 model executes the 6 words as instructions and reaches `sw` every 3004 instructions.

Not checked: execution on a real Hazard3, the GP17 waveform and period, whether an array in RAM can be executed (the protection settings of the real chip), the number of cycles per instruction

## Sources

- Original work. The machine code is from 11-16. The RISC-V build settings (`PICO_PLATFORM=rp2350-riscv`, `PICO_GCC_TRIPLE`, `-march`) were read from
  `cmake/preload/toolchains/pico_riscv_gcc.cmake` of Pico SDK 2.2.0. [Pico SDK](https://github.com/raspberrypi/pico-sdk)
- That the RP2350 contains 2 Cortex-M33 and 2 Hazard3 cores, and SIO's `GPIO_OUT_XOR` (`gpio_togl` in the SDK):
  [RP2350 datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf)
- Hazard3: [Wren6991/Hazard3](https://github.com/Wren6991/Hazard3) (Luke Wren, Apache-2.0)
- The emulator is [picoemu](https://github.com/danish9661/pico-emulator) (danish9661, MIT). The compiler is [xPack GNU RISC-V Embedded GCC](https://github.com/xpack-dev-tools/riscv-none-elf-gcc-xpack)
