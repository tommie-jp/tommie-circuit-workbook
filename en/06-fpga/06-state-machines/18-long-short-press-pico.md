---
book: fpga
chapter: 6
id: 6-18
title: Long and short press on the Pico 2 — one button and three LEDs
tier: 100
source: 自作
board: BB
device: PICO
ja: 4214c6a1ac52160596adda15062b55df7db47f9a
---

# 6-18 Long and short press on the Pico 2 — one button and three LEDs

> [!WARNING]
> **This exercise has not been built on hardware.**
> The Pico 2 program was checked as far as building the `.uf2`, but it has not been written to the board and run. Nothing was measured with the AD3 either.
> The "Values to check" are simulation values and design values, not measured values.

The long/short press state machine (FSM) designed in [6-6](06-long-short-press.md) and checked there by simulation on a PC (`press_top`) goes onto the Soft-FPGA of the Pico 2 and runs.
The breadboard is the same as in 6-2 and 6-3; only the roles of the LEDs change. The clock is fixed at **1 kHz** with the method of 5-7. Once it runs, the AD3 Logic reads the times of the press and of the three LEDs.

## Schematic

The circuit is the same as in 6-2 and 6-3. Only the roles of the LEDs changed.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/circuit/18-long-short-press-pico.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 GP0 reads the button, LEDs on GP15, GP14, GP16
parts:
  U1: pico2 4,6 mirror
  SHT: port 6.5,9.8
  LNG: port 6.5,9.4
  BTN: port 6.5,2.2
  RPT: port 1.5,9.8
  G0: ground 1.5,3.4
  SHT: port 8.5,3
  D1: led 8.5,3 8.5,5 green
  R1: resistor 8.5,5 8.5,7 330
  G1: ground 8.5,7
  LNG: port 11,3
  D2: led 11,3 11,5 yellow
  R2: resistor 11,5 11,7 330
  G2: ground 11,7
  RPT: port 13.5,3
  D3: led 13.5,3 13.5,5 red
  R3: resistor 13.5,5 13.5,7 330
  G3: ground 13.5,7
  BTN: port 16,3
  SW1: button 16,4 16,6 l=$\mathrm{SW1}$
  G4: ground 16,6
  AD:
    type: device
    at: 19.5,9
    label: AD3
    pins: [DIO0, DIO1, DIO2, DIO3, GND]
  SHT: port 18,8.17
  LNG: port 18,8.58
  RPT: port 18,9
  BTN: port 18,9.42
  G5: ground 18,10.4
wires:
  - U1.GP15 |- 6.5,9.8
  - U1.GP14 |- 6.5,9.4
  - U1.GP0 |- 6.5,2.2
  - U1.GP16 |- 1.5,9.8
  - U1.GND38 |- 1.5,3 -- 1.5,3.4
  - 16,3 -- 16,4
  - AD.DIO0 |- 18,8.17
  - AD.DIO1 |- 18,8.58
  - AD.DIO2 |- 18,9
  - AD.DIO3 |- 18,9.42
  - AD.GND |- 18,9.83 -- 18,10.4
style:
  pitch: 1.2
  grid: on
```

</details>

- Instead of drawn wires, terminals with the same name are connected
- `SHT` is D1 (short press), `LNG` is D2 (long press), `RPT` is D3 (repeat), `BTN` is the push button
- The push button sits between GP0 and GND. GP0 is pulled up inside the Pico 2 (6-2). Released it reads 1, pressed it reads 0
- The AD3 reads the button voltage on DIO3 and the signals of the three LEDs on DIO0 to DIO2. The LED signals are the ones already stretched to 100 ms,
  and the time of the rising edge is the time of the event (the 1 ms pulse itself stays inside the Pico 2 and is not put out on a pin)

## Parts

Same as 6-2 and 6-3.

| Part | Value / part number | Qty | Role |
| --- | --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | 1 | Runs the Soft-FPGA. Powered from USB |
| D1 to D3 | 5 mm LED green, yellow, red | 1 each | Short press, long press, repeat |
| R1 to R3 | 330 Ω, E24, 1/4 W | 3 | Set the LED current |
| SW1 | Tactile switch (4 pins) | 1 | The button you press for different lengths |
| — | Breadboard (full, 63 columns) | 1 | |
| — | Jumper wires | about 15 | |
| AD | Analog Discovery 3 | 1 | Measures the 4 lines with Logic |

The supply is 3.3 V (the Pico 2 GPIO). It departs from the book's default of 5 V because 5 V on a Pico 2 pin destroys it (0-3).

The LED resistor was chosen for 3.3 V. Taking the LED forward voltage as 2.0 V and the wanted current as about 4 mA,
(3.3 V − 2.0 V) ÷ 4 mA = 325 Ω. The nearest E24 value is 330 Ω, and the current is (3.3 − 2.0) ÷ 330 ≈ 3.9 mA (calculated value).
Each LED lights for only 100 ms and the three never light at the same time, so both the current per GPIO and the total stay at about 4 mA.

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/breadboard/18-long-short-press-pico.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 Board of 6-3. D1, D2, D3 show short, long, repeat
board: full
parts:
  MCU: pico2 @ h5
  SW1: button @ e1
  D1: led f30(A) f32(K) green i=3.9mA vf=2.0V
  R1: resistor j32 -b32 330
  D2: led f36(A) f38(K) yellow i=3.9mA vf=2.0V
  R2: resistor j38 -b38 330
  D3: led g42(A) g44(K) red i=3.9mA vf=2.0V
  R3: resistor j44 -b44 330
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO3, DIO0, DIO1, DIO2, GND]
wires:
  - a7 -- -t7 black
  - a1 -- -t1 black
  - -t63 -- -b63 black
  - i5 -- i3 blue
  - i24 -- i30 white
  - j23 -- j26 orange
  - h26 -- h36 orange
  - b24 -- b42 gray
  - e42 -- f42 gray
  - AD.DIO3 -- j3 purple
  - AD.DIO0 -- j30 green
  - AD.DIO1 -- j36 green
  - AD.DIO2 -- j42 green
  - AD.GND -- -b50 black
```

</details>

- The same wiring as Fig. 3 of 6-2. D1 (column 30) is GP15, D2 (column 36) is GP14, D3 (column 42) is GP16, the button (column 3) is GP0
- GND goes from pin 38 of the Pico 2 (column 7) to the top − rail. The top and bottom − rails are joined at the right end (column 63).
  No positive supply is distributed on the breadboard, so there is no red wire
- AD3 DIO3 (purple) goes into the button's column 3, and DIO0 to DIO2 (green) into the columns of the three LEDs, in row j
- Power comes from the USB of the Pico 2. The current through the breadboard is that of one LED, about 4 mA (calculated value), and the signals are below 10 Hz (the fastest is the repeat every 0.2 s), well within the range of a breadboard

## Pico 2 program

It is built the same way as in 6-2 and 6-3 (5-3, 5-7).

| Verilog | Pico 2 | Direction | Setting |
| --- | --- | --- | --- |
| `clk` | (no pin) | — | A timer interrupt every 500 µs writes 0 and 1 alternately and evaluates (5-7). 1 kHz |
| `rst` | (no pin) | — | 1 only for the first 2 clocks after start-up |
| `btn_n` | GP0 | input | internal pull-up enabled |
| `led_short` | GP15 | output | D1 |
| `led_long` | GP14 | output | D2 |
| `led_repeat` | GP16 | output | D3 |
| `o_state` `o_pulse` | (no pin) | — | not used |

`press66.cpp`:

```cpp
// 6-6 long and short press — run press_top at a fixed 1 kHz with the repeating timer of 5-7
#include "pico/stdlib.h"
#include "Vpress_top.h"

constexpr uint PIN_BTN    = 0;     // GP0: SW1. internal pull-up, L when pressed
constexpr uint PIN_LONG   = 14;    // GP14: D2 (yellow)
constexpr uint PIN_SHORT  = 15;    // GP15: D1 (green)
constexpr uint PIN_REPEAT = 16;    // GP16: D3 (red)
constexpr int64_t HALF_US = 500;   // half period 500 µs → clock 1 kHz

static VerilatedContext ctx;
static Vpress_top top{&ctx};
static unsigned g_clk = 0;

static bool on_half(repeating_timer_t*) {
    g_clk ^= 1u;
    if (g_clk) top.btn_n = gpio_get(PIN_BTN);   // read once, just before the rising edge
    top.clk = g_clk;
    top.eval();
    gpio_put(PIN_SHORT,  top.led_short);
    gpio_put(PIN_LONG,   top.led_long);
    gpio_put(PIN_REPEAT, top.led_repeat);
    return true;                                // call again
}

int main() {
    gpio_init(PIN_BTN);
    gpio_set_dir(PIN_BTN, GPIO_IN);
    gpio_pull_up(PIN_BTN);
    for (uint p : {PIN_SHORT, PIN_LONG, PIN_REPEAT}) {
        gpio_init(p);
        gpio_set_dir(p, GPIO_OUT);
    }

    // hold reset for 2 clocks
    top.btn_n = 1;
    top.rst = 1;
    for (int i = 0; i < 2; i++) {
        top.clk = 0; top.eval();
        top.clk = 1; top.eval();
    }
    top.rst = 0;

    repeating_timer_t timer;
    add_repeating_timer_us(-HALF_US, on_half, nullptr, &timer);   // negative period: interval between call starts (5-7)
    while (true) tight_loop_contents();
}
```

- The button is read once, at the start of the half period with the rising edge. At 1 kHz that is once per 1 ms. As in 6-3, bounces shorter than 1 ms may not be read
- The interrupt does only `gpio_get`, `eval()` and `gpio_put`. The main loop does nothing

The build follows the steps of 5-1. Put `press66.cpp` and four `.v` files (`press_fsm.v`, `pulse_stretch.v`, `press_top.v` of 6-6 and `debounce.v` of 6-3, each copied from the code blocks in the text) in a working folder, together with `CMakeLists.txt`, `pico_tls.cpp`,
`stub_mutex.h`, `cxx_minimal.cpp` and `verilated.cpp` of 5-1, and replace the last line of `CMakeLists.txt` and `verilate.sh` with the following.

```cmake
add_soft_fpga(press66 press66.cpp press_top)
```

`verilate.sh`:

```bash
#!/bin/sh
# turn the Verilog into C++ (type this inside the sfa-dev container)
set -e
rm -rf vlinc && cp -r /usr/local/share/verilator/include vlinc
verilator --cc --no-timing --no-trace -Wall --prefix Vpress_top --top-module press_top --Mdir v_press_top \
  press_top.v press_fsm.v pulse_stretch.v debounce.v
```

What you type is the two lines of "Build it" in 5-1 (`sh verilate.sh` in `sfa-dev:local`, `cmake` in `wb-pico-sdk`).
Built from an empty folder, it produced `build/press66.uf2` (95 744 bytes). `press66.cpp` gave no warnings. **It has not been run on hardware.**

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO3 (button), DIO0 (D1, short press), DIO1 (D2, long press), DIO2 (D3, repeat). DIO at 3.3 V. Share GND (0-4) |
| Time base | 400 ms/div (4 s over 10 divisions). Sampling 5 kS/s (20 000 samples in 4 s, which fits in the 32 768 samples per line of the AD3) |
| Trigger | DIO3 falling (start of the short press). Show 0.2 s before the trigger |

The fastest change is the 100 ms of an LED, and 5 kS/s is 500 times that. Button bounces (a few ms) are also read every 0.2 ms,
but at 400 ms/div they are finer than 1/100 of a division and collapse into a single line on the screen. To see the bounces, use the 5 ms/div of 6-3.

## Expected Logic screen

The times are copied from cases 1 and 2 of the 6-6 simulation (a 300 ms short press and a 2.5 s long press). Button bounces cannot be seen at this time base, so they are not drawn
(only the times of press and release are drawn). The LED times are simulation values.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/06-state-machines/logic/18-long-short-press-pico.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 Short D1, long D2 at 1 s, D3 every 0.2 s
device: ad3
time: 400ms/div
start: -200ms
sample: 5kHz
signals:
  BTN: dio3 edges -1s=1 0s=0 300ms=1 800ms=0 3300ms=1
  SHT: dio0 edges 0s=0 322.5ms=1 422.5ms=0
  LNG: dio1 edges 0s=0 1825.5ms=1 1925.5ms=0
  RPT: dio2 edges 0s=0 2025.5ms=1 2125.5ms=0 2225.5ms=1 2325.5ms=0 2425.5ms=1 2525.5ms=0 2625.5ms=1 2725.5ms=0 2825.5ms=1 2925.5ms=0 3025.5ms=1 3125.5ms=0 3225.5ms=1 3325.5ms=0
cursors: [2075.5ms, 2275.5ms]
trigger: BTN falling at 0s
```

</details>

- Short press (0 to 300 ms): SHT lights for 100 ms, 22.5 ms after the release at 300 ms. Nothing comes out while the button is held
- Long press (from 800 ms): LNG lights for 100 ms, 1025.5 ms after the press (at 1825.5 ms). From 200 ms after that, RPT lights 7 times, every 0.2 s. Nothing comes out after the release at 3300 ms, nor at the release itself
- X1 (2075.5 ms) and X2 (2275.5 ms) are the middles of the first and second RPT. ΔX (delta X) = 200 ms, and 1/ΔX = 5 Hz is the interval `REPEAT_MS = 200`

## Values to check

Simulation values and design values. Nothing has been measured on hardware. On hardware, read with Logic the times of the button press, the release and the rising edges of the three LEDs, and add them to the table. The event counts (short press, long press, repeat, glitch) are in "Values to check" of 6-6.

| Measure | Simulation / design value | Hardware (measure and fill in) |
| --- | --- | --- |
| Release to D1 lighting (short press) | 22.5 ms (bouncing press; 21.1 ms from the last bounce) | |
| Press to D2 lighting (long press) | 1025.5 ms (bouncing press), 1022.5 ms (clean press) | |
| D3 interval (ΔX of Fig. 3) | 200 ms (design value `REPEAT_MS`; 1/ΔX = 5 Hz) | |
| How long an LED stays lit | 100 ms (design value `SHOW_MS`) | |
| Current of one LED | about 3.9 mA (calculated value) | |

On hardware the times depend on the accuracy of the clock fixed in 5-7. If one clock is off from 1.000 ms, the 1 s and the 0.2 s are off by the same ratio.

## Verification by simulation (including items out of scope)

The `.uf2` was rebuilt with the Docker images of the text (Verilator 5.048 in `sfa-dev:local`, Pico SDK 2.2.0 in `wb-pico-sdk`, `arm-none-eabi-gcc` 13.2.1).
The `-Wall` of `verilate.sh` did not stop the build with 5.048 either. The behavior of the state machine is checked in 6-6.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| Size of the `.uf2` | 95 744 bytes | 95 744 bytes (text 51 504, bss 2 840) | Agrees |
| Compiling the `.cpp` | no warnings | linked without errors (whether there were warnings was not looked at) | Passed |

### Verification with the emulator (picoemu)

`press66.uf2` (the `press66.cpp` of the text, set to 1 kHz with the method of 5-7) was loaded into picoemu (`danish9661/pico-emulator` at `b83786f` with `sim/picoemu-m33.patch` applied; steps in [5-2](../05-soft-fpga-pico/02-counter-led.md#verification-with-the-emulator-picoemu)) and run on the Cortex-M33. The inputs were given with `-script` (in 1 ms steps).
The check is `python3 sim/picoemu-check.py --picoemu ./picoemu --uf2 <folder with the .uf2 files> 6-18`. picoemu is a functional model; real-time period, jitter and frequency were left out of scope.

| Item | Value in the text | picoemu result | Verdict |
| --- | --- | --- | --- |
| Event counts for the five ways of pressing (bounces given in 1 ms steps) | short press 300 ms: 1, 0, 0; long press 2.5 s: 0, 1, 7; 0.9 s: 1, 0, 0; 1.1 s: 0, 1, 0; glitch 5 ms: 0, 0, 0 (short, long, repeat) | all five the same | Agrees |
| `repeat` interval | 200 ms | 200.0 ms all 7 times | Agrees |
| Release to D1 | 22.5 ms (bouncing press) | 22.8 ms (a 0.3 ms difference because the bounces were given in 1 ms steps) | Agrees |
| Press to D2 (clean press) | 1022.5 ms | 1022.8 ms | Agrees |
| How long an LED stays lit | 100 ms | 100.0 ms | Agrees |

What could not be checked:

- Writing to the Pico 2, measuring with the AD3, and the accuracy of one clock on hardware

## Sources

Original work. The state machine is from 6-6, the debouncing `debounce.v` from 6-3, the method of fixing the clock at 1 kHz from 5-7,
and the Pico 2 build from 5-1 (`stub_mutex.h`, `cxx_minimal.cpp`, `verilated.cpp` of Soft-FPGA-Reversi, commit `5be3b16`).
The way of running Verilog on the Pico 2 follows `verilator-TD4/main.cpp` of [tommie-jp/Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4).
