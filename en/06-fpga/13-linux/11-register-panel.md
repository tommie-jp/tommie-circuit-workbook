---
book: fpga
chapter: 13
id: 13-11
title: The Register Panel — Rebuilding x0 to x31 from the Writeback Record
tier: 300
source: 自作 (道具とページは tommie-jp/soft-fpga-riscv-linux、Apache-2.0。Logic Analyzer の画面は tommie-jp/soft-fpga、MIT。CPU の RTL は Munetomo Maruyama の mmRISC-2、Apache-2.0。動いているのは Linux カーネル (GPL-2.0)・OpenSBI (BSD-2-Clause)・BusyBox (GPL-2.0)。どれもこの題には写さない)
board: —
device: WEB
ja: 16e7852751e50e8eb79ec2cffa328ab0a850054e
---

# 13-11 The Register Panel — Rebuilding x0 to x31 from the Writeback Record

This exercise has no wiring diagram, no Analog Discovery 3 and no oscilloscope figure. It runs in the browser and the PC and nothing is built, so there is nothing to draw.

> [!NOTE]
> The numbers in this exercise were taken by running the Wasm model of the public repository in Node (2026-11-11, `sim/11-regs-at.mjs` and `make wasm-test` of the public repository).
> The procedure on the browser screen was checked on the public page on 2026-10-30 and was not reopened today.

In 13-9 and 13-10 the Logic Analyzer was stopped and the waveforms around interrupts and system calls were read.
The waveforms tell you "which instruction retired", but what was in `a0` or `sp` at that moment is not in any waveform row.
The "Registers" panel under the Logic Analyzer on the public page shows it. Put the cursor on a stopped waveform, and it shows **x0 to x31 at that point**.

RISC-V has 32 integer registers, and on RV64, where Linux runs, each is 64 bits.
Recording all of them every clock would make things simple, but that is not what is done. In this exercise you

1. count, in ring words, why the 32 registers are not recorded every clock
2. read the rules that rebuild the values at a past point from what is recorded (writebacks) and what is taken once when stopped (snapshots)
3. check on the PC how many registers the rebuilt values cover and whether they are right
4. look at the port that reads registers without moving the clock (the register window)

## Choosing what to record

The ring (4-8) is a circular buffer that keeps one sample per clock, only a fixed number of the latest ones.
The ring of this page is 17 words (one word is 32 bits) per sample and holds 16384 samples.

| How it records | One sample | Ring size (16384 samples) |
| --- | --- | --- |
| the current form (retire, PC, instruction, trap, interrupts, 2 writebacks and so on) | 17 words | 1 114 112 bytes (about 1.1 MB) |
| also adding the 64 bits of x1 to x31 every clock | 17 + 62 = 79 words | 5 177 344 bytes (about 5.2 MB, 4.6 times) |

- While running, the page copies the whole ring every 0.1 seconds and hands it to the screen (from the Worker to the screen; 4-9). Make it 4.6 times larger and the copying is also 4.6 times more
- Moreover, the added 62 words hold the same value as before in most clocks. A register changes only when an instruction retires and writes back its answer, and one instruction writes at most one register. In a ring stopped in the middle of `ls /`, 3 995 of 16384 clocks (24%) had a writeback
- So the ring records only **writebacks**: the three items "which register the retired instruction wrote, and what". In words that is 2 words and 5 bits. The 30 registers that did not change are not recorded

The writeback record comes from the model's top ports.

| Port (`obs_*`) | Place in the ring | Meaning |
| --- | --- | --- |
| `obs_rd_we` | bit 13 of word 0 (`RdWe` on the screen) | the retired instruction wrote an integer register |
| `obs_rd` | bits 4 to 0 of word 9 (`Rd`) | number of the written register |
| `obs_rd_data` | words 6 and 7 (`RdData`, `RdHi`) | lower and upper 32 bits of the written value |
| `obs_rd2_we`, `obs_rd2`, `obs_rd2_data` | bits 31 to 27 of word 9 (`Rd2`), words 15 and 16 (`Rd2Data`) | a second write port. For when a floating-point result goes into an integer register (`feq`, `fcvt.l.d` and so on) |

## Rebuilding the values at a past point

The writeback record alone is not enough. The value of a register that was never written while the ring holds it is nowhere in the record.
The **snapshot** fills that gap: right after the ring stops, all 32 registers are read once and kept.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/13-linux/plantuml/11-register-panel.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Rebuilding the x registers at point t — the writeback record and the snapshot at the stop

rectangle "ring (latest 16384 samples)\nwriteback record\nRdWe, Rd, RdData (and Rd2)" as RING #FFF8E1
rectangle "snapshot at the stop\n89 values read through the register window\n(right after the last sample)" as SNAP #E6F4EA
rectangle "snapshot when the trigger fired\n(right after the firing sample)" as FIRE #E6F4EA
rectangle "1. the ring has a write to that\nregister up to t\n→ value of the last write" as R1 #E3F2FD
rectangle "2. none. No write to that register\nbetween t and snapshot point a\n→ snapshot value" as R2 #E3F2FD
rectangle "3. neither\n→ unknown (?)" as R3 #F5F5F5
rectangle "Register panel\nx0 to x31 at the cursor" as PANEL

RING --> R1
SNAP --> R2
FIRE --> R2
R1 --> PANEL
R1 ..> R2 : if none
R2 --> PANEL
R2 ..> R3 : if not usable
R3 --> PANEL
@enduml
```

</details>

There are 3 rules, applied to one register at a time (`_xAt` in `web/regs-panel.js`).

1. If the ring has a write to that register up to point t, the value of the last write
2. If not, use a snapshot. A snapshot is the value right after sample a, so if that register was written between t and a, the snapshot value differs from the value at t. It can be used only when there was no write
3. If neither, it is unknown. The panel shows a row of `?`

There are 2 snapshots: the one at the stop (a is the last sample) and the one when the trigger fired (a is the firing sample).
When stopped by a trigger, recording goes on after the firing for the post number of samples. With the snapshot at the firing, registers that were written after the firing are also known at points before the firing.

There are 3 things to watch. Each is a case of "the record and the snapshot are one clock apart" or "the record has a break".

- **A writeback enters the register file at the next rising edge**. A snapshot taken in the same clock as sample a does not yet hold the value written at a. So the range of writes rule 2 checks is from the one after t to the one before a. The value at point a itself is no problem, because rule 1 (the record) applies first
- **When stopped by hand with "only clocks with events" (13-10), the snapshot can be at a clock later than the last sample**, because unrecorded clocks sit after the last sample. Such a snapshot includes the write of the last sample. The harness returns the clock of the snapshot separately (`sim_regs_cycle`), and the page compares it with the clock of the last sample to decide whether the range goes up to a or to the one before a
- **The ring has breaks**. The model keeps running while the Logic Analyzer is stopped, so between the first sample after resuming and the sample before it there are clocks with no record. The harness marks the first sample after a break (bit 26 of word 9), and the page uses only the record and snapshots within the same unbroken stretch as the point being viewed

f0 to f31 (floating point) and the CSRs have no writeback record. These two show the values at the stop wherever the cursor is.

## The register window

Taking a snapshot needs a port that reads the CPU registers from outside. The model's top has an added combinational circuit that outputs a value when given a number.

| `reg_sel` | What appears on `reg_val` |
| --- | --- |
| 0 to 31 | x0 to x31 (x0 is always 0) |
| 32 to 63 | f0 to f31 |
| 64 to 88 | 25 CSRs: privilege, `mstatus`, `mie`, `mip`, `mtvec`, `mepc`, `mcause`, `mtval`, `mscratch`, `medeleg`, `mideleg`, `sstatus`, `sie`, `sip`, `stvec`, `sepc`, `scause`, `stval`, `sscratch`, `satp`, `stimecmp`, `mcycle`, `minstret`, `mtime`, `fcsr` |

The harness (`sim/wasm/harness.cpp`) reads it like this.

```cpp
// set reg_sel, eval, read reg_val. clk does not move, so only the combinational values change
void read_regs(uint64_t* dst) {
    for (int i = 0; i < kRegCount; i++) {
        g_top->reg_sel = static_cast<uint8_t>(i);
        g_top->eval();
        dst[i] = g_top->reg_val;
    }
    if (dst == g_regs) g_regs_cycle = static_cast<double>(g_top->cycle_count);
}
```

- As seen in 5-3, a Verilator model works as "set the inputs → `eval()` → read the outputs". Call `eval()` without moving the clock, and only the outputs of combinational circuits change to follow the new inputs; the flip-flops do not move. Reading 89 values does not advance the model state by a single clock
- On a real FPGA it cannot be read this way. Getting 89 values out at once needs pins or a port such as JTAG, plus a mechanism to stop the CPU while reading. Because this is a model imitated by calculation, you can peek in from the side without stopping it (0-1)
- The mmRISC-2 register file has 2 sets (banks) and a table of "which one is newer". The window looks at the table and outputs the newer one (`cores/mmrisc2/tb_mmrisc2.sv`. The upstream RTL is not rewritten; the top reaches in by hierarchical names)
- While running, the register panel shows the values read through this window every 0.1 seconds. One read calls `eval()` 89 times, but that is 890 calls out of 300 000 clocks a second, so it hardly affects the speed (13-8)

## Procedure

### Looking in the browser

1. Open the public page <https://tommie-jp.github.io/soft-fpga-riscv-linux/mmrisc2/> and wait until the prompt appears (13-1). The head of the "Registers" panel says "live values (about every 0.1 s)"
2. Set the preset "System call" and type a character in the terminal (13-10). When it stops, the head of the panel changes to "at the cursor T=… · clk … · PC … · (the decoded instruction)"
3. Move the mouse over the waveforms. x0 to x31 change to follow the point of the cursor. **Yellow** boxes are registers written at the sample of that point. Boxes whose values changed from what was shown before are also colored
4. Put the cursor on the trigger position (the red vertical line) and read `a7` (x17). It holds the system call number (`ac` is 172 = `getpid`)
5. Press a row of the "trap record", and marker A is placed on that trap. Move the cursor off the waveforms, and the panel shows the point of marker A
6. Go back to the oldest end of the ring, and boxes of `????????????????` appear. Those are registers written after that point whose earlier values are no longer in the ring

- With no cursor, the point shown is decided in this order: marker A, the trigger position, the last sample
- The CSRs `mcause` and `scause` have the name of the cause (`S-ext`, `ecall-U` and so on) after the value

### Checking on the PC

The setup is the same as 13-9.

```bash
# bash on WSL2
node <workbook>/06-fpga/13-linux/sim/11-regs-at.mjs <path to soft-fpga-riscv-linux>          # stop in the middle of ls /
node <workbook>/06-fpga/13-linux/sim/11-regs-at.mjs <path to soft-fpga-riscv-linux> 1        # only clocks with events
node <workbook>/06-fpga/13-linux/sim/11-regs-at.mjs <path to soft-fpga-riscv-linux> 0 idle   # stop while it sleeps
make -C <path to soft-fpga-riscv-linux> wasm-test                                          # the public repository's tests
```

`11-regs-at.mjs` is a rewrite of rules 1 and 2 of its own (it does not call the page's `regs-panel.js`), and it does the following.

- First it reads the register window and follows every writeback after that, keeping the "true values" (it reads the ring without breaks with `sim/09-trace-lib.mjs` of 13-9)
- It sends `ls /`, stops the ring after running 2 million clocks, and takes a snapshot
- At 11 points in the stopped ring it rebuilds x1 to x31 by rules 1 and 2, and prints how many registers were known from the record and from the snapshot, and whether the known values match the true values

```text
mode 0: ring 16384 x 17 words = 1114112 bytes, window 89 regs
frozen at clock 339328446, ring spans 16384 clocks, snapshot on the last sample
writebacks in the ring: 3995, registers written at least once: 31 of 31
T=-    0 (clock 339328446): from ring 31, from snapshot  0, unknown  0, wrong 0
T=- 4000 (clock 339324446): from ring 31, from snapshot  0, unknown  0, wrong 0
T=-12000 (clock 339316446): from ring 31, from snapshot  0, unknown  0, wrong 0
T=-14000 (clock 339314446): from ring 29, from snapshot  0, unknown  2, wrong 0
T=-16000 (clock 339312446): from ring 24, from snapshot  0, unknown  7, wrong 0
T=-16300 (clock 339312146): from ring 12, from snapshot  0, unknown 19, wrong 0
T=-16383 (clock 339312063): from ring  0, from snapshot  0, unknown 31, wrong 0
window read twice while running: same true, clock moved 0
PASS
```

(7 of the 11 lines are shown.)

## What the results show

| Where it stopped | Record | Clocks in the ring | Writebacks | 12 000 samples before the last | 16 000 samples before | Oldest sample |
| --- | --- | --- | --- | --- | --- | --- |
| in the middle of `ls /` | every clock | 16 384 | 3 995 | all 31 from the record | 24 from the record, 7 `?` | 31 `?` |
| in the middle of `ls /` | only clocks with events | 30 991 | 9 637 | 24 from the record, 7 `?` | 22 from the record, 9 `?` | 1 from the record, 30 `?` |
| while sleeping (`wfi`) | every clock | 16 384 | 0 | all 31 from the snapshot | all 31 from the snapshot | all 31 from the snapshot |

- **Stopped while running, almost everything is decided by the record alone**. In the ring from the middle of `ls /`, all 31 registers had been written at least once. The kernel saves and restores all registers on entering and leaving a trap (289 instructions for `getpid` in 13-10), so if the ring includes one return from a trap, everything has been written. At points after that the snapshot is not needed
- **`?` appears at the old end of the ring**. At points before a register was ever written, rule 1 cannot be used, and since it is written later, rule 2 cannot either. With the every-clock record, `?` grows little by little over the oldest 2 000 to 4 000 samples
- **Stopped while sleeping, everything is decided by the snapshot**. The 16384 clocks stopped in `wfi` have not a single writeback, and every point has the same values as the snapshot
- The known values all matched the true values at the 33 points of the 3 cases (`wrong 0`)
- Reading the register window twice in a row gave the same values for all 89, and the model's clock count did not change before and after the reads

`make wasm-test` of the public repository (`sim/wasm/test-la.mjs`) checks the same thing more widely, following the page's rules. Today all 89 items passed.

| What it checks | Today's result |
| --- | --- |
| the disassembler reads 32 known codes (the `Asm` row and the instruction at the head of the panel) | passed |
| stopping 12 times at different places, the last writeback values match the register window (31 registers each time) | passed all 12 times |
| running after the stop, the snapshot stays the one taken at the stop | passed all 12 times |
| the clock of the snapshot is the same as the clock of the last sample | passed all 12 times |
| the snapshot at the trigger firing matches the writes before the firing (31 registers). The 3 registers not written after the firing match the snapshot at the stop | passed |
| the break mark is only on the sample after resuming | passed |
| stopping with "only clocks with events" also matches (6 times, including 4 where the snapshot came after the last sample) | passed all 6 times |
| 2000 samples of "only clocks with events" cover 4600 clocks, and every sample has a reason it was recorded | passed |

## Values to check

The Wasm model of fd1efd5 of the public repository (mmRISC-2 Rev.02-4-gc9587f7) was run in Node 24, starting from the save file `mmrisc2-67c16bf6.state.gz` (2026-11-11).

| What to look at | Value | Kind |
| --- | --- | --- |
| ring size | 16384 samples × 17 words = 1 114 112 bytes | checked by running |
| with x1 to x31 added every clock | 79 words, 5 177 344 bytes (4.6 times) | calculated value |
| number of values in the register window | 89 (32 x, 32 f, 25 CSR) | checked by running |
| writebacks in the ring from the middle of `ls /` | 3 995 (24% of 16384 clocks). All 31 registers are written at least once | checked by running |
| up to 12 000 samples back | all 31 known (every-clock record) | checked by running |
| oldest sample | all 31 `?` | checked by running |
| length of the "only clocks with events" ring | 30 991 clocks (1.9 times), 9 637 writebacks | checked by running |
| ring while sleeping | 0 writebacks. At every point all 31 from the snapshot | checked by running |
| errors in the rebuilt values | 0 at 33 points | checked by running |
| clocks advanced when reading the register window | 0 | checked by running |
| tests of the public repository | all 89 items pass (`ALL PASS`) | checked by running |
| pressing a row of the trap record puts the panel at that point, with all 32 of x0 to x31 known | on the public page | checked in the browser on 2026-10-30 |

- The "only clocks with events" ring is only 1.9 times longer because it was stopped while the `ls` child was running, with few waiting clocks. Over the whole of `ls /` it is 3.22 times on average (13-10)

## Verification by simulation

`sim/11-regs-at.mjs` in 3 cases and `make wasm-test` of the public repository were run on the model made by `make wasm` from fd1efd5 (Node 24.14, 2026-11-11).

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| ring size and number of window values | 1 114 112 bytes, 89 | the same | Agrees |
| with everything added every clock | 79 words, 4.6 times | 17 + 31 × 2 = 79, 16384 × 79 × 4 = 5 177 344, 79 ÷ 17 = 4.65 | Agrees (calculation) |
| share of writebacks | 24% | 3 995 ÷ 16 384 = 24.4% | Agrees (calculation) |
| counts in the table of "What you can read" | as in the 3 rows | the same (`from ring`, `from snapshot`, `unknown`) | Agrees |
| rebuilt values | 0 errors | `wrong 0` and `PASS` in all 3 cases | Agrees |
| the window does not move the clock | 0 clocks advanced | `clock moved 0`, same in 2 reads | Agrees |
| tests of the public repository | 89 items | 89 lines of `PASS`, `ALL PASS` | Agrees |
| rules using the break mark and the snapshot at the firing | as in the text | `11-regs-at.mjs` does not use them (it stops once). Checked by items of `make wasm-test` | Agrees (public repository's tests) |
| procedure in the browser (cursor, yellow boxes, trap record) | as in the procedure | needs a browser. The check of 2026-10-30 is quoted | out of scope |
| the page's `regs-panel.js` itself | — | it is a screen component, so it was not run in Node. The rules were rewritten and checked | out of scope |

## Sources

Original work.

- Register panel (`web/regs-panel.js`), harness (`sim/wasm/harness.cpp`), register window (`cores/mmrisc2/tb_mmrisc2.sv`) and tests (`sim/wasm/test-la.mjs`): [tommie-jp/soft-fpga-riscv-linux](https://github.com/tommie-jp/soft-fpga-riscv-linux) (Apache-2.0). The public page is <https://tommie-jp.github.io/soft-fpga-riscv-linux/>
- Logic Analyzer screen and ring (`rtlscope_ring.h`): rtlscope of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT)
- CPU RTL: [mmRISC-2](https://github.com/munetomo-maruyama/mmRISC-2) (Munetomo Maruyama, Apache-2.0). The Linux kernel running is GPL-2.0, OpenSBI BSD-2-Clause, BusyBox GPL-2.0
- Register names and CSRs: [The RISC-V Instruction Set Manual](https://github.com/riscv/riscv-isa-manual) (names of the calling convention in Volume I, CSRs in Volume II)
