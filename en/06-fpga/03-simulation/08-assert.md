---
book: fpga
chapter: 3
id: 3-8
title: assert — writing down what must never happen
tier: 100
source: 自作
board: —
device: SIM
ja: 9335b38a6d38c0cc3eaf6be81b5cc4d7349e5ebc
---

# 3-8 assert — writing down what must never happen

In 3-3, a reference model made "the right answer" and it was compared with the circuit output. If every answer can be computed, that is enough.
But as circuits grow, computing every answer separately takes as much work as writing the circuit twice.

So there is another way: instead of the answers, write down **"this must never happen"**.
For a decimal counter, "`q` never exceeds 9"; while it is stopped, "`q` does not change".
The statement that turns such an "always true property" into an expression and speaks up on the spot when it is broken is **`assert`**.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).

## Overview

- `assert (expression) else $error("message");` runs `$error` when the expression is false. When it is true, nothing happens
- The form written inside procedural code (inside `always` or `initial`) is called an **immediate assertion**. It judges on the spot, with the values at the time it is written
- `assert property (@(posedge clk) ...)`, which watches in parallel in step with the clock, is called a **concurrent assertion**. This exercise does not use it; at the end of "Run it" it only checks whether it can be written
- `$error` prints a message and, in some simulators, stops. `$fatal(1, ...)` always stops. How they stop differs between simulators (seen in "Run it")
- Write the watchers **on the testbench side**. Do not write them in the circuit (DUT). Then, when the circuit is used for synthesis, no watchers get mixed in
- "Comparing with expected values" of 3-3 and assert work together. Where the answer is known, compare with a reference model;
  where the answer is not known but a rule must be kept, watch it with assert

## Circuit under test

A one-digit decimal counter, `dec_counter`. While `en` is 1 it counts from 0 to 9, and after 9 it goes back to 0. While `en` is 0 it stops.
It is the decimal counter of 2-9 made into a single digit with an enable.

```verilog
// dec_counter.v
module dec_counter (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       en,
    output reg  [3:0] q
);
    always @(posedge clk) begin
        if (!rst_n) q <= 4'd0;
        else if (en) begin
            if (q == 4'd9) q <= 4'd0;
            else           q <= q + 4'd1;
        end
    end
endmodule
```

## Logic diagram

Fig. 1 shows where the watchers are. The testbench drives `clk`, `rst_n` and `en` and watches `q` with two rules.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/plantuml/08-assert.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The testbench watches q. There are two rules: "never above 9" and "no change when en=0"

rectangle "testbench\ntb_assert" as TB #FFF8E1 {
  rectangle "drives clk, rst_n\nand en" as GEN
  rectangle "assert 1\nq <= 9" as A1 #E6F4EA
  rectangle "assert 2\nq does not change when en=0" as A2 #E6F4EA
}
rectangle "dec_counter\n(under test)" as DUT #E6F4EA

GEN --> DUT : clk, rst_n, en
DUT --> A1 : q
DUT --> A2 : q
@enduml
```

</details>

## Testbench

```verilog
// tb_assert.v
`timescale 1ns/1ps
module tb_assert;
    reg        clk;
    reg        rst_n;
    reg        en;
    wire [3:0] q;
    reg  [3:0] q_prev;       // q at the previous trough
    reg        en_prev;      // en at the previous trough
    reg        rst_prev;     // rst_n at the previous trough

    dec_counter dut (.clk(clk), .rst_n(rst_n), .en(en), .q(q));

    initial clk = 1'b0;
    always #5 clk = ~clk;

    // watch for what must never happen, in the trough of the clock (falling edge)
    always @(negedge clk) begin
        // 1. q never exceeds 9
        assert (q <= 4'd9)
            else $error("q went above 9: q=%0d", q);
        // 2. q does not change in the clock right after en was 0
        if (rst_prev && !en_prev)
            assert (q == q_prev)
                else $error("en=0 but q changed from %0d to %0d", q_prev, q);
        q_prev   <= q;
        en_prev  <= en;
        rst_prev <= rst_n;
    end

    initial begin
        rst_n = 1'b0;
        en    = 1'b1;
        repeat (2) @(posedge clk);
        #1 rst_n = 1'b1;
        repeat (12) @(posedge clk);
        #1 en = 1'b0;                  // stop for 5 clocks
        repeat (5) @(posedge clk);
        #1 en = 1'b1;
        repeat (12) @(posedge clk);
        #1;
        $display("end q=%0d", q);
        $finish;
    end
endmodule
```

- The watching is done at the falling edge (the trough), to see the settled value of `q` after its update at the rising edge (3-5)
- The second rule compares with "the value at the previous trough". For that, `q_prev`, `en_prev` and `rst_prev` remember the values at every trough.
  If `en_prev` is 0, `en` was 0 from that trough to the next rising edge, so `q` must not change
- During the reset (`rst_prev` is 0), the second rule is not checked, because the reset is allowed to change `q`
- The `else` in `assert (...) else $error(...)` has the same form as the `else` of `if`. It runs when the expression is false
- The test input keeps `en` at 1 for 12 clocks, 0 for 5 clocks and 1 for 12 clocks. It passes both the point where it counts all 10 and goes from 9 to 0, and the point where it stops

## Run it

```bash
# bash on WSL2
verilator --lint-only -Wall dec_counter.v
iverilog -g2012 -Wall -Wno-timescale -o a.vvp dec_counter.v tb_assert.v
vvp a.vvp
verilator --binary --timing --assert --timescale 1ns/1ps --top-module tb_assert dec_counter.v tb_assert.v
./obj_dir/Vtb_assert
```

The correct `dec_counter` passed lint with no warnings, and in both Icarus Verilog 12.0 and Verilator 5.042 it ran to the end without tripping a watcher.

```text
end q=4
```

Verilator's `--assert` is the flag that enables assertions. The immediate assertions of this exercise worked even without it
(checked with 5.042). Concurrent assertions were tried only with `--assert`.

### Setting off the watchers with wrongly counting circuits

Two kinds of mistakes are put in to see the watchers go off.

Mistake 1 is a "miscount": going back to 0 at 10 instead of at 9.

```text
-            if (q == 4'd9) q <= 4'd0;
+            if (q == 4'd10) q <= 4'd0;
```

The Icarus Verilog output is as follows.

```text
ERROR: tb_assert.v:21: q went above 9: q=10
       Time: 120000  Scope: tb_assert
ERROR: tb_assert.v:21: q went above 9: q=10
       Time: 280000  Scope: tb_assert
end q=2
```

The Verilator output is as follows.

```text
[120000] %Error: tb_assert.v:21: Assertion failed in tb_assert: q went above 9: q=10
%Error: tb_assert.v:21: Verilog $stop
Aborting...
```

Mistake 2 is "does not stop": it keeps counting without looking at `en`. `else if (en) begin` became `else begin`.

```text
-        else if (en) begin
+        else begin
```

Icarus Verilog went off 5 times, once for each of the 5 clocks with `en` at 0.

```text
ERROR: tb_assert.v:25: en=0 but q changed from 2 to 3
       Time: 150000  Scope: tb_assert
(then 4 more: q changed from 3 to 4, 4 to 5, 5 to 6 and 6 to 7)
end q=9
```

Verilator stopped at the first one (`[150000] ... en=0 but q changed from 2 to 3`).

- **Icarus Verilog does not stop on `$error` and runs to the end. The exit code was 0**.
  If you only look at the screen output, it can be mistaken for success. For CI, use `$fatal`, or count how many times the watchers went off and decide at the end
- **Verilator stops at the first `$error`. The exit code was 1**
- With `$error` replaced by `$fatal(1, ...)` and mistake 1 run, Icarus also stopped with exit code 1
  (Verilator also stopped, exit code 1). To make them stop the same way, use `$fatal`
- The time `120000` is in ps, meaning 120 ns. The 10 of mistake 1 appeared on `q` at the rising edge at 115 ns,
  and the watcher at the next trough (120 ns) found it
- Verilator lint on the circuit of mistake 2 gave a warning that "`en` is not used" (`UNUSEDSIGNAL`) (0-7).
  An assert goes off only when the circuit runs, but lint can find it before running. Use both

### Concurrent assertions

The concurrent assertion `assert property (@(posedge clk) disable iff (!rst_n) q <= 4'd9) else $error(...);` was added
to the same circuit with mistake 1 and run.

- Verilator 5.042 accepted it as written and stopped with `[125000] %Error: ... Assertion failed ... q=10`
- Icarus Verilog 12.0 said `sorry: concurrent_assertion_item not supported` and could not build it

If you use Icarus, stay with immediate assertions. For concurrent assertions, first check that the simulator you use supports them.

## Instrument settings

Nothing is built, so no instrument is used. The circuit of mistake 1 is run in Icarus, and the changes of `q` are drawn in Fig. 2 in the same form as a logic analyzer screen.
It is a figure made from the change times in the VCD, not a waveform measured on hardware.
Cursor X1 (110 ns) is at 9, and X2 (120 ns) is **the trough where the watcher went off**, with `q` at 10.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/logic/08-assert.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 10 follows 9 (mistake 1). Assert at 120 ns
device: generic
time: 15ns/div
signals:
  clk: edges 0ns=0 5ns=1 10ns=0 15ns=1 20ns=0 25ns=1 30ns=0 35ns=1 40ns=0 45ns=1 50ns=0 55ns=1 60ns=0 65ns=1 70ns=0 75ns=1 80ns=0 85ns=1 90ns=0 95ns=1 100ns=0 105ns=1 110ns=0 115ns=1 120ns=0 125ns=1 130ns=0 135ns=1 140ns=0 145ns=1 150ns=0
  q0: edges 0ns=0 25ns=1 35ns=0 45ns=1 55ns=0 65ns=1 75ns=0 85ns=1 95ns=0 105ns=1 115ns=0 135ns=1
  q1: edges 0ns=0 35ns=1 55ns=0 75ns=1 95ns=0 115ns=1 125ns=0
  q2: edges 0ns=0 55ns=1 95ns=0
  q3: edges 0ns=0 95ns=1 125ns=0
buses:
  q: q3 q2 q1 q0 dec
cursors: [110ns, 120ns]
```

</details>

## Values to check

| Where to look | q | Result of the watcher |
| --- | --- | --- |
| trough at 110 ns (X1) | 9 | passes (`q <= 9`) |
| trough at 120 ns (X2) | 10 | **goes off** (`q went above 9: q=10`) |
| trough at 130 ns | 0 | passes (back to 0 at the rising edge at 125 ns) |

| Circuit | Icarus Verilog 12.0 | Verilator 5.042 |
| --- | --- | --- |
| correct | does not go off, exit code 0 | does not go off, exit code 0 |
| mistake 1 (wraps at 10) | goes off twice (120 ns and 280 ns), does not stop, exit code 0 | stops at the first, exit code 1 |
| mistake 2 (ignores en) | goes off 5 times (150–190 ns), does not stop, exit code 0 | stops at the first, exit code 1 |

- Mistake 1 goes off once more at 280 ns because it counts to 10 again after `en` is set back to 1
- A watcher "can be written without knowing the answers", so it is effective combined with tests that feed random inputs (3-9)

## Verification by simulation

`dec_counter` and `tb_assert.v` from the text, and the circuits with the two mistakes, were run again in both Icarus Verilog 12.0 and Verilator 5.042
(`sim/08-assert.v`, `sim/08-assert-tb.v`, `sim/08-assert-bad1.v`, `sim/08-assert-bad2.v`).

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| Correct circuit | no lint warnings, does not go off, `end q=4`, exit code 0 | same (both tools) | Agrees |
| Mistake 1 (Icarus) | goes off at 120 ns and 280 ns, `end q=2`, exit code 0 | same | Agrees |
| Mistake 1 (Verilator) | stops at 120000, exit code 1 | same | Agrees |
| Mistake 2 (Icarus) | 5 times at 150–190 ns, `end q=9`, exit code 0 | same (from 2→3 to 6→7) | Agrees |
| Mistake 2 (Verilator) | stops at the one at 150000, exit code 1 | same | Agrees |
| Lint of mistake 2 | `UNUSEDSIGNAL` for `en` | same (`DECLFILENAME` also appears, because the file name differs from the module name) | Agrees |
| Mistake 1 with `$fatal(1, ...)` | both stop, exit code 1 | same | Agrees |
| Verilator without `--assert` | immediate assertions work | same (stops at 120000) | Agrees |
| Concurrent assertion (mistake 1) | Verilator q=10 at 125000, Icarus cannot build | same (`sorry: concurrent_assertion_item not supported`). Checked with the immediate assertions removed | Agrees |
| edges of Fig. 2 | q becomes 10 at 115 ns and 0 at 125 ns | agrees with the reading of the VCD | Agrees |

## Sources

Original work. `assert`, `$error` and `$fatal` follow Clause 16 (assertions) and Clause 20 (system tasks) of IEEE 1800-2017.
Verilator's `--assert`, and the fact that Icarus Verilog does not support concurrent assertions, come from the respective manuals and from local runs.

See also: [Verilator manual](https://www.verilator.org/guide/latest/), [SystemVerilog (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/SystemVerilog)
