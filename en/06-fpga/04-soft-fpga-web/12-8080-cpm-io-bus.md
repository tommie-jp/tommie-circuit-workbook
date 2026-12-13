---
book: fpga
chapter: 4
id: 4-12
title: 8080 and CP/M — watching the I/O bus
tier: 200
source: 自作
board: —
device: WEB
ja: f9d159faaf06291b636792c7e825f0dbbde5ea48
---

# 4-12 8080 and CP/M — watching the I/O bus

This exercise has no wiring diagram and no Analog Discovery 3 figure. It runs inside the browser, so there is nothing to build.

The soft-fpga example `06-8080` runs CP/M 2.2 on the RTL of an Intel 8080.
The RTL is borrowed from vm80a (Verilog reconstructed from die photos of an 8080-compatible chip).
In this exercise you capture and draw **how an OUT instruction appears on the 8080 bus** when CP/M sends one character to the terminal.

The 6502 (4-11) places peripherals at memory addresses and outputs a character with an ordinary write.
The 8080 has dedicated I/O instructions, `OUT` and `IN`, and an "I/O cycle" separate from memory appears on the bus.
The 8080 tells which cycle is memory and which is I/O with one byte (the status) it puts on the data bus at the head of each cycle.

## From one character to the terminal

The path when the CP/M CCP outputs the `A` of the prompt `A>`.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/04-soft-fpga-web/plantuml/12-8080-cpm-io-bus.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"

participant "CCP / BDOS\n(8080 machine code)" as B
participant "BIOS\nCONOUT" as BIOS
participant "vm80a\n+ cpm_top.v" as CPU
participant "harness.cpp" as H
participant "terminal\n(xterm.js)" as X

B -> BIOS : CALL F20C (C = 'A')
BIOS -> BIOS : JMP CONOUT\nMOV A,C
BIOS -> CPU : OUT 01h
CPU -> H : io_req, io_wr\nio_addr = 01, io_dout = 41
H -> H : handle_io() pushes it\nonto the output queue
H -> X : get_display_char()
BIOS -> B : RET
@enduml
```

</details>

- The BIOS entry is a jump table of 3-byte entries starting at `F200`. The 5th (`F20C`) is CONOUT
- CONOUT is only 3 instructions. `sw/cpm/bios/bios.asm` of soft-fpga is written for z80asm, so the spelling is Z80, but it uses only instructions the 8080 also has

```text
CONOUT:
    ld  a, c              ; 8080 MOV A,C   (character into A)
    out (PORT_CONOUT), a  ; 8080 OUT 01h   (output A to port 01)
    ret                   ; 8080 RET
```

- `io_req` and `io_wr` are not pins of the 8080. They are 1-clock pulses that `cpm_top.v` makes from `WR_N` and the status, and the harness watches them to call the port handling
- In the browser, the harness runs inside a Web Worker (`web/sim-worker.js`)

## The status byte

On the first T state of each machine cycle (T1, `SYNC` = 1), the 8080 puts the status on the data bus.
The bit meanings follow Intel's 8080A data sheet. soft-fpga shows it in the `status` lane.

| Bit | D7 | D6 | D5 | D4 | D3 | D2 | D1 | D0 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Name | MEMR | INP | M1 | OUT | HLTA | STACK | WO̅ | INTA |

| Cycle | status | Bits set |
| --- | --- | --- |
| instruction fetch (M1) | A2 | MEMR, M1, WO̅ |
| memory read | 82 | MEMR, WO̅ |
| output to I/O (OUT) | 10 | OUT only (WO̅ = 0 for a write) |
| input from I/O (IN) | 42 | INP, WO̅ |
| stack write | 04 | STACK only |
| stack read | 86 | MEMR, STACK, WO̅ |
| memory write | 00 | none |

Every value in the table was seen by running this exercise and 4-14.

## C++ — booting CP/M and catching the OUT

`examples/06-8080/cxx/harness.cpp` of soft-fpga is used as it is; only `main` is written.
It boots CP/M, and when it finds the `io_req` of the first `A` (the prompt) after the BIOS sign-on, it prints the ring buffer around it.
One sample of the ring buffer is 7 words: Word0 holds the bus signals and the T-state number, Word1 the address, Word3 the data bus, and Word4 the status (the table at the head of `harness.cpp`).

```cpp
// Observation program that uses the harness.cpp of 06-8080 as it is.
//   probe8080 out  <path to 06-8080>  : boots CP/M and prints around the OUT 01h that outputs the 'A' of the prompt "A>"
//   probe8080 count <hex bytes...>    : runs machine code placed from 0000 and counts the T states of each instruction
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <string>
#include <vector>

extern "C" {
int       sim_init(const char* bios, const char* cpm, const char* dsk);
void      step();
int       get_display_char();
uint32_t* get_ring_ptr();
uint32_t  get_head();
int       get_ring_words();
void      sim_poke(uint16_t addr, uint8_t val);
uint8_t   sim_read_byte(uint16_t addr);
}

static const uint32_t MASK = 4096 - 1;  // RING_SIZE (cpm_const.h)
static uint32_t word(uint32_t h, int k) { return get_ring_ptr()[(h & MASK) * get_ring_words() + k]; }
static uint32_t last() { return get_head() - 1; }

static void print_sample(uint32_t h, uint32_t origin) {
    const uint32_t w0 = word(h, 0), w1 = word(h, 1), w3 = word(h, 3), w4 = word(h, 4);
    printf("%3d T%u SYNC=%u DBIN=%u WR_N=%u io_req=%u status=%02X addr=%04X dbus=%02X\n",
           (int)(h - origin), (w0 >> 26) & 63, (w0 >> 9) & 1, (w0 >> 8) & 1, (w0 >> 10) & 1,
           (w0 >> 24) & 1, w4 & 0xFF, w1 & 0xFFFF, (w3 >> 24) & 0xFF);
}

static int run_out(const std::string& dir) {
    if (sim_init((dir + "/sw/cpm/bios/bios.bin").c_str(), (dir + "/rom/cpm22.bin").c_str(),
                 (dir + "/sw/cpm/disks/cpm22.dsk").c_str()))
        return 1;
    std::string out;
    for (long i = 0; i < 20000000; ++i) {
        step();
        for (int ch; (ch = get_display_char()) >= 0;) out += (char)ch;
        const uint32_t w0 = word(last(), 0);
        const bool out_req = ((w0 >> 24) & 3) == 3;  // io_req and io_wr
        // the first 'A' after the BIOS sign-on (line 2) is the prompt
        if (out_req && (w0 & 0xFF) == 0x01 && ((w0 >> 16) & 0xFF) == 'A' &&
            out.find("tommie.jp") != std::string::npos) {
            for (int k = 0; k < 3; ++k) step();
            const uint32_t end = get_head(), origin = end - 22;
            for (uint32_t h = origin; h < end; ++h) print_sample(h, origin);
            return 0;
        }
    }
    return 1;
}

static int run_count(const std::vector<uint8_t>& prog) {
    sim_init(nullptr, nullptr, nullptr);
    for (size_t i = 0; i < prog.size(); ++i) sim_poke((uint16_t)i, prog[i]);
    bool prev_sync = false;
    long m1_at = -1;
    uint16_t m1_addr = 0;
    std::string cycles;  // list of the status of each machine cycle
    for (long i = 0; i < 4000; ++i) {
        step();
        const uint32_t h = last();
        const bool sync = (word(h, 0) >> 9) & 1;
        if (sync && !prev_sync) {  // rising edge of SYNC = start of a machine cycle
            const uint8_t status = word(h, 4) & 0xFF;
            const uint16_t addr = word(h, 1) & 0xFFFF;
            if (status & 0x20) {  // M1 (instruction fetch)
                if (m1_at >= 0)
                    printf("%04X op=%02X T=%ld status=%s\n", m1_addr, sim_read_byte(m1_addr),
                           (i - m1_at) / 2, cycles.c_str());  // 1 T = 2 steps
                if (m1_at >= 0 && addr == 0) break;             // stop when back at 0000
                m1_at = i; m1_addr = addr; cycles.clear();
            }
            char b[4];
            snprintf(b, sizeof b, "%s%02X", cycles.empty() ? "" : ",", status);
            cycles += b;
        }
        prev_sync = sync;
    }
    printf("RAM 0080=%02X 0081=%02X\n", sim_read_byte(0x0080), sim_read_byte(0x0081));
    return 0;
}

int main(int argc, char** argv) {
    const std::string mode = argc > 1 ? argv[1] : "";
    if (mode == "out" && argc > 2) return run_out(argv[2]);
    if (mode == "count") {
        std::vector<uint8_t> prog;
        for (int i = 2; i < argc; ++i) prog.push_back((uint8_t)strtol(argv[i], nullptr, 16));
        return run_count(prog);
    }
    fprintf(stderr, "usage: probe8080 out <dir> | probe8080 count <hex bytes...>\n");
    return 2;
}
```

- The `count` mode is used in 4-14. This exercise uses only `out`
- One `step()` is one period of the soft-fpga `clk`. vm80a runs on `f1` and `f2`, which split `clk` in two, so **1 T state is 2 `step()` calls**

## Procedure

### Watching in the browser

1. Open [06-8080](https://tommie-jp.github.io/soft-fpga/06-8080/). Wait until the sign-on and `A>` appear in the terminal
2. Open **⚙ Trigger**, set the type to **On I/O**, enter `01` in `addr/port` and `40` in `post`, and press **Set**
3. Click the terminal and type one character, `A`. The trigger fires on the OUT 01h with which the CCP returns that character to the terminal (echo), and the run stops
4. Add `pin_SYNC` `pin_DBIN` `pin_WR_N` `status` `addr` with the signal tabs of the Logic Analyzer, set the zoom to 32x and press **⊙Trig**
5. The M-CYC band at the top reads OUT → MEM RD → IO OUT. Inside the IO OUT band, `pin_WR_N` goes low for 1 T, with `port` = 01 and `data` = 41

### Counting on the PC

Get soft-fpga (0-2) and add the RTL submodule.
Make the CP/M BIOS and CCP+BDOS by following `scripts/setup-cpm22.sh` of soft-fpga
(the BIOS with `make -C examples/06-8080/sw/cpm`; the CCP+BDOS is the 5632 bytes placed at `examples/06-8080/rom/cpm22.bin`).

```bash
# bash on WSL2
git submodule update --init examples/06-8080/verilog/vm80a
make -C examples/06-8080/sw/cpm
```

Save the C++ above as `examples/06-8080/probe8080.cpp`, add the following to the end of `examples/06-8080/CMakeLists.txt` and build (for the experiment; do not commit it).

```cmake
add_executable(probe8080 cxx/harness.cpp probe8080.cpp)
target_compile_features(probe8080 PRIVATE cxx_std_17)
verilate(probe8080 PREFIX Vcpm_top
    SOURCES ${CMAKE_CURRENT_SOURCE_DIR}/verilog/cpm_top.v ${CMAKE_CURRENT_SOURCE_DIR}/verilog/vm80a/org/rtl/vm80a.v
    TOP_MODULE cpm_top VERILATOR_ARGS -Wno-WIDTHEXPAND -Wno-WIDTHTRUNC -Wno-UNOPTFLAT)
```

```bash
# bash on WSL2
cd examples/06-8080
cmake -S . -B build && cmake --build build --target probe8080
./build/probe8080 out $PWD
```

## What the screen should show

The 22 samples (11 T states) captured on the PC are drawn with the `logic` fence. The scale assumes 1 T = 1 ms, and `CLK` is the soft-fpga `clk` (2 periods per T).
`T` is the number of the T state within the machine cycle, the same as the `t_state` lane of soft-fpga.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/04-soft-fpga-web/logic/12-8080-cpm-io-bus.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 OUT 01h takes 10 T, WR_N low 1 T in I/O
device: generic
window: 11ms
signals:
  CLK: dio0 clock 2kHz
  SYNC: dio1 edges 0s=1 1ms=0 4ms=1 5ms=0 7ms=1 8ms=0 10ms=1
  DBIN: dio2 edges 0s=0 1ms=1 2ms=0 5ms=1 6ms=0
  WR_N: dio3 edges 0s=1 8.5ms=0 9.5ms=1
  IO_REQ: dio4 edges 0s=0 9ms=1 9.5ms=0
  TS: dio5..dio7 counter on CLK rising sequence 1 1 2 2 3 3 4 4 1 1 2 2 3 3 1 1 2 2 3 3 1 1
  D: dio8..dio15 counter on CLK rising sequence 0x0A 0x0A 0xD3 0xD3 0x0A 0x0A 0x0A 0x0A 0x0A 0x0A 0x01 0x01 0x0A 0x0A 0x0A 0x0A 0x41 0x41 0x41 0x41 0x41 0x41
buses:
  T: TS2..TS0 dec
  dbus: D7..D0 hex
cursors: [1.5ms, 9.25ms]
trigger: IO_REQ rising at 9ms
```

</details>

| Time (ms) | Machine cycle | status | addr | What happens |
| --- | --- | --- | --- | --- |
| 0–4 | M1 (4 T) | A2 | F29B | fetches the OUT opcode. At X1 (1.5 ms), DBIN = 1 and dbus = D3 |
| 4–7 | M2 (3 T) | 82 | F29C | reads the port number 01 from memory (dbus = 01 at 5–6 ms) |
| 7–10 | M3 (3 T) | 10 | 0101 | the I/O cycle. The same port number 01 appears on both the upper and lower 8 bits of the address bus. At X2 (9.25 ms), WR_N = 0, io_req = 1, dbus = 41 (`A`) |
| 10– | next M1 | A2 | F29D | fetch of RET |

### How to read it

- **The rising edge of SYNC is the head of a machine cycle.** OUT is 3 machine cycles, 10 T in total, the same as the 10 T for OUT in the data sheet
- **In the I/O cycle, the port number also appears on the upper half of the address bus** (addr = 0101). This is the rule of the 8080 I/O cycle (Intel data sheet)
- **`WR_N` goes low for only 1 T** (8.5–9.5 ms, 2 periods of `clk`). During this time the peripheral takes the 41 on dbus
- `IO_REQ` is a half-T pulse made by `cpm_top.v`; it rises only once, on the `clk` after `WR_N` goes low. The real 8080 has no such signal, and peripherals make it themselves from the OUT bit of the status and `WR_N`
- Where dbus reads `0A`, the harness is only holding the value of the previous OUT (newline 0A). Read only the values while DBIN = 1 or WR_N = 0

## Values to check

06-8080 of soft-fpga (`f979b96`) was built for the PC with Verilator 5.042, and CP/M was booted and captured.
In the browser, the public [06-8080](https://tommie-jp.github.io/soft-fpga/06-8080/) (version shown on the screen Ver.1.0.1, 2026/10/11) was opened in Playwright's Chromium (headless) and stopped with the procedure above.

| Where to look | Value | Kind |
| --- | --- | --- |
| Length of OUT 01h | 10 T (4 + 3 + 3), status A2 → 82 → 10 | checked by running it (PC and browser) |
| Address in the I/O cycle | 0101 | checked by running it (PC and browser) |
| Length of `WR_N` at 0 | 1 T (2 periods of `clk`) | checked by running it (PC and browser) |
| Data output | 41 (`A`) | checked by running it (PC and browser) |
| Length of `io_req` at 1 | 1 period of `clk` (half a T) | checked by running it (PC) |
| Length of one CONOUT character (jump table → end of RET) | JMP 10 + MOV 5 + OUT 10 + RET 10 = 35 T | each instruction checked by running it. The sum is a calculated value |
| `step()` calls from CP/M boot to outputting `A` | 624,941 | checked by running it (PC) |

- The CONOUT address F29A (the OUT opcode at F29B) is the same on the PC and in the browser. The BIOS sign-on string differs by one character between the PC (`… Linux`) and the browser (`… WASM`) (`SIGNON_LINUX` and `SIGNON_WASM` in `sw/cpm/Makefile`), but `bios.asm` puts this string at the end of the BIOS, so the addresses of the routines before it do not change between builds
- In the earlier BIOS, where the sign-on came right after BOOT (the browser up to Ver.1.0.0), the OUT opcode was at F2E8 on the PC and F2E7 in the browser, off by 1. If you see this address on the browser screen, you are running that version (reloading the browser gives 1.0.1)
- The number of `step()` calls changes by a few hundred with the address of DIR_BUF in the BIOS. When BDOS forms "DIR_BUF + entry position" (`ADD L` → `RNC` → `INR H`), whether a carry out of the low byte happens depends on the address. With the BIOS before the sign-on moved to the end (DIR_BUF = F3BE), it was 625,409
- If the 8080 ran at 2 MHz, 1 T would be 0.5 µs and OUT 01h 5 µs (calculated value). The speed of soft-fpga is measured in 3-16

## Verification by simulation (including items out of scope)

In `examples/06-8080` of soft-fpga ac6b663, the submodule `verilog/vm80a` (ad04fd7) was fetched, the BIOS (`make -C examples/06-8080/sw/cpm`) and
the CCP+BDOS (`cpm22.bin` made with the same steps as `scripts/setup-cpm22.sh`; MD5 `62239bb0…` matched) were prepared, and it was built for the PC with Verilator 5.042.
The C++ of the text was run as it is as `probe8080 out` (`sim/12-8080-cpm-io-bus-probe.cpp`). The browser screen (Trigger settings, M-CYC band) was not run.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| T numbers of the 22 samples | 1 1 2 2 3 3 4 4 / 1 1 2 2 3 3 / 1 1 2 2 3 3 / 1 1 | the same | Agrees |
| status and addr of the machine cycles | M1 A2 (F29B), M2 82 (F29C), M3 10 (0101) | the same | Agrees |
| edges of SYNC and DBIN | SYNC at 0, 4, 7, 10 ms; DBIN at 1–2 ms and 5–6 ms | the same | Agrees |
| length of `WR_N` low | 8.5–9.5 ms (1 T) | 2 samples, 17–18 (1 T) | Agrees |
| `io_req` | half a T at 9 ms | only sample 18 | Agrees |
| dbus (`0A`, D3, 01, 41) | the D sequence of Fig. 1 | all samples match | Agrees |
| length of OUT 01h | 10 T (4 + 3 + 3) | the same | Agrees |
| `step()` calls before outputting `A` | 624,941 | 624,941 | Agrees |
| each instruction (JMP 10 + MOV 5 + OUT 10 + RET 10 = 35 T) | calculated value | the T of each instruction matches the run of 4-14 | Agrees |
| addresses matching the browser build, the off-by-1 of Ver.1.0.0, Trigger operation | as in the text | needs a browser | Out of scope |
| 5 µs on real hardware at 2 MHz | calculated value | only the calculation 1 T = 0.5 µs × 10 T | Agrees (calculation) |

## Sources

Original work. The example and the RTL are `examples/06-8080` of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga)
(the RTL is the submodule `verilog/vm80a` = [1801BM1/vm80a](https://github.com/1801BM1/vm80a)).
The BIOS is `sw/cpm/bios/bios.asm` of the same repository, the I/O pulses are in `verilog/cpm_top.v`, and the ring buffer layout is in `cxx/harness.cpp`.
The status bits and the T-state counts of the instructions are from Intel's 8080A data sheet and the Intel 8080 Microcomputer Systems User's Manual (1975).
How to use the screen: `docs/06-8080/25-デバッグパネル-使い方.md` of soft-fpga. The status values: `docs/06-8080/59-8080-ステータスバイトとバスアーキテクチャ比較.md`.
