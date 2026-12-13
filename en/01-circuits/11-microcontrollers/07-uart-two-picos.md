---
book: circuits
chapter: 11
id: 11-7
title: UART — Communication Between Two Pico 2 Boards
tier: 200
source: 自作
era: 今
ja: 5904a918d21096ea1aed5802ee3a69ccbb9619af
---

# 11-7 UART — Communication Between Two Pico 2 Boards

UART is the oldest form of communication, exchanging characters over two wires: a sending line (TX) and a receiving line (RX). There is no clock line;
the sender and the receiver agree on **the same speed (baud rate)** in advance. The line is H while idle, and for each character
it sends 10 bits: a start bit (L) → 8 data bits (lowest bit first) → a stop bit (H).
Here two Pico 2 boards are placed side by side with TX and RX cross-connected, and they send numbers to each other every second. Both run the same program.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/circuit/07-uart-two-picos.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Two Pico 2 boards cross-connected on UART0
parts:
  A: pico2 3,4 mirror
  B: pico2 13,4
  R1: resistor 5.5,1.75 7,1.75 1k
  R2: resistor 10.5,1.25 9,1.25 1k
  G1: ground 8,2.75
wires:
  - A.GP0 -- 5.5,1.75
  - 7,1.75 -- 8.5,1.75 -- 8.5,2
  - B.GP1 -| 8.5,2
  - B.GP0 -| 11,1.75
  - 11,1.75 -- 11,1.25 -- 10.5,1.25
  - 9,1.25 -- 4.5,1.25 -- 4.5,2
  - A.GP1 -| 4.5,2
  - A.GND3 -| 8,2.25
  - B.GND3 -| 8,2.25
  - 8,2.25 -- 8,2.75
style:
  grid: on
```

</details>

- GP0 of A (TX of UART0) goes through R1 to GP1 of B (RX of UART0), and GP0 of B goes through R2 to GP1 of A. **Connect TX to the other board's RX**
  (connecting TX to TX makes the outputs fight each other and nothing gets through)
- Always connect GND between the two boards. A voltage is a difference from GND, so with separate GNDs neither can read the other's H and L
- **Do not connect** the power (3V3, VBUS). Each board is powered from its own USB. Connecting 3V3 to 3V3 makes the two regulators push against each other
- R1 and R2 (1 kΩ (ohms)) are protection resistors. Even if TX is mistakenly connected to TX and an H output fights an L output, the current stays at about 3 mA (close to 40 mA if connected directly; see LTspice below).
  They do not affect communication at 9600 bps
- Even if one board is powered off, the GPIOs of the Pico 2 (RP2350) pass almost no current when unpowered ("3.3 V-failsafe (unpowered)" in the datasheet).
  When connecting to another microcontroller that has protection diodes on its inputs, R1 and R2 also limit the current through those diodes

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/breadboard/07-uart-two-picos.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Two Pico 2 boards side by side (USB, 2 signals + GND)
board: full
parts:
  A: pico2 @ h5
  W2:
    type: usb-cable
    from: A.USB
  B: pico2 @ h40 r180
  W1:
    type: usb-cable
    from: B.USB
  R1: resistor j27 j31 1k
  R2: resistor f33 f29 1k
  SC:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [1+, 2+, 1-, 2-]
wires:
  - A.GND38 -- -t7 black
  - j57 -- -b57 black
  - A.GP0 -- i27 yellow
  - a58 -- i31 yellow [v-70, h-590]
  - a59 -- h33 green [v-80, h-510]
  - h29 -- A.GP1 green
  - SC.1+ -- g27 orange
  - SC.2+ -- g31 yellow
  - SC.1- -- -b36 black
  - SC.2- -- -b37 black
  - -t62 -- -b62 black
```

</details>

- Plug A (left) into h5 with the USB facing left, and B (right) into h40 turned 180 degrees (`r180`) with the USB facing right. Both USB cables leave the board outward and do not pass over the other board
- Both boards are powered from the PC over USB (the cables are at the left and right ends of the figure)
- For A, `GND` in column 7 of the upper row goes to the top − rail; for B, `GND` in column 57 of the lower row goes to the bottom − rail. The top and bottom − rails are joined by the wire at the right end, so the GNDs of the two boards are connected
- GP0 of A (lower side of column 5) is carried by a yellow wire to column 27, through R1 (columns 27 to 31, row j), and from column 31 to GP1 of B (upper side of column 58). The wire on the B side goes around over the top of the board
- GP0 of B (upper side of column 59) is carried by a green wire around over the top of the board to column 33, through R2 (columns 33 to 29, row f), and from column 29 to GP1 of A (lower side of column 6)
- The AD3 is not used as a power supply; connect only the Scope. 1+ goes to the A side of R1 (`g27` of column 27), 2+ to the B side of R1 (`g31` of column 31), and 1− and 2− to the bottom − rail.
  The bottom − rail is joined to the top − rail by the wire at the right end
- The current through the breadboard is only what the RX inputs draw, almost 0 (µA (microamperes) or less)

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| A, B | Microcontroller | Raspberry Pi Pico 2 × 2 (both powered from USB) |
| R1, R2 | Resistor (protection) | 1 kΩ |
| — | Instrument | Scope of the Analog Discovery 3 (1+ = TX of A, 2+ = RX of B, 1− and 2− = GND) |

## Instrument settings

The instrument is the AD3 oscilloscope (Scope). Fit the 10 bits of one character "3" (0x33) sent by A on one screen. One bit at 9600 bps is 1/9600 s = 104.2 µs (microseconds).
A logic analyzer could also show it, but the Scope is used because we want to see that the voltage shape is the same on both sides of R1.

| Item | Value |
| --- | --- |
| Power | USB for both boards (Supplies on the AD3 is not used) |
| CH1 (1+) | TX of A (the A side of R1). 1 V/div, 0 V half a division above the center |
| CH2 (2+) | RX of B (the B side of R1). 1 V/div, 0 V half a division up from the bottom |
| Time range | 100 µs/div (1 ms per screen) |
| Trigger | Falling edge of CH1, 1.65 V, Normal. Place the trigger point half a division from the left (the start of the start bit) |
| Cursors | X1 at 156 µs (the middle of the 1st data bit) and X2 at 365 µs (the middle of the 3rd bit) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/scope/07-uart-two-picos.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Character "3" (0x33), TX of A and RX of B
time: 100us/div
trigger: ch1 falling 1.65V at -4.5div
ch1: {wave: = 3.3V - 3.3V * step(t) + 3.3V * (step(t - 104.17us) - step(t - 312.5us) + step(t - 520.83us) - step(t - 729.17us) + step(t - 937.5us)), range: 1V/div, position: 0.5div}
ch2: {wave: ch1 | delay 50ns, range: 1V/div, position: -3.5div}
cursors: [156us, 365us]
measure: [vmax, vmin]
```

</details>

- Idle is H (3.3 V). The drop to L at t = 0 is the start bit. After that, one bit every 104.2 µs, **lowest bit first**: 1, 1, 0, 0, 1, 1, 0, 0.
  Read in reverse it is 0011 0011 = 0x33 (the character "3"). From 937.5 µs is the stop bit (H), followed by a newline (0x0A)
- X1 (156 µs) is 3.3 V (1st bit = 1) and X2 (365 µs) is 0 V (3rd bit = 0). The receiver also reads the value near the middle of each bit
- On CH2 the edges are rounded by R1 (1 kΩ) and the input capacitance of RX (assumed 20 pF), but the rounding is only about 50 ns, 0.05 % of a 104 µs bit. In the figure CH1 is drawn delayed by 50 ns, and CH2 looks the same as CH1

## Program

Write the same program into both boards. Every second it sends a digit from 0 to 9 and a newline to UART0, and copies the characters it receives straight to the USB serial port (the PC screen).

### C/C++ (Pico SDK)

```c
#include <stdio.h>
#include "pico/stdlib.h"
#include "hardware/uart.h"

#define UART_ID uart0
#define BAUD    9600
#define PIN_TX  0
#define PIN_RX  1

int main(void) {
    stdio_init_all();                                  // printf goes to the USB serial port
    uart_init(UART_ID, BAUD);
    uart_set_format(UART_ID, 8, 1, UART_PARITY_NONE);  // 8 bits, 1 stop bit, no parity
    gpio_set_function(PIN_TX, GPIO_FUNC_UART);
    gpio_set_function(PIN_RX, GPIO_FUNC_UART);

    uint64_t next = time_us_64();
    unsigned n = 0;
    while (true) {
        if (time_us_64() >= next) {                    // send one line every second
            char line[8];
            snprintf(line, sizeof line, "%u\n", n % 10);
            uart_puts(UART_ID, line);
            n++;
            next += 1000000;
        }
        while (uart_is_readable(UART_ID)) {            // copy received characters to the USB serial port
            printf("%c", uart_getc(UART_ID));
        }
        tight_loop_contents();
    }
}
```

- Sending does not wait with `sleep_ms(1000)` so that the other board's characters can be received during the wait. When the time `next` has passed it sends; otherwise it looks at received characters
- `CMakeLists.txt` has the same form as in 11-2, with the name changed to `uart2` and `target_link_libraries` set to `pico_stdlib hardware_uart`.
  **Always write `pico_enable_stdio_uart(uart2 0)`**. Left at 1, the printf output also goes out on UART0 at GP0 and reaches the other board

### MicroPython

```python
from machine import UART, Pin
import time

uart = UART(0, baudrate=9600, bits=8, parity=None, stop=1, tx=Pin(0), rx=Pin(1))
n = 0
next_ms = time.ticks_ms()
while True:
    if time.ticks_diff(time.ticks_ms(), next_ms) >= 0:   # send one line every second
        uart.write(str(n % 10).encode() + b"\n")
        n += 1
        next_ms = time.ticks_add(next_ms, 1000)
    if uart.any():                                       # received characters go to the Thonny window
        print(uart.read(uart.any()).decode(), end="")
    time.sleep_ms(1)
```

## Values to check

| Measure | Expected value |
| --- | --- |
| Screen of A's PC | 0, 1, 2, … sent by B appear one line per second (and the same the other way) |
| Width of one bit | 104.2 µs (1/9600 s) |
| Length of one character | 1.04 ms (10 bits) |
| Current when TX is mistakenly connected to TX | about 3 mA (voltage across R1 ÷ 1 kΩ, calculated) |

If the characters are garbled, the two baud rates differ or GND is not connected. If nothing appears, suspect TX and RX swapped (TX to TX).

## Verification with LTspice

`sim/07-uart-two-picos.cir` solves TX of A → R1 → RX of B. The GPIO is a 3.3 V source with a 40 Ω internal resistance (assumption), the RX input is 20 pF (assumption),
and for TX fighting TX, both the side outputting H and the side outputting L are given a 40 Ω internal resistance. Not measured.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Rise of RX (10 %→90 %) | about 50 ns | 46 ns | Agrees |
| Current when TX fights TX (with R1) | about 3 mA | 3.06 mA | Agrees |
| Same (direct connection) | close to 40 mA | 41.2 mA | Agrees (far above the GPIO output setting of 4 mA. The reason for inserting R1) |

</details>

The width of one bit and the length of one character were checked by arithmetic (1/9600 = 104.17 µs, 1.042 ms for 10 bits). "3" = 0x33 = 0011 0011 arranged lowest bit first is 1100 1100, the same as Fig. 3.

## Verification with the program

The program from the text was run on a PC, and the same quantities as in the text's table were compared (`npm run pico:test`). **It has not yet been tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| UART setting | UART0 at 9600 bps, 8N1. GP0 = TX, GP1 = RX | C: mock of the Pico SDK; MicroPython: stub of `machine` |
| Characters sent | "0", newline, "1", newline, … every 1 s | C: mock of the Pico SDK; MicroPython: stub of `machine` |
| Characters received | Copies the other board's "7" and newline straight to the USB serial port | C: mock of the Pico SDK; MicroPython: stub of `machine` |

Not checked: the actual waveform between the two boards; baud rate error; current in protection diodes

## Sources

Original work.

See also: [Pico SDK (hardware_uart)](https://github.com/raspberrypi/pico-sdk), [UART (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/UART), [RP2350 datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf)
