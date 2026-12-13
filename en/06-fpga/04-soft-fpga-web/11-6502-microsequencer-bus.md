---
book: fpga
chapter: 4
id: 4-11
title: Looking inside the 6502 — microsequencer and bus
tier: 200
source: 自作
board: —
device: WEB
ja: 25e30ce4c7db8f3fb3fdd8f421986fd6d8a010f8
---

# 4-11 Looking inside the 6502 — microsequencer and bus

This exercise has no wiring diagram and no Analog Discovery 3 figure. It runs inside the browser, so there is nothing to build.

The soft-fpga example `04-6502` runs an Apple-I on 6502 RTL.
The RTL is borrowed from others (`cpu_65c02.v`: Arlet Ottens's 6502 core, with 65C02 instructions added by David Banks and Ed Spittles).
This exercise reads and runs that RTL and counts **how many clocks one instruction takes and what appears on the bus in each clock**.

An instruction emulator finishes `LDA #$AA` in one function call and only adds the clock count from a table.
In an RTL simulation, the values of the address bus and the data bus are decided clock by clock, and the state inside the CPU (the current position of the microsequencer) is visible too.
This difference is what running a CPU in soft-fpga is for.

## The microsequencer

The core of `cpu_65c02.v` is a state machine with a 6-bit `state`.
Each way of specifying an address (addressing mode) has its own path through the states. There are 54 states (`ABS0` to `JMPIX2`).
Each state decides the address put out in that clock and the value passed to the ALU. This is the microsequencer.

The figure shows the paths taken by the 4 instructions run in this exercise.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/04-soft-fpga-web/plantuml/11-6502-microsequencer-bus.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"

state DECODE : the opcode reaches the CPU\n(sync = 1)
state FETCH : put out the address of the next opcode\nfinish the operation of the previous instruction
state ZP0 : put out the zero-page address\n(we = 1 for STA)
state JMP0 : receive the low byte of the target
state JMP1 : receive the high byte of the target\nand put out the target

[*] --> DECODE
DECODE --> FETCH : LDA #nn
DECODE --> ZP0 : STA zp / LDA zp
ZP0 --> FETCH
FETCH --> DECODE
DECODE --> JMP0 : JMP abs
JMP0 --> JMP1
JMP1 --> DECODE
@enduml
```

</details>

- One arrow is one clock. The number of arrows from DECODE back to DECODE is the clock count of that instruction
- `LDA #nn` is DECODE → FETCH → DECODE, 2 clocks. `STA zp` and `LDA zp` pass through ZP0, 3 clocks. `JMP abs` is also 3 clocks
- The state names and notes were taken from the order of the `parameter` list and the comments in `cpu_65c02.v`

## The program to run

9 bytes typed into the Woz Monitor. The same as example 3.2 of the soft-fpga design memo `docs/04-6502/53-…` (full file name under Sources).

| Address | Bytes | Instruction | Clocks in the data sheet |
| --- | --- | --- | --- |
| $0300 | A9 AA | `LDA #$AA` | 2 |
| $0302 | 85 10 | `STA $10` | 3 |
| $0304 | A5 10 | `LDA $10` | 3 |
| $0306 | 4C 00 03 | `JMP $0300` | 3 |

One loop is 2 + 3 + 3 + 3 = 11 clocks (calculated value).

## C++ — writing out the bus without changing the harness

Take the same values as the browser screen on a PC too.
Use soft-fpga's `examples/04-6502/cxx/harness.cpp` as it is and write only `main` yourself.
On each clock the harness packs `AB` (address), `DB` (data), `WE` and `SYNC` into Word0 of the ring buffer. The `main` below reads it and prints it with the state name.

```cpp
// Use 04-6502's harness.cpp as it is, type a program into the Woz Monitor, and print
// the bus (addr, data, we, sync) and the microsequencer state clock by clock.
#include <cstdint>
#include <cstdio>

extern "C" {
void      sim_init();
void      step();
void      send_key(uint8_t ch);
uint32_t* get_ring_ptr();
uint32_t  get_head();
int       get_ring_size();
uint8_t   get_state();
}

// the order of the parameter list in cpu_65c02.v (0 to 53)
static const char* NAME[] = {
    "ABS0", "ABS1", "ABSX0", "ABSX1", "ABSX2", "BRA0", "BRA1", "BRA2",
    "BRK0", "BRK1", "BRK2", "BRK3", "DECODE", "FETCH", "INDX0", "INDX1",
    "INDX2", "INDX3", "INDY0", "INDY1", "INDY2", "INDY3", "JMP0", "JMP1",
    "JMPI0", "JMPI1", "JSR0", "JSR1", "JSR2", "JSR3", "PULL0", "PULL1",
    "PULL2", "PUSH0", "PUSH1", "READ", "REG", "RTI0", "RTI1", "RTI2",
    "RTI3", "RTI4", "RTS0", "RTS1", "RTS2", "RTS3", "WRITE", "ZP0",
    "ZPX0", "ZPX1", "IND0", "JMPIX0", "JMPIX1", "JMPIX2"};

int main(int argc, char** argv) {
    const char* typed = argc > 1 ? argv[1] : "0300: A9 AA 85 10 A5 10 4C 00 03\r0300R\r";
    sim_init();
    for (const char* p = typed; *p; ++p) send_key((uint8_t)*p);
    for (int i = 0; i < 200000; ++i) step();  // run until typing is done and execution starts at 0300
    for (int i = 0; i < 1000 && get_state() != 22; ++i) step();  // advance to JMP0 (22), print from the next JMP1

    const uint32_t* ring = get_ring_ptr();
    const uint32_t  mask = (uint32_t)get_ring_size() - 1;
    for (int i = 0; i < 13; ++i) {
        step();
        const uint32_t w = ring[((get_head() - 1) & mask) * 2];  // Word0 = AB/DB/WE/SYNC
        printf("%2d addr=%04X data=%02X we=%u sync=%u state=%s\n", i, w & 0xFFFF,
               (w >> 16) & 0xFF, (w >> 24) & 1, (w >> 25) & 1, NAME[get_state()]);
    }
    return 0;
}
```

- With an argument, the typed string can be changed (INC and JSR in the table below were measured this way)
- After 200,000 clocks, where you are in the loop depends on the typing speed. So the program advances to the JMP0 state (number 22) before printing, aligning the start of the output on JMP1. So that a program without JMP does not hang, it gives up after 1000 clocks
- `get_state()` is a function the harness already has; it returns `o_state`, the observation output of `cpu_65c02.v`

## Procedure

### Seeing it in the browser

1. Open [04-6502](https://tommie-jp.github.io/soft-fpga/04-6502/). Apple-I (Woz Monitor + BASIC) is selected and the terminal shows `\`
2. Click the terminal, type `0300: A9 AA 85 10 A5 10 4C 00 03` and Enter, then type `0300R` and Enter
3. Press **Pause** to stop, then press **Step Inst** a few times. Each press advances to the next DECODE
4. The **State** field on the right stops at DECODE, and `PC` advances 0301 → 0303 → 0305 → 0307 → 0301
5. In the 4 lanes `addr` `data` `we` `sync` of the Logic Analyzer below, see the sequence of the 11-clock loop. The top lane `INSTR` cuts instruction boundaries at sync and shows the instruction names `LDA` `STA` `LDA` `JMP`. The `reset` lane and the `A` `X` `Y` `SP` lanes are hidden at first (press the tab above to show them)

### Counting on a PC

Get soft-fpga (0-2) and fetch the RTL submodule.

```bash
# bash on WSL2
git submodule update --init examples/04-6502/verilog/hoglet
```

Save the C++ above as `probe6502.cpp` and build it with the harness.
The `-Wno-…` list is the same as in soft-fpga's `examples/04-6502/CMakeLists.txt`.

```bash
# bash on WSL2
SRC=examples/04-6502
verilator --cc --exe --build -j 8 --top-module apple1_top --prefix Vapple1_top \
  -Wno-CASEX -Wno-CASEINCOMPLETE -Wno-WIDTHEXPAND -Wno-WIDTHTRUNC -Wno-CASEOVERLAP \
  $SRC/verilog/apple1_top.v $SRC/verilog/hoglet/cpu_65c02.v $SRC/verilog/hoglet/ALU.v \
  $SRC/cxx/harness.cpp probe6502.cpp -o probe6502
./obj_dir/probe6502
```

## What the screen should show

The 13 clocks taken on the PC are drawn with the `logic` fence.
The browser screen has no time unit, so the scale is provisional: 1 clock is taken as 1 ms.
Only the low 8 bits of the address are grouped into the bus (the high byte is 00 only in the clocks that put out $0010, and 03 otherwise).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/04-soft-fpga-web/logic/11-6502-microsequencer-bus.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 4 instructions in 11 clocks, sync at each opcode
device: generic
window: 13ms
signals:
  CLK: dio0 clock 1kHz
  SYNC: dio1 edges 0s=0 1ms=1 2ms=0 3ms=1 4ms=0 6ms=1 7ms=0 9ms=1 10ms=0 12ms=1
  WE: dio2 edges 0s=0 4ms=1 5ms=0
  A: dio3..dio10 counter on CLK rising sequence 0x00 0x01 0x02 0x03 0x10 0x04 0x05 0x10 0x06 0x07 0x08 0x00 0x01
  D: dio11..dio18 counter on CLK rising sequence 0x03 0xA9 0xAA 0x85 0xAA 0xAA 0xA5 0x10 0xAA 0x4C 0x00 0x03 0xA9
buses:
  addr: A7..A0 hex
  data: D7..D0 hex
cursors: [4.5ms, 8.5ms]
trigger: SYNC rising at 1ms
```

</details>

The state of each clock is given in a table outside the figure.

| Time (ms) | addr | data | we | sync | state | What it does |
| --- | --- | --- | --- | --- | --- | --- |
| 0 | $0300 | 03 | 0 | 0 | JMP1 | puts out the JMP target $0300. data is the contents of $0308 from the previous clock |
| 1 | $0301 | A9 | 0 | 1 | DECODE | the opcode A9 of `LDA #` arrives |
| 2 | $0302 | AA | 0 | 0 | FETCH | the immediate value AA arrives. Puts out the address of the next opcode |
| 3 | $0303 | 85 | 0 | 1 | DECODE | the opcode 85 of `STA zp` arrives |
| 4 | $0010 | AA | **1** | 0 | ZP0 | writes A (AA) to $0010 |
| 5 | $0304 | AA | 0 | 0 | FETCH | address of the next opcode |
| 6 | $0305 | A5 | 0 | 1 | DECODE | the opcode A5 of `LDA zp` |
| 7 | $0010 | 10 | 0 | 0 | ZP0 | puts out $0010 to read it. data is still the value of the previous clock (operand 10) |
| 8 | $0306 | **AA** | 0 | 0 | FETCH | the contents of $0010, AA, arrive here |
| 9 | $0307 | 4C | 0 | 1 | DECODE | the opcode 4C of `JMP` |
| 10 | $0308 | 00 | 0 | 0 | JMP0 | low byte of the target, 00 |
| 11 | $0300 | 03 | 0 | 0 | JMP1 | high byte of the target, 03. The next loop begins |
| 12 | $0301 | A9 | 0 | 1 | DECODE | `LDA #` of the second loop |

### How to read it

- **One instruction runs from one rising edge of sync to the next**. The intervals are 2, 3, 3 and 3 clocks. What data shows in the clock where sync rises is the opcode of that instruction
- **Read data arrives one clock late.** data = AA at X2 (8.5 ms) is the contents of the address $0010 put out one clock earlier (7 ms).
  This RTL assumes memory whose data comes in the clock after the address is put out (synchronous memory, the same as FPGA block RAM). The harness matches this and puts the contents of the previous address into `DB`
- **Write data comes out in the same clock.** At X1 (4.5 ms), addr = $0010, we = 1 and data = AA appear together
- A real 6502 sets SYNC to 1 in the clock that puts out the opcode address. In this record, sync rises one clock later (in the DECODE clock, when the opcode reaches the CPU). The address sequence ($0300, $0301, $0302, $0303, $0010 …) is the same as the real one

## Values to check

soft-fpga's 04-6502 (`ac6b663`, after the Logic Analyzer was replaced by RTLScopeLA) was built for the PC with Verilator 5.042 and run (2026-10-13; the sequence was the same as in the earlier version 19c032a).
In the browser, the public [04-6502](https://tommie-jp.github.io/soft-fpga/04-6502/) was opened in Playwright's Chromium (headless), the same program was typed in, and the ring buffer was read.
The two addr, data, we and sync sequences agreed over the 11 clocks of one loop.

| What to look at | Value | Kind |
| --- | --- | --- |
| Clocks per loop | 11 (2 + 3 + 3 + 3) | run and checked |
| Clocks with we = 1 | once per loop (ZP0 of STA, addr = $0010, data = AA) | run and checked |
| state in the clock where sync rises | always DECODE | run and checked |
| Where Step Inst stops | DECODE, PC = 0301 → 0303 → 0305 → 0307 → 0301 | run and checked (browser) |

Other instructions were counted with the same C++ by changing the typed string. Every clock count matches the data sheet.
However, **the sequence on the bus is not necessarily the same as the real chip**.

| Instruction | Clocks in the data sheet | Counted | Sequence on the bus (from the clock after the opcode) |
| --- | --- | --- | --- |
| `INC $10` | 5 | 5 | $0301 → read $0010 → read $0010 → write $0010 |
| `LDA $0200,X` (X = 1) | 4 | 4 | $0303 → $0304 → read $0201 |
| `LDA $02FF,X` (X = 1, crossing a page) | 5 | 5 | $0303 → $0304 → read $0200 → read $0300 |
| `JSR $0310` | 6 | 6 | $0301 → write $01FD → write $01FC → $0302 → $0302 |
| `RTS` | 6 | 6 | (reads $01FC and $01FD of the stack) |

- `LDA abs,X` crossing a page reads once more at the address before the high byte is fixed ($0200). This is the same behavior as a real NMOS 6502
- `INC` in this RTL is "read → read → write". An NMOS 6502 writes twice: "read → write the old value → write the new value"
- `JSR` also has the same 6 clocks in total, but it has no clock that reads the stack and puts out $0302 twice. The order differs from the real chip

An instruction emulator can count as far as the "Counted" column of the table. Which address appears in which clock becomes visible only by running the RTL.

## Verification by simulation (including items out of scope)

In `examples/04-6502` of soft-fpga ac6b663, the submodule `verilog/hoglet` (verilog-6502 at 03951de) was fetched, the example was built for the PC with Verilator 5.042,
and the C++ of the text (sim/11-6502-microsequencer-bus-tb.cpp) was run as it is. For the other instructions in the table, a short C++ of the same form (sim/11-6502-microsequencer-bus-probe.cpp)
printed from the clock where sync rose with `opcode` at `$03xx` up to the next sync. The browser screen (Step Inst, the `INSTR` lane) was not run.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| addr, data, we, sync and state of 13 clocks | the 13 rows of the per-clock table | all rows agree (state names too) | Agrees |
| Clocks per loop | 11 (2 + 3 + 3 + 3) | sync intervals 2, 3, 3, 3 | Agrees |
| Clocks with we = 1 | once per loop ($0010, AA, ZP0) | same | Agrees |
| Sequences of A, D, SYNC and WE in Fig. 1 | A: 00 01 02 03 10 04 05 10 06 07 08 00 01, sync at 1, 3, 6, 9 and 12 ms, we at 4 ms | same | Agrees |
| `INC $10` | 5 clocks. $0301 → read $0010 → read $0010 → write $0010 | 5 clocks. DECODE, ZP0, READ, WRITE (we = 1), FETCH | Agrees |
| `LDA $0200,X` (X = 1) | 4 clocks. $0303 → $0304 → read $0201 | 4 clocks. Same sequence | Agrees |
| `LDA $02FF,X` (X = 1) | 5 clocks. $0303 → $0304 → read $0200 → read $0300 | 5 clocks. Same sequence (ABSX2 is added) | Agrees |
| `JSR $0310` | 6 clocks. $0301 → write $01FD → write $01FC → $0302 → $0302 | 6 clocks. Same sequence (then $0310) | Agrees |
| `RTS` | 6 clocks. Reads $01FC and $01FD | 6 clocks. Reads $01FB, $01FC and $01FD, then $0312, $0303 | Agrees |
| Agreement of the browser screen with the PC, where Step Inst stops | screen operation | needs a browser | Not applicable |

The `RTS` row says "(reads $01FC and $01FD of the stack)". In fact it also reads $01FB once (a dummy read), so the wording of the text is incomplete, but the numbers do not disagree.

## Sources

Original work. The example and the RTL are `examples/04-6502` of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga)
(the RTL is the submodule `verilog/hoglet` = [tommie-jp/verilog-6502](https://github.com/tommie-jp/verilog-6502),
originally Arlet Ottens's [verilog-6502](https://github.com/Arlet/verilog-6502)).
The README of verilog-6502 states that it assumes synchronous memory.
Instruction clock counts and bus sequences: Appendix A of MOS Technology's MCS6500 Microcomputer Family Hardware Manual (1976).
How to use the screen: soft-fpga's `docs/04-6502/53-機械語入門.md`.
