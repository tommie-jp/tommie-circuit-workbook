---
book: fpga
chapter: 2
id: 2-18
title: Initial values — initial versus reset
tier: 200
source: 自作
board: —
device: SIM
ja: 8340e40f4b62eb56b5c9a71db43601fef9d4be86
---

# 2-18 Initial values — initial versus reset

As seen in 2-1, a flip-flop has no defined first value unless something sets it. There are two ways to set the first value.

- **Initial value** (`initial r = 4'd5;`): sets the value right after the circuit is loaded into the FPGA. Most FPGAs can load the value of each flip-flop together with the configuration, so it can be synthesized. But it takes effect **only once, at configuration**, and cannot bring the value back while the circuit is running. It cannot be synthesized for an ASIC (a custom LSI) or discrete 74HC logic
- **Reset** (`if (rst) r <= 4'd5;`, 2-3): setting `rst` to 1 brings it back **at any time, as often as needed**. In exchange, a circuit that makes `rst` or an external button is needed

The other difference is on the simulator side. How a simulator treats the first value of a flip-flop that nothing sets differs from tool to tool.
Icarus Verilog (four-state) makes it `x` (unknown), and Verilator (two-state) makes it 0 by default. Even if it appears to start from 0 and work, the real hardware is not necessarily the same.

In this exercise, three counters that differ only in how their first value is set are run side by side with three simulator settings, and the synthesis result is also examined.
Finally, a form that makes a reset from an initial value (a power-on reset) is written.

Nothing is built in this exercise, so there is no wiring diagram and no Analog Discovery 3.

## Logic diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/plantuml/18-initial-reset.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 All three counters only count +1. The first value comes from the initial value at configuration for ctr_init and from rst for ctr_rst

rectangle "clk" as CLK
rectangle "ctr_none\n(not set)" as N #FCE8E6
rectangle "ctr_init\n(initial value 5, at configuration only)" as I #FFF8E1
rectangle "por\n(counts from initial value 0 to 8)" as P #FFF8E1
rectangle "rst_ext\n(external, once along the way)" as X
rectangle "OR" as OR #E6F4EA
rectangle "ctr_rst\n(5 when rst is 1)" as R #FFF8E1

CLK --> N
CLK --> I
CLK --> P
CLK --> R
P --> OR : rst_por (first 8 clocks)
X --> OR
OR --> R : rst
@enduml
```

</details>

## Verilog

```verilog
// nothing set
module ctr_none (
    input        clk,
    output [3:0] q
);
    reg [3:0] r;
    assign q = r;
    always @(posedge clk)
        r <= r + 4'd1;
endmodule

// initial value only (the value right after loading the FPGA)
module ctr_init (
    input        clk,
    output [3:0] q
);
    reg [3:0] r;
    initial r = 4'd5;            // in an FPGA this becomes the value right after loading
    assign q = r;
    always @(posedge clk)
        r <= r + 4'd1;
endmodule

// synchronous reset (2-3). Back to 5 at any rising edge with rst at 1
module ctr_rst (
    input        clk,
    input        rst,
    output [3:0] q
);
    reg [3:0] r;
    assign q = r;
    always @(posedge clk)
        if (rst) r <= 4'd5;
        else     r <= r + 4'd1;
endmodule
```

- `initial` is also used to write stimuli in a testbench (the `initial begin ... end` of 2-1). An `initial r = constant;` written inside a circuit is read as an initial value by FPGA synthesis. An `initial` that contains `#` delays or `$display` is not synthesized
- Writing it in the declaration as `reg [3:0] r = 4'd5;` means the same, but Verilator's `-Wall` gives a `PROCASSINIT` warning (the same variable has a declaration initial value and an always assignment). This book writes it as a separate `initial` statement

A form that makes a reset from an initial value (a power-on reset).

```verilog
// hold rst at 1 for 8 clocks right after loading
module por (
    input  clk,
    output rst
);
    reg [3:0] n;
    initial n = 4'd0;
    assign rst = ~n[3];
    always @(posedge clk)
        if (!n[3]) n <= n + 4'd1;
endmodule
```

Only `n` is set by an initial value; the rest of the circuit is written with an ordinary reset. Even on a board with no reset button, a reset is always applied once right after loading.
The clock of 12-4 starts in this form. To add a reset from an external button, OR it with `rst_por` (synchronized to the clock in 9-11).

## Run it

The testbench (`sim/18-initial-reset-tb.v`) runs the three counters and `por` on the same `clk`. The `rst` of `ctr_rst` is `rst_por | rst_ext`, and `rst_ext` is 1 only once, from 122 to 128 µs (it catches the rising edge at 125 µs).
It prints the three values 1 µs after each rising edge. The same testbench was run in three ways.

```bash
# bash on WSL2
# 1. Icarus Verilog (four-state. Undefined values are x)
iverilog -g2012 -o a.out initial_reset.v tb_initial_reset.v && vvp a.out
# 2. Verilator default (two-state. Undefined values are 0)
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_initial_reset initial_reset.v tb_initial_reset.v
./obj_dir/Vtb_initial_reset
# 3. Verilator with undefined values randomized (three runs with seeds 1, 2 and 3)
verilator --x-initial unique --timescale 1us/1ns --binary --timing --top-module tb_initial_reset initial_reset.v tb_initial_reset.v
./obj_dir/Vtb_initial_reset +verilator+rand+reset+2 +verilator+seed+1
```

Lint (`--lint-only -Wall`, for each module) gave 0 warnings for all four. The four modules are in one file, so `/* verilator lint_off DECLFILENAME */` is written at the top.
Below are the start of the output (1 µs, before the first rising edge) and the lines around the external reset.

```text
1. Icarus Verilog
t=1 none=xxxx init=0101 rst=xxxx (start)
t=6 none=xxxx init=0110 rst=0101 (rst_por=1 rst_ext=0)
t=116 none=xxxx init=0001 rst=1001 (rst_por=0 rst_ext=0)
t=126 none=xxxx init=0010 rst=0101 (rst_por=0 rst_ext=1)
2. Verilator default
t=1000 none=0000 init=0101 rst=0000 (start)
t=6000 none=0001 init=0110 rst=0101 (rst_por=1 rst_ext=0)
t=116000 none=1100 init=0001 rst=1001 (rst_por=0 rst_ext=0)
t=126000 none=1101 init=0010 rst=0101 (rst_por=0 rst_ext=1)
3. Verilator, randomized (first line for seeds 1, 2, 3)
t=1000 none=1000 init=0101 rst=0011 (start)
t=1000 none=1011 init=0101 rst=0000 (start)
t=1000 none=1010 init=0101 rst=0001 (start)
```

## Simulated waveforms

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/02-sequential/logic/18-initial-reset.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 INIT from 5, RST back to 5 at 125 us
device: generic
time: 16us/div
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0 105us=1 110us=0 115us=1 120us=0 125us=1 130us=0 135us=1 140us=0 145us=1 150us=0 155us=1 160us=0
  RST_POR: edges 0s=1 75us=0
  RST_EXT: edges 0s=0 122us=1 128us=0
  I0: edges 0s=1 5us=0 15us=1 25us=0 35us=1 45us=0 55us=1 65us=0 75us=1 85us=0 95us=1 105us=0 115us=1 125us=0 135us=1 145us=0 155us=1
  I1: edges 0s=0 5us=1 25us=0 45us=1 65us=0 85us=1 105us=0 125us=1 145us=0
  I2: edges 0s=1 25us=0 65us=1 105us=0 145us=1
  I3: edges 0s=0 25us=1 105us=0
  R0: edges 0s=0 5us=1 85us=0 95us=1 105us=0 115us=1 135us=0 145us=1 155us=0
  R1: edges 0s=0 85us=1 105us=0 135us=1 155us=0
  R2: edges 0s=0 5us=1 105us=0 125us=1 155us=0
  R3: edges 0s=0 105us=1 125us=0 155us=1
buses:
  Init: I3..I0 dec
  Rst: R3..R0 dec
cursors: [2us, 130us]
```

</details>

These waveforms were written with the default Verilator settings. INIT counts on from 5, and RST goes back to 5 at the external reset at 125 µs. `ctr_none` is not drawn (its values change with the simulator settings; see the output above).

## Values to check (values obtained by running the simulation)

| Counter | Before the first rising edge (Icarus / Verilator default / random) | After the external reset at 125 µs |
| --- | --- | --- |
| `ctr_none` | `x` / 0 / changes with the seed (8, 11, 10) | keeps counting (stays `x` / 13) |
| `ctr_init` | 5 in all three | does not go back (2) |
| `ctr_rst` | `x` / 0 / changes with the seed (3, 0, 1). 5 in all three at the rising edge at 5 µs | goes back to 5 |

- Cursor X1 = 2 µs shows Init = 5, Rst = 0, and X2 = 130 µs shows Init = 2, Rst = 5. `ctr_init` kept counting regardless of `rst_ext` at 125 µs; only `ctr_rst` went back to 5
- `ctr_rst` stays at 5 until 75 µs while `rst_por` is 1, and counts 6, 7, 8 from 85 µs. `por` brought `n` to 8 with the 8 rising edges from 5 to 75 µs and set `rst_por` to 0
- In Icarus Verilog, `ctr_none` stayed `x` to the end, because `x + 1` is also `x`. With the Verilator default it counted from 0 and appeared to work normally; with randomization the starting value changed with each seed. Running with the third setting finds mistakes that rely on the first value (3-11)
- In Icarus Verilog, `ctr_init` did not become `x`. Even in a four-state simulator, the `initial` value goes in as written

### Synthesis results (`synth_gowin` of Yosys 0.70+16)

| Module | Flip-flops | What was seen |
| --- | --- | --- |
| `ctr_none` | 4 `DFF` | |
| `ctr_init` | 2 `DFF` (bits 1 and 3), 2 `DFFS` (bits 0 and 2) | only the bits with an initial value of 1 became `DFFS`, and their `SET` was connected to `GND` |
| `ctr_rst` | 2 `DFFR`, 2 `DFFS` | `rst` was connected to `RESET` and `SET` (the 0 bits of 5 = 0101 are R, the 1 bits are S) |
| `por` | 3 `DFFE`, 1 `DFF` | |

The `DFFS` of `ctr_init` do not use the set function (`SET` is `GND`). This can be read as expressing the initial 1 through the type of flip-flop. It was not checked against Gowin's primitive documentation, so only what was seen is written here.
Whether a real Tang Nano 9K starts from 5 right after loading was not checked (the place-and-route and programming tools are not in this environment).

## Verification by simulation

The tools are Verilator 5.042 (`--timescale 1us/1ns --binary --timing --trace`; randomization with `--x-initial unique` and `+verilator+rand+reset+2`; lint with `--lint-only -Wall` for each module), Icarus Verilog 12.0 and Yosys 0.70+16. The circuit is in `sim/18-initial-reset.v` and the testbench in `sim/18-initial-reset-tb.v`. The waveforms in the figure (the `edges` of the logic fence) were compared one signal at a time with the change times in the VCD written by the run.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (4 modules) | 0 warnings | 0 warnings for all four (the version with the initial value in the declaration gave `PROCASSINIT`) | Agrees |
| First values | as in the table | the `(start)` lines of the three outputs | Agrees |
| External reset | `ctr_init` is 2, `ctr_rst` is 5 | the `t=126` line (same in Icarus and Verilator) | Agrees |
| Power-on reset | `rst_por` = 1 until 75 µs | 1 until `t=66`, 0 at `t=76` | Agrees |
| Waveforms of Fig. 2 | `edges` of I0–I3, R0–R3, RST_POR, RST_EXT | match the VCD | Agrees |
| Synthesis | as in the table | DFF types and connections in `write_json` | Agrees |

## Sources

Original work. The settings that start with random values follow
[`--x-initial`](https://verilator.org/guide/latest/exe_verilator.html) and
[`+verilator+rand+reset`](https://verilator.org/guide/latest/exe_sim.html) in the Verilator manual.
