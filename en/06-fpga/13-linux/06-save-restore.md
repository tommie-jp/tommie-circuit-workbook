---
book: fpga
chapter: 13
id: 13-6
title: Save and Restore the Model — --savable, and a Match with Simply Continuing
tier: 300
source: 自作 (道具は tommie-jp/soft-fpga-riscv-linux、Apache-2.0。コアは mmRISC-2 (Munetomo Maruyama、Apache-2.0)。保存する状態の中の Linux は GPL-2.0、OpenSBI は BSD-2-Clause、BusyBox は GPL-2.0。どれもこの題には写さない)
board: —
device: SIM
ja: 8f1c7802e5373d39320286d1db2b65e8f3e4f720
---

# 13-6 Save and Restore the Model — --savable, and a Match with Simply Continuing

This exercise has no wiring diagram, no Analog Discovery 3 and no oscilloscope figure. It runs inside the PC, so there is nothing to build.

As measured in 13-2, booting Linux on this model takes about 14 minutes on the PC to reach the shell prompt.
Waiting 14 minutes every time you try `ls` once makes it impossible to go on to looking inside (from 13-9). In the browser it is even slower.

The "now" of a circuit is decided by the contents of all its registers and memories. Write every one of them to a file and write them back later, and you can continue from the same place without booting again.
Verilator has `--savable` for this. In this exercise you

1. build the model with `--savable` and save at the first prompt (`+save`)
2. start from the saved point (`+restore`)
3. check with numbers that continuing after a restore behaves the same, clock for clock, as continuing without saving

`--timing` was dropped in 13-4 for this.

## What is saved

With `--savable`, Verilator gives the model class a function that writes out all variables in order and a function that reads them in.
The caller only has to stream into `VerilatedSave` and `VerilatedRestore` of `verilated_save.h` with `<<` and `>>`. The save in `main.cpp` is as follows.

```cpp
bool save_state(const std::string& path, VerilatedContext& ctx, Vtop& top) {
    VerilatedSave os;
    os.open(path);
    if (!os.isOpen()) return false;
    os << &ctx;   // model time and so on
    os << top;    // all variables of the model
    os.close();
    return true;
}
```

| Saved | Size | Contents |
| --- | --- | --- |
| main memory (array of `AXI4_SLAVE_MEM`) | 256 MiB | kernel, page cache, process memory |
| SD card image (array of `SD_MODEL`) | 64 MiB | the image file is 18 MiB and the rest is 0 |
| other variables | about 0.5 MB | CPU registers and CSRs, caches and TLB, peripherals, testbench counters |
| `VerilatedContext` | small | model time |

- Main memory and the SD card are both arrays inside the model. So there is no need to save file contents or process state separately. No state is left on the C++ side
- Together they come to 336 MB. Making it smaller is 13-7
- Things on the PC side are not included. Characters still left in standard input and terminal settings are empty at the time of saving, or are made again on the restoring side

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/13-linux/plantuml/06-save-restore.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Save at the first prompt; the restoring side passes the same characters from the same point

rectangle "Boot\n(make linux-sd-save)\nabout 14 min, 334 million clocks" as BOOT #FFF8E1
rectangle "First prompt\nstop_code = 1\nno characters passed yet" as P #E6F4EA
rectangle "state/mmrisc2-<md5>.state\n336 MB" as F
rectangle "Continue\n(same run, pass characters)" as CONT
rectangle "Restore\n(make restore)\n0.8 s" as REST #E6F4EA
rectangle "Pass the same characters" as SAME
rectangle "Stops at the same clock;\nretired, traps and last PC match" as EQ #E6F4EA

BOOT --> P
P --> F : save (+save)
P --> CONT
F --> REST : restore (+restore)
REST --> SAME
CONT --> EQ
SAME --> EQ
@enduml
```

</details>

## Rules for saving and restoring

Four things were decided by trying it.

### Save before passing characters

The save happens at the clock where the first prompt is seen (where `stop_code` of 13-4 first becomes 1), when not a single character of standard input has been passed yet.
The restoring side passes the same characters from the same point. It is then the same as the saving run simply continuing, down to the clock where characters are passed.

### Do the first eval before restoring, too

When restoring, too, make the model and do the first `eval()` (where `initial` runs), and then write back over it.
If `initial` ran afterwards, the main memory model would fill its array with serial numbers again and wipe out the restored contents.
Loading main memory (`load.cpp`) and the 20 reset clocks are not done when restoring.

### Variables inside the model go back to their values at the time of saving

Obvious, but it caught us. While the limit `+maxcycles` was read into a variable inside the model in `initial`, passing a different value after a restore had no effect.
It went back to the value of the saving run (400 million clocks). As in 13-4, it was fixed by replacing it with the top input port `max_cycles` that `main.cpp` passes every time.

`+uart_cycles` (clocks per transmitted character, 13-5) and `+pcmon` (print the PC every 10 million clocks) are still variables inside the model and keep their values from the time of saving.
If you want to change them after a restore, make them ports too.

### A save file is tied to its model

A save file is just the variables lined up in a fixed order. Change the Verilog so that one more variable exists, and the order shifts and the file cannot be read.
So the file name carries where the model came from.

```make
MODEL_HASH := $(shell cat $(CORE_SRCS) | md5sum | cut -c1-8)
STATE      ?= $(ROOT)/state/$(CORE)-$(MODEL_HASH).state
```

- `CORE_SRCS` is all the Verilog sources passed to Verilator. The first 8 digits of the md5 of their joined contents go into the name. The current model is `mmrisc2-67c16bf6.state`
- Change the Verilog and the name changes, and the old save is not read (`make restore` stops with "file not found"). Save again
- Separating by git version was considered, but then even a documentation-only commit changes the name. The name is made from the very thing the save file is tied to (the model)
- C++ (`main.cpp` and so on) is not in the saved contents, so it is not in the md5. Fixing only a comment also changes the md5, but the model is the same, so renaming the file to the new name makes it readable
- It is also tied to the Verilator version. The head of the file has the mark `verilatorsave02`, and Verilator stops if it differs. Even with the same 5.042, changing a flag that changes the order of variables makes it unreadable.
  Whether a file saved with another version can be read was not checked

### What --savable does not accept

`--savable` stops the build if there is something it cannot make a save function for. This model hit only one.

| Construct | Result | Fix |
| --- | --- | --- |
| a variable of type `string` (the image file name in `SD_MODEL`) | accepted | — |
| an unpacked struct (`typedef struct { longint line; longint cyc; }`) | stops in the C++ compile (no `<<` operator) | make it `struct packed` |
| `--timing` (state in the middle of a delay or wait) | dropped in 13-4 | drive the clock from C++ |

Besides, it cannot be used together with `--coverage`. A dynamic SystemVerilog `new` is not accepted either (the RTL of this model has none).

## Procedure

Run it in the same public repository as 13-4.

```bash
# bash on WSL2
make linux-sd-save < /dev/null   # boot and save into state/ at the first prompt (about 14 min on the PC, once only)
make restore < /dev/null         # start from the saved point and stop at once (only the remaining 20 000 clocks run)
printf 'ls /\ncat /proc/cpuinfo\n' | make restore   # type 2 lines and stop at the last prompt
```

The saving run prints the save line and carries on.

```text
main: saved …/state/mmrisc2-67c16bf6.state, 336024967 bytes, cycle 334328446, in 0.8 s
…
 334348446 cycles, 129116476 retired, 6156 traps, pc of the last retired ffffffff803ea3a4
```

The restoring run starts with the restore line.

```text
main: restored …/state/mmrisc2-67c16bf6.state, 336024967 bytes, cycle 334328446, in 0.8 s
ls /
bin         home        linuxrc     nfs         sbin        usr
dev         init        lost+found  proc        sys
etc         lib         mnt         root        tmp
# cat /proc/cpuinfo
processor : 0
hart      : 0
isa       : rv64imafdc_zicboz_zicntr_zicond_zicsr_zifencei_zihintntl_zihintpause_zihpm_zaamo_zalrsc_zca_zcd_zba_zbb_zbc_zbs_sscofpmf_sstc
mmu       : sv39
uarch     : mmrisc,mmrisc-2
…
 338812576 cycles, 131545728 retired, 6580 traps, pc of the last retired ffffffff805d3aba
…
 stop_code=1, cycle 338812576, 4484130 cycles in 11.7 s, 382980 cycles/s
```

There is no prompt `#` before the first `ls /` because the save happened after the prompt was printed (the prompt is on the screen of the saving run).

## What the results show

### It matches simply continuing

The check is the same as 13-4: compare the 4 numbers after a long run (the clock where it stopped, the number of retired instructions, the number of traps, the PC of the last retired instruction).
If the restore were wrong by even one bit, the runs would split somewhere in the millions of clocks after it, and the numbers would change.

| Run | Lines passed | Stop clock | Retired | Traps | Last PC |
| --- | --- | --- | --- | --- | --- |
| saved and simply continued (2026-10-30) | none | 334 348 446 | 129 116 476 | 6 156 | `ffffffff803ea3a4` |
| continued from boot without saving (2026-11-11, `make linux-sd`) | none | 334 348 446 | 129 116 476 | 6 156 | `ffffffff803ea3a4` |
| restored (2026-11-11) | none | 334 348 446 | 129 116 476 | 6 156 | `ffffffff803ea3a4` |
| restored, run 1 (2026-11-11) | `ls /`, `cat /proc/cpuinfo` | 338 812 576 | 131 545 728 | 6 580 | `ffffffff805d3aba` |
| restored, run 2 (2026-11-11) | the same | 338 812 576 | 131 545 728 | 6 580 | `ffffffff805d3aba` |

- Rows 1 to 3: no lines passed. The saving run runs 20 000 clocks after the save and ends, and the restored run also runs 20 000 clocks and ends. All 4 numbers matched.
  Row 2 is `make linux-sd` without saving, which also shows that the act of saving itself does not disturb the model
- Rows 4 and 5: 2 lines passed. Restored twice, and all 4 numbers matched. The characters printed were the same too
- The comparison with "a run that passed 2 lines and continued without saving" was not done with the current model. With the previous model it was done on 2026-10-30,
  and the characters printed, the stop clock (335 790 496), retired (131 435 843) and traps (6 561) matched
- Row 1 and rows 2 and 3 are separate runs 12 days apart. No random numbers and no PC clock go into the model, so with the same input the same thing happens at the same clock

### What takes effect after a restore and what does not

After a restore, passing `+maxcycles=335000000` and typing one line stopped with `stop_code=5` (limit). The stop clock was 335 020 001:
`stop_code` became 5 at the rising edge after the limit was reached (the one stage of 13-4), and the remaining 20 000 clocks were run. Whatever is a port can be decided from outside even after a restore.

### How much was gained

Saving takes 0.8 seconds and restoring also 0.8 seconds. The roughly 14 minutes (850 seconds) of boot become 0.8 seconds, about 1 000 times.
The 2 lines `ls /` and `cat /proc/cpuinfo` finish 11.7 seconds after the restore.

The restore is fast because it only copies 336 MB into memory as it is; a slow disk adds time (the 0.8 seconds above is with the file in the OS cache).

### Reading the same save with another model

The save file is a sequence of fixed-width values, so any model made from the same Verilog can read it, native on the PC or Wasm.
When a file saved on the PC was restored in the Wasm model (13-8) and the same 2 lines were typed, the characters printed were the same and the stop clock was 338 792 576.
It is 20 000 less than on the PC because the Wasm side does not run the "remaining 20 000 clocks" after the stop condition.

## Values to check

The model is fd1efd5 of the public repository (mmRISC-2 `Rev.02-4-gc9587f7`) built with Verilator 5.042. The PC is an Intel Core Ultra 9 285K (WSL2).

| What to look at | Value | Kind |
| --- | --- | --- |
| size of the save file | 336 024 967 bytes | checked by running |
| of that, the main memory and SD card arrays | 268 435 456 + 67 108 864 = 335 544 320 bytes. The rest is 480 647 bytes | calculated value |
| clock of the save | 334 328 446 | measured on 2026-10-30 (the restore line shows the same number) |
| time to save | 0.8 s | measured on 2026-10-30 |
| time to restore | 0.8 s | checked by running |
| restore and pass no lines | stops at 334 348 446 clocks. 129 116 476 retired, 6 156 traps | checked by running (matches the saving run) |
| restore and pass 2 lines | stops at 338 812 576 clocks. 131 545 728 retired, 6 580 traps | checked by running (matched in 2 runs) |
| time for the 2 lines | 4 484 130 clocks, 11.7 s, 383 k clocks/s | checked by running |
| limit after a restore | `stop_code=5` with `+maxcycles=335000000`, 335 020 001 clocks | checked by running |
| restore in the Wasm model and pass 2 lines | same characters, 338 792 576 clocks (20 000 fewer) | checked by running |
| name of the save file | `mmrisc2-67c16bf6.state` (first 8 digits of the md5 of the Verilog) | checked by running |

- "The rest is 480 647 bytes" is a subtraction; the breakdown inside (how many bytes the cache arrays take and so on) was not counted
- What was compared is the final 4 numbers and the characters printed. Every variable right after the restore was not compared one by one with the value at the same clock in the saving run

## Verification by simulation (including items out of scope)

On 2026-11-11, `state/mmrisc2-67c16bf6.state` (made by `make linux-sd-save` on 2026-10-30) was restored and run in a local copy of the public repository (fd1efd5).

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| restore line | 336 024 967 bytes, cycle 334 328 446, 0.8 s | `main: restored …, 336024967 bytes, cycle 334328446, in 0.8 s` | Agrees |
| no lines passed (`make restore < /dev/null`) | 334 348 446, 129 116 476, 6 156, `…803ea3a4` | the same. Also the same as the final line of the saving run of 10-30 | Agrees |
| continue from boot without saving (`make linux-sd < /dev/null`, 857.7 s) | the same 4 numbers | the same | Agrees |
| pass 2 lines (2 runs) | 338 812 576, 131 545 728, 6 580, `…805d3aba` | the same in both runs | Agrees |
| characters printed | the 3 lines of `ls /` and `/proc/cpuinfo` | `isa : rv64imafdc_…`, `mmu : sv39`, `uarch : mmrisc,mmrisc-2` | Agrees |
| limit after a restore | `stop_code=5`, 335 020 001 | `stop_code=5, cycle 335020001` | Agrees |
| restore in Wasm (`make wasm-restore`) | 338 792 576 | `stop_code=1, cycle 338792576`, characters the same as on the PC | Agrees |
| the 20 000 difference | 338 812 576 − 338 792 576 | 20 000 (`kTailCycles` in `main.cpp`) | Agrees (calculation) |
| name of the save file | `67c16bf6` | `make state-name` gives `…/state/mmrisc2-67c16bf6.state` | Agrees |
| array sizes | 335 544 320, rest 480 647 | 256 × 2²⁰ + 64 × 2²⁰, 336 024 967 − 335 544 320 | Agrees (calculation) |
| about 1 000 times | 850 s ÷ 0.8 s | 1 063 | Agrees (calculation) |
| the save itself (`make linux-sd-save`) | 0.8 s, 334 328 446 | takes about 14 minutes and overwrites the local save file, so not run today | out of scope (record of 2026-10-30) |
| match with a run that passed 2 lines and continued without saving | 335 790 496 and so on | record with the previous model | out of scope (record of 2026-10-30) |

## Sources

Original work. The tools are `sim/main.cpp`, `sim/Makefile` and `cores/mmrisc2/core.mk` of [tommie-jp/soft-fpga-riscv-linux](https://github.com/tommie-jp/soft-fpga-riscv-linux) (Apache-2.0).

- Core and original testbench: `Rev.02-4-gc9587f7` of [mmRISC-2](https://github.com/munetomo-maruyama/mmRISC-2) (Munetomo Maruyama, Apache-2.0).
  This is a personal project that uses mmRISC-2, not endorsed by the author of mmRISC-2
- The Linux (GPL-2.0) and OpenSBI (BSD-2-Clause) in the saved state are the ones in the mmRISC-2 repository; BusyBox (GPL-2.0) is Debian's `busybox-static`
- `--savable` and how to call save and restore: [verilator Arguments](https://verilator.org/guide/latest/exe_verilator.html) and
  "Save/Restore" in [Simulating (Verilated-Model Runtime)](https://verilator.org/guide/latest/simulating.html) in the Verilator guide
