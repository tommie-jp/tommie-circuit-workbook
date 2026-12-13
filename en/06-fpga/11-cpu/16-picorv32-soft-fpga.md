---
book: fpga
chapter: 11
id: 11-16
title: Running PicoRV32 on the Pico 2 Soft-FPGA — measuring instructions per second
tier: 300
source: 自作 (CPU は YosysHQ の PicoRV32、ISC ライセンス。picorv32.v はこのリポジトリに置かない。ビルドの部品は 5-1 と同じく tommie-jp/Soft-FPGA-Reversi の物。枠と uart_tx は 11-13・7-1)
board: BB
device: PICO
ja: 1ca3ffa51195d6bf2194928edd7a2028fbf09a86
---

# 11-16 Running PicoRV32 on the Pico 2 Soft-FPGA — measuring instructions per second

> [!WARNING]
> **This exercise has not been built on hardware.** The Pico 2 program was built as far as a `.uf2`, and how the pins change was checked in clock counts on an RP2350 emulator (picoemu).
> It has not been flashed and run. The time of one clock and "instructions per second" are **not measured** (the blanks in the table are to be filled in by measuring). The time scale of the figures is a placeholder.

In 11-13 PicoRV32 ran in Verilator on a PC. In this exercise the same frame and the same PicoRV32 run on the **Pico 2 Soft-FPGA** (Chapter 5).
The Pico 2 CPU (Cortex-M33) computes the circuit of a RISC-V CPU one clock at a time. Imitating one CPU circuit and all on top of another CPU is not fast.
How slow it is gets measured as **how many RISC-V instructions it executes per second**.

The measurement is built into the program. A program written in RISC-V machine code toggles an output pin once every fixed number of instructions, and the AD3 Logic reads the pin's period.
The same machine code also runs on a real FPGA in 11-17 and on the real RISC-V CPU inside the Pico 2 in 11-18, measured the same way for comparison.

The circuit is the same breadboard as 5-5 (4 LEDs, DIP switch, AD3) as it is. See [Fig. 1 and Fig. 2 of 5-5](../05-soft-fpga-pico/05-clock-measure.md)
(this exercise only adds a program to the board of an earlier exercise, so the schematic and wiring diagram are not repeated).

## Decisions

| Item | Decision | Reason |
| --- | --- | --- |
| Circuit | the frame of 11-13 (`rv_frame`) and PicoRV32. The Verilog is not changed | the same `.v` on the PC, the Pico 2 and the FPGA |
| RAM contents | held as a list of `initial` assignments (`ram_init.vh`). Define the frame's `RV_RAM_INIT` | the Pico 2 has no files, so `$readmemh` cannot be used (5-26) |
| Program | prints Hello, then keeps toggling output pin 0 every 3004 instructions | the toggle period gives the instruction speed |
| Clock | not fixed (the main loop runs freely) | what we want to measure is the computing time itself (same as 5-5) |
| UART | 16 clocks per bit (`-GCLK_HZ=16 -GBAUD=1`) | the clock frequency is not fixed, so the baud rate can only be "clock ÷ 16". Measure it and then enter it into Logic |
| Pins | GP16 = CLK (DIO0), GP17 = output pin 0 (DIO1), GP18 = TXD (DIO2), GP19 = copy of output pin 0 (DIO3) | the `board.h` of 5-5 as it is. LEDs: GP5 is TXD, GP4 the output pin, GP3 `trap`, GP2 `halt` |
| Power | the Pico 2 makes 3.3 V from the 5 V of the USB. The GPIO is 3.3 V (0-3) | same as 5-5 |

## Program (RISC-V machine code)

`blink.c`:

```c
/* blink.c  prints Hello, then keeps toggling an output pin every fixed number of instructions (11-16)
   blink gets the address as an argument, so the same machine code works wherever it is placed and with any CPU's output pin (11-18) */
#define UART_TX (*(volatile unsigned int *)0xFFFFFFF8u)
#define PIN     ((volatile unsigned int *)0xFFFFFFF4u)

__attribute__((noinline)) void blink(volatile unsigned int *reg, unsigned int mask, unsigned int n)
{
    for (;;) {
        for (unsigned int i = n; i != 0; i--)
            __asm__ volatile ("");      /* keep GCC from removing the empty loop */
        *reg = mask;                    /* the bits written as 1 toggle */
    }
}

int main(void)
{
    const char *s = "Hello, RISC-V!\n";
    while (*s)
        UART_TX = *s++;
    blink(PIN, 1, 1000);
    return 0;
}
```

It is turned into machine code with the same `start.S`, `link.ld` and GCC options as 11-13 (108 bytes). The `blink` part is 6 instructions.

```text
00000014 <blink>:
  14:  00060793  addi  a5,a2,0
  18:  00079663  bne   a5,zero,24 <blink+0x10>
  1c:  00b52023  sw    a1,0(a0)
  20:  ff5ff06f  jal   zero,14 <blink>
  24:  fff78793  addi  a5,a5,-1
  28:  ff1ff06f  jal   zero,18 <blink+0x4>
```

- The inner loop is the 3 instructions `bne`, `addi`, `jal`, run n = 1000 times. One toggle takes 1 (`addi a5,a2,0`) + 3 × 1000 + 1 (`bne` not taken) + 1 (`sw`) + 1 (`jal`) = **3004 instructions**
- The output pin address (0xFFFF_FFF4) follows the rule "the bits written as 1 toggle" (11-13). The program does not need to remember the current value
- The 6 words of `blink` contain no address. Jump targets are differences from PC, and the pin address comes as an argument (a0). These 24 bytes are used as they are in 11-18
- On PicoRV32, `bne` (taken) takes 7 clocks and `addi` and `jal` take 4 clocks (11-13). One toggle is 15 × 1000 + 19 = **15 019 clocks**. 5.0 clocks per instruction

## Pico 2 program

The working folder, `board.h`, `CMakeLists.txt` and the build parts are the same as 5-5 (["Build it" in 5-1](../05-soft-fpga-pico/01-verilator-on-pico.md#build-it)). Add the following.

| File | Contents | Where from |
| --- | --- | --- |
| `rv_frame.v` `rv_cpu.v` | the frame and the PicoRV32 socket | 11-13 (`sim/13-rv-frame.v`, `sim/13-rv-cpu-picorv32.v`) |
| `uart_tx.v` | UART transmitter | 7-1 |
| `picorv32.v` | PicoRV32 | `git clone https://github.com/YosysHQ/picorv32` |
| `ram_init.vh` | RAM contents | `python3 hex2init.py blink.hex ram > ram_init.vh` (`hex2init.py` of 5-26) |
| `lint.vlt` | turns off lint warnings inside PicoRV32 | shown below (`sim/16-rv-pico.vlt`) |
| `rv116.cpp` | the main loop | shown below |

`lint.vlt`:

```text
`verilator_config
// ignore warnings inside the borrowed PicoRV32 (only the frame and socket you wrote are checked with -Wall)
lint_off -file "*picorv32.v"
// only picorv32.v has a `timescale. That notice
lint_off -rule TIMESCALEMOD
```

`verilate.sh` (add the 2-line `verilator` below to the end of the one from 5-5):

```bash
#!/bin/sh
# Turn the Verilog into C++ (type inside the sfa-dev container)
set -e
rm -rf vlinc && cp -r /usr/local/share/verilator/include vlinc   # runtime headers
verilator --cc --no-timing --no-trace -Wall --prefix Vrv_frame --top-module rv_frame \
  -DRV_RAM_INIT -GCLK_HZ=16 -GBAUD=1 --Mdir v_rv_frame lint.vlt rv_frame.v rv_cpu.v uart_tx.v picorv32.v
```

The line to add at the end of `CMakeLists.txt`:

```cmake
add_soft_fpga(rv116 rv116.cpp rv_frame)
```

`rv116.cpp`:

```cpp
// 11-16 run PicoRV32 freely on the Pico 2 Soft-FPGA — measure the clock and the output pin with the AD3
#include "board.h"
#include "Vrv_frame.h"

int main() {
    board_init();
    static Vrv_frame top;

    top.rst = 1;                        // reset for 4 clocks
    for (int i = 0; i < 4; i++) {
        top.clk = 0; top.eval();
        top.clk = 1; top.eval();
    }
    top.rst = 0;

    while (true) {
        gpio_put(PIN_CLK, 1);
        top.clk = 1; top.eval();        // rising edge: PicoRV32 and the frame advance 1 clock
        const unsigned p0 = top.pin & 1u;
        gpio_put(PIN_AUX, p0);          // output pin 0 (toggles every 3004 instructions)
        put_leds((top.halt << 3) | (top.trap << 2) | (p0 << 1) | top.txd);   // bit0 (GP18, GP5) is TXD
        gpio_put(PIN_CLK, 0);
        top.clk = 0; top.eval();        // falling edge
    }
}
```

- The form is the same as `clock55.cpp` of 5-5. One clock is two `eval()`, rising and falling, and the period of the CLK pin is one clock
- With `-DRV_RAM_INIT` the frame reads `ram_init.vh` in place of `$readmemh`. It is 27 lines starting with `ram[0] = 32'h00001137;`, and the remaining words are 0
- The rule of 5-1 is `-Wall` (stop on any warning). Warnings of the borrowed PicoRV32 are turned off with `lint.vlt`, while the frame and socket you wrote stay under `-Wall`
- There is no MicroPython version (it cannot call Verilator's C++; 5-1)

Built from an empty folder with the steps of 5-1, it gave `build/rv116.uf2` (123 392 bytes, text 65 444, bss 2 456 bytes). **It has not been run on hardware.**
It is about 30 KB larger than the 8-bit counter of 5-5 (`clock55.uf2`, 93 696 bytes). The increase is the C++ of PicoRV32 and the frame.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | enable DIO0 (CLK), DIO1 (output pin), DIO2 (TXD). The DIO are 3.3 V, matching the Pico 2 GPIO (0-4) |
| Measure CLK first | sampling 10 MHz, trigger on the rising edge of DIO0. Put the cursors on the next 2 rising edges; ΔX (delta X) is one clock (read as in 5-5) |
| Measure the output pin | sampling 10 kHz, 100 ms/div (1 s window). Trigger on the rising edge of DIO1. Put the cursors on the next 2 rising edges |
| Read TXD | it appears only once, right after the Pico 2 is reset. Trigger on the falling edge of DIO2 (Single). Decode as UART, 8N1, with baud rate "measured CLK frequency ÷ 16" |

## Expected Logic screen

**The time scale of both figures is a placeholder** (drawn with one clock put at 14 µs; not measured). The clock counts were counted in simulation and in picoemu.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/logic/16-picorv32-soft-fpga-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 Pin period 30 038 clocks (assumed scale)
device: ad3
time: 100ms/div
start: -100ms
sample: 10kHz
signals:
  PIN0: dio1 edges -100ms=0 0ms=1 210.266ms=0 420.532ms=1 630.798ms=0 841.064ms=1
cursors: [0ms, 420.532ms]
trigger: PIN0 rising at 0s
```

</details>

- Put the cursors on the next 2 rising edges. ΔX is one period of the output pin, during which the RISC-V executes 3004 × 2 = 6008 instructions
- **Instructions per second = 6008 ÷ ΔX (s)**. With the placeholder values of the figure, 6008 ÷ 0.4205 = about 14 000 instructions/s (a calculation on the placeholder scale, not a measured value)
- ΔX ÷ 30 038 is the average clock. Check that it agrees with the clock read on CLK

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/logic/16-picorv32-soft-fpga-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 TXD after reset (assumed 14 µs per clock)
device: ad3
time: 500us/div
start: -400us
sample: 1MHz
signals:
  TXD: dio2 edges -400us=1 0us=0 896us=1 1120us=0 1568us=1 1792us=0 2016us=1 2268us=0 2492us=1 2716us=0 2940us=1 3164us=0 3612us=1 4060us=0 4284us=1
decode:
  UART: uart TXD baud 4464 8N1 ascii
cursors: [0us, 2268us]
trigger: TXD falling at 0s
```

</details>

- One bit is 16 clocks, one character 10 bits × 16 = 160 clocks. It is 162 clocks to the start bit of the next character (the 2 clocks until the frame returns ready and sending starts; same as 11-13)
- In the figure, the interval ΔX = 2.268 ms between `H` (0x48) and `e` (0x65) is 162 × 14 µs. The baud rate of 4464 bps is 1 ÷ (16 × 14 µs). **Both are placeholder values**; on the hardware they follow from the measured CLK frequency
- The clock is not fixed, so the length of one clock varies a little (5-10). If the decoding comes out garbled, fix the clock with the repeating timer of 5-7 and then read it

## Values to check

The clock and instruction counts were counted in simulation and in picoemu. Times are **not measured** (fill in the blanks by measuring).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| From one toggle of the output pin to the next | 15 019 clocks, 3004 instructions (simulation value; picoemu also gives 15 019 clocks) | instructions run as the program says |
| CLK period | (fill in by measuring) µs | the time the Cortex-M33 takes to compute one clock of PicoRV32 and the frame |
| CLK frequency | (fill in by measuring) kHz | the Soft-FPGA clock |
| Output pin period (ΔX of Fig. 1) | (fill in by measuring) ms. Should be the CLK period × 30 038 | whether the two measurements agree |
| Instructions per second | 6008 ÷ ΔX (s) = (fill in by measuring) instructions/s | **the speed of the RISC-V on the Soft-FPGA** |
| One TXD bit | CLK period × 16 = (fill in by measuring) µs | the baud rate is the CLK frequency ÷ 16 |
| TXD characters | `Hello, RISC-V!` and a new line (read back from GP18 in picoemu) | appears only once, right after reset |
| LEDs | the GP4 LED blinks with the output pin. GP5 (TXD) stays lit. GP3 and GP2 stay off | neither `trap` nor `halt` happened |

Here is the estimate before measuring. Counted in picoemu, one clock was about 1161 Cortex-M33 instructions (an average including the start-up instructions).
The Pico 2 runs at 150 MHz; **assuming** 1–2 cycles per instruction, one clock is 8–15 µs and the clock is 65–130 kHz.
One instruction is 5.0 clocks, so the estimate is **13 000 to 26 000 RISC-V instructions per second**. The output pin has a period of 0.23–0.46 s, and the LED blinking is visible to the eye.
A real FPGA (11-17) runs the same machine code at 5.4 million instructions per second. If the estimate is right, the Soft-FPGA is 1/200 to 1/400 of that.

## Verification by simulation (including items out of scope)

`bash sim/16-rv-pico-run.sh` was run with the local xPack GNU RISC-V Embedded GCC 15.2.0, Verilator 5.042 and iverilog 12. It does the following 2 things in order.

1. Turn `blink.c` into machine code, compare it with the stored `sim/16-blink.hex`, and count the toggle interval in the frame with PicoRV32 plugged in (the testbench of 11-13)
2. Extract `rv116.cpp` of the text and `board.h` of 5-5 from the Markdown, turn them into C++ with the same options as `verilate.sh` of the text, and run 100 000 clocks on a PC with stand-in GPIO (`05-soft-fpga-pico/sim/pcstub`) (`sim/16-rv-pico-pc.cpp`)

```text
PASS 16-blink.hex is the same as the rebuilt one (108 bytes)
UART: "Hello, RISC-V!\n" (15 characters, 0 framing errors)
12086 instructions: ADDI 4026 LBU 15 SW 20 BEQ 0 BNE 4019 LUI 1 JAL 4005 JALR 0 other 0
first start bit: clock 54. Waited 32438 clocks for the UART
2nd toggle of pin 0: clock 62895. 15019 clocks, 3004 instructions since the previous toggle
3rd toggle of pin 0: clock 77914. 15019 clocks, 3004 instructions since the previous toggle
4th toggle of pin 0: clock 92933. 15019 clocks, 3004 instructions since the previous toggle
pin 0 changed 4 times, so it ended (92938 clocks)
PASS toggle interval is 15019 clocks, 3004 instructions
PASS turned into C++ with the same options as verilate.sh (-Wall, 0 warnings)
PASS characters read from TXD (GP18): Hello, RISC-V!\n (15 characters)
PASS 6 toggles of the output pin (GP17). The 1st at rising edge 17356, interval 15019 clocks
PASS the LEDs (GP4, GP5) have the same values as GP19, GP18
note: on the PC, 99999 clocks in 0.007 s (about 13.4 million clocks per second)
ALL PASS
```

The `.uf2` was built with the Docker images of the text (Verilator 5.048 in `sfa-dev:local`, Pico SDK 2.2.0 in `wb-pico-sdk`).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| Machine code | 108 bytes. `blink` is 6 instructions | same. The rebuilt `.hex` matches `16-blink.hex` | Agrees |
| Toggle interval (PicoRV32, iverilog) | 15 019 clocks, 3004 instructions | same for the 2nd to 4th toggles | Agrees |
| Conversion with the options of `verilate.sh` (`-Wall`, `lint.vlt`) | 0 warnings | 0 (Verilator 5.042 and 5.048) | Agrees |
| `rv116.cpp` run on a PC | TXD gives `Hello, RISC-V!` and a new line, toggles every 15 019 clocks | same (6 toggles in 100 000 clocks) | Agrees |
| `.uf2` size | 123 392 bytes, text 65 444 | same | Agrees |

On the PC the same C++ ran 12 to 13 million clocks per second (for reference; it varies from run to run; it is not the speed of the Pico 2).
The 1st toggle comes early, at clock 17 356, because one UART bit is 16 clocks and the Hello waits are short (clock 47 876 in the testbench at 27 MHz and 115 200 bps).

### Verification with the emulator (picoemu)

`rv116.uf2` was loaded into picoemu (as in 5-2: `b83786f` of `danish9661/pico-emulator` with `05-soft-fpga-pico/sim/picoemu-m33.patch` applied, in the Docker image `wb-picoemu`)
and run for 200 million instructions on the Cortex-M33. The check is `python3 -I sim/16-rv-picoemu.py --picoemu picoemu --uf2 rv116.uf2`.

```text
PASS characters read from TXD (GP18): 'Hello, RISC-V!\n'
PASS toggle interval of the output pin (GP17): [15019] clocks (expected 15019). 11 toggles
note: 172178 CLK rising edges in 200000000 Cortex-M33 instructions = about 1161 instructions per clock
note (out of scope): 13.96 µs per clock in picoemu model time
ALL PASS
```

| Item | Value in the text | picoemu result | Verdict |
| --- | --- | --- | --- |
| Whether the `.uf2` runs | (as far as the build) | the main loop ran and CLK rose 172 178 times | Runs |
| TXD characters | `Hello, RISC-V!` and a new line | same when GP18 is read back at 16 clocks per bit | Agrees |
| Toggle interval | 15 019 clocks | all intervals of the 11 toggles are 15 019 | Agrees |
| Instructions per clock | about 1161 (basis of the estimate) | 200 million ÷ 172 178 | Reference |
| Time per clock | fill in by measuring | 13.96 µs in model time. The placeholder scale of the figures (14 µs) rounds this value | Out of scope (real time) |

What could not be checked:

- The time of one clock and the instructions per second on hardware (measure with the AD3). The "1–2 cycles per instruction" of the estimate is an assumption and was not checked
- Whether the AD3 UART decoder can read with an unfixed clock

## Verification with the program

`rv116.cpp` of the text was run on a PC and compared with the same quantities as the tables of the text (TXD characters, toggle interval). **It has not been run on hardware.**

| Checked | Result | Tool |
| --- | --- | --- |
| TXD (GP18) characters | `Hello, RISC-V!` and a new line | C++: the stand-in GPIO of 5-5 (`sim/16-rv-pico-pc.cpp`), picoemu (Cortex-M33) |
| Toggle interval of the output pin (GP17) | 15 019 clocks | as above |
| Whether the LEDs GP4 and GP5 have the same values as GP19 and GP18 | same | C++: stand-in GPIO |

This program calls the C++ that Verilator generates (`Vrv_frame.h`), so it cannot be built in layer A of `tests/pico/` (Pico SDK mocks + gcc).
As in the exercises of Chapter 5, it was checked with the stand-ins in the exercise's `sim/` and picoemu.

Not checked: the waveforms on the AD3, the wiring, real time

## Sources

- Original work. The CPU is [PicoRV32](https://github.com/YosysHQ/picorv32) (YosysHQ, ISC license). The frame is from 11-13
- Building Verilator's C++ with the Pico SDK comes from 5-1 (`firmware/src/` of [Soft-FPGA-Reversi](https://github.com/tommie-jp/Soft-FPGA-Reversi)), the pin assignment from 5-5, and embedding in `initial` from 5-26
- The emulator is [picoemu](https://github.com/danish9661/pico-emulator) (danish9661, MIT). The fix applied is from 5-2

See also: [RISC-V (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/RISC-V)
