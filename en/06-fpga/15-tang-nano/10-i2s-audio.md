---
book: fpga
chapter: 15
id: 15-10
title: Make Sound with the 20K's I2S Amplifier — a Sine Table Sent at 46.875 kHz (about 48 kHz)
tier: 200
source: 自作
board: BB
device: FPGA
ja: bcf9c2332f74cfbef63edd2cc99008f202c99505
---

# 15-10 Make Sound with the 20K's I2S Amplifier — a Sine Table Sent at 46.875 kHz (about 48 kHz)

> [!WARNING]
> **This exercise has not been built on hardware.** The Verilog passed the Verilator lint; in a PC simulation the I2S was read back the same way the receiver reads it;
> and synthesis, place-and-route and bitstream generation for the Tang Nano 20K passed with Yosys, nextpnr and gowin_pack.
> Programming and the sound from the speaker have not been checked. "Values to check" are calculated and simulated values.
> On 2026-12-22 a circuit was added that makes the board's RGB LED a level meter (8-29). This has not been checked on hardware either.

The Tang Nano 20K carries an IC (MAX98357A) that takes a digital audio signal and drives a speaker.
It combines a DAC and an amplifier, and the FPGA sends it the audio values (samples) as numbers over 3 wires called **I2S**.
Unlike the ΔΣ (delta-sigma) of 10-9 or the PWM of 10-10, the FPGA side does not need to turn them into a 1-bit wave.

In this exercise you build the I2S frame and send sine waves (440 Hz and 1 kHz) made the same way as the DDS of 10-8. The new principle is **the rules of the I2S frame**.

**The title says 48 kHz, but the sample rate this exercise puts out is 46 875 Hz** (2.34 % slower than 48 kHz). That is because it is made by dividing 27 MHz by an integer; the reason is below.

## The 3 wires of I2S

| Wire | FPGA pin | Role |
| --- | --- | --- |
| BCLK | 56 | bit clock. One period per bit |
| LRCLK (WS) | 55 | left/right select. Left while 0, right while 1. One period is one sample |
| DIN | 54 | the audio value. Two's complement, one bit at a time from the most significant bit |
| PA_EN | 51 | enables the amplifier (not an I2S wire). Sipeed's example holds it at 1 |

There are 3 rules (the figures and text of the MAX98357A datasheet).

1. **The receiver reads DIN on the rising edge of BCLK.** The sender changes DIN and LRCLK on the falling edge (the I2S convention). The changing edge and the reading edge are half a period apart, which gives margin for setup and hold (9-1)
2. **Left while LRCLK is 0, right while it is 1.**
3. **The most significant bit of each channel comes out 1 BCLK after LRCLK changes.** Being one bit late, the least significant bit lands in the first BCLK after LRCLK has changed to the next channel

The 3rd is the quirk of I2S. Break it (put the MSB out at the same time as LRCLK) and it becomes another format called "left-justified", and the values are heard off by a factor of 2 or a half.

One MAX98357A plays only one channel. Which of left and right it plays is decided by how the IC's SD_MODE pin is connected.
**How PA_EN connects to SD_MODE on the board was not checked.** This exercise sends the same value to left and right, so the sound is the same whichever is selected.

## Making the sample rate from 27 MHz

The MAX98357A requires BCLK to be 32, 48 or 64 times LRCLK (the datasheet table). No master clock (MCLK) is needed.
This exercise uses 16 bits × 2 channels, 32 BCLK per frame.

| Way | BCLK | Sample rate (LRCLK) | Difference from 48 kHz |
| --- | --- | --- | --- |
| exactly 48 kHz wanted | 1.536 MHz (27 MHz ÷ 17.578) | 48 000 Hz | 0 (not an integer division) |
| 27 MHz ÷ 17 | 1.588 MHz | 49 632 Hz | +3.40 % |
| **27 MHz ÷ 18 (this exercise)** | **1.500 MHz** | **46 875 Hz** | **−2.34 %** |

- 27 MHz does not divide evenly into 1.536 MHz. Divided by 18, BCLK is 9 clocks high and 9 low: a wave with 50 % duty and no wobble (jitter)
- The datasheet table gives the LRCLK range as 30.4 to 50.4 kHz (typical 48 kHz). 46 875 Hz is inside it.
  On the other hand, the text also says "only 8, 16, 32, 44.1, 48, 88.2 and 96 kHz are supported". **Whether it plays at 46 875 Hz is to be checked on hardware**
- Sipeed's example (`audio`) also uses as BCLK 1.5 MHz, a PLL-made 6 MHz divided by 4, as "an approximation of 1.536 MHz". The same rate as this exercise
- A non-integer division can also be averaged out by mixing 17 and 18 (the mean comes out right). But then the BCLK period wobbles by one clock (37 ns).
  The BCLK jitter the datasheet allows is 0.5 ns (RMS) in components below 40 kHz and 12 ns (RMS) over a wide band, so this method is not used
- The pitch is decided by the sample rate. Compute the DDS step (FTW) at 46 875 Hz and **the pitch comes out right** (computing as if it were 48 kHz makes it 2.34 % low).
  When exactly 48 kHz is needed, make a clock close to 1.536 MHz with a PLL (8-10)

## Making the sine wave

The same as the DDS of 10-8. Add FTW to a 24-bit phase, and look up a 64-word sine table with the upper 6 bits. The difference is that the add happens not every clock but **every sample** (46 875 Hz).

| Tone wanted | FTW = round(f × 2<sup>24</sup> ÷ 46 875) | Frequency out (calculated value) |
| --- | --- | --- |
| 440 Hz (S1) | 157 482 | 439.9996 Hz |
| 1 kHz (S2) | 357 914 | 1000.0002 Hz |

- The table values are round(2047 × sin(2π (pi) i ÷ 64)). That is 1/16 of the 16-bit full scale (32 767), **held down to −24 dB** ("Volume" below)
- A 64-word table holds one cycle only in 5.6° steps, so the waveform is a staircase with harmonics on it (10-8). It sounds like a sine wave to the ear, roughly

## Verilog

### i2s_tx.v — building the frame

```verilog
// I2S transmitter (16 bits × 2 channels, 32 BCLK per frame). Divides clk by DIV to make BCLK.
// LRCLK changes on the falling edge of BCLK; 0 is left, 1 is right. The MSB of each channel comes out 1 BCLK after LRCLK changes.
// DIN changes on the falling edge of BCLK, and the receiver (MAX98357A) reads on the rising edge
module i2s_tx #(
    parameter DIV = 18                 // clocks per BCLK (27 MHz ÷ 18 = 1.5 MHz; 46 875 Hz with 32 BCLK)
) (
    input             clk,
    input      [15:0] left,            // taken in at the slot after tick
    input      [15:0] right,
    output reg        bclk,
    output reg        lrclk,
    output reg        din,
    output reg        tick             // 1 only at the head of a frame (the clock entering slot 0). Asks for the next sample
);
    localparam integer W = $clog2(DIV);
    reg [W-1:0] cnt;                   // counts clocks within a BCLK. 0 in the first half, 1 in the second
    reg [4:0]   slot;                  // BCLK number within the frame, 0 to 31
    reg [31:0]  sh;
    initial begin cnt = {W{1'b0}}; slot = 5'd0; sh = 32'd0; bclk = 1'b0; lrclk = 1'b0; din = 1'b0; tick = 1'b0; end

    wire [W-1:0] ncnt  = (cnt == DIV[W-1:0] - 1'b1) ? {W{1'b0}} : cnt + 1'b1;
    wire [4:0]   nslot = slot + 5'd1;
    always @(posedge clk) begin
        bclk <= (ncnt >= DIV[W-1:0] / 2);           // driven from a flip-flop; a comparator wired straight to the pin glitches at transitions
        tick <= 1'b0;
        if (cnt == DIV[W-1:0] - 1'b1) begin          // falling edge of BCLK. To the next slot
            cnt   <= {W{1'b0}};
            slot  <= nslot;
            lrclk <= nslot[4];                       // slots 0 to 15 are left, 16 to 31 right
            tick  <= (nslot == 5'd0);
            if (nslot == 5'd1) begin                 // the left MSB is 1 BCLK after LRCLK becomes 0
                din <= left[15];
                sh  <= {left[14:0], right, 1'b0};
            end else begin
                din <= sh[31];
                sh  <= {sh[30:0], 1'b0};
            end
        end else
            cnt <= cnt + 1'b1;
    end
endmodule
```

- LRCLK is 0 in slots 0 to 15 and 1 in 16 to 31. The left MSB goes out in slot 1, so the 32-bit shift register gets
  `{left[14:0], right, 1'b0}` and shifts out one bit at a time from slot 2. The right LSB goes out in slot 0 of the next frame
- BCLK and LRCLK do not stop even while no sound is being made. The datasheet warns that "stopping LRCLK while BCLK is present can produce a large DC output"
- **BCLK comes from a flip-flop.** At first it was `assign bclk = (cnt >= 9)`, a comparator wired straight to the pin. Where several counter bits change at once (15 → 16 and so on)
  a very short glitch can appear, and the amplifier counts it as an extra clock and slips a bit. On 2026-12-19, in 8-29, a harsh crackle rode on the beeps
  and went away once BCLK came from a flip-flop. The comparison uses the next counter value `ncnt`, so BCLK changes at the same times as before (checked in simulation: not one clock differs)

### top.v — the top level for the Tang Nano 20K

```verilog
// Top level for the Tang Nano 20K. Sends a sine wave to the board's I2S amplifier (MAX98357A) only while a button is held.
// S1 (pin 88) gives 440 Hz, S2 (pin 87) 1 kHz. Releasing sets PA_EN to 0 and stops the amplifier.
// The sine wave is made like the DDS of 10-8, but the phase advances every sample (46 875 Hz), not every clock
// The board's RGB LED is a level meter for the loudness of the sound sent out (level_meter of 8-29)
module top #(
    parameter [23:0] FTW_A = 24'd157_482,   // 440 Hz. 2^24 × 440 ÷ 46 875
    parameter [23:0] FTW_B = 24'd357_914    // 1 kHz. 2^24 × 1000 ÷ 46 875
) (
    input  clk,                        // pin 4. The board's 27 MHz
    input  s1,                         // pin 88. Button S1 (1 when pressed)
    input  s2,                         // pin 87. Button S2 (1 when pressed)
    output pa_en,                      // pin 51. Enables the amplifier (runs at 1)
    output bclk,                       // pin 56
    output lrclk,                      // pin 55
    output din,                        // pin 54
    output rgb                         // pin 79. DIN of the board's RGB LED (WS2812). Level meter (8-29)
);
    // 64-word sine table: round(2047 × sin(2π i / 64)). Held down to 1/16 of the 16-bit full scale (32 767) (−24 dB)
    function signed [15:0] sine64(input [5:0] i);
        case (i)
            6'd0:    sine64 = 16'sd0;  6'd1:    sine64 = 16'sd201;  6'd2:    sine64 = 16'sd399;  6'd3:    sine64 = 16'sd594;
            6'd4:    sine64 = 16'sd783;  6'd5:    sine64 = 16'sd965;  6'd6:    sine64 = 16'sd1137;  6'd7:    sine64 = 16'sd1299;
            6'd8:    sine64 = 16'sd1447;  6'd9:    sine64 = 16'sd1582;  6'd10:   sine64 = 16'sd1702;  6'd11:   sine64 = 16'sd1805;
            6'd12:   sine64 = 16'sd1891;  6'd13:   sine64 = 16'sd1959;  6'd14:   sine64 = 16'sd2008;  6'd15:   sine64 = 16'sd2037;
            6'd16:   sine64 = 16'sd2047;  6'd17:   sine64 = 16'sd2037;  6'd18:   sine64 = 16'sd2008;  6'd19:   sine64 = 16'sd1959;
            6'd20:   sine64 = 16'sd1891;  6'd21:   sine64 = 16'sd1805;  6'd22:   sine64 = 16'sd1702;  6'd23:   sine64 = 16'sd1582;
            6'd24:   sine64 = 16'sd1447;  6'd25:   sine64 = 16'sd1299;  6'd26:   sine64 = 16'sd1137;  6'd27:   sine64 = 16'sd965;
            6'd28:   sine64 = 16'sd783;  6'd29:   sine64 = 16'sd594;  6'd30:   sine64 = 16'sd399;  6'd31:   sine64 = 16'sd201;
            6'd32:   sine64 = 16'sd0;  6'd33:   sine64 = -16'sd201;  6'd34:   sine64 = -16'sd399;  6'd35:   sine64 = -16'sd594;
            6'd36:   sine64 = -16'sd783;  6'd37:   sine64 = -16'sd965;  6'd38:   sine64 = -16'sd1137;  6'd39:   sine64 = -16'sd1299;
            6'd40:   sine64 = -16'sd1447;  6'd41:   sine64 = -16'sd1582;  6'd42:   sine64 = -16'sd1702;  6'd43:   sine64 = -16'sd1805;
            6'd44:   sine64 = -16'sd1891;  6'd45:   sine64 = -16'sd1959;  6'd46:   sine64 = -16'sd2008;  6'd47:   sine64 = -16'sd2037;
            6'd48:   sine64 = -16'sd2047;  6'd49:   sine64 = -16'sd2037;  6'd50:   sine64 = -16'sd2008;  6'd51:   sine64 = -16'sd1959;
            6'd52:   sine64 = -16'sd1891;  6'd53:   sine64 = -16'sd1805;  6'd54:   sine64 = -16'sd1702;  6'd55:   sine64 = -16'sd1582;
            6'd56:   sine64 = -16'sd1447;  6'd57:   sine64 = -16'sd1299;  6'd58:   sine64 = -16'sd1137;  6'd59:   sine64 = -16'sd965;
            6'd60:   sine64 = -16'sd783;  6'd61:   sine64 = -16'sd594;  6'd62:   sine64 = -16'sd399;  default: sine64 = -16'sd201;
        endcase
    endfunction

    reg [1:0]  b1, b2;                 // the buttons change independently of the clock, so take them through 2 stages
    reg [23:0] phase;
    reg [15:0] sample;
    reg        on;
    wire       tick;
    initial begin b1 = 2'b00; b2 = 2'b00; phase = 24'd0; sample = 16'd0; on = 1'b0; end

    always @(posedge clk) begin
        b1 <= {b1[0], s1};
        b2 <= {b2[0], s2};
        if (tick) begin                // once per frame. Make the next sample
            on <= b1[1] | b2[1];
            if (b1[1] | b2[1]) begin
                phase  <= phase + (b2[1] ? FTW_B : FTW_A);
                sample <= sine64(phase[23:18]);
            end else begin
                phase  <= 24'd0;       // when released, reset the phase to 0 and send 0
                sample <= 16'd0;
            end
        end
    end

    i2s_tx u_i2s (.clk(clk), .left(sample), .right(sample),
                  .bclk(bclk), .lrclk(lrclk), .din(din), .tick(tick));

    assign pa_en = on;

    level_meter u_meter (.clk(clk), .tick(tick), .sample(sample), .rgb(rgb));   // RGB LED: loudness of the sound sent out (8-29)
endmodule
```

- **It plays only while a button is held.** On release it sends 0 and sets PA_EN to 0. A loud sound does not keep playing right after programming
- There is no reset button, so the initial values are given with `initial` (2-18)
- **The board's RGB LED is a level meter for the loudness of the sound sent out.** `sample` and `tick` go to `level_meter` (`29-level-meter.v`) of [8-29](../08-fpga-board/29-beep-button.md). How it works and the order of the colors (green → yellow → red) are in "The RGB LED level meter" of 8-29. The amplitude 2047 of this exercise is −24 dBFS, so it is green while a button is held. On release it falls 20 dB in about 1.5 s and goes out below −60 dBFS. Put `ws2812.v` (7-12), `29-level-meter.v` and the color table `29-level-meter.hex` in the same folder

The constraint file `top.cst`. Pins 54, 55, 56 and 51 are the same numbers as Sipeed's example (`audio/src/audio.cst` of TangNano-20K-example). Pin 79 is the RGB LED (the same as 7-12 and 15-1).

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "s1" 88;
IO_PORT "s1" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "s2" 87;
IO_PORT "s2" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "pa_en" 51;
IO_PORT "pa_en" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "bclk" 56;
IO_PORT "bclk" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "lrclk" 55;
IO_PORT "lrclk" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "din" 54;
IO_PORT "din" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "rgb" 79;
IO_PORT "rgb" IO_TYPE=LVCMOS33 DRIVE=8;
```

## Connecting a speaker

The amplifier output is the board's 2 wires `SPEAKER_P` and `SPEAKER_N` (OUTP and OUTN of the MAX98357A).
In Sipeed's pin diagram they come out at the "SPEAKER CONNECTOR" on the front of the board, the 2 holes marked "SPK" on the back
(P on the pin 56 side, N on the pin 54 side). They are amplifier outputs, not FPGA pins.

- **Connect a speaker with a voice coil (a dynamic speaker) of 4 Ω or 8 Ω.** The datasheet's output figures are given for 4 Ω and 8 Ω.
  Easy to handle is a small one of about 8 Ω, 0.5 to 1 W, 30 to 40 mm in diameter
- This IC puts no LC filter on its output; the inductance of the speaker's voice coil smooths the square wave (the datasheet asks for more than 10 µH;
  an ordinary 8 Ω speaker is 20 to 100 µH). **A piezo speaker (piezo buzzer) has no coil, so do not connect it to this output.**
  For just a beep, drive it from another FPGA pin without the amplifier
- Connect the speaker's 2 wires between P and N. **Connect neither to GND** (it is a BTL output where both wires move; tying one to GND is a short circuit)
- Output limits (5 V, 1 % distortion): 2.5 W into 4 Ω, 1.4 W into 8 Ω (3.2 W and 1.8 W at 10 % distortion). Even if the speaker's rating is smaller than this,
  with the amplitude of this exercise it stays within a few tens of mW, as in "Volume" below
- When looking at the output waveform, do not put a grounded oscilloscope probe on P or N (the clip shorts the output to GND).
  With the Analog Discovery 3, put the 2 wires on 1+ and 1− and look at the difference. What you see is the unsmoothed square wave (PWM)

Fig. 1 is the wiring that inserts the board in a breadboard, plays the speaker and looks at the output differentially with the Analog Discovery 3. Neither the P nor the N wire is GND, so neither red nor black is used for them. Programming is done through the USB-C cable; after programming it can also run on 3 AA batteries (4.5 V) (top left). The figure shows S1 held down while the speaker plays, and the RGB LED (the level meter) is green.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/breadboard/10-i2s-audio.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 1 A speaker on the Tang Nano 20K
board: full
parts:
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [1-, 1+]
  BAT:
    type: device
    at: top
    label: Batt 4.5V (3xAA)
    pins: ["+", "-"]
  U1: tang-nano-20k @ b10 rgb=green
  W1:
    type: usb-cable
    from: U1.USB
  D1: schottky c1 c5 1N5819 cap=above
  SP1: speaker b36 b32 8Ω
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - U1.SPEAKER_P -- a36 orange
  - U1.SPEAKER_N -- a32 blue
  - AD.1+ -- e36 yellow
  - AD.1- -- e32 green
```

</details>

- The battery + goes into column 1 (`a1`), through the Schottky diode D<sub>1</sub> (1N5819; `c1` is the anode, the cathode on the striped side is `c5`) to
  the top + rail (from `a5`). From the + rail a red wire goes down to the board's `5V` (position 40, column 10).
  The battery − goes to the top − rail, and the board's `GND` (position 39, column 11) also goes to the − rail
- **D<sub>1</sub> stops the 5 V of USB from flowing into the batteries when the USB cable and the batteries are connected at the same time** (the same idea as putting one in VSYS of the Pico 2 in 11-11 of the circuits book).
  The 4.5 V of the batteries drops about 0.3 V in D<sub>1</sub>, so about 4.2 V reaches `5V` (calculated value). With USB connected, its 5 V is higher, so the board takes power from USB
- **Whether the board and amplifier run on power fed into the `5V` pin, and whether the board's internal supplies (3.3 V and others) come up from 4.2 V, has not been checked** (the board schematic has not been read).
  The amplifier draws more current at loud volume, so if the sound distorts or stops, compare by powering from USB-C
- Only the current of the board and amplifier flows through the breadboard. At the volume of this exercise (up to a few tens of mW, "Volume" below) it is not expected to exceed 200 mA (not measured), within the board's limits (200 mA per hole, 500 mA in total)

## Volume

**Try the speaker at a low volume first.** The MAX98357A is an IC that can put 3.2 W (10 % distortion) into 4 Ω (ohms) at 5 V, and sending full-scale values is too much for a small speaker.

- The amplitude of this exercise is 1/16 of full scale (−24 dB). Calculated from the datasheet's gain reference (2.1 dBV at full scale), with a gain of 9 dB
  the output is 2.1 + 9 − 24 = −12.9 dBV = 0.23 V (RMS value), about 6 mW into an 8 Ω speaker. Even at the maximum gain of 15 dB it is 0.45 V, about 25 mW (calculated values)
- **The board's gain setting (how the GAIN_SLOT pin is connected) was not checked.** It is one of 3 to 15 dB, and the numbers above move within that range
- To make it quieter, change the 2047 of the table to 511 (−36 dB) or similar. Do not try it with your ear close to the speaker

## Run it (simulation)

The testbench (`sim/10-i2s-audio-tb.v`) reads the same way the receiver does: it reads DIN on the rising edge of BCLK and takes 16 bits with the bit after an LRCLK change as the MSB.
From 0 to 2 ms nothing is pressed, for the next 30 ms S2 is pressed, and after a 2 ms gap S1 is pressed for 50 ms.

```bash
# bash on WSL2
iverilog -g2012 -s tb_i2s -o tb 10-i2s-audio-tb.v 10-i2s-audio-top.v 10-i2s-audio-i2s.v \
    ../../08-fpga-board/sim/29-level-meter.v ../../07-serial/sim/12-ws2812.v
vvp tb
```

```text
while released: frames with a non-zero sample or pa_en = 1: 0
  sample 0: 201
  sample 1: 399
  sample 2: 783
  sample 3: 965
  sample 4: 1137
  sample 5: 1447
  sample 6: 1582
  sample 7: 1702
   S2 : 1406 frames, left/right differences 0, values -2047 to 2047, upward zero crossings 29, frequency 999.62 Hz
   S1 : 2344 frames, left/right differences 0, values -2047 to 2047, upward zero crossings 21, frequency 439.93 Hz
BCLK period 666.667 to 666.667 ns, high width 333.333 to 333.333 ns, LRCLK period 21.333 to 21.333 us
RGB LED color samples (off, green, yellowish, red): 96 3841 0 0, largest index into the color table 87, 1 bits sent to the WS2812 6120 times
```

- The values read back are the table values themselves (201 = 2047 × sin(2π × 1 ÷ 64), 399 the 2nd, 783 the 4th). The phase advances 1.365 words per sample, so now and then it skips a word
- The frequency was found by interpolating in a straight line the times where the value changes from negative to positive. The times wobble with the table steps, so the mean over 28 periods is 999.62 Hz (the calculated value is 1000.0002 Hz)
- The high width of BCLK is 333 ns, well above the datasheet minimum of 15 ns
- The RGB LED is off for the first 2 ms with the buttons released (96 samples) and green once a button is pressed (largest index into the color table 87 = amplitude 2047). It does not go out in the 2 ms between S2 and S1

## Synthesis and place-and-route

```bash
# bash on WSL2
yosys -p "read_verilog -sv top.v i2s_tx.v ws2812.v 29-level-meter.v; synth_gowin -family gw2a -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

Programming (the 4th step) has not been run.

| What to look at | Result (Yosys 0.72+34, nextpnr-himbaechel 0.11.1-218 of OSS CAD Suite 2026-12-20) |
| --- | --- |
| nextpnr LUT4, ALU, DFF, IOB | 565, 146, 153, 8 (before the level meter was added: 354, 44, 84, 7 with Yosys 0.70+16) |
| block RAM | 0 / 46 (the sine table went into LUTs; 8-24) |
| estimated maximum frequency | 119.85 MHz (PASS at 27 MHz; 188.86 MHz before it was added) |
| size of `top.fs` | 4,618,824 bytes |

## The waveform you should see

The transitions of one frame of the simulation (the frame that sends the value 1582 = 0x062E to left and right), copied. The falling edge of LRCLK is 0 s.
**This is not a measured screen.** Pins 54 to 56 also come out on the header (33, 30 and 34 in that order; Sipeed's pin diagram), but they have not been measured on hardware, so no figure connecting the AD3 is drawn.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/15-tang-nano/logic/10-i2s-audio.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 2 One I2S frame, MSB 1 BCLK after LRCLK
device: ad3
time: 2.5us/div
start: -1.5us
sample: 50MHz
signals:
  BCLK: dio0 edges -1.5us=1 -1333.3ns=0 -1000ns=1 -666.7ns=0 -333.3ns=1 0s=0 333.3ns=1 666.7ns=0 1000ns=1 1333.3ns=0 1666.7ns=1 2000ns=0 2333.3ns=1 2666.7ns=0 3000ns=1 3333.3ns=0 3666.7ns=1 4000ns=0 4333.3ns=1 4666.7ns=0 5000ns=1 5333.3ns=0 5666.7ns=1 6000ns=0 6333.3ns=1 6666.7ns=0 7000ns=1 7333.3ns=0 7666.7ns=1 8000ns=0 8333.3ns=1 8666.7ns=0 9000ns=1 9333.3ns=0 9666.7ns=1 10000ns=0 10333.3ns=1 10666.7ns=0 11000ns=1 11333.3ns=0 11666.7ns=1 12000ns=0 12333.3ns=1 12666.7ns=0 13000ns=1 13333.3ns=0 13666.7ns=1 14000ns=0 14333.3ns=1 14666.7ns=0 15000ns=1 15333.3ns=0 15666.7ns=1 16000ns=0 16333.3ns=1 16666.7ns=0 17000ns=1 17333.3ns=0 17666.7ns=1 18000ns=0 18333.3ns=1 18666.7ns=0 19000ns=1 19333.3ns=0 19666.7ns=1 20000ns=0 20333.3ns=1 20666.7ns=0 21000ns=1 21333.3ns=0 21666.7ns=1 22000ns=0 22333.3ns=1 22666.7ns=0 23000ns=1 23333.3ns=0
  LRCLK: dio1 edges -1.5us=1 0s=0 10666.7ns=1 21333.3ns=0
  DIN: dio2 edges -1.5us=1 666.7ns=0 4000ns=1 5333.3ns=0 7333.3ns=1 8000ns=0 8666.7ns=1 10666.7ns=0 14666.7ns=1 16000ns=0 18000ns=1 18666.7ns=0 19333.3ns=1 21333.3ns=0
cursors: [0us, 21333.3ns]
trigger: LRCLK falling at 0s
```

</details>

- 0x062E = 0000 0110 0010 1110. Its MSB starts 1 BCLK after LRCLK changes: the same 16 bits line up from 0.667 µs (microseconds) (slot 1) on the left and from 11.333 µs (slot 17) on the right
- The 1 from 0 to 0.667 µs (slot 0) is the right LSB of the previous frame (the final 1 of the previous value 1447 = 0x05A7). This is the "one bit late"
- X1 to X2 is one frame, 21.333 µs. 1/ΔX (Δ is delta) is the sample rate, 46 875 Hz

## Values to check

Calculated and simulated values, not checked on hardware.

| Item | Value to check | Hardware (listen, measure and fill in) |
| --- | --- | --- |
| while S1 is held | a 440 Hz tone (the "A" used to tune instruments) | |
| while S2 is held | a 1 kHz tone | |
| both released | the sound stops | |
| RGB LED | green while a button is held (−24 dBFS); after release it dims and goes out in about 3 s | |
| BCLK | 1.500 MHz (period 666.7 ns, 50 % duty) | — |
| LRCLK | 46 875 Hz (period 21.333 µs) | — |
| checking the pitch | a tuner app on a smartphone shows 440 Hz. The crystal error (tens of ppm) cannot be noticed by ear or by the tuner | |

If it does not play, 46 875 Hz may not be accepted by the IC. Try bringing BCLK closer to 1.536 MHz with a PLL (8-10).

## Verification by simulation

With Verilator 5.042 (lint), Icarus Verilog 12.0 (tests), Yosys 0.70+16, nextpnr-himbaechel 0.11.1-179 and gowin_pack (Apicula 0.37.dev29),
`sim/10-i2s-audio-top.v`, `sim/10-i2s-audio-i2s.v`, `sim/10-i2s-audio.cst` and `sim/10-i2s-audio-tb.v` were run.

| Item | Value in the text | Result of the run | Verdict |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`, `top`) | 0 warnings | 0 | Agrees |
| BCLK period, high width | 666.7 ns, 333.3 ns | 666.667 ns, 333.333 ns (no wobble) | Agrees |
| LRCLK period | 21.333 µs (46 875 Hz) | 21.333 µs | Agrees |
| receiver's reading (one bit late) | the table values come back | 201, 399, 783, 965, 1137, 1447, 1582, 1702 | Agrees |
| left and right values | the same | 0 differences | Agrees |
| range of values | −2047 to 2047 | the same | Agrees |
| S2 frequency | 1000.0002 Hz (calculated value) | 999.62 Hz (from zero-crossing times; mean of 28 periods) | close (time wobble from the table steps) |
| S1 frequency | 439.9996 Hz (calculated value) | 439.93 Hz (mean of 20 periods) | close (same reason) |
| while released | sends 0, PA_EN = 0 | 0 frames with a non-zero sample or PA_EN = 1 | Agrees |
| transitions of Fig. 2 | the 0x062E frame | the DIN transition times are the same | Agrees |
| place-and-route | LUT4 354, ALU 44, DFF 84, IOB 7, 188.86 MHz | the same (the frequency moves with each placement) | Agrees |
| RGB LED (added on 2026-12-22) | green while a button is held, largest index into the color table 87 | green 3841 samples, yellowish and red 0, largest 87. Place-and-route LUT4 565, ALU 146, DFF 153, IOB 8, 119.85 MHz | Agrees |
| bitstream | 4,618,824 bytes | the same | Agrees |

Not checked: programming, the sound, whether the MAX98357A accepts 46 875 Hz, the connection of PA_EN and SD_MODE, the board's gain setting.
The positions of the speaker holes and pins 54 to 56 were checked in Sipeed's pin diagram (the schematic PDF was not looked at).

## Sources

Original work. The DDS design is 10-8.

- I2S pins (PA_EN 51, DIN 54, WS 55, BCK 56) and the 1.5 MHz BCLK: [`audio/src/audio.cst`](https://github.com/sipeed/TangNano-20K-example/blob/main/audio/src/audio.cst), `audio/src/top.v` and `audio/src/audio_drive.v` of Sipeed's
  [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example)
- Board specifications (MAX98357A), the positions of the `SPEAKER_P` and `SPEAKER_N` holes, and the header positions of pins 54 to 56: the pin diagram and component layout of Sipeed's [Tang Nano 20K page](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- I2S frame, BCLK and LRCLK conditions, gain, SD_MODE and output (output into 4 Ω and 8 Ω, speaker inductance above 10 µH): Maxim's [MAX98357A / MAX98357B datasheet](https://cdn-shop.adafruit.com/product-files/3006/MAX98357A-MAX98357B.pdf) (Adafruit's copy)
- How to build for the 20K: `examples/Makefile` of [Apicula](https://github.com/YosysHQ/apicula)
