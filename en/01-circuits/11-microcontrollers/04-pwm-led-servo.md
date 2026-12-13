---
book: circuits
chapter: 11
id: 11-4
title: LED Dimming and a Servo with PWM
tier: 100
board: BB
source: 自作
era: 今
ja: 3d8ce14703b5672af1d1c6f707f037dfc46102bb
---

# 11-4 LED Dimming and a Servo with PWM

A microcontroller pin can output only two levels, H and L. PWM (pulse width modulation) still lets you set the brightness of an LED
to steps in between, or set the angle of a motor. It repeats H and L quickly, and
the fraction of one period spent at H (the duty cycle) conveys an "average voltage" or an "angle".
3-6 made PWM with a 555; here the microcontroller makes it. The LED is dimmed with the same circuit as the LED blink of 11-1,
and the angle of a servo motor (a motor that turns to the angle set by a signal and stops) is also set by the
pulse width of the PWM. The program that drives the servo and how to measure the pulses on GP14 are moved to 11-13.

## Schematic

The LED dimming uses the same circuit as 11-1 (Fig. 1); only the program changes from simple ON/OFF
to PWM.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/circuit/04-pwm-led-servo-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 PWM dimming of an LED on GP15
parts:
  U1: pico2 3,5.2 mirror
  R1: resistor 6,9 8,9 330
  D1: led 8,9 8,11 red
  G1: ground 8,11
wires:
  - U1.GP15 -| 6,9
style:
  pitch: 1.2
```

</details>

The servo (Fig. 2) runs from a separate 5 V supply, and only its signal wire goes to a GPIO of the Pico 2 (GP14). GND is shared with the Pico 2.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/circuit/04-pwm-led-servo-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Turning a servo with GP14
parts:
  U1: pico2 8,7 mirror
  GP: ground 6,5
  M1:
    type: device
    at: 12,10.4
    label: Servo
    pins: [VCC, GND, SIG]
  V5: vcc 11,9 5V
  GM: ground 11,12
wires:
  - U1.GND38 -| 6,5
  - U1.GP14 -| M1.SIG
  - M1.VCC -| 11,9
  - M1.GND -| 11,12
style:
  pitch: 1.2
  grid: on
```

</details>

- LED: 330 Ω (ohms) + red LED, the same as 11-1. If GP15 outputs not simple H/L but
  a short period (for example 1 kHz = 1000 times a second) with a varying duty cycle,
  the brightness appears to change to the human eye (the eye cannot follow fast blinking and sees the average brightness)
- Servo: small servos such as the SG90 have 3 wires (power, GND, signal).
  The signal is a pulse with a period of 20 ms; by convention a pulse width of 1.5 ms is the center (0°), 1.0 ms is
  −90°, and 2.0 ms is +90°
  (a rough guide. Some parts turn only about ±45° for 1.0 to 2.0 ms, and some turn ±90° for 0.5 to 2.4 ms)
- Power the servo from a 5 V supply separate from the Pico 2 (4 batteries or a 5 V AC adapter). For the Pico 2's own 3V3,
  the datasheet recommends keeping the external load under 300 mA.
  The inrush current of a servo at start-up (about 500 mA momentarily for the SG90, a rough guide) can exceed this, and taking it from the 5 V of USB (VBUS)
  through the breadboard also exceeds 200 mA per hole (the board table in the README). So that the current does not flow through the breadboard,
  connect the power wires of the servo directly to the supply outside the breadboard. Always share GND with the Pico 2 (only one wire goes to the − rail of the breadboard, as the signal reference)
- Even with the signal left at 3.3 V logic, servos of the SG90 class work in many cases. However, 3.3 V does not always satisfy the
  V<sub>IH</sub> (the lowest input voltage accepted as H) of a circuit running at 5 V. To be sure,
  insert level shifting (10-17), or one stage of the 74HCT family, which has a low input threshold (runs at 5 V, V<sub>IH</sub> is
  2.0 V)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/breadboard/04-pwm-led-servo.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 3 LED (GP15) and servo (GP14), separate servo supply
board: full
parts:
  MCU: pico2 @ h5
  W1:
    type: usb-cable
    from: MCU.USB
  R1: resistor i24 i28 330 cap=above
  D1: led h28(A) h30(K) red i=3.9mA vf=2.0V
  PS:
    type: device
    at: bottom
    label: 5V supply (separate)
    pins: ["-", "+"]
  SV:
    type: device
    at: bottom
    label: Servo SG90
    pins: [VCC, GND, SIG]
  SC:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [2+, 1+, 1-, 2-]
wires:
  - SC.1+ -- j24 yellow [v-46, h-116]
  - SC.2+ -- i23 blue [v-36, h-86, v-100]
  - SC.1- -- -b33 black
  - SC.2- -- -b35 black
  - j30 -- -b30 black
  - j22 -- -b22 black
  - SV.SIG -- j23 yellow [v-26, h-40]
  - PS.+ -- SV.VCC red
  - PS.- -- SV.GND black
  - PS.- -- -b4 black [h-17, v-72]
```

</details>

- The LED part is the same circuit as 11-1 (R1 is on row i and the LED on row h so that the AD3 wires can plug in from below). R1 runs from GP15 (pin 20, column 24) to column 28; the anode of the LED is in column 28 (h28) and the cathode in column 30, which goes from j30 to the − rail.
  The GND of the Pico 2 (pin 18, column 22) also goes from j22 to the − rail
- The signal wire (SIG) of the servo comes from j23 of GP14 (pin 19, column 23). Connect the power wire (VCC) directly to + of the separate 5 V supply and GND to − of that supply,
  and also run one wire from − of that supply to the − rail of the breadboard (column 4) to share it with the GND of the Pico 2.
  The servo current (a rough guide for the SG90: 100 to 250 mA while moving, over 500 mA at start and stop) does not flow through the breadboard. Only the LED's about 3.9 mA and the signal current flow through the breadboard,
  within the breadboard limits (200 mA per hole, 500 mA for the whole breadboard)
- Power comes from the USB of the Pico 2 (the regulator on the board turns the 5 V of VBUS, pin 40, into 3.3 V). The AD3 is not used as a power supply; connect **only the oscilloscope (Scope)**.
  Plug 1+ (yellow) into the column of GP15 (`j24`), 2+ (blue) into the column of GP14 (`i23`), and 1− and 2− (black) into the − rail (GND).
  GP14 and GP15 are on the same slice and share the period, so the LED and the servo are run separately (see the program section). Measure only one at a time too

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Microcontroller | Raspberry Pi Pico 2 (powered from USB) |
| R1 | Resistor (LED current limit) | 330 Ω |
| D1 | LED | red, 5mm |
| M1 | Servo motor | SG90 (3 wires) |
| — | Servo power supply | 5 V (4 batteries giving 4.8 to 6 V, or an AC adapter. One that withstands over 500 mA at start-up) |
| — | Instrument | Scope of the Analog Discovery 3 (1+ = GP15, 2+ = GP14, 1− and 2− = GND) |

## Instrument settings

The instrument is the AD3 oscilloscope (Scope). The LED PWM is a 1 kHz square wave, and the change of duty cycle can be seen only in the time waveform.
How to measure the servo signal (GP14) is in 11-13.

| Item | Value |
| --- | --- |
| Power | USB of the Pico 2 (Supplies on the AD3 is not used) |
| CH1 (1+) | GP15 (LED). 1 V/div, 0 V three divisions up from the bottom |
| CH2 (2+) | GP14 (servo). The same 1 V/div |
| 1− and 2− | GND |
| For the LED (Fig. 4) | Time range 500 µs/div (microseconds, 5 ms per screen, 5 periods), trigger on the rising edge of CH1 at 1.65 V. Place cursor X1 inside H (100 µs) and X2 inside L (600 µs). The Duty reading is 25% |
| Measurements | Frequency, Duty, Maximum |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/scope/04-pwm-led-servo.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 LED PWM on GP15 — 1kHz, duty cycle 25%
time: 500us/div
trigger: ch1 rising 1.65V at -4div
ch1: {wave: pulse 1kHz 1.65V offset 1.65V duty 25%, range: 1V/div, position: -3div}
cursors: [100us, 600us]
measure: [freq, duty, vmax]
```

</details>

- The readings in Fig. 4 are Frequency 1 kHz, Duty 25.0% (H width 250 µs ÷ period 1 ms), Maximum 3.30 V. X1 is inside H at 3.3 V and X2 inside L at 0 V. In the table in "Values to check", the average LED current at 25% is about 1.0 mA.
  The height of H is 3.3 V (the output of GP15). At a duty cycle of 50% the H width becomes 500 µs
- The figure shows an ideal shape. On real hardware the edges are rounded, and H may fall a little short of 3.3 V

## Program

As in 11-1, C/C++ is listed first and MicroPython second. The build and the write are the same as in 11-1
(in `CMakeLists.txt` change the name to `pwmled` or `pwmservo` and set `target_link_libraries` to
`pico_stdlib hardware_pwm`. `cmake -B build -DPICO_BOARD=pico2 && cmake --build build`,
copy the `.uf2` to the BOOTSEL drive).

The PWM of the Pico 2 is handled by several generators called slices. One slice can output to two
pins, A and B, but the period (frequency) is shared by the two. GP14 and GP15 are the A and B outputs of the same slice 7,
so a 1 kHz LED and a 50 Hz servo cannot be output at the same time. Use the LED
program below and the servo program of 11-13 separately (to use both at once, move one of them to a pin of another slice).

### LED dimming

C/C++ (Pico SDK): `main.c` (1 kHz, raises the duty in 16 steps).

```c
#include "pico/stdlib.h"
#include "hardware/pwm.h"

#define LED_PIN 15
#define WRAP 999            // one period is 1000 counts
#define STEPS 16

int main(void) {
    gpio_set_function(LED_PIN, GPIO_FUNC_PWM);
    uint slice = pwm_gpio_to_slice_num(LED_PIN);
    pwm_set_clkdiv(slice, 150.0f);     // 150MHz / 150 / 1000 = 1kHz
    pwm_set_wrap(slice, WRAP);
    pwm_set_gpio_level(LED_PIN, 0);
    pwm_set_enabled(slice, true);

    for (int step = 0; step < STEPS; step++) {     // gradually brighter
        pwm_set_gpio_level(LED_PIN, (WRAP + 1) * step / STEPS);
        sleep_ms(50);
    }
    while (true) tight_loop_contents();            // stay at the last brightness
}
```

In the PWM, one period is the counter counting from 0 to `WRAP` and returning to 0, and H is output only while the counter
is smaller than the "level".

- `gpio_set_function(LED_PIN, GPIO_FUNC_PWM)` switches GP15 to the PWM output, and
  `pwm_gpio_to_slice_num()` gets the number of GP15's slice
- `pwm_set_clkdiv(slice, 150.0f)` sets how fast the counter counts. `150.0f` is the divider ratio that divides the Pico 2's
  default system clock of 150 MHz by 150, so the counter advances at 1 MHz
- `pwm_set_wrap(slice, 999)` makes one period 1000 counts. 1 MHz ÷ 1000 = 1 kHz
- `pwm_set_gpio_level()` sets the level (the length of H). 0 is always L and 1000 is always H.
  The loop raises it in 16 steps: 0, 62, 125, … (the last is 937, about 94%)
- `pwm_set_enabled(slice, true)` starts it. `tight_loop_contents()` is a wait that does nothing

MicroPython: `PWM(Pin(15))` prepares the PWM, `freq(1000)` sets the frequency, and `duty_u16()` sets the
duty cycle from 0 to 65535 (65535 is 100%).

```python
from machine import Pin, PWM
import time

led = PWM(Pin(15))
led.freq(1000)  # 1kHz, a frequency at which no flicker is visible

for duty in range(0, 65536, 4096):   # gradually brighter
    led.duty_u16(duty)
    time.sleep(0.05)
```

## Values to check

Find the LED current by measuring across R1 with the multimeter on a DC voltage range and dividing by 330 Ω
(most multimeters show the average voltage of fast PWM). Looking at GP15 with the Analog Discovery 3 oscilloscope
shows that only the H width changes while the period stays at 1 ms (0-3).

| Duty cycle | Average LED current (calculated) | Brightness |
| --- | --- | --- |
| 0% | 0 mA | off |
| 25% | about 1.0 mA | dim |
| 50% | about 2.0 mA | half on |
| 100% | about 3.9 mA (same as 11-1) | maximum |

The average current is almost proportional to the duty cycle (3.9 mA × duty cycle), but the brightness seen by the human eye
is not. The eye responds almost logarithmically, so a 50% duty hardly looks like "half the brightness".

The C/C++ program was confirmed to build as far as the `.uf2` with `PICO_BOARD=pico2`.
It has not yet been tested on hardware. The MicroPython program has not been run (not verified).

## Verification with LTspice

`sim/04-pwm-led-servo.cir` drives the LED of Fig. 1 with the 1 kHz PWM of GP15 (3.3 V, an ideal source) and reads the average current.
The LED uses the same assumed model as 1-1. Not measured.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Average current at 25 % | about 1.0 mA | 1.02 mA | Agrees |
| 50 % | about 2.0 mA | 2.03 mA | Agrees |
| 100 % | about 3.9 mA | 4.06 mA | Agrees (the same difference as 11-1) |

</details>

The PWM values were checked by arithmetic. A divider ratio of 150 turns 150 MHz into 1 MHz (1 µs per count), and `WRAP` 999 gives 1 kHz.
The last of the 16 steps is 15 × 62.5 = 937.5 → 937 (about 94 %).

## Verification with the program

The program from the text was run on a PC, and the same quantities as in the text's table were compared (`npm run pico:test`, `npm run pico`). **It has not yet been tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| LED: slice and pin | GP15 is B of slice 7. The GPIO function is PWM | C: mock of the Pico SDK |
| LED: period | 1 kHz (1 ms) | C: mock of the Pico SDK; MicroPython: stub of `machine` |
| LED: duty | The last step is 937 / 1000 = 93.7 % (MicroPython: 61440 / 65535 = 93.75 %) | C: mock of the Pico SDK; MicroPython: stub of `machine` |

Not checked: the separate supply; the LED brightness. The PWM output does not appear in the GPIO record of picoemu, so it was not checked with picoemu

## Sources

Original work. The rough guide for the load on the Pico 2's 3V3 (under 300 mA) comes from the [Raspberry Pi Pico 2 datasheet](https://datasheets.raspberrypi.com/pico/pico-2-datasheet.pdf),
and the PWM API from the [Pico SDK](https://github.com/raspberrypi/pico-sdk) (`hardware_pwm`).
