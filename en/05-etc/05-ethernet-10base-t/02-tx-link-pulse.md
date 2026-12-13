---
book: etc
chapter: 5
id: 5-2
title: Transmit — sending link pulses and frames with only the PIO of a Raspberry Pi Pico 2 and resistors, and making the router link
tier: 300
source: 回路と PIO の方式は kingyoPiyo の Pico-10BASE-T (MIT)。プログラムは書き直した
board: PF
ja: 39e4e86d1e60b5684dd10bcc84f5029791bd3e56
---

# 5-2 Transmit — sending link pulses and frames with only the PIO of a Raspberry Pi Pico 2 and resistors, and making the router link

> [!WARNING]
> **This project (chapter 5, ethernet-10base-t) has not been measured on hardware yet.** The circuit and numbers are calculated, and the program was only checked in a PC model (`npm run pico:test`). Whether the router links and whether UDP reaches the PC is for you to build and check.

It is built on a perfboard rather than a breadboard because the signal on the line is 10 MHz (Manchester transitions every 50 ns),
beyond the range of a breadboard (3 MHz). It fits the range of a perfboard (10 MHz or below, short wiring).
The power comes from the USB (5 V) of the Pico 2, and the circuit runs at 3.3 V.

## Aim

The signal the router was putting out in 5-1 is now sent by you. The PIO (programmable I/O) of the Pico 2 runs at 20 MHz, and
with just 2 GPIOs connected to an RJ45 through 2 resistors, it sends 10BASE-T **link pulses and UDP frames**.
It is a success if the LED of the router's LAN port lights (link) and a PC on the same LAN receives the UDP.
There is no receiver circuit, so nothing coming from the router is read (5-3, 5-4).

Manchester code is "1 bit = 2 symbols (50 ns)", so **what is sent is a binary sequence of 20 M symbols/s**.
The PIO runs one instruction (`out pins, 2`) at 20 MHz, and the CPU only has to turn each byte into a 4-byte symbol sequence
and push it into the FIFO. No pulse transformer is used (the reasons and why it can be left out are in 5-6).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/05-ethernet-10base-t/circuit/02-tx-link-pulse.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Sending 10BASE-T with Pico 2 PIO and 2 resistors
parts:
  MCU: pico2 2,4
  R2: resistor 4,6.25 6,6.25 47
  R1: resistor 4,7.5 6,7.5 47
  J1:
    type: device
    at: 9,6.5
    label: RJ45 (105404)
    pins: [P1, P2, P3, P6]
  SC:
    type: device
    at: 8,9.5
    label: AD3 Scope
    pins: [1+, 1-]
  LA:
    type: device
    at: 2,9.5
    label: AD3 Logic
    pins: [DIO1, DIO0, GND]
    turn: mirror
  G1: ground 3,10.25
wires:
  - MCU.GP17 -- 3,6.25 -- 4,6.25
  - MCU.GP16 -| 3.25,7.5 -- 4,7.5
  - 6,6.25 -- 7,6.25 -- J1.P1
  - 6,7.5 -- 6.5,7.5 -- 7.5,7.5 |- J1.P2
  - SC.1+ -| 7,6.25
  - SC.1- -| 6.5,7.5
  - LA.DIO1 -| 3,6.25
  - LA.DIO0 -| 3.25,7.5
  - LA.GND -| 3,10.25
notes:
  - text 3,5.5 small left: GP17 is TX+ (pin 1), GP16 is TX- (pin 2), a 100 Ω pair
  - text 4,11.25 small left: Differential swing is 100/194 of 3.3 V, 1.70 V (calc.)
```

</details>

| Part | Value | Note |
| --- | --- | --- |
| MCU | Raspberry Pi Pico 2 | GP17 = TX+, GP16 = TX−. GPIO set to 12 mA with fast slew rate |
| R1, R2 | 47 Ω | series resistors. They limit the GPIO current, and with the line (100 Ω) divide the amplitude to 1.7 V |
| J1 | Akizuki LAN connector DIP kit ([105404 (in Japanese)](https://akizukidenshi.com/catalog/g/g105404/)) | header pin 1 = TX+, 2 = TX−. 3, 6 (receive) are used in 5-3. Specifications and how to check continuity are in 5-1 |
| Power supply | USB 5 V → 3.3 V of the Pico 2 | the circuit runs on the 3.3 V of the Pico 2, so no separate supply is needed |

- The receiving side of the partner (the router's LAN port) has a pulse transformer and a 100 Ω termination. Dividing the 3.3 V of the GPIO by
  47 Ω × 2 and 100 Ω, the differential voltage on the line is **1.70 V** (calculated with the internal resistance of the GPIO taken as 0).
  It is lower than the 2.2–2.8 V of the standard, but the receiving side accepts 585 mV or more (IEEE 802.3 14.3.1.3.1)
- The current of one GPIO is 3.3 / 194 = 17 mA. That exceeds the limit of the RP2350's 12 mA setting, so the actual output
  drops a little and the amplitude is less than 1.7 V (estimated at about 1.3–1.5 V; measure and write it in).
  To reduce the current, make R1 and R2 100 Ω (amplitude 1.1 V, 11 mA)
- At idle (nothing being sent) both GP16 and GP17 are L, and the differential voltage is 0 V. A link pulse sets only GP17
  H for 100 ns. Manchester HIGH is GP17 = H, GP16 = L, and LOW is the reverse
- **Do not connect it to PoE (a switch that superimposes power).** There is no transformer, so 48 V would reach the GPIO (a caution from the source)

## Wiring diagram

![Perfboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/05-ethernet-10base-t/perfboard/02-tx-link-pulse.svg)

<details><summary>Figure source (perf fence)</summary>

```perf
# Perfboard wiring diagram (tommie-fence perf fence)
title: Fig. 2 Transmitter perfboard (9×7 cm landscape, part side)
board:
  size: 9x7cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
style:
  check: off
parts:
  MCU: pico2 c9
  J1: sip8 h24 r90 105404 blue
  R2: resistor l24 p24 47
  R1: resistor l23 p23 47
wires:
  - h24 -- l24 white
  - p24 -- u24 white
  - u24 -- u9 white
  - h23 -- l23 green
  - p23 -- v23 green
  - v23 -- v9 green
notes:
  - mark u24 orange
  - mark v23 blue
  - text l-1 black: Orange dot (U24) is scope 1+ (TX+), blue (V23) is 1- (TX-)
unused: [J1.P3, J1.P4, J1.P5, J1.P6, J1.P7, J1.P8]
```

</details>

- The board is **a 7×9 cm board laid landscape as 9×7 cm** (31 columns × 26 rows; letters are columns, numbers count from the bottom). Everything up to 5-6 of this chapter is built on one board, so
  it is sized to take the receiver circuit of 5-3 (on 5×7 cm the receiver circuit and the wiring of the 74HC14 do not fit). The Pico 2 sits on rows 2–9 of columns C–V,
  with the USB on the left. The pins of the upper row (21–40) come out on row 9
- **The RJ45 uses the Akizuki LAN connector DIP kit (105404) introduced in 5-1.** Insert the 8 header pins in column H, rows 24–17
  (pins 1–8 from the top, P1–P8 in the figure). **The kit's board and jack fit inside the perfboard (columns A–H, rows 16–25)** —
  stand the header 7 columns in from the edge and insert it with the kit's board facing the edge (left), and the mouth of the jack faces the edge.
  No part or wire goes in that area (on the real part the jack sits there). This exercise uses only pin 1 (TX+) and pin 2 (TX−). Pins 3 and 6 are used in 5-3
- The white wire from pin 1 (H24) runs along row 24 to column L, goes through R2 (columns L–P), down column U, to GP17 (pin 22, `u9`).
  The green wire from pin 2 (H23) runs along row 23 to column L, goes through R1 (columns L–P), down column V, to GP16 (pin 21, `v9`).
  **The white wire in column U crosses the green wire in row 23 at one spot**, so use insulated wire (a semicircle bridge in the figure).
  It cannot be avoided, because GP17 is to the left of GP16 while pin 1 is above pin 2
- The orange and blue dots (`u24`, `v23`) are where 1+ and 1− of the oscilloscope go (past the resistors = the line side). DIO1 and DIO0 of the logic analyzer
  go directly on the GP17 and GP16 pins of the Pico 2, and GND on pin 23 (column T, row 9)
- The ERC keeps complaining about the unused pins of the Pico 2, so the check is turned off with `style: check: off`.
  The 2 connections were checked in the check's netlist. The frequency is 10 MHz or below and the voltage 3.3 V, so it is within the range of a perfboard
- Keep the wiring short. If possible, twist the 2 wires from R1 and R2 to the RJ45 (make them a differential pair)

## Instrument settings

The instrument is the Analog Discovery 3. The differential waveform on the line is seen on the Scope (BNC adapter board, 1 MΩ, differential input),
and the H/L of the GPIOs on the Logic (3.3 V LVCMOS, 125 MS/s). Everything is up to 10 MHz, so both are within range.

| Item | Setting |
| --- | --- |
| Scope ch1 | 1+ past R2 (TX+), 1− past R1 (TX−). GND not connected. 500 mV/div, 0 V 1 division from the bottom |
| Scope trigger | Normal, ch1 rising 0.8 V (catches both link pulses and preamble) |
| Scope time axis | link pulse 100 ns/div (Fig. 5), preamble 100 ns/div (Fig. 6), one frame 10 µs/div |
| Logic | DIO1 = GP17 (TX+), DIO0 = GP16 (TX−), GND = pin 23. 125 MS/s (8 ns) |
| Logic trigger | DIO1 rising. Link pulses come every 16 ms, frames every 1 s |

### GPIO H/L on the logic analyzer

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/05-ethernet-10base-t/logic/02-tx-link-pulse-1.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 3 Link pulse — only GP17 (TX+) is H for 100 ns
device: ad3
time: 100ns/div
sample: 125MHz
signals:
  TXP: dio1 pulse 300ns 100ns
  TXM: dio0 low
cursors: [350ns, 450ns]
trigger: TXP rising at 300ns
```

</details>

In Fig. 3, X1 (350 ns) is inside the pulse and X2 (450 ns) after the pulse has ended, and ΔX (delta) = 100 ns is the same as the pulse width.
At 125 MS/s, 100 ns is 12 samples, and the width can be read in steps of 8 ns.

![Logic analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/05-ethernet-10base-t/logic/02-tx-link-pulse-2.svg)

<details><summary>Figure source (logic fence)</summary>

```logic
# Logic analyzer screen (tommie-fence logic fence)
title: Fig. 4 Start of preamble — bit 100 ns, symbol 50 ns
device: ad3
time: 100ns/div
sample: 125MHz
signals:
  TXP: dio1 pattern 01100110 bit 50ns repeat
  TXM: dio0 pattern 10011001 bit 50ns repeat
cursors: [125ns, 225ns]
trigger: TXP rising at 50ns
```

</details>

Fig. 4 is the start of the preamble (`0x55` = 1,0,1,0,… from the LSB). Bit 1 is LOW→HIGH (TXM H → TXP H),
and bit 0 is HIGH→LOW. TXP and TXM are always opposite, and both are L only at idle.
X1 and X2 are 2 points 100 ns apart, the length of 1 bit.

### Differential waveform of the line on the oscilloscope

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/05-ethernet-10base-t/scope/02-tx-link-pulse-1.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 5 Link pulse on the line — 100 ns, 1.7 V (calc.)
time: 100ns/div
trigger: ch1 rising 0.85V at -3div
ch1: pulse 62.5Hz 0.85V offset 0.85V duty 0.000625%
cursors: [0, 100ns]
measure: [vmax, vmin]
```

</details>

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/05-etc/05-ethernet-10base-t/scope/02-tx-link-pulse-2.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 6 Preamble on the line — 5 MHz at ±1.7 V
time: 100ns/div
trigger: ch1 rising 0V
ch1: square 5MHz 1.7V
cursors: [0, 200ns]
measure: [vpp, freq]
```

</details>

The real waveform has rounded corners, and the rising edge is slowed by the capacitance of the GPIO and the line. The waveform after
the partner's transformer (a shape that swings negative and comes back, like Fig. 4 of 5-1) can only be seen on the router side.

## Values to check

| What | Value | Basis |
| --- | --- | --- |
| Link pulse width (Figs. 3, 5) | 100 ns (2 symbols) | the word `0x0000000A` of `NLP` in the program |
| Link pulse interval | 16 ms (8–24 ms) | `NLP_INTERVAL_US` in the program |
| Differential amplitude on the line (Vmax of Fig. 5, Vpp/2 of Fig. 6) | 1.70 V (calculated). About 1.3–1.5 V on the real part | 3.3 × 100 / 194 |
| Preamble frequency (Freq of Fig. 6) | 5 MHz | Manchester of `0x55` |
| Length of one frame (at 10 µs/div) | 57.6 µs (preamble 8 + 64 bytes = 576 bits) + TP_IDL 0.3 µs | 73 words of the program × 0.8 µs = 58.4 µs |
| Frame interval | 1 s | `FRAME_INTERVAL_US` |
| Router LED | lights (link at 10 Mb/s) | parallel detection, after receiving 2–10 link pulses |
| UDP received on the PC | from 192.168.1.250:1234 → 255.255.255.255:1234, 18 bytes `P2 10BASE-T 00001` … | constants of the program |

To receive it on a PC, run the following on a PC on the same LAN (Linux). It can also be seen in Wireshark (`udp.port == 1234`).

```bash
# bash on a Linux PC (WSL2 with its default NAT does not reach the LAN directly)
nc -ul 1234            # the frames of the Pico 2 appear once per second
```

Rewrite the IP address of the Pico 2 (192.168.1.250) to fit the range of the router's LAN (if the router is 192.168.0.1,
192.168.0.250). It is addressed to broadcast (255.255.255.255), so no ARP is needed (the Pico 2 cannot answer ARP until 5-5).

## Program

The programs are listed with C/C++ (Pico SDK) first and MicroPython second. Both behave the same.

### C/C++ (Pico SDK)

`main.c`. The PIO has a single instruction, `out pins, 2` (0x6002), which outputs 2 bits at a time from the OSR to GP16 and GP17.
One 32-bit word becomes 16 symbols = 8 bits = 1 byte.

```c
#include <stdio.h>
#include <string.h>
#include "pico/stdlib.h"
#include "hardware/clocks.h"
#include "hardware/pio.h"

#define PIN_TX_MINUS 16          /* GP16 = TX-  (R1 47 Ω → RJ45 pin 2) */
#define PIN_TX_PLUS  17          /* GP17 = TX+  (R2 47 Ω → RJ45 pin 1). Must be the one after GP16 */
#define SYMBOL_HZ    20000000u   /* 1 symbol 50 ns */
#define NLP_INTERVAL_US   16000  /* link pulse interval (the standard says 8-24 ms) */
#define FRAME_INTERVAL_US 1000000
#define NLP    0x0000000Au       /* HIGH for 2 symbols = 100 ns, then idle */
#define TP_IDL 0x00000AAAu       /* end of frame: HIGH for 6 symbols = 300 ns */
#define PAYLOAD_LEN 18           /* Ethernet 14 + IP 20 + UDP 8 + 18 = 60 bytes (minimum frame) */

static const uint8_t  SRC_MAC[6] = {0x02, 0x00, 0x00, 0x00, 0x00, 0x01};   /* locally administered address */
static const uint8_t  SRC_IP[4]  = {192, 168, 1, 250};                     /* fit to the router's LAN */
static const uint16_t UDP_PORT   = 1234;

/* PIO: run out pins, 2 as one instruction. The low 2 bits of the OSR go to (GP17, GP16)
   00 = idle, 01 = LOW (GP16 = H), 10 = HIGH (GP17 = H) */
static const uint16_t ser_insn[] = { 0x6002 };
static const pio_program_t ser_prog = { ser_insn, 1, -1 };
static PIO pio = pio0;
static uint sm = 0;

static void ser_init(void) {
    uint offset = pio_add_program(pio, &ser_prog);
    pio_gpio_init(pio, PIN_TX_MINUS);
    pio_gpio_init(pio, PIN_TX_PLUS);
    gpio_set_drive_strength(PIN_TX_MINUS, GPIO_DRIVE_STRENGTH_12MA);
    gpio_set_drive_strength(PIN_TX_PLUS, GPIO_DRIVE_STRENGTH_12MA);
    gpio_set_slew_rate(PIN_TX_MINUS, GPIO_SLEW_RATE_FAST);
    gpio_set_slew_rate(PIN_TX_PLUS, GPIO_SLEW_RATE_FAST);
    pio_sm_set_consecutive_pindirs(pio, sm, PIN_TX_MINUS, 2, true);
    pio_sm_config c = pio_get_default_sm_config();
    sm_config_set_wrap(&c, offset, offset);
    sm_config_set_out_pins(&c, PIN_TX_MINUS, 2);
    sm_config_set_out_shift(&c, true, true, 32);          /* shift right, autopull every 32 bits */
    sm_config_set_fifo_join(&c, PIO_FIFO_JOIN_TX);        /* TX FIFO to 8 words */
    sm_config_set_clkdiv(&c, (float)clock_get_hz(clk_sys) / SYMBOL_HZ);   /* 120 MHz / 20 MHz = 6 */
    pio_sm_init(pio, sm, offset, &c);
    pio_sm_set_enabled(pio, sm, true);
}

/* 1 byte → 16 symbols. Bit b is LOW,HIGH (0x9) if 1, HIGH,LOW (0x6) if 0. LSB first */
static uint32_t manchester(uint8_t b) {
    uint32_t w = 0;
    for (int i = 0; i < 8; i++) w |= ((b >> i) & 1 ? 0x9u : 0x6u) << (4 * i);
    return w;
}

static uint32_t crc32_ieee(const uint8_t *p, size_t n) {       /* FCS: CRC-32, inverted and reflected */
    uint32_t crc = 0xFFFFFFFFu;
    for (size_t i = 0; i < n; i++) {
        crc ^= p[i];
        for (int k = 0; k < 8; k++) crc = (crc >> 1) ^ (0xEDB88320u & (0u - (crc & 1u)));
    }
    return ~crc;
}

static uint16_t ip_checksum(const uint8_t *p, size_t n) {       /* complement of the ones' complement sum */
    uint32_t s = 0;
    for (size_t i = 0; i + 1 < n; i += 2) s += (uint32_t)p[i] << 8 | p[i + 1];
    while (s >> 16) s = (s & 0xFFFF) + (s >> 16);
    return (uint16_t)~s;
}

/* preamble 8 + Ethernet 60 + FCS 4 = 72 bytes. Returns the number of bytes */
static size_t build_frame(uint8_t *f, uint32_t seq) {
    size_t i = 0;
    memset(f, 0x55, 7); i = 7;                              /* preamble 10101010 × 7 */
    f[i++] = 0xD5;                                          /* SFD 10101011 */
    memset(&f[i], 0xFF, 6); i += 6;                         /* destination MAC: broadcast */
    memcpy(&f[i], SRC_MAC, 6); i += 6;
    f[i++] = 0x08; f[i++] = 0x00;                           /* EtherType IPv4 */
    uint8_t *ip = &f[i];
    uint16_t ip_len = 20 + 8 + PAYLOAD_LEN;
    ip[0] = 0x45; ip[1] = 0; ip[2] = ip_len >> 8; ip[3] = ip_len & 0xFF;
    ip[4] = seq >> 8; ip[5] = seq & 0xFF; ip[6] = 0; ip[7] = 0;   /* identification, no fragmentation */
    ip[8] = 64; ip[9] = 17; ip[10] = 0; ip[11] = 0;              /* TTL, UDP, checksum later */
    memcpy(&ip[12], SRC_IP, 4); memset(&ip[16], 0xFF, 4);        /* destination 255.255.255.255 */
    uint16_t cs = ip_checksum(ip, 20); ip[10] = cs >> 8; ip[11] = cs & 0xFF;
    i += 20;
    uint8_t *udp = &f[i];
    udp[0] = UDP_PORT >> 8; udp[1] = UDP_PORT & 0xFF; udp[2] = UDP_PORT >> 8; udp[3] = UDP_PORT & 0xFF;
    uint16_t udp_len = 8 + PAYLOAD_LEN; udp[4] = udp_len >> 8; udp[5] = udp_len & 0xFF;
    udp[6] = 0; udp[7] = 0;                                      /* UDP checksum omitted (0) */
    i += 8;
    memset(&f[i], 0, PAYLOAD_LEN);
    snprintf((char *)&f[i], PAYLOAD_LEN, "P2 10BASE-T %05lu", (unsigned long)seq);
    i += PAYLOAD_LEN;
    uint32_t fcs = crc32_ieee(&f[8], i - 8);                     /* from destination MAC to payload */
    f[i++] = fcs & 0xFF; f[i++] = (fcs >> 8) & 0xFF; f[i++] = (fcs >> 16) & 0xFF; f[i++] = fcs >> 24;
    return i;                                                    /* 72 */
}

static void send_frame(uint32_t seq) {
    static uint8_t f[80];
    size_t n = build_frame(f, seq);
    for (size_t i = 0; i < n; i++) pio_sm_put_blocking(pio, sm, manchester(f[i]));
    pio_sm_put_blocking(pio, sm, TP_IDL);
}

int main(void) {
    set_sys_clock_khz(120000, true);        /* an integer multiple of 20 MHz so the PIO divider is 6 (no jitter) */
    stdio_init_all();
    ser_init();
    uint32_t seq = 0;
    uint32_t next_nlp = time_us_32() + NLP_INTERVAL_US;
    uint32_t next_frame = time_us_32() + FRAME_INTERVAL_US;
    while (true) {
        uint32_t now = time_us_32();
        if ((int32_t)(now - next_frame) >= 0) {
            send_frame(++seq);
            printf("frame %lu\n", (unsigned long)seq);
            next_frame += FRAME_INTERVAL_US;
            next_nlp = now + NLP_INTERVAL_US;        /* right after sending, restart the link pulse count */
        } else if ((int32_t)(now - next_nlp) >= 0) {
            pio_sm_put_blocking(pio, sm, NLP);
            next_nlp += NLP_INTERVAL_US;
        }
        sleep_us(100);
    }
}
```

- `set_sys_clock_khz(120000)` sets the system clock to 120 MHz and makes the PIO divider an integer (6).
  At the default 150 MHz it would be 7.5, and the symbol length would alternate between 46.7 ns and 53.3 ns (jitter)
- `manchester()` turns 1 byte into 16 symbols (32 bits). `out pins, 2` outputs 2 bits at a time from the LSB
  to GP16 (low) and GP17 (high), so `01` = only GP16 H (LOW) and `10` = only GP17 H (HIGH)
- `build_frame()` makes 72 bytes, preamble and SFD included. The FCS (CRC-32) is calculated over the 60 bytes from the destination MAC
  to the payload, and sent LSB first. The IP header checksum is calculated too. The UDP checksum
  can be omitted in IPv4 (0)
- At the end of the frame, `TP_IDL` (HIGH for 300 ns) is sent. When the FIFO empties, `out` stalls and the pins stay
  at the last value (`00` = idle)
- The main loop looks at the time every 100 µs, and sends a link pulse every 16 ms and a frame every 1 s

`CMakeLists.txt` (`pico_sdk_import.cmake` is the same as in 11-1). For PIO, add `hardware_pio`.

```cmake
cmake_minimum_required(VERSION 3.13)
set(PICO_BOARD pico2 CACHE STRING "Board type")
include(pico_sdk_import.cmake)
project(tx10 C CXX ASM)
pico_sdk_init()
add_executable(tx10 main.c)
target_link_libraries(tx10 pico_stdlib hardware_pio)
pico_enable_stdio_usb(tx10 1)
pico_add_extra_outputs(tx10)
```

### MicroPython

The same thing in MicroPython. With the single `rp2.asm_pio` instruction `out(pins, 2)` and `sm.put()`, it pushes the same words as the C version
in the same order. `machine.freq(120_000_000)` is there for the same reason.

```python
from machine import Pin, freq
from rp2 import PIO, StateMachine, asm_pio
from time import ticks_us, ticks_diff, ticks_add, sleep_us
import struct

PIN_TX_MINUS = 16            # GP16 = TX-, GP17 = TX+ (the one after GP16)
NLP_INTERVAL_US = 16_000
FRAME_INTERVAL_US = 1_000_000
NLP = 0x0000000A             # HIGH for 2 symbols = 100 ns
TP_IDL = 0x00000AAA          # HIGH for 6 symbols = 300 ns
PAYLOAD_LEN = 18
SRC_MAC = b'\x02\x00\x00\x00\x00\x01'
SRC_IP = bytes((192, 168, 1, 250))
UDP_PORT = 1234

freq(120_000_000)            # 20 MHz × 6


@asm_pio(out_init=(PIO.OUT_LOW, PIO.OUT_LOW), out_shiftdir=PIO.SHIFT_RIGHT,
         autopull=True, pull_thresh=32, fifo_join=PIO.JOIN_TX)
def ser_10base_t():
    wrap_target()
    out(pins, 2)             # low 2 bits to (GP17, GP16). 00 idle / 01 LOW / 10 HIGH
    wrap()


sm = StateMachine(0, ser_10base_t, freq=20_000_000, out_base=Pin(PIN_TX_MINUS))
sm.active(1)

MANCHESTER = []              # 1 byte → 16 symbols (bit 1 = 0x9, 0 = 0x6, LSB first)
for b in range(256):
    w = 0
    for i in range(8):
        w |= (0x9 if (b >> i) & 1 else 0x6) << (4 * i)
    MANCHESTER.append(w)


def crc32_ieee(data):
    crc = 0xFFFFFFFF
    for byte in data:
        crc ^= byte
        for _ in range(8):
            crc = (crc >> 1) ^ (0xEDB88320 if crc & 1 else 0)
    return crc ^ 0xFFFFFFFF


def ip_checksum(data):
    s = 0
    for i in range(0, len(data) - 1, 2):
        s += (data[i] << 8) | data[i + 1]
    while s >> 16:
        s = (s & 0xFFFF) + (s >> 16)
    return (~s) & 0xFFFF


def build_frame(seq):
    payload = ('P2 10BASE-T %05d' % seq).encode()[:PAYLOAD_LEN - 1]
    payload = payload + bytes(PAYLOAD_LEN - len(payload))
    udp = struct.pack('>HHHH', UDP_PORT, UDP_PORT, 8 + PAYLOAD_LEN, 0) + payload
    ip = bytearray(struct.pack('>BBHHHBBH4s4s', 0x45, 0, 20 + len(udp), seq & 0xFFFF, 0, 64, 17, 0,
                               SRC_IP, b'\xff\xff\xff\xff'))
    struct.pack_into('>H', ip, 10, ip_checksum(ip))
    eth = b'\xff' * 6 + SRC_MAC + b'\x08\x00' + bytes(ip) + udp
    fcs = crc32_ieee(eth)
    return b'\x55' * 7 + b'\xd5' + eth + struct.pack('<I', fcs)


def send_frame(seq):
    for byte in build_frame(seq):
        sm.put(MANCHESTER[byte])
    sm.put(TP_IDL)


seq = 0
next_nlp = ticks_add(ticks_us(), NLP_INTERVAL_US)
next_frame = ticks_add(ticks_us(), FRAME_INTERVAL_US)
while True:
    now = ticks_us()
    if ticks_diff(now, next_frame) >= 0:
        seq += 1
        send_frame(seq)
        print('frame', seq)
        next_frame = ticks_add(next_frame, FRAME_INTERVAL_US)
        next_nlp = ticks_add(now, NLP_INTERVAL_US)
    elif ticks_diff(now, next_nlp) >= 0:
        sm.put(NLP)
        next_nlp = ticks_add(next_nlp, NLP_INTERVAL_US)
    sleep_us(100)
```

MicroPython `put`s one word at a time, so while the 72 words are being pushed the FIFO (8 words, 6.4 µs) may run empty
(one line of the interpreter takes a few µs). If it empties, idle (00) is inserted and the frame breaks. If it breaks,
build `array('I', words)` first and hand it over at once with `sm.put(words)`, or use the C version.

## Verification with LTspice

`sim/02-tx-link-pulse.cir` solves the differential voltage of the line with GP17 = 3.3 V and GP16 = 0 V (a HIGH symbol).
The GPIOs are ideal voltage sources (internal resistance 0), and the partner is a 100 Ω termination (ideal transformer).

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Differential voltage on the line | 1.70 V | 1.701 V | agrees |
| Current of one GPIO | 17 mA | 17.0 mA | agrees (exceeds the limit of the 12 mA setting, so the real part drops) |
| With R1, R2 at 100 Ω | 1.10 V, 11 mA | 1.100 V, 11.0 mA | agrees |

</details>

The width and interval of the link pulses and the length of a frame are numbers set by the program, outside the scope of SPICE.

## Verification with the program

The program in the text was run on a PC, and the same quantities as the table in the text were compared (`npm run pico:test`). **It has not been run on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| System clock and PIO divider | 120 MHz, divider 6 (20 MHz) | C: SDK mock; MicroPython: `machine` stub |
| PIO instruction and output pins | `out pins, 2` (0x6002), 2 pins from GP16, shift right, autopull 32 | same as above |
| Link pulse word and interval | `0x0000000A`, every 16.0 ms | same as above (words pushed to the FIFO and their times) |
| Frame | 73 words (72 bytes + TP_IDL), every 1 s. Decoded: preamble 7 + SFD, destination ff:…:ff, EtherType 0x0800, the IP checksum is correct, and the FCS matches CRC-32 | same as above (the test converts the words back and checks them) |

Not checked: the voltage on the line, whether the router links, whether it reaches the PC, and the speed of MicroPython's `put`.

## Sources

- [kingyoPiyo/Pico-10BASE-T](https://github.com/kingyoPiyo/Pico-10BASE-T) (MIT License) — an implementation that sends 10BASE-T with the PIO of a Raspberry Pi Pico and resistors (47 Ω × 2). GP16 = TX−, GP17 = TX+, the `0x0000000A` link pulse, the `0x00000AAA` TP_IDL and the reason for 120 MHz come from here. The PIO instruction and the frame assembly were rewritten
- IEEE 802.3-2022 Clause 14 — 14.3.1.3.1 receive amplitude (accepts 585 mV or more), 14.2.1.1 link pulse, 14.3.1.2.1 TP_IDL
- [RP2350 Datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf) — GPIO drive current settings (2/4/8/12 mA) and PIO (chapter 11)
