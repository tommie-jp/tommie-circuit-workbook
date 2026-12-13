---
book: fpga
chapter: 4
id: 4-10
title: When memory grows, views are cut off
tier: 200
source: 自作
board: —
device: WEB
ja: eaf1573af03adc5b10091ddd46982bc0955e6f63
---

# 4-10 When memory grows, views are cut off

This exercise has no wiring diagram and no Analog Discovery 3 figure. It runs inside the browser, so there is nothing to build.

Every soft-fpga example is built with `-s ALLOW_MEMORY_GROWTH=1`, a setting that lets the WebAssembly memory grow when it runs short.
4-1 noted that the README says that with this setting "old access handles become invalid when memory grows".
This exercise reproduces that with a small program and takes the numbers before and after growth. It then reads from the real code how the soft-fpga screens rebuild their access handles.

## What happens

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/04-soft-fpga-web/plantuml/10-memory-growth-views.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"

participant "JS" as JS
participant "Emscripten\nruntime (sim.js)" as RT
participant "Wasm memory\n(WebAssembly.Memory)" as MEM

JS -> JS : ringOld = new Uint32Array(\n  Module.HEAPU32.buffer, ptr, 1024)
JS -> RT : _grab(32 MB)\nWasm malloc runs short\nand calls emscripten_resize_heap
RT -> MEM : memory.grow(pages)
MEM -> MEM : replaced by a new ArrayBuffer.\nThe old ArrayBuffer is detached
RT -> RT : updateMemoryViews()\nrebuilds Module.HEAPU32 on the new buffer
JS -> JS : ringOld.length is 0.\nringOld[5] is undefined
JS -> JS : ringNew = new Uint32Array(\n  Module.HEAPU32.buffer, ptr, 1024)
@enduml
```

</details>

- JS sees the Wasm memory as one `ArrayBuffer`. When `memory.grow()` grows it, the `ArrayBuffer` is replaced by a new one and the old one is **detached**. A detached `ArrayBuffer` has length 0
- A TypedArray view built on the old `ArrayBuffer` also gets length 0. Reading it by index returns `undefined`. No exception is thrown
- Right after growing, the Emscripten runtime calls `updateMemoryViews()` and rebuilds `Module.HEAPU32` and the others on the new `ArrayBuffer` (checked in `growMemory` inside `sim.js`). If a JS variable holds an old view, only that variable stays old
- Addresses (pointers) inside Wasm do not change. The ring buffer address `ptr` is the same after growth. Only the JS views are rebuilt

## C++

As in the soft-fpga harness, the ring buffer is a static array. `grab()` takes a large block of memory and makes the memory grow.

```cpp
// 4-10: check that when memory grows, a TypedArray view that JS built earlier is cut off.
#include <emscripten.h>
#include <emscripten/heap.h>
#include <stdint.h>
#include <stdlib.h>

static const int RING_SIZE = 1024;
static uint32_t ring[RING_SIZE];   // a static array, as in the soft-fpga harness

extern "C" {

EMSCRIPTEN_KEEPALIVE uint32_t* get_ring_ptr() {
    for (int i = 0; i < RING_SIZE; i++) ring[i] = 1000 + i;
    return ring;
}

// take bytes. If memory runs short, the Wasm memory grows
EMSCRIPTEN_KEEPALIVE void* grab(uint32_t bytes) { return malloc(bytes); }

EMSCRIPTEN_KEEPALIVE uint32_t heap_size() { return (uint32_t)emscripten_get_heap_size(); }

}
```

The build steps `grow/build.sh`. With the same flags as soft-fpga's `scripts/build-wasm.sh`, it builds two versions, `ALLOW_MEMORY_GROWTH` 1 and 0.

```bash
#!/bin/bash
# called from /work/grow inside the container
set -euo pipefail
cd /work/grow
for g in 1 0; do
  em++ -O2 grow.cpp \
    -s EXPORTED_FUNCTIONS='["_get_ring_ptr","_grab","_heap_size"]' \
    -s EXPORTED_RUNTIME_METHODS='["HEAPU32"]' \
    -s ALLOW_MEMORY_GROWTH=$g -s EXIT_RUNTIME=0 \
    -o grow$g.js
done
ls -l grow*.js grow*.wasm
```

## JS

Read it with node. Before growth, hold two views (the whole `HEAPU32` and a view of only the ring); after taking 32 MB, look at them again.

```js
// node grow.mjs [1|0]  — 1 = load grow1.js built with ALLOW_MEMORY_GROWTH=1
import { createRequire } from 'node:module';
const require = createRequire(import.meta.url);
const g = process.argv[2] ?? '1';
const Module = require(`./grow${g}.js`);
await new Promise((resolve) => { Module.onRuntimeInitialized = resolve; });

const MB = 1024 * 1024;
const ptr = Module._get_ring_ptr();
const heapOld = Module.HEAPU32;                                  // the whole view
const ringOld = new Uint32Array(Module.HEAPU32.buffer, ptr, 1024); // a view of only the ring

const show = (label) => console.log(label, {
  heapSize_MB: Module._heap_size() / MB,
  'heapOld.byteLength': heapOld.byteLength,
  'ringOld.byteLength': ringOld.byteLength,
  'ringOld.length': ringOld.length,
  'ringOld[5]': ringOld[5],
  'ringOld.buffer.detached': ringOld.buffer.detached,
  'Module.HEAPU32.byteLength': Module.HEAPU32.byteLength,
  'same buffer?': ringOld.buffer === Module.HEAPU32.buffer,
});

console.log(`ALLOW_MEMORY_GROWTH=${g}, node ${process.version}, ring address ${ptr}`);
show('before growth');
let p = 0;
try {
  p = Module._grab(32 * MB);
  console.log('took 32 MB: address', p);
} catch (e) {
  console.log('could not take 32 MB:', String(e).slice(0, 120));
}
show('after taking');

// rebuild the access handle: read Module.HEAPU32 again and build a view from the same address
const ringNew = new Uint32Array(Module.HEAPU32.buffer, ptr, 1024);
console.log('rebuilt view', { 'ringNew.length': ringNew.length, 'ringNew[5]': ringNew[5] });
```

## Procedure

1. Make `grow/` directly under your copy of soft-fpga and put the `grow.cpp`, `build.sh` and `grow.mjs` above in it. Put a `package.json` containing only `{"type":"commonjs"}` in `grow/` (so that the Emscripten output `grow1.js` is loaded as CommonJS)
2. Build in the Emscripten container

   ```bash
   # bash on WSL2
   docker compose -f docker/compose.yml run --rm build-wasm grow/build.sh
   ```

3. Run both versions with node

   ```bash
   # bash on WSL2
   cd grow
   node grow.mjs 1
   node grow.mjs 0
   ```

## What the screen should show

This exercise draws no screen. Read the numbers printed in the terminal. If a view were cut off in a soft-fpga screen, all logic analyzer lines would stick at the 0 level.
The 01-counter Logic Analyzer (the shared component RTLScopeLA, `js/rtlscope-la.js`) takes each bit from the ring view `heapu32` with `(heapu32[idx] >> sig.bit) & 1`. A cut-off view returns `undefined`, and `(undefined >> bit) & 1` is 0. The README's "the display disappears while running" describes this appearance.

## Values to check

Run and checked (Emscripten 5.0.7, soft-fpga's `build-wasm` container, node v24.15.0).

With `ALLOW_MEMORY_GROWTH=1`:

| What to look at | Before growth | After taking 32 MB |
| --- | --- | --- |
| Wasm memory (`emscripten_get_heap_size()`) | 16.125 MB | 32.125 MB |
| Held `heapOld.byteLength` | 16,908,288 | 0 |
| Held `ringOld.byteLength` | 4096 | 0 |
| `ringOld.length` | 1024 | 0 |
| `ringOld[5]` | 1005 | `undefined` |
| `ringOld.buffer.detached` | `false` | `true` |
| Current `Module.HEAPU32.byteLength` | 16,908,288 | 33,685,504 |
| `ringOld.buffer === Module.HEAPU32.buffer` | `true` | `false` |
| `ringNew[5]` of the rebuilt view | — | 1005 |

- After growth, both held views had length 0. No exception was raised. Reading on without noticing mistakes `undefined` for 0
- The ring address was 1040 both before and after growth. A view rebuilt at the same address from `Module.HEAPU32.buffer` read the original value 1005

With `ALLOW_MEMORY_GROWTH=0`, trying to take 32 MB stopped with `Aborted(OOM)`. The memory stays at 16.125 MB and the views are not cut off. The no-growth setting spares you the worry about views, but stops when memory runs short.

The 01-counter on the soft-fpga public page (ac6b663, a ring of 4096 samples) was opened in Chromium (headless) and run for 3 seconds at speed 2000 (2026-10-13). `Module.HEAPU32.byteLength` was 16,908,288 both before and after, so the memory did not grow (366,000 clocks). A small circuit almost never grows. 09-pdp11 sets `INITIAL_MEMORY` to 64 MB (`67108864`) and then allows growth (`scripts/build-wasm-09.sh`).

## How the soft-fpga screens rebuild their views

They do not hold a view for long; they **read `Module.HEAPU32` again every time they use it**. The runtime rebuilds `Module.HEAPU32` every time it grows, so reading it again every time always gives a fresh view.

- `web/index.html` of 01–05: call `draw()` of `js/sft-la-glue.js`, the shared component that assembles the Logic Analyzer, on every draw. `draw()` rebuilds `M.HEAPU32.subarray(ringBase, …)` each time with `ringView()` and passes it to RTLScopeLA's `update()`. The source comment also says "fetch it again every time, because memory growth replaces HEAPU32". The only thing remembered at the start is `ringBase`, the address divided by 4 (a number)
- RTLScopeLA remembers the view it received (`_lastHeapu32`) for redrawing when the mouse shifts the display. However, `loop()` of the 01–04 screens calls `draw()` every frame even while stopped. 05-dormann always calls `draw()` after running the circuit and after a reset. In every example, the remembered view is replaced by a new one after Wasm has run
- `sim-worker.js` of 06-8080 and 09-pdp11: each time it sends, it makes a copy from `Module.HEAPU32` with `.slice()` (4-9). A view on `Module.HEAPU8.buffer` is also built where it is used and `.slice()`d at once

The README (the Japanese version `README.ja.md`) also says "JS does not keep access handles; every time it draws, it fetches `Module.HEAPU32` again before reading" (it took its current form in a70e845; before that it said "the harness watches for growth and regenerates the views"). Instead of watching whether memory grew, it reads again on every draw.

Two rules for writing your own screen:

1. You may remember addresses (numbers). Do not remember views (TypedArrays)
2. Read `Module.HEAPU32` and the others again every time you draw or send

## Verification by simulation (including items out of scope)

This exercise is about Emscripten's `ALLOW_MEMORY_GROWTH` and reading from node; it has no numbers that an HDL simulation can check.
The Emscripten container was not run, so the numbers in the text (16.125 MB, 16,908,288, 33,685,504, address 1040 and so on) were not rerun.
Only the core of the mechanism was checked: the same steps were reproduced without Emscripten, using `WebAssembly.Memory` in node (v22.23.0) (sim/10-memory-growth-views-tb.mjs).

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| `ringOld` before growth | `byteLength` 4096, `length` 1024, `[5]` = 1005 | same | Agrees |
| Whole view before growth | 16,908,288 bytes (258 pages = 16.125 MB) | 16,908,288 | Agrees |
| Old views after `memory.grow()` | length 0, `[5]` is `undefined`, no exception | same; `buffer.detached` is `true` | Agrees |
| Comparison corresponding to `ringOld.buffer === Module.HEAPU32.buffer` | `false` | `false` | Agrees |
| View rebuilt from the same address | `ringNew[5]` = 1005 | 1005 | Agrees |
| Size after taking 32 MB in Emscripten, `Aborted(OOM)` with `ALLOW_MEMORY_GROWTH=0` | as in the table | needs the Emscripten container | Not applicable |
| Memory not growing on the public page, rereading in `js/sft-la-glue.js` | as in the text | needs a browser | Not applicable |

## Sources

Original work. How soft-fpga does it: the README (Design notes) of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga),
`examples/01-counter/web/index.html`, `js/sft-la-glue.js`, `js/rtlscope-la.js`, `examples/09-pdp11/web/sim-worker.js`,
`scripts/build-wasm*.sh`. The rules for memory growth:
[MDN WebAssembly.Memory.prototype.grow() (in Japanese)](https://developer.mozilla.org/ja/docs/WebAssembly/Reference/JavaScript_interface/Memory/grow) and
[Emscripten settings (ALLOW_MEMORY_GROWTH)](https://emscripten.org/docs/tools_reference/settings_reference.html#allow-memory-growth).
