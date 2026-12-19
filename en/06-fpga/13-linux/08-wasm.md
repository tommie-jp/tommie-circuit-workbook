---
book: fpga
chapter: 13
id: 13-8
title: Running It in Wasm — About 0.9 Times the Speed of the PC
tier: 300
source: 自作 (道具は tommie-jp/soft-fpga-riscv-linux、Apache-2.0。Wasm 版のビルドの手順と一部のヘッダは tommie-jp/soft-fpga (MIT) から。コアは mmRISC-2 (Munetomo Maruyama、Apache-2.0)。保存した状態の中の Linux は GPL-2.0、OpenSBI は BSD-2-Clause、BusyBox は GPL-2.0。どれもこの題には写さない)
board: —
device: WEB
ja: c292f617b0d0e143351d7af906354be340a72e47
---

# 13-8 Running It in Wasm — About 0.9 Times the Speed of the PC

This exercise has no wiring diagram, no Analog Discovery 3 and no oscilloscope figure. It runs inside a PC and a browser, and there is nothing to build.

In 13-6 we saved the booted model, and in 13-7 we shrank it to 8.3 MB. What remains is to restore it and run it inside the browser.
As seen in 4-1, soft-fpga turns the C++ that Verilator writes into WebAssembly (Wasm) with Emscripten and runs it in the browser.
The C++ was a few thousand lines for the counter and the 8080; here it becomes an RV64GC core and 256 MiB of main memory. We check whether the same procedure still works, and how much slower it gets.

In this exercise we

1. Verilate with the same Verilog and the same flags as the PC version, and turn it into Wasm with `em++`
2. Restore the state saved on the PC directly in the Wasm model
3. Type the same 2 lines (`ls /` and `cat /proc/cpuinfo`) on the PC and in Wasm, and compare the output and the speed
4. Run it in a Worker in the browser, taking keystrokes in between

We expected Wasm to be slow and at first estimated 1/1.5 to 1/2 of the PC. It measured about 0.9 times.

## How it is built

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/13-linux/plantuml/08-wasm.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 PC and Wasm versions from the same Verilog read the same save file

rectangle "Verilog\n(core, peripherals, top)" as V #FFF8E1
rectangle "verilator ~--cc ~--savable\n(same flags as the PC version)" as VL
rectangle "PC version Vtop\n(g++, main.cpp)" as PC #E6F4EA
rectangle "Wasm version sim.mjs + sim.wasm\n(em++ -O3, harness.cpp)" as W #E6F4EA
rectangle "Save file\n.state 336 MB" as ST
rectangle "state.gz\n8.3 MB" as GZ
rectangle "Node\n(run-node.mjs)" as N
rectangle "Browser Worker\n(worker.js)" as B
rectangle "Screen\n(xterm.js and Logic Analyzer)" as UI

V --> VL
VL --> PC
VL --> W
PC --> ST : +save at the first\nprompt (about 14 min)
ST --> GZ : gzip -9
W --> N
W --> B
GZ --> N : gunzipSync
GZ --> B : fetch and\nDecompressionStream
B --> UI : output characters, copy of the ring
UI --> B : typed characters
@enduml
```

</details>

### Build

`make wasm` does 2 things.

1. It runs `verilator --cc` with the same sources and the same flags as the PC version (with `--savable` too). It only writes C++ and makes no executable
2. `sim/wasm/build.sh` compiles and links that C++, the Verilator runtime and `harness.cpp` with `em++ -O3`

It differs from soft-fpga of 4-1 in only 2 places, memory and saving.

| Place | How this model writes it | Reason |
| --- | --- | --- |
| Memory | `INITIAL_MEMORY=536870912` (512 MiB), `ALLOW_MEMORY_GROWTH=1`, `MAXIMUM_MEMORY=2147483648` | the main memory array is 256 MiB and the SD card image 64 MiB. Take 512 MiB from the start |
| Saving | also compile Verilator's `verilated_save.cpp` | needed for restoring |
| Runtime | `-include` `wasm_compat.h` into `verilated.cpp` and replace `verilatedos_c.h` | removes the thread and waveform interfaces (same as soft-fpga; the same kind of job 5-13 does on the Pico 2) |
| Interface | `_sim_restore` `_sim_run` `_sim_send` and others in `EXPORTED_FUNCTIONS` | functions called from JS |
| Output form | `MODULARIZE=1`, `EXPORT_ES6=1`, `ENVIRONMENT=node,web,worker` | the same `sim.mjs` is loaded by Node and by the Worker |

- `verilated.cpp` is first copied to another place and compiled there. The `#include "verilatedos_c.h"` at its end uses quotes,
  so the real header in the same directory would be found first and call `pthread_getaffinity_np`, which Wasm lacks. The replacement headers are placed next to the copy
- The results are `sim.wasm` at 1,080,480 bytes and `sim.mjs` at 63,191 bytes, smaller than the PC executable (1,826,552 bytes)
- The memory did not grow. After the 2 lines had been typed, the Wasm heap was still 512 MiB

### The interface seen from JS

Like `main.cpp` of the PC version, `harness.cpp` touches the model only through the top ports. The difference is that it does not keep running by itself.
JS asks for "n more clocks", and it runs that many and returns.

| Function | What it does |
| --- | --- |
| `sim_restore()` | restores from the saved data placed in `Module.stateBytes`. 0 means success |
| `sim_run(n)` | runs up to n clocks. Returns early when the stop signal (`stop_code`) changes. The return value is `stop_code` |
| `sim_send(ch)` | adds 1 character to pass to the UART. It enters the model as soon as the receive FIFO (13-5) has room |
| `sim_out_ptr()` `sim_out_len()` `sim_out_clear()` | read or discard the pool of characters that came out of the UART |
| `sim_cycle()` | clock count of the model |
| `get_ring_ptr()` and others | ring and control of the Logic Analyzer (from 13-9) |

There is no interface for booting. The Wasm version can only start from a restore. Running from the boot would take longer than the roughly 14 minutes of 13-2.

### Reading 336 MB in 256 KB pieces

Verilator's restore (`VerilatedRestore`) reads from a file. A browser has no file, so we wrote `JsRestore`, derived from the same parent (`VerilatedDeserialize`),
which copies the next part from a JS array each time the buffer empties.

```cpp
// from sim/wasm/harness.cpp (soft-fpga-riscv-linux, Apache-2.0)
// copy up to max bytes of the rest of Module.stateBytes to dst and return the count (0 when exhausted)
EM_JS(int, js_state_read, (uint8_t* dst, int max), {
    const src = Module.stateBytes;
    const off = Module.stateOffset || 0;
    const n = Math.min(max, src.length - off);
    HEAPU8.set(src.subarray(off, off + n), dst);
    Module.stateOffset = off + n;
    return n;
});
```

- Verilator's buffer is 256 KB (`bufferSize()` in `verilated_save.h`). The 336 MB stays in a `Uint8Array` on the JS side and is copied into Wasm memory 256 KB at a time
- Otherwise the saved data would be copied whole into the Wasm heap, and the 512 MiB heap would need an extra 336 MB during the restore
- When reading is done, JS releases it with `sim.stateBytes = null`
- The file system (Emscripten's MEMFS) is not used. Node and the browser take the same path

The state saved on the PC could be read as it is by 32-bit Wasm. The saved contents are just fixed-width values (`uint64_t` and model variables) in order,
with no pointers or `size_t`. The Verilator version and the model (Verilog) must be the same (13-6).

### Running in a Worker in the browser

Running the model on the same thread as the screen freezes the screen while it runs (4-9). `worker.js` repeats the following inside a Worker.

1. For 30 ms, keep calling `sim_run(2000)` (`SLICE_MS` and `RUN_CYCLES`)
2. Send the collected characters to the screen. Also send a copy of the Logic Analyzer ring (every 100 ms while it is running)
3. Let go once with `setTimeout(slice, 0)`. In this gap, receive the messages for keystrokes and Logic Analyzer control

- At about 300,000 clocks per second (13-1), 30 ms advances about 9,000 clocks. A typed character waits at most 30 ms before it reaches the model
- The prompt at the time of the save (`#` and a space) had already been output before saving, so the restored model does not output it. The page writes it to the screen first
- At every prompt ash asks the terminal for the cursor position (`ESC[6n`), and xterm.js returns the answer (`ESC[row;colR`). The page does not pass this answer to the model.
  When it was passed, typed characters were discarded for a while afterward and the first line disappeared. ash works without the answer
- `sim.HEAPU8` is read again each time it is used. When the memory grows, the old view is detached (4-10). It did not grow in this model, but the code is written the same way

## Procedure

Get soft-fpga-riscv-linux and make the save file with the procedure of 13-6. The Wasm version needs [emsdk](https://emscripten.org/docs/getting_started/downloads.html) (`em++`) and Node.js.

```bash
# bash on WSL2
make wasm                        # build/mmrisc2/wasm/sim.mjs and sim.wasm
make wasm-restore LINES="'ls /' 'cat /proc/cpuinfo'"   # run in Node from the saved point
make web-serve                   # serve the browser version at http://localhost:8059/
```

To compare with the PC version, use this exercise's `sim/08-speed.sh`. It types the same 2 lines into the PC and Wasm versions and lists the output and the speed side by side.

```bash
# bash on WSL2
sh sim/08-speed.sh soft-fpga-riscv-linux 3
```

```text
pc: stop_code=1, cycle 338812576, 4484130 cycles in 11.7 s, 382045 cycles/s, 573 chars
wasm: gunzip 0.38 s, restore 0.63 s, stop cycle 338792576, 4464130 cycles in 13.0 s, 343488 cycles/s, 587 chars, sha256 7a4310c55273a1d7, heap 512 MiB
output: same (573 chars without CR)
wasm la-off: gunzip 0.37 s, restore 0.65 s, stop cycle 338792576, 4464130 cycles in 13.1 s, 340784 cycles/s, 587 chars, sha256 7a4310c55273a1d7, heap 512 MiB
```

(The first of 3 runs. `wasm la-off` is the run with Logic Analyzer recording stopped)

## What the numbers show

### The output is the same

The PC and Wasm versions output exactly the same characters (573 characters, excluding the CR at line ends). The `ls /` listing and the long `isa` line of `cat /proc/cpuinfo` are the same too.
The SHA-256 of the Wasm output was the same however many times it ran. The model is pure computation and never looks at the PC's clock or random numbers.

### The stop clock differs by 20,000

| | Clock at stop | Since the restore |
| --- | --- | --- |
| PC version | 338,812,576 | 4,484,130 |
| Wasm version | 338,792,576 | 4,464,130 |

The difference is exactly 20,000 and is not a difference in the model's behavior. `main.cpp` of the PC version runs 20,000 extra clocks after seeing the last prompt (`kTailCycles`, to flush the rest of the line).
`run-node.mjs` of the Wasm version stops where it sees the last prompt. Both see the prompt at clock 338,792,576.

### The speed is about 0.9 times the PC

Each was run 5 times on the same PC (Intel Core Ultra 9 285K, WSL2, Node 24).

| Version | Speed [clocks/s] (5 runs) | Mean | Ratio to PC |
| --- | --- | --- | --- |
| PC (g++) | 382,045, 384,320, 382,695, 378,044, 384,252 | about 382,000 | 1 |
| Wasm (Node) | 343,488, 345,875, 339,534, 341,283, 343,477 | about 343,000 | 0.90 |
| Wasm, Logic Analyzer recording stopped | 340,784, 345,669, 345,188, 343,119, 347,941 | about 345,000 | 0.90 |

- The spread is about ±1 % on the PC and about ±1 % in Wasm. The ratio of 0.90 is a difference well beyond that range
- Stopping the recording did not change the speed (the difference is within the spread). Only the writing to the ring stops; the packing into 17 words every clock remains.
  The PC version does not do this packing, so the 0.90 includes that work as well (not measured separately)
- Why it was faster than expected (1/1.5 to 1/2) has not been investigated. What can be said is that one clock of this model is mostly 64-bit integer arithmetic and array reads and writes,
  and contains none of what Wasm is bad at (exceptions, many threads, files)
- In the browser (Chromium) it was 292–318 k clocks/s (measured in 13-1), about 0.9 times Node and about 0.8 times the PC. We take this to be the cost of letting go every 30 ms to send characters and the ring copy (not measured separately)

Compared with the real board (50 MHz), it runs at about 1/130 on the PC and about 1/160 in the browser.

### How many clocks is ls

Typing only the single line `ls` into the Wasm version on Node took 1,576,084 clocks from passing the line to the next prompt.

| Where | Time | Kind |
| --- | --- | --- |
| Real board (50 MHz) | 31.5 ms | calculated value |
| Wasm version on Node | 4.6 s | checked by running |
| Browser | 8.7–9.7 s for `ls /` | measured in 13-1 (includes the time to receive the line's characters one at a time; 2.5 to 3.18 million clocks) |

For one `ls`, the shell creates a child process (fork), loads `/bin/ls` (BusyBox) (exec), reads the directory and outputs the characters.
What happens in those 1.5 million clocks is looked at with the Logic Analyzer in 13-10.

## Values to check

soft-fpga-riscv-linux fd1efd5 (mmRISC-2 at Rev.02-4-gc9587f7) was built with Verilator 5.042 and `em++` of Emscripten 5.0.7,
and run from the save file `mmrisc2-67c16bf6.state` (saved at clock 334,328,446) (2026-11-11).

| Item | Value | Kind |
| --- | --- | --- |
| Size of `sim.wasm` and `sim.mjs` | 1,080,480 bytes, 63,191 bytes | checked by running |
| Wasm heap | 512 MiB (does not grow) | checked by running |
| Decompress `state.gz`, restore (Node) | 0.4 s, 0.6 s | checked by running |
| Restore of the PC version | 0.7–0.8 s | checked by running |
| Until the 2 lines are done | PC 11.7 s (4,484,130 clocks), Wasm 13.0 s (4,464,130 clocks) | checked by running |
| Difference in the stop clock | 20,000 (what the PC version runs afterward) | checked by running |
| Output characters | same on PC and Wasm (573 characters) | checked by running |
| Speed | PC about 382,000, Wasm (Node) about 343,000 clocks/s (0.90 times) | checked by running |
| Speed in the browser | 292–318 k clocks/s (about 0.8 times the PC) | measured in the browser in 13-1 |
| One line of `ls` | 1,576,084 clocks (31.5 ms at 50 MHz, 4.6 s on Node) | checked by running, calculated value |
| One Worker slice | about 9,000 clocks in 30 ms | calculated value |

## Verification by simulation (including items out of scope)

`sim/08-speed.sh` was run for 5 runs in total (3 runs, and 1 run twice), and the single `ls` line was run by passing the line to `sim/08-wasm-speed.mjs` (2026-11-11).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| PC and Wasm output | same (573 characters) | match by `cmp`. The Wasm SHA-256 was the same all 12 times | Agrees |
| Clock at stop | 338,812,576 and 338,792,576 | same every time | Agrees |
| The difference of 20,000 | `kTailCycles` | checked in the source: `kTailCycles = 20000` in `sim/main.cpp`, and `run-node.mjs` exits at the last prompt | Agrees |
| Speed ratio | 0.90 | 343,000 ÷ 382,000 = 0.90 | Agrees (calculation) |
| Same with recording stopped | about 345,000 | mean of 5 runs 344,540. With recording 342,731 | Agrees (0.5 % difference, within the spread) |
| Ratio to the board | about 1/130, about 1/160 | 50 × 10⁶ ÷ 382,000 = 131, 50 × 10⁶ ÷ 310,000 = 161 | Agrees (calculation) |
| Time of `ls` | 31.5 ms | 1,576,084 ÷ (50 × 10⁶) = 31.5 ms | Agrees (calculation) |
| One Worker slice | about 9,000 clocks | 300,000 × 0.03 = 9,000 | Agrees (calculation) |
| 256 KB buffer | `bufferSize()` | `256 * 1024L` in `verilated_save.h` of Verilator 5.042 | Agrees |
| Browser speed and time of `ls /` | 292–318 k clocks/s, 8.7–9.7 s | values taken from 13-1. Not measured in this exercise | out of scope |
| Passing the cursor position answer makes the first line disappear | built not to pass it | checked on 2026-10-30 with a model built the same way. Not tried today | out of scope |

## Sources

- Original work. `harness.cpp`, `build.sh`, `run-node.mjs` and `worker.js` are in [tommie-jp/soft-fpga-riscv-linux](https://github.com/tommie-jp/soft-fpga-riscv-linux) (Apache-2.0).
  The browser version is the [public page](https://tommie-jp.github.io/soft-fpga-riscv-linux/)
- The procedure for Wasm and `wasm_compat.h`, `verilatedos_c.h`, `rtlscope_ring.h`: copied from [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT)
- Core: [mmRISC-2](https://github.com/munetomo-maruyama/mmRISC-2) (Munetomo Maruyama, Apache-2.0). The saved state contains the Linux (GPL-2.0) and OpenSBI (BSD-2-Clause) included there,
  and BusyBox from Debian (GPL-2.0)
- Save and restore interface: [Save/Restore](https://verilator.org/guide/latest/checkpoint.html) in the Verilator manual
- Emscripten settings (`INITIAL_MEMORY` `ALLOW_MEMORY_GROWTH` `MODULARIZE` and others): Emscripten's [Settings Reference](https://emscripten.org/docs/tools_reference/settings_reference.html).
  `EM_JS` for calling JS from C++: [Interacting with code](https://emscripten.org/docs/porting/connecting_cpp_and_javascript/Interacting-with-code.html)
