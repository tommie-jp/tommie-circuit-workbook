---
title: "Side note: reading Sipeed's examples — what each Tang Nano 9K and 20K example does, and their Verilog compared with this book's"
ja: b5012503ce3d114315745e431db79557ae2c6850
---

# Side note: reading Sipeed's examples — what each Tang Nano 9K and 20K example does, and their Verilog compared with this book's

A side note to [8-2 Recommended FPGA boards](../02-recommended-boards.md). It is not an exercise, so it does not appear in the contents or the progress table.

Sipeed publishes one repository of examples for each board.

- [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example) ("the 9K examples" below)
- [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) ("the 20K examples" below)

Most of the examples come with an already synthesized file (`.fs`), so you can quickly try whether the parts of a newly arrived board work.
This page lists what each example does and which exercise of this book covers it in detail, and compares the Verilog of three of them: LED, WS2812 and UART.

> [!WARNING]
> **The examples have not been programmed into real hardware.** The "What it does" column is read from the READMEs and the sources. The numbers in sections 3 to 5 come from simulation on a PC.

The links to the sources are pinned to the version that was read (the commits of 2024-04-08 for the 9K and 2026-07-08 for the 20K).

> [!CAUTION]
> **Some places in the example sources cause trouble if you take them as a model as they are.** Look at these four before copying.
>
> - **`ws2812` of the 20K**: it is set for 1 LED but sends 48 bits (enough for 2). It sends the least significant bit first, so the first color is green 240, not blue 15 (section 4)
> - **`uart` of the 20K**: the characters are miscounted, so a `00` gets in at the head of the greeting every time (section 5)
> - **`led` of the 20K**: the blink interval is 1 clock longer than 0.5 s (section 3)
> - **`spi_lcd` of the 9K**: the short waits meant for simulation appear to be on the side used for synthesis. This is only read from the source, not checked by running it (section 6)

## 1. Program a ready-made `.fs` and try it

The only tool you need is openFPGALoader, installed in step 2 of 8-3. Gowin EDA is not needed.

```bash
# bash on WSL2
git clone https://github.com/sipeed/TangNano-20K-example
cd TangNano-20K-example
openFPGALoader -b tangnano20k led/blink_leds/blink_leds.fs
```

For the 9K, change the repository to `TangNano-9K-example`, the board name to `tangnano9k` and the file to `led/9K_LED_project.fs`.

- This command writes to the SRAM, so **switching the power off brings back the previous circuit** ([8-12](../12-sram-vs-flash.md)). The factory LiteX of the 20K is not erased either
- Do not write a 9K `.fs` to the 20K or a 20K `.fs` to the 9K. The FPGAs are different
- Both READMEs say that programming fails while a serial terminal is open. Close the terminal before programming
- Whether the `.fs` files were made from the current sources has not been checked. If the behavior differs from the source, compare it with one you synthesize yourself

## 2. What each example does

### Examples found for both boards

| Example | What it does | What you need | Exercise that covers it |
| --- | --- | --- | --- |
| `led` ([9K](https://github.com/sipeed/TangNano-9K-example/tree/c3b795799f23de91982be52db4273a8eea100cdb/led), [20K](https://github.com/sipeed/TangNano-20K-example/tree/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/led)) | the LEDs on the board. On the 9K they light one after another. The 20K has 3 versions: 1 LED blinking, 6 LEDs blinking, and one after another (only this last one, `flow_led`, has no `.fs`) | the board only | [8-4](../04-blink-flow.md), [8-25](../25-port-to-9k.md) |
| `uart` ([9K](https://github.com/sipeed/TangNano-9K-example/tree/c3b795799f23de91982be52db4273a8eea100cdb/uart), [20K](https://github.com/sipeed/TangNano-20K-example/tree/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/uart)) | sends a greeting every second and, while it waits, returns the characters that arrive. 115 200 bps | a terminal on the PC | [7-1](../../07-serial/01-uart-tx.md), [8-26](../26-usb-uart.md) |
| `hdmi` ([9K](https://github.com/sipeed/TangNano-9K-example/tree/c3b795799f23de91982be52db4273a8eea100cdb/hdmi), [20K](https://github.com/sipeed/TangNano-20K-example/tree/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/hdmi)) | a 640 × 480 test picture on the 9K. The 20K outputs 1280 × 720, and button S2 changes the picture | an HDMI monitor | [8-19](../19-hdmi.md), [15-4](../../15-tang-nano/04-framebuffer-hdmi.md) |
| RGB LCD ([`lcd_4.3`](https://github.com/sipeed/TangNano-9K-example/tree/c3b795799f23de91982be52db4273a8eea100cdb/lcd_4.3) and [`lcd_led`](https://github.com/sipeed/TangNano-9K-example/tree/c3b795799f23de91982be52db4273a8eea100cdb/lcd_led) for the 9K, [`rgb_lcd`](https://github.com/sipeed/TangNano-20K-example/tree/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/rgb_lcd) for the 20K) | color bars and the like. There are versions for 480 × 272 and 800 × 480 (the 800 × 480 folder of the 20K is named `lcd_800_400`) | a 40-pin RGB LCD | [15-5](../../15-tang-nano/05-rgb-lcd.md) |
| PicoRV32 ([`picotiny`](https://github.com/sipeed/TangNano-9K-example/tree/c3b795799f23de91982be52db4273a8eea100cdb/picotiny) for the 9K, [`picorv32`](https://github.com/sipeed/TangNano-20K-example/tree/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/picorv32) for the 20K) | a RISC-V CPU prints characters on the UART. The 9K also shows them on HDMI | a terminal on the PC (and an HDMI monitor for the 9K) | 11-17 (planned only) |

### Examples for one board only

| Example | What it does | What you need | Exercise that covers it |
| --- | --- | --- | --- |
| [`spi_lcd`](https://github.com/sipeed/TangNano-9K-example/tree/c3b795799f23de91982be52db4273a8eea100cdb/spi_lcd) of the 9K | 3 color bars on a 1.14-inch (240 × 135) SPI LCD | an LCD of the same type | 15-12 (planned only). SPI is in [7-4](../../07-serial/04-spi-master.md) |
| [`ws2812`](https://github.com/sipeed/TangNano-20K-example/tree/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/ws2812) of the 20K | the RGB LED on the board changes color every 0.1 s | the board only | [15-1](../../15-tang-nano/01-ws2812-onboard.md) |
| [`audio`](https://github.com/sipeed/TangNano-20K-example/tree/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/audio) of the 20K | a sine-wave tone from the amplifier on the board. The README says it is "a little loud" | a speaker | [15-10](../../15-tang-nano/10-i2s-audio.md) |
| [`litex`](https://github.com/sipeed/TangNano-20K-example/tree/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/litex) of the 20K | the LiteX terminal | a terminal on the PC | [8-27](../27-litex-soc.md) |
| [`linux`](https://github.com/sipeed/TangNano-20K-example/tree/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/linux) of the 20K | Linux on RISC-V (Linux-on-LiteX-VexRiscv) | a terminal on the PC | nothing identical. [Chapter 13](../../13-linux/) runs a different core on a PC |
| [`nestang`](https://github.com/sipeed/TangNano-20K-example/tree/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/nestang) of the 20K | a Famicom-compatible game console | an HDMI monitor, a TF card and a controller | none (introduced in [the side note on the wiki](../02-tang-nano-wiki/README.md)) |

For a first try, the order `led` → `uart` → `ws2812` (20K) is a good one. All of them need only the board and a PC.

## 3. Blinking an LED — the 1 clock at the end of the count

Every example counts 0.5 s of the 27 MHz clock and then switches the LED. How the end of the count is written changes the interval by 1 clock.

| Source | How it counts | Interval between LED changes |
| --- | --- | --- |
| [`blink_led.v`](https://github.com/sipeed/TangNano-20K-example/blob/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/led/blink_led/src/blink_led.v#L9-L18) of the 20K | counts up to 13 500 000 and returns to 0 at the next clock | 13 500 001 clocks |
| [`LED.v`](https://github.com/sipeed/TangNano-9K-example/blob/c3b795799f23de91982be52db4273a8eea100cdb/led/src/LED.v#L9-L25) of the 9K | counts up to 13 499 999 and returns to 0 | 13 500 000 clocks |
| `blink` of this book ([2-7](../../02-sequential/07-blink-1hz.md)) | same as the 9K example | 13 500 000 clocks |

Counting from 0 to N gives N + 1 states. To get exactly N clocks, return at N − 1.
For a blink you watch by eye, an error of 0.07 ppm does not show. The shorter the period you divide down to, as in a clock or a baud rate, the more it matters.

The other difference is the reset. `led` of the 20K has no reset input and starts from the initial values written in the declarations (`= 'd0`).
`led` of the 9K is reset by button S1 (pin 4, 0 when pressed).

## 4. WS2812 — calculating the waits, and the order of sending

[`ws2812.v`](https://github.com/sipeed/TangNano-20K-example/blob/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/ws2812/src/ws2812.v) of the 20K calculates the number of clocks to wait from a time (µs) and the clock frequency ([lines 11 to 15](https://github.com/sipeed/TangNano-20K-example/blob/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/ws2812/src/ws2812.v#L11-L15)).
`ws2812_tx` of this book ([7-12](../../07-serial/12-ws2812.md)) takes the number of clocks directly as parameters.

| Bit time | 20K example | `ws2812_tx` of this book |
| --- | --- | --- |
| sending a 1 (high time + low time) | 23 + 12 clocks (0.852 + 0.444 µs) | 22 + 12 clocks (0.815 + 0.444 µs) |
| sending a 0 (high time + low time) | 11 + 24 clocks (0.407 + 0.889 µs) | 11 + 23 clocks (0.407 + 0.852 µs) |
| length of 1 bit | 35 clocks | 34 clocks |

The formulas in the example contain decimals (0.85, 0.40), so the limits come out as 21.95 and 9.8. The circuit compares "wait while less than this", so the real length is hard to read from the formula alone. Running it and counting is quicker.
The low time is 1 clock longer because between bits the circuit passes through a state that picks the next bit (`DATA_SEND`).

Running it showed two things that are easy to miss by reading alone.

- **It is set for 1 LED but sends 48 bits.** One LED takes 24 bits. Even when `WS2812_NUM` (counted from 0) is 0,
  [the end condition](https://github.com/sipeed/TangNano-20K-example/blob/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/ws2812/src/ws2812.v#L48) is `data_send > WS2812_NUM`, so the 24 bits are sent twice.
  A WS2812 takes its own 24 bits and passes the rest on to the next LED, so on a board with 1 LED this does no harm. When you chain LEDs, one extra LED lights
- **It sends the least significant bit first.** [`WS2812_data[bit_send]`](https://github.com/sipeed/TangNano-20K-example/blob/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/ws2812/src/ws2812.v#L66) reads from bit 0. A WS2812 receives green, red and blue in that order, most significant bit first.
  The first value, `24'b1111`, arrives not as blue 15 but as **green 240**. This book sends the most significant bit first, so a value arranged as `{g, r, b}` becomes the color as it is

The brightness differs too. 15-1 of this book keeps each color to 31 or less (about 1/8 of full scale). The example goes up to 240, so do not look straight at it from close by.

## 5. UART — a wrong character count lets a 0x00 in

The transmitter module (`uart_tx.v`) is the same for the 9K and the 20K. 27 MHz ÷ 115 200 = 234.375 is rounded down, so 1 bit is 234 clocks. This is the same length as the transmitter of this book (8-26).

The top level, [`uart_top.v`](https://github.com/sipeed/TangNano-20K-example/blob/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/uart/src/uart_top.v), puts the characters to send in one long signal and cuts out 1 byte at a time from the top. The length is counted by hand and written in `DATA_NUM` ([lines 91 to 94](https://github.com/sipeed/TangNano-20K-example/blob/e23949a0a77381b94960cbc4e97a7c5e5ba8d222/uart/src/uart_top.v#L91-L94)).
Running the 20K example (`example_1`) gave this output.

```text
00 e4 bd a0 e5 a5 bd 20 54 61 6e 67 20 4e 61 6e 6f 20 32 30 4b 0d 0a
```

The characters are two Chinese characters ("hello", 6 bytes), " Tang Nano 20K" and a line break, 22 bytes in all, but `DATA_NUM` is 23. The missing 1 byte is filled with 0 at the head, so **the example sends `00` first every time**.
A terminal often shows nothing for it. Display the data in hexadecimal to see it.

- The greeting of the 9K example also still says "20K". Both boards print `Tang Nano 20K`, so it cannot be used to tell the boards apart
- Received characters are returned only during the 1 s wait. An echo that always answers is in 8-26
- The reset button is S1 on the 20K (pin 88, 1 when pressed) and S2 on the 9K (pin 3, 0 when pressed). The 20K example inverts it inside, so that the rest has the same form as the 9K. This is the same method as in 8-25

## 6. Using the examples in your own design

- **The constraint files (`.cst`) are a model for the pin numbers.** The numbers in this book were checked against them too ([8-5](../05-constraints.md)). The `.cst` files of the 20K were still being corrected in July 2026, so look at the newest version
- **If Gowin EDA gives the error `PR2017`**, turn on the setting that uses that dedicated pin as an ordinary IO (README of the 9K examples)
- **There is no license for the repositories as a whole.** It differs from folder to folder: `nestang` is GPL v3, and the SVO inside `hdmi` of the 9K has its permission text at the head of the sources. Avoid copying the code of an example that says nothing into something you publish. This side note does not copy code either, and points to the lines with links
- **The switch between the waits in `spi_lcd` looks reversed.** In [`ifdef MODELTECH`](https://github.com/sipeed/TangNano-9K-example/blob/c3b795799f23de91982be52db4273a8eea100cdb/spi_lcd/src/top.v#L104-L118), the long values such as 100 ms are on the side for the simulator,
  and the short values such as 27 clocks (1 µs), commented as speeding up the simulation, are on the side used for synthesis. If you synthesize this source and the LCD shows nothing, suspect this place first

## Verification by simulation

The numbers in sections 3 to 5 were obtained by running the unmodified example sources with the testbenches in [this folder](../../../../06-fpga/08-fpga-board/02-tang-nano-examples/) (Verilator 5.053, 2026-12-15).
The example sources give many warnings, so options such as `-Wno-fatal` let the run go on in spite of them.

```bash
# bash on WSL2 (in the folder of this side note, 06-fpga/08-fpga-board/02-tang-nano-examples)
EX=~/TangNano-20K-example      # where you cloned the examples
OPT="--binary --timing -Wno-fatal -Wno-lint -Wno-style --top-module tb"
verilator $OPT -Mdir /tmp/ex-led  led-tb.v    $EX/led/blink_led/src/blink_led.v && /tmp/ex-led/Vtb
verilator $OPT -Mdir /tmp/ex-ws   ws2812-tb.v $EX/ws2812/src/ws2812.v           && /tmp/ex-ws/Vtb
verilator $OPT -Mdir /tmp/ex-uart uart-tb.v   $EX/uart/src/uart_*.v             && /tmp/ex-uart/Vtb
```

| Testbench | Result |
| --- | --- |
| `led-tb.v` | LED interval 13 500 001 clocks |
| `ws2812-tb.v` | 48 bits. A 1 is 23 + 12 clocks and a 0 is 11 + 24 clocks. The first 4 bits are 1 |
| `uart-tb.v` | 23 bytes. The first is `00` |

The 13 500 000 clocks of the 9K `LED.v` were counted with another testbench (Icarus Verilog).

## Sources

The text and the testbenches are original work. No code, figures or photos of the examples were copied.

- List of examples, behavior and cautions: the READMEs and sources of Sipeed's [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example/tree/c3b795799f23de91982be52db4273a8eea100cdb) and [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example/tree/e23949a0a77381b94960cbc4e97a7c5e5ba8d222) (read on 2026-12-15)
- Numbers on this book's side: 2-7, 7-12, 8-26, 15-1
