---
book: fpga
chapter: 11
id: 11-21
title: Why put a CPU on an FPGA — is it just a slow microcontroller, the standard cores, and uses without a CPU
tier: 300
source: 自作 (速さと規模の数は 8-2・11-17・11-18・15-8 の値。コアの特徴は各リポジトリの README、2026-12-12 に読んだ)
board: —
ja: 186b772b054151bae37b94221fc6a9001f9c307f
---

# 11-21 Why put a CPU on an FPGA — is it just a slow microcontroller, the standard cores, and uses without a CPU

This exercise has no wiring diagram, Analog Discovery 3 figure or oscilloscope figure. Nothing is built (it is a reading piece that lines up and compares the numbers of the earlier exercises).

In 11-13 to 11-17 we put PicoRV32 on an FPGA. The question that comes up here is "if you put a CPU on an FPGA, don't you just get a slow microcontroller?"
The answer first.

- **Compared as a microcontroller, yes, it is slow and expensive.** If you only light LEDs or read sensors, use a Pico 2
- It makes sense in 2 ways: **you can write the peripherals yourself**, and **you can look inside the CPU itself and change it**
- An FPGA is strongest when it **processes with circuits alone, without a CPU**. A CPU is added to take on the sequential processing that is tedious to write as circuits

## Compared with a microcontroller

A Tang Nano 20K with PicoRV32 and a Pico 2, side by side with the numbers in this book.

| | Tang Nano 20K + PicoRV32 | Pico 2 | Source of the numbers |
| --- | --- | --- | --- |
| Price | 6,280 yen | 990 yen | 8-2 (prices of 2026-10-05) |
| Clock | the board's 27 MHz. The place and route estimate gives a maximum of 106-125 MHz | 150 MHz | 15-8, 11-18 |
| Clocks per instruction | 4-7 (5.0 on average for blink) | assumed 1-2 (not checked) | 11-16, 11-18 |
| Instructions per second | 5.4 million (calculated at 27 MHz) | 75 to 150 million (estimate, not measured) | 11-17, 11-18 |
| Peripherals | only what you write (11-17 has UART transmit and one output pin) | UART, SPI, I2C, ADC, PWM, PIO and USB built in | — |
| Number of CPUs | as many as fit. PicoRV32 is 10 % of the LUTs | 2 Cortex-M33 and 2 Hazard3 (2 usable at once) | 15-8 |

- 6.3 times the price, and 1/14 to 1/28 of the speed (estimate)
- Even with the clock raised to 106 MHz by a PLL, 106 MHz ÷ 5.0 = about 21 million instructions/s, still 1/3.5 to 1/7 of the Pico 2 estimate
  (106 MHz is nextpnr's estimate; it has not been run and checked at that speed)
- There are 2 reasons it is slow: FPGA routing passes through LUTs and switches, so it is slower than a dedicated IC, and PicoRV32 is designed to split one instruction into many clocks (11-13)

If the only goal is to run the same machine code fast, there is no reason to put a CPU on an FPGA.

## Where it makes sense 1 — you can write the peripherals yourself

A microcontroller's peripherals come only in the number and form fixed when the IC was made. On an FPGA you can place any circuit you like, as many as you like, next to the CPU.

| What you can do | Example | Why it is hard on a microcontroller |
| --- | --- | --- |
| Output whose timing is fixed to the clock | HDMI (8-19, 15-4; a 25.2 MHz pixel clock and 126 MHz, 5 times that) | one pixel is about 40 ns. Instruction by instruction, a program cannot keep up |
| Peripherals in numbers and forms the microcontroller lacks | 10 UARTs, 50 PWMs, a bus with its own sequence | the number of peripherals is fixed by the IC |
| Operation not affected by how busy the CPU is | WS2812 (15-1), I2S sound (15-10) | all circuits run at once. Interrupts never make the waveform jitter |
| Moving only the heavy computation into circuits | make reversi's legal moves and flips (12-1) a circuit, and leave the procedure to the UART and the CPU (12-2) | a parallel computation that looks at 64 squares in one clock becomes one square at a time on a CPU |

The table of 15-8 gives a feel for size. Of the 20,736 LUTs of the 20K, PicoRV32 and the frame take 2,111 (10.2 %) and the HDMI circuit 335 (1.6 %).
**Even with a CPU on it, 90 % of the device remains for peripherals.**

The standard division of work has this form.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/plantuml/21-why-cpu-on-fpga.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The CPU does the slow procedure, circuits do the fast work. The CPU only reads and writes registers

rectangle "FPGA" {
  rectangle "CPU\n(PicoRV32 etc.)\nsettings, menus, comms" as CPU #FFF8E1
  rectangle "Bus\nsplit by address" as BUS #E6F4EA
  rectangle "Memory\nprogram and data" as MEM #E6F4EA
  rectangle "UART\n115 200 bps" as UART #E8F0FE
  rectangle "Video circuit\nper pixel (25.2 MHz)" as VID #E8F0FE
  rectangle "Compute circuit\nparallel in 1 clock" as ACC #E8F0FE
}
rectangle "PC terminal" as PC
rectangle "Monitor" as MON

CPU --> BUS
BUS --> MEM
BUS --> UART
BUS --> VID : setting registers
BUS --> ACC : input and result registers
UART --> PC
VID --> MON : HDMI
@enduml
```

</details>

- The frame of 11-13 (`rv_frame`) corresponds to the "Bus", "Memory" and "UART" of this figure. Add one address and your own circuit can be read and written from the CPU
- The CPU can be slow. The circuits keep the timing of pixels and waveforms, and the CPU only rewrites settings a few to a few thousand times per second

## Where it makes sense 2 — the CPU itself becomes the subject

The CPU of an off-the-shelf microcontroller cannot be looked inside or changed. A CPU on an FPGA is Verilog, so it can be read, modified and watched in waveforms.

| What you do | Exercises in this book |
| --- | --- |
| Add or remove instructions | 11-5 (adding instructions to TD4), 11-14 and 11-15 (building 4- and 8-instruction RV32I yourself) |
| Watch bus signals clock by clock | 11-2 (TD4), 14-4 (the bus cycles of one PDP-11 instruction) |
| Recreate an old machine circuit and all | 11-7 to 11-9 (the 6502 Apple-I, CP/M on the 8080), 11-12 (the 6502 on an FPGA), Chapter 14 (UNIX V6 on the PDP-11) |
| Watch an OS run from inside the CPU | Chapter 13 (Linux on RISC-V; system calls, interrupts, registers) |

In this use, speed is not the goal. The Linux of Chapter 13 takes 330 million clocks to reach the shell, but what we want to see is "what happened at which clock".

## Standard cores

Today's standard is **RISC-V**. The instruction set specification is public and needs no licence fee, the base RV32I is small at about 40 instructions (11-14 started with 4 and 11-15 with 8),
and GCC can be used as it is (11-13).

The numbers are those in each repository's README, and **the FPGA families differ** (AMD 7 series has LUT6, Gowin has LUT4). They are not numbers on a Tang Nano, so read them as an order of magnitude.

| Core | Language | Description and numbers in the README | Suited to |
| --- | --- | --- | --- |
| PicoRV32 | Verilog | RV32I to RV32IMC selectable. 750-2000 LUTs on 7 series, 4 clocks per instruction on average, 0.516 DMIPS/MHz. ISC license. The repository became archived (read-only) on 2026-09-08 | the first one. Small control tasks. Plugs in as a single file |
| FemtoRV | Verilog | a readable minimal design written directly from the RISC-V specification. The smallest version (quark, RV32I) is 400 lines with comments. BSD-3-Clause | learning how a CPU is built. Paired with a tutorial (learn-fpga) |
| VexRiscv | SpinalHDL | a pipeline of 2 to 5 or more stages. Almost everything is selectable as plugins. On Artix-7, a small configuration gives 0.52 DMIPS/MHz with 504 LUTs, a large one (RV32IM) 1.21 DMIPS/MHz with 1840 LUTs. Runs Linux. MIT | SoCs that need speed, Linux. The standard CPU of LiteX |
| NEORV32 | VHDL | a microcontroller-class CPU with a microcontroller-like SoC (UART, SPI, I2C, GPIO, PWM, timers and so on) as a set. BSD-3-Clause | using it as is in place of a microcontroller |
| SERV | Verilog | computes one bit at a time (bit-serial). "The world's smallest RISC-V CPU". 125 LUTs on Artix-7, 198 on iCE40. ISC | making it as small as possible. Placing dozens on one FPGA |

- **DMIPS/MHz** is the amount of work per 1 MHz of clock (the value on a test program called Dhrystone). Between PicoRV32's 0.516 and the large VexRiscv configuration's 1.21 there is a 2.3-fold difference at the same clock
- Small size and speed trade off. SERV uses a fraction of PicoRV32's LUTs and spends 32 clocks on a 32-bit addition
- Besides RISC-V there are cores distributed by FPGA vendors (AMD's MicroBlaze, Altera's Nios V and so on) and recreations of old CPUs (in this book, the 6502 of 11-7, the 8080 of 11-9 and the PDP-11 of Chapter 14).
  Vendor cores come integrated with tools and peripherals, but can only be used on that company's FPGAs. Gowin's cores **could not be checked in this exercise**

## If you put one on a Tang Nano 20K

The 20K has 20,736 LUT4s and 64 Mbit (8 MB) of SDRAM inside the package (15-3). Every core in the table fits in size.

| Goal | Recommended core | Grounds | Checked in this book? |
| --- | --- | --- | --- |
| Get one running first | PicoRV32 | plugs straight into the frame of 11-13. 2,111 LUTs on the 20K, and 27 MHz is fast enough | as far as synthesis and place and route (11-17, 15-8). Not programmed and run |
| Build a CPU yourself | start from the home-made RV32I of 11-14 and 11-15. Later, the FemtoRV tutorial | the tutorial's list of supported boards includes the Tang Nano 9K (the 20K is not listed) | the home-made CPU as far as simulation. FemtoRV not tried |
| Go as far as Linux | LiteX + VexRiscv | LiteX's board definitions include `sipeed_tang_nano_20k`, which uses the built-in SDRAM (default clock 48 MHz). It is also in the "tested and supported boards" list of linux-on-litex-vexriscv | **not tried** |
| Old game consoles | NESTang (a Famicom recreation) | the Tang Nano 20K is a supported board. Loading from the card and the menu are handled by a RISC-V soft core (a real example of the division of work in "Where it makes sense 1") | **not tried** |

- The Linux of Chapter 13 is an exercise that runs a different core (mmRISC-2, RV64GC) on a PC and in a browser; it was not put on the 20K. Whether a 64-bit core with an MMU fits in the 20K was not checked
- The "not tried" rows only read what the repositories state. Support changes as versions advance, so check the supported-board list before starting

## Uses without a CPU

The FPGA-like way to use it is with circuits alone working, no CPU. Each of these needs "timing to the clock" or "lots of parallelism".

| Field | Typical | Exercises in this book |
| --- | --- | --- |
| Video | HDMI and VGA signals, compositing the screen, games made of circuits alone | 8-19, 15-4, 15-5, 12-3 (Pong) |
| Signal processing | FIR filters, DDS, ΔΣ DACs, CORDIC | 10-7 to 10-11, 12-5 |
| Measurement | logic analyzers, frequency counters, time-difference measurement | 8-16, 12-6 |
| Fast or unusual communication | protocol conversion, simultaneous multi-channel capture, 10BASE-T transmit | Chapter 7, Chapter 16 |
| Timing-critical driving | WS2812, LED matrices, motor PWM and encoder counting | 15-1, 7-12 |
| Glue logic | replacing dozens of 74-series ICs, clocks | 11-4, 12-4 |

- Pong in 1972 was a circuit with no CPU (12-7). A game made of FPGA circuits alone can be written the same way
- What is tedious to write as circuits is processing with long procedures and many branches (string parsing, menus, file systems). From there on, leave it to a CPU

## Values to check

| What to look at | Value | Source |
| --- | --- | --- |
| Price ratio | the Tang Nano 20K is 6.3 times the Pico 2 | 8-2 |
| Speed ratio | PicoRV32 at 27 MHz does 5.4 million instructions/s, 1/14 to 1/28 of the Pico 2 estimate | 11-17, 11-18 (the Pico 2 side is not measured) |
| Size of the CPU | PicoRV32 and the frame take 10.2 % of the 20K's LUTs | 15-8 |
| Size of a peripheral | the HDMI circuit takes 1.6 % of the 20K's LUTs | 15-8 |
| Range of core efficiency | 0.516 DMIPS/MHz (PicoRV32) to 1.21 DMIPS/MHz (large VexRiscv configuration) | each README |

## Verification by simulation (out of scope)

This exercise has no Verilog. The speed and size numbers are copied from values checked in earlier exercises (the source column), and the core features are what the READMEs state.
The Pico 2 instruction count is still the estimate of 11-18; measuring it will change the ratios in the table.

## Sources

Original work. The core features and numbers were read on these pages (2026-12-12).

- [PicoRV32](https://github.com/YosysHQ/picorv32) (YosysHQ. Instruction set, LUTs, average clocks, DMIPS/MHz, license, archive date)
- [learn-fpga](https://github.com/BrunoLevy/learn-fpga) (Bruno Levy. Description and line count of FemtoRV) and its tutorial
  [From Blinker to RISC-V](https://github.com/BrunoLevy/learn-fpga/tree/master/FemtoRV/TUTORIALS/FROM_BLINKER_TO_RISCV) (list of supported boards)
- [VexRiscv](https://github.com/SpinalHDL/VexRiscv) (SpinalHDL. Pipeline stages, DMIPS/MHz and LUTs per configuration, Linux)
- [NEORV32](https://github.com/stnolting/neorv32) (Stephan Nolting. List of SoC peripherals)
- [SERV](https://github.com/olofk/serv) (Olof Kindgren. Bit-serial, LUT counts)
- [LiteX board definition sipeed_tang_nano_20k.py](https://github.com/litex-hub/litex-boards/blob/master/litex_boards/targets/sipeed_tang_nano_20k.py) (SDRAM and default clock) and
  [linux-on-litex-vexriscv](https://github.com/litex-hub/linux-on-litex-vexriscv) (list of supported boards)
- [NESTang](https://github.com/nand2mario/nestang) (nand2mario. Supported boards, and the use of a RISC-V soft core for the menu)
- LUTs and SDRAM of the 20K: Sipeed's [Tang Nano 20K wiki](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
