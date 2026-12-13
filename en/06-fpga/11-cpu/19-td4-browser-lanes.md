---
book: fpga
chapter: 11
id: 11-19
title: Showing the inside of TD4 on the browser screen — adding lanes to the harness
tier: 100
source: 自作 (命令の決め方は asfdrwe の simpleTD4 (MIT) の TD4.v に合わせた)
board: —
device: WEB
ja: 6e543db5d4bf8fd12b0756b62c637bc1e3dcde83
---

# 11-19 Showing the inside of TD4 on the browser screen — adding lanes to the harness

This exercise has no wiring diagram and no Analog Discovery 3 figure. It runs inside the browser, so there is nothing to build.
It has no logic analyzer figure either. The screen you see is the same as Fig. 1 and Fig. 2 of 11-2, so look there.

In 11-2 we added 4 outputs to the TD4 `counter` for A, B, the current instruction and the carry flag (`o_a` `o_b` `o_op` `o_c`),
and followed a 15-instruction program one clock at a time in a table and in waveforms. In this exercise those 4 outputs are shown as lanes on the soft-fpga browser screen,
and we step one clock at a time and read the same table on the screen. The Verilog of 11-2 is used as it is.

This exercise is practice in modifying 01-counter yourself. Something close to the finished result is [10-td4 of soft-fpga](https://tommie-jp.github.io/soft-fpga/10-td4/?lang=jp);
it puts the ROM on the harness side so that the program and the input port can be changed from the screen.

## Connecting (harness and screen)

As in 4-5, read the added outputs in the harness and add lanes to the screen. The build procedure (`scripts/build-wasm.sh`) is not changed,
because there is one file, and the top-level name (`counter`) and the functions called (`step()` and so on) are the same.

1. `examples/01-counter/cxx/harness.cpp` — pack the 4 outputs added in 11-2 into the one word of `record_sample()`. One sample of the ring buffer is 32 bits, and originally only the lowest 9 bits (`count` and `rst`) are used

   ```cpp
   static void record_sample() {
       const uint32_t w[1] = {
           ((uint32_t)top->count & 0xFFu) | ((uint32_t)(top->rst & 1u) << 8)
           | ((uint32_t)(top->o_c & 1u) << 9)                  // the 4 lines added in 11-2
           | ((uint32_t)(top->o_a & 0xFu) << 12)
           | ((uint32_t)(top->o_b & 0xFu) << 16)
           | ((uint32_t)(top->o_op & 0xFFu) << 20)
       };
       ring.record(w);
   }
   ```

2. `js/sft-counter-la-defs.js` — add 6 lanes at the head of `COUNTER_LA_SIGNALS` and one group at the head of `COUNTER_LA_GROUPS`.
   `bit` is the ring-buffer bit to read from and `width` the number of bits. PC and OUT read the upper and lower 4 bits of `count` under separate names

   ```js
     { id:'td4_pc',  label:'PC',  word:0, bit:4,  type:'hex', width:4, color:'#aa5500', on:true, tip:'TD4 PC (count[7:4]).' },
     { id:'td4_op',  label:'op',  word:0, bit:20, type:'hex', width:8, color:'#aa5500', on:true, tip:'TD4 current instruction (ROM[PC]).' },
     { id:'td4_a',   label:'A',   word:0, bit:12, type:'hex', width:4, color:'#228833', on:true, tip:'TD4 register A.' },
     { id:'td4_b',   label:'B',   word:0, bit:16, type:'hex', width:4, color:'#228833', on:true, tip:'TD4 register B.' },
     { id:'td4_out', label:'OUT', word:0, bit:0,  type:'hex', width:4, color:'#228833', on:true, tip:'TD4 output port (count[3:0]).' },
     { id:'td4_c',   label:'C',   word:0, bit:9,  type:'bit', width:1, color:'#cc3333', on:true, tip:'TD4 carry (1 means carry).' },
   ```

   ```js
     { label:'TD4',     color:'#aa5500', ids:['td4_pc','td4_op','td4_a','td4_b','td4_out','td4_c'] },
   ```

Copies of the 2 modified files are in `sim/02-td4-trace-harness.cpp` and `sim/02-td4-trace-la-defs.js`. `js/` is a folder shared by all examples, so this change also shows on the screens of the other examples. When you are done, restore it with `git checkout js/sft-counter-la-defs.js`.

## Steps

1. Replace `td4_rom` and `counter` in `counter.v` of 11-1 with the two of 11-2, and modify `harness.cpp` and `sft-counter-la-defs.js` as above
2. Run lint (`verilator --lint-only -Wall examples/01-counter/verilog/counter.v`)
3. As in 4-3, build with `docker compose -f docker/compose.yml run --rm build-wasm scripts/build-wasm.sh`,
   start the web server with `examples/01-counter/web/doStartWebServer.sh` and open `http://localhost:8081/`
4. Without pressing Run, type `Module._step()` once at a time in the Console of the browser's developer tools; it advances one clock each time.
   The `PC` `op` `A` `B` `OUT` `C` lanes on the screen grow by one sample each time

On the browser screen, `PC` `op` `A` `B` `OUT` appear as 2-digit hexadecimal (`01` `40` …). At 8x zoom the value can be read within the width of one sample.
The values for each clock line up as in the table of 11-2.

## Values to check

The Verilog of 11-2 and the 2 changes of the text were put into 01-counter of soft-fpga f89a885 (2026-10-13), built with `sfa-dev-wasm:local` (Verilator 5.048, Emscripten 5.0.7),
and opened in Playwright's Chromium. `step()` was called 16 times, the ring buffer was read, and we checked that the lanes appear on the screen.

| Where to look | Value | Kind |
| --- | --- | --- |
| Lanes on the screen | `PC` `op` `A` `B` `OUT` `C` line up above `count` | checked by running (Chromium) |
| PC, A, B, OUT, C and `op` over 16 clocks | as in the table of 11-2 | checked by running (Chromium) |

The ring-buffer values in Chromium (after the 2 reset samples, 8 hexadecimal digits) are `04005010 00355020 05c58030 0e018240 …`.
From the top they are `op` (2 digits), B, A, (C and rst), `count` (PC and OUT); for example `0e018240` is `op` = E0, B = 1, A = 8, C = 1, PC = 4, OUT = 0.

## Verification by simulation

A test that links the modified `harness.cpp` of the text (`sim/02-td4-trace-harness.cpp`) with `counter.v` of 11-2, calls the same `step()` as the browser 45 times and reads the ring buffer
(the third part of `bash sim/02-td4-trace-run.sh`, `sim/02-td4-trace-tb.cpp`) was run with the local Verilator 5.042. The results are in "Verification by simulation" of 11-2.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| Browser ring buffer | the same values as the table of 11-2 | same for all 16 clocks in Chromium (hexadecimal above) | Agrees |
| How the lanes look on the browser screen | `PC` `op` `A` `B` `OUT` `C` appear | 6 lanes appeared on the Chromium screen (seen by eye) | Agrees |

## Sources

- `examples/01-counter` (`cxx/harness.cpp`) and `js/sft-counter-la-defs.js` of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) — what was modified
- [simpleTD4](https://github.com/asfdrwe/simpleTD4) (asfdrwe, MIT) — how the instruction bits are assigned. The modifications are original work
- `examples/10-td4` of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) — the finished TD4 page (ROM and input changed from the screen)
