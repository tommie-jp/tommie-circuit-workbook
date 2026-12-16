---
book: fpga
chapter: 16
id: 16-5
title: Answering ARP and ping — an IP address held by a state machine alone
tier: 300
source: 自作
board: PF
device: FPGA
hwtest: 2026-12-17
ja: 4fc88a8e664d6b0e6a774bf3722be014704bbeaa
---

# 16-5 Answering ARP and ping — an IP address held by a state machine alone

> [!WARNING]
> **The outside circuit of this exercise has not been built on hardware.** The circuit that builds the replies ran in Verilator. A transmitter playing the PC sent an ARP request and a ping,
> and Python decoded the frames that came back and compared them with replies, FCS and checksums built from scratch (all matched).
> Synthesis, place-and-route and bitstream generation went through on a local PC.
> The behavior inside the FPGA was checked on a Tang Nano 20K (2026-12-17, "Results on hardware" below). Whether `ping` from a PC succeeds has not been checked.

The board is the one from [16-3](03-rx-manchester.md), unchanged. The schematic and wiring diagram are Fig. 1 and Fig. 2 of 16-3 and are not repeated here (only Verilog is added).
No oscilloscope or Logic figures either. What you look at is the result of `ping` on the PC; the timing on the wire is given as numbers in the table below.
To build with the Tang Nano 9K, open "Building it with the Tang Nano 9K" at the end of the synthesis and place-and-route section (8-2).

## Aim

Type `ping 192.168.1.251` on the PC and get **a reply back**. There is no CPU and no program. A circuit that receives a frame, rewrites fixed places and sends it back is enough.

Before `ping` gets through, the PC does two things. The circuit answers both.

1. **ARP request** — it asks everyone (broadcast) "who has 192.168.1.251?". The circuit answers "that is `02:00:00:00:00:02`"
2. **ICMP echo request** — it sends data addressed to the MAC learned from the answer. The circuit sends the same data back (echo reply)

"Having an IP address" turns out to mean answering these two. In 5-5 this was the job of the C program on the Pico 2.

## A reply can be made by rewriting the frame that came in

Both replies have almost the same content as the frame that came in. **Store the incoming frame in memory and, when sending, replace only fixed places.**
"Byte" in the tables is the byte number counted from the head of the frame (destination MAC).

ARP (42 bytes, padded with 0 up to 60 bytes):

| Byte | Content | In the reply |
| --- | --- | --- |
| 0–5 | destination MAC | bytes 6–11 of the incoming frame (the other side's MAC) |
| 6–11 | source MAC | own MAC |
| 12–19 | EtherType (`0806`), types and lengths | unchanged |
| 20–21 | request (`0001`) | reply (`0002`) |
| 22–31 | sender MAC and IP | own MAC and IP (**this is the answer**) |
| 32–41 | target MAC and IP | bytes 22–31 of the incoming frame (the other side's MAC and IP) |

ping (echo request, length as received):

| Byte | Content | In the reply |
| --- | --- | --- |
| 0–11 | destination MAC, source MAC | swapped as for ARP |
| 12–25 | EtherType (`0800`), first half of the IP header (up to the checksum) | unchanged |
| 26–29 | IP source | bytes 30–33 of the incoming frame |
| 30–33 | IP destination | bytes 26–29 of the incoming frame |
| 34 | ICMP type (8 = request) | 0 = reply |
| 36–37 | ICMP checksum | received value + `0x0800` |
| 38– | identifier, sequence number, data | unchanged |

### Why the checksums need not be recalculated

The IP and ICMP checksums are "the bitwise inverse of the sum of 16-bit words". Addition gives the same answer in any order, so:

- **The IP header checksum does not change.** Only the source and destination are swapped; the set of numbers added is the same
- **The ICMP checksum only needs `0x0800` added.** Changing the type from 8 to 0 makes one of the added words smaller by `0x0800`.
  If the sum drops by `0x0800`, its inverse rises by `0x0800`. A carry out of 16 bits is added back at the bottom (the rule of ones' complement addition)

So no circuit that re-adds long data is needed. Just one 16-bit addition.

## Telling frames apart while receiving

The circuit replies only in the cases below. As in 16-4, it compares one byte at a time as each byte arrives and lowers a flag on a mismatch.

| What it looks at | ARP request | ping |
| --- | --- | --- |
| destination MAC (0–5) | own or broadcast | same |
| EtherType (12–13) | `0806` | `0800` |
| type | 20–21 is `0001` (request) | 14 is `45` (IPv4, 20-byte header), 23 is `01` (ICMP), 34 is `08` (request) |
| own IP? | 38–41 | 30–33 |
| not corrupted? | CRC (16-4) | same |

If a flag is still up at the end of the frame and the CRC matches, the circuit waits 10 µs and starts sending (the rule is at least 9.6 µs between frames).

## Verilog

`eth_reply.v`. It writes the received frame into 2,048 bytes of memory (block RAM, 8-11) and answers on `rd_data` with the byte that `eth_tx` of 16-2 asks for with `rd_idx`.

```verilog
// Answers ARP requests and ping (ICMP echo requests). Stores the received frame in memory, rewrites only fixed places and sends it back.
//   ARP  : "who is 192.168.1.251?" -> "that is 02:00:00:00:00:02" (60 bytes)
//   ping : echo request (type 8) -> echo reply (type 0). Swaps destination and source, adds 0x0800 to the checksum
// Sending is eth_tx of 16-2. To the rd_idx that eth_tx puts out (the number of the next byte it needs) this module answers with rd_data
module eth_reply #(
    parameter [47:0] MY_MAC = 48'h02_00_00_00_00_02,
    parameter [31:0] MY_IP  = {8'd192, 8'd168, 8'd1, 8'd251},
    parameter [9:0]  GAP_CLK = 10'd600    // from end of receive to start of send. 10 µs (frames must be at least 9.6 µs apart)
) (
    input             clk,
    input             rst,
    input             rx_sof,
    input      [7:0]  rx_data,
    input             rx_valid,
    input             rx_eof,
    output reg        tx_start,
    output reg [10:0] tx_len,
    input      [10:0] rd_idx,
    output     [7:0]  rd_data,
    input             tx_busy,
    output reg        replied     // 1 for one clock when a reply starts
);
    localparam [31:0] CRC_RESIDUE = 32'hDEBB20E3;       // 16-4
    localparam S_LISTEN = 2'd0, S_GAP = 2'd1, S_SEND = 2'd2;
    localparam K_ARP = 1'b0, K_PING = 1'b1;

    function [31:0] crc_byte(input [31:0] c, input [7:0] d);     // same as 16-4
        integer i;
        reg [31:0] r;
        begin
            r = c;
            for (i = 0; i < 8; i = i + 1)
                r = {1'b0, r[31:1]} ^ ((r[0] ^ d[i]) ? 32'hEDB88320 : 32'h0);
            crc_byte = r;
        end
    endfunction

    function [7:0] mac_byte(input [2:0] i);       // byte i of MY_MAC (0 is the first)
        case (i)
            3'd0:    mac_byte = MY_MAC[47:40];
            3'd1:    mac_byte = MY_MAC[39:32];
            3'd2:    mac_byte = MY_MAC[31:24];
            3'd3:    mac_byte = MY_MAC[23:16];
            3'd4:    mac_byte = MY_MAC[15:8];
            default: mac_byte = MY_MAC[7:0];
        endcase
    endfunction

    function [7:0] ip_byte(input [1:0] i);        // byte i of MY_IP
        case (i)
            2'd0:    ip_byte = MY_IP[31:24];
            2'd1:    ip_byte = MY_IP[23:16];
            2'd2:    ip_byte = MY_IP[15:8];
            default: ip_byte = MY_IP[7:0];
        endcase
    endfunction

    reg [7:0]  mem [0:2047];     // received frame (destination MAC through FCS)
    reg [1:0]  state;
    reg [10:0] count;            // number of bytes received
    reg [31:0] crc;
    reg        mine;             // so far, the destination MAC equals own MAC
    reg        bcast;            // so far, the destination MAC is all ones (broadcast)
    reg        sending;          // saw eth_tx start sending
    reg        arp_ok;           // so far, shaped like an ARP request asking for own IP
    reg        ping_ok;          // so far, shaped like an echo request addressed to us
    reg        kind;
    reg [15:0] cksum;            // ICMP checksum (received value)
    reg [9:0]  gap;

    wire [16:0] cksum_add = {1'b0, cksum} + 17'h0800;
    wire [15:0] cksum_new = cksum_add[15:0] + {15'd0, cksum_add[16]};    // add the carry back at the bottom

    // Receive side: compare each byte number with a fixed value
    always @(posedge clk)
        if (rst) begin
            state    <= S_LISTEN;
            count    <= 11'd0;
            crc      <= 32'hFFFFFFFF;
            mine     <= 1'b0;
            bcast    <= 1'b0;
            sending  <= 1'b0;
            arp_ok   <= 1'b0;
            ping_ok  <= 1'b0;
            kind     <= K_ARP;
            cksum    <= 16'd0;
            gap      <= 10'd0;
            tx_start <= 1'b0;
            tx_len   <= 11'd60;
            replied  <= 1'b0;
        end else begin
            tx_start <= 1'b0;
            replied  <= 1'b0;
            case (state)
                S_LISTEN: begin
                    if (rx_sof) begin
                        count   <= 11'd0;
                        crc     <= 32'hFFFFFFFF;
                        mine    <= 1'b1;
                        bcast   <= 1'b1;
                        arp_ok  <= 1'b1;
                        ping_ok <= 1'b1;
                    end else if (rx_valid) begin
                        mem[count] <= rx_data;
                        crc <= crc_byte(crc, rx_data);
                        if (count != 11'd2047) count <= count + 11'd1;
                        if (count < 11'd6) begin                                // destination MAC
                            if (rx_data != mac_byte(count[2:0])) mine  <= 1'b0;
                            if (rx_data != 8'hFF)                bcast <= 1'b0;
                        end
                        case (count)
                            11'd12: begin if (rx_data != 8'h08) begin arp_ok <= 1'b0; ping_ok <= 1'b0; end end
                            11'd13: begin if (rx_data != 8'h06) arp_ok <= 1'b0; if (rx_data != 8'h00) ping_ok <= 1'b0; end
                            11'd14: if (rx_data != 8'h45) ping_ok <= 1'b0;      // IPv4, 20-byte header
                            11'd20: if (rx_data != 8'h00) arp_ok  <= 1'b0;      // ARP request (0x0001)
                            11'd21: if (rx_data != 8'h01) arp_ok  <= 1'b0;
                            11'd23: if (rx_data != 8'h01) ping_ok <= 1'b0;      // ICMP
                            11'd30, 11'd31, 11'd32, 11'd33:                     // IP destination
                                if (rx_data != ip_byte(count[1:0] - 2'd2)) ping_ok <= 1'b0;
                            11'd34: if (rx_data != 8'h08) ping_ok <= 1'b0;      // echo request
                            11'd36: cksum[15:8] <= rx_data;
                            11'd37: cksum[7:0]  <= rx_data;
                            11'd38, 11'd39, 11'd40, 11'd41:                     // IP that the ARP asks for
                                if (rx_data != ip_byte(count[1:0] - 2'd2)) arp_ok <= 1'b0;
                            default: ;
                        endcase
                    end else if (rx_eof) begin
                        if ((mine || bcast) && crc == CRC_RESIDUE && count >= 11'd64 && (arp_ok || ping_ok)) begin
                            kind   <= arp_ok ? K_ARP : K_PING;
                            tx_len <= arp_ok ? 11'd60 : count - 11'd4;          // ping keeps the received length (without FCS)
                            gap    <= 10'd0;
                            state  <= S_GAP;
                        end
                    end
                end
                S_GAP: begin
                    gap <= gap + 10'd1;
                    if (gap == GAP_CLK) begin
                        tx_start <= 1'b1;
                        replied  <= 1'b1;
                        sending  <= 1'b0;
                        state    <= S_SEND;
                    end
                end
                default: begin                                                  // S_SEND: receive nothing until sending is done
                    if (tx_busy) sending <= 1'b1;
                    else if (sending) state <= S_LISTEN;
                end
            endcase
        end

    // Send side: for the byte at rd_idx, decide whether to read memory (use_mem = 1) and where, or to use a fixed value (use_mem = 0)
    reg [10:0] addr;
    reg        use_mem;
    reg [7:0]  fixed;
    always @(*) begin
        addr    = rd_idx;
        use_mem = 1'b1;
        fixed   = 8'h00;
        if (rd_idx < 11'd6) begin
            addr = rd_idx + 11'd6;                                  // destination MAC <- the other side's source MAC
        end else if (rd_idx < 11'd12) begin
            use_mem = 1'b0;
            fixed   = mac_byte(rd_idx[2:0] - 3'd6);                 // source MAC <- own
        end else if (kind == K_ARP) begin
            if (rd_idx == 11'd21) begin
                use_mem = 1'b0; fixed = 8'h02;                      // reply (0x0002)
            end else if (rd_idx >= 11'd22 && rd_idx < 11'd28) begin
                use_mem = 1'b0; fixed = mac_byte(rd_idx[2:0] - 3'd6);   // MAC of the answer <- own
            end else if (rd_idx >= 11'd28 && rd_idx < 11'd32) begin
                use_mem = 1'b0; fixed = ip_byte(rd_idx[1:0]);       // IP of the answer <- own
            end else if (rd_idx >= 11'd32 && rd_idx < 11'd42) begin
                addr = rd_idx - 11'd10;                             // MAC and IP of the asker
            end else if (rd_idx >= 11'd42) begin
                use_mem = 1'b0;                                     // pad with 0 up to 60 bytes
            end
        end else begin
            if (rd_idx >= 11'd26 && rd_idx < 11'd30)      addr = rd_idx + 11'd4;    // IP source <- received destination
            else if (rd_idx >= 11'd30 && rd_idx < 11'd34) addr = rd_idx - 11'd4;    // IP destination <- received source
            else if (rd_idx == 11'd34) begin use_mem = 1'b0; fixed = 8'h00; end     // echo reply
            else if (rd_idx == 11'd36) begin use_mem = 1'b0; fixed = cksum_new[15:8]; end
            else if (rd_idx == 11'd37) begin use_mem = 1'b0; fixed = cksum_new[7:0]; end
        end
    end

    // Memory can be read one clock after the address is given (block RAM). Delay the fixed value by the same amount
    reg [7:0] mem_q;
    reg       use_mem_q;
    reg [7:0] fixed_q;
    always @(posedge clk) begin
        mem_q     <= mem[addr];
        use_mem_q <= use_mem;
        fixed_q   <= fixed;
    end
    assign rd_data = use_mem_q ? mem_q : fixed_q;
endmodule
```

- The first half is the receive side. `arp_ok` and `ping_ok` are set to 1 at the head of the frame and cleared when a byte does not match. Whichever survives to the end decides the kind of reply
- The second half is the send side. For each `rd_idx` it chooses either "where to read memory" (`addr`) or "a fixed value" (`fixed`). **It is the two tables above written as `if` statements**
- Memory can be read one clock after the address is given. `eth_tx` takes in one byte every 48 clocks, so this one-clock delay does not matter (this is why 16-2 puts out `rd_idx` early)
- There are three states: listen (`S_LISTEN`), wait the gap (`S_GAP`) and send (`S_SEND`). While sending, the next frame is not written to memory (so the reply's content is not destroyed)
- Own MAC and IP are `parameter`s. Change the IP address to fit the router's LAN

The top level `top_reply_20k` only connects receive (16-3), header display (16-4), this circuit and send (16-2). The "UDP once a second" carried on since 16-2 is removed
(`eth_tx` keeps sending link pulses). `tx_busy` goes out on IO42 (header position 36). This is the pin that carried `rx_active` in 16-3 and 16-4;
this exercise does not bring `rx_active` out, so the measuring line is moved to `tx_busy`. The full text is `sim/05-arp-ping-20k.v`, the constraints `sim/05-arp-ping-20k.cst`.

## Simulation

The testbench (`sim/05-arp-ping-tb.v`) holds two `eth_tx` instances. One **plays the PC** and sends frames. The other is the circuit's transmitter.

| No. | What the PC sends | The circuit's reply |
| --- | --- | --- |
| 1 | ARP asking for another IP (192.168.1.1) | none |
| 2 | ARP asking for 192.168.1.251 | ARP reply (60 bytes) |
| 3 | ping (echo request, 32 bytes of data, 74 bytes in all) | echo reply (74 bytes) |

The frames the PC sends and the frames that should come back are made by `sim/05-arp-ping-frames.py`. **The expected replies do not follow the circuit's method (rewriting);
they are built from scratch** (the checksums are fully re-added too). If the circuit's "just add `0x0800`" is right, the two should not differ by a single byte.

```bash
# bash on WSL2
python3 -I 05-arp-ping-frames.py gen .
verilator --binary --timing --top-module tb_reply tb.v eth_tx.v eth_rx.v eth_reply.v
./obj_dir/Vtb_reply
python3 -I 05-arp-ping-frames.py check dump.txt arp ping
```

```text
reply started: 603 clocks after the end of the PC's frame, length 60 bytes
reply finished: clock 19554
reply started: 603 clocks after the end of the PC's frame, length 74 bytes
reply finished: clock 32898
replies: 2
match  frames returned: 2 (expected 2)
--- arp reply
match  preamble and SFD: 55555555555555d5
match  content 60 bytes (vs. reply built from scratch): 0200000000100200…
match  FCS (vs. zlib.crc32): dc76a636
--- ping reply
match  preamble and SFD: 55555555555555d5
match  content 74 bytes (vs. reply built from scratch): 0200000000100200…
match  FCS (vs. zlib.crc32): 74f95e78
match  IP header checksum (0 when re-added): 0
match  ICMP checksum (0 when re-added): 0
```

The ARP asking for another IP got no answer, so there were two replies. Neither differed by a single byte.

### Timing on the wire (one ping round trip)

| Event | Length | Basis |
| --- | --- | --- |
| PC's echo request (preamble 8 + 74 + FCS 4 bytes) | 68.8 µs + TP_IDL 0.3 µs | 86 bytes × 0.8 µs |
| gap | 10.05 µs | 603 clocks in the testbench |
| circuit's echo reply | 69.1 µs | same length as the request |
| head of request to end of reply | about 148 µs | sum of the above |

To see it with Logic on the AD3, put DIO0 on `RXD` (the purple circle in Fig. 2 of 16-3) and DIO1 on IO42 (`tx_busy`), and trigger on the rising edge of DIO1.
The time from `RXD` going quiet to `tx_busy` rising is the gap.

## Synthesis and place-and-route

The procedure is the same as 16-4 (the top level is `top_reply_20k`, and `eth_reply.v` is added to the files). Programming has not been done.

| What it looks at | Result |
| --- | --- |
| resources used by nextpnr | IOB 8 / 66, LUT4 1,281 / 20,736, ALU 364 / 15,552, DFF 572 / 15,552, **BSRAM 1 / 46**, rPLL 1 / 2 |
| estimated maximum frequency at 60 MHz | 126.23 MHz (PASS at 60.00 MHz) |
| size of `top.fs` | 7,261,512 bytes |

The 2,048 bytes of memory became one block RAM. LUTs are about 6 % of the 20K.

### Building it with the Tang Nano 9K

<details><summary>Pin table, top level, constraints and synthesis results for the 9K</summary>

On the 9K (8-2) the 9K board of 16-3 (Fig. 4 and Fig. 5 of 16-3) is used as it is, and `eth_reply.v` does not change by a single line. Only the pin numbers differ.

| Signal | 20K pin (header number) | 9K pin (header number) |
| --- | --- | --- |
| `rxd` | IO41 (35) | IO49 (29) |
| `tx_busy` | IO42 (36) | IO48 (30) |
| `tx_p`, `tx_m` | IO71, IO72 (23, 24) | IO32, IO31 (27, 28) |
| `uart_txd` (board USB serial) | 69 | 17 |
| `clk` (27 MHz on the board) | 4 | 52 |
| `led_lock_n`, `led_reply_n` (board LEDs) | 15, 16 | 10, 11 |

The 9K top level is `top_reply` (in `sim/05-arp-ping.v`), with the constraints in `sim/05-arp-ping.cst`. Run synthesis and place-and-route with the device names changed (as in the 9K subsection of 16-3).
**Add `--seed 19` to nextpnr.** On the 9K there is no margin at 60 MHz, and without it the result is 59.00 MHz, a FAIL.

| What it looks at | Result |
| --- | --- |
| resources used by nextpnr | IOB 8 / 71, LUT4 1,281 / 8,640, ALU 364 / 6,480, DFF 572 / 6,480, **BSRAM 1 / 26**, rPLL 1 / 2 |
| estimated maximum frequency at 60 MHz | 69.27 MHz (`--seed 19`, PASS at 60.00 MHz) |

With `--seed` 1 to 24 the result was 59.24 to 69.27 MHz: 21 PASS and 3 FAIL. If you change the Verilog, choose the seed again.

LUTs are about 15 % of the 9K. For the expected values, read the pin and LED numbers from the table above.

</details>

## Run it

Connect the PC to the same router and run `ping`. Use the IP address set in `MY_IP`.

```bash
# bash on a Linux PC (WSL2 does not reach the LAN directly with its default NAT)
ping -c 4 192.168.1.251
ip neigh show 192.168.1.251
```

## Values to check

Calculated values and tool values. Not measured on hardware.

| What | Value | Basis |
| --- | --- | --- |
| result of `ping` | 4 sent, 4 returned. Time expected to be under 1 ms | 148 µs on the wire. The rest is time inside the PC and router |
| `ip neigh` table | `192.168.1.251 … lladdr 02:00:00:00:00:02` | ARP reply |
| lines on the 16-4 terminal | one line `T=0806` (ARP), then `T=0800` (ping) once a second | `eth_hdr` |
| board LED (number 16) | toggles each time a reply is sent | `replied` |
| end of receive to start of send | 10.05 µs (at least 9.6 µs) | 603 clocks in the testbench |
| resources used by nextpnr | LUT4 1,281, DFF 572, BSRAM 1 | place-and-route output |

## When no reply comes

1. **Do lines appear on the 16-4 terminal?** — If no `T=0806` line appears, the ARP request is not arriving (go back to 16-3 and 16-4)
2. **`T=0806` appears but the LED does not change** — the IP being asked for differs from `MY_IP`. Check the LAN range of the PC and router (192.168.1.x or 192.168.0.x)
3. **The LED changes but the MAC does not appear in `ip neigh`** — the reply is not reaching the PC. Check with the same steps as "when it does not arrive" in send (16-2)
4. **ARP works but `ping` gets no reply** — large data such as `ping -s 1472`, or IP with options, falls outside the table for telling frames apart. Try the default size first
5. **Replies sometimes missing** — the circuit sends even while the other side is sending (it does not watch for collisions). The router assumes half duplex, so overlapping frames are dropped (16-7)

## Verification by simulation (including items out of scope)

The files of the main text and of the 9K subsection were run with Verilator 5.053, Python 3 (`zlib`), Yosys 0.70+16, nextpnr-himbaechel 0.11.1-179 and gowin_pack (Apicula 0.37.dev29).
The files are `sim/05-arp-ping-eth-reply.v`, `sim/05-arp-ping-tb.v` and `sim/05-arp-ping-frames.py`,
for the 20K `sim/05-arp-ping-20k.v` and `sim/05-arp-ping-20k.cst` (the PLL is `sim/01-link-pulse-pll60-20k.v`), and for the 9K `sim/05-arp-ping.v` and `sim/05-arp-ping.cst`.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`eth_reply.v`, `-Wall`) | 0 warnings | 0 (`-Wno-DECLFILENAME`) | Agrees |
| ARP asking for another IP | no answer | 2 replies (for 3 sent) | Agrees |
| ARP reply | same as the 60 bytes built from scratch | same. FCS `dc76a636` also matches `zlib.crc32` | Agrees |
| echo reply | same as the 74 bytes built from scratch | same. FCS `74f95e78` also matches | Agrees |
| IP and ICMP checksums | 0 when re-added | both 0 | Agrees |
| end of receive to start of send | 10.05 µs | 603 clocks | Agrees |
| 20K resources used by nextpnr (`GW2AR-LV18QN88C8/I7`) | IOB 8, LUT4 1,281, ALU 364, DFF 572, BSRAM 1, rPLL 1 / 2 | same | Agrees |
| 20K maximum frequency at 60 MHz | 126.23 MHz | 126.23 MHz (PASS at 60.00 MHz) | Agrees |
| 20K `top.fs` | 7,261,512 bytes | same | Agrees |
| 9K resources used by nextpnr | IOB 8, LUT4 1,281, ALU 364, DFF 572, BSRAM 1 | same | Agrees |
| 9K maximum frequency at 60 MHz | 69.27 MHz (`--seed 19`) | same (PASS at 60.00 MHz); 59.00 MHz (FAIL) with no `--seed` | Agrees |

Not checked: that `ping` from a PC gets through, the `ping` time, and behavior through the router (needs hardware).
The test frames were made in Python; small differences in the ARP and ICMP that a real PC sends (IP options, VLAN tags) were not tried.

## Results on hardware

On 2026-12-17 the automatic hardware test ([`tests/fpga-hw/`](../../../tests/fpga-hw/README.md) (in Japanese), `npm run fpga:hw -- 16-5`) was run on a Tang Nano 20K.
No outside circuit was connected. An `RXD` waveform made on the PC was played inside the FPGA at 60 MHz, TX+ and TX− were recorded for 16,384 clocks, and the PC decoded them.

| Input | Reply from the hardware | End of receive to start of reply |
| --- | --- | --- |
| a `ping` with a broken FCS, then a `ping` whose checksum overflows | a correct echo reply, to the second only | 602 clocks (10.03 µs) |
| an ARP for another IP, then an ARP for its own IP | a correct ARP reply, to the second only | 602 clocks |
| a `ping` to another MAC, then the same `ping` as in the simulation above | a correct echo reply, to the second only | 602 clocks |
| the same `ping` as in the simulation above, partner's clock 1 % fast | a correct echo reply | 602 clocks |
| the same `ping`, partner's clock 1 % slow | a correct echo reply | 603 clocks |

- The replies, including the FCS, do not differ by a single byte from the ones built from scratch in Python. The high and low levels of the TX+, TX− and `tx_busy` pins (71, 72 and 42) read back into the FPGA also matched the simulation
- The "`ping` whose checksum overflows" is one that exceeds 16 bits when `0x0800` is added. **A circuit that does not add the overflowed 1 back passes with the `ping` of the simulation above.** It failed only after this `ping` was added

### A partner on another crystal, sending without a break

The test above played the partner's waveform at the same 60 MHz as the circuit. A real PC or router runs on another crystal, so `RXD` changes at times unrelated to the circuit's clock.
So a "partner" running on the MS5351, the clock generator IC on the board ([15-9](../15-tang-nano/09-ms5351-clock.md)), was built inside the FPGA, and it kept sending a `ping` every 160 µs
(`npm run fpga:hw -- 16-5-clk`, 2026-12-17). One in four is a `ping` with a broken FCS, and the right thing is not to answer it. Every clock of every reply was compared with the expected value and counted.
The last column is the result of **a receiver broken so that it uses `rxd` as it is, without taking it in through the `sync` flip-flops**; these numbers change a little from run to run.

| Partner's clock | Good `ping`s sent (20 s) | Circuit of the text: missing or wrong replies | Broken receiver: missing replies |
| --- | --- | --- | --- |
| 60 MHz | 93,750 | 0 | 14,632 (16 %) |
| 100 ppm slow | 93,740 | 0 | 47,022 (50 %) |
| 100 ppm fast | 93,759 | 0 | 44,412 (47 %) |
| 1 % slow | 92,813 | 0 | all (no correct reply) |
| 1 % fast | 94,687 | 0 | all (no correct reply) |

- The time from the end of receive to the start of the reply was 599 to 603 clocks and moved with the phase. All of them are longer than 9.6 µs (576 clocks)
- Even when "60 MHz" was requested, the two crystals were 5 ppm (300 clocks per second) apart. The phase keeps moving without changing the requested frequency
- **The broken receiver did not lose a single reply in simulation, and it also passed the hardware test above with the partner on the same 60 MHz.** It failed only with the partner on another crystal.
  When `rxd` is used directly, the many flip-flops of `gap` and `shift` take in its value at slightly different times, so one flip-flop sees "changed" and another sees "not yet". This is why it goes through the `sync` flip-flops (9-6)

- **Not checked:** the `rxd` pin (41) and the 74HC14, the pin voltages, the line and the router. The partner is also inside the FPGA, so the shift of the edges (jitter) when the line distorts the waveform was not tried.
  How the kinds of tests differ is in the [side note to 8-4](../08-fpga-board/04-test-levels/README.md)

## Sources

Original work.

See also: [RFC 826 (An Ethernet Address Resolution Protocol)](https://www.rfc-editor.org/rfc/rfc826) (layout of the ARP frame and how to answer a request),
[RFC 792 (Internet Control Message Protocol)](https://www.rfc-editor.org/rfc/rfc792) (echo request and reply, types 8 and 0, checksum),
[RFC 1624 (Computation of the Internet Checksum via Incremental Update)](https://www.rfc-editor.org/rfc/rfc1624) (correcting a checksum without re-adding),
[cheap_ethernet on OpenCores](https://opencores.org/projects/cheap_ethernet) (a prior example of answering ARP, ICMP and UDP from FPGA pins)
