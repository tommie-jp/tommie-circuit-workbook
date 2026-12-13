---
book: fpga
chapter: 3
id: 3-1
title: Testbench — clock and reset from C++
tier: 50
source: 自作
board: —
device: SIM
ja: da5d0423e7d9b59fd121943e9f74343e5bfc7fb0
---

# 3-1 Testbench — clock and reset from C++

Once a circuit is written, you feed it inputs and check its outputs. The program that does this is called a **testbench**.
With Verilator, the testbench is written in C++. In this exercise, C++ drives the clock and the reset and runs
the 4-bit counter `counter4` for 8 clocks.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).
The pattern written here (set the signals, call `eval()`, read the outputs, repeat) is the same pattern that 5-3 puts in the Pico 2 main loop.

## Overview

- The C++ class that Verilator generates (here `Vcounter4`) has the circuit's ports as member variables.
  `top.clk = 1;` changes an input and `top.q` reads an output
- Changing an input does not compute the circuit yet. **Calling `top.eval()` recomputes the circuit outputs for the inputs at that moment.**
  A register that works on the rising clock edge is also updated when `eval()` is called with `clk` changed from 0 to 1
- Verilator has no flow of time. The C++ code makes the rising and falling edges by inverting `clk` and calling `eval()`
- For the reset, set `rst_n` to 0 at the start, wait a few clocks, then set it to 1 to release it. The `_n` in `rst_n` marks "works when 0 (active low)"

## State diagram

Fig. 1 is the state diagram of `counter4`. While the reset is applied it returns to 0; otherwise it advances by 1 at each rising clock edge.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/plantuml/01-testbench.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
hide empty description

[*] --> S0
S0 --> S1 : rising edge (rst_n = 1)
S1 --> Sn : rising edge
Sn --> S15 : rising edge
S15 --> S0 : rising edge (overflows back to 0)

S0 : q = 0
S1 : q = 1
Sn : q = 2 to 14\n(up by 1 at each rising edge)
S15 : q = 15
@enduml
```

</details>

From any state, if `rst_n` is 0 at a rising edge, the counter returns to S0 (not drawn in the figure).

## Verilog

The device under test (DUT) `counter4` is as follows. Counters are covered in detail in 2-4, so here it is enough to read
"`q` goes up by 1 at each rising edge, and `q` becomes 0 while `rst_n` is 0".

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

## Testbench

```cpp
// tb_counter4.cpp
#include <cstdio>
#include "Vcounter4.h"

int main() {
    Vcounter4 top;
    top.clk = 0;
    top.rst_n = 0;              // start with the reset applied
    top.eval();
    std::printf("# clk rst_n q\n");
    std::printf("%x %x %x\n", top.clk, top.rst_n, top.q);

    for (int half = 0; half < 16; half++) {   // 16 half periods = 8 clocks
        if (half == 3) top.rst_n = 1;         // release the reset just before the 3rd rising edge
        top.clk = !top.clk;                   // invert clk
        top.eval();                           // have eval compute the circuit at every inversion
        std::printf("%x %x %x\n", top.clk, top.rst_n, top.q);
    }
    return 0;
}
```

- `Vcounter4 top;` creates one instance of the circuit. The class name is `V` + the name of the top module
- `top.clk = !top.clk;` inverts the clock from 0 to 1 and from 1 to 0 in turn. Two inversions make one clock
- Call `top.eval();` at every inversion. Without it, the outputs keep their previous values
- The first `eval()` passes the initial state `clk = 0`, `rst_n = 0` to the circuit

## Run it

```bash
# bash on WSL2
verilator --lint-only -Wall counter4.v
verilator -Wall --cc --exe --build counter4.v tb_counter4.cpp
./obj_dir/Vcounter4
```

The run printed the following. Each line is `clk`, `rst_n` and `q` (hexadecimal) after each inversion; the first line is the initial state.

```text
clk rst_n q
0 0 0
1 0 0
0 0 0
1 0 0
0 1 0
1 1 1
0 1 1
1 1 2
0 1 2
1 1 3
0 1 3
1 1 4
0 1 4
1 1 5
0 1 5
1 1 6
0 1 6
```

- At the first two rising edges (lines 2 and 4) `rst_n` is 0, so `q` stays 0
- `rst_n` becomes 1 on line 5, and on the next line 6 (the 3rd rising edge) `q` becomes 1 for the first time
- After that it goes up at every rising edge: 2, 3, 4, 5, 6

## Instrument settings

This exercise is not built, so no instrument is used. Fig. 2 draws the run in the same form as a logic analyzer screen.
It is not a measured waveform but a calculated figure made from the output above. One inversion is taken as 0.5 ms, so the clock appears as a 1 ms period (1 kHz).
Cursor X1 is just after the 3rd rising edge and X2 just after the 8th, placed in the middle of a bit.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/logic/01-testbench.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Eight clocks after reset (calculated)
device: generic
window: 8.5ms
signals:
  clk: pattern 01010101010101010 bit 0.5ms
  rst_n: pattern 00001111111111111 bit 0.5ms
  q0: pattern 00000110011001100 bit 0.5ms
  q1: pattern 00000001111000011 bit 0.5ms
  q2: pattern 00000000000111111 bit 0.5ms
  q3: pattern 00000000000000000 bit 0.5ms
buses:
  q: q3 q2 q1 q0 dec
cursors: [2.75ms,7.75ms]
```

</details>

## Values to check

| Where | Time (on the figure) | q |
| --- | --- | --- |
| during reset (two rising edges) | 0–2 ms | 0 |
| X1 (just after the 3rd rising edge) | 2.75 ms | 1 |
| X2 (just after the 8th rising edge) | 7.75 ms | 6 |

- The spacing ΔX (delta X) between X1 and X2 is 5.000 ms. In those 5 clock periods `q` went up by 5, from 1 to 6
- Of the 8 rising edges, the 6 outside the reset move `q` from 0 to 6

## Verification by simulation

The `counter4` and the testbench of the text were built and run again as they are with Verilator 5.042 (`sim/01-testbench.v`, `sim/01-testbench-tb.cpp`).
`verilator --lint-only -Wall` passed with no warnings.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| number of output lines | 1 heading line + 17 lines | same | Agrees |
| q during reset (two rising edges) | 0 | 0 | Agrees |
| q at the 3rd rising edge (line 6) | 1 | 1 | Agrees |
| q at the 8th rising edge (position of X2) | 6 | 6 | Agrees |
| clk, rst_n, q of each line | 17 lines of the text | all lines match | Agrees |
| pattern of Fig. 2 (q0–q3) | made from the table | matches each bit of the run | Agrees |

## Sources

Original work. The use of Verilator from C++ follows the examples in the [Verilator manual](https://veripool.org/guide/latest/).
