---
book: circuits
chapter: 11
id: 11-8
title: Interrupts and a Rotary Encoder
tier: 200
source: 自作
era: 今
ja: 1fa6f899856ac7bf196cdefc023f19eecdef77dc
---

# 11-8 Interrupts and a Rotary Encoder

In 11-2 the button was read every 0.2 s (polling). A rotary encoder counts the direction and the number of turns of a knob,
and the change for one click is over in a few ms, so reading it now and then misses steps. So this exercise uses an **interrupt**.
At the moment the voltage of a GPIO changes, the Pico 2 stops its present work and calls a function chosen in advance (the interrupt handler).

When the rotary encoder module KY-040 is turned, its two lines CLK (phase A) and DT (phase B) go H and L in turn, a quarter period apart.
**Read DT at the moment CLK falls**: if DT is H the knob is turning one way, and if it is L it is turning the other way. The knob also has a push button (SW).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/circuit/08-rotary-encoder-irq.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Reading CLK, DT and SW of a KY-040 by GPIO interrupts
parts:
  U1: pico2 3,5 mirror
  M1:
    type: device
    model: KY-040
    at: 12,7.25
    pins: [VCC, SW, CLK, DT, GND]
  P3V3: vcc 10.5,5.5 3.3V
  C1: capacitor 8,7.25 8,8.25 10n
  C2: capacitor 9.5,7.5 9.5,8.25 10n
  G1: ground 8,8.25
  G2: ground 9.5,8.25
  G3: ground 10.5,8.25
  P3V3: vcc 1,2.25 3.3V
  G4: ground 1.75,3.25 r90
wires:
  - U1.GP13 -- 7,6.75 -- 7,7 -- M1.SW
  - U1.GP14 -- 8,7.25 -- M1.CLK
  - U1.GP15 -- 9.5,7.5 -- M1.DT
  - U1.3V3 -| 1,2.25
  - U1.GND38 -- 1.75,3.25
  - M1.VCC -| 10.5,5.5
  - M1.GND -| 10.5,8.25
style:
  grid: on
```

</details>

- CLK goes to GP14, DT to GP15 and SW to GP13. Connect VCC of the module to 3V3 (3.3 V) of the Pico 2. With 5 V, CLK and DT rise to 5 V
  (the RP2350 tolerates up to 5.5 V while it runs at 3.3 V, but this can fail depending on the power-up order, so keep everything at 3.3 V)
- The KY-040 board carries pull-up resistors for CLK and DT (often 10 kΩ (ohms); it differs by product). Most products have no pull-up for SW,
  so use the built-in pull-up of the Pico 2
- C1 and C2 (10 nF) soften chattering (contact bounce, 10-9). With the 10 kΩ pull-up they give a time constant τ (tau) = 10 kΩ × 10 nF = 0.1 ms.
  Even when the contact opens, the voltage takes 0.1 ms or more to rise to the H threshold, so a bounce of a few tens of µs (microseconds) is not read as H
- The line above C1 crosses the DT line but is not connected to it (a crossing without a dot)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/breadboard/08-rotary-encoder-irq.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 KY-040 on GP13 to GP15 (AD3 Scope only)
board: full
parts:
  MCU: pico2 @ h5
  W1:
    type: usb-cable
    from: MCU.USB
  M1: sip5 @ a40 KY-040
  C1: capacitor d40 d44 10n cap=left
  C2: capacitor c41 c44 10n cap=left
  SC:
    type: device
    at: top
    label: AD3 Scope
    pins: [1+, 2+, 1-, 2-]
wires:
  - MCU.3V3 -- +t9 red
  - MCU.GND38 -- -t7 black
  - b43 -- +t43 red
  - b44 -- -t44 black
  - MCU.GP14 -- e40 yellow
  - MCU.GP15 -- e41 green
  - MCU.GP13 -- e42 blue
  - SC.1+ -- b40 yellow
  - SC.2+ -- b41 green
  - SC.1- -- -t48 black
  - SC.2- -- -t49 black
```

</details>

- Connect `3V3` of the Pico 2 (upper side of column 9) to the top + rail and `GND` (upper side of column 7) to the top − rail
- Plug the KY-040 (M1) into a40 to a44. From the left the pins are CLK, DT, SW, VCC, GND (the `+` printed on the board is VCC). **The order differs by product**, so check the printing on the board you have.
  VCC (column 43) goes from `b43` to the + rail and GND (column 44) from `b44` to the − rail
- C1 (from CLK in column 40 to GND in column 44, row d) and C2 (from DT in column 41 to column 44, row c) bridge to the GND column
- Run GP14 (lower side of column 23) with a yellow wire, GP15 (lower side of column 24) with a green wire and GP13 (lower side of column 21) with a blue wire to row e of columns 40, 41 and 42
- On the AD3 only the Scope is used. Connect 1+ to CLK (`b40`) and 2+ to DT (`b41`), and 1− and 2− to the top − rail
- The current through the breadboard is at most 3.3 V ÷ 10 kΩ × 2 ≈ 0.7 mA for the two pull-ups, within the limits

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Microcontroller | Raspberry Pi Pico 2 (powered over USB) |
| M1 | Rotary encoder module | KY-040 (often 20 clicks per turn; with 10 kΩ pull-ups on CLK and DT) |
| C1, C2 | Ceramic capacitor | 10 nF (103) |
| — | Instrument | Scope of the Analog Discovery 3 (1+ = CLK, 2+ = DT, 1− and 2− = GND) |

## Instrument settings

The instrument is the AD3 oscilloscope (Scope). Overlay CLK and DT while the knob is turned at a steady speed, and see the **quarter-period offset**.
If one turn (20 clicks) takes 0.5 s, CLK makes one period per click, so it is 40 Hz (period 25 ms) (rough guide).

| Item | Value |
| --- | --- |
| Power | USB of the Pico 2 (Supplies on the AD3 is not used) |
| CH1 (1+) | CLK (GP14). 1 V/div, 0 V half a division above the center |
| CH2 (2+) | DT (GP15). 1 V/div, 0 V half a division up from the bottom |
| Time range | 5 ms/div |
| Trigger | Falling edge of CH1, 1.65 V, Normal. Place the trigger point three divisions from the left |
| Measurements | Frequency, Phase |
| Cursors | X1 at 1 ms (just after CLK falls), X2 at 13.5 ms (just after CLK rises) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/scope/08-rotary-encoder-irq.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 CLK and DT, clockwise - DT lags a quarter period
time: 5ms/div
trigger: ch1 falling 1.65V at -2div
ch1: {wave: square 40Hz 1.65V offset 1.65V phase 180deg, range: 1V/div, position: 0.5div}
ch2: {wave: ch1 | delay 6.25ms, range: 1V/div, position: -3.5div}
cursors: [1ms, 13.5ms]
measure: [freq, phase]
```

</details>

- Turning clockwise, CLK changes first and DT follows 6.25 ms later (a quarter of the period, −90° in phase). DT at X1 (just after CLK falls) is 3.3 V (H), and this is the sign of "clockwise"
- Turning counterclockwise, DT changes first, so DT is L at the moment CLK falls. It looks like the figure with CH2 moving before CH1
- Which line comes first when turning clockwise can be reversed in some products. If the count runs backward, swap `+1` and `-1` in the program, or swap the CLK and DT wires
- The figure shows the ideal shape. In practice the turning speed is not steady, and the edges are rounded by about 0.1 ms (on the rise) by C1 and C2

## Program

### C/C++ (Pico SDK)

```c
#include <stdio.h>
#include "pico/stdlib.h"
#include "hardware/gpio.h"

#define PIN_SW  13
#define PIN_CLK 14
#define PIN_DT  15

static volatile int count = 0;
static volatile bool pressed = false;

// Interrupt handler. Keep it short and leave the printing to main
static void on_edge(uint gpio, uint32_t events) {
    if (gpio == PIN_CLK && (events & GPIO_IRQ_EDGE_FALL)) {
        count += gpio_get(PIN_DT) ? 1 : -1;   // DT at the moment CLK falls gives the direction
    } else if (gpio == PIN_SW && (events & GPIO_IRQ_EDGE_FALL)) {
        pressed = true;
    }
}

int main(void) {
    stdio_init_all();
    gpio_init(PIN_CLK);
    gpio_set_dir(PIN_CLK, GPIO_IN);           // the pull-ups are on the module board
    gpio_init(PIN_DT);
    gpio_set_dir(PIN_DT, GPIO_IN);
    gpio_init(PIN_SW);
    gpio_set_dir(PIN_SW, GPIO_IN);
    gpio_pull_up(PIN_SW);                     // SW uses the built-in pull-up
    gpio_set_irq_enabled_with_callback(PIN_CLK, GPIO_IRQ_EDGE_FALL, true, &on_edge);
    gpio_set_irq_enabled(PIN_SW, GPIO_IRQ_EDGE_FALL, true);

    int shown = 0;
    while (true) {
        if (pressed) {                        // pressing the knob resets to 0
            pressed = false;
            count = 0;
        }
        if (count != shown) {
            shown = count;
            printf("%d\n", shown);
        }
        tight_loop_contents();
    }
}
```

- `gpio_set_irq_enabled_with_callback()` makes `on_edge()` be called on a falling edge of GP14. For GPIO interrupts the Pico SDK
  calls the same single function for every pin, and the `gpio` argument tells which pin it was. GP13 is only added with `gpio_set_irq_enabled()`
- Variables rewritten inside the interrupt get `volatile` (so that main reads the latest value again every time)
- `CMakeLists.txt` has the same form as in 11-2, with the name `encoder` (GPIO interrupts are included in `pico_stdlib`)

### MicroPython

```python
from machine import Pin
import time

clk = Pin(14, Pin.IN)
dt = Pin(15, Pin.IN)
sw = Pin(13, Pin.IN, Pin.PULL_UP)
count = 0
pressed = False

def on_clk(pin):
    global count
    count += 1 if dt.value() else -1     # DT at the moment CLK falls gives the direction

def on_sw(pin):
    global pressed
    pressed = True

clk.irq(trigger=Pin.IRQ_FALLING, handler=on_clk)
sw.irq(trigger=Pin.IRQ_FALLING, handler=on_sw)

shown = 0
while True:
    if pressed:
        pressed = False
        count = 0
    if count != shown:
        shown = count
        print(shown)
    time.sleep_ms(1)
```

## Values to check

| Measure | Expected value |
| --- | --- |
| One click clockwise | The display goes up by 1 (2 per click in some products) |
| One click counterclockwise | The display goes down by 1 |
| Press the knob | Back to 0 |
| Phase of CLK and DT | DT lags CLK by 90° (clockwise) |
| Rise when the contact opens (10 % to 90 %) | about 0.22 ms (2.2 τ, calculated) |

If the count jumps by 2 or more at once, chattering is left. Check that C1 and C2 have not been forgotten.

## Verification with LTspice

`sim/08-rotary-encoder-irq.cir` models one CLK line (10 kΩ pull-up, C1 10 nF, contact) with two bounces that open for 20 µs just after closing
and one bounce that closes for 20 µs just after opening (the shape of the bounces is an assumption). These are not measured values.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Peak of the bounce just after closing (open for 20 µs) | not read as H | 0.60 V | Agrees (below the RP2350 input L maximum of 0.8 V (at 3.3 V)) |
| Rise when opening (10 % to 90 %) | about 0.22 ms | 0.220 ms | Agrees |
| Voltage before the bounce (closing) 30 µs after opening | not read as H | 0.86 V (arithmetic: 3.3 V × (1 − e<sup>−0.3</sup>)) | Agrees (returns before reaching the H minimum of 2.0 V) |

</details>

The phase offset (a quarter period = 6.25 ms at 40 Hz) was checked by arithmetic.

## Verification with the program

The program from the text was run on a PC. CLK falling-edge interrupts were raised 3 times with DT at H and once with DT at L, followed by an SW interrupt (`npm run pico:test`).
**It has not yet been tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| Interrupt settings | Falling edges of GP14 and GP13. SW uses the built-in pull-up | C: mock of the Pico SDK; MicroPython: stub of `machine` |
| Counting | Prints 1, 2, 3 (3 times clockwise), 2 (once counterclockwise), 0 (pressed) | C: mock of the Pico SDK; MicroPython: stub of `machine` |

Not checked: real contact bounce; interrupt latency; missed steps

## Sources

Original work.

References: [ロータリエンコーダ (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/ロータリエンコーダ), [Pico SDK (hardware_gpio)](https://github.com/raspberrypi/pico-sdk), [RP2350 datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf)
