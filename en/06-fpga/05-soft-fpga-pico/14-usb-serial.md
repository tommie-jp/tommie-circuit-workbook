---
book: fpga
chapter: 5
id: 5-14
title: Sending internal signals over USB serial
tier: 100
source: 自作
board: BB
device: PICO
ja: 76c3327c08bd8779db841cca87ff1429f697ce5e
---

# 5-14 Sending internal signals over USB serial

> [!WARNING]
> **This exercise has not been built on hardware.** The Pico 2 program was built up to the `.uf2` but has not been run.
> The printed lines are values from running the same circuit with Verilator on a PC. The time for one clock is **not measured** (fill in the empty cells after measuring).

Logic can see only the signals put out on pins. **Values inside the circuit**, such as the PC (instruction address) of the TD4 or the instruction being executed (`op`), are not visible.
In this exercise the internal values are sent **as text** over USB serial. The Pico 2 appears as a USB CDC device (a virtual serial port) and can be read with terminal software on the PC. No wiring is added.

In exchange, **the time to send the text is added to each clock**. How much is measured the same way as 5-5 (AUX period ÷ 2000).

| Decision | Content |
| --- | --- |
| Circuit | the TD4 of 5-8 (program A). The output ports `pc_out`, `op` and `out_port` are turned into text |
| Output form | `<number of rising edges> pc=<PC> op=<2-digit instruction> out=<OUT>`. One line per clock |
| SW1 OFF | one line every clock |
| SW1 ON | one line every 1000 clocks |
| CLK and AUX pins (GP16, GP17) | the same as 5-5. AUX inverts every 1000 clocks |

## Reading the output lines

The same `TD4.v` was run with Verilator on a PC, and these are the lines printed for each rising edge after reset (12 lines).

```text
1 pc=1 op=B6 out=3
2 pc=2 op=BC out=6
3 pc=3 op=B8 out=C
4 pc=4 op=B8 out=8
5 pc=5 op=BC out=8
6 pc=6 op=B6 out=C
7 pc=7 op=B3 out=6
8 pc=8 op=B1 out=3
9 pc=9 op=F0 out=1
10 pc=0 op=B3 out=1
11 pc=1 op=B6 out=3
12 pc=2 op=BC out=6
```

- `pc` is the address after the rising edge, and `op` is the ROM instruction at that address. `out` is the output port, in the same order as the LEDs of 5-8
- `op=F0` on line 9 is `JMP 0000`, and the next line goes back to `pc=0`. `JMP` does not write `OUT`, so `out` on line 10 stays 1
- How to read the instructions is in 5-8. Instructions starting with `B` are `OUT <4-bit value>`

## Schematic

Fig. 1 and Fig. 2 are the same as 5-5. The USB cable carries both the power and the serial.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/circuit/14-usb-serial.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Pico 2 with 4 LEDs, a DIP switch and the AD3 Logic
parts:
  U1: pico2 8,8 mirror
  R1: resistor 13,2 15,2 330
  D1: led 15,2 17,2
  R2: resistor 13,3.2 15,3.2 330
  D2: led 15,3.2 17,3.2
  R3: resistor 13,4.4 15,4.4 330
  D3: led 15,4.4 17,4.4
  R4: resistor 13,5.6 15,5.6 330
  D4: led 15,5.6 17,5.6
  G1: ground 17.6,6.4
  G3: ground 10.2,7.6
  SW1: dip-switch4 13,10
  G2: ground 15.4,11.2
  AD:
    type: device
    at: 2,10.8
    label: AD3
    pins: [DIO5, DIO4, DIO3, DIO2, GND, DIO1, DIO0]
    turn: mirror
wires:
  - U1.GP2 -| 10,2
  - 10,2 -- 13,2
  - U1.GP3 -| 10.5,3.2
  - 10.5,3.2 -- 13,3.2
  - U1.GP4 -| 11,4.4
  - 11,4.4 -- 13,4.4
  - U1.GP5 -| 11.5,5.6
  - 11.5,5.6 -- 13,5.6
  - 17,2 -- 17.6,2 -- 17.6,3.2
  - 17,3.2 -- 17.6,3.2 -- 17.6,4.4
  - 17,4.4 -- 17.6,4.4 -- 17.6,5.6
  - 17,5.6 -- 17.6,5.6 -- 17.6,6.4
  - U1.GND8 -| 10.2,7.6
  - U1.GP10 -| 9.8,9.4
  - 9.8,9.4 |- SW1.A1
  - U1.GP11 -| 10,9.8
  - 10,9.8 |- SW1.A2
  - U1.GP12 -| 10.2,10.2
  - 10.2,10.2 |- SW1.A3
  - U1.GP13 -| 10.4,10.6
  - 10.4,10.6 |- SW1.A4
  - SW1.B1 -| 15.4,9.4
  - SW1.B2 -| 15.4,9.8
  - SW1.B3 -| 15.4,10.2
  - SW1.B4 -| 15.4,10.6
  - 15.4,9.4 -- 15.4,9.8 -- 15.4,10.2 -- 15.4,10.6 -- 15.4,11.2
  - AD.DIO5 -- U1.GP21
  - AD.DIO4 -- U1.GP20
  - AD.DIO3 -- U1.GP19
  - AD.DIO2 -- U1.GP18
  - AD.GND -- U1.GND23
  - AD.DIO1 -- U1.GP17
  - AD.DIO0 -- U1.GP16
notes:
  - text 9,12.6: GP10-GP13 use the Pico 2 internal pull-ups (L when ON)
style:
  pitch: 1.2
```

</details>

- SW1 sets how often lines are printed; SW2–SW4 are the IN of the TD4 (program A does not read IN)
- The AD3 reads GP16 (CLK), GP17 (AUX) and GP18–GP21 (a copy of OUT)

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/breadboard/14-usb-serial.svg)

<details><summary>Figure source (bread fence)</summary>

```bread
# Breadboard wiring diagram (tommie-fence bread fence)
title: Fig. 2 LEDs left of Pico 2, DIP switch right, AD3 on top
board: full
parts:
  U1: pico2 @ g15
  R4: resistor g3 c3 330
  D4: led b3(A) b4(K) red i=3.9mA vf=2.0V
  R3: resistor g6 c6 330
  D3: led b6(A) b7(K) red i=3.9mA vf=2.0V
  R2: resistor g9 c9 330
  D2: led b9(A) b10(K) red i=3.9mA vf=2.0V
  R1: resistor g12 c12 330
  D1: led b12(A) b13(K) red i=3.9mA vf=2.0V
  SW1: dip-switch4 @ e37 r180
  AD:
    type: device
    at: top
    label: AD3 Logic
    pins: [DIO5, DIO4, DIO3, DIO2, GND, DIO1, DIO0]
wires:
  - j22 -- -b22 black
  - -t1 -- -b1 black
  - a4 -- -t4 black
  - a7 -- -t7 black
  - a10 -- -t10 black
  - a13 -- -t13 black
  - h18 -- h12 yellow
  - i19 -- i9 yellow
  - j20 -- j6 yellow
  - j21 -- j3 yellow [v15]
  - a37 -- -t37 black
  - a38 -- -t38 black
  - a39 -- -t39 black
  - a40 -- -t40 black
  - h31 -- h37 blue
  - i30 -- i38 blue
  - j29 -- j39 blue
  - j28 -- j40 blue [v15]
  - AD.DIO5 -- a28 green
  - AD.DIO4 -- a29 green
  - AD.DIO3 -- a30 green
  - AD.DIO2 -- a31 green
  - AD.GND -- -t32 black
  - AD.DIO1 -- a33 orange
  - AD.DIO0 -- a34 white
```

</details>

- What connects to the PC is the USB connector of the Pico 2 (the left end of the figure)
- The DIP switch reads 4, 3, 2, 1 from the left in the lower row. **The right end is SW1**

## Parts

The same as 5-5 (Pico 2, four 330 Ω resistors, four red LEDs, a 4-way DIP switch, a full-size breadboard, AD3) plus one USB cable.
The Pico 2 makes 3.3 V from the 5 V of the USB (the GPIO are 3.3 V, 0-3).

## Pico 2 program

The working folder is that of 5-5, and `board.h` and `TD4.v` stay as in 5-8. For building, see ["Build it" in 5-1](01-verilator-on-pico.md#build-it).

`serial514.cpp`:

```cpp
// 5-14 Send internal signals over USB serial — print the PC, instruction and OUT of the TD4 as text
#include <stdio.h>
#include "board.h"
#include "VTD4.h"

static VTD4 top;

int main() {
    stdio_init_all();               // start the USB CDC (USB is enabled in CMake)
    board_init();

    top.reset_n = 0;
    top.clock = 0; top.eval();
    top.clock = 1; top.eval();
    top.clock = 0; top.eval();      // return to the falling edge, then release reset
    top.reset_n = 1;

    unsigned n = 0;
    unsigned long long total = 0;   // number of rising edges
    while (true) {
        const unsigned every = (read_sw() & 0x8u) ? 1000u : 1u;   // SW1 ON: one line per 1000 clocks
        top.in_port = read_sw() & 0x7u;
        gpio_put(PIN_CLK, 1);
        top.clock = 1; top.eval();
        put_leds(top.out_port);
        total++;
        if (++n >= every) {
            n = 0;
            printf("%llu pc=%X op=%02X out=%X\n", total, top.pc_out, top.op, top.out_port);
        }
        gpio_put(PIN_CLK, 0);
        top.clock = 0; top.eval();
        if ((total % 1000u) == 0) gpio_xor_mask(1u << PIN_AUX);
    }
}
```

Add the following 3 lines at the end of `CMakeLists.txt`. `pico_enable_stdio_usb` enables the USB CDC, and `pico_enable_stdio_uart` turns off the default UART.

```cmake
add_soft_fpga(serial514 serial514.cpp td4)
pico_enable_stdio_usb(serial514 1)
pico_enable_stdio_uart(serial514 0)
```

- Call `printf` **only in the main loop**. USB output spends time waiting for the PC to read (up to 0.5 s), and inside an interrupt this leads straight to the "cannot keep up" of 5-9 (from reading `stdio_usb.c` of the Pico SDK)
- If no terminal software is open, the output is **thrown away at once** (while `stdio_usb_connected()` is false). Open the terminal, then reset the Pico 2
- If the terminal is open but not reading, the output waits up to 0.5 s and is then thrown away. After it has been thrown away once, output keeps being thrown away until it is read, so it **does not wait 0.5 s for every line** (from reading the source)

### Note on the local build environment

The `wb-pico-sdk` of 5-1 does not contain TinyUSB (the USB component). CMake only gives a warning and **USB is silently left out** (whether it was included shows in the size of the `.uf2`).
A Pico SDK with TinyUSB (`git clone --recurse-submodules` or `git submodule update --init`) was passed with `-v ... :/psdk:ro` and built with `PICO_SDK_PATH=/psdk`.

```bash
# bash on WSL2
docker run --rm --user "$(id -u):$(id -g)" -v "$PWD":/work -v "$HOME/pico-sdk":/psdk:ro -w /work -e PICO_SDK_PATH=/psdk wb-pico-sdk \
  bash -c 'cp /psdk/external/pico_sdk_import.cmake . && cmake -S . -B build_usb -DPICO_BOARD=pico2 && cmake --build build_usb --target serial514'
```

`build_usb/serial514.uf2` is 123 392 bytes, text 65 272 and bss 5 028 bytes (Verilator 5.048, Pico SDK 2.2.0).
`build/serial514.uf2` without USB is 95 232 bytes, text 51 432 bytes, so **the USB component adds about 14 KB of text and about 2.6 KB of bss**. **It has not been run on hardware.**

## Reading with a terminal

| Environment | How to open |
| --- | --- |
| Linux | open the name shown by `ls /dev/ttyACM*` with `screen /dev/ttyACM0 115200` (or `minicom`). It is CDC, so the speed number is ignored |
| Windows | open the COM number from Device Manager with Tera Term or similar |

When lines start to flow, it works.

## Instrument settings

The instrument is the Logic of the AD3. As in 5-6, the mean time for one clock is worked out from the AUX period.

| Instrument | Setting |
| --- | --- |
| Logic | Enable DIO1 (AUX) and DIO0 (CLK). Choose a sampling rate at which two AUX periods fit in the window (32 768 samples). Readjust each time SW1 is changed |
| Logic trigger | Rising edge of DIO1 |
| Cursors | Put them in the middle of two consecutive H levels. ΔX (delta) ÷ 2000 is the mean time for one clock |
| Terminal | Measure with the terminal software **both open and closed**. When it is closed the output is thrown away and `printf` becomes shorter (expected) |

## Expected Logic screen

Fig. 3 is the OUT of the TD4 (DIO5–DIO2 made into a hexadecimal bus). It follows the same order as `out=` in the 12 lines above. **The time scale is provisional** (one clock is taken as 1 ms).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/05-soft-fpga-pico/logic/14-usb-serial.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 OUT bus follows out= (1 ms clock assumed)
device: ad3
time: 1200us/div
start: -100us
sample: 1MHz
signals:
  CLK: dio0 clock 1kHz
  MON3: dio5 pattern 000111100000011110000 bit 1ms from -1ms
  MON2: dio4 pattern 001100110000110011000 bit 1ms from -1ms
  MON1: dio3 pattern 011000011001100001100 bit 1ms from -1ms
  MON0: dio2 pattern 010000001111000000111 bit 1ms from -1ms
buses:
  OUT: MON3 MON2 MON1 MON0 hex
cursors: [250us, 10.25ms]
trigger: CLK rising at 0s
```

</details>

- `8` lasts 2 clocks because two `OUT 1000` instructions come in a row; `1` lasts 2 clocks because `JMP 0000` does not change OUT (5-8)
- The serial lines also show `pc` and `op`, which are not put out to Logic

## Values to check

**The empty cells are not measured. Fill them in after measuring** (the rule of this book: the time for one clock is written after it is measured).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| Order of the terminal lines | the same as the 12 lines above (Verilator values) | the internal values can be read as text. `out=` agrees with the LEDs |
| One clock with SW1 ON (one line per 1000 clocks) | (measure and write) µs | one clock when the output is made less frequent |
| One clock with SW1 OFF (one line per clock) | (measure and write) µs | one clock when text is sent every clock. Should be longer than with SW1 ON (expected) |
| One clock of `counter8` measured in 5-5 | (value from 5-5) µs | the reference for comparison. The circuit differs, so compare with the TD4 value of 5-6 |
| One clock with the terminal closed | (measure and write) µs | the time when the output is thrown away |
| One clock with the terminal open but not reading | (measure and write) µs | whether the 0.5 s wait comes in |

Things worth looking at:

- How much longer one clock becomes. **Is the time to send text larger than the circuit computation (5-6)?**
- With one line per 1000 clocks, how close one clock comes back to the value of 5-6
- This program **changes** the speed measured with Logic. **To measure speed, turn SW1 ON or measure with a build without USB serial (5-6)**

## Verification by simulation (including items out of scope)

`TD4.v` (5-8) and the `serial514.cpp` of the text were run on a PC with stand-in GPIO (Verilator 5.042), and the printed lines were read
(sim/14-usb-serial-pc.cpp; the same `sed` as 5-5, plus a line that replaces `stdio_init_all()` with a function that does nothing).
The `.uf2` and `arm-none-eabi-size` are from a build with the Docker images of the text (the same as 5-9; only the USB build uses Pico SDK 2.2.0 with TinyUSB).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| Printed lines (12 lines) | `1 pc=1 op=B6 out=3` … `12 pc=2 op=BC out=6` | all 12 lines the same | Agrees |
| SW1 ON (one line per 1000 clocks) | every 1000 clocks | `pc=0 op=B3 out=1` at clocks 1000, 2000, 3000 (multiples of 10, so `pc=0`) | Agrees |
| `.uf2` with USB | 123 392 bytes, text 65 272, bss 5 028 | 123 392 bytes, text 65 272, bss 5 028 | Agrees |
| `.uf2` without USB (UART disabled) | 95 232 bytes, text 51 432 | 95 232 bytes, text 51 432 | Agrees |
| What the USB component adds | text about 14 KB, bss about 2.6 KB | text +13.8 KB, bss +2.6 KB | Agrees |
| Without TinyUSB, USB is silently left out | a CMake warning | `wb-pico-sdk` (no TinyUSB) gives the warning `TinyUSB submodule has not been initialized; USB support will be unavailable`, and the `.uf2` is 95 232 bytes, text 51 432, the same as without USB | Agrees |

### Verification with the emulator (picoemu)

The `serial514.uf2` with USB was loaded into picoemu (version and steps in [5-2](02-counter-led.md#verification-with-the-emulator-picoemu)) and run, with the inputs given by `-script`.
The check is `python3 sim/picoemu-check.py --picoemu ./picoemu --uf2 <folder with the .uf2 files> 5-14`. picoemu is a functional model, and real time is out of scope.

| Item | Value in the text | picoemu result | Verdict |
| --- | --- | --- | --- |
| Does the USB CDC start | readable in a terminal on the PC | picoemu handles the USB enumeration and the output appears on standard output | Runs |
| SW1 ON (one line per 1000 clocks) | `pc=0 op=B3 out=1` at clocks 1000, 2000 … | from 1000, over 100 lines of `N pc=0 op=B3 out=1` (N = a multiple of 1000) | Agrees |
| First lines with SW1 OFF | `1 pc=1 op=B6 out=3`, `2 pc=2 op=BC out=6`, `3 pc=3 op=B8 out=C` … | the same up to line 3 | Partly agrees |
| Lines 4 to 12 with SW1 OFF | the 12 lines of the text | nothing after line 4. The CDC transfer stops (CLK keeps running); the cause was not investigated | Could not be checked (limits of picoemu's USB) |
| Time for one clock | measure and write | — | Out of scope (real time) |

What could not be checked:

- That the lines can be read in terminal software, the wait time of `printf`, and the time for one clock (hardware)
- The 0.5 s wait in `stdio_usb.c` is from reading the source; it was not run

## Sources

Original work. The TD4 is from 5-8 ([Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4)). The USB CDC is `pico_stdio_usb` of the Pico SDK
(`stdio_usb.h` and `stdio_usb.c`, SDK 2.2.0) and the CMake functions `pico_enable_stdio_usb` / `pico_enable_stdio_uart`. The line values were run with Verilator 5.042 on a PC.
