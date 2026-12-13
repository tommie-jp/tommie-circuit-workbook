---
book: analog-discovery
chapter: 7
id: 7-18
title: Recording a microcontroller boot log (UART) over a long time
tier: 200
source: 自作 (計器の操作は WaveForms のヘルプの Logic の Record と UART)
board: BB
ja: 68ad162464bc41e8d98b90a2016b812a0b0e7f7d
---

# 7-18 Recording a microcontroller boot log (UART) over a long time

Right after power-on or reset, a microcontroller often prints a "boot log" to the UART. You cannot tell when it comes, and it lasts for seconds,
so it does not fit into a normal Logic capture (the AD3 buffer holds 32,768 samples per line, 33 ms at 1 MS/s). Instead, Logic **Record** keeps
streaming to the PC and captures 10 s from the instant of reset (RUN). After the capture, the UART decoder is applied to read **the time from reset to the first character**
and to check that no once-a-second line is missing.

It is the Logic version of the same idea as Scope Record (2-11). According to the help, Logic Record streams the samples over USB, so the rate is limited by the PC and the connection to
**about 1 MS/s** (stretches with few changes are compressed, so short bursts can be recorded even at a fast sample rate).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/circuit/18-boot-log-record.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Watching Pico 2 TX (GP0) and RUN on AD3 DIOs
parts:
  AD:
    type: device
    at: 2,1.25
    label: AD3 Logic
    pins: [DIO0, GND]
    turn: mirror
  AD2:
    type: device
    at: 11,3.75
    label: AD3 Logic
    pins: [DIO1, GND]
  MCU: pico2 6,3.5
  SW1: button 8.5,3.75 8.5,5.25
  G1: ground 8.5,5.25
  G2: ground 4,2.5
  G3: ground 10,5.25
wires:
  - AD.DIO0 -- MCU.GP0
  - AD.GND -- 4,1.5
  - 4,1.5 -- 4,1.75
  - 4,1.75 -- MCU.GND3
  - 4,1.75 -- 4,2.5
  - MCU.RUN -- 8.5,3.75
  - 8.5,3.75 -- AD2.DIO1
  - AD2.GND -| 10,5.25
notes:
  - text 1,7 small left: "Pico 2 is powered by USB (not drawn)"
style:
  grid: on
```

</details>

- GP0 of the Pico 2 (TX of UART0) goes to DIO0, as in 7-3. It only receives
- RUN (pin 30) is also watched on DIO1. RUN is pulled up to 3.3 V by about 50 kΩ (ohm) inside the RP2350 (datasheet), and pulling it to GND with SW1 resets the chip.
  The instant of release is "the start of boot". DIO1 is an input, so it does not disturb the pull-up on RUN
- The Pico 2 is powered by USB. GND is also joined to the AD3 by a direct wire (7-3)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/breadboard/18-boot-log-record.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (Pico 2 USB left, SW1 is reset)
board: half
parts:
  MCU: pico2 @ h5
  W1:
    type: usb-cable
    from: MCU.USB
  SW1: button @ e27
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, GND]
  AD2:
    type: device
    at: top
    label: AD3 Logic
    pins: [GND, DIO1]
wires:
  - AD.DIO0 -- j5 yellow
  - AD.GND -- j7 black
  - i7 -- -b7 black
  - MCU.RUN -- a27 white
  - AD2.DIO1 -- a29 blue
  - AD2.GND -- -t25 black
  - -t30 -- -b30 black
  - j27 -- -b27 black
```

</details>

- As in 7-3, insert the Pico 2 at h5 with the USB facing left. GP0 is at h5 and GND (pin 3) at h7. The free holes j5 and j7 go to the AD3, and i7 to the lower − rail
- RUN (pin 30) is column 16 of the upper row. A white wire takes it to column 27, to the upper pin of the tactile switch SW1 inserted at e27. The lower pin of SW1 goes to the − rail
- DIO1 (blue) of the upper AD3 box goes to the column of SW1's upper pin pair (column 29). The upper and lower − rails are joined at column 30
- There is one AD3; the figure draws it as two boxes, top and bottom

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Logic | DIO0 (TX), DIO1 (RUN). **Mode = Record**, Rate 1 MHz, Samples 10 M (10 s). Trigger on the falling edge of DIO1 (reset), with 1 s before the trigger |
| Logic decoder | Add → UART. Data = DIO0, Baud 115200, 8 bits, no parity, 1 stop bit |
| Pico 2 | Write the program below beforehand. Leave the USB plugged in (power) |

All there is to see is 0 or 1, the sequence of characters and the times, so the figures are logic analyzer screens rather than an oscilloscope.

Procedure: run Logic in Record, then press SW1 for about 0.3 s and release it. After 10 s the recording stops and the characters line up in the decoder column.
At 1 MHz one bit (8.68 µs (microseconds)) gets 8.7 samples, enough for the UART decoder. If you raise the baud rate, raise the Rate too (4 samples or more per bit, rough guide).
10 s at 1 MHz is 10 million samples per line, 300 times a normal buffer. Only Record can capture it (the notice under Fig. 3).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/logic/18-boot-log-record-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 10 s Record, boot then a line per second
device: ad3
time: 1s/div
start: 0s
sample: 1MHz
signals:
  RUN: dio1 edges 0s=1 1s=0 1.3s=1
  TX:  dio0 edges 0s=1 1.302s=0 1.302521s=1 1.802s=0 1.803042s=1 2.802s=0 2.802434s=1 3.802s=0 3.802434s=1 4.802s=0 4.802434s=1 5.802s=0 5.802434s=1 6.802s=0 6.802434s=1 7.802s=0 7.802434s=1 8.802s=0 8.802434s=1 9.802s=0 9.802434s=1
cursors: [1.3s, 1.802s]
trigger: RUN falling at 1s
```

</details>

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/logic/18-boot-log-record-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 First line, b o o t CR LF in 521 µs
device: ad3
time: 100us/div
start: -50us
sample: 1MHz
signals:
  TX: dio0 pattern 111001000110101111011010111101101000101110101011000010010100001 bit 8.6806us from -26.0418us
decode:
  Log: uart TX baud 115200 8N1 ascii
cursors: [0s, 520.8us]
trigger: TX falling at 0s
```

</details>

Fig. 3 and Fig. 4 are ideal screens calculated from the program, not measurements. The time from reset to the first character is set at 2 ms (rough guide; measure it and rewrite this).
Fig. 3 covers the whole 10 s; the characters of each TX line are far too fine for one division (1 s), so they are drawn as a filled block (WaveForms looks the same when zoomed out).
X1 (1.3 s) is where SW1 is released, X2 (1.802 s) is the start of the ready line, and ΔX (Δ is delta) 502 ms = 2 ms of boot + 500 ms of the program.
Fig. 4 enlarges the first line: 6 characters back to back in 521 µs (86.8 µs per character × 6).

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| MCU | Microcontroller | Raspberry Pi Pico 2 (powered by USB) |
| SW1 | Tactile switch (reset) | 1 |
| — | Instrument | Analog Discovery 3 (Logic) |

## Pico 2 program

C/C++ (Pico SDK) comes first and MicroPython second (both do the same thing). Building and writing are the same as 7-3.

### C/C++ (Pico SDK)

`main.c` (on boot it sends `boot`, `ready` 0.5 s later, then `t=0` `t=1` … every 1 s to TX of UART0 (GP0)).

```c
#include <stdio.h>
#include "pico/stdlib.h"
#include "hardware/uart.h"

#define UART_ID uart0

int main(void) {
    uart_init(UART_ID, 115200);
    gpio_set_function(0, GPIO_FUNC_UART);   // GP0 = TX
    gpio_set_function(1, GPIO_FUNC_UART);   // GP1 = RX
    uart_set_format(UART_ID, 8, 1, UART_PARITY_NONE);  // 8N1

    uart_puts(UART_ID, "boot\r\n");          // the first line after boot
    sleep_ms(500);
    uart_puts(UART_ID, "ready\r\n");

    char line[16];
    for (int n = 0;; n++) {
        snprintf(line, sizeof line, "t=%d\r\n", n);   // a line every 1 s
        uart_puts(UART_ID, line);
        sleep_ms(1000);
    }
}
```

`CMakeLists.txt` is the same as in 7-3, with only the name changed to `boot_log`.

### MicroPython

Install MicroPython for the Pico 2 (`RPI_PICO2`) and **save the program as `main.py`** (it then runs automatically at every reset).
MicroPython itself takes time to start, so the time from reset to `boot` is longer than with C.

```python
from machine import UART, Pin
from time import sleep_ms

uart = UART(0, baudrate=115200, tx=Pin(0), rx=Pin(1))   # 8N1 is the default

uart.write(b'boot\r\n')
sleep_ms(500)
uart.write(b'ready\r\n')

n = 0
while True:
    uart.write(('t=%d\r\n' % n).encode())
    n += 1
    sleep_ms(1000)
```

**Not yet tested on hardware.**

## Values to check

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Sequence in the decoder column | `boot` `ready` `t=0` `t=1` … (CR LF after each line) | the whole boot log was captured without a miss |
| From releasing RUN to the first bit of `boot` | a few ms with C (rough guide; measure and write it), longer with MicroPython | the time boot takes (boot loader and runtime initialization) |
| From `boot` to `ready` | 500 ms | `sleep_ms(500)` in the program |
| Interval between `t=n` lines | 1000 ms (8–9 lines in 10 s if none is dropped) | one line per second. A missing line means Record dropped samples |
| Length of one line (`boot\r\n`) | 521 µs (6 characters × 86.8 µs) | no gap between characters (sent back to back from the FIFO) |
| 10 s with Rate set to 10 MHz | stops partway or has gaps | exceeds what USB can stream (about 1 MS/s) |

## Verification with LTspice (not applicable)

This exercise is about UART and program timing. It was checked by arithmetic. One bit is 1 ÷ 115200 = 8.68 µs, one character 86.8 µs, and the 6 characters of `boot\r\n` = 521 µs. 1 MHz × 10 s = 10 million samples, 305 times the 32,768-sample buffer.
ΔX of Fig. 3, 502 ms = 2 ms (assumed) + 500 ms, and the decoded `b` `o` `o` `t` 0x0D 0x0A of Fig. 4 follow one another every 86.8 µs.

## Verification with the program

The program in the text was run on a PC, and the same quantities as the tables in the text were compared (`npm run pico:test`). **Not yet tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| UART settings | UART0 at 115200 baud, 8N1. GP0 is TX, GP1 is RX | C: Pico SDK mock, MicroPython: `machine` stub |
| Lines sent and their times | `boot` at 0 s, `ready` and `t=0` at 0.5 s, `t=1` at 1.5 s, `t=2` at 2.5 s | C: Pico SDK mock, MicroPython: `machine` stub |

Not checked: the waveform on the line, and the boot time from reset to `main` (the mock starts at `main`)

## Sources

Original work. Instrument names and operation from the WaveForms help (Logic Mode Record, UART decoder) and Digilent's
[Using the Logic Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-logic-analyzer).

See also: [Raspberry Pi Pico 2 datasheet](https://datasheets.raspberrypi.com/pico/pico-2-datasheet.pdf)
