---
book: fpga
chapter: 2
id: 2-13
title: LFSR — pseudo-random numbers
tier: 200
source: 自作
board: —
device: WEB
ja: 01b7ab61ca8000a57b43dc9adf929c519b5e073e
---

# 2-13 LFSR — pseudo-random numbers

Feed the XOR of the outputs of some stages back into the first stage of the shift register of 2-6. This is an **LFSR** (linear-feedback shift register).
Its contents change every clock and go round in a fixed length. The sequence looks scattered, so it can stand in for random numbers.
The same seed (starting value) always gives the same sequence, so they are called **pseudo-random numbers**.

With well-chosen stages fed to the XOR (taps), a W-bit LFSR passes through all 2^W − 1 values other than 0 before it returns (a maximal-length sequence).
With 4 bits it goes round in 15 clocks, with 8 bits in 255. The taps are looked up in a table of polynomials (XAPP052 in Sources). This exercise uses the following two.

| Bits | Polynomial | Stages fed to the XOR (`TAPS`) | One cycle |
| --- | --- | --- | --- |
| 4 | x^4 + x^3 + 1 | Q3 and Q2 (`4'b1100`) | 15 |
| 8 | x^8 + x^6 + x^5 + x^4 + 1 | Q7, Q5, Q4, Q3 (`8'b1011_1000`) | 255 |

The circuit is only FFs and XORs, with no adder. It is used to make test inputs (3-9), to scatter the moves of enemies in a game, to scramble bit streams in communication, and so on.
But the sequence can be worked out backward from a few clocks of output, so do not use it for cryptography or secret values.

All zeros is special. The XOR result is also 0, so it stays at 0 and does not move. Make the seed nonzero and always load it with the reset.

This exercise runs on WEB (soft-fpga in the browser); here the Verilog and its behavior were checked with Verilator.
Nothing is built in this exercise, so there is no wiring diagram and no Analog Discovery 3.

## Logic diagram

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/circuit/13-lfsr.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 4-bit LFSR (x4 + x3 + 1). Q3 XOR Q2 goes back to D0
parts:
  CLK: port 2,9
  U1:
    type: ic3
    at: 6,6
    label: D-FF
    pins: [D, CLK, Q]
  U2:
    type: ic3
    at: 14,6
    label: D-FF
    pins: [D, CLK, Q]
  U3:
    type: ic3
    at: 22,6
    label: D-FF
    pins: [D, CLK, Q]
  U4:
    type: ic3
    at: 30,6
    label: D-FF
    pins: [D, CLK, Q]
  X1: xor 20,2 r180
  Q0: port 10,4
  Q1: port 18,4
  Q2: port 28,4
  Q3: port 37,6
wires:
  - 2,9 -- 6,9 -- U1.CLK
  - 6,9 -- 14,9 -- U2.CLK
  - 14,9 -- 22,9 -- U3.CLK
  - 22,9 -- 30,9 -- U4.CLK
  - U1.Q -- 10,6
  - 10,6 -- U2.D
  - U2.Q -- 18,6
  - 18,6 -- U3.D
  - U3.Q -- 26,6
  - 26,6 -- U4.D
  - 10,6 -- 10,4
  - 18,6 -- 18,4
  - 26,6 -- 26,4
  - 26,4 -- 28,4
  - U4.Q -- 34,6
  - 34,6 -- 37,6
  - 34,6 -- 34,1 -- 24,1
  - 24,1 |- X1.b
  - 26,4 |- X1.a
  - X1.out -- 3,2 -- 3,6
  - 3,6 -- U1.D
style:
  pitch: 1.2
```

</details>

Fig. 1 is drawn without the reset. In the Verilog, the seed (`SEED`) is loaded when `rst` is 1.

## Verilog

```verilog
// lfsr.v — Fibonacci form. XOR the bits that are 1 in TAPS and feed the result back into the lowest bit
module lfsr #(
    parameter         W    = 8,
    parameter [W-1:0] TAPS = 8'b1011_1000,   // x^8 + x^6 + x^5 + x^4 + 1
    parameter [W-1:0] SEED = 1               // start with a nonzero value
) (
    input          clk,
    input          rst,
    output [W-1:0] q,
    output         bit_out                   // random bits, one at a time (the top bit)
);
    reg  [W-1:0] r;
    wire         fb = ^(r & TAPS);          // XOR of the chosen bits

    assign q       = r;
    assign bit_out = r[W-1];

    always @(posedge clk)
        if (rst) r <= SEED;
        else     r <= {r[W-2:0], fb};
endmodule
```

- `r & TAPS` keeps only the tap stages, and the leading `^` (reduction XOR) XORs all the remaining bits. Changing TAPS changes the polynomial; the shape of the circuit stays the same
- `{r[W-2:0], fb}` is the same as the shift of 2-6. The only difference is that what goes in is `fb` instead of the outside `din`
- For random numbers use `q` (a W-bit value) or `bit_out` (1 bit per clock). Two consecutive values of `q` are only shifted by 1 bit, so values used every clock do not look independent. For values closer to independent, read once every W clocks

To run it in the browser, replace `counter.v` of `examples/01-counter` of soft-fpga with the following, by the procedure of 4-3. The module name and ports are the same as the original counter, and it is self-contained in one file (`sim/13-lfsr-counter.v`).

```verilog
module counter (
    input        clk,
    input        rst,
    output [7:0] count
);
    reg  [7:0] r;
    wire       fb = ^(r & 8'b1011_1000);    // x^8 + x^6 + x^5 + x^4 + 1

    assign count = r;

    always @(posedge clk)
        if (rst) r <= 8'd1;
        else     r <= {r[6:0], fb};
endmodule
```

The display in the browser is not checked in this exercise (it was checked only as far as Verilator). The 8 bits should move in a sequence with no visible rule, unlike the counter of 2-4.

## Run it

The testbench (`sim/13-lfsr-tb.v`) runs four LFSRs at the same time: 4 bits (the waveforms in the figure), the 8-bit maximal-length sequence, 8 bits with taps that do not give the maximal length (x^8 + x^4 + 1, `8'b1000_1000`), and 8 bits with a seed of 0.
The 8-bit ones run for 300 clocks, counting the number of clocks until they return to the first value (the period), the number of distinct values in one cycle, and the number of ones and zeros on `bit_out`.

```verilog
// key parts of tb_lfsr.v
    lfsr #(.W(4), .TAPS(4'b1100),      .SEED(4'd1)) u4  (.clk(clk), .rst(rst), .q(q4),  .bit_out(b4));
    lfsr #(.W(8), .TAPS(8'b1011_1000), .SEED(8'd1)) u8  (.clk(clk), .rst(rst), .q(q8),  .bit_out(b8));
    lfsr #(.W(8), .TAPS(8'b1000_1000), .SEED(8'd1)) u8n (.clk(clk), .rst(rst), .q(q8n), .bit_out(b8n));
    lfsr #(.W(8), .TAPS(8'b1011_1000), .SEED(8'd0)) u8z (.clk(clk), .rst(rst), .q(q8z), .bit_out(b8z));
    ...
        for (n = 1; n <= 300; n = n + 1) begin
            if (n <= 255) begin
                seen[q8] = 1'b1;               // mark the value that appeared
                if (b8) ones = ones + 1;
            end
            @(negedge clk);
            if (p8  == 0 && q8  == first8)  p8  = n;   // back at the first value
            if (p8n == 0 && q8n == first8n) p8n = n;
        end
```

```bash
# bash on WSL2
verilator --lint-only -Wall lfsr.v
verilator --lint-only -Wall -GW=4 "-GTAPS=4'b1100" -GSEED=1 lfsr.v
verilator --lint-only -Wall counter.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_lfsr lfsr.v tb_lfsr.v
./obj_dir/Vtb_lfsr
```

Lint gave 0 warnings in all three cases. The output is as follows.

```text
q4: 1 2 4 9 3 6 13 10 5 11 7 15 14 12 8 1 2
q8z after 16 clocks = 0
period x^8+x^6+x^5+x^4+1 = 255
distinct values in one period = 255 (zero seen = 0)
ones in bit_out over one period = 128, zeros = 127
period x^8+x^4+1 = 12
```

The same testbench was also run in Icarus Verilog 12.0 (`iverilog -g2012`, 3-6), and all 6 lines of output were the same.

## Simulated waveforms

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/logic/13-lfsr.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 4-bit LFSR. Back from 1 to 1 in 15 clocks
device: generic
time: 16us/div
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0 105us=1 110us=0 115us=1 120us=0 125us=1 130us=0 135us=1 140us=0 145us=1 150us=0 155us=1 160us=0
  Q0: edges 0s=0 5us=1 15us=0 35us=1 55us=0 65us=1 75us=0 85us=1 125us=0 155us=1
  Q1: edges 0s=0 15us=1 25us=0 45us=1 65us=0 75us=1 85us=0 95us=1 135us=0
  Q2: edges 0s=0 25us=1 35us=0 55us=1 75us=0 85us=1 95us=0 105us=1 145us=0
  Q3: edges 0s=0 35us=1 45us=0 65us=1 85us=0 95us=1 105us=0 115us=1 155us=0
buses:
  Q: Q3..Q0 dec
cursors: [10us, 160us]
```

</details>

Q0 becomes 1 at 5 µs because the seed 1 is loaded at the first rising edge during the reset.

## Values to check (values obtained by running the simulation)

The 4-bit sequence (Q in Fig. 2, at each rising edge).

```text
1 → 2 → 4 → 9 → 3 → 6 → 13 → 10 → 5 → 11 → 7 → 15 → 14 → 12 → 8 → 1
```

| Item | Value |
| --- | --- |
| Period of the 4-bit LFSR | 15 clocks (150 µs from the 1 at 5 µs to the 1 at 155 µs). Each of 1–15, excluding 0, appears once |
| Period of the 8-bit LFSR (x^8 + x^6 + x^5 + x^4 + 1) | 255 clocks |
| Values in one cycle | 255 distinct values. 0 does not appear |
| Ones and zeros on `bit_out` (one cycle) | 128 ones, 127 zeros |
| Period of the 8-bit LFSR (x^8 + x^4 + 1) | 12 clocks (with seed 1) |
| Seed of 0 | still 0 after 16 clocks (does not move) |

- At cursors X1 = 10 µs and X2 = 160 µs, Q is 1 at both. It went round once in ΔX (delta X) = 150 µs = 15 clocks
- The counts of ones and zeros differ by only one because the all-zeros value is the only one missing from a cycle. Within a cycle the ones and zeros are about half and half, with no bias
- With the taps changed to x^8 + x^4 + 1, the period is only 12. Not every choice of taps gives the maximal length; only the ones chosen from the table give 255
- With the same number of FFs as the counter of 2-4 (8), it puts out 255 values in an order with no visible rule. The only added circuit is 3 XORs (the XOR of 4 stages)

## Verification by simulation

The tools are Verilator 5.042 (`--timescale 1us/1ns --binary --timing --trace`, lint with `--lint-only -Wall`) and Icarus Verilog 12.0. The circuit is in `sim/13-lfsr.v` and the testbench in `sim/13-lfsr-tb.v`. The replacement `sim/13-lfsr-counter.v` was compared side by side with `lfsr` (8 bits, same taps, seed 1) for 300 clocks in `sim/13-lfsr-counter-tb.v`. The waveforms in the figure (the `edges` of the logic fence) were compared one signal at a time with the change times in the VCD written by the run.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (8 bits, 4 bits, `counter.v`) | 0 warnings | 0 warnings in all three | Agrees |
| 4-bit sequence | 1 2 4 9 ... 8 1 | the `q4:` line | Agrees |
| 8-bit period, distinct values, ones and zeros | 255, 255, 128 and 127 | Same (Verilator and Icarus Verilog) | Agrees |
| Period with non-maximal taps | 12 | `period x^8+x^4+1 = 12` | Agrees |
| Seed of 0 | stays 0 | `q8z after 16 clocks = 0` | Agrees |
| `counter.v` and `lfsr` | same sequence | `mismatches = 0` | Agrees |
| Waveforms of Fig. 2 | `edges` of Q0–Q3 | match the VCD | Agrees |
| Connections of Fig. 1 | XOR of Q3 and Q2 goes to D0 | matches the netlist | Agrees |

The display on soft-fpga in the browser was not checked (out of scope).

## Sources

Original work. The taps that give maximal-length sequences are from the table in the Xilinx (now AMD) application note
[XAPP052 Efficient Shift Registers, LFSR Counters, and Long Pseudo-Random Sequence Generators](https://docs.amd.com/v/u/en-US/xapp052)
(for the two in this exercise, the periods 15 and 255 were checked by simulation). The replacement follows `examples/01-counter` of soft-fpga
([https://github.com/tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga)).

See also: [Linear-feedback shift register (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/線形帰還シフトレジスタ)
