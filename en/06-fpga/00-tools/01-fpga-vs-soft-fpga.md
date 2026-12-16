---
book: fpga
chapter: 0
id: 0-1
title: FPGA versus Soft-FPGA — one lays out the circuit, the other imitates it by computation
tier: 50
source: 自作
board: —
ja: dcb9018247233b29065e9242f11d2b67952c5a2d
---

# 0-1 FPGA versus Soft-FPGA — one lays out the circuit, the other imitates it by computation

This exercise has no wiring diagram and no Analog Discovery 3 figure. There is nothing to build: it only draws the idea.

This book runs one piece of Verilog in 3 places: the browser, the Raspberry Pi Pico 2 and a real FPGA.
All 3 start from the same Verilog, but the way it runs splits into 2 kinds.
Grasp the difference first, and in later chapters you can read "why is only this one slow" and "why can I see the waveform only here" without getting lost.

## The thing that lays out the circuit (FPGA)

Inside an FPGA sit small truth tables (LUTs), flip-flops (FFs) and bundles of wiring that connect them.
"Synthesis" of the Verilog produces the settings (the bitstream) that say which truth table goes into which LUT and which wires are connected.
Write the settings in, and the circuit you wrote is built on the board as it is.

- The whole circuit runs **at the same time**. The counter and the comparator both step forward side by side on every clock
- The length of one clock has a lower limit set by the delay of the circuit (the time a signal takes through the LUTs and the wiring). Make it too fast and it breaks (Chapter 9)
- From outside you see only the signals brought out to pins

## The thing that imitates the circuit by computation (Soft-FPGA)

Soft-FPGA turns the Verilog into a C++ model with [Verilator](https://veripool.org/guide/latest/)
and runs it as an ordinary program. It does not build a circuit. It imitates the behavior of the circuit by computation.

- Each step of one clock calls the model's computation once. The computation runs in order inside C++, but Verilator arranges it so that the result is "the same as if everything ran at the same time", as Verilog promises
- The delay of the circuit is not part of the computation. You see "the value at each clock", not "how many ns the signal was delayed"
- Every value inside the model can be read, so you can also see internal signals that an FPGA cannot bring out
- It runs in 2 places: the browser's [soft-fpga](https://github.com/tommie-jp/soft-fpga) (WebAssembly) and the Pico 2's Soft-FPGA (C++ on the Pico SDK)

In the soft-fpga example, one clock advances with the next 2 lines (from `step()` in `examples/01-counter/cxx/harness.cpp`).

```cpp
top->clk = 0; top->eval();   // lower the clock and compute
top->clk = 1; top->eval();   // raise the clock and compute (the FF values change here)
```

## Figure

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/00-tools/plantuml/01-fpga-vs-soft-fpga.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "Verilog\n(counter.v)" as V #FFF8E1
rectangle "Verilator\nturns Verilog into C++" as VL #E8F0FE
rectangle "soft-fpga in the browser\nEmscripten makes it WebAssembly.\nstep() is called every clock,\nthe screen is drawn at 60 Hz" as W #E6F4EA
rectangle "Soft-FPGA on the Pico 2\nthe Pico SDK makes a .uf2.\nThe CPU runs the C++ model\nand puts values out on GP pins" as P #E6F4EA
rectangle "Real FPGA\nsynthesis and place-and-route make\na bitstream. The circuit is laid out\nand all of it runs at the same time" as F #FDECEA

V --> VL
VL --> W : C++ model
VL --> P : C++ model
V --> F : Verilog as it is
@enduml
```

</details>

## The same Verilog runs in 2 ways

Consider the next 3 lines.

```verilog
assign y = a & b;
always @(posedge clk) q <= y;
```

- On an FPGA, the AND's LUT and the FF are built in separate places, and the FF takes in y on every rising edge of the clock
- On Soft-FPGA, each call of `eval()` first computes y and updates q to y only on a rising edge

Both give the same result: "q becomes y on the rising edge of the clock".
The difference is that on an FPGA the delay until y settles really exists, and on Soft-FPGA there is no such delay.
Faults caused by delay (timing violations) happen only on a real FPGA.

## Comparing the 3 places

| Point | soft-fpga in the browser | Soft-FPGA on the Pico 2 | Real FPGA |
| --- | --- | --- | --- |
| Is a circuit built | no. Imitated by computation | no. Imitated by computation | yes |
| Does everything run at once | the result is the same as at once. Computed in order | the result is the same as at once. Computed in order | really at once |
| Delay of the circuit | not visible | not visible | really there (Chapter 9) |
| Internal signals | all visible | only the pins brought out | only the pins brought out |
| Length of one clock | set by the speed slider on the screen | **measure it and write it in the table (5-5)** | **measure it and write it in the table (Chapter 8)** |
| What you need | a browser | a Pico 2 and an AD3 | an FPGA board and an AD3 |

This exercise does not fix the numbers for the length of one clock and the speed. They are measured on hardware and then written in the tables of 5-5 and Chapter 8.

The FPGA board is used from chapter 8 on. If the board arrives first, you may read only 8-3 (When the Tang Nano 20K arrives) ahead and check that it is not broken.

## Values to check

This exercise has nothing to do with your hands. After reading, it is enough if you can answer the next 3 questions.

- Why does everything run at the same time on an FPGA (because the circuit is really laid out)
- Why can you see internal signals on Soft-FPGA (because the model's values can be read directly)
- What can you not see on Soft-FPGA (the delay of the circuit)

## Verification by simulation (including items out of scope)

The tools are Icarus Verilog 12.0 and Verilator 5.042. `sim/01-fpga-vs-soft-fpga.v` holds a DUT that wraps the 3 lines of the text in a module, and a testbench.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| Behavior of `q <= y` | q becomes y (= a & b) on the rising edge of the clock | after the rising edge with a = b = 1, q = 1; with b = 0, after the next rising edge q = 0 | Agrees |
| lint | (not stated) | `verilator --lint-only -Wall` gives no warnings | Agrees |
| How it is placed on an FPGA | the AND's LUT and the FF are built in separate places | synthesis with yosys 0.70+16 gives LUT2 × 1 and DFF × 1. Place-and-route with nextpnr-himbaechel 0.11.1-179 put the 1 LUT4 and the 1 DFF in separate places | Agrees |
| Number for the delay | the delay until y settles really exists (no number given) | nextpnr gives no maximum frequency for a path from an input pin to an FF (`No Fmax available`). No number for the delay was obtained | Out of scope |

Not verified: the number for the FPGA delay (this circuit has only 1 stage from the input to the FF, and nextpnr gives no maximum frequency), the speed of Soft-FPGA and the table comparing the 3 places. The last 2 need hardware, the browser and a Pico 2.

## Sources

Original work. The structure of soft-fpga is from the README and `examples/01-counter` of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga).
The use of Verilator is from the [Verilator guide](https://veripool.org/guide/latest/).
