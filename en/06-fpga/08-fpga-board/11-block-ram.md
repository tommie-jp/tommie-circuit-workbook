---
book: fpga
chapter: 8
id: 8-11
title: Block RAM
tier: 100
source: 自作
board: —
device: FPGA
ja: bb3ddb193e4218331866dfe7f44ee71970396b56
---

# 8-11 Block RAM

> [!WARNING]
> **This exercise needs no hardware.** All numbers are results of synthesis (yosys) and place-and-route (nextpnr). No programming and no measurement were done.
> The Verilog was run and checked in Verilator.

Besides LUTs and FFs, an FPGA has **block RAM** that stores data.
The GW1NR-9 of the Tang Nano 9K has `BSRAM: 26` in the nextpnr report (the table of 8-8), and 468 kbit in 8-2.
468 kbit ÷ 26 = **18 kbit (18,432 bits) per block**.
This exercise reads in the synthesis report how the way you write the Verilog decides whether it goes into block RAM or becomes LUTs.

There is no wiring diagram, no Analog Discovery 3 and no `logic` figure (**an exercise with nothing to build**. It is about where memory goes, and makes no circuit that uses pins).

## The form that goes into block RAM

The forms that yosys maps to Gowin block RAM are in `share/yosys/gowin/brams.txt`. The single-port RAM (`$__GOWIN_SP_`) is this.

```text
ram block $__GOWIN_SP_ {
    abits 14;
    widths 1 2 4 9 18 36 per_port;
    ...
    port srsw "A" {
        clock posedge;
        ...
```

- One block takes up to **14 address bits (16,384 words)**, with a **word width of 1, 2, 4, 9, 18 or 36 bits**.
  The six shapes are 16K × 1, 8K × 2, 4K × 4, 2K × 9, 1K × 18 and 512 × 36, each up to 18,432 bits
- The port says `clock posedge`. Only the form that **reads and writes on the rising edge of the clock** becomes block RAM
- The same file also has a dual-port RAM (`$__GOWIN_DP_`, widths 1, 2, 4, 9, 18). Only the single-port one is covered here

## Logic diagram

A RAM is a box that gives one word for an address. To write, set `we` to 1 and put in `din`.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/08-fpga-board/plantuml/11-block-ram.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 At the rising clock edge, the address selects where to write or read (reads follow the clock too)

rectangle "addr\n(ABITS lines)" as A
rectangle "din\n(WIDTH lines)" as D
rectangle "we" as W
rectangle "mem\n2^ABITS words × WIDTH bits" as M #FFF8E1
rectangle "dout\n(WIDTH lines)\nupdated at the rising clock edge" as Q #E6F4EA

A --> M
D --> M
W --> M
M --> Q
@enduml
```

</details>

## Verilog

```verilog
// RAM with one read/write port. Writes with the clock and reads with the clock
module ram #(
    parameter ABITS = 8,
    parameter WIDTH = 8
) (
    input                  clk,
    input                  we,
    input      [ABITS-1:0] addr,
    input      [WIDTH-1:0] din,
    output reg [WIDTH-1:0] dout
);
    reg [WIDTH-1:0] mem [0:(1 << ABITS) - 1];

    always @(posedge clk) begin
        if (we) mem[addr] <= din;
        dout <= mem[addr];
    end
endmodule
```

- The array `mem` becomes the RAM. `ABITS` is the number of address bits and `WIDTH` the word width
- **The read (`dout <= mem[addr]`) is also written inside the clocked `always`.** This is the form that goes into block RAM
- Reading the same address on the same clock as a write gives the old value before the write on `dout` (because of `<=`)

```bash
# bash on WSL2
verilator --lint-only -Wall ram.v
```

The lint gives 0 warnings.

### Run it

Write 3 values into 256 words × 8 bits (`ABITS` = 8, `WIDTH` = 8) and read them back.

```verilog
// writes 3 values into ram (256 words × 8 bits) and shows that the read is one clock late
module tb_ram;
    reg        clk = 1'b0;
    reg        we = 1'b0;
    reg  [7:0] addr = 8'd0;
    reg  [7:0] din = 8'd0;
    wire [7:0] dout;

    ram #(.ABITS(8), .WIDTH(8)) dut (.clk(clk), .we(we), .addr(addr), .din(din), .dout(dout));

    always #5 clk = ~clk;

    task step(input w, input [7:0] a, input [7:0] d);
        begin
            we = w; addr = a; din = d;
            @(posedge clk); #1;
            $display("t=%0t  we=%b addr=%h din=%h  dout=%h", $time, w, a, d, dout);
        end
    endtask

    initial begin
        @(posedge clk); #1;
        step(1'b1, 8'h10, 8'hA5);   // write A5 to address 0x10
        step(1'b1, 8'h11, 8'h3C);
        step(1'b1, 8'h12, 8'h7E);
        step(1'b0, 8'h10, 8'h00);   // read address 0x10
        step(1'b0, 8'h11, 8'h00);
        step(1'b0, 8'h12, 8'h00);
        step(1'b0, 8'h20, 8'h00);   // an address not written
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_ram tb.v ram.v
./obj_dir/Vtb_ram
```

```text
t=16  we=1 addr=10 din=a5  dout=00
t=26  we=1 addr=11 din=3c  dout=00
t=36  we=1 addr=12 din=7e  dout=00
t=46  we=0 addr=10 din=00  dout=a5
t=56  we=0 addr=11 din=00  dout=3c
t=66  we=0 addr=12 din=00  dout=7e
t=76  we=0 addr=20 din=00  dout=00
```

- On a write clock, `dout` is 00 (the value before the write). When reading, the written value appears **after the rising edge of the clock that was given the address**
- An address not written (0x20) gives 00. In simulation the initial value of `mem` just happens to be 0. A real RAM does not necessarily start from 0 (initial values are in 8-24)

## Synthesizing and reading what it went into

`ABITS` and `WIDTH` were changed with `chparam` and synthesized (everything else as in 8-4).

```bash
# bash on WSL2
yosys -p "read_verilog ram.v; chparam -set ABITS 8 -set WIDTH 8 ram; synth_gowin -top ram; stat"
```

To reduce the pins, place-and-route was run with the RAM wrapped in a small top level that shifts in the address and the write value through one shift register
(the table counts only the RAM cells, not the FFs and LUTs of the wrapper).

| Address × width | Capacity | yosys cells | BSRAM of nextpnr |
| --- | --- | --- | --- |
| 16 words × 8 | 128 bits | RAM16SDP4 × 2 + DFF × 8 | 0 / 26 |
| 256 words × 8 | 2,048 bits | SPX9 × 1 | 1 / 26 |
| 1,024 words × 16 | 16,384 bits | SPX9 × 1 | 1 / 26 |
| 2,048 words × 16 | 32,768 bits | SPX9 × 2 | 2 / 26 |
| 8,192 words × 8 | 65,536 bits | SP × 4 | 4 / 26 |
| 16,384 words × 8 | 131,072 bits | SP × 8 | 8 / 26 |
| 32,768 words × 8 | 262,144 bits | SP × 16 + LUT 10 + DFF 1 | 16 / 26 |
| 65,536 words × 8 | 524,288 bits | SP × 32 + LUT 36 + MUX2_LUT 24 + DFF 2 | 32 / 26 → **cannot be placed** |

- With yosys 0.33 and 0.69+274, the number of RAM cells was the same (the number of LUTs changes with the version. 8-8)
- **A small 16-word RAM does not use block RAM.** It is 2 RAMs made of LUTs (`RAM16SDP4` = 16 words × 4 bits),
  with 8 FFs on the read output. Blocks come in 18 kbit units, so a 128-bit RAM was sent to the LUTs
- **256 words × 8 is one block.** It uses only 2,048 bits, but takes a whole block, and the remaining 16 kbit cannot be shared with other RAMs
- As the capacity grows, the number of blocks grows close to capacity ÷ 16,384 (4 for 65,536 bits at 8 bits wide)
- **65,536 words × 8 (512 kbit) does not fit in the FPGA.** Synthesis passes, but place-and-route stopped with `Unable to place cell ... no BELs remaining to implement cell type 'SP'`.
  There are only 26 blocks. Design RAMs that fit in the 468 kbit of 8-2
- 512 words × 32 bits passed synthesis as one SPX9, but place-and-route (in the wrapped form above) stopped on a hold time violation.
  The cause (the way the wrapper is built?) has not been investigated

### When the read does not follow the clock

A RAM with the read taken out of the clock (`ramasync`), written as `assign dout = mem[addr];`, was synthesized with the same values.

| Address × width | Block RAM | RAM made of LUTs (RAM16SDP4) | LUT (0.33 / 0.69) | MUX2_LUT (0.33 / 0.69) |
| --- | --- | --- | --- | --- |
| 16 words × 8 | 0 | 2 | 0 / 0 | 0 / 0 |
| 256 words × 8 | 0 | 32 | 180 / 148 | 120 / 56 |
| 1,024 words × 16 | 0 | 256 | 2,064 / 2,754 | 1,312 / 2,180 |

A form that outputs the read through combinational logic does not go into block RAM. The RAM is made of LUTs, and the read selection is built from LUTs and selectors.
**256 words × 8 would take one block RAM and 0 LUTs with a clocked read, but became about 180 LUTs.**
On an FPGA with 8,640 LUTs, 1,024 words × 16 takes over two thousand, 1/4 to 1/3 of the whole.

Putting initial values into a ROM with `$readmemh` and reading whether it goes into block RAM or LUTs is split off into 8-24.

## Values to check

Synthesis and place-and-route results (not measured values). The tools are yosys 0.33 and 0.69+274, and nextpnr-himbaechel 0.11.1-54.

| Item | Value to check | Where it comes from |
| --- | --- | --- |
| Number and size of block RAMs | 26, 18 kbit each | `BSRAM: 26` of nextpnr and the 468 kbit of 8-2 |
| 256 words × 8 (clocked read) | 1 SPX9. BSRAM 1 / 26 in nextpnr | `stat` of yosys, nextpnr |
| 16 words × 8 | no block, 2 RAM16SDP4 | same |
| 8,192 words × 8 | 4 SP. BSRAM 4 / 26 | same |
| 65,536 words × 8 | BSRAM 32 / 26, cannot be placed | nextpnr error |
| 256 words × 8 with an unclocked read | no block, 180 LUTs (0.33) | `stat` of yosys |

Writing the RAM on hardware, reading it back and seeing the one-clock read delay with Logic has not been done. The numbers are limited to what is known before programming.

## Verification by simulation

The `ram.v` and `tb_ram.v` of the text were run again with Verilator 5.042, Yosys 0.33, Yosys 0.70+16 and nextpnr-himbaechel 0.11.1-63.
`ramasync` was written from the description in the text (`assign dout = mem[addr];`).
The files are `sim/11-block-ram.v` `sim/11-block-ram-async.v` `sim/11-block-ram-tb.v` (the ROM part is in 8-24).
The place-and-route wrapper is `sim/11-block-ram-wrap.v` (`ramwrap`. It shifts in the address, the write value and `we` through one shift register, and outputs the XOR of the read value on one line) and `sim/11-block-ram-wrap.cst`.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`ram.v`) | 0 warnings | 0 | Agrees |
| 7 lines of `tb_ram` | dout = 00, 00, 00, a5, 3c, 7e, 00 | same | Agrees |
| Synthesis 16 × 8 | RAM16SDP4 × 2 + DFF × 8 | same | Agrees |
| Synthesis 256 × 8, 1024 × 16 | SPX9 × 1 | same | Agrees |
| Synthesis 2048 × 16 | SPX9 × 2 | same | Agrees |
| Synthesis 8192 × 8, 16384 × 8 | SP × 4, SP × 8 | same | Agrees |
| Synthesis 32768 × 8 | SP × 16 + LUT 10 + DFF 1 | same | Agrees |
| Synthesis 65536 × 8 | SP × 32 + LUT 36 + MUX2_LUT 24 + DFF 2 | same | Agrees |
| Synthesis 512 × 32 | SPX9 × 1 | same | Agrees |
| Combinational read (16 × 8, 256 × 8, 1024 × 16) | RAM16SDP4 2, 32, 256, LUT 0, 180, 2,064, MUX2_LUT 0, 120, 1,312 | same | Agrees |
| RAM cells with yosys 0.70+16 (16×8 to 65,536×8, 512×32) | the same cell counts as the 0.33 table above | same. The accompanying LUT, DFF and MUX2_LUT counts are the same too | Agrees |
| Combinational read (0.70+16) | LUT 148, 2,754, MUX2_LUT 56, 2,180 (256 × 8, 1,024 × 16) | same | Agrees |
| BSRAM of nextpnr (16×8, 256×8, 1,024×16, 2,048×16, 8,192×8, 16,384×8, 32,768×8) | 0, 1, 1, 2, 4, 8, 16 / 26 | same (`json` of 0.70+16) | Agrees |
| nextpnr for 65,536 × 8 | BSRAM 32 / 26, cannot be placed (`no BELs remaining to implement cell type 'SP'`) | same | Agrees |
| nextpnr for 512 × 32 | synthesis gives one SPX9, place-and-route stops on a hold time violation | stopped with `ERROR: Hold/min time violation for clock 'posedge u.clk'` (BSRAM 1 / 26) | Agrees |

This table is the result of synthesis without `-json`. In the RAM table of 10-2, 0.33 with `-json` had given LUTs
(with or without `-json`, 512 words and more became LUTs or SPX9. See the check in 10-2).

Passing the `json` of yosys 0.33 to nextpnr, 512 words and more are LUT RAMs (`RAM16SDP4`), so 1,024 × 16 and up cannot be placed
(`Unable to place cell ... RAM16SDP4`). This is the same effect as the `-json` difference above, and the BSRAM counts in the text are results of 0.69+274.
The 0.70+16 used here reproduced the numbers of this table.

## Sources

Original work.

- Form of the block RAM (14 address bits, widths 1, 2, 4, 9, 18, 36, `clock posedge`): `share/yosys/gowin/brams.txt` of the yosys
  in OSS CAD Suite (2026-10-10). The LUT RAM (`$__GOWIN_LUTRAM_`, `abits 4`, `width 4`) is in `lutrams.txt` in the same place
- Number (26) and capacity (468 kbit): the `BSRAM` line of `Device utilisation` of nextpnr, and the table of 8-2
  (Sipeed's [Tang Nano 9K page](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html))
