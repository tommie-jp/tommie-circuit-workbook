---
book: fpga
chapter: 11
id: 11-14
title: Building a 4-instruction RV32I — Hello with only ADDI, LBU, SW and BEQ
tier: 300
source: 自作 (突き合わせる相手の CPU は YosysHQ の PicoRV32、ISC ライセンス。picorv32.v はこのリポジトリに置かない。枠と uart_tx は 11-13・7-1 の物)
board: —
device: SIM
ja: 4e9f2db95a3ed52f142b0a43427e1ee37bfd78a0
---

# 11-14 Building a 4-instruction RV32I — Hello with only ADDI, LBU, SW and BEQ

This exercise runs only in Verilator and iverilog on a PC. It builds nothing, so there is no wiring diagram and no Analog Discovery 3.
In place of an oscilloscope, the simulated waveforms are drawn in the form of a logic analyzer screen.

In 11-13 the ready-made PicoRV32 was plugged into the socket of the frame (`rv_frame`) to print Hello. In this exercise **a CPU of your own** goes into the same socket.
RV32I has about 40 instructions, but Hello needs only 4: **ADDI** to add, **LBU** to read one byte, **SW** to write one word, and **BEQ** to jump if equal.
You write a CPU that executes only these 4 and run a Hello written in assembler.
Whether it is right is checked by running the same machine code on PicoRV32 and comparing the per-instruction records.

The frame, the bus rules and the testbench stay exactly as in 11-13. Running the Hello that GCC produced is 11-15, which widens the instructions to 8.

## Decisions

| Item | Decision | Reason |
| --- | --- | --- |
| Instructions | ADDI, LBU, SW, BEQ | make a number, read, write, branch. Without any one of them the Hello loop cannot be written |
| Other instructions | stop without executing and set `trap` to 1 | silently skipping an unknown instruction hides mistakes |
| Registers | 32, x0–x31. x0 always reads 0 | the RV32I rule. Comparing with 0 and immediates from address 0 both use x0 |
| Making addresses | a 12-bit immediate from x0 (−2048 to 2047) | there is no LUI to make upper addresses. The string goes below address 2047 and the UART is at −8 (0xFFFF_FFF8). That is why the frame's I/O is at the very top (11-13) |
| Unconditional jump | `beq zero, zero, target` | x0 always equals x0. It stands in for JAL |
| How an instruction proceeds | fetch → execute → (LBU and SW only) memory read or write, one step at a time in a state machine | built the same way as `cpu8` of 11-11. A frame read or write takes 2 clocks, so an instruction takes 3 or 5 clocks |
| SW address | word boundaries (multiples of 4) only. Otherwise `trap` | the frame RAM works in words. PicoRV32 also stops in the same place by default |

## Instruction formats

Every RV32I instruction is 32 bits, and its kind is set by the low 7 bits (opcode) and bits 14–12 (funct3). Register numbers are in the same place in every format.

| Instruction | 31–25 | 24–20 | 19–15 | 14–12 | 11–7 | 6–0 |
| --- | --- | --- | --- | --- | --- | --- |
| `addi rd, rs1, imm` | imm[11:5] | imm[4:0] | rs1 | 000 | rd | 0010011 |
| `lbu rd, imm(rs1)` | imm[11:5] | imm[4:0] | rs1 | 100 | rd | 0000011 |
| `sw rs2, imm(rs1)` | imm[11:5] | rs2 | rs1 | 010 | imm[4:0] | 0100011 |
| `beq rs1, rs2, target` | imm[12], imm[10:5] | rs2 | rs1 | 000 | imm[4:1], imm[11] | 1100011 |

- Immediates are signed, and the sign is always bit 31. The BEQ immediate is "the difference from the address of this instruction"; it is a multiple of 2, so the lowest bit is not stored
- Assemble one by hand. For `sw a3, -8(zero)`, −8 in 12 bits is `1111111 11000`, a3 is x13 (`01101`) and zero is x0, so
  `1111111 01101 00000 010 11000 0100011` = 0xFED02C23. This is the same word as at address 0x24 of the GCC output of 11-13
- `beq a3, zero, done` jumps +16 from address 0x08 to 0x18 (rearranging `0 000000 1000 0`), giving `0000000 00000 01101 000 10000 1100011` = 0x00068863

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/plantuml/14-rv4-four-instructions.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Inside the 4-instruction rv_cpu. Two adders, for "ADDI result and address" and for "next PC"

rectangle "PC" as PC #FFF8E1
rectangle "IR (instruction)" as IR #FFF8E1
rectangle "Decode\nopcode, funct3\nimmediates I, S, B" as DEC #E8F0FE
rectangle "Registers\nx0-x31" as REG #F3E5F5
rectangle "Adder 1\na + immediate" as ADD #E6F4EA
rectangle "Compare\na == b" as CMP #E6F4EA
rectangle "Adder 2\nPC + 4 or PC + immediate" as NPC #E6F4EA
rectangle "addr (address)" as AD #FFF8E1
rectangle "Frame (rv_frame)\nRAM, UART" as MEM

MEM --> IR : fetch
IR --> DEC
DEC --> REG : rs1, rs2, rd
REG --> ADD : a
DEC --> ADD : immediate
ADD --> REG : ADDI result
ADD --> AD : LBU, SW address
AD --> MEM : mem_addr
REG --> MEM : SW value (b)
MEM --> REG : LBU byte
REG --> CMP : a, b
CMP --> NPC : jump or not
PC --> NPC
NPC --> PC
PC --> MEM : mem_addr
@enduml
```

</details>

## States

| State | Bus | At the end of this clock |
| --- | --- | --- |
| `S_FETCH` (0) | `mem_valid` = 1, `mem_instr` = 1, address is PC | when `mem_ready` comes, IR ← the word read, go to `S_EXEC` |
| `S_EXEC` (1) | nothing | ADDI: write the register. BEQ: compare. Both advance PC and go to `S_FETCH`. LBU, SW: put the address in `addr` and go to `S_MEM`. Others: go to `S_TRAP` |
| `S_MEM` (2) | `mem_valid` = 1, address is `addr`. `mem_wstrb` = 1111 for SW | when `mem_ready` comes, LBU writes the byte read to the register. Advance PC and go to `S_FETCH` |
| `S_TRAP` (3) | nothing. `trap` = 1 | stopped until reset |

The frame returns ready in the clock after valid, so `S_FETCH` and `S_MEM` take 2 clocks each. **ADDI and BEQ take 3 clocks, LBU and SW take 5.**
If the UART is busy sending, `S_MEM` waits until ready comes. The CPU has no circuit for waiting; "do not advance the state until ready comes" is all it takes.

## Verilog

`rv_cpu.v` (own 4-instruction version). The 10 signals of its socket are the same as the PicoRV32 version of 11-13.

```verilog
// rv_cpu.v (own 4-instruction version)  RV32I with only ADDI, LBU, SW, BEQ (11-14). The socket to the frame (rv_frame) is the same as the PicoRV32 version
// an instruction goes fetch (S_FETCH) → execute (S_EXEC) → memory read or write (S_MEM, LBU and SW only)
// any other instruction stops in S_TRAP and sets trap to 1
module rv_cpu (
    input  wire        clk,
    input  wire        resetn,     // 0 resets (PC = 0)
    output wire        mem_valid,
    output wire        mem_instr,
    input  wire        mem_ready,
    output wire [31:0] mem_addr,
    output wire [31:0] mem_wdata,
    output wire [3:0]  mem_wstrb,
    input  wire [31:0] mem_rdata,
    output wire        trap
);
    localparam [1:0] S_FETCH = 2'd0, S_EXEC = 2'd1, S_MEM = 2'd2, S_TRAP = 2'd3;

    reg [1:0]  state;
    reg [31:0] pc, ir, addr;
    reg [31:0] regs [0:31];        // x0-x31. x0 always reads 0 (never written)

    // decode the instruction. opcode is the low 7 bits, funct3 is bits 14-12
    wire [6:0] opcode = ir[6:0];
    wire [2:0] funct3 = ir[14:12];
    wire [4:0] rd     = ir[11:7];
    wire [4:0] rs1    = ir[19:15];
    wire [4:0] rs2    = ir[24:20];
    wire is_addi = (opcode == 7'b0010011) && (funct3 == 3'b000);
    wire is_lbu  = (opcode == 7'b0000011) && (funct3 == 3'b100);
    wire is_sw   = (opcode == 7'b0100011) && (funct3 == 3'b010);
    wire is_beq  = (opcode == 7'b1100011) && (funct3 == 3'b000);

    // immediates. In every format the top bit of the instruction (ir[31]) is the sign
    wire [31:0] imm_i = {{20{ir[31]}}, ir[31:20]};                               // ADDI, LBU
    wire [31:0] imm_s = {{20{ir[31]}}, ir[31:25], ir[11:7]};                     // SW
    wire [31:0] imm_b = {{19{ir[31]}}, ir[31], ir[7], ir[30:25], ir[11:8], 1'b0}; // BEQ

    wire [31:0] a   = (rs1 == 5'd0) ? 32'd0 : regs[rs1];
    wire [31:0] b   = (rs2 == 5'd0) ? 32'd0 : regs[rs2];
    wire [31:0] sum = a + (is_sw ? imm_s : imm_i);       // the ADDI result. The address for LBU and SW
    wire        take   = is_beq && (a == b);
    wire [31:0] pc_nxt = pc + (take ? imm_b : 32'd4);

    assign mem_valid = (state == S_FETCH) || (state == S_MEM);
    assign mem_instr = (state == S_FETCH);
    assign mem_addr  = (state == S_FETCH) ? pc : {addr[31:2], 2'b00};   // reads and writes are by word
    assign mem_wdata = b;
    assign mem_wstrb = (state == S_MEM && is_sw) ? 4'b1111 : 4'b0000;
    assign trap      = (state == S_TRAP);

    // LBU: pick one byte of the word read by the low 2 bits of the address (lower address = lower bits = little endian)
    wire [31:0] lbu_val = {24'd0, mem_rdata[{addr[1:0], 3'b000} +: 8]};

    // record of completed instructions (the testbench compares it with rvfi_* of PicoRV32)
    /* verilator lint_off UNUSEDSIGNAL */
    reg        ret_valid;
    reg [31:0] ret_pc, ret_insn, ret_wdata;
    reg [4:0]  ret_rd;
    /* verilator lint_on UNUSEDSIGNAL */

    always @(posedge clk) begin
        ret_valid <= 1'b0;
        if (!resetn) begin
            state <= S_FETCH; pc <= 32'd0; ir <= 32'd0; addr <= 32'd0;
            ret_pc <= 32'd0; ret_insn <= 32'd0; ret_rd <= 5'd0; ret_wdata <= 32'd0;
        end else case (state)
            S_FETCH: if (mem_ready) begin ir <= mem_rdata; state <= S_EXEC; end
            S_EXEC: begin
                ret_pc <= pc; ret_insn <= ir; ret_rd <= 5'd0; ret_wdata <= 32'd0;
                if (is_addi) begin
                    if (rd != 5'd0) begin regs[rd] <= sum; ret_rd <= rd; ret_wdata <= sum; end
                    pc <= pc_nxt; state <= S_FETCH; ret_valid <= 1'b1;
                end else if (is_beq) begin
                    pc <= pc_nxt; state <= S_FETCH; ret_valid <= 1'b1;
                end else if (is_lbu || (is_sw && sum[1:0] == 2'b00)) begin
                    addr <= sum; state <= S_MEM;
                end else begin
                    state <= S_TRAP; ret_valid <= 1'b1;      // unknown instruction, SW not on a word boundary
                end
            end
            S_MEM: if (mem_ready) begin
                if (is_lbu && rd != 5'd0) begin regs[rd] <= lbu_val; ret_rd <= rd; ret_wdata <= lbu_val; end
                pc <= pc_nxt; state <= S_FETCH; ret_valid <= 1'b1;
            end
            default: ;                                       // S_TRAP: stopped until reset
        endcase
    end
endmodule
```

- Decoding only compares opcode and funct3. If it is none of the 4, it goes to `S_TRAP`
- Immediates rearrange instruction bits per format and extend the sign. The tangled order of `imm_b` comes from the rule that keeps the sign at bit 31 and the register numbers in the same place in every format
- `sum` is one adder: the result for ADDI, the address for LBU and SW. `pc_nxt` is the other adder
- x0 gives 0 where it is read when `rs1 == 0`, and writes check `rd != 0`. Entry 0 of the memory is never used
- LBU reads a word and selects 8 bits with the low 2 bits of the address. The upper 24 bits are 0 (no sign extension; LB extends the sign)
- `ret_*` is a record the testbench looks at; it does not leave the circuit. It disappears in synthesis

## Program

Hello (`hello.S`). The GNU assembler (included in the GCC of 11-13) turns it into machine code.

```text
# hello.S  print Hello with only the 4 instructions ADDI, LBU, SW, BEQ (11-14)
# addresses are made only with 12-bit immediates from x0 (-2048 to 2047). The string is below address 2047, the UART is at -8 (0xFFFFFFF8)
    .text
    .globl _start
_start:
    addi  a5, zero, %lo(msg)    # a5 ← address of the string
loop:
    lbu   a3, 0(a5)             # a3 ← one character
    beq   a3, zero, done        # end if 0
    sw    a3, -8(zero)          # write to the UART (the frame holds it until the transmitter is free)
    addi  a5, a5, 1
    beq   zero, zero, loop      # always jumps (in place of an unconditional jump)
done:
    sw    zero, -4(zero)        # stop signal. exit_code = 0
halt:
    beq   zero, zero, halt
msg:
    .asciz "Hello, RISC-V!\n"
```

```bash
# bash on WSL2
riscv-none-elf-gcc -march=rv32i -mabi=ilp32 -nostdlib -T link.ld -o hello.elf hello.S
riscv-none-elf-objdump -d -M no-aliases hello.elf
```

```text
   0:  02000793  addi  a5,zero,32
   4:  0007c683  lbu   a3,0(a5)
   8:  00068863  beq   a3,zero,18 <done>
   c:  fed02c23  sw    a3,-8(zero)
  10:  00178793  addi  a5,a5,1
  14:  fe0008e3  beq   zero,zero,4 <loop>
  18:  fe002e23  sw    zero,-4(zero)
  1c:  00000063  beq   zero,zero,1c <halt>
```

- 8 instructions (32 bytes), 48 bytes with the string. Smaller than the GCC Hello of 11-13 (68 bytes), because there is no stack and no call to `main`
- `-M no-aliases` prints without aliases. With `li` or `beqz` in the output, it is harder to see that it fits in 4 instructions
- The `link.ld` of 11-13 is used as it is (`.text` from address 0)

A program that tries the instructions one by one (`sim/14-ops.S`, 308 bytes) was also written. It tries 8 things in order: negative immediates, overflow, writing to x0, a BEQ that does not jump, the order of the 4 bytes,
LBU not extending the sign, reading back after SW with LBU, and a BEQ jumping backward, printing `A`–`H` to the UART as each passes. On a failure it prints `!` and stops.

## Testbench

The testbench is `tb_rv.v` of 11-13 as it is. Only the CPU file given to it changes; the frame and the testbench are the same. The check has 3 stages.

1. **Hello and the instruction trial**: whether the characters read back from the UART pin are `Hello, RISC-V!` and `ABCDEFGH`
2. **Comparison with PicoRV32**: run the same `.hex` on PicoRV32 too and compare the `+trace=` records with `cmp`.
   The instruction record is one line per instruction (address, machine code, register written, value written), and the access record one line per data read or write (address, value)
3. **Random programs**: `sim/14-rv-rand.py` makes a `.hex` of 150 random instructions from the 4. 200 of them run on both CPUs and the records are compared

A random program first sets x1–x31 to random values and fills the data area (0x400–0x7FF) with random values. SW writes into the data area on word boundaries, and branches only jump forward, so it always ends.
The machine code is assembled inside Python, which also checks "the instruction formats" by a path separate from the assembler output.
Times are not compared. PicoRV32 and the own CPU take different numbers of clocks, but **the sequence of executed instructions and the values written to registers and memory should be the same**.

## Run it

```bash
# bash on WSL2
cd 06-fpga/11-cpu/sim
PICORV32=<where you fetched it>/picorv32/picorv32.v sh 14-rv4-run.sh
```

The `rv_cpu.v` and `hello.S` of the text are stored in sim as `14-rv4-cpu.v` and `14-hello.S`. Without GCC, the stored `14-hello.hex` and `14-ops.hex` are used.

```text
hello.S: 48 bytes. Instruction kinds: addi 2  beq 3  lbu 1  sw 2
same as 14-hello.hex
ops.S: 308 bytes. Instruction kinds: addi 29  beq 25  lbu 7  sw 13
same as 14-ops.hex
lint rv_frame + rv_cpu (4 instructions): 0 warnings
== 14-hello.hex (own 4 instructions)
UART: "Hello, RISC-V!\n" (15 characters, 0 framing errors)
79 instructions: ADDI 16 LBU 16 SW 16 BEQ 31 BNE 0 LUI 0 JAL 0 JALR 0 other 0
first start bit: clock 17. Waited 32522 clocks for the UART
halt: exit_code = 0, 79 instructions, 32823 clocks (301 without waits), trap = 0, bad_addr = 0
== 14-hello.hex (PicoRV32)
halt: exit_code = 0, 79 instructions, 32846 clocks (464 without waits), trap = 0, bad_addr = 0
same in Verilator and iverilog
the 80-line instruction record and 32-line access record are the same as PicoRV32
== 14-ops.hex (own 4 instructions)
UART: "ABCDEFGH\n" (9 characters, 0 framing errors)
63 instructions: ADDI 29 LBU 7 SW 11 BEQ 16 BNE 0 LUI 0 JAL 0 JALR 0 other 0
first start bit: clock 18. Waited 18533 clocks for the UART
halt: exit_code = 0, 63 instructions, 18758 clocks (225 without waits), trap = 0, bad_addr = 0
== 14-ops.hex (PicoRV32)
halt: exit_code = 0, 63 instructions, 18773 clocks (349 without waits), trap = 0, bad_addr = 0
same in Verilator and iverilog
the 64-line instruction record and 18-line access record are the same as PicoRV32
== 13-hello.hex (own 4 instructions)
trap: stopped at an instruction it cannot execute. 1 instruction, 4 clocks, pc = 00000000
of 200 random programs (32035 instructions executed in total), 0 differ from PicoRV32
== yosys 0.33 synth_gowin rv_cpu (4 instructions)
ALU 63  DFF 4  DFFR 10  DFFRE 95  LUT1 326  LUT2 95  LUT3 117  LUT4 116  MUX2_LUT5 157  MUX2_LUT6 69  MUX2_LUT7 24  MUX2_LUT8 11  RAM16SDP4 32
== Yosys 0.70+16 synth_gowin rv_cpu (4 instructions)
ALU 63  DFF 4  DFFR 10  DFFRE 95  LUT1 100  LUT2 48  LUT3 67  LUT4 144  MUX2_LUT5 73  MUX2_LUT6 23  MUX2_LUT7 9  MUX2_LUT8 4  RAM16SDP4 32
PASS (all)
```

The GCC Hello of 11-13 (`13-hello.hex`) stops at its first instruction, `lui`. **The 4-instruction CPU cannot run GCC output.** 11-15 fixes this.

## Simulated waveforms

The figure draws the first 1 µs (27 clocks) of Hello. Clock counting and times are the same as 11-13 (clock n is at n × 37.037 ns). Only the low 5 bits of PC are shown.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/logic/14-rv4-four-instructions.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 3 or 5 clocks each, TXD falls 2 after sw
device: generic
time: 100ns/div
signals:
  CLK: clock 27MHz
  S1: edges 0ns=0 222.222ns=1 296.296ns=0 518.519ns=1 592.593ns=0 925.926ns=1
  S0: edges 0ns=0 74.074ns=1 111.111ns=0 185.185ns=1 222.222ns=0 370.37ns=1 407.407ns=0 481.481ns=1 518.519ns=0 666.667ns=1 703.704ns=0 777.778ns=1 814.815ns=0 888.889ns=1 925.926ns=0
  VALID: edges 0ns=1 74.074ns=0 111.111ns=1 185.185ns=0 222.222ns=1 370.37ns=0 407.407ns=1 481.481ns=0 518.519ns=1 666.667ns=0 703.704ns=1 777.778ns=0 814.815ns=1 888.889ns=0 925.926ns=1
  READY: edges 0ns=0 37.037ns=1 74.074ns=0 148.148ns=1 185.185ns=0 259.259ns=1 296.296ns=0 333.333ns=1 370.37ns=0 444.444ns=1 481.481ns=0 555.556ns=1 592.593ns=0 629.63ns=1 666.667ns=0 740.741ns=1 777.778ns=0 851.852ns=1 888.889ns=0 962.963ns=1
  INSTR: edges 0ns=1 74.074ns=0 111.111ns=1 185.185ns=0 296.296ns=1 370.37ns=0 407.407ns=1 481.481ns=0 592.593ns=1 666.667ns=0 703.704ns=1 777.778ns=0 814.815ns=1 888.889ns=0
  WR: edges 0ns=0 518.519ns=1 592.593ns=0
  PC4: edges 0ns=0 592.593ns=1 814.815ns=0
  PC3: edges 0ns=0 296.296ns=1 592.593ns=0
  PC2: edges 0ns=0 111.111ns=1 296.296ns=0 407.407ns=1 592.593ns=0 703.704ns=1
  PC1: low
  PC0: low
  TXD: edges 0ns=1 592.593ns=0
buses:
  STATE: S1 S0 dec
  PC: PC4..PC0 hex
cursors: [518.519ns, 592.593ns]
```

</details>

- The instructions go `addi` (3 clocks), `lbu` (5), `beq` (3), `sw` (5). STATE is 0 (fetch) for 2 clocks and 1 (execute) for 1 clock. The `lbu` at PC = 0x04 and the `sw` at 0x0C add 2 clocks of 2 (memory)
- At X1 (clock 14) `sw` starts writing to the UART (WR = 1). READY at clock 15, and at X2 (clock 16) TXD falls. ΔX (delta X) = 74.1 ns = 2 clocks is the same as Fig. 2 of 11-13, because the frame is the same
- The `beq zero, zero, loop` at PC = 0x14 sends PC back to 0x04. There is no prefetch, so no fetch is thrown away
- PicoRV32 took 42 clocks to the first character (11-13). This one takes 16. There is no stack setup and no call to `main`, and each instruction takes fewer clocks

## Values to check (values obtained by running the simulation)

| Item | Own 4 instructions | PicoRV32 | What it shows |
| --- | --- | --- | --- |
| Characters out of the UART | `Hello, RISC-V!` and a new line | same | 4 instructions print Hello |
| Instructions executed | 79 (BEQ 31, ADDI 16, LBU 16, SW 16) | the same 79 | 5 instructions per character. One more than the GCC Hello (4) because it checks for the terminating 0 every time |
| Instruction record | — | 80 lines match | address, machine code, register written and value do not differ in a single instruction |
| Clocks without waits | 301 | 464 | the own CPU does the same work in 0.65 times the clocks of PicoRV32 |
| Clocks per instruction | 3 for ADDI and BEQ, 5 for LBU and SW | 4 and 7 (11-13) | 301 = 3 × 47 + 5 × 32 |
| Until it stops | 32 823 clocks | 32 846 clocks | the difference is 23 clocks (0.07 %). Most is waiting for the UART, so changing the CPU changes little |
| Random programs | 200 programs, 32 035 instructions | 0 differ | within the 4 instructions it behaves the same as PicoRV32 |
| GCC Hello | `trap` at `lui` | runs | not enough instructions (11-15) |

Whether the comparison works was checked by breaking it on purpose. With one line changed so that LBU extends the sign, all 200 random programs differed from PicoRV32,
and the instruction trial stopped at `ABCDE!` (the changed version is not kept in the folder).

## Putting it on the FPGA

Only `rv_cpu` was synthesized with yosys `synth_gowin` (without the frame RAM). PicoRV32 uses its default parameters.

| Circuit | Yosys 0.70+16 (OSS CAD Suite) | yosys 0.33 (`/usr/bin/yosys`) |
| --- | --- | --- |
| Own 4 instructions | LUT 359, MUX2 109, ALU 63, DFF 109, RAM16SDP4 32 | LUT 654, MUX2 261, ALU 63, DFF 109, RAM16SDP4 32 |
| PicoRV32 | LUT 1351, MUX2 285, ALU 352, DFF 573, RAM16SDP4 32 | LUT 1747, MUX2 406, ALU 424, DFF 573, RAM16SDP4 32 |

- The 63 ALUs are two adders (32 + 31; PC advances in multiples of 4). The 32 registers became LUT RAM (RAM16SDP4)
- The 4-instruction CPU needs about a quarter of the LUTs of PicoRV32, because it has only 4 instructions and no shifts, magnitude comparisons or interrupts
- Placing and routing on a real FPGA is 11-17 (PicoRV32). The CPU of this exercise goes only as far as synthesis; it was not placed and routed

## Verification by simulation

`sim/14-rv4-run.sh` was run with xPack GNU RISC-V Embedded GCC 15.2.0, Python 3.12, Verilator 5.042, iverilog 12, yosys 0.33 and Yosys 0.70+16.
PicoRV32 is `ef203c2` of YosysHQ/picorv32. The files are `sim/14-rv4-cpu.v` `sim/14-hello.S` `sim/14-ops.S` `sim/14-hello.hex` `sim/14-ops.hex` `sim/14-rv-rand.py`
(the frame and testbench are `sim/13-rv-frame.v` and `sim/13-rv-tb.v`).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| Machine code | Hello 48 bytes, trial 308 bytes. Only 4 kinds | same. The rebuilt `.hex` matches the stored one | Agrees |
| The 2 words assembled by hand | 0xFED02C23, 0x00068863 | same as addresses 0x0C and 0x08 of `objdump` | Agrees |
| lint (`-Wall`, frame and CPU) | 0 warnings | 0 | Agrees |
| Hello | 15 characters, 79 instructions, 32 823 clocks, 301 without waits | same (Verilator, iverilog) | Agrees |
| Instruction trial | `ABCDEFGH` and a new line, 63 instructions | same | Agrees |
| Comparison with PicoRV32 | the records match | Hello 80 lines and 32 lines, trial 64 lines and 18 lines match | Agrees |
| Random programs | all 200 match | 0 differ (32 035 instructions) | Agrees |
| Version broken on purpose | is caught | all 200 differ. The trial gives `ABCDE!` with exit_code = 1 | Agrees |
| GCC Hello | `trap` | `trap` at the first instruction | Agrees |
| Fig. 2 | times and values in the table | values read from the VCD turned into a per-clock table | Agrees |
| Synthesis | the table above | as in the output of "Run it" (LUT and MUX2 add up the counts of each kind) | Agrees |

Place and route and checking on hardware were not done (a SIM exercise).

## Sources

- Original work. The instruction formats (opcode, funct3, immediate layout) and the x0 rule come from the RV32I chapter of Volume I of [The RISC-V Instruction Set Manual](https://github.com/riscv/riscv-isa-manual)
- The reference for comparison is [PicoRV32](https://github.com/YosysHQ/picorv32) (YosysHQ, ISC license). The record of completed instructions is the `rvfi_*` output with `RISCV_FORMAL` (11-13)
- Proceeding through fetch, execute and memory with a state machine is built the same way as 11-11

See also: [RISC-V (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/RISC-V)
