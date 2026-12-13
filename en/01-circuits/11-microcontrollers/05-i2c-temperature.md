---
book: circuits
chapter: 11
id: 11-5
title: I2C Sensor (Temperature)
tier: 100
board: BB
source: 自作
era: 今
ja: d46599c7193c075c445da48a4adb9dc85b2afbc4
---

# 11-5 I2C Sensor (Temperature)

The LM35/TMP36 of 8-10 returns temperature as an analog voltage. A temperature sensor connected by I2C
(here the MCP9808) returns the temperature number directly by digital communication. I2C is a
standard in which a microcontroller and parts exchange numbers over two wires, the data line SDA and the clock line SCL.
Each part has an address (a number), and the microcontroller talks to it by naming that number, so
several sensors can hang on the same two wires. The Pico 2 reads the temperature of the MCP9808 every second and displays it.

The MCP9808 chip alone comes only as a surface-mount part (SMD) in MSOP-8 / DFN-8 and
cannot be plugged into a breadboard. So a breakout module is used: the chip is mounted on a small board that
brings SDA, SCL, VDD and GND out to a pin header.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/circuit/05-i2c-temperature.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Reading the MCP9808 on I2C0 (GP0/GP1)
parts:
  U1: pico2 5,11 mirror
  P3V3: vcc 2,8 3.3V
  G1: ground 7.5,9
  U2:
    type: device
    model: ADAFRUIT-1782
    at: 14,7.4
    label: MCP9808
    pins: [VDD, SDA, SCL, GND]
  P3V3: vcc 7,5 3.3V
  P3V3: vcc 9,5 3.3V
  Rsda: resistor 7,5 7,6 4.7k l=$R_\mathrm{SDA}$
  Rscl: resistor 9,5 9,6 4.7k l=$R_\mathrm{SCL}$
  P3V3: vcc 12,5 3.3V
  G2: ground 12,9
wires:
  - U1.3V3 -| 2,8
  - U1.GND3 -| 7.5,9
  - U1.GP0 -| 7,7.2
  - U2.SDA -| 7,7.2
  - 7,6 -- 7,7.2
  - U1.GP1 -| 9,7.6
  - U2.SCL -| 9,7.6
  - 9,6 -- 9,7.6
  - U2.VDD -| 12,5
  - U2.GND -| 12,9
style:
  grid: on
  pitch: 1.2
```

</details>

- SDA (GP0, pin 1) and SCL (GP1, pin 2) are I2C0 of the Pico 2. Both are pulled up to 3.3 V by pull-up resistors
  (Rsda and Rscl, 4.7 kΩ (kilohms)). I2C is an open-drain standard:
  the connected devices can only pull the line down to L. The resistor makes H (covered in detail in 10-18)
- Commercial MCP9808 modules often have pull-ups on the board. Connecting several boards puts the pull-ups in parallel and the resistance becomes too small
  (the current on the side pulling to L increases. With a few boards the actual harm is small). With only one board, it may work without the external
  4.7 kΩ (the Adafruit 1782 has 10 kΩ on the board)
- The I2C address of the MCP9808 is 0x18 (24 in decimal. The default, when the address pins A0 to A2 are L).
  Resolution 0.0625 °C; accuracy as a rough guide ±0.25 °C (typ), ±0.5 °C (max, −20 to +100 °C)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/breadboard/05-i2c-temperature.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 MCP9808 module on I2C0 (GP0/GP1), AD3 Scope only
board: full
parts:
  MCU: pico2 @ h5
  W1:
    type: usb-cable
    from: MCU.USB
  M1: sip8 @ b34 ADAFRUIT-1782
  Rsda: resistor d37 d44 4.7k
  Rscl: resistor d36 d31 4.7k
  SC:
    type: device
    at: top
    label: AD3 Scope
    pins: [1+, 2+, 1-, 2-]
wires:
  - MCU.3V3 -- +t9 red
  - MCU.GND38 -- -t7 black
  - a34 -- +t34 red
  - a35 -- -t35 black
  - a31 -- +t31 red
  - a44 -- +t44 red
  - MCU.GP0 -- e37 yellow [v10, h650]
  - MCU.GP1 -- e36 green
  - SC.1+ -- a36 green
  - SC.2+ -- a37 yellow
  - SC.1- -- -t43 black
  - SC.2- -- -t45 black
```

</details>

- Power comes from the USB of the Pico 2. Connect `3V3` (pin 36, upper side of column 9) to the top + rail and `GND` (pin 38, upper side of column 7) to the top − rail (the same as 11-2)
- The module (M1) is the Adafruit 1782 (an 8-pin header), plugged into row b of columns 34 to 41. From the left the order is `VDD` `GND` `SCL` `SDA` `ALERT` `A0` `A1` `A2`
  (the order in Adafruit's board data). **Other products have a different order**, so wire it by the printing on the board you have. VDD (column 34) goes from `a34` to the + rail and GND (column 35) from `a35` to the − rail.
  Nothing is connected to `ALERT` and `A0` to `A2` (columns 38 to 41) (A0 to A2 are pulled to L on the board, and the address is 0x18)
- SDA (column 37) goes to GP0 (pin 1) by a yellow wire (`e37`), and SCL (column 36) to GP1 (pin 2) by a green wire (`e36`). The pull-ups Rsda (columns 37 to 44, row d) and Rscl (columns 31 to 36, row d)
  take their other ends (columns 44 and 31) up to the + rail. If the end of Rsda is placed in a column of A0 to A2, that address pin becomes H and the module no longer answers at 0x18
- The AD3 is not used as a power supply; connect **only the oscilloscope (Scope)**. Plug 1+ (green) into column 36 of SCL (`a36`) and 2+ (yellow) into column 37 of SDA (`a37`),
  and 1− and 2− (black) into the − rail
- The current that flows is only the module (a few hundred µA (microamperes) in operation, a rough guide) and, when SDA and SCL are pulled to L, 3.3 V ÷ 4.7 kΩ ≈ 0.7 mA in each of the two pull-ups,
  within the breadboard limits

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Microcontroller | Raspberry Pi Pico 2 (powered from USB) |
| M1 | Temperature sensor module | MCP9808 breakout (Adafruit 1782. I2C address 0x18) |
| Rsda, Rscl | Pull-up resistors | 4.7 kΩ |
| — | Instrument | Scope of the Analog Discovery 3 (1+ = SCL, 2+ = SDA, 1− and 2− = GND) |

## Instrument settings

The instrument is the AD3 oscilloscope (Scope). The I2C clock is 100 kHz, so one bit is 10 µs. Overlay the two lines' voltages and
watch that **the data (SDA) does not change while the clock (SCL) is H**. Logic could also show it, but it has no I2C decoding, so the Scope is used.
What you look at is the first byte the Pico 2 sends, "write to address 0x18" (0x30 = 0011 0000, explained below), and the sensor's response (ACK).

| Item | Value |
| --- | --- |
| Power | USB of the Pico 2 (Supplies on the AD3 is not used) |
| CH1 (1+) | SCL (GP1). 1 V/div, 0 V three divisions up from the bottom |
| CH2 (2+) | SDA (GP0). The same 1 V/div |
| 1− and 2− | GND |
| Time range | 10 µs/div (100 µs per screen. Fits the 9 clocks of one byte and the ACK) |
| Trigger | Falling edge of CH2 (SDA), 1.65 V. Catches START (SDA falls from H to L while SCL stays H). Place the trigger point at the left edge |
| Cursors | Place X1 at 30 µs (the 3rd bit) and X2 at 80 µs (the 8th bit). Both while the clock is H |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/scope/05-i2c-temperature.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Byte 0x30 (write to 0x18) and ACK, SCL and SDA
time: 10us/div
trigger: ch2 falling 1.65V at -5div
ch1: {wave: square 100kHz 1.65V offset 1.65V phase 90deg, range: 1V/div, position: -3div}
ch2: {wave: = 3.3V - 3.3V * step(t) + 3.3V * (step(t - 25us) - step(t - 45us)), range: 1V/div, position: -3div}
cursors: [30us, 80us]
measure: [vmax, vmin]
```

</details>

- At the left edge of Fig. 3 (0 µs) SDA falls from H to L (START). After that, each time SCL rises at 7.5 µs, 17.5 µs, …, one bit of SDA is read.
  The values read are, from the top bit, 0, 0, 1, 1, 0, 0, 0, 0: the 7-bit address 0x18 (001 1000) followed by a 0 meaning write, 8 bits in all, 0x30 in hexadecimal
- At the 9th clock (87.5 µs) the sensor pulls SDA to L (ACK, the sign that it received the byte). If it is L here, the wiring and the address are right.
  If it stays H there is no response, and the program gives `read failed` or `OSError`
- At X1 (30 µs, SCL is H) SDA is 3.3 V (3rd bit = 1), and at X2 (80 µs) SDA is 0 V (8th bit = 0)
- The figure shows an ideal shape. On real hardware the rising edges of SDA and SCL are rounded by the 4.7 kΩ pull-up and the wiring capacitance, by a few hundred ns to 1 µs (a rough guide)

## Program

As in 11-1, C/C++ is listed first and MicroPython second. The MCP9808 keeps the temperature in two bytes in
register 0x05 (a numbered storage location inside the sensor).
The program writes one byte saying "I want to read 0x05", then reads two bytes and converts them to a temperature.

### C/C++ (Pico SDK)

`main.c` (reads register 0x05 every second).

```c
#include <stdio.h>
#include "pico/stdlib.h"
#include "hardware/i2c.h"

#define I2C_PORT i2c0
#define SDA_PIN 0
#define SCL_PIN 1
#define MCP9808_ADDR 0x18
#define REG_AMBIENT_TEMP 0x05

static bool read_temperature(float *celsius) {
    uint8_t reg = REG_AMBIENT_TEMP;
    uint8_t data[2];
    if (i2c_write_blocking(I2C_PORT, MCP9808_ADDR, &reg, 1, true) != 1) return false;
    if (i2c_read_blocking(I2C_PORT, MCP9808_ADDR, data, 2, false) != 2) return false;

    uint8_t upper = data[0] & 0x1F;       // remove the flags from the upper byte
    uint8_t lower = data[1];
    if (upper & 0x10) {                   // sign bit (negative)
        upper &= 0x0F;
        *celsius = (upper * 16 + lower / 16.0f) - 256;
    } else {
        *celsius = upper * 16 + lower / 16.0f;
    }
    return true;
}

int main(void) {
    stdio_init_all();
    i2c_init(I2C_PORT, 100 * 1000);
    gpio_set_function(SDA_PIN, GPIO_FUNC_I2C);
    gpio_set_function(SCL_PIN, GPIO_FUNC_I2C);
    // the external 4.7kΩ (Fig. 1) does the pull-up, so the built-in one is not used

    while (true) {
        float temp;
        if (read_temperature(&temp)) printf("%.4f C\n", temp);
        else printf("read failed\n");
        sleep_ms(1000);
    }
}
```

- `i2c_init(i2c0, 100 * 1000)` runs I2C0 at 100 kHz, and `gpio_set_function(..., GPIO_FUNC_I2C)`
  switches GP0 and GP1 to I2C
- `i2c_write_blocking()` sends the register number 0x05, and `i2c_read_blocking()` reads two bytes.
  If the return value is not the number of bytes sent or read, it is a failure and the function returns `false`
- The two bytes are a 13-bit two's complement (a binary form that can also represent negative numbers), and 1 is 0.0625 °C.
  The top 3 bits of the upper byte `data[0]` are temperature comparison marks (flags), so `& 0x1F` clears them,
  and upper byte × 16 + lower byte ÷ 16 gives °C. If the sign bit (0x10) is 1 the value is negative, so 256 is subtracted

`CMakeLists.txt` has the same form as in 11-2, with the name changed to `i2ctemp` and `target_link_libraries` set to
`pico_stdlib hardware_i2c`. The build and the write are the same as in 11-1.
View the `printf` output in a USB serial terminal.

### MicroPython

`I2C(0, scl=Pin(1), sda=Pin(0), freq=100000)` prepares I2C0. `i2c.scan()` returns the list of addresses that
responded, so print it first to check the wiring. `readfrom_mem(ADDR, 0x05, 2)` reads two bytes from
register 0x05. The conversion to temperature is the same as in C/C++.

```python
from machine import I2C, Pin
import time

i2c = I2C(0, scl=Pin(1), sda=Pin(0), freq=100000)
ADDR = 0x18
print(i2c.scan())   # if it prints [24] (0x18), the MCP9808 is visible

while True:
    data = i2c.readfrom_mem(ADDR, 0x05, 2)   # Ambient Temperature register
    upper = data[0] & 0x1F                    # remove the flags from the upper byte
    lower = data[1]
    if upper & 0x10:                          # sign bit (negative)
        upper &= 0x0F
        temp = (upper * 16 + lower / 16) - 256
    else:
        temp = upper * 16 + lower / 16
    print(temp, "C")
    time.sleep(1)
```

Examples of register values and temperatures (0x90 = 144, 0x60 = 96):

| Temperature (example) | Upper byte `data[0]` | Lower byte `data[1]` | Calculated temperature |
| --- | --- | --- | --- |
| 25.0 °C | 0x01 | 0x90 | 1×16 + 144/16 = 25.0 °C |
| −10.0 °C (negative example) | 0x1F | 0x60 | sign bit is 1: (15×16 + 96/16) − 256 = −10.0 °C |

The C/C++ program was confirmed to build as far as the `.uf2` with `PICO_BOARD=pico2`.
It has not yet been tested on hardware. The MicroPython program has not been run (not verified).

## Values to check

| Measure | Expected value |
| --- | --- |
| Result of `i2c.scan()` in MicroPython | `[24]` (0x18 in decimal) |
| `temp` at room temperature | roughly 20 to 28 °C |
| Warm the sensor with a finger | rises by a few °C (the resolution is 0.0625 °C, so it responds quickly) |

Check the connection with `i2c.scan()` (in C/C++, whether `read failed` appears). If it is `[]` (empty),
suspect a forgotten SDA/SCL pull-up or SDA and SCL swapped.

## Verification with LTspice

`sim/05-i2c-temperature.cir` reads the rise time set by the 4.7 kΩ SDA pull-up (3.3 V) and the bus capacitance.
The driver is represented as an ideal open-drain switch (on-resistance 50 Ω). Not measured.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Current when pulled to L | 3.3 V ÷ 4.7 kΩ ≈ 0.7 mA | 0.69 mA (SDA is 0.03 V) | Agrees |
| Rise 30 %→70 % (C = 50 pF) | a few hundred ns to 1 µs | 0.20 µs | Agrees |
| Same (C = 100 pF) | same as above | 0.40 µs | Agrees |
| Same (C = 400 pF, the I2C upper limit) | same as above | 1.6 µs | Out of range (exceeds the standard-mode limit of 1 µs. Shorten the wiring and reduce the capacitance) |

</details>

One bit at 100 kHz is 10 µs, and a rise of 0.4 µs is 4 % of it, so it does not affect the communication.
The MCP9808 register values (0x0190 → 25.0 °C, 0x1F60 → −10.0 °C) and the write byte 0x30 for 0x18 were checked by arithmetic
(25 × 16 = 400 = 0x190, −10 × 16 = −160 → 8192 − 160 = 0x1F60, 0x18 << 1 = 0x30).

## Verification with the program

The program from the text was run on a PC, and the same quantities as in the text's table were compared (`npm run pico:test`, `npm run pico`). **It has not yet been tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| I2C setting | I2C0 at 100 kHz. GP0 is SDA, GP1 is SCL | C: mock of the Pico SDK; MicroPython: stub of `machine` |
| Conversion of the reading | Prints 0x0190 from the MCP9808 as 25.0 C. Every 1 s | C: mock of the Pico SDK; MicroPython: stub of `machine` |
| Scan | Prints `[24]` (0x18) | MicroPython: stub of `machine` |

Not checked: the response of a real sensor; the pull-ups; the bus waveform

## Sources

Original work. The MCP9808 register read follows the procedure in the [Microchip MCP9808 datasheet](https://ww1.microchip.com/downloads/en/DeviceDoc/25095A.pdf)
(Ambient Temperature Register, 05h). GP0/GP1 of I2C0 and
`i2c_write_blocking` / `i2c_read_blocking` come from the [Pico SDK](https://github.com/raspberrypi/pico-sdk) (`hardware_i2c`).
