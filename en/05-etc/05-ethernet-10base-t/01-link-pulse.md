---
book: etc
chapter: 5
id: 5-1
title: Seeing the link pulses — the 10BASE-T pairs of a retired router on the oscilloscope
tier: 300
source: 自作 (数値は IEEE 802.3 の Clause 14 と Clause 28)
board: —
ja: 4f1d553e1c3e3715e476aeb292c824b9d1559d56
---

# 5-1 Seeing the link pulses — the 10BASE-T pairs of a retired router on the oscilloscope

> [!WARNING]
> **This project (chapter 5, ethernet-10base-t) has not been measured on hardware yet.** The waveform figures and the numbers were calculated from the values of the standard (IEEE 802.3), and whether they look the same with your router and PC has not been checked. Once measured, put the WaveForms CSV beside the exercise and overlay it with `data:`.

What this exercise builds is only a "peephole" for touching the line between the router and the PC; there is no circuit. There are 2 ways to make it: strip the jacket in the middle of a short LAN cable (method A, no board), or build it on a perfboard with 2 Akizuki LAN connector DIP kits (method B). The board figure for method B is in "How to connect".

## Aim of this chapter

A network is "voltage flowing in a cable", continuous with circuits. In this chapter, with the LAN port of a retired router as the partner,
10 Mb/s Ethernet (10BASE-T) is sent and received with discrete parts and a Raspberry Pi Pico 2, and in 6 exercises
it is built up to answering a `ping` from a PC.

| Exercise | What it does | What is built |
| --- | --- | --- |
| 5-1 (this one) | put the oscilloscope on the pairs between the router and the PC, and see the waveforms of link pulses and frames | the peephole (stripped cable or DIP kit) |
| 5-2 | send link pulses and frames with only the PIO of the Pico 2 and resistors, and make the router link | transmitter circuit |
| 5-3 | turn the differential signal back into 3.3 V logic with a 100 Ω termination and a 74HC14, and read it with a logic analyzer | receiver circuit |
| 5-4 | decode the Manchester code with PIO, and print the MAC and IP headers to USB serial | receiving program |
| 5-5 | answer ARP and ping. Measure the time to the reply on the oscilloscope | minimal IP handling |
| 5-6 | swap in an RJ45 with a built-in transformer for isolation, and compare the waveforms | pulse transformer |

10BASE-T is chosen because its signal goes up to 10 MHz and fits the oscilloscope of this textbook (Analog Discovery 3), and
it is the last generation of Ethernet that a microcontroller's PIO can make. 100BASE-TX is 125 MHz
MLT-3, beyond the range of this textbook on both counts.

This exercise **builds nothing**. It touches the signals that the router and PC put out, and first looks at what you will make yourself from the next exercise on
(the 100 ns pulse, the 5 MHz preamble, the length of a frame).

## The 10BASE-T signal

| Item | Value |
| --- | --- |
| Speed | 10 Mb/s (1 bit is 100 ns) |
| Code | Manchester. The voltage always changes at the center of each bit. 1 is low→high, 0 is high→low |
| Line | 2 twisted pairs (separate pairs for sending and receiving). Characteristic impedance 100 Ω |
| Amplitude | 2.2–2.8 V<sub>p</sub> differential (into a 100 Ω load) |
| Isolation | a pulse transformer at each end. The pairs float in DC |
| Link pulse | when there is nothing to send, a positive pulse 100 ns wide every 16 ms (tells the partner "the line is connected") |
| Pins | a terminal (PC, MDI) sends on 1, 2 and receives on 3, 6. The LAN port of a hub or router (MDI-X) is the reverse: it sends on 3, 6 and receives on 1, 2 |

Manchester code embeds the clock in the data. The receiver can recover the clock from the transition at the center of each bit,
so no separate clock line is needed. In exchange, the transitions on the line come at
twice the bit rate (at most 20 M per second).

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/05-ethernet-10base-t/logic/01-link-pulse.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 1 Manchester — 1 rises mid-bit, 0 falls
device: generic
time: 100ns/div
signals:
  BIT:  clock 10MHz
  DATA: pattern 1010101011 bit 100ns
  TX:   pattern 01100110011001100101 bit 50ns
cursors: [850ns, 950ns]
```

</details>

Fig. 1 is a figure explaining the code, not an instrument screen (BIT is 10 MHz marking the bit boundaries, DATA is the bits sent,
and TX is the high/low of the voltage on the line). The `1010101011` of DATA is the end of the preamble and the end of the SFD (described below):
during `…1010` TX is a 5 MHz square wave, and at the last `11` the spacing of the transitions closes to 50 ns.
The cursors are at the centers of the 2 bits of the last `11` (X1 850 ns, X2 950 ns, ΔX (delta) = 100 ns = 1 bit).
On the real line, high is +2.5 V and low is −2.5 V of differential voltage.

Before a frame come the preamble (`10101010` × 7 bytes = 56 bits,
5.6 µs), for the receiver to lock its clock, and the SFD (Start Frame Delimiter, `10101011`, 0.8 µs).

## What you need

| Item | Qty | Note |
| --- | --- | --- |
| A retired router | 1 | one whose LAN ports are 10/100 Mb/s (support 10BASE-T). The WAN port is not used |
| PC | 1 | wired LAN, with a NIC whose speed can be fixed at 10 Mb/s (below) |
| LAN cable (straight) | 2 | short ones (about 1 m). Any category of 5 or above. Method A uses one more short one (about 30 cm) whose middle is stripped |
| Akizuki LAN connector DIP kit (105404) | 2 for method B | below. 1 is also used from 5-2 on in this chapter |
| Analog Discovery 3 | 1 | **BNC adapter board** and BNC probes (below) |

### The part used: the Akizuki LAN connector DIP kit

This chapter mounts the RJ45 jack on a **LAN connector DIP kit** ([Akizuki Denshi 105404 (in Japanese)](https://akizukidenshi.com/catalog/g/g105404/), part number AE-RJ-45-LAN-DIP-A-KIT, 200 yen).
It brings the 8 pins out in one row at 2.54 mm pitch, so it plugs straight into a perfboard or breadboard.

| Item | Details (from the product page and datasheet) |
| --- | --- |
| Contents | 1 adapter board, 1 RJ45 LAN connector, 1 thin 1×10 pin header (only 8 pins are used; it can be cut) |
| Adapter board size | 25.36 × 15 mm. The pin header holes are one row at 2.54 mm pitch |
| Standard | 10/100 Base-T. No pulse transformer inside (the bare signal comes out) |
| Soldering | assembled by soldering the connector and the pin header to the adapter board |
| Mail order | at most 2 sets per order. It was shown as low in stock (checked on the product page in 2026-10) |

Once assembled, **check the correspondence between the 8 header pins and the 8 jack pins by continuity with a multimeter**. Plug in a straight cable and
check continuity between each pin of the plug at the other end of the cable (latch down, numbered 1–8 from the left) and each header pin.
The datasheet ([AE-RJ-45-LAN-DIP-A.pdf (in Japanese)](https://akizukidenshi.com/goodsaffix/AE-RJ-45-LAN-DIP-A.pdf)) only shows the board pattern; the pin numbers are not written.
This chapter draws header pins 1–8 as corresponding one-to-one to jack pins 1–8. If they differ, reinterpret the pins in the figures.
In the product photo, the jack sits on the kit's board, and the 2.54 mm header (CN2) comes out in one row along one edge of the board.
On the perfboard, stand the header 7 columns in from the edge and insert it with the kit's board facing the edge. The kit's board fits inside the edge,
and the mouth of the jack faces the edge (easy to plug the cable in).
The row on the opposite side at 1.27 mm pitch (CN1) is not used.

The [modular jack DIP kit with built-in pulse transformer (109374) (in Japanese)](https://akizukidenshi.com/catalog/g/g109374/) used in 5-6 is introduced in that exercise.

The LAN side of the router forms one network across the router's switch, PC included. The router's DHCP
gives the PC an address, so no setup is needed. Sending a `ping` from the PC to the router's address (often 192.168.0.1 or 192.168.1.1)
puts frames on the cable.

## How to connect

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/05-ethernet-10base-t/plantuml/01-link-pulse.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
left to right direction
rectangle "PC\n(NIC fixed at 10 Mb/s)" as PC
rectangle "Peephole\n(method A: stripped cable\nmethod B: board with 2 DIP kits)" as BO
rectangle "Router LAN port\n(10/100, MDI-X)" as RT
rectangle "Analog Discovery 3\nScope (differential input)" as AD
PC -- BO : straight
BO -- RT : straight
BO .. AD : pins 3, 6 to 1+ 1-\npins 1, 2 to 2+ 2-
@enduml
```

</details>

Put the peephole between the PC and the router, and put ch1 of the oscilloscope on the pair from the router to the PC (pins 3, 6) and ch2 on the pair from the PC to the router
(pins 1, 2). These 4 wires are the only ones 10BASE-T and 100BASE-TX use (pins 4, 5, 7 and 8 are not used).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/05-ethernet-10base-t/circuit/01-link-pulse.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Scope on the 2 pairs of 10BASE-T (via the peephole)
parts:
  J1:
    type: device
    at: 1,3
    label: Router
    pins: [RX+, RX-, TX+, TX-]
    turn: mirror
  J2:
    type: device
    at: 11,3
    label: PC
    pins: [TX+, TX-, RX+, RX-]
  SC:
    type: device
    at: 6.5,7
    label: AD3
    pins: [1+, 1-, 2+, 2-]
    turn: r90
wires:
  - J1.RX+ -- 6.38,2.75 -- J2.TX+
  - J1.RX- -- 6.13,3 -- J2.TX-
  - J1.TX+ -- 6.88,3.25 -- J2.RX+
  - J1.TX- -- 6.63,3.5 -- J2.RX-
  - SC.1+ |- 6.88,3.25
  - SC.1- |- 6.63,3.5
  - SC.2+ |- 6.38,2.75
  - SC.2- |- 6.13,3
notes:
  - box 4.5,2 8.5,4 ink
  - text 6.5,1.45 small: Peephole (method A cable, method B board)
  - text 1,2.3 small left: Pins 1, 2 (PC to router)
  - text 1,3.9 small left: Pins 3, 6 (router to PC)
```

</details>

### Method A: strip the middle of a short LAN cable (recommended)

No soldering is needed, and it takes a few minutes. It ruins one cable, so use a short one (about 30 cm) you can throw away.

1. In the middle of the cable, slit the outer jacket for only 20–30 mm with a cutter. So as **not to cut the insulation of the wires inside**, run the blade around shallowly and pull the jacket off
2. 4 twisted pairs come out. In a straight cable, the wire of the same color goes to the same pin number at both ends. Pins 3, 6 are one pair and pins 1, 2 another
3. The colors are set by the standard. In T568B (most cables), pins 1, 2 are the orange pair (white-orange, orange) and pins 3, 6 the green pair (white-green, green). In T568A the colors of these 2 pairs are swapped. **Do not trust the colors: count the numbers at the plug at the end of the cable, and pick the wires of the same colors**
4. Untwist the 4 wires (the 2 of the orange pair and the 2 of the green pair) only a little, and strip 3 mm of insulation. To avoid cutting the conductor, pick a wire stripper hole slightly larger than the wire
5. Solder a thin lead wire to each stripped spot, or clamp it with a mini clip. **Soldering is more reliable** and less likely to short when it touches another wire. Afterwards wrap it with insulating tape
6. Connect 1+ of the oscilloscope to the white-green or green wire (pin 3) and 1− to the other one (pin 6). Connect 2+ and 2− to the orange pair the same way

Keep the untwisted length within 1 cm. Untwisting a long length breaks the 100 Ω characteristic impedance and disturbs the waveform. At 10 Mb/s the effect is small, but
when comparing values measured from 5-2 on with 5-1, keep in mind that this disturbance is included.

### Method B: make a breakout board with 2 DIP kits

It can be used again and again, and there is no worry about shorts. But the 2 jacks face opposite ways, so **the 4 wires of pins 1, 2, 3 and 6 cross on the board**
(when the jacks are placed facing each other at the left and right edges of the board, the order of the pins is reversed top to bottom). The crossings are bridged with insulated wire.
Pins 4, 5, 7 and 8 are not used, so they are not carried across.

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/05-ethernet-10base-t/perfboard/01-link-pulse.svg)

<details><summary>Figure source (perf fence)</summary>

```perf
# Perfboard wiring diagram (tommie-fence perf fence)
title: Fig. 2b 2-DIP-kit breakout (7×5 cm landscape, part side)
board:
  size: 7x5cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
parts:
  J1: sip8 f16 r90 105404 blue
  J2: sip8 s9 r270 105404 blue
wires:
  # pin 1 (white): from f16 of J1 down column J to s9 of J2 (columns I and P carry the pin names, so no vertical wire there)
  - f16 -- j16 white
  - j16 -- j9 white
  - j9 -- s9 white
  # pin 2 (green): down column K to s10
  - f15 -- k15 green
  - k15 -- k10 green
  - k10 -- s10 green
  # pin 3 (yellow): down column L to row 12, down column O to row 11, to s11
  - f14 -- l14 yellow
  - l14 -- l12 yellow
  - l12 -- o12 yellow
  - o12 -- o11 yellow
  - o11 -- s11 yellow
  # pin 6 (blue): up column M to row 13, up column N to row 14, to s14
  - f11 -- m11 blue
  - m11 -- m13 blue
  - m13 -- n13 blue
  - n13 -- n14 blue
  - n14 -- s14 blue
notes:
  - mark o12 yellow
  - mark n13 blue
  - mark j9 white
  - mark k10 green
  - text l-1 black: Yellow dot (O12) is scope 1+ (pin 3), blue (N13) is 1- (pin 6)
  - text l-2 black: White dot (J9) is scope 2+ (pin 1), green (K10) is 2- (pin 2)
unused: [J1.P4, J1.P5, J1.P7, J1.P8, J2.P4, J2.P5, J2.P7, J2.P8]
```

</details>

- Lay the 7×5 cm perfboard (24 columns × 18 rows) landscape, and insert the 8 header pins of **J1 (router side) at rows 16–9 of column F and J2 (PC side) at rows 9–16 of column S**.
  J1 has pins 1–8 (P1–P8) from the top; J2 is turned 180°, so it has pins 1–8 from the bottom
- **Stand J2 (PC side) so that the edge of the kit's board lines up with the edge of the perfboard.** The kit's board extends about 14 mm (= 5.4 pitches) from the header row, so
  inserting the header 5 columns in from the edge (column S) puts the edge of the board at the board edge. Only the mouth of the jack sticks out about 1 mm past the edge, facing the edge.
  The kit of J2 occupies columns S–W. J1 (router side) stands 6 columns in from the edge (column F), with the edge of its board 1 column inside the edge. The kit of J1 occupies rows 8–17 of columns A–F.
  No wires run in either area (on the real part the jack sits there). The figure draws the kit's boards in blue and the perfboard in green to tell them apart
- 4 wires are carried across (white = pin 1, green = pin 2, yellow = pin 3, blue = pin 6). The 2 jacks have their pins in opposite order, so
  the 4 wires swap places between columns J and O. So that **no row or column is shared by 2 wires**, yellow runs along row 12 and blue along row 13.
  Columns I and P carry the pin names (P1–P8), so no vertical wire runs there.
  Where wires cross, they bridge with a semicircle (use insulated wire). Bare wires laid over each other short
- Put the oscilloscope on the 4 dots. Yellow is 1+ (pin 3, router to PC), blue 1− (pin 6), white 2+ (pin 1, PC to router), green 2− (pin 2).
  Clamp them with mini clips or solder thin wires on. Twist the 2 wires of each pair and keep them short
- The signal goes up to 10 MHz, within the range of a perfboard (10 MHz or below, short wiring). The wires carried across are about 5 cm, and
  put a single impedance discontinuity into the 100 Ω pair, but this does not affect the 100 ns bits of 10BASE-T
  (for 100BASE-TX and above this construction cannot be used)

## Setting the PC's NIC to 10 Mb/s

A modern NIC tries to connect at 1000BASE-T, so fix it at 10 Mb/s on the PC side. The LAN port of the router
drops to 10BASE-T to match its partner.

Linux (`ethtool`):

```bash
# bash on a Linux PC (WSL2 with its default NAT does not reach the LAN directly)
sudo ethtool -s enp3s0 advertise 0x002   # offer only 10BASE-T full duplex (0x001 for half duplex)
ethtool enp3s0 | grep -E 'Speed|Duplex'  # check that it shows Speed: 10Mb/s
sudo ethtool -s enp3s0 advertise 0x0ff   # to restore (note the original value with ethtool enp3s0 beforehand)
```

On Windows, open the NIC's "Advanced" settings in Device Manager and set "Speed & Duplex"
to "10 Mbps Full Duplex".

Narrowing with `advertise` keeps auto-negotiation (FLP, described below) and goes to 10 Mb/s, so
it connects in full duplex. Fixing it with `autoneg off` makes the PC send only link pulses (NLP), and the router
uses parallel detection to go to 10BASE-T **half duplex**. Half duplex is no problem for ping.

Some USB NICs cannot select 10 Mb/s. On a PC that cannot, use the Pico 2 transmitter circuit built in 5-2 as the partner.

## Signals you should see

Connecting the cables one by one, you see 3 stages.

### Stage 1: no link — FLP bursts

Connect only the peephole to the router; do not connect the PC yet. The router's LAN port looks for a partner and
sends **FLP (Fast Link Pulse) bursts** every 16 ms. One burst is 17–33 pulses 100 ns wide:
between the "clock pulses" every 125 µs, a "data pulse" (62.5 µs after the clock) appears
only where the bit to send is 1. 16 bits tell the partner "I can do 10/100 full and half duplex"
(auto-negotiation).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/05-ethernet-10base-t/scope/01-link-pulse-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 FLP burst — clock pulse every 125 µs (ch1 router)
time: 20us/div
trigger: ch1 rising 1.25V at -4div
ch1: pulse 8kHz 1.25V offset 1.25V duty 0.08%
cursors: [0, 125us]
measure: [vmax, period]
```

</details>

Fig. 3 draws only the clock pulses (the data pulses appear only where a bit is 1, 62.5 µs in the middle between 2 of them); ch1 is the pair from the router.
At 500 µs/div on the time axis one burst (about 2 ms) fits, and at 20 ms/div the repetition of bursts every 16 ms
shows. But in both cases the spacing of the samples on one screen becomes coarser than 100 ns, so
set Filter to **MinMax** in the channel settings of the WaveForms Scope (to catch pulses that decimation would drop).

### Stage 2: the link is up — NLP

Set the PC to 10 Mb/s and then connect it. When both exchange FLPs and agree on 10BASE-T full duplex, the LED of the router's
port lights. After the agreement the FLPs stop, and while there is nothing to send, **NLPs (Normal Link Pulses)** are sent
every 16 ms (8–24 ms). An NLP is a single positive pulse 100 ns wide, the same shape as one pulse of an FLP.
They appear independently on both ch1 (the router's sending) and ch2 (the PC's sending).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/05-ethernet-10base-t/scope/01-link-pulse-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 4 One NLP — 100 ns wide, 2.5 V amplitude
time: 100ns/div
trigger: ch1 rising 1.25V at -3div
ch1: pulse 62.5Hz 1.25V offset 1.25V duty 0.000625%
cursors: [0, 100ns]
measure: [vmax, vmin]
```

</details>

The `pulse 62.5Hz` of Fig. 4 is the repetition every 16 ms, and only one pulse fits on one screen (1 µs).
A real pulse has rounded corners, and after the falling edge it swings slightly negative before returning to 0 V (the transformer's response).
The template of the standard allows a width of 60–200 ns and an amplitude of 2.2–2.8 V<sub>p</sub>.

### Stage 3: frames — preamble and Manchester

Send a `ping` from the PC to the router. The request frame appears on ch2 (the PC's sending), and a little later the reply frame on ch1 (the router's sending).
The start of a frame is the preamble, and the Manchester `1010…` looks like
a **5 MHz square wave** (±2.5 V).

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/05-ethernet-10base-t/scope/01-link-pulse-3.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 5 Preamble — Manchester 1010… is a 5 MHz square
time: 100ns/div
trigger: ch1 rising 0V
ch1: square 5MHz 2.5V
cursors: [0, 200ns]
measure: [vpp, freq]
```

</details>

After the preamble (from the last `11` of the SFD) the transition spacing mixes 50 ns and 100 ns according to the data,
and it no longer looks like a square wave. At the end of a frame the line stays on the positive side for 250 ns or more and then returns to 0 V
(TP_IDL, the start of idle). There are at least 9.6 µs (96 bits) before the next frame.

The length of a ping frame differs by OS. Linux `ping` has 56 bytes of data: ICMP 64 + IP 20 + Ethernet 14 +
FCS 4 = 102 bytes. On the line, the 8 bytes of preamble and SFD are added: 110 bytes = 880 bits = **88.0 µs**.
Windows has 32 bytes of data: 86 bytes = **68.8 µs**. At 10 µs/div on the time axis one frame fits in 9 divisions.

Even without a ping, the router sometimes sends broadcasts such as ARP queries and mDNS.
A frame on ch1 unrelated to the ping is one of these, and is a rehearsal for the signal the Pico 2 receives in the next exercise.

## Instrument settings

The instrument is the Scope of the Analog Discovery 3 (BNC adapter board). The signal goes up to 10 MHz, so a BNC adapter board with a bandwidth of 30 MHz or more
is enough. At 125 MS/s the sample spacing is 8 ns, so a 100 ns wide pulse is drawn with 12 points.

| Item | Setting |
| --- | --- |
| ch1 | 1+ to pin 3, 1− to pin 6 (the router's sending). 500 mV/div, 0 V 1 division from the bottom |
| ch2 | 2+ to pin 1, 2− to pin 2 (the PC's sending). Same as ch1 |
| Trigger | Normal, ch1 rising 1.25 V (catches both pulses and preamble). In stage 3, use ch2 to see the PC's sending |
| Time axis | Fig. 4 is 100 ns/div, Fig. 3 is 20 µs/div (the whole burst 500 µs/div), Fig. 5 is 100 ns/div, one frame 10 µs/div |
| Filter | MinMax on time axes slower than 500 µs/div (so thin pulses are not dropped by decimation) |

## Values to check

| What | Value | Basis |
| --- | --- | --- |
| NLP width (ΔX of Fig. 4) | 100 ns (template 60–200 ns) | IEEE 802.3 14.3.1.2.1 |
| NLP interval | 16 ms (8–24 ms) | ibid. 14.2.1.1 |
| Pulse height (Vmax of Fig. 4) | 2.5 V (2.2–2.8 V) | ibid. 14.3.1.2.1 (100 Ω load) |
| FLP clock pulse interval (ΔX of Fig. 3) | 125 µs (±14 µs). The data pulse comes 62.5 µs after it | ibid. 28.2.1.1.2 |
| One FLP burst | 17–33 pulses, about 2 ms. Every 16 ms | ibid. 28.2.1.1.2 |
| Preamble frequency (Freq of Fig. 5) | 5 MHz (bit 100 ns, `1010…`). Vpp is 5 V | ibid. 7.2.3.2, 14.3.1.2.1 |
| Length of preamble and SFD | 8 bytes = 6.4 µs | ibid. 7.2.3.2, 7.2.3.3 |
| One ping frame (on the line) | Linux 88.0 µs / Windows 68.8 µs | the calculation above |
| Gap between frames | 9.6 µs or more (IFG) | ibid. 4.2.3.2.2 |

The numbers are the values of the standard; **measure to check whether they look the same** with your router and PC. The amplitude drops the longer the cable
(to about half at 100 m). The NLP interval takes a fixed value within 8–24 ms for each device.

## Verification with LTspice

This exercise only looks at the signals the router and PC put out; there is no circuit to calculate. It is outside the scope of SPICE. The numbers are
arithmetic from the IEEE 802.3 values and bit counts, and the table above gives the clause each comes from.

## Sources

- [IEEE 802.3-2022](https://ieeexplore.ieee.org/document/9844436) — Clause 14 (10BASE-T: 14.2.1.1 link pulse interval, 14.3.1.2.1 output amplitude and template), Clause 28 (Auto-Negotiation: 28.2.1.1.2 FLP burst timing), Clause 4 (4.2.3.2.2 IFG), Clause 7 (7.2.3.2 preamble, 7.2.3.3 SFD). Free to read through the IEEE GET Program
- [Ethernet over twisted pair (Wikipedia)](https://en.wikipedia.org/wiki/Ethernet_over_twisted_pair) — pin assignment (MDI and MDI-X) and an overview of link pulses
- [Akizuki Denshi LAN connector DIP kit (105404) (in Japanese)](https://akizukidenshi.com/catalog/g/g105404/) and [board drawing AE-RJ-45-LAN-DIP-A.pdf (in Japanese)](https://akizukidenshi.com/goodsaffix/AE-RJ-45-LAN-DIP-A.pdf) — specifications, size and price of the part
- [Autonegotiation (Wikipedia)](https://en.wikipedia.org/wiki/Autonegotiation) — structure of the FLP burst (17–33 pulses, 125 µs and 62.5 µs)
- [Manchester code (Wikipedia)](https://en.wikipedia.org/wiki/Manchester_code) — the direction of the code in IEEE 802.3 (1 is low→high)
