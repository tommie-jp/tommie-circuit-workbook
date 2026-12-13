---
book: fpga
chapter: 5
id: 5-11
title: A precise clock — PWM hardware ticks, its interrupt steps the circuit
tier: 100
source: 自作
board: BB
device: PICO
ja: a8b9fbb6efd52b4536c0ad6b687e60d0fad218f6
---

# 5-11 A precise clock — PWM hardware ticks, its interrupt steps the circuit

> [!WARNING]
> **This exercise has not been built on hardware.** The Pico 2 program was built up to the `.uf2`, but it has not been run.
> The frequencies and PWM settings in the tables are **design values calculated** from 150 MHz. The spread has not been measured.

The timer interrupt of 5-7 moves the CLK pin inside the interrupt, so each edge is late by the time it takes to enter the interrupt (5-10).

In this exercise **the hardware makes the edges**. The PWM of the Pico 2 counts the system clock with a counter
and changes the pin each time the count ends, so no software delay is added to the edge times.
The software only **calls `eval()` in the interrupt that comes once per turn of the counter**.

| Point compared | Timer interrupt of 5-7 | PWM of this exercise |
| --- | --- | --- |
| What makes the CLK edge | Software in the interrupt (`gpio_put`) | PWM hardware |
| What sets the edge time | Timer time + delay to enter the interrupt | The counter value only |
| Job of the interrupt | Output the edge + call `eval()` | Call `eval()` only |
| Choice of frequency | Half period in 1 µs steps | Integer fractions of the system clock (only values that divide evenly) |

## Making CLK with PWM

The frequency of a PWM slice is set by these three numbers.

```text
clock frequency = system clock ÷ (div × (wrap + 1))
H width         = level ÷ (wrap + 1)  (H while the counter is below level)
```

- `div` is an integer from 1 to 255. `wrap` is 16 bits, at most 65 535
- For a 50 % duty cycle, set `level` to `(wrap + 1) ÷ 2`
- GP16 is channel A of PWM slice 0. An interrupt comes each time the counter goes from `wrap` back to 0, and at that moment CLK rises to H

The system clock is the Pico SDK default of **150 MHz** (made by the PLL from a 12 MHz crystal). The program reads the value with `clock_get_hz(clk_sys)`
and searches `div` from 1 for a value where `sys ÷ (div × freq)` **divides evenly** and is at most 65 536 (if it does not divide evenly, the frequency is off in the ppm digits). The values at 150 MHz (calculated values):

| Frequency | Period | div | wrap | level |
| --- | --- | --- | --- | --- |
| 10 Hz | 100 ms | 240 | 62 499 | 31 250 |
| 20 Hz | 50 ms | 120 | 62 499 | 31 250 |
| 50 Hz | 20 ms | 48 | 62 499 | 31 250 |
| 100 Hz | 10 ms | 24 | 62 499 | 31 250 |
| 200 Hz | 5 ms | 12 | 62 499 | 31 250 |
| 500 Hz | 2 ms | 5 | 59 999 | 30 000 |
| 1 kHz | 1 ms | 3 | 49 999 | 25 000 |
| 2 kHz | 500 µs | 2 | 37 499 | 18 750 |

The error is 0 for all of them. 1 kHz is 150 000 000 ÷ (3 × 50 000) = 1000, the same frequency as 5-7.

The lowest frequency is 150 MHz ÷ (255 × 65 536) ≈ 8.98 Hz with `div = 255` and `wrap = 65 535` (calculated value).
**PWM alone cannot make 1 Hz.** Run at 1 kHz and count inside the Verilog (5-12).

## Stepping one clock

One PWM period is one CLK period. Inside the interrupt, call `eval()` for the rising edge and the falling edge one after the other.

| Decision | Content |
| --- | --- |
| Clock frequency | The 3 bits SW1–SW3 (SW1 is the upper digit, ON = 1) pick one of the 8 in the table above |
| Circuit | SW4 OFF: `counter8` of 2-4. SW4 ON: `blink` of 2-7 (`CLK_HZ = 1000`) |
| CLK pin (GP16) | Output by the PWM hardware (50 % duty cycle) |
| BUSY pin (GP17, AUX) | H only while `eval()` is computing inside the interrupt |
| LEDs (GP2–GP5) and GP18–GP21 | `count[7:4]` for `counter8`, `led` for `blink` (same as 5-6) |

**Note:** the CLK edges become precise, but **the time the LEDs change is later than the CLK edge by the delay to enter the interrupt and the computing time**,
and a spread remains (estimate). Comparing CLK and the LEDs in Logic shows it. The difference from a real FPGA (at the same time as the CLK edge) also shows up in 8-7.

## Schematic

Fig. 1 and Fig. 2 are the same as 5-5. The DIP switch selects the frequency and the circuit at startup.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/circuit/11-clock-pwm.svg)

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
  - text 9,12.6: GP10-GP13 use the internal pull-ups (L when ON)
style:
  pitch: 1.2
```

</details>

- The AD3 reads GP16 (CLK), GP17 (BUSY) and GP18–GP21 (the same values as the LEDs)
- The DIP switch is read only once at startup. After changing it, reconnect the USB (or touch RUN to GND for a moment)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/breadboard/11-clock-pwm.svg)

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

- The AD3 reads DIO0 (CLK, white), DIO1 (BUSY, orange) and DIO2 (green, a copy of the lowest LED)
- On the lower row the DIP switches are 4, 3, 2, 1 from the left. **The rightmost is SW1**

## Parts

Same as 5-5 (a Pico 2, four 330 Ω resistors, four red LEDs, a 4-way DIP switch, a full breadboard, the AD3). The supply is 3.3 V (the Pico 2 GPIO; for why 5 V is not applied, see 0-3).

## Pico 2 program

The folder and `board.h` are as in 5-5. Build as in ["Build it" of 5-1](01-verilator-on-pico.md#build-it), adding `hardware_pwm` to the link.

`clock511.cpp`:

```cpp
// 5-11 A precise clock — step one clock in the interrupt that comes once per PWM period
// 5-12 uses the same program (SW4 ON runs blink at 1 kHz)
#include "board.h"
#include "hardware/pwm.h"
#include "hardware/clocks.h"
#include "hardware/irq.h"
#include "Vcounter8.h"
#include "Vblink.h"

// The 3 bits SW1-SW3 (SW1 is the upper digit) select the clock frequency (Hz)
constexpr uint32_t FREQ_HZ[8] = {10, 20, 50, 100, 200, 500, 1000, 2000};

static Vcounter8 c8;
static Vblink    blk;
static bool      g_use_blink = false;
static uint      g_slice = 0;

static void on_wrap() {
    pwm_clear_irq(g_slice);
    gpio_put(PIN_AUX, 1);                       // BUSY: H only while computing
    if (g_use_blink) {
        blk.clk = 1; blk.eval();
        blk.clk = 0; blk.eval();
        put_leds(blk.led);
    } else {
        c8.clk = 1; c8.eval();
        c8.clk = 0; c8.eval();
        put_leds(c8.count >> 4);
    }
    gpio_put(PIN_AUX, 0);
}

// Find an integer div (1-255) for which sys_hz ÷ (div × freq) divides evenly and is at most 65536
static bool find_div(uint32_t sys_hz, uint32_t freq, uint32_t* div, uint32_t* top) {
    for (uint32_t d = 1; d <= 255; d++) {
        const uint64_t denom = (uint64_t)d * freq;
        if (sys_hz % denom != 0) continue;
        const uint64_t period = sys_hz / denom;     // counts in one PWM period
        if (period < 2 || period > 65536) continue;
        *div = d;
        *top = (uint32_t)(period - 1);
        return true;
    }
    return false;
}

int main() {
    board_init();
    c8.rst = 1; blk.rst = 1;
    c8.clk = 0; c8.eval(); c8.clk = 1; c8.eval(); c8.clk = 0; c8.eval();
    blk.clk = 0; blk.eval(); blk.clk = 1; blk.eval(); blk.clk = 0; blk.eval();
    c8.rst = 0; blk.rst = 0;

    const unsigned sw = read_sw();
    g_use_blink = (sw & 0x1u) != 0;                 // SW4 ON: blink of 2-7 (CLK_HZ = 1000)
    const uint32_t freq = FREQ_HZ[(sw >> 1) & 0x7u];

    const uint32_t sys_hz = clock_get_hz(clk_sys);
    uint32_t div = 0, top = 0;
    if (!find_div(sys_hz, freq, &div, &top)) {      // do not allow frequencies that do not divide evenly
        put_leds(0xF);
        while (true) tight_loop_contents();
    }

    // The PWM hardware drives the CLK pin. The interrupt comes at the start of each period (the start of H)
    gpio_set_function(PIN_CLK, GPIO_FUNC_PWM);
    g_slice = pwm_gpio_to_slice_num(PIN_CLK);
    pwm_config cfg = pwm_get_default_config();
    pwm_config_set_clkdiv_int(&cfg, div);
    pwm_config_set_wrap(&cfg, top);
    pwm_init(g_slice, &cfg, false);
    pwm_set_chan_level(g_slice, pwm_gpio_to_channel(PIN_CLK), (top + 1) / 2);   // 50 %
    pwm_clear_irq(g_slice);
    pwm_set_irq_enabled(g_slice, true);
    irq_set_exclusive_handler(PWM_DEFAULT_IRQ_NUM(), on_wrap);
    irq_set_enabled(PWM_DEFAULT_IRQ_NUM(), true);
    pwm_set_enabled(g_slice, true);

    while (true) tight_loop_contents();
}
```

- For a frequency with no `div`, the program lights all the LEDs and stops
- The interrupt does not touch the CLK pin. BUSY means the same as in 5-7
- The interrupt number is taken with `PWM_DEFAULT_IRQ_NUM()` (`PWM_IRQ_WRAP_0` on the Pico 2)

Add these 2 lines at the end of `CMakeLists.txt`.

```cmake
add_soft_fpga(clock511 clock511.cpp counter8 blink)
target_link_libraries(clock511 hardware_pwm)   # use the PWM hardware
```

Building with the steps of 5-1 produced `build/clock511.uf2` (96 256 bytes) (Verilator 5.048, Pico SDK 2.2.0).
`arm-none-eabi-size` gives text 51 920 bytes and bss 2 520 bytes. **It has not been run on hardware.**

## Instrument settings

The instrument is the Logic of the AD3.

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO0 (CLK), DIO1 (BUSY) and DIO2 (copy of the LED). Sample at 1 MHz (the window is about 33 ms at 100 Hz) |
| Logic trigger | Rising edge of DIO0 |
| Time base | Fit 2 periods of CLK. Fig. 3 uses 2 ms/div |
| Cursors | Put X1 and X2 in the middle of two successive H. ΔX is the period |
| Spread | Tally it with `jitter.py` of 5-10 |

## Expected Logic screen

Fig. 3 is CLK at 100 Hz (SW2 and SW3 ON) (design value, 150 MHz ÷ (24 × 62 500)). **The BUSY width and the LED delay are not drawn because they have not been measured.**

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/logic/11-clock-pwm.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 The 100 Hz PWM CLK has a period of 10 ms
device: ad3
time: 2ms/div
start: -2ms
sample: 1MHz
signals:
  CLK: dio0 clock 100Hz
cursors: [2.5ms, 12.5ms]
trigger: CLK rising at 0s
```

</details>

- The cursors are in the middle of H, and their 10 ms spacing is one CLK period
- When BUSY (DIO1) is added on hardware, it goes H some time after the CLK rising edge. This delay is the time to enter the interrupt

## Values to check

**The blanks have not been measured. Measure and fill them in** (this book's rule: the time of one clock is written only after it is measured).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| CLK period (SW set to 011, 100 Hz) | 10.000 ms (design value) | The PWM sets the frequency |
| CLK period (SW set to 110, 1 kHz) | 1.000 ms (design value) | The same frequency as 5-7 |
| Spread of the period (max − min) | (measure and write) µs | Compare with the main loop and the timer interrupt of 5-10. Expected to be smaller because no software delay is added |
| Offset of the average period from the design value | (measure and write) ppm | The accuracy of the crystal. How to measure and read it is in 5-12 |
| Delay from the CLK rising edge to the BUSY rising edge | (measure and write) µs | The time to enter the interrupt. It becomes the delay of the LED change |
| H width of BUSY (`counter8`) | (measure and write) µs | Two calls of `eval()`. Sets the upper limit of 5-9 |

Add the values of this exercise to the spread table of 5-10 and line up the three methods.

## Verification by simulation (including items out of scope)

The search of `find_div()` in the text was recalculated and `clock511.cpp` was rebuilt. The PC check used a local Verilator 5.042;
the `.uf2` and `arm-none-eabi-size` come from a build in the Docker image of the text (same as 5-9).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| `div`, `wrap`, `level` at 150 MHz (8 rows) | 10 Hz = 240, 62 499, 31 250 … 2 kHz = 2, 37 499, 18 750 | All 8 rows the same (the `find_div` search, smallest `div` first) | Agrees as calculated values |
| Lowest frequency | about 8.98 Hz | 150 MHz ÷ (255 × 65 536) = 8.976 Hz | Agrees as a calculated value |
| Slice and channel of GP16 | slice 0, channel A | Pico SDK `PWM_GPIO_SLICE_NUM` = `(16 >> 1) & 7` = 0; even, so channel A | Agrees |
| Interrupt number | `PWM_DEFAULT_IRQ_NUM()` (`PWM_IRQ_WRAP_0` on the Pico 2) | Same as the definition in `pwm.h` | Agrees |
| Build of the `.cpp` (adding `hardware_pwm`) | no errors | no errors | Agrees |
| Size of the `.uf2` | 96 256 bytes, text 51 920, bss 2 520 bytes | 96 256 bytes, text 51 920, bss 2 520 bytes | Agrees |

### Verification with the emulator (picoemu)

`clock511.uf2` was loaded into picoemu (version and steps in [5-2](02-counter-led.md#verification-with-the-emulator-picoemu)) and run, with inputs given by `-script`.
The check is `python3 sim/picoemu-check.py --picoemu ./picoemu --uf2 <folder with the .uf2 files> 5-11`. picoemu is a functional model; real time is out of scope.

| Item | Value in the text | picoemu result | Verdict |
| --- | --- | --- | --- |
| `div`, `wrap`, `level` at 150 MHz (8 rows) | 10 Hz = 240, 62 499, 31 250 … 2 kHz = 2, 37 499, 18 750 | The values written to the PWM registers are the same in all 8 rows (`PICOEMU_PWM_LOG=1`) | Agrees |
| CLK period, BUSY, `blink` period | design values such as 1 kHz | The picoemu PWM counter does not run and no interrupt comes. Neither CLK nor BUSY changes | Out of scope (picoemu does not model it) |

Not verified:

- CLK period, spread and BUSY delay (hardware). The PWM counter itself is not simulated

## Sources

Original work. The PWM slice, interrupt and divider are specified in the Pico SDK `hardware_pwm` and the [RP2350 datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf) (PWM chapter).
The default system clock (150 MHz, 12 MHz crystal) is from `hardware/platform_defs.h` of Pico SDK 2.2.0. `blink.v` is from 2-7, `counter.v` from 2-4.

See also: [Raspberry Pi Pico SDK (GitHub)](https://github.com/raspberrypi/pico-sdk), [Pulse-width modulation (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/パルス幅変調)
