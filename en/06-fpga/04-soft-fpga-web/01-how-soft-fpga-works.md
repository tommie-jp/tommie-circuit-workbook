---
book: fpga
chapter: 4
id: 4-1
title: How soft-fpga works — Verilog → Verilator → Emscripten → browser
tier: 50
source: 自作
board: —
device: WEB
ja: b6d5a779775437bca5dccb1e8c2ffc5d1c511067
---

# 4-1 How soft-fpga works — Verilog → Verilator → Emscripten → browser

This exercise has no wiring diagram and no Analog Discovery 3 figure. It runs inside the browser, so there is nothing to build.

In 0-5 you watched the counter waveform scroll by in the browser.
This exercise reads the path the waveform takes before it appears. Knowing the stages on the way tells you what to change when you swap in your own Verilog in 4-3.

## The path

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/04-soft-fpga-web/plantuml/01-how-soft-fpga-works.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "counter.v\n(Verilog)" as V #FFF8E1
rectangle "Verilator\nturns Verilog into a C++\nmodel (Vcounter)" as VL #E8F0FE
rectangle "harness.cpp\nstep() advances 1 clock,\nstores values in a ring buffer" as H #E8F0FE
rectangle "Emscripten (em++)\nturns C++ into WebAssembly\n→ sim.wasm and sim.js" as EM #E8F0FE
rectangle "index.html\ndraws at 60 Hz (canvas)\nreads the ring buffer" as WEB #E6F4EA

V --> VL
VL --> H : Vcounter.h
H --> EM
EM --> WEB : _sim_run_n()\n_get_ring_ptr()\n_get_head()
@enduml
```

</details>

## What each stage does

| Stage | File | Job |
| --- | --- | --- |
| Verilog | `verilog/counter.v` | the circuit itself. Ports are `clk` `rst` `count` |
| Verilator | (generated automatically in `obj_dir_01/`) | turns the Verilog into the C++ class `Vcounter`. Put a value into `top->clk` and call `eval()`, and one evaluation of the circuit runs |
| Harness | `cxx/harness.cpp` | `sim_init()` resets; `step()` advances 1 clock and keeps one sample of `count` and `rst`. `sim_run_n(n)` runs `step()` n times in one call, and `reset_sim()` resets while keeping the history. Samples are written in order into a ring buffer of 4096 entries. The ring buffer and the trigger are handled by the shared part `cxx/rtlscope_ring.h` |
| Emscripten | `scripts/build-wasm.sh` | turns the C++ above and the Verilator parts into WebAssembly and outputs `sim.wasm` and `sim.js`. The steps shared by every example are in `scripts/_build-wasm-common.sh` |
| Screen | `web/index.html` | loads `sim.js`; on each redraw, at about 60 Hz, it calls `sim_run_n()` once, then reads the ring buffer and draws on a canvas. Drawing is done by the shared part `js/rtlscope-la.js` (the same Logic Analyzer as 06-8080) |

### The ring buffer

Each call of `step()` writes one value of `count` into the ring buffer and increments the write count (`head`) by 1.
The buffer holds 4096 entries; when it is full, new values overwrite the oldest. The screen reads and draws only the latest part.
The writing is done by `record()` in `cxx/rtlscope_ring.h`. Cut down to fit 01-counter, where one sample is one word (32 bits), it becomes the following two lines.

```cpp
buf_[head_ & (SIZE - 1)] = w[0];   // w[0] is count (bits 0-7) and rst (bit 8)
head_++;
```

`head_ & (SIZE - 1)` works because 4096 is a power of 2; it equals the remainder of `head_` divided by 4096.

### Why JavaScript is not called on every clock

Each call across the boundary between WebAssembly and JavaScript has a cost.
Passing values to the screen on every clock cannot keep up when the number of clocks grows.
So soft-fpga stores values in a buffer on the WebAssembly side, and JavaScript reads that buffer directly only once per redraw (design notes in the soft-fpga README).
Advancing the clock follows the same idea: the screen calls `sim_run_n()` once per redraw, and the hundreds of `step()` calls run inside WebAssembly.

One more point. With the setting that lets browser memory grow (`ALLOW_MEMORY_GROWTH=1`), old views become invalid when the memory grows.
The README says the screen side watches for this and rebuilds its views. You will meet this topic when you load larger circuits from 4-3 on, so keep it in the back of your mind.

## Build essentials

The Docker `build-wasm` container made in 0-2 has Emscripten.

```bash
# bash on WSL2
docker compose -f docker/compose.yml run --rm build-wasm scripts/build-wasm.sh
```

`scripts/build-wasm.sh` builds only 01-counter and needs no submodules. The output is `sim.js` and `sim.wasm` in `examples/01-counter/web/`.

The detailed steps are done in 4-3 while swapping in your own Verilog. The soft-fpga repository holds the steps themselves, so this book does not copy them.

## Values to check

The following were checked by actually running them (soft-fpga ac6b663, 2026-10-12. Verilator 5.048, Emscripten 5.0.7, the soft-fpga `build-wasm` container. Checked with Playwright's Chromium, on both the public page and a local build).

| Where to look | Value |
| --- | --- |
| Ring buffer size (`_get_ring_size()`) | 4096 |
| Default of the speed slider | 200 (number of `step()` calls per redraw) |
| `cycles` after running for half a second | 6002 (2 samples of the reset on opening + 200 × about 30 redraws) |
| Size of `sim.wasm` for 01-counter | 147,688 bytes (local build. The one on the public page is 147,071 bytes) |

The size of `sim.wasm` changes with the versions and optimization settings used.

## Verification by simulation (including items out of scope)

soft-fpga ac6b663 (the same version as the text of 4-1) was checked out locally, and 01-counter was built and checked with Verilator for the PC (5.042).
Turning it into WebAssembly with Emscripten and drawing in the browser cannot run in this environment, so they were not checked.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| Ring buffer size | 4096 | `cxx/harness.cpp` has `rtlscope::Ring<4096, 1>`, `js/sft-counter-la-defs.js` has `ringSize: 4096` | Agrees |
| Default of the speed slider | 200 | `value="200"` in `web/index.html` | Agrees |
| Layout of a sample | `count` (bits 0–7) and `rst` (bit 8) | same as `record_sample()` in `harness.cpp` | Agrees |
| Number of reset samples on opening | 2 | `head` right after `sim_init()` is 2 (the PC self-test prints `OK: all checks passed`) | Agrees |
| The form `head_ & (SIZE - 1)` | 4096 is a power of 2 | a `static_assert` requires a power of 2 | Agrees |
| `cycles` = 6002 after half a second, size of `sim.wasm` | 6002, 147,688 bytes | needs a browser and Emscripten | Out of scope |

## Sources

Original work. The structure follows the README (Design notes) of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga),
`examples/01-counter` (`cxx/harness.cpp`, `web/index.html`) and `scripts/build-wasm.sh`.
Verilator: [the Verilator guide](https://veripool.org/guide/latest/). Emscripten: [the Emscripten documentation](https://emscripten.org/docs/).
