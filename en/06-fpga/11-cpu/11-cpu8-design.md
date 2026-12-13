---
book: fpga
chapter: 11
id: 11-11
title: Designing your own 8-bit CPU
tier: 200
source: 自作
board: —
device: SIM
ja: aba98cb261c7f62e76c14331a81f8a04ddf26ca2
---

# 11-11 Designing your own 8-bit CPU

This exercise runs only in Verilator (and iverilog) on a PC. It builds nothing, so there is no wiring diagram and no Analog Discovery 3.
In place of an oscilloscope, the simulated waveforms are drawn in the form of a logic analyzer screen.

The TD4 (5-8, 11-5) is 4 bits wide, its ROM is 16 words, and it has no memory for data. Even the sum of 1 to 10 (55) does not fit in 4 bits.
This exercise designs one 8-bit CPU **starting from deciding the instruction set**. It is called `cpu8`.
Programs are written with the assembler of 11-6 (`asm.py --isa cpu8`), and the sum 1 to n, multiplication and Fibonacci numbers are run to check it.

## Decisions

| Item | Decision | Reason |
| --- | --- | --- |
| Data width | 8 bits | handles 0–255. The sum of 1 to 22 (253) fits |
| Address width | 8 bits, 256 words of memory | PC and addresses are both 8 bits |
| Memory | instructions and data in the same memory | data can be placed with `.org` and `.db` of the assembler. One port for reading and writing |
| Registers | one accumulator A | operations are "A with memory or an immediate". One instruction format is enough |
| Flags | Z (zero) and C (carry) | gives 4 branch instructions (`JZ` `JNZ` `JC` `JNC`) |
| Instruction format | 2 words (1 word instruction + 1 word argument). Instructions without an argument are also 2 words | one fetch procedure. It costs memory |
| Time per instruction | 3 clocks (fetch instruction, fetch argument, execute) | memory has one port, so one word per clock |
| Reset | synchronous (PC = 0 on a rising edge with `rst` at 1) | same as 10-4 and other exercises |
| I/O | 8-bit IN and OUT. `out_stb` is 1 in the clock that executes OUT | the testbench can count the OUT sequence |

The big difference from the TD4 is that **which instructions write the flags is decided**. The TD4 rewrites the flags on every instruction, so `JNC` goes right after the addition.
In `cpu8`, instructions that write A write Z, and addition, subtraction and shifts write C. `ST` `OUT` `JMP` and the like leave the flags alone.
So even with an `ST` in between, it can branch on Z and C of the previous computation (the `SUBI 1` → `ST n` → `JNZ` in `sum.s` below uses this).

## Instruction set

| Number | Instruction | Function | Z | C |
| --- | --- | --- | --- | --- |
| 00 | NOP | does nothing | — | — |
| 01 | LDI n | A ← n | written | — |
| 02 | LD a | A ← M[a] | written | — |
| 03 | ST a | M[a] ← A | — | — |
| 04 | ADD a | A ← A + M[a] | written | carry |
| 05 | SUB a | A ← A − M[a] | written | 1 for no borrow (A ≥ M[a]) |
| 06 | ADDI n | A ← A + n | written | carry |
| 07 | SUBI n | A ← A − n | written | 1 for no borrow |
| 08 | AND a | A ← A & M[a] | written | — |
| 09 | OR a | A ← A \| M[a] | written | — |
| 0A | XOR a | A ← A ^ M[a] | written | — |
| 0B | SHL | A ← A × 2 (1 bit left) | written | the bit shifted out |
| 0C | SHR | A ← A ÷ 2 (1 bit right) | written | the bit shifted out |
| 10 | JMP a | PC ← a | — | — |
| 11 | JZ a | PC ← a if Z is 1 | — | — |
| 12 | JNZ a | PC ← a if Z is 0 | — | — |
| 13 | JC a | PC ← a if C is 1 | — | — |
| 14 | JNC a | PC ← a if C is 0 | — | — |
| 18 | IN | A ← IN | written | — |
| 19 | OUT | OUT ← A | — | — |
| 1F | HLT | stops (until reset) | — | — |

`M[a]` is the memory at address a, and `n` is an immediate. Numbers not listed behave as NOP.
The numbers share the upper hex digit by kind (`0x0?` for operations, `0x1?` for jumps and I/O). 11-10 adds interrupt instructions at 0x20–0x22.

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/plantuml/11-cpu8-design.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
top to bottom direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Inside cpu8. The address is PC during fetch and the argument (ARG) during execute

rectangle "PC" as PC #FFF8E1
rectangle "IR (instruction)\nARG (argument)" as IR #FFF8E1
rectangle "Select address\nPC / ARG" as AM #E8F0FE
rectangle "Memory\n256 words (outside)" as MEM #E6F4EA
rectangle "Select b\nARG / memory" as BM #E8F0FE
rectangle "ALU\none adder\nAND, OR, XOR, shift" as ALU #E6F4EA
rectangle "A\nZ, C" as ACC #F3E5F5

PC --> AM
IR --> AM : ARG
AM --> MEM : address
MEM --> BM : value read
IR --> BM : ARG
BM --> ALU
ALU --> ACC
ACC -up-> ALU
MEM -up-> IR : fetch
ACC -up-> MEM : ST
IR -up-> PC : jump target
@enduml
```

</details>

There is only one adder, shared by `ADD` `ADDI` `SUB` `SUBI`. Subtraction is "invert b and add 1" (as in 11-5).
`LDI` `ADDI` `SUBI` select the argument itself for b; the others select the memory value.

## States

| State | Address | At the end of this clock |
| --- | --- | --- |
| `S_FETCH` (0) | PC | IR ← memory, PC ← PC + 1 |
| `S_ARG` (1) | PC | ARG ← memory, PC ← PC + 1 |
| `S_EXEC` (2) | ARG | execute the instruction (write A, flags, memory, PC, OUT). `S_HALT` for HLT, `S_FETCH` otherwise |
| `S_HALT` (3) | PC | nothing (until reset) |

During execute ARG is on the address, so `LD` `ADD` and the like can read the memory value within that clock (a memory that returns the read in the same clock).
`ST` writes at the end of that clock.

## Verilog

`cpu8.v` is the CPU and `cpu8_sys.v` connects the memory to it. With the memory outside, synthesis can count the size of the CPU alone.

`cpu8.v`:

```verilog
// cpu8.v  8-bit accumulator CPU (11-11)
// instructions are 2 words (1 instruction word + 1 argument word). 2 fetch clocks + 1 execute clock = 3 clocks per instruction
// memory is outside (address addr, read value rdata, write value wdata, write strobe we). Reads return in the same clock
module cpu8 (
    input  wire       clk,
    input  wire       rst,        // synchronous reset (1 gives PC = 0)
    output reg  [7:0] addr,
    input  wire [7:0] rdata,
    output wire [7:0] wdata,
    output wire       we,
    input  wire [7:0] in_port,
    output reg  [7:0] out_port,
    output reg        out_stb,    // 1 only in the clock that executes OUT
    output wire       halted,
    output wire [7:0] pc_out,
    output wire [1:0] state_out
);
    localparam [1:0] S_FETCH = 2'd0, S_ARG = 2'd1, S_EXEC = 2'd2, S_HALT = 2'd3;
    localparam [7:0] NOP  = 8'h00, LDI  = 8'h01, LD   = 8'h02, ST   = 8'h03,
                     ADD  = 8'h04, SUB  = 8'h05, ADDI = 8'h06, SUBI = 8'h07,
                     AND_ = 8'h08, OR_  = 8'h09, XOR_ = 8'h0A, SHL  = 8'h0B,
                     SHR  = 8'h0C, JMP  = 8'h10, JZ   = 8'h11, JNZ  = 8'h12,
                     JC   = 8'h13, JNC  = 8'h14, IN   = 8'h18, OUT  = 8'h19,
                     HLT  = 8'h1F;

    reg [7:0] pc, ir, arg, acc;
    reg       z, c;
    reg [1:0] state;
    assign halted    = (state == S_HALT);
    assign pc_out    = pc;
    assign state_out = state;

    // address: PC during fetch, the argument during execute (the memory address of LD, ST, ADD and so on)
    always @* addr = (state == S_EXEC) ? arg : pc;
    assign wdata = acc;
    assign we    = (state == S_EXEC) && (ir == ST);

    // ALU: decides the new A and carry in the one execute clock. One adder is shared by addition and subtraction
    wire       use_imm = (ir == LDI) || (ir == ADDI) || (ir == SUBI);
    wire       is_sub  = (ir == SUB) || (ir == SUBI);
    wire [7:0] b       = use_imm ? arg : rdata;    // the argument itself, or the memory value
    // subtraction is A + (~b) + 1. The carry is 1 for "no borrow" (A >= b)
    wire [8:0] sum     = {1'b0, acc} + {1'b0, is_sub ? ~b : b} + {8'd0, is_sub};
    reg  [8:0] r;                               // {carry, result}
    reg        wr_acc, wr_c;
    always @* begin
        r = {c, acc}; wr_acc = 1'b0; wr_c = 1'b0;
        case (ir)
            LDI, LD:              begin r = {c, b};   wr_acc = 1'b1; end
            ADD, ADDI, SUB, SUBI: begin r = sum;      wr_acc = 1'b1; wr_c = 1'b1; end
            AND_: begin r = {c, acc & b};               wr_acc = 1'b1; end
            OR_:  begin r = {c, acc | b};               wr_acc = 1'b1; end
            XOR_: begin r = {c, acc ^ b};               wr_acc = 1'b1; end
            SHL:  begin r = {acc[7], acc[6:0], 1'b0};   wr_acc = 1'b1; wr_c = 1'b1; end
            SHR:  begin r = {acc[0], 1'b0, acc[7:1]};   wr_acc = 1'b1; wr_c = 1'b1; end
            IN:   begin r = {c, in_port};               wr_acc = 1'b1; end
            default: ;
        endcase
    end

    reg take;                                   // whether to jump
    always @* begin
        case (ir)
            JMP:     take = 1'b1;
            JZ:      take = z;
            JNZ:     take = ~z;
            JC:      take = c;
            JNC:     take = ~c;
            default: take = 1'b0;
        endcase
    end

    always @(posedge clk) begin
        out_stb <= 1'b0;
        if (rst) begin
            pc <= 8'd0; ir <= NOP; arg <= 8'd0; acc <= 8'd0;
            z <= 1'b0; c <= 1'b0; out_port <= 8'd0; state <= S_FETCH;
        end else begin
            case (state)
                S_FETCH: begin ir  <= rdata; pc <= pc + 8'd1; state <= S_ARG;  end
                S_ARG:   begin arg <= rdata; pc <= pc + 8'd1; state <= S_EXEC; end
                S_EXEC: begin
                    state <= (ir == HLT) ? S_HALT : S_FETCH;
                    if (wr_acc) begin
                        acc <= r[7:0];
                        z   <= (r[7:0] == 8'd0);    // instructions that write A also write the zero flag
                    end
                    if (wr_c) c <= r[8];
                    if (take) pc <= arg;
                    if (ir == OUT) begin out_port <= acc; out_stb <= 1'b1; end
                end
                default: ;                           // S_HALT: stopped until reset
            endcase
        end
    end
endmodule
```

`cpu8_sys.v`:

```verilog
// cpu8_sys.v  cpu8 with 256 words of memory connected (11-11). The contents are read with $readmemh (change with +rom=<name>)
module cpu8_sys #(parameter ROMFILE = "11-sum.hex") (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] in_port,
    output wire [7:0] out_port,
    output wire       out_stb,
    output wire       halted,
    output wire [7:0] pc_out,
    output wire [1:0] state_out
);
    reg  [7:0] mem [0:255];
    wire [7:0] addr, wdata;
    wire       we;
    reg  [8*256-1:0] fname;
    initial begin
        if ($value$plusargs("rom=%s", fname)) $readmemh(fname, mem);
        else                                  $readmemh(ROMFILE, mem);
    end
    always @(posedge clk) if (we) mem[addr] <= wdata;
    cpu8 cpu (.clk(clk), .rst(rst), .addr(addr), .rdata(mem[addr]), .wdata(wdata), .we(we),
              .in_port(in_port), .out_port(out_port), .out_stb(out_stb), .halted(halted),
              .pc_out(pc_out), .state_out(state_out));
endmodule
```

- `addr` is selected in `always @*`. Switching the address between fetch and execute is the key point of a CPU with a single memory port
- The flag rules are expressed with two signals, `wr_acc` (writes A, so also writes Z) and `wr_c` (writes C). The per-instruction table fits in one `case`
- `rst` is synchronous, so it is looked at inside `always @(posedge clk)`

## Programs

All 4 are assembled with `asm.py --isa cpu8` of 11-6. Data is placed from address 0xF0.

The sum of 1 to n (`sum.s`). n is at address 0xF1, 10 by default.

```text
; sum.s  compute 1 + 2 + … + n and put it on OUT (11-11). n is at address 0xF1 (default 10 → 55)
start:  LDI  0
        ST   sum
loop:   LD   n          ; LD writes the zero flag
        JZ   done       ; done when n is 0
        ADD  sum
        ST   sum        ; sum ← sum + n
        LD   n
        SUBI 1
        ST   n          ; n ← n - 1
        JMP  loop
done:   LD   sum
        OUT
        HLT

        .org 0xF0
sum:    .db  0
n:      .db  10
```

Multiplication (`mul.s`). Shift b right; if the bit shifted out is 1, add a to p; shift a left (the shift-and-add of 10-4, written in instructions).

```text
; mul.s  compute a × b by shift and add and put it on OUT (11-11). a at 0xF0, b at 0xF1 (default 13 × 11 → 143)
;        shift b right; if the bit shifted out is 1, add a to p; shift a left. Done when b becomes 0
start:  LDI  0
        ST   p
loop:   LD   b
        JZ   done
        SHR             ; the bit shifted out goes into the carry
        ST   b
        JNC  skip
        LD   p
        ADD  a
        ST   p          ; p ← p + a
skip:   LD   a
        SHL
        ST   a          ; a ← a × 2
        JMP  loop
done:   LD   p
        OUT
        HLT

        .org 0xF0
a:      .db  13
b:      .db  11
p:      .db  0
```

Fibonacci numbers (`fib.s`). It stops when an addition gives a carry (exceeds 255).

```text
; fib.s  put Fibonacci numbers on OUT while they fit in 8 bits (11-11). 1 1 2 3 5 … 233
start:  LDI  1
        ST   x
        ST   y
        OUT             ; 1
loop:   LD   y
        OUT
        ADD  x          ; A ← x + y
        JC   done       ; done when it exceeds 255
        ST   t
        LD   y
        ST   x          ; x ← y
        LD   t
        ST   y          ; y ← x + y
        JMP  loop
done:   HLT

        .org 0xF0
x:      .db  0
y:      .db  0
t:      .db  0
```

Trying instructions one by one (`ops.s`). Run it with 0x5A on IN and check the OUT sequence and the flags.

```text
; ops.s  try instructions one by one and put the results on OUT (11-11). Put 0x5A on IN
;        the OUT sequence is 5A 0A FA 05 00 FE FF 42. If a flag is wrong, outputs EE and stops
        IN
        OUT             ; 5A
        AND  m0f
        OUT             ; 0A
        OR   mf0
        OUT             ; FA
        XOR  mff
        OUT             ; 05
        LDI  0x80
        SHL             ; 00, carry 1, zero 1
        JNC  bad
        JNZ  bad
        OUT             ; 00
        LDI  3
        SUBI 5          ; FE, borrow so carry 0
        JC   bad
        OUT             ; FE
        SUBI 0xFE       ; 00, no borrow so carry 1, zero 1
        JNC  bad
        JNZ  bad
        LDI  1
        SHR             ; 00, carry 1
        JNC  bad
        ADDI 0xFF       ; FF, carry 0
        JC   bad
        NOP
        OUT             ; FF
        LDI  0x42
        OUT             ; 42
        HLT
bad:    LDI  0xEE
        OUT
        HLT
m0f:    .db  0x0F
mf0:    .db  0xF0
mff:    .db  0xFF
```

Looking at `mul.s` with `--list` shows the 2-word instructions in a row.

```text
00  01 00  start:  LDI  0
02  03 F2          ST   p
04  02 F1  loop:   LD   b
06  11 1C          JZ   done
08  0C 00          SHR
0A  03 F1          ST   b
0C  14 14          JNC  skip
0E  02 F2          LD   p
10  04 F0          ADD  a
12  03 F2          ST   p
14  02 F0  skip:   LD   a
16  0B 00          SHL
18  03 F0          ST   a
1A  10 04          JMP  loop
1C  02 F2  done:   LD   p
1E  19 00          OUT
20  1F 00          HLT
F0  0D     a:      .db  13
F1  0B     b:      .db  11
F2  00     p:      .db  0
```

## Testbench

```verilog
// tb_cpu8.v  testbench of cpu8 (11-11). Loads the .hex made by the assembler (11-6) with +rom=
//   +test=sum  1+…+n for n = 0-22          (puts n at address 0xF1)
//   +test=mul  every pair with a × b < 256  (a at 0xF0, b at 0xF1)
//   +test=fib  the OUT sequence is 1 1 2 3 5 … 233
//   +test=ops  the OUT sequence is 5A 0A FA 05 00 FE FF 42 (IN = 0x5A)
//   +vcd       keeps the waveform of the first run (n = 10 for sum, 13 × 11 for mul) in cpu8.vcd
`timescale 1us/1ns
module tb_cpu8;
    reg        clk = 0;
    reg        rst = 1;
    reg  [7:0] in_port = 8'h00;
    wire [7:0] out_port, pc;
    wire       out_stb, halted;
    wire [1:0] state;
    cpu8_sys #(.ROMFILE("none.hex")) dut (.clk(clk), .rst(rst), .in_port(in_port),
        .out_port(out_port), .out_stb(out_stb), .halted(halted), .pc_out(pc), .state_out(state));

    always #5 clk = ~clk;

    reg  [8*8-1:0] test;
    reg  [7:0]     outs [0:31];
    integer        nout, clocks, ng, i, a, b, n, pairs;
    reg  [7:0]     want [0:15];

    always @(posedge clk) if (out_stb && nout < 32) begin outs[nout] = out_port; nout = nout + 1; end

    // reset and run until it stops (HLT). clocks gets the number of clocks from fetch until it stops
    task run;
        begin
            nout = 0;
            rst = 1;
            @(posedge clk); #1;
            rst = 0;
            clocks = 0;
            while (!halted && clocks < 100000) begin @(posedge clk); #1; clocks = clocks + 1; end
        end
    endtask

    initial begin
        ng = 0;
        if (!$value$plusargs("test=%s", test)) test = "sum";
        #2;
        if ($test$plusargs("vcd")) begin
            $dumpfile("cpu8.vcd");
            $dumpvars(0, tb_cpu8);
        end

        if (test == "sum") begin
            run;                                        // with n = 10 as placed
            $dumpoff;
            $display("sum: n = 10 gives OUT = %0d, %0d clocks to HLT", out_port, clocks);
            if (out_port != 8'd55) ng = ng + 1;
            for (n = 0; n <= 22; n = n + 1) begin
                dut.mem[8'hF0] = 8'd0;
                dut.mem[8'hF1] = n[7:0];
                run;
                if (nout != 1 || outs[0] != (n * (n + 1) / 2)) begin
                    $display("  n = %0d: OUT = %0d (expected %0d)", n, outs[0], n * (n + 1) / 2);
                    ng = ng + 1;
                end
            end
            $display("sum: %0d of the 23 cases n = 0-22 differ", ng);
        end else if (test == "mul") begin
            run;                                        // with 13 × 11 as placed
            $dumpoff;
            $display("mul: 13 x 11 gives OUT = %0d, %0d clocks to HLT", out_port, clocks);
            if (out_port != 8'd143) ng = ng + 1;
            pairs = 0;
            for (a = 0; a < 256; a = a + 1)
                for (b = 0; b < 256; b = b + 1)
                    if (a * b < 256) begin
                        dut.mem[8'hF0] = a[7:0];
                        dut.mem[8'hF1] = b[7:0];
                        dut.mem[8'hF2] = 8'd0;
                        run;
                        pairs = pairs + 1;
                        if (nout != 1 || outs[0] != a * b) ng = ng + 1;
                    end
            $display("mul: %0d of the %0d pairs with a x b < 256 differ", ng, pairs);
        end else if (test == "fib") begin
            run;
            $dumpoff;
            want[0] = 1;  want[1] = 1;  want[2] = 2;   want[3] = 3;   want[4] = 5;
            want[5] = 8;  want[6] = 13; want[7] = 21;  want[8] = 34;  want[9] = 55;
            want[10] = 89; want[11] = 144; want[12] = 233;
            if (nout != 13) ng = ng + 1;
            for (i = 0; i < 13; i = i + 1) if (outs[i] != want[i]) ng = ng + 1;
            $write("fib: OUT sequence");
            for (i = 0; i < nout; i = i + 1) $write(" %0d", outs[i]);
            $display(" (%0d values), %0d clocks to HLT", nout, clocks);
        end else if (test == "ops") begin
            in_port = 8'h5A;
            run;
            $dumpoff;
            want[0] = 8'h5A; want[1] = 8'h0A; want[2] = 8'hFA; want[3] = 8'h05;
            want[4] = 8'h00; want[5] = 8'hFE; want[6] = 8'hFF; want[7] = 8'h42;
            if (nout != 8) ng = ng + 1;
            for (i = 0; i < 8; i = i + 1) if (outs[i] != want[i]) ng = ng + 1;
            $write("ops: OUT sequence");
            for (i = 0; i < nout; i = i + 1) $write(" %h", outs[i]);
            $display(" (%0d values)", nout);
        end else begin
            $display("unknown +test");
            ng = ng + 1;
        end
        if (ng == 0) $display("PASS");
        else         $display("FAIL: %0d", ng);
        $finish;
    end
endmodule
```

- `sum` and `mul` write values into the data addresses (0xF0–0xF2) from the testbench, reset and run again. The program part is not rewritten, so it is not reloaded
- `mul` tries every pair with a × b of 255 or less (1968 pairs). On an 8-bit CPU, these are all the multiplications that fit in 8 bits
- The clock count is from releasing reset until `halted` becomes 1. One instruction is 3 clocks, so it is 3 × the number of instructions executed

## Run it

```bash
# bash on WSL2
cd 06-fpga/11-cpu/sim
sh 11-cpu8-run.sh
```

`11-cpu8-run.sh` runs lint, assembles the 4 programs, runs the tests in Verilator and iverilog, and synthesizes in yosys.
The `cpu8.v` `cpu8_sys.v` `tb_cpu8.v` and the 4 `.s` of the text are stored in sim with `11-` added to the front of their names.
Lint passed with 0 warnings for both `cpu8` and `cpu8_sys` (Verilator 5.042, `-Wall`, `-Wno-DECLFILENAME` because of the names).

```text
sum: n = 10 gives OUT = 55, 261 clocks to HLT
sum: 0 of the 23 cases n = 0-22 differ
PASS
mul: 13 x 11 gives OUT = 143, 156 clocks to HLT
mul: 0 of the 1968 pairs with a x b < 256 differ
PASS
fib: OUT sequence 1 1 2 3 5 8 13 21 34 55 89 144 233 (13 values), 357 clocks to HLT
PASS
ops: OUT sequence 5a 0a fa 05 00 fe ff 42 (8 values)
PASS
```

Verilator and iverilog gave the same output.

## Simulated waveforms

The figure draws the last 200 µs of `sum.s` (n = 10): the 6 instructions `JMP loop` → `LD n` (n = 0) → `JZ done` → `LD sum` → `OUT` → `HLT`.
It was run with `+vcd`, and the VCD was read and drawn in the same form as a logic analyzer screen (simulation values).
Upper bits that are always 0 (bits 7–5 of PC and IR, bits 7–6 of A) are not shown. The 10 µs clock is a value chosen in the testbench.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/logic/11-cpu8-design.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 JZ jumps to done, OUT 55, stop at HLT
device: generic
time: 20us/div
signals:
  CLK: edges 0s=1 5us=0 10us=1 15us=0 20us=1 25us=0 30us=1 35us=0 40us=1 45us=0 50us=1 55us=0 60us=1 65us=0 70us=1 75us=0 80us=1 85us=0 90us=1 95us=0 100us=1 105us=0 110us=1 115us=0 120us=1 125us=0 130us=1 135us=0 140us=1 145us=0 150us=1 155us=0 160us=1 165us=0 170us=1 175us=0 180us=1 185us=0 190us=1 195us=0
  S1: edges 0s=1 10us=0 30us=1 40us=0 60us=1 70us=0 90us=1 100us=0 120us=1 130us=0 150us=1 160us=0 180us=1
  S0: edges 0s=0 20us=1 30us=0 50us=1 60us=0 80us=1 90us=0 110us=1 120us=0 140us=1 150us=0 170us=1 180us=0 190us=1
  PC4: edges 0s=1 40us=0 100us=1
  PC3: edges 0s=0 90us=1 100us=0 150us=1
  PC2: edges 0s=0 30us=1 90us=0 100us=1 150us=0
  PC1: edges 0s=1 30us=0 60us=1 90us=0 120us=1 150us=0 180us=1
  PC0: edges 0s=0 20us=1 30us=0 50us=1 60us=0 80us=1 90us=0 110us=1 120us=0 140us=1 150us=0 170us=1 180us=0
  IR4: edges 0s=0 20us=1 50us=0 80us=1 110us=0 140us=1
  IR3: edges 0s=0 140us=1
  IR2: edges 0s=0 170us=1
  IR1: edges 0s=1 20us=0 50us=1 80us=0 110us=1 140us=0 170us=1
  IR0: edges 0s=1 20us=0 80us=1 110us=0 140us=1
  A5: edges 0s=0 130us=1
  A4: edges 0s=0 130us=1
  A3: low
  A2: edges 0s=0 130us=1
  A1: edges 0s=0 130us=1
  A0: edges 0s=0 130us=1
  Z: edges 0s=1 130us=0
  STB: edges 0s=0 160us=1 170us=0
  HALT: edges 0s=0 190us=1
buses:
  STATE: S1 S0 dec
  PC: PC4..PC0 hex
  IR: IR4..IR0 hex
  A: A5..A0 hex
cursors: [105us, 165us]
```

</details>

## Values to check (values obtained by running the simulation)

| Time | What happened | PC (after) | IR | A |
| --- | --- | --- | --- | --- |
| 10 µs | execution of `ST n` ends (n = 0) | 0x12 | 0x03 | 0x00 |
| 20, 30, 40 µs | `JMP loop` is fetched (2 clocks) and executed (1 clock) | 0x13, 0x14, **0x04** | 0x10 | 0x00 |
| 50–70 µs | `LD n`. A = 0, so Z stays 1 | 0x06 | 0x02 | 0x00 |
| 80–100 µs | `JZ done` jumps | **0x14** | 0x11 | 0x00 |
| 110–130 µs | `LD sum`. A = 0x37 (55), Z = 0 | 0x16 | 0x02 | 0x37 |
| 140–160 µs | `OUT`. STB = 1 for one clock from 160 µs | 0x18 | 0x19 | 0x37 |
| 170–190 µs | `HLT`. HALT = 1 from 190 µs | 0x1A | 0x1F | 0x37 |

- Cursor X1 = 105 µs in Fig. 2 is right after `JZ` jumped, with PC = 0x14. X2 = 165 µs has STB = 1 and A = 0x37 (55). ΔX (delta X) = 60 µs = 6 clocks = 2 instructions
- The state repeats 0 → 1 → 2, and PC advances by 1 in each of the 2 fetch clocks. In the execute clock, a jump makes PC jump
- The sum 1 to 10 is 87 instructions = 261 clocks. 13 × 11 is 52 instructions = 156 clocks, Fibonacci is 119 instructions = 357 clocks

## Putting it on the FPGA

`cpu8` (without the memory) was synthesized with yosys `synth_gowin`.

```bash
# bash on WSL2
yosys -p "read_verilog cpu8.v; synth_gowin -top cpu8; stat"
```

| Circuit | Yosys 0.70+16 (OSS CAD Suite) | yosys 0.33 (`/usr/bin/yosys`) |
| --- | --- | --- |
| `cpu8` | LUT 149, MUX2 49, ALU 17, DFF 45 | LUT 304, MUX2 197, ALU 17, DFF 45 |

- The 45 DFFs are 8 × 5 for PC, IR, ARG, A and OUT, plus Z, C, `out_stb` and 2 state bits
- The 17 ALUs are the adder (9) and PC + 1 (8). The first version wrote separate `+` for `ADD` `ADDI` `SUB` `SUBI`,
  and Yosys 0.70+16 gave ALU 44, LUT 559, MUX2 393. Changing to the current form, which selects b and then feeds one adder, cut the LUTs to about a quarter
  (the first version is not kept in the folder). **One `+` written in Verilog becomes one adder**, so whether it is shared depends on how you write it
- The memory (256 words) is not counted. It is read in the same clock, so on an FPGA it becomes LUT RAM or flip-flops.
  The block RAM (BSRAM) of the Tang Nano 9K reads synchronously to the clock, so using it means adding one state that waits for the read (not done in this exercise)

## Verification by simulation

`sim/11-cpu8-run.sh` was run with Python 3.12, Verilator 5.042, iverilog 12, yosys 0.33 and Yosys 0.70+16.
The files are `sim/11-cpu8.v` `sim/11-cpu8-sys.v` `sim/11-cpu8-tb.v` and `sim/11-sum.s` `sim/11-mul.s` `sim/11-fib.s` `sim/11-ops.s`
(the assembler is `sim/06-asm.py`).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`cpu8`, `cpu8_sys`, `-Wall`) | 0 warnings | 0 | Agrees |
| Sum of 1 to 10 | 55, 261 clocks | same (Verilator, iverilog) | Agrees |
| Sum of 1 to n (n = 0–22) | n(n+1)/2 in all 23 cases | 0 cases differ | Agrees |
| 13 × 11 | 143, 156 clocks | same | Agrees |
| Every a × b < 256 | all 1968 pairs match | 0 pairs differ | Agrees |
| Fibonacci | 1 1 2 3 5 8 13 21 34 55 89 144 233, 357 clocks | same | Agrees |
| Instruction trial | 5A 0A FA 05 00 FE FF 42 | same (no EE) | Agrees |
| Waveform of Fig. 2 | times and values in the table above | same | Agrees |
| Synthesis of `cpu8` (Yosys 0.70+16) | LUT 149, MUX2 49, ALU 17, DFF 45 | LUT1 35 + LUT2 20 + LUT3 35 + LUT4 59, MUX2_LUT5 35 + LUT6 9 + LUT7 4 + LUT8 1, ALU 17, DFFR 1 + DFFRE 44 | Agrees |
| Synthesis of `cpu8` (yosys 0.33) | LUT 304, MUX2 197 | LUT1 167 + LUT2 17 + LUT3 11 + LUT4 109, MUX2 118 + 49 + 21 + 9 | Agrees |

Place and route and checking on hardware were not done (a SIM exercise).

## Sources

Original work. An accumulator with instructions against memory or an immediate is the standard way to make a small CPU.
Setting the carry of a subtraction to 1 for "no borrow" is the same rule as 11-5.

See also: [Accumulator (computing) (Wikipedia)](https://en.wikipedia.org/wiki/Accumulator_(computing)), [Central processing unit (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/中央処理装置)
