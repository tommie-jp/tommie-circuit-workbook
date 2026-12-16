---
book: fpga
chapter: 6
id: 6-8
title: Separating the state machine from the datapath — multiplication by repeated addition
tier: 100
source: 自作
board: —
device: SIM
ja: 46fc43df81c088b7c4b8c14113c1fb1271b85941
---

# 6-8 Separating the state machine from the datapath — multiplication by repeated addition

This exercise has no wiring diagram and no Analog Discovery 3 figure. It runs only in Verilator on a PC, and there is nothing to build.

The state machines of 6-1 to 6-7 kept "which step we are in" (the state) and "the numbers that are counted and held" (`timer`, or `tens` and `ones`) together in one module.
When the procedure gets longer and there are more boxes holding numbers, everything gets tangled in one `always` and becomes hard to read.

This exercise splits the circuit in two.

| Part | What it has | What it does not have |
| --- | --- | --- |
| Controller (state machine) | The procedure. Which step it is in | Numbers. Adders and comparators |
| Datapath | Boxes that hold numbers (registers), and adder and subtractor circuits | The procedure. When to do what |

Only two kinds of wire connect them, and they run in opposite directions.

- **Control signals** (controller → datapath): commands such as "load now" and "add now". In this exercise, `ld` and `add`
- **Status signals** (datapath → controller): reports such as "the remaining count is 0". In this exercise, `zero`

The subject is multiplication using only addition. `5 × 3` is `5 + 5 + 5`, and 3 is "the number of additions".

## Procedure

`a × b` is made by setting the product to 0 and adding `a` to it `b` times.

1. Load `a` and `b`, and set the product to 0 (LOAD)
2. Check whether the remaining count is 0 (TEST). If it is 0, finish (DONE)
3. If not, add `a` to the product and take 1 off the remaining count (ADD). Go back to 2

The "numbers" in the procedure are four: `a`, `b`, the product and the remaining count. The procedure itself does no arithmetic.
Arithmetic is the job of the datapath; the controller only says "add".

## State diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/plantuml/08-datapath-multiplier-1.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
title Fig. 1 State transitions of the controller. The outputs (ld, add, done) depend only on the state (Moore machine)

[*] --> IDLE : reset
IDLE : wait
LOAD : ld = 1 (load a and b)
TEST : check the remaining count
ADD : add = 1 (add a to the product)
DONE : done = 1 (for one clock)
IDLE --> LOAD : start = 1
LOAD --> TEST
TEST --> DONE : zero = 1
TEST --> ADD : zero = 0
ADD --> TEST
DONE --> IDLE
@enduml
```

</details>

- There are five states. The only inputs used in the transition conditions are `start` and `zero`. The values of `a` and `b` do not enter the controller
- TEST and ADD are separate states, so, as in the Moore machine of 6-4, the outputs depend only on the state. In exchange, one addition takes 2 clocks

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/plantuml/08-datapath-multiplier-2.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
title Fig. 2 Only two kinds of wire connect the controller and the datapath: control signals (down) and status signals (up)

rectangle "Outside (caller)" as EXT
rectangle "Controller mul_ctl\nprocedure only" as CTL
rectangle "Datapath mul_dp\nnumber boxes and adder" as DP
EXT --> CTL : start
CTL --> EXT : done
EXT --> DP : a, b
DP --> EXT : p (product)
CTL --> DP : control signals ld, add
DP --> CTL : status signal zero
@enduml
```

</details>

## Verilog

### mul_dp.v — the datapath

```verilog
// Datapath of the multiplier. It has only the boxes that hold numbers (registers) and add/subtract.
// It has no procedure. When to do what is decided from outside by the control signals ld and add
module mul_dp #(
    parameter W = 8                  // width of the multiplicand and the multiplier
) (
    input              clk,
    input              rst,
    input              ld,           // control signal: load a and b, set the product to 0
    input              add,          // control signal: add a to the product, take 1 off the remaining count
    input  [W-1:0]     a,
    input  [W-1:0]     b,
    output [2*W-1:0]   p,            // product
    output             zero          // status signal: the remaining count is 0
);
    reg [W-1:0]   a_r;               // the number to add (the loaded a)
    reg [W-1:0]   cnt;               // remaining count (goes down by 1 from the loaded b)
    reg [2*W-1:0] acc;               // box that accumulates the product

    always @(posedge clk)
        if (rst) begin
            a_r <= {W{1'b0}};
            cnt <= {W{1'b0}};
            acc <= {2*W{1'b0}};
        end else if (ld) begin
            a_r <= a;
            cnt <= b;
            acc <= {2*W{1'b0}};
        end else if (add) begin
            acc <= acc + {{W{1'b0}}, a_r};
            cnt <= cnt - 1'b1;
        end

    assign p    = acc;
    assign zero = (cnt == {W{1'b0}});
endmodule
```

- There are three boxes: the number to add `a_r`, the remaining count `cnt` and the product `acc`. `ld` replaces all of them; `add` updates `acc` and `cnt`
- When both `ld` and `add` are 0, the boxes do not change. The datapath stays quiet while no command comes
- Only the datapath has `W`. The width of the product is `2 * W`
- `zero` tells whether `cnt` is 0. This is the status signal back to the controller, in the same form as "01 became 00" being the condition for moving from RUN to RING in 6-7

### mul_ctl.v — the controller

```verilog
// Controller of the multiplier (a Moore state machine). It holds no numbers.
// It looks only at start and zero, and puts out only ld, add and done
module mul_ctl (
    input      clk,
    input      rst,
    input      start,                // set to 1 for one clock to start
    input      zero,                 // status signal: the remaining count in the datapath is 0
    output     ld,                   // control signal
    output     add,                  // control signal
    output     done                  // the product is ready (1 for one clock)
);
    localparam [2:0] S_IDLE = 3'd0,  // wait
                     S_LOAD = 3'd1,  // load a and b
                     S_TEST = 3'd2,  // check the remaining count
                     S_ADD  = 3'd3,  // add once
                     S_DONE = 3'd4;  // finished

    reg [2:0] st;
    reg [2:0] next;

    always @(posedge clk)
        if (rst) st <= S_IDLE;
        else     st <= next;

    always @(*) begin
        next = st;
        case (st)
            S_IDLE:  if (start) next = S_LOAD;
            S_LOAD:             next = S_TEST;
            S_TEST:  if (zero)  next = S_DONE;
                     else       next = S_ADD;
            S_ADD:              next = S_TEST;
            S_DONE:             next = S_IDLE;
            default:            next = S_IDLE;
        endcase
    end

    assign ld   = (st == S_LOAD);
    assign add  = (st == S_ADD);
    assign done = (st == S_DONE);
endmodule
```

- It keeps the three parts of 6-1 (the state register, the next-state `case`, the outputs). Neither `a`, `b` nor `W` appears in it
- Whatever the number of bits and whatever the number of additions, the controller can be used with the same text

### mul_top.v — a top level that only connects

```verilog
// Top level that only connects the controller and the datapath
module mul_top #(
    parameter W = 8
) (
    input              clk,
    input              rst,
    input              start,
    input  [W-1:0]     a,
    input  [W-1:0]     b,
    output [2*W-1:0]   p,
    output             done
);
    wire ld;
    wire add;
    wire zero;

    mul_ctl u_ctl (.clk(clk), .rst(rst), .start(start), .zero(zero),
                   .ld(ld), .add(add), .done(done));
    mul_dp #(.W(W)) u_dp (.clk(clk), .rst(rst), .ld(ld), .add(add),
                          .a(a), .b(b), .p(p), .zero(zero));
endmodule
```

The top level only connects the two with wires of the same names. It has neither procedure nor arithmetic.

The Verilator lint passes without warnings (`verilator --lint-only -Wall --top-module mul_top mul_top.v mul_ctl.v mul_dp.v`, checked; it also passes with `-GW=4`).

## Written without the split

The same behavior is also written with the state and the numbers in one `always`.

```verilog
// The same multiplier with procedure and numbers not separated, in one always (for comparison)
module mul_flat #(
    parameter W = 8
) (
    input              clk,
    input              rst,
    input              start,
    input  [W-1:0]     a,
    input  [W-1:0]     b,
    output [2*W-1:0]   p,
    output             done
);
    localparam [2:0] S_IDLE = 3'd0, S_LOAD = 3'd1, S_TEST = 3'd2, S_ADD = 3'd3, S_DONE = 3'd4;

    reg [2:0]     st;
    reg [W-1:0]   a_r;
    reg [W-1:0]   cnt;
    reg [2*W-1:0] acc;

    always @(posedge clk)
        if (rst) begin
            st  <= S_IDLE;
            a_r <= {W{1'b0}};
            cnt <= {W{1'b0}};
            acc <= {2*W{1'b0}};
        end else begin
            case (st)
                S_IDLE: if (start) st <= S_LOAD;
                S_LOAD: begin
                    a_r <= a;
                    cnt <= b;
                    acc <= {2*W{1'b0}};
                    st  <= S_TEST;
                end
                S_TEST: if (cnt == {W{1'b0}}) st <= S_DONE;
                        else                  st <= S_ADD;
                S_ADD: begin
                    acc <= acc + {{W{1'b0}}, a_r};
                    cnt <= cnt - 1'b1;
                    st  <= S_TEST;
                end
                S_DONE: st <= S_IDLE;
                default: st <= S_IDLE;
            endcase
        end

    assign p    = acc;
    assign done = (st == S_DONE);
endmodule
```

It behaves the same, but each line of the `case` mixes "advance the state" with "update the numbers".
If you want to change the procedure, for example "if `a` is 0, finish without adding", you have to look for how the state advances while reading around the update expressions for the numbers.
In the split version, a change to the procedure touches only `mul_ctl.v`, and a change to the numbers touches only `mul_dp.v`.
Comparing the synthesized size of the two versions with yosys is in 6-20 (splitting does not necessarily make the circuit smaller).

## Test — all 65536 pairs

The split version (`mul_top`) and the unsplit version (`mul_flat`) run with the same inputs. For all 65536 pairs of 8-bit `a` and `b`, the test checks three things.

- Whether the product equals `a * b`
- Whether `p` and `done` of the split and unsplit versions never differ on any clock
- Whether it takes `2 * b + 2` clocks from accepting `start` to seeing `done`

The 4-bit version (`W = 4`) also runs all 256 pairs, without changing a single character of the controller.

```verilog
`timescale 1ns / 1ps
// Run all 65536 pairs of 8 bits x 8 bits on the split version (mul_top) and the unsplit version (mul_flat),
// and check that the product equals a * b and that both take the same number of clocks until done.
// Also run all 256 pairs of the 4-bit version (W = 4) with the same controller
module tb_mul;
    reg        clk;
    reg        rst;
    reg        start;
    reg  [7:0] a;
    reg  [7:0] b;
    wire [15:0] p_s;
    wire        done_s;
    wire [15:0] p_f;
    wire        done_f;
    wire [7:0]  p4;
    wire        done4;

    mul_top  #(.W(8)) split  (.clk(clk), .rst(rst), .start(start), .a(a), .b(b), .p(p_s), .done(done_s));
    mul_flat #(.W(8)) flat   (.clk(clk), .rst(rst), .start(start), .a(a), .b(b), .p(p_f), .done(done_f));
    mul_top  #(.W(4)) narrow (.clk(clk), .rst(rst), .start(start), .a(a[3:0]), .b(b[3:0]), .p(p4), .done(done4));

    initial begin clk = 1'b0; forever #5 clk = ~clk; end

    integer n_bad    = 0;     // times the product was wrong
    integer n_diff   = 0;     // times the split and unsplit versions differed
    integer n_late   = 0;     // times the clock count was not 2b + 2
    integer n_runs   = 0;
    integer n_clocks = 0;
    integer max_clk  = 0;
    integer i, j, n;
    reg     ok4;
    wire [7:0]  want4 = a[3:0] * b[3:0];   // correct product for the 4-bit version
    reg  [15:0] want;

    // Run a x b once and return the number of clocks from accepting start to seeing done
    task run(input [7:0] ta, input [7:0] tb, output integer clocks);
        begin
            a = ta; b = tb;
            start = 1'b1;
            @(posedge clk);            // accept start (counted as rising edge number 0)
            #1 start = 1'b0;
            n = 0;
            while (!done_s) begin
                @(posedge clk);
                #1 n = n + 1;
            end
            clocks = n;
            want = ta * tb;
            if (p_s !== want) n_bad = n_bad + 1;
            if (p_s !== p_f || done_s !== done_f) n_diff = n_diff + 1;
            if (n != 2 * tb + 2) n_late = n_late + 1;
            n_runs = n_runs + 1;
            n_clocks = n_clocks + n;
            if (n > max_clk) max_clk = n;
            @(posedge clk);            // from DONE to IDLE
            #1;
        end
    endtask

    integer c;
    initial begin
        rst = 1'b1; start = 1'b0; a = 8'd0; b = 8'd0;
        repeat (3) @(posedge clk);
        #1 rst = 1'b0;

        // examples to show
        $display("   a    b      p  clocks");
        run(8'd5,   8'd3,   c); $display("%4d %4d %6d %6d", 5, 3, p_s, c);
        run(8'd12,  8'd0,   c); $display("%4d %4d %6d %6d", 12, 0, p_s, c);
        run(8'd0,   8'd9,   c); $display("%4d %4d %6d %6d", 0, 9, p_s, c);
        run(8'd7,   8'd1,   c); $display("%4d %4d %6d %6d", 7, 1, p_s, c);
        run(8'd1,   8'd7,   c); $display("%4d %4d %6d %6d", 1, 7, p_s, c);
        run(8'd255, 8'd255, c); $display("%4d %4d %6d %6d", 255, 255, p_s, c);

        n_bad = 0; n_diff = 0; n_late = 0; n_runs = 0; n_clocks = 0; max_clk = 0;
        for (i = 0; i < 256; i = i + 1)
            for (j = 0; j < 256; j = j + 1)
                run(i[7:0], j[7:0], c);
        $display("8 bit: %0d runs, bad %0d, split/flat differ %0d, not 2b+2 %0d, max %0d clocks, avg %0d.%0d",
                 n_runs, n_bad, n_diff, n_late, max_clk, n_clocks / n_runs, (n_clocks * 10 / n_runs) % 10);

        // 4-bit version: the same controller (mul_ctl). Uses only the low 4 bits of a and b
        ok4 = 1'b1;
        for (i = 0; i < 16; i = i + 1)
            for (j = 0; j < 16; j = j + 1) begin
                a = i[7:0]; b = j[7:0];
                start = 1'b1; @(posedge clk); #1 start = 1'b0;
                while (!done4) begin @(posedge clk); #1; end
                if (p4 !== want4) ok4 = 1'b0;
                @(posedge clk); #1;
            end
        $display("4 bit: 256 runs, %s", ok4 ? "all match" : "MISMATCH");
        if (n_bad == 0 && n_diff == 0 && n_late == 0 && ok4) $display("PASS");
        else                                                $display("FAIL");
        $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --binary --timing --top-module tb_mul tb_mul.v mul_top.v mul_ctl.v mul_dp.v mul_flat.v
./obj_dir/Vtb_mul
```

```text
   a    b      p  clocks
   5    3     15      8
  12    0      0      2
   0    9      0     20
   7    1      7      4
   1    7      7     16
 255  255  65025    512
8 bit: 65536 runs, bad 0, split/flat differ 0, not 2b+2 0, max 512 clocks, avg 257.0
4 bit: 256 runs, all match
PASS
```

(Run with Verilator 5.042. `clocks` is the number of rising edges from the one that accepted `start` to the one at which `done` is seen as 1.)

- The product was right for all 65536 pairs, and the split and unsplit versions did not differ on a single clock
- The clock count is `2 * b + 2`. It does not depend on the size of `a`; **it is set by the multiplier `b` alone**. `7 × 1` takes 4 clocks, `1 × 7` takes 16 clocks
- Even when `b` is 0 it takes 2 clocks (LOAD and TEST). With zero additions, the entry and exit of the procedure are still passed
- The slowest is `b = 255` at 512 clocks. The average over all pairs is 257 clocks
- The 4-bit version also gave the right result for all 256 pairs with the same `mul_ctl`

## Waveforms

`5 × 3` was run and the values were written out every clock. With `W = 8`, `b = 3`, `a = 5` and a product of 15, only the low 2 bits of the remaining count and the low 4 bits of the product move.
On a provisional scale of 1 clock = 1 ms, `k ms` is the start of the period of clock `k`.

```text
 0 start=0 st=0 ld=0 add=0 zero=1 done=0 cnt=0 acc=0
 1 start=1 st=0 ld=0 add=0 zero=1 done=0 cnt=0 acc=0
 2 start=0 st=1 ld=1 add=0 zero=1 done=0 cnt=0 acc=0
 3 start=0 st=2 ld=0 add=0 zero=0 done=0 cnt=3 acc=0
 4 start=0 st=3 ld=0 add=1 zero=0 done=0 cnt=3 acc=0
 5 start=0 st=2 ld=0 add=0 zero=0 done=0 cnt=2 acc=5
 6 start=0 st=3 ld=0 add=1 zero=0 done=0 cnt=2 acc=5
 7 start=0 st=2 ld=0 add=0 zero=0 done=0 cnt=1 acc=10
 8 start=0 st=3 ld=0 add=1 zero=0 done=0 cnt=1 acc=10
 9 start=0 st=2 ld=0 add=0 zero=1 done=0 cnt=0 acc=15
10 start=0 st=4 ld=0 add=0 zero=1 done=1 cnt=0 acc=15
11 start=0 st=0 ld=0 add=0 zero=1 done=0 cnt=0 acc=15
12 start=0 st=0 ld=0 add=0 zero=1 done=0 cnt=0 acc=15
13 start=0 st=0 ld=0 add=0 zero=1 done=0 cnt=0 acc=15
```

(`st` is 0 IDLE, 1 LOAD, 2 TEST, 3 ADD, 4 DONE.)

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/logic/08-datapath-multiplier.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 5 x 3 - ld loads, 3 adds make 15, zero ends it
device: generic
window: 14ms
signals:
  CLK: clock 1kHz
  START: edges 0s=0 1ms=1 2ms=0
  S2: edges 0s=0 10ms=1 11ms=0
  S1: edges 0s=0 3ms=1 10ms=0
  S0: edges 0s=0 2ms=1 3ms=0 4ms=1 5ms=0 6ms=1 7ms=0 8ms=1 9ms=0
  LD: edges 0s=0 2ms=1 3ms=0
  ADD: edges 0s=0 4ms=1 5ms=0 6ms=1 7ms=0 8ms=1 9ms=0
  ZERO: edges 0s=1 3ms=0 9ms=1
  DONE: edges 0s=0 10ms=1 11ms=0
  C1: edges 0s=0 3ms=1 7ms=0
  C0: edges 0s=0 3ms=1 5ms=0 7ms=1 9ms=0
  A3: edges 0s=0 7ms=1
  A2: edges 0s=0 5ms=1 7ms=0 9ms=1
  A1: edges 0s=0 7ms=1
  A0: edges 0s=0 5ms=1 7ms=0 9ms=1
buses:
  State: S2 S1 S0 dec
  CNT: C1 C0 dec
  ACC: A3 A2 A1 A0 dec
cursors: [2ms, 10ms]
trigger: START rising at 1ms
```

</details>

- X1 (2 ms) is the LOAD period and X2 (10 ms) is the DONE period. ΔX (delta X) = 8 ms = 8 clocks, which is `2 * b + 2` (b = 3)
- `CNT` becomes 3 in the period (3 ms) after the one in which `LD` is high (2 ms). Each time `ADD` is high, in the next period `CNT` goes down by 1 and `ACC` goes up by 5 (0 → 5 → 10 → 15)
- `ZERO` goes high in the period in which `CNT` becomes 0 (9 ms). In the next period (10 ms) the controller moves from TEST to DONE, and `DONE` is high for one clock
- `ACC` stays at 15 after DONE and does not change until the next `LD`. Even if `done` is missed while it is 1, `p` is still there

## What the split makes possible

- **Change the width**: as the test with `W = 4` shows, `mul_ctl.v` stays unchanged. Only `.W(...)` in `mul_top` was changed
- **Let the caller be clever**: the number of additions is set by the multiplier `b`, so putting the smaller number in `b` is faster (`7 × 1` takes 4 clocks, `1 × 7` takes 16 clocks). Nothing inside the circuit has to change
- **Swap the datapath**: repeated addition takes twice `b` clocks. With shift-and-add, an 8-bit product takes only 8 additions.
  Then `mul_ctl` only changes "repeat TEST → ADD" into "count 8 times", and the names `ld`, `add` and `done` can stay. This design is written in 10-4
- **Change the procedure**: merging TEST and ADD so that one addition takes one clock, or adding `abort` to stop partway, are changes to `mul_ctl.v` alone; you do not need to look at `mul_dp.v`

## Values to check

Values obtained by actually running Verilator (5.042) and yosys (0.70+16) on a PC. This exercise has no hardware.

| Measure | Value |
| --- | --- |
| lint (`-Wall`) | 0 warnings for `mul_top`, `mul_flat` and `W = 4` |
| All 65536 pairs of 8 bits | 0 wrong products, 0 differences between the split and unsplit versions |
| All 256 pairs of the 4-bit version | all match (same controller) |
| From `start` to `done` | `2 * b + 2` clocks (matches for all 65536 pairs) |
| Slowest pair | `255 × 255` at 512 clocks. Average 257 clocks |
| `5 × 3` | 8 clocks, product 15 |

## Verification by simulation

The Verilog and testbench of the text were extracted and run again with Verilator 5.042 and Icarus Verilog 12.0.
The sources are `sim/08-datapath-multiplier.v` (`mul_top`), `-dp.v`, `-ctl.v`, `-flat.v` and `-tb.v`.
The text has no test for the waveform table, so it was read with `sim/08-datapath-multiplier-wave-tb.v`, written as described (`a` = 5, `b` = 3, `start` for one clock)
(Icarus Verilog). The synthesis (yosys) check is in 6-20.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`mul_top`, `mul_flat`, `-GW=4`) | 0 warnings | 0 warnings | Agrees |
| All 65536 pairs | 0 wrong products, 0 split/unsplit differences, 0 not equal to `2b + 2` | 0, 0, 0 | Agrees |
| Slowest pair, average | 512 clocks, 257 clocks | max 512, avg 257.0 | Agrees |
| Example table (6 lines) | as in the text | all 6 lines the same | Agrees |
| All 256 pairs of the 4-bit version | all match | `all match` | Agrees |
| Waveform table (14 clocks) | as in the text | all 14 lines the same | Agrees |

## Sources

Original work. Splitting a design into a controller and a datapath is a common practice of digital circuit design, and the form connected by control signals and status signals is called
FSMD (finite state machine with datapath).
Multiplication by repeated addition is the simplest sequential multiplication.

See also: [Finite-state machine with datapath (Wikipedia)](https://en.wikipedia.org/wiki/Finite-state_machine_with_datapath), [Multiplier (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/乗算器)
