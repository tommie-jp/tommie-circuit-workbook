---
book: fpga
chapter: 11
id: 11-20
title: Checking the 6502 FPGA on a PC — a testbench on the UART pins, and synthesis
tier: 200
source: 自作 (6502 の RTL は 11-7 と同じ cpu_65c02.v で、著作権表示を残せば商用でも使ってよい。ROM の中身はこのリポジトリに置かず、soft-fpga の harness.cpp から読み出して使う)
board: —
device: FPGA
ja: b0b8d9fc63d5ac0a2d53d77660a058d82e960c45
---

# 11-20 Checking the 6502 FPGA on a PC — a testbench on the UART pins, and synthesis

> [!WARNING]
> **This exercise has not been built on hardware.** The testbench is Verilator, and synthesis, place and route and bitstream generation were run on a local PC.
> Programming, interaction over USB serial and measurement with the AD3 were not done. The numbers are simulation values and tool estimates.

This exercise has no wiring diagram, Analog Discovery 3 figure or logic analyzer figure. It is checked inside the PC, so there is nothing to build
(the circuit to build and the screen figures are in 11-12).

In 11-12 we wrote Verilog that puts a 6502 core, RAM, ROM and a UART standing in for the PIA (`pia_uart`) into one FPGA.
In this exercise that Verilog is checked on a PC before programming. C++ imitates the PC-side UART, and at 27 MHz and 115 200 bps as is
it talks to wozmon and Integer BASIC one bit at a time on the pins and reports pass or fail by itself. Then synthesis and place and route are run for the FPGA of the Tang Nano 9K (GW1NR-9),
and the size and maximum frequency estimate are read. To say it first, **on the 9K the estimate does not reach 27 MHz**. To build it, use the 20K.

## Test talking over the UART pins

Make `apple1_fpga` of 11-12 the top level and run it at 27 MHz and 115 200 bps as is. The C++ side imitates the PC's UART (sender and receiver) and drives and reads the `rxd` and `txd` pins one bit at a time.

```cpp
// testbench of 11-12. Runs apple1_fpga (65C02 + RAM + ROM + UART) at 27 MHz and 115 200 bps as is,
// imitates the PC-side UART (send and receive) in this C++, and talks one bit at a time on the pins.
//   1. after reset, '\' and CR LF arrive
//   2. lower case typed comes back echoed in upper case. The program typed in prints HELLO
//   3. E000R starts Integer BASIC. PRINT 2+3 gives 5
//   4. time (in clocks) to run FOR 1000 times
//   5. clocks from sending one character to the start of the echoed character
// prints PASS or FAIL: n at the end.
#include <cstdint>
#include <cstdio>
#include <string>

#include "Vapple1_fpga.h"
#include "verilated.h"

static const double CLK_HZ = 27e6;
static const double BAUD = 115200.0;
static const double BIT = CLK_HZ / BAUD;  // 1 bit = 234.375 clocks

static Vapple1_fpga* dut;
static uint64_t      cycle = 0;
static int           errors = 0;
static std::string   screen;        // characters received from the FPGA
static long          kbd_reads = 0, dsp_writes = 0, instructions = 0;
static uint64_t      kbd_at = 0, dsp_at = 0;   // clock of the last KBD read and DSP write

// ---- PC-side receiver: watch txd and make characters ----
static int      rx_state = 0;       // 0 = waiting, 1 = receiving
static double   rx_next = 0;        // time of the next read (clocks)
static int      rx_bit = 0;
static uint8_t  rx_byte = 0;
static uint64_t rx_start_at = 0;    // clock at which the start bit of the last character began

static void pc_receive() {
    const int line = dut->txd;
    if (rx_state == 0) {
        if (line == 0) {            // start of the start bit
            rx_state = 1;
            rx_start_at = cycle;
            rx_next = cycle + BIT * 1.5;   // middle of bit0
            rx_bit = 0;
            rx_byte = 0;
        }
    } else if (cycle >= (uint64_t)rx_next) {
        if (rx_bit < 8) {
            rx_byte |= (uint8_t)(line << rx_bit);
            ++rx_bit;
            rx_next += BIT;
        } else {                    // stop bit
            if (line != 1) printf("framing error at cycle %llu\n", (unsigned long long)cycle);
            screen += (char)rx_byte;
            rx_state = 0;
        }
    }
}

// ---- PC-side sender: put a string out on rxd one bit at a time ----
static std::string tx_queue;
static double      tx_t0 = -1;      // time of the start bit of the character being sent
static uint64_t    tx_start_at = 0; // clock at which the start bit of the last character began
static uint64_t    tx_end_at = 0;   // clock at which the stop bit of the last character ended

static void pc_send() {
    if (tx_t0 < 0) {
        if (tx_queue.empty()) { dut->rxd = 1; return; }
        tx_t0 = (double)cycle;
        tx_start_at = cycle;
    }
    const int k = (int)((cycle - tx_t0) / BIT);   // which bit (0 = start, 9 = stop)
    const uint8_t c = (uint8_t)tx_queue[0];
    if (k == 0)      dut->rxd = 0;
    else if (k <= 8) dut->rxd = (c >> (k - 1)) & 1;
    else if (k == 9) dut->rxd = 1;
    else {                                         // finished sending one character
        tx_queue.erase(0, 1);
        tx_end_at = cycle;
        tx_t0 = -1;
        dut->rxd = 1;
    }
}

static void tick() {
    pc_send();
    dut->clk = 0;
    dut->eval();
    dut->clk = 1;
    dut->eval();
    ++cycle;
    if (dut->kbd_stb) { ++kbd_reads; kbd_at = cycle; }
    if (dut->dsp_stb) { ++dsp_writes; dsp_at = cycle; }
    if (dut->sync) ++instructions;
    pc_receive();
}

static void check(bool ok, const char* what) {
    printf("%s %s\n", ok ? "ok" : "NG", what);
    if (!ok) ++errors;
}

// run until want arrives from now on. Returns the clock it arrived (0 if it did not)
static uint64_t run_until(const std::string& want, uint64_t limit) {
    const size_t from = screen.size();
    for (uint64_t i = 0; i < limit; ++i) {
        tick();
        if (screen.find(want, from) != std::string::npos) return cycle;
    }
    return 0;
}

// send one line, wait for the echo, send CR and run until prompt arrives. Returns the characters received
static std::string line(const std::string& s, const std::string& prompt, uint64_t* clocks = nullptr) {
    tx_queue += s;
    while (!tx_queue.empty()) tick();
    for (int i = 0; i < 20000; ++i) tick();       // until the last echo arrives
    screen.clear();
    tx_queue += '\r';
    while (!tx_queue.empty()) tick();
    const uint64_t cr_end = tx_end_at;
    const uint64_t got = run_until(prompt, 200000000);
    if (clocks) *clocks = got ? got - cr_end : 0;
    return screen;
}

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    dut = new Vapple1_fpga;
    dut->rxd = 1;
    dut->rst = 1;
    for (int i = 0; i < 16; ++i) tick();
    dut->rst = 0;

    // 1. right after reset
    const uint64_t prompt_at = run_until("\\\r\n", 1000000);
    printf("prompt at clock %llu (%.1f us)\n", (unsigned long long)prompt_at, prompt_at / 27.0);
    check(prompt_at > 0 && screen == "\\\r\n", "reset prints '\\' CR LF on the UART");

    // 5. echo delay: send one 'a', from its start bit to the start bit of the returned 'A'
    screen.clear();
    tx_queue += "a";
    run_until("A", 100000);
    const uint64_t lag = rx_start_at - tx_start_at;
    printf("echo: 'a' start bit at %llu, 'A' start bit at %llu (+%llu clocks = %.2f us = %.2f bits)\n",
           (unsigned long long)tx_start_at, (unsigned long long)rx_start_at, (unsigned long long)lag,
           lag / 27.0, lag / BIT);
    printf("echo: KBD read at +%llu clocks, DSP write at +%llu clocks (from the start bit of 'a')\n",
           (unsigned long long)(kbd_at - tx_start_at), (unsigned long long)(dsp_at - tx_start_at));
    check(screen == "A", "lower-case 'a' comes back as 'A'");
    tx_queue += "\x1b";                           // discard the line with ESC
    run_until("\\\r\n", 1000000);

    // 2. the same program as 11-7 (typed in lower case)
    line("0300: a2 00 bd 10 03 f0 06 20 ef ff e8 d0 f5 4c 00 ff", "0300: 00\r\n");
    line("0310: c8 c5 cc cc cf 8d 00", "0310: 00\r\n");
    const std::string r = line("0300R", "\\\r\n");
    printf("--- 0300R ---\n%s-------------\n", r.c_str());
    check(r == "\r\n\r\n0300: A2HELLO\r\n\\\r\n", "0300R prints HELLO");

    // 3. Integer BASIC
    check(line("E000R", ">") == "\r\n\r\nE000: 4C\r\n>", "E000R prints '>'");
    uint64_t c = 0;
    const std::string p = line("print 2+3", ">", &c);
    printf("PRINT 2+3 -> %zu chars, %llu clocks from CR to '>'\n", p.size(), (unsigned long long)c);
    check(p == "\r\n5\r\n\r\n>", "PRINT 2+3 prints 5");

    // 4. FOR 1000 times
    line("10 FOR I=1 TO 1000", ">");
    line("20 NEXT I", ">");
    line("30 END", ">");
    uint64_t loop = 0;
    const long i0 = instructions;
    const std::string run = line("RUN", ">", &loop);
    printf("RUN (FOR 1..1000): %llu clocks = %.2f ms at 27 MHz, %ld instructions\n",
           (unsigned long long)loop, loop / 27e3, instructions - i0);
    check(run == "\r\n\r\n>", "the loop ends and returns to '>'");
    line("10 FOR I=1 TO 2000", ">");
    uint64_t loop2 = 0;
    line("RUN", ">", &loop2);
    printf("RUN (FOR 1..2000): %llu clocks, per pass %.1f clocks\n", (unsigned long long)loop2,
           (double)(loop2 - loop) / 1000.0);
    // varies by about 1 bit (234 clocks) with the phase between the start of timing (end of the CR stop bit) and the UART receive ticks
    const long d = (long)(loop2 - loop) - 1260000;
    check(d > -300 && d < 300, "one pass of FOR/NEXT is 1260 clocks (the same as 11-8)");

    printf("KBD reads %ld, DSP writes %ld, total %llu clocks\n", kbd_reads, dsp_writes,
           (unsigned long long)cycle);
    if (errors == 0) printf("PASS\n");
    else             printf("FAIL: %d\n", errors);
    dut->final();
    delete dut;
    return errors == 0 ? 0 : 1;
}
```

```bash
# bash on WSL2
H=<soft-fpga>/examples/04-6502/verilog/hoglet
verilator --lint-only -Wall lint.vlt --top-module top \
  top.v apple1_fpga.v pia_uart.v uart_tx.v uart_rx.v $H/cpu_65c02.v $H/ALU.v
verilator --cc --exe --build -j 8 -O3 -Wno-fatal -Wno-lint -Wno-style lint.vlt \
  --top-module apple1_fpga -GROM_HEX='"rom.hex"' \
  apple1_fpga.v pia_uart.v uart_tx.v uart_rx.v $H/cpu_65c02.v $H/ALU.v apple1_fpga_tb.cpp -o tb
./obj_dir/tb
```

`lint.vlt` is the setting that keeps lint from looking at the warnings of the borrowed core (kept as `sim/12-apple1-fpga.vlt`). The 4 modules you wrote give 0 warnings under `-Wall`.

```text
`verilator_config
// ignore warnings in the borrowed 65C02 core (only what you wrote is checked with -Wall)
lint_off -file "*hoglet/*"
// the core uses reset asynchronously in one place only (always @(posedge clk or posedge reset)). That notice
lint_off -rule SYNCASYNCNET
```

```text
prompt at clock 6988 (258.8 us)
ok reset prints '\' CR LF on the UART
echo: 'a' start bit at 6988, 'A' start bit at 9302 (+2314 clocks = 85.70 us = 9.87 bits)
echo: KBD read at +2291 clocks, DSP write at +2312 clocks (from the start bit of 'a')
ok lower-case 'a' comes back as 'A'
--- 0300R ---


0300: A2HELLO
\
-------------
ok 0300R prints HELLO
ok E000R prints '>'
PRINT 2+3 -> 8 chars, 31017 clocks from CR to '>'
ok PRINT 2+3 prints 5
RUN (FOR 1..1000): 1277284 clocks = 47.31 ms at 27 MHz, 385879 instructions
ok the loop ends and returns to '>'
RUN (FOR 1..2000): 2537270 clocks, per pass 1260.0 clocks
ok one pass of FOR/NEXT is 1260 clocks (the same as 11-8)
KBD reads 168, DSP writes 232, total 4683802 clocks
PASS
```

All tests are ok, `PASS` (4.68 million clocks, about 0.2 s on the local PC).

- **wozmon and BASIC ran without changing a single byte**. The same program as 11-7 printed `HELLO`, `E000R` gave `>`, and lower-case `print 2+3` gave `5`
- One pass of `FOR` is 1 260 clocks, the same as on the soft-fpga of 11-8. The CPU RTL is the same, so the clock count is the same. At 27 MHz it is 46.7 µs (calculated)
- From the CR of `PRINT 2+3` to `>` is 31 017 clocks, 13 661 clocks longer than the 17 356 clocks of 11-8. While the 8 characters for the screen are sent over the UART, the CPU waits watching bit 7 of DSP (one character is 10 bits = 2 340 clocks)
- The echo of one character takes 85.70 µs from the start bit of `a` to the start bit of `A`. Of that, 9.5 bits (82.5 µs) is the time until `uart_rx` reads the middle of the stop bit.
  From there the CPU reads KBD (84.85 µs), writes DSP in ECHO (85.63 µs), and starts sending `A` 2 clocks later

## Synthesis and place and route

```bash
# bash on WSL2
yosys -p "read_verilog top.v apple1_fpga.v pia_uart.v uart_tx.v uart_rx.v cpu_65c02.v ALU.v; \
  rename ALU alu6502; chtype -map ALU alu6502 cpu_65c02; \
  synth_gowin -top top -json apple1.json; stat"
nextpnr-himbaechel --json apple1.json --write apple1_pnr.json --device GW1NR-LV9QN88PC6/I5 \
  --vopt family=GW1N-9C --vopt cst=apple1.cst --freq 27
gowin_pack -d GW1N-9C -o apple1.fs apple1_pnr.json
```

- **The core's module name `ALU` is the same as the Gowin primitive cell `ALU` (carry logic)**. Passed to `synth_gowin` as it is, it stops with "two definitions of `ALU`".
  After reading, rename the core's module with `rename`, change the instantiation inside `cpu_65c02` with `chtype`, and then synthesise
- Put `rom.hex` where yosys is run (`top.v` reads it with `ROM_HEX("rom.hex")`)

Counted with Yosys 0.70+16 and nextpnr-himbaechel 0.11.1-179 of the OSS CAD Suite.

| Kind | Count | Share of the GW1NR-9 |
| --- | --- | --- |
| LUT (nextpnr LUT4) | 1 443 | 17 % of 8 640 |
| Flip-flops (DFF) | 219 | 3 % of 6 480 |
| Carry logic (ALU) | 120 | 1 % |
| Block RAM (BSRAM) | 8 (RAM 4, ROM 4) | 31 % of 26 |
| Distributed RAM (RAM16SDP4) | 2 (the core's A, X, Y, S) | under 1 % |
| I/O (IOB) | 6 | 8 % of 71 |

| `--seed` | Maximum frequency (after place and route) | At 27 MHz |
| --- | --- | --- |
| not given | 24.52 MHz | **FAIL** |
| 1 | 22.58 MHz | **FAIL** |
| 2 | 23.86 MHz | **FAIL** |
| 3 | 25.31 MHz | **FAIL** |

- **None of the 4 runs reaches 27 MHz.** With `--seed` 4 to 60 every run was FAIL too, and the best was 26.57 MHz. Even if it runs when programmed into a 9K, nothing guarantees that it always will
- The slowest path runs from the reset flip-flop through the adder inside the core to the carry register `CO` (40.78 ns with no `--seed`, of which routing is 18.42 ns). One clock at 27 MHz is 37.04 ns
- On the 20K (a faster speed grade) the same circuit reaches 45.9 to 48.9 MHz, a margin of 70 % over 27 MHz (11-12). To run it on the 9K, make a clock slower than the estimate (20 MHz, for example) with a PLL or a divider and change the UART divider counts too (not tried in this exercise)
- The earlier nextpnr (0.11.1-63) reported PASS at 33 to 43 MHz. It did not count the delay of small LUTs; the circuit has not changed (9-3)
- Making the 8 KB RAM 32 KB (`RAM_AW` = 15) gave 20 block RAMs and a maximum frequency of 25.26 MHz (one run with no `--seed`, FAIL)
- On FAIL, nextpnr prints an `ERROR` line and ends with exit code 1. `apple1_pnr.json` is still written, so you can go on to `gowin_pack`
- The 6502 core alone uses most of the LUTs. Even so it is under 20 % of the GW1NR-9, so there is room to add other circuits (7-segment, VGA and so on) beside it

To program it, `openFPGALoader -b tangnano9k apple1.fs` (8-4). This exercise checked as far as producing the `.fs`. Programming not done.
The wrapper and constraint file for the Tang Nano 20K and the 20K synthesis and place and route results are in "Building it on the Tang Nano 20K" of 11-12.

## Values to check

Simulation values and tool estimates. Not measured on hardware.

| Item | Value | Where it came from |
| --- | --- | --- |
| Testbench | 7 items ok, `PASS` | UART test |
| From reset until `\` CR LF arrives | 6 988 clocks = 258.8 µs | UART test |
| Echo of one character (start bit to start bit) | 2 314 clocks = 85.70 µs | UART test |
| One pass of `FOR` | 1 260 clocks = 46.7 µs | UART test (same as 11-8) |
| From the CR of `PRINT 2+3` to `>` | 31 017 clocks | UART test |
| `RUN` of `FOR` 1000 times (CR to `>`) | 1 277 284 clocks = 47.3 ms | UART test |
| The same 1000 passes on a real Apple-1 (1.023 MHz) | 1.24 s | 11-8 |
| Maximum frequency (place and route estimate) | 22.6-25.3 MHz (does not reach 27 MHz) | nextpnr (4 runs) |
| LUTs, FFs, block RAM | 1 443, 219, 8 | nextpnr |

## Verification by simulation

The files of the text were run with Verilator 5.042, Yosys 0.70+16, and nextpnr-himbaechel 0.11.1-179.
The files are the same as the Verilog of 11-12: `sim/12-apple1-fpga*.v`, `sim/12-apple1-fpga.cst`, `sim/12-apple1-fpga.vlt` (`lint.vlt`) and `sim/12-apple1-fpga-tb.cpp`.
The core is `cpu_65c02.v` and `ALU.v` of the submodule `verilog/hoglet` (03951de) of soft-fpga f89a885.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| UART test (`tb`) | 7 items ok, PASS | same (0.16 s) | Agrees |
| From reset to `\`, echo delay | 6 988 clocks, 2 314 clocks (KBD +2 291, DSP +2 312) | same | Agrees |
| One pass of `FOR` | 1 260 clocks | (2 537 270 − 1 277 284) ÷ 1000 = 1 259.99 | Agrees (±1 bit of variation from the phase at the start of timing) |
| Synthesis (Yosys 0.70+16) | (as in the table) | LUT1 259, LUT2 204, LUT3 372, LUT4 472, MUX2_LUT5-8 370, 146, 64, 28, ALU 90, FF 207, SP 8, RAM16SDP4 2 (nextpnr counts FF as 219 and ALU as 120) | Supplement |
| Place and route (`--freq 27`) | 22.6-25.3 MHz (FAIL), LUT4 1 443, DFF 219, ALU 120, BSRAM 8, IOB 6 | 24.52, 22.58, 23.86, 25.31 MHz, all FAIL | Agrees |
| With reset left as combinational logic | 24.87 MHz (11-12) | 24.87 MHz (no `--seed`, FAIL) | Agrees |
| 32 KB RAM | BSRAM 20, 25.26 MHz (FAIL) | same | Agrees |
| `gowin_pack` | `.fs` is produced | produced (programming not done) | Agrees |

Not checked: programming the hardware, interaction over USB serial, the actual delays inside the FPGA.

## Sources

- Original work. The origin and terms of the 6502 RTL are in 11-7 (`cpu_65c02.v` of hoglet67/verilog-6502). The origin and handling of the Woz Monitor and Integer BASIC are in 11-7 and 11-8
- Numbers of LUTs, flip-flops and block RAM of the GW1NR-9: nextpnr-himbaechel's `Device utilisation` and Sipeed's [Tang Nano 9K page](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
- How to type it (`--device`, `--vopt family`): the README of [Apicula](https://github.com/YosysHQ/apicula) (8-4)
