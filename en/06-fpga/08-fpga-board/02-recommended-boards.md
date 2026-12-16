---
book: fpga
chapter: 8
id: 8-2
title: Recommended FPGA boards — compared by size, features, price and amount of information
tier: 50
source: 自作 (値は各社・各店・Sipeed・Digilent・Lattice の公開ページ。調べた日は 2026-10-05)
board: —
device: FPGA
ja: 8333554c098cdb6812e6f21b1be01fc923ef2123
---

# 8-2 Recommended FPGA boards — compared by size, features, price and amount of information

This exercise compares the boards for Chapter 8. The figures and procedures in this book are written for the **Sipeed Tang Nano 20K**.
To start cheaper, the **Tang Nano 9K** works too. Each exercise has a section "Building it with the Tang Nano 9K" (folded) with the figures and pins for the 9K.
Other boards work too if you change the pin assignment (8-5) and the clock frequency.

> [!NOTE]
> In 2026-12 this book changed its standard board from the 9K to the 20K. Every exercise has the 20K in its main figures, and the 9K in a folded section at the end.
> Only the exercises that use something found on one board alone (the PSRAM of the 9K, the SDRAM and WS2812 of the 20K, and so on) are written for that board only.

It has no wiring diagram, no Analog Discovery 3 and no `logic` figure (**an exercise that is not built**. No signal is measured either).

All values were checked on **2026-10-05**. Prices move, so look at "how many times a Pico 2".
A Pico 2 is 990 yen at Akizuki (tax included, product code 129604).

## Size and what is on the board

**Manufacturers count LUTs differently**: Gowin and Lattice use the 4-input LUT4,
AMD (Xilinx) Artix-7 uses the 6-input LUT6, and one LUT6 holds more logic.

| Board | FPGA and size | On the board |
| --- | --- | --- |
| Sipeed Tang Nano 20K (the standard of this book) | Gowin GW2AR-18. LUT4 20,736, FF 15,552, block RAM 828 kbit | 64 Mbit SDRAM, HDMI, 6 LEDs and 1 RGB LED, 2 buttons, TF card, 64 Mbit flash |
| Sipeed Tang Nano 9K | Gowin GW1NR-9. LUT4 8,640, FF 6,480, block RAM 468 kbit, PLL 2 | 27 MHz oscillator, 6 LEDs, 2 buttons, HDMI, 32 Mbit SPI flash, 64 Mbit PSRAM, TF card, built-in USB-JTAG and UART |
| Sipeed Tang Primer 25K (kit) | Gowin GW5A-25. LUT4 23,040, block RAM 1,008 kbit, PLL 6 | kit of a core board and a dock. 3 PMODs, USB-A, a 2×20 pin header for SDRAM, 2 buttons |
| Gowin RUNBER | Gowin GW1N-UV4. LUT count not verified | 12 MHz oscillator, 7-segment display, LEDs, RGB LED, DIP switches, push buttons |
| Fomu (Lattice iCE40UP5K) | iCE40UP5K. LUT 5,280 (value from the iCEBreaker page. Same chip) | 48 MHz oscillator, 2 MB flash, plugs straight into USB, 4 touch pads, 1 RGB LED. Few pins, not suited to wiring experiments |
| iCEBreaker (Lattice iCE40UP5K) | same as above. Block RAM 120 kbit + 1 Mbit | built-in programmer and USB-UART |
| Terasic DE10-Lite | Intel (Altera) MAX 10 10M50DAF484C7G. About 50 k LEs | built-in USB-Blaster, SDRAM, accelerometer, VGA, 2×20 GPIO, Arduino header. Number of switches and 7-segment digits not verified |
| Digilent Basys 3 | AMD Artix-7 XC7A35T. LUT6 20,800 (5,200 slices × 4), 33,280 logic cells, block RAM 1,800 kbit | 16 switches, 16 LEDs, 5 buttons, 4-digit 7-segment display, VGA, 4 Pmods, USB HID, USB-UART |
| Digilent Arty A7 (the item at Akizuki) | AMD Artix-7 XC7A100T. LUT count not verified | headers for Pmod, Arduino and chipKIT. Whether it has DDR3 and Ethernet not verified |

## Price

Values on the product pages, tax included (DigiKey: 24,954 yen without tax as shown on the page + 10 % = 27,449 yen).

| Board | Shop (product code) | Tax included | Times a Pico 2 |
| --- | --- | --- | --- |
| Tang Nano 9K | Akizuki Denshi Tsusho (117448) | 3,780 yen | 3.8 |
| Gowin RUNBER | Akizuki Denshi Tsusho (116723) | 4,280 yen | 4.3 |
| Fomu PVT1 | Switch Science (6380) | 5,692 yen | 5.7 |
| Tang Nano 20K | Akizuki Denshi Tsusho (130974) | 6,280 yen | 6.3 |
| Tang Primer 25K kit | Akizuki Denshi Tsusho (129610) | 6,280 yen | 6.3 |
| DE10-Lite | DigiKey (P0466) | 27,449 yen | 27.7 |
| Basys 3 | Akizuki Denshi Tsusho (108634) | 35,100 yen | 35.5 |
| Arty A7 (XC7A100T) | Akizuki Denshi Tsusho (113488) | 53,710 yen | 54.3 |
| iCEBreaker | shop in Japan not verified (abroad, 69 dollars at Crowd Supply. SparkFun's 84.95 dollars is discontinued) | not verified | not verified |

Akizuki's stock: 128 Tang Nano 9K, 71 20K, 41 Primer 25K. Switch Science's Tang Primer (older model) is sold out.
**The three Tang boards (3,780 to 6,280 yen) cost 1/4 to 1/14 of the AMD and Intel university boards.**

## Amount of information

Each was counted once, so these are **rough guides**.

- **Articles in Japanese**: `Total-Count` of the Qiita API (`/api/v2/items?query="board name"`). Zenn (cannot narrow by term) and blogs are not counted
- **GitHub repositories**: `total_count` of the search API (`search/repositories`, `board name in:name,description`). Includes unrelated items
- **Tools**: open tools from the lists in the nextpnr and Apicula READMEs, manufacturer tools (and whether free) from each company's page

| Board | Qiita articles | GitHub repositories | Yosys / nextpnr | Manufacturer tool |
| --- | --- | --- | --- | --- |
| Tang Nano 9K | 29 | 399 | supported (Apicula's list) | Gowin EDA (Standard and Education editions). The free-of-charge terms are visible only after registering, not verified |
| Tang Nano 20K | 4 | 227 | supported (same) | same |
| Tang Primer 25K | 8 | 46 | nextpnr lists the GW5A family (Arora V). Not in Apicula's board list (not verified) | same (needs Gowin EDA v1.9.9Beta-4 or later) |
| iCEBreaker | 5 (iCEstick 0) | 2,658 (iCEstick 148. Too many to be a guide) | supported (nextpnr's iCE40 is stable) | iCEcube2. Hobbyists and educators get a free license by asking Lattice |
| DE10-Lite | 10 | 739 | not in nextpnr's list | whether the free edition of Quartus covers it not verified |
| Basys 3 | 15 | 1,930 (Basys3 1,582) | nextpnr lists the Xilinx 7 series as **experimental** | Vivado WebPACK is free (Digilent's document) |
| Arty A7 | 29 | 301 | same | not verified (Vivado, same family) |

- **The boards that work with open tools as they are: Gowin (9K, 20K) and Lattice iCE40**
- The Tang Nano 9K has the most Qiita articles of the Tang boards, but only to the degree that "searching in Japanese finds something"
- The AMD and Intel university boards have the most on GitHub. But each costs 30,000 to 50,000 yen

## Why this book picks the Tang Nano 20K

1. **Size and memory**: 2.4 times the LUT4 of the 9K, and 64 Mbit of SDRAM. One board carries even the exercises that need a main memory (LiteX in 8-27, LiteEth in 16-8)
2. **The pin voltages are the same**: every header pin is 3.3 V. There is no 1.8 V bank to watch, as there is on the 9K ("Starting with the 9K" below)
3. **Open tools**: Yosys and nextpnr (Apicula) carry it from synthesis to programming
4. **Link to the origin of TD4**: [simpleTD4](https://github.com/asfdrwe/simpleTD4), the origin of Soft-FPGA-TD4,
   gives in its README the steps to run it on the first Tang Nano (GW1N-1). It is the same Gowin, so the Verilog goes on unchanged (8-22)

Drawbacks: the **price** is 6.3 times a Pico 2 and 1.7 times the 9K. The header has 40 pins, fewer than the 9K (48).
**The buttons on the board read 1 when pressed**, the opposite of the 9K (0 when pressed; table below). 5 V is not allowed (0-3, 8-5).
**"Position 03" in this book is the order counted from the end of the header** (the 01–40 printed beside the pin names in the figures; 01–48 on the 9K). It is not printed on the board and it is not an FPGA pin number, so find a pin by the name written first (`IO75`).
**Do not use IO75 (position 03).** On the board it goes straight to the boot-select (BOOT) pin of the programmer chip BL616, pulled down to GND through 10 kΩ (Sipeed schematic v3921). If IO75 is high at power-up, the BL616 may start in its download mode and the board can no longer be programmed over USB (read from the schematic, not checked on hardware). IO86 (position 28) and 38 (IO76) also reach the BL616, so the 20K circuits in this book use none of the three.
IO85 (position 04) and 37 (IO80) go to D1 and D2 of the TF card slot, and IO52 (position 21) and 22 (IO53) to the HDMI EDID lines (pulled up on the board), so these are not used either (same schematic).
**Do not use IO26 (position 11) for an input that relies on a pull-up (a switch, for example).** It is shared with the hot plug detect (HPD) line of the HDMI connector and goes to GND through 5.1 kΩ on the board (R46 in schematic v3923). The FPGA's internal pull-up can lose against it, so the pin may read 0 with nothing connected (checked on hardware on 2026-12-17: 0 when IO28 in the same bank was used as an output, 1 when it was not). It can be used as an output. Why the pull-up loses is explained in the [side note to 11-2 of the circuits book](../../../01-circuits/11-microcontrollers/02-pull-up-down/README.md) (in Japanese).

### Starting with the 9K

The 9K is 3.8 times a Pico 2, 2,500 yen cheaper than the 20K. Counters, a UART and a small CPU like TD4 fit (measured in 8-8).

- Open the section "Building it with the Tang Nano 9K" in each exercise. It has the schematic, the wiring diagram, the pin mapping and the constraint file for the 9K
- **BANK3 (IO79–IO86 in the right column) is 1.8 V**, and the other pins are 3.3 V. Do not connect 3.3 V parts to BANK3
- The exercises that need SDRAM (15-3, 8-27, 16-8) cannot be built on the 9K. The exercise on the PSRAM, which only the 9K has, is 15-2

## Sources for the Tang Nano 9K and 20K

When in doubt about a board, look at these pages first. The values and pin numbers in this book come from them too.

| Board | Official (Sipeed) | Akizuki Denshi |
| --- | --- | --- |
| Tang Nano 9K | [Sipeed Wiki: Tang Nano 9K](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html), [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example) | [Tang Nano 9K (117448)](https://akizukidenshi.com/catalog/g/g117448/) |
| Tang Nano 20K | [Sipeed Wiki: Tang Nano 20K](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html), [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) | [Tang Nano 20K (130974)](https://akizukidenshi.com/catalog/g/g130974/) |

- **Sipeed Wiki**: specifications, pinout diagrams, schematics, dimension drawings, and how to install Gowin EDA and run the examples. The English version is listed
  (change `en` in the URL to `zh` for the Chinese version). Check the pin voltages (the 1.8 V bank of the 9K) on the pinout diagram here.
  There is no Japanese version, so what is on the boards, the cautions and the troubleshooting are written up in [a side note: a guide to the Sipeed wiki](02-tang-nano-wiki/README.md)
- **TangNano-9K-example / TangNano-20K-example**: Sipeed's example repositories. They are the model for the pin numbers in the constraint files (`.cst`);
  the constraint file of 8-5 and the moves between the 9K and the 20K in 8-25 were copied from them.
  What each example does and which entry of this book covers it are in [a side note: reading Sipeed's examples](02-tang-nano-examples/README.md)
- **Akizuki Denshi product pages**: a Japanese description, the main specifications, the price with tax and the stock. The place to buy in Japan.
  The 20K page also links to the manufacturer's wiki and datasheet

> [!CAUTION]
> **The 9K and the 20K are not pin compatible.** A pin with the same number has another role
> (pin 4 is a button on the 9K and the clock on the 20K). Look at the pages for the board in your hand.
>
> **The Verilog does not go on as it is. Rewrite the pin settings (the constraint file `.cst`).**
> With the 9K `.cst` on the 20K, place and route passes but the design does not work. The steps are in 8-25.

Differences between the 9K and the 20K (the full table is in 8-25; the same design synthesized for both is compared in 15-8):

| Item | Tang Nano 9K | Tang Nano 20K |
| --- | --- | --- |
| FPGA and the name given to the tools | GW1NR-9 (`GW1NR-LV9QN88PC6/I5`) | GW2AR-18 (`GW2AR-LV18QN88C8/I7`) |
| Clock (27 MHz) | pin 52 | pin 4 |
| LEDs on the board (6, lit by 0) | pins 10, 11, 13–16 | pins 15–20 |
| Push buttons | pins 4 and 3. **0 when pressed** | pins 88 and 87. **1 when pressed** |
| USB serial (FPGA → PC, PC → FPGA) | pins 17 and 18 | pins 69 and 70 |
| Voltage of the header pins | 3.3 V, but BANK3 (IO79–IO86) is 1.8 V | all 3.3 V |
| Memory in the package | 64 Mbit PSRAM | 64 Mbit SDRAM |
| HDMI differential output | `ELVDS_OBUF` (`LVDS25E`) | `TLVDS_OBUF` (`LVDS25`) |
| Programmer chip | BL702 | BL616 |
| Header pins wired to the programmer chip | not checked | IO75 (position 03, BOOT of the BL616), IO86 (position 28), IO76 (position 38). Not used in this book |
| Header pins not used because other parts share them | pins 68–75 (HDMI). Avoid them when other pins are free | 4 (IO85), 37 (IO80) (TF card); 21 (IO52), 22 (IO53) (HDMI EDID, pulled up) |
| Header pins not used for pull-up inputs | not checked | IO26 (position 11, shared with the HDMI HPD; 5.1 kΩ to GND on the board) |

- **The buttons are the other way round**, so match the reset polarity in the top level, and change `PULL_MODE` in the `.cst` from `UP` to `DOWN` (8-25)
- **For HDMI, change the names of the parts too.** The pin settings alone stop at making the bitstream (15-8)
- **The memories are different parts.** PSRAM and SDRAM need different read and write circuits, so the PSRAM circuit of the 9K (15-2) cannot be used on the 20K (the 20K is 15-3)
- Synthesis, place and route, making the bitstream and programming change only the device name (8-25, "the four steps")

## Values to check

Check these before buying.

| What to check | Where to look | Rough guide |
| --- | --- | --- |
| pin voltage | shop's and manufacturer's specifications. Voltage of each BANK | 3.3 V (mark any 1.8 V bank) |
| programming tools | whether the open tools (Yosys, nextpnr) support it | a chip on the list |
| pin assignment | board schematic and pinout diagram | can be copied into the constraint file of 8-5 |
| available in Japan | shop's stock and tax-included price | 1 or more in stock |

## Verification by simulation (including items out of scope)

There is no Verilog. LUT and FF counts, prices and accessories are values from the manufacturers' and shops' documents and cannot be checked by simulation.

## Sources

Original work. The values were read on the following pages.

- IO75 (position 03) of the 20K and the BOOT of the BL616: Sipeed Tang Nano 20K schematic v3921 ([copy](https://iot-kmutnb.github.io/blogs/fpga/tang_nano_boards/tang_nano_20k_schematic_v1.3.pdf))
- IO85 (position 04) and 37 (IO80) of the 20K going to D1 and D2 of the TF card slot (`PIN85_SDIO_D1` and so on), and IO52 (position 21) and 22 (IO53) going to the HDMI EDID lines (`PIN52_EDID_DAT`, `PIN53_EDID_CLK`, pulled up on the board): Sipeed Tang Nano 20K schematic v3921
- IO26 (position 11) of the 20K going to the HDMI HPD through 2.2 kΩ (R47) and to GND through 5.1 kΩ (R46): page 4 of Sipeed's [Tang Nano 20K schematic v3923](https://dl.sipeed.com/TANG/Nano_20K/2_Schematic/v3923/Tang_Nano_20K_3923_Schematics.pdf)
- Prices and stock: product pages of [Akizuki Denshi Tsusho](https://akizukidenshi.com/)
  ([Tang Nano 9K](https://akizukidenshi.com/catalog/g/g117448/),
  [Tang Nano 20K](https://akizukidenshi.com/catalog/g/g130974/),
  [Tang Primer 25K kit](https://akizukidenshi.com/catalog/g/g129610/),
  [RUNBER](https://akizukidenshi.com/catalog/g/g116723/),
  [Basys 3](https://akizukidenshi.com/catalog/g/g108634/),
  [Arty A7](https://akizukidenshi.com/catalog/g/g113488/)),
  [Fomu at Switch Science](https://www.switch-science.com/products/6380),
  [DE10-Lite (P0466) at DigiKey](https://www.digikey.jp/en/products/detail/terasic-inc/P0466/6230089)
- Specifications: the wiki pages of [Sipeed Tang Nano 9K](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html),
  [Tang Nano 20K](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html) and
  [Tang Primer 25K](https://wiki.sipeed.com/hardware/en/tang/tang-primer-25k/primer-25k.html),
  [Digilent's Basys 3 document](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Basys-3_Datasheet_0525.pdf)
- Open tools: the READMEs of [nextpnr](https://github.com/YosysHQ/nextpnr) and
  [Apicula](https://github.com/YosysHQ/apicula)
- Manufacturer tools: [Lattice iCEcube2](https://www.latticesemi.com/icecube2),
  [Gowin's download page](https://www.gowinsemi.com/en/support/download_eda/)
- Article counts: [Qiita API v2](https://qiita.com/api/v2/docs), repository counts: [GitHub search API](https://docs.github.com/ja/rest/search/search)
