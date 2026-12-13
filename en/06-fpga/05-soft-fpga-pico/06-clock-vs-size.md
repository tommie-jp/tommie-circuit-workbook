---
book: fpga
chapter: 5
id: 5-6
title: The clock changes with the size of the circuit — comparing counters and the TD4
tier: 100
source: 自作
board: BB
device: PICO
ja: a42485ec2ab099924d122d9a8a1bb1e09a9c88d9
---

# 5-6 The clock changes with the size of the circuit — comparing counters and the TD4

> [!WARNING]
> **This exercise has not been built on hardware.** The Pico 2 program was checked to build as far as the `.uf2`, but it has not been written to the board and run.
> The time of one clock on the Pico 2 has **not been measured**. The PC values (5-24) are reference values measured by running the same circuits on a PC (x86), not Pico 2 values.

5-5 showed that one clock of the Soft-FPGA is "the time the `eval()` computation took". The amount of computation depends on the circuit, so
**changing the circuit changes the length of one clock**. This exercise puts five circuits in the same program and switches between them with the DIP switch to compare them.

| SW1 | SW2 | SW3 | Circuit | Exercise |
| --- | --- | --- | --- | --- |
| OFF | OFF | OFF | 8-bit counter (`counter`, W = 8) | 2-4 |
| OFF | OFF | ON | 32-bit counter (`counter`, W = 32) | 2-4 |
| OFF | ON | OFF | TD4, a 4-bit CPU | 5-8 |
| OFF | ON | ON | 1 Hz blink (`blink`, CLK_HZ = 1000) | 2-7 |
| ON | either | either | 256 32-bit counters side by side (`many`, N = 256) | this exercise |

The measurement is the same as in 5-5. GP16 (CLK) makes one round trip per clock, and GP17 (AUX) toggles every 1000 clocks.
This exercise reads the AUX period and divides it by 2000 to get the average of one clock. This evens out the variation better than reading a single CLK period.

## Schematic

Fig. 1 and Fig. 2 are the same as in 5-5. SW1–SW3 of the DIP switch select the circuit.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/circuit/06-clock-vs-size.svg)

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

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/breadboard/06-clock-vs-size.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 LEDs left of Pico 2, DIP switch right, AD3 on top
board: full
parts:
  U1: pico2 @ g15
  R4: resistor g3 c3 330
  D4: led b3(A) b4(K) red i=3.9mA vf=2.0V
  R3: resistor g6 c6 330
  D3: led b6(A) b7(K) red i=3.9mA vf=2.0V
  R2: resistor g9 c9 330
  D2: led b9(A) b10(K) red i=3.9mA vf=2.0V
  R1: resistor g12 c12 330
  D1: led b12(A) b13(K) red i=3.9mA vf=2.0V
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

- The wiring is the same as in 5-5. The DIP switches in the lower half are 4, 3, 2, 1 from the left, so **the rightmost one is SW1**
- The AD3 mainly reads DIO1 (AUX). DIO0 (CLK) can stay connected

## Parts

Same as 5-5 (Pico 2, four 330 Ω resistors, four red LEDs, a 4-position DIP switch, a full breadboard, AD3).
The supply is 3.3 V (the Pico 2 GPIO). 5 V is not used for the same reason as in 0-3.

## Circuits to compare

`counter.v` of 2-4 and `blink.v` of 2-7 are used as they are. `TD4.v` is listed in 5-8. Only `many.v` is new.

`many.v`:

```verilog
// N 32-bit counters side by side; output the XOR of all of them (N sets the size of the circuit)
module many #(
    parameter N = 16
) (
    input         clk,
    input         rst,
    output [31:0] sum
);
    reg [31:0] r [0:N-1];
    reg [31:0] x;
    integer i;

    always @(posedge clk)
        for (i = 0; i < N; i = i + 1)
            if (rst) r[i] <= 32'd0;
            else     r[i] <= r[i] + i[31:0] + 32'd1;

    always @(*) begin
        x = 32'd0;
        for (i = 0; i < N; i = i + 1) x = x ^ r[i];
    end

    assign sum = x;
endmodule
```

- `N` 32-bit registers each grow by their own number + 1 every clock. The XOR of all of them goes to `sum`, so no register can be optimized away
- One larger circuit is included because the four above are small and differ little (the PC reference values of 5-24)

All four passed lint with 0 warnings (`--lint-only -Wall` of Verilator 5.042 and 5.048; `counter.v` with `-GW=8` and `-GW=32`, `blink.v` with `-GCLK_HZ=1000`, `many.v` with the default N = 16).
The `verilate.sh` of 5-5 turns `many.v` into C++ with `-GN=256`.

## Pico 2 program

The working folder is shared with 5-5, and `board.h`, `verilate.sh` and `CMakeLists.txt` stay as in 5-5. The build commands are in ["Build it" in 5-1](01-verilator-on-pico.md#build-it).
Add `models.h`, which gathers the five circuits, and `clock56.cpp`, the main loop.

`models.h`:

```cpp
// models.h — the 5 circuits selected in 5-6 and 5-7
#pragma once
#include "board.h"
#include "Vcounter8.h"
#include "Vcounter32.h"
#include "VTD4.h"
#include "Vblink.h"
#include "Vmany.h"

// Selected by SW1-SW3 (ON = 1, SW1 is the high bit)
//   0 = 8-bit counter, 1 = 32-bit counter, 2 = TD4,
//   3 = blink of 2-7 (CLK_HZ = 1000), 4-7 = 256 32-bit counters
inline unsigned read_sel() { return read_sw() >> 1; }

class Models {
public:
    void reset() {
        c8.rst = 1; c32.rst = 1; blk.rst = 1; big.rst = 1; td4.reset_n = 0;
        for (unsigned s = 0; s < 5; s++) { edge(s, 0); edge(s, 1); }
        c8.rst = 0; c32.rst = 0; blk.rst = 0; big.rst = 0; td4.reset_n = 1;
    }
    // Set the clock of the selected circuit to clk and eval. Write the LEDs after a rising edge
    void edge(unsigned sel, unsigned clk) {
        switch (sel) {
        case 0: c8.clk = clk;    c8.eval();  if (clk) put_leds(c8.count >> 4);  break;
        case 1: c32.clk = clk;   c32.eval(); if (clk) put_leds(c32.count >> 4); break;
        case 2: td4.clock = clk; td4.eval(); if (clk) put_leds(td4.out_port);  break;
        case 3: blk.clk = clk;   blk.eval(); if (clk) put_leds(blk.led);       break;
        default: big.clk = clk;  big.eval(); if (clk) put_leds(big.sum >> 4);  break;
        }
    }
private:
    Vcounter8  c8;
    Vcounter32 c32;
    VTD4       td4;
    Vblink     blk;
    Vmany      big;
};
```

`clock56.cpp`:

```cpp
// 5-6 The clock changes with the size of the circuit — run 5 circuits freely, measured the same way
#include "models.h"

int main() {
    board_init();
    static Models m;
    m.reset();

    unsigned n = 0;
    while (true) {
        const unsigned sel = read_sel();
        gpio_put(PIN_CLK, 1);
        m.edge(sel, 1);
        gpio_put(PIN_CLK, 0);
        m.edge(sel, 0);
        if (++n == 1000) {          // toggle AUX every 1000 clocks (same as 5-5)
            n = 0;
            gpio_xor_mask(1u << PIN_AUX);
        }
    }
}
```

- The main loop has the same shape as in 5-5. The difference is that each pass reads the DIP switch first and calls only the selected circuit's `eval()`
- Reading the DIP switch and branching with `switch` add the same time to one clock for every circuit. What is compared is the difference between circuits
- The circuits not selected are stopped (no clock reaches them)

Built from an empty folder shared with 5-5, this gave `build/clock56.uf2` (107 008 bytes). **It has not been run on hardware.**

## Size of the circuits

The sizes of the five circuits (FFs and LUTs counted by yosys) and the reference values of one clock run on a PC are in 5-24.
The four small circuits hardly differ on a PC, and only `many` (N = 256) was slower by an order of magnitude (about 1290 ns, the others about 30 ns).
**The ratio of the PC values is not necessarily the ratio on the Pico 2**, so the Pico 2 values are measured and written in the table below.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO1 (AUX). Set the sample rate so that two AUX periods fit in the window (32 768 samples). For the assumed scale of Fig. 3, 100 kHz |
| Logic trigger | Rising edge of DIO1 |
| Cursors | Put X1 and X2 in the middle of two consecutive H levels. ΔX (delta X) is 2000 clocks |
| Switching | After changing the DIP switch, re-arm the trigger and capture again. One capture per circuit |

AUX toggles every 1000 clocks, so ΔX ÷ 2000 is the average of one clock. Changing the circuit also changes the AUX period, so readjust the time base so that two periods fit in the window.

## Expected Logic screen

**The scale of Fig. 3 is assumed** (one clock taken as 10 µs, drawn with an AUX period of 20 ms). To avoid drawing numbers that were not measured, no figure lines up the five circuits.
Capture the same screen for each circuit and write ΔX in the table below.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/logic/06-clock-vs-size.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 AUX period ÷ 2000 is 1 clock (scale assumed)
device: ad3
time: 5ms/div
start: -5ms
sample: 100kHz
signals:
  AUX: dio1 clock 50Hz
cursors: [5ms, 25ms]
trigger: AUX rising at 0s
```

</details>

## Values to check

**Not measured. Fill in the blanks by measuring.**

| Circuit (SW1 SW2 SW3) | AUX period (ΔX) | One clock (ΔX ÷ 2000) | Clock frequency |
| --- | --- | --- | --- |
| 8-bit counter (OFF OFF OFF) | (measure and write) | (measure and write) µs | (measure and write) kHz |
| 32-bit counter (OFF OFF ON) | (measure and write) | (measure and write) µs | (measure and write) kHz |
| TD4 (OFF ON OFF) | (measure and write) | (measure and write) µs | (measure and write) kHz |
| `blink` (OFF ON ON) | (measure and write) | (measure and write) µs | (measure and write) kHz |
| `many` N = 256 (ON) | (measure and write) | (measure and write) µs | (measure and write) kHz |

Worth looking at:

- Whether the value of the 8-bit counter is close to the one measured in 5-5. The main loop of this exercise should be longer by the time it takes to read the DIP switch
- Whether the differences among the four small circuits are as small as on the PC (5-24)
- How much one clock stretches with `many`. When 5-7 fixes the clock, the period must be longer than one clock of the heaviest circuit (5-9)

## Verification by simulation (including items out of scope)

Checked with Verilator 5.042 and the local Pico SDK 2.2.0, using `counter.v` (2-4), `blink.v` (2-7), `TD4.v` (5-8) and the text's `many.v`,
`models.h` and `clock56.cpp`. The switching of the main loop ran on a PC with stand-in GPIO (`sim/06-clock-vs-size.v`, `sim/06-clock-vs-size-pc.cpp`).
The `.uf2` and `arm-none-eabi-size` values were rebuilt from the text's `.cpp` and `.v` with the text's Docker images (Verilator 5.048 of `sfa-dev:local` and Pico SDK 2.2.0 of `wb-pico-sdk`, `arm-none-eabi-gcc` 13.2.1).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (all four, `-GW=8/32`, `-GCLK_HZ=1000`, default N = 16, `-GN=256`) | 0 warnings | 0 warnings | Agrees |
| DIP selection (SW1–SW3 → circuit) | 000 = counter8, 001 = counter32, 010 = TD4, 011 = blink, 1xx = many | `read_sel()` gives 0, 1, 2, 3, 4 and each circuit ran | Agrees |
| AUX period | Toggles every 1000 clocks | 4 times in 4000 loops (every circuit) | Agrees |
| `.uf2` size | 107 008 bytes | 107 008 bytes | Agrees |

### Verification with the emulator (picoemu)

`clock56.uf2` (five circuits) was loaded into picoemu (`danish9661/pico-emulator` at `b83786f` with `sim/picoemu-m33.patch` applied; steps in [5-2](02-counter-led.md#verification-with-the-emulator-picoemu)) and run on the Cortex-M33. Inputs were given with `-script` (in ms steps).
The check is `python3 sim/picoemu-check.py --picoemu ./picoemu --uf2 <folder of .uf2 files> 5-6`. picoemu is a functional model, so the real time of periods, jitter and frequency is out of scope.

| Item | Value in the text | picoemu result | Verdict |
| --- | --- | --- | --- |
| DIP selection | 000 = counter8, 001 = counter32, 010 = TD4, 011 = blink, 1xx = many | With the DIP given by `-script`, all five run and the LEDs change as each circuit should (counter8 and 32 show `count[7:4]`, blink toggles every 500 clocks, TD4's OUT goes 3, 6, C, 8, C, 6, 3, 1, and many shows `sum[7:4]` of the XOR of 256 counters) | Agrees |
| AUX period | Toggles every 1000 clocks | At clocks 1000, 2000, 3000 for all five circuits | Agrees |
| Size and length of one clock | many is slower by an order of magnitude (about 43 times on the PC) | Clocks per million instructions: counter8 about 3 700, many about 108 (about 34 times in instruction count) | Reference (same direction) |
| Time of one clock, frequency | Measure and write | Only model values come out | Out of scope (real time) |

Not checked:

- The time of one clock on the Pico 2 (hardware). The table of "Values to check" stays empty

## Sources

Original work. The TD4 is [Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4) (originally asfdrwe's [simpleTD4](https://github.com/asfdrwe/simpleTD4), MIT), modified in 5-8.
Synthesis is `synth_gowin` of [Yosys](https://yosyshq.net/yosys/).
