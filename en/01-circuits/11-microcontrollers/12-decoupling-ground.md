---
book: circuits
chapter: 11
id: 11-12
title: Decoupling and Ground
tier: 200
source: 自作
era: 今
ja: a0e3cf7ca697065dc2ef47195fab0046ce95b985
---

# 11-12 Decoupling and Ground

A digital IC draws a large burst of current from the power supply only during the few ns (nanoseconds) in which its outputs switch. The wire from the power supply to the IC
has an inductance of about 10 nH per 1 cm of length (rough guide), so it cannot keep up with a sudden current, and the voltage at the VCC pin of the IC drops for an instant.
What prevents this is **a capacitor placed right next to the VCC and GND pins of the IC (decoupling, a bypass capacitor)**. The switching current comes from there,
and the long wire carries only the average current.

Here a PWM output of the Pico 2 drives one gate of a 74HC04 (six NOT gates) at 1 MHz, charging and discharging a 100 pF load.
Compare the voltage at the VCC pin of the 74HC04 with C1 (0.1 µF (microfarads)) plugged in and pulled out.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/circuit/12-decoupling-ground.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 1 MHz on GP15 drives a 74HC04, C1 beside the VCC pin
parts:
  U1: pico2 3,5 mirror
  U2: dip14 10,7 74HC04
  P3V3: vcc 1,2.25 3.3V
  G4: ground 1.75,3.25 r90
  P3V3: vcc 11.5,5.25 3.3V
  C1: capacitor 12.25,6.25 12.25,7.25 100n
  G1: ground 12.25,7.25
  C2: capacitor 8.75,6.5 8.75,7.75 100p
  G2: ground 8.75,7.75
  G3: ground 9,8.5
  G5: ground 11,8.5
wires:
  - U1.3V3 -| 1,2.25
  - U1.GND38 -- 1.75,3.25
  - U1.GP15 -- 8.5,7.5 -- 8.5,6.25 -- U2.1A
  - U2.1Y -- 8.75,6.5
  - U2.2A -- 9,6.75
  - U2.3A -- 9,7.25
  - U2.GND -- 9,7.75
  - 9,6.75 -- 9,7.25 -- 9,7.75 -- 9,8.5
  - U2.VCC -- 11.5,6.25 -- 12.25,6.25
  - 11.5,6.25 -- 11.5,5.25
  - U2.6A -- 11,6.5
  - U2.5A -- 11,7
  - U2.4A -- 11,7.5
  - 11,6.5 -- 11,7 -- 11,7.5 -- 11,8.5
style:
  grid: on
```

</details>

- The 1 MHz square wave from GP15 goes into 1A (PIN 1), and 1Y (PIN 2) charges and discharges C2 (100 pF, standing in for a long wire or the input of the next IC)
- **C1 sits right next to VCC (PIN 14) and GND**. The schematic draws it partway along the VCC line, but on the real board place it so that "the wire from 3V3 reaches C1 first and then enters the IC"
- Connect the unused inputs (2A to 6A) to GND. If a CMOS input is left open, its voltage wanders, current flows inside, and the output switches on its own (10-1)
- **GND is a wire too, just like the power supply.** If the GND wire is long, the return current lifts the GND pin of the IC (ground bounce). Make the GND of the Pico 2 and the 74HC04 thick and short, and gather them at one point

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/breadboard/12-decoupling-ground.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 C1 beside 74HC04 VCC (col 35), VCC shakes without it
board: full
parts:
  MCU: pico2 @ h5
  W1:
    type: usb-cable
    from: MCU.USB
  U2: dip14 @ e35 74HC04
  C1: capacitor b35 b33 100n
  C2: capacitor h36 h31 100p
  SC2:
    type: device
    at: top
    label: AD3 Scope 2
    pins: [2+, 2-]
  SC1:
    type: device
    at: bottom
    label: AD3 Scope 1
    pins: [1+, 1-]
wires:
  - MCU.3V3 -- +t9 red
  - MCU.GND38 -- -t7 black
  - -t62 -- -b62 black
  - a35 -- +t34 red
  - a33 -- -t33 black
  - a36 -- -t36 black
  - a38 -- -t38 black
  - a40 -- -t40 black
  - j37 -- -b37 black
  - j39 -- -b39 black
  - j41 -- -b41 black
  - j31 -- -b31 black
  - MCU.GP15 -- i35 yellow
  - SC1.1+ -- g36 green
  - SC1.1- -- -b44 black
  - SC2.2+ -- c35 orange
  - SC2.2- -- -t45 black
```

</details>

- Plug the 74HC04 (U2) in at e35. The top row from the left is PIN 14 (VCC), 6A, 6Y, 5A, 5Y, 4A, 4Y; the bottom row from the left is 1A, 1Y, 2A, 2Y, 3A, 3Y, PIN 7 (GND)
- VCC (upper side of column 35) goes from `a35` to the top + rail (3V3 of the Pico 2). C1 (columns 35 to 33, row b) sits between the VCC column and column 33, which is dropped to the top − rail
- The unused inputs 6A, 5A and 4A (upper side of columns 36, 38, 40) go to the top − rail; 2A and 3A (lower side of columns 37, 39) and GND (lower side of column 41) go to the bottom − rail. The top and bottom − rails are joined at the right end
- GP15 (lower side of column 24) goes by a yellow wire to 1A (lower side of column 35). C2 (columns 36 to 31, row h) sits between the 1Y column and column 31, which is dropped to the bottom − rail
- Connect 1+ of the AD3 Scope to 1Y (`g36`) and 2+ to VCC (`c35`). In Fig. 2 the same AD3 is drawn as two boxes (top and bottom)
- **Comparison experiment**: pull out C1 and also replace the wire at `a35` with a long wire of about 15 cm, and the VCC fluctuation gets larger. Put C1 back and it gets smaller
- The current through the breadboard is small, 100 pF × 3.3 V × 1 MHz ≈ 0.33 mA on average (the peak current is about 80 mA, for only a few ns)

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Microcontroller | Raspberry Pi Pico 2 (powered over USB) |
| U2 | NOT ×6 | 74HC04 (used at 3.3 V) |
| C1 | Ceramic capacitor (decoupling) | 0.1 µF (104) |
| C2 | Ceramic capacitor (standing in for a load) | 100 pF (101) |
| — | Instrument | Scope of the Analog Discovery 3 (1+ = 1Y, 2+ = VCC, 1− and 2− = GND) |

## Instrument settings

The instrument is the AD3 oscilloscope (Scope). Zoom in on one edge where 1Y switches from L to H, and see **the dip in VCC at that moment**. Fig. 3 shows the case with C1 pulled out.

| Item | Value |
| --- | --- |
| Power | USB of the Pico 2 (Supplies on the AD3 is not used) |
| CH1 (1+) | 1Y. 1 V/div, 0 V half a division above the center |
| CH2 (2+) | VCC (PIN 14). 1 V/div, 0 V half a division up from the bottom |
| Time range | 20 ns/div |
| Trigger | Rising edge of CH1, 1.65 V. Place the trigger point two divisions from the left |
| Measurements | Minimum, Maximum |
| Cursors | X1 at 0 (the moment of switching), X2 at 100 ns (after it has settled) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/scope/12-decoupling-ground.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Without C1 - VCC dips the instant 1Y rises
time: 20ns/div
trigger: ch1 rising 1.65V at -3div
ch1: {wave: square 1MHz 1.65V offset 1.65V, range: 1V/div, position: 0.5div}
ch2: {wave: ch1 | hp 10ns | clip 0V | gain -0.6 | offset 3.3V, range: 1V/div, position: -3.5div}
cursors: [0, 100ns]
measure: [vmin, vmax]
```

</details>

- At the instant 1Y rises to H (X1), the long wire cannot supply the current that charges C2, and VCC (CH2) dips from 3.3 V to about 1.3 V (the value from the LTspice model below; the figure simplifies the shape)
- It recovers in a few tens of ns (3.3 V at X2). If the dip goes below the input L maximum (around 1 V for the 74HC04 at 3.3 V; V<sub>IL</sub> in the datasheet is proportional to the supply),
  other circuits switch by mistake
- With C1 plugged in, the dip shrinks to about 0.15 V (see LTspice below). The figure shows the ideal shape; a real one has ringing from the inductance and capacitance of the wires
- Within the bandwidth of the AD3 Scope (about 30 MHz) the ns peaks look rounded. Read the depth of the dip as a rough guide

## Program

### C/C++ (Pico SDK)

```c
#include "pico/stdlib.h"
#include "hardware/pwm.h"

#define PIN_OUT 15      // B of PWM slice 7
#define TOP 149         // 150 MHz / 150 = 1 MHz

int main(void) {
    gpio_set_function(PIN_OUT, GPIO_FUNC_PWM);
    uint slice = pwm_gpio_to_slice_num(PIN_OUT);
    pwm_set_clkdiv(slice, 1.0f);
    pwm_set_wrap(slice, TOP);
    pwm_set_gpio_level(PIN_OUT, (TOP + 1) / 2);   // H for 50 %
    pwm_set_enabled(slice, true);
    while (true) {
        tight_loop_contents();                     // the PWM keeps running without the CPU
    }
}
```

`CMakeLists.txt` has the same form as in 11-2, with the name `pwm1m` and `target_link_libraries` set to `pico_stdlib hardware_pwm`.

### MicroPython

```python
from machine import Pin, PWM

out = PWM(Pin(15), freq=1_000_000, duty_u16=32768)   # 1 MHz, H for 50 %
```

## Values to check

| Measure | Expected value |
| --- | --- |
| 1Y | 1 MHz square wave (GP15 inverted), 0 to 3.3 V |
| Dip in VCC (no C1, long wire) | drops by about 1 V to 2 V (model value; changes a lot with wire length and IC) |
| VCC fluctuation (with C1) | 0.2 V or less |
| C1 plugged in 10 columns away from the IC | close to no C1 (the inductance of the extra wire takes effect) |

## Verification with LTspice

`sim/12-decoupling-ground.cir` represents the wire from 3V3 to VCC as 150 nH + 0.1 Ω (ohms; a rough guide for 15 cm, an assumption), the output of the 74HC04 as a source with an internal resistance of 40 Ω (an assumption),
the capacitance inside the IC as 10 pF (an assumption), and C1 as 100 nF + an ESL of 2 nH (an assumption), and charges and discharges 100 pF at 1 MHz. These are not measured values.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Bottom of VCC without C1 | about 1.3 V | 1.33 V (fluctuation 3.0 Vpp) | Agrees (model value) |
| Bottom of VCC with C1 | a dip of about 0.15 V | 3.20 V (fluctuation 0.15 Vpp) | Agrees |
| Peak current in the wire (without C1 → with C1) | — | 47 mA → 1.9 mA | Added (with C1, the long wire carries only a current close to the average) |
| Average current | about 0.33 mA (100 pF × 3.3 V × 1 MHz) | — | Arithmetic |

</details>

The values without C1 are a worst-side estimate that puts the capacitance inside the IC as low as 10 pF. On real hardware the dip can be smaller because of things like the capacitance between breadboard wires.

## Verification with the program

The program from the text was run on a PC, and the same quantities as in the text's table were compared (`npm run pico:test`). **It has not yet been tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| PWM period and fraction of H | GP15 at 1 µs (1 MHz), 50 % | C: mock of the Pico SDK; MicroPython: stub of `machine` |

Not checked: the actual VCC fluctuation; operation of the 74HC04; ringing

## Sources

Original work.

References: [TI SN74HC04 datasheet](https://www.ti.com/lit/ds/symlink/sn74hc04.pdf), [バイパスコンデンサ (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/バイパスコンデンサ)
