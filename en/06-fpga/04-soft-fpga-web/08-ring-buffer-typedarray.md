---
book: fpga
chapter: 4
id: 4-8
title: Ring buffer and TypedArray — not calling JS on every clock
tier: 200
source: 自作
board: —
device: WEB
ja: efe3e6c532d380eefdf0de99feacbf5e125171d2
---

# 4-8 Ring buffer and TypedArray — not calling JS on every clock

This exercise has no wiring diagram and no Analog Discovery 3 figure. It runs inside the browser, so there is nothing to build.

4-1 said that soft-fpga stores the value of every clock in a ring buffer on the WebAssembly side, and JavaScript reads that buffer directly only once per redraw.
This exercise measures that design to confirm it.
The same counter is run for 2 million clocks with 5 ways of passing values, and the time per clock in ns is compared on node and headless Chromium.

## Terms

- **Boundary**: between WebAssembly (Wasm) and JavaScript (JS). Calling a Wasm function from JS and calling a JS function from Wasm both cross it
- **HEAPU32**: a `Uint32Array` provided by Emscripten. It shows the whole Wasm memory as a row of 32-bit words. A Wasm memory address (in bytes) divided by 4 is the index into `HEAPU32`
- **TypedArray view**: a `Uint32Array` or similar that opens a window onto another `ArrayBuffer`. It reads the contents without making a copy (zero copy)

## How the ways differ

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/04-soft-fpga-web/plantuml/08-ring-buffer-typedarray.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"

participant "JS (screen)" as JS
participant "Wasm (circuit)" as W

== Form A: JS fetches the value on every clock ==
loop N clocks
  JS -> W : _step_only()
  JS -> W : _get_count()
  W --> JS : count
end

== Form D: run in bulk, read in bulk ==
JS -> W : _step_n(N)
loop N clocks (inside Wasm only)
  W -> W : eval and\nwrite to ring[head++]
end
JS -> JS : read the ring on\nHEAPU32 once
@enduml
```

</details>

Form A crosses the boundary twice per clock. Form D crosses it only once per N clocks. The 5 forms compared are as follows.

| Form | What happens on each clock | Boundary crossings |
| --- | --- | --- |
| A | JS calls `step_only()` and `get_count()` and stores the value in a JS array | 2 per clock |
| B | Wasm runs the loop and calls a JS function through `EM_JS` on every clock to pass the value (JS only puts the value in a variable) | 1 per clock |
| E | the same as B, but JS appends the value to a JS array with `push` | 1 per clock |
| C | JS calls `step()`. Wasm writes the value into the ring buffer. At the end JS reads the ring once | 1 per clock |
| D | JS calls `step_n(N)` once. Wasm runs N clocks and writes into the ring. At the end JS reads the ring once | 1 per N clocks |

The soft-fpga README says that "an `EM_ASM` / `EM_JS` callback on every cycle breaks down under call overhead". Those are forms B and E.
The current 01-counter screen is form D: it calls `_sim_run_n()` once per redraw and runs as many clocks as the speed slider says inside Wasm (since soft-fpga f2f1dd2. Before that, in 19c032a, it was form C, with JS calling `_step()` as many times as the speed slider said). `sim-worker.js` of 09-pdp11 is also form D and calls `_step_n()` once.

## C++

The `cxx/harness.cpp` of 01-counter as of soft-fpga 19c032a (ring of 1024 words) was copied, and functions for the forms to compare were added. The circuit is still `counter.v` of 01-counter (an 8-bit counter).
The current 01-counter harness leaves the ring to `Ring<4096, 1>` of the shared part `cxx/rtlscope_ring.h` and runs n clocks with `sim_run_n(n)` (form D). It also evaluates the trigger every time it writes a sample. The speed of this form is given at the end of "Values to check".

```cpp
// For the measurement of 4-8: the harness.cpp of 01-counter with 2 forms added for comparison.
#include "Vcounter.h"
#include "verilated.h"
#include <emscripten.h>
#include <stdint.h>

static Vcounter* top;
static const int RING_SIZE = 1024;
static uint32_t ring[RING_SIZE];
static uint32_t head = 0;

// Form B: on every clock, call a JS function from Wasm to pass the value
EM_JS(void, js_sample, (uint32_t v), { Module.onSample(v); });

static inline void tick() {
    top->clk = 0; top->eval();
    top->clk = 1; top->eval();
}

extern "C" {

EMSCRIPTEN_KEEPALIVE void sim_init() {
    top = new Vcounter();
    top->clk = 0; top->rst = 1; top->eval();
    tick();
    top->clk = 0; top->eval();
    top->rst = 0; top->eval();
    head = 0;
}

// Same as 01-counter: advance 1 clock and write the value into the ring buffer
EMSCRIPTEN_KEEPALIVE void step() {
    tick();
    ring[head & (RING_SIZE - 1)] = top->count;
    head++;
}

// Only advance 1 clock (read the value with get_count)
EMSCRIPTEN_KEEPALIVE void step_only() { tick(); }
EMSCRIPTEN_KEEPALIVE uint32_t get_count() { return top->count; }

// Form B
EMSCRIPTEN_KEEPALIVE void step_n_callback(uint32_t n) {
    for (uint32_t i = 0; i < n; i++) { tick(); js_sample(top->count); }
}

// Form D: run n clocks inside Wasm and write into the ring buffer
EMSCRIPTEN_KEEPALIVE void step_n(uint32_t n) {
    for (uint32_t i = 0; i < n; i++) {
        tick();
        ring[head & (RING_SIZE - 1)] = top->count;
        head++;
    }
}

EMSCRIPTEN_KEEPALIVE uint32_t* get_ring_ptr() { return ring; }
EMSCRIPTEN_KEEPALIVE uint32_t get_head() { return head; }
EMSCRIPTEN_KEEPALIVE int get_ring_size() { return RING_SIZE; }

}
```

- `ring` is a static array, so its address does not move. JS needs to get the address from `_get_ring_ptr()` only once
- The build flags are the same as `scripts/build-wasm.sh` of soft-fpga (`-O2`, `ALLOW_MEMORY_GROWTH=1`, `EXPORTED_RUNTIME_METHODS=["HEAPU32"]`). The functions above were added to `EXPORTED_FUNCTIONS`

## JS

The contents of the measuring functions. The same file is loaded from both node and the browser.
Each form is run once to warm up, then measured 7 times, and the median is taken. `_sim_init()` is called only once before measuring, and the runs continue from there.

```js
// N (= 2_000_000) and sink (the receiver for form B, written by Module.onSample) are defined outside this
const ringIndex = () => Module._get_ring_ptr() >>> 2;   // byte address → HEAPU32 index

const forms = {
  'A: JS calls step and get_count on every clock': () => {
    const out = new Uint32Array(1024);
    for (let i = 0; i < N; i++) { Module._step_only(); out[i & 1023] = Module._get_count(); }
    return out[(N - 1) & 1023];
  },
  'B: Wasm calls JS on every clock (EM_JS)': () => {
    Module._step_n_callback(N);
    return sink;
  },
  'E: Wasm calls JS on every clock, JS appends a record to an array': () => {
    const log = [];
    Module.onSample = (v) => { log.push({ count: v }); };
    Module._step_n_callback(N);
    Module.onSample = (v) => { sink = v; };
    return log[log.length - 1].count;
  },
  'C: JS calls step on every clock, reads the ring once at the end': () => {
    for (let i = 0; i < N; i++) Module._step();
    const ring = Module.HEAPU32.subarray(ringIndex(), ringIndex() + 1024);
    return ring[(Module._get_head() - 1) & 1023];
  },
  'D: calls step_n once, reads the ring once at the end': () => {
    Module._step_n(N);
    const ring = Module.HEAPU32.subarray(ringIndex(), ringIndex() + 1024);
    return ring[(Module._get_head() - 1) & 1023];
  },
};
```

- `HEAPU32.subarray(…)` makes no copy. It only opens a window onto the 1024 words of the ring
- Every form returns the last `count`. Each time, it was checked against the number of clocks run so far modulo 256 (all 5 forms agreed)

## Procedure

1. Get a copy of soft-fpga (0-2, 4-3). Use `counter.v` of 01-counter as the original counter
2. Make `bench/` at the top of the copy and put the C++ above and the build steps `bench/build.sh` in it. `build.sh` is the same as `scripts/build-wasm.sh` (the 01-counter build), with the harness swapped and the output set to `bench/bench.js`. The current `build-wasm.sh` reads (sources) the shared part from `scripts/_build-wasm-common.sh`, so `build.sh` reads it the same way
3. Build in the Emscripten container

   ```bash
   # bash on WSL2
   docker compose -f docker/compose.yml run --rm build-wasm bench/build.sh
   ```

4. Measure on node. The `bench.js` that Emscripten outputs is CommonJS, so use the return value of `require('./bench.js')` as `Module`, and wait for `onRuntimeInitialized` before measuring
5. Measure in the browser too. Serve `bench/` with a web server, open a page that loads `bench.js` in Chromium, and call the same functions

## What the screen should show

This exercise draws no screen. The measured numbers come back in the terminal on node and from the page in the browser. One line looks like this (the real one has tabs between the fields).

```text
D: calls step_n once, reads the ring once at the end  15.6 ms  128.4 M clk/s  7.8 ns/clk  value check OK
```

## Values to check

The median time to run 2 million clocks was converted to time per clock. It was measured 3 times over, and the range is given.
Checked by running it (Verilator 5.048, Emscripten 5.0.7, the soft-fpga `build-wasm` container. node v24.15.0, Chromium 153 (headless, Playwright 1.63). On WSL2).

| Form | node (ns/clock) | Chromium (ns/clock) | Kind |
| --- | --- | --- | --- |
| A: JS calls 2 functions on every clock | 11.4–11.7 | 13.2–14.3 | checked by running it |
| B: Wasm calls JS on every clock | 10.0–10.3 | 10.4–10.8 | checked by running it |
| E: B plus a record in a JS array | 42.7–47.1 | 27.2–29.3 | checked by running it |
| C: JS calls `step()` on every clock, the ring once at the end | 9.8–10.0 | 11.6–12.1 | checked by running it |
| D: `step_n()` once, the ring once at the end | 7.7–8.4 | 7.9–8.3 | checked by running it |

How to read it:

- The fastest is D; its time per clock is 30–40 % shorter than A. The fewer boundary crossings make the difference
- Crossing the boundary itself cost a few ns per crossing on the current V8 (the JS engine of node and Chromium). The difference between B and D (about 2–2.5 ns) corresponds to the cost of one crossing per clock
- The one that got much slower is E. When the JS side builds a record on every clock, the record costs more than the boundary. The README's "breaks down" happens with forms that do some work in JS on every clock (E, or drawing on every clock)
- The default of the 01-counter speed slider is 200 clocks per redraw. At that number, every form stays under 10 µs per redraw (calculated value: 200 × 47 ns ≒ 9.4 µs). The difference matters in examples that run hundreds of thousands of clocks per redraw, such as 06-8080 (default 100,000) and 09-pdp11 (adjusted automatically from 200,000 up to 2 million)

The number of clocks that fit in one redraw (16.7 ms at 60 Hz), from the Chromium numbers above, is as follows (calculated values).

| Form | Clocks in 16.7 ms |
| --- | --- |
| A (13.2 ns) | about 1.26 million |
| E (27.2 ns) | about 610,000 |
| D (7.9 ns) | about 2.11 million |

Drawing time also has to fit into the same 16.7 ms, so the number that can actually be run is smaller.
The 2-million-clock ceiling of 09-pdp11 fits into one redraw only in form D.

`sim_run_n` of the current 01-counter harness (with `Ring<4096, 1>` and trigger evaluation) was also measured.
The `sim.wasm` built with `scripts/build-wasm.sh` of soft-fpga ac6b663 (2026-10-13) was measured the same way as above (the median of 7, 3 times over). Checked by running it.

| Call | node (ns/clock) | Chromium (ns/clock) |
| --- | --- | --- |
| `sim_run_n(2000000)` once | 8.5–9.6 | 8.5–9.0 |
| `sim_run_n(200)` 10,000 times (2 million clocks at the screen's default speed) | 8.5–8.7 | 8.2–8.9 |

That is about 1 ns per clock longer than D in the table above. The likely cause is the trigger evaluation on every sample and the different ring structure (not measured separately). The order of forms A–E and how to read them do not change.

The numbers change with the circuit size, the machine and the browser version. To compare, measure on the same machine, changing only the form.

## Verification by simulation (including items out of scope)

Most numbers in this exercise are times measured on node and Chromium (ns per clock, number of redraws and so on). They need Emscripten and a browser, so they were not run again.
What was checked is the correctness of the values on the C++ side and the calculated values in the text. With Verilator 5.042, a PC version of the C++ of the text with only `EM_JS` and `emscripten.h` removed was built
and run for 2 million clocks (`sim/08-ring-buffer-typedarray-harness.cpp`, `sim/08-ring-buffer-typedarray-tb.cpp`). The circuit is `counter.v` of 01-counter.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| Last `count` after 2 million clocks (forms A, C, D) | equals the number of clocks run modulo 256 (128) | 128 for all | Agrees |
| `head` | 2 million | 2000000 | Agrees |
| Ring size | 1024 words | `get_ring_size()` is 1024 | Agrees |
| Clocks in 16.7 ms (calculated) | A about 1.26 million, E about 610,000, D about 2.11 million | 16.7 ms ÷ 13.2 ns = 1.26 million, ÷ 27.2 ns = 610,000, ÷ 7.9 ns = 2.11 million | Agrees |
| One redraw at the default speed (calculated) | 200 × 47 ns ≒ 9.4 µs | 9.4 µs | Agrees |
| ns per clock of each form, node vs Chromium, time of `sim_run_n` | as in the tables | needs node, Chromium and Emscripten | Out of scope |

## Sources

Original work. The design follows the README (Design notes) of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) and
`docs/01-soft-FPGA-WebAssembly-設計議論メモ.md`. The harness and the screen are `examples/01-counter` (`cxx/harness.cpp`, `web/index.html`) and the shared part `cxx/rtlscope_ring.h`;
the form of `step_n` is from `examples/09-pdp11/web/sim-worker.js`. `EM_JS` and `HEAPU32`: [the Emscripten documentation](https://emscripten.org/docs/)
(Interacting with code).
