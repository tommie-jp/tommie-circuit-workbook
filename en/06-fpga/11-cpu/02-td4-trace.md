---
book: fpga
chapter: 11
id: 11-2
title: Following the TD4 instructions one at a time in waveforms
tier: 100
source: 自作 (命令の決め方は asfdrwe の simpleTD4 (MIT) の TD4.v に合わせた)
board: —
device: WEB
ja: 80b20207d27bcced2cca9dc2d0be48ec7848573d
---

# 11-2 Following the TD4 instructions one at a time in waveforms

This exercise has no wiring diagram and no Analog Discovery 3 figure, because it runs in a browser and there is nothing to build.

In 11-1 the TD4 was split into parts and only the PC and OUT were shown in the browser. This exercise also puts **A, B, the carry flag and the current instruction** on the screen
and follows the 12 kinds of instruction one at a time in waveforms. A 15-instruction program passes through all 12 kinds at least once, and a table and waveforms show what happens on each clock.

There is only one rule for reading the waveforms.

- The instruction shown in the `op` lane **is computed during that one clock, and its result is written on the next rising edge**.
  So the result of an instruction (A, B, OUT, PC, carry) changes on the same rising edge on which `op` changes from that instruction to the next one

The TD4 instruction table is in 5-8 and the workings of the parts are in 11-1.

This program is also the default program of [10-td4 of soft-fpga](https://tommie-jp.github.io/soft-fpga/10-td4/?lang=jp). The one-clock step button steps one instruction at a time,
and the `op` lane of the Logic Analyzer shows the instruction as written. The `sel`, `alu` and `ld_a` to `ld_pc` lanes show what is written where on the next rising edge.

## The program to run

| Address | Machine code | Instruction | Purpose |
| --- | --- | --- | --- |
| 0 | 0011 0101 | MOV A,0101 | immediate into A (0 + Im) |
| 1 | 0100 0000 | MOV B,A | A into B (A + 0) |
| 2 | 0000 0011 | ADD A,0011 | an addition with no carry |
| 3 | 0101 1100 | ADD B,1100 | an addition **with a carry** (5 + 12 = 17) |
| 4 | 1110 0000 | JNC 0000 | the previous instruction carried, so it **does not jump** |
| 5 | 0010 0000 | IN A | input port into A |
| 6 | 0001 0000 | MOV A,B | B into A |
| 7 | 0110 0000 | IN B | input port into B |
| 8 | 1001 0000 | OUT B | B into OUT |
| 9 | 0111 1001 | MOV B,1001 | immediate into B |
| A | 1011 0110 | OUT 0110 | immediate into OUT |
| B | 0011 1110 | MOV A,1110 | set A to 14 |
| C | 0000 0001 | ADD A,0001 | 14 + 1 = 15. No carry |
| D | 1110 1111 | JNC 1111 | the previous instruction did not carry, so it **jumps** (over address E) |
| E | 1011 1111 | OUT 1111 | an instruction that should never run |
| F | 1111 0000 | JMP 0000 | back to the start |

The input port is tied to 1010 (10). One loop takes 15 clocks (14 instructions at 0–D and 1 at F). Address E is never executed.

## Verilog

In the `counter.v` of 11-1, replace the two modules `td4_rom` and `counter` with the following. The 7 modules up to `td4_core` stay as in 11-1.

```verilog
// ROM of 16 addresses × 8 bits. A program that passes through all 12 kinds of instruction at least once, one loop in 15 clocks
module td4_rom (
    input  wire [3:0] addr,
    output reg  [7:0] data
);
    always @(*)
        case (addr)
            4'h0: data = 8'b0011_0101;  // MOV A,0101   A <- 5
            4'h1: data = 8'b0100_0000;  // MOV B,A      B <- A
            4'h2: data = 8'b0000_0011;  // ADD A,0011   A <- A + 3
            4'h3: data = 8'b0101_1100;  // ADD B,1100   B <- B + 12 (carries)
            4'h4: data = 8'b1110_0000;  // JNC 0000     carried, so no jump
            4'h5: data = 8'b0010_0000;  // IN  A        A <- IN
            4'h6: data = 8'b0001_0000;  // MOV A,B      A <- B
            4'h7: data = 8'b0110_0000;  // IN  B        B <- IN
            4'h8: data = 8'b1001_0000;  // OUT B        OUT <- B
            4'h9: data = 8'b0111_1001;  // MOV B,1001   B <- 9
            4'hA: data = 8'b1011_0110;  // OUT 0110     OUT <- 6
            4'hB: data = 8'b0011_1110;  // MOV A,1110   A <- 14
            4'hC: data = 8'b0000_0001;  // ADD A,0001   A <- A + 1 (no carry)
            4'hD: data = 8'b1110_1111;  // JNC 1111     no carry, so it jumps
            4'hE: data = 8'b1011_1111;  // OUT 1111     (jumped over, never executed)
            4'hF: data = 8'b1111_0000;  // JMP 0000
        endcase
endmodule

// Top module matching 01-counter of soft-fpga. count = {PC, OUT} as in 11-1.
// Outputs added to see inside (A, B, instruction, carry). The input port is tied to 1010
module counter (
    input  wire       clk,
    input  wire       rst,
    output wire [7:0] count,
    output wire [3:0] o_a,
    output wire [3:0] o_b,
    output wire [7:0] o_op,
    output wire       o_c
);
    localparam [3:0] IN = 4'b1010;
    wire [3:0] pc, op_out;
    wire       c_n;

    td4_core u_cpu (.clk(clk), .reset_n(~rst), .in_port(IN),
                    .rom_addr(pc), .rom_data(o_op), .out_port(op_out),
                    .reg_a(o_a), .reg_b(o_b), .c_n(c_n));
    td4_rom  u_rom (.addr(pc), .data(o_op));

    assign count = {pc, op_out};
    assign o_c   = ~c_n;               // output as active high (1 means carry)
endmodule
```

- All 16 addresses are written, so the `case` needs no `default` (lint does not complain either)
- The added outputs are the 4 lines `o_a` `o_b` `o_op` `o_c`. They bring out the `reg_a` `reg_b` `c_n` of `td4_core`, prepared for observation in 11-1, and the ROM output as they are
- Inside the TD4 the carry flag is active low (1 means no carry). To make the screen easier to read, `o_c` turns it into active high (1 means carry)

The changes that put the A, B, `op` and C lanes on the browser screen (the harness and `js/sft-counter-la-defs.js`) and the procedure for stepping one clock at a time are in 11-19.

## Table for each clock

The 16 clocks after reset. "Adder" is the sum of the value x chosen by the selector and the immediate Im; the fifth bit of the result is the carry.
"After" is the value after it is written on that rising edge (on the screen, the value to the right of that rising edge in the lane).

| Clock | Address | Instruction | Adder x + Im = result | Destination | PC after | A after | B after | OUT after | C after |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 0 | MOV A,0101 | 0 + 5 = 05 | A | 1 | 5 | 0 | 0 | 0 |
| 2 | 1 | MOV B,A | 5 + 0 = 05 | B | 2 | 5 | 5 | 0 | 0 |
| 3 | 2 | ADD A,0011 | 5 + 3 = 08 | A | 3 | 8 | 5 | 0 | 0 |
| 4 | 3 | ADD B,1100 | 5 + C = **11** | B | 4 | 8 | **1** | 0 | **1** |
| 5 | 4 | JNC 0000 | 0 + 0 = 00 | (PC. C = 1, so not written) | **5** | 8 | 1 | 0 | 0 |
| 6 | 5 | IN A | A + 0 = 0A | A | 6 | A | 1 | 0 | 0 |
| 7 | 6 | MOV A,B | 1 + 0 = 01 | A | 7 | 1 | 1 | 0 | 0 |
| 8 | 7 | IN B | A + 0 = 0A | B | 8 | 1 | A | 0 | 0 |
| 9 | 8 | OUT B | A + 0 = 0A | OUT | 9 | 1 | A | A | 0 |
| 10 | 9 | MOV B,1001 | 0 + 9 = 09 | B | A | 1 | 9 | A | 0 |
| 11 | A | OUT 0110 | 0 + 6 = 06 | OUT | B | 1 | 9 | 6 | 0 |
| 12 | B | MOV A,1110 | 0 + E = 0E | A | C | E | 9 | 6 | 0 |
| 13 | C | ADD A,0001 | E + 1 = 0F | A | D | F | 9 | 6 | 0 |
| 14 | D | JNC 1111 | 0 + F = 0F | PC (C = 0, so written) | **F** | F | 9 | 6 | 0 |
| 15 | F | JMP 0000 | 0 + 0 = 00 | PC | **0** | F | 9 | 6 | 0 |
| 16 | 0 | MOV A,0101 | 0 + 5 = 05 | A | 1 | 5 | 9 | 6 | 0 |

What to read in it:

- **The carry flag is rewritten every clock.** It becomes 1 with `ADD B,1100` at clock 4 and returns to 0 with the `JNC` at clock 5 (0 + 0, no carry).
  `JNC` looks at the carry flag left by the instruction just before it. Any instruction placed in between overwrites it with its own addition
- **A `JNC` that does not jump (clock 5) is the same as an instruction that does nothing.** The adder result (the jump target 0) is thrown away, and the PC advances normally from 4 to 5
- **The `JNC` that jumps (clock 14)** writes 0 + F = F into the PC. After D comes F, not E, and `OUT 1111` at address E is not executed. OUT stays at 6
- **`MOV` and `IN` are additions too.** `MOV A,B` is B + 0, `IN A` is IN + 0, `MOV A,1110` is 0 + E. There is one adder, and the selector changes what is added
- A 4-bit addition overflows at 16. For 5 + 12 = 17, B is left with 1 (17 − 16) and the 16 becomes the carry

## What the screen should show

Drawn with one clock as 1 ms. Time 0 is the second rising edge during reset (the harness's second reset sample): PC = 0 and the instruction 35 (`MOV A,0101` at address 0) is visible.
The rising edges at 1 ms to 16 ms are clocks 1–16 of the table above.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/logic/02-td4-trace-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 C set by ADD at clock 4, cleared by JNC
device: generic
window: 17ms
signals:
  CLK: dio0 clock 1kHz
  P: counter bits 4 on CLK rising sequence 0 1 2 3 4 5 6 7 8 9 10 11 12 13 15 0 1
  OPC: counter bits 4 on CLK rising sequence 3 4 0 5 14 2 1 6 9 7 11 3 0 14 15 3 4
  IMM: counter bits 4 on CLK rising sequence 5 0 3 12 0 0 0 0 0 9 6 14 1 15 0 5 0
  C: edges 0s=0 4ms=1 5ms=0
buses:
  PC: P3..P0 hex
  opcode: OPC3..OPC0 hex
  Im: IMM3..IMM0 hex
cursors: [4.5ms, 13.5ms]
trigger: CLK rising at 0s
style:
  width: 1600
```

</details>

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/logic/02-td4-trace-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 A, B, OUT are written as op changes
device: generic
window: 17ms
signals:
  CLK: dio0 clock 1kHz
  RA: counter bits 4 on CLK rising sequence 0 5 5 8 8 8 10 1 1 1 1 1 14 15 15 15 5
  RB: counter bits 4 on CLK rising sequence 0 0 5 5 1 1 1 1 10 10 9 9 9 9 9 9 9
  RO: counter bits 4 on CLK rising sequence 0 0 0 0 0 0 0 0 0 10 10 6 6 6 6 6 6
buses:
  A: RA3..RA0 hex
  B: RB3..RB0 hex
  OUT: RO3..RO0 hex
cursors: [4.5ms, 13.5ms]
trigger: CLK rising at 0s
style:
  width: 1600
```

</details>

- In Fig. 1 the instruction is split into two buses, the upper 4 bits (`opcode`) and the lower 4 bits (`Im`), because 8-bit hex (2 digits) does not fit in the width of one clock
- At X1 (4.5 ms) of Fig. 1, `opcode` = E and `Im` = 0 (`JNC 0000`), and C = 1. So on the 5 ms rising edge the PC advances to 5, not 0
- At X2 (13.5 ms) of Fig. 1, `opcode` = E and `Im` = F (`JNC 1111`), and C = 0. So on the 14 ms rising edge the PC jumps to F, not E
- A in Fig. 2 changes to A (IN) at 6 ms and to 1 (a copy of B) at 7 ms. Both are results of the instruction one clock earlier (`IN A` = 20 and `MOV A,B` = 10)
- Between 14 ms and 15 ms the instruction is F0 (`JMP 0000`), and on the 15 ms rising edge the PC returns to 0. A, B and OUT do not change. On the 16 ms rising edge `MOV A,0101` sets A to 5, and the second loop proceeds

## Values to check

The Verilog of the text and the 2 changes of 11-19 were put into 01-counter of soft-fpga f89a885 (2026-10-13), built with `sfa-dev-wasm:local` (Verilator 5.048, Emscripten 5.0.7),
and the ring buffer was read after calling `step()` 16 times in Playwright's Chromium (the screen lanes and the ring buffer values are in 11-19).

| Measure | Value | Kind |
| --- | --- | --- |
| lint (`-Wall`) | no warnings | checked by running |
| PC, A, B, OUT, C, `op` over 16 clocks | as in the table above | checked by running (Chromium and Verilator on the PC) |
| clock at which C becomes 1 (within one loop) | only 4 (5 + 12 of `ADD B,1100`) | checked by running |
| PC after the `JNC` that does not jump (clock 5) | 5 | checked by running |
| PC after the `JNC` that jumps (clock 14) | F (jumps over address E) | checked by running |
| times address E was executed (45 clocks) | 0 | checked by running (Verilator on the PC) |
| one loop | 15 clocks (PC returns to 0 at clocks 15, 30, 45) | checked by running (Verilator on the PC) |

## Verification by simulation (including items out of scope)

Ran with Verilator 5.042 locally. The test is `bash sim/02-td4-trace-run.sh`, which does the following 3 things.

1. Uses `diff` to check that `sim/02-td4-trace.v` (the `counter.v` of the text) up to `td4_core` does not differ by a single line from `sim/01-td4-architecture.v` of 11-1
2. Runs lint
3. Links with the `harness.cpp` that has the changes of 11-19 (`sim/02-td4-trace-harness.cpp`), calls the same `step()` as the browser 45 times and reads the ring buffer (`sim/02-td4-trace-tb.cpp`).
   On every clock it compares PC, A, B, OUT, C and the next instruction with a C++ model of the instruction table of 5-8. The table in the text is copied from the table this testbench printed

```text
PASS up to td4_core is the same as 11-1
times address E was executed: 0
steps at which PC returns to 0: 15 30 45
PASS step 1-45 matches the instruction table model (0 mismatches)
```

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| up to `td4_core` same as 11-1 | same | no difference in `diff` | Agrees |
| lint (`-Wall`) | no warnings | no warnings | Agrees |
| table for each clock (16 clocks) | the table above | same as the table the testbench printed. 0 mismatches with the model up to 45 clocks | Agrees |
| times address E was executed | 0 | 0 | Agrees |
| one loop | 15 clocks | PC = 0 at 15, 30, 45 | Agrees |
| sequences and C edges of Figs. 1 and 2 | the "after" columns of the table. Time 0 is during reset | the table values laid out 1 ms apart. The value at 0 ms is the reset sample (PC 0, instruction 35, A, B, OUT 0). The sequence of values read by `check` matches the table | Agrees |

## Sources

- [simpleTD4](https://github.com/asfdrwe/simpleTD4) (asfdrwe, MIT) — the instruction bit encoding and the explanation of what each instruction does (`TD4_details_jp.md`). The program and the table are original work
- `examples/01-counter` of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) — where it is loaded (the changes to the harness and the screen are in 11-19)
- The TD4 itself is the CPU of Kaoru Tonami, 『CPU の創りかた』 ("How to build a CPU", Mainichi Communications, 2003)
