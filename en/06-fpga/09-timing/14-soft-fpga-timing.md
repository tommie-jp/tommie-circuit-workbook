---
book: fpga
chapter: 9
id: 9-14
title: Does Soft-FPGA have timing — order of computation and delay
tier: 200
source: 自作
board: BB
device: PICO
ja: d033f9423b0e95e9e7af2d477304b20694d20e15
---

# 9-14 Does Soft-FPGA have timing — order of computation and delay

> [!WARNING]
> **This exercise has not been built on hardware.** It went as far as Verilog lint, building the `.uf2`, and running the same main loop on a PC to check the order in which the outputs change.
> Nothing was programmed into a Pico 2 and measured. The time per loop, the delay from input to output and the skew between pins are to be measured and written into the table.

9-1 said that "Soft-FPGA has no window (setup and hold)". What happens in Soft-FPGA (Chapter 5) to the timing issues of real FPGAs seen in 9-2 to 9-13?
In this exercise, 3 issues that mattered on real FPGAs are checked by loading the same Verilog onto Soft-FPGA.

| Seen on a real FPGA | On Soft-FPGA |
| --- | --- |
| glitches on combinational outputs (9-5) | do not appear. `eval()` finishes computing the whole circuit before writing the pins |
| window and metastability (9-1, 9-6) | none. Inputs are read only once per loop, before `eval()` |
| output delay and skew (9-13) | **exist**. From input to output there is a delay of up to one loop, and 2 outputs change **in the order they are written** |

Soft-FPGA timing is set not by "wire delays" but by "**the order of computation**": the order of the 3 steps of the main loop (read, eval, write; 5-3) and how they are written.

## Overview

- Inputs are read only once per loop. If an input changes in the middle of a loop, the circuit does not know until the head of the next loop. The delay from input to output is the sum of
  "until the next read (0–1 loop)" and "from reading to writing (the eval time)". The time per loop changes with the size of the circuit (5-6)
- The combinational output (`b = ~a`) and the FF output (`q`) are both written at the end of the same loop. On a real FPGA, `b` changes in ns and `q` waits for the rising clock edge,
  but on Soft-FPGA **they come out together in the same loop** (one pass of the main loop is one clock, and the value read enters the FF on that loop's rising edge)
- When outputs are written one at a time with `gpio_put`, the pins change in the order written, skewed by the number of instructions between them. Written with `gpio_put_masked`, they change together in one write
- Load the glitch of 9-5 (`y = a ^ delayed a`), and Verilator has no delays (9-15), so `y` stays 0

## Pin assignment (Table 1)

| Verilog port | Direction | GPIO (pin number) | AD3 | Contents |
| --- | --- | --- | --- | --- |
| `a` | input | GP16 (pin 21) | DIO0 (Patterns output, also read by Logic) | 10 kHz square wave |
| `y` | output | GP10 (pin 14) | DIO1 | output of the glitch of 9-5 |
| `b` | output | GP11 (pin 15) | DIO2 | `~a` |
| `c` | output | GP12 (pin 16) | DIO3 | `~a` (same value as b) |
| `q` | output | GP13 (pin 17) | DIO4 | `a` received by an FF |
| (none) | output | GP14 (pin 19) | DIO5 | marker T, inverted every loop. Written by the main loop |

## Verilog

`soft_timing.v` (full text in `sim/14-soft-timing.v`). `glitch` is `glitch.v` of 9-5 (`sim/05-glitch.v`) as it is.

```verilog
module soft_timing #(
    parameter M = 16
) (
    input  wire clk,
    input  wire a,
    output wire y,
    output wire b,
    output wire c,
    output reg  q
);
    initial q = 1'b0;

    glitch #(.M(M)) g (.a(a), .y(y));

    assign b = ~a;
    assign c = ~a;

    always @(posedge clk)
        q <= a;
endmodule
```

## Pico 2 program

Build it as in [the "Files" and "Build it" sections of 5-1](../05-soft-fpga-pico/01-verilator-on-pico.md#files). Three things change.

```bash
# last line of verilate.sh
verilator --cc --no-timing --no-trace -Wall --prefix Vsoft_timing --Mdir v_soft_timing --top-module soft_timing glitch.v soft_timing.v
```

```cmake
add_soft_fpga(soft_timing_pico main.cpp soft_timing)
```

`main.cpp` (`sim/14-soft-timing-main.cpp`):

```cpp
// Runs soft_timing.v on the Pico 2. Input a is GP16, outputs are GP10-GP13, the loop marker is GP14
// With MASKED set to 1, the 4 outputs change in a single write
#include "pico/stdlib.h"
#include "Vsoft_timing.h"

#ifndef MASKED
#define MASKED 0
#endif

#define PIN_A 16   // input (from Patterns of the AD3)
#define PIN_Y 10   // y: output of glitch
#define PIN_B 11   // b = ~a
#define PIN_C 12   // c = ~a
#define PIN_Q 13   // q: a received by an FF
#define PIN_T 14   // marker inverted every loop

static const uint32_t MASK_OUT = (1u << PIN_Y) | (1u << PIN_B) | (1u << PIN_C) | (1u << PIN_Q);

int main() {
    gpio_init(PIN_A);
    gpio_set_dir(PIN_A, GPIO_IN);
    gpio_init_mask(MASK_OUT | (1u << PIN_T));
    gpio_set_dir_out_masked(MASK_OUT | (1u << PIN_T));

    VerilatedContext ctx;
    Vsoft_timing top{&ctx};

    while (true) {
        top.a = gpio_get(PIN_A);                 // 1. read (only once per loop)
        top.clk = 0; top.eval();                 // 2. eval (1 clock)
        top.clk = 1; top.eval();
#if MASKED
        gpio_put_masked(MASK_OUT,                // 3. write: all 4 at once
            ((uint32_t)top.y << PIN_Y) | ((uint32_t)top.b << PIN_B) |
            ((uint32_t)top.c << PIN_C) | ((uint32_t)top.q << PIN_Q));
#else
        gpio_put(PIN_Y, top.y);                  // 3. write: one at a time, in order
        gpio_put(PIN_B, top.b);
        gpio_put(PIN_C, top.c);
        gpio_put(PIN_Q, top.q);
#endif
        gpio_xor_mask(1u << PIN_T);              // loop marker
    }
}
```

- With `MASKED` at 0 (default), the outputs are written with `gpio_put` in the order y → b → c → q. With 1, `gpio_put_masked` writes all 4 at once
- Built from an empty folder with the procedure of 5-1, it produced `soft_timing_pico.uf2` (93 696 bytes). The one with `MASKED` set to 1 was the same size. **It has not been run on hardware**
- `gpio_put_masked` of Pico SDK 2.2.0 inverts, in a single write, only the bits where the current value of the output register differs from the value to write
  (`hardware/gpio.h`; on the RP2350 it is a GPIO coprocessor instruction). Disassembled, the main loop has
  4 write instructions for the 4 outputs with `MASKED` = 0 (5 instructions between each), and 1 (mask 0x3C00) with `MASKED` = 1

The README rule is to give both C/C++ and MicroPython, but as in 5-1 only C++ is written. MicroPython cannot call Verilator's C++.

### Running the main loop on a PC

As in 5-3, the GPIO functions were replaced with PC stand-ins (`05-soft-fpga-pico/sim/pcstub`) and `main.cpp` was run on a PC (`sim/14-soft-timing-pc.cpp`).
`a` was set to 1 in loop 2 and 0 in loop 5, and each time an output pin changed, the program printed which write of that loop it was (T is omitted).

```text
  loop 1: write 1, b (GP11) becomes 1
  loop 1: write 2, c (GP12) becomes 1
  loop 2: write 1, b (GP11) becomes 0
  loop 2: write 2, c (GP12) becomes 0
  loop 2: write 3, q (GP13) becomes 1
  loop 5: write 1, b (GP11) becomes 1
  loop 5: write 2, c (GP12) becomes 1
  loop 5: write 3, q (GP13) becomes 0
MASKED=0: times y changed in 3000 loops 0
```

- Within the loops where `a` changed (2, 5), `b`, `c` and `q` all changed. The FF output `q` also comes out in the same loop as the combinational `b`
- `y` did not change even once in 3000 loops (no glitches)
- `MASKED` = 1 gave the same lines. The stand-in `gpio_put_masked` writes the pins one at a time, so the difference in order cannot be seen on the PC (the difference on hardware was seen in the disassembly)

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/circuit/14-soft-fpga-timing.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 AD3 Patterns to GP16, AD3 Logic reads GP10 to GP14
parts:
  MCU: pico2 9,6
  LOG:
    type: device
    at: 2,11
    label: AD3 Logic
    pins: [DIO1, DIO2, DIO3, DIO4, DIO5, GND]
    turn: mirror
  PAT:
    type: device
    at: 14,10.5
    label: AD3 Patterns
    pins: [DIO0, GND]
  G1: ground 11.5,4
  G2: ground 4,13.5
  G3: ground 12,12.5
wires:
  - LOG.DIO1 -| 5,7.6
  - 5,7.6 -- MCU.GP10
  - LOG.DIO2 -| 5.4,8
  - 5.4,8 -- MCU.GP11
  - LOG.DIO3 -| 5.8,8.4
  - 5.8,8.4 -- MCU.GP12
  - LOG.DIO4 -| 6.2,8.8
  - 6.2,8.8 -- MCU.GP13
  - LOG.DIO5 -| 6.6,9.6
  - 6.6,9.6 -- MCU.GP14
  - LOG.GND -| 4,13.5
  - MCU.GND38 -| 11.5,4
  - MCU.GP16 -- 12,10
  - 12,10 |- PAT.DIO0
  - PAT.GND -| 12,12.5
style:
  pitch: 1.2
```

</details>

- One AD3 is drawn as 2 boxes (as in 5-3). DIO0 of Patterns is also read by Logic as `A`
- Power comes from the Pico 2's USB. All pins are 3.3 V, and the AD3 DIO is set to 3.3 V too (0-3, 0-4)

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| MCU | Raspberry Pi Pico 2 | 1 | Soft-FPGA. Power and programming over USB |
| — | breadboard (full, 63 columns) | 1 | |
| — | jumper wires | 10 | 6 for DIO, 4 for GND |
| AD | Analog Discovery 3 | 1 | Patterns outputs `a`, Logic reads the 6 lines |

The supply is **3.3 V** (the Pico 2 pins), not the book's default 5 V. 5 V on a pin would destroy it (0-3).

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/breadboard/14-soft-fpga-timing.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 3 Patterns DIO0 to GP16, GP10 to GP14 to Logic
board: full
parts:
  MCU: pico2 @ h5
  W1:
    type: usb-cable
    from: MCU.USB
  PAT:
    type: device
    at: top
    label: AD3 Patterns
    pins: [DIO0, GND]
  LOG:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO1, DIO2, DIO3, DIO4, DIO5, GND]
wires:
  - a7 -- -t7 black
  - -t2 -- -b2 black
  - PAT.DIO0 -- a24 green
  - PAT.GND -- -t28 black
  - LOG.DIO1 -- j18 yellow
  - LOG.DIO2 -- j19 blue
  - LOG.DIO3 -- j20 orange
  - LOG.DIO4 -- j21 purple
  - LOG.DIO5 -- j23 white
  - LOG.GND -- -b27 black
```

</details>

- The Pico 2 is at `@ h5` with USB to the left (as in 5-3). On the lower row, pins 14–17 (GP10–GP13) are columns 18–21 and pin 19 (GP14) is column 23. On the upper row, pin 21 (GP16) is column 24 and pin 38 GND is column 7
- The upper and lower − rails are connected at the 2 leftmost columns. The signals are 10 kHz plus the Pico 2's write speed, expected to fit the breadboard's range (3 MHz or less) (the time per loop is to be measured)

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Patterns | DIO0 as Clock 10 kHz, duty 50 %. Runs on the AD3's internal clock, unrelated to the Pico 2's loop |
| Logic | enable DIO0–DIO5. DIO at 3.3 V |
| Time base | 3 µs/div (30 µs window). The left edge of the window at −7 µs |
| Sampling | 100 MS/s (10 ns per sample), to read the skew between b and c (expected to be tens of ns). 30 µs is 3 000 samples |
| Trigger | rising edge of DIO0 (A) (repeated) |

## Expected Logic screen

Fig. 4 is an assumed example with **a loop of 5 µs, writing 5 µs after reading at the head of the loop**. The real loop length is set by the time of `eval()` and is unknown until measured (5-5).
The skew between b and c cannot be seen at this scale (3 µs/div).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/09-timing/logic/14-soft-fpga-timing.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 Example, 5 µs loop, B, C, Q move, Y stays
device: ad3
time: 3us/div
start: -7us
sample: 100MHz
signals:
  T: dio5 edges -7us=1 -3us=0 2us=1 7us=0 12us=1 17us=0 22us=1
  A: dio0 edges -7us=0 0s=1
  Y: dio1 low
  B: dio2 edges -7us=1 7us=0
  C: dio3 edges -7us=1 7us=0
  Q: dio4 edges -7us=0 7us=1
cursors: [4.5us, 9.5us]
trigger: A rising at 0s
```

</details>

## Values to check

Results of the PC run, and columns to be measured.

| Item | Value to check | Where it came from |
| --- | --- | --- |
| Pulses of `y` | 0 (in 3000 loops) | result of the PC run. On hardware too, Logic should see 0 |
| Loop in which `b`, `c`, `q` change | the loop that read `a` (the same loop) | result of the PC run |
| Time per loop (half period of T) | measure and write it in | read the interval between transitions of T with Logic |
| From a change of A to a change of B | measure and write it in (minimum and maximum) | repeat the trigger and read ΔX. The spread is a rough guide to the time per loop (5-3) |
| Skew from B to C (`MASKED` = 0) | measure and write it in. 5 instructions between the write instructions (disassembly). Expected to be around 40 ns at 150 MHz (rough guide) | widen to 0.5 µs/div and read the difference between the transitions of B and C in 10 ns steps |
| Skew from B to C (`MASKED` = 1) | 0 (one write). Should be below one Logic sample (10 ns) | (same) |

When measured on hardware, put it beside the table of 9-13. The output skew of a real FPGA is a few ns of pins and wiring; on Soft-FPGA it is tens of ns from the order of write instructions.
**If you use a Soft-FPGA output as the clock of an outside IC, write the data first and the clock after** (build the correct way of 9-13 out of the order of instructions).

## Verification by simulation (including items out of scope)

The files are `sim/14-soft-timing.v`, `sim/14-soft-timing-main.cpp`, `sim/14-soft-timing-pc.cpp` (and `sim/05-glitch.v` of 9-5).

| Item | Result | Verdict |
| --- | --- | --- |
| lint (local Verilator 5.042, `-Wall`) | 0 warnings (in `sim/` the file name differs, so `-Wno-DECLFILENAME` was added) | Agrees |
| conversion to C++ (`sfa-dev:local` of 5-1, Verilator 5.048, `-Wall`) | no warnings | Agrees |
| build (`wb-pico-sdk`, Pico SDK 2.2.0) | no errors. Both `.uf2` files are 93 696 bytes; text is 50 532 bytes (`MASKED` = 0) and 50 516 bytes (1) | Agrees |
| 3000 loops run on the PC (g++, `MASKED` = 0 and 1) | the same as the `text` block in the text (the same lines with 1 too) | Agrees |
| number of write instructions (`arm-none-eabi-objdump`) | with `MASKED` = 0 the main loop has 4 GPIO writes with 5 instructions between each; with 1, one | Agrees |
| contents of `gpio_put_masked` | in `hardware/gpio.h` of Pico SDK 2.2.0, a single inverting write | Agrees |

What has not been checked: the time per loop, delay and skew on hardware (measure and write them in). How many ns 5 instructions take at 150 MHz (the clocks per instruction were not counted; rough guide).
It was not run on picoemu (5-2).

## Sources

Original work. The read, eval, write form of the main loop is from 5-3 and the build steps from 5-1
(modeled on [tommie-jp/Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4) and [tommie-jp/Soft-FPGA-Reversi](https://github.com/tommie-jp/Soft-FPGA-Reversi)).
`gpio_put` and `gpio_put_masked`: `src/rp2_common/hardware_gpio/include/hardware/gpio.h` of [raspberrypi/pico-sdk](https://github.com/raspberrypi/pico-sdk) 2.2.0.
