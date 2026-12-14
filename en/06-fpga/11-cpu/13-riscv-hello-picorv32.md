---
book: fpga
chapter: 11
id: 11-13
title: Turning C into RV32I machine code and printing Hello on PicoRV32 — a frame in which the CPU can be swapped
tier: 300
source: 自作 (CPU は YosysHQ の PicoRV32、ISC ライセンス。picorv32.v はこのリポジトリに置かず、公開のリポジトリから取ってくる。uart_tx は 7-1 の物)
board: —
device: SIM
ja: b3b90726d047d3e8aec8ef4cb16c9f1baed869da
---

# 11-13 Turning C into RV32I machine code and printing Hello on PicoRV32 — a frame in which the CPU can be swapped

This exercise runs only in Verilator and iverilog on a PC. Nothing is built, so there is no wiring diagram and no Analog Discovery 3.
Instead of an oscilloscope, the simulated waveforms are drawn in the form of a logic analyzer screen.

The CPUs up to 11-11 had instruction sets of our own design, so programs could only be written with our own assembler (11-6).
From this exercise on we use **RISC-V** RV32I. RV32I is a 32-bit instruction set with a published specification, and GCC can generate machine code for it.
Hello written in C is turned into machine code by GCC, run on the ready-made CPU [PicoRV32](https://github.com/YosysHQ/picorv32), and the characters are read back from the UART pin.

The other aim is the **frame**. RAM and UART are separated from the CPU, and the socket (bus) into which a CPU plugs is fixed.
In 11-14 and 11-15, a CPU of our own is plugged into the same socket of this frame, runs the same machine code, and is compared with PicoRV32.
The Linux of Chapter 13 ran a large RV64GC core (mmRISC-2) as it came. Here, the other way round, we build up from the minimum that Hello needs.

## Decisions

| Item | Decision | Reason |
| --- | --- | --- |
| Instruction set | RV32I (`-march=rv32i -mabi=ilp32`) | Only the basic integer instructions. No multiply, no compressed instructions |
| RAM | 4 KB (1024 words) from address 0. Instructions, data and stack all live here | On reset PicoRV32 fetches from address 0. Same "readable on the next clock" form as the FPGA block RAM (11-17) |
| I/O addresses | 0xFFFF_FFF4 output pins, 0xFFFF_FFF8 UART transmit, 0xFFFF_FFFC stop signal | The top of the address space. **Reachable with a 12-bit immediate from x0**, as in `sw a3,-8(zero)`. The 4-instruction CPU of 11-14 has no LUI to build upper address bits |
| Bus | `mem_valid`, `mem_instr`, `mem_ready`, `mem_addr`, `mem_wdata`, `mem_wstrb`, `mem_rdata` | The names and meanings of PicoRV32's port, as they are. The CPU sets valid to 1 and waits; the frame returns ready |
| UART | 115 200 bps, 8N1. If the next character is written while one is being sent, **ready is not returned and the CPU waits** | The program needs no "wait until the transmitter is free" code. Even the 4-instruction CPU can print Hello |
| How to stop | Writing to 0xFFFF_FFFC sets `halt` to 1 | The testbench learns that it is finished. The return value of `main` is written |
| Clock | 27 MHz | Same as the crystal of the Tang Nano 20K and 9K (11-17). One bit is 234 clocks |
| How the CPU plugs in | The frame instantiates a module named `rv_cpu`. Which file's `rv_cpu` is read along with it decides the CPU | The CPU can be swapped without changing a single character of the frame file |

The output pin address is used from 11-16 on. This exercise does not write to it.

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/plantuml/13-riscv-hello-picorv32.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The frame (rv_frame) splits addresses 4 ways. The CPU plugs into the rv_cpu socket

rectangle "rv_cpu\n(PicoRV32 plugged in)" as CPU #E6F4EA
rectangle "rv_frame" as F {
  rectangle "Address decode\nis_ram, is_pin\nis_uart, is_halt" as DEC #FFF8E1
  rectangle "RAM 4 KB\nfrom 0x0000_0000\n(hello.hex)" as RAM #FFF8E1
  rectangle "Output pins\n0xFFFF_FFF4" as PIN #FFF8E1
  rectangle "uart_tx (7-1)\n0xFFFF_FFF8" as U #FFF8E1
  rectangle "Stop signal\n0xFFFF_FFFC" as H #FFF8E1
  rectangle "Return ready\n(UART waits until free)" as RDY #E8F0FE
}
rectangle "Testbench\n(reads characters back from TXD)" as TB

CPU --> DEC : valid, addr\nwdata, wstrb
DEC --> RAM
DEC --> PIN
DEC --> U
DEC --> H
RAM --> CPU : rdata
RDY --> CPU : ready
U --> RDY : busy
U --> TB : TXD
H --> TB : halt
@enduml
```

</details>

## Turning C into machine code

The tool is GCC for RISC-V. This exercise used version 15.2.0 of [xPack GNU RISC-V Embedded GCC](https://github.com/xpack-dev-tools/riscv-none-elf-gcc-xpack) (`riscv-none-elf-gcc`).
It runs with no OS and no library, so three sources are needed: `start.S`, which runs right after reset; `link.ld`, which decides where things go; and `hello.c`, the body.

`start.S`:

```text
# start.S  The first code to run on reset (11-13). Sets the bottom of the stack, calls main, writes the return value to the stop signal
    .section .text.start
    .globl _start
_start:
    lui   sp, %hi(_stack_top)
    addi  sp, sp, %lo(_stack_top)
    jal   ra, main
    sw    a0, -4(zero)          # 0xFFFFFFFC: stop signal
1:  jal   zero, 1b              # loop here forever
```

`link.ld`:

```text
/* link.ld  Put everything in the frame's RAM (4 KB from address 0) (11-13) */
MEMORY { RAM (rwx) : ORIGIN = 0x00000000, LENGTH = 4096 }
SECTIONS {
  .text   : { *(.text.start) *(.text*) } > RAM
  .rodata : { *(.rodata*) *(.srodata*) } > RAM
  .data   : { *(.data*) *(.sdata*) } > RAM
  .bss    : { *(.bss*) *(.sbss*) *(COMMON) } > RAM
  _stack_top = ORIGIN(RAM) + LENGTH(RAM);
}
```

`hello.c`:

```c
/* hello.c  Write one character at a time to the UART address (11-13). The frame holds the CPU until the previous character is sent, so no wait code is written */
#define UART_TX (*(volatile unsigned int *)0xFFFFFFF8u)

static void put(const char *s)
{
    while (*s)
        UART_TX = *s++;
}

int main(void)
{
    put("Hello, RISC-V!\n");
    return 0;
}
```

- `.text.start` is placed first, so `_start` lands at address 0. C's `main` cannot be called until the stack pointer `sp` is set
- `volatile` marks "do not omit writes to this address". Without it, GCC may merge the 15 writes to the same address into the last one
- `-ffreestanding -nostdlib` links neither the standard library nor the default startup code

```bash
# bash on WSL2
riscv-none-elf-gcc -march=rv32i -mabi=ilp32 -Os -ffreestanding -nostdlib -Wall \
  -T link.ld -o hello.elf start.S hello.c
riscv-none-elf-objcopy -O binary hello.elf hello.bin
od -An -tx4 -v -w4 hello.bin | tr -d ' ' > hello.hex      # one word per line (the $readmemh form)
riscv-none-elf-objdump -d hello.elf
```

The output of `objdump` (disassembly). From the left: address, machine code, instruction.

```text
00000000 <_start>:
   0:  00001137  lui   sp,0x1
   4:  00010113  mv    sp,sp
   8:  00c000ef  jal   14 <main>
   c:  fea02e23  sw    a0,-4(zero) # fffffffc
  10:  0000006f  j     10 <_start+0x10>

00000014 <main>:
  14:  03400793  li    a5,52
  18:  04300713  li    a4,67
  1c:  0007c683  lbu   a3,0(a5)
  20:  00178793  addi  a5,a5,1
  24:  fed02c23  sw    a3,-8(zero) # fffffff8
  28:  fee79ae3  bne   a5,a4,1c <main+0x8>
  2c:  00000513  li    a0,0
  30:  00008067  ret
```

- 68 bytes in all (17 words): 13 instructions, followed by the 16 bytes of the string from address 0x34
- `put` was inlined into `main`. GCC knows the length of the string, so instead of looking for the terminating 0 it rewrote the loop to run until the address reaches 67 (0x43)
- `mv` `li` `j` `ret` are aliases; the machine code is `addi`, `addi`, `jal`, `jalr`. Counted up, there are only **7 kinds: ADDI 5, SW 2, JAL 2, and one each of LUI, LBU, BNE and JALR**
- The write to the UART is the single instruction `sw a3,-8(zero)`. 0xFFFF_FFF8 is −8, so it is reachable with an immediate from `zero` (x0), the register that is always 0

Without optimization (`-O0`) it becomes 168 bytes, and because variables are kept on the stack, `lw` (6 of them) is added, making 8 kinds.
What 11-15 puts on our own CPU is the 7-kind `-Os` version above.

## Verilog

`rv_frame.v` is the frame and `rv_cpu.v` is the CPU socket. `uart_tx` is the one from 7-1, used as it is.

`rv_frame.v`:

```verilog
// rv_frame.v  Frame for an RV32I CPU (11-13). Splits addresses into RAM, output pins, UART transmit and stop signal
//   from 0x0000_0000  RAM (MEM_WORDS words. Program, data and stack all live here)
//   0xFFFF_FFF4    8 output pins. Each bit written as 1 toggles (used from 11-16)
//   0xFFFF_FFF8    UART transmit. Sends the low 8 bits written as one character. While the previous one is being sent, ready is not returned and the CPU waits
//   0xFFFF_FFFC    Stop signal. Writing sets halt = 1; the low 8 bits written become exit_code
// The CPU is a module named rv_cpu. Which file's rv_cpu is read along with this decides the CPU
// Bus contract: the CPU sets mem_valid to 1 and waits. When the frame sets mem_ready to 1 for one clock, that read or write is done
module rv_frame #(
    parameter integer MEM_WORDS = 1024,          // 4 KB
    /* verilator lint_off UNUSEDPARAM */         // HEX is not used with RV_RAM_INIT
    parameter         HEX       = "hello.hex",   // initial RAM contents (one word per line, 8 hex digits)
    /* verilator lint_on UNUSEDPARAM */
    parameter integer CLK_HZ    = 27_000_000,
    parameter integer BAUD      = 115_200
) (
    input  wire       clk,
    input  wire       rst,        // synchronous reset (1 = reset)
    output wire       txd,
    output reg  [7:0] pin,
    output reg        halt,
    output reg  [7:0] exit_code,
    output wire       trap,       // the CPU hit an instruction it cannot execute and stopped
    output reg        bad_addr    // read or write of an address where nothing is
);
    localparam integer AW = $clog2(MEM_WORDS);

    /* verilator lint_off UNUSEDSIGNAL */        // the frame does not use mem_instr or the low 2 address bits
    wire        mem_valid, mem_instr;
    wire [31:0] mem_addr;
    /* verilator lint_on UNUSEDSIGNAL */
    reg         mem_ready;
    wire [31:0] mem_wdata;
    wire [3:0]  mem_wstrb;
    wire [31:0] mem_rdata;

    rv_cpu cpu (.clk(clk), .resetn(!rst), .mem_valid(mem_valid), .mem_instr(mem_instr),
                .mem_ready(mem_ready), .mem_addr(mem_addr), .mem_wdata(mem_wdata),
                .mem_wstrb(mem_wstrb), .mem_rdata(mem_rdata), .trap(trap));

    // address decode
    wire is_ram  = (mem_addr[31:AW+2] == {(30-AW){1'b0}});
    wire is_io   = (mem_addr[31:4] == 28'hFFFF_FFF);
    wire is_pin  = is_io && (mem_addr[3:2] == 2'b01);
    wire is_uart = is_io && (mem_addr[3:2] == 2'b10);
    wire is_halt = is_io && (mem_addr[3:2] == 2'b11);
    wire req     = mem_valid && !mem_ready;      // a new read or write has arrived
    wire wr      = (mem_wstrb != 4'b0000);

    // RAM: the value read appears on the clock after the address is given (same form as FPGA block RAM). Writes are per byte
    reg [31:0] ram [0:MEM_WORDS-1];
    reg [31:0] ram_q;
    wire [AW-1:0] widx = mem_addr[AW+1:2];
`ifdef RV_RAM_INIT
    // where there are no files (the Soft-FPGA of the Pico 2), the contents are held as a list of initial assignments (5-26. Used in 11-16)
    initial begin
`include "ram_init.vh"
    end
`else
`ifndef SYNTHESIS
    reg [8*256-1:0] fname;
`endif
    initial begin
`ifndef SYNTHESIS
        if ($value$plusargs("hex=%s", fname)) $readmemh(fname, ram);
        else
`endif
        $readmemh(HEX, ram);
    end
`endif
    always @(posedge clk)
        if (req && is_ram) begin
            ram_q <= ram[widx];
            if (mem_wstrb[0]) ram[widx][7:0]   <= mem_wdata[7:0];
            if (mem_wstrb[1]) ram[widx][15:8]  <= mem_wdata[15:8];
            if (mem_wstrb[2]) ram[widx][23:16] <= mem_wdata[23:16];
            if (mem_wstrb[3]) ram[widx][31:24] <= mem_wdata[31:24];
        end

    // UART transmit (uart_tx of 7-1)
    reg        tx_start;
    reg  [7:0] tx_data;
    wire       tx_busy;
    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_tx (
        .clk(clk), .rst(rst), .data(tx_data), .start(tx_start), .txd(txd), .busy(tx_busy));

    // return ready. RAM, stop signal and output pins on the next clock; a UART write waits until the transmitter is free
    reg sel_ram;
    always @(posedge clk) begin
        mem_ready <= 1'b0;
        tx_start  <= 1'b0;
        if (rst) begin
            pin <= 8'd0; halt <= 1'b0; exit_code <= 8'd0; bad_addr <= 1'b0;
            sel_ram <= 1'b0; tx_data <= 8'd0;
        end else if (req) begin
            sel_ram <= is_ram;
            if (is_uart && wr) begin
                if (!tx_busy) begin
                    tx_data   <= mem_wdata[7:0];
                    tx_start  <= 1'b1;
                    mem_ready <= 1'b1;
                end
            end else begin
                mem_ready <= 1'b1;
                if (is_pin  && wr) pin <= pin ^ mem_wdata[7:0];
                if (is_halt && wr) begin halt <= 1'b1; exit_code <= mem_wdata[7:0]; end
                if (!is_ram && !is_io) bad_addr <= 1'b1;
            end
        end
    end

    // value read: RAM as it is. For I/O, only the UART address reads "1 while sending"; the rest read 0
    reg [31:0] io_q;
    always @(posedge clk)
        if (req) io_q <= is_uart ? {31'd0, tx_busy} : (is_pin ? {24'd0, pin} : 32'd0);
    assign mem_rdata = sel_ram ? ram_q : io_q;
endmodule
```

`rv_cpu.v` (PicoRV32 version):

```verilog
// rv_cpu.v (PicoRV32 version)  Plugs PicoRV32 into the CPU socket of the frame (rv_frame) (11-13)
// PicoRV32 parameters are left at their defaults. Unused ports (look-ahead, coprocessor, interrupts, trace) are closed off
module rv_cpu (
    input  wire        clk,
    input  wire        resetn,     // 0 = reset
    output wire        mem_valid,  // wants to read or write
    output wire        mem_instr,  // this read is an instruction fetch
    input  wire        mem_ready,  // the frame answered
    output wire [31:0] mem_addr,
    output wire [31:0] mem_wdata,
    output wire [3:0]  mem_wstrb,  // bytes to write (0000 = read)
    input  wire [31:0] mem_rdata,
    output wire        trap
);
    /* verilator lint_off PINCONNECTEMPTY */
    picorv32 u (
        .clk(clk), .resetn(resetn), .trap(trap),
        .mem_valid(mem_valid), .mem_instr(mem_instr), .mem_ready(mem_ready),
        .mem_addr(mem_addr), .mem_wdata(mem_wdata), .mem_wstrb(mem_wstrb), .mem_rdata(mem_rdata),
        .mem_la_read(), .mem_la_write(), .mem_la_addr(), .mem_la_wdata(), .mem_la_wstrb(),
        .pcpi_valid(), .pcpi_insn(), .pcpi_rs1(), .pcpi_rs2(),
        .pcpi_wr(1'b0), .pcpi_rd(32'd0), .pcpi_wait(1'b0), .pcpi_ready(1'b0),
        .irq(32'd0), .eoi(), .trace_valid(), .trace_data());
    /* verilator lint_on PINCONNECTEMPTY */
endmodule
```

- `req` means "valid has arrived and ready has not been returned yet". On the clock after ready is returned, the CPU has not yet dropped valid, so that clock is excluded to avoid accepting the same read or write twice
- RAM captures the address on the `req` clock and puts the value on `ram_q` on the next clock. `mem_ready` also becomes 1 on that clock. Every read or write takes **2 clocks**
- A UART write issues `tx_start` and `mem_ready` only when `tx_busy` is 0. While it is 1 nothing happens, so the CPU keeps valid asserted and waits. **The circuit needed to make it wait is the one line `if (!tx_busy)`**
- If the upper 28 address bits are all 1, it is I/O. An address that is neither RAM nor I/O raises `bad_addr` and returns ready (the CPU is not stopped)
- Defining `RV_RAM_INIT` holds the RAM contents as a list of `initial` assignments (`ram_init.vh`) instead of `$readmemh`. It is used on the Pico 2, which has no files (11-16). This exercise does not define it
- The 10 ports of `rv_cpu` become the contract our own CPUs meet in the rest of this chapter

## Testbench

The testbench (`tb_rv.v`) runs the frame at 27 MHz and 115 200 bps as they are, and **reads the characters back from the TXD pin**. Only the part that reads characters is shown (the full text is `sim/13-rv-tb.v`).

```verilog
    // read TXD back. First bit 1.5 bits after the falling edge, then every bit
    reg  [7:0] text [0:255];
    integer    nchar, phase, nb, first_start, nfe;
    reg        rx_busy, txd_d;
    reg  [7:0] sh;
    always @(posedge clk) if (!rst) begin
        clocks = clocks + 1;                     // clocks since reset was released
        if ((halt || trap) && endclk < 0) endclk = clocks;   // clock at which it stopped
        if (!rx_busy) begin
            if (txd_d && !txd) begin
                rx_busy = 1; nb = 0; phase = DIV + DIV / 2 - 1;
                if (first_start < 0) first_start = clocks;
            end
        end else if (phase != 0) phase = phase - 1;
        else if (nb < 8) begin sh[nb] = txd; nb = nb + 1; phase = DIV - 1; end
        else begin
            if (!txd) nfe = nfe + 1;             // a stop bit of 0 is a framing error
            if (nchar < 256) begin text[nchar] = sh; nchar = nchar + 1; end
            rx_busy = 0;
        end
        txd_d = txd;
    end
```

- It does not peek at `tx_data` inside the frame; it assembles characters from the pin waveform. If the baud-rate divider or the bit order were wrong, the characters would be garbled here
- Completed instructions are counted with `rvfi_valid`, `rvfi_pc_rdata`, `rvfi_insn`, `rvfi_rd_addr` and `rvfi_rd_wdata`, which appear when PicoRV32 is read with `RISCV_FORMAL` defined.
  With `+trace=`, a record of one line per instruction (address, machine code, register written, value written) is left in a file. 11-14 and 11-15 compare it with the record of our own CPU
- The number of bus fetches is not the number of instructions. PicoRV32 reads the next instruction ahead and discards it when a branch is taken (Fig. 2)

## Run it

```bash
# bash on WSL2
git clone https://github.com/YosysHQ/picorv32
cd 06-fpga/11-cpu/sim
PICORV32=<where you cloned it>/picorv32/picorv32.v sh 13-rv-run.sh
```

`13-rv-run.sh` runs the machine-code build with GCC, lint, and the runs in Verilator and iverilog. If there is no GCC, it uses the `13-hello.hex` that is provided.
The `rv_frame.v` `rv_cpu.v` `tb_rv.v` and `start.S` `link.ld` `hello.c` of the text are stored in sim under names prefixed with `13-`.

```text
riscv-none-elf-gcc (xPack GNU RISC-V Embedded GCC x86_64) 15.2.0: hello.bin 68 bytes, 17 words
instruction kinds: addi 5  bne 1  jal 2  jalr 1  lbu 1  lui 1  sw 2
same as 13-hello.hex
lint: of 43 warnings, 0 in the frame and socket files
UART: "Hello, RISC-V!\n" (15 characters, 0 framing errors)
68 instructions: ADDI 19 LBU 15 SW 16 BEQ 0 BNE 15 LUI 1 JAL 1 JALR 1 others 0
first start bit: clock 43. Waited for the UART 32438 clocks
halt: exit_code = 0, 68 instructions, 32852 clocks (414 without waits), trap = 0, bad_addr = 0
Verilator and iverilog give the same output and the same instruction record (69 lines)
-O0: 168 bytes. instruction kinds: addi 14  bne 1  jal 4  jalr 2  lbu 2  lui 1  lw 6  sw 8
-O0: 166 instructions: ADDI 42 LBU 31 SW 36 BEQ 0 BNE 16 LUI 1 JAL 3 JALR 2 others 35 halt: exit_code = 0, 166 instructions, 33015 clocks (1025 without waits), trap = 0, bad_addr = 0
PASS
```

All 43 lint warnings are inside `picorv32.v` (21 blocking assignments, 7 unnamed generate blocks, 15 unused signals) and are left untouched.

## Simulated waveforms

Clocks are counted from 1 at the first rising edge after reset is released. The time of clock n is n × 37.037 ns (27 MHz).
The write of the first character `H` to the UART is drawn for 1 µs starting at 1.2 µs. Only the low 8 bits of the address are shown.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/logic/13-riscv-hello-picorv32-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 SW writes H to 0xFFFFFFF8, TXD starts 2 clocks later
device: generic
time: 100ns/div
start: 1200ns
signals:
  CLK: clock 27MHz
  VALID: edges 1200ns=0 1222.222ns=1 1296.296ns=0 1370.37ns=1 1444.444ns=0 1481.481ns=1 1555.556ns=0 1629.63ns=1 1703.704ns=0 1740.741ns=1 1814.815ns=0 1888.889ns=1 1962.963ns=0 2000ns=1 2074.074ns=0 2148.148ns=1
  READY: edges 1200ns=0 1259.259ns=1 1296.296ns=0 1407.407ns=1 1444.444ns=0 1518.519ns=1 1555.556ns=0 1666.667ns=1 1703.704ns=0 1777.778ns=1 1814.815ns=0 1925.926ns=1 1962.963ns=0 2037.037ns=1 2074.074ns=0 2185.185ns=1
  INSTR: edges 1200ns=0 1222.222ns=1 1481.481ns=0 1629.63ns=1 2000ns=0 2148.148ns=1
  WR: edges 1200ns=0 1481.481ns=1 1629.63ns=0
  A7: edges 1200ns=0 1481.481ns=1 1629.63ns=0
  A6: edges 1200ns=0 1481.481ns=1 1629.63ns=0
  A5: edges 1200ns=1 1740.741ns=0 1888.889ns=1
  A4: edges 1200ns=1 1222.222ns=0 1481.481ns=1 1629.63ns=0 1740.741ns=1 1888.889ns=0 2000ns=1 2148.148ns=0
  A3: edges 1200ns=0 1370.37ns=1 1888.889ns=0
  A2: edges 1200ns=1 1370.37ns=0 1629.63ns=1 1888.889ns=0 2000ns=1
  A1: low
  A0: low
  TXD: edges 1200ns=1 1555.556ns=0
buses:
  ADDR: A7..A0 hex
cursors: [1481.481ns, 1555.556ns]
```

</details>

- Fetches (INSTR = 1) proceed 0x24 (`sw`), 0x28 (`bne`). Each returns READY on the clock after VALID
- At X1 (clock 40) `sw` starts writing to address 0xF8 (the low 8 bits of 0xFFFF_FFF8). WR = 1, INSTR = 0. READY comes at clock 41, and at X2 (clock 42) TXD falls. ΔX (delta X) = 74.1 ns = 2 clocks
- The fetch of 0x2C that follows is a **look-ahead**. When `bne` is decided to branch, it is discarded and 0x1C (`lbu`) is fetched again. The read of address 0x34 (INSTR = 0) is the first word of the string, fetching the second character `e`

From the second character on, each waits until the previous one has been sent. 100 µs is drawn. `WAIT` is a mark set to 1 while "a write to the UART has arrived and the transmitter is not free", made as the AND of 4 signals in the VCD.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/logic/13-riscv-hello-picorv32-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 The 2nd SW waits 2317 clocks until H is sent
device: generic
time: 10us/div
signals:
  TXD: edges 0us=1 1.556us=0 36.222us=1 44.889us=0 62.222us=1 70.889us=0 79.556us=1 88.296us=0 96.963us=1
  WAIT: edges 0us=0 2.407us=1 88.222us=0 89.148us=1
decode:
  UART: uart TXD baud 115385 8N1 ascii
cursors: [1.556us, 88.296us]
```

</details>

- X1 is the start bit of `H` (0x48) and X2 that of `e` (0x65). ΔX = 86.74 µs = 2342 clocks is the spacing of one character. The character itself is 10 bits × 234 = 2340 clocks; returning ready and starting the next character adds 2 clocks
- While `WAIT` is 1, from 2.407 to 88.222 µs (clocks 65 to 2382), the CPU is stopped with valid asserted. The program does not advance a single instruction. In the 0.93 µs (25 clocks) gap it fetches the next character and waits again
- The sending rate is 27 MHz ÷ 234 = 115 385 bps (+0.16 % from 115 200 bps)

## Values to check (values obtained by running the simulation)

| Item | Value | What it shows |
| --- | --- | --- |
| Characters out of the UART | 15 characters, `Hello, RISC-V!` and a newline. 0 framing errors | GCC's machine code ran on PicoRV32 |
| Machine code size | 68 bytes (13 instructions + 16 bytes of string) | `-Os`. `-O0` is 168 bytes |
| Kinds of instructions in the machine code | 7 kinds (LUI, ADDI, LBU, SW, BNE, JAL, JALR) | the instructions our own CPU of 11-15 needs to have |
| Instructions executed | 68 (ADDI 19, SW 16, LBU 15, BNE 15, LUI 1, JAL 1, JALR 1) | 4 instructions per character: `lbu`, `addi`, `sw`, `bne` |
| Until it stops | 32 852 clocks = 1.217 ms | of which 32 438 clocks are UART waits |
| Clocks without waits | 68 instructions in 414 clocks = 6.1 clocks per instruction | PicoRV32 is built to use several clocks per instruction |
| Clocks per instruction (in this frame) | 4 for LUI, ADDI, JAL and untaken BNE; 7 for LBU, SW, JALR and taken BNE | 4 for the fetch, 3 for the memory access or the refetch |
| Spacing of one character | 2342 clocks = 86.74 µs (ΔX of Fig. 3) | 2317 waiting, 25 clocks (4 instructions) advancing |
| First start bit | clock 42 = 1.556 µs (X2 of Fig. 2) | the testbench notices on the next clock, so it reports 43 |

Of the 86.74 µs per character, the CPU works for 25 clocks (0.93 µs); the remaining 99 % it waits for the UART.
A faster CPU would not change the time Hello takes to appear. To compare CPU speeds, look at the clocks without waits (11-15).

## Verification by simulation

`sim/13-rv-run.sh` was run with xPack GNU RISC-V Embedded GCC 15.2.0, Verilator 5.042 and iverilog 12.
PicoRV32 is `picorv32.v` from YosysHQ/picorv32 at `ef203c2` (2026-09-07).
Files: `sim/13-rv-frame.v` `sim/13-rv-cpu-picorv32.v` `sim/13-rv-tb.v` `sim/13-start.S` `sim/13-link.ld` `sim/13-hello.c` `sim/13-hello.hex`
(`uart_tx` is `sim/12-apple1-fpga-uart-tx.v`).

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| Machine code | 68 bytes, 17 words, 7 kinds | same. The rebuilt `.hex` matches the stored `13-hello.hex` | Agrees |
| lint (`-Wall`, frame, socket and `uart_tx`) | 0 warnings | 0 (43 inside `picorv32.v`) | Agrees |
| UART characters | the 15 characters of `Hello, RISC-V!\n` | same (read back from the TXD pin) | Agrees |
| Number of instructions and breakdown | 68 | same (Verilator, iverilog) | Agrees |
| Clocks | 32 852, waits 32 438, remainder 414 | same | Agrees |
| The two simulators | same output and same instruction record | the 69-line record (68 instructions and a final line) matches | Agrees |
| `-O0` | 168 bytes, 8 kinds, 166 instructions | same. `Hello` appears the same way and it reaches `halt` | Agrees |
| Fig. 2, Fig. 3 | the times in the table | values read from the VCD turned into a per-clock table | Agrees |
| Clocks per instruction | 4 and 7 | spacing of `rvfi_valid` in the VCD (where there is no wait) | Agrees |

Synthesis, place-and-route and checks on hardware were not done (a SIM exercise). Putting it on an FPGA is 11-17.

## Sources

- Original work (frame, socket, testbench, Hello). The CPU is [PicoRV32](https://github.com/YosysHQ/picorv32) (YosysHQ, Claire Xenia Wolf, ISC license).
  The names and meanings of the bus signals such as `mem_valid` and `mem_ready`, and the `rvfi_*` ports that appear with `RISCV_FORMAL`, follow the PicoRV32 README and `picorv32.v`
- Instruction formats and aliases (`li` `mv` `j` `ret`): the RV32I chapter of Volume I of [The RISC-V Instruction Set Manual](https://github.com/riscv/riscv-isa-manual)
- Compiler: [xPack GNU RISC-V Embedded GCC](https://github.com/xpack-dev-tools/riscv-none-elf-gcc-xpack). `-march` `-mabi` per [GCC's RISC-V Options](https://gcc.gnu.org/onlinedocs/gcc/RISC-V-Options.html);
  the linker script per [GNU ld Scripts](https://sourceware.org/binutils/docs/ld/Scripts.html)
- `uart_tx` is 7-1

See also: [RISC-V (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/RISC-V)
