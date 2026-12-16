---
book: fpga
chapter: 11
id: 11-1
title: The structure of the TD4 — 4-bit registers, an adder and a ROM
tier: 100
source: 自作 (命令の決め方は asfdrwe の simpleTD4 (MIT) の TD4.v に合わせた)
board: —
device: WEB
ja: c63534c0869ae137d7413dc728f40a4178a4e599
---

# 11-1 The structure of the TD4 — 4-bit registers, an adder and a ROM

There is no wiring diagram and no Analog Discovery 3 figure (the exercise runs in a browser and there is nothing to build).

In 5-8 the TD4 ran on the Pico 2 as a single `TD4.v` (the instruction table is also in 5-8). This exercise **rewrites the same TD4 as separate parts** and looks at the parts of a CPU (6 kinds plus a ROM). **Only one part adds: the adder**, and `MOV`, `OUT` and `JMP` all write through this adder.

Verilator checks with 4000 random programs that it does the same as the `TD4.v` of 5-8, and the design runs in a browser on 01-counter of soft-fpga.

The finished TD4 also runs in [10-td4 of soft-fpga](https://tommie-jp.github.io/soft-fpga/10-td4/?lang=jp) (with the same division into parts).
The program can be edited in a table on the screen, and for each instruction the selected input and the destination light up in a data path diagram.

The tool that puts the `td4_core` of this exercise unchanged on the Tang Nano 20K, stops it from a PC over JTAG and steps it one instruction at a time is in [11-22](../../../06-fpga/11-cpu/22-td4-jtag-debugger.md) (in Japanese).
The `hwtest` in the front matter is the day `td4_core` passed the automatic hardware test there (8 random programs × 40 instructions, compared against a separately written model), not a day the browser screen was checked.

## Architecture

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/plantuml/01-td4-architecture.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The parts of the TD4 and the path a value takes in one clock (write-enable lines omitted)

rectangle "PC\n(td4_pc)" as PC #FFF8E1
rectangle "ROM\n16 addresses × 8 bits\n(td4_rom)" as ROM #E6F4EA
rectangle "Instruction decoder\n(td4_decode)" as DEC #E6F4EA
rectangle "A\n(td4_reg4)" as A #FFF8E1
rectangle "B\n(td4_reg4)" as B #FFF8E1
rectangle "IN\n(input port)" as IN #FFFFFF
rectangle "Data selector\n4 → 1\n(td4_sel4)" as SEL #E6F4EA
rectangle "Adder\n4 bits\n(td4_add4)" as ADD #E6F4EA
rectangle "Carry flag\n(td4_cflag)" as C #FFF8E1
rectangle "OUT\n(td4_reg4)" as OUT #FFF8E1

PC --> ROM : address
ROM --> DEC : upper 4 bits\n(opcode)
ROM --> ADD : lower 4 bits\n(immediate Im)
A --> SEL
B --> SEL
IN --> SEL
DEC --> SEL : which to select
SEL --> ADD
ADD --> A : result
ADD --> B : result
ADD --> OUT : result
ADD --> PC : result (jump target)
ADD --> C : carry
C --> DEC
@enduml
```

</details>

Yellow parts hold a value on the clock (flip-flops); green parts are combinational logic.

- **An instruction takes only one clock because fetching, decoding and adding are all combinational logic.** When the PC changes, the value flows ROM → decoder → selector → adder,
  and on the next rising edge one selected register (plus the PC and the carry flag) takes it in
- The adder output goes to all of A, B, OUT and the PC, and `load_*_n` chooses the destination (registers not written keep their value)
- The PC adds 1 when it is not written, and takes the adder result (0 + Im) only for `JMP` and `JNC`
- The fourth selector input is 0. `MOV A,Im` is "0 + Im into A": even an immediate is made by addition

| Part | Verilog | Contents |
| --- | --- | --- |
| Registers A, B, OUT | `td4_reg4` × 3 | 4 bits. Loads only when `load_n` is 0 |
| Program counter | `td4_pc` | 4 bits. +1 when not written |
| Carry flag | `td4_cflag` | 1 bit. **Active low** (1 means no carry). Written every clock |
| Data selector | `td4_sel4` | one of A, B, IN, 0 |
| Adder | `td4_add4` | 4 bits + immediate → sum and carry |
| Instruction decoder | `td4_decode` | opcode and carry flag → 2-bit input select, 4 destination lines |
| ROM | `td4_rom` | 16 addresses × 8 bits |

The TD4 of the book ("How to build a CPU", see Sources) is built with a 74-series IC for each part (the correspondence is in 11-4).

## Verilog

Replace the contents of `examples/01-counter/verilog/counter.v` with the following. The 9 modules go in one file, and the top module `counter` has the same ports as 01-counter (`clk` `rst` `count[7:0]`). The harness and the screen do not change.

```verilog
// 11-1 The TD4 written as separate parts. Same behavior as TD4.v of 5-8,
// split into 6 modules: register, PC, data selector, adder, instruction decoder, ROM.
// To load it on 01-counter of soft-fpga, the top module has the shape of counter (clk, rst, count[7:0]).
// The TD4 instruction encoding follows TD4.v of asfdrwe/simpleTD4 (MIT).
// 9 modules sit in one file, so turn off the warning about file name vs. module name.
/* verilator lint_off DECLFILENAME */

// 4-bit register. Loads d only when load_n is 0 (used for A, B, OUT)
module td4_reg4 (
    input  wire       clk,
    input  wire       reset_n,
    input  wire       load_n,
    input  wire [3:0] d,
    output reg  [3:0] q
);
    always @(posedge clk or negedge reset_n)
        if (!reset_n)     q <= 4'd0;
        else if (!load_n) q <= d;
endmodule

// Program counter. Loads d when load_n is 0, adds 1 when it is 1
module td4_pc (
    input  wire       clk,
    input  wire       reset_n,
    input  wire       load_n,
    input  wire [3:0] d,
    output reg  [3:0] q
);
    always @(posedge clk or negedge reset_n)
        if (!reset_n)     q <= 4'd0;
        else if (!load_n) q <= d;
        else              q <= q + 4'd1;
endmodule

// Carry flag. Held active low (c_n = 1 means no carry). Rewritten every clock
module td4_cflag (
    input  wire clk,
    input  wire reset_n,
    input  wire carry,
    output reg  c_n
);
    always @(posedge clk or negedge reset_n)
        if (!reset_n) c_n <= 1'b1;
        else          c_n <= ~carry;
endmodule

// Data selector. Selects one of 4 inputs (input 3 is tied to 0)
module td4_sel4 (
    input  wire [1:0] sel,
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire [3:0] in_port,
    output wire [3:0] y
);
    assign y = (sel == 2'd0) ? a       :
               (sel == 2'd1) ? b       :
               (sel == 2'd2) ? in_port :
                               4'd0;
endmodule

// 4-bit adder. One operand is the immediate im
module td4_add4 (
    input  wire [3:0] x,
    input  wire [3:0] im,
    output wire [3:0] s,
    output wire       carry
);
    assign {carry, s} = x + im;
endmodule

// Instruction decoder. From the upper 4 bits (opcode) and c_n, decides the input to select and the destination
module td4_decode (
    input  wire [3:0] opc,
    input  wire       c_n,
    output wire [1:0] sel,
    output wire       load_a_n,
    output wire       load_b_n,
    output wire       load_out_n,
    output wire       load_pc_n
);
    wire [1:0] dst = opc[3:2];          // destination: 00 A, 01 B, 10 OUT, 11 PC
    assign sel = (dst == 2'b11) ? 2'b11 : opc[1:0];
    assign load_a_n   = ~(dst == 2'b00);
    assign load_b_n   = ~(dst == 2'b01);
    assign load_out_n = ~(dst == 2'b10);
    assign load_pc_n  = ~(dst == 2'b11 && (opc[0] || c_n));   // JMP, or JNC with no carry
endmodule

// The CPU itself. The ROM is outside (outputs the address rom_addr, receives the instruction rom_data)
module td4_core (
    input  wire       clk,
    input  wire       reset_n,
    input  wire [3:0] in_port,
    output wire [3:0] rom_addr,
    input  wire [7:0] rom_data,
    output wire [3:0] out_port,
    output wire [3:0] reg_a,      // for observation
    output wire [3:0] reg_b,      // for observation
    output wire       c_n         // for observation (active-low carry)
);
    wire [1:0] sel;
    wire       load_a_n, load_b_n, load_out_n, load_pc_n;
    wire [3:0] alu_in, alu_out;
    wire       carry;

    td4_decode u_dec (.opc(rom_data[7:4]), .c_n(c_n), .sel(sel),
                      .load_a_n(load_a_n), .load_b_n(load_b_n),
                      .load_out_n(load_out_n), .load_pc_n(load_pc_n));
    td4_sel4   u_sel (.sel(sel), .a(reg_a), .b(reg_b), .in_port(in_port), .y(alu_in));
    td4_add4   u_add (.x(alu_in), .im(rom_data[3:0]), .s(alu_out), .carry(carry));
    td4_reg4   u_a   (.clk(clk), .reset_n(reset_n), .load_n(load_a_n),   .d(alu_out), .q(reg_a));
    td4_reg4   u_b   (.clk(clk), .reset_n(reset_n), .load_n(load_b_n),   .d(alu_out), .q(reg_b));
    td4_reg4   u_out (.clk(clk), .reset_n(reset_n), .load_n(load_out_n), .d(alu_out), .q(out_port));
    td4_pc     u_pc  (.clk(clk), .reset_n(reset_n), .load_n(load_pc_n),  .d(alu_out), .q(rom_addr));
    td4_cflag  u_c   (.clk(clk), .reset_n(reset_n), .carry(carry), .c_n(c_n));
endmodule

// ROM of 16 addresses × 8 bits. Program of this exercise: increment A by 1 and output it to OUT
module td4_rom (
    input  wire [3:0] addr,
    output reg  [7:0] data
);
    always @(*)
        case (addr)
            4'h0:    data = 8'b0000_0001;  // ADD A,0001   A <- A + 1
            4'h1:    data = 8'b0100_0000;  // MOV B,A      B <- A
            4'h2:    data = 8'b1001_0000;  // OUT B        OUT <- B
            4'h3:    data = 8'b1111_0000;  // JMP 0000
            default: data = 8'b0000_0000;  // ADD A,0000 (does nothing)
        endcase
endmodule

// Top module matching 01-counter of soft-fpga. Upper 4 bits of count are the PC, lower 4 bits are OUT
module counter (
    input  wire       clk,
    input  wire       rst,
    output wire [7:0] count
);
    wire [3:0] pc, op_out, a, b;
    wire [7:0] code;
    wire       c_n;

    td4_core u_cpu (.clk(clk), .reset_n(~rst), .in_port(4'd0),
                    .rom_addr(pc), .rom_data(code), .out_port(op_out),
                    .reg_a(a), .reg_b(b), .c_n(c_n));
    td4_rom  u_rom (.addr(pc), .data(code));

    assign count = {pc, op_out};

    wire unused = &{1'b0, a, b, c_n};   // the observation outputs are not used here
endmodule
```

- `td4_core` has the ROM outside so that the test can feed it random programs. `counter` connects `td4_core` and `td4_rom`
- `reg_a` `reg_b` `c_n` are observation outputs read by the testbench. In `counter` they are gathered into a name containing `unused` to silence lint
- `rst` of `counter` resets on 1 (the 01-counter harness), while the TD4 parts use `reset_n` (reset on 0) as in 5-8, so `~rst` is passed
- The input port is 0 (the program does not use `IN`)

### Reading the decoder

The "destination" and "source to add" of the instruction table in 5-8 are the 4 opcode bits split into two pairs.

| Opcode bits | Meaning | Value |
| --- | --- | --- |
| 3–2 (`dst`) | destination | 00 A, 01 B, 10 OUT, 11 PC |
| 1–0 | source to add (selector) | 00 A, 01 B, 10 IN, 11 0. **11 (0) when the destination is the PC** |
| 0 (when the destination is the PC) | kind of jump | 1: always jump (`JMP`); 0: only when the carry flag is 1 (no carry) (`JNC`) |

The 6 lines of `td4_decode` are this table. 1000, 1010, 1100 and 1101, which are not in the table of 5-8, behave as follows (checked on the testbench with A = 5, IN = 3, Im = 1).

| Opcode | Read by the bit encoding | Result when run |
| --- | --- | --- |
| 1000 | OUT ← A + Im | OUT = 6 |
| 1010 | OUT ← IN + Im | OUT = 4 |
| 1100 | destination PC, jump kind 0 → same as `JNC` | PC = 1 with no carry, next address with carry |
| 1101 | destination PC, jump kind 1 → same as `JMP` | PC = 1 regardless of carry |

1000 can serve as an "output A to OUT" instruction, but this is **behavior fixed by this decoder** and is not necessarily the same as the TD4 of the book (11-4). Adding instructions is 11-5.

### The program of this exercise

The 4 instructions of `td4_rom` increment A by 1 and output it to OUT.

| Address | Machine code | Instruction | Selector → adder → destination |
| --- | --- | --- | --- |
| 0 | 0000 0001 | ADD A,0001 | A + 1 → A |
| 1 | 0100 0000 | MOV B,A | A + 0 → B |
| 2 | 1001 0000 | OUT B | B + 0 → OUT |
| 3 | 1111 0000 | JMP 0000 | 0 + 0 → PC |

One loop takes 4 clocks, and OUT goes up by 1 every 4 clocks (64 clocks from F back to 0).

## Size

Synthesized to generic gates with Yosys 0.70+16 (`synth -top counter`, hierarchy kept, `stat`).

| Part | Flip-flops | Gates (`$_AND_` `$_MUX_` etc.) |
| --- | --- | --- |
| `td4_reg4` (one of them) | 4 (`$_DFFE_PN0N_`, with write enable) | 0 |
| `td4_pc` | 4 (`$_DFF_PN0_`) | 10 (+1 and 4 `$_MUX_`) |
| `td4_cflag` | 1 (`$_DFF_PN1_`, 1 on reset) | 1 |
| `td4_sel4` | 0 | 23 (16 `$_NAND_` and others) |
| `td4_add4` | 0 | 17 |
| `td4_decode` | 0 | 8 |
| `td4_rom` | 0 | 6 (the program of this exercise) |
| `counter` | 0 | 1 (inverting `rst`) |

In total 4 × 3 + 4 + 1 = **17 flip-flops** and 66 gates. Most gates are the adder and the selector (the ROM is constant, so it becomes gates).

## Procedure

1. Get soft-fpga (0-2). Replace `examples/01-counter/verilog/counter.v` with the contents above
2. Run lint (`verilator --lint-only -Wall examples/01-counter/verilog/counter.v`)
3. Build with the commands of 4-3, start a web server, open `http://localhost:8081/` and press Run.
   Of the 2 hex digits of `count`, the upper digit is the PC (`b7`–`b4`) and the lower digit is OUT

The self-test for the PC (`cxx/main_linux.cpp`) reports FAIL as in 4-3 (a sign that the replacement took effect). To undo it, `git checkout` `counter.v`.

## What the screen should show

Taking one clock as 1 ms, the figure shows the 16 clocks after reset (PC and OUT are 4 bits each of `count`).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/logic/01-td4-architecture.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 PC cycles 0→1→2→3, OUT steps up as PC becomes 3
device: generic
window: 16ms
signals:
  CLK: dio0 clock 1kHz
  P: counter bits 4 on CLK rising sequence 1 2 3 0 repeat
  O: counter bits 4 on CLK rising sequence 0 0 1 1 1 1 2 2 2 2 3 3 3 3 4 4 4 4 5 5 5 5 6 6
buses:
  PC: P3..P0 hex
  OUT: O3..O0 hex
cursors: [2.5ms, 6.5ms]
trigger: CLK rising at 0s
style:
  width: 1600
```

</details>

- The PC advances by 1 on each rising edge, and after 3 it returns to 0 through `JMP 0000`
- OUT changes on the rising edge of `OUT B` at address 2 (where the PC becomes 3)
- The cursor interval of 4 ms (4 clocks) is one loop, and OUT goes from 1 to 2

## Values to check

Loaded in place of 01-counter of soft-fpga f89a885 (2026-10-13), built with `sfa-dev-wasm:local` (Verilator 5.048, Emscripten 5.0.7), and read by calling `step()` in Chromium.

| Measure | Value | Where it was checked |
| --- | --- | --- |
| lint (`-Wall`) | no warnings | Verilator |
| TD4 in parts vs. the instruction table of 5-8 | 0 mismatches over 2000 random programs × 200 clocks | Verilator on the PC |
| TD4 in parts vs. `TD4.v` of 5-8 | 0 mismatches of PC and OUT over 100 clocks of program A | Verilator on the PC |
| `count` in the browser (26 samples after reset) | `00 00 10 20 31 01 11 21 32 02 12 22 33 03 13 23 34 04 14 24 35 05 15 25 36 06` | Chromium |
| clock at which OUT returns from F to 0 | clock 63 (OUT is k at clock 4 × k − 1) | harness.cpp on the PC |
| number of flip-flops | 17 | synthesized with Yosys 0.70+16 |

## Verification by simulation (including items out of scope)

Ran `bash sim/01-td4-architecture-run.sh` with Verilator 5.042 locally. It links `sim/01-td4-architecture.v` (the `counter.v` of the text) and `sim/08-td4.v` of 5-8
into the testbench `sim/01-td4-architecture-tb.cpp`, and compares PC, A, B, OUT and carry every clock with the following 3.

- **Instruction table model**: the 12 instructions of 5-8 written in C++. The random programs use only the 12 instructions (for instructions with "Im = 0", Im is 0). The input port is also random every clock
- **Bit encoding model**: the table of "Reading the decoder" written in C++. The random programs use all 256 opcodes
- **`TD4.v` of 5-8**: the same 16 bytes as its built-in program A are fed to `td4_core` from outside, and the two run side by side

For the screen side, soft-fpga's `harness.cpp` is linked with `counter`, and the same `step()` as in the browser is called 80 times and read
(`sim/01-td4-architecture-harness-tb.cpp`).

```text
PASS instruction table model (2000 random programs of 12 instructions x 200 clocks): 0 mismatches
PASS bit encoding model (2000 random programs of 256 opcodes x 200 clocks): 0 mismatches
PASS 100 clocks side by side with TD4.v of 5-8 and program A: 0 mismatches
PASS op=81 carry=0: A 5->5  OUT 0->6  PC 3->4
PASS op=A1 carry=0: A 5->5  OUT 0->4  PC 3->4
PASS op=C1 carry=0: A 5->5  OUT 0->0  PC 3->1
PASS op=C1 carry=1: A 4->4  OUT 0->0  PC 3->4
PASS op=D1 carry=1: A 4->4  OUT 0->0  PC 3->1
ALL PASS
count (hex, from step 1): 10 20 31 01 11 21 32 02 12 22 33 03 13 23 34 04 14 24 35 05 15 25 36 06 ...
PASS count of step 1-80 matches the instruction table sequence (0 mismatches)
```

(5 of the 8 lines for undefined opcodes are shown. The other 3 also PASS)

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, top modules `counter` and `td4_core`) | no warnings | same | Agrees |
| mismatches vs. the instruction table model | 0 | 0 (400,000 clocks) | Agrees |
| mismatches vs. the bit encoding model | 0 | 0 (400,000 clocks) | Agrees |
| mismatches vs. `TD4.v` of 5-8 | 0 | 0 (100 clocks) | Agrees |
| 1000, 1010, 1100, 1101 | as in the table | all 8 cases PASS | Agrees |
| `count` sequence on the screen | `10 20 31 01 …` | 80 clocks match | Agrees |
| `count` in the browser | same sequence | same for 26 samples in Chromium | Agrees |
| sequence of Fig. 2 | upper and lower 4 bits of `count` | 16 clocks match | Agrees |
| 17 flip-flops, gate count | the "Size" table | `stat` of Yosys 0.70+16 | Agrees |

## Sources

- [simpleTD4](https://github.com/asfdrwe/simpleTD4) (asfdrwe, MIT) — the instruction bit encoding (destination and source to add, active-low carry flag). The Verilog split into parts is original work
- [Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4) — `TD4.v` of 5-8
- `examples/01-counter` of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) — the design it replaces
- The TD4 itself is the CPU of Kaoru Tonami, 『CPU の創りかた』 ("How to build a CPU", Mainichi Communications, 2003)
