---
book: fpga
chapter: 10
id: 10-3
title: FIFO
tier: 100
source: 自作
board: —
device: SIM
ja: 5f28c9c425a6daee76beccea2b446c0a43fe820c
---

# 10-3 FIFO

A FIFO (First In, First Out) is a memory whose words **come out in the order they went in**.
It holds characters received by a UART until the CPU comes to take them. Placed between two circuits of different speeds, it absorbs the unevenness of the hand-over.
The exercise that puts this FIFO into UART reception is 7-10.

It is built from the RAM of 10-2 plus two addresses, the **write address** (`wptr`) and the **read address** (`rptr`).
`wptr` advances by one on each push and `rptr` on each pop. When the two meet, the FIFO is empty (`empty`);
when `wptr` has lapped `rptr` once, it is full (`full`).

In this exercise a small FIFO of 4 bits × 4 words is built. The word count is small so that everything fits in the waveform; the mechanism is the same for any number of words.

This exercise runs only in Verilator on a PC. Nothing is built, so it has no wiring diagram and no Analog Discovery 3.
That the same circuit gives words out in the order they went in, in an FPGA too, was checked on a Tang Nano 20K ("Results on hardware" below).

## Overview

- On a rising edge with `push` at 1, `din` goes in. When `full`, the push is **ignored** (`do_push`)
- On a rising edge with `pop` at 1, the front word is discarded. When `empty`, the pop is **ignored** (`do_pop`)
- `dout` always shows the current front word. On the rising edge where `pop` is 1, that word is discarded and `dout` changes to the next word.
  `dout` means nothing when `empty` (an old word is simply visible)
- `wptr` and `rptr` are **3 bits**. With 4 words the lower 2 bits are enough for the address,
  but the top bit records "how many laps". Without it, `wptr == rptr` cannot tell "empty" from "full"
  - lower 2 bits equal and top bit equal: **empty**
  - lower 2 bits equal and top bit different: **full**
  - `wptr - rptr` is the number of words inside (`count`)
- If `push` and `pop` are both 1 on the same rising edge, the push and the pop happen at the same time. `count` does not change
  (when the FIFO is neither full nor empty)

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/plantuml/03-fifo.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 wptr is the write address, rptr the read address. Their difference gives count, full and empty

rectangle "push, din" as IN #E8F0FE
rectangle "pop" as POP #E8F0FE
rectangle "wptr\n(3 bits)" as W #FFF8E1
rectangle "rptr\n(3 bits)" as R #FFF8E1
rectangle "mem[0:3]\n4 bits × 4 words" as M #E6F4EA
rectangle "dout\n(front word)" as D #F3E5F5
rectangle "count = wptr - rptr\nfull / empty" as F #F3E5F5

IN --> W : +1 unless full
IN --> M : write
POP --> R : +1 unless empty
W --> M : address
R --> M : address
M --> D
W --> F
R --> F
@enduml
```

</details>

## Verilog

```verilog
// fifo4x4.v  FIFO of 4 bits x 4 words. dout always shows the front word
module fifo4x4 (
    input  wire       clk,
    input  wire       rst,
    input  wire       push,      // when 1, put din in on the rising edge (ignored if full)
    input  wire [3:0] din,
    input  wire       pop,       // when 1, discard the front word on the rising edge (ignored if empty)
    output wire [3:0] dout,      // front word. Meaningless when empty
    output wire       full,
    output wire       empty,
    output wire [2:0] count      // number of words inside (0-4)
);
    reg [3:0] mem [0:3];
    reg [2:0] wptr;              // write address. Lower 2 bits are the address, the top bit is "how many laps"
    reg [2:0] rptr;              // read address. Same form

    assign empty = (wptr == rptr);
    assign full  = (wptr[1:0] == rptr[1:0]) && (wptr[2] != rptr[2]);
    assign count = wptr - rptr;
    assign dout  = mem[rptr[1:0]];

    wire do_push = push && !full;
    wire do_pop  = pop  && !empty;

    always @(posedge clk) begin
        if (rst) begin
            wptr <= 3'd0;
            rptr <= 3'd0;
        end else begin
            if (do_push) begin
                mem[wptr[1:0]] <= din;
                wptr <= wptr + 3'd1;
            end
            if (do_pop)
                rptr <= rptr + 3'd1;
        end
    end
endmodule
```

- `mem` is not reset. `wptr` and `rptr` decide what the contents mean, so resetting the two to 0 is enough
- `dout` uses `assign` and changes as soon as the address changes (the same form as the ROM of 10-1). It could also be read on the clock, like the RAM of 10-2.
  Then the next word appears one clock after `pop`. If the receiving side can wait one clock, that form fits the FPGA's block RAM more easily
- The width is written out as `wptr + 3'd1` because Verilator's `-Wall` warns that "a 32-bit value is added to 3 bits"

## Testbench

The testbench pushes and pops in the following order. The words that should come out are listed first in the table `exp`.

1. Push A, B, C and D (4 words in: full)
2. Try to push E while full (it is discarded)
3. Pop A and B
4. Pop C while pushing 6 (at the same time)
5. Pop D and 6 (now empty)
6. Try to pop while empty (nothing happens)

```verilog
// tb_fifo.v  push -> push while full -> pop -> push while popping -> pop until empty -> pop while empty
module tb_fifo;
    reg        clk = 0;
    reg        rst = 1;
    reg        push = 0;
    reg  [3:0] din = 0;
    reg        pop = 0;
    wire [3:0] dout;
    wire       full, empty;
    wire [2:0] count;
    integer    ng = 0;
    integer    n_pop = 0;
    reg  [3:0] exp [0:7];        // table of the words that should come out, in order

    fifo4x4 u (.clk(clk), .rst(rst), .push(push), .din(din), .pop(pop),
               .dout(dout), .full(full), .empty(empty), .count(count));

    always #5 clk = ~clk;        // rising edges at 5, 15, 25, ... us

    // compare each word actually discarded (rising edge with pop at 1 and not empty) with the table
    always @(posedge clk)
        if (!rst && pop && !empty) begin
            if (dout !== exp[n_pop]) begin
                ng = ng + 1;
                $display("NG: word %0d dout=%h (expected %h)", n_pop, dout, exp[n_pop]);
            end
            n_pop = n_pop + 1;
        end

    // change the inputs 1 us after the rising edge, then wait for one rising edge
    task step(input p, input [3:0] d, input q);
        begin
            push = p; din = d; pop = q;
            @(posedge clk); #1;
        end
    endtask

    initial begin
        exp[0] = 4'hA; exp[1] = 4'hB; exp[2] = 4'hC; exp[3] = 4'hD; exp[4] = 4'h6;
        $dumpfile("fifo.vcd");
        $dumpvars(0, tb_fifo);
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;                     // 16 us: release reset
        step(1, 4'hA, 0);            // push A
        step(1, 4'hB, 0);
        step(1, 4'hC, 0);
        step(1, 4'hD, 0);            // 4 words in: full
        step(1, 4'hE, 0);            // try to push while full: E is discarded
        step(0, 4'h0, 1);            // pop A
        step(0, 4'h0, 1);            // pop B
        step(1, 4'h6, 1);            // pop C while pushing 6
        step(0, 4'h0, 1);            // pop D
        step(0, 4'h0, 1);            // pop 6. Now empty
        step(0, 4'h0, 1);            // try to pop while empty: nothing happens
        step(0, 4'h0, 0);
        if (ng == 0 && n_pop == 5) $display("PASS: 5 words came out in the order they went in");
        else                       $display("FAIL: %0d differences, %0d words out", ng, n_pop);
        $finish;
    end
endmodule
```

## Run it

```bash
# bash on WSL2
verilator --lint-only -Wall fifo4x4.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_fifo fifo4x4.v tb_fifo.v
./obj_dir/Vtb_fifo
```

The lint of `fifo4x4.v` passed with 0 warnings (Verilator 5.042). The run printed `PASS: 5 words came out in the order they went in`, and `$finish` came at 140 µs.

## Simulated waveforms

The VCD was read and drawn in the same form as a logic analyzer screen. These are simulation values, not a waveform measured on hardware.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/logic/03-fifo.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 E is dropped when FULL, POP does nothing when EMPTY
device: generic
time: 14us/div
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0 105us=1 110us=0 115us=1 120us=0 125us=1 130us=0 135us=1 140us=0
  PUSH: edges 0s=0 16us=1 66us=0 86us=1 96us=0
  POP: edges 0s=0 66us=1 126us=0
  DI3: edges 0s=0 16us=1 66us=0
  DI2: edges 0s=0 36us=1 66us=0 86us=1 96us=0
  DI1: edges 0s=0 16us=1 36us=0 56us=1 66us=0 86us=1 96us=0
  DI0: edges 0s=0 26us=1 36us=0 46us=1 56us=0
  DO3: edges 0s=0 25us=1 105us=0 115us=1
  DO2: edges 0s=0 85us=1 115us=0
  DO1: edges 0s=0 25us=1 85us=0 105us=1
  DO0: edges 0s=0 75us=1 85us=0 95us=1 105us=0 115us=1
  FULL: edges 0s=0 55us=1 75us=0
  EMPTY: edges 0s=1 25us=0 115us=1
  C2: edges 0s=0 55us=1 75us=0
  C1: edges 0s=0 35us=1 55us=0 75us=1 105us=0
  C0: edges 0s=0 25us=1 35us=0 45us=1 55us=0 75us=1 85us=0 105us=1 115us=0
buses:
  DIN: DI3..DI0 hex
  DOUT: DO3..DO0 hex
  COUNT: C2..C0 dec
cursors: [60us, 120us]
```

</details>

## Values to check (values obtained by running the simulation)

| Rising edge | PUSH / DIN | POP | COUNT after this edge | DOUT | What happened |
| --- | --- | --- | --- | --- | --- |
| 25 µs | 1 / A | 0 | 1 | A | A goes in. EMPTY becomes 0 |
| 35 µs | 1 / B | 0 | 2 | A | B goes in |
| 45 µs | 1 / C | 0 | 3 | A | C goes in |
| 55 µs | 1 / D | 0 | 4 | A | D goes in. FULL becomes 1 |
| 65 µs | 1 / E | 0 | 4 | A | **FULL, so E is discarded**. COUNT stays 4 |
| 75 µs | 0 | 1 | 3 | B | A comes out. FULL returns to 0 |
| 85 µs | 0 | 1 | 2 | C | B comes out |
| 95 µs | 1 / 6 | 1 | 2 | D | **C comes out while 6 goes in**. COUNT does not change |
| 105 µs | 0 | 1 | 1 | 6 | D comes out |
| 115 µs | 0 | 1 | 0 | B | 6 comes out. EMPTY becomes 1 (the B on DOUT is a meaningless old word) |
| 125 µs | 0 | 1 | 0 | B | **EMPTY, so nothing happens** |

- At cursor X1 = 60 µs in Fig. 2, PUSH = 1, FULL = 1, COUNT = 4, DOUT = A. E is being pushed but does not go in.
  At X2 = 120 µs, POP = 1, EMPTY = 1, COUNT = 0, and COUNT stays 0 on the next rising edge (125 µs) as well
- The words that came out were the five A, B, C, D, 6, in the same order they went in. The discarded E does not come out (this matches `exp` in the testbench: `PASS`)
- On the rising edge at 95 µs, COUNT stays 2 and only DOUT changes from C to D. The push and the pop are done in one clock

## Putting it on the FPGA

The result of the synthesis tool was checked with yosys. The command is as follows.

```bash
# bash on WSL2
yosys -p "read_verilog fifo4x4.v; synth_gowin -top fifo4x4 -json f.json; stat"
```

| Tool | RAM16SDP4 | Total LUT and MUX2_LUT | ALU |
| --- | --- | --- | --- |
| yosys 0.70+16 (OSS CAD Suite) | 1 | 18 | 9 |

- `mem` (4 bits × 4 words) became 1 small RAM built from LUTs (RAM16SDP4). The same cell as in 10-2
- Synthesis counts can change with the tool version. **When you quote a count, give the version.**
  The count alone also does not decide the speed or area on hardware
- The numbers are synthesis results, not numbers after place-and-route (those are in "Verification by simulation" below)

## Verification by simulation

`fifo4x4.v` and `tb_fifo.v` were taken from the text and run again with Verilator 5.042 and Yosys 0.70+16.
They are kept as sim/03-fifo.v and sim/03-fifo-tb.v. The values were read from the VCD 0.1 µs after each rising edge.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | 0 warnings | 0 | Agrees |
| check result | PASS: 5 words came out in the order they went in, $finish at 140 µs | same | Agrees |
| COUNT / DOUT at 25–55 µs | 1, 2, 3, 4 / A | same. FULL = 1 at 55 µs | Agrees |
| 65 µs (E while full) | COUNT 4, DOUT A | same | Agrees |
| 75, 85, 95 µs | COUNT 3, 2, 2; DOUT B, C, D | same | Agrees |
| 105, 115 µs | COUNT 1, 0; DOUT 6, B; EMPTY = 1 at 115 µs | same | Agrees |
| 125 µs (POP while empty) | COUNT stays 0 | same | Agrees |
| synthesis (Yosys 0.70+16) | 1 RAM16SDP4, 18 LUT and MUX2_LUT, 9 ALU | 1 RAM16SDP4, 15 LUT (2 LUT1 + 6 LUT2 + 2 LUT3 + 5 LUT4) + 3 MUX2_LUT = 18, 9 ALU | Agrees |
| place-and-route (nextpnr-himbaechel 0.11.1-179, `--freq 27`, provisional pin numbers) | (not in the text) | `Max frequency` 178.22 MHz (PASS at 27.00 MHz), 35 LUT4, 12 ALU, 14 DFF, 1 RAM16SDP4 | Supplement |

The 35 LUT4 and 12 ALU of nextpnr include the ALUs added at the entry and exit of the carry chain (9-3).
`Max frequency` is the value of one run; `--seed` was not varied (as in 9-3, the seed alone can move it by 20 to 30 %).

## Results on hardware

On 2026-12-17 the automatic hardware test ([`tests/fpga-hw/`](../../../tests/fpga-hw/README.md) (in Japanese), `npm run fpga:hw -- 10-3`) was run on a Tang Nano 20K.
The sequence of the "Values to check" table was put in first, then `push`, `pop` and `clr` at random, at 27 MHz, and 1,024 clocks of waveforms were recorded.

| Where to look | Expected | Hardware |
| --- | --- | --- |
| COUNT and DOUT of "Values to check" from 25 to 125 µs | as in the table (A, B, C, D, 6 come out in order, E is discarded) | same |
| with random inputs: COUNT, FULL, EMPTY, and DOUT when not empty | same as a queue model run on the PC | same on every clock |
| `push` when full (186 times) | ignored | ignored |
| `pop` when empty (203 times) | ignored | ignored |
| push and pop together (119 times) | COUNT does not change | it did not change |
| Broken on purpose: `pop` delayed by 1 clock | does not match the model | the test failed |

The maximum frequency (estimated at about 178 MHz) was not tried on hardware.

## Sources

Original work. Keeping one extra pointer bit to tell empty from full is the standard way to build a synchronous FIFO
(for example, Clifford E. Cummings's FIFO paper [Simulation and Synthesis Techniques for Asynchronous FIFO Design](https://www.paradigm-works.com/technical-library) also
explains widening the pointers by one bit and comparing them for empty and full). What is built here is a synchronous FIFO, with reads and writes on the same clock,
not the asynchronous FIFO (9-8) the paper deals with.

See also: [FIFO (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/FIFO)
