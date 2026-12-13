---
book: fpga
chapter: 5
id: 5-10
title: Measuring the spread of the clock period (jitter)
tier: 100
source: 自作
board: BB
device: PICO
ja: 3009c54b9e77d573c8e76fe33cc1f9bbeb8666f6
---

# 5-10 Measuring the spread of the clock period (jitter)

> [!WARNING]
> **This exercise has not been built on hardware.** The Pico 2 program was built up to the `.uf2` but has not been run.
> The minimum, maximum, mean and standard deviation of the period are **not measured** (fill in the empty cells after measuring).
> The tallying script `jitter.py` was checked only for its behavior with a made-up CSV (the WaveForms CSV format is assumed).

The clock of an FPGA is set by a crystal, so every period has the same length. On the Soft-FPGA, the computation time and the way interrupts come in differ a little each time,
so **the periods are not equal** ("minimum and maximum of the CLK period" in the table of 5-5). This spread of the period is called jitter.

In this exercise the Soft-FPGA clock is run in two ways, the period is measured hundreds of times with Logic, and the minimum, maximum, mean and standard deviation are compared.

| Method | Exercise | Where the CLK edge is output |
| --- | --- | --- |
| Main loop | 5-5 | between computations, the program itself moves GP16. The time of an edge depends on the length of the computation in the previous pass |
| Timer interrupt | 5-7 | GP16 is moved at the start of the interrupt. The time of an edge is set by the timer time and the delay until the interrupt is entered |

Expected causes of the spread (to be checked by measuring):

- Main loop: the length of one pass changes with the amount of computation, branches and instruction fetch (cache from flash). **It goes straight into the edge interval** (expected)
- Timer interrupt: the edge is output before the computation, so the computation length does not go into it. What goes in is the variation of the delay until the interrupt is accepted (expected).
  The Pico 2 CPU runs at 150 MHz by default (`SYS_CLK_HZ` of the Pico SDK), so one cycle is 6.67 ns (calculated value). The variation of the delay is expected to be a few to a few tens of times this

## Limits of the measurement

Logic holds 32 768 samples per capture (5-5). At 10 MHz sampling the window is 3.28 ms and the step is 0.1 µs.
1000 periods do not fit in one capture, so **take several captures and add them** (calculated value).

| Half period | Clock period | Periods in one capture at 10 MHz | Captures needed for 1000 periods |
| --- | --- | --- | --- |
| 5 µs | 10 µs (100 kHz) | about 327 | 4 |
| 10 µs | 20 µs (50 kHz) | about 163 | 7 |
| 20 µs | 40 µs (25 kHz) | about 81 | 13 |
| 50 µs | 100 µs (10 kHz) | about 32 | 32 |
| 500 µs | 1 ms (1 kHz) | about 3 | 334 |

- **A spread smaller than the 0.1 µs step (such as a variation of one 6.67 ns cycle) cannot be seen.** Raising the sampling narrows the window (window = 32 768 ÷ sampling rate)
- If the half period is shorter than the length of `eval()`, the interrupt cannot keep up (5-9). `counter8` is small, so it is expected to fit even at 5 µs, but this is **not measured**. If the period stretches, it has hit the limit of 5-9
- The main-loop period cannot be chosen (it is the value measured in 5-5). For the timer interrupt to compare with, choose from the table a half period **close to the main-loop period**

## Schematic

Fig. 1 and Fig. 2 are the same as 5-5. The DIP switch selects the way of running at startup.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/circuit/10-clock-jitter.svg)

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

- The AD3 reads GP16 (CLK) with DIO0. The other DIO can stay connected
- The DIP switch is read only once at startup. After changing it, reconnect the USB (or connect RUN to GND for a moment)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/breadboard/10-clock-jitter.svg)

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

- The AD3 reads DIO0 (CLK, white)
- The DIP switch reads 4, 3, 2, 1 from the left in the lower row. **The right end is SW1**

## Parts

The same as 5-5. The supply is 3.3 V (the Pico 2 GPIO; why 5 V is not applied is in 0-3).

## Pico 2 program

The working folder and `board.h` stay as in 5-5, and the circuit is `counter8` of 5-5 (2-4). For building, see ["Build it" in 5-1](01-verilator-on-pico.md#build-it).

`clock510.cpp`:

```cpp
// 5-10 Measure the spread of the clock period — choose main loop or timer interrupt with SW1 at startup
#include "board.h"
#include "Vcounter8.h"

// Half period of the timer interrupt (µs). Chosen by the 3 bits SW2-SW4 (SW2 is the upper bit)
constexpr uint32_t HALF_US[8] = {5, 10, 20, 50, 100, 200, 500, 1000};

static Vcounter8 top;
static unsigned g_clk = 0;

static bool on_half(repeating_timer_t*) {
    g_clk ^= 1u;
    gpio_put(PIN_CLK, g_clk);       // output the edge before eval. The eval length does not go into the edge time
    top.clk = g_clk;
    top.eval();
    if (g_clk) put_leds(top.count >> 4);
    return true;
}

int main() {
    board_init();
    top.rst = 1;
    top.clk = 0; top.eval();
    top.clk = 1; top.eval();
    top.clk = 0; top.eval();
    top.rst = 0;

    const unsigned sw = read_sw();          // read only once at startup
    if (sw & 0x8u) {                        // SW1 ON: timer interrupt
        static repeating_timer_t timer;
        const int64_t half = HALF_US[sw & 0x7u];
        add_repeating_timer_us(-half, on_half, nullptr, &timer);
        while (true) tight_loop_contents();
    }
    while (true) {                          // SW1 OFF: main loop (same form as 5-5)
        gpio_put(PIN_CLK, 1);
        top.clk = 1; top.eval();
        put_leds(top.count >> 4);
        gpio_put(PIN_CLK, 0);
        top.clk = 0; top.eval();
    }
}
```

| Switch at startup | Behavior |
| --- | --- |
| SW1 OFF | main loop. Same form as 5-5 (AUX is not used) |
| SW1 ON, SW2–SW4 | timer interrupt. The 3 bits SW2–SW4 (SW2 is the upper bit) choose the half period |

Half period of the timer interrupt (SW2 SW3 SW4; calculated values):

| SW2 SW3 SW4 | Half period | Clock frequency |
| --- | --- | --- |
| OFF OFF OFF | 5 µs | 100 kHz |
| OFF OFF ON | 10 µs | 50 kHz |
| OFF ON OFF | 20 µs | 25 kHz |
| OFF ON ON | 50 µs | 10 kHz |
| ON OFF OFF | 100 µs | 5 kHz |
| ON OFF ON | 200 µs | 2.5 kHz |
| ON ON OFF | 500 µs | 1 kHz |
| ON ON ON | 1000 µs | 500 Hz |

Add the following line at the end of `CMakeLists.txt`.

```cmake
add_soft_fpga(clock510 clock510.cpp counter8)
```

Built from an empty folder with the steps of 5-1, this gave `build/clock510.uf2` (94 208 bytes) (Verilator 5.048, Pico SDK 2.2.0).
`arm-none-eabi-size` gives text 50 720 bytes and bss 2 480 bytes. **It has not been run on hardware.**

## Instrument settings

The instrument is the Logic of the AD3.

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO0 (CLK). Sampling 10 MHz (the window is about 3.28 ms) |
| Logic trigger | Rising edge of DIO0 |
| Time base | Adjust so that periods line up across the whole window. Fig. 3 is a half period of 20 µs (SW1 and SW3 ON) at 20 µs/div |
| Capture | After each capture, export the data to CSV (the Logic export of WaveForms). Repeat until 1000 or more periods have accumulated for each method |

The CSV files go to `jitter.py` below. It takes the differences between the times of rising edges (0 → 1) as periods and gives the minimum, maximum, mean and standard deviation.

```python
#!/usr/bin/env python3
"""jitter.py — from a Logic CSV, give the minimum, maximum, mean and standard deviation of the rising-edge interval (period).

Usage: python3 jitter.py logic.csv [column number]
  Column 1 is the time (s), columns 2 on are DIO. The default column number is 1 (DIO0 = CLK).
  Lines starting with '#' and lines that are not numbers (headings) are skipped. To add several files, list them one after another.
"""
import csv
import statistics
import sys


def periods(path, col):
    """Return the differences between rising-edge (0 → 1) times, in the order they appear."""
    prev_value = None
    prev_rise = None
    out = []
    with open(path, newline="") as f:
        for row in csv.reader(f):
            if not row or row[0].lstrip().startswith("#"):
                continue
            try:
                t = float(row[0])
                v = int(float(row[col + 1]))
            except (ValueError, IndexError):
                continue
            if prev_value == 0 and v == 1:
                if prev_rise is not None:
                    out.append(t - prev_rise)
                prev_rise = t
            prev_value = v
    return out


def main(argv):
    paths = [a for a in argv if not a.isdigit()]
    col = int(next((a for a in argv if a.isdigit()), "0"))
    if not paths:
        sys.exit("usage: jitter.py logic.csv [DIO number]")
    values = []
    for path in paths:
        values += periods(path, col)
    if len(values) < 2:
        sys.exit("fewer than 2 periods found (not enough rising edges)")
    us = [v * 1e6 for v in values]
    print(f"periods   {len(us)}")
    print(f"min       {min(us):.3f} us")
    print(f"max       {max(us):.3f} us")
    print(f"mean      {statistics.mean(us):.3f} us")
    print(f"std dev   {statistics.pstdev(us):.3f} us")
    print(f"max-min   {max(us) - min(us):.3f} us")


if __name__ == "__main__":
    main(sys.argv[1:])
```

```bash
# bash on WSL2
python3 jitter.py main_01.csv main_02.csv main_03.csv 0     # main loop (DIO0 = 0)
python3 jitter.py timer_01.csv timer_02.csv 0               # timer interrupt
```

- The last number is the DIO number. If the WaveForms export has a different form, fix how `periods()` reads the columns
- Several files are tallied by adding their periods. The boundary between captures is not counted as a period

## Expected Logic screen

Fig. 3 is CLK running with a timer-interrupt half period of 20 µs (design value). **The spread is not measured, so it is not drawn.**

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/logic/10-clock-jitter.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 Timer half period 20 µs, CLK 25 kHz (40 µs)
device: ad3
time: 20us/div
start: -20us
sample: 10MHz
signals:
  CLK: dio0 clock 25kHz
cursors: [10us, 50us]
trigger: CLK rising at 0s
```

</details>

- The cursors are in the middle of the H levels; the 40 µs interval is one CLK period
- On hardware, the farther a period is from the trigger, the more its rising edge appears to wander. The width of that wander is the jitter measured here

## Values to check

**Not measured. Fill in the empty cells after measuring.** The numbers are not fixed in advance, by the rule of this book (the time for one clock is written after it is measured).

| Method | Number of periods | Minimum | Maximum | Mean | Standard deviation | Maximum − minimum |
| --- | --- | --- | --- | --- | --- | --- |
| Main loop (SW1 OFF) | (measure and write) | (measure and write) µs | (measure and write) µs | (measure and write) µs | (measure and write) µs | (measure and write) µs |
| Timer interrupt (SW1 ON, half period 20 µs) | (measure and write) | (measure and write) µs | (measure and write) µs | (measure and write) µs | (measure and write) µs | (measure and write) µs |
| Timer interrupt (half period close to the main-loop period) | (measure and write) | (measure and write) µs | (measure and write) µs | (measure and write) µs | (measure and write) µs | (measure and write) µs |

Things worth looking at:

- Whether the mean period agrees with the value measured in 5-5 (main loop) and the design value (timer interrupt; half period × 2)
- If "maximum − minimum" is one or two 0.1 µs steps (the sampling step), a spread smaller than the step is not being seen. Raise the sampling and capture again
- Which has the larger spread, the main loop or the timer interrupt. The expectation is the main loop (explained above). **If the measurement differs, correct the expectation**
- Measure the PWM of 5-11 the same way and put the three side by side (the table of 5-11)

## Verification by simulation (including items out of scope)

`counter.v` (2-4, `-GW=8`) and the `clock510.cpp` of the text were rebuilt, `jitter.py` was run on a made-up CSV, and the numbers in the tables were recalculated.
The PC checks used the local Verilator 5.042; the `.uf2` and `arm-none-eabi-size` are from a build with the Docker images of the text (the same as 5-9).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| Periods in one capture (10 MHz, 32 768 samples = 3.2768 ms) | about 327, 163, 81, 32, 3 | 327.7, 163.8, 81.9, 32.8, 3.3 | Agrees |
| Captures needed for 1000 periods | 4, 7, 13, 32, 334 | 3.06→4, 6.1→7, 12.2→13, 31.25→32, 333.3→334 | Agrees |
| Half-period table (8 rows) | 5 µs → 100 kHz … 1000 µs → 500 Hz | the same as 1 ÷ (2 × half period) | Agrees as a calculated value |
| One cycle | 6.67 ns at 150 MHz | 6.67 ns | Agrees |
| `jitter.py` | behavior only, checked with a made-up CSV | for 300 periods of 40 µs ± 0.1 µs: 299 periods, minimum 39.900, maximum 40.100, mean 39.998, standard deviation 0.072 µs. The same as the input | Agrees |
| Build of the `.cpp` | no errors | no errors | Agrees |
| Size of the `.uf2` | 94 208 bytes, text 50 720, bss 2 480 bytes | 94 208 bytes, text 50 720, bss 2 480 bytes | Agrees |

### Verification with the emulator (picoemu)

`clock510.uf2` was loaded into picoemu (version and steps in [5-2](02-counter-led.md#verification-with-the-emulator-picoemu)) and run, with the inputs given by `-script`.
The check is `python3 sim/picoemu-check.py --picoemu ./picoemu --uf2 <folder with the .uf2 files> 5-10`. picoemu is a functional model, and real time is out of scope.

| Item | Value in the text | picoemu result | Verdict |
| --- | --- | --- | --- |
| Timer-interrupt period (SW1 ON, the 8 half periods) | 2 × half period (10 µs … 2000 µs) | for all 8, every period equals the design value (minimum = maximum) | Agrees |
| Main loop (SW1 OFF) | runs | runs | Agrees |
| Minimum, maximum and standard deviation of the period (jitter) | measure and write | in picoemu the interrupt comes at a fixed time, so the spread is 0. Jitter cannot be measured | Out of scope |

What could not be checked:

- The actual form of the CSV that WaveForms exports. The jitter values themselves (hardware)

## Sources

Original work. How the repeating timer counts time is `pico_time` of Raspberry Pi's Pico SDK (5-9). The default system clock of the Pico 2 is from
`hardware/platform_defs.h` of the same SDK (`SYS_CLK_HZ` 150 MHz). How to use the Logic of the AD3 is in 0-4.

See also: [Raspberry Pi Pico SDK (GitHub)](https://github.com/raspberrypi/pico-sdk), [Jitter (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ジッタ), [Analog Discovery 3 Reference Manual](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf)
