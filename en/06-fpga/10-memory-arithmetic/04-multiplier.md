---
book: fpga
chapter: 10
id: 10-4
title: Multiplication — the operator, and repeated shift and add
tier: 100
source: 自作
board: —
device: SIM
ja: 80ddfd2b935eb2930b0a28dddf70de2b8f4cb040
---

# 10-4 Multiplication — the operator, and repeated shift and add

There are two ways to multiply in Verilog. One is just to write the operator `*`. The other is to write, yourself, a circuit that
**repeats shift and add**, the same as long multiplication on paper.

Both give the same answer. What differs is the amount of circuitry used and the time until the answer comes out.
In this exercise both are built for 8 bits × 8 bits, they are checked to give the same answer for every combination,
and we look at which cells the synthesis tool makes of `*`.

This exercise runs only in Verilator on a PC. Nothing is built, so it has no wiring diagram and no Analog Discovery 3.
That the same two circuits give the same answers in an FPGA too was checked on a Tang Nano 20K ("Results on hardware" below).

## Overview

- **The operator `*`**: the single line `assign p = a * b;`. When an input changes, the output changes at once (combinational logic).
  If `p` is made 16 bits wide to receive the result, 8 bits × 8 bits does not overflow
- **Shift and add**: as in long multiplication, look at the digits of the multiplier `b` from the lowest.
  If that digit is 1, add the multiplicand `a`; at each step, shift `a` one bit left.
  For 8 bits it ends after 8 steps. Each shift and add takes one clock

| Step | Digit looked at (lowest bit of b) | mcand (a shifted left) | Add? | p (after adding) |
| --- | --- | --- | --- | --- |
| 1 | 1 | 13 | add | 13 |
| 2 | 1 | 26 | add | 39 |
| 3 | 0 | 52 | do not add | 39 |
| 4 | 1 | 104 | add | 143 |
| 5–8 | 0 | 208 and up | do not add | 143 |

For a = 13, b = 11 (binary 00001011). b is shifted one bit right at each step and its lowest digit is looked at.
13 × 11 = 143.

- **What is traded**: the operator `*` is one clock's worth of combinational logic, so **the circuit is large** and the delay is long (8-1, 9-3).
  Shift and add **takes 8 clocks**, but the circuit is only one adder and some registers
  (wait on `busy` until the answer comes out. If speed is not needed, this is enough)

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/plantuml/04-multiplier.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 For 8 steps, if the lowest bit of mplier is 1 add mcand to p; shift mcand left and mplier right

rectangle "a (8 bits)" as A #E8F0FE
rectangle "b (8 bits)" as B #E8F0FE
rectangle "mcand (16 bits)\n1 bit left each step" as MC #FFF8E1
rectangle "mplier (8 bits)\n1 bit right each step" as MP #FFF8E1
rectangle "p += mcand\n(when mplier[0] is 1)" as ADD #E6F4EA
rectangle "p (16 bits)" as P #F3E5F5

A --> MC : loaded at start
B --> MP : loaded at start
MC --> ADD
MP --> ADD : lowest digit
ADD --> P
@enduml
```

</details>

## Verilog

The version written with the operator.

```verilog
// mul8_op.v  written with the operator *. 8 bits x 8 bits = 16 bits (unsigned)
module mul8_op (
    input  wire [7:0]  a,
    input  wire [7:0]  b,
    output wire [15:0] p
);
    assign p = a * b;
endmodule
```

The version written with shift and add. Set `start` to 1 for one clock, and it loads a and b and calculates in 8 clocks.

```verilog
// mul8_seq.v  repeat shift and add 8 times. 8 bits x 8 bits = 16 bits (unsigned)
module mul8_seq (
    input  wire        clk,
    input  wire        rst,
    input  wire        start,    // set to 1 for one clock only. a and b are loaded then
    input  wire [7:0]  a,
    input  wire [7:0]  b,
    output reg  [15:0] p,        // product. Valid only while done is 1
    output reg         busy,     // calculating
    output reg         done      // calculation finished (1 for one clock only)
);
    reg [15:0] mcand;            // multiplicand. Shifted 1 bit left each step
    reg [7:0]  mplier;           // multiplier. Shifted 1 bit right each step
    reg [3:0]  n;                // steps remaining

    always @(posedge clk) begin
        done <= 1'b0;
        if (rst) begin
            p      <= 16'd0;
            busy   <= 1'b0;
            mcand  <= 16'd0;
            mplier <= 8'd0;
            n      <= 4'd0;
        end else if (start && !busy) begin
            p      <= 16'd0;
            mcand  <= {8'd0, a};
            mplier <= b;
            n      <= 4'd8;
            busy   <= 1'b1;
        end else if (busy) begin
            if (mplier[0])
                p <= p + mcand;           // if the lowest bit of the multiplier is 1, add
            mcand  <= mcand << 1;
            mplier <= mplier >> 1;
            n      <= n - 4'd1;
            if (n == 4'd1) begin          // 8th step
                busy <= 1'b0;
                done <= 1'b1;
            end
        end
    end
endmodule
```

- `mcand` is 16 bits, because shifting a left 7 times reaches bit 15
- `done` is 1 for one clock only. Read `p` on that clock. `p` remains until the next `start`, but do not rely on it outside `done`
- A `start` that arrives while calculating (`busy` is 1) is ignored
- Signed multiplication is not covered in this exercise. Signed values need the `signed` declaration of 1-11 and care in how they are written

## Testbench

The testbench calculates 13 × 11 once and keeps the waveform. Run with `+full`, it checks all 65 536 combinations of 0–255 × 0–255
against the expected value written with the operator `*` (for both circuits).

```verilog
// tb_mul.v  take the waveform of 13 x 11. With +full, compare all of 0-255 x 0-255 with *
module tb_mul;
    reg         clk = 0;
    reg         rst = 1;
    reg         start = 0;
    reg  [7:0]  a = 0;
    reg  [7:0]  b = 0;
    wire [15:0] p_seq;
    wire        busy, done;
    wire [15:0] p_op;
    integer     i, j;
    integer     ng = 0;
    integer     clocks;
    reg  [15:0] want;

    mul8_seq us (.clk(clk), .rst(rst), .start(start), .a(a), .b(b),
                 .p(p_seq), .busy(busy), .done(done));
    mul8_op  uo (.a(a), .b(b), .p(p_op));

    always #5 clk = ~clk;        // rising edges at 5, 15, 25, ... us

    // calculate a x b once. Assert start for one clock and wait for done
    task run(input [7:0] ta, input [7:0] tb);
        begin
            a = ta; b = tb; start = 1;
            @(posedge clk); #1;
            start = 0;
            clocks = 0;
            while (!done) begin
                @(posedge clk); #1;
                clocks = clocks + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("mul.vcd");
        $dumpvars(0, tb_mul);
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        run(8'd13, 8'd11);       // the one run kept in the waveform
        $display("13 x 11: seq=%0d op=%0d (%0d clocks from the rising edge after start to done)",
                 p_seq, p_op, clocks);
        if (p_seq !== 16'd143 || p_op !== 16'd143) ng = ng + 1;
        #20;
        if ($test$plusargs("full")) begin
            for (i = 0; i < 256; i = i + 1)
                for (j = 0; j < 256; j = j + 1) begin
                    run(i[7:0], j[7:0]);
                    want = i[7:0] * j[7:0];
                    if (p_seq !== want || p_op !== want) ng = ng + 1;
                end
            if (ng == 0) $display("PASS: all 65536 combinations match *");
            else         $display("FAIL: %0d errors", ng);
        end else begin
            if (ng == 0) $display("PASS: 13 x 11");
            else         $display("FAIL");
        end
        $finish;
    end
endmodule
```

## Run it

```bash
# bash on WSL2
verilator --lint-only -Wall mul8_op.v
verilator --lint-only -Wall mul8_seq.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_mul mul8_op.v mul8_seq.v tb_mul.v
./obj_dir/Vtb_mul          # 13 x 11 only. Leaves the waveform (mul.vcd)
./obj_dir/Vtb_mul +full    # all 65 536 combinations (mul.vcd gets large, so take the waveform from the run above)
```

Both lints passed with 0 warnings (Verilator 5.042). The run printed the following.

```text
13 x 11: seq=143 op=143 (8 clocks from the rising edge after start to done)
PASS: 13 x 11
```

With `+full` it printed `PASS: all 65536 combinations match *`. The shift-and-add circuit gave the same answer as `*` for every combination.

## Simulated waveforms

The VCD was read and drawn in the same form as a logic analyzer screen. These are simulation values, not a waveform measured on hardware.
The upper 4 bits (7–4) of A and B are always 0, so only the lower 4 bits are shown; the upper 8 bits (15–8) of P are always 0, so only the lower 8 bits are shown.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/10-memory-arithmetic/logic/04-multiplier.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 DONE after 8 clocks. P is 13 x 11, 143 (0x8F)
device: generic
time: 13us/div
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0 105us=1 110us=0 115us=1 120us=0 125us=1 130us=0
  START: edges 0s=0 16us=1 26us=0
  BUSY: edges 0s=0 25us=1 105us=0
  DONE: edges 0s=0 105us=1 115us=0
  A3: edges 0s=0 16us=1
  A2: edges 0s=0 16us=1
  A1: edges 0s=0
  A0: edges 0s=0 16us=1
  B3: edges 0s=0 16us=1
  B2: edges 0s=0
  B1: edges 0s=0 16us=1
  B0: edges 0s=0 16us=1
  P7: edges 0s=0 65us=1
  P6: edges 0s=0
  P5: edges 0s=0 45us=1 65us=0
  P4: edges 0s=0
  P3: edges 0s=0 35us=1 45us=0 65us=1
  P2: edges 0s=0 35us=1
  P1: edges 0s=0 45us=1
  P0: edges 0s=0 35us=1
buses:
  A: A3..A0 hex
  B: B3..B0 hex
  P: P7..P0 hex
cursors: [50us, 110us]
```

</details>

## Values to check (values obtained by running the simulation)

| Time | What happened | BUSY | P |
| --- | --- | --- | --- |
| 16 µs | START = 1, A = 0xD (13), B = 0xB (11) set | 0 | 0x00 |
| 25 µs | a and b loaded on the rising edge | 1 | 0x00 |
| 35 µs | step 1. The lowest bit of b is 1, so 13 is added | 1 | 0x0D (13) |
| 45 µs | step 2. 26 is added | 1 | 0x27 (39) |
| 55 µs | step 3. The digit of b is 0, so nothing is added | 1 | 0x27 (39) |
| 65 µs | step 4. 104 is added | 1 | 0x8F (143) |
| 75–105 µs | steps 5–8. Nothing is added | 1 | 0x8F (143) |
| 105 µs | ends at step 8. DONE = 1, BUSY = 0 | 0 | 0x8F (143) |

- At cursor X1 = 50 µs in Fig. 2, BUSY = 1, P = 0x27 (39): the additions up to step 2 are done.
  At X2 = 110 µs, DONE = 1, BUSY = 0, P = 0x8F (143), which agrees with 13 × 11 = 143
- From START going to 1 until DONE there are 9 rising edges: 1 for loading and 8 for calculating.
  The `b` of 13 × 11 uses only the lower 4 bits, but the 8-bit circuit counts 8 steps before it ends (the count is the same even when a digit is 0)
- `p_op` of the operator `*` becomes 143 at the same moment `a` and `b` are set (it does not wait for a clock)

## Putting it on the FPGA

The results of passing the two circuits through the synthesis tool (yosys) are set side by side. The commands are as follows.

```bash
# bash on WSL2
yosys -p "read_verilog mul8_op.v; synth_gowin -top mul8_op -json m.json; stat"
yosys -p "read_verilog mul8_seq.v; synth_gowin -top mul8_seq -json m.json; stat"
```

| Circuit | yosys 0.70+16 (OSS CAD Suite) |
| --- | --- |
| `mul8_op` (`*`) | **1 MULT9X9** (0 LUT, ALU, DFF) |
| `mul8_seq` (shift and add) | 46 DFF, 20 ALU, 24 LUT in total |

- `*` became 1 multiplier cell (MULT9X9). It uses no LUTs and no ALUs.
  Whether a multiplier cell is used depends on whether the FPGA has one and whether the tool supports it. Without the cell, `*` becomes a circuit of many LUTs and adders
- Shift and add has 46 DFFs (p 16 + mcand 16 + mplier 8 + n 4 + busy + done) and 20 ALUs
- nextpnr's `Device utilisation` showed 40 multiplier cells on the Tang Nano 9K (an estimate, not compared with the maker's documents).
  The maximum frequency of `mul8_seq` was about 203 MHz by nextpnr's estimate (read as in 9-3; it moves with `--seed`)
- The numbers are synthesis results and nextpnr place-and-route estimates. The maximum frequency was not measured on hardware

## Verification by simulation

`mul8_op.v`, `mul8_seq.v` and `tb_mul.v` were taken from the text and run again with Verilator 5.042 and Yosys 0.70+16.
They are kept as sim/04-multiplier-op.v, sim/04-multiplier-seq.v and sim/04-multiplier-tb.v.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`, both circuits) | 0 warnings | 0 | Agrees |
| 13 × 11 | seq = 143, op = 143, 8 clocks, PASS | same | Agrees |
| `+full` | PASS: all 65536 combinations match * | same | Agrees |
| BUSY / P from 25 µs to 105 µs | 1 / 0x00, 0x0D, 0x27, 0x27, 0x8F … DONE = 1 and BUSY = 0 at 105 µs | same | Agrees |
| synthesis `mul8_op` (Yosys 0.70+16) | 1 MULT9X9 (0 LUT, ALU, DFF) | same | Agrees |
| synthesis `mul8_seq` (Yosys 0.70+16) | 46 DFF, 20 ALU, 24 LUT in total | 46 DFF (2 DFFR + 44 DFFRE), 20 ALU, 24 LUT (1 LUT1 + 3 LUT2 + 5 LUT3 + 15 LUT4) | Agrees |
| place-and-route `mul8_op` (nextpnr-himbaechel 0.11.1-179, provisional pin numbers) | (not in the text) | 1 MULT9X9 (out of 40), 0 LUT, ALU, DFF, `No Fmax available` (combinational logic only) | Supplement |
| place-and-route `mul8_seq` (`--freq 27`) | (not in the text) | `Max frequency` 202.63 MHz (PASS at 27.00 MHz), 48 LUT4, 24 ALU, 46 DFF | Supplement |

nextpnr's `Max frequency` is the value of one run; `--seed` was not varied. The pins were assigned provisionally.

## Results on hardware

On 2026-12-16 the automatic hardware test ([`tests/fpga-hw/`](../../../tests/fpga-hw/README.md) (in Japanese), `npm run fpga:hw -- 10-4`) was run on a Tang Nano 20K. The clock is 27 MHz.

| Where to look | Expected | Hardware |
| --- | --- | --- |
| the products of all 65,536 pairs added up in order (`mul8_op`, `mul8_seq`) | the number calculated on the PC | both the same |
| pairs, compared one by one, for which `mul8_op` and `mul8_seq` differ (2026-12-17) | 0 | 0 |
| P of 13 × 11 (clock by clock) | 0, 13, 39, 39, 143 … 143 | same |
| waveforms of BUSY, DONE and P (1,024 clocks) | same as the simulation | same on every clock |
| START set to 1 again during the calculation | ignored | ignored |
| Broken on purpose: `mcand` made 14 bits wide | products of large numbers are wrong | the test failed (16,384 pairs differ) |

- The `*` of `mul8_op` became a multiplier cell (MULT9X9) on the 20K too
- **The circuit with `mcand` cut to 14 bits gives the right answer for 13 × 11.** Only the pairs with both a and b at 128 or more are wrong, and multiplying every pair found it
- The maximum frequency (estimated at about 203 MHz) was not tried on hardware

## Sources

Original work. Shift-and-add multiplication (the same form as long multiplication) is the standard design found in digital circuit textbooks.
`MULT9X9` is the cell name that yosys `synth_gowin` printed, checked by running it (the table above).

See also: [Binary multiplier (Wikipedia)](https://en.wikipedia.org/wiki/Binary_multiplier), [Yosys documentation](https://yosyshq.readthedocs.io/projects/yosys/en/latest/)
