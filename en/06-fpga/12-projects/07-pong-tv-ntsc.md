---
book: fpga
chapter: 12
id: 12-7
title: Pong and the TV screen — the size of the 1972 circuit and NTSC scanning
tier: 300
source: 自作。1972 年の Pong の数は H. Holden の回路解析と A. Alcorn の話、歴史は Wikipedia ほか (出典の節)
board: —
ja: 380f4f594f73b8a32f7ffa58bdd0721c37bfd638
---

# 12-7 Pong and the TV screen — the size of the 1972 circuit and NTSC scanning

This exercise has no wiring diagram and no Analog Discovery 3 figure, because nothing is built (it covers history and reading a TV signal).

In 12-3 we wrote a Pong made only of counters and comparators in Verilog and played it in the browser with soft-fpga. This exercise looks at the 1972 Pong it is based on
from three sides: its place in the history of video games, the size of its circuit built from TTL ICs,
and how the `pixel` the circuit puts out becomes a black-and-white TV picture (NTSC scanning and sync). Each is compared with the numbers of the 12-3 circuit.

## Pong's place in history

Pong (1972) stood at the entrance to video games becoming an industry. What came before and after is listed briefly with years and numbers (sources at the end).

### Before Pong

| Year | What | Built with | Place |
| --- | --- | --- | --- |
| 1958 | Tennis for Two (W. Higinbotham, Brookhaven National Laboratory) | analog computer and oscilloscope | an exhibit for laboratory visitors. No patent was taken, and it did not lead to an industry |
| 1962 | Spacewar! (MIT students, DEC PDP-1) | computer program | could be played only on university and laboratory computers. Many students saw it, and it became a source for a later maker (N. Bushnell) |
| 1971 | Computer Space (Bushnell, Dabney) | TTL logic (no CPU) | the first arcade video game. It did not do well commercially (Wikipedia) |
| 1972 | Magnavox Odyssey (designed by R. Baer) | diode and transistor logic (discrete parts) | the first home console. Bushnell played its table tennis game in May, and it became the basis of Pong |

### Pong (1972)

- Allan Alcorn of Atari built it as a practice assignment given by Bushnell. **It has no CPU and no program, and is built only from 7400-series TTL** (Alcorn's own account)
- The prototype placed in a bar (Andy Capp's Tavern) drew people who came just to play it within its first two weeks (also Alcorn)
- The arcade version went on sale in North America on November 29, 1972 (Wikipedia)

[![Photo 1 Atari Pong cabinet](../../../06-fpga/12-projects/03-pong-photo-cabinet-small.jpg)](../../../06-fpga/12-projects/03-pong-photo-cabinet.jpg)
[![Photo 2 Pong screen and control panel](../../../06-fpga/12-projects/03-pong-photo-screen-small.jpg)](../../../06-fpga/12-projects/03-pong-photo-screen.jpg)

(Click a photo to open it at full size)

- Photo 1 (left) Atari Pong cabinet (Computerspielemuseum, Berlin). On top of the woodgrain cabinet are a yellow front with a black-and-white TV screen, two knobs that move the paddles, and a coin slot
- Photo 2 (right) Pong screen and control panel. The black-and-white TV shows the left score (15), the dotted net line and the right score (10). The only controls are one knob each for PLAYER 1 and PLAYER 2; turning it moves the paddle up and down

The source and license of the photos are in the Sources at the end.

**Videos** (external sites, so the links may break):

- [Atari Pong Video Arcade Game (1972) — Vimeo, 93 seconds](https://vimeo.com/427804665): footage of children playing at a yellow cabinet. The uploader describes it as a 1972 Atari Pong. Whether the machine is original or restored has not been checked
- [The Evolution of Video Games: Pong's 50-Year Legacy — YouTube (The Sydney Morning Herald and The Age, 2022)](https://www.youtube.com/watch?v=763CFRuxovo): a commentary on 50 years of Pong. The path from arcade to home
- [50 Years of Fun With Pong — Computer History Museum article](https://computerhistory.org/blog/50-years-of-fun-with-pong/): the prototype is in the museum's collection (according to Alcorn's 2012 interview in [The Register](https://www.theregister.com/2012/03/05/pong_anniversary_al_alcorn/))

### After Pong

| Year | Event | Meaning |
| --- | --- | --- |
| 1973–74 | orders for 2 500 units by 1973, more than 8 000 by the end of 1974 (Wikipedia) | arcade video games became a business. "Pong clones" from Ramtek, Nutting and others appeared within months |
| 1974–76 | Magnavox sued Atari and others over its patent. Atari settled in 1976 with a license of 1.5 million dollars (in 8 installments) (Wikipedia) | patents and royalties came to apply to the game circuit itself |
| 1975 | Home Pong for the home (Sears Tele-Games, 98.95 dollars). About 150 000 units in that year's holiday season (Wikipedia) | the circuit was put into one LSI (development cost about 50 000 dollars). Game consoles entered the home |
| 1975 | Gun Fight (Midway). The first arcade game to use a microprocessor (Intel 8080) | from the era of building with wired logic to the era of building with **a CPU and a program**. After this, more arcade games were built with a CPU and a program |
| 1976 | General Instrument AY-3-8500 (an LSI holding ball-and-paddle games). About 200 kinds of home consoles such as the Coleco Telstar used it | "the Pong circuit" could be bought as a part, and home consoles with the same play flooded the market |

The 12-3 circuit rebuilds **the 1972 way** (only counters and comparators, no CPU and no program) in Verilog inside an FPGA.
In other words, it follows the way games were made with gates alone, in the era just before the move to CPUs that came after Pong.

## Size of the real Pong circuit

| Item | 1972 Pong | 12-3 circuit |
| --- | --- | --- |
| Part count | **about 60-odd to 75 7400-series TTL ICs** (note below) | in yosys, 342–758 LUTs (depending on the tool version), 494–578 ALUs, 75 flip-flops (before sound was added, 310–536, 483–573, 69) |
| CPU, program | none | none |
| Screen | outputs a signal synchronized to the scan to a black-and-white TV (a home Hitachi set, 75 dollars) | 160 × 120 pixels, 1 pixel per clock. Does not include VGA or HDMI sync |
| Paddle | 16 scan lines tall. Where the ball hits changes the ball's vertical speed (a 4-bit adder, one of the expensive ICs, was added for this) | 16 pixels tall. The 4 pixels at each end make it faster vertically |
| Score | shown on the screen as 7-segment-shaped digits. Fairchild's MOS score chip was too expensive at 5 dollars each, so each segment of the 7-segment digit was built from TTL | draws the 7-segment shapes with comparators (the same as the 1-8 decoder) |
| Sound | passes a square wave from the sync counters only during an event. Hit is 491 Hz (16 ms), wall bounce and score are 246 Hz (wall 16 ms, score the length of a 555 timer) | the same method. Hit 450 Hz, wall and score 225 Hz (the same 2 : 1 ratio). Hit and wall last 1 frame, score 16 frames (about 0.27 s) |
| Parts cost | target 15 dollars, actual about 20 dollars | — |

- **The IC count differs between sources**. Alcorn himself says "about 75 by the time it was done", while sources that counted the board write "60-odd" and "66". The difference may come from when he spoke and how they were counted (prototype or production, which ICs are counted), but this has not been checked
- **The size of one IC is not fixed**. The 74 series ranges from four 2-input gates in one package to a single 4-bit counter. LUTs (one 4-input function each) and ICs cannot be compared one to one. The comparison is a rough guide to get a feel for the size
- In Alcorn's description, the 1972 Pong also splits what is drawn on the screen into "ball", "paddles", "score digits", "fixed things such as the net" and "sound", builds each in logic and adds them together. 12-3 splits it the same way: screen counters (horizontal, vertical) → comparators that tell whether the beam is inside a shape → OR → pixel. The positions of the ball and paddles are updated only once per frame (on a TV this corresponds to the retrace time. The 1972 circuit did not hold positions in registers but moved them by the difference in period between timers and counters. See "Timing of one frame")

## How pixel becomes a TV picture (NTSC)

The `pixel` in Fig. 2 of 12-3 (the block diagram) is laid out on a `<canvas>` by JS in 12-3. In the 1972 Pong the same signal went straight into a **black-and-white TV**.
There is no screen memory (frame buffer) on either the game side or the TV side. A CRT TV traces the screen with an electron beam from the top left to the right,
one line at a time downward (scanning), and **only sets the brightness of each point from the height of the video voltage at that moment**.
So "where to draw" is the same as "when to output a 1", and a picture can be drawn with counters that count the beam position (`h` `v`) and comparators.
The `h` `v` counters of 12-3 were, in 1972, **the position of the TV beam itself**. That the drawing order is the same as the scan order is a trace of this.

### TV scanning and sync

A US black-and-white TV (NTSC) draws one line (scan line) in 63.5 µs (15 734 lines per second) and one frame in 1/60 s.
Broadcasts split 525 lines into two passes (odd and even lines alternately, interlaced scanning), with 262.5 lines per pass.
Pong makes one frame of 262 lines and does not interlace. It traces the same lines every time, so the picture is coarse with gaps between lines (the screen in Photo 2 shows this).

The beam is swept by two sawtooth oscillator circuits in the TV (horizontal 15.7 kHz, vertical 60 Hz).
If they do not run in step with the game's counters, the picture drifts sideways and rolls vertically. What keeps them in step is the **sync pulses** (HSYNC, VSYNC),
embedded in the level "below black" of the video voltage and sent on the same single wire. The TV cuts them out with a sync separator circuit and pulls the phase of its oscillator circuits into lock.
While the beam returns from the right edge to the left and from the bottom to the top (retrace), the video is made black to hide it (blanking).

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/plantuml/07-pong-tv-ntsc.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 1 How pixel becomes a TV picture. The 1972 Pong mixed sync and video with resistors and fed the video amplifier of a modified TV

rectangle "12-3 circuit (Fig. 2 of 12-3)" {
  rectangle "h counter\nv counter" as CNT #FFF8E1
  rectangle "comparators + OR" as CMP #E6F4EA
  rectangle "pixel" as PIX
}
rectangle "What the 1972 Pong added" {
  rectangle "sync generation\nHSYNC (h comparator)\nVSYNC (v comparator)" as SYNC #E6F4EA
  rectangle "blanking\nHBLANK, VBLANK\n(black during retrace)" as BLK #E6F4EA
  rectangle "mix with 3 resistors\nwhite 1 V, black 0.3 V, sync 0 V" as MIX #FCE8E6
}
rectangle "Black-and-white TV (Hitachi 11 inch, modified)" {
  rectangle "video amplifier\n(tuner not used)" as AMP
  rectangle "sync separator\n(cuts out below 0.3 V)" as SEP
  rectangle "horizontal oscillator circuit\nsawtooth 15.7 kHz" as HOSC #FFF8E1
  rectangle "vertical oscillator circuit\nsawtooth 60 Hz" as VOSC #FFF8E1
  rectangle "deflection yoke\n(beam position)" as YOKE
  rectangle "electron gun\n(beam brightness)" as GUN
  rectangle "screen (phosphor)" as CRT #E8F0FE
}
rectangle "12-3\nJS turns h, v into a position\nand draws pixel on canvas" as JS #E8F0FE

CNT --> CMP
CMP --> PIX
CNT --> SYNC
CNT --> BLK
PIX --> MIX
SYNC --> MIX
BLK --> MIX
MIX --> AMP : composite video\n1 Vpp, 75 Ω
AMP --> SEP
AMP --> GUN : brightness
SEP --> HOSC : HSYNC
SEP --> VOSC : VSYNC
HOSC --> YOKE
VOSC --> YOKE
YOKE --> CRT : position
GUN --> CRT : brightness
PIX ..> JS
@enduml
```

</details>

- Yellow is the counters and oscillator circuits (the things that make time), green is the comparators, red is where the signals are mixed. The 1972 Pong built the middle column of this figure from 7400-series TTL
  (HSYNC, VSYNC, HBLANK and VBLANK are comparators built from gates on the outputs of the `h` `v` counters. The same construction as the walls and net of 12-3)
- Inside the TV, the signal that arrives on one wire is split into **sync** and **brightness**; sync goes to the two oscillator circuits (position), brightness to the electron gun.
  A point on the screen glows with the brightness at the instant the beam passes it. The beam passes again 1/60 s later, and until then the point stays visible through the afterglow of the phosphor and the persistence of vision
- Alcorn removed the antenna terminal board of a 75-dollar Hitachi TV and modified it so that video and sound could be fed in directly.
  The tuner and intermediate frequency circuits are not used; the game signal goes into the video amplifier. Home machines usually modulated the signal to RF and fed it into the antenna terminal

### Composite video voltage

The video signal sent on one wire (composite video) is 1 Vpp into a 75 Ω load, and its meaning is set by voltage levels.

| Voltage (rough guide) | Meaning | 12-3 signal |
| --- | --- | --- |
| 0 V | sync pulse (below black. The TV cuts out only this) | HSYNC, VSYNC (none) |
| 0.3 V | blanking = black (beam off) | `pixel` = 0 |
| 1.0 V | white | `pixel` = 1 |

Pong made these three levels by **adding with three resistors** three signals: VIDEO (the OR of ball, paddles and net), the score video, and the composite sync made by XOR of HSYNC and VSYNC (Holden). TTL H and L are two values, so the resistor ratios map them to 0 V, 0.3 V and 1 V.
There is no D/A converter and no oscillator circuit. `pixel` is 1 bit in 12-3 because it copies this construction as it is.

### Timing of one line

Fig. 2 places the `pixel` of line 59 in Fig. 4 of 12-3 ("What the screen should show") on one NTSC line.
Of the 63.56 µs of one line, 53.3 µs can be used for video; laying the 160 pixels of 12-3 across it makes one pixel 0.333 µs.
Time is measured from the falling edge of HSYNC.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/logic/07-pong-tv-ntsc-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 One line, 63.56 µs, white while PIXEL is 1
device: generic
time: 10us/div
start: -10us
signals:
  HSYNC: edges -10us=1 0s=0 5.08us=1 63.56us=0 68.64us=1
  HBLANK: edges -10us=0 -1.27us=1 8.89us=0 62.29us=1 72.45us=0
  PIXEL: edges -10us=0 -4.4us=1 -3.4us=0 10.9us=1 11.9us=0 34.9us=1 35.9us=0 59.2us=1 60.2us=0 74.5us=1 75.5us=0
cursors: [0s, 5.08us, 8.89us, 63.56us]
```

</details>

Fig. 3 widens the area around HSYNC in Fig. 2 (the 10.2 µs of blanking) to 2 µs/div. The three intervals front porch, sync and back porch can be seen.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/logic/07-pong-tv-ntsc-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 Inside blanking, porch 1.27, sync 5.08, porch 3.81 µs
device: generic
time: 2us/div
start: -4us
signals:
  HSYNC: edges -4us=1 0s=0 5.08us=1
  HBLANK: edges -4us=0 -1.27us=1 8.89us=0
  PIXEL: edges -4us=1 -3.4us=0 10.9us=1 11.9us=0
cursors: [-1.27us, 0s, 5.08us, 8.89us]
```

</details>

| Marker in Fig. 2 | Marker in Fig. 3 | Time (µs) | What happens | US standard (values Holden cites) | 1972 Pong |
| --- | --- | --- | --- | --- | --- |
| — | X1–X2 | −1.27–0 | front porch (the interval after blanking starts, before sync) | 1.27 µs | — (the sync position was off the standard. Note below) |
| X1–X2 | X2–X3 | 0–5.08 | **HSYNC**. The beam returns from the right edge to the left edge (horizontal retrace) | 5.08 µs | 32H = 4.5 µs |
| X2–X3 | X3–X4 | 5.08–8.89 | back porch (stays black until the retrace ringing settles) | 3.81 µs | — |
| X3–X4 | — | 8.89–62.29 | **video**. The beam runs from the left edge to the right edge, and a 1 in `pixel` becomes a white point | 53.3 µs | 375H = 52.4 µs |
| (just before X4) | (same as X1–X2) | 62.29–63.56 | front porch (next line) | 1.27 µs | — |
| X4 | — | 63.56 | next HSYNC. 1 line = 63.56 µs = 1/15 734 Hz | 63.5 µs | 455H = 63.6 µs (15 731 Hz) |

- The horizontal position of the beam is **proportional to the time elapsed** since the start of video (8.89 µs). White appears for 1 µs each at 10.9–11.9 µs for the left paddle (`h` = 6–8),
  34.9–35.9 µs for the ball (78–80) and 59.2–60.2 µs for the right paddle (151–153)
- The markers are placed at the times in the table. ΔX (Δ is delta) in the readings of Fig. 2 is the difference from X1 (the start of HSYNC): 5.08 µs to X2 is the sync width, 8.89 µs to X3 is from sync to the end of blanking,
  and 63.56 µs to X4 is one line. Its 1/ΔX is the horizontal sync frequency, 15.73 kHz. The front porch (1.27 µs) corresponds to 7.6 px just before X4 in Fig. 2; the labels would overlap, so it is placed in Fig. 3
- HSYNC is **active low** (normally 1, 0 only during sync). t = 0 is the falling edge, 5.08 µs the rising edge. This is the 0 V level of Fig. 4, and the Pong signal name is also (not)HSYNC
- The white at the left edge of the window (−10 µs) is the right paddle of the previous line (line 58). During blanking (HBLANK), the output is forced to black even if `pixel` is 1
- In the 1972 Pong the blanking width (80H = 11.2 µs) was close to the standard (10.2 µs), but
  HSYNC came out toward the right within blanking, so the picture shifted left. It was used with the TV's H. Hold knob adjusted, and
  the position was corrected in the four-player Pong Doubles (Holden)

The video voltage itself, as seen on an oscilloscope, is Fig. 4.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/scope/07-pong-tv-ntsc.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 Composite video, line 59, sync, black, white
time: 10us/div
# HSYNC is active low. The fall from 0.3 V to 0 V at t = 0 (falling edge) starts sync, and the trigger is also set on this falling edge
trigger: ch1 falling 0.15V at -4div
ch1: {wave: "= 0.3V - 0.3V*(step(t)-step(t-5.08us)+step(t-63.56us)-step(t-68.64us)) + 0.7V*(step(t-10.9us)-step(t-11.9us)+step(t-34.9us)-step(t-35.9us)+step(t-59.2us)-step(t-60.2us))", range: 500mV/div, position: 0div}
cursors: [0, 63.56us]
measure: [vmax, vmin]
notes:
  - text 0 0.3V: falling edge
  - band 0 5.08us
  - text 5.08us 0V: HSYNC 0 V (band 5.08 µs)
  - text 40us 0.3V: black (blanking)
  - text 35.4us 1V: white (ball)
```

</details>

- The **falling edge** from 0.3 V to 0 V at t = 0 is the start of HSYNC; 0 V lasts 5.08 µs and returns to 0.3 V (rising edge).
  The TV's sync separator takes out only what is below 0.3 V and passes it to the horizontal oscillator circuit. The trigger of the figure (Trig CH1 ↓ 150 mV) is also set on this falling edge
- X1 and X2 are placed on the two falling edges (0 and 63.56 µs). ΔX of 63.56 µs is one line, and 1/ΔX is 15.73 kHz.
  The cursor voltage readings (270 mV, 210 mV) are values that fall in the middle of a step and mean nothing (the top of the step is 0.3 V, the bottom 0 V)
- A white point is a 1 V pulse 1 µs wide (3 pixels). Black parts stay at 0.3 V. Vmax 1 V, Vmin 0 V, so 1 Vpp
- This waveform places the `pixel` of 12-3 (160 pixels), so its pixel step differs from one line of the 1972 Pong (375 clocks of video).
  The way shapes are made is the same: the paddle is 4H (0.56 µs) wide and the ball is 4 scan lines tall (Holden)

### Timing of one frame

The vertical direction is built the same way. VSYNC is output during vertical retrace, with blanking before and after it. Fig. 5 is drawn with the numbers of the 1972 Pong (Holden).
The vertical windows of the paddle and ball (VPAD and VVID in Pong's signal names) are the outputs of the `v` comparators themselves, and their AND with the horizontal window (PIXEL in Fig. 2) makes the shapes on the screen.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/logic/07-pong-tv-ntsc-3.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 5 1 frame, 262 lines, 16.65 ms, VSYNC 4 lines
device: generic
time: 2ms/div
start: -1ms
signals:
  VSYNC: edges -1ms=1 254us=0 508us=1 16.904ms=0 17.158ms=1
  VBLANK: edges -1ms=0 0s=1 1.016ms=0 16.65ms=1 17.666ms=0
  VPAD1: edges -1ms=0 7.627ms=1 8.644ms=0
  VVID: edges -1ms=0 6.356ms=1 6.61ms=0
cursors: [0s, 16.65ms]
```

</details>

| Time (ms) | What happens | 1972 Pong |
| --- | --- | --- |
| 0–1.016 | **VBLANK**. The beam returns from the bottom edge to the top edge (vertical retrace). 16 lines | `16V` = 1 016 µs (standard about 833 µs) |
| 0.254–0.508 | **VSYNC**. One box-shaped pulse 4 lines long (no serrations of the standard) | `4V` = 254 µs (standard about 190 µs) |
| 1.016–16.65 | video. 246 lines. Fig. 2 repeats for each line | 262 − 16 lines |
| 16.65 | next VBLANK. 1 frame = 262 lines × 63.56 µs = 16.65 ms = 1/60.04 Hz | 262H = 60.04 Hz |

- VPAD1 (the vertical window of the left paddle) is 16 lines = 1.016 ms. Here it is placed from line 120. VVID (the vertical window of the ball) is 4 lines = 254 µs.
  The positions are examples; moving things shift every frame. In 12-3 these correspond to the comparators `pl <= v < pl + 16` for the paddle and `by <= v < by + 3` for the ball
- The 1972 Pong does not "add to a register" for positions. For a paddle, a 555 timer is started at the beginning of VBLANK, and 16 lines are counted after the time set by the knob has passed
  (the knob's resistance becomes the paddle height directly). For the ball, a dedicated position counter counts one frame as 262 ± 3 lines and one line as 455 ± 1 clocks,
  and it shifts every frame by the difference in period from the sync counters (Holden). It holds "where to draw" as a time difference, unlike the 12-3 construction that adds at `frame_end`
- The sound of the 1972 Pong ("how the sound is made" in 12-3) uses bits `16V` and `32V` of the vertical counter because it uses the same signal as the 16 lines (`16V`) of VBLANK in this figure

### Numbers of the 1972 Pong and 12-3

| | 1972 Pong (Holden) | 12-3 |
| --- | --- | --- |
| Clock | 7.159 MHz, a 14.318 MHz crystal divided by 2 (1H = 0.14 µs) | about 1.15 MHz (a value set to match the browser's redraw. 12-10) |
| 1 line | 455 clocks = 63.6 µs. Video 375, blanking 80 (HSYNC 32) | 160 clocks. All video |
| 1 frame | 262 lines = 16.65 ms (60.04 Hz). Video 246, blanking 16 (VSYNC 4) | 120 lines = 19 200 clocks. All video |
| Pixel | horizontally 1 clock (0.14 µs), vertically 1 scan line | 1 clock = 1 pixel |
| Paddle | 4H wide × 16 scan lines tall | 3 × 16 pixels |
| Ball | 4 scan lines tall | 3 × 3 pixels |
| Sync | made by the circuit; the TV's oscillator circuits follow it | none. JS lays out one frame at a time on a `<canvas>` |
| Output | composite video 1 Vpp (3 resistors), to the TV's video amplifier | 1 bit of `pixel` |

To connect the 12-3 circuit to a real TV, let `h` count to 455 instead of stopping at 160, make everything from 160 on blanking, and drop HSYNC to 0 V at a set point within it.
Let `v` also count to 262 and put VSYNC in the 16 lines from 120 on. Then map the three signals `pixel`, HSYNC and VSYNC to 0 V, 0.3 V and 1 V with resistors and output into 75 Ω.
What has to be added is a few comparators and three resistors, far less than the VGA or HDMI described in "Putting it on the FPGA" of 12-3. The 1972 circuit got by with 60-odd TTL ICs partly because the TV accepted a signal of this form.

## Values to check

The numbers of the 1972 Pong come from Holden's circuit analysis, and the standard values from the US standard cited in the same document (Sources). The numbers of the 12-3 circuit are the values checked in 12-3.

| What to check | Value | Figure |
| --- | --- | --- |
| 1 line | 63.56 µs (horizontal sync 15.73 kHz). The 1972 Pong is 455 clocks = 63.6 µs (15 731 Hz) | ΔX of Fig. 2 and Fig. 4 |
| HSYNC width | 5.08 µs (standard). The 1972 Pong is 32H = 4.5 µs | Fig. 2, Fig. 3 |
| Blanking width | 10.2 µs (front porch 1.27 µs, sync 5.08 µs, back porch 3.81 µs). The 1972 Pong is 80H = 11.2 µs | Fig. 3 |
| Composite video levels | sync 0 V, black 0.3 V, white 1 V (1 Vpp, 75 Ω) | Vmax, Vmin of Fig. 4 |
| 1 frame | 262 lines = 16.65 ms (60.04 Hz). VBLANK 16 lines = 1 016 µs, VSYNC 4 lines = 254 µs | Fig. 5 |
| Part count | the 1972 Pong has about 60-odd to 75 7400-series TTL ICs. The 12-3 circuit has 342–758 LUTs and 75 FFs | the table in "Size of the real Pong circuit" |

The figures of this exercise are expected waveforms drawn from the standard and Holden's numbers, not measurements of a real Pong board or TV.

## Sources

Original work (a commentary comparing the 12-3 circuit with the 1972 Pong). Sources of the numbers (checked on 2026-10-16):

- The numbers of the 1972 Pong (a 14.318 MHz crystal divided by 2, horizontal 455 counts = 15 731 Hz, vertical 262 lines = 60.04 Hz without interlace, HBLANK `80H` = 11.2 µs, HSYNC `32H` = 4.5 µs, VBLANK `16V` = 1 016 µs, VSYNC `4V` = 254 µs, video, score and composite sync mixed with 3 resistors, paddles `4H` wide and 16 lines, ball 4 lines, the HSYNC position offset and its correction in Pong Doubles, the 555 of the paddles and the position counter of the ball, disabling the receiver circuits of a Hitachi 11-inch TV and feeding the video amplifier, sound of 491.6 Hz for a hit and 246 Hz for wall and score) and the standard values (front porch 1.27 µs, sync 5.08 µs, back porch 3.81 µs, blanking 10.2 µs, vertical sync about 190 µs, blanking about 833 µs): H. Holden's circuit analysis [ATARI PONG E CIRCUIT ANALYSIS & LAWN TENNIS](https://www.pong-story.com/LAWN_TENNIS.pdf).
  The three voltage levels of composite video (1 Vpp, 75 Ω, sync tip 0 V, blanking about 0.3 V, white 1 V) are from the [Composite video (Wikipedia)](https://en.wikipedia.org/wiki/Composite_video) article.
  The TV modification (a 75-dollar Hitachi, the antenna terminal board turned into video and sound inputs): Alcorn's account below
- Allan Alcorn's own account (about 75 ICs, 7400 series, no microprocessor, cost, TV, paddle 16 scan lines, 4-bit adder, the bar prototype): [First-Hand: The Development of Pong](https://ethw.org/First-Hand:The_Development_of_Pong:_Early_Days_of_Atari_and_the_Video_Game_Industry) on the Engineering and Technology History Wiki
- Release date, units sold, Home Pong, patent lawsuit, clones: [Pong (Wikipedia)](https://en.wikipedia.org/wiki/Pong)
- IC count of the board (60-odd, 66): [PONG in a picture frame (e-basteln)](https://www.e-basteln.de/arcade/pong/pong/), [Pong (Atari, 1972) — Arcade Archive](https://arcadearchive.miraheze.org/wiki/Pong_(Atari,_1972))
- That the Magnavox Odyssey uses diode and transistor logic: [Magnavox Odyssey (Wikipedia)](https://en.wikipedia.org/wiki/Magnavox_Odyssey)
- That Gun Fight was the first arcade game to use a microprocessor: [Guinness World Records](https://www.guinnessworldrecords.com/world-records/98521-first-arcade-game-to-use-a-microprocessor), [Gun Fight (Wikipedia)](https://en.wikipedia.org/wiki/Gun_Fight)
- AY-3-8500 and Coleco Telstar: [Coleco Telstar series (Wikipedia)](https://en.wikipedia.org/wiki/Coleco_Telstar_series)
- Photos (Wikimedia Commons. The rights to each photo belong to its photographer and are separate from this textbook's CC BY 4.0):
  - Photo 1: by Hanno Böck, CC0 (equivalent to public domain). [Computerspielemuseum-pong.jpg](https://commons.wikimedia.org/wiki/File:Computerspielemuseum-pong.jpg). The cabinet part was cropped and reduced
  - Photo 2: "Atari Pong and Computer Space" by [Digital Game Museum](https://commons.wikimedia.org/wiki/File:Atari_Pong_and_Computer_Space.jpg), [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/). The screen and control panel part was cropped and reduced (the original photo shows the Computer Space cabinet on the right)
- That the Computer Space circuit is TTL with no CPU, Tennis for Two, Spacewar!: the Wikipedia Pong article above and [Computer Space explanation (pinrepair)](https://www.pinrepair.com/arcade/cspace.htm). **The IC count of Computer Space could not be confirmed**
