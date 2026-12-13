---
book: circuits
chapter: 11
id: 11-13
title: Setting the Servo Angle by the PWM Pulse Width
tier: 100
board: BB
source: 自作
era: 今
ja: 5c450ce122e582eecf337627a742aeb0934a6630
---

# 11-13 Setting the Servo Angle by the PWM Pulse Width

**Build 11-4 (PWM LED dimming and a servo) first.** This exercise uses the board of Fig. 3 in 11-4 (a servo on GP14, the servo on a separate 5 V supply),
runs a program that sets the servo angle by the PWM pulse width, and measures the pulses on GP14 with the oscilloscope.
The servo signal convention (20 ms period, pulse width 1.0 to 2.0 ms), the caution about the separate supply and the explanation of PWM slices are as in 11-4.

## Schematic

The circuit is the same as Fig. 2 of 11-4. The servo runs from a separate 5 V supply, and only its signal line (SIG) connects to GP14. GND is shared with the Pico 2.

The servo pins in the schematic are in the order VCC, SIG, GND so that the lines do not cross. The SG90 connector order is brown (GND), red (VCC), orange (SIG), which differs from the figure.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/circuit/13-pwm-servo.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 GP14 sets the servo angle (servo on a separate 5V)
parts:
  U1: pico2 8,7 mirror
  GP: ground 6,5
  M1:
    type: device
    at: 12,10.6
    label: Servo
    pins: [VCC, SIG, GND]
  V5: vcc 11,9 5V
  GM: ground 11,12
wires:
  - U1.GND38 -| 6,5
  - U1.GP14 -- M1.SIG
  - M1.VCC -| 11,9
  - M1.GND -| 11,12
style:
  pitch: 1.2
  grid: on
```

</details>

## Wiring diagram

This figure picks out only the servo and AD3 wires used in this exercise from the board of Fig. 3 in 11-4. The LED (GP15) part of 11-4 can stay plugged in (the program of this exercise does not use GP15).

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/breadboard/13-pwm-servo.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Servo on GP14 (AD3 Scope 2+ only, own supply)
board: full
parts:
  MCU: pico2 @ h5
  W1:
    type: usb-cable
    from: MCU.USB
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
    pins: [2+, 2-]
wires:
  - SC.2+ -- i23 blue [v-36, h-86, v-100]
  - SC.2- -- -b35 black
  - j22 -- -b22 black
  - SV.SIG -- j23 yellow [v-26, h-40]
  - PS.+ -- SV.VCC red
  - PS.- -- SV.GND black
  - PS.- -- -b4 black [h-17, v-72]
```

</details>

- The servo signal line (SIG, yellow) comes from j23 of GP14 (pin 19, column 23). The power line (VCC, red) goes directly to + of the separate 5 V supply, and GND (black) directly to − of the supply.
  This keeps the servo current (SG90 rough guide: 100 to 250 mA while moving, over 500 mA when starting or stopping) out of the breadboard
- Also connect one wire from − of the supply to the − rail of the breadboard (column 4), and take GND of the Pico 2 (pin 18, column 22) from j22 to the − rail. This gives the signal a common reference
- The AD3 is not used as a power supply; connect **only the oscilloscope (Scope)**. Plug 2+ (blue) into the GP14 column (`i23`) and 2− (black) into the − rail. The Pico 2 is powered over USB

## Instrument settings

The instrument is the AD3 oscilloscope (Scope). The servo signal is a narrow pulse that is H for only 1 to 2 ms of each 20 ms period, so measure its width with the oscilloscope.

| Item | Value |
| --- | --- |
| Power | USB of the Pico 2 (Supplies on the AD3 is not used) |
| CH2 (2+) | GP14 (servo). 1 V/div |
| 2− | GND |
| For the servo (Fig. 3) | Time range 500 µs/div (microseconds), trigger on the rising edge of CH2 at 1.65 V. Read the pulse width (1.5 ms = 3 divisions) from the graticule. Place cursor X1 inside H (750 µs) and X2 inside L (3 ms). Changing to 5 ms/div shows two 20 ms periods |
| Measurements | Maximum, Minimum |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/scope/13-pwm-servo.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Servo signal on GP14 - 20ms period, 1.5ms (center)
time: 500us/div
trigger: ch2 rising 1.65V at -4div
ch2: {wave: pulse 50Hz 1.65V offset 1.65V duty 7.5%, range: 1V/div, position: -3div}
cursors: [750us, 3ms]
measure: [vmax, vmin]
```

</details>

- The width of H in Fig. 3 is 1.5 ms (3 divisions at 500 µs/div), 7.5% of the 20 ms period. X1 inside H reads 3.30 V and X2 inside L reads 0 V. 1.0 ms would be 5% and 2.0 ms 10%. Triggering on the rising edge fixes the start of the pulse at the left
- The figure shows the ideal shape. On hardware the edges are rounded, and H may fall a little short of 3.3 V

## Program

As in 11-1, C/C++ is listed first and MicroPython second. The build and the write are the same as in 11-4
(the name in `CMakeLists.txt` is `pwmservo`). GP14 is in the same slice 7 as GP15 for the LED, so use it separately from the LED program of 11-4.

C/C++ (Pico SDK): `main.c` (20 ms period, one count = 1 µs so the pulse width is given directly).
With a divider of 150 the counter runs at 1 MHz (one count = 1 µs), and with `WRAP` at 19999, 20000 counts
= 20 ms make one period. A level of 1500 keeps H for 1500 µs = 1.5 ms.

```c
#include "pico/stdlib.h"
#include "hardware/pwm.h"

#define SERVO_PIN 14
#define WRAP 19999          // 20000 counts = 20ms period

static void set_pulse_us(uint16_t us) {
    pwm_set_gpio_level(SERVO_PIN, us);   // 1 count = 1µs
}

int main(void) {
    gpio_set_function(SERVO_PIN, GPIO_FUNC_PWM);
    uint slice = pwm_gpio_to_slice_num(SERVO_PIN);
    pwm_set_clkdiv(slice, 150.0f);     // 150MHz / 150 = 1MHz (1 count = 1µs)
    pwm_set_wrap(slice, WRAP);
    pwm_set_enabled(slice, true);

    set_pulse_us(1500); sleep_ms(1000);   // center (0°)
    set_pulse_us(1000); sleep_ms(1000);   // -90°
    set_pulse_us(2000);                   // +90°
    while (true) tight_loop_contents();
}
```

MicroPython: `duty_u16()` takes a fraction with 20 ms as 65535, so convert the pulse width in ms to
`ms / 20 × 65535`.

```python
from machine import Pin, PWM
import time

servo = PWM(Pin(14))
servo.freq(50)          # 20ms period

def set_pulse_ms(ms):
    servo.duty_u16(int(ms / 20 * 65535))

set_pulse_ms(1.5)   # center (0°)
time.sleep(1)
set_pulse_ms(1.0)   # -90°
time.sleep(1)
set_pulse_ms(2.0)   # +90°
```

## Values to check

Servo pulse widths and the values to write in the program:

| Pulse width | Value for `pwm_set_gpio_level()` (C/C++, in 1 µs units) | Value for `duty_u16()` (MicroPython, calculated and truncated by `int()`) | Rough angle |
| --- | --- | --- | --- |
| 1.0 ms | 1000 | 3276 | −90° |
| 1.5 ms | 1500 | 4915 | 0° (center) |
| 2.0 ms | 2000 | 6553 | +90° |

The C/C++ program was confirmed to build as far as the `.uf2` with `PICO_BOARD=pico2`.
It has not yet been tested on hardware. The MicroPython program has not been run (not verified).

## Verification with LTspice

This exercise is out of scope for LTspice (the circuit is as in 11-4; the angle and torque of the servo are outside SPICE). The pulse widths and values were checked by arithmetic.
A divider of 150 turns 150 MHz into 1 MHz (one count = 1 µs), and `WRAP` 19999 gives 20 ms.
The values for `duty_u16()` are 1.0 ms: 1/20 × 65535 = 3276.75 → 3276; 1.5 ms: 4915.1 → 4915; 2.0 ms: 6553.5 → 6553, matching the table.

## Verification with the program

The program from the text was run on a PC, and the same quantities as in the text's table were compared (`npm run pico:test`, `npm run pico`). **It has not yet been tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| Servo: period | 20 ms (50 Hz) | C: mock of the Pico SDK; MicroPython: stub of `machine` |
| Servo: pulse width | 1.5 ms → 1.0 ms → 2.0 ms in that order (error under 1 µs) | C: mock of the Pico SDK; MicroPython: stub of `machine` |

Not checked: the actual angle of the servo; the separate supply. The PWM output does not appear in the GPIO record of picoemu, so it was not checked in picoemu

## Sources

Original work. The PWM API comes from the [Pico SDK](https://github.com/raspberrypi/pico-sdk) (`hardware_pwm`).
