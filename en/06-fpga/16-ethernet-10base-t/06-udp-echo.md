---
book: fpga
chapter: 16
id: 16-6
title: UDP echo — sending a received datagram back unchanged
tier: 300
source: 自作
board: PF
device: FPGA
ja: 6637b6a365779d9b3fc007165d492e20ec985d89
---

# 16-6 UDP echo — sending a received datagram back unchanged

> [!WARNING]
> **This exercise has not been built on hardware.** The UDP part was added to the circuit of 16-5 and run in Verilator. A transmitter playing the PC sent UDP, and
> Python decoded the frames that came back and compared them with replies, FCS and checksums built from scratch (they matched up to the largest frame, with 1,472 bytes of data).
> Synthesis, place-and-route and bitstream generation went through on a local PC. Programming the board and checking that characters come back to `nc` on a PC have not been done.

The board is the one from [16-3](03-rx-manchester.md), unchanged. The schematic and wiring diagram are Fig. 1 and Fig. 2 of 16-3 and are not repeated here (only Verilog is added).
No oscilloscope or Logic figures either. What you look at is the characters that come back to the PC's terminal; the shape on the wire is the same as in 16-5.

## Aim

Make characters sent from the PC over UDP come straight back. This is the first form in which **your own program and the FPGA exchange data over the network**.

```bash
# bash on a Linux PC (WSL2 does not reach the LAN directly with its default NAT)
nc -u 192.168.1.251 1234
```

Type this and enter characters, and the same characters come back. Only two places are added to `eth_reply` of 16-5, and not a single addition is added.

## Two places to add

Telling frames apart (one column added to the table of 16-5):

| What it looks at | UDP |
| --- | --- |
| destination MAC (0–5), EtherType (12–13), IPv4 (14), own IP (30–33) | same as ping |
| type (23) | `11` (UDP; ping is `01`) |
| destination port (36–37) | own port (1234 = `04d2`) |

Rewriting:

| Byte | Content | In the reply |
| --- | --- | --- |
| 0–11 | destination MAC, source MAC | swapped as in 16-5 |
| 26–33 | IP source and destination | swapped as for ping in 16-5 |
| 34–35 | source port | bytes 36–37 of the incoming frame |
| 36–37 | destination port | bytes 34–35 of the incoming frame |
| 38–41 | UDP length and checksum | **unchanged** |
| 42– | data | unchanged |

### The UDP checksum need not change either

The UDP checksum is made from a sum that adds, besides the UDP header and data, **the IP source and destination addresses** (called the pseudo-header).
In the reply the IP source and destination and the source and destination ports are swapped, but each of these only "changes the order of addition"; the set of numbers added is the same.
For the same reason as in 16-5, the checksum does not change by a single bit.

| Checksum | Treatment in the reply | Reason |
| --- | --- | --- |
| IP header | unchanged | only the source and destination are swapped |
| ICMP (16-5) | add `0x0800` | the type changes from 8 to 0 |
| UDP | unchanged | only the addresses and ports are swapped |

"Sending a received datagram back unchanged" can be the title because it really works **unchanged**.

## Verilog

Only the parts of `eth_reply.v` changed from 16-5 are shown (the full text is `sim/06-udp-echo-eth-reply.v`).

```verilog
    parameter [15:0] UDP_PORT = 16'd1234,
    localparam K_ARP = 2'd0, K_PING = 2'd1, K_UDP = 2'd2;      // there are now three kinds of reply
    reg        udp_ok;           // so far, shaped like UDP addressed to own UDP_PORT
```

```verilog
                            // Receive side: byte 23 splits ICMP from UDP, bytes 36-37 hold the destination port
                            11'd23: begin
                                if (rx_data != 8'h01) ping_ok <= 1'b0;          // ICMP
                                if (rx_data != 8'h11) udp_ok  <= 1'b0;          // UDP
                            end
                            11'd36: begin cksum[15:8] <= rx_data; if (rx_data != UDP_PORT[15:8]) udp_ok <= 1'b0; end
                            11'd37: begin cksum[7:0]  <= rx_data; if (rx_data != UDP_PORT[7:0])  udp_ok <= 1'b0; end
```

```verilog
            // Send side: swapping IP source and destination (26-33) is shared with ping. Beyond that it splits
            end else begin                                                              // K_UDP
                if (rd_idx == 11'd34 || rd_idx == 11'd35)      addr = rd_idx + 11'd2;   // source port <- received destination port
                else if (rd_idx == 11'd36 || rd_idx == 11'd37) addr = rd_idx - 11'd2;   // destination port <- received source port
            end
```

- Bytes 36–37 are the checksum for ICMP and the destination port for UDP. The same bytes are read two ways, and only the kind decided at byte 23 survives
- The UDP rewrite only shifts the memory read address by 2. Not a single fixed value (`fixed`) is added
- The top level and constraint file stay as in 16-5 (`sim/05-arp-ping-20k.v` `sim/05-arp-ping-20k.cst`; for the 9K `sim/05-arp-ping.v` `sim/05-arp-ping.cst`). Only `eth_reply.v` is replaced

## Simulation

The testbench (`sim/06-udp-echo-tb.v`) is built like the one in 16-5; the PC's stand-in sends 5 frames.

| No. | What the PC sends | The circuit's reply |
| --- | --- | --- |
| 1 | ARP asking for 192.168.1.251 | ARP reply |
| 2 | ping (74 bytes) | echo reply |
| 3 | UDP to port 9999 | none |
| 4 | UDP to port 1234 (27 bytes of data, 69 bytes in all) | UDP with the same data |
| 5 | UDP to port 1234 (1,472 bytes of data, 1,514 bytes in all) | UDP with the same data |

The fifth is the largest length that fits in one frame. As in 16-5, the expected replies are built from scratch, and the UDP checksum is re-added from the pseudo-header too.

```bash
# bash on WSL2
python3 -I 05-arp-ping-frames.py gen .
verilator --binary --timing --top-module tb_reply tb.v eth_tx.v eth_rx.v eth_reply.v
./obj_dir/Vtb_reply
python3 -I 05-arp-ping-frames.py check dump.txt arp ping udp udpbig
```

```text
reply started: 603 clocks after the end of the PC's frame, length 69 bytes
reply started: 603 clocks after the end of the PC's frame, length 1514 bytes
replies: 4
--- udp reply
match  preamble and SFD: 55555555555555d5
match  content 69 bytes (vs. reply built from scratch): 0200000000100200…
match  FCS (vs. zlib.crc32): 6526e8ed
match  IP header checksum (0 when re-added): 0
match  UDP checksum (0 when re-added with the pseudo-header): 0
--- udpbig reply
match  preamble and SFD: 55555555555555d5
match  content 1514 bytes (vs. reply built from scratch): 0200000000100200…
match  FCS (vs. zlib.crc32): ffd8149b
match  IP header checksum (0 when re-added): 0
match  UDP checksum (0 when re-added with the pseudo-header): 0
```

(The ARP and ping parts are the same as in 16-5 and are left out.) UDP to port 9999 got no answer, so there were four replies.

## Synthesis, place-and-route and the size so far

The procedure is the same as 16-5. Programming has not been done.

| What it looks at | Result |
| --- | --- |
| resources used by nextpnr | IOB 8 / 66, LUT4 1,351 / 20,736, ALU 364 / 15,552, DFF 574 / 15,552, BSRAM 1 / 46, rPLL 1 / 2 |
| estimated maximum frequency at 60 MHz | 126.29 MHz (PASS at 60.00 MHz) |
| size of `top.fs` | 7,261,512 bytes |

On the Tang Nano 9K (with the 9K top level and constraints of 16-5) the LUT4, ALU, DFF and BSRAM counts are the same, and the estimated maximum frequency is 66.00 MHz with `--seed 20` (PASS at 60.00 MHz).
**On the 9K, add `--seed 20` to nextpnr.** Without it the result is 59.34 MHz, a FAIL. With `--seed` 1 to 24 it was 52.40 to 66.00 MHz and only 10 runs were PASS. If you want margin, build it on the 20K.

The sizes of the circuits added in this chapter (Tang Nano 20K, nextpnr figures; the 9K gave the same numbers):

| Exercise | What was added | LUT4 | DFF | BSRAM |
| --- | --- | --- | --- | --- |
| 16-1 | link pulses | 82 | 30 | 0 |
| 16-2 | frame transmission (Manchester, CRC) | 367 | 126 | 0 |
| 16-3 | reception (Manchester decoding) | 427 | 144 | 0 |
| 16-4 | destination and CRC check, UART display | 900 | 477 | 0 |
| 16-5 | ARP and ping replies | 1,281 | 572 | 1 |
| 16-6 | UDP echo | 1,351 | 574 | 1 |

- **With ARP, ping and UDP echo in, it is 6.5 % of the 20K's LUTs** (16 % on the 9K). Adding UDP took about 70 LUTs
- The largest part is the display of 16-4 (making hex characters and sending them over UART). The part shown to people eats more circuit than the communication itself
- 16-2 through 16-4 contain the "fixed UDP once a second" and its 60-byte table; from 16-5 on it is removed

## Run it

Connect the PC to the same router. Run `nc` in one terminal, type characters and press Enter.

```bash
# bash on a Linux PC (WSL2 does not reach the LAN directly with its default NAT)
nc -u 192.168.1.251 1234
hello
hello
```

The second `hello` is the characters that came back from the FPGA. In Wireshark (`udp.port == 1234`) the outgoing and returning datagrams appear side by side.

## UDP can be dropped

This circuit drops a datagram in the cases below. In UDP **nobody resends a dropped datagram**; if you need resending or guaranteed order, build it in an upper layer (TCP or a procedure of your own).

| When | Why |
| --- | --- |
| the next frame arrives while a reply is being sent | memory holds one frame. While sending, the next is not received (`S_SEND` of 16-5) |
| our sending and the other side's sending overlap | the router treats this side as half duplex. The circuit does not watch for collisions, so overlapping frames are corrupted (16-7) |
| data longer than 1,472 bytes | the PC sends it split into IP fragments. The circuit does not reassemble fragments |
| even 1 bit corrupted on the wire | the CRC does not match and the frame is silently discarded (16-4) |

For example, if 1,472-byte data is sent continuously with no gap, receiving takes 1.2 ms and replying takes 1.2 ms, so what arrives during a reply is dropped (calculated, not measured).

## Values to check

Calculated values and tool values. Not measured on hardware.

| What | Value | Basis |
| --- | --- | --- |
| characters returned to `nc` | same as the line typed | frame 4 of the testbench |
| port answered | only 1234. Nothing is returned for other ports | frame 3 of the testbench |
| data sent at one time | up to 1,472 bytes | frame 5 of the testbench (a 1,514-byte frame) |
| time to return the largest frame | 1.22 ms (1,526 bytes × 0.8 µs) | preamble 8 + 1,514 + FCS 4 bytes |
| board LED (number 16) | toggles each time a reply is sent | `replied` |
| resources used by nextpnr | LUT4 1,351 (6.5 % of the 20K), BSRAM 1 | place-and-route output |

## When no reply comes

1. **Does `ping` get through?** — If not, go back to 16-5. UDP needs ARP first just the same
2. **Does the port match?** — `UDP_PORT` and the number given to `nc`. Look at the destination port in Wireshark
3. **The PC's firewall** — if the outgoing datagram goes out and the return arrives but nothing appears in `nc`, the PC is dropping the return
4. **Only long lines get no reply** — beyond 1,472 bytes they are fragmented

## Verification by simulation (including items out of scope)

Run with Verilator 5.053, Python 3 (`zlib`), Yosys 0.70+16, nextpnr-himbaechel 0.11.1-179 and gowin_pack (Apicula 0.37.dev29).
The files are `sim/06-udp-echo-eth-reply.v` and `sim/06-udp-echo-tb.v` (the frame-making tool is `sim/05-arp-ping-frames.py` of 16-5, and the top level and constraint file are also those of 16-5; for the 20K the ones with `-20k`).

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| lint (`eth_reply.v`, `-Wall`) | 0 warnings | 0 (`-Wno-DECLFILENAME`) | Agrees |
| ARP and ping replies (same as 16-5) | same as the replies built from scratch | same (FCS `dc76a636`, `74f95e78`) | Agrees |
| UDP to port 9999 | no answer | 4 replies (for 5 sent) | Agrees |
| UDP reply (69 bytes) | same as the reply built from scratch | same. FCS `6526e8ed` also matches `zlib.crc32` | Agrees |
| UDP reply (1,514 bytes) | same | same. FCS `ffd8149b` also matches | Agrees |
| IP and UDP checksums | 0 when re-added | 0 for both frames | Agrees |
| 20K resources used by nextpnr (`GW2AR-LV18QN88C8/I7`) | IOB 8, LUT4 1,351, ALU 364, DFF 574, BSRAM 1, rPLL 1 / 2 | same | Agrees |
| 20K maximum frequency at 60 MHz | 126.29 MHz | 126.29 MHz (PASS at 60.00 MHz) | Agrees |
| 20K `top.fs` | 7,261,512 bytes | same | Agrees |
| 9K resources used by nextpnr | IOB 8, LUT4 1,351, ALU 364, DFF 574, BSRAM 1 | same | Agrees |
| 9K maximum frequency at 60 MHz | 66.00 MHz (`--seed 20`) | same (PASS at 60.00 MHz); 59.34 MHz (FAIL) with no `--seed` | Agrees |
| table of sizes so far | 6 rows | same as the 20K place-and-route figures of each of 16-1 to 16-5 (also the same as the 9K figures) | Agrees |

Not checked: that characters come back to `nc` on a PC, the rate of drops when sending continuously, and behavior through the router (needs hardware).

## Sources

Original work.

See also: [RFC 768 (User Datagram Protocol)](https://www.rfc-editor.org/rfc/rfc768) (the UDP header and the checksum including the pseudo-header),
[RFC 791 (Internet Protocol)](https://www.rfc-editor.org/rfc/rfc791) (the IP header and fragments),
[cheap_ethernet on OpenCores](https://opencores.org/projects/cheap_ethernet) (a prior example of answering UDP from FPGA pins)
