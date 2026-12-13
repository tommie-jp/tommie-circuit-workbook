---
book: fpga
chapter: 14
id: 14-2
title: Booting UNIX V6 on a PC — running the Verilator model in a terminal and comparing it with SIMH
tier: 300
source: 自作 (道具は tommie-jp/soft-fpga、MIT。CPU の RTL は Brad Parker の cpus-pdp11 で、ライセンスの記載は無く著作権表示だけがある。比べる相手の SIMH は Robert M. Supnik ほかのシミュレータ。ディスクには UNIX V6 (Caldera の 2002 年のライセンス) が入っている。どれもこの題には写さない)
board: —
device: SIM
ja: d12bdf536e01d05aabcfa4dfe808e3e87254ccb3
---

# 14-2 Booting UNIX V6 on a PC — running the Verilator model in a terminal and comparing it with SIMH

This exercise has no wiring diagram, no Analog Discovery 3 and no oscilloscope figure. It runs inside the PC and nothing is built, so there is nothing to wire.

> [!NOTE]
> The numbers in this exercise were taken by fetching and building 391e29d of the public repository and loading the public page's disk (2026-11-22, `sim/02-native-run.sh` and `sim/02-simh-run.py`).
> The PC is a Core Ultra 9 285K, with Verilator 5.042, g++ 13.3 and SIMH V3.8-1. It has not been run on a real FPGA board. The seconds depend on the PC.

In 14-1 you touched UNIX V6 running inside the browser. In this exercise the same RTL runs in a terminal on the PC.
Without the browser in between, each step from the build to the boot can be checked one at a time, and test scripts can be run.

Then the same disk is also booted on the PDP-11 simulator [SIMH](http://simh.trailing-edge.com/) for comparison.
SIMH computes one instruction at a time, and the Verilator model computes one clock at a time. You see that the same V6 gives the same answers, and that the speeds differ by two orders of magnitude.

In this exercise you

1. build the terminal version `pdp11_sim` from the public repository
2. put the disk image in place, boot, log in and type commands
3. run it with a script and measure the clocks and the PC seconds at each stage
4. boot the same disk on SIMH and compare the answers and the speed

## Where the core comes from

The CPU RTL is Brad Parker's [cpus-pdp11](https://github.com/lisper/cpus-pdp11).
According to the author's [description](https://www.heeltoe.com/download/pdp11/README.html), the aims were these.

- Write it in Verilog and put it on an FPGA board cheaper than 200 dollars (Digilent's S3BOARD)
- Behave like a PDP-11/34 or 11/44 and boot RT-11 and BSD
- Keep it simple: no microcode and no pipeline, instructions decoded directly

The author first wrote a behavioral model in C, fixed it by comparing it with SIMH cycle by cycle, and then rewrote it in Verilog. The comparison with SIMH at the end of this exercise is a small repeat of the same method.

soft-fpga uses a modified version of it (d915d19 of the submodule). The Verilog in `rtl/` is 35 files and 9,916 lines; the table lists the five main ones.

| File | Lines | Contents |
| --- | --- | --- |
| `pdp11.v` | 2,157 | the CPU itself. Instruction decoding and the state machine that steps an instruction (14-4) |
| `execute.v` | 1,258 | arithmetic and condition codes |
| `rk_regs.v` | 874 | the disk controller RK11 (14-9) |
| `mmu.v` | 721 | memory management (14-8) |
| `bootrom.v` | 526 | a ROM that holds the boot program as a Verilog table (14-3) |

The main changes from the original repository are a fix for a bug in which `cc` died with a bus error (trap priority and the handling of the MMU page length) and added signals for observation.
The original repository states no license. The source carries a copyright notice, and the author writes in the description that he released it "for anyone to look at and use".

## The build path

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/14-unix-v6/plantuml/02-verilator-unix-v6.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Building the terminal version — Verilator turns the RTL into C++, and C++ adds the terminal and disk ports

rectangle "rtl/ of cpus-pdp11\n(35 files, 9,916 lines)" as RTL #FFF8E1
rectangle "test_top_wasm.v\ntop. Adds observation signals" as TOP #FFF8E1
rectangle "wasm_uart.v\nstands in for the console UART.\nCalls C++ through DPI" as UART #FFF8E1
rectangle "Verilator 5\n(Verilog to C++)" as VL #E3F2FD
rectangle "Generated C++\n(8 files, 15,709 lines)" as GEN #E3F2FD
rectangle "main_linux.cpp\nterminal I/O, automatic rkunix,\nexit signal, test scripts" as MAIN #E6F4EA
rectangle "ide_v5.cpp / ram_v5.cpp\nmodels of the disk and main memory" as IDE #E6F4EA
rectangle "pdp11_sim\n(384 kB)" as BIN #E6F4EA
rectangle "unix_v6_rk05.dsk\n(passed with IDEIMAGE.\nrewritten when run)" as DSK #FFF8E1

RTL --> VL
TOP --> VL
UART --> VL
VL --> GEN
GEN --> BIN : g++ -O2
MAIN --> BIN
IDE --> BIN
BIN <--> DSK : read and write
@enduml
```

</details>

- The only differences from the browser version (14-1) are that g++ is used in place of Emscripten and that `main_linux.cpp` connects to the terminal in place of the page. The RTL and the top-level Verilog are the same files
- The console UART is not run as RTL. `wasm_uart.v` calls `dpi_tty_putc` and `dpi_tty_getc` through DPI (the mechanism by which Verilog calls a C function) and exchanges characters directly. There is no baud-rate wait, so characters go in and out fast
- Verilator gets `--cc --no-timing`. `--no-timing` is the same as in 13-4: the C++ side toggles the clock between 0 and 1
- On the real board, an IDE disk is connected behind the RK11. `ide_v5.cpp` is a model of that IDE disk; it opens the `IDEIMAGE` file and reads and writes it directly

## Procedure

### Build and boot

```bash
# bash on WSL2
git clone https://github.com/tommie-jp/soft-fpga.git
cd soft-fpga
git submodule update --init vendor/cpus-pdp11
bash scripts/build-host-09.sh          # Verilator and g++. Builds 2 programs in about 15 seconds
curl -o examples/09-pdp11/disk/unix_v6_rk05.dsk \
  https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/disk/unix_v6_rk05.dsk
cp examples/09-pdp11/disk/unix_v6_rk05.dsk ~/unix_v6_rk05.orig.dsk   # keep the original
./doPDP11-unix-v6.sh
```

The disk image is not in the repository. Here you fetch the one the public page serves. How to make it from the TUHS distribution is in
[disk/README.md](https://github.com/tommie-jp/soft-fpga/blob/main/examples/09-pdp11/disk/README.md) of the repository.

After booting, the program waits 8 million clocks and types `rkunix` by itself. When `login:` appears, type `root` in lowercase.

```text
[pdp11] disk: …/examples/09-pdp11/disk/unix_v6_rk05.dsk
[pdp11] running (~. to quit)...
@rkunix

login: root
# ls /
bin
dev
(omitted)
usr
# date
Fri Aug 15 00:13:55 EDT 1975
# sync
# ~.
[pdp11] done at t=41383838 cycles
```

- To finish, type `sync`, then type `~` and `.` in a row at the start of a line. It is the same rule as ssh. Ctrl-C is not taken by the PC side; it reaches V6 as the interrupt character
- Running it rewrites the disk image. Even just logging in changed the md5 (the login record is written). To take the same numbers again, copy the original you kept and use that

### Run with a script and measure

With `--v6-script <file>`, `pdp11_sim` lets a script type the characters in place of the terminal. The script has one instruction per line.

```text
wait @
send rkunix\r
expect login:
send root\r
expect #
send ls /\r
expect usr
expect #
```

`wait` and `expect` wait until the characters appear, then idle 400,000 clocks and go on. `expect` ends in failure on a timeout. When everything passes, it prints `PASS` and the clocks from reset `t=` at the end.
`examples/09-pdp11/tests/v6-scripts/` in the repository has 13 scripts that check `ls`, `ed`, `as`, `cc` and others (14-13).

The script of this exercise makes five scripts, each one stage longer, runs them, and prints `t=` and the seconds at each stage. Each run uses a copy of the disk file given.

```bash
# bash on WSL2
sh <workbook>/06-fpga/14-unix-v6/sim/02-native-run.sh . ~/unix_v6_rk05.orig.dsk
```

```text
@ of the boot ROM            t=    986048   0.31 s  3.14 M clocks/s
login:                   t=  14175916   4.62 s  3.07 M clocks/s
first # after root           t=  17366313   5.73 s  3.03 M clocks/s
# after ls /                t=  20416798   6.68 s  3.06 M clocks/s
# after date                t=  22014966   7.17 s  3.07 M clocks/s
```

### Boot the same disk on SIMH

```bash
# bash on WSL2
sudo apt install simh
python3 <workbook>/06-fpga/14-unix-v6/sim/02-simh-run.py ~/unix_v6_rk05.orig.dsk
```

To run it by hand, type `pdp11` and proceed as follows. Ctrl-E stops SIMH; when you are back at `sim>`, type `quit`.

```text
PDP-11 simulator V3.8-1
sim> set cpu 11/40
Disabling XQ
sim> attach rk0 unix_v6_rk05.dsk
sim> boot rk0
@rkunix

login: root
#
```

The script logs in, types `ls /` and `date`, makes a 4-line `hello.c` with `ed` and passes it through `cc` (this part is the content of 14-12).

## What the results show

### Clocks at each stage

| Stage | `t=` | Clock when the characters appeared (minus 400,000) | PC seconds |
| --- | --- | --- | --- |
| `@` | 986,048 | about 590,000 | 0.31 s |
| `login:` | 14,175,916 | about 13.78 million | 4.6 s |
| first `#` after `root` | 17,366,313 | about 16.97 million | 5.7 s |
| `#` after `ls /` | 20,416,798 | about 20.02 million | 6.7 s |
| `#` after `date` | 22,014,966 | about 21.61 million | 7.2 s |

- With the same script and the same disk, `t=` is the same every time (two runs agreed at all 5 stages)
- It differs by 140,000 clocks from the Node count of 14-1 (`login:` at 13.92 million) because the interval between typed characters differs. The terminal version's script types one character per 9,000 clocks, and the Node script of 14-1 one per 30,000 clocks
- The speed was about 3.07 million clocks per second. That is 92% of the 3.33 MHz reference of 14-1 and 1.4 times the browser (2.2 MHz). Running the same Wasm under Node gave about 2.6 million clocks per second (5.3 seconds to `login:`)
- In the interactive mode, run by hand, it took 9.5 seconds to `login:`. The likely reasons are that `rkunix` is typed only after 8 million clocks and that standard input is read every clock, but this has not been separated

### Comparison with SIMH

| Item | Verilator model (terminal version) | SIMH V3.8-1 (`set cpu 11/40`) |
| --- | --- | --- |
| unit of computation | clock. 5 to a few tens of clocks per instruction (14-4) | instruction |
| `@` of the boot | printed by the boot ROM (`bootrom.v`) | `boot rk0` reads the first block of the disk, which prints it |
| answer of `ls /` | 11 lines (`bin` to `usr`) | the same 11 lines |
| `date` right after login | `Fri Aug 15 00:13:53 EDT 1975` | `Fri Aug 15 00:13:34 EDT 1975` |
| `a.out` made by `cc hello.c` | 1,190 bytes. Prints `Hello, World!` | 1,190 bytes. Prints `Hello, World!` |
| time for `cc hello.c` | about 25 million clocks. About 8 s on the PC | 0.3 s (including typing time) |
| how the V6 clock advances | 1 second per 600,000 clocks. About 5 times as fast as the PC's clock | same as the PC's clock (3 seconds between two `date` commands) |
| internal signals | all visible (from 14-4) | read registers and memory with `examine` |
| `cat hello.c` after `cc` | the contents are garbled | garbled the same way |

- The same disk gives the same answers and an `a.out` of the same size. At the level of what instructions mean, the RTL behaves as the same machine as SIMH. Per-instruction tests are covered in 14-13
- The seconds of `date` differ because the V6 clock advances at a different rate. Both start the clock from the time left in the superblock of the disk (00:13:32). When `date` was typed, the clock had advanced 2 seconds on SIMH and 21 seconds on the Verilator model
- SIMH finishes `cc` in 0.3 seconds. The Verilator model takes about 8 seconds. The speed of SIMH was not measured, but this one example shows a difference of more than 25 times
- The last row is a bug, but not a bug of the RTL. SIMH garbles it at the same place in the same way, so the cause is on the side of the disk image. What happens is followed in 14-12

The two tools have different jobs. To write and try programs on V6, SIMH is faster. To see what appears on the bus, when the MMU registers change, or at which clock an interrupt comes in, you need an RTL model that computes clock by clock. From the next exercise on, the latter is used.

## Values to check

`pdp11_sim` built from 391e29d of the public repository (cpus-pdp11 at d915d19) and SIMH V3.8-1 (`simh` 3.8.1-6.1 of Ubuntu 24.04) were loaded with the public page's disk (md5 `75669c34…`) (2026-11-22).

| Item | Value | Kind |
| --- | --- | --- |
| build | 15.4 s for `pdp11_sim` and a diagnostic program. `pdp11_sim` is 384,472 bytes | checked by running |
| RTL and generated C++ | Verilog 35 files, 9,916 lines; C++ 8 files, 15,709 lines | checked by running |
| `t=` of the `login:` stage | 14,175,916 clocks, 4.6 s | checked by running |
| `t=` of the `ls /` stage | 20,416,798 clocks, 6.7 s | checked by running |
| speed | about 3.07 million clocks per second | checked by running (changes with the PC) |
| `login:` in the interactive mode | 9.5 s | checked by running (once) |
| exit with `~.` | prints `[pdp11] done at t=… cycles` and ends | checked by running |
| SIMH's `ls /`, size of `a.out`, `Hello, World!` | same as the Verilator model | checked by running |
| SIMH's `cc hello.c` | 0.3 s | checked by running (including typing time) |
| the Verilator model's `cc hello.c` | about 25 million clocks. About 8 s at 3.07 million clocks/s | clocks counted in 14-12. The seconds are a calculated value |
| ratio of the V6 clock to the PC's clock | about 5 times (3.07 million ÷ 600,000) | calculated value |
| instructions per second of SIMH | not measured | not checked |
| booting on the original cpus-pdp11 (before the changes) | not tried | not checked |

## Verification by simulation

`sim/02-native-run.sh` and `sim/02-simh-run.py` were run (2026-11-22).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| `t=` of the 5 stages | as in the table | two runs, the same at all 5 stages | Agrees |
| clock when the characters appeared | `t=` minus 400,000 | `@` at 586,048. Agrees with 590,000 of the Node run of 14-1 (steps of 10,000) | Agrees (calculation) |
| speed | about 3.07 million clocks/s | 3.03–3.14 M clocks/s over the 5 stages | Agrees |
| disk is rewritten | md5 changes just by logging in | `75669c34…` changed to `91f9bbe2…` | Agrees |
| characters on SIMH's terminal | `ls /` 11 lines, `a.out` 1,190 bytes, `Hello, World!` | same | Agrees |
| difference of `date` | 00:13:53 and 00:13:34 | same | Agrees |
| difference between `date` and the boot time | 2 seconds on SIMH, 21 seconds on the Verilator model | the superblock time read from the PC is 00:13:32 (`sim/12-freelist.py`) | Agrees |
| `hello.c` after `cc` | garbled on both | on both, unreadable characters appeared in place of the 4 lines | Agrees |
| why the interactive mode is slow | not separated | not measured | Out of scope |
| figures | one plantuml block diagram | there is no instrument screen figure | Out of scope |

## Sources

Original work.

- Tools: [scripts/build-host-09.sh](https://github.com/tommie-jp/soft-fpga/blob/main/scripts/build-host-09.sh) and
  [examples/09-pdp11/cxx/main_linux.cpp](https://github.com/tommie-jp/soft-fpga/blob/main/examples/09-pdp11/cxx/main_linux.cpp)
  of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT)
- CPU RTL: Brad Parker's [cpus-pdp11](https://github.com/lisper/cpus-pdp11) and the author's description [Scalar FPGA PDP-11 in Verilog](https://www.heeltoe.com/download/pdp11/README.html). No license is stated, and the source carries a copyright notice (2009–2010). The modified version is [tommie-jp/cpus-pdp11](https://github.com/tommie-jp/cpus-pdp11)
- [Verilator](https://veripool.org/guide/latest/) (LGPL-3.0 or Artistic-2.0)
- [SIMH](http://simh.trailing-edge.com/) (Robert M. Supnik and others). The `simh` package of Ubuntu was used
- UNIX V6: [the V6 tree of The Unix Heritage Society](https://www.tuhs.org/cgi-bin/utree.pl?file=V6). It is published under the [license](https://www.tuhs.org/Archive/Caldera-license.pdf) issued by Caldera International in 2002
