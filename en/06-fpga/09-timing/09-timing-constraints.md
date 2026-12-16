---
book: fpga
chapter: 9
id: 9-9
title: Writing timing constraints
tier: 200
source: 自作
board: —
device: FPGA
ja: 4fe21ab129de30ec69fa9dcb6531311053042fcf
---

# 9-9 Writing timing constraints

> [!WARNING]
> **Every number in this exercise is output of place-and-route (nextpnr) on a PC. Not yet tested on hardware.**
> Gowin's own tool (Gowin EDA) is not at hand, and its way of writing constraints was not run.

In 9-3, `--freq 27` told the tool "this clock is 27 MHz". With two clocks, as in 9-7 and 9-8, that is not enough.
In the report of 9-7, even the 10.125 MHz clock `clk_b` made by the PLL **was judged at 27 MHz** (`PASS at 27.00 MHz`).
Seeing the slow clock as fast errs on the safe side, but the opposite (seeing a fast clock as slow) would call a path that breaks the window PASS.

The text that tells the tool "which clock is how many MHz" and "which paths need not be checked" is the **timing constraints**.
A widely used form is SDC (Synopsys Design Constraints). This exercise writes SDC for the circuit of 9-7 and checks what nextpnr
accepts and what it does not.

This exercise builds nothing (it reads place-and-route reports), so it has no wiring diagram, no Analog Discovery 3 and no `logic` figure.

## Overview

- The `.cst` that sets pin numbers and voltages (8-5) and the timing constraints are separate files. `.cst` says "where it goes out"; the constraints say "how fast"
- The most important command is **`create_clock`**. It gives a clock net a period (ns). Write it for every clock whose period is known
- A PLL output can in principle be computed from its input (`create_generated_clock`). This tool does not accept that, so write `create_clock` directly on the output net
- A path that crosses clocks is received through 2 stages and need not keep the window. Telling the tool this is the job of **`set_false_path`** (a path not to check) and
  `set_clock_groups -asynchronous` (clocks unrelated to each other)
- The delays of paths into and out of pins (`set_input_delay` `set_output_delay`) are also written as constraints. Dealing with an external IC is 9-13

## The constraints written

`sim/09-timing-constraints.sdc`. The circuit is `top_cdc1` of 9-7 as it is (`sim/07-cdc-bit-top.v` and others).

```text
create_clock -period 37.037 -name clk_a [get_nets {pll.clock_in}]
create_clock -period 98.765 -name clk_b [get_nets {clk_b}]
```

- The periods are 1 ÷ 27 MHz = 37.037 ns and 1 ÷ 10.125 MHz = 98.765 ns
- Write the net names **as they are after synthesis**. These were copied from `'pll.clock_in'` and `'clk_b'` in the report of 9-7

```bash
# bash on WSL2
nextpnr-himbaechel --json t.json --write p.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C \
    --vopt cst=cdc1.cst --sdc timing.sdc
```

Do not give `--freq`. A clock with no constraint is judged at the `--freq` value, or at 12 MHz if that is missing too (8-4).

```text
Info: constraining clock net 'pll.clock_in' to 27.00 MHz
Info: constraining clock net 'clk_b' to 10.13 MHz
...
Info: Max frequency for clock        'clk_b': 266.45 MHz (PASS at 10.13 MHz)
Info: Max frequency for clock 'pll.clock_in': 248.69 MHz (PASS at 27.00 MHz)
```

`clk_b` is now judged at 10.13 MHz. The estimated maximum frequencies (266.45 and 248.69 MHz) are the same as in 9-7:
**constraints make the circuit neither faster nor slower. They only change the pass/fail criterion** (the same as `--freq` in 9-3).

## A wrong name silently drops out

`sim/09-timing-constraints-port.sdc` writes the first line with the pin name.

```text
create_clock -period 37.037 -name clk [get_ports {clk}]
```

```text
Info: constraining clock net 'clk' to 27.00 MHz
...
Info: Max frequency for clock 'pll.clock_in': 248.69 MHz (PASS at 12.00 MHz)
```

The tool accepted "`clk` at 27 MHz", yet judged at 12 MHz (the default). After synthesis the clock net is named
`pll.clock_in`, and no clock named `clk` was among the ones checked. **This is not an error**, so after writing
constraints, check every time that the frequency in `PASS at …` of the report is the value you wrote.

## Constraints that cannot be written

The result of passing common SDC commands, one line at a time, to nextpnr-himbaechel 0.11.1-179.

| Command | Result |
| --- | --- |
| `create_clock … [get_nets {…}]` | accepted |
| `create_clock … [get_ports {…}]` | accepted (as above, no effect if the name does not match) |
| `set_false_path -from [get_nets {u_tog.tog_a}] -to [get_nets {u_tog.s_b[0]}]` | accepted, but `Warning: … does not do anything(yet).` |
| `set_false_path -from [get_clocks …]` | `ERROR: Unsupported SDC command 'get_clocks'` |
| `create_generated_clock` | `ERROR: Unsupported SDC command` |
| `set_clock_groups -asynchronous` | (same) |
| `set_max_delay` `set_multicycle_path` | (same) |
| `set_input_delay` `set_output_delay` | (same) |

- In this tool, the only constraint that works is in effect **`create_clock`**. Crossing paths get no pass/fail anyway, as in 9-7
- Which commands vendor tools such as Gowin EDA read was not checked in this book (they were not run).
  When you use one, check the commands and their syntax in the documents for that tool version, and see in the report that they took effect

## When the target is not reached

`sim/09-timing-constraints-fail.sdc` sets the period of `clk_a` to 2.5 ns (400 MHz).

```text
Info: constraining clock net 'pll.clock_in' to 400.00 MHz
...
ERROR: Max frequency for clock 'pll.clock_in': 248.69 MHz (FAIL at 400.00 MHz)
```

The exit code is 1. As with `--freq 300` in 9-3, FAIL means "with this target, the window is not expected to hold".
To reach it, change the circuit (the pipeline of 9-10).

## Values to check

| Constraints | Verdict for `clk_b` | Verdict for `pll.clock_in` | Exit code |
| --- | --- | --- | --- |
| none (`--freq 27`, 9-7) | PASS at 27.00 MHz | PASS at 27.00 MHz | 0 |
| none (no `--freq` either) | PASS at 12.00 MHz | PASS at 12.00 MHz | 0 |
| 2 lines of `create_clock` (net names) | PASS at 10.13 MHz | PASS at 27.00 MHz | 0 |
| first line with the pin name `clk` | PASS at 10.13 MHz | **PASS at 12.00 MHz** (dropped out) | 0 |
| `clk_a` at 2.5 ns | PASS at 10.13 MHz | FAIL at 400.00 MHz | 1 |

The estimated maximum frequencies did not change in any row: `clk_b` 266.45 MHz, `pll.clock_in` 248.69 MHz.

## Verification by simulation

The Verilog of 9-7 (`sim/07-cdc-bit-top.v`, `sim/07-cdc-bit.v`, `sim/07-cdc-bit-pll10.v`) was synthesized again with Yosys 0.70+16 of the OSS CAD Suite,
and nextpnr-himbaechel 0.11.1-179 was run with `sim/09-timing-constraints.sdc`, `-port.sdc`, `-false.sdc` and `-fail.sdc`, one at a time.
For the remaining rows of the command table, an SDC with that one command added after one `create_clock` line was passed.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| 2 lines of constraints | the 2 `constraining` lines, PASS at 10.13 and 27.00 MHz | same (exit code 0) | Agrees |
| Pin name | PASS at 12.00 MHz | same | Agrees |
| `set_false_path` (nets) | `does not do anything(yet)` | same. The report does not change | Agrees |
| 2.5 ns | FAIL at 400.00 MHz, exit code 1 | same | Agrees |
| 6 commands not accepted | `Unsupported SDC command` | the same message for all 6 (exit code 125) | Agrees |
| No constraints, no `--freq` | PASS at 12.00 MHz (both) | same | Agrees |

This exercise has no new Verilog, so no simulation was run (it was run in 9-7).

## Sources

Original work.

- Names and meanings of the SDC commands: the general syntax of SDC (Synopsys Design Constraints). Which were accepted and which were not comes from the nextpnr output above
- The `--sdc` option of nextpnr: `nextpnr-himbaechel --help` (0.11.1-179)

See also: [nextpnr](https://github.com/YosysHQ/nextpnr), [Static timing analysis (Wikipedia)](https://en.wikipedia.org/wiki/Static_timing_analysis)
