---
book: fpga
chapter: 10
id: 10-13
title: A RAM with separate read and write ports
tier: 200
source: 自作
board: —
device: FPGA
ja: 2f5082f0d8c0b6abc3784a1e519a5004dccbaab9
---

# 10-13 A RAM with separate read and write ports

> [!WARNING]
> **This exercise needs no hardware.** The "Values to check" and the synthesis table are results of Verilator simulation, synthesis (yosys) and place-and-route (nextpnr).
> That real RAM returns the same words was checked on a Tang Nano 20K (2026-12-16, "Results on hardware" below). A real Tang Nano 9K has not been checked.

The RAMs of 10-2 and 8-11 had a single address input. The same `addr` is used for writing and reading, so no other address can be read while writing.
An FPGA's block RAM can be used **with separate write and read addresses**. This form, with one write port and one read port, is called a simple dual port (SDP) RAM.

This form is useful when the writer and the reader are different circuits. The logic analyzer (12-6) keeps writing samples while reading the stored samples out over UART.
The FIFO (10-3) and the hand-over between two circuits on different clocks (9-8) are also built on this RAM.
In this exercise a RAM with separate write and read ports is written in Verilog, "reading another address while writing" and "reading the same address while writing" are checked on the same clock,
and we read which block RAM cell of the Tang Nano 9K the synthesis tool makes of it.

There is no wiring diagram and no Analog Discovery 3 (**nothing is built**: this is about memory mapping, and no circuit using pins is made).

## Overview

- **Write port**: on a rising edge with `we` at 1, `wdata` is written to the address `waddr` (as in 10-2)
- **Read port**: on a rising edge, the word at the address `raddr` goes into `rdata`. The word comes out one clock after the address goes in (as in 10-2 and 8-11)
- **The two work at the same time**: on the same rising edge, address 0 can be written while address 5 is read. A single-port RAM takes 2 clocks
- **Reading the same address while writing it**: written this way, the **word before the write** is read (`<=` reads the value at the moment of the rising edge; 2-2, 10-2). The written word can be read on the next clock.
  Real block RAM also has a setting that passes the written word straight to the read port. Which one you get is decided by the synthesis tool from how the Verilog is written
- **The clocks can be separate**: the `always` blocks of the write port and the read port may use different clocks (`wclk`, `rclk`). Block RAM is built so that its two ports can run on different clocks.
  It is the foundation for passing data between two circuits on different clocks (9-8). However, the address (pointer) that tells the other side how far has been written needs its own safe way across
- **On separate clocks, do not read the address being written**: when a write and a read meet at the same address, the word read can be a mix of bits that is neither the word before the write nor the written word (seen on hardware; "Results on hardware" below).
  The FIFO of 9-8 reads only addresses known to be fully written, so the two never meet

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/plantuml/13-dual-port-ram.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The write port (waddr, wdata, we) and the read port (raddr → rdata) connect separately to the same array

rectangle "write port\nwclk, we\nwaddr, wdata" as W #E8F0FE
rectangle "mem\n2^ABITS words × WIDTH bits" as M #FFF8E1
rectangle "read port\nrclk, raddr" as R #E8F0FE
rectangle "rdata\n(updated on the rising edge of rclk)" as Q #F3E5F5

W --> M
R --> M
M --> Q
@enduml
```

</details>

## Verilog

```verilog
// sdpram.v  RAM with separate read and write ports (simple dual port). Write at waddr, read at raddr; both work within the same clock
//   reading also follows the clock (the form that goes into block RAM, 8-11). The write and read clocks can also be separate (wclk, rclk)
module sdpram #(
    parameter ABITS = 4,
    parameter WIDTH = 8
) (
    input                  wclk,
    input                  we,
    input      [ABITS-1:0] waddr,
    input      [WIDTH-1:0] wdata,
    input                  rclk,
    input      [ABITS-1:0] raddr,
    output reg [WIDTH-1:0] rdata
);
    reg [WIDTH-1:0] mem [0:(1 << ABITS) - 1];

    always @(posedge wclk)
        if (we) mem[waddr] <= wdata;     // write port

    always @(posedge rclk)
        rdata <= mem[raddr];             // read port (comes out one clock later)
endmodule
```

- The only differences from `ram16x8` of 10-2 are that the address is split into two, `waddr` and `raddr`, and that there are two `always` blocks
- Both `always` blocks touch the same `mem`, but only one of them writes, so there is no conflict
- The testbench of this exercise connects the same `clk` to `wclk` and `rclk`

## Testbench

On each rising edge, the testbench gives one set of write address, write value and read address, and compares `rdata` after the edge with the expected value. The whole testbench is in sim/13-dual-port-ram-tb.v.

```verilog
step(1, 4'd0, 8'h11, 4'd0, 8'h00);      // write 11 to address 0. Reading the same address gives 00, from before the write
step(1, 4'd1, 8'h22, 4'd0, 8'h11);      // read address 0 while writing 22 to address 1 -> 11
step(1, 4'd2, 8'h33, 4'd2, 8'h00);      // read the same address 2 while writing 33 to it -> 00, from before the write
step(0, 4'd0, 8'h00, 4'd2, 8'h33);      // read address 2 without writing -> 33
step(0, 4'd0, 8'h00, 4'd1, 8'h22);      // read address 1 -> 22
```

## Run it

```bash
# bash on WSL2
verilator --lint-only -Wall sdpram.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_sdp sdpram.v tb_sdp.v
./obj_dir/Vtb_sdp
```

The lint passed with 0 warnings (Verilator 5.042). The run printed the following.

```text
 rising edge at 15 us: we=1 waddr=0 wdata=11 raddr=0 → rdata=00
 rising edge at 25 us: we=1 waddr=1 wdata=22 raddr=0 → rdata=11
 rising edge at 35 us: we=1 waddr=2 wdata=33 raddr=2 → rdata=00
 rising edge at 45 us: we=0 waddr=0 wdata=00 raddr=2 → rdata=33
 rising edge at 55 us: we=0 waddr=0 wdata=00 raddr=1 → rdata=22
PASS
```

## Simulated waveforms

The VCD was read and drawn in the same form as a logic analyzer screen. These are simulation values, not a waveform measured on hardware.
The upper 2 bits (3–2) of the addresses are always 0, so only the lower 2 bits are shown.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/logic/13-dual-port-ram.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 25 us reads 11 at 0 mid-write, 35 us old 00 at 2
device: generic
time: 6us/div
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0
  WE: edges 0s=0 6us=1 36us=0
  WA1: edges 0s=0 26us=1 36us=0
  WA0: edges 0s=0 16us=1 26us=0
  WD7: edges 0s=0
  WD6: edges 0s=0
  WD5: edges 0s=0 16us=1 36us=0
  WD4: edges 0s=0 6us=1 16us=0 26us=1 36us=0
  WD3: edges 0s=0
  WD2: edges 0s=0
  WD1: edges 0s=0 16us=1 36us=0
  WD0: edges 0s=0 6us=1 16us=0 26us=1 36us=0
  RA1: edges 0s=0 26us=1 46us=0
  RA0: edges 0s=0 46us=1
  RD7: edges 0s=0
  RD6: edges 0s=0
  RD5: edges 0s=0 45us=1
  RD4: edges 0s=0 25us=1 35us=0 45us=1 55us=0
  RD3: edges 0s=0
  RD2: edges 0s=0
  RD1: edges 0s=0 45us=1
  RD0: edges 0s=0 25us=1 35us=0 45us=1 55us=0
buses:
  WADDR: WA1 WA0 hex
  WDATA: WD7..WD0 hex
  RADDR: RA1 RA0 hex
  RDATA: RD7..RD0 hex
cursors: [30us, 40us]
```

</details>

## Values to check (values obtained by running the simulation)

| Rising edge | WE | WADDR | WDATA | RADDR | RDATA after the edge | What happened |
| --- | --- | --- | --- | --- | --- | --- |
| 15 µs | 1 | 0 | 11 | 0 | 00 | address 0 written. Reading the same address gives 00, from before the write |
| 25 µs | 1 | 1 | 22 | 0 | 11 | another address (0) could be read while writing |
| 35 µs | 1 | 2 | 33 | 2 | 00 | reading the same address while writing gives 00, from before the write |
| 45 µs | 0 | — | — | 2 | 33 | read on the next clock, it is 33 |
| 55 µs | 0 | — | — | 1 | 22 | the 22 written at 25 µs |

- At cursor X1 = 30 µs in Fig. 2, RDATA = 11 (the read at 25 µs). At X2 = 40 µs, RDATA = 00 (the same address was read at 35 µs)
- On the single rising edge at 25 µs, both the write (22 to address 1) and the read (11 from address 0) were done. A single-port RAM would take 2 clocks

## Synthesizing it and reading what it went into

```bash
# bash on WSL2
yosys -p "read_verilog sdpram.v; chparam -set ABITS 8 -set WIDTH 8 sdpram; synth_gowin -top sdpram -json s.json; stat"
```

Place-and-route was run with a wrapper on the same idea as 8-11 (`sdpwrap` in sim/13-dual-port-ram-wrap.v: address, value and `we` go in through one shift register, and the XOR of the read values comes out on one line). The constraints are in sim/13-dual-port-ram-wrap.cst.

| Addresses × width | yosys 0.70+16 | nextpnr BSRAM |
| --- | --- | --- |
| 16 words × 8 | RAM16SDP4 × 2 + DFF × 8 | 0 / 26 |
| 256 words × 8 | **DPX9B × 1** | 1 / 26 |
| 1,024 words × 16 | DPX9B × 1 | 1 / 26 |
| 4,096 words × 8 | DPB × 2 | 2 / 26 |
| 32,768 words × 8 | DPB × 16 + LUT 10 + DFF 1 | 16 / 26 |

- 256 words and above became **two-port block RAM cells** (DPX9B, DPB). The form with a read port separate from the write port uses one of the two block RAM ports for writing only and the other for reading only
- 16 words became a RAM built from LUTs (`RAM16SDP4`), the same as the single-port RAM of 8-11. The SDP in the name `RAM16SDP4` is simple dual port: the LUT RAM has two ports to begin with
- 4,096 words × 8 (the size of the logic analyzer of 12-6) needs 2. One is 18 kbit (8-11), so 32 kbit needs 2
- nextpnr's maximum frequency estimates, wrapper included, are 273 MHz for 16 words, 146 MHz for 256 words, 126 MHz for 4,096 words and 107 MHz for 32,768 words (all PASS at 27 MHz; `--seed` was not varied)

## Verification by simulation

sim/13-dual-port-ram.v (`sdpram`), sim/13-dual-port-ram-tb.v (`tb_sdp`),
sim/13-dual-port-ram-wrap.v (`sdpwrap`) and sim/13-dual-port-ram-wrap.cst were run with Verilator 5.042, Yosys 0.70+16 and nextpnr-himbaechel 0.11.1-179.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | 0 warnings | 0 | Agrees |
| RDATA at the five rising edges | 00, 11, 00, 33, 22, PASS | same | Agrees |
| bus values in Fig. 2 | the table above | same as the VCD | Agrees |
| synthesis (0.70+16, with and without `-json`) | the table above | same | Agrees |
| nextpnr BSRAM and maximum frequency | the table above | same | Agrees |

For 32,768 words × 8 only the nextpnr row was checked (the synthesis cell counts are not in the table).
"Real block RAM also has a setting that passes the written word straight to the read port" is not checked in this exercise (read Gowin's documents).

## Results on hardware

On 2026-12-16 the automatic hardware test ([`tests/fpga-hw/`](../../../tests/fpga-hw/README.md) (in Japanese), `npm run fpga:hw -- 10-13`) was run on a Tang Nano 20K.
The write port runs at 27 MHz. The read port was tried both on the same 27 MHz and on a clock made from another crystal (the MS5351 on the board, 15-9).

| RAM | Clock of the read port | Hardware |
| --- | --- | --- |
| 16 words (RAM16SDP4) | same as the write port | same as the 00, 11, 00, 33, 22 of "Values to check" |
| 256 words (DPX9B) | same as the write port | same. Reading the same address while writing it gave the **word before the write from block RAM too** |
| 256 words (DPX9B) | 10.125 MHz, 25 MHz (MS5351) | every read that did not meet a write was correct |

**On separate clocks, when a write and a read met at the same address, a word with mixed bits was read.** In 130 test runs, 3,343 reads met a write, and it happened in 2 of them.
In the one whose contents were looked at, the read fell at the moment `01101000` was being changed to `10010000`, and `00010000` came out. It is neither word.

- It is rare, so a few correct tries prove nothing. Prevent the meeting in the circuit
- On the same clock, a meeting always gives the word before the write (the table above)

## Sources

Original work. The cell names (RAM16SDP4, DPX9B, DPB) are the names that yosys `synth_gowin` printed, checked by running it (the table above).

See also: [Dual-ported RAM (Wikipedia)](https://en.wikipedia.org/wiki/Dual-ported_RAM), [Yosys documentation](https://yosyshq.readthedocs.io/projects/yosys/en/latest/)
