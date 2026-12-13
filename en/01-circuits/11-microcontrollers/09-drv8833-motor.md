---
book: circuits
chapter: 11
id: 11-9
title: Motor Driver (DRV8833)
tier: 200
source: 自作
era: 今
ja: b62120b6a33ba098d00eedfa413295aa5188430b
---

# 11-9 Motor Driver (DRV8833)

In 7-3 an H-bridge of four switches changed the direction of a motor. The DRV8833 (TI) is an IC with two such H-bridges (A and B) made of MOSFETs.
The combination of H and L on its two inputs (AIN1, AIN2) selects forward, reverse, brake or coast. Making one input a PWM signal also sets the speed.
Here two PWM outputs of the Pico 2 drive side A and turn the same small motor as in 7-2: forward 50 % → brake → reverse 50 % → brake.

| AIN1 | AIN2 | AOUT1 | AOUT2 | Action |
| --- | --- | --- | --- | --- |
| L | L | open | open | Coast |
| L | H | L | H | Reverse |
| H | L | H | L | Forward |
| H | H | L | L | Brake |

(Table 1 of the TI DRV8833 datasheet.) **With AIN1 held H and AIN2 driven by PWM**, the bridge alternates between "forward" and "brake".
During braking the motor current keeps flowing around the two lower MOSFETs (slow decay). The fraction of time AIN2 is L is the fraction of the average voltage applied to the motor.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/circuit/09-drv8833-motor.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Two Pico 2 PWMs drive side A of a DRV8833
parts:
  U1: pico2 3,3 mirror
  G4: ground 1.75,1.25 r90
  U2:
    type: device
    model: DRV8833-POLOLU
    label: DRV8833
    at: 12,5.5
    pins: [SLP, VIN, AIN1, AIN2, AOUT1, AOUT2, GND]
  V5: vcc 10.75,4 5V
  G1: ground 11,7
  R1: resistor 8.5,6.25 8.5,7.25 15
  M1: motor 8.5,7.25 8.5,8.25
wires:
  - U1.GND38 -- 1.75,1.25
  - U1.GP14 -- U2.AIN1
  - U1.GP15 -- U2.AIN2
  - U2.VIN -- 10.75,5 -- 10.75,4
  - U2.SLP -- 10.75,4.75
  - U2.GND -| 11,7
  - U2.AOUT1 -- 8.5,5.75 -- 8.5,6.25
  - 8.5,8.25 -- 10.25,8.25 -- 10.25,6 -- U2.AOUT2
style:
  grid: on
```

</details>

- GP14 (AIN1) and GP15 (AIN2) are A and B of the same PWM slice (number 7) of the RP2350. They share one frequency (20 kHz), and only the length of H is set separately
- The DRV8833 is used on the Pololu 2130 board (DRV8833 Dual Motor Driver Carrier). The motor supply VIN is 5 V and an input H is 2 V or more (V<sub>IH</sub> in the datasheet),
  so the 3.3 V outputs of the Pico 2 drive it directly
- With SLP (nSLEEP) at L the IC stays asleep. Its H minimum is 2.5 V, so connect it to VIN (5 V) (the recommended input is up to 5.75 V)
- R1 (15 Ω (ohms), 1 W) limits the current as in 7-2. Even when the motor is stopped by hand (stall), the current stays at 5 V ÷ (15 Ω + 11.8 Ω + 0.36 Ω) ≈ 0.18 A
  (11.8 Ω comes from the RF-300CA stall current of 0.17 A at 2 V, and 0.36 Ω is the on-resistance of the upper and lower MOSFETs of the DRV8833, 200 mΩ + 160 mΩ)
- The 5 V for the motor comes from a USB adapter (1 A or more) separate from the Pico 2. It draws about 0.18 A at stall (about 0.9 W at 5 V), so Supplies on the AD3 is not used, to protect the AD3 from the back EMF and inrush current of the motor. Connect its GND to the Pico 2

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/breadboard/09-drv8833-motor.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 DRV8833, motor off board, motor 5V from adapter
board: full
parts:
  MCU: pico2 @ h5
  W1:
    type: usb-cable
    from: MCU.USB
  R1: resistor i48 i53 15
  PS:
    type: device
    at: bottom
    label: 5V USB adapter
    pins: [V+, GND]
  DRV:
    type: device
    model: DRV8833-POLOLU
    at: bottom
    label: DRV8833 module
    pins: [AIN1, AIN2, GND, SLP, VIN, AOUT1, AOUT2]
  M1:
    type: device
    at: bottom
    label: DC motor RF-300CA
    pins: [1, 2]
  SC:
    type: device
    at: top
    label: AD3 Scope
    pins: [1+, 2+, 1-, 2-]
wires:
  - MCU.GND38 -- -t7 black
  - -t62 -- -b62 black
  - DRV.AIN1 -- j23 yellow
  - MCU.GP15 -- i27 green
  - DRV.AIN2 -- j27 green
  - DRV.GND -- -b30 black
  - DRV.SLP -- +b32 red
  - DRV.VIN -- +b34 red
  - DRV.AOUT1 -- j48 orange
  - j53 -- M1.1 orange
  - DRV.AOUT2 -- j57 blue
  - i57 -- M1.2 blue
  - PS.V+ -- +b12 red
  - PS.GND -- -b13 black
  - SC.1+ -- g27 green
  - SC.2+ -- h48 orange
  - SC.1- -- -t30 black
  - SC.2- -- -t31 black
```

</details>

- The DRV8833 board and the motor sit off the breadboard and are connected by wires. The pin names match the printing on the Pololu 2130
- Connect `GND` of the Pico 2 (upper side of column 7) to the top − rail. The top and bottom − rails are joined by the wire at the right end. The bottom + rail is 5 V (V+ of the USB adapter)
- GP14 (lower side of column 23) goes from `j23` by a yellow wire to AIN1. GP15 (lower side of column 24) is carried by a green wire to column 27 and goes from `j27` to AIN2
- SLP and VIN go to the bottom + rail (5 V), and GND to the bottom − rail
- AOUT1 goes to `j48`, through R1 (columns 48 to 53, row i), and from `j53` to pin 1 of the motor. AOUT2 goes through `j57` and `i57` to pin 2 of the motor
- On the AD3 only the Scope is used. Connect 1+ to AIN2 (`g27`) and 2+ to AOUT1 (`h48`), and 1− and 2− to the top − rail
- The motor current through the breadboard is about 0.18 A even at stall (calculated). It is within the 200 mA for a wire in one hole, but the margin is small. Do not leave the motor stalled for long

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Microcontroller | Raspberry Pi Pico 2 (powered over USB) |
| U2 (DRV in Fig. 2) | Motor driver board | DRV8833 (Pololu 2130) |
| M1 | DC motor (the same low-current product as in 7-2) | Mabuchi RF-300CA-11440 (0.7–5.0 V; at 2 V, 0.018 A no-load and 0.17 A stall) |
| R1 | Resistor (limits the motor current, 1 W) | 15 Ω |
| — | Power supply | 5 V USB adapter (1 A or more). To protect the AD3 from the back EMF and inrush current of the motor |
| — | Instrument | Scope of the Analog Discovery 3 (1+ = AIN2, 2+ = AOUT1, 1− and 2− = GND) |

## Instrument settings

The instrument is the AD3 oscilloscope (Scope). Overlay AIN2 and AOUT1 during forward 50 %, and see that **AOUT1 is 5 V only while AIN2 is L**.

| Item | Value |
| --- | --- |
| Power | USB for the Pico 2, the 5 V USB adapter for the motor |
| CH1 (1+) | AIN2 (GP15). 1 V/div, 0 V half a division above the center |
| CH2 (2+) | AOUT1. 2 V/div, 0 V half a division up from the bottom |
| Time range | 10 µs/div (microseconds; two periods of 20 kHz) |
| Trigger | Rising edge of CH1, 1.65 V. Place the trigger point one division from the left |
| Measurements | Frequency, Duty |
| Cursors | X1 at 10 µs (AIN2 is H), X2 at 35 µs (AIN2 is L) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/scope/09-drv8833-motor.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Forward 50 % - AOUT1 is 5V only while AIN2 is L
time: 10us/div
trigger: ch1 rising 1.65V at -4div
ch1: {wave: square 20kHz 1.65V offset 1.65V, range: 1V/div, position: 0.5div}
ch2: {wave: = 5V - 5V * ch1 / 3.3V, range: 2V/div, position: -3.5div}
cursors: [10us, 35us]
measure: [freq, duty]
```

</details>

- CH1 (AIN2) is 20 kHz with H for 50 %. CH2 (AOUT1) is its inverse: 5 V only for the 25 µs AIN2 is L, and 0 V (brake) for the 25 µs it is H
- At X1 (10 µs) AIN2 = 3.3 V and AOUT1 = 0 V; at X2 (35 µs) AIN2 = 0 V and AOUT1 = 5 V
- The figure shows the ideal shape. On a real AOUT1 the edges carry ringing from the inductance of the motor winding and the wiring (a few hundred ns as a rough guide)

## Program

### C/C++ (Pico SDK)

```c
#include "pico/stdlib.h"
#include "hardware/pwm.h"

#define PIN_AIN1 14     // A of PWM slice 7
#define PIN_AIN2 15     // B of PWM slice 7
#define TOP 7499        // 150 MHz / 7500 = 20 kHz

// duty: -100 to 100 (%). Positive is forward, negative is reverse, 0 is brake (slow decay)
static void motor(int duty) {
    uint n = (TOP + 1) * (uint)(duty < 0 ? -duty : duty) / 100;
    if (duty >= 0) {                              // AIN1 held H, fraction of AIN2 at L = duty
        pwm_set_gpio_level(PIN_AIN1, TOP + 1);
        pwm_set_gpio_level(PIN_AIN2, TOP + 1 - n);
    } else {                                      // AIN2 held H, fraction of AIN1 at L = duty
        pwm_set_gpio_level(PIN_AIN1, TOP + 1 - n);
        pwm_set_gpio_level(PIN_AIN2, TOP + 1);
    }
}

int main(void) {
    gpio_set_function(PIN_AIN1, GPIO_FUNC_PWM);
    gpio_set_function(PIN_AIN2, GPIO_FUNC_PWM);
    uint slice = pwm_gpio_to_slice_num(PIN_AIN1);
    pwm_set_clkdiv(slice, 1.0f);
    pwm_set_wrap(slice, TOP);
    motor(0);
    pwm_set_enabled(slice, true);

    while (true) {
        motor(50);  sleep_ms(2000);   // forward 50 %
        motor(0);   sleep_ms(1000);   // brake
        motor(-50); sleep_ms(2000);   // reverse 50 %
        motor(0);   sleep_ms(1000);
    }
}
```

- With `pwm_set_wrap(slice, 7499)` the counter counts 0 to 7499 for one period (150 MHz ÷ 7500 = 20 kHz). A level of 7500 keeps the output H all the time
- 20 kHz is chosen to be above the pitch the human ear can hear (up to about 16 kHz), so the whine of the motor cannot be heard
- `CMakeLists.txt` has the same form as in 11-2, with the name `motor` and `target_link_libraries` set to `pico_stdlib hardware_pwm`

### MicroPython

```python
from machine import Pin, PWM
import time

FREQ = 20_000
ain1 = PWM(Pin(14), freq=FREQ, duty_u16=65535)
ain2 = PWM(Pin(15), freq=FREQ, duty_u16=65535)

def motor(duty):                  # -100 to 100 (%). 0 is brake
    n = 65535 * abs(duty) // 100
    if duty >= 0:
        ain1.duty_u16(65535)
        ain2.duty_u16(65535 - n)
    else:
        ain1.duty_u16(65535 - n)
        ain2.duty_u16(65535)

while True:
    motor(50)
    time.sleep(2)
    motor(0)
    time.sleep(1)
    motor(-50)
    time.sleep(2)
    motor(0)
    time.sleep(1)
```

## Values to check

| Measure | Expected value |
| --- | --- |
| How the motor turns | forward 2 s → stop 1 s → reverse 2 s → stop 1 s |
| PWM of AIN2 | 20 kHz, H for 50 % (during forward) |
| Average of AOUT1 (forward 50 %, multimeter on DC) | about 2.5 V (5 V × 50 %) |
| Current when the shaft is stopped by hand at forward 50 % | about 92 mA (voltage across R1 ÷ 15 Ω, calculated) |

Braking (AIN1 and AIN2 both H) stops the motor faster than coasting (both L). Compare by changing `motor(0)` in the program to coasting, with both levels set to 0.

## Verification with LTspice

`sim/09-drv8833-motor.cir` solves forward with slow decay (AIN1 = H, AIN2 = 20 kHz PWM). The MOSFETs of the DRV8833 are 0.18 Ω switches,
and the motor is the winding of a stopped motor (back EMF 0) represented by 11.8 Ω + 1 mH (the inductance is an assumption). These are not measured values.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Average of AOUT1 (50 %) | about 2.5 V | 2.48 V | Agrees |
| Average stall current (50 %) | about 92 mA | 92.1 mA | Agrees |
| Same (80 %) | 4.0 V ÷ 27.2 Ω ≈ 147 mA (arithmetic) | 147 mA | Agrees |
| Current ripple (50 %) | — | 60 mApp | Added (depends on the 1 mH assumption; the larger the inductance, the smaller it is) |

</details>

The stall current at 100 % is 5 V ÷ 27.2 Ω ≈ 0.18 A (arithmetic). The current keeps flowing during braking, so the average current is set by "average voltage ÷ resistance".
The PWM period was checked by arithmetic (150 MHz ÷ (7499 + 1) = 20 kHz; at 50 % the level of AIN2 is 3750).

## Verification with the program

The program from the text was run on a PC, and the same quantities as in the text's table were compared (`npm run pico:test`). **It has not yet been tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| PWM settings | GP14 and GP15 set to PWM of slice 7. Period 50 µs (20 kHz) | C: mock of the Pico SDK; MicroPython: stub of `machine` |
| Forward 50 % (at 1 s) | AIN1 at 100 %, AIN2 H for 50 % | C: mock of the Pico SDK; MicroPython: stub of `machine` |
| Brake (2.5 s) and reverse 50 % (4 s) | Both at 100 %. In reverse, AIN1 H for 50 % and AIN2 at 100 % | C: mock of the Pico SDK; MicroPython: stub of `machine` |

Not checked: operation of the DRV8833; motor current; waveform of AOUT1

## Sources

Original work. The input and output table, the input thresholds and the on-resistance of the MOSFETs of the DRV8833 come from the [TI DRV8833 datasheet](https://www.ti.com/lit/ds/symlink/drv8833.pdf) (Table 1, Table 2, Electrical Characteristics).

References: [Pololu DRV8833 Dual Motor Driver Carrier](https://www.pololu.com/product/2130), [Pico SDK (hardware_pwm)](https://github.com/raspberrypi/pico-sdk)
