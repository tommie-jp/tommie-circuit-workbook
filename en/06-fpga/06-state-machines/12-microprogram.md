---
book: fpga
chapter: 6
id: 6-12
title: A state machine made of a ROM — microprogramming
tier: 200
source: 自作
board: —
device: SIM
ja: 3a9c7064e878e7b09822f8538c619a02fe136ca5
---

# 6-12 A state machine made of a ROM — microprogramming

This exercise has no wiring diagram and no Analog Discovery 3 figure. It is checked only by simulation and synthesis on a PC, and there is nothing to build.

From 6-1 on, the state machines wrote the next state with a `case` statement. Synthesized, the `case` becomes a combinational circuit of gates.
The same job can be done by **just looking up a table**. Use "the present state and the inputs" as an address into a ROM, and store "the next state and the outputs" there.
The circuit is then only a ROM and a register, and changing the behavior means rewriting the ROM contents.

This exercise goes in two steps.

| Form | Address | One ROM word | Example |
| --- | --- | --- | --- |
| Single-table state machine (`seq_rom`) | {present state, input} | {next state, next output} | the 1011 detector of 6-4 (Moore machine) |
| Microprogram (`mul_uctl`) | microprogram counter `upc` | {control signals, branch kind, jump target} | the multiplier controller of 6-8 |

In the single-table form the ROM doubles for every extra input bit. A microprogram makes the address a counter that "moves to the next address",
and uses the inputs only to decide "jump or not". More inputs do not make the ROM bigger. The controllers of the large computers of the past (many models of the IBM System/360, for example) were built this way.

## Single-table state machine — detecting 1011

Write the arrows of Fig. 1 of 6-4 straight into a table. The address is {state 3 bits, `din`}, 4 bits, so 16 words. A word is {next state 3 bits, `detect` in the next state}, 4 bits.

| State | Address → word for `din` = 0 | Address → word for `din` = 1 |
| --- | --- | --- |
| S0 | 0 → `0` (S0) | 1 → `2` (S1) |
| S1 | 2 → `4` (S2) | 3 → `2` (S1) |
| S2 | 4 → `0` (S0) | 5 → `6` (S3) |
| S3 | 6 → `4` (S2) | 7 → `9` (S4, `detect` = 1) |
| S4 | 8 → `4` (S2) | 9 → `2` (S1) |
| 5, 6, 7 | 10 to 15 → `0` (S0) | |

`detect` goes into the ROM too, and is taken into a register together with the state. The `seq_moore` of 6-4 made `detect` from `st` with combinational logic; here the table already says, before the register, "is the next state S4?".
The output is not one clock late: it becomes 1 on the same clock as in `seq_moore`. It comes straight out of a flip-flop, so there are no glitches (6-4) either.

```verilog
module seq_rom (
    input        clk,
    input        rst,
    input        din,
    output reg   detect,
    output [2:0] state
);
    reg [3:0] rom [0:15];            // word = {next state (3 bits), detect in the next state}
    reg [2:0] st;

    initial begin                    // address = {present state, din}
        rom[ 0] = 4'h0;  rom[ 1] = 4'h2;   // S0: 0 → S0, 1 → S1
        rom[ 2] = 4'h4;  rom[ 3] = 4'h2;   // S1: 0 → S2, 1 → S1
        rom[ 4] = 4'h0;  rom[ 5] = 4'h6;   // S2: 0 → S0, 1 → S3
        rom[ 6] = 4'h4;  rom[ 7] = 4'h9;   // S3: 0 → S2, 1 → S4 (detect = 1)
        rom[ 8] = 4'h4;  rom[ 9] = 4'h2;   // S4: 0 → S2, 1 → S1
        rom[10] = 4'h0;  rom[11] = 4'h0;   // 5, 6, 7 are unused. Back to S0
        rom[12] = 4'h0;  rom[13] = 4'h0;
        rom[14] = 4'h0;  rom[15] = 4'h0;
    end

    wire [3:0] word = rom[{st, din}];

    always @(posedge clk)
        if (rst) begin st <= 3'd0;       detect <= 1'b0;    end
        else     begin st <= word[3:1];  detect <= word[0]; end

    assign state = st;
endmodule
```

- S0 is written at the addresses of the undefined states 5, 6 and 7 as well. In a table there is no "forgotten line": all 16 words must be filled (6-11)
- The ROM contents are filled in `initial`. On an FPGA they are synthesized as the contents at power-up (written the same way as the ROM of 5-26)

## Microprogram — the multiplier controller

The controller `mul_ctl` of 6-8 goes IDLE → LOAD → TEST → (ADD → TEST repeated) → DONE.
Most arrows are "next". It branches in only two places: IDLE (waiting for `start`) and TEST (looking at `zero`).
So the state number is used directly as the ROM address (`upc`), and one word (a micro-instruction) holds "the control signals to put out" and "how to pick the next address".

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/plantuml/12-microprogram.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 A microprogrammed controller, only an address counter and a ROM

rectangle "upc\n(3-bit register)" as UPC #E6F4EA
rectangle "micro-instruction ROM\n8 words × 8 bits" as ROM #FFF8E1
rectangle "jump or not\nNEXT / JUMP / WAIT / IFZ" as SEL #E6F4EA
rectangle "next address\njump target if jumping,\nelse upc + 1" as NXT #E6F4EA
rectangle "datapath (mul_dp of 6-8)" as DP #F3E5F5
rectangle "start from outside" as GO #FDECEA

UPC --> ROM : address
ROM --> DP : ld, add, done
ROM --> SEL : branch kind
ROM --> NXT : jump target
SEL --> NXT : jump / no jump
NXT --> UPC
DP --> SEL : zero
GO --> SEL : start
@enduml
```

</details>

| Address | Name | `ld` `add` `done` | Branch kind | Jump target | Meaning |
| --- | --- | --- | --- | --- | --- |
| 0 | IDLE | 0 0 0 | WAIT | 0 | stay at 0 while `start` is 0, go on when it is 1 |
| 1 | LOAD | 1 0 0 | NEXT | — | take in a and b, go on |
| 2 | TEST | 0 0 0 | IFZ | 4 | to 4 if the remainder is 0, else go on |
| 3 | ADD | 0 1 0 | JUMP | 2 | add once and go to 2 |
| 4 | DONE | 0 0 1 | JUMP | 0 | to 0 |

```verilog
module mul_uctl (
    input      clk,
    input      rst,
    input      start,
    input      zero,
    output     ld,
    output     add,
    output     done
);
    // micro-instruction = {ld, add, done, branch kind (2 bits), jump target (3 bits)}
    localparam [1:0] NEXT  = 2'd0,   // to the next address
                     JUMP  = 2'd1,   // to the jump target
                     WAIT  = 2'd2,   // to the jump target if start is 0, next if 1
                     IFZ   = 2'd3;   // to the jump target if zero is 1, next if 0

    reg [7:0] urom [0:7];
    reg [2:0] upc;                   // microprogram counter

    initial begin                    // ld add done | branch kind | jump target
        urom[0] = 8'b000_10_000;     // IDLE: WAIT. stay at 0 while start is 0
        urom[1] = 8'b100_00_000;     // LOAD: ld. NEXT
        urom[2] = 8'b000_11_100;     // TEST: IFZ. to 4 (DONE) if the remainder is 0
        urom[3] = 8'b010_01_010;     // ADD:  add. JUMP to 2 (TEST)
        urom[4] = 8'b001_01_000;     // DONE: done. JUMP to 0 (IDLE)
        urom[5] = 8'b000_01_000;     // 5, 6, 7 are unused. To 0
        urom[6] = 8'b000_01_000;
        urom[7] = 8'b000_01_000;
    end

    wire [7:0] ui   = urom[upc];
    wire [1:0] how  = ui[4:3];
    wire [2:0] dest = ui[2:0];
    reg        take;                 // jump or not

    always @(*)
        case (how)
            NEXT:    take = 1'b0;
            JUMP:    take = 1'b1;
            WAIT:    take = !start;
            IFZ:     take = zero;
        endcase

    always @(posedge clk)
        if (rst) upc <= 3'd0;
        else     upc <= take ? dest : upc + 3'd1;

    assign ld   = ui[7];
    assign add  = ui[6];
    assign done = ui[5];
endmodule
```

- The ports are the same as those of `mul_ctl` in 6-8. Pull out `mul_ctl`, plug this in, and the datapath `mul_dp` works unchanged
- To change the procedure, rewrite only the contents of `urom`. `upc` and the circuit that decides whether to jump stay the same. The instructions of the CPU in Chapter 11 have the same "advance the address, jump on a condition" form

## Test — comparing with the original circuits

The test `sim/12-microprogram-tb.v` checks three things. It compares against the original circuits in `sim/` of 6-4 and 6-8.

1. Feed the same 100,000 random bits to `seq_rom` and to `seq_moore` of 6-4, and compare `detect` and the state on every clock
2. Feed the same random `start` and `zero` for 100,000 clocks to `mul_uctl` and to `mul_ctl` of 6-8, and compare `ld` `add` `done`
3. Multiply all 65 536 pairs of 8 bits × 8 bits with `mul_uctl` and `mul_dp`, and check the product and the number of clocks from `start` to `done` (2b + 2, 6-8)

```bash
# bash on WSL2
iverilog -g2012 -o tb sim/12-microprogram.v sim/04-sequence-detector-moore.v \
  sim/08-datapath-multiplier-ctl.v sim/08-datapath-multiplier-dp.v sim/12-microprogram-tb.v && vvp -n tb
```

```text
seq_rom vs seq_moore: 100000 bits, detections 6299, mismatches 0
mul_uctl vs mul_ctl: 100000 clocks, mismatches 0
mul_uctl + mul_dp: 65536 products, wrong 0, clocks != 2b+2 0
PASS
```

There were 0 mismatches in every case. Both ROM circuits behave the same as the original `case` circuits on every clock.

## Simulated waveforms

`mul_uctl` and `mul_dp` multiply 5 × 3 (`sim/12-microprogram-wave-tb.v`). One clock is taken as 1 ms, a provisional scale.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/logic/12-microprogram.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 upc goes 0, 1, 2, 3, 2... and jumps to 4 on zero
device: generic
window: 15ms
signals:
  CLK: clock 1kHz
  START: edges 0s=0 1ms=1 2ms=0
  U: counter bits 3 on CLK rising sequence 0 0 1 2 3 2 3 2 3 2 4 0 0 0 0
  LD: edges 0s=0 2ms=1 3ms=0
  ADD: edges 0s=0 4ms=1 5ms=0 6ms=1 7ms=0 8ms=1 9ms=0
  ZERO: edges 0s=1 3ms=0 9ms=1
  DONE: edges 0s=0 10ms=1 11ms=0
  P: counter bits 4 on CLK rising sequence 0 0 0 0 0 5 5 10 10 15 15 15 15 15 15
buses:
  upc: U2 U1 U0 dec
  Product: P3..P0 dec
cursors: [2.5ms, 10.5ms]
trigger: CLK rising at 0s
```

</details>

- On the 1 ms `START`, `upc` moves from 0 to 1 (LOAD). X1 (2.5 ms) is LOAD, with `LD` at 1
- From 3 ms it goes back and forth between 2 (TEST) and 3 (ADD) three times, and the product grows by 5 on each `ADD`
- At the TEST at 9 ms `ZERO` is 1, so `upc` jumps to 4 (DONE) instead of 3. At X2 (10.5 ms) `DONE` is 1 and the product is 15
- ΔX = 8 ms is 8 clocks, the same as 2b + 2 (b = 3) in 6-8

## After synthesis

Counted with `synth_gowin` (yosys 0.70+16) for the Tang Nano 9K. FF is the total of DFFR, DFFS and DFF; LUT is the total of LUT1 to LUT4.

| Circuit | FF | LUT | Other |
| --- | --- | --- | --- |
| `seq_rom` (single table) | 3 | 3 | — |
| `seq_moore` of 6-4 (`case`) | 3 | 5 | — |
| `mul_uctl` (microprogram) | 9 | 69 | MUX2_LUT5 31, MUX2_LUT6 15, MUX2_LUT7 7, MUX2_LUT8 3 |
| `mul_ctl` of 6-8 (`case`) | 5 | 5 | — |

- `seq_rom` has 3 FFs, not 4, because the `detect` column has the same value as "the top bit of the next state". yosys merged the FFs holding the same value into one
- `mul_uctl` is bigger than the `case` version. yosys moved FFs to after the ROM read and changed it into a form that holds 6 bits of the micro-instruction in FFs (9 in all with the 3 of `upc`). For a controller with only five states, the ROM form does not pay
- The ROM form pays when there are many states and the procedure is to be rewritten later (the per-instruction steps of a CPU, for example). Put in a RAM block inside the FPGA (the BSRAM of the Tang Nano 9K) it would use no LUTs, but at this size yosys built it from LUTs

## Values to check

Values obtained by actually running Icarus Verilog (12.0), Verilator (5.042) and yosys (0.70+16) on a PC.

| Item | Value |
| --- | --- |
| lint (`-Wall`) | 0 warnings for both `seq_rom` and `mul_uctl` |
| Mismatches between `seq_rom` and `seq_moore` (100,000 bits) | 0 (6299 detections) |
| Mismatches between `mul_uctl` and `mul_ctl` (100,000 clocks) | 0 |
| Products of all 65 536 pairs | 0 wrong, 0 pairs whose clock count is not 2b + 2 |
| From `start` to `done` for 5 × 3 (ΔX in Fig. 2) | 8 clocks |
| FF / LUT | `seq_rom` 3 / 3, `mul_uctl` 9 / 69 |

## Verification by simulation

The `seq_rom` and `mul_uctl` in the text are copies of `sim/12-microprogram.v`, and the numbers in the text are the output of running the files in `sim/`.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`verilator --lint-only -Wall -Wno-MULTITOP`) | no warnings | 0 | Agrees |
| Test (Icarus Verilog 12.0) | the 4 lines in the text | the same 4 lines | Agrees |
| Same test (Verilator 5.042) | `PASS` | `PASS` | Agrees |
| The 15 clocks of Fig. 2 | values of the lanes and the two buses | the same on every clock | Agrees |
| FF / LUT (`yosys -p "read_verilog 12-microprogram.v; synth_gowin -top seq_rom; stat"` and 3 more) | as in the table | the same | Agrees |

In Verilator the `$random` sequence is different, so the number of detections is 6252.

## Sources

Original work. Building a controller with a microprogram was proposed by M. V. Wilkes, and many models of the IBM System/360 executed their instructions this way.
See also: [Microprogramming (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/マイクロプログラム方式)
