---
book: fpga
chapter: 11
id: 11-8
title: Running Integer BASIC on the 6502
tier: 300
source: 自作 (6502 の RTL は 11-7 と同じ cpu_65c02.v。Apple-1 の Integer BASIC は Steve Wozniak が 1976 年に書いた 4 KB のインタプリタで、像は soft-fpga の harness.cpp にある物を使い、この題には写さない)
board: —
device: WEB
ja: 0c23cdf656c4bd75def3725cf72f39784895a051
---

# 11-8 Running Integer BASIC on the 6502

This exercise has no wiring diagram and no Analog Discovery 3 figure. It runs inside a browser and a PC, and there is nothing to build.

> [!NOTE]
> The numbers in this exercise were taken by building 04-6502 of soft-fpga on a PC with a testbench that reports its own pass or fail (`sim/08-integer-basic-tb.cpp`).
> Typing in the browser version ([04-6502](https://tommie-jp.github.io/soft-fpga/04-6502/)) has not been checked.

Typing `E000R` in the wozmon of 11-7 starts the **Integer BASIC** placed at $E000, which prints the prompt `>`.
It is the 4 KB BASIC Steve Wozniak wrote for the Apple-1 in 1976, and as the name says it **handles only integers (16 bits)**.
This exercise does 4 things:

1. Start BASIC, type `PRINT 2+3`, and count how many clocks the 6502 runs until `5` appears
2. Check the integer-only arithmetic and the rules peculiar to Apple-1 BASIC (END is needed, there is no NEW)
3. Read how typed lines go into memory (tokens) by returning to wozmon and looking at memory
4. Count the time for 1000 passes of `FOR`, and work out the time at the real 1.023 MHz and at the 27 MHz of the FPGA of 11-12

The RTL, the harness and how to build are the same as 11-7.

## Moving between BASIC and wozmon

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/plantuml/08-integer-basic.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
title Fig. 1 The entries of wozmon and Integer BASIC

state "wozmon\n(prompt \\)" as W
state "BASIC cold start\n$E000 (erases the program)" as B0
state "BASIC warm start\n$E2B3 (keeps the program)" as B1
state "BASIC\n(prompt >)" as B

[*] --> W : reset
W --> B0 : E000R
W --> B1 : E2B3R
B0 --> B
B1 --> B
B --> W : CALL -151\n(jumps to $FF69)
@enduml
```

</details>

- `CALL -151` is the 16-bit address $FF69 written as a signed integer (65 536 − 151 = 65 385 = $FF69). It jumps into wozmon, to the place that reads a line again
- After returning from BASIC to wozmon to look at memory, going back with `E2B3R` keeps the program. `E000R` erases it
- The entry addresses come from how soft-fpga's `doAppleI-basic.sh` is used and from the Integer BASIC grammar reference, number 51 of `docs/04-6502` of soft-fpga (in Japanese). $E2B3 was checked with the testbench below

## Testbench — typing into BASIC and checking the answers

As in 11-7, `harness.cpp` of soft-fpga is used as it is and only `main` is written.
`line()` types one line, sends CR after the echo is done, and runs until the next `>` appears. It also returns the number of clocks from CR to `>`.

```cpp
// testbench of 11-8. Uses examples/04-6502/cxx/harness.cpp of soft-fpga as it is,
// starts Integer BASIC from Woz Monitor with E000R, and checks the following by itself.
//   1. the '>' prompt appears
//   2. PRINT 2+3 prints 5 (how many clocks after CR)
//   3. integer-only arithmetic (7/2, -7/2, 32767+1)
//   4. a program without END stops with END ERR. Erasing is SCR, not NEW
//   5. how a program goes into memory (the token sequence)
//   6. the time for 1000 passes of FOR (clock count)
// prints PASS or FAIL: n at the end.
#include <cstdint>
#include <cstdio>
#include <string>

extern "C" {
void     sim_init();
void     step();
void     send_key(uint8_t ch);
int      get_display_char();
uint32_t get_cycles();
uint32_t* get_ring_ptr();
uint32_t  get_head();
int       get_ring_size();
}

static int         errors = 0;
static std::string screen;

static void check(bool ok, const char* what) {
    printf("%s %s\n", ok ? "ok" : "NG", what);
    if (!ok) ++errors;
}

static void run(long n) {
    for (long i = 0; i < n; ++i) {
        step();
        for (int ch; (ch = get_display_char()) >= 0;)
            if (ch != 0x7F) screen += (char)ch;
    }
}

// run until want appears (from now on) and return the clock count when it appeared. -1 if it did not
static long run_until(const std::string& want, long limit) {
    const size_t from = screen.size();
    for (long i = 0; i < limit; ++i) {
        run(1);
        if (screen.find(want, from) != std::string::npos) return (long)get_cycles();
    }
    return -1;
}

// type one line, send CR, and run until the next prompt '>' appears.
// returns the printed characters (without the echo of the typed ones), and puts the clocks from CR to '>' in *cycles
static std::string line(const std::string& s, long* cycles = nullptr, const char* prompt = "\n>") {
    for (char c : s) send_key((uint8_t)c);
    run_until(s, 4000000);                 // until the echo is done
    screen.clear();
    send_key('\r');
    const long cr_at = (long)get_cycles();
    const long end_at = run_until(prompt, 40000000);
    if (cycles) *cycles = end_at < 0 ? -1 : end_at - cr_at;
    return screen;
}

int main() {
    sim_init();
    check(run_until("\\\n", 100000) > 0, "wozmon prompt '\\'");

    // 1. E000R into BASIC
    check(line("E000R") == "\n\nE000: 4C\n>", "E000R starts Integer BASIC and prints '>'");

    // 2. PRINT 2+3
    long c = 0;
    const std::string r = line("PRINT 2+3", &c);
    printf("PRINT 2+3 -> \"%s\" (%ld clocks from CR to '>')\n", r.c_str(), c);
    check(r == "\n5\n\n>", "PRINT 2+3 prints 5");
    screen.clear();
    send_key('P'); send_key('R'); send_key('I'); send_key('N'); send_key('T');
    send_key(' '); send_key('2'); send_key('+'); send_key('3');
    run_until("2+3", 4000000);
    send_key('\r');
    const long cr_at = (long)get_cycles();
    const long five_at = run_until("5", 4000000);
    printf("PRINT 2+3: CR -> '5' %ld clocks\n", five_at - cr_at);

    // print the clocks around the write of '5' ($B5) from the ring buffer. BASIC writes to $D0F2, not $D012
    run(400000);
    screen.clear();
    for (char ch : std::string("PRINT 2+3\r")) send_key((uint8_t)ch);
    const uint32_t* ring = get_ring_ptr();
    const uint32_t  mask = (uint32_t)get_ring_size() - 1;
    auto sample = [&](int k) { return ring[((get_head() - k) & mask) * 2]; };  // k = 1 is the latest
    std::string trace;
    for (long i = 0; i < 4000000 && trace.empty(); ++i) {
        run(1);
        const uint32_t w = sample(1);
        if (((w >> 24) & 1) && (w & 0xFFFF) == 0xD0F2 && ((w >> 16) & 0xFF) == 0xB5) {
            run(2);
            char b[32];
            for (int k = 16; k >= 1; --k) {
                const uint32_t x = sample(k);
                snprintf(b, sizeof b, "%04X/%02X%s%s ", x & 0xFFFF, (x >> 16) & 0xFF,
                         ((x >> 24) & 1) ? "W" : "", ((x >> 25) & 1) ? "*" : "");
                trace += b;
            }
        }
    }
    run(400000);
    printf("around '5': %s\n", trace.c_str());
    check(trace == "E3D4/E6* 0024/24 0024/01 0024/02W E3D5/02 E3D6/2C* E3D7/F2 D0F2/D0 "
                   "E3D8/00 E3D9/30* E3DA/FB E3DB/8D* E3DC/F2 D0F2/B5W E3DD/00 E3DE/60* ",
          "'5' is written to $D0F2 after INC $24 and BIT $D0F2");

    // 3. integers only
    check(line("PRINT 7/2") == "\n3\n\n>", "PRINT 7/2 prints 3 (integer division)");
    check(line("PRINT -7/2") == "\n-3\n\n>", "PRINT -7/2 prints -3 (truncates toward 0)");
    check(line("PRINT 32767+1") == "\n*** >32767 ERR\n>", "PRINT 32767+1 is an error (16-bit signed)");

    // 4. a program without END
    line("10 FOR I=1 TO 5");
    line("20 PRINT I*I;\" \";");
    line("30 NEXT I");
    line("40 PRINT");
    const std::string run1 = line("RUN");
    printf("RUN -> \"%s\"\n", run1.c_str());
    check(run1 == "\n1 4 9 16 25 \n*** END ERR\n>", "a program without END stops with END ERR");
    line("50 END");
    check(line("RUN") == "\n1 4 9 16 25 \n\n>", "with 50 END it ends normally");

    // 5. the token sequence: erase with SCR, leave only 2 lines, return to the monitor and look at memory.
    //    Apple-I BASIC has no NEW (erasing is SCR)
    check(line("NEW") == "\n*** SYNTAX ERR\n>", "NEW is not a command (SYNTAX ERR)");
    line("SCR");
    line("10 PRINT 2+3");
    line("20 END");
    line("CALL -151", nullptr, "\\\n");    // to the monitor ('\' appears)
    screen.clear();
    for (char ch : std::string("4C.4D\r")) send_key((uint8_t)ch);
    run(400000);
    printf("HIMEM: %s", screen.c_str());
    check(screen.find("004C: 00 10") != std::string::npos, "HIMEM ($4C,$4D) = $1000");
    screen.clear();
    for (char ch : std::string("CA.CB\r")) send_key((uint8_t)ch);
    run(400000);
    printf("PP: %s", screen.c_str());
    check(screen.find("00CA: EF 0F") != std::string::npos, "program pointer ($CA,$CB) = $0FEF");
    screen.clear();
    for (char ch : std::string("0FEF.0FFF\r")) send_key((uint8_t)ch);
    run(400000);
    printf("program bytes: %s", screen.c_str());
    check(screen.find("0FEF: 0C\n0FF0: 0A 00 62 B2 02 00 12 B3\n0FF8: 03 00 01 05 14 00 51 01") !=
              std::string::npos,
          "10 PRINT 2+3 / 20 END is stored as 17 bytes of tokens");

    // 6. a warm restart (E2B3) keeps the program
    check(line("E2B3R") == "\n\nE2B3: 20\n>", "E2B3R returns to BASIC");
    check(line("LIST") == "\n   10 PRINT 2+3\n   20 END \n\n>", "LIST shows the same program");

    // 7. FOR 1000 times
    line("SCR");
    line("10 FOR I=1 TO 1000");
    line("20 NEXT I");
    line("30 END");
    long loop = 0;
    line("RUN", &loop);
    line("10 FOR I=1 TO 2000");
    long loop2 = 0;
    line("RUN", &loop2);
    printf("RUN FOR 1..1000: %ld clocks, FOR 1..2000: %ld clocks, per pass %.1f clocks\n", loop, loop2,
           (loop2 - loop) / 1000.0);
    check(loop > 0 && loop2 > loop, "the loop runs and returns to '>'");

    if (errors == 0) printf("PASS\n");
    else             printf("FAIL: %d\n", errors);
    return errors == 0 ? 0 : 1;
}
```

To build, replace `07-wozmon-tb.cpp` of 11-7 with `08-integer-basic-tb.cpp`.

```bash
# bash on WSL2
SRC=examples/04-6502
verilator --cc --exe --build -j 8 --top-module apple1_top --prefix Vapple1_top \
  -Wno-CASEX -Wno-CASEINCOMPLETE -Wno-WIDTHEXPAND -Wno-WIDTHTRUNC -Wno-CASEOVERLAP \
  $SRC/verilog/apple1_top.v $SRC/verilog/hoglet/cpu_65c02.v $SRC/verilog/hoglet/ALU.v \
  $SRC/cxx/harness.cpp 08-integer-basic-tb.cpp -o tb08
./obj_dir/tb08
```

```text
ok wozmon prompt '\'
ok E000R starts Integer BASIC and prints '>'
PRINT 2+3 -> "
5

>" (17356 clocks from CR to '>')
ok PRINT 2+3 prints 5
PRINT 2+3: CR -> '5' 17145 clocks
around '5': E3D4/E6* 0024/24 0024/01 0024/02W E3D5/02 E3D6/2C* E3D7/F2 D0F2/D0 E3D8/00 E3D9/30* E3DA/FB E3DB/8D* E3DC/F2 D0F2/B5W E3DD/00 E3DE/60*
ok '5' is written to $D0F2 after INC $24 and BIT $D0F2
ok PRINT 7/2 prints 3 (integer division)
ok PRINT -7/2 prints -3 (truncates toward 0)
ok PRINT 32767+1 is an error (16-bit signed)
RUN -> "
1 4 9 16 25
*** END ERR
>"
ok a program without END stops with END ERR
ok with 50 END it ends normally
ok NEW is not a command (SYNTAX ERR)
HIMEM: 4C.4D

004C: 00 10
ok HIMEM ($4C,$4D) = $1000
PP: CA.CB

00CA: EF 0F
ok program pointer ($CA,$CB) = $0FEF
program bytes: 0FEF.0FFF

0FEF: 0C
0FF0: 0A 00 62 B2 02 00 12 B3
0FF8: 03 00 01 05 14 00 51 01
ok 10 PRINT 2+3 / 20 END is stored as 17 bytes of tokens
ok E2B3R returns to BASIC
ok LIST shows the same program
RUN FOR 1..1000: 1270488 clocks, FOR 1..2000: 2530488 clocks, per pass 1260.0 clocks
ok the loop runs and returns to '>'
PASS
```

(Trailing spaces at line ends are omitted. The lines `1 4 9 16 25` and `around '5':` end with one space)

## What typing shows

| Typed | Printed | What it shows |
| --- | --- | --- |
| `PRINT 2+3` | `5` | computes and prints at once (a line without a line number runs on the spot) |
| `PRINT 7/2` | `3` | division is integer. The fraction is dropped |
| `PRINT -7/2` | `-3` | negative numbers are also truncated toward 0 (−3.5 → −3) |
| `PRINT 32767+1` | `*** >32767 ERR` | numbers are 16-bit signed (−32 767 to 32 767). Overflow stops with an error |
| `RUN` on a program without `END` | `*** END ERR` after the results | **Apple-1 BASIC needs `END` at the end of a program**. Falling off the last line is an error |
| `NEW` | `*** SYNTAX ERR` | the command that erases a program is `SCR` (scratch), not `NEW` |

These two, `END` and `SCR`, differ from the later Integer BASIC of the Apple II and from many other BASICs.

## Lines go into memory as tokens

After typing the two lines `10 PRINT 2+3` and `20 END`, `CALL -151` returned to wozmon and memory was looked at.

- $4C and $4D hold **HIMEM** (the address after the upper limit for the program) = $1000. The top of the 4 KB RAM of the Apple-1
- $CA and $CB hold **the start of the program** = $0FEF. **The program is stacked downward from HIMEM**
- The 17 bytes $0FEF–$0FFF hold the two lines

| Address | Bytes | Meaning |
| --- | --- | --- |
| $0FEF | 0C | line length 12 bytes (including this byte) |
| $0FF0 | 0A 00 | line number 10 (low byte first) |
| $0FF2 | 62 | `PRINT` (the PRINT that prints a number) |
| $0FF3 | B2 02 00 | the number 2. The leading B2 is a mark, the ASCII of the digit `2` plus $80, and the next 2 bytes are the value $0002 |
| $0FF6 | 12 | `+` |
| $0FF7 | B3 03 00 | the number 3 |
| $0FFA | 01 | end of line |
| $0FFB | 05 | line length 5 |
| $0FFC | 14 00 | line number 20 |
| $0FFE | 51 | `END` |
| $0FFF | 01 | end of line |

- Command names are stored as 1-byte **tokens**. The 5 characters of `PRINT` become 1 byte. This is smaller than storing the typed characters and avoids re-reading the characters on every run
- Numbers are converted to 16-bit binary when typed. `RUN` does not re-read decimal every time
- `LIST` goes the other way and turns tokens back into names. Typed spaces are not kept (`LIST` right-aligns the line numbers and prints the spaces between commands in the form BASIC decides)
- The token values in the table (62, 12, 51 and so on) were found by looking at this memory. On the local testbench, `100 A=12345` was also seen to become `09 64 00 C1 71 B1 39 30 01`
  (the variable `A` is C1, ASCII plus $80; the `=` of assignment is 71; 12 345 = $3039)

## Expected Logic screen — the 16 clocks that print `5`

Printing the answer `5` of `PRINT 2+3` on the screen is drawn in the same form as 11-7. One clock is put at 1 ms on a nominal scale. The address is the low 8 bits, and the `PIA` lane is the clocks whose upper byte is $D0 (the others are $E3 or $00).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/11-cpu/logic/08-integer-basic.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 INC $24, check $D0F2, then write $B5
device: generic
window: 16ms
signals:
  CLK: dio0 clock 1kHz
  SYNC: dio1 edges 0s=1 1ms=0 5ms=1 6ms=0 9ms=1 10ms=0 11ms=1 12ms=0 15ms=1
  WE: dio2 edges 0s=0 3ms=1 4ms=0 13ms=1 14ms=0
  PIA: dio3 edges 0s=0 7ms=1 8ms=0 13ms=1 14ms=0
  A: dio4..dio11 counter on CLK rising sequence 0xD4 0x24 0x24 0x24 0xD5 0xD6 0xD7 0xF2 0xD8 0xD9 0xDA 0xDB 0xDC 0xF2 0xDD 0xDE
  D: dio12..dio19 counter on CLK rising sequence 0xE6 0x24 0x01 0x02 0x02 0x2C 0xF2 0xD0 0x00 0x30 0xFB 0x8D 0xF2 0xB5 0x00 0x60
buses:
  addr: A7..A0 hex
  data: D7..D0 hex
cursors: [3.5ms, 13.5ms]
trigger: WE rising at 13ms
```

</details>

| Time (ms) | addr | data | What it is doing |
| --- | --- | --- | --- |
| 0–4 | $E3D4, $0024 × 3, $E3D5 | E6 → 24 → 01 → **02** (X1, write) | `INC $24` (5 clocks). $24 counts which column of the current line it is at. Reads 01 and writes 02 |
| 5–8 | $E3D6, $E3D7, $D0F2, $E3D8 | 2C → F2 → D0 → 00 | `BIT $D0F2`. Reads DSP, bit 7 = 0 (free) |
| 9–10 | $E3D9, $E3DA | 30 → FB | `BMI` does not branch |
| 11–14 | $E3DB, $E3DC, **$D0F2**, $E3DD | 8D → F2 → **B5** (X2, write) | `STA $D0F2`. Writes `5` ($35 + $80 = $B5) |
| 15 | $E3DE | 60 | `RTS` |

- **BASIC writes DSP at $D0F2, not $D012**. The Apple-1 PIA is selected only by address bit A4 (every address in $D010–$D0FF with A4 = 1 is the same 4 registers), so $D0F2 is also DSP.
  `harness.cpp` also selects the PIA with `(addr & 0xFF10) == 0xD010`. When this goes on the FPGA in 11-12, making only $D012 the DSP leaves the BASIC characters unprinted
- The way it prints a character (BIT → BMI → STA) is the same as ECHO of wozmon (Fig. 2 of 11-7)

## Values to check

`examples/04-6502` of soft-fpga at f89a885 (RTL at 03951de) was built on a PC with Verilator 5.042 and the testbench was run (2026-10-15).

| What to look at | Value | Kind |
| --- | --- | --- |
| After `E000R` | `E000: 4C` (the contents of that address) and `>` | checked by running |
| From the CR of `PRINT 2+3` to writing `5` | 17 145 clocks | checked by running |
| From the CR of `PRINT 2+3` to the next `>` | 17 356 clocks | checked by running |
| The same time at the real 1.023 MHz | 16.8 ms (to `5`) | calculated value |
| One pass of `FOR I=1 TO 1000 : NEXT I` | 1 260 clocks | checked by running (difference between 1000 and 2000 passes ÷ 1000) |
| The same 1000 passes (from the CR of `RUN` to `>`) | 1 270 488 clocks | checked by running |
| 1000 passes at 1.023 MHz | 1.24 s | calculated value |
| 1000 passes at 27 MHz (the FPGA of 11-12) | 47.1 ms | calculated value |
| HIMEM, start of the program | $1000, $0FEF (with 2 lines) | checked by running |

- One pass of 1 260 clocks consists of reading the `NEXT` line, finding `I`, a 16-bit addition, comparing with the `TO` value, and returning to the `FOR` line. The interpreter re-reads the line every time, so a loop that would be about 10 clocks in machine code takes more than 100 times as long (the 10 clocks of machine code are an estimate)
- The difference between 1000 and 2000 passes was exactly 1 260 000 clocks, so the time per pass is constant regardless of the count. It does not change as `I` grows from 1 digit to 4 digits (the number is held in binary)

## Verification by simulation (including items out of scope)

The submodule `verilog/hoglet` (03951de) was fetched into `examples/04-6502` of soft-fpga at f89a885, and with Verilator 5.042
the C++ of the text (`sim/08-integer-basic-tb.cpp`) was built with the harness and run. The result was `PASS` (all 16 items ok, 0.7 s).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| `>` after `E000R` | `E000: 4C` and `>` | same | Agrees |
| `PRINT 2+3` | `5`, 17 145 clocks to `5`, 17 356 to `>` | same | Agrees |
| Integer-only arithmetic | 3, −3, `*** >32767 ERR` | same | Agrees |
| END and SCR | `*** END ERR`, `NEW` gives `*** SYNTAX ERR` | same | Agrees |
| Tokens | the 17 bytes $0FEF–$0FFF | same | Agrees |
| Back with `E2B3R`, then `LIST` | the 2 lines remain | same | Agrees |
| The 16 clocks of Fig. 2 | sequences of A and D, WE at 3 ms and 13 ms | same as `around '5'` of the testbench | Agrees |
| One pass of `FOR` | 1 260 clocks | (2 530 488 − 1 270 488) ÷ 1000 = 1 260.0 | Agrees |
| Times at 1.023 MHz and 27 MHz | 16.8 ms, 1.24 s, 47.1 ms | 17 145 ÷ 1.023 MHz = 16.76 ms, 1 270 488 ÷ 1.023 MHz = 1.242 s, ÷ 27 MHz = 47.06 ms | Agrees (calculation) |
| Tokens of `100 A=12345` | `09 64 00 C1 71 B1 39 30 01` | seen by typing locally before the testbench was made (not in the testbench) | Agrees (by hand) |
| Typing in the browser | same procedure as 11-7 | needs a browser | Out of scope |

## Sources

- Original work. Examples and harness from `examples/04-6502` of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT). The origin and terms of the RTL are in 11-7
- Integer BASIC (Apple-1 BASIC): by Steve Wozniak (1976). It was distributed for the Apple-1 on cassette tape and loaded at $E000.
  No explicit license was found. This exercise does not copy the ROM bytes; it runs the image in `harness.cpp` of soft-fpga
  (according to its comment, from `js/roms/basic.ts` of apple1js by whscullin) and shows only values that appeared on the screen and in memory
- Entry addresses ($E000, $E2B3, `CALL -151`) and the rules of `SCR` and `END`: soft-fpga's `doAppleI-basic.sh` and `docs/04-6502/51-integer-BASIC-文法リファレンス.md`. All checked with the testbench
- How the PIA addresses are selected (A4): the comment of `is_pia()` in `examples/04-6502/cxx/harness.cpp` of soft-fpga
