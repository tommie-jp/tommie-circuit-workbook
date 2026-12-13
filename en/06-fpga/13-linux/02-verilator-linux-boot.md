---
book: fpga
chapter: 13
id: 13-2
title: Boot Linux on Verilator — 330 Million Clocks, About 14 Minutes, to the Shell
tier: 300
source: 自作 (道具は tommie-jp/soft-fpga-riscv-linux、Apache-2.0。CPU の RTL・SD カードと主記憶のモデル・カーネルの像・OpenSBI の像は Munetomo Maruyama の mmRISC-2、Apache-2.0。中の Linux カーネルは GPL-2.0、OpenSBI は BSD-2-Clause。BusyBox は Debian の busybox-static、GPL-2.0。どれもこの題には写さない)
board: —
device: SIM
ja: 20d7d218feea6bfe52e01306b113e0a9b12a72d6
---

# 13-2 Boot Linux on Verilator — 330 Million Clocks, About 14 Minutes, to the Shell

This exercise has no wiring diagram, no Analog Discovery 3 and no oscilloscope figure. It runs inside the PC and nothing is built, so there is nothing to draw.

> [!NOTE]
> The numbers in this exercise were taken by running soft-fpga-riscv-linux fd1efd5 on a PC (Intel Core Ultra 9 285K, WSL2, Verilator 5.042) (2026-11-11).
> It has not been run on a real FPGA board.

The page of 13-1 started from a point where the boot was already done. In this exercise you do that boot on the PC from the beginning.
Verilator turns the mmRISC-2 RTL into C++, and the model is computed one clock at a time from the state right after power-on until the BusyBox shell prompt appears.

CP/M in 11-9 took 310 000 T-states until `A>` appeared. Linux takes about 330 million clocks to reach the shell.
With a model that runs about 390 000 clocks a second, that is about 14 minutes. This number is why the page of 13-1 took the form "do not show the boot; start from a saved state".

In this exercise you

1. learn what is in the model (CPU, main memory, peripherals) and the boot order (ROM → OpenSBI → kernel → init → shell)
2. gather the tools and boot with `make linux-sd`
3. work out the model speed from the real time and the clock count
4. learn where the model stops (it watches for the prompt and stops)

How to read the boot log is split out into 13-3.

## What is in the model

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/13-linux/plantuml/02-verilator-linux-boot.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Contents of the model (tb_mmrisc2) and what is given from outside

rectangle "main.cpp\n(toggles clk,\nreset, standard I/O)" as MAIN #FFF8E1
rectangle "load.cpp\n(writes main memory before boot)" as LOAD #FFF8E1

rectangle "tb_mmrisc2 (the part Verilator turns into C++)" {
  rectangle "CPU_TOP\n(mmRISC-2 core, MMU,\nL1 / L2 caches, CLINT, PLIC)" as CPU #E6F4EA
  rectangle "Main memory 256 MB\n0x8000_0000-\n(AXI4 model)" as MEM #E6F4EA
  rectangle "LiteX peripheral models\nROM 0x1000_0000\nUART 0x1200_4800, timer0" as PER #E6F4EA
  rectangle "SD card model\n(reads an 18 MiB image into an array)" as SD #E6F4EA
}

rectangle "fw_jump.bin (OpenSBI, 279 KB)\n→ 0x8000_0000" as FW
rectangle "Image (kernel, 15.5 MB)\n→ 0x8020_0000" as IMG
rectangle "sdcard.img\n(BusyBox tree on ext4)" as CARD

MAIN --> CPU : clk, rst_n
CPU --> MEM : AXI4
CPU --> PER : AXI4-Lite
PER --> SD : SD CSRs
PER --> MAIN : UART characters
LOAD --> MEM
FW --> LOAD
IMG --> LOAD
CARD --> SD
@enduml
```

</details>

- **Verilator turns more than the CPU into C++**. Main memory, the UART and the SD card are models written in Verilog too, and are computed one clock at a time together with the CPU.
  Seen from the CPU, the same registers appear at the same addresses as in the SoC of the real board (built with [LiteX](https://github.com/enjoy-digital/litex)). So the same kernel image as on the real board runs as it is (an example of building your own SoC with LiteX and running it in simulation is the [side note of 8-27 (in Japanese)](../../../06-fpga/08-fpga-board/27-litex/README.md))
- The CPU RTL is 22 100 lines (the SystemVerilog in `RTL/` of mmRISC-2). The C++ that Verilator outputs is 16 files, about 135 000 lines.
  The counter in 4-2 was a one-line addition. The difference in size becomes the difference in the weight of one clock (3-16, 5-6)
- Main memory is 256 MB. It is an array of 64-bit words and takes most of the memory of the model process
- Three things are given from outside: the OpenSBI image (`fw_jump.bin`), the kernel image (`Image`) and the SD card image (`sdcard.img`).
  The first two are the ones in the mmRISC-2 repository. On the real board, the BIOS in ROM reads these two from the SD card into main memory.
  The model skips that step, and `load.cpp` writes them straight into main memory before boot (it starts from the same state as after the BIOS has finished reading)
- The device tree that tells the kernel how the machine is built is embedded in the OpenSBI image (the way mmRISC-2 is made)

## Boot order

| Stage | What runs | Privilege | What it does |
| --- | --- | --- | --- |
| 1 | ROM stub (5 instructions) | M | sets `a0` (hart number) and `a1` to 0 and jumps to 0x8000_0000 |
| 2 | OpenSBI | M | initializes the machine. Prints its banner, hands some interrupts and exceptions to S mode (delegation), and jumps to 0x8020_0000 in S mode |
| 3 | Linux kernel | S | initializes memory management, interrupts and drivers. Finds the SD card and mounts the ext4 in the second partition as root |
| 4 | `/sbin/init` (BusyBox) | U | mounts `/proc` and others as `/etc/inittab` says, and starts the shell (`ash`) |
| 5 | `ash` | U | prints the prompt `#` and waits for characters |

- RISC-V has three privilege levels. M (machine) is the strongest, and OpenSBI stays there. The kernel runs in S (supervisor) and programs in U (user).
  When the kernel restarts the machine and the like, it calls OpenSBI with the `ecall` instruction ([boot rules of Linux on RISC-V](https://docs.kernel.org/arch/riscv/boot.html))
- Side by side with CP/M in 11-9, the ROM stub and OpenSBI correspond to the BIOS, the kernel to the BDOS, and `ash` to the CCP.
  The difference is that the boundaries between the layers are protected by privilege and the MMU. A CP/M program could overwrite the BDOS addresses, but a U-mode program cannot touch kernel memory
- The root file system is in the SD card image. The image is 18 MiB with two partitions, the second being ext4. Its content is mainly the BusyBox tree that `make rootfs` makes (one BusyBox binary and configuration files)

## Procedure

You need Verilator 5.042, python3, fakeroot, cpio, e2fsprogs (`mke2fs`), fdisk (`sfdisk`), dpkg (`dpkg-deb`) and curl.
No RISC-V cross compiler is needed (the kernel and OpenSBI use prebuilt images, and BusyBox is Debian's riscv64 `busybox-static`, fetched).

```bash
# bash on WSL2
git clone --recurse-submodules https://github.com/tommie-jp/soft-fpga-riscv-linux.git
cd soft-fpga-riscv-linux
make rootfs                 # build the BusyBox tree (fetches the Debian .deb and checks its sha256)
make linux-sd < /dev/null   # build the model, build the SD card image, run to the shell prompt
```

1. `--recurse-submodules` fetches mmRISC-2 (`cores/mmrisc2/upstream/`) along with it
2. `make rootfs` makes the tree in `build/rootfs/rv64-busybox/initramfs/`. The key parts are `bin/busybox`, the link to `init`, `etc/inittab` and `etc/profile`
3. On the first run `make linux-sd` builds the model with Verilator (`build/mmrisc2/obj/Vtop`). It then builds the SD card image with the mmRISC-2 Makefile and runs the model
4. With standard input set to `/dev/null`, it stops at the first prompt. Run from a terminal, you can type characters after the prompt (13-5)

To see up to the point where the kernel waits for root without an SD card, use `make linux < /dev/null`.

When it runs, the OpenSBI banner, the kernel log and `#` appear in that order, and the model summary comes last.

```text
OpenSBI v1.9
   ____                    _____ ____ _____
  ...
[    0.000000] Booting Linux on hartid 0
[    0.000000] Machine model: mmRISC-2 on Digilent Arty A7-100T
  ...
[    2.675088] EXT4-fs (mmcblk0p2): mounted filesystem ... r/w with ordered data mode. Quota mode: disabled.
[    2.727134] Run /sbin/init as init process
  ...
BusyBox v1.37.0 (Debian 1:1.37.0-6+b9) built-in shell (ash)
Enter 'help' for a list of built-in commands.

#
==========================================================
 LINUX RUN ENDED : the shell prompt
 334348446 cycles, 129116476 retired, 6156 traps, pc of the last retired ffffffff803ea3a4
==========================================================
 stop_code=1, cycle 334348446, 334348446 cycles in 857.7 s, 389826 cycles/s
```

## What the results show

### Time taken and speed

| How it was run | Where it stopped | Clocks | Real time | Speed |
| --- | --- | --- | --- | --- |
| `make linux-sd` | shell prompt | 334 348 446 | 857.7 s (14 min 18 s) | 389 826 clocks/s |
| `make linux` | waiting for root (`Waiting for root device`) | 152 411 650 | 399.5 s (6 min 40 s) | 381 492 clocks/s |

- About 330 million clocks to the shell. With the board clock of 50 MHz that would take only 6.7 seconds. The model runs at about 1/128 of that speed (50 000 000 ÷ 389 826)
- About 129 million instructions retired (finished). That works out to 2.6 clocks per instruction on average, but the CPU is not slow.
  In the second half of the boot the kernel spends a long time sleeping while it waits for SD card reads (13-3, 13-12)
- Compared with 310 000 clocks/s in the browser in 13-1, the native model on the PC is about 1.3 times faster (measured separately in 13-8)
- The model process is one thread and uses about 350 MB of memory (350 352 KB, measured for `make linux` with `/usr/bin/time -v`), because it keeps the 256 MB main memory and the SD card image as arrays
- No characters appear for the first 11 seconds or so. That is initialization before OpenSBI prints its banner (about 4 million clocks); it has not stopped

### Watching for the prompt and stopping

The model does not know by itself when the boot is over. When the last three characters out of the UART are a newline, `#` and a space, it takes that as "the prompt has appeared" and raises a stop signal (`stop_code`).
`main.cpp` looks at this signal every clock, and stops if there is no line to pass from standard input.

- The default prompt of Debian's BusyBox is `~ #`, which does not match these three characters. So `make rootfs` writes `PS1='# '` into `/etc/profile`.
  Without it, the model does not stop when the prompt appears and idles until the limit (this actually happened on 2026-10-29 with the original testbench of mmRISC-2)
- The limit is `+maxcycles`, and `make linux-sd` sets it to 400 million clocks. Even if it misses the prompt, it stops in about 17 minutes
- It also stops when `Kernel panic` appears on the UART, and when `Waiting for root device` appears without an SD card (`make linux` stops here)

### Why it is slow

Every clock, it recomputes all the combinational logic of the CPU core, caches, MMU and peripherals, and rewrites every register.
An emulator that imitates instructions one by one (QEMU and the like) computes only the result of each instruction, so it is orders of magnitude faster (not measured for comparison in this exercise).
In exchange, the RTL model holds the clock-by-clock behavior of every pipeline stage, cache miss, TLB miss and interrupt line.
From 13-9 on, you look inside it with the Logic Analyzer. For the same reason as counting the 8080 T-states in 4-14, this slowness pays something back.

## Values to check

soft-fpga-riscv-linux fd1efd5 (mmRISC-2 Rev.02-4-gc9587f7) was built with Verilator 5.042 and run on a PC (Intel Core Ultra 9 285K, WSL2) (2026-11-11).

| Where to look | Value | Kind |
| --- | --- | --- |
| To the shell prompt | 334 348 446 clocks, 857.7 s (14 min 18 s) | checked by running |
| Instructions retired in that time | 129 116 476 | checked by running |
| Traps (interrupts and exceptions) in that time | 6 156 | checked by running |
| Model speed | 389 826 clocks/s | checked by running |
| To waiting for root (`make linux`) | 152 411 650 clocks, 399.5 s (6 min 40 s) | checked by running |
| Memory of the model process | about 350 MB | checked by running (with `make linux`) |
| CPU RTL | 22 100 lines. The C++ from Verilator is about 135 000 lines | counted |
| To the shell on a 50 MHz board | 6.7 s | calculated value (not measured on a board) |
| Speed ratio to the board | about 1/128 | calculated value |

## Verification by simulation (including items out of scope)

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| `make linux-sd` stops at the prompt | `LINUX RUN ENDED : the shell prompt` | printed | Agrees |
| Clocks, retired, traps | 334 348 446, 129 116 476, 6 156 | as in the model summary line | Agrees |
| Point restored by the page of 13-1 | clock 334 328 446 | 334 348 446 − 20 000 = 334 328 446. After seeing the prompt, the model runs 20 000 more clocks to print the rest of the line and stops. The save is made at the clock the prompt is seen (13-6) | Agrees |
| `make linux` stops waiting for root | `Waiting for root device` | appeared on the line at kernel time 2.562408 s and stopped with `stop_code=3`. 93 076 694 instructions, 4 332 traps | Agrees |
| To the shell on the board | 6.7 s | 334 348 446 ÷ 50 MHz = 6.69 s | Agrees (calculated) |
| `make rootfs` and building the SD card image | as in the procedure | not rebuilt today (the tree and image made on 2026-10-30 were used) | Out of scope |
| Boot on a real board | — | needs a board | Out of scope |

## Sources

- Original work. The tools that run the model (`sim/main.cpp`, `cores/mmrisc2/`, `rootfs/rv64-busybox/make-rootfs.sh`) are in
  [tommie-jp/soft-fpga-riscv-linux](https://github.com/tommie-jp/soft-fpga-riscv-linux) (Apache-2.0). It is a personal project that uses mmRISC-2 and is not endorsed by the author of mmRISC-2
- CPU RTL, main memory and SD card models, the original testbench (`SIM/SIM_BIOS/tb_BIOS.sv`), kernel and OpenSBI images:
  [mmRISC-2](https://github.com/munetomo-maruyama/mmRISC-2) (Munetomo Maruyama, Apache-2.0). The path for booting Linux to the shell on Verilator (`make linux-sd`) is in mmRISC-2 from the start.
  The soft-fpga-riscv-linux model is a rework of it into a form that can be saved and restored (13-4)
- Linux kernel (GPL-2.0): source in the [mmRISC-2 Release](https://github.com/munetomo-maruyama/mmRISC-2/releases/tag/linux-src-4929f78c004e).
  The boot rules are [RISC-V Kernel Boot Requirements and Constraints](https://docs.kernel.org/arch/riscv/boot.html)
- [OpenSBI](https://github.com/riscv-software-src/opensbi) (BSD-2-Clause). BusyBox 1.37.0 (GPL-2.0) is `busybox-static` of Debian's [busybox](https://packages.debian.org/source/trixie/busybox)
- The addresses and registers of the SoC peripherals are those of [LiteX](https://github.com/enjoy-digital/litex). The tool that builds the model is [Verilator](https://verilator.org/guide/latest/)
