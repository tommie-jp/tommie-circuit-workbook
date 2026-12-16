---
title: "Side note: testing the board with the factory LiteX terminal — `mem_list`, `mem_test`, `mem_speed`"
ja: b876f0701efa5b53dde6c698da8750a656adf509
---

# Side note: testing the board with the factory LiteX terminal — `mem_list`, `mem_test`, `mem_speed`

A side note to [8-3 When the Tang Nano 20K arrives](../03-tang-nano-20k-first-test.md). It is not an exercise, so it does not appear in the contents or the progress table.

How to open the terminal is in "Example: opening the factory LiteX terminal with VS Code's Serial Monitor" in step 3 of 8-3.

The factory LiteX BIOS has commands that write memory and read it back as a test, and commands that measure its speed.
Before you program your own circuit, you can check here that the FPGA, the SDRAM in its package and the USB serial work together.
All the output below was obtained by typing on a 20K in its factory state (2026-12-12).

## 1. See what is on board

```text
litex> ident
Ident: LiteX SoC on Tang Nano 20K 2023-03-13 17:09:34
litex> mem_list
Available memory regions:
ROM       0x00000000 0x20000
SRAM      0x10000000 0x2000
MAIN_RAM  0x40000000 0x800000
CSR       0xf0000000 0x10000
```

| Region | Address | Size | Contents |
| --- | --- | --- | --- |
| ROM | `0x00000000` | 128 KiB | the BIOS program |
| SRAM | `0x10000000` | 8 KiB | block RAM inside the FPGA. The BIOS uses it for variables and the stack |
| MAIN_RAM | `0x40000000` | 8 MiB | the SDRAM in the package (64 Mbit) |
| CSR | `0xf0000000` | 64 KiB | registers for the LEDs, UART, timer and so on |

- The date in `ident` is the day this LiteX circuit was built. It may differ with the time the board was shipped
- **Run the tests on MAIN_RAM (`0x40000000`).** Writing the SRAM with `mem_test` destroys the variables and the stack of the BIOS, and the terminal stops (a note in the LiteX source). If it stops, replug USB

## 2. Write and read back — `mem_test` and `sdram_test`

Typing a command without arguments shows its usage.

```text
litex> mem_test
mem_test <addr> [<maxsize>]
```

It writes a pseudo-random sequence to `<maxsize>` bytes from `<addr>`, reads it back and compares. Always give the size (the size used when it is omitted differs between LiteX versions).

```text
litex> mem_test 0x40000000 0x100000
Memtest at 0x40000000 (1.0MiB)...
  Write: 0x40000000-0x40100000 1.0MiB
   Read: 0x40000000-0x40100000 1.0MiB
Memtest OK
```

- The `Write:` and `Read:` lines are rewritten in place as the test proceeds (every 128 KiB). The text above is what they show at the end
- If the last line is `Memtest OK`, all is well. If any of the data lines, the address lines or the contents do not match, lines such as `memtest_data error @ …` and the error counts (`bus errors`, `addr errors`, `data errors`) appear, and the last line is `Memtest KO`
- `sdram_test` is a shortcut that tests 1/32 of the size of MAIN_RAM from its start (256 KiB for 8 MiB) in the same way

```text
litex> sdram_test
Memtest at 0x40000000 (256.0KiB)...
  Write: 0x40000000-0x40040000 256.0KiB
   Read: 0x40000000-0x40040000 256.0KiB
Memtest OK
```

- **The factory BIOS's `sdram_test` does not accept a size.** In the current LiteX you can choose the size with `sdram_test [size]`, but typing `sdram_test 0x800000` here still printed `Memtest at 0x40000000 (256.0KiB)...` and tested only 256 KiB (with no error)
- To test all 8 MiB of the SDRAM, give `mem_test` the size. Here it finished in about 9 seconds (until the BIOS prompt came back)

```text
litex> mem_test 0x40000000 0x800000
Memtest at 0x40000000 (8.0MiB)...
  Write: 0x40000000-0x40800000 8.0MiB
   Read: 0x40000000-0x40800000 8.0MiB
Memtest OK
```

## 3. Measure the speed — `mem_speed`

```text
litex> mem_speed
mem_speed <addr> <size> [<readonly>] [<random>]
```

Setting `<readonly>` to `1` only reads, and setting `<random>` to `1` reads and writes scattered addresses instead of going in order.

| Command typed | What it measures | Write | Read |
| --- | --- | --- | --- |
| `mem_speed 0x40000000 0x100000` | 1 MiB of SDRAM, in order | 12.9 MiB/s | 16.1 MiB/s |
| `mem_speed 0x40000000 0x100000 1` | the same place, read only | — | 16.1 MiB/s |
| `mem_speed 0x40000000 0x100000 0 1` | the same place, at scattered addresses | 12.9 MiB/s | 67.3 KiB/s |
| `mem_speed 0x10000000 0x1000 1` | 4 KiB of SRAM, read only | — | 20.8 MiB/s |

```text
litex> mem_speed 0x40000000 0x100000
Memspeed at 0x40000000 (Sequential, 1.0MiB)...
  Write speed: 12.9MiB/s
   Read speed: 16.1MiB/s
```

- This is the speed of a loop run by the BIOS's CPU (a small RISC-V that reads and writes one word at a time), not the limit of the SDRAM itself. It is no guide to the speed when your own circuit uses the SDRAM
- Reading at scattered addresses drops to about 1/250. Unlike reading in order, each read probably has to open a different place again, which takes time (the details have not been checked)
- The SRAM may be tried as long as you only read (add the `1` to make it read only)

## 4. Write and read one word at a time — `mem_write`, `mem_read`, `mem_cmp`

```text
litex> mem_write 0x40000000 0x12345678 4
litex> mem_read 0x40000000 32
Memory dump:
0x40000000  78 56 34 12 78 56 34 12 78 56 34 12 78 56 34 12  xV4.xV4.xV4.xV4.
0x40000010  ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff  ................
litex> mem_cmp 0x40000000 0x40000004 3
mem_cmp finished, same content.
```

- `mem_write <address> <value> [count] [size]` writes a 32-bit value `count` times in a row. `mem_read <address> [bytes]` shows the contents 16 bytes to a line
- The bytes appear reversed, as `78 56 34 12`, because RISC-V puts the low-order byte at the lower address (little endian)
- `mem_cmp <address 1> <address 2> <words>` compares two places. The same value was written to 4 words, so comparing them one word apart also gives a match
- `buttons` gave `Buttons value: 0x3` with nothing pressed. The value when pressed has not been looked at

## Sources

Original work.

- Usage and output of `mem_test`, `mem_speed`, `mem_write`, `mem_read`, `mem_cmp` and `sdram_test`: LiteX's [`bios/cmds/cmd_mem.c`](https://github.com/enjoy-digital/litex/blob/master/litex/soc/software/bios/cmds/cmd_mem.c), [`bios/cmds/cmd_litedram.c`](https://github.com/enjoy-digital/litex/blob/master/litex/soc/software/bios/cmds/cmd_litedram.c) and [`libbase/memtest.c`](https://github.com/enjoy-digital/litex/blob/master/litex/soc/software/libbase/memtest.c). The output was captured by typing on a factory 20K (BIOS version of 2023-03-13)
