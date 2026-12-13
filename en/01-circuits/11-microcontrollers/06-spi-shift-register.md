---
book: circuits
chapter: 11
id: 11-6
title: SPI (Shift Register and Display)
tier: 200
source: 自作
era: 今
ja: c70e7608e62a88be2f2d20943fc0cedcfee1a782
---

# 11-6 SPI (Shift Register and Display)

Lighting a 7-segment LED (7-seg) needs outputs for the 7 segments. Instead of using 7 microcontroller pins,
the bits are sent one at a time into a 74HC595 shift register, which turns them into 8 parallel outputs. The rules for the lines that send one bit at a time are SPI:
at each rising edge of the clock (SCK), one bit, the 0/1 on the data line (MOSI), is read. The Pico 2 has an SPI circuit, and
when a byte is written it produces the 8 clocks and the data by itself. Here SPI0 sends one byte, the latch line is raised once, and
the display counts 0 to 9 every 0.5 s.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/circuit/06-spi-shift-register.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 One byte over SPI0 to the 74HC595 lights the 7-seg
parts:
  U1: pico2 3,5 mirror
  P3V3: vcc 1.5,2.5 3.3V
  G4: ground 4.5,7.5
  U2: ic 9,5 74HC595
  P3V3: vcc 9,1 3.3V
  C1: capacitor 7.5,1.5 7.5,2.5 100n
  G0: ground 7.5,2.5
  G1: ground 9,7.75
  G2: ground 9.5,7.75
  Ra: resistor 11,3 12.5,3 l=$R_a$
  Rb: resistor 11,3.5 12.5,3.5 l=$R_b$
  Rc: resistor 11,4 12.5,4 l=$R_c$
  Rd: resistor 11,4.5 12.5,4.5 l=$R_d$
  Re: resistor 11,5 12.5,5 l=$R_e$
  Rf: resistor 11,5.5 12.5,5.5 l=$R_f$
  Rg: resistor 11,6 12.5,6 l=$R_g$
  DS1:
    type: device
    at: 17,5
    label: 5161AS
    pins: [e, g, f, a, b, c, d, COM]
  G3: ground 15.5,7
wires:
  - U1.3V3 -| 1.5,2.5
  - U1.GND18 -| 4.5,7.5
  - U2.QA -| 11,3
  - U2.QB -| 11,3.5
  - U2.QC -| 11,4
  - U2.QD -| 11,4.5
  - U2.QE -| 11,5
  - U2.QF -| 11,5.5
  - U2.QG -| 11,6
  - 12.5,3 -- 15.25,3 -- 15.25,4.25 -- DS1.e
  - 12.5,3.5 -- 15,3.5 -- 15,4.5 -- DS1.g
  - 12.5,4 -- 14.75,4 -- 14.75,4.75 -- DS1.f
  - 12.5,4.5 -- 14.5,4.5 -- 14.5,5 -- DS1.a
  - 12.5,5 -- 14.25,5 -- 14.25,5.25 -- DS1.b
  - 12.5,5.5 -- DS1.c
  - 12.5,6 -- 14.25,6 -- 14.25,5.75 -- DS1.d
  - DS1.COM -| 15.5,7
  - U2.VCC |- 9,1.5
  - 9,1.5 -- 9,1
  - 7.5,1.5 -- 9,1.5
  - U2.SRCLR |- 9.5,1.5
  - 9,1.5 -- 9.5,1.5
  - U2.GND |- 9,7.75
  - U2.OE |- 9.5,7.75
  - U1.GP3 -- 7,3.75 -- 7,4.5
  - U2.SER -| 7,4.5
  - U1.GP6 -- 6.5,4.75 -- 6.5,5
  - U2.SRCLK -| 6.5,5
  - U1.GP7 -- 6,5 -- 6,5.5
  - U2.RCLK -| 6,5.5
notes:
  - text 11.75,6.6: Ra-Rg are all 470Ω
style:
  grid: on
```

</details>

- Connect GP3 of the Pico 2 (TX of SPI0 = MOSI) to SER (PIN 14) of the 74HC595, and GP6 (SCK of SPI0) to SRCLK (PIN 11). At the rising edge of SRCLK,
  the value of SER enters the first stage, and the previous contents shift one stage further in. After 8 times one byte lines up on QA to QH
- GP7 is an ordinary GPIO, connected to RCLK (PIN 12). At the rising edge of RCLK the 8 bits that have been shifted in are copied to the outputs QA to QH (latch).
  Values in the middle of shifting do not appear at the outputs, so the display does not flicker
- The 74HC595 runs from the 3V3 (3.3 V) of the Pico 2. At 5 V the lower limit of input H becomes 0.7 × 5 V = 3.5 V, and the 3.3 V output of the Pico 2
  is not reliably read as H (the CMOS input voltages of 10-1). At 3.3 V the lower limit is 2.31 V, which is enough
- OE (PIN 13, outputs enabled when L) is tied to GND and SRCLR (PIN 10, clears the contents when L) to 3.3 V. C1 (0.1 µF (microfarads)) is the decoupling between VCC and GND (11-12)
- The 7-seg is a common-cathode (COM to GND) 5161AS. One 470 Ω (ohm) resistor goes from each output to a segment. **Which output goes to which segment
  was chosen in the order that keeps the wiring of Fig. 2 short** (QA = e, QB = g, QC = f, QD = a, QE = b, QF = c, QG = d). The table in the program takes care of which bit is which segment.
  QH and the decimal point (dp) are not used

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/breadboard/06-spi-shift-register.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (74HC595 reversed, AD3 Scope only)
board: full
parts:
  MCU: pico2 @ h5
  W1:
    type: usb-cable
    from: MCU.USB
  U1: dip16 @ e30 r180 74HC595
  C1: capacitor i34 i37 100n
  DS1: seg7 @ e44
  Re: resistor a34 a48 470 cap=above
  Rd: resistor b35 b47 470 cap=left
  Rc: resistor c36 c45 470 cap=left
  Rb: resistor d37 d44 470 cap=left
  Ra: resistor j36 j44 470
  Rg: resistor e51 f51 470
  Rf: resistor e52 f52 470
  SC:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [2+, 1+, 1-, 2-]
wires:
  - MCU.3V3 -- +t9 red
  - MCU.GND38 -- -t7 black
  - -t62 -- -b62 black
  - +t63 -- +b63 red
  - a30 -- -t30 black
  - j37 -- +b37 red
  - j31 -- +b31 red
  - j34 -- -b34 black
  - MCU.GP3 -- h35 yellow
  - MCU.GP6 -- g32 green
  - MCU.GP7 -- h33 blue
  - a32 -- a51 white
  - a33 -- a52 orange
  - j51 -- j45 white
  - j52 -- j47 orange
  - j46 -- -b46 black
  - SC.1+ -- j13 green
  - SC.2+ -- j9 yellow
  - SC.1- -- -b17 black
```

</details>

- Connect `3V3` of the Pico 2 (upper side of column 9) to the top + rail and `GND` (upper side of column 7) to the top − rail. The top and bottom rails are joined at the right end (columns 62 and 63)
- Plug the 74HC595 (U1) into e30 **with the notch to the right** (`r180`). The upper row is, from the left, PIN 8 (GND), QH, QG, QF, QE, QD, QC, QB,
  and the lower row is, from the left, PIN 9 (QH'), SRCLR, SRCLK, RCLK, OE, SER, QA, PIN 16 (VCC). This way 6 of the 7 outputs line up in the upper block.
  GND (column 30) goes to the − rail, VCC (column 37) and SRCLR (column 31) to the bottom + rail, and OE (column 34) to the bottom − rail. C1 is between column 37 of VCC and column 34 of OE (= GND)
- For the 4 outputs in the upper block, a 470 Ω resistor runs directly from the output column to the column of an upper pin of the 7-seg (one on each of rows a to d). Re (row a) is QE → b, Rd (row b) is QD → a,
  Rc (row c) is QC → f, and Rb (row d) is QB → g. QA (lower side of column 36) goes through Ra on row j to e of the 7-seg (lower side of column 44)
- QG (column 32) and QF (column 33) are carried by white and orange wires to columns 51 and 52, and return from the lower block through Rg and Rf, which are plugged across the gap, to d (column 45) and c (column 47) of the 7-seg
- Plug the 7-seg (DS1) into e44. The upper pins are, from the left, g, f, COM, a, b, and the lower pins, from the left, e, d, COM, c, dp. The lower COM (column 46) goes to the − rail
- The 3 SPI wires come from the lower row of the Pico 2: GP3 (column 9) to SER (column 35), GP6 (column 13) to SRCLK (column 32), and GP7 (column 14) to RCLK (column 33)
- The AD3 is not used as a power supply; connect only the Scope. 1+ goes to SCK (`j13` of column 13), 2+ to MOSI (`j9` of column 9), and 1− and 2− to the bottom − rail
- The current through the breadboard is about 7 × 2.5 mA ≈ 17 mA with all 7 segments lit (the digit 8) (see LTspice below). It is within the breadboard limits, and there is also a margin on the 3V3 output of the Pico 2 (up to 300 mA)

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Microcontroller | Raspberry Pi Pico 2 (powered from USB) |
| U2 (U1 in Fig. 2) | Shift register | 74HC595 (used at 3.3 V) |
| DS1 | 7-segment LED | 5161AS (red, common cathode) |
| Ra to Rg | Resistors | 470 Ω × 7 |
| C1 | Ceramic capacitor | 0.1 µF (104) |
| — | Instrument | Scope of the Analog Discovery 3 (1+ = SCK, 2+ = MOSI, 1− and 2− = GND) |

## Instrument settings

The instrument is the AD3 oscilloscope (Scope). Fit one byte of 1 MHz SPI (8 µs (microseconds)) on the screen and watch **MOSI being read at the rising edges of SCK**.
What is shown is the sending of the digit 3 (0x7A = 0111 1010).

| Item | Value |
| --- | --- |
| Power | USB of the Pico 2 (Supplies on the AD3 is not used) |
| CH1 (1+) | SCK (GP6). 1 V/div, 0 V half a division above the center (upper half of the screen) |
| CH2 (2+) | MOSI (GP3). 1 V/div, 0 V half a division up from the bottom (lower half of the screen) |
| Time range | 1 µs/div |
| Trigger | Rising edge of CH1, 1.65 V, Single. Place the trigger point one division from the left |
| Cursors | X1 at 1.25 µs and X2 at 5.25 µs (while SCK is H for the 2nd and 6th bits) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/scope/06-spi-shift-register.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Byte for digit 3 (0x7A), SCK (CH1) and MOSI (CH2)
time: 1us/div
trigger: ch1 rising 1.65V at -4div
ch1: {wave: = 3.3V * step(sin(2 * pi * 1MHz * t)) * step(t) * step(7.75us - t), range: 1V/div, position: 0.5div}
ch2: {wave: = 3.3V * (step(t - 0.5us) - step(t - 4.5us) + step(t - 5.5us) - step(t - 6.5us)), range: 1V/div, position: -3.5div}
cursors: [1.25us, 5.25us]
measure: [vmax, vmin]
```

</details>

- SCK rises 8 times, at 0 µs, 1 µs, …, 7 µs (1 MHz). MOSI changes to the next bit at the falling edge of SCK and has settled by the time of the rising edge (SPI mode 0)
- The values read at the rising edges are, from the top bit, 0, 1, 1, 1, 1, 0, 1, 0. The first bit is shifted 8 times into QH, and the last bit goes into QA
- At X1 (1.25 µs) MOSI is 3.3 V (2nd bit = 1), and at X2 (5.25 µs) it is 0 V (6th bit = 0). The figure shows an ideal shape; real edges are rounded by tens of ns by the breadboard capacitance (a rough guide)

## Program

### C/C++ (Pico SDK)

`main.c` (displays 0 to 9 every 0.5 s).

```c
#include "pico/stdlib.h"
#include "hardware/spi.h"

#define PIN_MOSI  3   // SPI0 TX → SER of the 74HC595
#define PIN_SCK   6   // SPI0 SCK → SRCLK
#define PIN_LATCH 7   // GPIO → RCLK

// bit0 = QA = e, bit1 = QB = g, bit2 = QC = f, bit3 = QD = a,
// bit4 = QE = b, bit5 = QF = c, bit6 = QG = d (order of the wiring in Fig. 2)
static const uint8_t DIGITS[10] = {
    0x7D, 0x30, 0x5B, 0x7A, 0x36, 0x6E, 0x6F, 0x38, 0x7F, 0x7E};

static void show(uint8_t pattern) {
    spi_write_blocking(spi0, &pattern, 1);   // shift in one byte with 8 clocks
    gpio_put(PIN_LATCH, 1);                  // copy to the outputs at the rising edge of RCLK
    sleep_us(1);
    gpio_put(PIN_LATCH, 0);
}

int main(void) {
    spi_init(spi0, 1000 * 1000);             // 1 MHz
    spi_set_format(spi0, 8, SPI_CPOL_0, SPI_CPHA_0, SPI_MSB_FIRST);
    gpio_set_function(PIN_MOSI, GPIO_FUNC_SPI);
    gpio_set_function(PIN_SCK, GPIO_FUNC_SPI);
    gpio_init(PIN_LATCH);
    gpio_set_dir(PIN_LATCH, GPIO_OUT);
    gpio_put(PIN_LATCH, 0);

    for (int n = 0;; n = (n + 1) % 10) {
        show(DIGITS[n]);
        sleep_ms(500);
    }
}
```

- `spi_set_format(spi0, 8, SPI_CPOL_0, SPI_CPHA_0, SPI_MSB_FIRST)` sets the rules: 8 bits, SCK idles at L, read at the rising edge, top bit first (mode 0). The 74HC595 reads in this form
- The table `DIGITS` holds values with "1 in the bits of the segments to light". For example 3 is a, b, c, d, g, so bits 3, 4, 5, 6 and 1 are 1: 0x7A
- `CMakeLists.txt` has the same form as in 11-2, with the name changed to `spi7seg` and `target_link_libraries` set to `pico_stdlib hardware_spi`

### MicroPython

```python
from machine import Pin, SPI
import time

spi = SPI(0, baudrate=1_000_000, polarity=0, phase=0, bits=8, firstbit=SPI.MSB,
          sck=Pin(6), mosi=Pin(3), miso=Pin(4))
latch = Pin(7, Pin.OUT, value=0)
DIGITS = bytes([0x7D, 0x30, 0x5B, 0x7A, 0x36, 0x6E, 0x6F, 0x38, 0x7F, 0x7E])

def show(pattern):
    spi.write(bytes([pattern]))
    latch.value(1)    # copy to the outputs at the rising edge of RCLK
    latch.value(0)

n = 0
while True:
    show(DIGITS[n])
    n = (n + 1) % 10
    time.sleep(0.5)
```

`miso=Pin(4)` is not used, but without it the default pin (GP16) is taken by the SPI, so the free GP4 is written in.

## Values to check

| Measure | Expected value |
| --- | --- |
| Display | changes 0 → 1 → … → 9 → 0 every 0.5 s |
| SCK frequency | 1 MHz (8 clocks per byte, 8 µs) |
| Current of one segment | about 2.6 mA (voltage across Ra ÷ 470 Ω, calculated) |
| Current into VCC of the 74HC595 (digit 8) | about 17 mA (7 segments, calculated) |

If the display is garbled, the mapping of QA to QG to the segments (Fig. 2) and the table `DIGITS` disagree. If everything stays off, check that OE is at GND and SRCLR at 3.3 V.

## Verification with LTspice

`sim/06-spi-shift-register.cir` solves one output → 470 Ω → one segment. The output of the 74HC595 is a 3.3 V source with a 50 Ω internal resistance (assumption),
and the LED uses the same assumed model as 1-1. With 7 segments lit, 5 Ω (assumption) is inserted in the supply line. Not measured.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Current of one segment | about 2.6 mA | 2.62 mA (Vf 1.94 V) | Agrees |
| Current of one segment with 7 lit | about 2.5 mA | 2.46 mA | Agrees |
| Total of 7 | about 17 mA | 17.3 mA | Agrees |

</details>

The SPI order was checked by arithmetic. Sending 0x7A = 0111 1010 top bit first gives, after 8 shifts, QA = 0 (e), QB = 1 (g), QC = 0 (f), QD = 1 (a), QE = 1 (b), QF = 1 (c), QG = 1 (d),
so a, b, c, d and g light (the digit 3). All 10 entries of the table were calculated from this mapping.

## Verification with the program

The program from the text was run on a PC, and the same quantities as in the text's table were compared (`npm run pico:test`). **It has not yet been tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| SPI setting | SPI0 at 1 MHz, 8 bits, mode 0, top bit first. GP3 and GP6 set to SPI | C: mock of the Pico SDK; MicroPython: stub of `machine` |
| Sequence sent | 0x7D, 0x30, 0x5B, 0x7A, … (0 to 9) one byte at a time in order | C: mock of the Pico SDK; MicroPython: stub of `machine` |
| Latch | GP7 rises once per byte. Interval 0.5 s | C: mock of the Pico SDK; MicroPython: stub of `machine` |

Not checked: the actual waveforms of SCK and MOSI; the operation of the 74HC595; the LED brightness

## Sources

Original work.

See also: [TI SN74HC595 datasheet](https://www.ti.com/lit/ds/symlink/sn74hc595.pdf), [Pico SDK (hardware_spi)](https://github.com/raspberrypi/pico-sdk), [シリアル・ペリフェラル・インタフェース (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/シリアル・ペリフェラル・インタフェース)
