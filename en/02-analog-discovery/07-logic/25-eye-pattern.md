---
book: analog-discovery
chapter: 7
id: 7-25
title: Imitating an eye pattern
tier: 200
source: 自作 (計器の操作は Digilent の Using the Oscilloscope)
board: BB
ja: a1659b8dd3d191c8c33a4118305cbbc0c132921b
---

# 7-25 Imitating an eye pattern

When a digital signal passes through wiring (a transmission line), its corners round off and traces of the previous bit remain in the next one (intersymbol interference, ISI).
**Cutting the received waveform into pieces one bit long and overlaying them all** opens a hole like an eye in the middle. This is the **eye pattern**,
and the height of the hole (the eye) shows "how surely 0 and 1 can be told apart". Dedicated instruments recover the clock and overlay the waveform;
here the overlay display of **Scope** on the AD3 imitates that. UART0 of the Raspberry Pi Pico 2 sends a pseudorandom sequence (PRBS7) at 1 Mbit/s,
and the RC of R1 = 1 kΩ (kilohm) and C1 stands in for a "narrow-bandwidth transmission line". C1 is changed between 220 pF and 1 nF to watch the eye close.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/circuit/25-eye-pattern.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 UART0 TX (GP16) through an RC line to the receiver
parts:
  U1: pico2 3,6
  G2: ground 5,3.2 r270
  R1: resistor 6,10 9,10 1k
  C1: capacitor 9,10 9,12 220p
  G1: ground 9,12
  AD:
    type: device
    at: 13,9.6
    label: AD3
    pins: [1+, 2+, 1-, 2-, GND]
  G4: ground 11.5,12
wires:
  - U1.GP16 -- 5.5,10
  - 5.5,10 -- 6,10
  - U1.GND38 -| 5,3.2
  - 5.5,10 -- 5.5,8.4
  - 5.5,8.4 -- 10,8.4
  - 10,8.4 |- AD.1+
  - 9,10 -- 10.5,10
  - 10.5,10 |- AD.2+
  - AD.1- -| 11.5,12
  - AD.2- -| 11,12
  - AD.GND -| 10.5,12
  - 10.5,12 -- 11,12 -- 11.5,12
style:
  grid: on
  pitch: 1.2
```

</details>

- The time constant of the line is τ (tau) = R1 × (C1 + 24 pF). The 24 pF is the input capacitance of Scope (AD3 specification). 0.244 µs (microseconds) with 220 pF, 1.024 µs with 1 nF
- One bit T = 1 µs. The worst-case 1 (a single 1 after a run of 0) only reaches 3.3 V × (1 − e<sup>−T/τ</sup>) by the end of the bit,
  and the worst-case 0 only reaches 3.3 V × e<sup>−T/τ</sup>. Eye height = 3.3 V × (1 − 2 e<sup>−T/τ</sup>)
- The TX of UART0 is put on GP16 (the UART function of the RP2350 can be chosen from GP0, GP12, GP16 and GP28). It can be built with the same layout as 7-22
- The output resistance of the GPIO (tens of Ω, rough guide) is small compared with R1 and is ignored

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/breadboard/25-eye-pattern.svg)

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
  R1: resistor b24 b29 1k
  C1: capacitor c29 c31 220p
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [1+, 2+, GND, 1-, 2-]
wires:
  - a31 -- -t31 black
  - a7 -- -t7 black
  - AD.1+ -- a24 yellow
  - AD.2+ -- a29 blue
  - AD.GND -- -t33 black
  - AD.1- -- -t34 black
  - AD.2- -- -t35 black
```

</details>

The layout is the same as 7-22, with R1 (b24–b29) at 1 kΩ and C1 (c29–c31) at 220 pF. 1+ goes to a24 (sending end), 2+ to a29 (receiving end).
For 1 nF, swap only C1 in the same holes.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Scope | CH1 and CH2 both 1 V/div, Time 200 ns/div (two bits). Trigger on both rising and falling edges of CH1 (Either) at 1.65 V, Position at −500 ns to put the edge toward the left of the screen |
| Overlay | Turn on the Persistence display for a few seconds. An eye opens on CH2 (rough guide; the name of the display differs between WaveForms versions) |
| Waveform in sequence | Time 1 µs/div, Trigger on the rising edge of CH1, Persistence off (Fig. 3 and Fig. 4) |

Looking at one sweep in sequence shows how far CH2 reaches at a single 1 and at a single 0 after a run of 1.
The overlaid eye is the outline of these two (and of even longer runs) laid on top of each other.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/scope/25-eye-pattern-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 C1 1 nF (τ 1.02 µs) — a single 1 reaches only 2.06 V
time: 1us/div
trigger: ch1 rising 1.65V at -4div
ch1: {wave: "= 3.3V * (step(t) - step(t - 1us) + step(t - 3us) - step(t - 6us) + step(t - 7us) - step(t - 8us))", range: 1V/div, position: 0.3div}
ch2: {wave: ch1 | rc 1.024us, range: 1V/div, position: -3.7div}
cursors: [999ns, 6.999us]
measure: [vmax]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/scope/25-eye-pattern-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 C1 220 pF (τ 0.244 µs) — reaches 0 V and 3.3 V
time: 1us/div
trigger: ch1 rising 1.65V at -4div
ch1: {wave: "= 3.3V * (step(t) - step(t - 1us) + step(t - 3us) - step(t - 6us) + step(t - 7us) - step(t - 8us))", range: 1V/div, position: 0.3div}
ch2: {wave: ch1 | rc 244ns, range: 1V/div, position: -3.7div}
cursors: [999ns, 6.999us]
measure: [vmax]
```

</details>

## Pico 2 program

It makes 127 bytes of PRBS7 (a feedback shift register for x<sup>7</sup> + x<sup>6</sup> + 1; it repeats every 127 bits and contains every run of 1 and of 0 from 1 to 7 long)
and sends them over a 1 Mbit/s UART. After every 127 bytes it pauses for 2 ms (the pause is just a long H, a kind of run of 1).
C/C++ (Pico SDK) comes first, MicroPython second.

### C/C++ (Pico SDK)

```c
#include "pico/stdlib.h"
#include "hardware/uart.h"

#define TX_PIN 16                // TX of UART0
#define BAUD   1000000           // 1 Mbit/s → 1 µs per bit
#define NBYTES 127
static uint8_t buf[NBYTES];

static void make_prbs7(void) {
    uint8_t lfsr = 0x7f;
    for (int i = 0; i < NBYTES; i++) {
        uint8_t b = 0;
        for (int k = 0; k < 8; k++) {
            uint8_t bit = ((lfsr >> 6) ^ (lfsr >> 5)) & 1;   // x^7 + x^6 + 1
            lfsr = (uint8_t)(((lfsr << 1) | bit) & 0x7f);
            b |= (uint8_t)(bit << k);                        // UART sends LSB first
        }
        buf[i] = b;
    }
}

int main(void) {
    uart_init(uart0, BAUD);
    gpio_set_function(TX_PIN, GPIO_FUNC_UART);
    uart_set_format(uart0, 8, 1, UART_PARITY_NONE);   // 8N1
    make_prbs7();
    while (true) {
        for (int i = 0; i < NBYTES; i++) uart_putc_raw(uart0, buf[i]);  // wait for room in the FIFO, then send
        sleep_ms(2);
    }
}
```

`CMakeLists.txt` has the same form as in 7-3 (`pico_stdlib hardware_uart`).

### MicroPython

```python
from machine import UART, Pin
import time


def prbs7(n):
    lfsr = 0x7F
    out = bytearray(n)
    for i in range(n):
        b = 0
        for k in range(8):
            bit = ((lfsr >> 6) ^ (lfsr >> 5)) & 1   # x^7 + x^6 + 1
            lfsr = ((lfsr << 1) | bit) & 0x7F
            b |= bit << k                           # UART sends LSB first
        out[i] = b
    return out


uart = UART(0, baudrate=1_000_000, tx=Pin(16))   # 8N1 is the default
buf = prbs7(127)
while True:
    uart.write(buf)
    time.sleep_ms(2)
```

The MicroPython `write` returns before the data is sent, so the length of the pause differs a little from the C version (rough guide; it does not affect the eye).

## Parts

| Part | Value / part number | Note |
| --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | Powered from USB. UART0 TX = GP16 |
| R1 | 1 kΩ | Stands in for the resistance of the line. The maximum of 3.3 mA is within the 4 mA (default) of the GPIO |
| C1 | 220 pF (221), 1 nF (102) | Swap them. Stands in for the capacitance at the receiving end |
| Power supply | USB 5 V | The AD3 Supplies are not used |

## Values to check

Calculated values. T = 1 µs, τ = 1 kΩ × (C1 + 24 pF).

| Measure | C1 = 220 pF (τ 0.244 µs) | C1 = 1 nF (τ 1.024 µs) | What it shows |
| --- | --- | --- | --- |
| End of a single 1 (X1 in the figure) | 3.24 V | 2.06 V | How far it can rise in one bit |
| End of a single 0 after three 1 (X2) | 0.055 V | 1.18 V | Traces of the previous bits (ISI) |
| Eye height (worst case) 3.3 V × (1 − 2 e<sup>−T/τ</sup>) | 3.19 V (97 %) | 0.81 V (25 %) | Margin for telling 0 from 1 at 1.65 V |
| Time of the eye center | about 0.5 µs after the edge | close to 1 µs after the edge (delayed) | Margin for the sampling time |

**How to read it**: as the eye height approaches 0, the receiver confuses 0 and 1 at the 1.65 V threshold. With τ close to T (1 nF)
the eye closes to a quarter and is eaten up by noise and threshold shifts (V<sub>IH</sub> 2.0 V and V<sub>IL</sub> 0.8 V of the Pico 2).
The faster the data is sent (the shorter T), the more the eye closes, so the balance between the bandwidth of the line and the bit rate becomes visible.
**If it does not work**: if CH1 has no signal, check the program and the GP16 column; if CH2 is flat, check the R1 and C1 columns.

## Verification with LTspice

`02-analog-discovery/07-logic/sim/25-eye-rc-channel.cir`. A 0 / 3.3 V PWL with the same sequence as Fig. 3 (1 µs per bit) → R1 → C1 (+ 24 pF).
The output resistance of the GPIO is ignored (assumption).

<details><summary>Results table</summary>

| Value in the text | LTspice | Verdict |
| --- | --- | --- |
| 1 nF: X1 2.06 V, X2 1.18 V | 2.056 V, 1.183 V | agrees |
| 220 pF: X1 3.24 V, X2 0.055 V | 3.245 V, 0.055 V | agrees |

</details>

The eye heights of 3.19 V and 0.81 V are arithmetic (3.3 × (1 − 2 e<sup>−T/τ</sup>), the worst case after endless runs of 0 and 1).

## Verification with the program

The program in the text was run on a PC and the same quantities as in the tables of the text were compared (`npm run pico:test`). **Not yet tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| UART setup | UART0 at 1 Mbit/s, 8N1, TX = GP16 | C: Pico SDK mock; MicroPython: `machine` stub |
| Sequence sent | 127 bytes (1016 bits) repeat with a period of 127 bits, with 64 ones per period, and all 127 seven-bit windows differ (PRBS7) | C: Pico SDK mock; MicroPython: `machine` stub |

Not checked: the waveform on the wire (external parts).

## Sources

Original work. Instrument names and operation from Digilent's
[Using the Oscilloscope](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope).
The GPIOs usable for the TX of UART0 from the GPIO function table of the [RP2350 datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf),
the input capacitance of Scope from [Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf).
See also: [Eye pattern (Wikipedia)](https://en.wikipedia.org/wiki/Eye_pattern), [Pseudorandom binary sequence (Wikipedia)](https://en.wikipedia.org/wiki/Pseudorandom_binary_sequence)
