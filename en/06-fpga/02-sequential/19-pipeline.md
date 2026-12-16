---
book: fpga
chapter: 2
id: 2-19
title: Pipelining — cutting long combinational logic with registers
tier: 200
source: 自作
board: —
device: SIM
ja: ad85fbbfe32df6741b5543d536084367fba712af
---

# 2-19 Pipelining — cutting long combinational logic with registers

The clock period of a synchronous circuit is set by **the slowest of the combinational paths from one register to the next**.
Within one clock, the signal has to pass through that path and reach the next register in time (9-1, 9-3).
Chaining several adders makes the path long, and the clock cannot be made fast.

**Pipelining** puts registers in the middle of a long path to cut it into short ones. It is like running a washer and a dryer side by side and washing the second load while the first one dries:
the time until one set of answers comes out (the **latency**, in clocks) increases, but one set can go in and one set can come out every clock (the **throughput** stays the same).
The paths after the cut are short, so the clock can be raised.

In this exercise the sum of four 8-bit numbers, `y = a + b + c + d`, is written without a pipeline (`sum4_comb`) and with one (`sum4_pipe`), and the following are checked:

- the answers are the same and come out one clock later (simulation)
- the number of levels in the longest path and the number of added flip-flops (Yosys synthesis)

The maximum clock frequency itself does not come out without place-and-route, so it is covered in 9-10.

Nothing is built in this exercise, so there is no wiring diagram and no Analog Discovery 3.

## Logic diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/plantuml/19-pipeline.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 sum4_comb has no register between its two adder levels. sum4_pipe adds the registers s0 and s1 after the first level

package "sum4_comb (2 register stages)" {
  rectangle "a b c d" as I1
  rectangle "ra rb rc rd\n(stage 1)" as R1 #FFF8E1
  rectangle "ra + rb\nrc + rd" as A1 #E6F4EA
  rectangle "+" as B1 #E6F4EA
  rectangle "y\n(stage 2)" as Y1 #FFF8E1
  I1 --> R1
  R1 --> A1
  A1 --> B1 : long path
  B1 --> Y1
}

package "sum4_pipe (3 register stages)" {
  rectangle "a b c d" as I2
  rectangle "ra rb rc rd\n(stage 1)" as R2 #FFF8E1
  rectangle "ra + rb\nrc + rd" as A2 #E6F4EA
  rectangle "s0 s1\n(stage 2)" as S2 #FFF8E1
  rectangle "s0 + s1" as B2 #E6F4EA
  rectangle "y\n(stage 3)" as Y2 #FFF8E1
  I2 --> R2
  R2 --> A2
  A2 --> S2 : short path
  S2 --> B2
  B2 --> Y2 : short path
}
@enduml
```

</details>

## Verilog

```verilog
// no pipeline: two adder levels connect the input registers to the output register
module sum4_comb (
    input            clk,
    input            in_valid,
    input      [7:0] a, b, c, d,
    output reg       out_valid,
    output reg [9:0] y
);
    reg [7:0] ra, rb, rc, rd;
    reg       v1;

    always @(posedge clk) begin
        ra <= a; rb <= b; rc <= c; rd <= d;          // stage 1: take the inputs
        v1 <= in_valid;
        y  <= ({2'b00, ra} + {2'b00, rb})
            + ({2'b00, rc} + {2'b00, rd});           // stage 2: two adder levels
        out_valid <= v1;
    end
endmodule

// pipeline: put registers after the first adder level and cut the path in two
module sum4_pipe (
    input            clk,
    input            in_valid,
    input      [7:0] a, b, c, d,
    output reg       out_valid,
    output reg [9:0] y
);
    reg [7:0] ra, rb, rc, rd;
    reg [8:0] s0, s1;
    reg       v1, v2;

    always @(posedge clk) begin
        ra <= a; rb <= b; rc <= c; rd <= d;          // stage 1: take the inputs
        v1 <= in_valid;
        s0 <= {1'b0, ra} + {1'b0, rb};               // stage 2: one adder level
        s1 <= {1'b0, rc} + {1'b0, rd};
        v2 <= v1;
        y  <= {1'b0, s0} + {1'b0, s1};               // stage 3: one adder level
        out_valid <= v2;
    end
endmodule
```

- The only differences are the two registers `s0` `s1` and the 1 bit `v2`. Because of `<=`, `s0` is `ra + rb` of the previous clock and `y` is `s0 + s1` of the previous clock (2-2). The three stages compute different sets every clock
- **Send `in_valid` through the same number of register stages**. Which clock the answer comes out on changes with the number of stages, so the mark "this `y` is valid" has to be delayed along with it. If you add a pipeline stage and forget to delay the mark, you read an answer that is one clock off
- The sum is at most 255 × 4 = 1020, so `y` has 10 bits and `s0` `s1` have 9 bits (at most 510). `{2'b00, ra}` is the concatenation of 1-3; it matches the widths before adding to prevent overflow

## Run it

The testbench (`sim/19-pipeline-tb.v`) gives the same inputs to both circuits. First it puts in 3 sets in a row (1+2+3+4, 10+20+30+40, 255×4), leaves a gap, and then
puts in 1000 sets, one per clock. Whenever `out_valid` is 1, it compares the `y` that comes out, in order, with the expected value (the sum computed in the testbench) and counts mismatches.

```verilog
// key part of tb_pipeline.v: compare with the expected values in the order they come out. Read at the falling edge, when the outputs have settled
    always @(negedge clk) begin
        if (vc) begin
            if (n_c == 0) t_c0 = $time;
            if (yc !== expect_y[n_c]) bad_c = bad_c + 1;
            if (n_c < 3) $display("t=%0d us comb  y=%0d", $time, yc);
            n_c = n_c + 1;
        end
        // the same for vp and yp (sum4_pipe)
    end
```

```bash
# bash on WSL2
verilator --lint-only -Wall --top-module sum4_comb pipeline.v      # likewise for sum4_pipe
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_pipeline pipeline.v tb_pipeline.v
./obj_dir/Vtb_pipeline
```

The two modules are in one file, so `/* verilator lint_off DECLFILENAME */` is written at the top. Lint gave 0 warnings for both. The output is as follows.

```text
t=30 us comb  y=10
t=40 us comb  y=100
t=40 us pipe  y=10
t=50 us comb  y=1020
t=50 us pipe  y=100
t=60 us pipe  y=1020
first input taken at 15 us, first comb y at 30 us, first pipe y at 40 us
vectors in=1003 comb out=1003 mismatches=0, pipe out=1003 mismatches=0
```

The same testbench was also run in Icarus Verilog 12.0 (`iverilog -g2012`, 3-6), and all 8 lines of output were the same.

Synthesis was done with Yosys 0.70+16 in two ways. The number of levels was counted with `ltp -noff` (the number of LUTs in the longest path cut at flip-flops) after generic synthesis with 4-input LUTs (`synth -lut 4`).
The numbers of flip-flops and other cells were counted with `stat` after `synth_gowin` (for the GW1NR-9 of the Tang Nano 9K).

```bash
# bash on WSL2
yosys -p "read_verilog pipeline.v; hierarchy -top sum4_comb; synth -top sum4_comb -lut 4; ltp -noff; stat"
yosys -p "read_verilog pipeline.v; hierarchy -top sum4_comb; synth_gowin -top sum4_comb; stat"
```

## Simulated waveforms

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/logic/19-pipeline.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 OUT_C from 25 us, OUT_P from 35 us
device: generic
time: 8us/div
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0
  IN_VALID: edges 0s=0 11us=1 36us=0 76us=1
  OUT_C: edges 0s=0 25us=1 55us=0
  OUT_P: edges 0s=0 35us=1 65us=0
cursors: [30us, 40us]
```

</details>

OUT_C and OUT_P are the `out_valid` of the two circuits; OUT_P comes one clock later than OUT_C. IN_VALID is 1 from 76 µs because that is the start of the 1000 input sets.

## Values to check (values obtained by running the simulation)

The times at which the answers of the first 3 sets came out (the rising edges at which `y` changed in the VCD). The inputs were given at 11 µs and entered stage 1 at the rising edge at 15 µs.

| Input | Sum | `y` of `sum4_comb` | `s0` `s1` of `sum4_pipe` | `y` of `sum4_pipe` |
| --- | --- | --- | --- | --- |
| 1, 2, 3, 4 | 10 | 25 µs | 25 µs (3 and 7) | 35 µs |
| 10, 20, 30, 40 | 100 | 35 µs | 35 µs (30 and 70) | 45 µs |
| 255, 255, 255, 255 | 1020 | 45 µs | 45 µs (510 and 510) | 55 µs |

| Item | `sum4_comb` | `sum4_pipe` |
| --- | --- | --- |
| Latency (from the input entering stage 1 to `y`) | 1 clock (15 → 25 µs). 2 stages from the input | 2 clocks (15 → 35 µs). 3 stages from the input |
| Throughput | one set per clock | one set per clock |
| Answers for 1003 sets | 1003 sets, 0 mismatches | 1003 sets, 0 mismatches |
| Longest path (`ltp -noff` after `synth -lut 4`) | 7 LUT levels | 5 LUT levels |
| Flip-flops (`synth_gowin`) | 44 `DFF` | 63 `DFF` (+19 = 18 for `s0` `s1` and 1 for `v2`) |
| Other cells (`synth_gowin`) | 10 `ALU`, 84 `LUT4`, 2 `LUT3`, 4 `LUT2`, 68 `MUX2_LUT5` to `MUX2_LUT7` | 28 `ALU` |

- Cursor X1 = 30 µs shows OUT_C = 1, OUT_P = 0, and X2 = 40 µs shows both at 1. The answer for the same input came out one clock (10 µs) later on the pipelined side
- Even with 1000 sets at one per clock, both circuits gave the same number of answers without dropping a single set. The output rate (throughput) does not change; only the delay (latency) grows by one clock
- The longest path shrank from 7 LUT levels to 5. It is not halved because Yosys optimized the two adder levels together as one multi-input addition (the `ALUMACC` part of the synthesis log shows the three additions merged into one `$macc`), so the path before the cut is not exactly "two adders" long
- With `synth_gowin`, the sum of `sum4_comb` did not map onto `ALU` (the dedicated carry logic) and became many LUTs and MUXes. In `sum4_pipe` the three adders became 28 `ALU` cells as they are (9 + 9 + 10 bits). Which one can run at a higher clock is not decided until place-and-route gives the delays. The place-and-route tools (nextpnr, Gowin EDA) are not in this environment, so the maximum frequency is measured and written in 9-10
- The cost of the pipeline is 19 flip-flops and one clock of delay. A circuit that uses an answer right away in the next calculation (an accumulator that adds to the previous answer, for example) can no longer complete each round in one clock when the delay grows

## Verification by simulation

The tools are Verilator 5.042 (`--timescale 1us/1ns --binary --timing --trace`, lint with `--lint-only -Wall` for each module), Icarus Verilog 12.0 and Yosys 0.70+16. The circuit is in `sim/19-pipeline.v` and the testbench in `sim/19-pipeline-tb.v`. The waveforms in the figure (the `edges` of the logic fence) were compared one signal at a time with the change times in the VCD written by the run.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (2 modules) | 0 warnings | 0 warnings for both | Agrees |
| Answers | all 1003 sets as expected | `mismatches=0` twice (Verilator and Icarus Verilog) | Agrees |
| Latency | first `y` at 25 µs for comb and 35 µs for pipe | changes of `yc` `yp` in the VCD; 30 µs and 40 µs in the testbench (the time read at the next falling edge) | Agrees |
| Waveforms of Fig. 2 | `edges` of IN_VALID, OUT_C, OUT_P | match the VCD | Agrees |
| Longest path | 7 and 5 LUT levels | `Longest topological path ... (length=7)` and `(length=5)` | Agrees |
| Flip-flops and cells | as in the table | `stat` after `synth_gowin` | Agrees |

The LUT level counts are a rough guide counted with generic 4-input LUTs, not delays (ns) on the Tang Nano 9K. It has not been run on a real FPGA.

## Sources

Original work. The way of counting path levels follows the Yosys commands `ltp` and `stat`
([command list](https://yosyshq.readthedocs.io/projects/yosys/en/latest/cmd_ref.html)).

See also: [Pipeline (computing) (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/パイプライン処理)
