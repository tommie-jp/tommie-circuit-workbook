---
book: fpga
chapter: 14
id: 14-13
title: Testing the CPU — instruction tests, boot tests, comparison with SIMH
tier: 300
source: 自作 (道具と試験の枠は tommie-jp/soft-fpga、MIT。CPU の RTL と命令の試験は Brad Parker の cpus-pdp11 で、ライセンスの記載は無く著作権の表示だけがある。診断のプログラムは DEC の MAINDEC、比べる相手は SIMH (MIT 形式のライセンス)。動いているのは UNIX 第 6 版で、Caldera が 2002 年に出した BSD 形式のライセンスで公開されている。どれもこの題には写さない)
board: —
device: SIM
ja: fe765a2c330e50fc31231884bebab33397141b01
---

# 14-13 Testing the CPU — instruction tests, boot tests, comparison with SIMH

This exercise has no wiring diagram, no Analog Discovery 3 and no oscilloscope figure. It runs inside the PC and nothing is built, so there is nothing to wire.

> [!NOTE]
> The numbers in this exercise were taken by checking out 391e29d of soft-fpga in a separate place and rebuilding the PC model (2026-11-22, Verilator 5.042, g++ 13.3, Node 24.14, SIMH V3.8-1).
> The UNIX scenario tests used the public page's disk. The instruction tests and some of the diagnostics were run on a copy with one line added to the harness (the tables say which numbers come from which).
> The browser screen tests (Playwright) were not run. It has not been run on a real FPGA board.

The core of this chapter is ready-made RTL, not something written here. In Chapter 11 tests were added while building the CPU one instruction at a time, but here the question is to check from outside whether "the finished CPU is right".
[soft-fpga](https://github.com/tommie-jp/soft-fpga) has tests for that in 5 layers. This exercise runs the 5 on today's version and puts the results in tables.

Running them showed that 2 of the 5 did not test a single CPU instruction even though they reported a pass.
The instruction test and diagnostic modes said "it stopped, so it passed" without running the program they were given. Even a program that never stops passes.
The subject of this exercise is less the test results than **the procedure for checking whether a test really tests**.

## The 5 layers of tests

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/14-unix-v6/plantuml/13-cpu-tests.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The 5 layers of tests — lower is smaller and faster; higher is broader and does not say what is wrong

rectangle "5. Signal tests (vitest)\nboot UNIX on the Wasm model, read the ring and registers. 7 files, 378 cases" as L5 #E3F2FD
rectangle "4. UNIX scenarios (--v6-script)\nboot UNIX, send characters, wait for the reply. 13 scripts" as L4 #E3F2FD
rectangle "3. MAINDEC diagnostics (--diag)\ndiagnostic programs DEC made for the PDP-11/34. 5 programs" as L3 #FFF8E1
rectangle "2. Instruction tests (--run-test)\nsmall programs that come with the core. Run until HALT. 18 programs" as L2 #FFF8E1
rectangle "1. Verilator lint\nchecks the RTL's syntax and style" as L1 #E6F4EA
rectangle "SIMH\na PDP-11 simulator made\nby someone else. The reference" as SIMH #FFFFFF

L1 -up-> L2
L2 -up-> L3
L3 -up-> L4
L4 -up-> L5
SIMH -left-> L2 : compare where they stop
SIMH -left-> L3 : compare the characters printed
@enduml
```

</details>

- The 2 yellow ones are the layers that did not run the program in today's version
- 4 and 5 run the whole of UNIX. If the CPU has an error, the kernel or a command trips somewhere. But where it trips is far from where the error is
- [SIMH](https://github.com/simh/simh) is a PDP-11 simulator written separately from the RTL. The same program is put into both to see whether the results are the same

## Procedure

You need Verilator (version 5), g++, Node (22 or later) and the SIMH PDP-11 (`pdp11`; on Debian and Ubuntu `apt install simh`).

```bash
# bash on WSL2
git clone --recurse-submodules https://github.com/tommie-jp/soft-fpga.git
cd soft-fpga
bash scripts/build-host-09.sh          # builds the PC model pdp11_sim (about 16 seconds)
bash scripts/test-pdp11-basic.sh       # 2. instruction tests
bash scripts/test-pdp11-diags.sh       # 3. MAINDEC diagnostics
curl -LO https://tommie-jp.github.io/soft-fpga/examples/09-pdp11/web/disk/unix_v6_rk05.dsk
IDEIMAGE=$PWD/unix_v6_rk05.dsk bash scripts/test-pdp11-v6.sh    # 4. UNIX scenarios (about 2 min 20 s)
(cd examples/09-pdp11/tests && npm install && npx vitest run)     # 5. signal tests (about 26 seconds)
bash <workbook>/06-fpga/14-unix-v6/sim/13-halt-pc.sh .              # compare the instruction tests with SIMH
```

`13-halt-pc.sh` runs the 18 instruction tests and one program that never stops, on both the RTL model and SIMH, from address 0500 (octal). It lists the PC when each stops at HALT and compares them.
The program that never stops is the single word `br .` (an instruction that jumps to itself, 000777), and timing out on both is correct.

## What the results show

### What "all 19 passed" really means

`test-pdp11-basic.sh` finishes in 0.3 seconds and says `PASS=19 FAIL=0 SKIP=2`. The pass rule is "pass if it stops at HALT, fail if it does not stop in 50 million clocks".
But reading the output one by one, all 18 stop at the same place.

```text
[pdp11] HALT at pc=000002  t=18800
[pdp11] PASS
```

`test0`, with only 3 words, and `test1`, with 30, cannot stop at the same address at the same time. Putting them side by side with SIMH using `13-halt-pc.sh` shows the disagreement clearly.

| Test | Words | RTL (public version) | SIMH | RTL (copy with one line added) |
| --- | --- | --- | --- | --- |
| `test0` | 3 | 000002 | 000506 | 000506 |
| `test1` | 30 | 000002 | 000550 | 000550 |
| `test5` | 25 | 000002 | 000562 | 000562 |
| `test8` | 29 | 000002 | 000002 | 000002 |
| `test13` (`mul`) | 11 | 000002 | 000526 | 000526 |
| `test17` (modes and `trap`) | 20 | 000002 | 000536 | 000536 |
| `br .` (never stops) | 1 | 000002 (reported as a pass) | timeout | timeout |
| the 18 plus `br .`, 19 in all | — | 1 same as SIMH | — | 19 same as SIMH |

The RTL of the public version stops at the HALT at address 0 whatever program it is given. Even `br .`, which should never stop, "passes". The program is not running.

The cause lies between the harness and the RTL. The harness writes the start address (`initial_pc`) to 0500 from C++ and then applies reset.
On the RTL side there is an `initial` statement that sets the same variable to the boot ROM address 173000. The Verilator model executes `initial` statements on the first `eval()`.
The harness writes before the first `eval()`, so the 0500 it wrote is overwritten with 173000. The CPU starts from the boot ROM, and in test mode there is no disk, so it ends up at the 0 (HALT) at address 0. The path it takes to get there has not been looked at.

To confirm, one line `top->eval();` was added before the line that writes the address in the harness of the checked-out copy (in 2 places, `--run-test` and `--diag`).
In the copy with the line added, `br .` times out after 14 seconds, and the 18 stop at the same addresses as SIMH. `test8` is a test of a row of `mov` instructions that target PC, and it stops at the HALT at address 0 on SIMH too.
Now, for the 18, it can be said that "the RTL and SIMH stop at the same address". The register contents were not compared (the harness does not print them).
The instructions the 18 use are about 15 kinds such as `mov`, `add`, `sub`, `cmp`, `inc`, `clr`, `bne`, `jsr`, `rts`, `rti`, `mul` and `trap`, a part of the PDP-11 instruction set.

### MAINDEC diagnostics

`test-pdp11-diags.sh` also "passes" all 5 in 0.1 seconds on the public version. The output of all 5 is `HALT #1 at pc=000002`, `after 18800 cycles`; they do not run, for the same reason as the instruction tests.
Running them on the copy with the line added, and running the same diagnostics on SIMH (with the bundled `.simh.script`), gives the following.

| Diagnostic | Contents | RTL (copy with one line added) | SIMH | Reading |
| --- | --- | --- | --- | --- |
| FKAAC0 | basic instructions of the 11/34 | `END PASS`, stops at 040002 (107,000 clocks) | `END PASS`, 040002 | same. Passed |
| FKACA0 | EIS (`mul`, `div`, `ash`, `ashc`) | `END PASS`, stops at 040002 (57,000 clocks) | `END PASS`, 040002 | same. Passed |
| FKTGC0 | runs instructions and I/O mixed | prints one `*` and stops at 040002 (2.4 million clocks) | prints one `*`, 040002 | same |
| FKABD0 | traps | prints the title and stops at 010626. `END PASS` does not appear | prints the title and stops at 013206 | stops at a different address |
| FKTHB0 | memory management | reports one error (`SR1 DID NOT READ ALL ZEROS`) then `END PASS #1` | keeps reporting many errors | the RTL fails one. SIMH cannot be used as a reference |

- For FKAAC0 and FKACA0 the RTL prints the pass the diagnostic defines (`END PASS`) and stops at the same address as SIMH. The basic instructions and EIS passed DEC's diagnostics
- On FKABD0 the RTL stops earlier than SIMH. The SIMH-side script rewrites the 14 words at addresses 013172–013224 of the diagnostic to 0 and stops there. The `.mem` given to the RTL does not have that rewrite. Why the RTL stopped at a HALT before 010626 has not been looked into
- `SR1` in FKTHB0 is one of the MMU status registers. Whether it is a part UNIX V6 does not use has not been checked. V6 runs as shown in 14-8
- Even after the line is added, the harness says all 5 "pass". Stopping without `END PASS` like FKABD0, or reporting an error like FKTHB0, still passes. The diagnostic mode needs its pass rule fixed too

### EIS is there, the FPU is not

The core has the EIS (extended instruction set) `mul`, `div`, `ash` and `ashc`. The RTL contains a sequential multiplier, divider and shifter.
Two things confirmed it, those above: `test13`, which uses `mul` twice, stops at the same address as SIMH, and FKACA0 printed `END PASS`.
There is no FPU. The RTL's illegal-instruction decision traps every instruction whose top 4 bits are 17 (octal). This is why the `setd` at the start of a C program becomes a trap (14-11).

### UNIX scenarios

`--v6-script` boots UNIX, sends the characters of a script and waits for the reply. A script is a row of `wait`, `send`, `expect` and `timeout`, and it fails if the characters of an `expect` do not appear in time.
The 13 scripts test, one each, `ls`; `cat` and `grep`; `wc` and `sort`; file operations; `ed`; `diff` and `tr`; `who` and `ps`; `as`; `db`; `ptrace`; system calls; fast input; and `cc`.
On the public page's disk all 13 passed, taking 2 minutes 17 seconds. Each test runs on a copy of the disk, so the original disk is not rewritten.

Whether this layer really fails was also checked. Changing the last `expect` of `01-ls.v6` to characters that should never appear makes it fail in 14 seconds.

```text
[v6-script] TIMEOUT (#12) expect: NO-SUCH-STRING-zzz
[v6-script] FAIL (11/12 directives, t=42620167)
```

`cc-hello.v6` passes `printf("V6CC-%d\n", 6*7)` through `cc` and waits for `V6CC-42` to appear. It does not pass unless `c0`, `c1`, `c2`, `as` and `ld`, which `cc` calls in turn, all work.
soft-fpga found and fixed an error in the core by which `cc` died with a bus error on UNIX (the order of priority between MMU abort and bus error). This one script stands guard over that fix.
`expect` looks only at the output after the preceding `send` has been sent. If the output of an earlier command has the same characters, it does not match them.

### Signal tests

The fifth layer drives the Wasm model (the one used in 14-10 and 14-11) from [vitest](https://vitest.dev/). It boots UNIX and compares the ring (4-8) and register values with what is expected.

| File | Cases | What it looks at |
| --- | --- | --- |
| `signals/boot-signals` | 7 | PC, registers, PSW, MMU, ring during the boot |
| `trigger/trigger-expr` | 268 | parsing and evaluating expressions of the expression trigger (14-6) |
| `swtch/swtch-sswap` | 14 | before and after `aretu` in `swtch` (14-10) |
| `setd/setd-trap` | 17 | the SETD trap (14-11) |
| `ksym/ksym` | 16 | reading the kernel's symbol table |
| `v6fs/v6fs` | 32 | reading and writing the disk's file system |
| `la-label-tooltip` | 24 | names and descriptions of the Logic Analyzer rows |
| total | 378 | all passed in 26 seconds |

The ones that look at the CPU itself are the 38 cases of `boot-signals`, `swtch` and `setd`; the rest test parts on the screen side.
The `swtch` and `setd` tests hold the numbers of the tables of 14-10 and 14-11 (stopping addresses, pushed words, 1477 clocks) as their expected values. If the CPU's behavior changes by even one clock, they fail.

### lint

Running Verilator's lint with the options in soft-fpga's document (only the location of the core's RTL added) gives 3 warnings and ends in an error.
All 3 are `CASEINCOMPLETE` (a case statement has cases not written), in the core's register files for the terminal, the clock and the switches. The build script passes an option that silences this warning.

## Values to check

391e29d of soft-fpga was checked out and built (2026-11-22). "Copy" is the one with `top->eval();` added in 2 places in the harness.

| Item | Value | Kind |
| --- | --- | --- |
| `test-pdp11-basic.sh` (public version) | `PASS=19 FAIL=0 SKIP=2`, 0.3 s | checked by running |
| where the 18 stop on the public version | all 18 at PC = 000002, t = 18800 | checked by running |
| giving `br .` to the public version | reported as a pass (PC = 000002) | checked by running |
| giving `br .` to the copy | times out at 50 million clocks (14 s) | checked by running |
| PC where the 18 stop on the copy | all 18 the same as SIMH | checked by running |
| `test-pdp11-diags.sh` (public version) | `PASS=5 FAIL=0`, 0.1 s. All 5 at PC = 000002, 18800 clocks | checked by running |
| FKAAC0, FKACA0 (copy) | `END PASS`, stops at 040002. Same as SIMH | checked by running |
| FKABD0 (copy) | stops at 010626. SIMH at 013206 | checked by running. The reason is not checked |
| FKTHB0 (copy) | one error (`SR1 DID NOT READ ALL ZEROS`, 740,000 clocks) | checked by running. The reason is not checked |
| ROM test `sdiag` | prints `Hello world!` and passes (2285 clocks) | checked by running |
| the 13 UNIX scenarios | all 13 pass, 2 min 17 s | checked by running (public page's disk) |
| a scenario made to fail on purpose | fails (42.62 million clocks, 14 s) | checked by running |
| signal tests | all 378 cases in 7 files pass, 26 s | checked by running |
| lint | 3 `CASEINCOMPLETE` warnings | checked by running |
| build of the PC model | 16 s (two programs) | checked by running |
| browser screen tests (Playwright, 6 cases) | not run | not checked |
| whether the register contents of the 18 are the same as SIMH | not compared | not checked |
| interrupt and terminal tests (`inttest`, `ttytest`) | the script skips them. On the copy they did not stop in 60 seconds | not checked |

## Verification by simulation

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| instruction test table (public version) | of 19, 1 is the same as SIMH (`test8`) | `13-halt-pc.sh` gives `same=1 different=18` | Agrees |
| instruction test table (copy) | all 19 the same as SIMH | `same=19 different=0` | Agrees |
| cause (the `initial` statement overwrites) | adding `top->eval();` makes it run | on the copy with it added, `br .` times out and the stopping addresses of the 18 changed | Agrees |
| the path from the boot ROM to the HALT at address 0 | not looked at | the waveform was not followed | Out of scope |
| diagnostics table | 5 rows | read and compared the RTL output and the SIMH output | Agrees |
| no FPU | every 17xxxx traps | read the RTL's illegal-instruction decision. Saw the `setd` trap in 14-11 | Agrees (read) |
| scenarios, signal tests, lint | as in the tables | same | Agrees |
| whether the public version's test results are the same without rebuilding | same | the prebuilt model already in the local repository also gives PC = 000002, t = 18800 | Agrees |

## Sources

Original work. The division into test layers follows soft-fpga's document [PDP-11 CPU test specification (in Japanese)](https://github.com/tommie-jp/soft-fpga/blob/main/docs/09-PDP11/40-cpu-%E3%83%86%E3%82%B9%E3%83%88%E8%A8%88%E7%94%BB.md). The results were taken again, and differ in places from the document's tables (every layer passes).

- Test framework, scenarios and signal tests: `scripts/` and [`examples/09-pdp11/tests`](https://github.com/tommie-jp/soft-fpga/tree/main/examples/09-pdp11/tests) of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT)
- CPU RTL and instruction tests ([`tests/basic`](https://github.com/lisper/cpus-pdp11/tree/master/tests/basic)), copies of the diagnostics ([`tests/diags`](https://github.com/lisper/cpus-pdp11/tree/master/tests/diags)): Brad Parker's [cpus-pdp11](https://github.com/lisper/cpus-pdp11). soft-fpga uses a modified [copy](https://github.com/tommie-jp/cpus-pdp11)
- Diagnostic programs: DEC's MAINDEC (FKAAC0, FKABD0, FKACA0, FKTHB0, FKTGC0 for the PDP-11/34)
- Compared with: the PDP-11 of [SIMH](https://github.com/simh/simh) (V3.8-1, Ubuntu package)
- The relation between `initial` statements and `eval()`: [the Verilator guide](https://veripool.org/guide/latest/)
