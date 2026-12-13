---
book: fpga
chapter: 3
id: 3-13
title: Comparing with a reference model — a C++ model and the RTL
tier: 200
source: 自作
board: —
device: SIM
ja: 9b756435d77da3f10475f4d8572e7c4964f7bd8d
---

# 3-13 Comparing with a reference model — a C++ model and the RTL

The reference model of 3-3 only "added 1", so it could be compared with the circuit step by step, one clock at a time.
That does not work for a circuit that takes many clocks to produce an answer. The circuit repeats subtraction many times to reach the answer,
but the C++ reference model `std::gcd` returns the answer in one line. The steps along the way are completely different.

So **compare not along the way but when the answer comes out**. In this exercise, a circuit that finds the greatest common divisor (GCD) of two 8-bit numbers by subtraction
is compared with C++ `std::gcd` for all 65,536 pairs. A "limit on the waiting time" is also added to catch mistakes that make the circuit hang.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).

## Overview

- RTL (Register Transfer Level) is Verilog that describes a circuit as flip-flops and the computation between them. What is synthesized and put on the FPGA is RTL
- A **reference model** is a separate implementation of the same job, written without caring about speed or ease of building. Choose something whose correctness can be trusted, such as a C++ standard function
- The unit of comparison is called a **transaction**. Here "pass a and b → the answer y comes back" is one transaction.
  How many clocks the circuit took does not matter; compare `y` when `done` becomes 1
- If the circuit hangs and never gives `done`, the testbench waits forever. **Set a limit on the waiting time**, and when it is exceeded, count it as a failure and move on
- Two 8-bit inputs make 65,536 pairs, all of which can be tried (the 16-bit input row in the table of 3-4)

## Flow diagram

Fig. 1 is the flow of one transaction.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/plantuml/13-ref-model.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
title Fig. 1 One transaction: pass with start, wait for done, compare with std::gcd

start
:set a_in and b_in, one clock with start = 1;
:start = 0;
while (done is 0 and 600 clocks not reached?) is (wait)
  :one clock;
endwhile
if (done never came?) then (yes)
  :count as "does not finish", reset and go to the next;
elseif (y differs from std::gcd(a, b)?) then (yes)
  :count the mismatch (print the first 3);
else (agrees)
endif
:remember the largest number of clocks taken;
stop
@enduml
```

</details>

## Verilog

The whole thing is in `sim/13-ref-model.v`. The heart of the computation is the part below, which runs the Euclidean algorithm with subtraction instead of division.

```verilog
// gcd8.v (the computation)
end else if (busy) begin
    if (b == 8'd0) begin          // finished. The answer is a
        y    <= a;
        done <= 1'b1;
        busy <= 1'b0;
    end else if (a >= b) begin    // subtract the smaller from the larger
        a <= a - b;
    end else begin                // if a < b, swap them
        a <= b;
        b <= a;
    end
end
```

- At the clock with `start && !busy`, `a_in` and `b_in` are taken into `a` and `b`, and `busy` becomes 1
- Once per clock it either subtracts or swaps. When `b` becomes 0, `a` is the answer, and `done` is 1 for just one clock
- Pairs that include 0 also work. gcd(a, 0) is a, gcd(0, b) is b after the swap, and gcd(0, 0) is 0, the same convention as `std::gcd`

A wrong circuit was also prepared: `>=` written as `>`.

```text
-                end else if (a >= b) begin
+                end else if (a > b) begin
```

## Testbench

The whole thing is in `sim/13-ref-model-tb.cpp`. The transaction part is shown.

```cpp
// tb_gcd.cpp (excerpt)
for (int a = 0; a < 256; a++) {
    for (int b = 0; b < 256; b++) {
        top.a_in = a;
        top.b_in = b;
        top.start = 1;
        tick();                               // one clock (rising and falling edge)
        top.start = 0;
        int n = 0;                            // clocks from the one after start until done
        while (!top.done && n < limit) {      // limit = 600
            tick();
            n++;
        }
        const int expected = std::gcd(a, b);  // reference model
        if (!top.done || top.y != expected) {
            errors++;                         // print the first 3, reset, and go to the next
        }
        // when done came, remember the largest n and its pair
        tick();                               // bring done down
    }
}
```

- The limit of 600 is more than twice the longest transaction of the correct circuit (259 clocks, in the result below)
- When the circuit hangs, `rst_n` is set to 0 for one clock so that the next pair can start
- The transaction for 12 and 18 is written to `trace.txt`. It was used for Fig. 2

## Run it

```bash
# bash on WSL2
verilator --lint-only -Wall gcd8.v
verilator -Wall --cc --exe --build gcd8.v tb_gcd.cpp
./obj_dir/Vgcd8 ; echo "exit code $?"
```

Lint passed with no warnings (except `DECLFILENAME` for the file name). The result for the correct circuit was as follows. The exit code was 0.

```text
65536 pairs, 0 mismatches. Longest is gcd(254, 255) at 259 clocks. 1840308 clocks in all
```

- For all 65,536 pairs, the circuit's answer agreed with `std::gcd`
- The longest is gcd(254, 255). For two numbers that differ by 1, the subtraction goes on for a long time, decreasing by only 1 each time
- All 1.84 million clocks took 0.07 seconds on this PC (WSL2)

### Finding a circuit that hangs

In the circuit written with `>`, once `a` and `b` become equal, it keeps swapping without subtracting and never finishes.

```text
NG: gcd(1, 1) did not finish after waiting 600 clocks
NG: gcd(1, 2) did not finish after waiting 600 clocks
NG: gcd(1, 3) did not finish after waiting 600 clocks
65536 pairs, 65025 mismatches. Longest is gcd(0, 1) at 2 clocks. 39211865 clocks in all
```

The exit code was 1. Of the 65,536 pairs, only the 511 pairs where a or b is 0 (256 + 256 − 1) finished.
Every pair without a 0 always passes through a point where a and b are equal during the subtraction (at the end both are the gcd), so all of them hang.
Without the limit, the testbench would sit at gcd(1, 1) saying nothing. With the limit, it went through all of them in about 1.3 seconds.

## Instrument settings

Nothing is built, so no instrument is used. The transaction that computed gcd(12, 18) with the correct circuit is drawn from `trace.txt` in Fig. 2, in the same form as a logic analyzer screen.
It is not a waveform measured on hardware. One clock is treated as 1 µs, and the rising edge that took `start` is placed at 1 µs.
The 1 at the start of `y` is the answer of the previous transaction, gcd(12, 17), still remaining. Cursor X1 is placed in the middle of the time `done` is 1 (8.5 µs).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/logic/13-ref-model.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 gcd(12, 18). done after 7 clocks, y is 6
device: generic
window: 10us
axis: us
signals:
  clk: clock 1MHz
  start: edges 0us=0 0.5us=1 1.5us=0
  busy: edges 0us=0 1us=1 8us=0
  done: edges 0us=0 8us=1 9us=0
  y0: edges 0us=1 8us=0
  y1: edges 0us=0 8us=1
  y2: edges 0us=0 8us=1
  y3: low
  y4: low
  y5: low
  y6: low
  y7: low
buses:
  y: y7..y0 dec
cursors: [8.5us]
```

</details>

Fig. 2 is one transaction: `done` comes 7 clocks after `start`, with y = 6.

## Values to check

The steps inside gcd(12, 18). a and b are values inside the circuit and are not shown in Fig. 2 (they are values traced through the Verilog procedure).

| Rising edge after start | Action | a, b (after the rising edge) |
| --- | --- | --- |
| 0 (1 µs, takes start) | load | 12, 18 |
| 1 (2 µs) | a < b, so swap | 18, 12 |
| 2 (3 µs) | subtract | 6, 12 |
| 3 (4 µs) | swap | 12, 6 |
| 4 (5 µs) | subtract | 6, 6 |
| 5 (6 µs) | subtract (a = b, so `>=` subtracts) | 0, 6 |
| 6 (7 µs) | swap | 6, 0 |
| 7 (8 µs, just before X1) | b = 0, so finished. y = 6, done = 1 | 6, 0 |

| Circuit | Mismatches | Longest transaction | Total clocks |
| --- | --- | --- | --- |
| correct (`>=`) | 0 / 65,536 pairs | gcd(254, 255) at 259 clocks | 1,840,308 |
| wrong (`>`) | 65,025 (all "does not finish") | gcd(0, 1) at 2 clocks | 39,211,865 |

- The fifth row is where the mistake branches off. The `>` circuit goes to a swap at a = b = 6 and keeps going round at 6, 6
- The testbench's `n` counts from the rising edge after the one that took start, so gcd(12, 18) is 7 clocks (the 7 µs width of busy in Fig. 2)

## Verification by simulation

`sim/13-ref-model.v` and `sim/13-ref-model-bad.v` were each run again with `sim/13-ref-model-tb.cpp` in Verilator 5.042.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| Correct circuit | 0 mismatches, longest gcd(254, 255) at 259 clocks, 1,840,308 clocks in all, exit code 0 | same | Agrees |
| Wrong circuit | first NG at gcd(1, 1), 65,025 mismatches, exit code 1 | same | Agrees |
| Count for the wrong circuit | 65,536 − 511 = 65,025 | same | Agrees |
| gcd(12, 18) | done after 7 clocks, y = 6 | done = 1 at n = 7 in `trace.txt`, y = 6 | Agrees |
| Fig. 2 | busy 1–8 µs, done 8–9 µs, y = 6 | agrees with the cursor reading of `check` | Agrees |
| Speed | correct circuit 0.07 seconds, wrong circuit 1.3 seconds | 0.069 seconds, 1.265 seconds (real of `time`) | Agrees |

## Sources

Original work. The subtraction form of the algorithm is the original form of the Euclidean algorithm. `std::gcd` is a function of `<numeric>` in C++17.

See also: [Euclidean algorithm (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E3%83%A6%E3%83%BC%E3%82%AF%E3%83%AA%E3%83%83%E3%83%89%E3%81%AE%E4%BA%92%E9%99%A4%E6%B3%95), [Verilator manual](https://www.verilator.org/guide/latest/)
