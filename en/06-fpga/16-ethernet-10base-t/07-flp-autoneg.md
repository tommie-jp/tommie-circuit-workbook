---
book: fpga
chapter: 16
id: 16-7
title: Announcing full duplex with FLP bursts — auto-negotiation up to the Ack
tier: 300
source: 自作。手順は UNH-IOL の Clause 28 の解説から
board: PF
device: FPGA
ja: 58c987bfe43782f755897eee9c0d4e08d4fe7649
---

# 16-7 Announcing full duplex with FLP bursts — auto-negotiation up to the Ack

> [!WARNING]
> **This exercise has not been built on hardware. It has more unchecked points than any other in this chapter.**
>
> - The circuit was checked in Verilator with two copies of it facing each other. **This only shows that two circuits I wrote can talk to each other**; whether it works with a real router or PC is unknown
> - The procedure and timings are taken from the UNH-IOL explanation and test suite. The text of IEEE 802.3 (Clause 28) has not been read. The circuit has only some of the timers the standard defines
> - Whether the receive circuit (74HC14) passes each 100 ns pulse when they come every 62.5 µs instead of every 16 ms cannot be known without building it

The board of [16-3](03-rx-manchester.md) is used as it is. The schematic and wiring diagram are Fig. 1 and Fig. 2 of 16-3 and are not repeated here (only Verilog is added).
There are no oscilloscope or Logic figures either. The shape of a burst is in Fig. 3 of 05-etc 5-1; what this exercise looks at is the LEDs and the output of `ethtool` on the PC.
To build with the Tang Nano 9K, open "Building it with the Tang Nano 9K" at the end of the synthesis and place-and-route section (8-2).

## Aim

Since 16-1, only link pulses (NLP) have been sent. Seeing them, the router decides "a 10BASE-T **half-duplex** partner" (parallel detection).
Toward a half-duplex partner, the router follows the rule "do not send while the partner is sending; an overlap is a collision".
But the circuits of this chapter send regardless, even while the partner is sending. Overlapping frames are lost (16-5, 16-6).

Transmit and receive are separate pairs, so in fact both sides can send at the same time. **By announcing "I can do full duplex"**, the router stops treating overlaps as collisions.
The procedure for announcing it is auto-negotiation, and it uses the **FLP bursts** the router was sending in 5-1.

## An FLP burst is a bundle of link pulses

Each pulse has the same shape as a link pulse of 16-1 (100 ns wide). They are placed at 33 positions, 62.5 µs apart, to send a 16-bit word.

| Item | Value | This circuit (60 MHz) |
| --- | --- | --- |
| interval between positions | 62.5 µs (± 7 µs) | 1,250 symbols = 3,750 clocks |
| clock pulses | the 17 even positions (0, 2, … 32). Always sent. 125 µs apart | — |
| data pulses | the 16 odd positions. Sent only when the bit of the word is 1. D0 first | — |
| burst length | 32 positions = 2 ms | — |
| burst interval | 16 ms (± 8 ms) | 320,000 symbols |

The 16 bits of the word (base page):

| Bit | Meaning | This circuit |
| --- | --- | --- |
| D0–D4 | kind of standard. For IEEE 802.3 only D0 is 1 | `1 0 0 0 0` |
| D5 | can do 10BASE-T (half duplex) | 1 |
| D6 | can do 10BASE-T full duplex | **1** |
| D7–D9 | 100BASE-TX, its full duplex, 100BASE-T4 | 0 (cannot) |
| D13 | reports a fault (Remote Fault) | 0 |
| D14 | **Ack**. The partner's word has been received | 0 at first, 1 later |
| D15 | more words follow (Next Page) | 0 |

D0, D5 and D6 are 1, so the word is `0x0061`. With Ack set it is `0x4061`.

## Procedure

| State | What is sent | Condition to move on |
| --- | --- | --- |
| stay silent (`S_BREAK`) | nothing | 200 ms have passed |
| announce (`S_ABILITY`) | `0x0061` (no Ack) | **the same word received 3 times in a row** (the Ack bit is ignored) |
| say it was received (`S_ACK`) | `0x4061` (with Ack) | **a word with Ack set received 3 times in a row** |
| confirm (`S_COMPLETE`) | `0x4061` 7 more times (the rule is 6–8) | finished sending |
| done (`S_DONE`) | ordinary link pulses and frames (the circuit of 16-6) | — |

- Waiting for the same word 3 times in a row is so that one missed pulse does not make us believe a wrong word
- When it finishes, the link is full duplex if D6 of the partner's word is 1. The rule picks the highest mode both can do; we announce only 10BASE-T, so even if the partner can do 100BASE-TX, it settles on 10BASE-T
- **If the partner sends only link pulses** (an old device that does not know FLP), after seeing 3 single pulses in a row that do not form a burst, we treat it as a half-duplex partner and finish. What the router did to us in 16-1, we now do ourselves
- The first 200 ms of silence makes the partner notice "the link is down" and start over. A partner considers there is no link if no link pulse comes for 50–150 ms (the test suite in the sources).
  The standard also has a timer for this wait, but its value has not been checked

## The receiving side only measures the intervals between pulses

The partner's pulses are counted on the rising edges of `RXD`. The number of clocks since the previous pulse, `dt`, decides what kind of pulse it is.

| `dt` | Meaning |
| --- | --- |
| 5 ms or more | start of a burst (the first clock pulse) |
| around 62.5 µs (31–94 µs) | if the previous one was a clock, a **data pulse** (this bit is 1). If the previous one was data, the next clock |
| around 125 µs (94–156 µs) | only after a clock. There was no data in between (this bit is 0). This is the next clock |
| none of these | not a burst (a transition of a frame, for example). Stop reading |

When 17 clock pulses have been counted, the 16 bits are complete.

## Verilog

```verilog
// Auto-negotiation. Announce "can do 10BASE-T half and full duplex" with FLP bursts, read the partner's FLP, and proceed up to the Ack.
//   FLP burst: 33 positions, 62.5 us apart. The 17 even positions (0, 2, ... 32) are clock pulses, always sent;
//   the 16 odd positions are data pulses, sent only when the bit of the word is 1 (D0 first). A burst every 16 ms.
//   Procedure: after receiving the same word 3 times in a row, send it with Ack set -> after receiving a word with Ack 3 times in a row, send 7 more and finish.
//   If the partner sends only link pulses (NLP), treat it as a 10BASE-T half-duplex partner (parallel detection).
module flp_an #(
    parameter [15:0] MY_WORD   = 16'h0061,     // D0 = 1 (802.3), D5 = 10BASE-T, D6 = 10BASE-T full duplex
    parameter [21:0] BREAK_SYM = 22'd4_000_000, // length of the initial silence. 4,000,000 symbols = 200 ms
    parameter [18:0] BURST_SYM = 19'd320_000,  // burst interval. 16 ms
    parameter [10:0] SLOT_SYM  = 11'd1250      // length of one position. 62.5 us
) (
    input             clk,          // 60 MHz from the PLL
    input             rst,
    input             rxd,          // output of the receive circuit. The partner's pulses are counted on rising edges
    output reg        tx_p,         // TX+ during negotiation (TX- is always L)
    output reg        done,         // finished. From now on, switch to ordinary link pulses and frames (eth_tx)
    output reg        full_duplex,  // the partner can also do 10BASE-T full duplex
    output reg [15:0] partner       // the partner's word (0 for parallel detection)
);
    localparam S_BREAK = 3'd0, S_ABILITY = 3'd1, S_ACK = 3'd2, S_COMPLETE = 3'd3, S_DONE = 3'd4;
    localparam [15:0] ACK = 16'h4000;                 // D14
    // time yardsticks of the receiving side (clocks at 60 MHz). 62.5 us = 3,750, 125 us = 7,500
    localparam [19:0] T_MIN = 20'd1875, T_MID = 20'd5625, T_MAX = 20'd9375, T_BURST = 20'd300_000;

    // ---- sending side: make the bursts ----
    reg [1:0]  phase;
    reg [21:0] quiet;        // how long we have been silent in S_BREAK
    reg [18:0] sym;          // which symbol within the burst
    reg [10:0] off;          // which symbol within one position
    reg [5:0]  slot;         // which position (0-32 is the burst; beyond that, silence)
    reg [15:0] word;         // word being sent in the current burst
    reg [2:0]  state;
    reg [2:0]  left;         // bursts remaining in S_COMPLETE

    wire sym_en    = (phase == 2'd2);
    wire burst_end = (sym == BURST_SYM - 19'd1);
    wire in_burst  = (slot <= 6'd32);
    wire is_clock  = !slot[0];
    wire pulse     = in_burst && (off < 11'd2) && (is_clock || word[slot[4:1]]);

    // ---- receiving side: assemble the word from the intervals between the partner's pulses ----
    reg [2:0]  sync;
    reg [19:0] dt;           // clocks since the previous pulse (stops at the top)
    reg        was_clock;    // the previous pulse was a clock pulse
    reg [4:0]  nbit;         // number of bits received
    reg [15:0] shift;
    reg        word_valid;   // one word fully received (one clock)
    reg [15:0] rx_word;
    reg        lone;         // saw a single pulse that did not form a burst (a link pulse) (one clock)
    reg        open;         // in the middle of a burst

    reg [15:0] last_word;    // the word received just before (without Ack)
    reg [1:0]  same;         // times the same word came in a row
    reg [1:0]  acks;         // times a word with Ack came in a row
    reg [1:0]  lones;        // times a link pulse came in a row

    wire rise    = sync[1] && !sync[2];
    wire [15:0] rx_ability = rx_word & ~ACK;

    always @(posedge clk)
        if (rst) begin
            phase <= 2'd0; quiet <= 22'd0; sym <= 19'd0; off <= 11'd0; slot <= 6'd0;
            word <= MY_WORD; state <= S_BREAK; left <= 3'd0; tx_p <= 1'b0;
            done <= 1'b0; full_duplex <= 1'b0; partner <= 16'd0;
            sync <= 3'd0; dt <= T_BURST; was_clock <= 1'b0; nbit <= 5'd0; shift <= 16'd0;
            word_valid <= 1'b0; rx_word <= 16'd0; lone <= 1'b0; open <= 1'b0;
            last_word <= 16'd0; same <= 2'd0; acks <= 2'd0; lones <= 2'd0;
        end else begin
            // -------- receiving side --------
            sync       <= {sync[1:0], rxd};
            word_valid <= 1'b0;
            lone       <= 1'b0;
            if (rise) begin
                dt <= 20'd0;
                if (dt >= T_BURST) begin                       // the first pulse after a long silence = the clock pulse at the start of a burst
                    open <= 1'b1; was_clock <= 1'b1; nbit <= 5'd0; shift <= 16'd0;
                end else if (open && dt >= T_MIN && dt < T_MID) begin      // 62.5 us later
                    if (was_clock) begin                       // data pulse: this bit is 1
                        shift[nbit[3:0]] <= 1'b1;
                        was_clock <= 1'b0;
                    end else begin                             // clock pulse after data
                        was_clock <= 1'b1;
                        nbit <= nbit + 5'd1;
                    end
                end else if (open && was_clock && dt >= T_MID && dt < T_MAX) begin   // 125 us later: the bit in between is 0
                    nbit <= nbit + 5'd1;
                end else begin
                    open <= 1'b0;                              // the interval does not fit (a frame, for example)
                end
            end else begin
                if (dt != T_BURST) dt <= dt + 20'd1;
                if (open && nbit == 5'd16) begin               // reached the 17th clock pulse
                    open <= 1'b0; word_valid <= 1'b1; rx_word <= shift;
                end else if (open && dt == T_MAX) begin        // nothing followed
                    open <= 1'b0;
                    if (nbit == 5'd0 && was_clock) lone <= 1'b1;
                end
            end

            // count the words received
            if (word_valid) begin
                lones     <= 2'd0;
                last_word <= rx_ability;
                same      <= (rx_ability == last_word) ? ((same == 2'd3) ? 2'd3 : same + 2'd1) : 2'd1;
                acks      <= (rx_ability == last_word && (rx_word & ACK) != 16'd0) ? ((acks == 2'd3) ? 2'd3 : acks + 2'd1) : 2'd0;
            end
            if (lone) lones <= (lones == 2'd3) ? 2'd3 : lones + 2'd1;

            // -------- sending side and procedure --------
            phase <= sym_en ? 2'd0 : phase + 2'd1;
            if (sym_en) begin
                tx_p <= (state != S_BREAK) && (state != S_DONE) && pulse;
                if (state == S_BREAK) begin
                    quiet <= quiet + 22'd1;
                    if (quiet == BREAK_SYM) begin
                        state <= S_ABILITY; sym <= 19'd0; off <= 11'd0; slot <= 6'd0; word <= MY_WORD;
                        same <= 2'd0; acks <= 2'd0; lones <= 2'd0;
                    end
                end else begin
                    sym <= burst_end ? 19'd0 : sym + 19'd1;
                    if (burst_end) begin
                        off <= 11'd0; slot <= 6'd0;
                    end else if (off == SLOT_SYM - 11'd1) begin
                        off <= 11'd0;
                        if (slot != 6'd63) slot <= slot + 6'd1;
                    end else begin
                        off <= off + 11'd1;
                    end
                    // change the word and the state only at the gap between bursts
                    if (burst_end)
                        case (state)
                            S_ABILITY:
                                if (same == 2'd3) begin
                                    state <= S_ACK; word <= MY_WORD | ACK; partner <= last_word;
                                end else if (lones == 2'd3) begin           // parallel detection
                                    state <= S_DONE; done <= 1'b1; full_duplex <= 1'b0; partner <= 16'd0;
                                end
                            S_ACK:
                                if (acks == 2'd3) begin
                                    state <= S_COMPLETE; left <= 3'd7;
                                end
                            S_COMPLETE: begin
                                left <= left - 3'd1;
                                if (left == 3'd1) begin
                                    state <= S_DONE; done <= 1'b1;
                                    full_duplex <= partner[6] && MY_WORD[6];
                                end
                            end
                            default: ;
                        endcase
                end
            end
        end
endmodule
```

- The sending side is the link-pulse counter of 16-1 made two-level. `off` counts within a position and `slot` counts positions;
  only the first 2 symbols of "a clock position, or a data position whose word bit is 1" are H
- The word sent and the state change **only at the gap between bursts**. If Ack were set in the middle of a burst, the partner would receive a broken word
- The receiving side, as in 16-3, looks at the transitions of `rxd` after the flip-flops. The difference is that the unit is 62.5 µs rather than 100 ns
- `same`, `acks` and `lones` are 2-bit counters that count "3 times in a row". A different word starts the count again

The top module `top_an_20k` puts `flp_an` in front of the circuit of 16-6. Until negotiation finishes, the frame circuits are held in reset and the transmit pins are switched.
The full text is sim/07-flp-autoneg-20k.v and the constraints are sim/07-flp-autoneg-20k.cst.

```verilog
    wire rst_eth = rst | ~an_done;      // keep the frame circuits stopped until negotiation finishes

    // FLP until finished, then link pulses and frames
    assign tx_p = an_done ? eth_p : an_p;
    assign tx_m = an_done ? eth_m : 1'b0;
```

Two board LEDs are added. Pin 17 is "finished", pin 18 "agreed on full duplex".

## Simulation

The testbench (sim/07-flp-autoneg-tb.v) changes the partner two ways. It writes out the times of the rising edges of A's TX+,
and sim/07-flp-autoneg-check.py decodes the burst shape and the words (checked with a tool separate from the circuit).

| Partner | What is looked at |
| --- | --- |
| the same `flp_an` (starts 5 ms later) | both finish, with full duplex |
| `eth_tx` of 16-2 (link pulses only) | finishes by parallel detection, with half duplex |

```bash
# bash on WSL2
verilator --lint-only -Wall flp_an.v
verilator --binary --timing --top-module tb_an -GMODE=0 tb.v flp_an.v eth_tx.v
./obj_dir/Vtb_an
python3 -I 07-flp-autoneg-check.py pulses.txt
```

When the partner is also `flp_an` (`MODE` = 0):

```text
B finished: clock 11880021 (198 ms), partner word 0061, full duplex 1
A finished: clock 12540009 (209 ms), partner word 0061, full duplex 1
bursts (and link pulses): 13
burst interval: 16.000 to 16.000 ms
deviation of position interval from 62.5 us: max 0.000 us
  word 0x0061 x 3  (802.3, 10BASE-T, 10BASE-T full duplex)
  word 0x4061 x 10  (802.3, 10BASE-T, 10BASE-T full duplex, Ack)
```

When the partner sends only link pulses (`MODE` = 1):

```text
A finished: clock 2940009 (49 ms), partner word 0000, full duplex 0
bursts (and link pulses): 3
burst interval: 16.000 to 16.000 ms
deviation of position interval from 62.5 us: max 0.000 us
  word 0x0061 x 3  (802.3, 10BASE-T, 10BASE-T full duplex)
```

- A sent 3 words without Ack and 10 with Ack (3 + the 7 confirmations) and finished
- In the test, the initial silence is shortened to 1 ms (`BREAK_SYM`). With the real 200 ms, finishing takes about 0.4 seconds
- **All this test can say is "the sending and receiving sides I wrote follow the same rules".** If a rule was misread, both copies get it wrong the same way and still talk.
  Only the burst shape (intervals and words) was decoded with a separate tool and matched against the values in the table

## Synthesis and place-and-route

The steps are the same as in 16-4 (the top module is `top_an_20k`, and `eth_reply.v` of 16-6 and `flp_an.v` are added to the files). Programming the board was not done.
The files were given to yosys in the order `top_an_20k.v pll60.v nlp_tx.v eth_tx.v eth_rx.v eth_hdr.v eth_reply.v flp_an.v uart_tx.v`. Changing the order changes the LUT4 count slightly.

| What to look at | Result |
| --- | --- |
| resources used (nextpnr) | IOB 10 / 66, LUT4 1,744 / 20,736, ALU 562 / 15,552, DFF 730 / 15,552, BSRAM 1 / 46, rPLL 1 / 2 |
| maximum frequency estimate for 60 MHz | 119.56 MHz (PASS at 60.00 MHz) |
| size of `top.fs` | 7,261,512 bytes |

The auto-negotiation part is 393 LUT4 and 156 DFF. With the whole chapter (16-1 to 16-7) included, it is 8 % of the LUTs of the 20K.

### Building it with the Tang Nano 9K

<details><summary>Pin table, top level, constraints and synthesis results for the 9K</summary>

On the 9K (8-2) the 9K board of 16-3 (Fig. 4 and Fig. 5 of 16-3) is used as it is, and `flp_an.v` does not change by a single line. Only the pin numbers differ.

| Signal | 20K pin (header number) | 9K pin (header number) |
| --- | --- | --- |
| `rxd`, `tx_busy` | IO41, IO42 (35, 36) | IO49, IO48 (29, 30) |
| `tx_p`, `tx_m` | IO71, IO72 (23, 24) | IO32, IO31 (27, 28) |
| `uart_txd` (board USB serial) | 69 | 17 |
| `clk` (27 MHz on the board) | 4 | 52 |
| `led_lock_n`, `led_reply_n` (board LEDs) | 15, 16 | 10, 11 |
| `led_done_n`, `led_fd_n` (board LEDs) | 17, 18 | 13, 14 |

The 9K top module is `top_an` (in sim/07-flp-autoneg.v), with the constraints in sim/07-flp-autoneg.cst. Run synthesis and place-and-route with the device names changed (as in the 9K subsection of 16-3).

| What to look at | Result |
| --- | --- |
| resources used (nextpnr) | IOB 10 / 71, LUT4 1,744 / 8,640, ALU 562 / 6,480, DFF 730 / 6,480, BSRAM 1 / 26, rPLL 1 / 2 |
| maximum frequency estimate for 60 MHz | 67.52 MHz (PASS at 60.00 MHz) |

With the whole chapter included, it is 20 % of the LUTs of the 9K. The margin over 60 MHz is small: with `--seed` 1 to 24 it was 55.40 to 68.27 MHz, 21 PASS and 3 FAIL (the value above is with no `--seed`). For the expected values and the steps when it does not finish, read the LED numbers from the table above.

</details>

## Run it

Program the board and watch the LEDs on pins 17 and 18. When a PC is **connected directly**, the result can also be read on the PC side (many recent LAN ports swap the transmit and receive pairs automatically).

```bash
# bash on a Linux PC (WSL2 does not reach the LAN directly with its default NAT)
ethtool <name of the LAN port>
```

## Values to check

Calculated values and values from the tools. Not measured on hardware.

| What | Value | Basis |
| --- | --- | --- |
| board LED (pin 17) | lights about 0.4 seconds after power-on | 200 ms of silence + 13 bursts (208 ms) |
| board LED (pin 18) | lights if the partner can do full duplex | D6 of the partner's word |
| `ethtool` output | `Speed: 10Mb/s`, `Duplex: Full`. The line of the partner's advertised modes shows 10baseT Half and Full | word `0x0061` |
| interval between positions | 62.5 µs (3,750 clocks) | "deviation 0.000 µs" from the decoder |
| burst interval | 16.000 ms | the decoder |
| words sent | `0x0061` 3 or more times, `0x4061` 10 or more times | the decoder (more if the partner is slow) |
| `ping` and UDP echo | work as in 16-5 and 16-6 | after finishing, it is the circuit of 16-6 |
| resources used (nextpnr) | 1,744 LUT4 (8 % of the 20K) | place-and-route output |

## When it does not finish

1. **Pin 17 does not light** — the partner's pulses are not being counted. Look at `RXD` (the purple dot in Fig. 2 of 16-3) with Logic on the AD3 and see whether rising edges come every 62.5 µs or 125 µs.
   If not, it is the receive circuit (whether the 74HC14 keeps up with 100 ns pulses). Changing to a faster family (74AHC14, 74LVC14) is an option (5-3)
2. **Pin 17 lights but pin 18 does not** — the partner did not announce full duplex, or it finished by parallel detection. Printing `partner` in the same form as the terminal of 16-4 to see the partner's word helps
3. **They light, but the router's LED does not, or `ping` fails** — the partner has not received our word (only our side finished first). Compare the shape on the sending side with Fig. 3 of 5-1 using Scope on the AD3
4. **It just will not work** — remove `flp_an` and go back to 16-6. It is treated as half duplex, but communication works

## What this exercise does not do

- **Starting over when the link drops** — once finished, it stays finished even if the cable is unplugged. To start over, program the board again or add a reset
- **Further words (Next Page) and fault reporting (Remote Fault)** — there is only one word
- **All the timers of the standard** — it has only the initial 200 ms and "3 times in a row". After agreement, it does not check whether the partner's link really came up
- **100BASE-TX** — not announced. A 125 MHz signal cannot be made with this board and a 60 MHz circuit

## Chapter summary

In 16-1 to 16-7, link pulses, frame transmission, reception, destination and CRC, ARP and ping, UDP echo and auto-negotiation were built
with 6 resistors, a 74HC14 and 8 % of the LUTs of a Tang Nano 20K. **None of the exercises has yet been run on hardware.** When building, go in order from 16-1, checking each exercise with the LEDs and the terminal.
Communication with retransmission (TCP) has many states and becomes large in logic alone. Putting a CPU on the FPGA (Chapter 11, 15-11) and writing it as a program is the next step.

## Verification by simulation (including items out of scope)

The files of the main text and of the 9K subsection were run with Verilator 5.053, Python 3, Yosys 0.70+16, nextpnr-himbaechel 0.11.1-179 and gowin_pack (Apicula 0.37.dev29).
The files are sim/07-flp-autoneg-flp-an.v, sim/07-flp-autoneg-tb.v and sim/07-flp-autoneg-check.py,
for the 20K sim/07-flp-autoneg-20k.v and sim/07-flp-autoneg-20k.cst (the PLL is sim/01-link-pulse-pll60-20k.v), and for the 9K sim/07-flp-autoneg.v and sim/07-flp-autoneg.cst.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`flp_an.v`, `-Wall`) | 0 warnings | 0 (`-Wno-DECLFILENAME`) | Agrees |
| partner is also `flp_an` | both finish, full duplex | A finished at 209 ms, B at 198 ms, both full duplex, partner word `0061` | Agrees |
| partner sends only link pulses | finishes by parallel detection, half duplex | finished at 49 ms, full duplex 0, partner word `0000` | Agrees |
| interval between positions | 62.5 µs | deviation at most 0.000 µs | Agrees |
| burst interval | 16 ms | 16.000 to 16.000 ms | Agrees |
| clock pulses | 17 per burst | 17 in every burst (checked by the decoder) | Agrees |
| words sent | `0x0061`, then `0x4061` with Ack set | `0x0061` × 3, `0x4061` × 10 | Agrees |
| 20K resources used (nextpnr, `GW2AR-LV18QN88C8/I7`) | IOB 10, LUT4 1,744, ALU 562, DFF 730, BSRAM 1, rPLL 1 / 2 | same | Agrees |
| 20K maximum frequency for 60 MHz | 119.56 MHz | 119.56 MHz (PASS at 60.00 MHz; same on 2 runs) | Agrees |
| 20K `top.fs` | 7,261,512 bytes | same | Agrees |
| 9K resources used (nextpnr) | IOB 10, LUT4 1,744, ALU 562, DFF 730, BSRAM 1 | same | Agrees |
| 9K maximum frequency for 60 MHz | 67.52 MHz | 67.52 MHz (PASS at 60.00 MHz; same on 2 runs) | Agrees |

Numbers not checked: negotiation finishing with a real router or PC, the `ethtool` output, the shape of FLP pulses after the 74HC14, and the time to finish (hardware is needed).
No comparison with the text of the standard was made either.

## Sources

Original work. The procedure (3 times in a row, Ack, 6–8 more, parallel detection), the burst shape and the bit order of the word are from the following.

- [UNH-IOL Clause 28 Auto-Negotiation explanation](https://www.iol.unh.edu/services/testing/ethernet/knowledgebase/Clause_28_Auto-Negotiation.pdf) — the 33 positions of an FLP burst, 62.5 µs and 125 µs, 16 ms, the base page bits, the procedure
- [UNH-IOL 10BASE-T MAU test suite (v5.1)](https://www.iol.unh.edu/sites/default/files/testsuites/ethernet/CL14_MAU/MAU_Test_Suite_v5.1.pdf) — no link is assumed if no link pulse comes for 50–150 ms
- [DP83848C datasheet (Texas Instruments)](https://www.ti.com/lit/ds/symlink/dp83848c.pdf) — the FLP pulse width (100 ns), and half duplex with a partner that does not announce
- [Autonegotiation (Wikipedia)](https://en.wikipedia.org/wiki/Autonegotiation) — overall explanation
- 05-etc [5-1](../../05-etc/05-ethernet-10base-t/01-link-pulse.md) — viewing the router's FLP bursts on the oscilloscope
