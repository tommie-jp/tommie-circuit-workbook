---
book: fpga
chapter: 4
id: 4-14
title: A signal an instruction emulator does not have — counting T states
tier: 200
source: 自作
board: —
device: WEB
ja: bf56ee703f4f85588038a66a5eca3497a772e42b
---

# 4-14 A signal an instruction emulator does not have — counting T states

This exercise has no wiring diagram and no Analog Discovery 3 figure. It runs inside the browser, so there is nothing to build.

One 8080 instruction is split into several machine cycles (M1, M2 …), and each machine cycle consists of 3–5 T states.
A T state is one clock period; with the 8080 at 2 MHz, 1 T is 0.5 µs (calculated value).

An instruction emulator counts time by adding the T-state count from the data sheet table each time it executes an instruction.
It only adds numbers from the table, so behavior that differs from the table cannot happen.
06-8080 of soft-fpga runs the RTL (vm80a) clock by clock, so the T states are **values you only know by counting**.
In this exercise you count the T states of each instruction in soft-fpga and compare them with the data sheet values.

## How to count

T states are counted by dividing at `SYNC`, seen in 4-12.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/04-soft-fpga-web/plantuml/14-count-t-states.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"

start
:place machine code in RAM from 0000\n(sim_poke);
repeat
  :step() once (1 period of clk);
  if (SYNC 0 → 1 ?) then (yes)
    :a machine cycle has started\nnote the status;
    if (M1 bit (D5) of status is 1 ?) then (yes)
      :end of the previous instruction\nT = (current step number − step number of the previous M1) ÷ 2;
    endif
  endif
repeat while (until back at 0000)
stop
@enduml
```

</details>

- The rising edge of `SYNC` is the head of a machine cycle. If the M1 bit is set in the status at that head, a new instruction is being fetched
- From the head of one M1 to the head of the next M1 is one instruction. The number of `step()` calls between them divided by 2 is the T-state count. vm80a runs `clk` split into 2 phases, `f1` and `f2`, so 1 T is 2 periods of `clk`
- The number of times `SYNC` rises in between is the number of machine cycles

This procedure is written in the `count` mode of `probe8080.cpp`, the observation program of 4-12. The soft-fpga tests (`examples/06-8080/tests/timing/`) also divide at the rising edges of `SYNC` in the ring buffer in the same way.

## The program to count

Place the following machine code from 0000. Counting ends when the final `RZ` returns to 0000.

| Address | Bytes | Instruction | Address | Bytes | Instruction |
| --- | --- | --- | --- | --- | --- |
| 0000 | 31 00 80 | `LXI SP,8000h` | 001B | E3 | `XTHL` |
| 0003 | 00 | `NOP` | 001C | C1 | `POP B` |
| 0004 | 41 | `MOV B,C` | 001D | 09 | `DAD B` |
| 0005 | 3E 55 | `MVI A,55h` | 001E | 21 80 00 | `LXI H,0080h` |
| 0007 | 21 80 00 | `LXI H,0080h` | 0021 | 34 | `INR M` |
| 000A | 80 | `ADD B` | 0022 | 32 81 00 | `STA 0081h` |
| 000B | 3C | `INR A` | 0025 | 3A 81 00 | `LDA 0081h` |
| 000C | 3D | `DCR A` | 0028 | CD 40 00 | `CALL 0040h` |
| 000D | 7E | `MOV A,M` | 002B | AF | `XRA A` (sets Z = 1) |
| 000E | 77 | `MOV M,A` | 002C | C4 40 00 | `CNZ 0040h` (not taken) |
| 000F | EB | `XCHG` | 002F | CC 40 00 | `CZ 0040h` (taken) |
| 0010 | DB 40 | `IN 40h` | 0032 | C0 | `RNZ` (does not return) |
| 0012 | D3 40 | `OUT 40h` | 0033 | C8 | `RZ` (returns, to the 0000 on the stack) |
| 0014 | 2A 80 00 | `LHLD 0080h` | 0034–003F | 00 | `NOP` (padding) |
| 0017 | 22 80 00 | `SHLD 0080h` | 0040 | C9 | `RET` |
| 001A | C5 | `PUSH B` | | | |

- Port 40h is a port the soft-fpga harness does nothing with. `IN 40h` reads FF
- `LXI H,0080h` is placed again before `INR M` because `XTHL` and `DAD B` change HL, and `INR M` must not rewrite the machine code

## Procedure

Build `probe8080` with the procedure of 4-12, then pass it the bytes above in a row.

```bash
# bash on WSL2
cd examples/06-8080
P="31 00 80 00 41 3E 55 21 80 00 80 3C 3D 7E 77 EB DB 40 D3 40 2A 80 00 22 80 00 \
C5 E3 C1 09 21 80 00 34 32 81 00 3A 81 00 CD 40 00 AF C4 40 00 CC 40 00 C0 C8"
PAD=$(printf '00 %.0s' $(seq 12))   # NOPs at 0034-003F
./build/probe8080 count $P $PAD C9
```

One line per instruction prints the address, the opcode, the T-state count and the status of each machine cycle.

In the browser, show the `pin_SYNC` and `T` lanes on the Logic Analyzer of [06-8080](https://tommie-jp.github.io/soft-fpga/06-8080/) and read the length of the M-CYC bands against the T scale.
On the screen stopped by the trigger of 4-12 (On I/O), too, OUT is seen split into 4 + 3 + 3 T.

## What the screen should show

The single instruction `PUSH B` is drawn with the `logic` fence: 24 samples captured on the PC, on a scale that assumes 1 T = 1 ms.
`T` is the number of the T state within the machine cycle, the same as the `t_state` lane of soft-fpga.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/04-soft-fpga-web/logic/14-count-t-states.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 PUSH B is 5 + 3 + 3 = 11 T, WR_N low twice
device: generic
window: 12ms
signals:
  CLK: dio0 clock 2kHz
  SYNC: dio1 edges 0s=1 1ms=0 5ms=1 6ms=0 8ms=1 9ms=0 11ms=1
  DBIN: dio2 edges 0s=0 1ms=1 2ms=0
  WR_N: dio3 edges 0s=1 6.5ms=0 7.5ms=1 9.5ms=0 10.5ms=1
  TS: dio4..dio6 counter on CLK rising sequence 1 1 2 2 3 3 4 4 5 5 1 1 2 2 3 3 1 1 2 2 3 3 1 1
buses:
  T: TS2..TS0 dec
cursors: [0ms, 11ms]
trigger: SYNC rising at 5ms
```

</details>

| Time (ms) | Machine cycle | status | What it does |
| --- | --- | --- | --- |
| 0–5 | M1 (5 T) | A2 | fetches opcode C5 (DBIN = 1 at 1–2 ms). It is 5 T because SP is decremented by 1 after the fetch (Intel manual) |
| 5–8 | M2 (3 T) | 04 | writes B to the stack (SP − 1). WR_N = 0 at 6.5–7.5 ms |
| 8–11 | M3 (3 T) | 04 | writes C to the stack (SP − 2). WR_N = 0 at 9.5–10.5 ms |
| 11– | next M1 | A2 | the next instruction (`XTHL`) |

- X1 (0 ms) and X2 (11 ms) are 2 rising edges of `SYNC` at M1. ΔX (Δ, delta) = 11 ms corresponds to 11 T
- `SYNC` rises 3 times: 3 machine cycles
- Only M1 is long, at 5 T. The 8080's M1 is 4 T or 5 T, and `PUSH`, `CALL`, conditional `RET` and others use 5 T

## Values to check

06-8080 of soft-fpga (`19c032a`) was built for the PC with Verilator 5.042, and the program above was counted with `probe8080 count`. It was counted again on `ac6b663` (2026-10-13), and the table below and the values of the port 30h counter were all the same (the 06-8080 harness and RTL did not change in between).
The data sheet values are from the instruction table of Intel's 8080A data sheet (T-state counts and machine cycle counts).

| Instruction | Data sheet T | Counted T | Data sheet M | Counted SYNCs | Counted status sequence |
| --- | --- | --- | --- | --- | --- |
| `NOP` | 4 | 4 | 1 | 1 | A2 |
| `MOV B,C` | 5 | 5 | 1 | 1 | A2 |
| `MVI A,55h` | 7 | 7 | 2 | 2 | A2,82 |
| `LXI H,0080h` | 10 | 10 | 3 | 3 | A2,82,82 |
| `ADD B` | 4 | 4 | 1 | 1 | A2 |
| `INR A` / `DCR A` | 5 | 5 | 1 | 1 | A2 |
| `MOV A,M` | 7 | 7 | 2 | 2 | A2,82 |
| `MOV M,A` | 7 | 7 | 2 | 2 | A2,00 |
| `XCHG` | 4 | 4 | 1 | 1 | A2 |
| `IN 40h` | 10 | 10 | 3 | 3 | A2,82,42 |
| `OUT 40h` | 10 | 10 | 3 | 3 | A2,82,10 |
| `LHLD 0080h` | 16 | 16 | 5 | 5 | A2,82,82,82,82 |
| `SHLD 0080h` | 16 | 16 | 5 | 5 | A2,82,82,00,00 |
| `PUSH B` | 11 | 11 | 3 | 3 | A2,04,04 |
| `XTHL` | 18 | 18 | 5 | 5 | A2,86,86,04,04 |
| `POP B` | 10 | 10 | 3 | 3 | A2,86,86 |
| `DAD B` | 10 | 10 | 3 | **1** | A2 |
| `INR M` | 10 | 10 | 3 | 3 | A2,82,00 |
| `STA 0081h` | 13 | 13 | 4 | 4 | A2,82,82,00 |
| `LDA 0081h` | 13 | 13 | 4 | 4 | A2,82,82,82 |
| `CALL 0040h` | 17 | 17 | 5 | 5 | A2,82,82,04,04 |
| `RET` | 10 | 10 | 3 | 3 | A2,86,86 |
| `XRA A` | 4 | 4 | 1 | 1 | A2 |
| `CNZ` (not taken) / `CZ` (taken) | 11 / 17 | 11 / 17 | 3 / 5 | 3 / 5 | A2,82,82 / A2,82,82,04,04 |
| `RNZ` (no return) / `RZ` (returns) | 5 / 11 | 5 / 11 | 1 / 3 | 1 / 3 | A2 / A2,86,86 |

- The T-state counts of every instruction in the table agreed with the data sheet (checked by running it)
- **Only `DAD B` raises `SYNC` just once.** The data sheet gives 3 machine cycles (4 + 3 + 3 T), but vm80a outputs no `SYNC` in the last 2, so the 10 T look like one machine cycle. The total of T states is the same, so the difference is invisible to the way an instruction emulator counts
- The length of M1 was also measured from the interval of `SYNC`. The M1 of `PUSH B`, `CALL`, `CNZ`, `CZ`, `RNZ` and `RZ` is 5 T; the others are 4 T. The 11 T of `CNZ` not taken is 5 + 3 + 3 T, and the 5 T of `RNZ` without return is M1 alone
- `XTHL` is 4 + 3 + 3 + 3 + 5 T; its last machine cycle (the second stack write) is 5 T

### The harness counter (port 30h)

The soft-fpga harness has a counter that instructions can read. `OUT 30h` resets it to 0, and `IN 30h` reads the value (the upper bytes with `IN 31h`–`33h`).
This counter increments with `cycle_count++` inside `step()` of `harness.cpp`. **It counts `clk` periods, so it increases by 2 per T.**

It was checked with the following machine code. Between the 2 `IN 30h` are `IN 30h` (10 T) + `STA` (13 T) + 10 `NOP`s (40 T) = 63 T (calculated value).

```bash
# bash on WSL2
./build/probe8080 count 31 00 80 D3 30 DB 30 32 80 00 \
  00 00 00 00 00 00 00 00 00 00 DB 30 32 81 00 C3 19 00
```

| Where to look | Value | Kind |
| --- | --- | --- |
| first `IN 30h` (RAM 0080) | 12h = 18 | checked by running it |
| second `IN 30h` (RAM 0081) | 90h = 144 | checked by running it |
| difference | 126 = 63 T × 2 | checked by running it |

When measuring T states with the counter, divide the value read by 2.

## Verification by simulation (including items out of scope)

As in 4-12, 06-8080 of soft-fpga ac6b663 was built for the PC with Verilator 5.042, and the byte string of the text was counted again with `probe8080 count`
(`count` of `sim/12-8080-cpm-io-bus-probe.cpp`; the 24 samples of Fig. 1 come from `sim/14-count-t-states-push-trace.cpp`). The browser screen (the `pin_SYNC` and `T` lanes) was not run.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| T-state count of each instruction | as in the 25 rows of the table (agrees with the data sheet) | all rows match (`NOP` 4, `LHLD` 16, `XTHL` 18, `CALL` 17, `CNZ` 11 / `CZ` 17, `RNZ` 5 / `RZ` 11, and so on) | Agrees |
| status sequence per machine cycle | "Counted status sequence" of the table | all rows match | Agrees |
| SYNC count of `DAD B` | 1 (the data sheet gives 3) | status is only `A2`. The 10 T look like one cycle | Agrees |
| 11 T and status of `PUSH B` | A2, 04, 04 | the same | Agrees |
| the 24 samples of Fig. 1 (`PUSH B`) | SYNC at 0, 5, 8, 11 ms; DBIN at 1–2 ms; WR_N at 6.5–7.5 and 9.5–10.5 ms; T is 1 1 2 2 3 3 4 4 5 5 1 1 2 2 3 3 1 1 2 2 3 3 1 1 | all samples match (addresses SP − 1 = 7FFF, SP − 2 = 7FFE) | Agrees |
| `IN 30h` counter | 12h = 18, 90h = 144, difference 126 | RAM 0080 = 12, 0081 = 90 | Agrees |
| difference 126 = 63 T × 2 | calculated value | (10 + 13 + 40) × 2 = 126 | Agrees |
| reading the M-CYC bands in the browser | screen operation | needs a browser | Out of scope |

## Sources

Original work. The example and the RTL are `examples/06-8080` of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga)
(the RTL is the submodule `verilog/vm80a` = [1801BM1/vm80a](https://github.com/1801BM1/vm80a)).
The way to divide T states follows `examples/06-8080/tests/` and `docs/06-8080/26-Vitestタイミングテスト.md` of the same repository; the counter follows `cxx/harness.cpp` and `docs/06-8080/20-サイクルカウンタ.md`.
The T-state and machine cycle counts of the instructions and the status bits are from Intel's 8080A data sheet and the Intel 8080 Microcomputer Systems User's Manual (1975).
