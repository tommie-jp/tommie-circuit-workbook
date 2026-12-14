---
book: fpga
chapter: 8
id: 8-27
title: Building an SoC with LiteX — boot the BIOS in simulation and load your own C with serialboot
tier: 300
source: 自作 (アプリは LiteX の手本 litex_bare_metal_demo の main.c を差し替えた)
board: —
device: SIM
ja: c12eb4440fae798dd2fbbaa296b21da7147347f5
---

# 8-27 Building an SoC with LiteX — boot the BIOS in simulation and load your own C with serialboot

> [!WARNING]
> **This exercise has not been built on a real 20K.** Steps 1–4 were run on 2026-12-13 on the author's PC (Ubuntu 24.04 on WSL2, LiteX 2026.08),
> on a simulation that needs no board (`litex_sim`). Programming your own SoC into a real 20K ("On a real 20K" below) has not been tried yet.

In 8-3 we opened the terminal of the LiteX SoC (a small computer built inside the FPGA from a CPU, memory and a UART) that comes in a factory-fresh Tang Nano 20K.
In this exercise we install LiteX on the PC, build an SoC ourselves, and on a simulation that needs no board (`litex_sim`, Verilator underneath) go all the way
from booting the BIOS to loading our own C with `serialboot`. 16-8 (LiteEth) adds Ethernet to the SoC of this exercise.

Nothing is built in this exercise, so it has no wiring diagram, no Analog Discovery 3 and no `logic` figure (it runs only in a simulation on the PC).

| Step | What to do | What to use |
| --- | --- | --- |
| 1 | install LiteX | `litex_setup.py` (the LiteX install script) |
| 2 | build an SoC and boot the BIOS in simulation | `litex_sim` |
| 3 | build your own C | `build-myapp.sh` and `main.c` in `27-litex/` |
| 4 | load and run it with `serialboot` | `litex_term` (the same BIOS as the terminal opened in 8-3) |

## 1. Install LiteX

```bash
# bash on WSL2
sudo apt install gcc-riscv64-unknown-elf libevent-dev libjson-c-dev ccache
python3 -m venv ~/litex && . ~/litex/bin/activate
mkdir -p ~/litex-src && cd ~/litex-src
wget https://raw.githubusercontent.com/enjoy-digital/litex/HEAD/litex_setup.py
python3 litex_setup.py --init --install --config=standard --tag=2026.08
pip install meson ninja
```

- This fetches LiteX together with its components, the CPUs (VexRiscv and others) and the peripherals (LiteDRAM, LiteEth and others), and installs them in the venv. Here it took 85 seconds
- `--tag=2026.08` pins LiteX to a release version. Without it you get that day's development version
- Ubuntu's package (`gcc-riscv64-unknown-elf`, 13.2.0 here) was enough as the RISC-V C compiler. `litex_setup.py --gcc=riscv` from the LiteX README was not used
- `libevent-dev` and `libjson-c-dev` are used by the simulation components of `litex_sim`. `ccache` makes builds faster from the second time on
- After reopening the terminal, type `. ~/litex/bin/activate` again

## 2. Build an SoC and boot the BIOS in simulation

```bash
# bash on WSL2 (terminal 1, in a working folder)
mkdir -p ~/litex-work && cd ~/litex-work
litex_sim --cpu-type=vexriscv --integrated-main-ram-size=0x100000 --uart-tcp
```

- `litex_sim` makes the Verilog of the SoC, builds the BIOS, builds a simulation executable with Verilator and runs it.
  Here it took 10 seconds from start to waiting for a connection (with `ccache` warm. The time of the first build was not measured)
- `--integrated-main-ram-size=0x100000` makes 1 MiB of main memory from memory inside the FPGA. Without it there is no main memory and nowhere to put your own C
- `--uart-tcp` puts the UART of the SoC on TCP port 1234 of the PC. The simulation waits until a terminal connects
- What it makes goes into `build/sim/`. The address table `csr.csv` and the headers used from C (`software/include/generated/csr.h` and others) are there too

Run without these options (only `litex_sim --cpu-type=vexriscv`), the BIOS appears directly in that terminal. The contents of the SoC shown here were as follows.

```text
--================ SoC =================--
CPU:  VexRiscv @ 1MHz
BUS:  wishbone 32-bit data/32-bit addr
CSR:  32-bit data big ordering
ROM:  128.0KiB
SRAM: 8.0KiB
```

- `@ 1MHz` is the value of the clock inside the simulation. On the PC it actually advanced at roughly a few million clocks per second
- This terminal is the same BIOS as the factory LiteX of 8-3, and `help`, `mem_list` and `mem_test` work the same way

## 3. Build your own C

```bash
# bash on WSL2 (terminal 2, in ~/litex-work)
. ~/litex/bin/activate
cd ~/litex-work
sh <workbook>/06-fpga/08-fpga-board/27-litex/build-myapp.sh
```

- `build-myapp.sh` (in this exercise's folder `27-litex/`) copies the example app that comes with LiteX (`litex_bare_metal_demo`) to `myapp/`,
  replaces only `main.c` with the one in `27-litex/`, and runs `make`. Here it made `myapp/myapp.bin` (3808 bytes)
- The startup code (`crt0`) and the placement rules (`linker.ld`) are the example's own. Code goes in main memory (`main_ram`, from `0x40000000`), and variables and the stack go in SRAM
- `main.c` does "print Hello → count the primes from 1 to 10000 → measure the clocks taken with timer0".
  Functions such as `timer0_load_write()` are in the header `csr.h` that LiteX made in step 2. You do not have to write addresses by hand

## 4. Load and run it with `serialboot`

```bash
# bash on WSL2 (still terminal 2)
litex_term --kernel myapp/myapp.bin --kernel-adr 0x40000000 socket://localhost:1234
```

When the terminal opens, press Enter to get `litex>` and type `serialboot`. Here it showed the following.

```text
litex> serialboot
[LITEX-TERM] Uploading myapp/myapp.bin to 0x40000000 (3808 bytes)...
[LITEX-TERM] Upload failed with length 251, window 8: device reported a serial frame error.
[LITEX-TERM] Upload failed with length 251, window 4: device reported a serial frame error.
[LITEX-TERM] Upload failed with length 251, window 1: device reported a serial frame error.
[LITEX-TERM] Upload complete (21.0KB/s).
[LITEX-TERM] Booting the device.
--============== Liftoff! ==============--
Hello from my C on LiteX (sys_clk 1000000 Hz)
primes <= 10000: 1229
cycles: 5364767
done.
```

(Some lines from the middle of the transfer are left out.)

- `socket://localhost:1234` takes the place of `/dev/ttyUSB1` on a real 20K (step 3 of 8-3). The UART of the simulation is TCP, so the TCP destination goes where the port name goes. Everything else is typed as on hardware
- **If `device reported a serial frame error` appears, just wait.** `litex_term` itself shrinks the frame from 251 bytes, sends again and finishes. The progress display stayed at 55–58% until `Upload complete`, but the result was correct
- There are 1229 primes up to 10000, so the answer is right. Counting them took 5,364,767 clocks.
  On the SoC of a real 20K (48 MHz by default in litex-boards) that is about 0.11 s (calculated only, not measured on hardware)
- To stop, press Ctrl+C in terminal 1, and Ctrl+C twice for `litex_term` in terminal 2

## How `serialboot` works — what happens between a real 20K and the PC

`serialboot` of the BIOS is a command that sends a program built on the PC over USB serial into main memory, then jumps there and runs it. The PC and the 20K are connected by one USB-C cable, and two paths run inside it: programming (JTAG) and the UART (Fig. 1).

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/plantuml/27-litex-soc-1.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The PC and the Tang Nano 20K are joined by one USB-C cable with two paths inside, JTAG and UART

rectangle "PC (WSL2)" as PC {
  rectangle "main.c" as SRC
  rectangle "riscv64-unknown-elf-gcc\n+ objcopy" as GCC #FFF8E1
  rectangle "app.bin" as BIN
  rectangle "litex_term\n(/dev/ttyUSB1)" as TERM #E6F4EA
  rectangle "openFPGALoader\n(the /dev/ttyUSB0 port)" as OFL #E3F2FD
}

rectangle "USB-C\ncable" as CABLE

rectangle "Tang Nano 20K" as BOARD {
  rectangle "BL616\n(seen by the PC as the\n2 ports of an FT2232)" as BL #EEEEEE
  rectangle "FPGA GW2AR-18 (LiteX SoC)" as FPGA {
    rectangle "UART" as UART #E6F4EA
    rectangle "RISC-V CPU\n+ BIOS (ROM)" as CPU
    rectangle "MAIN_RAM\nSDRAM 8 MiB\n0x40000000" as RAM #FFF8E1
  }
}

SRC --> GCC
GCC --> BIN
BIN --> TERM
TERM --> CABLE : 2nd port (if01)\n115 200 bps
OFL --> CABLE : 1st port (if00)\nbitstream
CABLE --> BL
BL --> UART : UART
BL --> FPGA : JTAG
UART --> CPU
CPU --> RAM : places app.bin\nand jumps there
@enduml
```

</details>

- The left of the figure is the flow inside the PC. The C is cross-compiled into `app.bin`, and `litex_term` sends it to the second port of the USB serial (`/dev/ttyUSB1`)
- The BL616 at the other end of the cable splits USB into two paths, JTAG and UART (the table in step 3 of [8-3](03-tang-nano-20k-first-test.md)). `serialboot` uses only the UART path. The JTAG path is used when programming the SoC itself (openFPGALoader)
- Inside the FPGA, the BIOS lays out the bytes it receives from the UART in `MAIN_RAM`, and when the transfer is done it jumps there

The flow has four stages.

1. **Cross-compile on the PC.** Use `riscv64-unknown-elf-gcc`, for the CPU inside the FPGA (RISC-V), not the PC's `gcc` (for x86). Addresses follow the SoC's address table: link the program to sit in main memory `MAIN_RAM` (`0x40000000`. For the addresses of the factory 20K, see `mem_list` in the [side note of 8-3: testing the board with the factory LiteX terminal (in Japanese)](../../../06-fpga/08-fpga-board/03-litex-bios/README.md)). Use the C headers that LiteX outputs when it builds the SoC (`csr.h`, `mem.h`) and its small C library (`libbase`). Finally, `objcopy -O binary` turns the ELF into a binary of the contents only (`.bin`)
2. **Have the SoC in the FPGA already.** `serialboot` sends only the program. The CPU and UART circuit (the factory LiteX, or a LiteX SoC you built yourself) must already be in the FPGA
3. **Send it.** The receiver is the BIOS inside the FPGA, and the PC side is the terminal `litex_term` that comes with LiteX. The BIOS puts a signal string on the UART at every boot and when you type `serialboot`. When `litex_term` answers, the BIOS receives in frames with a CRC called SFL (Serial Flash Loader)

   ```bash
   # bash on WSL2
   litex_term /dev/ttyUSB1 --kernel=app.bin --kernel-adr=0x40000000
   # when the terminal opens, type serialboot at litex> (turning the power off and on also starts it)
   ```

4. **Run it.** When the transfer is done, the BIOS jumps to `0x40000000`, and the output of your program appears after `Executing booted program at 0x40000000`

Fig. 2 lays out the exchange on the UART in stages 3 and 4 in time order.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/plantuml/27-litex-soc-2.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
title Fig. 2 The serialboot exchange — signal, frame-by-frame transfer, jump

participant "User" as USER
participant "litex_term\n(PC)" as TERM
participant "BIOS\n(CPU inside the FPGA)" as BIOS
participant "MAIN_RAM\n(SDRAM)" as RAM

USER -> TERM : type serialboot\n(or turn the power off and on)
TERM -> BIOS : litex> serialboot
BIOS -> TERM : signal sL5DdSMmkekro
TERM -> BIOS : answer z6IHG7cYDID6o
loop until app.bin has been sent
  TERM -> BIOS : one frame\n(address, data, CRC)
  BIOS -> RAM : write if the CRC matches
  BIOS -> TERM : received (asks for a resend if not)
end
TERM -> BIOS : frame "run from 0x40000000"
BIOS -> RAM : jump to 0x40000000
RAM -> TERM : app.bin runs and puts\nits output on the same UART
@enduml
```

</details>

- The signal and answer strings are fixed sequences written in the LiteX source. When `litex_term` finds this signal among the characters flowing into the terminal, it answers by itself and starts sending
- Each frame is checked with a CRC and sent again if it does not match. `device reported a serial frame error` (below) is the notice of this resend
- The output after the transfer also comes out on the same UART, so it can be read directly on the `litex_term` screen

- It is not so much "LiteX loads it" as **the pair of the BIOS inside the FPGA and `litex_term` on the PC** loading it
- Main memory is the SDRAM in the FPGA package. It is lost when the power is turned off, so the factory LiteX in the flash stays
- At 115 200 bps only about 10 KB can be sent per second, and 1 MB takes about 100 seconds. To send a large program, rebuild the SoC with the UART at **921 600 bps** and open `litex_term` at the same speed. This value was decided by measuring hardware ([side note of 8-26: how many bps the USB serial carries (in Japanese)](../../../06-fpga/08-fpga-board/26-uart-limit/README.md). From Windows, 230 400 bps)

  ```bash
  # bash on WSL2
  # rebuild the SoC with a 921 600 bps UART and program it (the factory LiteX stays at 115 200 bps)
  python3 -m litex_boards.targets.sipeed_tang_nano_20k --uart-baudrate=921600 --build --load
  litex_term /dev/ttyUSB1 --speed=921600 --kernel=app.bin --kernel-adr=0x40000000
  ```

  - The rebuild on the first line uses the 20K definition in litex-boards. The default synthesis tool is Gowin EDA (`--toolchain=apicula` selects the open tools, but no record has been found yet of a whole SoC working on the 20K with them). **These two lines have not been typed on hardware**
  - The LiteX UART makes the length of one bit by counting system clocks. At 48 MHz one bit still has about 52 clocks even at 921 600 bps
- `device reported a serial frame error` may appear at the start of a transfer. `litex_term` shrinks the frames and sends again by itself, so just wait (checked in the simulation of step 4 above)
- **On a real 20K, no C of our own has been loaded yet.** The flow above was checked against the LiteX source and in simulation (how to type the simulation is in steps 1–4 above)

## On a real 20K (not verified)

If the SoC is built from the 20K definition in litex-boards instead of the SoC of step 2, the C of steps 3 and 4 should run on hardware as it is.
How to type it is in stage 3 of "How `serialboot` works" above.

```bash
# bash on WSL2 (not verified. The default synthesis tool is Gowin EDA)
python3 -m litex_boards.targets.sipeed_tang_nano_20k --build --load
litex_term /dev/ttyUSB1 --kernel=myapp/myapp.bin --kernel-adr=0x40000000
```

- Rebuilding with the hardware SoC also changes the contents (addresses) of `csr.h`, so pass the hardware build folder (`build/sipeed_tang_nano_20k`) to `build-myapp.sh` and rebuild the C
- The default synthesis tool is Gowin EDA. `--toolchain=apicula` switches to the open tools of this book (Yosys, nextpnr-himbaechel, `gowin_pack`).
  However, no record has been found yet of a whole SoC working on the 20K with the open tools, and there is a report that "the UART gave no output" ([litex-boards#618](https://github.com/litex-hub/litex-boards/issues/618))
- `--load` writes to SRAM, so replugging USB returns to the factory LiteX. `--flash` writes to the flash, so the factory circuit is erased
  (the factory `.fs` is in [Sipeed's example repository](https://github.com/sipeed/TangNano-20K-example/tree/main/litex) and can be written back)

## Next steps

Many LiteX components are the same as circuits written by hand in this book. Comparing them checks the hand-written circuits. None of these have been tried yet.

| LiteX component | What was written by hand in this book |
| --- | --- |
| LiteDRAM (SDRAM controller) | 15-3 SDRAM of the 20K |
| LiteSDCard, `--with-spi-sdcard` | 15-7 reading a TF card in SPI mode |
| LiteEth (Ethernet) | Chapter 16 10BASE-T |
| VexRiscv (CPU) | 11-17 putting PicoRV32 on a real FPGA |
| peripheral addresses (`csr.csv`) | the mmRISC-2 model of Chapter 13 (same addresses as LiteX) |

- LiteScope, the logic analyzer inside the FPGA, was also tried in simulation, but the path between the PC and the SoC (UARTBone) dropped characters inside the simulation,
  and the captured values could not be trusted (of 10 reads, only 3 came back unbroken). It has not been tried over the USB serial of real hardware

## Tools and files

The scripts are in `27-litex/`.

| File | Contents |
| --- | --- |
| `main.c` | your own C (counts primes and measures the clocks with timer0) |
| `build-myapp.sh` | copies the example app, replaces `main.c` and runs `make`. The argument is the SoC build folder (default `build/sim`) |

- Versions checked: LiteX 2026.08 (`litex_setup.py --tag=2026.08`), Verilator 5.042, `gcc-riscv64-unknown-elf` 13.2.0, meson 1.12.1, Ubuntu 24.04 (WSL2)
- Keep the LiteX installation (`~/litex`, `~/litex-src`) and the working folder (`~/litex-work`) outside the workbook folder

## Values to check

| Step | Item | Value to check | Simulation (`litex_sim`, 2026-12-13) |
| --- | --- | --- | --- |
| 2 | SoC table of the BIOS | `CPU: VexRiscv @ 1MHz`, `ROM: 128.0KiB`, `SRAM: 8.0KiB` | Same |
| 3 | `myapp/myapp.bin` | is built | 3,808 bytes |
| 4 | `serialboot` | `Liftoff!` and the output of your C after `Upload complete` | Appeared (resent 3 times on `serial frame error` along the way) |
| 4 | primes up to 10000 | 1229 | 1229 |
| 4 | clocks taken to count | — | 5,364,767 (about 0.11 s at 48 MHz, calculated only) |

## Verification by simulation

Steps 1–4 were run on 2026-12-13 with LiteX 2026.08, Verilator 5.042 and `gcc-riscv64-unknown-elf` 13.2.0 (the "Simulation" column of the table above).
The clock inside the simulation is 1 MHz, separate from the real speed on the PC. 1229 primes up to 10000 is correct as a counted answer.
Not checked: synthesizing and programming the SoC on a real 20K, transfer at 921 600 bps, and LiteScope (it dropped characters in simulation).

## Sources

Original work.

- LiteX: [the LiteX README](https://github.com/enjoy-digital/litex) (installation and `litex_sim`), [Release 2026.08](https://github.com/enjoy-digital/litex/releases/tag/2026.08)
- Example app: LiteX's [`soc/software/demo`](https://github.com/enjoy-digital/litex/tree/master/litex/soc/software/demo)
- The `serialboot` flow (signal string, SFL, jump address): LiteX's [`bios/boot.c`](https://github.com/enjoy-digital/litex/blob/master/litex/soc/software/bios/boot.c) and [`tools/litex_term.py`](https://github.com/enjoy-digital/litex/blob/master/litex/tools/litex_term.py). The C example is [`software/demo/main.c`](https://github.com/enjoy-digital/litex/blob/master/litex/soc/software/demo/main.c)
- The 20K definition: litex-boards' [`targets/sipeed_tang_nano_20k.py`](https://github.com/litex-hub/litex-boards/blob/master/litex_boards/targets/sipeed_tang_nano_20k.py)
