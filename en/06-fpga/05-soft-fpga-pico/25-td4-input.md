---
book: fpga
chapter: 5
id: 5-25
title: Using the input on the TD4 — add 1 to the DIP switch value and show it on the LEDs
tier: 100
source: Soft-FPGA-TD4 (tommie-jp) の TD4.v。元は asfdrwe の simpleTD4 (MIT)
board: BB
device: PICO
ja: 288f598c97b5ca9403f94e81f9a3e497b1685507
---

# 5-25 Using the input on the TD4 — add 1 to the DIP switch value and show it on the LEDs

> [!WARNING]
> **This exercise has not been built on hardware.** The build up to the `.uf2` was checked, but it has not been written and run.
> The LED values in "Values to check" were obtained by running the same `TD4.v` with Verilator on a PC, not measured on hardware.

This exercise has no schematic, wiring diagram or Logic figure. It uses the same board as 5-8 as it is and changes only the ROM program. For the figures, see Fig. 1 to Fig. 3 of 5-8 (5-5).

The TD4 program run in 5-8 (program A) did not use the input port.
In this exercise the ROM program is changed to read the 4 bits of the DIP switch with `IN A`, add 1 and show it on the LEDs (program B).
The instruction table and `TD4.v` are from 5-8, and `td4_58.cpp` and the working folder also stay as in 5-8.

## Program B

To change to a program that uses the input, replace the 16 lines inside the `initial` of `TD4.v` of 5-8 with the following, and start again from `verilate.sh`.

```verilog
        rom[4'b0000] = 8'b0010_0000; // IN  A        A <- DIP switch
        rom[4'b0001] = 8'b0000_0001; // ADD A,0001   A <- A + 1
        rom[4'b0010] = 8'b0100_0000; // MOV B,A      B <- A
        rom[4'b0011] = 8'b1001_0000; // OUT B        LED <- B
        rom[4'b0100] = 8'b1111_0000; // JMP 0000
        rom[4'b0101] = 8'b0000_0000;
        rom[4'b0110] = 8'b0000_0000;
        rom[4'b0111] = 8'b0000_0000;
        rom[4'b1000] = 8'b0000_0000;
        rom[4'b1001] = 8'b0000_0000;
        rom[4'b1010] = 8'b0000_0000;
        rom[4'b1011] = 8'b0000_0000;
        rom[4'b1100] = 8'b0000_0000;
        rom[4'b1101] = 8'b0000_0000;
        rom[4'b1110] = 8'b0000_0000;
        rom[4'b1111] = 8'b0000_0000;
```

The TD4 has no instruction that puts A straight out to OUT, so `MOV B,A` moves it to B and `OUT B` puts it out. One round is 5 instructions (0.5 s).
The modified `TD4.v` also passed lint with 0 warnings and built up to a `.uf2` for the Pico 2.

The build was checked to pass in the folder shared with 5-5. **It has not been run on hardware.**

## Instrument settings

As in the table of 5-8 (watch CLK on DIO0 and OUT on DIO2–DIO5 with Logic). To see the time from changing the DIP switch until the LEDs change, re-arm the trigger and watch.

## Values to check

The LED values were run with Verilator on a PC. None of them is measured on hardware.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| DIP switch set to 5 (0101) | the LEDs show 6 (0110), from the 4th clock after reset (Verilator value) | it went through the 4 instructions `IN A` → `ADD` → `MOV` → `OUT` |
| DIP switch set to F (1111) | the LEDs show 0 (0000). It overflows 4 bits (Verilator value) | the carry of the addition does not show on the LEDs; it goes into the carry flag |
| Changing the DIP switch | the LEDs change within 0.5 s (calculated value) | one round is 5 instructions = 5 clocks |

In the DIP switch value, switch 1 is the upper bit (bit3). On the breadboard the right end is switch 1. For 5 (0101), turn switches 2 and 4 ON.

## Verification by simulation (including items out of scope)

With the local Verilator 5.042, the contents of the `initial` of `TD4.v` of 5-8 were replaced by the 16 lines of the text and linted, and `td4_58.cpp` was run on a PC with stand-in GPIO and timer
(sim/08-td4-b-rom.txt, sim/08-td4-b-pc.cpp).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`TD4.v` with program B) | 0 warnings | 0 warnings (Verilator 5.042) | Agrees |
| DIP = 5 (0101) | the LEDs show 6, from the 4th clock after reset | 6 from the 4th clock | Agrees |
| DIP = F (1111) | the LEDs show 0 | 0 | Agrees |
| One round | 5 instructions = 5 clocks | `JMP 0000` is the 5th (ROM addresses 0–4) | Agrees |

### Verification with the emulator (picoemu)

A `.uf2` rebuilt with `TD4.v` changed to program B (`td4_58_b`) was loaded into the same picoemu as [5-2](02-counter-led.md#verification-with-the-emulator-picoemu), and the DIP switch was given with `-script` (in ms steps).
The check is `python3 sim/picoemu-check.py --picoemu ./picoemu --uf2 <folder with the .uf2 files> 5-25`. Real time is out of scope (as in 5-2).

| Item | Value in the text | picoemu result | Verdict |
| --- | --- | --- | --- |
| DIP = 5 (0101) | the LEDs show 6, from the 4th clock after reset | 6 from the 5th rising edge (the 1st is the reset) | Agrees |
| Changing the DIP to F | becomes 0, changes within 0.5 s | changed at 1 530 ms, it is 0 after 420 ms | Agrees |

What could not be checked:

- The actual time from changing the DIP switch until the LEDs change (hardware)

## Sources

- [Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4) — `verilator-TD4/TD4.v` and `main.cpp` (how the DIP switch is read)
- [simpleTD4](https://github.com/asfdrwe/simpleTD4) (asfdrwe, MIT) — the origin of `TD4.v`. The instructions are explained in `TD4_details_jp.md` of the same repository
- TD4 itself is the CPU of Iku Watanami, "CPU no Tsukurikata" (How to Build a CPU; Mainichi Communications, 2003)
