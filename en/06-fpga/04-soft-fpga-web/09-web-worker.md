---
book: fpga
chapter: 4
id: 4-9
title: Running in a Web Worker — keeping the screen moving
tier: 200
source: 自作
board: —
device: WEB
ja: 8cd02d9879f3a9e9cd03c97af7d3ecf62bfb19d0
---

# 4-9 Running in a Web Worker — keeping the screen moving

This exercise has no wiring diagram and no Analog Discovery 3 figure. It runs inside the browser, so there is nothing to build.

A browser page runs drawing, button handling and JavaScript one after another on a single thread (the main thread).
When the circuit computation runs on the main thread for a long time, drawing and buttons wait meanwhile.
A **Web Worker** runs JavaScript and WebAssembly on a thread separate from the page. With the circuit computation moved to a Worker, the main thread handles only drawing and buttons.

In soft-fpga, 06-8080 and 09-pdp11 run in a Worker (`web/sim-worker.js`). The design memo `docs/93-sim-worker…` (full file name under Sources) decides that 01–05 also move to a Worker. On the current public page (soft-fpga ac6b663, checked on 2026-10-13), 01–05 still run on the main thread. Even after the Logic Analyzer was replaced by RTLScopeLA, the same as in 06-8080 (f2f1dd2, adc8157), the `loop()` in each example's `index.html` calls `_sim_run_n()` on every `requestAnimationFrame` and then draws.

This exercise runs the counter of 4-8 in two ways, on the main thread and in a Worker, and measures the screen update interval and the button response with headless Chromium.

## How it works

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/04-soft-fpga-web/plantuml/09-web-worker.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"

participant "Main thread\n(drawing, buttons)" as M
participant "Worker\n(circuit computation)" as W

M -> W : postMessage({type: 'start'})
loop until stopped
  W -> W : _step_n(steps)
  W -> M : postMessage({type: 'ring'})\npass a copy of the ring as Transferable
  W -> W : schedule the next simLoop\n(setTimeout or MessageChannel)
end
note over M
  On every requestAnimationFrame,
  draw the copy that arrived last.
  A button click is handled at once
end note
@enduml
```

</details>

- The Worker and the main thread do not share memory. Values are sent with `postMessage`
- What is sent is a **copy** of the ring buffer. The Worker makes the copy with `HEAPU32.slice(…)` and passes its `ArrayBuffer` as a Transferable (the second argument). Ownership of a transferred `ArrayBuffer` moves to the main thread, so its contents are not copied again
- The form of 4-8, "build a TypedArray on top of HEAPU32 and read it directly", no longer works from the main thread, because the main thread has no Wasm memory. The "notes on migration" of design memo 93 say the same

## The Worker side

A minimal version of the same form as soft-fpga's `examples/09-pdp11/web/sim-worker.js`. `bench.js` and `bench.wasm` are the ones built in 4-8 (they have `_step_n`).

```js
'use strict';
// 4-9: the Worker side. A minimal version of the same form as soft-fpga's sim-worker.js (runs with
// setTimeout(simLoop, 0) and sends a copy of the ring buffer to the main thread as a Transferable).
var Module = {
  onRuntimeInitialized: function () {
    Module._sim_init();
    ringBase = Module._get_ring_ptr() >>> 2;
    postMessage({ type: 'ready' });
  }
};
importScripts('bench.js');

var ringBase = 0, running = false, steps = 0, sched = 'timeout';

// How the next simLoop is called. setTimeout(…, 0) waits 4 ms once nesting gets deep, so
// 06-8080's sim-worker.js signals itself through a MessageChannel at top speed
var mc = new MessageChannel();
mc.port2.onmessage = function () { simLoop(); };
function scheduleNext() {
  if (sched === 'mc') mc.port1.postMessage(null);
  else setTimeout(simLoop, 0);
}

function simLoop() {
  if (!running) return;
  Module._step_n(steps);
  var snap = Module.HEAPU32.slice(ringBase, ringBase + 1024);   // make a copy
  postMessage({ type: 'ring', head: Module._get_head() >>> 0, snap: snap.buffer }, [snap.buffer]);
  scheduleNext();
}

self.onmessage = function (e) {
  if (e.data.type === 'start') { steps = e.data.steps; sched = e.data.sched || 'timeout'; running = true; simLoop(); }
  if (e.data.type === 'stop') running = false;
};
```

- `var Module = {…}` comes before `importScripts('sim.js')`, the same as in soft-fpga's `sim-worker.js`. The Emscripten output uses a `Module` that already exists
- Each time, `simLoop` schedules the next call with `setTimeout` or `MessageChannel` and lets go for a moment. Each time it lets go, messages such as `stop` from the main thread arrive. A `while` loop that never stops could not receive `stop`
- 09-pdp11 uses `setTimeout(simLoop, 0)`; 06-8080 uses `MessageChannel` at top speed

## The main-thread side

The two ways of running that are compared. The drawing `draw()` only draws one line of the ring's low bits on a canvas (the current 01-counter screen has RTLScopeLA draw lanes such as count, rst and b7–b0, so drawing costs more than this).
`record()` records the times at which `requestAnimationFrame` is called for 3 seconds and calls `onFrame` each time.

```js
// Run on the main thread: call step_n(steps) before each draw, then draw
async function runMain(steps, durationMs) {
  await new Promise((res) => {
    if (window.Module && Module.calledRun) return res();
    window.Module = { onRuntimeInitialized: res };
    const s = document.createElement('script'); s.src = 'bench.js'; document.body.appendChild(s);
  });
  Module._sim_init();
  const base = Module._get_ring_ptr() >>> 2;
  const h0 = Module._get_head();
  const r = await record(durationMs, () => {
    Module._step_n(steps);
    draw(Module.HEAPU32.subarray(base, base + 1024), Module._get_head());
  });
  return summary(r, Module._get_head() - h0);
}

// Run in a Worker: the main thread only draws the copies that arrive
async function runWorker(steps, durationMs, sched) {
  const w = new Worker('demo-worker.js');
  await new Promise((res) => { w.onmessage = (e) => { if (e.data.type === 'ready') res(); }; });
  let last = null;   // the copy of the ring that arrived last (head is the number of clocks counted in the Worker)
  w.onmessage = (e) => { if (e.data.type === 'ring') last = e.data; };
  w.postMessage({ type: 'start', steps, sched });
  const r = await record(durationMs, () => { if (last) draw(new Uint32Array(last.snap), last.head); });
  w.postMessage({ type: 'stop' });
  w.terminate();
  return summary(r, last ? last.head : 0);
}
```

Running on the main thread is the same as `loop()` of the 01-counter screen (run, then draw, on each draw). Running in a Worker is the same as the 09-pdp11 screen (`js/sft-pdp11-worker-bridge.js`): the copies that arrive are drawn on `requestAnimationFrame`.

## Procedure

1. In `bench/` of 4-8, put the `demo-worker.js` above and a page `worker-demo.html` that has `runMain` and `runWorker`. Put one canvas and one button on the page, and record the time on the button's `click`
2. Serve `bench/` with a web server (`python3 -m http.server`). A Worker cannot be created from `file://`, so always open the page through a web server
3. Open Chromium headless with Playwright and call `runMain(steps, 3000)` and `runWorker(steps, 3000, sched)`. One second after the start, press the button 5 times and measure the time from each press until its handling finishes
4. Compare `steps` (the number of clocks run at a time) at 200, 2 million and 12 million. 200 is the 01-counter default. 12 million was chosen so that one `_step_n` takes about 100 ms (calculated from about 8 ns per clock for form D of 4-8)

To see the screen with your own eyes, open `worker-demo.html` in a browser and type `runMain(12000000, 3000)` in the Console of the developer tools. Press the button right after typing it and you see the response lag.

## What the screen should show

- Main thread with `steps` = 12 million: the canvas line is redrawn only about 10 times a second and moves jerkily. When you press the button, the mark that shows the press appears late
- Worker with `steps` = 12 million: the canvas is redrawn 60 times a second. The button responds at once
- With `steps` = 200, either way shows no visible difference

## Values to check

Run and checked (the same `bench.wasm` as 4-8, Chromium 153 (headless Playwright 1.63), on WSL2). Measured 3 times; all 3 showed the same trend. The table below gives the numbers of the run made with the code shown here.

| steps | How it runs | Draws (per second) | Median draw interval | Longest interval | Button response (median) | Circuit clocks (per second) |
| --- | --- | --- | --- | --- | --- | --- |
| 200 | Main thread | 60.1 | 16.7 ms | 20.6 ms | 1 ms | 12 thousand |
| 200 | Worker (setTimeout) | 60.5 | 16.7 ms | 17.9 ms | 1 ms | 48 thousand |
| 200 | Worker (MessageChannel) | 60.3 | 16.7 ms | 24.2 ms | 1 ms | 22.4 million |
| 2 million | Main thread | 58.7 | 16.7 ms | 24.2 ms | 17 ms | 117 million |
| 2 million | Worker (setTimeout) | 60.6 | 16.7 ms | 17.2 ms | 1 ms | 97 million |
| 2 million | Worker (MessageChannel) | 60.4 | 16.7 ms | 17.1 ms | 1 ms | 120 million |
| 12 million | Main thread | 10.1 | 102.4 ms | 115.7 ms | 104 ms | 121 million |
| 12 million | Worker (setTimeout) | 60.3 | 16.7 ms | 17.1 ms | 1 ms | 116 million |
| 12 million | Worker (MessageChannel) | 60.4 | 16.7 ms | 18.0 ms | 1 ms | 119 million |

- "Button response" is the time from Playwright sending a mouse click until Chromium reports that it has finished handling it. All 5 presses reached the `click` handler. A press can be late, but it is not lost
- Running 12 million clocks at a time on the main thread drops drawing to about 10 times a second and delays the button response by about 100 ms. The time of one `_step_n` (about 100 ms) is exactly what drawing and the button wait for
- Moved to a Worker, the same 12 million clocks still give 60 draws, and the button response stays at 1–2 ms. The circuit clock rate is almost the same
- A Worker run with `setTimeout(…, 0)` is slow when few clocks are run at a time. With `steps` = 200 it reaches 48 thousand clocks a second, which means `simLoop` runs only 240 times a second. Nested `setTimeout` waits 4 ms (an HTML rule). Scheduling with `MessageChannel` raised the same 200 to 22.4 million clocks. This is why 06-8080 uses `MessageChannel` at top speed

The numbers change with the machine and the browser version. Headless Chromium does not draw to a screen, so its drawing cost differs from a browser that shows the screen. To compare, use the same machine and change only the way of running.

## What has not been checked

- Not measured on the soft-fpga 06-8080 and 09-pdp11 screens themselves. Both need submodules fetched and disks prepared. Here the measurement used `demo-worker.js`, a minimal version of the same form
- Not tried: the form in which the main thread and the Worker share memory with `SharedArrayBuffer` (named in design memos 01 and 93). It needs a web server that returns the COOP and COEP headers

## Verification by simulation (not applicable)

This exercise consists only of numbers measured with headless Chromium on the behavior of Web Worker and `requestAnimationFrame`; it has no numbers that an HDL simulation can check.
It needs a browser and the Emscripten `bench.wasm`, so it was not run again. Only the calculated values in the text were reread.

| Item | Value in the text | Reread | Verdict |
| --- | --- | --- | --- |
| Time of `_step_n` for 12 million clocks | about 100 ms | 12 million × about 8 ns = about 96 ms (from the value of form D of 4-8) | Agrees |
| Clocks with `setTimeout` and `steps` = 200 | 48 thousand a second, 240 times | with a 4 ms wait, at most 250 times a second, so 250 × 200 = 50 thousand. 240 times × 200 = 48 thousand | Agrees |
| Draws, intervals, button response, effect of `MessageChannel` | as in the table | needs a browser | Not applicable |

## Sources

Original work. The form follows `examples/09-pdp11/web/sim-worker.js`,
`examples/06-8080/web/sim-worker.js` and `js/sft-pdp11-worker-bridge.js` of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga). The migration plan is
`docs/93-sim-worker化とrtlscope-log設計.md` in the same repository. Web Worker and Transferable:
[MDN Web Workers API (in Japanese)](https://developer.mozilla.org/ja/docs/Web/API/Web_Workers_API);
the 4 ms of nested `setTimeout`: [HTML Standard, timers](https://html.spec.whatwg.org/multipage/timers-and-user-prompts.html#timers).
