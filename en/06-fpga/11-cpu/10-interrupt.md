---
book: fpga
chapter: 11
id: 11-10
title: Interrupts
tier: 200
source: 自作
board: —
device: SIM
ja: fa652ae90c5c320c9051823b919dfa8c7ecc8e01
---

# 11-10 Interrupts

This exercise runs only in Verilator (and iverilog) on a PC. Nothing is built, so there is no wiring diagram and no Analog Discovery 3.
Instead of an oscilloscope, the simulated waveforms are drawn in the form of a logic analyzer screen.

A CPU has two ways to notice an outside event (a timer says time is up, a button is pressed, a character arrives at the UART).
One is for the program to go and look again and again (polling). The other is for the outside to tell the CPU "stop what you are doing and
handle this first". This is an **interrupt**. With interrupts, the CPU can go on with its real work while nothing happens.

This exercise adds interrupts to `cpu8`, the 8-bit CPU of 11-11 (the result is called `cpu8i`). The instruction set and the memory layout are
the same as in 11-11, so it helps to read 11-11 first. Interrupts need three mechanisms.

- **Vector**: the address to jump to when an interrupt comes. In `cpu8i` it is address 0x02. A `JMP` to the interrupt handler goes there
- **Saving the return address**: to come back to where it stopped, the CPU puts the address it would have executed next (PC) into `epc`. It also puts the flags (Z, C) into `ez` `ec`
- **Interrupt enable**: the flag `ie` says whether an interrupt may be taken. It is cleared when one is taken (so the handler is not interrupted again) and set again when `RETI` returns

## Decisions

| Item | Decision | Reason |
| --- | --- | --- |
| Interrupt line | `irq` (the request lasts while it is 1). `iack` is 1 for one clock in the clock that accepts it | The outside circuit watches `iack` and drops its request |
| When it is accepted | At an instruction boundary (before `S_FETCH`), or while stopped at `HLT` | Stopping in the middle of an instruction would mean cleaning up the fetched instruction and argument |
| Entry | In one clock: `epc ← PC`, `ez ← Z`, `ec ← C`, `ie ← 0`, `PC ← 0x02` | It jumps without waiting for the 2 fetch clocks |
| New instructions | `EI` (0x20, enable) `DI` (0x21, disable) `RETI` (0x22, return) | `RETI` does `PC ← epc`, `Z ← ez`, `C ← ec`, `ie ← 1` |
| Saving A | Not done (the handler does `ST` at its start and `LD` at its end) | Only the flags and the address are saved. Saving A as well would add 8 bits of registers |
| Enable delay | Nothing is accepted until the one instruction after `EI` or `RETI` has finished | See "The enable delay was needed" below |
| After reset | `ie = 0` (disabled) | The program enables with `EI` after it has finished its setup |
| `HLT` | If enabled, an interrupt wakes it. `RETI` continues from the instruction after `HLT` | While waiting for an interrupt, the CPU can stop and do nothing |

`epc` holds "the address of the next instruction to execute". Interrupts are accepted at instruction boundaries, so the interrupted instruction has finished and does not have to be redone.

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/plantuml/10-interrupt.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Entering and leaving an interrupt. Entry takes 1 clock, return is the 1 execute clock of RETI

rectangle "Normal work\n(main)" as MAIN #E8F0FE
rectangle "Enter (1 clock)\nepc ← PC, ez, ec ← Z, C\nie ← 0, PC ← 0x02" as ENTER #FFF8E1
rectangle "0x02: JMP isr" as VEC #E6F4EA
rectangle "Interrupt handler (isr)\nST save_a … LD save_a" as ISR #E6F4EA
rectangle "RETI\nPC ← epc, Z, C ← ez, ec\nie ← 1" as RETI #FFF8E1

MAIN --> ENTER : irq = 1 and ie = 1\n(instruction boundary)
ENTER --> VEC
VEC --> ISR
ISR --> RETI
RETI --> MAIN : from the instruction after the interrupted one
@enduml
```

</details>

## Verilog

`cpu8i.v` is `cpu8.v` of 11-11 with the interrupt part added. The added lines are
the ports `irq` `iack` `ie_out`, the registers `ie` `epc` `ez` `ec` `hold`, `take_irq` and its accept branch, and the execution of `EI` `DI` `RETI`.
Everything else is the same as `cpu8.v`.

`cpu8i.v`:

```verilog
// cpu8i.v  cpu8 (11-11) with interrupts added (11-10)
// Added: interrupt input irq and accept signal iack, interrupt enable ie, return address epc and saved flags,
// instructions EI (enable), DI (disable), RETI (return). The vector is address 0x02. An interrupt wakes HLT
module cpu8i (
    input  wire       clk,
    input  wire       rst,        // synchronous reset (1 sets PC = 0)
    output reg  [7:0] addr,
    input  wire [7:0] rdata,
    output wire [7:0] wdata,
    output wire       we,
    input  wire [7:0] in_port,
    output reg  [7:0] out_port,
    output reg        out_stb,    // 1 only in the clock that executes OUT
    output wire       halted,
    output wire [7:0] pc_out,
    output wire [1:0] state_out,
    input  wire       irq,        // interrupt request (the request lasts while it is 1)
    output reg        iack,       // 1 only in the clock that accepts an interrupt
    output wire       ie_out
);
    localparam [1:0] S_FETCH = 2'd0, S_ARG = 2'd1, S_EXEC = 2'd2, S_HALT = 2'd3;
    localparam [7:0] NOP  = 8'h00, LDI  = 8'h01, LD   = 8'h02, ST   = 8'h03,
                     ADD  = 8'h04, SUB  = 8'h05, ADDI = 8'h06, SUBI = 8'h07,
                     AND_ = 8'h08, OR_  = 8'h09, XOR_ = 8'h0A, SHL  = 8'h0B,
                     SHR  = 8'h0C, JMP  = 8'h10, JZ   = 8'h11, JNZ  = 8'h12,
                     JC   = 8'h13, JNC  = 8'h14, IN   = 8'h18, OUT  = 8'h19,
                     HLT  = 8'h1F, EI   = 8'h20, DI   = 8'h21, RETI = 8'h22;
    localparam [7:0] VECTOR = 8'h02;               // address an interrupt jumps to

    reg [7:0] pc, ir, arg, acc;
    reg       z, c;
    reg [1:0] state;
    reg       ie;                                  // interrupt enable
    reg [7:0] epc;                                 // return address
    reg       ez, ec;                              // saved flags
    reg       hold;                                // no accept during the 1 instruction after EI or RETI
    assign halted    = (state == S_HALT);
    assign ie_out    = ie;
    // Accept only at an instruction boundary (before the fetch) or while stopped at HLT.
    // Wait until the 1 instruction after EI or RETI has finished (entering again right after RETI would let the main work advance by not even 1 instruction)
    wire take_irq = irq && ie && !hold && (state == S_FETCH || state == S_HALT);
    assign pc_out    = pc;
    assign state_out = state;

    // Address: PC during the fetch, the argument during execution (the memory address of LD, ST, ADD and so on)
    always @* addr = (state == S_EXEC) ? arg : pc;
    assign wdata = acc;
    assign we    = (state == S_EXEC) && (ir == ST);

    // Arithmetic: decide the new A and carry in the 1 execute clock. One adder serves both addition and subtraction
    wire       use_imm = (ir == LDI) || (ir == ADDI) || (ir == SUBI);
    wire       is_sub  = (ir == SUB) || (ir == SUBI);
    wire [7:0] b       = use_imm ? arg : rdata;    // the argument itself or the memory value
    // Subtraction is A + (~b) + 1. The carry is 1 when "no borrow" (A >= b)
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

    reg take;                                   // jump or not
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
        iack    <= 1'b0;
        if (rst) begin
            pc <= 8'd0; ir <= NOP; arg <= 8'd0; acc <= 8'd0;
            z <= 1'b0; c <= 1'b0; out_port <= 8'd0; state <= S_FETCH;
            ie <= 1'b0; epc <= 8'd0; ez <= 1'b0; ec <= 1'b0; hold <= 1'b0;
        end else if (take_irq) begin
            // Enter the interrupt (1 clock): save the return address and flags, clear the enable, go to the vector
            epc   <= pc;
            ez    <= z;
            ec    <= c;
            ie    <= 1'b0;
            pc    <= VECTOR;
            iack  <= 1'b1;
            state <= S_FETCH;
        end else begin
            case (state)
                S_FETCH: begin ir  <= rdata; pc <= pc + 8'd1; state <= S_ARG;  end
                S_ARG:   begin arg <= rdata; pc <= pc + 8'd1; state <= S_EXEC; end
                S_EXEC: begin
                    state <= (ir == HLT) ? S_HALT : S_FETCH;
                    hold  <= (ir == EI) || (ir == RETI);   // cleared after one other instruction has finished
                    if (wr_acc) begin
                        acc <= r[7:0];
                        z   <= (r[7:0] == 8'd0);    // instructions that write A also write the zero flag
                    end
                    if (wr_c) c <= r[8];
                    if (take) pc <= arg;
                    if (ir == OUT) begin out_port <= acc; out_stb <= 1'b1; end
                    if (ir == EI) ie <= 1'b1;
                    if (ir == DI) ie <= 1'b0;
                    if (ir == RETI) begin             // return: restore the address and flags, set the enable
                        pc <= epc;
                        z  <= ez;
                        c  <= ec;
                        ie <= 1'b1;
                    end
                end
                default: ;                           // S_HALT: stops until an interrupt (if enabled) or a reset
            endcase
        end
    end
endmodule
```

`cpu8i_sys.v` (with memory attached. It is `cpu8_sys.v` of 11-11 with `irq` `iack` `ie_out` passed through):

```verilog
// cpu8i_sys.v  cpu8i with 256 words of memory attached (11-10). The contents are read with $readmemh (+rom=<name> changes them)
module cpu8i_sys #(parameter ROMFILE = "10-main.hex") (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] in_port,
    output wire [7:0] out_port,
    output wire       out_stb,
    output wire       halted,
    output wire [7:0] pc_out,
    output wire [1:0] state_out,
    input  wire       irq,
    output wire       iack,
    output wire       ie_out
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
    cpu8i cpu (.clk(clk), .rst(rst), .addr(addr), .rdata(mem[addr]), .wdata(wdata), .we(we),
              .in_port(in_port), .out_port(out_port), .out_stb(out_stb), .halted(halted),
              .pc_out(pc_out), .state_out(state_out),
              .irq(irq), .iack(iack), .ie_out(ie_out));
endmodule
```

- The accept branch (`else if (take_irq)`) is placed before the state `case`. In the clock that accepts, no fetch happens
- `hold` becomes 1 when `EI` or `RETI` executes and returns to 0 when the next instruction executes. `take_irq` is 0 while `hold` is 1

## Program

`main.s` computes the sum of 1 to 10 three times while taking interrupts and sends it to OUT. Each interrupt adds 1 to `ticks`.
The assembler is `asm.py --isa cpu8i` of 11-6.

```text
; main.s  computes 1+2+…+10 three times while taking interrupts and sends it to OUT (11-10)
;         each interrupt adds 1 to ticks. The handler saves A; the CPU saves the flags
        JMP  main       ; 00: reset comes here
        JMP  isr        ; 02: interrupts come here (vector)
main:   LDI  0
        ST   ticks
        LDI  3
        ST   rep
        EI              ; interrupts accepted from here on
again:  LDI  0
        ST   sum
        LDI  10
        ST   n
loop:   LD   sum
        ADD  n
        ST   sum        ; sum ← sum + n
        LD   n
        SUBI 1
        ST   n          ; n ← n - 1. Done when the zero flag is set
        JNZ  loop
        LD   sum
        OUT             ; 55
        LD   rep
        SUBI 1
        ST   rep
        JNZ  again
        DI
        HLT

isr:    ST   save_a     ; save A
        LD   ticks
        ADDI 1
        ST   ticks      ; ticks ← ticks + 1
        LD   save_a     ; restore A (the zero flag changes, but RETI restores it)
        RETI

        .org 0xF0
sum:    .db  0
n:      .db  0
rep:    .db  0
ticks:  .db  0
save_a: .db  0
```

- `JMP main`, reached on reset, goes at 0x00 and `JMP isr`, reached on an interrupt, at 0x02. Both are 2-word instructions, so the vectors are 2 words apart
- The handler puts A into `save_a` before using it and restores it at the end. `LD save_a` rewrites the zero flag, but `RETI` restores it from `ez`, so
  the Z of `SUBI 1` → `ST n` → `JNZ loop` in `main` is not broken

`nosave.s` is `main.s` without the save and restore of A (`ST save_a` and `LD save_a`).

```text
; nosave.s  main.s without the save and restore of A (11-10). The sum goes wrong when interrupts come
        JMP  main       ; 00: reset comes here
        JMP  isr        ; 02: interrupts come here (vector)
main:   LDI  0
        ST   ticks
        LDI  3
        ST   rep
        EI              ; interrupts accepted from here on
again:  LDI  0
        ST   sum
        LDI  10
        ST   n
loop:   LD   sum
        ADD  n
        ST   sum        ; sum ← sum + n
        LD   n
        SUBI 1
        ST   n          ; n ← n - 1. Done when the zero flag is set
        JNZ  loop
        LD   sum
        OUT             ; 55
        LD   rep
        SUBI 1
        ST   rep
        JNZ  again
        DI
        HLT

isr:    LD   ticks      ; uses A without saving it
        ADDI 1
        ST   ticks      ; ticks ← ticks + 1
        RETI

        .org 0xF0
sum:    .db  0
n:      .db  0
rep:    .db  0
ticks:  .db  0
save_a: .db  0
```

`wait.s` waits for interrupts at `HLT` and sends `ticks` to OUT each time it is woken.

```text
; wait.s  waits for interrupts at HLT and sends the count to OUT each time it is woken (11-10)
        JMP  main
        JMP  isr        ; 02: vector
main:   LDI  0
        ST   ticks
        EI
idle:   HLT             ; stops until an interrupt comes. RETI continues from the next instruction
        LD   ticks
        OUT
        JMP  idle

isr:    ST   save_a
        LD   ticks
        ADDI 1
        ST   ticks
        LD   save_a
        RETI

        .org 0xF0
ticks:  .db  0
save_a: .db  0
```

## Testbench

The testbench has a timer that raises `irq` at a fixed period. When `iack` comes, it lowers `irq`.
If the next time comes while a request is still pending, that request is dropped (the testbench counts the dropped ones).

```verilog
// tb_cpu8i.v  testbench for cpu8i (with interrupts) (11-10). It reads the assembler's (11-6) .hex with +rom=
//   +test=main    runs main.s with a timer interrupt of period 7 to 60 clocks. OUT is 55 all 3 times,
//                 ticks equals the number accepted, clocks are "no interrupts + 22 x accepted" (enter 1 + JMP isr 3 + handler 18)
//   +test=nosave  runs nosave.s at the same periods and counts the periods where the sum goes wrong (there should be at least 1)
//   +test=wait    runs wait.s at period 50; OUT gives 1 2 3 4 5
//   +test=masked  keeps irq at 1 and runs a program of 11-11 (no EI, so nothing is accepted)
//                 +want=<OUT value> checks the last OUT
//   +vcd          keeps the waveform of the main run at period 40 in cpu8i.vcd
`timescale 1us/1ns
module tb_cpu8i;
    reg        clk = 0;
    reg        rst = 1;
    reg  [7:0] in_port = 8'h5A;
    reg        irq = 0;
    wire [7:0] out_port, pc;
    wire       out_stb, halted, iack, ie;
    wire [1:0] state;
    cpu8i_sys #(.ROMFILE("none.hex")) dut (.clk(clk), .rst(rst), .in_port(in_port),
        .out_port(out_port), .out_stb(out_stb), .halted(halted), .pc_out(pc), .state_out(state),
        .irq(irq), .iack(iack), .ie_out(ie));

    always #5 clk = ~clk;

    // Timer: raises a request every period clocks and lowers it when accepted (iack). period = 0 stops it
    // If the next time comes while a request is still pending, that one is dropped (counted in lost)
    integer period = 0, tcount = 0, nack = 0, nlost = 0, lat = 0;
    integer lat_min = 999, lat_max = 0;
    reg     lat_on = 0;                         // collect the clocks from request to accept only while 1
    reg     hold_irq = 0;                       // if 1, keep irq at 1 (masked)
    always @(posedge clk) begin
        if (rst) begin
            irq <= hold_irq; tcount <= 0; nack <= 0; nlost <= 0; lat <= 0;
        end else begin
            if (iack) begin
                nack <= nack + 1;
                // lat counts rising edges from the rising of the request. The clocks until accept are lat - 1
                if (lat_on && lat - 1 < lat_min) lat_min = lat - 1;
                if (lat_on && lat - 1 > lat_max) lat_max = lat - 1;
            end
            if (hold_irq) irq <= 1'b1;
            else if (iack) irq <= 1'b0;
            if (!hold_irq && period != 0 && tcount == period - 1) begin
                if (irq && !iack) nlost <= nlost + 1;
                else begin irq <= 1'b1; lat <= 1; end
            end else if (irq && !iack) lat <= lat + 1;
            tcount <= (period != 0 && tcount == period - 1) ? 0 : tcount + 1;
        end
    end

    reg  [7:0] outs [0:31];
    integer    nout, clocks, ng, i, p, base, bad_periods, limit;
    integer    want_out;
    reg  [8*8-1:0] test;
    always @(posedge clk) if (out_stb && nout < 32) begin outs[nout] = out_port; nout = nout + 1; end

    task load;      // reload the program (erases the data the previous run wrote)
        reg [8*256-1:0] fname;
        begin
            if ($value$plusargs("rom=%s", fname)) $readmemh(fname, dut.mem);
        end
    endtask

    // run until HLT, max_clocks, or stop_after_outs OUTs (wait does not stop at HLT)
    task run(input integer max_clocks, input integer stop_after_outs);
        begin
            load;
            nout = 0;
            rst = 1;
            @(posedge clk); #1;
            rst = 0;
            clocks = 0;
            while ((!halted || test == "wait") && clocks < max_clocks && nout < stop_after_outs) begin
                @(posedge clk); #1; clocks = clocks + 1;
            end
        end
    endtask

    initial begin
        ng = 0;
        if (!$value$plusargs("test=%s", test)) test = "main";
        if (!$value$plusargs("want=%d", want_out)) want_out = -1;
        #2;
        if (test == "main") begin
            period = 0;
            run(100000, 99);
            base = clocks;
            $display("main: no interrupts, OUT %0d times, %0d clocks to HLT", nout, base);
            if (nout != 3) ng = ng + 1;
            if ($test$plusargs("vcd")) begin $dumpfile("cpu8i.vcd"); $dumpvars(0, tb_cpu8i); end
            for (p = 60; p >= 7; p = p - 1) begin
                period = p;
                lat_on = (p >= 30);                 // measure only at periods where handlers (22 clocks) do not overlap
                if (p != 40) $dumpoff; else $dumpon;
                run(100000, 99);
                if (nout != 3 || outs[0] != 55 || outs[1] != 55 || outs[2] != 55) ng = ng + 1;
                if (dut.mem[8'hF3] != nack[7:0]) ng = ng + 1;
                if (clocks != base + 22 * nack) ng = ng + 1;
                if (nack == 0) ng = ng + 1;
                if (p == 60 || p == 40 || p == 19 || p == 7)
                    $display("  period %0d: OUT %0d %0d %0d, accepted %0d, dropped requests %0d, ticks %0d, %0d clocks (= %0d + 22 x %0d)",
                             p, outs[0], outs[1], outs[2], nack, nlost, dut.mem[8'hF3], clocks, base, nack);
            end
            $dumpoff;
            $display("main: over the 54 periods 7 to 60, items that did not match %0d", ng);
            $display("main: at periods 30 to 60, %0d to %0d clocks from irq rising to iack rising", lat_min, lat_max);
        end else if (test == "nosave") begin
            bad_periods = 0;
            for (p = 60; p >= 7; p = p - 1) begin
                period = p;
                run(100000, 99);
                if (nout != 3 || outs[0] != 55 || outs[1] != 55 || outs[2] != 55)
                    bad_periods = bad_periods + 1;
            end
            $display("nosave: of the 54 periods 7 to 60, the sum went wrong in %0d", bad_periods);
            if (bad_periods == 0) ng = ng + 1;
        end else if (test == "wait") begin
            period = 50;
            run(100000, 5);
            $write("wait: OUT sequence");
            for (i = 0; i < nout; i = i + 1) $write(" %0d", outs[i]);
            $display(" (%0d times, %0d clocks)", nout, clocks);
            for (i = 0; i < 5; i = i + 1) if (outs[i] != i + 1) ng = ng + 1;
            if (nout != 5) ng = ng + 1;
        end else if (test == "masked") begin
            hold_irq = 1;
            run(100000, 99);
            $display("masked: irq held at 1, accepted %0d, last OUT = %0d, %0d clocks to HLT",
                     nack, out_port, clocks);
            if (nack != 0 || !halted) ng = ng + 1;
            if (want_out >= 0 && out_port != want_out[7:0]) ng = ng + 1;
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

The `main` test first runs without interrupts and measures the clock count (744), then runs with the period changed from 60 down to 7 in steps of 1.
At each period it checks these 4 things.

1. OUT is 55 all 3 times (interrupts did not break the sum)
2. `ticks` in memory equals the number of `iack` the testbench counted (every interrupt was handled, none missed)
3. The clock count is "744 without interrupts + 22 × the number accepted" (one interrupt always takes the same time)
4. At least one was accepted

The 22 clocks are 1 to enter, 3 for `JMP isr` at the vector, and 18 for the 6 instructions of the handler.

## Run it

```bash
# bash on WSL2
cd 06-fpga/11-cpu/sim
sh 10-cpu8i-run.sh
```

`10-cpu8i-run.sh` runs the lint, the assembly, the 6 tests in Verilator and iverilog, and the synthesis in yosys.
In the sim folder, `cpu8i.v` `cpu8i_sys.v` `tb_cpu8i.v` and the 3 `.s` files of the text carry the prefix `10-`.
The lint passed with 0 warnings for both `cpu8i` and `cpu8i_sys` (Verilator 5.042, `-Wall`, and `-Wno-DECLFILENAME` because of the file names).

```text
main: no interrupts, OUT 3 times, 744 clocks to HLT
  period 60: OUT 55 55 55, accepted 18, dropped requests 0, ticks 18, 1140 clocks (= 744 + 22 x 18)
  period 40: OUT 55 55 55, accepted 39, dropped requests 0, ticks 39, 1602 clocks (= 744 + 22 x 39)
  period 19: OUT 55 55 55, accepted 240, dropped requests 76, ticks 240, 6024 clocks (= 744 + 22 x 240)
  period 7: OUT 55 55 55, accepted 240, dropped requests 619, ticks 240, 6024 clocks (= 744 + 22 x 240)
main: over the 54 periods 7 to 60, items that did not match 0
main: at periods 30 to 60, 1 to 3 clocks from irq rising to iack rising
PASS
nosave: of the 54 periods 7 to 60, the sum went wrong in 54
PASS
wait: OUT sequence 1 2 3 4 5 (5 times, 279 clocks)
PASS
masked: irq held at 1, accepted 0, last OUT = 55, 261 clocks to HLT
PASS
masked: irq held at 1, accepted 0, last OUT = 143, 156 clocks to HLT
PASS
masked: irq held at 1, accepted 0, last OUT = 233, 357 clocks to HLT
PASS
```

Verilator and iverilog gave the same output.

- **Without saving A, the sum went wrong at all 54 periods.** The handler overwrites A with the value of `ticks`, and `main` goes on computing with that A
- With a period shorter than 22 clocks, the next request comes before the handler finishes. At periods 19 and 7 the number accepted is the same, 240,
  and the rest were dropped. In both, an interrupt came in after almost every single instruction of `main` (248 instructions) (see "The enable delay was needed" below)
- `masked` runs `sum.s` `mul.s` `fib.s` of 11-11 on `cpu8i`. There is no `EI`, so nothing is accepted even with `irq` held at 1,
  and both the answers and the clock counts were the same as in 11-11. Adding interrupts does not change the speed of the original programs

## The enable delay was needed

The first `cpu8i` had no `hold` and accepted an interrupt even before the fetch right after `RETI`.
Then, with a period shorter than 22 clocks, it entered the interrupt again right after `RETI` returned, and `main` did not advance by even 1 instruction
(at periods 19 and 7 it did not reach `HLT` in 100,000 clocks).

With no accept until the 1 instruction after `EI` or `RETI` has finished, `main` advances by 1 instruction on each return however busy the interrupts are.
At periods 19 and 7 it also finished in 6024 clocks and the sum was 55. Many 8-bit CPUs (`EI` of the 8080 and Z80, for example) also
do not accept an interrupt during the 1 instruction right after enabling.

## Simulated waveforms

The figure shows the second interrupt while `main.s` runs at period 40. The run was made with `+vcd`, and the VCD was read and drawn in the same form as a logic analyzer screen
(simulated values). Bit 7 of PC and bits 7 to 6 of A are always 0, so they are not shown. The 10 µs clock is a value set in the testbench.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/logic/10-interrupt.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Back to 0x1A in 22 clocks, A stays 0x22
device: generic
time: 30us/div
signals:
  CLK: edges 0s=1 5us=0 10us=1 15us=0 20us=1 25us=0 30us=1 35us=0 40us=1 45us=0 50us=1 55us=0 60us=1 65us=0 70us=1 75us=0 80us=1 85us=0 90us=1 95us=0 100us=1 105us=0 110us=1 115us=0 120us=1 125us=0 130us=1 135us=0 140us=1 145us=0 150us=1 155us=0 160us=1 165us=0 170us=1 175us=0 180us=1 185us=0 190us=1 195us=0 200us=1 205us=0 210us=1 215us=0 220us=1 225us=0 230us=1 235us=0 240us=1 245us=0 250us=1 255us=0 260us=1 265us=0 270us=1 275us=0 280us=1 285us=0 290us=1 295us=0 300us=1
  IRQ: edges 0s=0 10us=1 40us=0
  IACK: edges 0s=0 30us=1 40us=0
  IE: edges 0s=1 30us=0 240us=1
  S1: edges 0s=0 10us=1 20us=0 50us=1 60us=0 80us=1 90us=0 110us=1 120us=0 140us=1 150us=0 170us=1 180us=0 200us=1 210us=0 230us=1 240us=0 260us=1 270us=0 290us=1 300us=0
  S0: edges 0s=1 10us=0 40us=1 50us=0 70us=1 80us=0 100us=1 110us=0 130us=1 140us=0 160us=1 170us=0 190us=1 200us=0 220us=1 230us=0 250us=1 260us=0 280us=1 290us=0
  PC6: edges 0s=0 230us=1 240us=0
  PC5: edges 0s=0 60us=1 230us=0
  PC4: edges 0s=1 30us=0 60us=1 230us=0 240us=1
  PC3: edges 0s=1 30us=0 110us=1 230us=0 240us=1
  PC2: edges 0s=0 50us=1 110us=0 170us=1 230us=0 260us=1
  PC1: edges 0s=0 10us=1 50us=0 80us=1 110us=0 140us=1 170us=0 200us=1 230us=0 240us=1 260us=0 290us=1
  PC0: edges 0s=1 10us=0 40us=1 50us=0 70us=1 80us=0 100us=1 110us=0 130us=1 140us=0 160us=1 170us=0 190us=1 200us=0 220us=1 230us=0 250us=1 260us=0 280us=1 290us=0
  A5: edges 0s=0 20us=1 120us=0 210us=1 300us=0
  A4: edges 0s=1 20us=0
  A3: edges 0s=1 20us=0
  A2: edges 0s=0 300us=1
  A1: edges 0s=1 120us=0 150us=1
  A0: edges 0s=1 20us=0 120us=1 150us=0 300us=1
buses:
  STATE: S1 S0 dec
  PC: PC6..PC0 hex
  A: A5..A0 hex
cursors: [25us, 245us]
```

</details>

## Values to check (values obtained by running the simulation)

| Time | What happens | PC (after) | A | IE |
| --- | --- | --- | --- | --- |
| 10 µs | The timer raises `irq`. The CPU starts executing `ADD n` | 0x1A | 0x1B | 1 |
| 20 µs | `ADD n` finishes (A = 0x22 = 34) | 0x1A | 0x22 | 1 |
| 30 µs | Accepted at the instruction boundary. `iack` = 1, `epc` = 0x1A | **0x02** | 0x22 | 0 |
| 40–60 µs | `JMP isr` at the vector | **0x34** | 0x22 | 0 |
| 60–90 µs | `ST save_a` | 0x36 | 0x22 | 0 |
| 90–180 µs | `LD ticks` `ADDI 1` `ST ticks` (ticks 1 → 2) | 0x3C | 0x01 → 0x02 | 0 |
| 180–210 µs | `LD save_a` | 0x3E | **0x22** | 0 |
| 210–240 µs | `RETI` (the fetch advances PC to 0x40, the execution returns it to 0x1A) | **0x1A** | 0x22 | 1 |
| from 240 µs | Continues from `ST sum` of `main` | 0x1C … | 0x22 | 1 |

- In Fig. 2, ΔX (delta X) between cursor X1 = 25 µs (before the accept, PC = 0x1A) and X2 = 245 µs (after the return, PC = 0x1A) is 220 µs = 22 clocks.
  This is the same as "744 + 22 × the number accepted" of the testbench
- `irq` falls at 40 µs. The testbench timer saw `iack` and lowered it
- A becomes 1 and 2 inside the handler, but goes back to 0x22 (34) before the return. Seen from `main`, A does not change across the interrupt
- Measured at periods 30 to 60, it took 1 to 3 clocks from `irq` rising to `iack` rising. This is the time spent waiting for the current instruction to finish;
  one instruction is 3 clocks, so it is 3 clocks at most

## Putting it on the FPGA

`cpu8` and `cpu8i` (both without memory) were synthesized with `synth_gowin` of Yosys 0.70+16 and compared.

| Circuit | LUT | MUX2 | ALU | DFF |
| --- | --- | --- | --- | --- |
| `cpu8` (11-11) | 149 | 49 | 17 | 45 |
| `cpu8i` | 288 | 164 | 17 | 58 |

- 13 more DFFs (8 for `epc`, 1 each for `ie` `ez` `ec` `hold` `iack`)
- LUT and MUX2 roughly doubled. The values that go into PC grew to 4 (PC + 1, the jump target, `epc`, the vector), and the flags gained a path to be restored from `ez` `ec`
- The adder (ALU 17) does not change

## Verification by simulation

`sim/10-cpu8i-run.sh` was run with Python 3.12, Verilator 5.042, iverilog 12 and Yosys 0.70+16.
The files are `sim/10-cpu8i.v` `sim/10-cpu8i-sys.v` `sim/10-cpu8i-tb.v` and `sim/10-main.s` `sim/10-nosave.s` `sim/10-wait.s`
(the assembler is `sim/06-asm.py`; `masked` runs `sim/11-sum.s` `sim/11-mul.s` `sim/11-fib.s`).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`cpu8i`, `cpu8i_sys`, `-Wall`) | 0 warnings | 0 | Agrees |
| `main`, 54 periods 7 to 60 | OUT 55 × 3, ticks = accepted, 744 + 22 × accepted | items that did not match 0 (Verilator, iverilog) | Agrees |
| Until accept (periods 30 to 60) | 1 to 3 clocks | 1 to 3 clocks | Agrees |
| `nosave` | some periods give a wrong sum | all 54 | Agrees |
| `wait` | OUT is 1 2 3 4 5 | same (279 clocks) | Agrees |
| `masked` (the 3 programs of 11-11) | accepted 0, OUT 55, 143, 233, 261, 156, 357 clocks | same | Agrees |
| Waveform of Fig. 2 | the times and values of the table above, ΔX = 22 clocks | same | Agrees |
| Synthesis of `cpu8i` (Yosys 0.70+16) | LUT 288, MUX2 164, ALU 17, DFF 58 | LUT1 115 + LUT2 25 + LUT3 74 + LUT4 74, MUX2_LUT5 100 + LUT6 42 + LUT7 17 + LUT8 5, ALU 17, DFFR 2 + DFFRE 56 | Agrees |
| Without `hold` | `main` does not finish at periods 19 and 7 | (seen in the first version, which is not kept in the folder) | Note |

Place-and-route and a check on hardware were not done (a SIM exercise).

## Sources

Original work. Accepting at an instruction boundary, saving the return address, jumping to a vector and returning with a dedicated instruction is the way most CPUs build interrupts.
Not accepting during the 1 instruction after `EI` follows the behavior of `EI` in the Z80 ([Zilog Z80 CPU User Manual](https://www.zilog.com/docs/z80/um0080.pdf)).

See also: [Interrupt (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/割り込み)
