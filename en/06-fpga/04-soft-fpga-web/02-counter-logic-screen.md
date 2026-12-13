---
book: fpga
chapter: 4
id: 4-2
title: Reading the 8 bits of a counter on a logic analyzer screen
tier: 50
source: 自作
board: —
device: WEB
ja: ec8627f839794227001c422511f0a6e8be54ed63
---

# 4-2 Reading the 8 bits of a counter on a logic analyzer screen

This exercise has no wiring diagram and no Analog Discovery 3 figure. It runs inside the browser, so there is nothing to build.

The 01-counter screen opened in 0-5 has the same form as a logic analyzer screen.
Time runs horizontally, the signals are stacked vertically (lanes), and each lane is drawn as high and low for 1 and 0.
This exercise teaches you to read that screen. The Logic tool of the AD3 reads the same way.

## Screen conventions

Open [https://tommie-jp.github.io/soft-fpga/01-counter/](https://tommie-jp.github.io/soft-fpga/01-counter/) and check.

- There are 10 lanes when the page opens. From the top: `count` (a bus that combines the 8 bits into one hexadecimal number), `rst`, `b7`, `b6`, …, `b0`. **From `b7` down, the higher a lane, the more significant the bit**
- There is also a `count10` lane read in decimal. It is hidden when the page opens; press its tab at the top (the row of `Signal` tabs) to show it
- The left is oldest and the right is newest. Time advances from the leftmost visible sample to the right
- The zoom on opening is 8x, so 1 clock is 8 pixels. The visible length is the screen width 1200 minus the name column 72 and the value column 44, which is 1084 pixels, about 135 samples
- The zoom can be set from 1/4x to 64x. At 1x, 1084 samples fit; at 1/4x, all 4096 samples of the ring buffer fit. Anything older is gone

The screen has 3 markers (A, B, C). Press `A` `B` `C` in the tabs at the top to show them, and drag to move them.
Each marker adds one value column listing the value of every lane at that marker's position. With A and B shown, the number of clocks between them (`A-B: … T`) also appears.
You practice reading with cursors in the `logic` figure of this exercise and also in 0-4.

## Reading practice

The next figure draws 20 clocks from just after reset with the `logic` fence. The browser screen has no unit of time, so the scale assumes 1 clock = 1 ms.
The lanes are named Q0–Q7 (`b0`–`b7` on the soft-fpga screen).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/04-soft-fpga-web/logic/02-counter-logic-screen.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 At 8, Q0, Q1, Q2 fall together and Q3 rises
device: generic
window: 20ms
signals:
  CLK: dio0 clock 1kHz
  Q: dio1..dio8 counter on CLK rising start 1 wrap 256
buses:
  Count: Q7..Q0 hex
cursors: [7.25ms, 15.25ms]
trigger: CLK rising at 0s
```

</details>

- The bus column combines the 8 lanes into one hexadecimal number, the same as the `count` lane on the soft-fpga screen
- At X1 (7.25 ms), Count = 0x08, `00001000` in binary. Only Q3 is 1
- At X2 (15.25 ms), Count = 0x10, `00010000` in binary. Only Q4 is 1
- The two cursors are 8 ms apart, which is 8 clocks. count has increased by 8

### Watching the carry

On the single rising edge where 7 becomes 8, `Q0`, `Q1` and `Q2` change from 1 to 0 and `Q3` changes from 0 to 1.
The carry of adding 1 to binary 0111 to get 1000 shows up as a simultaneous change of 4 lanes.

| Clock | count | Q3 | Q2 | Q1 | Q0 |
| --- | --- | --- | --- | --- | --- |
| after the 7th rising edge | 7 | 0 | 1 | 1 | 1 |
| after the 8th rising edge | 8 | 1 | 0 | 0 | 0 |

On real hardware, the 4 lanes do not always change at exactly the same moment (Chapter 9). On the Soft-FPGA screen they change together at the clock boundary.

## Values to check

The figure readings come from the check of `logic-fence`.

| Where to look | Value | Kind |
| --- | --- | --- |
| Count at X1 (7.25 ms) | 0x08 | calculated value (figure reading) |
| Count at X2 (15.25 ms) | 0x10 | calculated value (figure reading) |
| X2 − X1 | 8 ms (1/ΔX (Δ, delta) = 125 Hz) | calculated value |
| Samples visible on opening (8x) | about 135 | checked by running it (1084 pixels ÷ 8) |
| Samples visible at 1x | 1084 | checked by running it (screen width 1200 − name column 72 − value column 44) |
| Ring buffer size | 4096 | checked by running it (`_get_ring_size()`) |
| Number of times `b7` toggles in the 1084 samples at 1x | about 8 (every 128 clocks) | calculated value |

In the browser, press Run, stop it, set the zoom to 1x and compare how fine `b0` is with how slow `b7` is.
`b7` toggles every 128 clocks, so about 4 periods fit on the 1x screen. At the 8x of opening, only about 135 samples are visible, and `b7` changes only once or twice.

The numbers were checked by opening the public page of soft-fpga ac6b663 (2026-10-12) in Playwright's Chromium (window width 1280). The value column gets wider with each marker shown.

## Verification by simulation (including items out of scope)

The screen parts of soft-fpga ac6b663 (`js/rtlscope-la.js`, `js/sft-counter-la-defs.js`, `examples/01-counter/web/index.html`) were read,
and the 01-counter self-test was run with Verilator 5.042 for the PC. The screen itself was not checked by opening it in a browser.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| Lanes on opening | 10 (count, rst, b7–b0), `count10` hidden | 10 lanes with `on:true` in the definition, only `count_dec` has `on:false` | Agrees |
| Zoom on opening | 8x | `zoomIdx: 5`, which is 8 in the zoom table `[0.25 … 64]` | Agrees |
| Zoom range | 1/4x–64x | `LA_ZOOM_LEVELS = [0.25, 0.5, 1, 2, 4, 8, 16, 32, 64]` | Agrees |
| Screen width, name column, value column | 1200, 72, 44 | `width: 1200`, `labelWidth: 72`, default `valColW` 44 | Agrees |
| Visible samples | about 135 at 8x, 1084 at 1x | (1200 − 72 − 44) = 1084, 1084 ÷ 8 = 135.5 | Agrees |
| Toggling of `b7` | every 128 clocks, about 8 times at 1x | 1084 ÷ 128 = 8.5 | Agrees |
| Readings of Fig. 1 (0x08 and 0x10) | 8 and 16 at 7.25 ms and 15.25 ms | counted the same way as the PC self-test (count is 100 after 100 clocks, and so on): it increases by 1 per clock | Agrees |
| Operating markers A, B, C, growth of the value column | screen operations | needs a browser | Out of scope |

## Sources

Original work. The screen specification comes from `examples/01-counter/web/index.html` of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga), the lane definitions `js/sft-counter-la-defs.js` and the screen part `js/rtlscope-la.js`.
How to read the instrument screen, for the Logic tool of the AD3: Digilent's
[Using the Logic Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-logic-analyzer).
