---
book: fpga
chapter: 2
id: 2-3
title: Reset — synchronous and asynchronous
tier: 50
source: 自作
device: SIM
ja: f7839b340e9990ac3de139d2f1a5ec8d0d474993
---

# 2-3 Reset — synchronous and asynchronous

A flip-flop has no defined value right after power-up. A **reset** sets the first value:
while `rst` is 1, Q is held at 0. There are two kinds of reset.

- **Synchronous reset**: looks at `rst` at the rising edge of the clock and sets Q to 0 then
- **Asynchronous reset**: sets Q to 0 the instant `rst` becomes 1, regardless of the clock

In this book `rst` resets on 1 (active high). Nothing is built, so there is no wiring diagram and no Analog Discovery 3.

## Logic diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/plantuml/03-reset.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 Synchronous reset puts an AND before D; asynchronous reset goes straight to the reset input of the FF

package "Synchronous reset (ff_sync_rst)" {
  rectangle "d" as d1 #FFF8E1
  rectangle "rst" as r1 #FFF8E1
  rectangle "clk" as c1 #FFF8E1
  rectangle "AND\nd and rst is 0" as and1 #E6F4EA
  rectangle "D-FF" as ff1
  rectangle "q" as q1 #FFF8E1
  d1 --> and1
  r1 --> and1 : inverted
  and1 --> ff1 : D
  c1 --> ff1 : CLK
  ff1 --> q1 : Q
}

package "Asynchronous reset (ff_async_rst)" {
  rectangle "d" as d2 #FFF8E1
  rectangle "rst" as r2 #FFF8E1
  rectangle "clk" as c2 #FFF8E1
  rectangle "D-FF\n(with R input)" as ff2
  rectangle "q" as q2 #FFF8E1
  d2 --> ff2 : D
  c2 --> ff2 : CLK
  r2 -down-> ff2 : R (sets Q to 0 regardless of the clock)
  ff2 --> q2 : Q
}
@enduml
```

</details>

## Verilog

Synchronous reset.

```verilog
module ff_sync_rst (
    input  clk,
    input  rst,
    input  d,
    output reg q
);
    always @(posedge clk)
        if (rst) q <= 1'b0;
        else     q <= d;
endmodule
```

Asynchronous reset.

```verilog
module ff_async_rst (
    input  clk,
    input  rst,
    input  d,
    output reg q
);
    always @(posedge clk or posedge rst)
        if (rst) q <= 1'b0;
        else     q <= d;
endmodule
```

The only difference is the sensitivity list of the always block. The asynchronous one adds `or posedge rst`, so the always block also runs on the rising edge of `rst`.

## Run it

```verilog
module tb_rst;
    reg clk;
    reg rst;
    reg d;
    wire q_sync, q_async;

    ff_sync_rst  u_s (.clk(clk), .rst(rst), .d(d), .q(q_sync));
    ff_async_rst u_a (.clk(clk), .rst(rst), .d(d), .q(q_async));

    initial clk = 0;
    always #5 clk = ~clk;    // rising edges at 5, 15, 25, ... us

    initial begin
        $dumpfile("rst.vcd");
        $dumpvars(0, tb_rst);
        d = 1;
        rst = 1;
        #8  rst = 0;         //  8 us: release the reset
        #14 rst = 1;         // 22 us: reset after the rising edge (15), before (25)
        #6  rst = 0;         // 28 us: release
        #10 rst = 1;         // 38 us: short reset with no rising edge (between 35 and 45)
        #4  rst = 0;         // 42 us
        #40 $finish;
    end
endmodule
```

```bash
# bash on WSL2
verilator --lint-only -Wall ff_sync_rst.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_rst ff_sync_rst.v ff_async_rst.v tb_rst.v
./obj_dir/Vtb_rst
```

Lint gave 0 warnings for each of the two modules (run `verilator --lint-only -Wall ff_async_rst.v` the same way).
D stays at 1, and only `rst` moves, three times.

- `rst` goes up at 22 µs (microseconds) (between the rising edges at 15 µs and 25 µs)
- it is released at 28 µs
- it goes up at 38 µs and is released at 42 µs (a short reset between 35 µs and 45 µs that does not reach a rising edge)

## Simulated waveforms

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/logic/03-reset.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 RST up at 22 us, async 0 at once, sync at next clock
device: generic
time: 10us/div
signals:
  CLK:     edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0
  RST:     edges 0s=1 8us=0 22us=1 28us=0 38us=1 42us=0
  D:       edges 0s=1
  Q_SYNC:  edges 0s=0 15us=1 25us=0 35us=1
  Q_ASYNC: edges 0s=0 15us=1 22us=0 35us=1 38us=0 45us=1
cursors: [23us, 26us]
```

</details>

## Values to check (values obtained by running the simulation)

| Time | Synchronous Q | Asynchronous Q |
| --- | --- | --- |
| 22 µs (`rst` goes up) | stays 1 | becomes 0 **at 22 µs** |
| 25 µs (next rising edge) | becomes 0 **at 25 µs** | stays 0 |
| 35 µs (rising edge after `rst` is released) | back to 1 | back to 1 |
| 38–42 µs (short `rst`) | **does not change** (no rising edge inside it) | becomes 0 at 38 µs, stays 0 until the rising edge at 45 µs |

- At cursor X1 = 23 µs, `rst` = 1, synchronous Q = 1, asynchronous Q = 0. At X2 = 26 µs, `rst` = 1, synchronous Q = 0, asynchronous Q = 0
- With a synchronous reset, the reset does not work while the clock is stopped. It also misses a short `rst`. In return, the reset always lines up with the clock
- An asynchronous reset works even without a clock. In return, even a thin noise pulse on `rst` sets Q to 0.
  Also, if `rst` is released close to a rising edge, the result becomes unstable (metastability). The cure is covered in 9-11
- If `rst` is 1 at the start, the first value of Q is set to 0 with either style

## On an FPGA

"Even a thin noise pulse sets Q to 0" also happened on the Tang Nano 20K (2026-12-17).
One bit read from a block RAM was connected to `rst`, and Q was compared with the simulation clock by clock.

- The Q of the asynchronous reset dropped to 0 on a clock where the simulation says 1
- After `rst` was passed through one flip-flop first, both the synchronous and the asynchronous Q agreed on all 1024 clocks

A RAM output can produce a thin pulse between the change of the read address and the moment it settles. A synchronous reset looks at `rst` only at the rising edge,
but an asynchronous reset also reacts to this pulse. The output of a flip-flop changes only once, at the rising edge of the clock.
The pulse itself was not measured; this is inferred from the fact that adding the flip-flop fixed it.

**Do not connect the output of combinational logic or of a RAM directly to an asynchronous reset.** Drive it from the output of a flip-flop.

## Verification by simulation

The tool is Verilator 5.042 (`--timescale 1us/1ns --binary --timing --trace`, lint with `--lint-only -Wall`). The circuit is in `sim/03-reset.v` and the testbench in `sim/03-reset-tb.v`. The waveforms in the figure (the `edges` of the logic fence) were compared one signal at a time with the change times in the VCD written by the run.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (two modules) | 0 warnings | 0 warnings | Agrees |
| `rst` at 22 µs | asynchronous Q is 0 at 22 µs, synchronous Q stays 1 | Same | Agrees |
| 25 µs | synchronous Q becomes 0 | Same | Agrees |
| 35 µs | both back to 1 | Same | Agrees |
| Short `rst` from 38 to 42 µs | synchronous does not change, asynchronous is 0 at 38 µs and 1 at 45 µs | Same (all five signals of Fig. 2 match the `edges`) | Agrees |

## Sources

Original work. The styles of synchronous and asynchronous reset follow the Verilator manual
([https://verilator.org/guide/latest/](https://verilator.org/guide/latest/)) and the always statement of IEEE 1364-2005 (Verilog).
