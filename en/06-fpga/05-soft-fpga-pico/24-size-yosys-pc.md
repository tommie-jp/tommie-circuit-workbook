---
book: fpga
chapter: 5
id: 5-24
title: Counting circuit size — yosys synthesis and one clock run on a PC
tier: 100
source: 自作
board: —
device: SIM
ja: 48b55514501319d26d75e6b03bf845abd82e8407
---

# 5-24 Counting circuit size — yosys synthesis and one clock run on a PC

> [!WARNING]
> **The numbers in this exercise are reference values obtained on a PC, not Pico 2 values.** One clock on the Pico 2 is measured and written in 5-6 (not yet measured).

This exercise has no wiring diagram and no Analog Discovery 3 or Logic figure. It only synthesizes and computes on a PC, and nothing is built.

In 5-6, five circuits are put into the same Pico 2 program, selected with the DIP switch, and the lengths of one clock are compared.
In this exercise the size of those five circuits is counted with yosys, and the length of one clock run on a PC is listed as a reference value.
The circuits (`counter.v` from 2-4, `blink.v` from 2-7, `TD4.v` from 5-8, `many.v` from 5-6) are used as they are.

## Circuit size and PC reference values

The size was counted with `synth_gowin` of yosys 0.70+16 (for the FPGA of the Tang Nano 9K). The PC value is the same Verilog turned into C++ with Verilator 5.048 (`-O3`, `sfa-dev`),
built with g++ (`-O2`) and run on a PC (Intel Core Ultra 9 285K): the mean of the two `eval()` calls, on the rising and the falling edge.

| Circuit | FF | LUT, MUX | Adder stages (ALU) | One clock on the PC (reference) |
| --- | --- | --- | --- | --- |
| 8-bit counter | 8 | 1 | 8 | about 29 ns |
| 32-bit counter | 32 | 1 | 32 | about 32 ns |
| TD4 | 12 | 16 | 8 | about 31 ns |
| `blink` (CLK_HZ = 1000) | 10 | 14 | 9 | about 29 ns |
| `many` (N = 16) | — | — | — | about 30 ns |
| `many` (N = 256) | 8192 (calculated: 32 × 256) | — | — | about 1290 ns |

- The PC values were measured 3 times each (20 million clocks each; 1 million clocks for N = 256). The spread was about 1–2 ns
- **The four small circuits hardly differed on the PC.** The overhead of calling `eval()` itself is large, and the circuit computation is thought to be hidden behind it.
  The 8-bit and the 32-bit counter both take a single addition on a 32-bit CPU
- `TD4.v` of the TD4 has 17 bits of registers, but synthesis gave 12 FFs. The ROM contents are fixed, so part of them is thought to have been removed by synthesis (which ones were removed was not checked)
- `many` took over 40 times longer per clock going from N = 16 to 256. As the circuit grows, the amount of computation shows up directly in one clock
- `many` (N = 256) was not synthesized with yosys. The number of FFs was counted from the Verilog

The Pico 2 CPU (Cortex-M33, 150 MHz by default) differs from the PC in both speed and design, so **the ratios of the PC values are not necessarily the ratios on the Pico 2**. The Pico 2 values are measured and written in 5-6.

## Values to check

The table above is the values to check for this exercise (the yosys counts and the reference values run on a PC). They are not Pico 2 values.

- For the four small circuits, one clock on the PC is about 29–32 ns, with hardly any difference
- `many` goes from about 30 ns at N = 16 to about 1290 ns at N = 256, over 40 times

## Verification by simulation (including items out of scope)

Checked with yosys 0.70+16 (`synth_gowin`), Verilator 5.048 (`sfa-dev`, `-O3`) and g++ (`-O2`).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| 8-bit counter FF / LUT, MUX / ALU | 8 / 1 / 8 | DFFR 8, ALU 8, LUT1 1 | Agrees |
| 32-bit counter | 32 / 1 / 32 | DFFR 32, ALU 32, LUT1 1 | Agrees |
| TD4 | 12 / 16 / 8 | FF 12 (DFFC 4 + DFFCE 8), LUT 16 (LUT1 2 + LUT2 2 + LUT3 7 + LUT4 5), MUX2 0, ALU 8 | Agrees |
| `blink` (CLK_HZ = 1000) | 10 / 14 / 9 | FF 10 (DFFR 9 + DFFRE 1), LUT 10 + MUX2 4 = 14, ALU 9 | Agrees |
| FF of `many` (N = 256) | 8192 (calculated: 32 × 256) | as calculated (not synthesized with yosys) | Agrees as a calculated value |
| `many` (N = 16) | "—" in the table | for reference: FF 497, ALU 497, LUT 177, MUX2 5 (synthesis removes part of it) | For reference |
| One clock on the PC (mean of 3 runs each) | about 29, 32, 31, 29, 30, 1290 ns (in the order of the table) | the values run on a Core Ultra 9 285K with Verilator 5.048 (`-O3`) of `sfa-dev` and g++ (`-O2`), written as they are (28.7, 32.4, 31.6, 28.8, 29.6, 1288 ns) | Agrees |

What could not be checked:

- The time for one clock on the Pico 2 (hardware; measured in 5-6)
- Which FFs were removed in the synthesis of the TD4

## Sources

Original work. Synthesis is `synth_gowin` of [Yosys](https://yosyshq.net/yosys/). The TD4 is from [Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4) (originally [simpleTD4](https://github.com/asfdrwe/simpleTD4) by asfdrwe, MIT).
