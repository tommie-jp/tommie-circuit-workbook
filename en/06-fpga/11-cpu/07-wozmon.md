---
book: fpga
chapter: 11
id: 11-7
title: Reading the 6502 — running the Apple-I wozmon
tier: 200
source: 自作 (6502 の RTL は Arlet Ottens の verilog-6502 に David Banks・Ed Spittles が 65C02 の命令を足した cpu_65c02.v。著作権表示を残せば商用でも使ってよい。Woz Monitor は Steve Wozniak が 1976 年に Apple-1 のために書いた 256 バイトのプログラムで、像は soft-fpga の harness.cpp にある物を使い、この題には写さない)
board: —
device: WEB
ja: 5fb2ac7751acd9518fbe013106cf7d113a0171ef
---

# 11-7 Reading the 6502 — running the Apple-I wozmon

This exercise has no wiring diagram and no Analog Discovery 3 figure. It runs inside a browser and a PC, and there is nothing to build.

> [!NOTE]
> The numbers in this exercise were taken by building 04-6502 of soft-fpga on a PC with a testbench that reports its own pass or fail (`sim/07-wozmon-tb.cpp`).
> The browser version ([04-6502](https://tommie-jp.github.io/soft-fpga/04-6502/)) was checked only as far as `\` appearing in the terminal when it opens.
> Typing in and running were checked on the PC only.

4-11 counted how many clocks the 6502 RTL takes per instruction and what it puts on the bus.
This exercise goes one level up and reads, from the bus of the same RTL, **how the 256-byte program Woz Monitor (wozmon) handles the keyboard and the screen**.
wozmon is the monitor Steve Wozniak wrote for the Apple-1 in 1976. At power-up it prints `\`, and it views, writes and runs memory in hex.
The Integer BASIC of 11-8 is also started from this wozmon with `E000R`.

## Apple-I memory map

`harness.cpp` of soft-fpga makes the Apple-I memory with one 64 KB array.
Seen from the 6502, it is laid out as follows.

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/plantuml/07-wozmon.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 The 6502 RTL, and the memory and PIA that harness.cpp makes

rectangle "cpu_65c02.v\n(RTL)" as CPU #E6F4EA
rectangle "$0000-$CFFF\nRAM" as RAM #FFF8E1
rectangle "$D010-$D013\nthe 4 PIA addresses\n(KBD, KBDCR, DSP, DSPCR)" as PIA #FFF8E1
rectangle "$E000-$EFFF\nInteger BASIC" as BASIC #FFF8E1
rectangle "$FF00-$FFFF\nWoz Monitor" as WOZ #FFF8E1
rectangle "Terminal\n(xterm.js or the PC screen)" as TERM

CPU --> RAM : AB, DO, WE
CPU --> PIA
CPU --> BASIC
CPU --> WOZ
PIA --> TERM : characters written to DSP
TERM --> PIA : typed characters (made uppercase)
@enduml
```

</details>

- The RAM is larger than on a real Apple-I (4 KB or 8 KB). `harness.cpp` makes all of $0000–$CFFF RAM
- The **PIA** (Peripheral Interface Adapter, the Motorola 6820) is the IC that connects the keyboard and screen circuits on the real machine.
  `harness.cpp` imitates only its 4 addresses
- The two ROMs are in `harness.cpp` as C arrays. This exercise does not copy the ROM bytes; it only reads values that appear on the bus

wozmon and BASIC use the 4 PIA addresses as follows (from the memory map page, number 52 of `docs/04-6502` of soft-fpga (in Japanese), and the bus values taken below).

| Address | Name | Read | Write |
| --- | --- | --- | --- |
| $D010 | KBD | the typed character, with the top bit 1 | (not used) |
| $D011 | KBDCR | bit 7 = 1 means a character is there. Reading KBD returns it to 0 | a setting is written once at start |
| $D012 | DSP | bit 7 = 1 means the screen is busy taking a character | writing a character with the top bit 1 puts it on the screen |
| $D013 | DSPCR | (not used) | a setting is written once at start |

Apple-I characters are ASCII with the top bit set to 1. `\` (ASCII $5C) becomes $DC and CR ($0D) becomes $8D.

## What wozmon does

wozmon can be read as 4 main parts. The names follow the memory map page, number 52 of `docs/04-6502` of soft-fpga (in Japanese; from the listing printed in the Apple-1 Operation Manual).

| Part | Address | What it does |
| --- | --- | --- |
| RESET | $FF00 | the entry the reset vector ($FFFC, $FFFD) points to. Writes the PIA settings, prints `\` and waits for a line |
| Read a line | (continuation of RESET) | keeps reading KBDCR, waiting for a character. Echoes each character to the screen with ECHO and stores them in the input buffer from $0200 up to CR |
| Parse the line | (same) | reads hex numbers and `.` `:` `R` from the left. `XXXX` shows one byte, `XXXX.YYYY` shows a range, `XXXX: BB BB …` writes, `XXXXR` runs |
| ECHO | $FFEF | writes the character in A to DSP. Waits until bit 7 of DSP is 0 before writing |

From here, two of these, **waiting for a character** and **printing a character (ECHO)**, are looked at on the RTL bus.

## Testbench — talking to wozmon from C++

`examples/04-6502/cxx/harness.cpp` of soft-fpga is used as it is, and only `main` is written (built the same way as 4-11).
The harness puts a typed character into KBD with `send_key()` and returns characters written to DSP with `get_display_char()`.
One `step()` is one clock of the 6502.

```cpp
// testbench of 11-7. Uses examples/04-6502/cxx/harness.cpp of soft-fpga as it is,
// runs Woz Monitor (wozmon) on the 6502 RTL, and checks the following by itself.
//   1. the '\' prompt appears after reset (at which clock)
//   2. while waiting for a key, how often it reads $D011 (KBDCR), in clocks
//   3. what it writes to $D012 (DSP) when printing '\'
//   4. a program typed in by hand runs and prints HELLO
// prints PASS or FAIL: n at the end.
#include <cstdint>
#include <cstdio>
#include <string>
#include <vector>

extern "C" {
void      sim_init();
void      step();
void      send_key(uint8_t ch);
int       get_display_char();
uint32_t  get_cycles();
uint32_t* get_ring_ptr();
uint32_t  get_head();
int       get_ring_size();
}

static int         errors = 0;
static std::string screen;  // characters printed to the terminal (0x7F is dropped)

static void check(bool ok, const char* what) {
    printf("%s %s\n", ok ? "ok" : "NG", what);
    if (!ok) ++errors;
}

// advance n clocks and add printed characters to screen
static void run(long n) {
    for (long i = 0; i < n; ++i) {
        step();
        for (int ch; (ch = get_display_char()) >= 0;)
            if (ch != 0x7F) screen += (char)ch;
    }
}

// run until want appears in screen. Returns the clock count when it appeared (-1 if it did not)
static long run_until(const std::string& want, long limit) {
    const size_t from = screen.size();
    for (long i = 0; i < limit; ++i) {
        run(1);
        if (screen.find(want, from) != std::string::npos) return (long)get_cycles();
    }
    return -1;
}

static void type(const std::string& s) {
    for (char c : s) send_key((uint8_t)c);
}

// Word0 (AB, DB, WE, SYNC) of the last n samples in the ring buffer
static std::vector<uint32_t> last_samples(int n) {
    const uint32_t* ring = get_ring_ptr();
    const uint32_t  mask = (uint32_t)get_ring_size() - 1;
    std::vector<uint32_t> v;
    for (int k = n; k >= 1; --k) v.push_back(ring[((get_head() - k) & mask) * 2]);
    return v;
}

int main() {
    sim_init();

    // 1. the '\' prompt
    const long prompt_at = run_until("\\\n", 100000);
    printf("prompt '\\' at cycle %ld\n", prompt_at);
    check(prompt_at > 0, "wozmon prints '\\' and a new line after reset");

    // 3. find the clock that printed '\': WE = 1 and addr = $D012
    sim_init();
    screen.clear();
    long dsp_write_cycle = -1;
    uint8_t dsp_data = 0;
    for (long i = 0; i < 1000 && dsp_write_cycle < 0; ++i) {
        run(1);
        const uint32_t w = last_samples(1)[0];
        const uint8_t  data = (w >> 16) & 0xFF;
        if (((w >> 24) & 1) && (w & 0xFFFF) == 0xD012 && (data & 0x80)) {
            dsp_write_cycle = (long)get_cycles();
            dsp_data = data;
        }
    }
    printf("first write to $D012 with bit7=1: cycle %ld data=%02X\n", dsp_write_cycle, dsp_data);
    run(4);
    printf("around the write (addr data we sync):");
    for (uint32_t w : last_samples(14))
        printf(" %04X/%02X%s%s", w & 0xFFFF, (w >> 16) & 0xFF, ((w >> 24) & 1) ? "W" : "", ((w >> 25) & 1) ? "*" : "");
    printf("\n");
    check(dsp_data == 0xDC, "the prompt is written to $D012 as $DC ('\\' + $80)");

    // 2. the key wait loop: interval between reads of $D011 in the last 21 clocks
    run(5000);
    const std::vector<uint32_t> s = last_samples(21);
    std::vector<int> at;
    for (int i = 0; i < (int)s.size(); ++i)
        if ((s[i] & 0xFFFF) == 0xD011 && !((s[i] >> 24) & 1)) at.push_back(i);
    printf("wait loop (21 clocks):");
    for (uint32_t w : s) printf(" %04X/%02X%s", w & 0xFFFF, (w >> 16) & 0xFF, ((w >> 25) & 1) ? "*" : "");
    printf("\n");
    bool every7 = at.size() >= 2;
    for (size_t k = 1; k < at.size(); ++k) every7 = every7 && (at[k] - at[k - 1] == 7);
    printf("reads of $D011: %zu, interval %d clocks\n", at.size(), at.size() >= 2 ? at[1] - at[0] : -1);
    check(every7, "the wait loop reads $D011 every 7 clocks (LDA abs 4 + BPL taken 3)");

    // 4. type in a program and run it
    //   0300: LDX #0 / LDA $0310,X / BEQ +6 / JSR $FFEF (ECHO) / INX / BNE -11 / JMP $FF00
    //   0310: "HELLO" and CR (Apple-I characters with the top bit 1) and 0
    type("0300: A2 00 BD 10 03 F0 06 20 EF FF E8 D0 F5 4C 00 FF\r");
    run(300000);
    type("0310: C8 C5 CC CC CF 8D 00\r");
    run(300000);
    printf("--- store ---\n%s-------------\n", screen.c_str());
    // a ':' line prints the address and its current contents (00) once before writing
    check(screen.find("4C 00 FF\n\n0300: 00\n") != std::string::npos &&
              screen.find("8D 00\n\n0310: 00\n") != std::string::npos,
          "store lines are echoed and show the old byte (00)");

    screen.clear();
    type("0300.0316\r");
    run(300000);
    printf("--- dump ---\n%s------------\n", screen.c_str());
    check(screen == "0300.0316\n\n0300: A2 00 BD 10 03 F0 06 20"
                    "\n0308: EF FF E8 D0 F5 4C 00 FF\n0310: C8 C5 CC CC CF 8D 00\n",
          "the dump shows the same 23 bytes");

    screen.clear();
    type("0300R");
    run(300000);
    type("\r");
    const long cr_at = (long)get_cycles();
    const long h_at = run_until("H", 200000);
    const long done_at = run_until("\\\n", 200000);
    run(1000);
    printf("--- run ---\n%s-----------\n", screen.c_str());
    printf("CR typed at cycle %ld, 'H' at %ld (+%ld), back to '\\' at %ld (+%ld)\n", cr_at, h_at,
           h_at - cr_at, done_at, done_at - cr_at);
    check(screen == "0300R\n\n0300: A2HELLO\n\\\n", "0300R prints \"0300: A2\", HELLO and '\\'");

    if (errors == 0) printf("PASS\n");
    else             printf("FAIL: %d\n", errors);
    return errors == 0 ? 0 : 1;
}
```

- `0x7F` is dropped because RESET first writes $7F to DSP. On the real machine, a write to $D012 while bit 2 of DSPCR is 0 sets the PIA direction register and is not a character (wozmon then writes $A7 to DSPCR).
  `harness.cpp` before 2026-10-17 returned this as a character too. The current version looks at DSPCR and drops it; dropping it here lets the testbench pass with either version
- The typed program is 23 bytes. It prints the characters from `$0310` one by one with ECHO ($FFEF), stops at 0 and returns to the wozmon entry ($FF00).
  The ECHO address is the fixed entry that Apple-1 programs use to print a character

| Address | Bytes | Instruction | What it does |
| --- | --- | --- | --- |
| $0300 | A2 00 | `LDX #$00` | X to 0 |
| $0302 | BD 10 03 | `LDA $0310,X` | read the X-th character |
| $0305 | F0 06 | `BEQ $030D` | end if 0 |
| $0307 | 20 EF FF | `JSR $FFEF` | print one character with ECHO |
| $030A | E8 | `INX` | next character |
| $030B | D0 F5 | `BNE $0302` | back |
| $030D | 4C 00 FF | `JMP $FF00` | back to wozmon (`\` appears) |
| $0310 | C8 C5 CC CC CF 8D 00 | (characters) | `HELLO`, CR, 0 |

## Procedure

### In the browser

1. Open [04-6502](https://tommie-jp.github.io/soft-fpga/04-6502/). `\` appears in the terminal
2. Click the terminal, type `0300: A2 00 BD 10 03 F0 06 20 EF FF E8 D0 F5 4C 00 FF` and press Enter
3. Type `0310: C8 C5 CC CC CF 8D 00` and press Enter
4. Type `0300.0316` and press Enter. The 23 bytes you typed appear 8 bytes per line
5. Type `0300R` and press Enter. `HELLO` appears after `0300: A2` and it returns to `\`
6. Press **Pause** and find, in `addr` and `data` of the Logic Analyzer, the sequence that reads `$D011` every 7 clocks (Fig. 3 below)

### On a PC

Get soft-fpga (0-2) and fetch the RTL submodule (as in 4-11).
Save the C++ above as `07-wozmon-tb.cpp` and build it with the harness.

```bash
# bash on WSL2
git submodule update --init examples/04-6502/verilog/hoglet
SRC=examples/04-6502
verilator --cc --exe --build -j 8 --top-module apple1_top --prefix Vapple1_top \
  -Wno-CASEX -Wno-CASEINCOMPLETE -Wno-WIDTHEXPAND -Wno-WIDTHTRUNC -Wno-CASEOVERLAP \
  $SRC/verilog/apple1_top.v $SRC/verilog/hoglet/cpu_65c02.v $SRC/verilog/hoglet/ALU.v \
  $SRC/cxx/harness.cpp 07-wozmon-tb.cpp -o tb07
./obj_dir/tb07
```

```text
prompt '\' at cycle 79
ok wozmon prints '\' and a new line after reset
first write to $D012 with bit7=1: cycle 54 data=DC
around the write (addr data we sync): FFEF/FF FFF0/2C* FFF1/12 D012/D0 FFF2/00 FFF3/30* FFF4/FB FFF5/8D* FFF6/12 D012/DCW FFF7/00 FFF8/60* 01FB/00 01FC/00
ok the prompt is written to $D012 as $DC ('\' + $80)
wait loop (21 clocks): FF2D/10* FF2E/FB FF29/AD FF2A/AD* FF2B/11 D011/D0 FF2C/00 FF2D/10* FF2E/FB FF29/AD FF2A/AD* FF2B/11 D011/D0 FF2C/00 FF2D/10* FF2E/FB FF29/AD FF2A/AD* FF2B/11 D011/D0 FF2C/00
reads of $D011: 3, interval 7 clocks
ok the wait loop reads $D011 every 7 clocks (LDA abs 4 + BPL taken 3)
--- store ---
\
0300: A2 00 BD 10 03 F0 06 20 EF FF E8 D0 F5 4C 00 FF

0300: 00
0310: C8 C5 CC CC CF 8D 00

0310: 00
-------------
ok store lines are echoed and show the old byte (00)
--- dump ---
0300.0316

0300: A2 00 BD 10 03 F0 06 20
0308: EF FF E8 D0 F5 4C 00 FF
0310: C8 C5 CC CC CF 8D 00
------------
ok the dump shows the same 23 bytes
--- run ---
0300R

0300: A2HELLO
\
-----------
CR typed at cycle 1205058, 'H' at 1205973 (+915), back to '\' at 1206233 (+1175)
ok 0300R prints "0300: A2", HELLO and '\'
PASS
```

- A new line in the terminal is one character (`harness.cpp` turns CR into LF)
- A `XXXX: …` line **prints the current contents of that address once** before writing (`0300: 00`). Check the contents after writing with `0300.0316`
- `0300R` prints `0300: A2` (the contents of that address) before jumping. That is why `HELLO` follows on the same line
- The number of clocks from the start of the run to `H` varies by a few clocks with the phase at which the key is read (912 and 915 in two local runs)

## Expected Logic screen

The bus taken on the PC is drawn with the `logic` fence. As in 4-11, one clock is put at 1 ms on a nominal scale.
Only the low 8 bits of the address form the bus, and the `PIA` lane is 1 only for clocks whose upper byte is $D0 (the PIA addresses; in other clocks the upper byte is $FF or $01). sync is 1 in the clock in which the opcode reaches the CPU ("How to read" in 4-11).

### ECHO writes `\`

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/logic/07-wozmon-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 ECHO checks DSP is free, then writes $DC
device: generic
window: 14ms
signals:
  CLK: dio0 clock 1kHz
  SYNC: dio1 edges 0s=0 1ms=1 2ms=0 5ms=1 6ms=0 7ms=1 8ms=0 11ms=1 12ms=0
  WE: dio2 edges 0s=0 9ms=1 10ms=0
  PIA: dio3 edges 0s=0 3ms=1 4ms=0 9ms=1 10ms=0
  A: dio4..dio11 counter on CLK rising sequence 0xEF 0xF0 0xF1 0x12 0xF2 0xF3 0xF4 0xF5 0xF6 0x12 0xF7 0xF8 0xFB 0xFC
  D: dio12..dio19 counter on CLK rising sequence 0xFF 0x2C 0x12 0xD0 0x00 0x30 0xFB 0x8D 0x12 0xDC 0x00 0x60 0x00 0x00
buses:
  addr: A7..A0 hex
  data: D7..D0 hex
cursors: [4.5ms, 9.5ms]
trigger: WE rising at 9ms
```

</details>

| Time (ms) | addr | data | What it is doing |
| --- | --- | --- | --- |
| 1–4 | $FFF0, $FFF1, $D012, $FFF2 | 2C → 12 → D0 → **00** | `BIT $D012` (4 clocks). Reads DSP, and its contents 00 arrive in the next clock (X1, 4.5 ms) |
| 5–6 | $FFF3, $FFF4 | 30 → FB | `BMI` (2 clocks). Bit 7 is 0, so it does not branch |
| 7–10 | $FFF5, $FFF6, **$D012**, $FFF7 | 8D → 12 → **DC** | `STA $D012` (4 clocks). At X2 (9.5 ms) WE = 1 and $DC (`\`) is written |
| 11– | $FFF8, $01FB, $01FC | 60 → … | `RTS`. Reads the return address from the stack |

### Waiting for a key

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/logic/07-wozmon-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 Reading $D011 every 7 clocks until a key
device: generic
window: 14ms
signals:
  CLK: dio0 clock 1kHz
  SYNC: dio1 edges 0s=0 1ms=1 2ms=0 5ms=1 6ms=0 8ms=1 9ms=0 12ms=1 13ms=0
  PIA: dio3 edges 0s=0 3ms=1 4ms=0 10ms=1 11ms=0
  A: dio4..dio11 counter on CLK rising sequence 0x29 0x2A 0x2B 0x11 0x2C 0x2D 0x2E 0x29 0x2A 0x2B 0x11 0x2C 0x2D 0x2E
  D: dio12..dio19 counter on CLK rising sequence 0xAD 0xAD 0x11 0xD0 0x00 0x10 0xFB 0xAD 0xAD 0x11 0xD0 0x00 0x10 0xFB
buses:
  addr: A7..A0 hex
  data: D7..D0 hex
cursors: [3.5ms, 10.5ms]
trigger: SYNC rising at 1ms
```

</details>

- `LDA $D011` (opcode AD) takes 4 clocks and `BPL $FF29` (opcode 10, offset −5 = FB) branches, so 3 clocks. One pass is 7 clocks
- Between X1 and X2 (7 ms) is one pass. Both are at addr = $D011, and the contents that arrive in the next clock are 00 (bit 7 is 0 = no character)
- When a character comes, bit 7 of KBDCR becomes 1, `BPL` does not branch, and it goes on to the next `LDA $D010` (KBD)

## Values to check

`examples/04-6502` of soft-fpga at f89a885 (RTL from the submodule `verilog/hoglet` at 03951de) was built on a PC with Verilator 5.042 and the testbench was run (2026-10-15).

| What to look at | Value | Kind |
| --- | --- | --- |
| From reset to writing `\` | 54 clocks (excluding the 8 reset clocks) | checked by running |
| Until the CR after `\` is written | 79 clocks | checked by running |
| Value written for `\` | $DC ($5C + $80), address $D012 | checked by running |
| One pass of the key wait | 7 clocks (`LDA abs` 4 + `BPL` taken 3) | checked by running |
| One ECHO character (BIT to STA) | 10 clocks (4 + 2 + 4) | checked by running |
| From the CR of `0300R` to `H` | 912–915 clocks | checked by running |
| 7 clocks per pass at the real 1.023 MHz | reads KBDCR every 6.84 µs | calculated value |

- The 7-clock pass goes on the whole time it waits for a key. It reads KBDCR about 146 000 times a second (at 1.023 MHz, calculated value). It waits without interrupts (polling), so the CPU does no other work while it waits for a character. Waiting with interrupts is in 11-10
- The real Apple-1 screen takes time to print a character (said to be one character per TV frame; not verified). That is why ECHO looks at bit 7 of DSP before writing.
  The DSP of `harness.cpp` always returns 0, so the `BMI` of Fig. 2 never branches. In 11-12, with a UART in its place, it returns 1 while sending, and `BMI` branches and waits

## Verification by simulation (including items out of scope)

The submodule `verilog/hoglet` (03951de) was fetched into `examples/04-6502` of soft-fpga at f89a885, and with Verilator 5.042
the C++ of the text (`sim/07-wozmon-tb.cpp`) was built with the harness and run. The result was `PASS` (all 6 items ok).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| `\` and a new line appear | 79 clocks after reset | 79 | Agrees |
| Clock and value that write `\` | clock 54, $DC to $D012 | same | Agrees |
| The 14 clocks of Fig. 2 | sequences of A and D, SYNC at 1, 5, 7, 11 ms, WE at 9 ms | same as `around the write` of the testbench | Agrees |
| The 14 clocks of Fig. 3 | 7 clocks per pass, reads $D011 | same sequence as the 21 clocks of `wait loop` (aligned to start at $FF29) | Agrees |
| Reading back the 23 bytes written | a 3-line dump | same | Agrees |
| `0300R` | `0300: A2HELLO` and `\` | same | Agrees |
| 6.84 µs and 146 000 times at 1.023 MHz | calculated value | 7 ÷ 1.023 MHz = 6.84 µs, 1.023 MHz ÷ 7 = 146 000 | Agrees (calculation) |
| Typing, Pause and the Logic Analyzer in the browser | as in the procedure | watched as far as opening and `\` appearing. Typing was not checked | Out of scope |

## Sources

- Original work. Examples and harness from `examples/04-6502` of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT)
- 6502 RTL: the submodule `verilog/hoglet` = [tommie-jp/verilog-6502](https://github.com/tommie-jp/verilog-6502) (a version with observation outputs added).
  It comes from `cpu_65c02.v` of [hoglet67/verilog-6502](https://github.com/hoglet67/verilog-6502), which is Arlet Ottens's [verilog-6502](https://github.com/Arlet/verilog-6502) with 65C02 instructions added by David Banks and Ed Spittles.
  The terms at the head of the file are "you may use it for anything, commercial or non-commercial, as long as this copyright notice is kept. No warranty"
- Woz Monitor: by Steve Wozniak (1976). The listing is in the Apple-1 Operation Manual of Apple Computer (1976).
  No explicit license was found. This exercise does not copy the ROM bytes; it runs the image in `harness.cpp` of soft-fpga
  (according to its comment, from apple1js by whscullin) and shows only values that appeared on the bus
- PIA addresses and the wozmon entry: `docs/04-6502/50-wozmon-使い方.md` and `docs/04-6502/52-メモリマップ.md` of soft-fpga
- Instruction clock counts: Appendix A of the MCS6500 Microcomputer Family Hardware Manual of MOS Technology (1976). Same as 4-11
