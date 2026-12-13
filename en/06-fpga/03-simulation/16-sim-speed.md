---
book: fpga
chapter: 3
id: 3-16
title: Measuring simulation speed — how many clocks per second
tier: 200
source: 自作
board: —
device: SIM
ja: 7a5f6c49debced1aa4fc0a7a7b0e69205ef14781
---

# 3-16 Measuring simulation speed — how many clocks per second

The test of 65,536 pairs in 3-13 ran 1.84 million clocks in 0.07 seconds. As circuits grow, the same test comes to take minutes or hours.
To decide how far tests can be extended, you need to know **how many clocks per second the simulator can run**.
This number also connects directly to the speed at which the Soft-FPGA (Chapter 5) runs circuits inside the Pico 2.

In this exercise, circuits with from 1 to 1,024 32-bit counters side by side are built, and the clocks per second are measured in Verilator and Icarus Verilog.
How much slower it gets when waveforms are written is also measured.

This exercise is not built, so it has no wiring diagram and no Analog Discovery 3. It runs only inside the PC (`device: SIM`).
It measures a single number, speed, and does not look at waveforms that change over time, so it has no logic analyzer figure either (a graph instead).

## Overview

- **Speed = clocks run ÷ time taken**. The unit is "clocks/second", which can be compared with the frequency (Hz) of a real circuit
- The time is measured inside the C++ testbench with `std::chrono::steady_clock`. The time Verilator takes to build (compile) is not included
- Icarus Verilog is measured from outside with `time`. A run of only a few clocks took 0.00 seconds, so the startup time can be ignored
- The size of the circuit is changed by N, the number of 32-bit counters. The XOR of all outputs is gathered into one output so that no counter is removed by optimization
- The measured numbers are **numbers for this PC** (Intel Core Ultra 9 285K, Ubuntu on WSL2, 1 thread). A different PC gives different numbers. Compare only numbers from the same PC

## Verilog

The whole thing is in `sim/16-speed.v`. N counters are placed side by side with `generate`.

```verilog
// speed_top.v (excerpt)
generate
    for (i = 0; i < N; i = i + 1) begin : g
        reg [31:0] cnt;
        always @(posedge clk) begin
            if (!rst_n) cnt <= 32'd0;
            else        cnt <= cnt + (2 * i + 1);   // each counter adds a different number
        end
        assign q[i] = cnt;
    end
endgenerate
// a chain x[i + 1] = x[i] ^ q[i] gathers the XOR of everything into out
```

Verilator lint (`-Wall`, N = 1 and 16) gave no warnings other than `DECLFILENAME` for the file name.
N = 4,096 could not be built because Verilator said it exceeded the loop-unrolling limit (3,075), so N goes up to 1,024.

## Testbench

The whole thing is in `sim/16-speed-tb.cpp` (Verilator) and `sim/16-speed-tb.v` (Icarus). The measuring part of the C++ is shown.

```cpp
// tb_speed.cpp (excerpt)
const auto t0 = std::chrono::steady_clock::now();
for (long c = 0; c < n; c++) {
    if (c == 2) top.rst_n = 1;
    top.clk = 1;
    top.eval();
    top.clk = 0;
    top.eval();
}
const auto t1 = std::chrono::steady_clock::now();
const double sec = std::chrono::duration<double>(t1 - t0).count();
std::printf("%ld clocks, %.3f s, %.3g clocks/s, out=0x%08x\n", n, sec, n / sec, top.out);
```

- Built with `--trace` and `-CFLAGS -DTRACE`, it writes to the VCD at every toggle (`vcd.dump()`). This measures how much slower the writing makes it
- `out` is printed at the end. Running N = 1 for 10 million clocks gives `out = 0x0098967e` (= 9,999,998), confirming that it counted all clocks except the 2 of the reset

## Run it

```bash
# bash on WSL2
for N in 1 16 256 1024; do
  verilator -Wall --cc --exe --build --top-module speed_top -GN=$N -Mdir obj$N speed_top.v tb_speed.cpp
  ./obj$N/Vspeed_top 10000000
done
verilator -Wall --cc --exe --build --trace -CFLAGS -DTRACE --top-module speed_top -GN=16 -Mdir objtr speed_top.v tb_speed.cpp
./objtr/Vspeed_top 1000000
iverilog -g2012 -DN=16 -o i16.vvp speed_top.v tb_speed.v && time vvp -n i16.vvp +n=200000
```

Verilator 5.042 ran 10 million clocks each time, 3 times each. The output for N = 1 is as follows.

```text
10000000 clocks, 0.318 s, 3.15e+07 clocks/s, out=0x0098967e
```

Icarus Verilog 12.0 is slow, so the number of clocks was reduced so that each run finishes in a few seconds to a dozen or so seconds (2 million for N = 1, 200,000 for 16, 2,000 for 256 and 200 for 1,024), and each was run twice.

## Values to check

| N (number of counters) | Verilator (clocks/second) | Icarus Verilog (clocks/second) | Verilator speed relative to Icarus |
| --- | --- | --- | --- |
| 1 | 3.15 × 10<sup>7</sup> (0.316–0.318 seconds) | 1.96 × 10<sup>6</sup> (1.02–1.03 seconds) | about 16 times |
| 16 | 3.0 × 10<sup>7</sup> (0.329–0.335 seconds) | 5.2 × 10<sup>4</sup> (3.79–3.83 seconds) | about 580 times |
| 256 | 1.0 × 10<sup>7</sup> (0.996–1.006 seconds) | 160–240 (8.19–12.79 seconds) | 40,000 to 60,000 times |
| 1,024 | 2.8 × 10<sup>6</sup> (3.53–3.59 seconds) | about 17 (11.80–12.13 seconds) | about 160,000 times |

| Waveforms (N = 16, 1 million clocks) | Speed | VCD size |
| --- | --- | --- |
| not written | 3.0 × 10<sup>7</sup> clocks/second | — |
| written to a VCD (`--trace`) | 1.2–1.5 × 10<sup>6</sup> clocks/second (0.66–0.82 seconds) | 1,748,640,448 bytes (about 1.7 GB) |

Fig. 1 is the speeds of the table above on a logarithmic graph (for Icarus at 256, the middle of the two runs, 200, is used). ● marks the measured points, joined by lines. The horizontal dashed line is the 27 MHz oscillator of the Tang Nano 9K.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/03-simulation/graph/16-sim-speed.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 1 Size vs simulation speed (this PC, 1 thread)
x: Number of counters pcs log 1..1024
y: Speed Hz log 10..100M
lines:
  Verilator Hz:
    - 1 31.5M: 31.5 MHz
    - 16 30M: 30 MHz
    - 256 10M: 10 MHz
    - 1024 2.8M: 2.8 MHz
  Icarus Verilog Hz:
    - 1 1.96M: 1.96 MHz
    - 16 52k: 52 kHz
    - 256 200: 200 Hz
    - 1024 17: 17 Hz
notes:
  - level 27MHz
```

</details>

- Verilator barely changed between N = 1 and 16, running about 30 million clocks per second. The cost of calling `eval()` is larger than the computation for one clock.
  As N grows to 256 and 1,024, it slows down roughly in proportion to the circuit size (from 256 to 1,024, 3.5 times the time for 4 times the circuit)
- Verilator with N = 1 ran in the same order of magnitude as the clock of a real Tang Nano 9K (the 27 MHz oscillator). As the circuit grows, it becomes several orders of magnitude slower than the real thing
- Icarus became tens to hundreds of times slower each time N grew 16 times. Icarus recomputes the places that use a value every time the value changes (event-driven).
  This circuit chains the XORs, so every time one counter changes, the rest of the chain is recomputed. Every counter changes every clock, so the work grows faster than N
- Verilator decides which expressions to compute when it builds the model, and computes all of them once every clock. It is hardly affected by how values change
- Writing all waveforms made N = 16 about 20 times slower and produced 1.7 GB for 1 million clocks. Run long tests without waveforms, and rerun only the failing part with waveforms
  (if the seed of 3-9 or the pair of 3-13 is printed, just that part can be reproduced)

In 5-5 and 5-6, the same thing is measured on the Soft-FPGA of the Pico 2. The single-thread PC numbers are the baseline for comparison there.

## Verification by simulation

`sim/16-speed.v` was run again as above with `sim/16-speed-tb.cpp` and `sim/16-speed-tb.v` in Verilator 5.042 and Icarus Verilog 12.0.
The values in the graph are the measured values of this table, rounded.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| Verilator N = 1, 16, 256, 1,024 | 3.15e7, 3.0e7, 1.0e7, 2.8e6 clocks/second | 3 printed runs (3.15–3.16e7, 2.99–3.04e7, 9.94e6–1e7, 2.79–2.84e6) | Agrees |
| out for N = 1 | 0x0098967e | same (all 3 runs) | Agrees |
| Verilator with waveforms | 1.2–1.5e6 clocks/second, VCD 1,748,640,448 bytes | 1.22e6, 1.52e6, 1.52e6, size from `ls -l` | Agrees |
| Icarus N = 1, 16, 256, 1,024 | 1.02–1.03, 3.79–3.83, 8.19–12.79, 11.80–12.13 seconds | same (elapsed time of `time`) | Agrees |
| Icarus startup | 0.00 seconds for 1 clock | same | Agrees |
| N = 4,096 | cannot be built in Verilator (unrolling limit) | `Loop unrolling took too long ... --unroll-count above 3075` | Agrees |

## Sources

Original work. The speed numbers are values measured on this PC, not numbers that are the same on every PC.

See also: [Verilator manual](https://www.verilator.org/guide/latest/), [Icarus Verilog documentation](https://steveicarus.github.io/iverilog/), [Discrete-event simulation (Wikipedia)](https://en.wikipedia.org/wiki/Discrete-event_simulation)
