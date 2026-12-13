---
book: fpga
chapter: 8
id: 8-2
title: Recommended FPGA boards — compared by size, features, price and amount of information
tier: 50
source: 自作 (値は各社・各店・Sipeed・Digilent・Lattice の公開ページ。調べた日は 2026-10-05)
board: —
device: FPGA
ja: 352b8ad22a84306fe7a32ebea6490c5a5cb8877a
---

# 8-2 Recommended FPGA boards — compared by size, features, price and amount of information

This exercise compares the boards for Chapter 8. The figures and procedures in this book are written for the **Sipeed Tang Nano 9K**.
Other boards work too if you change the pin assignment (8-5) and the clock frequency.

It has no wiring diagram, no Analog Discovery 3 and no `logic` figure (**an exercise that is not built**. No signal is measured either).

All values were checked on **2026-10-05**. Prices move, so look at "how many times a Pico 2".
A Pico 2 is 990 yen at Akizuki (tax included, product code 129604).

## Size and what is on the board

**Manufacturers count LUTs differently**: Gowin and Lattice use the 4-input LUT4,
AMD (Xilinx) Artix-7 uses the 6-input LUT6, and one LUT6 holds more logic.

| Board | FPGA and size | On the board |
| --- | --- | --- |
| Sipeed Tang Nano 9K (the standard of this book) | Gowin GW1NR-9. LUT4 8,640, FF 6,480, block RAM 468 kbit, PLL 2 | 27 MHz oscillator, 6 LEDs, 2 buttons, HDMI, 32 Mbit SPI flash, 64 Mbit PSRAM, TF card, built-in USB-JTAG and UART |
| Sipeed Tang Nano 20K | Gowin GW2AR-18. LUT4 20,736, FF 15,552, block RAM 828 kbit | 64 Mbit SDRAM, HDMI, 6 LEDs and 1 RGB LED, 2 buttons, TF card, 64 Mbit flash |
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

## Why this book picks the Tang Nano 9K

1. **Price**: 3.8 times a Pico 2. A small extra cost on top of the Pico 2 of Chapters 4–7
2. **Size**: counters, a UART and a small CPU like TD4 fit (measured in 8-8)
3. **Open tools**: Yosys and nextpnr (Apicula) carry it from synthesis to programming
4. **Link to the origin of TD4**: [simpleTD4](https://github.com/asfdrwe/simpleTD4), the origin of Soft-FPGA-TD4,
   gives in its README the steps to run it on the first Tang Nano (GW1N-1). It is the same Gowin, so the Verilog goes on unchanged (8-22)

Drawback: **BANK3 (IO79–IO86 in the right column) is 1.8 V**, and the other pins are 3.3 V. 5 V is not allowed (0-3, 8-5).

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
