---
book: fpga
chapter: 11
id: 11-5
title: Adding instructions to the TD4
tier: 200
source: 自作。元の TD4 の命令は asfdrwe の simpleTD4 (MIT) の TD4.v (5-8) に合わせた
board: —
device: SIM
ja: a9ec81429ee924c594538eed87108cc90ee6acc5
---

# 11-5 Adding instructions to the TD4

This exercise runs only in Verilator (and iverilog) on a PC. It builds nothing, so there is no wiring diagram and no Analog Discovery 3.
In place of an oscilloscope, the simulated waveforms are drawn in the form of a logic analyzer screen.

The TD4 has only 12 instructions. As soon as you write programs, they run short.

- It cannot add A and B. It can only add an immediate (`ADD A,Im` `ADD B,Im`)
- There is no subtraction. It cannot compare which is larger
- It cannot branch on "became 0". The only branching instruction is `JNC`, which looks at the carry
- It cannot output A directly. Move it to B with `MOV B,A` and output it with `OUT B`

The upper 4 bits of an instruction have 16 combinations and the TD4 uses 12. The 4 free ones are 1000, 1010, 1100 and 1101.
As 11-4 showed, what these 4 do depends on how the TD4 is built (they are undefined). This exercise puts 4 instructions there and makes the TD4 a little stronger.
In this exercise this TD4 is called **TD4X**.

## Instructions added

| Opcode | Instruction | Function | Added to the circuit |
| --- | --- | --- | --- |
| 1000 | OUT A | OUT ← A | (nothing. `TD4.v` already behaves this way) |
| 1010 | ADD A,B | A ← A + B | a path that feeds B to the other side of the adder |
| 1100 | JZ Im | PC ← Im if the zero flag is 1 | a 1-bit zero flag |
| 1101 | SUB A,B | A ← A − B | feed the inverse of B to the other side of the adder and set the carry in to 1 |

The original 12 instructions stay with the same functions. Programs A and B of 5-8 run on the TD4X unchanged.

- **OUT A** at 1000 behaves as "OUT ← A + Im" in `TD4.v` (11-4). With the immediate at 0 it is OUT A, so it becomes an official instruction.
  The IC mapping of 11-4 outputs B, so when adding it to a TD4 built from ICs, fix the decoder
- **SUB A,B** computes A + (inverse of B) + 1 in two's complement. The carry is 1 for "no borrow" (A ≥ B).
  A `JNC` right after `SUB A,B` jumps when A < B
- The **zero flag** becomes 1 when "the written result is 0". Like the carry of the TD4, **the flags are rewritten by every instruction**.
  `JZ` and `JNC` look at the result of the instruction just before (with another instruction in between, its result overwrites them)

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/plantuml/05-td4-add-instructions.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The inputs of the TD4X adder, with choices for y and cin added (the 3 in bold)

rectangle "Select x\nA / B / IN / 0" as X #E8F0FE
rectangle "Select y\nimmediate / **B** / **inverse of B**" as Y #FFF8E1
rectangle "cin\n0 / **1 (SUB)**" as CIN #FFF8E1
rectangle "Adder\nx + y + cin" as ADD #E6F4EA
rectangle "Destination\nA / B / OUT / PC" as DST #F3E5F5
rectangle "Flags\nC (carry)\n**Z (zero)**" as FLG #F3E5F5

X --> ADD
Y --> ADD
CIN --> ADD
ADD --> DST : 4 bits
ADD --> FLG : carry, zero or not
@enduml
```

</details>

The TD4 adder was "x + immediate". In the TD4X the instruction also chooses the other side (y) and the carry in (cin).
There is still one adder, and both `ADD A,B` and `SUB A,B` go through it.

## Verilog

`td4x.v` is rewritten so that a `case` decides x, y, cin, the destination and the jump condition for each instruction.
Like `td4_xrom` of 11-4, the ROM is outside; it takes the instruction and puts out the address. `td4x_rom`, with the ROM connected, is in the same file.
The ROM contents are read from a hex file with `$readmemh` and can be changed with `+rom=<name>` (used in 11-6).

`td4x.v`:

```verilog
// td4x.v  the TD4 with 4 instructions (OUT A, ADD A,B, JZ, SUB A,B) and a zero flag added (11-5)
// the 12 defined instructions behave the same as TD4.v (5-8). The ROM is outside: takes the instruction (op), puts out the address (pc_out)
module td4x (
    input  wire       clock,
    input  wire       reset_n,
    input  wire [3:0] in_port,
    input  wire [7:0] op,        // ROM output
    output wire [3:0] pc_out,    // ROM address
    output wire [3:0] out_port,
    output wire       flag_c,    // carry (1 = carry. Kept with the opposite polarity to TD4.v)
    output wire       flag_z     // zero (1 = result is 0)
);
    localparam [1:0] TO_A = 2'd0, TO_B = 2'd1, TO_OUT = 2'd2, TO_PC = 2'd3;

    reg [3:0] reg_a, reg_b, reg_out, pc;
    reg       c, z;
    assign out_port = reg_out;
    assign pc_out   = pc;
    assign flag_c   = c;
    assign flag_z   = z;

    wire [3:0] code = op[7:4];
    wire [3:0] im   = op[3:0];

    // the instruction decides the two adder inputs (x and y), the carry in (cin), the destination (dst) and the jump condition (take)
    reg [3:0] x, y;
    reg       cin, take;
    reg [1:0] dst;
    always @* begin
        x = 4'd0; y = im; cin = 1'b0; dst = TO_A; take = 1'b0;
        case (code)
            4'b0000: begin x = reg_a;   dst = TO_A;   end          // ADD A,Im
            4'b0001: begin x = reg_b;   dst = TO_A;   end          // MOV A,B
            4'b0010: begin x = in_port; dst = TO_A;   end          // IN  A
            4'b0011: begin              dst = TO_A;   end          // MOV A,Im
            4'b0100: begin x = reg_a;   dst = TO_B;   end          // MOV B,A
            4'b0101: begin x = reg_b;   dst = TO_B;   end          // ADD B,Im
            4'b0110: begin x = in_port; dst = TO_B;   end          // IN  B
            4'b0111: begin              dst = TO_B;   end          // MOV B,Im
            4'b1000: begin x = reg_a;   dst = TO_OUT; end          // OUT A      (added)
            4'b1001: begin x = reg_b;   dst = TO_OUT; end          // OUT B
            4'b1010: begin x = reg_a; y = reg_b; dst = TO_A; end   // ADD A,B    (added)
            4'b1011: begin              dst = TO_OUT; end          // OUT Im
            4'b1100: begin dst = TO_PC; take = z;  end             // JZ  Im     (added)
            4'b1101: begin x = reg_a; y = ~reg_b; cin = 1'b1; dst = TO_A; end  // SUB A,B (added)
            4'b1110: begin dst = TO_PC; take = ~c; end             // JNC Im
            default: begin dst = TO_PC; take = 1'b1; end           // JMP Im (1111)
        endcase
    end

    wire [4:0] sum = {1'b0, x} + {1'b0, y} + {4'd0, cin};

    always @(posedge clock or negedge reset_n) begin
        if (!reset_n) begin
            reg_a   <= 4'd0;
            reg_b   <= 4'd0;
            reg_out <= 4'd0;
            pc      <= 4'd0;
            c       <= 1'b0;
            z       <= 1'b0;
        end else begin
            if (dst == TO_A)   reg_a   <= sum[3:0];
            if (dst == TO_B)   reg_b   <= sum[3:0];
            if (dst == TO_OUT) reg_out <= sum[3:0];
            pc <= (dst == TO_PC && take) ? sum[3:0] : pc + 4'd1;
            c  <= sum[4];                 // as in the TD4, the flags are rewritten by every instruction
            z  <= (sum[3:0] == 4'd0);
        end
    end
endmodule

// td4x_rom  td4x with a 16-address ROM connected. The ROM contents are read with $readmemh
// the file can be changed with +rom=<name> (default ROMFILE)
module td4x_rom #(parameter ROMFILE = "05-td4x-sum.hex") (
    input  wire       clock,
    input  wire       reset_n,
    input  wire [3:0] in_port,
    output wire [3:0] pc_out,
    output wire [7:0] op,
    output wire [3:0] out_port,
    output wire       flag_c,
    output wire       flag_z
);
    reg [7:0]       rom [0:15];
    reg [8*256-1:0] fname;
    initial begin
`ifdef SYNTHESIS
        fname = 0;
        $readmemh(ROMFILE, rom);
`else
        if ($value$plusargs("rom=%s", fname)) $readmemh(fname, rom);
        else                                  $readmemh(ROMFILE, rom);
`endif
    end
    assign op = rom[pc_out];
    td4x cpu (.clock(clock), .reset_n(reset_n), .in_port(in_port), .op(op),
              .pc_out(pc_out), .out_port(out_port), .flag_c(flag_c), .flag_z(flag_z));
endmodule
```

- The carry is kept with the opposite polarity to `TD4.v` (1 = carry). `cflag` of `TD4.v` was active low to match Q_n of the 74HC74.
  The behavior seen from outside (the condition on which `JNC` jumps) is the same
- yosys cannot read `$value$plusargs`, so under `SYNTHESIS` (a mark that yosys defines) only the default file is read

## Program

The assembler is made in 11-6. In this exercise you write the hex by hand from the instruction table.

A program that adds 5+4+3+2+1 into A and outputs it (`sum.hex`). It decrements B from 5 and leaves with `JZ` when B reaches 0.

```text
// 05-td4x-sum.hex  add 5+4+3+2+1 into A and put it on OUT (11-5, machine code written by hand)
30 // 0: MOV A,0
75 // 1: MOV B,5
A0 // 2: ADD A,B      (added instruction)
5F // 3: ADD B,15     decrement B. The zero flag rises when it reaches 0
C6 // 4: JZ  6        (added instruction)
F2 // 5: JMP 2
80 // 6: OUT A        (added instruction)
F7 // 7: JMP 7        stop here
00 // 8
00 // 9
00 // 10
00 // 11
00 // 12
00 // 13
00 // 14
00 // 15
```

A program that outputs 1 if IN is 5 or more and 0 if it is less than 5 (`cmp.hex`). `JNC` looks at the borrow of `SUB A,B`.

```text
// 05-td4x-cmp.hex  put 1 on OUT if IN is 5 or more, 0 if less than 5 (11-5, machine code written by hand)
20 // 0: IN  A
75 // 1: MOV B,5
D0 // 2: SUB A,B      (added instruction) carry rises if A >= B (no borrow)
E6 // 3: JNC 6        there was a borrow (A < 5)
B1 // 4: OUT 1
F0 // 5: JMP 0
B0 // 6: OUT 0
F0 // 7: JMP 0
00 // 8
00 // 9
00 // 10
00 // 11
00 // 12
00 // 13
00 // 14
00 // 15
```

- `ADD B,15` is the same as B − 1 (adding 15 in 4 bits amounts to subtracting 1). If B is 1 or more, a carry comes out
- To do 5+4+3+2+1 on the original TD4, which has no A + B, you need a trick: line up `ADD A,Im` as many times as the loop runs, or count the passes with `JNC`

## Testbench

```verilog
// tb_td4x.v  test of td4x (11-5)
//  1. the 5+4+3+2+1 program: OUT = 15, clocks until it stops
//  2. the compare program: for IN = 0-15, OUT = (IN >= 5)
//  3. random programs of the 13 instructions both have (the 12 defined ones, and 1000, which also behaves as OUT A in TD4.v),
//     comparing td4x with td4_xrom (11-4; behaves as TD4.v of 5-8)
`timescale 1us/1ns
module tb_td4x;
    reg        clock = 0;
    reg        reset_n = 1;
    reg  [3:0] in_port = 0;
    reg  [7:0] rom [0:15];
    integer    seed = 1;
    integer    n, c, bad, ng, rnd, clocks;
    reg  [3:0] shared [0:12];

    wire [3:0] pc_x, out_x, pc_r, out_r;
    wire       c_x, z_x;
    td4x     ux (.clock(clock), .reset_n(reset_n), .in_port(in_port), .op(rom[pc_x]),
                 .pc_out(pc_x), .out_port(out_x), .flag_c(c_x), .flag_z(z_x));
    td4_xrom ur (.clock(clock), .reset_n(reset_n), .in_port(in_port), .op(rom[pc_r]),
                 .pc_out(pc_r), .out_port(out_r));

    wire [3:0] pc_s, out_s, pc_m, out_m;
    wire [7:0] op_s, op_m;
    wire       c_s, z_s, c_m, z_m;
    td4x_rom #(.ROMFILE("05-td4x-sum.hex")) us (.clock(clock), .reset_n(reset_n), .in_port(in_port),
        .pc_out(pc_s), .op(op_s), .out_port(out_s), .flag_c(c_s), .flag_z(z_s));
    td4x_rom #(.ROMFILE("05-td4x-cmp.hex")) um (.clock(clock), .reset_n(reset_n), .in_port(in_port),
        .pc_out(pc_m), .op(op_m), .out_port(out_m), .flag_c(c_m), .flag_z(z_m));

    task tick;
        begin
            clock = 1; #5;
            clock = 0; #5;
        end
    endtask

    task do_reset;
        begin
            reset_n = 0; #5; reset_n = 1; #5;
        end
    endtask

    initial begin
        shared[0] = 4'h0; shared[1] = 4'h1; shared[2]  = 4'h2; shared[3]  = 4'h3;
        shared[4] = 4'h4; shared[5] = 4'h5; shared[6]  = 4'h6; shared[7]  = 4'h7;
        shared[8] = 4'h8; shared[9] = 4'h9; shared[10] = 4'hB; shared[11] = 4'hE;
        shared[12] = 4'hF;
        ng = 0;

        // ---- 1. 5+4+3+2+1 (with +vcd, the waveform of this part only is kept)
        if ($test$plusargs("vcd")) begin
            $dumpfile("td4x_sum.vcd");
            $dumpvars(0, us);
        end
        do_reset;
        clocks = 0;
        while (pc_s != 4'd7 && clocks < 100) begin tick; clocks = clocks + 1; end
        $display("1. 5+4+3+2+1: OUT = %0d, %0d clocks to reach address 7 (JMP 7)", out_s, clocks);
        tick; tick;                  // keep in the waveform that OUT does not change after it stops
        $dumpoff;
        if (out_s != 4'd15) ng = ng + 1;

        // ---- 2. compare IN with 5
        bad = 0;
        for (n = 0; n < 16; n = n + 1) begin
            in_port = n[3:0];
            #1;
            do_reset;
            for (c = 0; c < 6; c = c + 1) tick;      // addresses 0-3 + OUT, 5 instructions (1 spare)
            if (out_m !== ((n >= 5) ? 4'd1 : 4'd0)) bad = bad + 1;
        end
        $display("2. compare IN = 0-15 with 5: %0d / 16 differ", bad);
        if (bad != 0) ng = ng + 1;

        // ---- 3. 500 random programs of 13 instructions x 64 clocks
        bad = 0;
        for (n = 0; n < 500; n = n + 1) begin
            for (c = 0; c < 16; c = c + 1) begin
                rnd = $random(seed);
                rom[c] = {shared[((rnd >>> 8) & 32'h00ff_ffff) % 13], rnd[3:0]};
            end
            do_reset;
            for (c = 0; c < 64; c = c + 1) begin
                rnd = $random(seed);
                in_port = rnd[3:0];
                #1;                      // do not change the input at the same time as the rising edge (avoid a race)
                tick;
                if ({pc_x, out_x, ux.reg_a, ux.reg_b, c_x} !==
                    {pc_r, out_r, ur.reg_a, ur.reg_b, ~ur.cflag}) bad = bad + 1;
            end
        end
        $display("3. 500 random programs of 13 instructions x 64 clocks: %0d mismatching clocks between td4x and TD4", bad);
        if (bad != 0) ng = ng + 1;

        if (ng == 0) $display("PASS");
        else         $display("FAIL: %0d", ng);
        $finish;
    end
endmodule
```

- In 3, the TD4X and `td4_xrom` of 11-4 (which behaves as `TD4.v` of 5-8) get the same ROM, and PC, OUT, A, B and carry are compared every clock.
  Only the 13 instructions both have (the original 12 and 1000) are used
- The input changes 1 µs after the rising edge of the clock. If it changes at the same time, simulators differ in whether
  they take the value "before" or "after" the change (when first written, only iverilog gave 15206 mismatching clocks)

## Run it

```bash
# bash on WSL2
cd 06-fpga/11-cpu/sim
sh 05-td4x-run.sh
```

`05-td4x-run.sh` runs lint, the tests in Verilator and iverilog, and synthesis in yosys together.
The `td4x.v` `tb_td4x.v` `sum.hex` `cmp.hex` of the text are stored in sim with `05-` added to the front of their names.
Lint passed with 0 warnings for both `td4x` and `td4x_rom` (Verilator 5.042, `-Wall`, `-Wno-DECLFILENAME` because of the names).

```text
1. 5+4+3+2+1: OUT = 15, 22 clocks to reach address 7 (JMP 7)
2. compare IN = 0-15 with 5: 0 / 16 differ
3. 500 random programs of 13 instructions x 64 clocks: 0 mismatching clocks between td4x and TD4
PASS
```

Verilator and iverilog gave the same output.

## Simulated waveforms

Running with `+vcd` kept the 25 clocks of 5+4+3+2+1 in a VCD (part 1 of `sim/05-td4x-tb.v`).
The VCD was read and drawn in the same form as a logic analyzer screen. The 10 µs clock is a value chosen in the testbench and has no meaning.
B never exceeds 5, so only its low 3 bits are shown.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/logic/05-td4-add-instructions.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 B reaches 0, JZ exits, OUT shows 15
device: generic
time: 25us/div
signals:
  CLK: edges 0s=0 10us=1 15us=0 20us=1 25us=0 30us=1 35us=0 40us=1 45us=0 50us=1 55us=0 60us=1 65us=0 70us=1 75us=0 80us=1 85us=0 90us=1 95us=0 100us=1 105us=0 110us=1 115us=0 120us=1 125us=0 130us=1 135us=0 140us=1 145us=0 150us=1 155us=0 160us=1 165us=0 170us=1 175us=0 180us=1 185us=0 190us=1 195us=0 200us=1 205us=0 210us=1 215us=0 220us=1 225us=0 230us=1 235us=0 240us=1 245us=0
  RST_N: edges 0s=0 5us=1
  PC3: low
  PC2: edges 0s=0 40us=1 60us=0 80us=1 100us=0 120us=1 140us=0 160us=1 180us=0 200us=1
  PC1: edges 0s=0 20us=1 40us=0 60us=1 80us=0 100us=1 120us=0 140us=1 160us=0 180us=1 200us=0 210us=1
  PC0: edges 0s=0 10us=1 20us=0 30us=1 40us=0 50us=1 60us=0 70us=1 80us=0 90us=1 100us=0 110us=1 120us=0 130us=1 140us=0 150us=1 160us=0 170us=1 180us=0 190us=1 200us=0 220us=1
  B2: edges 0s=0 20us=1 80us=0
  B1: edges 0s=0 80us=1 160us=0
  B0: edges 0s=0 20us=1 40us=0 80us=1 120us=0 160us=1 200us=0
  A3: edges 0s=0 70us=1
  A2: edges 0s=0 30us=1 70us=0 110us=1
  A1: edges 0s=0 150us=1
  A0: edges 0s=0 30us=1 110us=0 190us=1
  Z: edges 0s=0 10us=1 20us=0 200us=1 210us=0
  OUT3: edges 0s=0 220us=1
  OUT2: edges 0s=0 220us=1
  OUT1: edges 0s=0 220us=1
  OUT0: edges 0s=0 220us=1
buses:
  PC: PC3..PC0 hex
  B: B2..B0 hex
  A: A3..A0 hex
  OUT: OUT3..OUT0 hex
cursors: [205us, 225us]
```

</details>

## Values to check (values obtained by running the simulation)

| Time | What happened | PC (after) | A | B | Z | OUT |
| --- | --- | --- | --- | --- | --- | --- |
| 10 µs | `MOV A,0`. The result is 0, so the zero flag rises | 1 | 0 | 0 | 1 | 0 |
| 20 µs | `MOV B,5` | 2 | 0 | 5 | 0 | 0 |
| 30 µs | `ADD A,B` (1st) | 3 | 5 | 5 | 0 | 0 |
| 70, 110, 150 µs | `ADD A,B` (2nd–4th) | 3 | 9, C, E | 4, 3, 2 | 0 | 0 |
| 190 µs | `ADD A,B` (5th) | 3 | F | 1 | 0 | 0 |
| 200 µs | `ADD B,15` makes B 0. The zero flag rises | 4 | F | 0 | 1 | 0 |
| 210 µs | `JZ 6` jumps | 6 | F | 0 | 0 | 0 |
| 220 µs | `OUT A` | 7 | F | 0 | 0 | F |

- At cursor X1 = 205 µs in Fig. 2, Z = 1 and PC = 4 (`JZ` executes next). At X2 = 225 µs, OUT = 0xF (15)
- One pass of the loop is the 4 instructions `ADD A,B` `ADD B,15` `JZ` `JMP` = 4 clocks. The 5th pass does not go through `JMP`, so
  the first 2 instructions + 4 × 4 + 3 + 1 for `OUT A` make 22 clocks to reach address 7
- `JZ 6` itself also writes a result (0 + 6), so the zero flag returns to 0 at 210 µs

## Putting it on the FPGA

`td4_xrom` of 11-4 (the original TD4) and `td4x` were synthesized with yosys `synth_gowin` and compared.

```bash
# bash on WSL2
yosys -p "read_verilog td4x.v; synth_gowin -top td4x; stat"
```

| Circuit | Yosys 0.70+16 (OSS CAD Suite) | yosys 0.33 (`/usr/bin/yosys`) |
| --- | --- | --- |
| `td4_xrom` (original TD4) | LUT 30, MUX2 16, ALU 9, DFF 17 | LUT 78, MUX2 40, ALU 9, DFF 17 |
| `td4x` | LUT 37, MUX2 11, ALU 9, DFF 18 | LUT 144, MUX2 100, ALU 9, DFF 18 |

- The one extra DFF is the zero flag. The adder (ALU 9) did not grow. Even with more instructions, the circuit grows little if the adder is reused
- With the new yosys the total of LUT and MUX2 grew only by 2, from 46 to 48. The old yosys counts much larger (the same tendency as 10-4)
- Built from ICs, it would need a selector for y (two more 74HC153) or an XOR to invert B (74HC86), plus a NOR to detect zero (74HC4002 or similar) and
  a D flip-flop for the flag (the remaining half of the 74HC74) (estimate; not built)

## Verification by simulation

`sim/05-td4x-run.sh` was run with Verilator 5.042, iverilog 12, yosys 0.33 and Yosys 0.70+16.
The files are `sim/05-td4x.v` `sim/05-td4x-tb.v` `sim/05-td4x-sum.hex` `sim/05-td4x-cmp.hex` (the reference is `sim/04-td4-xrom.v`).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`td4x`, `td4x_rom`, `-Wall`) | 0 warnings | 0 | Agrees |
| 5+4+3+2+1 | OUT = 15, 22 clocks | same (Verilator, iverilog) | Agrees |
| Compare IN with 5 | all 16 cases match | 0 / 16 differ (both) | Agrees |
| 500 random programs of 13 instructions × 64 clocks | 0 mismatches with the TD4 | 0 clocks (both) | Agrees |
| Waveform of Fig. 2 | times and values in the table above | same | Agrees |
| Synthesis of `td4x` (Yosys 0.70+16) | LUT 37, MUX2 11, ALU 9, DFF 18 | LUT1 2 + LUT2 2 + LUT3 14 + LUT4 19, MUX2_LUT5 8 + LUT6 2 + LUT7 1, ALU 9, DFFC 6 + DFFCE 12 | Agrees |
| Synthesis of `td4x` (yosys 0.33) | LUT 144, MUX2 100 | LUT1 86 + LUT2 12 + LUT3 20 + LUT4 26, MUX2 56 + 28 + 12 + 4 | Agrees |

The part counts for building it from ICs are estimates and were not checked.

## Sources

Original work. The 4 added instructions go into free opcodes of the TD4. Making subtraction by "invert and add 1" is the standard way with two's complement.
The original instruction table follows `TD4.v` of [simpleTD4](https://github.com/asfdrwe/simpleTD4) (asfdrwe, MIT).
The TD4 itself is the CPU of Kaoru Tonami, 『CPU の創りかた』 ("How to build a CPU", Mainichi Communications, 2003).
