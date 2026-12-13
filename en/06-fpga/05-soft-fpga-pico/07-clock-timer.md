---
book: fpga
chapter: 5
id: 5-7
title: Fixing the clock — running at a fixed interval with a timer interrupt
tier: 50
source: 自作
board: BB
device: PICO
ja: c976efa98ad7b1d0ac5c5285238c801548124d10
---

# 5-7 Fixing the clock — running at a fixed interval with a timer interrupt

> [!WARNING]
> **This exercise has not been built on hardware.** The Pico 2 program was checked to build as far as the `.uf2`, but it has not been written to the board and run.
> The 1 kHz and 1 Hz in "Values to check" are design values set by the program, not measured values. The computation time (the BUSY width) has not been measured.

5-5 and 5-6 showed that one clock of the Soft-FPGA is set by the computation time and changes when the circuit changes. As it is, neither a 1 Hz blink nor a UART at a set baud rate can be made.

So **the clock is separated from the speed of the computation**. A repeating timer of the Pico 2 raises an interrupt every 500 µs, and each interrupt computes one edge, rising and falling in turn.
The clock period becomes the 1 ms (1 kHz) set by the timer, independent of the size of the circuit. If the computation finishes early, the rest of the time is spent waiting.

| Decision | Content |
| --- | --- |
| Clock | 1 kHz (half period 500 µs). Set by `HALF_US` |
| CLK pin (GP16) | Toggles at the start of the interrupt. A square wave with H and L of 500 µs each |
| BUSY pin (GP17, AUX) | H only while `eval()` is computing. The differences of 5-6 appear in the BUSY width, not in the period |
| Circuit | The same five as in 5-6, selected with the DIP switch. This exercise uses the upper four with SW1 OFF |
| `blink` | The `blink` of 2-7 with `CLK_HZ = 1000`. If the clock really is 1 kHz, the LED blinks at 1 Hz |

There is one condition: **the computation (the BUSY width) must be shorter than the half period of 500 µs.** If it is longer, the interrupts cannot keep up and the period stretches.
Whether `many` (N = 256, SW1 ON) fits in 500 µs has not been measured. Finding the limit is the subject of 5-9.

## Schematic

Fig. 1 and Fig. 2 are the same as in 5-5.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/circuit/07-clock-timer.svg)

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

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/breadboard/07-clock-timer.svg)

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

- The wiring is the same as in 5-5. The AD3 reads DIO0 (CLK), DIO1 (BUSY) and DIO2 (OUT0, the LED of `blink`)
- With `blink` selected, the leftmost LED on the breadboard (OUT0) blinks

## Parts

Same as 5-5. The supply is 3.3 V (the Pico 2 GPIO).

## Pico 2 program

The working folder is shared with 5-5; `board.h` stays as in 5-5 and `models.h` as in 5-6. The build commands are in ["Build it" in 5-1](01-verilator-on-pico.md#build-it).
The main loop is replaced by a repeating timer interrupt.

`clock57.cpp`:

```cpp
// 5-7 Fixing the clock — run one half period at a time from a repeating timer interrupt
#include "models.h"

constexpr int64_t HALF_US = 500;    // half period 500 µs -> clock 1 kHz

static Models m;
static volatile unsigned g_sel = 0;
static unsigned g_clk = 0;

static bool on_half(repeating_timer_t*) {
    g_clk ^= 1u;                    // rising and falling edges in turn
    gpio_put(PIN_CLK, g_clk);
    gpio_put(PIN_AUX, 1);           // BUSY: H only while computing
    m.edge(g_sel, g_clk);
    gpio_put(PIN_AUX, 0);
    return true;                    // call again next time
}

int main() {
    board_init();
    m.reset();

    repeating_timer_t timer;
    // A negative period means "from the start of one call to the start of the next". The computation time does not shift the period
    add_repeating_timer_us(-HALF_US, on_half, nullptr, &timer);

    while (true) {
        g_sel = read_sel();         // the switches are read in the main loop
        sleep_ms(10);
    }
}
```

- Passing a **negative period** to `add_repeating_timer_us` makes "from the start of one call to the start of the next" 500 µs (the description in `pico/time.h` of Pico SDK 2.2.0). A positive period means "from the end of one call to the start of the next", which adds the computation time to the period
- Inside the interrupt, only `gpio_put` and `eval()` run. The main loop reads the DIP switch every 10 ms and stores it in `g_sel`
- The CLK pin changes **before** `eval()`, so the edge times on the pin almost match the timer times. The length of `eval()` appears in the BUSY width

Built from an empty folder shared with 5-5, this gave `build/clock57.uf2` (107 520 bytes). **It has not been run on hardware.**

That `blink` becomes 1 Hz was checked with Verilator on a PC. Running `blink` with `CLK_HZ = 1000` for 5000 clocks, the LED toggled every 500 clocks (9 times in 5000 clocks; the first toggle at the 500th rising edge after reset is released).

## Instrument settings

The instrument is the Logic of the AD3. The period is known, so the time base can be set in advance.

| What to look at | Setting |
| --- | --- |
| CLK (Fig. 3) | Enable DIO0. Sample rate 1 MHz, 500 µs/div. Trigger on the rising edge of DIO0. Cursors at 250 µs and 1.25 ms (the middle of H) |
| BUSY | Add DIO1. At the same 1 MHz sample rate, read the BUSY width in 1 µs steps. If it is too short to read, raise the sample rate |
| `blink` (Fig. 4) | Enable DIO2. Sample rate 1 kHz, 500 ms/div (a 5 s window). Trigger on the rising edge of DIO2. Cursors at 250 ms and 1.25 s |

## Expected Logic screen

The periods of Fig. 3 and Fig. 4 are drawn at the design values set by the program (1 kHz and 1 Hz). The BUSY width has not been measured, so it is not drawn.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/logic/07-clock-timer-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 Run by the timer, CLK is fixed at 1 kHz
device: ad3
time: 500us/div
start: -500us
sample: 1MHz
signals:
  CLK: dio0 clock 1kHz
cursors: [250us, 1.25ms]
trigger: CLK rising at 0s
```

</details>

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/logic/07-clock-timer-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 The 2-7 blink (CLK_HZ 1000) blinks at 1 Hz
device: ad3
time: 500ms/div
start: -1s
sample: 1kHz
signals:
  MON0: dio2 edges -1s=0 0s=1 500ms=0 1s=1 1500ms=0 2s=1 2500ms=0 3s=1 3500ms=0
cursors: [250ms, 1.25s]
trigger: MON0 rising at 0s
```

</details>

- On the time base of Fig. 4, CLK puts 500 periods in one division and the trace becomes a solid fill, so it is not shown
- t = 0 is where the LED turns on (the trigger). It turns on and off every 0.5 s

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| CLK period (ΔX (delta X) of Fig. 3) | 1.000 ms (design value) | The timer sets the clock |
| CLK period compared across the four circuits | 1.000 ms for all four (design value) | The period does not depend on the size of the circuit. The differences measured in 5-6 disappear here |
| BUSY H width | (measure and write) µs per circuit | The computation time. Should be about half of one clock measured in 5-6 (estimate) |
| Is the BUSY width shorter than 500 µs | (measure and write) for the four circuits | If shorter, the circuit can run at this period |
| `blink` LED period (ΔX of Fig. 4) | 1.000 s (design value) | The `blink` of 2-7 runs at 1 Hz |
| Variation of the CLK period | (measure and write) | The shift in when the interrupt comes. Details in 5-10 |

How far the measured period is from 1.000 ms is set by the accuracy of the Pico 2's crystal. 5-12 measures it.
With the clock fixed, circuits ruled by time, such as the timer of Chapter 6 and the UART of Chapter 7, can run on the Pico 2.

## Verification by simulation (including items out of scope)

The checks run on a PC used the local Verilator 5.042. The `.uf2` size was rebuilt with the text's Docker. The text's `models.h` and `clock57.cpp` ran on a PC with stand-in GPIO and timer (`sim/pcstub/`),
with `blink` (`CLK_HZ` = 1000) selected, for 5000 clocks (`sim/07-clock-timer-pc.cpp`).
The `.uf2` and `arm-none-eabi-size` values were rebuilt from the text's `.cpp` and `.v` with the text's Docker images (Verilator 5.048 of `sfa-dev:local` and Pico SDK 2.2.0 of `wb-pico-sdk`, `arm-none-eabi-gcc` 13.2.1).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| `blink` for 5000 clocks | LED toggles every 500 clocks, 9 times | 9 times (the 501st rising-edge call is the first toggle, then every 500) | Agrees |
| First toggle | 500th rising edge after reset is released | The 501st call is the 500th rising edge (the 1st call leaves the clock at 1, so it is not a rising edge) | Agrees |
| Negative period | From the start of one call to the start of the next | The same description in `time.h` of Pico SDK 2.2.0 (`<0` is the interval between call starts) | Agrees |
| `HALF_US` | 500 µs → 1 kHz | Twice the 500 µs half period = 1 ms (calculated) | Agrees |
| `.uf2` size | 107 520 bytes | 107 520 bytes | Agrees |

### Verification with the emulator (picoemu)

`clock57.uf2` was loaded into picoemu (`danish9661/pico-emulator` at `b83786f` with `sim/picoemu-m33.patch` applied; steps in [5-2](02-counter-led.md#verification-with-the-emulator-picoemu)) and run on the Cortex-M33. Inputs were given with `-script` (in ms steps).
The check is `python3 sim/picoemu-check.py --picoemu ./picoemu --uf2 <folder of .uf2 files> 5-7`. picoemu is a functional model, so the real time of periods, jitter and frequency is out of scope.

| Item | Value in the text | picoemu result | Verdict |
| --- | --- | --- | --- |
| CLK period | 1.000 ms (design value) | 999–1001 µs (with counter8 or blink selected; the ±1 is because the picoemu clock ticks in µs) | Agrees |
| `blink` LED period (SW = 011) | 1.000 s (design value) | Toggles every 500 ms (500.981, 1000.981, 1500.981 ms …) = period 1.000 s | Agrees |
| BUSY width, CLK variation | Measure and write | Only model values come out | Out of scope (real time) |

Not checked:

- CLK period, BUSY width and variation (hardware). The measurement cells of "Values to check" stay empty

## Sources

Original work. The repeating timer is `pico_time` (`add_repeating_timer_us`) of the Raspberry Pi Pico SDK. `blink.v` is from 2-7, and the circuit switching from 5-6.

See also: [Raspberry Pi Pico SDK (GitHub)](https://github.com/raspberrypi/pico-sdk)
