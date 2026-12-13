---
book: analog-discovery
chapter: 7
id: 7-26
title: ADC sampling and aliasing on the Pico
tier: 200
source: 自作 (計器の操作は Digilent の Using the Waveform Generator・Using the Oscilloscope)
board: BB
ja: dc3c283b19b5379de1b1b546e312cb1823caaeda
---

# 7-26 ADC sampling and aliasing on the Pico

An ADC picks up the voltage at fixed intervals (sampling). When a wave faster than half the sampling frequency f<sub>s</sub> (the Nyquist frequency) goes in,
the wave formed by joining the picked-up points looks like **a different, slower frequency**. This is an **alias** (folding), and the frequency seen is
the difference between the input f and a multiple of f<sub>s</sub>, |f − n f<sub>s</sub>|. Here the Raspberry Pi Pico 2 reads GP26 at **10 kS/s**
and immediately sends each value back out through the PWM DAC of 7-22. With 9.5 kHz from **Wavegen** W1, the returned wave is 500 Hz.
Move the input over 0.5–25 kHz and check with **Scope** that the frequency seen folds back in a triangle. 7-21 used the ADC scale and 7-22 the DAC.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/circuit/26-adc-sampling-alias.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Sample GP26 at 10 kS/s, return it by GP16 PWM and RC
parts:
  U1: pico2 3,6
  G2: ground 5,3.2 r270
  R1: resistor 6,6 8.5,6 1k
  AD:
    type: device
    at: 12,6
    label: AD3 (W1 CH1)
    pins: [1+, W1, 1-, GND]
  G3: ground 9.5,8
  R2: resistor 6,10 8.5,10 10k
  C2: capacitor 8.5,10 8.5,12 10n
  G1: ground 8.5,12
  AE:
    type: device
    at: 12,10
    label: AD3 (CH2)
    pins: [2+, 2-]
  G4: ground 10,12
wires:
  - U1.GND38 -| 5,3.2
  - U1.GP26 -- 5.5,6
  - 5.5,6 -- 6,6
  - 5.5,6 -- 5.5,4.8
  - 5.5,4.8 -- 8,4.8
  - 8,4.8 |- AD.1+
  - AD.W1 -| 8.5,6
  - AD.1- -| 9.5,8
  - AD.GND -| 10,8
  - 9.5,8 -- 10,8
  - U1.GP16 -- 6,10
  - AE.2+ -| 8.5,10
  - AE.2- -| 10,12
style:
  grid: on
  pitch: 1.2
```

</details>

- **To see the alias, no low-pass filter (anti-aliasing filter) is put in front of the ADC on purpose.** R1 (1 kΩ (kilohm)) is only protection against a wrong W1 setting.
  In real measurements, put a filter that cuts below f<sub>s</sub> / 2 in front of the ADC to remove the components that would fold back
- The return side is the same PWM as in 7-22 (146.5 kHz, 10 bits). With R2 = 10 kΩ and C2 = 10 nF (τ (tau) = 0.1 ms, −3 dB at 1.6 kHz),
  500 Hz passes, and the corners of the 10 kS/s staircase and the 146.5 kHz of the PWM are attenuated
- The 12-bit ADC value is shifted right by 2 bits to become the 10-bit PWM level, so the input voltage becomes the output voltage as it is (assuming ADC_VREF and the GPIO H are the same 3.3 V)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/breadboard/26-adc-sampling-alias.svg)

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
  R1: resistor g26 g30 1k
  R2: resistor b24 b29 10k
  C2: capacitor c29 c31 10n
  AE:
    type: device
    at: top
    label: AD3 (CH2)
    pins: [2+, 2-]
  AD:
    type: device
    at: bottom
    label: AD3 (W1 CH1)
    pins: [GND, 1-, 1+, W1]
wires:
  - a14 -- a26 yellow
  - e26 -- f26 yellow
  - AD.1+ -- j26 yellow
  - AD.W1 -- j30 orange
  - AD.GND -- -b22 black
  - AD.1- -- -b23 black
  - a7 -- -t7 black
  - -t2 -- -b2 black
  - a31 -- -t31 black
  - AE.2+ -- a29 blue
  - AE.2- -- -t33 black
```

</details>

The AD3 is drawn as two boxes to keep the wires tidy (both are the same AD3). GP26 (column 14) is brought out to the right with a14–a26 (yellow), crosses the gap at column 26 (e26–f26),
and reaches R1 (g26–g30) in the lower block. W1 goes to j30, 1+ to j26. GP16 (column 24) goes through R2 (b24–b29) to C2 (c29–c31), and 2+ goes to a29.
The upper −t and the lower −b are joined by a wire in column 2, and the GND of the Pico 2 (pin 38) goes from a7 to −t.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1 = Sine, 9.5 kHz, Amplitude 1 V, Offset 1.65 V (0.65–2.65 V). **Check Amplitude and Offset before turning the output on** |
| Scope | CH1 and CH2 both 1 V/div, Time 500 µs/div (µs is microseconds), Trigger on the rising edge of CH2 at 1.634 V. Add Frequency and Peak to Peak in Measure |
| Sweep | Change the W1 frequency from 0.5 kHz to 25 kHz and read the CH2 frequency (the points of Fig. 4) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/scope/26-adc-sampling-alias.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 9.5 kHz (CH1) at 10 kS/s returns as 500 Hz (CH2)
time: 500us/div
trigger: ch2 rising 1.634V
ch1: {wave: sine 9.5kHz 1V offset 1.65V, range: 1V/div, position: 0.5div}
ch2: {wave: sine 500Hz 0.94V offset 1.634V, range: 1V/div, position: -3.5div}
cursors: [0, 2ms]
measure: [freq, vpp]
```

</details>

At 500 µs/div the 9.5 kHz of CH1 looks like a dense band, but CH2 is a slow 500 Hz. The striped pattern on CH1 in Fig. 3 is folding caused by the points used to draw the figure being coarse compared with 9.5 kHz, the very phenomenon of this exercise (on the real screen the AD3 samples fast, so it is a nearly solid band). The 146.5 kHz ripple of the PWM (57 mVpp) rides on CH2.

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/graph/26-adc-sampling-alias.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Input frequency vs frequency seen at 10 kS/s
x: Input frequency Hz 0..25k
y: Frequency seen Hz 0..6k
lines:
  Frequency seen Hz:
    - 0 0
    - 5k 5k
    - 10k 0
    - 15k 5k
    - 20k 0
    - 25k 5k
notes:
  - mark 9.5k
  - mark 10.5k
  - mark 20.5k
```

</details>

## Pico 2 program

It reads GP26 every 100 µs and immediately makes the value the PWM level of GP16. C/C++ (Pico SDK) comes first, MicroPython second.

### C/C++ (Pico SDK)

```c
#include "pico/stdlib.h"
#include "hardware/adc.h"
#include "hardware/pwm.h"

#define RATE_HZ   10000u
#define PERIOD_US (1000000u / RATE_HZ)   // every 100 µs = 10 kS/s
#define PWM_PIN   16

int main(void) {
    adc_init();
    adc_gpio_init(26);                   // GP26 = ADC0
    adc_select_input(0);

    gpio_set_function(PWM_PIN, GPIO_FUNC_PWM);
    uint slice = pwm_gpio_to_slice_num(PWM_PIN);
    pwm_set_clkdiv(slice, 1.0f);
    pwm_set_wrap(slice, 1023);           // 10 bits, 146.5 kHz (same as 7-22)
    pwm_set_enabled(slice, true);

    uint64_t next = time_us_64();
    while (true) {
        next += PERIOD_US;
        while (time_us_64() < next) tight_loop_contents();
        uint16_t code = adc_read() & 0x0fff;          // 0-4095
        pwm_set_gpio_level(PWM_PIN, code >> 2);       // scale to 0-1023 and send back
    }
}
```

`CMakeLists.txt` has the same form as in 7-3, with `pico_stdlib hardware_adc hardware_pwm` in `target_link_libraries`.
With `RATE_HZ` set to 20000, the folding points (where Fig. 4 reaches 0) move to every 20 kHz.

### MicroPython

```python
from machine import ADC, Pin, PWM
import time

RATE_HZ = 10_000
PERIOD_US = 1_000_000 // RATE_HZ      # every 100 µs = 10 kS/s
adc = ADC(Pin(26))                    # GP26 = ADC0
pwm = PWM(Pin(16), freq=146_484)      # same DAC as 7-22

nxt = time.ticks_us()
while True:
    nxt = time.ticks_add(nxt, PERIOD_US)
    d = time.ticks_diff(nxt, time.ticks_us())
    if d > 0:
        time.sleep_us(d)
    pwm.duty_u16(adc.read_u16())      # send back as 0-65535
```

In MicroPython, when one pass takes longer than 100 µs, the sample interval grows and the frequency seen shifts too (rough guide).

## Parts

| Part | Value / part number | Note |
| --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | Powered from USB. ADC0 = GP26, PWM = GP16 |
| R1 | 1 kΩ | Protection. 1.7 mA even if W1 is at 5 V |
| R2 | 10 kΩ | RC of the return side |
| C2 | 10 nF (103) | Ceramic. τ = 0.1 ms |
| Power supply | USB 5 V | The AD3 Supplies are not used |

## Values to check

Calculated values. f<sub>s</sub> = 10 kS/s, Nyquist frequency 5 kHz. Frequency seen = |f − n × 10 kHz| (n is the integer closest to f).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Input 1 kHz, 4 kHz | 1 kHz, 4 kHz | Below the Nyquist frequency it stays as it is |
| Input 6 kHz | 4 kHz | Above 5 kHz it folds back |
| Input 9.5 kHz, 10.5 kHz, 20.5 kHz | 500 Hz in every case | Near a multiple of 10 kHz it turns into a slow wave |
| Input 10 kHz | 0 Hz (a stationary DC; the value depends on the phase) | The samples always land on the same phase |
| CH2 amplitude at 9.5 kHz | 0.94 V<sub>p</sub> (1.88 Vpp), mean 1.634 V | 0.996 (averaging of the staircase, sinc) × 0.945 (RC and the 1 MΩ of Scope) |
| Images left on CH2 (9.5 and 10.5 kHz) and the PWM | about 9 mV and 7 mV, PWM ripple 57 mVpp | What remains after the RC attenuation |

**An alias cannot be told apart.** Whether a wave that looks like 500 Hz is really 500 Hz or a disguised 9.5 kHz cannot be known from the samples alone.
That is why components that would fold back are removed by a filter in front of the ADC. **If it does not work**: if CH2 shows the same frequency as CH1, the input is below 5 kHz;
if CH2 is flat, check the PWM and the R2 and C2 columns; if CH1 shows nothing, check Enable of W1.

## Verification with LTspice

`02-analog-discovery/07-logic/sim/26-adc-alias-rc.cir`. The input side (R1 and the 24 pF of Scope, with an ADC input of 100 kΩ as the worst-case assumption) and
the RC of the return side (including the 1 MΩ of Scope) were solved with `.ac`. The sampling itself and the sinc of the staircase are arithmetic.

<details><summary>Results table</summary>

| Value in the text | LTspice | Verdict |
| --- | --- | --- |
| Return-side RC passes 0.945 times at 500 Hz | −0.488 dB = 0.945 times | agrees |
| 0.165 and 0.150 times for the images at 9.5 kHz and 10.5 kHz (× sinc 0.0524 and 0.0474 gives 9 mV and 7 mV) | −15.64 dB and −16.49 dB = 0.165 and 0.150 times | agrees |
| About 1/92 at the 146.5 kHz of the PWM | −39.28 dB = 0.0109 times | agrees |
| Fraction reaching the ADC at 9.5 kHz on the input side | −0.086 dB = 0.990 times (worst case of 100 kΩ). Amplitude 0.93–0.94 V<sub>p</sub> | agrees |

</details>

## Verification with the program

The program in the text was run on a PC and the same quantities as in the tables of the text were compared (`npm run pico:test`). **Not yet tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| Sample interval | Every 100 µs (10 kS/s) | C: Pico SDK mock; MicroPython: `machine` stub |
| Values sent back | Given a 9.5 kHz, 1 V<sub>p</sub> sine, the sequence of PWM levels is a 500 Hz sine (one cycle in 20 samples) (level = code / 4) | C: Pico SDK mock; MicroPython: `machine` stub |
| PWM period | GP16, 6.827 µs with wrap 1023 and clkdiv 1 | C: Pico SDK mock |

Not checked: the real conversion time and noise of the ADC, and the voltage after the RC.

## Sources

Original work. Instrument names and operation from Digilent's
[Using the Waveform Generator](https://digilent.com/reference/test-and-measurement/guides/waveforms-waveform-generator) and
[Using the Oscilloscope](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope).
The input impedance of the ADC (at least 100 kΩ) from Table 1685 of the [RP2350 datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf),
the Scope input (1 MΩ ∥ 24 pF) from [Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf).
See also: [Aliasing (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E3%82%A8%E3%82%A4%E3%83%AA%E3%82%A2%E3%82%B7%E3%83%B3%E3%82%B0), [Sampling theorem (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/%E6%A8%99%E6%9C%AC%E5%8C%96%E5%AE%9A%E7%90%86)
