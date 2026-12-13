---
book: fpga
chapter: 12
id: 12-10
title: Watching the Pong signals with the Logic Analyzer — stopping with a trigger while you play
tier: 300
source: 自作。画面とボタンの付け方は tommie-jp/soft-fpga (MIT) の examples/02-traffic-fsm に倣った
board: —
device: WEB
ja: 4dbab4ee4d0e32ad283c7320abbd593f3cf71a0a
---

# 12-10 Watching the Pong signals with the Logic Analyzer — stopping with a trigger while you play

This exercise has no wiring diagram, Analog Discovery 3 figure or logic analyzer figure. It runs in the browser and nothing is built: it uses the circuit of 12-3 as it is and adds only a way of measuring.

In 12-3, a Pong that runs on counters and comparators alone was written in Verilog and made playable in the browser with soft-fpga.
This exercise uses the Logic Analyzer attached under that public page (<https://tommie-jp.github.io/soft-fpga/91-pong/>)
to watch the ball, paddle, score and sound signals while you play. Set a trigger, stop at the moment the ball is returned or a sound plays, read the waveforms before and after, and resume.

## Viewing with the Logic Analyzer

Under the public page there is the soft-fpga Logic Analyzer (the same screen as 4-2 in Chapter 4). The `pong.v` of 12-3 is unchanged: the harness reads the internal registers from Verilator's `rootp`
and records them in a ring buffer of 3 words per sample (the `harness.cpp` of 12-3 is the minimal version without the recording).

**This is where it differs from other RTL simulation.** An iverilog or Verilator testbench runs for a fixed length to the end, writes a VCD,
and you open it afterwards in a waveform viewer (GTKWave and the like, 3-2, 0-6). What you see is only the finished record for the inputs written into the testbench beforehand.
In soft-fpga, the circuit keeps running in the browser, and the Logic Analyzer captures and draws its signals **while it is running**.
Move a paddle with the buttons and the waveform of `pl` changes on the spot. When the ball will be returned is not decided in advance, but set a trigger on `hit_l` and wait, and
it stops at the moment of the return and keeps the waveforms before and after. The same way of working as putting a logic analyzer on a board is possible with neither an FPGA nor an instrument.

"Real time" here means running in step with the time of the person playing. It is not the clock speed of the circuit.
One screen of 19 200 clocks is run in one browser redraw (about 16.7 ms), so the clock corresponds to about 1.15 MHz (slower than the 25.175 MHz of VGA).

**Hover the mouse over a signal name** at the left of the waveforms (long-press on a smartphone) to see the signal name, full name, width and value format, and a description (for example, `bx` is "horizontal position of the ball (left edge), 8 bits, Dec"). On the English page it appears in English.

Choose one of 2 ways of recording in the page's "Logic Analyzer recording" setting.

| Recording | 1 sample | What you see | When to use |
| --- | --- | --- | --- |
| per screen (default) | the clock after the last pixel of the screen | `bx` `by` `left` (ball), `pl` `pr` (paddles), `sl` `sr` (score), `hit_l` `hit_r` `out_l` `out_r` (events), `snd_kind` (sound that plays on the next screen) | ball movement and the moment a point is scored. 4096 screens (about 68 seconds) are kept |
| per clock | every clock | `h` `v` `pixel` `line_end` `frame_end`, `sound` (square wave to the speaker) | scan lines. One screen is 19 200 clocks and the ring holds 4096, so about 25 lines |

Examples of what to look at:

- **The moment the ball is returned by the left paddle**: in "per screen", on the screen after the `hit_l` pulse, `left` goes from 1 to 0 and `bx` starts to increase
- **The moment a point is scored**: on the screen after the `out_l` pulse, `sr` goes up by 1 and `bx` and `by` return to the center (78, 58)
- **Faster vertically**: returning with the end of the paddle sets `fast` to 1, and `by` moves by 2 per screen
- **Sound**: in "per screen", `snd_kind` becomes 1 on the screen after the `hit_l` pulse and returns to 0 after one screen. After `out_l`, 2 lasts for 16 screens (the value is shown as a number 0, 1 or 2). In "per clock", trigger on the rising edge of `sound` to see the square wave itself (every 16 lines for a hit, every 32 lines for wall and point)
- **Edges of the shapes**: in "per clock", trigger on the rising edge of `pixel` to see where a line enters a wall, paddle, net or ball. You also see the ramp of `h` counting 0–159 and the step where `line_end` raises `v` by 1

### Stopping with a trigger and resuming

1. **Set the trigger**: open "⚙ Trigger ▾". **Choose common conditions from the "Preset" list at the start** (table below). Choosing one fills the fields to the right. To set it by hand, choose from left to right: the signal (for example `sr[7:4]`), the condition (`==` for a value, `↑` rising, `↓` falling), for `==` the value (hex, for example `3`), and post (how many samples to record after firing before stopping, for example `5`). Press **Set** to start waiting for that condition
2. **Wait**: the game keeps running and fires the moment the condition is met. After post samples have been recorded, the LA stops (the toolbar's "❄ Freeze" changes to "▶ Thaw") and the game stops too ("Pause" changes to "Run"). The waveform on the stopped screen keeps before and after the firing, and a red vertical line marks the firing position
3. **Read the waveform**: while stopped, look as long as you like with "«" "‹" "›" "»", the zoom "−" "+", and the markers (A, B, C). The game does not advance
4. **Resume**: **press "Run"** or the LA's **"▶ Thaw"**. Either one unfreezes the LA ("▶ Thaw" goes back to "❄ Freeze"), arms it again, and the game continues. It waits for the next one with the same trigger condition
5. **Stop using it**: "Clear" removes the trigger condition. After that it does not stop

There are 7 presets (typical trigger settings). Choosing one only fills the fields: **press Set yourself** (you can check the values before starting to wait).
If you touch a field by hand, the preset display goes back to "(manual)". The last preset chosen is in the fields even after the page is reopened (the browser's localStorage).

| Preset | Signal and condition | post | Recording |
| --- | --- | --- | --- |
| hit (sound of a return by a paddle) | `snd_kind == 1` | 3 | per screen |
| wall and point sound | `snd_kind == 2` | 3 | per screen |
| returned by the left paddle | rising edge of `hit_l` | 3 | per screen |
| right scored (ball past the left edge) | rising edge of `out_l` | 5 | per screen |
| left score reached 9 | `sl == 9` | 0 | per screen |
| sound square wave (per clock) | rising edge of `sound` | 2000 | per clock |
| start of the screen (per clock) | rising edge of `frame_end` | 2000 | per clock |

- Choosing a preset whose "Recording" differs from the current one also switches the Logic Analyzer's recording (because a per-clock preset shows nothing while recording per screen)
- The presets are written in `PONG_TRIGGER_PRESETS` of `js/sft-pong-la-defs.js` of soft-fpga. The pages of 06-8080 and 09-pdp11 use the same component (`js/sft-trigger-presets.js`)

**To stop when a sound plays**, choose the signal to match the way of recording (the same as the presets "hit", "wall and point sound" and "sound square wave").

| Recording | Signal | Condition | value | What you see |
| --- | --- | --- | --- | --- |
| per screen (default) | `snd_kind[22:21]` | `==` | `1` (hit) or `2` (wall, point) | the movement of the ball, paddles and score just before the sound. It fires on the screen after the `hit_l` or `out_l` pulse |
| per clock | `sound` | `↑` rising | — (post about 2000) | the square wave itself. It rises every 16 lines (2 560 clocks) for a hit, every 32 lines for wall and point |

- In per-screen mode do not choose `sound`. The sample is taken on the clock after the last pixel of the screen (h = 0, v = 0), so `v[3]` and `v[4]` are both 0 and `sound` is **always 0**: the square wave cannot be seen. Look at the square wave in per-clock mode
- The value of `snd_kind` is in hex. `1` is a hit, `2` is wall and point. The point sound lasts 16 screens, but `==` does not fire again while the match continues, so it stops only once, at the start of the sound (the `↑` rising condition on this signal is not used because which bit of a multi-bit signal it looks at has not been checked; use `==`)
- Stopping on a hit needs a rally. Both sides start with AUTO on, so you can try it right after opening the page. If you turn AUTO off, play by hand, and turn it on again partway, there may be no rally and one side may keep losing points (from the position right after reset they rally)
- Procedure checked: with AUTO on both sides, Set `snd_kind == 1` → it stopped on the 39th screen. In per-clock mode, `↑` rising of `sound` (post 2000) → it stopped and the square wave was visible.
  The same with presets: choosing "hit" set the fields to `snd_kind` `==` `1` post `3`, and Set stopped it on the 39th screen. Choosing "sound square wave" switched the recording to per clock, and Set stopped it. After reopening the page, the last preset was back in the fields

- When the condition is `==`, **it does not fire again while the match continues**. If you resume after stopping at `sr == 3`, it does not stop until `sr` becomes 4 and comes back to 3 (through the 0 after 9)
- "▶ Thaw" after a trigger stop also continues the game. **After a manual "Pause"**, pressing "❄ Freeze" and "▶ Thaw" does not make the game advance by itself (press "Run")
- To stop by hand, press "Pause" on the screen. The game stops, so the LA recording stops too (no new samples come in). "Run" continues from there
- The procedure above was checked by opening the public page in a browser, stopping with a value trigger `sr[7:4] == 3`, resuming with "Run" and seeing the screen keep advancing (Chromium under Playwright).
  The same method checked that pressing "Run" unfreezes and `frames` keeps increasing, that "▶ Thaw" also continues (from the version of 2026-10-15; before that it only unfroze and the game stayed stopped), that Freeze → Thaw after a manual "Pause" does not advance, that it does not stop after "Clear", and that the record does not grow during "Pause"

The waveforms of this Logic Analyzer were checked by opening the page in a browser (Chromium under Playwright: about 180 samples in 3 seconds in per-screen mode, about 1.8 million samples in 1.5 seconds in per-clock mode).
They are waveforms of the Verilator model on a PC, not of hardware.

## Values to check

| What to look at | Value | Kind |
| --- | --- | --- |
| speed corresponding to the circuit clock | about 1.15 MHz (one screen of 19 200 clocks run in one redraw of about 16.7 ms) | calculated value |
| length kept in the per-screen record | 4096 screens (about 68 seconds) | how the page is made |
| length kept in the per-clock record | 4096 clocks (about 25 lines) | how the page is made |
| interval between rising edges of `sound` | 16 lines (2 560 clocks) for a hit, 32 lines for wall and point | "how the sound is made" in 12-3 |
| Set `snd_kind == 1` with AUTO on both sides | stops on the 39th screen | checked in the browser |
| recording speed | about 180 samples in 3 seconds in per-screen mode, about 1.8 million samples in 1.5 seconds in per-clock mode | checked in the browser |

## Sources

Original work.

- Logic Analyzer screen and trigger presets: `examples/91-pong` (the harness recording) and `js/sft-pong-la-defs.js` and `js/sft-trigger-presets.js` of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT). 91-pong was written for 12-3 and published on GitHub Pages
