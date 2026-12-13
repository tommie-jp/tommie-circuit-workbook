---
book: fpga
chapter: 3
id: 3-3
title: Comparing with expected values — a testbench that reports pass or fail itself
tier: 50
source: 自作
board: —
device: SIM
ja: 4b4a03e1a2035e975b36d04ccc49af041827d665
---

# 3-3 Comparing with expected values — a testbench that reports pass or fail itself

The testbench of 3-1 only printed the values as a table; a person looked at the table and decided whether they were right.
Following the table by eye every time the circuit changes does not last. In this exercise the testbench is rebuilt so that it computes the expected values separately in C++,
compares them with the circuit outputs, reports PASS when they agree and FAIL when they do not, and passes the result on as its exit code.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).

## Overview

- Make the "right answer" by a method separate from the circuit. This is called a **reference model**. Here the reference model only increments one C++ variable
- At each rising clock edge, compare the circuit output `q` with the reference model's `expected`
- Count the mismatches, and at the end finish with `return 0;` if the count is 0 and `return 1;` if not.
  Exit code 0 means success and anything else means failure: a convention that the shell and CI understand as it is
- Printing every mismatch would fill the screen and become unreadable, so only the first 3 are shown
- Checking by looking at waveforms has to be redone every time the circuit changes, and things get missed. A testbench that reports pass or fail itself only needs to be run after each change

## Flow diagram

Fig. 1 is the flow of this testbench.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/plantuml/03-self-check.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"

start
:set rst_n = 0, clk = 0 and eval;
repeat :one clock;
  :advance the expected value with the reference model;
  :set clk = 1 and eval;
  if (q differs from the expected value?) then (yes)
    :count the mismatch (show the first 3);
  endif
  :set clk = 0 and eval;
repeat while (fewer than 24 clocks?) is (yes)
if (0 mismatches?) then (yes)
  :print PASS, exit code 0;
else (no)
  :print FAIL, exit code 1;
endif
stop
@enduml
```

</details>

## Verilog

The device under test is the same `counter4` as in 3-1.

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
// tb_check.cpp
#include <cstdio>
#include "Vcounter4.h"

int main() {
    Vcounter4 top;
    FILE* wave = std::fopen("wave.txt", "w");      // a table in place of a waveform (used for the figure)
    std::fprintf(wave, "# clk rst_n q exp\n");
    int expected = 0;      // the expected value is counted separately in C++ (reference model)
    int errors = 0;
    top.clk = 0;
    top.rst_n = 0;
    top.eval();

    for (int cycle = 0; cycle < 24; cycle++) {
        if (cycle == 2) top.rst_n = 1;             // reset for 2 clocks
        // rising edge. Advance the expected value using the rst_n the DUT sees at this edge
        expected = top.rst_n ? (expected + 1) & 0xF : 0;
        top.clk = 1;
        top.eval();
        std::fprintf(wave, "%x %x %x %x\n", top.clk, top.rst_n, top.q, expected);
        if (top.q != expected) {
            errors++;
            if (errors <= 3) {
                std::printf("NG: clock %d q=%d, expected %d\n", cycle, top.q, expected);
            }
        }
        top.clk = 0;                               // falling edge
        top.eval();
        std::fprintf(wave, "%x %x %x %x\n", top.clk, top.rst_n, top.q, expected);
    }
    std::fclose(wave);
    if (errors == 0) {
        std::printf("PASS: 0 mismatches in 24 clocks\n");
        return 0;
    }
    std::printf("FAIL: %d mismatches in 24 clocks\n", errors);
    return 1;
}
```

- The expected value is advanced by looking at `top.rst_n` just before the rising edge. During reset it is 0; otherwise add 1 and wrap to 4 bits with `& 0xF`.
  It uses the same value the circuit sees, so no mismatch appears even in the pass that releases the reset (`cycle == 2`)
- The comparison comes after the `eval()` of the rising edge. That is the only time `q` changes
- 24 clocks is longer than 16, so it also tests where `q` goes from 15 back to 0. An overflow mistake is not found unless the counter goes around at least once
- `wave.txt` gets `clk`, `rst_n`, `q` and `expected` at every inversion. It was used for the next figure

## Run it

```bash
# bash on WSL2
verilator --lint-only -Wall counter4.v
verilator -Wall --cc --exe --build counter4.v tb_check.cpp
./obj_dir/Vcounter4 ; echo "exit code $?"
```

Run with the correct `counter4`, it printed the following.

```text
PASS: 0 mismatches in 24 clocks
```

The exit code was 0.

Next, prepare a deliberately wrong `counter4`. It miscounts: it returns to 0 where it should reach 10.

```text
-        else        q <= q + 4'd1;
+        else        q <= (q == 4'd9) ? 4'd0 : q + 4'd1;
```

Run with the same testbench, it printed the following.

```text
NG: clock 11 q=0, expected 10
NG: clock 12 q=1, expected 11
NG: clock 13 q=2, expected 12
FAIL: 13 mismatches in 24 clocks
```

The exit code was 1. It says that at clock 11 (the 10th rising edge after the reset is released), where it should count 10, `q` was 0 (10 expected).
The mismatch continues to the end, giving 13 mismatches at clocks 11–23.
Without following the waveform by eye, you know at which clock the mismatch happened.

## Instrument settings

This exercise is not built, so no instrument is used. From the `wave.txt` of the wrong `counter4`, clocks 8–14 are drawn in Fig. 2 in the same form as a logic analyzer screen.
It is not a measured waveform but a calculated figure made from the run, with one inversion taken as 0.5 ms.
The cursor is in the middle of the high after the rising edge of clock 11 (3.0 ms on the figure).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/logic/03-self-check.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 Wrong counter4, q vs exp (clocks 8–14)
device: generic
window: 7ms
signals:
  clk: pattern 10101010101010 bit 0.5ms
  rst_n: pattern 11111111111111 bit 0.5ms
  q0: pattern 11001100110011 bit 0.5ms
  q1: pattern 11000000001111 bit 0.5ms
  q2: pattern 11000000000000 bit 0.5ms
  q3: pattern 00111100000000 bit 0.5ms
  exp0: pattern 11001100110011 bit 0.5ms
  exp1: pattern 11000011110000 bit 0.5ms
  exp2: pattern 11000000001111 bit 0.5ms
  exp3: pattern 00111111111111 bit 0.5ms
buses:
  q: q3 q2 q1 q0 dec
  exp: exp3 exp2 exp1 exp0 dec
cursors: [3.25ms]
```

</details>

## Values to check

| Where | q | expected |
| --- | --- | --- |
| after the rising edge of clock 10 | 9 | 9 |
| after the rising edge of clock 11 (cursor) | 0 | 10 |
| after the rising edge of clock 12 | 1 | 11 |

- With the correct circuit, `q` and `expected` agree at every clock: PASS, exit code 0
- With the wrong circuit, they differ from clock 11: FAIL, exit code 1
- The mismatch count (13) is set by this miscount combined with 24 clocks; it changes when the circuit changes

## Verification by simulation

Both the correct `counter4` and the deliberately wrong `counter4` were run again with Verilator 5.042
(`sim/01-testbench.v`, `sim/03-self-check-bad.v`, `sim/03-self-check-tb.cpp`).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| correct circuit | PASS, 0 mismatches, exit code 0 | same | Agrees |
| first NG of the wrong circuit | clock 11, q=0, 10 expected | same | Agrees |
| mismatch count of the wrong circuit | 13, exit code 1 | 13, exit code 1 | Agrees |
| q and exp in Fig. 2 (clocks 8–14) | table of values to check | matches each bit read from `wave.txt` | Agrees |

## Sources

Original work.

See also: [Icarus Verilog documentation](https://steveicarus.github.io/iverilog/), [Verilog (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/Verilog)
