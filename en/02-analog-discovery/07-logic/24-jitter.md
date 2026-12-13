---
book: analog-discovery
chapter: 7
id: 7-24
title: Jitter
tier: 200
source: 自作 (計器の操作は Digilent の Using the Oscilloscope)
board: BB
ja: f1911b961cb9bb85cbf600774ae321387c19713c
---

# 7-24 Jitter

**Jitter** is the wobble of the edges (rising and falling) of a periodic signal back and forth around their intended times.
The Raspberry Pi Pico 2 makes a 10 kHz square wave in two ways for comparison. GP16 is a **software square wave** that the program toggles itself by watching the time;
GP18 is a **hardware square wave** that the PWM circuit makes from the crystal clock. The program also contains an interrupt that takes 3 µs (microseconds) every 1.013 ms
(imitating other work). When the interrupt lands on the time of a software edge, only that edge is delayed.
Trigger **Scope** of the AD3 on one edge and overlay the edge one period later (100 µs later): only the software edge spreads out into a band.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/circuit/24-jitter.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Scope compares software (GP16) and PWM (GP18) waves
parts:
  U1: pico2 3,6
  G2: ground 5,3.2 r270
  AD:
    type: device
    at: 11,11.2
    label: AD3
    pins: [2+, 1+, 1-, 2-, GND]
  G4: ground 9.5,13
wires:
  - U1.GND38 -| 5,3.2
  - U1.GP18 -| 7,8.8
  - 7,8.8 |- AD.2+
  - U1.GP16 -| 6,10
  - 6,10 |- AD.1+
  - AD.1- -| 9.5,13
  - AD.2- -| 9,13
  - AD.GND -| 8.5,13
  - 8.5,13 -- 9,13 -- 9.5,13
style:
  grid: on
  pitch: 1.2
```

</details>

- There are no parts. CH1 (1+) goes to GP16, CH2 (2+) to GP18, and 1−, 2− and GND to the GND of the Pico 2
- What is measured is the wobble of the length of one period (period jitter). The edge one period after the trigger edge is watched, so the wobble of the trigger edge is also included in it

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/breadboard/24-jitter.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (Pico 2 powered from USB)
board: full
parts:
  MCU: pico2 @ h5
  W1:
    type: usb-cable
    from: MCU.USB
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [2+, 1+, GND, 1-, 2-]
wires:
  - a7 -- -t7 black
  - AD.2+ -- a21 blue
  - AD.1+ -- a24 yellow
  - AD.GND -- -t27 black
  - AD.1- -- -t28 black
  - AD.2- -- -t29 black
```

</details>

The Pico 2 sits at h5. In the upper row, column 24 is GP16 (pin 21), column 21 is GP18 (pin 24) and column 7 is GND (pin 38). 1+ goes to a24, 2+ to a21, and GND from a7 to −t.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Scope (whole) | CH1 and CH2 both 1 V/div, Time 20 µs/div, Trigger on the rising edge of CH1 at 1.65 V. Put the cursors at 100 µs and 103 µs |
| Scope (edge zoomed) | Time 1 µs/div, horizontal Position at 100 µs to bring the edge one period later to the center of the screen. Overlay a few seconds with the Persistence display (rough guide; the name of the display differs between WaveForms versions) |
| Same with CH2 | Change Trigger to the rising edge of CH2 and look at the same zoom |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/scope/24-jitter.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Software edge (CH1) spreads 3 µs, PWM (CH2) does not
time: 20us/div
trigger: ch1 rising 1.65V at -4div
ch1: {wave: square 10kHz 1.65V offset 1.65V, range: 1V/div, position: 0.3div}
ch2: {wave: square 10kHz 1.65V offset 1.65V phase -90deg, range: 1V/div, position: -3.7div}
cursors: [100us, 103us]
measure: [freq, duty]
notes:
  - band 100us 103us
```

</details>

The figure shows one ideal sweep; the band (100–103 µs) is the width over which the CH1 edge spreads when overlaid. The phase of CH2 (−90°) is a value chosen for the figure;
on the real board, the phase between the two square waves depends on the order in which they start after power-up.

## Pico 2 program

C/C++ (Pico SDK) comes first, MicroPython second.

### C/C++ (Pico SDK)

```c
#include "pico/stdlib.h"
#include "hardware/pwm.h"

#define SOFT_PIN 16          // square wave toggled by software
#define PWM_PIN  18          // PWM square wave (for comparison)
#define HALF_US  50          // half period 50 µs → 10 kHz
#define ISR_US   3           // length of the work inside the interrupt (added on purpose)

static bool on_timer(repeating_timer_t *t) {
    busy_wait_us(ISR_US);    // imitates other work (reading a sensor, etc.)
    return true;             // repeat
}

int main(void) {
    gpio_set_function(PWM_PIN, GPIO_FUNC_PWM);
    uint slice = pwm_gpio_to_slice_num(PWM_PIN);   // GP18 is A of slice 1
    pwm_set_clkdiv(slice, 15.0f);                  // 150 MHz / 15 = 10 MHz
    pwm_set_wrap(slice, 999);                      // 1000 / 10 MHz = 100 µs (10 kHz)
    pwm_set_gpio_level(PWM_PIN, 500);              // 50 %
    pwm_set_enabled(slice, true);

    gpio_init(SOFT_PIN);
    gpio_set_dir(SOFT_PIN, GPIO_OUT);
    repeating_timer_t timer;
    add_repeating_timer_us(-1013, on_timer, NULL, &timer);  // every 1.013 ms (not a multiple of 100 µs)

    bool level = false;
    uint64_t next = time_us_64();
    while (true) {
        next += HALF_US;                           // fixed times (delays do not accumulate)
        while (time_us_64() < next) tight_loop_contents();
        level = !level;
        gpio_put(SOFT_PIN, level);
    }
}
```

With `ISR_US` set to 0, the software edge hardly spreads even with the interrupt (only the time to enter and leave the interrupt remains).
`CMakeLists.txt` has the same form as in 7-3, with `pico_stdlib hardware_pwm` in `target_link_libraries`.

### MicroPython

```python
from machine import Pin, PWM
import time

HALF_US = 50                                     # half period 50 µs → 10 kHz
pwm = PWM(Pin(18), freq=10_000, duty_u16=32768)  # hardware square wave
soft = Pin(16, Pin.OUT)                          # software square wave

level = 0
nxt = time.ticks_us()
while True:
    nxt = time.ticks_add(nxt, HALF_US)
    d = time.ticks_diff(nxt, time.ticks_us())
    if d > 0:
        time.sleep_us(d)
    level ^= 1
    soft.value(level)
```

The MicroPython version has no interrupt. Even so, garbage collection (GC) and the time to interpret each line make the software edge spread more than in the C version (a few µs to tens of µs as a rough guide).

## Parts

| Part | Value / part number | Note |
| --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | Powered from USB. GP16 and GP18 |
| Power supply | USB 5 V | The AD3 Supplies are not used |

## Values to check

Calculated values and rough guides.

| Measure | Expected value | What it shows |
| --- | --- | --- |
| CH1 and CH2 frequency | 10.00 kHz (period 100 µs) | The mean period is the same for both |
| Spread of the CH1 edge one period later | about 3 µs (the length of the interrupt work, a little more for entering and leaving, rough guide) | Only the edges the interrupt lands on are delayed |
| Fraction of delayed edges | about 3 in 1,000 rising edges | The interrupt runs 987 times per second; 3 / 50 = 6 % of them land on a toggle time, and half of those are rising edges |
| Spread of the CH2 edge one period later | not visible (smaller than the 8 ns sample interval of the AD3) | The PWM only counts a clock made from the crystal and is not affected by the program's interrupts |

**How to read jitter**: overlaying keeps even rare delays, so the width is the **worst-case width (pk-pk)**.
The mean period stays at 100 µs whatever the size of the wobble, so watching only the frequency in Measure does not reveal it.
Make signals whose timing matters (ADC sample triggers, servo pulses, communication clocks) in hardware (PWM, PIO, DMA).
**If it does not work**: if CH1 shows nothing, check the GP16 column; if it does not spread, check `ISR_US` and the registration of the interrupt.

## Verification with LTspice (not applicable)

This exercise is about program timing and has no circuit parts. It was checked by arithmetic. A half period of 50 µs gives 10 kHz; the PWM is 150 MHz / 15 / 1000 = 10 kHz.
One interrupt takes 3 µs and runs every 1.013 ms, 987 times per second; the fraction landing on a toggle (every 50 µs) is 3 / 50 = 6 % → 59 toggles per second are delayed,
and rising edges are half of that, 30 in 10,000 = 0.3 %.

## Verification with the program

The program in the text was run on a PC and the same quantities as in the tables of the text were compared (`npm run pico:test`). **Not yet tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| PWM period | GP18 (slice 1), 100 µs with clkdiv 15 and wrap 999, 50 %. MicroPython uses freq 10,000 Hz | C: Pico SDK mock; MicroPython: `machine` stub |
| Software toggling | Every 50 µs on average. Simulating the 3 µs interrupt every 1.013 ms spreads the interval over 47–53 µs, and delays do not accumulate | C: Pico SDK mock (the interrupt was called from the test side) |
| MicroPython software toggling | Every 50 µs | MicroPython: `machine` stub |

Not checked: the entry and exit time of interrupts on the real chip, and wobble caused by USB processing.

## Sources

Original work. Instrument names and operation from Digilent's
[Using the Oscilloscope](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope).
The AD3 maximum sampling rate of 125 MS/s from [Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf),
the PWM clock division from the PWM section of the [RP2350 datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf).
See also: [Jitter (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E3%82%B8%E3%83%83%E3%82%BF)
