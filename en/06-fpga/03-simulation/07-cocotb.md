---
book: fpga
chapter: 3
id: 3-7
title: cocotb — writing tests in Python
tier: 100
source: 自作
board: —
device: SIM
ja: 16b66e6455f7a91c2a078d4dbc4cba3af3df5a70
---

# 3-7 cocotb — writing tests in Python

3-3 wrote the testbench in C++ and 3-6 in Verilog. **cocotb** is a tool for writing the testbench in **Python**.
The circuit stays Verilog and runs inside a simulator (Icarus Verilog or Verilator). From the Python side you read and write signals,
wait for the clock, and state pass or fail with `assert`. When the number of tests grows or the expected values get complicated to compute,
being able to use the Python standard library as it is pays off.

In this exercise, `counter4` of 3-1 is tested twice with cocotb. After that, a circuit with a forgotten reset is shown to FAIL.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).

## Overview

- A test is a Python `async def` function marked with `@cocotb.test()`. cocotb finds the tests and runs them one by one
- Signals of the circuit are reached by **port name**, such as `dut.clk`, `dut.rst_n`, `dut.q`. Write with `dut.rst_n.value = 0` and read with `dut.q.value`
- Time advances with `await`. `await RisingEdge(dut.clk)` means "wait until the rising clock edge", and `await FallingEdge(dut.clk)` waits until the falling edge
- Starting `Clock(dut.clk, 10, unit="ns")` with `cocotb.start_soon(...)` keeps the clock running with a period of 10 ns
- `dut.q.value` is a value that can hold 0, 1, x and z (`LogicArray`). It can be compared with an integer using `==`. If x is mixed in, it does not match
- Pass or fail is a Python `assert`. If it fails, that test FAILs and `make` ends in failure

Compared with the Verilog testbench of 3-6, what you write is the same: "the part that makes the waveforms" and "the part that compares".
The difference is that **the machinery for lining up several tests and printing a summary of the results comes built in**.

## Flow diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/plantuml/07-cocotb.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 cocotb puts Python inside the simulator. Tests read and write signals, and time advances with await

rectangle "test_counter4.py\n(Python tests)" as PY #FFF8E1
rectangle "cocotb\n(bridges await and assert)" as COCO #E6F4EA
rectangle "simulator\nIcarus Verilog / Verilator" as SIM
rectangle "counter4.v\n(under test)" as DUT #E6F4EA
rectangle "results.xml\nPASS / FAIL on standard output" as OUT

PY --> COCO : dut.rst_n.value = 0\nawait RisingEdge(dut.clk)
COCO --> SIM
SIM --> DUT : clk, rst_n
DUT --> SIM : q
SIM --> COCO
COCO --> OUT
@enduml
```

</details>

## Verilog

The circuit under test is `counter4`, the same as in 3-1.

```verilog
// counter4.v
module counter4 (
    input  wire       clk,
    input  wire       rst_n,
    output reg  [3:0] q
);
    always @(posedge clk) begin
        if (!rst_n) q <= 4'd0;
        else        q <= q + 4'd1;
    end
endmodule
```

## Tests

```python
# test_counter4.py
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge


async def reset(dut, clocks=2):
    """Set rst_n to 0, wait for `clocks` rising edges, and set it back to 1."""
    dut.rst_n.value = 0
    for _ in range(clocks):
        await RisingEdge(dut.clk)
    await FallingEdge(dut.clk)      # change inputs in the trough of the clock
    dut.rst_n.value = 1


@cocotb.test()
async def count_up_and_wrap(dut):
    """After the reset it goes up by 1, and after 15 it goes back to 0."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await reset(dut)
    assert dut.q.value == 0, f"q right after the reset is {dut.q.value}"

    expected = 0
    for _ in range(20):             # run longer than 16 to pass 15 -> 0 as well
        await RisingEdge(dut.clk)
        await FallingEdge(dut.clk)  # read in the trough, after the update
        expected = (expected + 1) & 0xF
        assert dut.q.value == expected, (
            f"q={dut.q.value}, expected {expected}"
        )


@cocotb.test()
async def reset_returns_to_zero(dut):
    """A reset applied while counting brings it back to 0."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await reset(dut)
    for _ in range(5):
        await RisingEdge(dut.clk)
    await FallingEdge(dut.clk)
    assert dut.q.value == 5

    dut.rst_n.value = 0
    await RisingEdge(dut.clk)
    await FallingEdge(dut.clk)
    assert dut.q.value == 0
```

- `reset` is the common procedure used by both tests, made into a function. It is the same idea as writing a `task` in a Verilog testbench
- Inputs are changed in the trough of the clock (the falling edge). Changing them right after the rising edge means the circuit moves at the same time, and how the values look can waver (3-5)
- Reading is also done in the trough. The values are the settled ones after the nonblocking assignments of the rising edge are done
- Running `20` times also passes the point where `q` goes from 15 back to 0. For the same reason as in 3-3, an overflow mistake is not found unless it runs at least one full cycle
- `expected = (expected + 1) & 0xF` is the reference model written in one line of Python. `& 0xF` imitates the wrap-around of the 4-bit circuit

## Run it

Install cocotb in a Python virtual environment (venv). Icarus Verilog is the one installed in 3-6.
The versions checked are cocotb 2.1.0, Python 3.12 and Icarus Verilog 12.0.

```bash
# bash on WSL2
python3 -m venv .venv
. .venv/bin/activate
pip install cocotb
```

Put a `Makefile` for `make` to use. It is short: it only reads in the piece prepared by cocotb (`Makefile.sim`).

```makefile
# Makefile
SIM ?= icarus
TOPLEVEL_LANG = verilog
VERILOG_SOURCES = $(PWD)/counter4.v
COCOTB_TOPLEVEL = counter4
COCOTB_TEST_MODULES = test_counter4
include $(shell cocotb-config --makefiles)/Makefile.sim
```

```bash
# bash on WSL2
make
```

The result of running it was as follows (the startup lines printed by cocotb and the absolute file paths are omitted).

```text
     0.00ns INFO     cocotb.regression                  running test_counter4.count_up_and_wrap (1/2)
   215.00ns INFO     cocotb.regression                  test_counter4.count_up_and_wrap passed
   215.00ns INFO     cocotb.regression                  running test_counter4.reset_returns_to_zero (2/2)
   290.00ns INFO     cocotb.regression                  test_counter4.reset_returns_to_zero passed
   ** TEST                                 STATUS  SIM TIME (ns)
   ** test_counter4.count_up_and_wrap       PASS         215.00
   ** test_counter4.reset_returns_to_zero   PASS          75.00
   ** TESTS=2 PASS=2 FAIL=0 SKIP=0                       290.00
```

- Both PASSed. The first took 215 ns and the second 75 ns (simulation time)
- The results are also written to `results.xml`. CI (0-11) can read it to collect the results
- Switching the simulator to Verilator with `make SIM=verilator` made the same tests PASS (checked with Verilator 5.042).
  Only the simulator changes; the tests (Python) are not rewritten

### Making it FAIL with a wrong circuit

As in 3-6, the `if (!rst_n)` line was deleted to make a `counter4` with a forgotten reset, and `make` was run.

```text
    15.00ns WARNING  cocotb.regression                  test_counter4.count_up_and_wrap failed
        assert dut.q.value == 0, f"q right after the reset is {dut.q.value}"
    AssertionError: q right after the reset is XXXX
   ** test_counter4.count_up_and_wrap       FAIL          15.00
   ** test_counter4.reset_returns_to_zero   FAIL          65.00
   ** TESTS=2 PASS=0 FAIL=2 SKIP=0                        80.00
```

- Both FAILed, and the first stopped at 15 ns. From the Python side, `q` was seen as **XXXX** (x in all 4 bits)
- `make` ended with an error (`Error 2`). CI learns of the failure from this way of ending
- The file name and line number of the failing line are printed, so you can tell at once which `assert` failed. It is easier than following a table of Verilog `$display` output by eye

## Instrument settings

Nothing is built, so no instrument is used. The signals of the second test (`reset_returns_to_zero`) are drawn in Fig. 2 in the same form as a logic analyzer screen.
It is a figure made from the change times in waveforms written by cocotb (`WAVES=1`), not a waveform measured on hardware.
The cocotb clock starts high, so `clk` starts at 1 at 0 ns. The test ends at 75 ns, so everything to the right of that is just the last value stretched out.

The cursors are placed just before the values the two `assert`s read.
X1 (64 ns) is just before the reset is applied in the trough at 65 ns, with `q` = 5. X2 (74 ns) is after the reset took effect at the rising edge at 70 ns, with `q` = 0.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/logic/07-cocotb.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Reset while counting, q is 0 at next edge
device: generic
time: 10ns/div
signals:
  clk: edges 0ns=1 5ns=0 10ns=1 15ns=0 20ns=1 25ns=0 30ns=1 35ns=0 40ns=1 45ns=0 50ns=1 55ns=0 60ns=1 65ns=0 70ns=1 75ns=0
  rst_n: edges 0ns=0 15ns=1 65ns=0
  q0: edges 0ns=0 20ns=1 30ns=0 40ns=1 50ns=0 60ns=1 70ns=0
  q1: edges 0ns=0 30ns=1 50ns=0
  q2: edges 0ns=0 50ns=1 70ns=0
  q3: edges 0ns=0
buses:
  q: q3 q2 q1 q0 dec
cursors: [64ns, 74ns]
```

</details>

## Values to check

| Where to look | q | rst_n | Note |
| --- | --- | --- | --- |
| 64 ns (X1) | 5 | 1 | counted 5 clocks. `assert dut.q.value == 5` in the trough at 65 ns |
| 74 ns (X2) | 0 | 0 | back to 0 at the rising edge at 70 ns. `assert dut.q.value == 0` in the trough at 75 ns |

- With the correct `counter4`, the two tests PASS (`TESTS=2 PASS=2 FAIL=0`)
- With the circuit whose reset was forgotten, both FAIL, the first at 15 ns with `q` at `XXXX`
- The same Python tests PASSed in both Icarus Verilog and Verilator

## Verification by simulation

cocotb 2.1.0 (Python 3.12) was installed in a venv, and `test_counter4.py` and the `Makefile` from the text were run again with Icarus Verilog 12.0 and Verilator 5.042
(`sim/01-testbench.v`, `sim/07-cocotb-test.py`, `sim/07-cocotb.mk`, `sim/07-cocotb-bad.v`).
`sim/07-cocotb-test.py` is used under the name `test_counter4.py`, and `sim/07-cocotb.mk` under the name `Makefile`.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| Correct circuit (Icarus) | both PASS, 215 ns and 75 ns, 290 ns in all | same | Agrees |
| Correct circuit (`SIM=verilator`) | the same tests PASS | both PASS (215 ns, 75 ns) | Agrees |
| Wrong circuit | both FAIL, the first at 15 ns with `XXXX` | the first at 15 ns with `XXXX`, the second FAILs at 65 ns, 80 ns in all | Agrees |
| How `make` ends | `Error 2` | `Error 2` | Agrees |
| Change times in Fig. 2 | rst_n goes 1 at 15 ns and 0 at 65 ns; q goes from 5 to 0 at 70 ns | agree with the times read from the test's behavior (no VCD was taken; checked with the `assert` times and the q values) | Agrees |

## Sources

Original work. The cocotb style follows [docs.cocotb.org](https://docs.cocotb.org/).
The name of the unit argument of `Clock` is `units` in older documents. In cocotb 2.1.0 it has been renamed `unit`, and writing `units` gives a `DeprecationWarning` (it still ran).
