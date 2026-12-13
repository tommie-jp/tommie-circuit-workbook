---
book: fpga
chapter: 11
id: 11-4
title: Comparing the TD4 with one built from 74-series ICs
tier: 200
source: 自作。TD4 は渡波郁『CPU の創りかた』(毎日コミュニケーションズ、2003) の CPU。IC の割り付けはこの題で命令表から起こした (書籍の図とは突き合わせていない)。TD4.v は asfdrwe の simpleTD4 (MIT)。遅れの値は TI のデータシート
board: —
ja: b93e002aedc9f3424b0299d086c3adc57a35a06b
---

# 11-4 Comparing the TD4 with one built from 74-series ICs

> [!WARNING]
> **The IC version has not been built in this exercise.** The delays and the maximum clock of the IC version are **estimates** made by adding the maximum values of the TI datasheets,
> and values from an iverilog simulation with those delays in it; they are not measured. The FPGA figures are estimates by yosys and nextpnr; nothing was programmed into the FPGA.

This exercise builds nothing, so there is no wiring diagram and no Analog Discovery 3. The figure draws the waveforms of the IC models in the form of a logic analyzer screen.

The TD4 was originally a CPU built from 74HC-series ICs; its core is **10 ICs** (four 74HC161, two 74HC153,
and one each of 74HC283, 74HC74, 74HC10 and 74HC32). The `TD4.v` of 5-8 and 11-1 rewrites what they do in about 60 lines of Verilog.

This exercise goes the other way: it maps each part of `TD4.v` to ICs, rebuilds the TD4 from a Verilog model per IC, and compares the three by numbers.

- Whether the IC version and `TD4.v` behave the same with the same program (and what happens with undefined instructions)
- How many MHz the IC version can run at (the sum of the datasheet delays, and a simulation with the delays in it)
- How many LUTs and flip-flops it takes on an FPGA, and how many MHz it runs at

## ICs and Verilog

| IC | Count | Contents | Place in `TD4.v` |
| --- | --- | --- | --- |
| 74HC161 (4-bit synchronous counter) | 4 | A, B, OUT, PC (A, B, OUT only load; PC counts +1 and loads) | `reg_a` `reg_b` `reg_out` `pc` and `pc + 4'd1` |
| 74HC74 (two D flip-flops) | 1 | one of them as the carry flag | `cflag` |
| 74HC153 (two 4-input selectors) | 2 | chooses one of A, B, IN, 0. One IC covers 2 bits | the chain of `? :` in `alu_in` |
| 74HC283 (4-bit full adder) | 1 | selected value + immediate. The carry C4 goes to the carry flag | `{nextcflag, alu_out} = alu_in + im` |
| 74HC32 (four 2-input OR) | 1 | instruction decoding | `alu_sel` `load_*` |
| 74HC10 (three 3-input NAND) | 1 | instruction decoding | `load_*` |
| 74HC154, 16 DIP switches, diodes, 74HC540 | 1 + 1 | the ROM. Decodes PC to 16 lines, makes 0 and 1 with switches, and takes them in through an inverting buffer | `rom[0:15]` |
| 74HC14 (six Schmitt inverters) | 1 | clock oscillation and reset | (none. The testbench or the Pico 2 supplies it) |

On top of the 10 core ICs come 3 ICs for the ROM and the clock, plus DIP switches, diodes and resistors (they also appear in the parts list of Mr. Yamamoto in the sources). The comparison uses the 10 core ICs.

The one-line `+` of `TD4.v` corresponds to one 74HC283, and the three levels of `? :` to two 74HC153. With ICs you count "whether 4 ORs are enough" (next section).

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/plantuml/04-td4-vs-74hc.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
top to bottom direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The IC version of the TD4. Between a PC change and the next rising edge, values pass the ICs from top to bottom

rectangle "PC\n74HC161" as PC #FFF8E1
rectangle "ROM\n74HC154 + DIP + 74HC540" as ROM #E6F4EA
rectangle "Decode\n74HC32 + 74HC10" as DEC #E6F4EA
rectangle "Selector\n74HC153 × 2" as SEL #E8F0FE
rectangle "Adder\n74HC283" as ADD #E8F0FE
rectangle "A, B, OUT\n74HC161 × 3" as REG #FFF8E1
rectangle "Carry flag\n74HC74" as CF #FFF8E1

PC --> ROM : address
ROM --> DEC : upper 4 bits of the instruction
ROM --> ADD : immediate
DEC --> SEL : select lines
SEL --> ADD
ADD --> REG : sum
ADD --> CF : carry
REG -up-> SEL : A, B
ADD -up-> PC : sum (jump target)
CF -up-> DEC : no carry
@enduml
```

</details>

The lines from the decoder to LOAD of the 74HC161 are omitted.

## Mapping the decoder to a 74HC32 and a 74HC10

The upper 4 bits of the instruction are written `op7`–`op4`. LOAD of the 74HC161 loads on L, so all write enables are active low (`_n`).

| Signal | Function | Expression | IC |
| --- | --- | --- | --- |
| `s1` | selector B | `op5` | (wire only) |
| `s0` | selector A | `op4 \| op7` | 74HC32 |
| `lda_n` | write A (00xx) | `op7 \| op6` | 74HC32 |
| `ldb_n` | write B (01xx) | `op7 \| ~op6` | 74HC32 |
| `ldo_n` | write OUT (10xx) | `~(op7 & ~op6)` | 74HC10 |
| `ldp_n` | write PC (11xx, and JMP or no carry) | `~(op7 & op6 & (op4 \| c_n))` | 74HC10 + 74HC32 |
| `op6_n` | inverse of `op6` | `~(op6 & op6 & op6)` | 74HC10 |

Four ORs (`s0` `lda_n` `ldb_n` and `op4 | c_n`) and three 3-input NANDs (`op6_n` `ldo_n` `ldp_n`) fit exactly in one IC each
(one NAND has its inputs tied together to work as an inverter).

- `s0 = op4 | op7` is a trick that sets the selector to 11 (0) for jumps (11xx). Among the 12 instructions, `op7` = 1 means `op4` is 1 or it is a jump, so this is enough
- `c_n` is Q_n of the 74HC74. With C4 on D, Q_n means "no carry", the same polarity as `cflag` (active low) in `TD4.v`
- This mapping was derived from the instruction table and has not been compared with the original schematic (other mappings are possible)

## Rebuilding with IC models

Write one module per IC and connect them as in the table. With `TIMED = 1`, each IC gets the **maximum** delay of the TI datasheet
at 4.5 V, 25 °C, CL = 50 pF. The setup time of the 74HC161 and 74HC74 is imitated by delaying D
(if it is too short, the previous value is taken in).

`td4_74.v`:

```verilog
// td4_74.v  the TD4 connected from models of 74HC ICs (the mapping of 11-4)
// one module per IC. TIMED = 1 puts in the maximum delays of the TI datasheets
// at 4.5 V, 25 °C (CL = 50 pF). TIMED = 0 gives zero delay (compare function only).
`timescale 1ns/1ps

// 74HC161 4-bit synchronous counter. Takes D when LOAD_n = 0, +1 when ENP and ENT are 1.
// Setup time is imitated by delaying D and LOAD_n by TSU (a value that arrives late looks late by that much).
module hc161 #(parameter real TCO = 0.0, TSU_D = 0.0, TSU_L = 0.0) (
    input  wire       clk,
    input  wire       clr_n,
    input  wire       load_n,
    input  wire       enp,
    input  wire       ent,
    input  wire [3:0] d,
    output wire [3:0] q
);
    reg  [3:0] r;
    wire [3:0] d_s;
    wire       load_s;
    assign #(TSU_D) d_s    = d;
    assign #(TSU_L) load_s = load_n;
    always @(posedge clk or negedge clr_n)
        if (!clr_n)        r <= 4'd0;
        else if (!load_s)  r <= d_s;
        else if (enp && ent) r <= r + 4'd1;
    assign #(TCO) q = r;
endmodule

// one half of a 74HC74 (D flip-flop). CLR_n gives Q = 0, Q_n = 1
module hc74 #(parameter real TCO = 0.0, TSU = 0.0) (
    input  wire clk,
    input  wire clr_n,
    input  wire d,
    output wire q,
    output wire q_n
);
    reg  r;
    wire d_s;
    assign #(TSU) d_s = d;
    always @(posedge clk or negedge clr_n)
        if (!clr_n) r <= 1'b0;
        else        r <= d_s;
    assign #(TCO) q   = r;
    assign #(TCO) q_n = ~r;
endmodule

// one half of a 74HC153 (one 4-input selector), with G tied L
// select lines (A, B) to Y take TS, data (C0-C3) to Y take TD
module hc153_half #(parameter real TS = 0.0, TD = 0.0) (
    input  wire [1:0] s,      // {B, A}
    input  wire [3:0] c,      // C3..C0
    output wire       y
);
    wire [1:0] s_d;
    assign #(TS - TD) s_d = s;
    assign #(TD) y = c[s_d];
endmodule

// 74HC283 4-bit full adder
module hc283 #(parameter real TS = 0.0, TC = 0.0) (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output wire [3:0] s,
    output wire       cout
);
    wire [4:0] t = {1'b0, a} + {1'b0, b} + {4'd0, cin};
    assign #(TS) s    = t[3:0];
    assign #(TC) cout = t[4];
endmodule

module td4_74 #(parameter TIMED = 0, parameter real T_ROM_RC = 0.0) (
    input  wire       clock,
    input  wire       reset_n,
    input  wire [3:0] in_port,
    output wire [3:0] pc_out,
    output wire [7:0] op,
    output wire [3:0] out_port
);
    // maximum values at 4.5 V, 25 °C [ns] (TI datasheets, CL = 50 pF)
    localparam real T161_CO = TIMED ? 41.0 : 0.0;  // CLK → Q
    localparam real T161_SD = TIMED ? 30.0 : 0.0;  // setup time of D
    localparam real T161_SL = TIMED ? 27.0 : 0.0;  // setup time of LOAD_n
    localparam real T74_CO  = TIMED ? 35.0 : 0.0;  // CLK → Q
    localparam real T74_SU  = TIMED ? 20.0 : 0.0;  // setup time of D
    localparam real T154    = TIMED ? 35.0 : 0.0;  // address → output
    localparam real T540    = TIMED ? 20.0 : 0.0;  // A → Y
    localparam real T32     = TIMED ? 20.0 : 0.0;  // OR
    localparam real T10     = TIMED ? 19.0 : 0.0;  // 3-input NAND
    localparam real T153_S  = TIMED ? 30.0 : 0.0;  // select lines → Y
    localparam real T153_D  = TIMED ? 28.0 : 0.0;  // data → Y
    localparam real T283_S  = TIMED ? 42.0 : 0.0;  // A, B → S
    localparam real T283_C  = TIMED ? 39.0 : 0.0;  // A, B → C4

    // ---- ROM: a 74HC154 decodes PC to 16 lines, DIP switches and diodes make 8 bits, a 74HC540 takes them in
    reg  [7:0] rom [0:15];
    wire [3:0] pc;
    wire [7:0] opcode;
    assign #(T154 + T540 + T_ROM_RC) opcode = rom[pc];
    assign op     = opcode;
    assign pc_out = pc;

    // ---- instruction decoding: 74HC32 (four OR) and 74HC10 (three 3-input NAND)
    wire op7 = opcode[7], op6 = opcode[6], op5 = opcode[5], op4 = opcode[4];
    wire [3:0] im = opcode[3:0];
    wire c_n;                       // Q_n of the 74HC74. 1 means no carry
    wire op6_n, s0, s1;
    wire lda_n, ldb_n, ldo_n, ldp_n, x;
    assign #(T10) op6_n = ~(op6 & op6 & op6);      // 74HC10 gate 1: used as an inverter
    assign #(T10) ldo_n = ~(op7 & op6_n & 1'b1);   // 74HC10 gate 2: write OUT (10xx)
    assign #(T10) ldp_n = ~(op7 & op6 & x);        // 74HC10 gate 3: write PC (11xx, and JMP or no carry)
    assign #(T32) s0    = op4 | op7;               // 74HC32 gate 1: selector A
    assign #(T32) lda_n = op7 | op6;               // 74HC32 gate 2: write A (00xx)
    assign #(T32) ldb_n = op7 | op6_n;             // 74HC32 gate 3: write B (01xx)
    assign #(T32) x     = op4 | c_n;               // 74HC32 gate 4: JMP, or no carry
    assign s1 = op5;                               // selector B is bit 5 of the instruction as it is

    // ---- selector: 74HC153 × 2 (C0 = A, C1 = B, C2 = IN, C3 = 0)
    wire [3:0] reg_a, reg_b, reg_out;
    wire [3:0] sel;
    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : g_sel
            hc153_half #(.TS(T153_S), .TD(T153_D)) u153 (
                .s({s1, s0}), .c({1'b0, in_port[i], reg_b[i], reg_a[i]}), .y(sel[i]));
        end
    endgenerate

    // ---- adder: 74HC283 (immediate on B, Cin to GND)
    wire [3:0] sum;
    wire       c4;
    hc283 #(.TS(T283_S), .TC(T283_C)) u283 (.a(sel), .b(im), .cin(1'b0), .s(sum), .cout(c4));

    // ---- registers: 74HC161 × 4 and 74HC74
    hc161 #(.TCO(T161_CO), .TSU_D(T161_SD), .TSU_L(T161_SL)) ua (
        .clk(clock), .clr_n(reset_n), .load_n(lda_n), .enp(1'b0), .ent(1'b0), .d(sum), .q(reg_a));
    hc161 #(.TCO(T161_CO), .TSU_D(T161_SD), .TSU_L(T161_SL)) ub (
        .clk(clock), .clr_n(reset_n), .load_n(ldb_n), .enp(1'b0), .ent(1'b0), .d(sum), .q(reg_b));
    hc161 #(.TCO(T161_CO), .TSU_D(T161_SD), .TSU_L(T161_SL)) uo (
        .clk(clock), .clr_n(reset_n), .load_n(ldo_n), .enp(1'b0), .ent(1'b0), .d(sum), .q(reg_out));
    hc161 #(.TCO(T161_CO), .TSU_D(T161_SD), .TSU_L(T161_SL)) up (
        .clk(clock), .clr_n(reset_n), .load_n(ldp_n), .enp(1'b1), .ent(1'b1), .d(sum), .q(pc));
    wire c_q_unused;
    hc74 #(.TCO(T74_CO), .TSU(T74_SU)) uc (
        .clk(clock), .clr_n(reset_n), .d(c4), .q(c_q_unused), .q_n(c_n));

    assign out_port = reg_out;
endmodule
```

- The ROM delays `rom[pc]` by the sum of the 74HC154 and 74HC540 delays (55 ns). The DIP switch and diode part is added with `T_ROM_RC` ("Estimating the maximum clock" below)
- The 74HC153 has different delays from the select lines (30 ns) and from the data (28 ns), so the select lines are delayed first by the 2 ns difference
- The testbench writes the ROM contents (there is no `initial`)

A `TD4.v` with the ROM moved outside is also prepared (it takes the instruction `op` from outside), so that synthesis counts the same scope as the "10 core ICs" of the IC version.

`td4_xrom.v`:

```verilog
// td4_xrom.v  the TD4 with its ROM moved outside (11-4). Otherwise the same as TD4.v of 5-8
// takes the instruction (op) from outside and puts the address (pc_out) out, so that synthesis counts the same scope as the "10 ICs" of the IC version
// origin: TD4.v of asfdrwe/simpleTD4 (MIT). Copyright (c) 2020 asfdrwe
// SPDX-License-Identifier: MIT
module td4_xrom (
    input  wire       clock,
    input  wire       reset_n,
    input  wire [3:0] in_port,
    input  wire [7:0] op,        // ROM output
    output wire [3:0] pc_out,    // ROM address
    output wire [3:0] out_port
);
    reg [3:0] reg_a, reg_b, reg_out, pc;
    reg       cflag;
    assign out_port = reg_out;
    assign pc_out   = pc;

    wire [1:0] alu_sel  = (op[7:6] == 2'b11) ? 2'b11 : op[5:4];
    wire [1:0] load_sel = op[7:6];
    wire       jmp      = op[4];
    wire [3:0] im       = op[3:0];

    wire [3:0] alu_in = (alu_sel == 2'b00) ? reg_a   :
                        (alu_sel == 2'b01) ? reg_b   :
                        (alu_sel == 2'b10) ? in_port :
                                             4'b0000;
    wire [3:0] alu_out;
    wire       nextcflag;
    assign {nextcflag, alu_out} = alu_in + im;

    wire load_pc = (load_sel == 2'b11) && (jmp || cflag);

    always @(posedge clock or negedge reset_n) begin
        if (!reset_n) begin
            reg_a   <= 4'b0;
            reg_b   <= 4'b0;
            reg_out <= 4'b0;
            cflag   <= 1'b1;
            pc      <= 4'b0;
        end else begin
            if (load_sel == 2'b00) reg_a   <= alu_out;
            if (load_sel == 2'b01) reg_b   <= alu_out;
            if (load_sel == 2'b10) reg_out <= alu_out;
            cflag <= ~nextcflag;
            pc    <= load_pc ? alu_out : pc + 4'd1;
        end
    end
endmodule
```

## Testbench

The testbench (`sim/04-td4-74-tb.v`) lines up the IC models (zero delay and with delays), `td4_xrom` and the `TD4.v` of 5-8 with the same clock, ROM and inputs,
and compares the 17 bits of PC, OUT, A, B and carry at the end of each clock. It looks at three things.

1. Run 500 random programs of **the 12 defined instructions** only, 64 clocks each, and confirm that the zero-delay IC model, `td4_xrom` and `TD4.v` never differ in any clock
2. With 200 programs in which a quarter of the instructions are **the 4 undefined instructions** (1000, 1010, 1100, 1101), count how many programs differ
3. With **the model with delays**, shrink the period from 300 ns in 1 ns steps and find the shortest period at which 30 random programs × 64 clocks all match `TD4.v`

The search of 3, extracted (`seed` is the same each time, so every period uses the same 30 programs):

```verilog
    // at this period, do 30 random programs × 64 clocks all match?
    task try_period(input integer which, input real per, output integer ok);
        integer q, nb;
        begin
            period = per;
            seed = 2024;
            ok = 1;
            for (q = 0; q < 30; q = q + 1) begin
                make_prog(16);
                run_prog(which, 64, nb);
                if (nb != 0) ok = 0;
            end
        end
    endtask
```

## Run it

```bash
# bash on WSL2
cd 06-fpga/11-cpu/sim
sh 04-td4-74-run.sh
```

`04-td4-74-run.sh` lints `td4_xrom`, runs the testbench in iverilog (because the models have `#` delays), captures the waveform, and counts with yosys and nextpnr.
Lint gave 0 warnings (Verilator 5.042, `-Wall`; files in sim carry the exercise number in their names, so `-Wno-DECLFILENAME` is added). The testbench output:

```text
1. 500 random programs of the 12 instructions x 64 clocks: 0 mismatching clocks
   same 500 programs, td4_xrom (ROM outside) vs TD4.v: 0 mismatching clocks
2. 200 programs mixed with instruction 1000: 165 programs differ
2. 200 programs mixed with instruction 1010: 167 programs differ
2. 200 programs mixed with instruction 1100: 120 programs differ
2. 200 programs mixed with instruction 1101: 130 programs differ
   example after instruction 1: TD4.v OUT = 0, PC = 1; IC version OUT = 0, PC = 1
   example after instruction 2: TD4.v OUT = 0, PC = 2; IC version OUT = 0, PC = 2
   example after instruction 3: TD4.v OUT = 3, PC = 3; IC version OUT = 5, PC = 3
   example after instruction 4: TD4.v OUT = 8, PC = 4; IC version OUT = 2, PC = 4
   example after instruction 5: TD4.v OUT = 8, PC = 1; IC version OUT = 2, PC = 6
3. with delays (no ROM RC): shortest matching period 218 ns
   with delays (ROM RC of 140 ns assumed): shortest matching period 358 ns
PASS
```

## Undefined instructions behave differently depending on how it is built

With the 12 instructions the IC version and `TD4.v` never differ in any clock; differences appeared only for the 4 that are not in the instruction table.
The example is `MOV A,3` `MOV B,5` `1000_0000` `1010_0010` (IN = 6) `1101_0001` in this order.

| Instruction | `TD4.v` | IC mapping of this exercise | Difference in the example |
| --- | --- | --- | --- |
| 1000 | OUT ← A + Im | OUT ← B + Im | OUT is 3 vs 5 |
| 1010 | OUT ← IN + Im | OUT ← Im | OUT is 8 vs 2 |
| 1100 | PC ← Im if no carry | PC ← B + Im if no carry | (not in the example) |
| 1101 | PC ← Im | PC ← B + Im | PC is 1 vs 6 |

`TD4.v` selects with `alu_sel = op[5:4]` (11 only for jumps) and the IC version with `s0 = op4 | op7`, so they disagree on undefined instructions. **What an undefined instruction does depends on how the circuit was built**, so programs do not use them. 11-5 puts new instructions into these 4 free slots.

## Estimating the maximum clock

The longest path runs from a PC change through the ROM, the decoder (`s0`), the selector and the adder to D of A (Fig. 1). Add the datasheet maximum values (4.5 V, 25 °C, CL = 50 pF).

| Section | IC | Maximum [ns] | Running total [ns] |
| --- | --- | --- | --- |
| CLK → Q (PC changes) | 74HC161 | 41 | 41 |
| address → output | 74HC154 | 35 | 76 |
| A → Y (takes in the ROM) | 74HC540 | 20 | 96 |
| OR (`s0`) | 74HC32 | 20 | 116 |
| select lines → Y | 74HC153 | 30 | 146 |
| A, B → S | 74HC283 | 42 | 188 |
| setup time of D | 74HC161 | 30 | **218** |

**218 ns, a maximum clock of 4.59 MHz** (estimate). The shortest period found by the simulation with delays was also 218 ns. The other paths are shorter.

| Path | Sum [ns] |
| --- | --- |
| immediate → adder → D of A | 41 + 55 + 42 + 30 = 168 |
| `op6` → inverter → `ldb_n` → setup time of LOAD | 41 + 55 + 19 + 20 + 27 = 162 |
| `op4` → `op4 \| c_n` → `ldp_n` → setup time of LOAD | 41 + 55 + 20 + 19 + 27 = 162 |
| C4 → D of the 74HC74 | 41 + 55 + 20 + 30 + 39 + 20 = 205 |

- The table uses **maximum values**. Typical values (typ) are about half to 70 % of them, and the ICs you have are expected to run faster
  (a supply below 4.5 V, a high temperature or long wiring makes them slower)
- **The DIP switch and diode part of the ROM is not in the table.** The 74HC154 pulls a line L quickly, but the return to H is set by how fast the pull-up resistor charges the line capacitance.
  Assuming 10 kΩ and 20 pF (wiring and diodes), reaching half the voltage takes 0.69 × 10 kΩ × 20 pF ≈ 140 ns.
  Adding it gives 358 ns, **2.79 MHz** (the simulation also gives 358 ns). The resistor and capacitance are assumptions, not measured
- The original TD4 runs on a hand-pushed clock or a 1 Hz or 10 Hz oscillator. The numbers above are a rough guide to the upper limit

## Expected Logic screen

The model with delays ran `MOV B,9` `MOV A,2` `ADD A,1` `MOV A,B` at a period of 300 ns (`sim/04-td4-74-wave-tb.v`),
and the figure draws 400 ns from 50 ns before the third rising edge (the end of `ADD A,1`) (simulation values). SUM is the sum of the 74HC283 and SEL is the output of the 74HC153.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/logic/04-td4-vs-74hc.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 The sum settles 188 ns after PC changes
device: generic
time: 40ns/div
signals:
  CLK: edges 0s=0 50ns=1 200ns=0 350ns=1
  PC2: edges 0s=0 391ns=1
  PC1: edges 0s=1 391ns=0
  PC0: edges 0s=0 91ns=1 391ns=0
  OP7: low
  OP6: low
  OP5: low
  OP4: edges 0s=0 146ns=1
  OP3: low
  OP2: low
  OP1: low
  OP0: edges 0s=1 146ns=0
  S0: edges 0s=0 166ns=1
  SEL3: edges 0s=0 196ns=1
  SEL2: low
  SEL1: edges 0s=1 196ns=0
  SEL0: edges 0s=0 119ns=1
  SUM3: edges 0s=0 238ns=1
  SUM2: low
  SUM1: edges 0s=1 238ns=0
  SUM0: high
  A3: edges 0s=0 391ns=1
  A2: low
  A1: edges 0s=1 391ns=0
  A0: edges 0s=0 91ns=1
buses:
  PC: PC2..PC0 hex
  OP: OP7..OP0 hex
  SEL: SEL3..SEL0 hex
  SUM: SUM3..SUM0 hex
  A: A3..A0 hex
cursors: [50ns, 238ns]
```

</details>

- From the rising edge at 50 ns, A and PC become 3 (91 ns; the 41 ns of the 74HC161), OP changes from `0x01` to `0x10` (`MOV A,B`) (146 ns; 55 ns after PC),
  `s0` becomes 1 (166 ns), SEL becomes B (9) (196 ns) and the sum becomes 9 (238 ns)
- SEL = 3 at 119 ns passes on A having become 3. The sum starts toward 4, but at 146 ns the immediate changes to 0, so
  the adder never outputs 4 (the model does not output changes shorter than its delay)
- From the sum settling to the next rising edge (350 ns) there are 112 ns; minus the 30 ns setup time, 82 ns of margin. At a period of 218 ns the margin is 0

## Comparing with the figures on an FPGA

`td4_xrom.v` (the same scope as the IC core) and the `TD4.v` of 5-8 (with the ROM and program A) were synthesized.
LUTs and DFFs come from yosys `synth_gowin`, the maximum frequency from the nextpnr-himbaechel estimate (GW1NR-9, `--freq 27`, placeholder pin numbers).

```bash
# bash on WSL2
yosys -p "read_verilog td4_xrom.v; synth_gowin -top td4_xrom -json x.json; stat"
nextpnr-himbaechel --json x.json --write p.json --device GW1NR-LV9QN88PC6/I5 \
    --vopt family=GW1N-9C --vopt cst=td4_xrom.cst --freq 27
```

| | IC version (estimate) | `td4_xrom` (ROM outside) | `TD4.v` (ROM inside) |
| --- | --- | --- | --- |
| Parts | 10 ICs (+ 3 ICs for ROM and clock) | 42 LUT4, 17 DFF (out of 8640 and 6480) | 28 LUT4, 12 DFF |
| Breakdown, yosys 0.70+16 | — | LUT 30, MUX2 16, ALU 9, DFF 17 | LUT 16, ALU 8, DFF 12 |
| Breakdown, yosys 0.33 | — | LUT 78, MUX2 40, ALU 9, DFF 17 | LUT 46, MUX2 12, ALU 8, DFF 12 |
| Maximum clock | 4.59 MHz (2.79 MHz with the ROM RC) | 203.87–223.06 MHz | 191.24–228.00 MHz |
| Longest path | 218 ns | 4.89 ns (one run without a seed) | — |

- The 17 DFFs are 4 × 4 for A, B, OUT and PC plus 1 for the carry. That is the same number as the four 74HC161 and one half of the 74HC74 of the IC version
- The 12 of `TD4.v` are what remains after B and the carry disappeared, because program A never writes B and never produces a carry.
  **On an FPGA the ROM contents also melt into the circuit and unused registers disappear.** This is the difference from the IC version, which you rewrite with DIP switches
- The maximum clock is the range of 4 nextpnr runs (no `--seed`, and 1, 2, 3). It covers only paths between registers, without pin delays
- The longest FPGA path is about 1/45 of the IC version (short wiring inside the chip replaces the board wiring between ICs)
- The TD4 fits in about 0.5 % of the LUTs of the Tang Nano 9K

## Values to check

| Item | Expected value | What it shows |
| --- | --- | --- |
| 500 random programs of the 12 instructions | 0 mismatching clocks between the IC model and `TD4.v` | it can be built with the mapping in the table |
| The 4 undefined instructions | all 4 differ (120–167 of 200 programs) | behavior depends on how it is built |
| Longest path of the IC version | 218 ns = 4.59 MHz (sum of maximum values. The simulation also gives 218 ns) | which IC delays matter |
| IC version with the ROM RC | 358 ns = 2.79 MHz (assuming 10 kΩ, 20 pF) | a pull-up ROM is slow |
| ΔX (delta X) of Fig. 2 | 188 ns | from the PC change until the sum settles |
| DFFs on the FPGA | 17 (`td4_xrom`) | the same number as the registers of the IC version |
| Maximum clock on the FPGA | 191–228 MHz (nextpnr estimate) | about 45 times the IC version |

## Verification by simulation

`sim/04-td4-74-run.sh` was run with iverilog 12, Verilator 5.042, yosys 0.33 and 0.70+16, and nextpnr-himbaechel 0.11.1-63. The `td4_74.v` and `td4_xrom.v` of the text are `sim/04-td4-74.v` and `sim/04-td4-xrom.v`,
the testbenches `sim/04-td4-74-tb.v` and `sim/04-td4-74-wave-tb.v`, and the pins `sim/04-td4-xrom.cst` and `sim/04-td4-full.cst`.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`td4_xrom`, `-Wall`) | 0 warnings | 0 | Agrees |
| 500 random programs of 12 instructions × 64 clocks | 0 mismatches | 0 for both the IC model and `td4_xrom` | Agrees |
| Undefined instructions | all 4 differ | 1000: 165, 1010: 167, 1100: 120, 1101: 130 programs | Agrees |
| OUT and PC in the example | 3 vs 5, 8 vs 2, PC 1 vs 6 | same | Agrees |
| Shortest period with delays | 218 ns (sum in the table) | 218 ns | Agrees |
| Shortest period with a ROM RC of 140 ns | 358 ns | 358 ns | Agrees |
| Waveform of Fig. 2 | PC 91 ns, OP 146 ns, `s0` 166 ns, SEL 196 ns, SUM 238 ns, A 391 ns | same (`PASS` with A = 9) | Agrees |
| Synthesis of `td4_xrom` (Yosys 0.70+16) | LUT 30, MUX2 16, ALU 9, DFF 17 | LUT1 2 + LUT2 4 + LUT4 24, MUX2_LUT5 12 + MUX2_LUT6 4, ALU 9, DFFC 4 + DFFCE 12 + DFFP 1 | Agrees |
| Synthesis of `td4_xrom` (yosys 0.33) | LUT 78, MUX2 40 | LUT1 50 + LUT2 24 + LUT4 4, MUX2 24 + 12 + 4 | Agrees |
| Synthesis of `TD4.v` (Yosys 0.70+16 / 0.33) | DFF 12 | DFFC 4 + DFFCE 8 (both) | Agrees |
| Place and route of `td4_xrom` | 42 LUT4, 17 DFF, 203.87–223.06 MHz | 204.29 (no seed), 223.06, 203.87, 207.64 MHz (all PASS) | Agrees |
| Place and route of `TD4.v` | 28 LUT4, 12 DFF, 191.24–228.00 MHz | 191.61 (no seed), 218.67, 191.24, 228.00 MHz | Agrees |

What could not be checked: the maximum clock of a built IC version, the pull-up resistor and capacitance of the ROM (10 kΩ and 20 pF are assumptions),
whether the decoder mapping is the same as in the original schematic, and operation on the Tang Nano 9K (not programmed; the pins are placeholder numbers).

## Sources

- Kaoru Tonami, 『CPU の創りかた — IC 10 個のお手軽 CPU 設計超入門』 ("How to build a CPU", Mainichi Communications, 2003) — the origin of the TD4. The kinds and numbers of ICs. Figures and text are not copied
- [simpleTD4](https://github.com/asfdrwe/simpleTD4) (asfdrwe, MIT) — the origin of `TD4.v` and `td4_xrom.v`
- [Mr. Yamamoto's electronics projects, "4 bit CPU TD4"](http://xyama.sakura.ne.jp/hp/4bitCPU_TD4.html) — a record of building the TD4 and its parts list (including an example that uses two 74HC138 in place of the 74HC154)
- TI datasheets (delay values; maximum values at 4.5 V, 25 °C):
  [SN74HC161](https://www.ti.com/lit/ds/symlink/sn74hc161.pdf),
  [SN74HC153](https://www.ti.com/lit/ds/symlink/sn74hc153.pdf),
  [CD74HC283](https://www.ti.com/lit/ds/symlink/cd74hc283.pdf),
  [SN74HC74](https://www.ti.com/lit/ds/symlink/sn74hc74.pdf),
  [SN74HC10](https://www.ti.com/lit/ds/symlink/sn74hc10.pdf),
  [SN74HC32](https://www.ti.com/lit/ds/symlink/sn74hc32.pdf),
  [CD74HC154](https://www.ti.com/lit/ds/symlink/cd74hc154.pdf),
  [SN74HC540](https://www.ti.com/lit/ds/symlink/sn74hc540.pdf)
