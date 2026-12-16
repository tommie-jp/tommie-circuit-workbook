---
book: fpga
chapter: 10
id: 10-2
title: RAM — reading and writing on the clock
tier: 50
source: 自作
board: —
device: SIM
ja: 1dadcc3b38680fc8c613bd07dd8c9c490f7c4180
---

# 10-2 RAM — reading and writing on the clock

The ROM of 10-1 had fixed contents and could only be read. A RAM is the same kind of array, but it can also be **written**.
A word that was written can be read back later, so RAM serves as the CPU's working memory or as the store for LED display data.

In this exercise a RAM of 16 words × 8 bits is written in Verilog. It differs from the ROM in two ways:
it has an input `we` (write enable) that decides whether to write, and reading also follows the **rising edge of the clock**.

This exercise runs only in Verilator on a PC. Nothing is built, so it has no wiring diagram and no Analog Discovery 3.
That the same circuit reads and writes the same way in an FPGA was checked on a Tang Nano 20K ("Results on hardware" below).

## Overview

- On a rising edge with `we` at 1, `wdata` is written to the address `addr`. With `we` at 0, the array does not change
- Reading also happens on the rising edge. The word at `addr` at the moment of the edge goes into `rdata` and stays there until the next rising edge.
  The ROM of 10-1 used `assign`, so a new address gave a new word at once; this RAM gives the word **one clock after the address goes in**
- The reason for this form is that the memory cells inside an FPGA (block RAM) use the clock for reading.
  Written this way, the synthesis tool can easily map it onto those cells (see "Putting it on the FPGA" below)
- What happens when the same address is written and read on the same clock? In the form written here, the **word before the write** is read.
  A `<=` (nonblocking) assignment takes the right-hand side at the moment of the edge and updates everything together at the end of the edge (2-2).
  The written word can be read on the next clock

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/plantuml/02-ram.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 On each rising edge, if we is 1 write wdata to addr, and put the word at addr into rdata

rectangle "addr[3:0]" as ADDR #E8F0FE
rectangle "wdata[7:0]" as WD #E8F0FE
rectangle "we" as WE #E8F0FE
rectangle "RAM\nmem[0:15]\n8 bits × 16 words" as RAM #E6F4EA
rectangle "rdata[7:0]\n(updated on the rising edge)" as RD #F3E5F5

ADDR --> RAM
WD --> RAM
WE --> RAM
RAM --> RD
@enduml
```

</details>

## Verilog

```verilog
// ram16x8.v  RAM of 16 words x 8 bits. Both writing and reading happen on the rising edge of the clock
module ram16x8 (
    input  wire       clk,
    input  wire       we,        // when 1, write wdata to addr on this rising edge
    input  wire [3:0] addr,
    input  wire [7:0] wdata,
    output reg  [7:0] rdata
);
    reg [7:0] mem [0:15];

    always @(posedge clk) begin
        if (we)
            mem[addr] <= wdata;
        rdata <= mem[addr];      // the word read stays in rdata until the next rising edge
    end
endmodule
```

- The array declaration is the same as the ROM of 10-1. The difference is the assignment to `mem[addr]` inside `always @(posedge clk)`
- `rdata` is a `reg` and changes only on a rising edge. `rdata` becomes 8 flip-flops for its 8 bits
- This RAM has no initial values. Verilator is two-valued, so it starts at 0, but what a real FPGA does
  depends on the cells and on the synthesis tool settings. Use it so that every address is written before it is read

## Testbench

The testbench writes A5 to address 3 and 3C to address 7, and reads them back. Then it reads address 3 while rewriting it to 5A, and checks that the word before the write, A5, is read.
The inputs change 1 µs after each rising edge (as in 2-10).

```verilog
// tb_ram.v  write -> read -> read the same address while writing it -> read again
module tb_ram;
    reg        clk = 0;
    reg        we = 0;
    reg  [3:0] addr = 0;
    reg  [7:0] wdata = 0;
    wire [7:0] rdata;
    integer    ng = 0;

    ram16x8 u (.clk(clk), .we(we), .addr(addr), .wdata(wdata), .rdata(rdata));

    always #5 clk = ~clk;        // rising edges at 5, 15, 25, ... us

    // change the inputs 1 us after the rising edge, then wait for one rising edge
    task step(input w, input [3:0] a, input [7:0] d);
        begin
            we = w; addr = a; wdata = d;
            @(posedge clk); #1;
        end
    endtask

    task expect_rdata(input [7:0] e);
        begin
            if (rdata !== e) begin
                ng = ng + 1;
                $display("NG: rdata=%h (expected %h)", rdata, e);
            end
        end
    endtask

    initial begin
        $dumpfile("ram.vcd");
        $dumpvars(0, tb_ram);
        @(posedge clk); #1;          // 6 us
        step(1, 4'h3, 8'hA5);        // write A5 to address 3
        step(1, 4'h7, 8'h3C);        // write 3C to address 7
        step(0, 4'h3, 8'h00);        // read address 3 (goes into rdata on the rising edge)
        expect_rdata(8'hA5);
        step(0, 4'h7, 8'h00);        // read address 7
        expect_rdata(8'h3C);
        step(1, 4'h3, 8'h5A);        // read address 3 while rewriting it to 5A
        expect_rdata(8'hA5);         // what was read is the word before the write
        step(0, 4'h3, 8'h00);        // read it once more
        expect_rdata(8'h5A);
        step(0, 4'h7, 8'h00);        // address 7, not written, is still 3C
        expect_rdata(8'h3C);
        if (ng == 0) $display("PASS");
        else         $display("FAIL: %0d errors", ng);
        $finish;
    end
endmodule
```

## Run it

```bash
# bash on WSL2
verilator --lint-only -Wall ram16x8.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_ram ram16x8.v tb_ram.v
./obj_dir/Vtb_ram
```

The lint of `ram16x8.v` passed with 0 warnings (Verilator 5.042). The run printed `PASS`, and `$finish` came at 80 µs.

## Simulated waveforms

The VCD was read and drawn in the same form as a logic analyzer screen. These are simulation values, not a waveform measured on hardware.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/logic/02-ram.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 5A written at 55 us, RDATA still A5. 5A at 65 us
device: generic
time: 8us/div
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0
  WE: edges 0s=0 6us=1 26us=0 46us=1 56us=0
  A3: edges 0s=0
  A2: edges 0s=0 16us=1 26us=0 36us=1 46us=0 66us=1
  A1: edges 0s=0 6us=1
  A0: edges 0s=0 6us=1
  W7: edges 0s=0 6us=1 16us=0
  W6: edges 0s=0 46us=1 56us=0
  W5: edges 0s=0 6us=1 26us=0
  W4: edges 0s=0 16us=1 26us=0 46us=1 56us=0
  W3: edges 0s=0 16us=1 26us=0 46us=1 56us=0
  W2: edges 0s=0 6us=1 26us=0
  W1: edges 0s=0 46us=1 56us=0
  W0: edges 0s=0 6us=1 16us=0
  R7: edges 0s=0 35us=1 45us=0 55us=1 65us=0
  R6: edges 0s=0 65us=1 75us=0
  R5: edges 0s=0 35us=1 65us=0 75us=1
  R4: edges 0s=0 45us=1 55us=0 65us=1
  R3: edges 0s=0 45us=1 55us=0 65us=1
  R2: edges 0s=0 35us=1 65us=0 75us=1
  R1: edges 0s=0 65us=1 75us=0
  R0: edges 0s=0 35us=1 45us=0 55us=1 65us=0
buses:
  ADDR: A3..A0 hex
  WDATA: W7..W0 hex
  RDATA: R7..R0 hex
cursors: [60us, 70us]
```

</details>

## Values to check (values obtained by running the simulation)

| Rising edge | WE | ADDR | WDATA | RDATA after this edge | What happened |
| --- | --- | --- | --- | --- | --- |
| 15 µs | 1 | 3 | A5 | 00 | A5 written to address 3. RDATA is still 0 (the word before the write) |
| 25 µs | 1 | 7 | 3C | 00 | 3C written to address 7 |
| 35 µs | 0 | 3 | — | A5 | address 3 read |
| 45 µs | 0 | 7 | — | 3C | address 7 read |
| 55 µs | 1 | 3 | 5A | A5 | address 3 read while 5A is written. RDATA is A5, from before the write |
| 65 µs | 0 | 3 | — | 5A | address 3 read again. It has changed to 5A |
| 75 µs | 0 | 7 | — | 3C | address 7, not written, is still 3C |

- Before the first write (`we`, `addr` and `wdata` set at 6 µs, written on the rising edge at 15 µs), `mem` starts at 0.
  The rising edge at 15 µs read the word at address 0, so RDATA stays 00
- At cursor X1 = 60 µs in Fig. 2, WE = 0, ADDR = 3, RDATA = A5. 5A was written at 55 µs, yet RDATA still shows the word before the write.
  At X2 = 70 µs RDATA has changed to 5A
- From address in to word out always takes one rising edge. ADDR changed to 3 at 26 µs, but RDATA becomes A5 at 35 µs

## Putting it on the FPGA

Yosys was used to see which cells the synthesis tool makes of this code. The command is as follows.

```bash
# bash on WSL2
yosys -p "read_verilog ram16x8.v; synth_gowin -top ram16x8 -json r.json; stat"
```

| Number of words (8 bits wide) | yosys 0.70+16 (OSS CAD Suite) |
| --- | --- |
| 16 (this exercise) | 2 RAM16SDP4, 8 DFF |
| 64 | 8 RAM16SDP4, 8 DFF, 60 LUT and MUX2_LUT |
| 512 | 1 SPX9 |
| 2048 | 1 SPX9 |

- 16 words became 2 small RAMs built from LUTs (RAM16SDP4, 4 bits wide × 16 words). The 8 DFFs are `rdata`
- From 512 words up, it became 1 SPX9 (Gowin's block RAM used as a single port). **The same way of writing Verilog becomes different cells depending on the number of words.**
- The numbers in the table are "synthesis results". Passing the 512 words through nextpnr placed the SPX9 in 1 BSRAM (out of 26). The block RAM capacity of the Tang Nano 9K is not checked in this exercise (read it in 8-1 and the maker's documents)
- The read delay (ns) and the power consumption were not measured on hardware

## Verification by simulation

`ram16x8.v` and `tb_ram.v` were taken from the text and run again with Verilator 5.042 and Yosys 0.70+16.
They are kept as sim/02-ram.v and sim/02-ram-tb.v. The values were read from the VCD 0.1 µs after each rising edge.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | 0 warnings | 0 | Agrees |
| check result | PASS | PASS | Agrees |
| RDATA after 15 µs | 00 | 00 | Agrees |
| RDATA after 35 µs and 45 µs | A5, 3C | A5, 3C | Agrees |
| after 55 µs (read while writing) | A5 | A5 | Agrees |
| RDATA after 65 µs and 75 µs | 5A, 3C | 5A, 3C | Agrees |
| synthesis (16 words) | 2 RAM16SDP4, 8 DFF | same | Agrees |
| synthesis (64 words) | 8 RAM16SDP4, 8 DFF, 60 LUT and MUX2_LUT | same (4 LUT3 + 32 LUT4 + 16 MUX2_LUT5 + 8 MUX2_LUT6 = 60) | Agrees |
| synthesis (512 and 2048 words) | 1 SPX9 | 1 SPX9 (with or without `-json`) | Agrees |
| place-and-route (nextpnr-himbaechel 0.11.1-179, 512 words) | (not in the text) | 1 BSRAM (out of 26), `No Fmax available` | Supplement |

The word counts of 512 and above were made by rewriting the width of `addr` and the range of `mem` (`mem [0:511]` and so on).
The 512-word synthesis result was passed through nextpnr-himbaechel 0.11.1-179 with provisionally assigned pins. The SPX9 was placed in 1 BSRAM (consistent with "Gowin's block RAM" in the text).

## Results on hardware

On 2026-12-16 the automatic hardware test ([`tests/fpga-hw/`](../../../tests/fpga-hw/README.md) (in Japanese), `npm run fpga:hw -- 10-2`) was run on a Tang Nano 20K.
The 16-word RAM of this exercise (RAM16SDP4) and one with only the number of words changed to 512 (SPX9, block RAM) ran at 27 MHz, and 1,024 clocks of waveforms were recorded.
Both RAMs gave the results in the table below (the 512 words on 2026-12-17).

| Where to look | Expected | Hardware |
| --- | --- | --- |
| RDATA of "Values to check" from 35 to 75 µs | A5, 3C, A5, 5A, 3C | same |
| random reads and writes | the word before the write comes out on the clock after the address goes in | so on every clock |
| of these, reads of the address being written | the word before the write | the word before the write all 461 times |
| Broken on purpose: `we` delayed by 1 clock | wrong words come out | the test failed |

- **Do not rely on the contents of an address not yet written.** A reset does not clear the RAM, and words written earlier remain. The RDATA (00) at 15 and 25 µs in the table comes from the simulation starting at 0, so it was not compared on hardware
- In the 512-word RAM only 16 addresses, 33 apart, were used. Not every address was tried

## Sources

Original work. Reading the value before the write with `<=` follows a rule of the Verilog language (IEEE 1364-2005, Section 9, nonblocking assignment).
The cell names (RAM16SDP4, SPX9) are the names that yosys `synth_gowin` printed, checked by running it (the table above).

See also: [Random-access memory (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ランダムアクセスメモリ), [Yosys documentation](https://yosyshq.readthedocs.io/projects/yosys/en/latest/)
