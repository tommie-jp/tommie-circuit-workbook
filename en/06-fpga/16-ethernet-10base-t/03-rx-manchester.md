---
book: fpga
chapter: 16
id: 16-3
title: Receiving — decoding Manchester by sampling 6 times at 60 MHz, checked by looping back the transmitter
tier: 300
source: 受信回路は番外 5-3 (終端・中点のバイアス・74HC14)。Verilog は自作
board: PF
device: FPGA
ja: 0411f73907f9e6b4151b02649830517931e86658
---

# 16-3 Receiving — decoding Manchester by sampling 6 times at 60 MHz, checked by looping back the transmitter

> [!WARNING]
> **This exercise has not been built on hardware.** The receive circuit was checked in Verilator by looping back the output of the 16-2 transmitter (every byte agreed even with the clock off by ±1 % and ±10 %).
> Synthesis, place-and-route and bitstream generation were run on a local PC. Whether the 74HC14 can turn the router's signal back into 0/3.3 V without missing anything
> is, as in 05-etc 5-3, only calculated, not built and checked.

The receive circuit of 05-etc [5-3](../../05-etc/05-ethernet-10base-t/03-rx-front-end.md) is added to the board of [16-1](01-link-pulse.md) (Tang Nano 20K).
The reason for building on a perfboard (the signal on the wire is 10 MHz) and the power supply (5 V from USB-C, 3.3 V for the circuit) are the same as in 16-1.
To build with the Tang Nano 9K, open "Building it with the Tang Nano 9K" at the end of the synthesis and place-and-route section (8-2).

## Aim

The signal coming from the router is turned back into **a sequence of bytes**. The job splits in two.

1. **Recovering the voltage (on the board)** — the floating differential signal (±2.5 V) becomes a single 0/3.3 V line `RXD` that the FPGA can read. The circuit of 5-3 is used as it is
2. **Recovering the timing (inside the FPGA)** — `RXD` changes on the other side's clock. Look at it with our own 60 MHz, find where the middle of each bit is, take out the bits and gather them into bytes

In 5-4 the PIO of the Pico 2 did job 2. Here it is about 70 lines of Verilog. **The sending and receiving clocks come from different crystals**, so
even though both are "10 Mb/s" they differ slightly. A mechanism that reads correctly despite the difference is what is new in this exercise.

## Look 6 times, pick up only the transitions in the middle

Manchester coding always changes direction in the middle of each bit (100 ns) (16-2). Seen at 60 MHz, one bit is 6 clocks.

| Kind of transition | Time since the previous mid-bit transition | Clocks at 60 MHz |
| --- | --- | --- |
| middle of a bit (always present) | 100 ns | 6 |
| boundary between bits (only when the same value repeats) | 50 ns | 3 |

- **Pick up only transitions that come 5 or more clocks after the last one picked up.** A transition at the 3rd clock (a boundary) is discarded
- The **direction** of the transition picked up is the bit value. Rising is 1 (LOW → HIGH), falling is 0
- The clock count starts again at every pick-up. So the difference from the other side's clock **matters only within one bit**.
  With a difference of 100 ppm, that is 0.01 ns per bit. Without restarting the count, the longest frame (about 12,000 bits) would drift by 120 ns = more than one bit and become unreadable
- The threshold (5) sits between 3 and 6, so a transition moving one clock (17 ns) earlier or later is not misread

The preamble (1, 0, 1, 0, …) has no boundary transitions; only mid-bit transitions come, every 100 ns. The receiver naturally locks to the middle here.
After that, the point where **the 8-bit pattern of the SFD (`0xD5`)** is found becomes the byte boundary.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/16-ethernet-10base-t/circuit/03-rx-manchester-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Receive termination, bias, 74HC14 (R1, R2 as in 16-1)
parts:
  J1:
    type: device
    at: 2,5.5
    label: RJ45 (105404)
    pins: [P3, P6, P2, P1]
    turn: mirror
  R3a: resistor 5,3 5,4.25 51
  R3b: resistor 5,4.25 5,5.5 51
  R4: resistor 6.5,2.25 6.5,4.25 1k
  R5: resistor 7,4.25 9,4.25 1k
  V1: vcc 6.5,2.25 3.3V
  G1: ground 9,4.25
  U2A: not 10.5,5.5 74HC14
  R1: resistor 8,7.75 10,7.75 47
  R2: resistor 7.5,8.5 9.5,8.5 47
  U1: tang-nano-20k 14,6 mirror
  G2: ground 12.25,7.25
  LA:
    type: device
    at: 14.5,1.25
    label: AD3 Logic
    pins: [DIO0, DIO1, GND]
  G4: ground 13.25,2.25
wires:
  - J1.P3 -| 3.5,3
  - 3.5,3 -- 5,3
  - J1.P6 -- 5,5.5
  - 5,5.5 -- U2A.in
  - 5,4.25 -- 6.5,4.25
  - 6.5,4.25 -- 7,4.25
  - U2A.out -- 12,5.5
  - U1.IO41 -| 12,5.5
  - U1.IO42 -| 12.5,4.75
  - LA.DIO0 -| 12,5.5
  - LA.DIO1 -| 12.5,4.75
  - LA.GND -| 13.25,2.25
  - U1.IO72 -- 10,7.75
  - U1.IO71 -| 11,8.5
  - 11,8.5 -- 9.5,8.5
  - J1.P2 -| 3.75,7.75
  - 3.75,7.75 -- 8,7.75
  - J1.P1 -| 3.25,8.5
  - 3.25,8.5 -- 7.5,8.5
  - U1.GND26 -- 12.25,7.25
notes:
  - text 4,2.6 small: RX+ (pin 3)
  - text 4,5.9 small: RX- (pin 6)
  - text 8.25,3.4 small: Midpoint 1.65 V
  - text 6,9.25 small: Transmit runs right to left (U1 via R1, R2 to J1)
  - text 3,10 small left: +3.3V from U1 3V3 (PIN 25). C1 100 nF by U2 (Fig. 2)
  - text 3,10.5 small left: U2 PIN 14 (VCC) to 3.3 V, PIN 7 (GND) to GND
  - text 3,11 small left: Unused inputs 2A, 3A to GND, 4A, 5A, 6A to 3.3 V
  - text 3,11.5 small left: AD3 Scope 1+ on RX+, 1- on RX- (GND not connected)
```

</details>

| Part | Value | Notes |
| --- | --- | --- |
| R3a, R3b | 51 Ω × 2 | termination (102 Ω in series). Their junction is used as the midpoint for the bias |
| R4, R5 | 1 kΩ | divide 3.3 V in two to set the midpoint at 1.65 V |
| U2 | 74HC14 (3.3 V) | Schmitt-trigger inverter. Only the 1st of its 6 gates (PIN 1 → 2) is used |
| C1 | 100 nF (ceramic) | bypass capacitor for U2's supply. Not drawn in Fig. 1; placed in Fig. 2 |
| U1 | Tang Nano 20K | IO41 = `rxd`, IO42 = `rx_active` (line to measure). Transmit on IO71 and IO72 stays as in 16-1 |
| J1, R1, R2 | same as 16-1 | pins 3 (RX+) and 6 (RX−) of the RJ45 are added for receiving |
| BAT, D1 | same as 16-1 (three AA batteries and a 1N5819) | power supply when running away from the PC ("Running on batteries" in 8-3) |

- The termination, bias and threshold margins are as calculated in 5-3 (RX+ and RX− are ±1.25 V around 1.65 V; the 74HC14 thresholds are about 1.9 V and 1.2 V)
- **There is one difference from 5-3.** 5-3 passed RX+ through two inverters. Here **RX− goes through one inverter**. RX− is the inverse of RX+, so inverting it once
  gives the same polarity as RX+. The delay is halved (about 20 ns), and on the board one wire crossing fewer is needed
- Do not leave unused inputs floating. 2A and 3A connect to GND, and 4A–6A to 3.3 V (the shortest connections on the board: the GND wire runs along row 12 and the 3.3 V wire along row 17)
- On the board, IO41 (`rxd`) and IO42 (`rx_active`) go only to the LCD FPC connector (LCD_R4, LCD_R3). With no LCD plugged in they are free (read from Sipeed's schematic, as in 16-1)
- While the line is silent, `RXD` keeps its last level (the hysteresis of the 74HC14). A link pulse makes it H for about 100 ns (Fig. 3 of 5-3)

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/16-ethernet-10base-t/perfboard/03-rx-manchester-1.svg)

<details><summary>Figure source (perf fence)</summary>

```perf
# Perfboard wiring diagram (tommie-fence perf fence)
title: Fig. 2 Receiver added to the 16-1 board (9x7 cm, part side)
board:
  size: 9x7cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
style:
  check: off
parts:
  U1: tang-nano-20k e11
  J1: sip8 h24 r90 105404 blue
  R2: resistor q24 t24 47
  R1: resistor q23 t23 47
  BAT:
    type: device
    at: b-3
    label: Bat 4.5V
    pins: ["-", "+"]
  D1: schottky c2 c6 1N5819
  R3a: resistor k22 n22 51
  R3b: resistor k19 n19 51
  R4: resistor p17 p20 1k
  R5: resistor s18 s14 1k
  U2: dip14 j16 74HC14
  C1: capacitor/ceramic r16 r14 100n
wires:
  # Transmit (same as 16-1)
  - h24 -- q24 white
  - t24 -- v24 white
  - v24 -- v11 white
  - h23 -- q23 green
  - t23 -- u23 green
  - u23 -- u11 green
  # RX+ (pin 3) -> R3a
  - h22 -- k22 yellow
  # RX- (pin 6) -> R3b, and down column I to 1A of U2
  - h19 -- i19 blue
  - i19 -- k19 blue
  - i19 -- i13 blue
  - i13 -- j13 blue
  # Midpoint: join R3a and R3b, to R4 (from 3.3 V) and R5 (to GND)
  - n22 -- n20 orange
  - n20 -- n19 orange
  - n20 -- p20 orange
  - p20 -- s20 orange
  - s20 -- s18 orange
  # 3.3 V: from position 25 (t11) up column T, then on row 17 to C1, R4 and U2 VCC, 4A, 5A, 6A
  - t11 -- t17 red
  - t17 -- r17 red
  - r17 -- r16 red
  - r17 -- p17 red
  - p17 -- o17 red
  - o17 -- o16 red
  - o17 -- m17 red
  - m17 -- m16 red
  - m17 -- k17 red
  - k17 -- k16 red
  - k17 -- j17 red
  - j17 -- j16 red
  # GND: from position 26 (s11) left along row 12, to pin 7 of U2, unused 2A and 3A, C1 and R5
  - s11 -- s12 black
  - s12 -- s13 black
  - s13 -- s14 black
  - s12 -- r12 black
  - r12 -- r13 black
  - r13 -- r14 black
  - r12 -- p12 black
  - p12 -- p13 black
  - p12 -- n12 black
  - n12 -- n13 black
  - n12 -- l12 black
  - l12 -- l13 black
  # 1Y (RXD) -> IO41
  - k13 -- k12 purple
  - k12 -- j12 purple
  - j12 -- j11 purple
  # Battery (same as 16-1)
  - BAT.+ -- c2 red
  - c6 -- c12 red
  - c12 -- e12 red
  - e12 -- e11 red
  - BAT.- -- b2 black
  - b2 -- b13 black
  - b13 -- f13 black
  - f13 -- f11 black
notes:
  - mark j22 yellow
  - mark j19 blue
  - mark j12 purple
  - mark q12 black
  - text l-1 black: Yellow dot (J22) is scope 1+ (RX+), blue dot (J19) is 1- (RX-)
  - text l-2 black: Purple dot (J12) is logic DIO0 (RXD), black dot (Q12) is GND
unused: [J1.P4, J1.P5, J1.P7, J1.P8, U2.4, U2.6, U2.8, U2.10, U2.12]
```

</details>

- The receive circuit sits inside the area enclosed by the two transmit wires (rows 24 and 23, columns U and V). It is close to pins 3 and 6 of the RJ45, and `RXD` goes from 1Y (K13) one hole left along row 12 and down column J into IO41 (J11)
- **On the 20K, no wire crosses the two transmit wires.** The 3V3 (position 25, column T) and GND (position 26, column S) pins are inside the transmit pins (columns U and V), so
  3.3 V goes up column T to row 17 and GND up column S to row 12, straight into the inside. The battery wires also stay at the left of the board, as in 16-1
- U2 is on row 16 (PIN 14–8) and row 13 (PIN 1–7) of columns J–P. The RX− wire goes down column I and enters 1A (J13) on row 13.
  The blue wire in column I passes over the P7 and P8 labels of the RJ45 header but does not connect to those holes (P7 and P8 are unused)
- The 3.3 V on row 17 runs left from T17 to C1 (column R), R4 (P17), and U2's 6A (K16), 5A (M16), 4A (O16) and VCC (J16).
  The GND on row 12 runs left from S12 to C1 (up column R to R14), U2's pin 7 (P13), 3A (N13) and 2A (L13), and also up column S to R5 (S14)
- R5 (column S, rows 18–14) has the 3.3 V wire of row 17 passing under its body. Mount the resistor slightly raised (the part bridges over it)
- C1 is between row 16 (3.3 V) and row 14 (GND) of column R, two holes right of U2's GND (P13) and just below the 3.3 V wire of row 17
- The purple dot for probing `RXD` with the logic analyzer is J12, and the black GND dot is Q12 on the GND wire of row 12
- There are 6 new parts (4 resistors, 1 IC, 1 capacitor). First build only the 16-1 transmitter and get the router's LED on, then add the parts of this exercise
- The frequency is 10 MHz or below, the voltage 3.3 V, and the current a few mA for the 74HC14 and the bias, within the range of a perfboard

## Verilog

`eth_rx.v`. It takes `RXD` into flip-flops, picks up the mid-bit transitions, looks for the SFD and outputs a byte every 8 bits.

```verilog
// 10BASE-T receiver. Looks at RXD (the line the receive circuit turned back into 0/3.3 V) at 60 MHz, decodes Manchester and outputs bytes.
// One bit (100 ns) is 6 clocks. Only the transitions in the middle of a bit are picked up; their direction is the bit value (rising is 1, falling is 0).
// The count restarts at every transition picked up, so even if the other side's clock and ours differ, the difference does not accumulate across bits
module eth_rx #(
    parameter MID_MIN = 4'd5,    // a transition closer than this many clocks to the last one picked up is discarded as a bit boundary
    parameter IDLE_AT = 4'd12    // if no transition comes for this many clocks (200 ns), the frame has ended
) (
    input            clk,        // 60 MHz from the PLL
    input            rst,
    input            rxd,        // changes independently of the clock. Passed through 2 flip-flops inside
    output reg       rx_active,  // 1 from finding the SFD until the end of the frame
    output reg       rx_sof,     // start of frame (1 for one clock, the clock after the SFD)
    output reg [7:0] rx_data,    // byte received
    output reg       rx_valid,   // 1 only on the clock where rx_data is new
    output reg       rx_eof      // 1 for one clock at the end of the frame
);
    reg [2:0] sync;              // rxd through 3 flip-flops. [1] is now, [2] is one clock ago
    reg [3:0] gap;               // clocks since the last transition picked up (stops at 15)
    reg [6:0] shift;             // the last 7 bits. New bits enter at the top (the bit that came first ends up in the lower digits)
    reg [2:0] nbit;

    wire edge_seen = (sync[1] != sync[2]);
    wire mid_edge  = edge_seen && (gap >= MID_MIN);      // transition in the middle of a bit
    wire [7:0] next_shift = {sync[1], shift};

    always @(posedge clk)
        if (rst) begin
            sync      <= 3'b000;
            gap       <= 4'd15;
            shift     <= 7'h00;
            nbit      <= 3'd0;
            rx_active <= 1'b0;
            rx_sof    <= 1'b0;
            rx_data   <= 8'h00;
            rx_valid  <= 1'b0;
            rx_eof    <= 1'b0;
        end else begin
            sync     <= {sync[1:0], rxd};
            rx_sof   <= 1'b0;
            rx_valid <= 1'b0;
            rx_eof   <= 1'b0;

            if (mid_edge)          gap <= 4'd1;
            else if (gap != 4'd15) gap <= gap + 4'd1;

            if (mid_edge) begin
                shift <= next_shift[7:1];
                if (!rx_active) begin
                    if (next_shift == 8'hD5) begin               // marker at the end of the preamble (SFD)
                        rx_active <= 1'b1;
                        rx_sof    <= 1'b1;
                        nbit      <= 3'd0;
                    end
                end else begin
                    nbit <= nbit + 3'd1;
                    if (nbit == 3'd7) begin
                        rx_data  <= next_shift;
                        rx_valid <= 1'b1;
                    end
                end
            end else if (gap == IDLE_AT) begin                   // TP_IDL, or the line went silent
                shift <= 7'h00;                                  // clear so the remains of the last frame are not mistaken for an SFD
                if (rx_active) begin
                    rx_active <= 1'b0;
                    rx_eof    <= 1'b1;
                end
            end
        end
endmodule
```

- `rxd` changes independently of our clock, so it passes through 2 flip-flops before use (metastability, Chapter 9). The 3rd stage is the value one clock earlier, compared with now to find transitions
- `gap` is the number of clocks since the last transition picked up. `mid_edge` is 1 when "there is a transition and 5 or more clocks have passed"
- Bytes come LSB first, so new bits enter at the top and shift right. When 8 bits have gathered, `next_shift` is the byte value as it is
- If no transition comes for 12 clocks (200 ns), the frame has ended. Inside a frame there is always a transition every 100 ns, and during TP_IDL (300 ns of HIGH) none comes
- A link pulse brings only one or two transitions and never forms the SFD pattern. It is not counted as a frame

The top module `top_rx_20k` keeps the 16-2 transmitter (one UDP every second) as it is and adds `eth_rx`. Each time a frame is received it toggles the board LED (pin 16),
and it outputs `rx_active` on IO42. The full text is sim/03-rx-manchester-20k.v and the constraints sim/03-rx-manchester-20k.cst. The PLL is the 20K version of `pll60.v` from 16-1, used as it is.

## Looping back the transmitter

Even without hardware, it can be checked **by feeding the output of the 16-2 transmitter back into the receiver input**. The testbench (sim/03-rx-manchester-tb.v) was made as follows.

- The sender (`eth_tx`) and the receiver (`eth_rx`) get **separate clocks**, and the receiver's speed is varied
- The model of the receive circuit is 3 lines. If TX+ is H, `RXD` is H; if TX− is H, L; if both are L (idle), it keeps the previous value
- Two frames are sent with link pulses in between. The bytes received are checked against the 60 bytes sent and the FCS confirmed in 16-2 (`83 fb 66 62`)
- After passing through the other side's transformer, `RXD` returns to L once the line goes silent (5-3). The case that imitates this (`IDLE_LOW` = 1) is also tried

```bash
# bash on WSL2
verilator --lint-only -Wall eth_rx.v
verilator --binary --timing --top-module tb_rx -GRX_HALF=8250 tb.v eth_tx.v eth_rx.v
./obj_dir/Vtb_rx
```

```text
end of frame: 64 bytes
end of frame: 64 bytes
frames received 2, bytes wrong 0, link pulses in between 3
```

| Receiver clock (half period) | Difference from the sender | Return to L when idle | Frames received | Bytes wrong |
| --- | --- | --- | --- | --- |
| 8,333 ps | 0 | no | 2 (64 bytes each) | 0 |
| 8,250 ps | 1.0 % fast | yes | 2 | 0 |
| 8,417 ps | 1.0 % slow | yes | 2 | 0 |
| 7,500 ps | 11 % fast | no | 2 | 0 |
| 9,200 ps | 9.4 % slow | no | 2 | 0 |

The real difference is on the order of 100 ppm (0.01 %), so reading correctly at 1 % leaves ample margin. It even read correctly at around 10 %, because the threshold (5 clocks) is between 3 and 6.
The 3 link pulses were not counted as frames.

## Synthesis and place-and-route

The steps are the same as in 16-1 (the top module is `top_rx_20k`, and `eth_tx.v` and `eth_rx.v` are added to the files). Programming the board was not done.

```bash
# bash on WSL2
yosys -p "read_verilog top_rx_20k.v pll60.v eth_tx.v eth_rx.v; synth_gowin -family gw2a -top top_rx_20k -json rx.json"
nextpnr-himbaechel --json rx.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=rx.cst --freq 60
gowin_pack -d GW2A-18C -o rx.fs pnr.json
```

| What to look at | Result |
| --- | --- |
| resources used (nextpnr) | IOB 7 / 66, LUT4 427 / 20,736, ALU 124 / 15,552, DFF 144 / 15,552, rPLL 1 / 2 |
| maximum frequency estimate for 60 MHz | 199.40 MHz (PASS at 60.00 MHz) |
| size of `rx.fs` | 4,618,824 bytes |

The increase over 16-2 is 60 LUT4 and 18 DFF. The receiver is much smaller than the transmitter (this exercise does not yet use the received bytes; the circuits that use them add more in 16-4).

### Building it with the Tang Nano 9K

<details><summary>Schematic, wiring diagram, pin table, top level, constraints and synthesis results for the 9K (Fig. 4, Fig. 5)</summary>

On the 9K (8-2) the receive parts and values, the RJ45 and the transmit wires are the same.
What differs is that the circuit is added to the 9K board of 16-1 (Fig. 7 of 16-1), the pins used, the 74HC14 gate used (the 3rd), and that the supply wires cross the two transmit wires.

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/16-ethernet-10base-t/circuit/03-rx-manchester-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 4 With the 9K, RX- via one inverter to IO49
parts:
  J1:
    type: device
    at: 2,5.5
    label: RJ45 (105404)
    pins: [P3, P6, P2, P1]
    turn: mirror
  R3a: resistor 5,3 5,4.25 51
  R3b: resistor 5,4.25 5,5.5 51
  R4: resistor 6.5,2.25 6.5,4.25 1k
  R5: resistor 7,4.25 9,4.25 1k
  V1: vcc 6.5,2.25 3.3V
  G1: ground 9,4.25
  U2C: not 10.5,5.5 74HC14
  R1: resistor 8,7.25 10,7.25 47
  R2: resistor 7.5,8.5 9.5,8.5 47
  U1: tang-nano-9k 14,6 mirror
  G2: ground 12.25,9.5
  LA:
    type: device
    at: 14.5,1.25
    label: AD3 Logic
    pins: [DIO0, DIO1, GND]
  G4: ground 13,2.25
wires:
  - J1.P3 -| 3.5,3
  - 3.5,3 -- 5,3
  - J1.P6 -- 5,5.5
  - 5,5.5 -- U2C.in
  - 5,4.25 -- 6.5,4.25
  - 6.5,4.25 -- 7,4.25
  - U2C.out -- 12,5.5
  - U1.IO49 -| 12,5.5
  - U1.IO48 -| 12.5,7.75
  - LA.DIO0 -| 12,5.5
  - LA.DIO1 -| 12.5,7.75
  - LA.GND -| 13,2.25
  - U1.IO31 -| 11,8.25
  - 11,8.25 -- 11,7.25 -- 10,7.25
  - U1.IO32 -- 9.5,8.5
  - J1.P2 -| 3.75,7.25
  - 3.75,7.25 -- 8,7.25
  - J1.P1 -| 3.25,8.5
  - 3.25,8.5 -- 7.5,8.5
  - U1.GND -| 12.25,9.5
notes:
  - text 4,2.6 small: RX+ (pin 3)
  - text 4,5.9 small: RX- (pin 6)
  - text 8.25,3.4 small: Midpoint 1.65 V
  - text 6,9.25 small: Transmit runs right to left (U1 via R1, R2 to J1)
  - text 3,10 small left: +3.3V from U1 3V3 (PIN 25). C1 100 nF by U2 (Fig. 2)
  - text 3,10.5 small left: U2 PIN 14 (VCC) to 3.3 V, PIN 7 (GND) to GND
  - text 3,11 small left: Unused inputs 1A, 2A to RX-, 4A, 5A, 6A to 3.3 V
  - text 3,11.5 small left: AD3 Scope 1+ on RX+, 1- on RX- (GND not connected)
```

</details>

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/16-ethernet-10base-t/perfboard/03-rx-manchester-2.svg)

<details><summary>Figure source (perf fence)</summary>

```perf
# Perfboard wiring diagram (tommie-fence perf fence)
title: Fig. 5 Receiver added to the 9K 16-1 board (9x7 cm, part side)
board:
  size: 9x7cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
style:
  check: off
parts:
  U1: tang-nano-9k c11
  J1: sip8 h24 r90 105404 blue
  R2: resistor q24 t24 47
  R1: resistor q23 t23 47
  BAT:
    type: device
    at: ab30
    label: Bat 4.5V
    pins: + -
  D1: schottky ab22 ab18 1N5819
  R3a: resistor k22 n22 51
  R3b: resistor k19 n19 51
  R4: resistor p17 p20 1k
  R5: resistor s18 s14 1k
  U2: dip14 l16 74HC14
  C1: capacitor/ceramic u15 u13 100n
wires:
  # Transmit (same as 16-1)
  - h24 -- q24 white
  - t24 -- x24 white
  - x24 -- x11 white
  - h23 -- q23 green
  - t23 -- w23 green
  - w23 -- w11 green
  # RX+ (pin 3) -> R3a
  - h22 -- k22 yellow
  # RX- (pin 6) -> R3b, and down column K to 1A, 2A, 3A of U2
  - h19 -- k19 blue
  - k19 -- k12 blue
  - k12 -- l12 blue
  - l12 -- l13 blue
  - l12 -- n12 blue
  - n12 -- n13 blue
  - n12 -- p12 blue
  - p12 -- p13 blue
  # Midpoint: join R3a and R3b, to R4 (from 3.3 V) and R5 (to GND)
  - n22 -- n20 orange
  - n20 -- n19 orange
  - n20 -- p20 orange
  - p20 -- s20 orange
  - s20 -- s18 orange
  # 3.3 V: from position 25 (z11), cross the two transmit wires on row 15, then on row 17 to U2 VCC and 4A, 5A, 6A
  - z11 -- z15 red
  - z15 -- u15 red
  - u15 -- u17 red
  - u17 -- q17 red
  - q17 -- q16 red
  - q17 -- p17 red
  - p17 -- o17 red
  - o17 -- o16 red
  - o17 -- m17 red
  - m17 -- m16 red
  - m17 -- l17 red
  - l17 -- l16 red
  # GND: from position 26 (y11), cross the two transmit wires on row 13, to pin 7 of U2 and R5
  - y11 -- y13 black
  - y13 -- u13 black
  - u13 -- s13 black
  - s13 -- r13 black
  - s13 -- s14 black
  # 3Y (RXD) -> IO49
  - q13 -- q12 purple
  - q12 -- v12 purple
  - v12 -- v11 purple
  # Battery (same as 16-1): + through D1 to 5V (position 31, t11). - to GND at y13
  - BAT.+ -- ab22 red
  - ab18 -- t18 red
  - t18 -- t11 red
  - y13 -- ac13 black
  - BAT.- -- ac13 black
notes:
  - mark j22 yellow
  - mark j19 blue
  - mark s12 purple
  - mark aa13 black
  - text l-1 black: Yellow dot (J22) is scope 1+ (RX+), blue dot (J19) is 1- (RX-)
  - text l-2 black: Purple dot (S12) is logic DIO0 (RXD), black dot (AA13) is GND
unused: [J1.P4, J1.P5, J1.P7, J1.P8, U2.2, U2.4, U2.8, U2.10, U2.12]
```

</details>

| Signal | 20K pin (header number) | 9K pin (header number) |
| --- | --- | --- |
| `rxd` (74HC14 output) | IO41 (position 35) | IO49 (position 29) |
| `rx_active` | IO42 (position 36) | IO48 (position 30) |
| `tx_p`, `tx_m` | IO71, IO72 (positions 23, 24) | IO32, IO31 (positions 27, 28) |
| `clk` (27 MHz on the board) | 4 | 52 |
| `led_lock_n`, `led_rx_n` (board LEDs) | 15, 16 | 10, 11 |
| 74HC14 gate used | 1st (PIN 1 → 2) | 3rd (PIN 5 → 6) |

- Fig. 4 for the 9K uses the 3rd gate of the 74HC14 (PIN 5 → 6); the unused inputs 1A and 2A go to RX−, and 4A–6A to 3.3 V
- The receive circuit sits inside the area enclosed by the two transmit wires (rows 24 and 23, columns W and X). It is close to pins 3 and 6 of the RJ45, and `RXD` drops straight to IO49 (column V) on the inside
- **Only the two supply wires cross the two transmit wires.** 3.3 V (position 25, column Z) and GND (position 26, column Y) are outside the transmit pins, so
  they cross the wires in columns W and X on rows 15 and 13 to come inside (four semicircular crossings in the figure). **Make these two wires insulated wire**
- R5 (column S, rows 18–14) has the 3.3 V wire of row 17 passing under its body. Mount the resistor slightly raised (the part bridges over it)
- U2 is on row 16 (PIN 14–8) and row 13 (PIN 1–7) of columns L–R. The RX− wire goes down column K and is distributed on row 12 to 1A (column L), 2A (column N) and 3A (column P).
  `RXD` from 3Y (column Q) runs right along row 12 and enters IO49 at column V
- C1 is between row 15 (3.3 V) and row 13 (GND) of column U, just inside where the supply wires cross in
- The battery wiring (from D1 in column AB along row 18 and column T to `5V` (T11); from AC13 along row 13 to GND at Y13) is the same as on the 9K board of 16-1.
  The battery wires also cross the two transmit wires on row 18, and the − crosses the 3.3 V of column Z on row 13 (insulated wire). The red in column T is the battery line of about 4.2 V (calculated value); it only crosses the wires of row 12 (`RXD`), row 13 (GND) and row 17 (3.3 V) and connects to none of them.
  **It is the same color as the red 3.3 V on row 17, so do not mix them up** (the battery wire is only the one running down column T and row 18). Whether it runs when fed from `5V` has not been checked (8-3)
- The purple dot for probing `RXD` with the logic analyzer is S12, and the black GND dot is AA13 on the battery − wire (T12 and T13 are crossed by the battery wire)

The 9K top module is `top_rx` (in sim/03-rx-manchester.v), with the constraints in sim/03-rx-manchester.cst. It differs from `top_rx_20k` only in the pin numbers.

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rxd" 49;
IO_PORT "rxd" IO_TYPE=LVCMOS33 PULL_MODE=NONE;
IO_LOC "tx_p" 32;
IO_PORT "tx_p" IO_TYPE=LVCMOS33 DRIVE=24;
IO_LOC "tx_m" 31;
IO_PORT "tx_m" IO_TYPE=LVCMOS33 DRIVE=24;
IO_LOC "rx_active" 48;
IO_PORT "rx_active" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "led_lock_n" 10;
IO_PORT "led_lock_n" PULL_MODE=UP DRIVE=8;
IO_LOC "led_rx_n" 11;
IO_PORT "led_rx_n" PULL_MODE=UP DRIVE=8;
```

For the 9K, run synthesis and place-and-route with the device names changed (drop `-family` from `synth_gowin`, use `--device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C` and `gowin_pack -d GW1N-9C`).

| What to look at | Result |
| --- | --- |
| resources used (nextpnr) | IOB 7 / 71, LUT4 427 / 8,640, ALU 124 / 6,480, DFF 144 / 6,480, rPLL 1 / 2 |
| maximum frequency estimate for 60 MHz | 102.92 MHz (PASS at 60.00 MHz) |

For the instrument settings and expected values, read the pin and LED numbers from the table above (the purple logic-analyzer dot is S12, the black dot AA13).

</details>

## Instrument settings

The instrument is the Analog Discovery 3. `RXD` and `rx_active` are viewed with Logic (3.3 V, 125 MS/s), and the differential waveform on the line with Scope (differential input).

| Item | Setting |
| --- | --- |
| Logic | DIO0 = IO41 (`rxd`, the purple dot in Fig. 2), DIO1 = IO42 (`rx_active`), GND = the black dot |
| Sampling | 125 MS/s (8 ns). 6 samples per 50 ns symbol |
| Trigger | rising edge of DIO1 (`rx_active`). Move the position to the right to see the preamble before it |
| Scope ch1 | 1+ on RX+ (yellow dot), 1− on RX− (blue dot). GND not connected. 1 V/div. The waveform is Fig. 4 of 5-3 |

To receive a frame, send something from a PC connected to the same router. Any broadcast will do (for example, a `ping` to a host that does not exist: the PC sends an ARP request).

### Expected Logic screen

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/16-ethernet-10base-t/logic/03-rx-manchester.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 rx_active rises once the last SFD bit is picked up
device: ad3
time: 100ns/div
start: 5.7us
sample: 125MHz
signals:
  rxd: dio0 pattern 10011001100101010101010101 bit 50ns from 5.7us
  rx_active: dio1 pulse 6.4us 10us
cursors: [6.275us, 6.375us]
trigger: rx_active rising at 6.4us
```

</details>

Times are measured from the start of the frame. The SFD (`0xD5`) is the 8 bits from 5.6 µs to 6.4 µs, arriving on the wire as 1, 0, 1, 0, 1, 0, 1, 1.
Fig. 3 shows its last 7 bits and the start of the destination MAC (ones in a row for a broadcast).

- Up to 6.0 µs, ones and zeros alternate, with a transition every 100 ns (the same as the preamble)
- **The last 2 bits are 1, 1.** The same value repeats, so a boundary transition comes between them (6.3 µs). The receiver discards it and picks up the rising edge at 6.35 µs (the middle)
- `rx_active` rises about 3 clocks after that (6.4 µs), the delay of the 2 flip-flops and the decision
- The cursors are placed in the second halves of the last 2 bits (both H). ΔX (Δ is delta) = 100 ns is one bit

## Values to check

Calculated values and values from the tools. Not measured on hardware.

| What | Value | Basis |
| --- | --- | --- |
| length of one bit (ΔX in Fig. 3) | 100 ns (6 clocks) | 16-2 |
| time `rx_active` rises | a little after 6.4 µs (64 bits) from the start of the frame | middle of the last SFD bit + about 3 clocks |
| length `rx_active` is H (64-byte frame) | about 51.4 µs (512 bits = 51.2 µs, plus 200 ns to detect the end) | `IDLE_AT` = 12 clocks |
| board LED (pin 16) | toggles each time a frame is received | `led_rx_n` |
| clock difference that can be read | every byte agrees at ±1 % (also at around ±10 %) | the loopback test |
| resources used (nextpnr) | 427 LUT4, 144 DFF | place-and-route output |

## When nothing is received

1. **Is the router's LED on?** — If not, go back to 16-1 (transmit). Also check that the transmit wires were not disturbed when the receive circuit was added
2. **Is PIN 14 of U2 at 3.3 V and the midpoint at 1.65 V?** — Check with a multimeter. A missing or misplaced supply wire (3.3 V in column T, GND in column S) shows up here
3. **Do link pulses appear on `RXD` (the purple dot in Fig. 2)?** — The router sends a link pulse every 16 ms. If an H of about 100 ns does not appear, check from the termination to the 74HC14 (5-3)
4. **`RXD` moves but `rx_active` does not rise** — If `RXD` is inverted (RX+ and RX− swapped), the SFD pattern never forms. Check pins 3 and 6 of the RJ45
5. **`rx_active` rises but the LED does not change** — `rx_eof` is not coming out. Check `IDLE_AT`

## Verification by simulation (including items out of scope)

The files of the main text and of the 9K subsection were run with Verilator 5.053, Yosys 0.70+16, nextpnr-himbaechel 0.11.1-179 and gowin_pack (Apicula 0.37.dev29).
The files are sim/03-rx-manchester-eth-rx.v and sim/03-rx-manchester-tb.v (the transmitter is sim/02-tx-frame-eth-tx.v of 16-2),
for the 20K sim/03-rx-manchester-20k.v and sim/03-rx-manchester-20k.cst (the PLL is sim/01-link-pulse-pll60-20k.v), and for the 9K sim/03-rx-manchester.v and sim/03-rx-manchester.cst.

| Item | Value in the text | Run result | Verdict |
| --- | --- | --- | --- |
| lint (`eth_rx.v`, `-Wall`) | 0 warnings | 0 (`-Wno-DECLFILENAME`) | Agrees |
| same speed (8,333 ps) | 2 frames, 0 wrong | 2 (64 bytes each), 0 wrong | Agrees |
| 1.0 % fast and slow (8,250 and 8,417 ps), with and without return to L when idle | 2 frames, 0 wrong | 2 frames, 0 wrong in all four cases | Agrees |
| 11 % fast and 9.4 % slow (7,500 and 9,200 ps) | 2 frames, 0 wrong | 2 frames, 0 wrong | Agrees |
| link pulses not counted as frames | not counted | 3 link pulses, 2 frames | Agrees |
| 20K resources used (nextpnr, `GW2AR-LV18QN88C8/I7`) | IOB 7, LUT4 427, ALU 124, DFF 144, rPLL 1 / 2 | same | Agrees |
| 20K maximum frequency for 60 MHz | 199.40 MHz | 199.40 MHz (PASS at 60.00 MHz; same on 2 runs) | Agrees |
| 20K `rx.fs` | 4,618,824 bytes | same | Agrees |
| 9K resources used (nextpnr) | IOB 7, LUT4 427, ALU 124, DFF 144 | same | Agrees |
| 9K maximum frequency for 60 MHz | 102.92 MHz | 102.92 MHz (PASS at 60.00 MHz) | Agrees |

Numbers not checked: the actual shape of `RXD` from the 74HC14 (delay, difference between rising and falling), reading the router's signal, and the times in Fig. 3 (hardware is needed).
The receive-circuit model in the testbench is ideal (zero delay, no threshold difference); the rounding of a real 74HC14 is not included.
That the 20K pins (IO41, IO42) go nowhere but the LCD connector was only read from the text of Sipeed's schematic (v3921), not checked on a real board.

## Sources

The receive circuit (termination, midpoint bias, 74HC14) is from 05-etc [5-3](../../05-etc/05-ethernet-10base-t/03-rx-front-end.md). The change to one inverter fed by RX−, and the Verilog, are original work.

See also: [10BASE-T FPGA interface on fpga4fun.com](https://www.fpga4fun.com/10BASE-T.html) (an earlier receiver that samples at 48 MHz and counts from each transition to take the next bit; this exercise uses 60 MHz, 6 times),
[Manchester code (Wikipedia)](https://en.wikipedia.org/wiki/Manchester_code) (the polarity of the IEEE 802.3 code),
[UNH-IOL 10BASE-T MAU test suite (v5.1)](https://www.iol.unh.edu/sites/default/files/testsuites/ethernet/CL14_MAU/MAU_Test_Suite_v5.1.pdf) (the transition jitter the receiver must accept, ±13.5 ns),
[Sipeed's Tang Nano 20K schematic (v3921)](https://dl.sipeed.com/shareURL/TANG/Nano_20K/2_Schematic) (IO41 and IO42 go nowhere but the LCD connector)
