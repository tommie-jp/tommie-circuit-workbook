---
book: fpga
chapter: 5
id: 5-5
title: Measuring the Soft-FPGA clock — how many µs one clock takes
tier: 100
source: 自作
board: BB
device: PICO
ja: 515d82d3755a09cbfaaa9643daa6d102e0e69790
---

# 5-5 Measuring the Soft-FPGA clock — how many µs one clock takes

> [!WARNING]
> **This exercise has not been built on hardware.** The Pico 2 program was checked to build as far as the `.uf2`, but it has not been written to the board and run.
> The time of one clock (µs) and the clock frequency have **not been measured**.

On an FPGA, a crystal oscillator sets the clock. At 27 MHz one clock is 37 ns, whatever the size of the circuit.

The Soft-FPGA is different. The Pico 2 CPU **computes** one clock of the circuit with `eval()`, and when it is done it moves on to the next clock.
**The length of one clock is the time the computation took**, and nobody sets the frequency (this is why the blinking in 5-2 was not 1 Hz).

This exercise measures that length. The circuit is the 8-bit counter of 2-4. GP16 toggles once per pass of the main loop, and the Logic of the AD3 reads its period.

| Decision | Content |
| --- | --- |
| One clock | Two `eval()` calls, one for the rising edge and one for the falling edge. An LED write comes between them |
| CLK pin (GP16) | H just before the rising-edge `eval()`, L just before the falling-edge `eval()`. Its period is one clock |
| AUX pin (GP17) | Toggles every 1000 clocks. Its period is 2000 clocks, used to read the average length |
| LEDs (GP2–GP5) | `count[7:4]`. They change fast, so they should look dimly lit (not checked) |

5-5 to 5-8 are built on the same breadboard, and Fig. 1 and Fig. 2 are shared by the four exercises.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/circuit/05-clock-measure.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Pico 2 with 4 LEDs, a DIP switch and the AD3 Logic
parts:
  U1: pico2 8,8 mirror
  R1: resistor 13,2 15,2 330
  D1: led 15,2 17,2
  R2: resistor 13,3.2 15,3.2 330
  D2: led 15,3.2 17,3.2
  R3: resistor 13,4.4 15,4.4 330
  D3: led 15,4.4 17,4.4
  R4: resistor 13,5.6 15,5.6 330
  D4: led 15,5.6 17,5.6
  G1: ground 17.6,6.4
  G3: ground 10.2,7.6
  SW1: dip-switch4 13,10
  G2: ground 15.4,11.2
  AD:
    type: device
    at: 2,10.8
    label: AD3
    pins: [DIO5, DIO4, DIO3, DIO2, GND, DIO1, DIO0]
    turn: mirror
wires:
  - U1.GP2 -| 10,2
  - 10,2 -- 13,2
  - U1.GP3 -| 10.5,3.2
  - 10.5,3.2 -- 13,3.2
  - U1.GP4 -| 11,4.4
  - 11,4.4 -- 13,4.4
  - U1.GP5 -| 11.5,5.6
  - 11.5,5.6 -- 13,5.6
  - 17,2 -- 17.6,2 -- 17.6,3.2
  - 17,3.2 -- 17.6,3.2 -- 17.6,4.4
  - 17,4.4 -- 17.6,4.4 -- 17.6,5.6
  - 17,5.6 -- 17.6,5.6 -- 17.6,6.4
  - U1.GND8 -| 10.2,7.6
  - U1.GP10 -| 9.8,9.4
  - 9.8,9.4 |- SW1.A1
  - U1.GP11 -| 10,9.8
  - 10,9.8 |- SW1.A2
  - U1.GP12 -| 10.2,10.2
  - 10.2,10.2 |- SW1.A3
  - U1.GP13 -| 10.4,10.6
  - 10.4,10.6 |- SW1.A4
  - SW1.B1 -| 15.4,9.4
  - SW1.B2 -| 15.4,9.8
  - SW1.B3 -| 15.4,10.2
  - SW1.B4 -| 15.4,10.6
  - 15.4,9.4 -- 15.4,9.8 -- 15.4,10.2 -- 15.4,10.6 -- 15.4,11.2
  - AD.DIO5 -- U1.GP21
  - AD.DIO4 -- U1.GP20
  - AD.DIO3 -- U1.GP19
  - AD.DIO2 -- U1.GP18
  - AD.GND -- U1.GND23
  - AD.DIO1 -- U1.GP17
  - AD.DIO0 -- U1.GP16
notes:
  - text 9,12.6: GP10-GP13 use the Pico 2 internal pull-ups (L when ON)
style:
  pitch: 1.2
```

</details>

- The LEDs and the DIP switch go to the pins on the right of the Pico 2 (GP2–GP13), and the AD3 goes to the pins on the left (GP16–GP21)
- GP2 drives the high LED (bit3) and GP5 the low LED (bit0). This is the same assignment as `main.cpp` of Soft-FPGA-TD4
- DIP switches 1–4 sit between GP10–GP13 and GND. The pull-ups are the Pico 2's internal ones (the note in the figure)
- The AD3 reads GP16 (CLK), GP17 (AUX) and GP18–GP21. The program puts the same value as the LEDs on GP18–GP21 (`board.h`). The copy goes to other pins so that the breadboard wires do not cross

## Parts

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | 1 | Runs the Soft-FPGA |
| R1–R4 | 330 Ω (E24), 1/4 W | 4 | Set the LED current |
| D1–D4 | 5 mm red LED | 4 | OUT3–OUT0 |
| SW1 | 4-position DIP switch | 1 | Input (used in 5-6 to 5-8) |
| — | Breadboard (full, 63 columns) | 1 | |
| — | Jumper wires | about 25 | |
| AD | Analog Discovery 3 | 1 | Measures with Logic |

The supply is **3.3 V** (the Pico 2 GPIO), not the book's default 5 V. 5 V on a Pico 2 pin destroys it (0-3).
The power comes from the Pico 2's USB and is not distributed on the breadboard.
With a forward voltage of 2 V for a red LED, the LED current is (3.3 − 2) ÷ 330 ≈ 4 mA (calculated value). Four LEDs draw 16 mA, within the range of the breadboard.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/breadboard/05-clock-measure.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 LEDs left of Pico 2, DIP switch right, AD3 on top
board: full
parts:
  U1: pico2 @ g15
  R4: resistor g3 c3 330
  D4: led b3(A) b4(K) red i=4mA vf=2.0V
  R3: resistor g6 c6 330
  D3: led b6(A) b7(K) red i=4mA vf=2.0V
  R2: resistor g9 c9 330
  D2: led b9(A) b10(K) red i=4mA vf=2.0V
  R1: resistor g12 c12 330
  D1: led b12(A) b13(K) red i=4mA vf=2.0V
  SW1: dip-switch4 @ e37 r180
  AD:
    type: device
    at: top
    label: AD3 Logic
    pins: [DIO5, DIO4, DIO3, DIO2, GND, DIO1, DIO0]
wires:
  - j22 -- -b22 black
  - -t1 -- -b1 black
  - a4 -- -t4 black
  - a7 -- -t7 black
  - a10 -- -t10 black
  - a13 -- -t13 black
  - h18 -- h12 yellow
  - i19 -- i9 yellow
  - j20 -- j6 yellow
  - j21 -- j3 yellow [v15]
  - a37 -- -t37 black
  - a38 -- -t38 black
  - a39 -- -t39 black
  - a40 -- -t40 black
  - h31 -- h37 blue
  - i30 -- i38 blue
  - j29 -- j39 blue
  - j28 -- j40 blue [v15]
  - AD.DIO5 -- a28 green
  - AD.DIO4 -- a29 green
  - AD.DIO3 -- a30 green
  - AD.DIO2 -- a31 green
  - AD.GND -- -t32 black
  - AD.DIO1 -- a33 orange
  - AD.DIO0 -- a34 white
```

</details>

- `pico2 @ g15` points the USB to the left and puts pins 1–20 in the lower half (row g). Pin 1 (GP0) is in column 15 and pin 20 (GP15) in column 34
- The upper half (row b) runs from pin 40 (column 15) to pin 21 (column 34). The AD3 wires start from row a (GP21 in column 28, GP16 in column 34)
- The LED resistors stand across the gap (row g → row c). The LED cathodes go down to the upper − rail
- **The LEDs are OUT0, OUT1, OUT2, OUT3 from the left** (the low bit on the left). To keep the wires from crossing, the pin nearest the Pico 2 (GP2) goes to the nearest LED
- The DIP switch is inserted reversed (`r180`). In the lower half (row f) the switches are 4, 3, 2, 1 from the left. **The low bit is on the left**, in the same order as the LEDs
- One black wire joins the upper and lower − rails. GND comes from pin 8 of the Pico 2 (column 22) to the lower − rail

## Pico 2 program

The program is C++ only (5-1 says why it is not written in MicroPython). It builds as in 5-1.
5-5 to 5-8 build the `.uf2` files of all four exercises together in one folder.

### What goes in the working folder

| File | Content | From |
| --- | --- | --- |
| `counter.v` | 8-bit counter | `counter.v` of 2-4 as it is |
| `board.h` | Pin assignment, and reading and writing the LEDs and the DIP switch | Listed below. 5-6 to 5-8 use the same file |
| `clock55.cpp` | The main loop of this exercise | Listed below |
| `blink.v` `TD4.v` `many.v`, `clock56.cpp` and others | The circuits and main loops of 5-6 to 5-8 | 2-7 and 5-6 to 5-8. Not needed for this exercise alone |
| `verilate.sh` | Turns Verilog into C++. Converts the circuits of 5-5 to 5-8 together | Listed below |
| `CMakeLists.txt` | Build settings | The one of 5-1. Replace the last line with the 4 lines below |
| `stub_mutex.h` `cxx_minimal.cpp` `verilated.cpp` `pico_tls.cpp` | Pieces that get the Verilator runtime through on the Pico 2 | Same as 5-1 |

`board.h`:

```cpp
// board.h — pin assignment of Chapter 5 (5-5 to 5-8)
#pragma once
#include "pico/stdlib.h"

constexpr uint PIN_OUT3 = 2;   // GP2-GP5: LEDs. GP2 is bit3, GP5 is bit0
constexpr uint PIN_SW1  = 10;  // GP10-GP13: DIP switches 1-4. L when ON
constexpr uint PIN_CLK  = 16;  // GP16: to DIO0 of the AD3. The Soft-FPGA clock
constexpr uint PIN_AUX  = 17;  // GP17: to DIO1 of the AD3 (role set per exercise)
constexpr uint PIN_MON0 = 18;  // GP18-GP21: same value as the LEDs. To DIO2-DIO5 of the AD3

constexpr uint32_t MASK_OUT = 0xFu << PIN_OUT3;
constexpr uint32_t MASK_SW  = 0xFu << PIN_SW1;
constexpr uint32_t MASK_MON = 0xFu << PIN_MON0;

// Reverse the order of 4 bits (because GP2 is bit3)
inline unsigned rev4(unsigned v) {
    return ((v >> 3) & 1u) | ((v >> 1) & 2u) | ((v << 1) & 4u) | ((v << 3) & 8u);
}

inline void board_init() {
    const uint32_t out = MASK_OUT | MASK_MON | (1u << PIN_CLK) | (1u << PIN_AUX);
    gpio_init_mask(out | MASK_SW);
    gpio_set_dir_out_masked(out);
    for (uint p = PIN_SW1; p < PIN_SW1 + 4; p++) gpio_pull_up(p);
}

// Put 4 bits on the LEDs (GP2-GP5) and on GP18-GP21 for the AD3 (GP18 is bit0)
inline void put_leds(unsigned v) {
    v &= 0xFu;
    gpio_put_masked(MASK_OUT | MASK_MON, (rev4(v) << PIN_OUT3) | (v << PIN_MON0));
}

// Read the DIP switch. SW1 is bit3, SW4 is bit0. 1 when ON
inline unsigned read_sw() {
    return rev4((~gpio_get_all() >> PIN_SW1) & 0xFu);
}
```

`clock55.cpp`:

```cpp
// 5-5 Measuring the Soft-FPGA clock — run the 8-bit counter freely
#include "board.h"
#include "Vcounter8.h"

int main() {
    board_init();
    static Vcounter8 top;

    top.rst = 1;                    // reset for one clock only
    top.clk = 0; top.eval();
    top.clk = 1; top.eval();
    top.rst = 0;

    unsigned n = 0;
    while (true) {
        gpio_put(PIN_CLK, 1);
        top.clk = 1; top.eval();    // rising edge: count advances by 1
        put_leds(top.count >> 4);   // count[7:4] to the LEDs
        gpio_put(PIN_CLK, 0);
        top.clk = 0; top.eval();    // falling edge
        if (++n == 1000) {          // toggle AUX every 1000 clocks
            n = 0;
            gpio_xor_mask(1u << PIN_AUX);
        }
    }
}
```

- `top` is `static`, so there is only one, outside the main loop

Replacement for the last line of `verilate.sh` (5 lines for the circuits of 5-5 to 5-8):

```bash
#!/bin/sh
# Turn Verilog into C++ (type this inside the sfa-dev container)
set -e
rm -rf vlinc && cp -r /usr/local/share/verilator/include vlinc   # runtime headers
verilator --cc --no-timing --no-trace -Wall --prefix Vcounter8  -GW=8        --Mdir v_counter8  counter.v
verilator --cc --no-timing --no-trace -Wall --prefix Vcounter32 -GW=32       --Mdir v_counter32 counter.v
verilator --cc --no-timing --no-trace -Wall --prefix VTD4                    --Mdir v_td4       TD4.v
verilator --cc --no-timing --no-trace -Wall --prefix Vblink     -GCLK_HZ=1000 --Mdir v_blink    blink.v
verilator --cc --no-timing --no-trace -Wall --prefix Vmany      -GN=256      --Mdir v_many      many.v
```

For this exercise alone, only the first line, `counter8`, is needed.

Replacement for the last line of `CMakeLists.txt` (`add_soft_fpga(blink_pico …)`) (5-5 to 5-8; for this exercise alone, only the first line):

```cmake
add_soft_fpga(clock55 clock55.cpp counter8)
add_soft_fpga(clock56 clock56.cpp counter8 counter32 td4 blink many)
add_soft_fpga(clock57 clock57.cpp counter8 counter32 td4 blink many)
add_soft_fpga(td4_58  td4_58.cpp  td4)
```

The commands are the 2 lines of ["Build it" in 5-1](01-verilator-on-pico.md#build-it) as they are.

Built from an empty folder by the steps of 5-1, this gave `build/clock55.uf2` (93 696 bytes). Writing it to the Pico 2 is the same as in 0-2.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO0 (CLK) and DIO1 (AUX). Start the sample rate at 10 MHz (32 768 samples per capture, a window of about 3.3 ms) |
| Logic trigger | Rising edge of DIO0 |
| Time base | Adjust so that 2–10 CLK periods fit. Fig. 3 assumes one period of 10 µs and uses 5 µs/div |
| Cursors | Put X1 and X2 in the middle of two consecutive H levels (on a transition it is unclear whether the old or the new value is read). ΔX (delta X) is one clock, and 1/ΔX is the clock frequency |
| For the average | Look at DIO1 (AUX). Lower the sample rate until two AUX periods fit in the window. The AUX period ÷ 2000 is the average of one clock (Fig. 3 of 5-6) |

Make the sample rate at least 4 times the fastest change shown (CLK).
The DIO pins of the AD3 use 3.3 V signals, matching the Pico 2 GPIO (0-4).

## Expected Logic screen

**The time scale of Fig. 3 is assumed** (one clock drawn as 10 µs, with H and L of equal width). What to look at is **how to read one CLK period between the cursors**.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/logic/05-clock-measure.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 One CLK period (10 µs assumed, not measured)
device: ad3
time: 5us/div
start: -5us
sample: 10MHz
signals:
  CLK: dio0 clock 100kHz
cursors: [2.5us, 12.5us]
trigger: CLK rising at 0s
```

</details>

- On hardware, H and L should not be the same width, because L also holds the rest of the loop (an estimate; not measured)

## Values to check

Fill in the blanks by measuring (this book's rule is to write the time of one clock only after measuring it).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| CLK period (ΔX) | (measure and write) µs | The length of one clock of the 8-bit counter |
| CLK frequency (1/ΔX) | (measure and write) kHz | The clock frequency of the Soft-FPGA |
| CLK H width | (measure and write) µs | Rising-edge computation + LED write |
| CLK L width | (measure and write) µs | Falling-edge computation + the rest of the loop |
| AUX period ÷ 2000 | (measure and write) µs | The average of one clock. Should be close to the CLK period |
| Minimum and maximum CLK period | (measure and write) µs | How much the length of one clock varies. Details in 5-10 |

The measured frequency is the reference when 5-6 changes the circuit. If the `blink` of 2-7 runs on the Pico 2 as it is, the blinking period is off by a factor of
`CLK_HZ` ÷ (the measured frequency) (this can be calculated). 5-7 fixes it to a set period.

## Verification by simulation (including items out of scope)

`counter.v` (2-4) was turned into C++ with `-GW=8` by the local Verilator 5.042, and the text's `board.h` and `clock55.cpp` ran 2500 loops on a PC with stand-in GPIO (`sim/pcstub/`)
(`sim/05-clock-measure-pc.cpp`). The PC version `clock55_pc.cpp` is the text's file with `while (true)` changed to `while (g_run())` and `int main()` to `void target_main()` by `sed` (the same for the other exercises).
The `.uf2` size was rebuilt with the text's Docker images (Verilator 5.048, Pico SDK 2.2.0).

| Item | Result | Verdict |
| --- | --- | --- |
| lint (`counter.v -GW=8`) | 0 warnings | Agrees |
| AUX toggles every 1000 clocks | Toggles at loops 1000 and 2000 (twice in 2500 loops) | Agrees |
| LEDs = `count[7:4]`, GP2 is bit3 (`rev4`) | After 2500 loops `count[7:4]` = 0xC, GP2–GP5 = 1, 1, 0, 0 (GP2 the high bit), GP18–GP21 = 0xC | Agrees |
| `.uf2` size | 93 696 bytes | Agrees |

Noticed (does not affect the numbers in the text):

- After reset `clk` stays at 1, so the first rising-edge `eval()` of the main loop is not a rising edge. `count` is one less than the number of loops. `Models::reset()` of 5-6 is the same

### Verification with the emulator (picoemu)

`clock55.uf2` was loaded into the same picoemu as in [5-2](02-counter-led.md#verification-with-the-emulator-picoemu).
The check is `python3 sim/picoemu-check.py --picoemu ./picoemu --uf2 <folder of .uf2 files> 5-5`. Real time is out of scope (as in 5-2).

| Item | picoemu result | Verdict |
| --- | --- | --- |
| LEDs = `count[7:4]`, GP2 is bit3 (`rev4`). `count` is one less than the number of loops | Over 8 039 clocks, GP2–GP5 and GP18–GP21 follow `((loops − 1) >> 4) & 15` and `rev4` (0 mismatches) | Agrees |
| AUX toggles every 1000 clocks | At clocks 1000, 2000, 3000 … 8000 | Agrees |
| CLK period, H and L widths, variation | Only model values come out | Out of scope (real time) |

Real-time quantities are measured on hardware with the Logic of the AD3.

## Sources

Original work. Running a Soft-FPGA on the Pico 2 follows [Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4),
and the pieces that get the Verilator runtime through on the Pico 2 come from `firmware/src/` of [Soft-FPGA-Reversi](https://github.com/tommie-jp/Soft-FPGA-Reversi).
GPIO handling follows the Raspberry Pi Pico SDK documentation. How to use the Logic of the AD3 is in 0-4.
