---
book: fpga
chapter: 12
id: 12-3
title: Pong — a game that runs on gates alone
tier: 300
source: 自作。画面とボタンの付け方は tommie-jp/soft-fpga (MIT) の examples/02-traffic-fsm に倣った
board: —
device: WEB
ja: 43c6c59c20f5448a4bebdf5e740884e1233b24e7
---

# 12-3 Pong — a game that runs on gates alone

This exercise has no wiring diagram and no Analog Discovery 3 figure. It runs inside the browser, and there is nothing to build.

The 1972 arcade Pong was made from digital circuits built of rows of TTL ICs. It had no CPU and no program.
With a **counter** that draws the screen one pixel at a time from the top left, and **comparators** that check "is the spot being drawn now inside the ball?",
you can draw the ball, the paddles and the score. Moving the ball is just adding 1 or 2 to a position register once per frame.

In this exercise you write a Pong of the same design in Verilog and play it in the browser soft-fpga (Chapter 4). The on-screen buttons of 4-7 move the paddles,
and JS lays the pixels the circuit outputs onto a `<canvas>`. **There is no circuit that reads instructions (CPU) anywhere.**

**Live page: <https://tommie-jp.github.io/soft-fpga/91-pong/>** (you can play it by opening it in a browser without building it yourself. Right after it opens, both sides are on AUTO (the circuit plays) and rally. With AUTO off, W and S move the left paddle and ↑ and ↓ the right one. It also opens on a smartphone; you play with the ▲ and ▼ buttons at the left and right ends below the screen. A Logic Analyzer is attached below, and it shows the movement of the ball, paddles and score as waveforms on the spot while you play. This is the difference from an ordinary RTL simulation, where you open the waveforms after the simulation has finished running (12-10). The source is [examples/91-pong of soft-fpga](https://github.com/tommie-jp/soft-fpga/tree/main/examples/91-pong))

[![Screenshot of the live page (game screen and buttons)](../../../06-fpga/12-projects/03-pong-page-small.png)](../../../06-fpga/12-projects/03-pong-page.png)

(Screenshot of the live page. Click it to open the whole page (game screen, description and Logic Analyzer))

The place of the 1972 Pong in history and the size of its circuit, and the NTSC scanning and sync that turn `pixel` into a TV picture, are split out into 12-7.
The procedure for watching the signals on the live page's Logic Analyzer while you play, and how to stop with a trigger and resume, are split out into 12-10.

## Decisions

| Item | Decision | Reason |
| --- | --- | --- |
| Screen | 160 × 120 pixels, black and white. 1 pixel per clock | Small, but still looks like Pong. 1 frame = 19 200 clocks |
| Drawing order | With the horizontal counter `h` (0–159) and the vertical counter `v` (0–119), from the top left to the right, and to the next line when a line ends | The same order as TV scanning. The retrace time is left out |
| When things move | At the clock of the last pixel of the frame (`frame_end`), move the ball and paddles once | If a position changed while the frame is being drawn, the ball would look split top and bottom |
| Ball | 3 × 3 pixels. 2 pixels per frame horizontally, 1 or 2 pixels vertically | Crosses the screen horizontally in about 1.3 s (at 60 frames/s) |
| Paddle | 3 × 16 pixels. Moves 2 pixels per frame while the button is held | The buttons of 4-7 were "a 1-clock pulse"; here they are "1 all the time while held" |
| Return | Hitting with the 4 pixels at the end of the paddle makes the ball faster vertically (2 pixels). Upper half sends it up, lower half down | The way you hit changes the angle of the ball. The original Pong also divided the paddle into segments to change the angle |
| AUTO | A paddle with its switch on follows the vertical center of the ball by 1 pixel per frame | You can play alone. One comparator makes an "opponent" |
| Score | 0–9 (0 after 9). Drawn at the top of the screen in 7-segment shapes | The 7-segment decoder of 1-8 can be used as it is for the picture |
| Sound | Only during an event (hit, wall, point), one bit of the vertical counter goes straight to `sound`. Hit is `v[3]` (450 Hz), wall and point are `v[4]` (225 Hz). Hit and wall last 1 frame, point 16 frames | The same trick as the 1972 Pong (pass the square wave of the sync counter only during the event). No oscillator circuit has to be added |

## How the screen is built

![Fig. 1 The Pong screen (the game screen of the soft-fpga live page, with the names of the shapes and the position numbers overlaid)](../../../06-fpga/12-projects/03-pong-screen.png)

Fig. 1 The screen is 160 × 120 pixels. Walls, paddles, net, score and ball are each drawn by comparators (the names of the shapes and the position numbers are overlaid on the game screen part of the live page).

- The top left is (h, v) = (0, 0) and the bottom right (159, 119). **h is horizontal, v is vertical**. The screen is copied with each pixel enlarged to about 3.6 pixels, and the positions agree at this scale
- The frame color shows the kind. Blue is a wall, green a paddle, yellow a score, white the net, orange the ball
- The left and right paddles move with `pl` and `pr`, the ball with `bx` and `by`. The positions of the walls, net and score do not move. The positions of the ball, paddles and score are the values at the moment of the capture (`bx` = 38, `by` = 38, score 0 to 3)

Each time it draws one pixel, the circuit compares whether (`h`, `v`) is inside one of the following, and makes it white if it is inside any of them.

| Shape | Condition for white | Comparisons |
| --- | --- | --- |
| Wall | `v < 2` or `v >= 118` | 2 |
| Net | `h == 79` and the twos-place bit of `v` (`v[2]`) is 1 | 1 (and 1 wire) |
| Paddle | `6 <= h < 9` and `pl <= v < pl + 16` (right: `151 <= h < 154`, `pr`) | 4 × 2 |
| Ball | `bx <= h < bx + 3` and `by <= v < by + 3` | 4 |
| Score | inside one of the rectangles of the 7 bars of the 7-segment shape, and that bar is lit for the score | 2–4 per bar |

All of these need only "greater or smaller" comparators, AND and OR. No memory and no instructions.

## Block diagram

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/plantuml/03-pong.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title Fig. 2 The h and v counters trace the screen, and comparators check whether a shape is hit. Positions move once per frame

rectangle "clk" as CLK
rectangle "h counter\n0–159" as H #FFF8E1
rectangle "v counter\n0–119" as V #FFF8E1
rectangle "position registers\nbx by pl pr\nscore sl sr" as POS #FFF8E1
rectangle "comparators\nwall, net, paddle\nball, score (7-seg)" as CMP #E6F4EA
rectangle "OR" as OR #E6F4EA
rectangle "pixel" as PIX
rectangle "buttons\nup, dn, auto" as BTN #E8F0FE
rectangle "hit detection\ncomparators" as HIT #E6F4EA

CLK --> H
H --> V : line_end
H --> CMP
V --> CMP
POS --> CMP
CMP --> OR
OR --> PIX
V --> POS : move at frame_end
BTN --> POS
POS --> HIT
HIT --> POS : reverse direction, add a point
@enduml
```

</details>

- The yellow boxes are registers (counters), the green boxes combinational circuits. The counters on the left and the comparators on the right are enough to draw the screen
- The position registers are rewritten only at the `frame_end` clock. During the other 19 199 clocks they are only read for drawing

## Verilog

`examples/91-pong/verilog/pong.v`

```verilog
// Pong — draws the ball and paddles with counters and comparators only, no CPU.
// 1 pixel per clock. Outputs 160 × 120 pixels in order from the top left, and moves the ball and paddles once at the end of each frame.
// Sound: only during an event (hit, wall, point), one bit of the screen counter is output as it is
module pong (
    input        clk,
    input        rst,
    input        up_l, dn_l,       // left paddle. 1 while held
    input        up_r, dn_r,       // right paddle
    input        auto_l, auto_r,   // 1: the paddle follows the ball (playable without an opponent)
    output [7:0] hpos,             // horizontal position of the pixel being output (0–159)
    output [6:0] vpos,             // vertical (0–119)
    output       pixel,            // 1 means white
    output       line_end,         // 1 at the last pixel of a line
    output       frame_end,        // 1 at the last pixel of the frame
    output [3:0] score_l,
    output [3:0] score_r,
    output       sound,            // to the speaker. Square wave (only while sounding. See "sound" below)
    output [1:0] snd_kind          // sound to play: 0 silent, 1 hit (450 Hz), 2 wall/point (225 Hz). Sounds from the next frame
);
    localparam [7:0] W = 8'd160;
    localparam [6:0] H = 7'd120;
    localparam [6:0] TOP = 7'd2, BOTTOM = 7'd118;    // inner edges of the top and bottom walls
    localparam [6:0] PH = 7'd16;                      // paddle length
    localparam [7:0] LX = 8'd6, RX = 8'd151;          // horizontal position of the paddle's left edge (width 3)
    localparam [7:0] BS = 8'd3;                       // ball size (3 × 3)

    // ---- pixel counters ----
    reg [7:0] h;
    reg [6:0] v;
    assign hpos      = h;
    assign vpos      = v;
    assign line_end  = (h == W - 8'd1);
    assign frame_end = line_end && (v == H - 7'd1);

    always @(posedge clk)
        if (rst)            begin h <= 8'd0; v <= 7'd0; end
        else if (frame_end) begin h <= 8'd0; v <= 7'd0; end
        else if (line_end)  begin h <= 8'd0; v <= v + 7'd1; end
        else                      h <= h + 8'd1;

    // ---- positions of the ball and paddles (top-left corner) ----
    reg [7:0] bx;
    reg [6:0] by;
    reg       left, up, fast;          // ball direction: leftward, upward, 2 pixels at a time vertically
    reg [6:0] pl, pr;                  // top edge of the paddle
    reg [3:0] sl, sr;                  // score (0–9)
    assign score_l = sl;
    assign score_r = sr;

    wire [6:0] dy = fast ? 7'd2 : 7'd1;
    wire [6:0] bc = by + 7'd1;         // vertical center of the ball

    // is the ball within the vertical range of the paddle?
    wire on_l = (by + 7'd3 > pl) && (by < pl + PH);
    wire on_r = (by + 7'd3 > pr) && (by < pr + PH);
    // has the ball reached the paddle's horizontal position? (it moves 2 pixels at a time, so look at a 2-pixel width)
    wire at_l = left  && (bx >= LX + 8'd1) && (bx <= LX + 8'd3);
    wire at_r = !left && (bx + BS >= RX)    && (bx + BS <= RX + 8'd2);
    wire hit_l = at_l && on_l;
    wire hit_r = at_r && on_r;
    wire out_l = left  && (bx < 8'd2);              // past the left edge → point for the right
    wire out_r = !left && (bx + BS > W - 8'd2);     // past the right edge → point for the left

    // hitting the 4 pixels at the end of the paddle makes the ball faster vertically; the upper half returns it up, the lower half down
    function [1:0] bounce(input [6:0] p);           // {fast, up}
        bounce = {(bc < p + 7'd4) || (bc >= p + PH - 7'd4), bc < p + 7'd8};
    endfunction

    // move the paddle for one frame. auto follows the ball's center 1 pixel at a time; by hand it moves 2 pixels at a time
    function [6:0] paddle(input [6:0] p, input u, input d, input auto);
        begin
            paddle = p;
            if (auto) begin
                if      (bc < p + 7'd8 && p > TOP)          paddle = p - 7'd1;
                else if (bc > p + 7'd8 && p < BOTTOM - PH)  paddle = p + 7'd1;
            end else begin
                if      (u && p >= TOP + 7'd2)              paddle = p - 7'd2;
                else if (d && p + 7'd2 <= BOTTOM - PH)      paddle = p + 7'd2;
            end
        end
    endfunction

    always @(posedge clk)
        if (rst) begin
            bx <= 8'd78; by <= 7'd58; left <= 1'b1; up <= 1'b0; fast <= 1'b0;
            pl <= 7'd52; pr <= 7'd52; sl <= 4'd0; sr <= 4'd0;
        end else if (frame_end) begin
            pl <= paddle(pl, up_l, dn_l, auto_l);
            pr <= paddle(pr, up_r, dn_r, auto_r);

            // horizontal: reverse on a hit. On a miss add a point and serve again from the center (toward the side that lost the point)
            if (out_l || out_r) begin
                if (out_l) sr <= (sr == 4'd9) ? 4'd0 : sr + 4'd1;
                else       sl <= (sl == 4'd9) ? 4'd0 : sl + 4'd1;
                bx <= 8'd78; by <= 7'd58; fast <= 1'b0; up <= !up;
            end else begin
                if (hit_l)      begin left <= 1'b0; {fast, up} <= bounce(pl); bx <= bx + 8'd2; end
                else if (hit_r) begin left <= 1'b1; {fast, up} <= bounce(pr); bx <= bx - 8'd2; end
                else            bx <= left ? bx - 8'd2 : bx + 8'd2;

                // vertical: bounce off the top and bottom walls
                if (up) begin
                    if (by <= TOP + dy - 7'd1) begin up <= 1'b0; by <= TOP; end
                    else                         by <= by - dy;
                end else begin
                    if (by + 7'd3 + dy >= BOTTOM) begin up <= 1'b1; by <= BOTTOM - 7'd3; end
                    else                            by <= by + dy;
                end
            end
        end

    // ---- sound: pass one bit of the screen counter to the speaker only during an event ----
    // The same trick as the 1972 Pong. One bit of the vertical counter is already a square wave of a fixed frequency.
    // Hit is v[3] (450 Hz); a wall bounce and a point are v[4] (225 Hz). The ratio is 2 : 1, the same as the original Pong (491 Hz and 246 Hz).
    // Frequencies at 60 frames per second (1 line = 160 clocks = 1 / 7 200 s). Events are decided at the end of the frame, so the sound starts from the next frame.
    wire wall_top = up  && (by <= TOP + dy - 7'd1);
    wire wall_bot = !up && (by + 7'd3 + dy >= BOTTOM);
    wire wall_hit = !(out_l || out_r) && (wall_top || wall_bot);

    localparam [4:0] SCORE_FRAMES = 5'd16;     // length of the point sound (16 frames = about 0.27 s)
    reg [4:0] snd_n;                           // frames left to sound (0 means silent)
    reg       snd_hit;                         // 1: hit sound (v[3]), 0: wall/point sound (v[4])

    always @(posedge clk)
        if (rst) begin
            snd_n <= 5'd0; snd_hit <= 1'b0;
        end else if (frame_end) begin
            if      (out_l || out_r)  begin snd_n <= SCORE_FRAMES; snd_hit <= 1'b0; end
            else if (hit_l || hit_r)  begin snd_n <= 5'd1;         snd_hit <= 1'b1; end   // 1 frame = about 16 ms
            else if (wall_hit)        begin snd_n <= 5'd1;         snd_hit <= 1'b0; end
            else if (snd_n != 5'd0)   snd_n <= snd_n - 5'd1;
        end

    assign sound    = (snd_n != 5'd0) && (snd_hit ? v[3] : v[4]);
    assign snd_kind = (snd_n == 5'd0) ? 2'd0 : snd_hit ? 2'd1 : 2'd2;

    // ---- picture: comparators check whether the current (h, v) is inside some shape ----
    wire wall   = (v < TOP) || (v >= BOTTOM);
    wire net    = (h == 8'd79) && v[2];                                   // dotted line every 4 pixels
    wire racket = ((h >= LX) && (h < LX + 8'd3) && (v >= pl) && (v < pl + PH))
               || ((h >= RX) && (h < RX + 8'd3) && (v >= pr) && (v < pr + PH));
    wire ball   = (h >= bx) && (h < bx + BS) && (v >= by) && (v < by + 7'd3);

    // the score is a 7-segment shape (8 wide × 14 high pixels); the left score is drawn from x = 60, the right from x = 92, from y = 6
    function [6:0] seg7(input [3:0] n);                // {g, f, e, d, c, b, a} (same as 1-8)
        case (n)
            4'd0: seg7 = 7'b0111111;  4'd1: seg7 = 7'b0000110;
            4'd2: seg7 = 7'b1011011;  4'd3: seg7 = 7'b1001111;
            4'd4: seg7 = 7'b1100110;  4'd5: seg7 = 7'b1101101;
            4'd6: seg7 = 7'b1111101;  4'd7: seg7 = 7'b0000111;
            4'd8: seg7 = 7'b1111111;  4'd9: seg7 = 7'b1101111;
            default: seg7 = 7'b0000000;
        endcase
    endfunction

    function digit(input [3:0] n, input [7:0] x0, input [7:0] x, input [6:0] y);
        reg [6:0] s;
        reg [7:0] dx;
        reg [6:0] dy7;
        begin
            s = seg7(n);
            dx = x - x0;
            dy7 = y - 7'd6;
            if (x < x0 || x >= x0 + 8'd8 || y < 7'd6 || y >= 7'd20) digit = 1'b0;
            else digit = (s[0] && dy7 <= 7'd1)                                 // a
                      || (s[1] && dx >= 8'd6 && dy7 <= 7'd7)                   // b
                      || (s[2] && dx >= 8'd6 && dy7 >= 7'd6)                   // c
                      || (s[3] && dy7 >= 7'd12)                                // d
                      || (s[4] && dx <= 8'd1 && dy7 >= 7'd6)                   // e
                      || (s[5] && dx <= 8'd1 && dy7 <= 7'd7)                   // f
                      || (s[6] && dy7 >= 7'd6 && dy7 <= 7'd7);                 // g
        end
    endfunction

    wire score = digit(sl, 8'd60, h, v) || digit(sr, 8'd92, h, v);

    assign pixel = wall || net || racket || ball || score;
endmodule
```

- `h` and `v` are the two-stage counter of 2-8. `h` gives `line_end` at 159, and then `v` advances by 1
- The hit detection (`on_l` `at_l` `hit_l` …) compares **the positions before the next move**. The ball moves 2 pixels at a time horizontally, so the paddle position is looked at over a 2-pixel width (with a 1-pixel width the ball can jump over the paddle)
- `out_l` is when the ball is heading left and has come within 2 pixels of the left edge. It adds 1 to the right score and returns the ball to the center. The direction is not changed, so **the ball is served again toward the side that lost the point**
- `bounce` compares "where on the paddle the ball hit" and decides the vertical speed and direction. `paddle` is the paddle movement. With AUTO it compares the ball's center `bc` with the paddle's center `p + 8` and moves 1 pixel closer
- An `if` inside a `function` also becomes comparators and selectors when synthesized (1-5). It is not an order of execution
- The 7-segment score uses the 7 bits of the decoder `seg7` of 1-8 to decide which of the 7 bars (rectangles 2 pixels wide) to make white

- The sound is just 6 bits, `snd_n` (frames left to sound, 5 bits) and `snd_hit` (whether it is the hit sound, 1 bit), plus a few comparisons. `sound` is only an AND that "passes the chosen bit of `v` while frames are left"

lint (`verilator --lint-only -Wall pong.v`) passes with 0 warnings (Verilator 5.042).

## How the sound is made

The 1972 Pong has no oscillator circuit to make sound. **One bit of the counter that counts the screen is already a square wave of a fixed frequency**, so it is enough to pass it only during an event.
In Holden's circuit analysis, the hit is 491.6 Hz, the horizontal sync of 15 731 Hz divided by 32 (the `16V` bit of the vertical counter), and the wall and point are 246 Hz (half of that).

In the circuit of this exercise, one frame is 120 lines at 60 frames per second, so one line is 1/7 200 s. Bit k of the vertical counter `v` is a square wave with a period of 2^(k+1) lines.

| Sound | Bit used | Period | Frequency (60 frames per second) | Length | Original Pong |
| --- | --- | --- | --- | --- | --- |
| Hit | `v[3]` | 16 lines | 7 200 / 16 = **450 Hz** | 1 frame (about 16.7 ms) | 491 Hz, 16 ms |
| Wall bounce | `v[4]` | 32 lines | 7 200 / 32 = **225 Hz** | 1 frame | 246 Hz, 16 ms |
| Point scored | `v[4]` | 32 lines | **225 Hz** | 16 frames (about 0.27 s) | 246 Hz, length of the 555 timer |

- The 2 : 1 ratio is the same as the original Pong. The frequencies are about 8 % lower than the original (because the number of lines differs)
- Events are decided at the end of the frame (`frame_end`), so the sound starts from **the next frame**. The original Pong detected a hit during vertical blanking and sounded it during the next frame
- When the three happen at the same time, the order of choice is point > hit > wall (there is only one pair of `snd_hit` and `snd_n`)
- The 16-frame length of the point sound is a value chosen in this exercise. The time-constant values of the original 555 could not be verified (another measurement gives 257 ms)
- `v` returns to 0 after 119. This is not a whole multiple of 16 or 32 lines, so the phase of the square wave jumps once at the frame boundary, and one frame has 7 peaks at 450 Hz and 4 peaks at 225 Hz. On average this is 420 Hz and 240 Hz, with a 60 Hz "beat" on top

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/logic/03-pong-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 Hit sound, v[3] on sound for one frame
device: ad3
time: 4ms/div
start: 0s
signals:
  hit_l: dio0 edges 0s=1 16.6667ms=0
  snd_on: dio1 edges 0s=0 16.6667ms=1 33.3333ms=0
  v3: dio2 pattern 000000001111111100000000111111110000000011111111000000001111111100000000111111110000000011111111000000001111111100000000000000001111111100000000111111110000000011111111000000001111111100000000111111110000000011111111000000001111111100000000000000001111111100000000111111110000000011111111 bit 138.889us from 0s
  sound: dio3 pattern 000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001111111100000000111111110000000011111111000000001111111100000000111111110000000011111111000000001111111100000000000000000000000000000000000000000000000000000000 bit 138.889us from 0s
cursors: [16.6667ms, 33.3333ms]
```

</details>

- In the left frame (0–16.7 ms) the ball hits the paddle (`hit_l`). At the end of the frame (X1) `snd_n` gets 1, and `snd_on` is 1 only for the next frame (X1–X2). At X2 the count returns to 0 and the sound stops
- `v3` is the square wave of `v[3]`, the same shape every frame. `sound` outputs it as it is only in the frame where `snd_on` is 1 (the time axis assumes 60 frames per second, 1 line = 138.9 µs)
- The clock-by-clock Logic Analyzer (12-10) shows the square wave of `sound` itself

## C++ (harness)

`examples/91-pong/cxx/harness.cpp`. In the form of the `harness.cpp` of 4-7, it runs the clocks of one frame and writes the pixels to an array.

```cpp
// examples/91-pong/cxx/harness.cpp — runs the clocks of one frame and writes the pixels to a 160 × 120 array
#include "Vpong.h"
#include "verilated.h"
#ifdef __EMSCRIPTEN__
#include <emscripten.h>
#else
#define EMSCRIPTEN_KEEPALIVE
#endif
#include <stdint.h>

static Vpong*   top;
static uint8_t  fb[160 * 120];     // 1 byte per pixel (0 or 1)
static uint32_t keys   = 0;        // bit0 left up bit1 left down bit2 right up bit3 right down bit4 left auto bit5 right auto
static uint32_t frames = 0;
static bool     snd_prev = false;   // sound at the previous clock (remembered across frames)
static uint32_t snd_edges  = 0;     // number of times sound went 0 → 1 in this frame
static uint32_t snd_clocks = 0;     // number of clocks sound was 1 in this frame

static void tick() {
    top->clk = 0; top->eval();
    top->clk = 1; top->eval();
}

extern "C" {

EMSCRIPTEN_KEEPALIVE void sim_init() {
    top = new Vpong();
    top->rst = 1; tick();
    top->rst = 0; top->clk = 0; top->eval();
    frames = 0; snd_prev = false;
}

EMSCRIPTEN_KEEPALIVE void set_keys(uint32_t k) { keys = k; }

// 1 frame = 160 × 120 = 19 200 clocks. The pixel goes at the (hpos, vpos) value before the rising edge
EMSCRIPTEN_KEEPALIVE void run_frame() {
    top->up_l = keys & 1;         top->dn_l = (keys >> 1) & 1;
    top->up_r = (keys >> 2) & 1;  top->dn_r = (keys >> 3) & 1;
    top->auto_l = (keys >> 4) & 1; top->auto_r = (keys >> 5) & 1;
    snd_edges = snd_clocks = 0;
    for (int i = 0; i < 160 * 120; i++) {
        top->clk = 0; top->eval();
        fb[top->vpos * 160 + top->hpos] = top->pixel;
        const bool s = top->sound;
        snd_clocks += s;
        if (s && !snd_prev) snd_edges++;
        snd_prev = s;
        const bool last = top->frame_end;
        top->clk = 1; top->eval();
        if (last) break;
    }
    frames++;
}

EMSCRIPTEN_KEEPALIVE uint8_t* get_fb()      { return fb; }
EMSCRIPTEN_KEEPALIVE uint32_t get_score()   { return (uint32_t)top->score_l << 4 | top->score_r; }
EMSCRIPTEN_KEEPALIVE uint32_t get_frames()  { return frames; }
// sound. JS reads get_snd_kind() every frame and plays the sound for the next frame (0 silent, 1 hit 450 Hz, 2 wall and point 225 Hz)
EMSCRIPTEN_KEEPALIVE uint32_t get_snd_kind()   { return top->snd_kind; }
EMSCRIPTEN_KEEPALIVE uint32_t get_snd_edges()  { return snd_edges; }    // for testing: number of square-wave peaks in the last frame
EMSCRIPTEN_KEEPALIVE uint32_t get_snd_clocks() { return snd_clocks; }   // for testing: number of clocks that were 1 in the last frame

} // extern "C"
```

- `run_frame` takes `clk` from 0 to 1 19 200 times. It writes `pixel` at the place of `hpos` `vpos` before the rising edge. After writing the last pixel (`frame_end`) it leaves the loop
- The buttons and switches are packed into the 6 bits of `keys` and put into the Verilog inputs at the start of a frame. Positions move only at the last clock of the frame, so changing the inputs in the middle of a frame has no effect
- `get_fb` returns the address of the array. JS reads 19 200 bytes of the WebAssembly memory (`HEAPU8`) from that address
- `get_snd_kind` is the sound that plays in the next frame (0 silent, 1 hit, 2 wall and point). JS reads it every frame. `get_snd_edges` and `get_snd_clocks` are for testing; they return the number of peaks of `sound` in the last frame and the number of clocks it was 1 (the value at the previous clock is remembered across frames)

## JS (screen)

`examples/91-pong/web/index.html`

```html
<!doctype html>
<html lang="ja">
<head>
<meta charset="utf-8">
<title>91-pong</title>
<style>
  body { background: #222; color: #ddd; font-family: sans-serif; }
  canvas { image-rendering: pixelated; border: 1px solid #555; }
  button { min-width: 4em; margin: 2px; }
  button.on { background: #6c6; }
</style>
</head>
<body>
<canvas id="screen" width="160" height="120" style="width:480px;height:360px"></canvas>
<div>
  Left <button id="ul">Up (W)</button><button id="dl">Down (S)</button><button id="al">AUTO</button>
  Right <button id="ur">Up (↑)</button><button id="dr">Down (↓)</button><button id="ar">AUTO</button>
</div>
<div>Score <span id="score">0 - 0</span> / <span id="frames">0</span> frames
  <button id="snd">Sound OFF</button> <span id="note"></span></div>
<script>
var Module = { onRuntimeInitialized: function () {
  Module._sim_init();
  const ctx = document.getElementById('screen').getContext('2d');
  const img = ctx.createImageData(160, 120);
  let held = 0, sw = 48;                      // held: buttons being held (bit0–3), sw: AUTO switches (bit4, 5. Both on at first)

  function hold(id, bit, key) {               // button: 1 only while held
    const el = document.getElementById(id);
    const on = () => { held |= bit; el.classList.add('on'); };
    const off = () => { held &= ~bit; el.classList.remove('on'); };
    el.addEventListener('pointerdown', on);
    el.addEventListener('pointerup', off);
    el.addEventListener('pointerleave', off);
    addEventListener('keydown', (e) => { if (e.key === key) on(); });
    addEventListener('keyup', (e) => { if (e.key === key) off(); });
  }
  hold('ul', 1, 'w'); hold('dl', 2, 's'); hold('ur', 4, 'ArrowUp'); hold('dr', 8, 'ArrowDown');

  function toggle(id, bit) {                  // switch: toggles at each press and stays
    const el = document.getElementById(id);
    el.classList.toggle('on', (sw & bit) !== 0);   // show the initial state
    el.addEventListener('click', () => { sw ^= bit; el.classList.toggle('on', (sw & bit) !== 0); });
  }
  toggle('al', 16); toggle('ar', 32);

  // sound: read the circuit's snd_kind (0 silent, 1 hit 450 Hz, 2 wall/point 225 Hz) every frame and play a square wave for that frame.
  // The browser cannot make sound until the user has interacted (clicked), so the AudioContext is created by a button
  const TONE = [0, 450, 225];
  let ac = null, osc = null, amp = null, soundOn = false;
  document.getElementById('snd').addEventListener('click', function () {
    soundOn = !soundOn;
    this.textContent = soundOn ? 'Sound ON' : 'Sound OFF';
    if (soundOn && !ac) {
      ac = new AudioContext();
      osc = ac.createOscillator(); osc.type = 'square';
      amp = ac.createGain(); amp.gain.value = 0;
      osc.connect(amp).connect(ac.destination); osc.start();
    }
    if (ac && ac.state === 'suspended') ac.resume();
    if (!soundOn && amp) amp.gain.value = 0;
  });
  function play(kind) {
    if (!soundOn || !amp) return;
    const t = ac.currentTime;
    if (kind) osc.frequency.setValueAtTime(TONE[kind], t);
    amp.gain.setTargetAtTime(kind ? 0.06 : 0, t, 0.002);
    document.getElementById('note').textContent = kind === 1 ? '♪ hit 450 Hz' : kind === 2 ? '♪ wall/point 225 Hz' : '';
  }

  function loop() {
    Module._set_keys(held | sw);
    Module._run_frame();                      // 1 frame = 19 200 clocks
    play(Module._get_snd_kind());             // sound for the next frame
    const fb = new Uint8Array(Module.HEAPU8.buffer, Module._get_fb(), 160 * 120);
    for (let i = 0; i < fb.length; i++) {
      const c = fb[i] ? 255 : 0;
      img.data[i * 4] = img.data[i * 4 + 1] = img.data[i * 4 + 2] = c;
      img.data[i * 4 + 3] = 255;
    }
    ctx.putImageData(img, 0, 0);
    const s = Module._get_score();
    document.getElementById('score').textContent = (s >> 4) + ' - ' + (s & 15);
    document.getElementById('frames').textContent = Module._get_frames();
    requestAnimationFrame(loop);
  }
  requestAnimationFrame(loop);
} };
</script>
<script src="sim.js"></script>
</body>
</html>
```

- A paddle button is **1 only while held** (raised by `pointerdown`, lowered by `pointerup` and `pointerleave`). The keyboard keys W, S and ↑, ↓ do the same
- AUTO is like the switches of 4-7 and toggles at each press. **Both sides are on at first** (`sw = 48`). Right after the page opens the circuits rally against each other, so you can try the sound and triggers at once
- `run_frame` is called once per redraw. The browser redraws about 60 times per second, so the circuit runs 60 × 19 200 = about 1.15 million clocks per second
- The `<canvas>` stays 160 × 120 and CSS widens it 3 times. With `image-rendering: pixelated` the pixels come out square without blurring
- For sound, `get_snd_kind` is read every frame, and **for that one frame only** the frequency of an `OscillatorNode` (square wave) is set to 450 Hz or 225 Hz and the `GainNode` is opened. Sampling the circuit's `sound` every clock and streaming it would break up unless the simulation were driven from the audio side, because the redraw clock and the audio clock are separate. This exercise just reads it once per frame
- The browser cannot make sound until the user has interacted (clicked). The "Sound ON" button creates the `AudioContext`
- The live page at the URL above adds a Logic Analyzer and smartphone handling to this short version. The smartphone handling has three parts. It shrinks to the screen width and puts thumb-sized buttons at the left and right ends. It also lowers a button on `pointercancel` so a long press does not stay held. iPhone Web Audio is silenced by the mute switch by default, so inside the "Sound ON" tap it sets `navigator.audioSession.type` to `playback`, and for older iOS it also loops a silent `<audio>`

## Procedure

1. Copy soft-fpga (0-2). Put the three files above under `examples/91-pong/`
2. Copy `scripts/build-wasm-02.sh` to make `scripts/build-wasm-91.sh`. What changes is the example's location, `OBJ_DIR`, the Verilog file and the list of exported functions (the same idea as 4-7).
   This example has no Logic Analyzer functions, so remove `${LA_EXPORTS}`, and since JS reads `HEAPU8`, set `EXPORTED_RUNTIME_METHODS` to `HEAPU8`

   ```bash
   # bash on WSL2
   verilator --cc "$EXAMPLE/verilog/pong.v" --Mdir "$OBJ_DIR"
   # … (same as 02 up to wasm_compile_verilated_cpp)
   em++ $COMMON_FLAGS "$OBJ_DIR"/V*.cpp "$OBJ_DIR/verilated.wasm.o" "$EXAMPLE/cxx/harness.cpp" \
       -s EXPORTED_FUNCTIONS="[\"_sim_init\",\"_set_keys\",\"_run_frame\",\"_get_fb\",\"_get_score\",\"_get_frames\",\"_get_snd_kind\",\"_get_snd_edges\",\"_get_snd_clocks\"]" \
       -s EXPORTED_RUNTIME_METHODS='["HEAPU8"]' \
       -s ALLOW_MEMORY_GROWTH=1 -s EXIT_RUNTIME=0 -o "$EXAMPLE/web/sim.js"
   ```

3. As in 4-3, run it with the docker `build-wasm`

   ```bash
   # bash on WSL2
   docker compose -f docker/compose.yml run --rm build-wasm scripts/build-wasm-91.sh
   ```

4. Start a web server in `examples/` (`python3 -m http.server 8081`) and open `/91-pong/web/`. The same thing is published at the URL above
5. Both AUTO switches are on from the start, and the circuits rally against each other. With AUTO off you can hit with W and S (left) and ↑ and ↓ (right)

## What the screen should show

Lines 58–61 right after opening (frame 1). Drawn as if `pixel` were viewed in Logic, on a tentative scale that assumes 1 clock = 1 µs.
After reset the ball is at (78, 58), and both paddles are on lines 52–67.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/12-projects/logic/03-pong-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 pixel is 1 inside shapes (1 µs per clock)
device: generic
time: 40us/div
start: -20us
signals:
  V0: edges -20us=0 0s=1 160us=0 320us=1
  RACKET: edges -20us=0 6us=1 9us=0 151us=1 154us=0 166us=1 169us=0 311us=1 314us=0 326us=1 329us=0
  BALL: edges -20us=0 78us=1 81us=0 238us=1 241us=0
  PIXEL: edges -20us=0 6us=1 9us=0 78us=1 81us=0 151us=1 154us=0 166us=1 169us=0 238us=1 241us=0 311us=1 314us=0 326us=1 329us=0
cursors: [6us, 78us]
```

</details>

| Line | `h` where `pixel` is 1 | What |
| --- | --- | --- |
| 59 (0–159 µs in the figure) | 6–8, 78–80, 151–153 | left paddle, ball, right paddle |
| 60 (160–319 µs) | 6–8, 78–80, 151–153 | the same. On line 60 `v[2]` is 1, so the net at 79 is also 1, but it overlaps the ball |
| 61 (320 µs on) | 6–8, 79, 151–153 | the ball is gone (lines 58–60). Only the net at 79 |

- `V0` is the lowest bit of the vertical counter `v`. It inverts at every new line, so the line boundaries (every 160 clocks) show. The −20–0 µs at the left end of the window is the end of line 58
- `RACKET` and `BALL` are the outputs of the paddle and ball comparators (`racket` and `ball`). `PIXEL` is their OR with the wall, net and score. The net on line 60 (239 µs) overlaps the ball, so `PIXEL` has the same shape as `BALL`
- X1 (6 µs) is the left edge of the left paddle, X2 (78 µs) the left edge of the ball. ΔX (delta) of 72 µs is 72 pixels, the same as `bx` − 6 = 78 − 6
- One frame is 19 200 µs (on this scale). When it is run in step with the browser redraw, the real time is unrelated to that, and one frame is about 16.7 ms

## Values to check

Run with a testbench on Verilator 5.042 on a PC, and in the browser (Playwright's Chromium) built with Verilator 5.048 and Emscripten in docker.
Checked by adding 91-pong to a copy of soft-fpga at f89a885.

| Item | Value | Kind |
| --- | --- | --- |
| number of white pixels in frame 1 | 946 (wall 640, net 58, paddles 96, ball 8 (1 pixel overlaps the net), the score 0 at 72 × 2) | checked by running on a PC. How it is counted is below |
| 300 frames with nothing pressed | the right score is 7 (the first at frame 39). The ball never hits the left paddle | checked by running on a PC |
| hold left up | in 30 frames the top of the paddle stops at 2 (just below the top wall) | checked on a PC and in the browser (W key for 1 s) |
| 3600 frames with both on AUTO (1 minute at 60 frames/s) | the paddles hit 51 times, no points are scored | checked by running on a PC |
| browser redraw | about 300 frames in 5 s (about 60 frames/s, the circuit at about 1.15 million clocks/s) | checked in the browser |

- Breakdown of 946: the walls are 160 × 2 lines × 2 = 640. The net is the 60 lines where `v[2]` is 1, minus lines 118 and 119 that overlap the wall, = 58. The paddles are 3 × 16 × 2 = 96.
  The ball is 8 because (79, 60) of its 9 pixels overlaps the net. The score "0" is 6 bars × 16 pixels − 6 corner overlaps × 4 = 72
- No points are scored between two AUTO paddles because an AUTO paddle keeps up well with the vertical movement of the ball (1–2 pixels per frame). A ball made faster vertically by a return off the end of the paddle can overtake it, but this did not happen in 1 minute.
  In the browser, when AUTO was turned on with the paddle at the edge, a point was scored (the ball came before the paddle caught up)
- With nothing pressed, the ball moves left while dropping 1 pixel at a time and passes below the left paddle (lines 52–67). It is served again toward the side that lost the point (left), so the same thing repeats

## Putting it on the FPGA

```bash
# bash on WSL2
yosys -p "read_verilog pong.v; synth_gowin -top pong; stat"
```

| Part | yosys 0.33 | yosys 0.70+16 | Before adding sound (0.33 / 0.70+16) |
| --- | --- | --- | --- |
| LUT (LUT1–LUT4) | 758 | 342 | 536 / 310 |
| carry circuit (ALU) | 578 | 494 | 573 / 483 |
| flip-flop | 75 | 75 | 69 / 69 |

- The 75 flip-flops are all of the game's memory (counters `h` `v`, positions `bx` `by` `pl` `pr`, direction, score, and the 6 bits of sound). Fewer than the accelerator of 12-1 (79)
- **The sound part** is LUT +32, ALU +11, FF +6 on 0.70+16. More than the estimate (LUT +10–20). This is because the wall detection (`wall_top` `wall_bot`) and the hit detection are compared again separately from the position update. On 0.33 the LUT count swings by a large +222 (the tool version changes how comparators and selectors are built. The true increase for this exercise is thought to be close to the 0.70+16 value, but this has not been verified)
- There are many ALUs because the tool builds comparators (`<` `>=`) from subtraction carry circuits. There are about 40 places that compare
- 4–9 % of the 8 640 LUTs of the Tang Nano 9K's FPGA (GW1NR-9). To put it on a real FPGA, a circuit that turns `pixel` into a VGA or HDMI signal (retrace and sync signals) is needed separately. This exercise does not build it
- To sound `sound` on a real FPGA, connect a **piezo buzzer** from one 3.3 V pin through a series resistor (330 Ω – 1 kΩ). Do not drive a speaker (8 Ω) directly from a pin; drive it with a transistor such as the 2SC1815, because it would exceed the pin's current limit. This exercise is not built, so there is no figure

## Verification by simulation (including items out of scope)

The `pong.v` and `harness.cpp` of the text and the testbench `sim/03-pong-tb.cpp` were built and run on Verilator 5.042. They are in `sim/03-pong.v`, `sim/03-pong-harness.cpp`,
`sim/03-pong-index.html` and `sim/03-pong-build-wasm.sh` (`scripts/build-wasm-91.sh`). The testbench has a model that rewrites the same game in C++,
and **compares all 160 × 120 pixels and the score with the circuit every frame** (the positions of the ball and paddles appear in the pixels, so the positions are compared too).

```text
no input: 300 frames, lit pixels in frame 0 = 946, paddle hits 0, points 7 (first at frame 39), score 0-7
hold up (left): 30 frames, lit pixels in frame 0 = 946, paddle hits 0, points 0 (first at frame -1), score 0-0
  left paddle top after holding up: 2
both auto: 3600 frames, lit pixels in frame 0 = 946, paddle hits 51, points 0 (first at frame -1), score 0-0
random keys: 10000 frames, lit pixels in frame 0 = 946, paddle hits 59, points 146 (first at frame 179), score 7-9
sound: 2660 frames (hit 110, wall/score 2550), rising edges per frame: hit tone 7..7, low tone 4..4, wall bounces 102
PASS
```

For the sound, every frame, the square wave made from the model's `snd_n` and `snd_hit` (120 lines, 1 or 0 per line) was compared with the circuit's `sound`.
**The number of peaks (times it went 0 → 1) and the number of clocks it was 1** (160 clocks per line × the number of lines at 1) agreed in every frame, and the kind of sound that plays in the next frame (`snd_kind`) also agreed.
Sound played in 2 660 frames; the hit sound (`v[3]`) had 7 peaks per frame and the wall and point sound (`v[4]`) 4. It was also checked that all three kinds of sound (hit, wall, point) played (102 wall bounces).
It was also checked that the test fails when the model's sound lengths are broken on purpose (point from 16 frames to 15, hit sound from `v[3]` to `v[4]`).

`random keys` changed the 6 buttons and switches at random every 30 frames and ran 10 000 frames (the score returns to 0 after 9, so 146 points end at 7 to 9).
In every frame not a single pixel differed between the circuit and the model, and the ball stayed inside the top and bottom walls.

For the browser, `examples/91-pong` and `scripts/build-wasm-91.sh` were placed in a copy of soft-fpga at f89a885 and built with the `sfa-dev-wasm` docker (Verilator 5.048, Emscripten)
(`sim.wasm` 149 589 bytes). It was opened in Playwright's Chromium and the following was checked by script.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall`) | 0 warnings | 0 | Agrees |
| white pixels in frame 1 | 946 | 946 (PC). In the browser, 939 on the screen 1.5 s after opening (the score had become 0 to 2, and a "2" is 7 pixels fewer than a "0") | Agrees |
| `pixel` on lines 58–61 of Fig. 4 | 6–8, 78–80, 151–153 (79 on line 61) | the same (read from the `run_frame` array) | Agrees |
| hold the W key for 1 s | top of the paddle at 2 | white in column 7 of the `<canvas>` on lines 2–17 | Agrees |
| (in the version where AUTO was off at first) turn on both AUTO for 5 s | frames and score advance | 156 → 456 frames, score 0-3 → 0-5, no errors in the console (only the favicon 404) | Agrees |
| 10 s after opening (the version with both AUTO on from the start) | they rally. No points, hits occur | score 0-0 at frame 603, hit sound 9 times (`get_snd_kind` is 1), wall/point sound 7 frames. With AUTO off the W key moved the paddle | Agrees |
| redraw speed | about 60 frames/s | 300 frames/5 s | Agrees (value in headless Chromium) |
| synthesis (0.33 / 0.70+16) | LUT 758 / 342, ALU 578 / 494, FF 75 | LUT1 338 + LUT2 79 + LUT3 109 + LUT4 232 / 86 + 65 + 62 + 129, DFF 14 + DFFR 8 + DFFRE 38 + DFFSE 15 (both) | Agrees |
| sound frequency and length | hit 450 Hz (1 frame), wall 225 Hz (1 frame), point 225 Hz (16 frames) | the number of peaks and of clocks at 1 agree between the model and the circuit in every frame (hit 7 peaks/frame, wall and point 4 peaks/frame) | Agrees |
| kind of sound in the browser | `get_snd_kind` becomes 1, 2, 2 for hit, wall, point | with both AUTO, 1 (hit) and 2 (wall/point) appeared frame by frame. The 2 of a point lasted 16 frames | Agrees |
| actual sound in the browser | square waves of 450 Hz and 225 Hz | up to creating the `AudioContext` and setting the frequency of the `OscillatorNode` (no errors). **Not checked by ear** | Out of scope |
| playability when hit with a human finger | — | for a person to see and play | Out of scope |

The point scored in the browser with AUTO came from turning on AUTO after the W key had moved the left paddle to the top edge; the start differs from the PC test `both auto` (AUTO right after reset).

## Sources

Original work. The way the on-screen buttons and the WebAssembly functions are attached follows `examples/02-traffic-fsm` (`cxx/harness.cpp`, `web/index.html`, `scripts/build-wasm-02.sh`) of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga) (MIT)
and 90-switches of 4-7, which imitated it.
91-pong was written for this exercise. It was added to `examples/91-pong` of the soft-fpga repository (`pong.v`, `cxx/harness.cpp`, `web/index.html`, `scripts/build-wasm-91.sh`) and published on GitHub Pages. The live page has a Logic Analyzer (12-10), and the `harness.cpp` of the text is the minimal version without that recording.

Fig. 1 is a screenshot of the live page (91-pong of soft-fpga) (`sim/03-pong-screen-raw.png`) with the names of the shapes and the position numbers overlaid by `sim/03-pong-screen-overlay.py` (Pillow), cropped to the game screen only (the row of buttons is not included).

- That the 1972 Pong was designed with TTL circuits, and that it divided the paddle into 8 segments to change the return angle: the [Pong](https://en.wikipedia.org/wiki/Pong) article (Development and history) (Wikipedia). The paddle in this exercise is divided into the 4 pixels at each end and the other 3 parts
- Sound frequencies, lengths and how they are made (hit 491.6 Hz is the `16V` output, wall and point 246 Hz, hit and wall 16 ms): "PONG SOUND SYSTEM" in H. Holden's circuit analysis [ATARI PONG E CIRCUIT ANALYSIS & LAWN TENNIS](https://www.pong-story.com/LAWN_TENNIS.pdf). The value of the point sound length (the 555 timer) could not be read from this document. Another measurement (an article introducing Caprani's analysis: wall 226 Hz, 16 ms; hit 459 Hz, 96 ms; point 490 Hz, 257 ms) differs in frequencies and lengths, but the article itself could not be read and has not been checked
