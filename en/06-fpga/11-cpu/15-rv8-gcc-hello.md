---
book: fpga
chapter: 11
id: 11-15
title: Widening your own RV32I to 8 instructions — running the Hello GCC produced
tier: 300
source: 自作 (突き合わせる相手の CPU は YosysHQ の PicoRV32、ISC ライセンス。picorv32.v はこのリポジトリに置かない。枠と uart_tx は 11-13・7-1 の物)
board: —
device: SIM
ja: 05f50b530127c8c3d8a49bfe784d1f301f4270c6
---

# 11-15 Widening your own RV32I to 8 instructions — running the Hello GCC produced

This exercise runs only in Verilator and iverilog on a PC. It builds nothing, so there is no wiring diagram and no Analog Discovery 3.
In place of an oscilloscope, the simulated waveforms are drawn in the form of a logic analyzer screen.

The 4-instruction CPU of 11-14 could run the Hello written in assembler, but the Hello that GCC produced in 11-13 stopped at its first `lui`.
The GCC Hello uses 7 kinds of instruction (LUI, ADDI, LBU, SW, BNE, JAL, JALR). The 4 that the 4-instruction CPU lacks are **LUI, JAL, JALR and BNE**.
This exercise adds these 4 to make 8 instructions and runs `13-hello.hex` **without changing a single bit**.
The check is the same as 11-14: compare the per-instruction records with PicoRV32. At the end, a C example that does not run on 8 instructions shows the limit.

## Decisions

| Item | Decision | Reason |
| --- | --- | --- |
| Instructions added | LUI, JAL, JALR, BNE | of the 7 kinds in the GCC Hello (`-Os`), the ones not in 11-14. BEQ does not appear in the GCC Hello but stays for the programs of 11-14 |
| Construction | added to `rv_cpu` of 11-14. No new states | all 4 finish in the single "execute" clock. No memory access |
| Clocks | the 4 added take 3 clocks | 2 for fetch and 1 for execute. Same as ADDI |
| JALR target | register + immediate with the lowest bit set to 0 | the RV32I rule |
| When the target is not a multiple of 4 | nothing special (not checked) | the frame ignores the low 2 address bits, so it fetches the same word. PicoRV32 stops by default. It does not occur in the GCC output or the random programs |
| Frame, testbench, Hello | as in 11-13 | an exercise that changes only the CPU |

## Formats of the added instructions

| Instruction | 31–25 | 24–20 | 19–15 | 14–12 | 11–7 | 6–0 | Function |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `lui rd, imm` | imm[31:25] | imm[24:20] | imm[19:15] | imm[14:12] | rd | 0110111 | rd ← imm (low 12 bits are 0) |
| `jal rd, target` | imm[20], imm[10:5] | imm[4:1], imm[11] | imm[19:15] | imm[14:12] | rd | 1101111 | rd ← PC + 4, PC ← PC + imm |
| `jalr rd, imm(rs1)` | imm[11:5] | imm[4:0] | rs1 | 000 | rd | 1100111 | rd ← PC + 4, PC ← (rs1 + imm) with the lowest bit set to 0 |
| `bne rs1, rs2, target` | imm[12], imm[10:5] | rs2 | rs1 | 001 | imm[4:1], imm[11] | 1100011 | PC ← PC + imm if rs1 ≠ rs2 |

- LUI makes numbers and addresses a 12-bit immediate cannot reach. `lui sp, 0x1` makes sp 0x1000 (the end of the 4 KB RAM). The low 12 bits are added with ADDI
- JAL and JALR write **the address of the next instruction** (PC + 4) to rd before jumping. This makes the pair of calling a function, `jal ra, main`, and returning, `jalr zero, 0(ra)` (`ret`), work. With rd as x0 it is a plain jump
- BNE is BEQ with funct3 changed to 001; the format is the same

## Verilog

Only the parts changed from `rv_cpu.v` of 11-14 are shown (the whole file is `sim/15-rv8-cpu.v`; it differs from 11-14 by 30 lines).

Decoding and immediates:

```verilog
    wire is_bne  = (opcode == 7'b1100011) && (funct3 == 3'b001);   // the 4 from here are the added instructions
    wire is_lui  = (opcode == 7'b0110111);
    wire is_jal  = (opcode == 7'b1101111);
    wire is_jalr = (opcode == 7'b1100111) && (funct3 == 3'b000);
```

```verilog
    wire [31:0] imm_u = {ir[31:12], 12'd0};                                      // LUI (upper 20 bits)
    wire [31:0] imm_j = {{11{ir[31]}}, ir[31], ir[19:12], ir[20], ir[30:21], 1'b0}; // JAL
```

The next PC, and the value written to the register:

```verilog
    wire [31:0] sum = a + (is_sw ? imm_s : imm_i);       // the ADDI result. The address for LBU and SW, the target for JALR
    wire        take   = (is_beq && (a == b)) || (is_bne && (a != b));
    wire [31:0] pc_4   = pc + 32'd4;                     // the next instruction. JAL and JALR write it to rd as the return address
    wire [31:0] pc_rel = pc + (is_jal ? imm_j : imm_b);  // target given as a difference from PC
    wire [31:0] pc_nxt = is_jalr ? {sum[31:1], 1'b0}     // JALR: register + immediate. The lowest bit is set to 0
                       : (is_jal || take) ? pc_rel : pc_4;
    // instructions that write a register in the execute clock, and the value
    wire        wr_exec = is_addi || is_lui || is_jal || is_jalr;
    wire [31:0] wd_exec = is_addi ? sum : is_lui ? imm_u : pc_4;
```

The first two branches of the execute state (`S_EXEC`):

```verilog
                if (wr_exec) begin
                    if (rd != 5'd0) begin regs[rd] <= wd_exec; ret_rd <= rd; ret_wdata <= wd_exec; end
                    pc <= pc_nxt; state <= S_FETCH; ret_valid <= 1'b1;
                end else if (is_beq || is_bne) begin
```

- The JALR target reuses the same adder `sum` as ADDI (register + I-type immediate). There are now 3 adders (`sum`, `pc_4`, `pc_rel`); 11-14 had 2
- 11-14 made "PC + 4 or PC + immediate" with one adder. JAL and JALR write PC + 4 to rd while jumping elsewhere, so PC + 4 is kept separately
- The value written to the register is a 3-way choice in `wd_exec` (the sum, the LUI immediate, the return address). There is still one place that writes

## Programs

The main one is `13-hello.hex` of 11-13, the GCC output used as it is. Two more were added.

- `sim/15-ops.S` (236 bytes): tries the 4 added instructions one by one. It tries 6 things: BNE jumping and not jumping, the 20 bits LUI places, a 32-bit number made by LUI and ADDI, the return address of JAL,
  the return address and lowest bit of JALR, and calling and returning from a function, printing `A`–`F` as each passes
- `sim/15-two.c`: the C below. It calls `put` twice, keeping it as a function

```c
/* two.c  calls put twice (11-15). main saves its return address (ra) on the stack and reads it back, so LW appears, which the 8 instructions lack */
#define UART_TX (*(volatile unsigned int *)0xFFFFFFF8u)

__attribute__((noinline)) static void put(const char *s)
{
    while (*s)
        UART_TX = *s++;
}

int main(void)
{
    put("Hello, ");
    put("RISC-V!\n");
    return 0;
}
```

The random programs use `14-rv-rand.py` of 11-14 with `--isa rv8`. It mixes in LUI, JAL, JALR and BNE. JAL and branches only jump forward.
JALR jumps after the target address is made by the ADDI just before it (every other time the lowest bit is left at 1).

## Run it

```bash
# bash on WSL2
cd 06-fpga/11-cpu/sim
PICORV32=<where you fetched it>/picorv32/picorv32.v sh 15-rv8-run.sh
```

```text
ops: 236 bytes. Instruction kinds: addi 22  bne 10  jal 9  jalr 2  lbu 3  lui 2  sw 11
same as 15-ops.hex
two: 101 bytes. Instruction kinds: addi 7  bne 1  jal 5  jalr 2  lbu 1  lui 1  lw 1  sw 3
same as 15-two.hex
lint rv_frame + rv_cpu (8 instructions): 0 warnings
== 13-hello.hex (own 8 instructions)
UART: "Hello, RISC-V!\n" (15 characters, 0 framing errors)
68 instructions: ADDI 19 LBU 15 SW 16 BEQ 0 BNE 15 LUI 1 JAL 1 JALR 1 other 0
first start bit: clock 29. Waited 32564 clocks for the UART
halt: exit_code = 0, 68 instructions, 32830 clocks (266 without waits), trap = 0, bad_addr = 0
== 13-hello.hex (PicoRV32)
halt: exit_code = 0, 68 instructions, 32852 clocks (414 without waits), trap = 0, bad_addr = 0
same in Verilator and iverilog
the 69-line instruction record and 31-line access record are the same as PicoRV32
== 14-hello.hex (own 8 instructions)
UART: "Hello, RISC-V!\n" (15 characters, 0 framing errors)
79 instructions: ADDI 16 LBU 16 SW 16 BEQ 31 BNE 0 LUI 0 JAL 0 JALR 0 other 0
first start bit: clock 17. Waited 32522 clocks for the UART
halt: exit_code = 0, 79 instructions, 32823 clocks (301 without waits), trap = 0, bad_addr = 0
== 14-hello.hex (PicoRV32)
halt: exit_code = 0, 79 instructions, 32846 clocks (464 without waits), trap = 0, bad_addr = 0
same in Verilator and iverilog
the 80-line instruction record and 32-line access record are the same as PicoRV32
== 14-ops.hex (own 8 instructions)
UART: "ABCDEFGH\n" (9 characters, 0 framing errors)
63 instructions: ADDI 29 LBU 7 SW 11 BEQ 16 BNE 0 LUI 0 JAL 0 JALR 0 other 0
first start bit: clock 18. Waited 18533 clocks for the UART
halt: exit_code = 0, 63 instructions, 18758 clocks (225 without waits), trap = 0, bad_addr = 0
== 14-ops.hex (PicoRV32)
halt: exit_code = 0, 63 instructions, 18773 clocks (349 without waits), trap = 0, bad_addr = 0
same in Verilator and iverilog
the 64-line instruction record and 18-line access record are the same as PicoRV32
== 15-ops.hex (own 8 instructions)
UART: "ABCDEF\n" (7 characters, 0 framing errors)
49 instructions: ADDI 20 LBU 3 SW 9 BEQ 0 BNE 10 LUI 2 JAL 3 JALR 2 other 0
first start bit: clock 18. Waited 13903 clocks for the UART
halt: exit_code = 0, 49 instructions, 14074 clocks (171 without waits), trap = 0, bad_addr = 0
== 15-ops.hex (PicoRV32)
halt: exit_code = 0, 49 instructions, 14089 clocks (245 without waits), trap = 0, bad_addr = 0
same in Verilator and iverilog
the 50-line instruction record and 12-line access record are the same as PicoRV32
== 15-two.hex (own 8 instructions)
UART: "Hello, RISC-V!\n" (15 characters, 0 framing errors)
trap: stopped at an instruction it cannot execute. 91 instructions, 32845 clocks, pc = 00000044
== 15-two.hex (PicoRV32)
UART: "Hello, RISC-V!\n" (15 characters, 0 framing errors)
halt: exit_code = 0, 95 instructions, 32899 clocks (543 without waits), trap = 0, bad_addr = 0
of 200 random programs (28503 instructions executed in total), 0 differ from PicoRV32
== yosys 0.33 synth_gowin rv_cpu (8 instructions)
ALU 93  DFF 4  DFFR 10  DFFRE 96  LUT1 1363  LUT2 136  LUT3 98  LUT4 359  MUX2_LUT5 844  MUX2_LUT6 417  MUX2_LUT7 208  MUX2_LUT8 103  RAM16SDP4 32
== Yosys 0.70+16 synth_gowin rv_cpu (8 instructions)
ALU 93  DFF 4  DFFR 10  DFFRE 96  LUT1 100  LUT2 37  LUT3 180  LUT4 169  MUX2_LUT5 111  MUX2_LUT6 28  MUX2_LUT7 10  MUX2_LUT8 4  RAM16SDP4 32
PASS (all)
```

The two programs of 11-14 (`14-hello.hex`, `14-ops.hex`) also run on the 8-instruction CPU with the same clock counts as in 11-14. The added instructions did not break the earlier 4.

## Simulated waveforms

The figure draws the start of the GCC Hello, 1 µs from 100 ns. Clock counting and times are the same as 11-13 (clock n is at n × 37.037 ns). Only the low 6 bits of PC are shown.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/logic/15-rv8-gcc-hello.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 jal to main (0x14), TXD 19 clocks later
device: generic
time: 100ns/div
start: 100ns
signals:
  CLK: clock 27MHz
  S1: edges 100ns=0 666.667ns=1 740.741ns=0 962.963ns=1 1037.037ns=0
  S0: edges 100ns=1 111.111ns=0 185.185ns=1 222.222ns=0 296.296ns=1 333.333ns=0 407.407ns=1 444.444ns=0 518.519ns=1 555.556ns=0 629.63ns=1 666.667ns=0 814.815ns=1 851.852ns=0 925.926ns=1 962.963ns=0
  VALID: edges 100ns=0 111.111ns=1 185.185ns=0 222.222ns=1 296.296ns=0 333.333ns=1 407.407ns=0 444.444ns=1 518.519ns=0 555.556ns=1 629.63ns=0 666.667ns=1 814.815ns=0 851.852ns=1 925.926ns=0 962.963ns=1
  READY: edges 100ns=0 148.148ns=1 185.185ns=0 259.259ns=1 296.296ns=0 370.37ns=1 407.407ns=0 481.481ns=1 518.519ns=0 592.593ns=1 629.63ns=0 703.704ns=1 740.741ns=0 777.778ns=1 814.815ns=0 888.889ns=1 925.926ns=0 1000ns=1 1037.037ns=0 1074.074ns=1
  WR: edges 100ns=0 962.963ns=1 1037.037ns=0
  PC5: edges 100ns=0 740.741ns=1
  PC4: edges 100ns=0 333.333ns=1 740.741ns=0
  PC3: edges 100ns=0 222.222ns=1 333.333ns=0 444.444ns=1 740.741ns=0 1037.037ns=1
  PC2: edges 100ns=0 111.111ns=1 222.222ns=0 333.333ns=1 444.444ns=0 555.556ns=1 740.741ns=0 851.852ns=1 1037.037ns=0
  PC1: low
  PC0: low
  TXD: edges 100ns=1 1037.037ns=0
buses:
  STATE: S1 S0 dec
  PC: PC5..PC0 hex
cursors: [333.333ns, 1037.037ns]
```

</details>

- PC advances 0x00 (`lui`), 0x04 (`addi`), 0x08 (`jal`), 3 clocks each, and at X1 (clock 9) jumps to 0x14. `jal ra, main` executed and ra got 0x0C
- The `li` (ADDI) at 0x14 and 0x18 take 3 clocks each, the `lbu` at 0x1C takes 5 clocks (STATE = 2 for 2 clocks), and the `addi` at 0x20 takes 3
- The `sw` at 0x24 starts writing to the UART at clock 26 (WR = 1), and at X2 (clock 28) TXD falls. ΔX (delta X) = 703.7 ns = 19 clocks
- PicoRV32 took 42 clocks to the same point (Fig. 2 of 11-13)

## Values to check (values obtained by running the simulation)

The GCC Hello (`13-hello.hex`) was run on 3 CPUs.

| Item | PicoRV32 (11-13) | Own 4 instructions (11-14) | Own 8 instructions | What it shows |
| --- | --- | --- | --- | --- |
| Characters out of the UART | `Hello, RISC-V!` and a new line | none (`trap` at `lui`) | `Hello, RISC-V!` and a new line | adding 4 made the GCC output run |
| Instructions executed | 68 | 1 | 68 | ADDI 19, SW 16, LBU 15, BNE 15, LUI 1, JAL 1, JALR 1 |
| Instruction record | (reference) | — | 69 lines match | address, machine code, register written and value are the same |
| Clocks without waits | 414 | — | 266 | the own CPU takes 0.64 times. 266 = 3 × 37 + 5 × 31 |
| Per instruction | 6.1 clocks | — | 3.9 clocks | 5 for LBU and SW, 3 for the others |
| Until it stops | 32 852 clocks | — | 32 830 clocks | the difference is 22 clocks. Waiting for the UART is 99 % |
| First start bit | clock 42 | — | clock 28 (X2 of Fig. 1) | the testbench notices in the next clock, so it prints 29 |

| Check | Result |
| --- | --- |
| Trial of the added instructions (`15-ops.hex`) | `ABCDEF` and a new line. 49 instructions, the records match PicoRV32 |
| The two programs of 11-14 | same output and same clock counts as 11-14. The records match PicoRV32 |
| Random programs (8 instructions) | of 200 programs and 28 503 instructions, 0 differ from PicoRV32 |

Whether the comparison works was checked by breaking it on purpose, as in 11-14 (the changed versions are not kept in the folder).

| How it was broken | 200 random programs | Trial of the added instructions |
| --- | --- | --- |
| The lowest bit of the JALR target is not set to 0 | 197 differ | stops at `ABCD!` |
| BNE changed to "jump if equal" | 200 differ | stops at `!` |

## The limit of 8 instructions

Passing `15-two.c` through GCC gives 8 kinds of instruction: **LW** joins the 7.

- Before calling `put`, `main` saves its own return address (ra) on the stack (`sw ra,12(sp)`), because calling `put` overwrites ra. Before returning it reads it back with `lw ra,12(sp)`
- The 8-instruction CPU stops at the `lw` at address 0x44, after printing both strings (91 instructions, `trap`). PicoRV32 goes on to `halt` in 95 instructions
- **C in which a function calls a function cannot return without LW.** The Hello of 11-13 ran because GCC inlined `put` into `main`, leaving one level of call
- There is no register-to-register addition (ADD) either. C that writes `a + b` does not run. The C that 8 instructions can handle goes only as far as loops that step a number by 1 and read and write

Adding LW, ADD, SUB, shifts and magnitude comparisons leads to the whole of RV32I. That is PicoRV32, and 11-16 and 11-17 that follow use PicoRV32.
To widen your own CPU, the method is the same as in this exercise: pick out the missing instructions from GCC output, add them, and compare with PicoRV32.

## Putting it on the FPGA

Only `rv_cpu` was synthesized with yosys `synth_gowin` (without the frame RAM).

| Circuit | Yosys 0.70+16 (OSS CAD Suite) | yosys 0.33 (`/usr/bin/yosys`) |
| --- | --- | --- |
| Own 4 instructions (11-14) | LUT 359, MUX2 109, ALU 63, DFF 109, RAM16SDP4 32 | LUT 654, MUX2 261, ALU 63, DFF 109, RAM16SDP4 32 |
| Own 8 instructions | LUT 486, MUX2 153, ALU 93, DFF 110, RAM16SDP4 32 | LUT 1956, MUX2 1572, ALU 93, DFF 110, RAM16SDP4 32 |
| PicoRV32 (counted in 11-14) | LUT 1351, MUX2 285, ALU 352, DFF 573, RAM16SDP4 32 | LUT 1747, MUX2 406, ALU 424, DFF 573, RAM16SDP4 32 |

- ALU grew from 63 to 93, by one more adder (30)
- Adding 4 instructions grew the LUTs from 359 to 486 (Yosys 0.70+16). About a third of PicoRV32
- With yosys 0.33, LUT and MUX2 grew more than 3 times. This is thought to be because the versions build the 3-way choice of the register value differently, but the cause was not checked. The numbers change a lot with the tool version (8-18)
- Not placed and routed

## Verification by simulation

`sim/15-rv8-run.sh` was run with xPack GNU RISC-V Embedded GCC 15.2.0, Python 3.12, Verilator 5.042, iverilog 12, yosys 0.33 and Yosys 0.70+16.
PicoRV32 is `ef203c2` of YosysHQ/picorv32. The files are `sim/15-rv8-cpu.v` `sim/15-ops.S` `sim/15-ops.hex` `sim/15-two.c` `sim/15-two.hex`
(frame, testbench and Hello are `sim/13-rv-frame.v` `sim/13-rv-tb.v` `sim/13-hello.hex`; random programs come from `sim/14-rv-rand.py`).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, frame and CPU) | 0 warnings | 0 | Agrees |
| Difference from 11-14 | 30 lines | 30 lines by `diff` | Agrees |
| GCC Hello | 15 characters, 68 instructions, 32 830 clocks, 266 without waits | same (Verilator, iverilog) | Agrees |
| Comparison with PicoRV32 | the records match | all 4 match (69, 80, 64, 50 lines) | Agrees |
| Trial of the added instructions | `ABCDEF` and a new line, 49 instructions | same | Agrees |
| Random programs | all 200 match | 0 differ (28 503 instructions) | Agrees |
| The two versions broken on purpose | are caught | 197 and 200 differ. The trial gives `ABCD!` and `!` | Agrees |
| `15-two.hex` | 8 instructions `trap` at the `lw` at 0x44, PicoRV32 reaches `halt` | `trap` after 91 instructions (pc = 0x44), `halt` after 95 | Agrees |
| Fig. 1 | clocks 9, 26, 28 | values read from the VCD turned into a per-clock table | Agrees |
| Synthesis | the table above | as in the output of "Run it" (LUT and MUX2 add up the counts of each kind) | Agrees |

Place and route and checking on hardware were not done (a SIM exercise). Behavior when the target is not a multiple of 4 was not checked.

## Sources

- Original work. The formats of LUI, JAL, JALR, BNE, and the rule that JALR sets the lowest bit to 0, come from the RV32I chapter of Volume I of
  [The RISC-V Instruction Set Manual](https://github.com/riscv/riscv-isa-manual)
- The rule that the return address goes into ra and the caller saves it on the stack is the calling convention of the [RISC-V ELF psABI](https://github.com/riscv-non-isa/riscv-elf-psabi-doc)
- The reference for comparison is [PicoRV32](https://github.com/YosysHQ/picorv32) (YosysHQ, ISC license)

See also: [RISC-V (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/RISC-V)
