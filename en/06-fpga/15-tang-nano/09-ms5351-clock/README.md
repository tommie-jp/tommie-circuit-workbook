---
title: "Side note: a record of the BL616 terminal — how to enter it and how to read `pll`"
ja: 94a542a0cc3d692f2a01fa490880308278324898
---

# Side note: a record of the BL616 terminal — how to enter it and how to read `pll`

A side note to [15-9 Change the Frequency with the 20K's Clock Generator IC (MS5351) and Count It inside the FPGA](../09-ms5351-clock.md).
It is a record of commands typed on the Tang Nano 20K at hand (still with the factory LiteX) over VS Code's Serial Monitor (2026-12-15), and how to read the output.
The display here is the one before the frequency was changed. The record of changing it is in "Checking with the LEDs, the serial port and the AD3" of the exercise.

## 1. Enter from VS Code's Serial Monitor

The port is `/dev/ttyUSB1`, 115 200 bps, and Line ending is CRLF (8-3).
The signal to enter the BL616 terminal is `Ctrl+x`, `Ctrl+c`. These are not the letters `x` and `c` but one-byte control characters.

| Signal | Byte to send (hexadecimal) |
| --- | --- |
| `Ctrl+x` | `18` |
| `Ctrl+c` | `03` |

- Typing `^x` in the message box sent the 2 characters `^` and `x` to LiteX, and `Command not found` came back. **Switch the sending format to hexadecimal (hex) before sending**
- Sending `18`, `03`, `03` in a row brought up `TangNano20K />` after `^C`. Whether the second `03` is needed has not been checked
- With a newline between `18` and the rest, it stayed at `litex>` and did not enter
- Once in, switch the sending format back to text and send `help`

```text
TangNano20K />
help
shell commands list:
pll_clk
pll
pll_init
chip_id
free
memtrace
help
reboot
uart_info
choose
```

`litex>` is LiteX inside the FPGA, and `TangNano20K />` is the BL616 terminal. Tell which one you are typing to by this prompt. To go back to LiteX, type `choose uart` (according to the wiki).

## 2. Read the display of `pll`

Typing `pll` with nothing after it shows the syntax and the current settings.

```text
pll <
        Px[:mult[,num,denom]]
        Dx[@Px:div[,num,denom]]
        Ox[@Dx:rdiv[,inv]]>

Which:
        Px: P<0,1>
        Dx: D<0,1,2>
        Ox: O<0,1,2>

Curr States:
        P0: 32,0,1
        P1: 32,0,1
        [ ON]D0@P0: 29,660213,1048575
        [ ON]D1@P0: 29,660213,1048575
        [ ON]D2@P1: 29,660213,1048575
        [DIS]O0@D0: 0,0
        [DIS]O1@D1: 0,0
        [DIS]O2@D2: 0,0
```

The inside of the MS5351 has 3 stages, and what is to the right of `@` is the stage before.

| Stage | What it does | How to read the numbers |
| --- | --- | --- |
| `P0`, `P1` | **multiply** the reference frequency (PLL) | `mult,num,denom` → times mult + num/denom |
| `D0` to `D2` | **divide** the PLL frequency | `div,num,denom` → divided by div + num/denom |
| `O0` to `O2` | outputs. Can divide further and invert | `rdiv,inv`. `0,0` neither divides nor inverts |

- `D1@P0` means "D1 takes its input from P0", and `O1@D1` means "O1 takes its input from D1"
- **All 3 D stages are `[ ON]`, but all 3 O stages are `[DIS]`.** This reads as: the clocks are made inside but not put out on the pins
- `rdiv` is "the power of 2 to divide by". On hardware `1` gave one half and `2` gave one quarter

## 3. The reference is 25 MHz

Calculate with the displayed numbers as they are. The multiplier is 32, and the divider is 29 + 660213/1048575 = 29.629 629.

| If the reference is taken as | PLL | Output |
| --- | --- | --- |
| 25 MHz | 800 MHz | **27.000 000 MHz** |
| 27 MHz | 864 MHz | 29.160 001 MHz |

Only with 25 MHz does the output come to exactly 27 MHz, the same as the crystal on the board. This is unlikely to be a coincidence, so **the MS5351 reference** was estimated to be **25 MHz**.
Later the frequency was changed and counted with the circuit of the exercise, which confirmed the estimate (2026-12-15). With P = 32 and D = 32 the reading was 24.999 874 MHz, so
the reference is 25 MHz (if it were 27 MHz, the reading would be 27 MHz). The −5 ppm deviation is the difference between the errors of the 2 oscillators.

50 MHz can be made without a fraction by setting P to 32 and D to 16 (25 × 32 ÷ 16 = 50). When `pll_clk O1=50M` was typed, the terminal also chose 16 for D.

## Sources

Original work. The terminal record is from the board at hand.

- How to enter the terminal, `pll_clk` and `choose`: Sipeed's [Unbox page of the Tang Nano 20K](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/example/unbox.html). That page does not explain `pll`
