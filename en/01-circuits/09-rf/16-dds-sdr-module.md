---
book: circuits
chapter: 9
id: 9-16
title: DDS Module — Output 7 MHz from a Pico 2 and View It on a tinySA
tier: 300
source: 自作
board: BB
era: 今
ja: 89da1430ac33b8452fea535353de18f48aa313e1
---

# 9-16 DDS Module — Output 7 MHz from a Pico 2 and View It on a tinySA

**DDS (Direct Digital Synthesis)** is an oscillator circuit that adds to a phase at every clock,
looks up a sine table with that phase, and outputs the result from a DAC (a converter that turns a number into a voltage). In the LC oscillator circuits of 9-4 and 9-6,
the coil and capacitor set the frequency, and it drifted with temperature and the nearness of a hand, but in DDS
**the frequency is set just by writing a number from a microcontroller, and it holds with the accuracy of the crystal**.
Here the standard **AD9833 module** (a small board carrying a 25 MHz crystal oscillator and an AD9833) is set to 7.000 MHz
from a Raspberry Pi Pico 2 (RP2350) over SPI (communication that connects a microcontroller to peripheral ICs, sending data one bit at a time in step with a clock line), and its output is viewed on a
**tinySA Ultra** (a palm-sized spectrum analyzer, 100 kHz–800 MHz in normal mode, SMA input).
"Module + microcontroller" on the sending side and a commercial instrument on the viewing side: this is how radio projects are built today.

The flow of this exercise is as follows.

- First, why we view it on a tinySA, how the DDS frequency is set (the equation and the setting value), and the "images" that appear in the DDS output
- The schematic (Fig. 1) and the wiring diagram (Fig. 2). On the breadboard there is only the SPI connecting the Pico 2 and the module, and 3.3 V
- "Instrument settings" shows the Pico 2 program (C/C++ and MicroPython) and the tinySA settings, and we look at the spectrum of 7 MHz and its images (Fig. 3)

**Why a tinySA.** We want to see not only the 7 MHz line but also the images above it (18, 32 and 43 MHz, in the section below).
The input of the Analog Discovery 3 (AD3) has a bandwidth of 30 MHz or more (−3 dB) with the BNC adapter, and 9 MHz (−3 dB) with only the 2×15-pin header, so
the 32 MHz and 43 MHz images are at the edge of the bandwidth or outside it, and their size cannot be trusted
(it can be used to look at the 7 MHz line alone). An RTL-SDR covers only ±1.2 MHz per screen at 2.4MS/s, and
7 MHz also needs direct-sampling settings unless it is a V4. A tinySA Ultra can sweep 0–50 MHz
on one screen, with all 4 lines side by side.

> [!WARNING]
> This exercise **does not transmit**. The DDS output goes into the tinySA **directly through a coaxial cable**.
> 7 MHz is an amateur radio band, and connecting an antenna to transmit needs a license.
> Under the Japanese Radio Act, a very-low-power radio station that needs no license is, at 322 MHz or below, **500 µV/m or less at a distance of 3 m**
> (Article 6 of the Enforcement Regulations for the Radio Act). As long as it is connected by cable, there is no need to worry about this limit.

**How the DDS frequency is set.**

Inside the AD9833 is a 28-bit **phase accumulator** (a register holding a number to which the phase is added). At every clock of MCLK (the master clock, here 25 MHz)
it adds the value of the frequency register FREQREG, and one overflow is one period. So

f<sub>out</sub> = FREQREG × f<sub>MCLK</sub> ÷ 2<sup>28</sup>

- **Resolution** = 25 MHz ÷ 2<sup>28</sup> **≈ 0.093 Hz** (calculated value). The frequency can be chosen in steps this fine
- For 7.000 MHz, FREQREG = 7 MHz × 2<sup>28</sup> ÷ 25 MHz = 75161927.68 → rounded to an integer,
  **75161928 (0x47AE148)**. What actually comes out is **7,000,000.03 Hz** (calculated value)
- The 28 bits are written as two 16-bit SPI words of 14 bits each.
  Lower = 0x2148 and upper = 0x11EB; to each add the mark 0x4000 that points to FREQ0, and send
  **0x6148 and 0x51EB**

**The "images" in the DDS output.**

The DAC holds the same value for one clock (zero-order hold). Because of this, besides f<sub>out</sub>, the output contains
**images** around the clock: f<sub>MCLK</sub> ± f<sub>out</sub>, 2f<sub>MCLK</sub> ± f<sub>out</sub> …
(not the same thing as the "image frequency" of the superheterodyne in 9-10).
Their size is set by the sinc function |sin(πf/f<sub>MCLK</sub> (π is pi)) ÷ (πf/f<sub>MCLK</sub>)| (calculated values, with the amplitude at low frequency as 0 dB).

| Frequency | What it is | Size from sinc |
| --- | --- | --- |
| 7 MHz | The wanted sine | −1.2 dB |
| 18 MHz (25 − 7) | First image | −9.4 dB |
| 32 MHz (25 + 7) | Second image | −14.4 dB |
| 43 MHz (50 − 7) | Third image | −16.9 dB |

The closer f<sub>out</sub> comes to half of MCLK (12.5 MHz), the closer the image comes to the wanted frequency
and the harder they are to tell apart. **It is practical up to about 1/3 to 1/4 of MCLK** (rough guide).
7 MHz is 0.28 times MCLK, and the first image is only 8.2 dB below the wanted wave.
Many cheap AD9833 modules have no LC low-pass filter on the output, so
**knowing that the images are there before looking with an instrument** is one of the points of this exercise.
To clean up the waveform, put an LC low-pass filter of about 10 MHz on the output.

What we look at is the frequency content, so the figure is a spectrum screen, not an oscilloscope. The instrument is the tinySA, and the AD3 is not used.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/circuit/16-dds-sdr-module.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Pico 2 sets the AD9833 to 7MHz, seen on a tinySA
parts:
  U1: pico2 3,11 mirror
  U2:
    type: device
    model: GY-9833
    at: 11,9
    label: AD9833
    pins: [VCC, SCLK, SDATA, FSYNC, DGND, AGND, OUT]
  G1: ground 8.5,12
  U3:
    type: device
    at: 19,13.2
    label: tinySA Ultra
    pins: [RF, GND]
  GU3: ground 17,15
  V3V3: vcc 1,8 3.3V
  V3V3: vcc 7,7.8 3.3V
wires:
  - U1.3V3 -| 1,8
  - 7,7.8 -- U2.VCC
  - U1.GP2 -| 5.5,8.3 |- U2.SCLK
  - U1.GP3 -| 6.5,8.7 |- U2.SDATA
  - U1.GP5 -| 7.5,9.3 |- U2.FSYNC
  - U2.DGND -| 8.5,9.8
  - U2.AGND -- 8.5,9.8
  - 8.5,9.8 -- 8.5,10.2
  - U1.GND8 -- 8.5,10.2
  - 8.5,10.2 -- 8.5,12
  - U2.OUT |- U3.RF
  - U3.GND -| 17,15
notes:
  - text 17,11.5 blue: Off the breadboard (SMA cable to tinySA)
style:
  pitch: 1.2
```

</details>

- **U2 (AD9833 module)** works from 2.3 to 5.5 V. Here it takes 3.3 V from **3V3 OUT (PIN 36)** of the Pico 2.
  The GPIO of the Pico 2 is also 3.3 V (fixed), so the signal voltages match as they are.
  The Pico 2 itself is powered from the USB of the PC (this is why 5 V is not used)
- **SPI0** is used: **SCLK = GP2 (PIN 4)**, **SDATA = GP3 (PIN 5, SPI0 TX)**,
  **FSYNC = GP5 (PIN 7)**. FSYNC is the chip select of the AD9833, and it accepts a 16-bit word only while it is L.
  GND goes from **GND (PIN 8)** of the Pico 2 to DGND and AGND of the module
- The AD9833 reads data on the **falling edge** of SCLK, and SCLK idles at H (SPI mode 2,
  CPOL = 1, CPHA = 0). In the Pico SDK this is `SPI_CPOL_1, SPI_CPHA_0` in `spi_set_format()`, and in MicroPython `polarity=1, phase=0`
- **Output OUT** in Fig. 1 is a sine that swings from 0.038 V to 0.65 V (about 0.6 Vpp, centered at about 0.34 V. Values from the datasheet).
  It comes out through 200 Ω (ohms) inside the chip, so it is treated as **a source of 0.6 Vpp open-circuit with an output resistance of 200 Ω**.
  The DC component (center about 0.34 V) is within the DC the tinySA Ultra input allows (up to ±5 V)
- **No attenuator is used.** The source has an output resistance of 200 Ω and the tinySA input is 50 Ω, so
  the 0.3 V<sub>p</sub> source divided by 200 Ω and 50 Ω gives 0.060 V<sub>p</sub> = **−14.4 dBm** (calculated value.
  P = 0.060² ÷ (2 × 50 Ω) = 36 µW). At 7 MHz the sinc lowers it by 1.2 dB to **−15.6 dBm**.
  The rough guide for the input limit of the tinySA Ultra is about +0 dBm (absolute maximum +6 dBm), so this value is
  **more than 15 dB below the limit and more than 80 dB above the floor (about −97 dBm at RBW 100 kHz)**.
  It is an easy level to read, so a 40 dB attenuator is not needed. From OUT of U2 to the SMA of U3,
  connect directly with a short SMA adapter cable. GND is the shield of the coax
- Even the 43 MHz image is at −31.4 dBm, seen 65 dB above the floor. An attenuator would only
  reduce this margin, so none is used (if the source is changed and the output approaches 0 dBm,
  then put a 10–20 dB SMA attenuator in first)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/breadboard/16-dds-sdr-module.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 Building it on a breadboard
board: half
parts:
  U1: pico2 @ h2
  W1:
    type: usb-cable
    from: U1.USB
  U2:
    type: device
    model: GY-9833
    at: bottom
    label: AD9833 module
    pins: [SCLK, SDATA, FSYNC, DGND, AGND, VCC, OUT]
  U3:
    type: device
    at: bottom
    label: tinySA Ultra (SMA input)
    pins: [RF, GND]
wires:
  - a6 -- +t6 red
  - a4 -- -t4 black
  - j9 -- -b9 black
  - +t23 -- +b23 red
  - -t27 -- -b27 black
  - U2.SCLK -- j5 yellow
  - U2.SDATA -- j6 green
  - U2.FSYNC -- j8 blue
  - U2.DGND -- -b10 black
  - U2.AGND -- -b11 black
  - U2.VCC -- +b12 red
  - U2.OUT -- U3.RF orange
  - U3.GND -- -b20 black
```

</details>

- The breadboard is a **half (30 columns)**. There are only the Pico 2 and a few wires, so it is the smallest breadboard that fits
- U1 (Pico 2) is inserted at h2. The upper row (row c) is PIN 40–21 and the lower row (row h) is PIN 1–20
- **Top red rail = 3.3 V**. Run a red wire from **3V3 (PIN 36, column 6)** of the Pico 2, a6 → the top + rail,
  and cross over to the bottom + rail at column 23. **The AD9833 module runs on this 3.3 V** (5 V is not used)
- Blue rail = GND. GND38 (column 4) goes to the top − rail and GND8 (column 9) to the bottom − rail. The top and bottom − rails are joined at column 27
- U2 (AD9833 module) sits off the breadboard, with jumper wires SCLK → j5 (GP2), SDATA → j6 (GP3),
  FSYNC → j8 (GP5), VCC → bottom + rail (column 12), DGND and AGND → bottom − rail (columns 10 and 11).
  The order of the pins in the figure was chosen so that the wires do not cross. Check the order of the real pin header by the printing on the board
- OUT of U2 is not inserted into the breadboard; it is connected **off the breadboard** by an SMA cable to the SMA of U3 (tinySA Ultra)
  (the orange wire in the figure). There is no 7 MHz wire or part on the breadboard. GND of U3 is the shield of the coax, and for convenience
  it is also brought to the bottom − rail (column 20) (the same node as GND in the schematic)

**Why it is fine to build on a breadboard.** The 7 MHz is made **inside** the AD9833 module
and enters the tinySA through the SMA cable off the breadboard. All that passes through the breadboard is the SPI (1 MHz)
between the Pico 2 and the module, and the 3.3 V supply, so the circuit on the breadboard stays at 3 MHz or less. The current, for the module and
the Pico 2 together, is a few tens of mA, far from the 500 mA for the whole breadboard.

## Instrument settings

### Program

The programs are listed with **C/C++ (Pico SDK) first and MicroPython second**.
C/C++ comes first because that is the standard of this textbook, and because the SPI format (mode, number of bits) and
the order of raising and lowering FSYNC appear directly in the code. Both do the same thing: written to the Pico 2,
they keep outputting 7.000 MHz.

**C/C++ (Pico SDK)**. `dds7mhz.c` (uses SPI0 at 16 bits in mode 2, and raises and lowers FSYNC with a GPIO).

```c
#include <stdio.h>
#include <stdint.h>
#include "pico/stdlib.h"
#include "hardware/spi.h"

#define MCLK      25000000u   // crystal oscillator of the module
#define PIN_SCK   2
#define PIN_MOSI  3
#define PIN_FSYNC 5

static void write16(uint16_t word) {
    gpio_put(PIN_FSYNC, 0);
    spi_write16_blocking(spi0, &word, 1);   // returns after all 16 bits are out
    gpio_put(PIN_FSYNC, 1);
}

static double set_freq(double f) {
    uint32_t freqreg = (uint32_t)(f * (1u << 28) / MCLK + 0.5);  // 75161928 for 7MHz
    write16(0x2100);                                  // B28 = 1 (write 28 bits as 2 words), RESET = 1
    write16(0x4000 | (freqreg & 0x3FFF));             // FREQ0 lower 14 bits
    write16(0x4000 | ((freqreg >> 14) & 0x3FFF));     // FREQ0 upper 14 bits
    write16(0xC000);                                  // PHASE0 = 0
    write16(0x2000);                                  // release RESET and output the sine
    return (double)freqreg * MCLK / (1u << 28);
}

int main(void) {
    stdio_init_all();
    spi_init(spi0, 1000 * 1000);
    spi_set_format(spi0, 16, SPI_CPOL_1, SPI_CPHA_0, SPI_MSB_FIRST);  // SCLK idles H, read on the falling edge
    gpio_set_function(PIN_SCK, GPIO_FUNC_SPI);
    gpio_set_function(PIN_MOSI, GPIO_FUNC_SPI);
    gpio_init(PIN_FSYNC);
    gpio_set_dir(PIN_FSYNC, GPIO_OUT);
    gpio_put(PIN_FSYNC, 1);

    double actual = set_freq(7000000.0);
    while (true) {
        printf("%.2f\n", actual);                     // prints 7000000.03
        sleep_ms(1000);
    }
}
```

In the same folder put `pico_sdk_import.cmake` (copy the one in `external/` of the SDK) and
`CMakeLists.txt`.

```cmake
cmake_minimum_required(VERSION 3.13)
set(PICO_BOARD pico2 CACHE STRING "Board type")
include(pico_sdk_import.cmake)
project(dds7mhz C CXX ASM)
pico_sdk_init()
add_executable(dds7mhz dds7mhz.c)
target_link_libraries(dds7mhz pico_stdlib hardware_spi)
pico_enable_stdio_usb(dds7mhz 1)
pico_add_extra_outputs(dds7mhz)
```

Point the environment variable `PICO_SDK_PATH` at the SDK folder, and build with the following.

```sh
# bash on WSL2
cmake -B build -DPICO_BOARD=pico2
cmake --build build
```

This makes `build/dds7mhz.uf2`. **Connect the USB while holding down the BOOTSEL button**, and the Pico 2 appears
as a USB drive (the volume name is `RP2350` by default); copy the `.uf2` to it.
If you forget `PICO_BOARD=pico2`, it is built for the Pico (RP2040) and does not run on the Pico 2.
The output (`7000000.03`) goes to the USB serial, so view it with terminal software.

**MicroPython**. Copy the `.uf2` of MicroPython for the Pico 2 (download page `RPI_PICO2`, a different file from the one for the Pico)
to the drive that appears when connected with BOOTSEL, then in Thonny choose "MicroPython (Raspberry Pi Pico)" and run it.

```python
from machine import Pin, SPI

MCLK = 25_000_000                 # crystal oscillator of the module
spi = SPI(0, baudrate=1_000_000, polarity=1, phase=0,
          sck=Pin(2), mosi=Pin(3))
fsync = Pin(5, Pin.OUT, value=1)

def write16(word):
    fsync.value(0)
    spi.write(bytes([word >> 8, word & 0xFF]))
    fsync.value(1)

def set_freq(f):
    freqreg = round(f * 2**28 / MCLK)  # 75161928 for 7MHz
    write16(0x2100)                    # B28 = 1 (write 28 bits as 2 words), RESET = 1
    write16(0x4000 | (freqreg & 0x3FFF))          # FREQ0 lower 14 bits
    write16(0x4000 | ((freqreg >> 14) & 0x3FFF))  # FREQ0 upper 14 bits
    write16(0xC000)                    # PHASE0 = 0
    write16(0x2000)                    # release RESET and output the sine
    return freqreg * MCLK / 2**28

print(set_freq(7_000_000))             # prints 7000000.03
```

The C/C++ program was confirmed in this environment to build through to the `.uf2` with `PICO_BOARD=pico2`.
**It has not been run on hardware.** The MicroPython was not run (not verified).
The control words (0x2100, 0x4000, 0xC000, 0x2000) and the SPI mode were checked against the AD9833 datasheet's
control register, frequency register and example connection to a 68HC11 (SCLK idles at H, read on the falling edge).

### tinySA Ultra settings

Connect to the input (LOW) in normal mode (100 kHz–800 MHz) with the SMA cable.

| Item | Setting | Reason |
| --- | --- | --- |
| Start / stop | 100 kHz / 50 MHz | 7 MHz and the images up to 43 MHz fit on one screen (43 MHz is about 1.4 divisions from the right edge) |
| Points | 450 | 1 point = about 111 kHz. The images are 11 MHz or more apart, so they separate |
| RBW | 100 kHz | Well narrower than the spacing to the neighboring line. The floor is about −97 dBm (converted from −102 dBm @ 30 kHz) |
| Reference level (REF) | 0 dBm | The highest line, 7 MHz (−15.6 dBm), is 1.6 divisions below the top. The image (−31.4 dBm) also fits on the screen |
| Vertical scale | 10 dB/div | Default |
| Attenuation (ATT) | Auto | The input is −15.6 dBm, smaller than the limit |
| Markers | 1 = 7 MHz, 2 = 18 MHz, 3 = 32 MHz, 4 = 43 MHz | In the order of the text. Take 1 with peak, and place 2–4 by frequency |

The 7 MHz line alone can also be viewed on the **spectrum display of the Analog Discovery 3** (bandwidth 30 MHz or more with the BNC adapter)
(the 43 MHz image is outside the bandwidth, and 32 MHz is at the edge).

**When reading the frequency error.** In the 50 MHz sweep 1 point is about 111 kHz, so
±350 Hz around 7.000 MHz (the value assuming an error of ±50ppm for the module's crystal. 7 MHz × 50ppm = 350 Hz) cannot be read. Narrow the center to 7 MHz, the span to about 20 kHz and the RBW to about 300 Hz to read it.
However, the error of the tinySA's own reference is of the same order, so checking the absolute value needs a frequency counter (this exercise is mainly about checking the images).
If `set_freq()` rewrites 7.000 MHz → 7.001 MHz every second, the line moves 1 kHz at a time
to the right (visible in a sweep 20 kHz wide). This is the effect of DDS, where "the frequency is written as a number".

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/spectrum/16-dds-sdr-module.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 3 7MHz sine and the images around MCLK 25MHz
device: tinysa-ultra
unit: dBm
sweep: 100k-50M 450
rbw: 100kHz
ref: 0dBm
signal:
  - sine 7MHz -15.6dBm
  - sine 18MHz -23.8dBm
  - sine 32MHz -28.8dBm
  - sine 43MHz -31.4dBm
markers: [7M, 18M, 32M, 43M]
```

</details>

- The values in Fig. 3 are ideal (calculated). The sinc size (dB) from the table above is added to the low-frequency output of −14.4 dBm (into 50 Ω)
- Besides these, the real thing shows small spurs from truncating the phase to 12 bits to look up the sine table,
  and leakage of MCLK (25 MHz) itself (their size depends on how the module is built)

## Values to check

Calculated values. MCLK = 25 MHz, FREQREG = 75161928, no attenuator (straight into 50 Ω).

| Measure | Expected value |
| --- | --- |
| Output of `set_freq()` (7 MHz specified) | 7000000.03 (Hz) |
| Frequency resolution | 0.093 Hz (25 MHz ÷ 2<sup>28</sup>) |
| tinySA marker 1 (7 MHz) | −15.6 dBm |
| Marker 2 (18 MHz, first image) | −23.8 dBm (8.2 dB below 7 MHz) |
| Marker 3 (32 MHz) | −28.8 dBm (13.2 dB below 7 MHz) |
| Marker 4 (43 MHz) | −31.4 dBm (15.8 dB below 7 MHz) |
| Image at 18 MHz | When 7 MHz is changed to 7.001 MHz, it moves **the opposite way**, to 17.999 MHz |
| Number of lines | 4, at 7, 18, 32 and 43 MHz, apart from the 25 MHz leakage (MCLK itself) |

- The readings in the figure are ideal; on hardware they may move by about ±2 dB (module output, cable loss. Rough guide)
- **Most of the frequency error comes from the crystal on the DDS side** (error of the 7 MHz reading ≒ error of the module's 25 MHz × 0.28)
- Because the image at 25 − f **moves the opposite way**, you can tell which line is real and which is an image

## Parts

| Part | Value / part number | Notes |
| --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | Write the C/C++ `.uf2` or MicroPython. Powered from USB |
| U2 | AD9833 module (GY-9833) | With a 25 MHz crystal oscillator. Pin header VCC, DGND, SDATA, SCLK, FSYNC, AGND, OUT. * **Check on the real part: there is no drawing from the manufacturer, and the order is based on five individuals' KiCad data agreeing. Boards named CJMCU-9833 often have a different order, REF VCC GND DAT CLK FNC OUT. Check the real part by the printing on the board** |
| U3 | tinySA Ultra ZS405 | SMA input. Normal mode 100 kHz–800 MHz. Off the breadboard |
| SMA cable | 50 Ω | From OUT of U2 to U3 (SMA adapter cable). No attenuator |

- The power supply is 3.3 V (3V3 OUT of the Pico), not the default 5 V, to match the voltage of the Pico's GPIO
- The same way of use also works with an **Si5351 module** (I2C, address 0x60, three square waves from about 8 kHz to 160 MHz).
  Because they are square waves the odd harmonics are strong, and the advantage is that the harmonics can be lined up and viewed within the tinySA's range up to 800 MHz (keep the level below +10 dBm)

## Verification with LTspice

This exercise is **out of scope for SPICE**: the 7 MHz line is made inside the AD9833, and the values that are set are only the DDS equation (phase accumulator and sinc) and the divider of the source's 200 Ω and the tinySA's 50 Ω; there is no part where a circuit is built and run.
So only the numbers set by the circuit were checked by arithmetic (Python). There is no deck.

<details><summary>Results table</summary>

| What to check | Value in the text | Arithmetic value | Verdict |
| --- | --- | --- | --- |
| FREQREG (7 MHz) and actual frequency | 75161928, 7,000,000.03 Hz | 75161927.68 → 75161928, 7,000,000.0298 Hz | Agrees |
| Resolution | 0.093 Hz | 0.0931 Hz | Agrees |
| sinc at 7, 18, 32, 43 MHz | −1.2, −9.4, −14.4, −16.9 dB | −1.15, −9.35, −14.35, −16.92 dB | Agrees |
| Output into 50 Ω (0.3 V<sub>p</sub>, 200 Ω output resistance) | 0.060 V<sub>p</sub>, −14.4 dBm, −15.6 dBm at 7 MHz | 0.060 V, −14.44 dBm, −15.64 dBm | Agrees |

</details>

The analog parts (the AD9833 output stage, the error of the module's crystal, the tinySA floor) depend on the real thing and the datasheet, and have no SPICE model.

## Verification with the program

The programs in the text were run on a PC, and the same quantities as the tables in the text were compared (`npm run pico:test`, `npm run pico`). **Not yet tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| SPI settings | 1 MHz, 16 bits, CPOL=1, CPHA=0. GP2 is SCK, GP3 is MOSI | C: Pico SDK mock, MicroPython: `machine` stub |
| 16-bit words sent | 5 words: 0x2100, FREQ0 lower 14 bits, upper 14 bits, 0xC000, 0x2000. FREQ0 is 75161928 | C: Pico SDK mock, MicroPython: `machine` stub |
| Actual frequency | 7000000.03 Hz | C: Pico SDK mock, MicroPython: `machine` stub |

Not checked: the output waveform and amplitude of the AD9833

## Sources

Original work. The frequency register, control words, SPI read edge and output voltage of the AD9833 are from the
[Analog Devices AD9833 datasheet](https://www.analog.com/media/en/technical-documentation/data-sheets/ad9833.pdf),
the DDS images and sinc attenuation from the [Analog Devices DDS tutorial (MT-085)](https://www.analog.com/media/en/training-seminars/tutorials/MT-085.pdf),
the SPI0 pins of the Pico 2 from the [Raspberry Pi Pico 2 pinout (datasheet)](https://datasheets.raspberrypi.com/pico/pico-2-datasheet.pdf),
the SPI functions of the Pico SDK from the [Raspberry Pi Pico SDK documentation (hardware_spi)](https://www.raspberrypi.com/documentation/pico-sdk/hardware.html),
and the range, input limit and floor of the tinySA Ultra from the [specification on the tinySA wiki](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.Specification).
The limit for very-low-power radio stations is Article 6 of the Enforcement Regulations for the Radio Act.
