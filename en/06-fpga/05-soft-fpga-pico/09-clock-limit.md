---
book: fpga
chapter: 5
id: 5-9
title: The upper limit of a fixed clock — choose a period longer than the heaviest clock
tier: 100
source: 自作
board: BB
device: PICO
ja: 0ebdc9b4c133bc34f253dab3d3d32d7d676917be
---

# 5-9 The upper limit of a fixed clock — choose a period longer than the heaviest clock

> [!WARNING]
> **This exercise has not been built on hardware.** The Pico 2 program was built as far as the `.uf2`, but it has not been run.
> The BUSY width and the upper frequency limit have **not been measured**. The frequencies in the table and the behavior when it cannot keep up are design values.

In 5-7 a timer interrupt fixed the Soft-FPGA clock at 1 kHz. The condition is that **one computation (`eval()`) is shorter than a half period**.

This exercise looks for where that condition breaks. The half period is shortened with the DIP switch from 2000 µs to 5 µs,
and the Logic finds the first value at which the computation can no longer keep up. The circuit is the heaviest one, `many` (256 32-bit counters, 5-6).

## How the limit works

The interrupt comes every half period and calls `eval()` once. While BUSY (GP17) is high, the computation runs, and the half period must be longer than that.

```text
half period ≥ BUSY high width (+ margin)
upper clock frequency = 1 ÷ (2 × (BUSY high width + margin))
```

- The BUSY width may differ between the `eval()` at the rising edge and the one at the falling edge. **The longer one decides**
- The limit depends on the circuit. A limit set by the heaviest circuit fits the other circuits
- The margin covers the delay before entering the interrupt and its spread (5-10). Here, **twice the largest measured BUSY** is the rough guide for the half period. There is no number behind the factor of 2 until 5-10 measures it

What happens when it cannot keep up? The repeating timer of the Pico SDK counts the interval "from the start of one call to the start of the next" (5-7).
When the computation cannot keep up, the next time has **already passed**, so the timer calls again and again inside the interrupt
(from reading `alarm_pool_irq_handler` in `pico/time.c`; not checked on hardware). The main loop does not run, the DIP switch is not read, and the board looks frozen.

So this program **measures its own delay and stops**, lighting all 4 LEDs (table below). You can see by eye that it **went past the limit**.

| Decision | Content |
| --- | --- |
| Circuit | `many` (N = 256, 5-6) |
| Half period | Chosen with the 4 bits of SW1–SW4 (table below. SW1 is the upper bit, ON = 1). Changing it restarts with that half period |
| CLK pin (GP16) | Toggled at the start of the interrupt. A square wave, high and low for a half period each |
| BUSY pin (GP17, AUX) | High only while `eval()` is computing |
| When it cannot keep up | When it is half a period or more behind the intended time, it stops the timer. The LEDs (GP2–GP5) all light, CLK stays at the value where it stopped, BUSY is low |

SW1–SW4 values, half periods and clock frequencies (1 ÷ period = 1 ÷ (2 × half period); calculated values):

| SW1–SW4 | Half period | Clock frequency | SW1–SW4 | Half period | Clock frequency |
| --- | --- | --- | --- | --- | --- |
| OFF OFF OFF OFF | 2000 µs | 250 Hz | ON OFF OFF OFF | 100 µs | 5 kHz |
| OFF OFF OFF ON | 1500 µs | 333 Hz | ON OFF OFF ON | 70 µs | 7.14 kHz |
| OFF OFF ON OFF | 1000 µs | 500 Hz | ON OFF ON OFF | 50 µs | 10 kHz |
| OFF OFF ON ON | 700 µs | 714 Hz | ON OFF ON ON | 30 µs | 16.7 kHz |
| OFF ON OFF OFF | 500 µs | 1 kHz | ON ON OFF OFF | 20 µs | 25 kHz |
| OFF ON OFF ON | 300 µs | 1.67 kHz | ON ON OFF ON | 15 µs | 33.3 kHz |
| OFF ON ON OFF | 200 µs | 2.5 kHz | ON ON ON OFF | 10 µs | 50 kHz |
| OFF ON ON ON | 150 µs | 3.33 kHz | ON ON ON ON | 5 µs | 100 kHz |

It goes up to 100 kHz, which is within the range of the breadboard (3 MHz or below).

## Schematic

Figs. 1 and 2 are the same as in 5-5. In this exercise the DIP switch selects the half period.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/circuit/09-clock-limit.svg)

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

- The LEDs are on GP2–GP5 (the upper 4 bits of the `many` output), the DIP switch on GP10–GP13, and the AD3 on GP16 (CLK), GP17 (BUSY) and GP18–GP21 (the same values as the LEDs)
- The "cannot keep up" signal (all LEDs lit) also shows as high on DIO2–DIO5 of the AD3

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/breadboard/09-clock-limit.svg)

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

- The AD3 mainly reads DIO0 (CLK) and DIO1 (BUSY)
- The DIP switch reads 4, 3, 2, 1 from the left on the lower row. **The right end is SW1** (the upper bit)

## Parts

The same as 5-5 (Pico 2, four 330 Ω resistors, four red LEDs, a 4-way DIP switch, a full-size breadboard, AD3).
The supply is 3.3 V (the Pico 2 GPIO; for why 5 V is not applied, see 0-3). Each LED draws about 4 mA (calculated value, 5-5).

## Pico 2 program

The folder and `board.h` are as in 5-5, and `many.v` is the one from 5-6 (`-GN=256`). For building, see ["Build it" in 5-1](01-verilator-on-pico.md#build-it).

`clock59.cpp`:

```cpp
// 5-9 The upper limit of a fixed clock — shorten the half period with the DIP switch and find where it can no longer keep up
#include "board.h"
#include "Vmany.h"

// Choose the half period (µs) with the 4 bits of SW1-SW4 (SW1 is the upper bit, ON = 1). 0000 is the longest
constexpr uint32_t HALF_US[16] = {2000, 1500, 1000, 700, 500, 300, 200, 150,
                                  100,  70,   50,   30,  20,  15,  10,  5};

static Vmany top;
static uint32_t g_half = 0;       // current half period (µs)
static int64_t g_target = 0;      // time of the next intended call (µs)
static bool g_first = true;
static unsigned g_clk = 0;
static repeating_timer_t g_timer;

static bool on_half(repeating_timer_t*) {
    const int64_t now = (int64_t)time_us_64();
    if (g_first) {                              // the first call is the time reference
        g_first = false;
        g_target = now;
    }
    if (now - g_target >= (int64_t)g_half) {    // half a period or more behind = cannot keep up
        put_leds(0xF);                          // light all LEDs to signal it
        gpio_put(PIN_AUX, 0);
        return false;                           // stop the timer
    }
    g_target += g_half;
    g_clk ^= 1u;
    gpio_put(PIN_CLK, g_clk);
    gpio_put(PIN_AUX, 1);                       // BUSY: high only while computing
    top.clk = g_clk;
    top.eval();
    if (g_clk) put_leds(top.sum >> 4);
    gpio_put(PIN_AUX, 0);
    return true;
}

static void start(unsigned idx) {
    cancel_repeating_timer(&g_timer);
    g_half = HALF_US[idx];
    g_first = true;
    g_clk = 0;
    add_repeating_timer_us(-(int64_t)g_half, on_half, nullptr, &g_timer);
}

int main() {
    board_init();
    top.rst = 1;
    top.clk = 0; top.eval();
    top.clk = 1; top.eval();
    top.clk = 0; top.eval();
    top.rst = 0;

    unsigned idx = read_sw();
    start(idx);
    while (true) {
        const unsigned now = read_sw();
        if (now != idx) {            // when the switch changes, restart with that half period
            idx = now;
            start(idx);
        }
        sleep_ms(10);
    }
}
```

- `g_target` is the time of the next intended call, and the difference from the actual time is the **delay**. When the delay reaches a half period, it returns `false` and stops the timer
- The timer has a negative period (`-g_half`) as in 5-7, so the interval between the starts of the calls is the half period
- The switch is read in the main loop every 10 ms. The main loop keeps running when the timer stops, so changing the switch restarts it

Add the next line at the end of `CMakeLists.txt` (it can sit next to the 4 lines of 5-5).

```cmake
add_soft_fpga(clock59 clock59.cpp many)
```

Building with the procedure of 5-1 gave `build/clock59.uf2` (96 256 bytes) (Verilator 5.048, Pico SDK 2.2.0).
`arm-none-eabi-size` reports text 51 760 bytes and bss 2 492 bytes. **It has not been run on hardware.**

## Instrument settings

The instrument is the AD3 Logic. As a rough guide, raise the sampling rate until a sample step is 1/10 of the half period or less.

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO0 (CLK) and DIO1 (BUSY). Start sampling at 10 MHz. Read the BUSY width in 0.1 µs steps |
| Logic trigger | Rising edge of DIO0 |
| Time base | So that 2 to 5 CLK periods fit. Fig. 3 uses 100 µs/div |
| Cursors | X1 at the rising edge of BUSY, X2 at the falling edge. ΔX (delta) is the computation time; read it next to the CLK high width (the half period) |

Procedure:

1. Turn all of SW1–SW4 OFF and power up (half period 2000 µs). Read the BUSY width (ΔX)
2. Increase the 4 bits of the switches one step at a time to shorten the half period, and read the BUSY width each time
3. The half period at which all LEDs light and CLK stops is **the first value at which it cannot keep up**. Everything up to the one before it works
4. Take the ratio of the last working half period to the BUSY width. Below 2, it is under the rough guide for the margin

## Expected Logic screen

Fig. 3 is CLK running with a half period of 100 µs (design value). **The BUSY width has not been measured, so it is not drawn.**

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/logic/09-clock-limit-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 Half period 100 µs (SW1 ON), CLK 5 kHz
device: ad3
time: 100us/div
start: -100us
sample: 10MHz
signals:
  CLK: dio0 clock 5kHz
cursors: [50us, 250us]
trigger: CLK rising at 0s
```

</details>

Fig. 4 is the shape expected when it goes past the limit. The time at which it stops is assumed (it depends on how many times the delay builds up). CLK stays at the value where it stopped; the figure stops it at low.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/logic/09-clock-limit-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 Past the limit, CLK stops, MON0-MON3 go H
device: ad3
time: 100us/div
start: -100us
sample: 10MHz
signals:
  CLK: dio0 edges -100us=0 0s=1 100us=0 200us=1 300us=0 400us=1 500us=0
  MON0: dio2 edges -100us=0 500us=1
  MON1: dio3 edges -100us=0 500us=1
  MON2: dio4 edges -100us=0 500us=1
  MON3: dio5 edges -100us=0 500us=1
trigger: CLK rising at 0s
```

</details>

The cursors of Fig. 3 are in the middle of a high, and the 200 µs between them is one CLK period.

## Values to check

**Not measured. Fill in the blanks by measuring.** The numbers are not fixed in advance because of a decision of this book (write only after measuring).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| BUSY high width at a half period of 2000 µs | (measure and write) µs | the time of one `eval()` of `many`. It should be about half of one clock as measured in 5-6 (estimate) |
| BUSY width at the rising and at the falling edge | (measure and write) µs and (measure and write) µs | the longer one sets the limit |
| First half period at which all LEDs light (SW1–SW4) | (measure and write) | the first value at which it cannot keep up |
| Ratio of the last working half period to its BUSY width | (measure and write) | the further below 2, the smaller the margin |
| Upper clock frequency | (measure and write) kHz | 1 ÷ (2 × last working half period) |
| Limit with `many` replaced by `counter8` | (measure and write) kHz | the smaller the circuit, the higher the limit. Does it match the difference in 5-6? |

The measured limit is the **ceiling** for the UART baud rate and the 7-segment switching speed from Chapter 6 on.

## Verification by simulation (including items out of scope)

`many.v` (5-6, `-GN=256`) and the `clock59.cpp` of the text were rebuilt, and the half-period table was recalculated. The PC checks used the local Verilator 5.042;
the `.uf2` and `arm-none-eabi-size` come from a build with the Docker images of the text (Verilator 5.048 in `sfa-dev:local`, Pico SDK 2.2.0 in `wb-pico-sdk`, `arm-none-eabi-gcc` 13.2.1).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| Half-period table (16 rows) | frequency = 1 ÷ (2 × half period) | all 16 rows have the values of the table above (2000 µs → 250 Hz to 5 µs → 100 kHz, calculated) | Agrees as calculated values |
| `HALF_US[16]` and the order of the table | SW1–SW4 = 0000 is 2000 µs, 1111 is 5 µs | the array order matches the table | Agrees |
| When it cannot keep up | if the time of the next call has passed, it calls again and again | `alarm_pool_irq_handler` of SDK 2.2.0 loops and calls while the target time has passed | Agrees |
| Building the `.cpp` | no errors | no errors (`cancel_repeating_timer` and `time_us_64` go through) | Agrees |
| `.uf2` size | 96 256 bytes, text 51 760 and bss 2 492 bytes | 96 256 bytes, text 51 760 and bss 2 492 bytes | Agrees |

### Verification with the emulator (picoemu)

`clock59.uf2` was loaded into picoemu (version and procedure in [5-2](02-counter-led.md#verification-with-the-emulator-picoemu)) and run, with inputs given by `-script`.
The check is `python3 sim/picoemu-check.py --picoemu ./picoemu --uf2 <folder with the .uf2 files> 5-9`. picoemu is a functional model, so real time is out of scope.

| Item | Value in the text | picoemu result | Verdict |
| --- | --- | --- | --- |
| Half-period table (DIP → half period) | 0000 = 2000 µs, 0100 = 500 µs, 1000 = 100 µs | CLK periods of 4000, 1000 and 200 µs (±1) | Agrees |
| When it cannot keep up | lights all LEDs and stops the timer | at 1111 (5 µs) GP2–GP5 all go high and CLK stops | Agrees |
| When the DIP switch changes | restarts with that half period | changing from 1111 to 0000 starts CLK with a 4000 µs period | Agrees |
| Half period at which it cannot keep up, BUSY width | measure and write | with the per-instruction cycle model of picoemu, the BUSY of `many` is about 105 µs. Not a hardware value | Out of scope (real time) |

Not verified:

- The BUSY width and the half period at which it cannot keep up (hardware). The frequencies and all LEDs lighting are design values

## Sources

Original work. How the repeating timer counts time is from `pico_time` of the Pico SDK (`alarm_pool_irq_handler` in `time.c`, SDK 2.2.0).
`many.v` is from 5-6, and how the timer interrupt is set up is from 5-7.

See also: [Raspberry Pi Pico SDK (GitHub)](https://github.com/raspberrypi/pico-sdk)
