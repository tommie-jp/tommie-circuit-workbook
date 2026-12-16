---
book: fpga
chapter: 9
id: 9-8
title: A bus across clock domains — Gray code and an asynchronous FIFO
tier: 200
source: 自作
board: —
device: FPGA
ja: d05493898ff1364fa6e2a658b08659eaf3e1d8f4
---

# 9-8 A bus across clock domains — Gray code and an asynchronous FIFO

> [!WARNING]
> **The numbers in the tables and figures of the text come from simulation and from place-and-route (nextpnr) on a PC.**
> On a real Tang Nano 20K it was checked that the `async_fifo` of the text delivers in order, and how empty and full behave (2026-12-16, "Results on hardware" below).
> The `top_afifo` below was run with only the PLL settings changed for the 20K. A real Tang Nano 9K has not been run.

9-7 carried 1 bit across. A value of many bits (a bus) **breaks even when each bit is received through 2 stages**.
Each bit has a different wire length, so at the receiving side's rising edge some bits have finished changing and others have not.
For example, while the 4-bit 0111 (7) changes to 1000 (8), it can be read as any value from 0000 to 1111.

This exercise carries a bus across with two tools.

- **Gray code**: a way of counting where only 1 bit changes at each step. Read in the middle of a change, it gives either the old value or the next one
- **Asynchronous FIFO**: a queue whose writing side and reading side run on different clocks (the 2-clock version of the FIFO in 10-3).
  The data stays in memory, and **only the write position and the read position (in Gray code) cross over**

This exercise builds nothing (it reads simulations and synthesis reports), so it has no wiring diagram, no Analog Discovery 3 and no AD3 `logic` figure.

## Overview

- Binary to Gray is one line, `g = b ^ (b >> 1)` (the same as the Gray code counter of 2-14).
  0 to 8 become 0000, 0001, 0011, 0010, 0110, 0111, 0101, 0100, 1100: neighbors differ in 1 bit only
- When a 4-bit position steps by one and k bits change, 2<sup>k</sup> values can be read in the middle.
  In binary, 7 → 8 and 15 → 0 change 4 bits, giving 16 values. In Gray, always 1 bit changes, giving 2 values (the old or the next) (counted by the testbench below)
- The FIFO is 8 deep (3-bit address), and the positions count in 4 bits, 1 bit wider. The top bit marks "which lap"
- **Empty** (decided on the reading side): read position = write position (as received on the reading side through 2 stages)
- **Full** (decided on the writing side): the write position is exactly one lap ahead of the read position. In Gray this is "the top 2 bits inverted, the rest equal"
- A received position is 2 clocks old. Decided from an old position, **empty and full come on early and go off late**. Reading too much or writing too much never happens (only waiting time is lost)

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/plantuml/08-async-fifo.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Only the two Gray positions cross. The data goes through memory

rectangle "Writing side (wclk 27 MHz)\nwbin → wgray\nfull flag" as W #E8F0FE
rectangle "Memory 8 × 8 bits\nwritten on wclk\nread by address only" as M #FFF8E1
rectangle "Reading side (rclk 10.125 MHz)\nrbin → rgray\nempty flag" as R #E6F4EA
rectangle "2 FF stages\n(rclk)" as S1 #F3E5F5
rectangle "2 FF stages\n(wclk)" as S2 #F3E5F5

W --> M : wdata, address
M --> R : rdata
W --> S1 : wgray
S1 --> R : rq2_wgray
R --> S2 : rgray
S2 --> W : wq2_rgray
@enduml
```

</details>

## Verilog

The full text is `sim/08-async-fifo.v`. Here is the writing half (the reading side has the same form, with `wclk` replaced by `rclk` and full by empty).

```verilog
// async_fifo.v (excerpt)  writing side. Positions are 1 bit wider and go to the other side in Gray
    wire [AW:0] wbin_next  = wbin + {{AW{1'b0}}, winc & ~wfull};
    wire [AW:0] wgray_next = (wbin_next >> 1) ^ wbin_next;          // binary -> Gray
    always @(posedge wclk) begin
        if (winc && !wfull) mem[wbin[AW-1:0]] <= wdata;
        wbin  <= wbin_next;
        wgray <= wgray_next;
        {wq2_rgray, wq1_rgray} <= {wq1_rgray, rgray};               // only the Gray position crosses
    end
    // full: the write position is exactly one lap ahead of the read position (in Gray: top 2 bits inverted, the rest equal)
    assign wfull = (wgray == {~wq2_rgray[AW:AW-1], wq2_rgray[AW-2:0]});
```

- `wgray` is passed straight from an FF output. Passing a combinational output made from binary would carry the glitch of 9-5 across
- The memory contents are read at least 2 clocks after writing, once the position has crossed, so the data lines need no 2-stage receiver

## Testbench

`sim/08-async-fifo-tb.v`. The writing side (27 MHz) writes 0, 1, 2, … on every clock unless full, and stops after 40.
The reading side (10.125 MHz, phase offset by 5 ns, an assumed value) reads on every clock unless empty and checks that the values come in order.
The second half counts how many values can be read in the middle of a 4-bit position step, for binary and for Gray.

```bash
# bash on WSL2
iverilog -g2012 -Wall -o afifo.out async_fifo.v tb_afifo.v
vvp -n afifo.out
```

```text
   350.7 ns: read item 1 (value 0)
   449.4 ns: read item 2 (value 1)
   548.2 ns: read item 3 (value 2)
  4103.8 ns: read item 39 (value 38)
  4202.6 ns: read item 40 (value 39)
wrote 40, read 40, out of order 0
most items inside 8 (depth 8)
write clocks waited on full 54, read clocks waited on empty 5
position 7 -> 8: binary may read 16 values, Gray 2 values
position 15 -> 0: binary may read 16 values, Gray 2 values
largest over 16 steps: binary 16 values, Gray 2 values
```

## Simulated waveforms

Drawn from the VCD (simulated values). W is the write position `wgray`, R is `rq2_wgray` received through 2 stages on the reading side (both are Gray written as binary digits).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/logic/08-async-fifo.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 W steps 1 bit at a time, R skips but is valid
device: generic
time: 70ns/div
signals:
  WCLK:   pattern 01 bit 18.5185ns repeat
  RCLK:   pattern 01 bit 49.3827ns from 5ns repeat
  WFULL:  edges 0s=0 314.823ns=1 388.899ns=0 425.937ns=1 500.013ns=0 537.051ns=1 611.127ns=0 648.165ns=1 685.203ns=0
  REMPTY: edges 0s=1 251.915ns=0
  W3: edges 0s=0 314.823ns=1
  W2: edges 0s=0 166.671ns=1
  W1: edges 0s=0 92.595ns=1 240.747ns=0 537.051ns=1
  W0: edges 0s=0 55.557ns=1 129.633ns=0 203.709ns=1 277.785ns=0 425.937ns=1 648.165ns=0
  R3: edges 0s=0 449.447ns=1
  R2: edges 0s=0 350.681ns=1
  R1: edges 0s=0 251.915ns=1 350.681ns=0 646.979ns=1
  R0: edges 0s=0 350.681ns=1 449.447ns=0 548.213ns=1
buses:
  W: W3..W0 bin
  R: R3..R0 bin
cursors: [300ns, 380ns]
```

</details>

## Values to check (values obtained by running the simulation)

| Item | Value |
| --- | --- |
| Items delivered and order | 40, out of order 0 |
| Most items inside | 8 (equal to the depth; no overflow) |
| Delay of the first item | written at 55.6 ns, read at 350.7 ns (295 ns, about 3 periods of the read clock) |
| How W changes | 1 bit at a time (0000 → 0001 → 0011 → 0010 → 0110 → 0111 → 0101 → 0100 → 1100) |
| How R changes | 0000 → 0010 → 0101 → 1100 → 1101 → 1111. **It skips positions**, but each is a value W has taken |
| Full (WFULL) | 1 at 314.8 ns. W = 1100 (8th item), judged "one lap ahead" of the copy of R, 0000 |

- At cursor X1 = 300 ns in Fig. 2, W = 0b0100 (7 items written) and R = 0b0010 (the reading side knows of 3).
  At X2 = 380 ns, W = 0b1100 and R = 0b0101 (6). The reading side knows fewer items written than there are, so empty comes on early and goes off late.
  The writing side likewise knows fewer items read, so full also comes on early and goes off late. Both err on the safe side
- The read clock is slower than the write clock, so the writer waited 54 times on full. A faster reading side would wait less

## Synthesis and place-and-route

The top level `top_afifo` (`sim/08-async-fifo-top.v`) writes 0, 1, 2, … at 27 MHz, reads at 10.125 MHz from the same PLL as 9-7,
and sets `err` (pin 38) to 1 if the order is wrong. It went through Yosys 0.70+16, nextpnr-himbaechel 0.11.1-179 and gowin_pack (Apicula 0.37.dev29) of the OSS CAD Suite
(`--freq 27`, constraints in `sim/08-async-fifo.cst`).

```text
(estimate right after placement)
Info: Estimated post-place max delay posedge pll.clock_in -> posedge rclk        : 4.08 ns
Info: Estimated post-place max delay posedge rclk         -> posedge pll.clock_in: 1.26 ns
(final estimate after routing)
Info: Max frequency for clock 'pll.clock_in': 123.69 MHz (PASS at 27.00 MHz)
Info: Max frequency for clock         'rclk': 125.33 MHz (PASS at 27.00 MHz)
Info: Max delay posedge pll.clock_in -> posedge rclk        : 6.64 ns
Info: Max delay posedge rclk         -> posedge pll.clock_in: 2.46 ns
```

- The 8 × 8-bit memory became 2 `RAM16SDP4` (small RAMs built from LUTs). Block RAM (8-11) was not used
- After place-and-route: LUT4 95, ALU 32, DFF 59, RAM16SDP4 2, rPLL 1. `gowin_pack` produced a bitstream (this bitstream for the 9K was not programmed)
- The two crossing paths (write position → reading side, read position → writing side) show only a delay and get no pass/fail, as in 9-7.
  `rclk` is judged at 27 MHz (really 10.125 MHz), also as in 9-7. How to write the target is in 9-9

## Verification by simulation

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (Verilator 5.042, `-Wall`, `sim/08-async-fifo.v`) | 0 warnings | 0 (with `-Wno-DECLFILENAME` added) | Agrees |
| Testbench (Icarus Verilog 12.0) | the `text` in the text | same | Agrees |
| Times and values in Fig. 2 | W, R, WFULL, REMPTY | `wgray`, `rq2_wgray`, `wfull`, `rempty` in the VCD (1 ps steps) | Agrees |
| Synthesis and place-and-route | the 6 lines in the text, LUT4 95, ALU 32, DFF 59, RAM16SDP4 2, rPLL 1 | same | Agrees |
| `gowin_pack` | a bitstream is produced | a `.fs` was produced | Agrees |

The testbench crossed the positions with 2-valued logic (skew between bits was only counted as "the number of values that can be read"; no model with skew was run).

## Results on hardware

On 2026-12-16 the automatic hardware test ([`tests/fpga-hw/`](../../../tests/fpga-hw/README.md) (in Japanese), `npm run fpga:hw -- 9-8`) was run on a Tang Nano 20K.
The writing side uses the 27 MHz crystal and the reading side a clock made from **another crystal** (the MS5351 on the board, 15-9). The phase between the two is not fixed and changes on every try.
**Clock by clock.** While the write and read rates were varied, it was tried 5 times each with the reading side at 10.125 MHz and 25 MHz.

| Where to look | Expected | Hardware |
| --- | --- | --- |
| sequence read | same as the sequence written | same all 10 times (nothing missing, repeated or swapped) |
| empty (`rempty`) | the value set by the write position received through 2 stages | 0 clocks disagreed |
| full (`wfull`) | the value set by the read position received through 2 stages | 0 clocks disagreed |
| Broken on purpose: full is never raised | the sequences differ | the test failed |

- The clock number of the other side is known only to ±1 clock, so empty and full were counted as disagreeing only when they matched no value within that width

**A long run comparing Gray code and binary** (2026-12-17, `npm run fpga:hw -- 9-8-long`). The writing side ran at 27 MHz without a pause and the reading side at 3 frequencies, 20 seconds each.

| Where to look | 10.125 MHz | 25 MHz | 33 MHz |
| --- | --- | --- | --- |
| words through the FIFO of the text | about 200 million | about 500 million | 540 million |
| words out of order | 0 | 0 | 0 |
| jumps in an 8-bit count passed in **Gray code** and received through 2 stages | 0 | 0 | 0 |
| jumps in the same count passed in **binary** | 654,963 | 1,630,528 | 2,386,344 |

- **The binary value jumped even when received through 2 stages.** As explained at the start, bits that have finished changing mix with bits that have not. The number of jumps depends on the placement and differed on every rebuild
- **8 FIFOs that pass the positions in binary were built too, but the order was never broken.** The value jumps only right after the other side has moved, and full and empty are decided only by "equal or not",
  so at that moment there probably really is room for (or a word of) 1 more. However, the **number of words inside**, found by subtracting positions, gave impossible values above the depth of 8 about 8 million times in 60 seconds.
  A circuit that uses "how many more fit" would go wrong. Do not take a few working tries as a reason to use binary
- `top_afifo` read with the PLL's 10.125 MHz for about 60 seconds, and `err` stayed 0

Not checked: how often metastability (9-6) occurs, the Gray-code positions inside `async_fifo` themselves (not read out of the FPGA), and operation on a Tang Nano 9K.

## Sources

Original work. The asynchronous FIFO that receives Gray-code positions through 2 stages and tells empty from full with positions 1 bit wider
is the well-known design from Clifford E. Cummings' paper "Simulation and Synthesis Techniques for Asynchronous FIFO Design" (SNUG 2002).

See also: [Gray code (Wikipedia)](https://en.wikipedia.org/wiki/Gray_code), [Clock domain crossing (Wikipedia)](https://en.wikipedia.org/wiki/Clock_domain_crossing), [Icarus Verilog](https://steveicarus.github.io/iverilog/)
