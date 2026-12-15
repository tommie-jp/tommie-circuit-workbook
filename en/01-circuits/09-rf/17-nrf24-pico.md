---
book: circuits
chapter: 9
id: 9-17
title: 2.4 GHz Module (nRF24) and Pico 2
tier: 300
source: 自作
era: 今
board: BB
ja: f5626d3ef622951949f22dc96031448d93a77e46
---

# 9-17 2.4 GHz Module (nRF24) and Pico 2

The FM wireless microphone of 9-4 and the toy radio control of 9-14 built oscillation, modulation and detection out of parts.
The standard today is a **radio module** that puts all that into one chip, **controlled from a microcontroller over SPI**.
Here a Nordic **nRF24L01+** is attached to each of two Raspberry Pi Pico 2 (RP2350) boards;
one sends the state of a button and a sequence number, and the other receives them and lights an LED.

The flow of this exercise is as follows.

- The list below first covers the 2.4 GHz band, Giteki, the power supply, bypass capacitors and how the communication works
- The schematics (Fig. 1 sending side, Fig. 2 receiving side) and the wiring diagrams (Fig. 3, Fig. 4). The only difference between the two boards is what is on GP15
- "Program" shows the sending and receiving sides in C/C++ and MicroPython
- "Instrument settings" keeps sending packets and looks at the frequency and strength of the radio waves with MAX HOLD on the tinySA (Fig. 5)

- **2.4 GHz band (ISM band)**: 2400–2483.5 MHz is a band set aside worldwide for industrial, scientific and medical (ISM) use,
  shared by wireless LAN, Bluetooth and microwave ovens. The frequency of the nRF24L01+ is
  **2400 MHz + RF_CH (0–125)**, in 1 MHz steps. In Japan, only **RF_CH 0–83**, inside the band, may be used.
  Here **RF_CH = 76 → 2476 MHz** is used. It is outside channels 1, 6 and 11, which wireless LAN often uses
  (channel 11 is 2451–2473 MHz), so interference is less likely
- **Giteki**: Low-power data communication in the 2.4 GHz band needs no license, but in exchange you must not transmit unless the radio has
  **received technical conformity certification (Giteki)** (Radio Act). **Buy a module that carries the Giteki mark and number**.
  Many cheap compatible parts sold online have no Giteki, and transmitting with them in Japan
  violates the Radio Act. The number can be checked in the Ministry of Internal Affairs and Communications' "search for equipment that has received technical conformity certification".
  It **does not fall within the very-low-power radio station limit** like 9-4 (the 2.4 GHz output of −18 to 0 dBm is far
  above the very-low-power limit). Do not change the antenna or modify it into a part with a PA (a power amplifier for transmitting)
- **The power supply is 3.3 V**: The supply voltage of the nRF24L01+ is 1.9–3.6 V, and **putting in 5 V destroys it**
  (the signal pins tolerate 5 V, but the supply does not). Take it from **3V3 (PIN 36)** of the Pico 2 (the rough guide for the 3V3 pin is under 300 mA maximum to external circuits, Pico 2 datasheet)
- **Bypass capacitors 10 µF (microfarads) + 0.1 µF right beside the VCC and GND pins of the module**: At the moment of transmitting,
  the current jumps from 0 to over ten mA. If the wire from 3V3 of the Pico 2 is long, the voltage dips for an instant, the PLL (the circuit that makes the transmit frequency) loses lock, and
  it becomes "arrives only sometimes" or "never arrives". **This is the first stumbling block with the nRF24**, and
  the standard fix is to fit an electrolytic 10 µF and a ceramic 0.1 µF at the base of the pins
- **How the communication works**: After sending one packet, the sending side waits for an **ACK (a sign of receipt)**
  to come back from the receiving side. If none comes, it resends automatically (here up to 8 times). So the program on the sending side
  knows "whether it arrived"

What we look at is the frequency content in the 2.4 GHz band, beyond the range of the oscilloscope and the AD3 (up to 10 MHz), so the figure is a tinySA spectrum screen.

## Schematic

Both boards are wired the same; the only difference is what is on GP15 (a button or an LED).

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/circuit/17-nrf24-pico-1.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Sending side (sends the button state)
parts:
  U1: pico2 3,6.2 mirror
  U2:
    type: device
    model: NRF24L01+
    at: 12,4.7
    label: nRF24L01+
    pins: [VCC, SCK, MOSI, MISO, CSN, CE, IRQ, GND]
  C1: ecap 14,1 14,3 10u
  C2: capacitor 16,1 16,3 100n
  G1: ground 14,3
  G2: ground 16,3
  G3: ground 10,7
  G4: ground 1,10
  V3V3: vcc 1,3 3.3V
  V3V3: vcc 10,1 3.3V
  SW1: button 6,11 6,13 l=$\mathrm{SW1}$
  G5: ground 6,13
wires:
  - U1.3V3 -| 1,3
  - 10,1 -- 14,1 -- 16,1
  - 10,1 |- U2.VCC
  - U1.GP2 -| 8,3.6 |- U2.SCK
  - U1.GP3 -| 7.5,4 |- U2.MOSI
  - U1.GP4 -| 7,4.4 |- U2.MISO
  - U1.GP5 -| 6.5,4.8 |- U2.CSN
  - U1.GP6 -| 6,5.6 |- U2.CE
  - U2.GND -| 10,7
  - U1.GND23 -| 1,10
  - U1.GP15 -| 6,11
style:
  pitch: 1.2
```

</details>

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/circuit/17-nrf24-pico-2.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 2 Receiving side (lights the LED)
parts:
  U1: pico2 3,6.2 mirror
  U2:
    type: device
    model: NRF24L01+
    at: 12,4.7
    label: nRF24L01+
    pins: [VCC, SCK, MOSI, MISO, CSN, CE, IRQ, GND]
  C1: ecap 14,1 14,3 10u
  C2: capacitor 16,1 16,3 100n
  G1: ground 14,3
  G2: ground 16,3
  G3: ground 10,7
  G4: ground 1,10
  V3V3: vcc 1,3 3.3V
  V3V3: vcc 10,1 3.3V
  R1: resistor 6,11 6,13 330
  D1: led 6,13 6,15 red
  G5: ground 6,15
wires:
  - U1.3V3 -| 1,3
  - 10,1 -- 14,1 -- 16,1
  - 10,1 |- U2.VCC
  - U1.GP2 -| 8,3.6 |- U2.SCK
  - U1.GP3 -| 7.5,4 |- U2.MOSI
  - U1.GP4 -| 7,4.4 |- U2.MISO
  - U1.GP5 -| 6.5,4.8 |- U2.CSN
  - U1.GP6 -| 6,5.6 |- U2.CE
  - U2.GND -| 10,7
  - U1.GND23 -| 1,10
  - U1.GP15 -| 6,11
style:
  pitch: 1.2
```

</details>

- **SPI0 is used** (SPI is the communication seen in 9-16 that sends one bit at a time in step with a clock. MOSI is the microcontroller → module direction, MISO the module → microcontroller direction):
  on the Pico 2, **GP2 = SCK (PIN 4)**, **GP3 = MOSI (SPI0 TX, PIN 5)**,
  **GP4 = MISO (SPI0 RX, PIN 6)**. **GP5 (PIN 7) = CSN** (SPI select, active L),
  **GP6 (PIN 9) = CE** (start of transmit/receive, active H). This is the same assignment that the MicroPython nrf24l01 test program
  uses for the Pico (the Pico 2 has the same pin order)
- **Pins of the nRF24L01+ module** (a 2×4 pin header, seen from the component side with the antenna at the top):
  PIN 1 GND, PIN 2 VCC, PIN 3 CE, PIN 4 CSN, PIN 5 SCK, PIN 6 MOSI, PIN 7 MISO, PIN 8 IRQ.
  The box in the figure is arranged by function to keep the wires short. IRQ (L on receive or transmit complete) is not used
  (the program reads the status over SPI)
- **C1 and C2** are moved to the right in the figure, but on the real thing they go **at the base of the VCC and GND pins of the module**
- **SW1**: between GP15 and GND. It uses the Pico's internal pull-up (which pulls GP15 up to 3.3 V through an internal resistor), so
  it is H when released and L when pressed (buttons and pull-ups are treated in detail in 11-2)
- **R1 and D1**: lit when GP15 is H. The current is (3.3 V − 2.0 V) ÷ 330 Ω (ohms) ≈ **3.9 mA** (calculated value)

## Wiring diagram

The 2×4 pin header of the nRF24L01+ cannot be inserted into a breadboard (the two rows are 2.54 mm apart and cannot straddle the gap), so
the module sits off the breadboard and is connected to the breadboard with female jumper wires. Both boards have the same layout; the only difference is what is on GP15.

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/breadboard/17-nrf24-pico-1.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 3 Building the sending side on a breadboard
board: full
parts:
  MCU: pico2 @ h5
  W1:
    type: usb-cable
    from: MCU.USB
  RF:
    type: device
    model: NRF24L01+
    at: bottom
    label: nRF24L01+ (Giteki)
    pins: [SCK, MOSI, MISO, CSN, CE, VCC, GND, IRQ]
  C1: capacitor/electrolytic f40 f43 10u v=16V
  C2: capacitor/ceramic h40 h43 100n
  SW1: button @ e26
wires:
  - MCU.3V3 -- +t9 red
  - MCU.GND38 -- -t7 black
  - +t62 -- +b62 red
  - -t60 -- -b60 black
  - RF.SCK -- j8 yellow
  - RF.MOSI -- j9 green
  - RF.MISO -- j10 blue
  - RF.CSN -- j11 orange
  - RF.CE -- j13 white
  - +b40 -- j40 red
  - -b43 -- j43 black
  - RF.VCC -- g40 red
  - RF.GND -- g43 black
  - i24 -- i26 yellow
  - -t28 -- a28 black
```

</details>

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/breadboard/17-nrf24-pico-2.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 4 Building the receiving side on a breadboard
board: full
parts:
  MCU: pico2 @ h5
  W1:
    type: usb-cable
    from: MCU.USB
  RF:
    type: device
    model: NRF24L01+
    at: bottom
    label: nRF24L01+ (Giteki)
    pins: [SCK, MOSI, MISO, CSN, CE, VCC, GND, IRQ]
  C1: capacitor/electrolytic f40 f43 10u v=16V
  C2: capacitor/ceramic h40 h43 100n
  R1: resistor i24 i28 330
  D1: led g28 g31 i=3.9mA vf=2.0V
wires:
  - MCU.3V3 -- +t9 red
  - MCU.GND38 -- -t7 black
  - +t62 -- +b62 red
  - -t60 -- -b60 black
  - RF.SCK -- j8 yellow
  - RF.MOSI -- j9 green
  - RF.MISO -- j10 blue
  - RF.CSN -- j11 orange
  - RF.CE -- j13 white
  - +b40 -- j40 red
  - -b43 -- j43 black
  - RF.VCC -- g40 red
  - RF.GND -- g43 black
  - -b31 -- j31 black
```

</details>

- The Pico 2 straddles the gap in columns 5–24 (USB on the left). From **3V3 (PIN 36, column 9)** run red to the top + rail,
  and from **GND38 (column 7)** black to the top − rail. The top and bottom rails are joined at columns 60 and 62 (red only for +, black only for GND)
- The five SPI wires go from row j of the lower pin row of the Pico 2 to the module: **column 8 GP2 → SCK (yellow)**,
  **column 9 GP3 → MOSI (green)**, **column 10 GP4 → MISO (blue)**, **column 11 GP5 → CSN (orange)**, **column 13 GP6 → CE (white)**
- **Column 40 is 3.3 V and column 43 is a small GND island**. Run short wires from the bottom + and − rails up to row j,
  insert C1 (10 µF, + pin in column 40) and C2 (0.1 µF) here, and connect the VCC (red) and GND (black) of the module here too.
  From the bypass capacitors to the pins of the module, keep it to **one jumper wire (within 10 cm)**.
  If the communication is unstable, solder C1 and C2 directly to VCC and GND (PIN 2, PIN 1) of the module's pin header
- Fig. 3: SW1 straddles the gap at columns 26 and 28. Bridge from GP15 (column 24) with yellow to column 26 on the lower side (row f side), and run column 28 on the upper side
  with black to the top − rail. Pressing it connects the two sides and GP15 goes L
- Fig. 4: From row i of GP15 (column 24), R1 (330 Ω) goes to column 28; D1 has its anode in column 28 and its cathode in column 31, and
  column 31 goes with black to the bottom − rail
- IRQ is not used, so it is not inserted
- The power is the USB of the Pico 2 (5 V). Only the 3V3 of the Pico 2 goes to the module (VBUS and VSYS are not connected)

**Why it is fine to build on a breadboard**: The 2.4 GHz high frequency exists only inside the nRF24L01+ module; what passes through the breadboard is only SPI (a slow signal of a few MHz or less), the power supply (3.3 V), and the DC of the button and LED. There is no high-frequency circuit on the breadboard. The current is around 50 mA for the Pico 2 and the module (over ten mA at the moment of transmitting), far below 500 mA for the whole breadboard.

## Program

The programs are listed with **C/C++ (Pico SDK) first and MicroPython second**.
C/C++ comes first because that is the standard of this textbook, and because the register addresses and command bytes
appear directly in the code and can be compared line by line with the tables of the datasheet. Both do the same thing.
Unless the two boards use the same RF_CH, the same speed and facing addresses, they cannot see each other's radio waves.

### C/C++ (Pico SDK)

No external library is used; the minimum code to drive the nRF24L01+ over SPI0 is gathered in `nrf24.h`.
The commands (`R_REGISTER` = 0x00, `W_REGISTER` = 0x20, `W_TX_PAYLOAD` = 0xA0 and so on) and the register addresses and bits
were checked against Table 20 (commands) and Table 28 (registers) of the nRF24L01+ datasheet.
The procedure is the same as MicroPython's nrf24l01.py (SPI in mode 0 at 4 MHz, power up and wait 1.5 ms before sending,
hold CE H for just 15 µs).

```c
// nrf24.h: minimum code to drive the nRF24L01+ over SPI0 (same procedure as nrf24l01.py of micropython-lib)
#pragma once
#include <stdbool.h>
#include <stdint.h>
#include <string.h>
#include "pico/stdlib.h"
#include "hardware/spi.h"

#define PIN_SCK  2
#define PIN_MOSI 3
#define PIN_MISO 4
#define PIN_CSN  5
#define PIN_CE   6
#define PAYLOAD  8                       // bytes of data in one packet

// SPI commands (datasheet Table 20) and registers (Table 28)
#define R_REGISTER    0x00
#define W_REGISTER    0x20
#define R_RX_PAYLOAD  0x61
#define W_TX_PAYLOAD  0xA0
#define FLUSH_TX      0xE1
#define FLUSH_RX      0xE2
#define NOP           0xFF
#define REG_CONFIG      0x00
#define REG_EN_RXADDR   0x02
#define REG_SETUP_AW    0x03
#define REG_SETUP_RETR  0x04
#define REG_RF_CH       0x05
#define REG_RF_SETUP    0x06
#define REG_STATUS      0x07
#define REG_RX_ADDR_P0  0x0A
#define REG_RX_ADDR_P1  0x0B
#define REG_TX_ADDR     0x10
#define REG_RX_PW_P0    0x11
#define REG_RX_PW_P1    0x12
#define REG_FIFO_STATUS 0x17
#define REG_DYNPD       0x1C
#define EN_CRC   (1u << 3)               // CONFIG bits
#define CRCO     (1u << 2)               // 1 = 2-byte CRC
#define PWR_UP   (1u << 1)
#define PRIM_RX  (1u << 0)
#define RX_DR    (1u << 6)               // STATUS bits (cleared by writing 1)
#define TX_DS    (1u << 5)
#define MAX_RT   (1u << 4)
#define RX_EMPTY (1u << 0)               // FIFO_STATUS bit
#define RF_DR_250K  0x20                 // RF_SETUP: [RF_DR_LOW, RF_DR_HIGH] = 10
#define RF_PWR_M18  0x00                 // RF_SETUP: RF_PWR = 00 (-18dBm)

// pull CSN L, send one command, and return STATUS (the first byte returned)
static uint8_t nrf_cmd(uint8_t cmd, const uint8_t *tx, uint8_t *rx, size_t n) {
    uint8_t status;
    gpio_put(PIN_CSN, 0);
    spi_write_read_blocking(spi0, &cmd, &status, 1);
    if (n) {
        if (rx) spi_read_blocking(spi0, 0xFF, rx, n);
        else    spi_write_blocking(spi0, tx, n);
    }
    gpio_put(PIN_CSN, 1);
    return status;
}
static uint8_t reg_read(uint8_t reg) {
    uint8_t v;
    nrf_cmd(R_REGISTER | reg, NULL, &v, 1);
    return v;
}
static void reg_write(uint8_t reg, uint8_t v) { nrf_cmd(W_REGISTER | reg, &v, NULL, 1); }
static void reg_write5(uint8_t reg, const uint8_t addr[5]) { nrf_cmd(W_REGISTER | reg, addr, NULL, 5); }
static uint8_t nrf_status(void) { return nrf_cmd(NOP, NULL, NULL, 0); }

// set up SPI0, CSN and CE, and configure RF_CH, 250kbps, -18dBm, 2-byte CRC. false if there is no response
static bool nrf_init(uint8_t channel) {
    spi_init(spi0, 4 * 1000 * 1000);     // default is mode 0 (CPOL = 0, CPHA = 0), 8 bits
    gpio_set_function(PIN_SCK, GPIO_FUNC_SPI);
    gpio_set_function(PIN_MOSI, GPIO_FUNC_SPI);
    gpio_set_function(PIN_MISO, GPIO_FUNC_SPI);
    gpio_init(PIN_CSN); gpio_set_dir(PIN_CSN, GPIO_OUT); gpio_put(PIN_CSN, 1);
    gpio_init(PIN_CE);  gpio_set_dir(PIN_CE, GPIO_OUT);  gpio_put(PIN_CE, 0);
    sleep_ms(5);
    reg_write(REG_SETUP_AW, 0x03);       // address is 5 bytes
    if (reg_read(REG_SETUP_AW) != 0x03) return false;
    reg_write(REG_DYNPD, 0);             // fixed data length (PAYLOAD bytes)
    reg_write(REG_SETUP_RETR, (6 << 4) | 8);   // wait 1750us, resend up to 8 times
    reg_write(REG_RF_SETUP, RF_DR_250K | RF_PWR_M18);
    reg_write(REG_CONFIG, EN_CRC | CRCO);
    reg_write(REG_STATUS, RX_DR | TX_DS | MAX_RT);
    reg_write(REG_RF_CH, channel);       // frequency = 2400MHz + RF_CH
    nrf_cmd(FLUSH_RX, NULL, NULL, 0);
    nrf_cmd(FLUSH_TX, NULL, NULL, 0);
    return true;
}

static void nrf_open_tx_pipe(const uint8_t addr[5]) {   // destination. The ACK is received on P0 with the same address
    reg_write5(REG_RX_ADDR_P0, addr);
    reg_write5(REG_TX_ADDR, addr);
    reg_write(REG_RX_PW_P0, PAYLOAD);
}
static void nrf_open_rx_pipe1(const uint8_t addr[5]) {  // receive address (P1)
    reg_write5(REG_RX_ADDR_P1, addr);
    reg_write(REG_RX_PW_P1, PAYLOAD);
    reg_write(REG_EN_RXADDR, reg_read(REG_EN_RXADDR) | (1u << 1));
}

// send one packet. true if an ACK comes back, false if none comes back after 8 resends
static bool nrf_send(const uint8_t buf[PAYLOAD]) {
    reg_write(REG_CONFIG, (reg_read(REG_CONFIG) | PWR_UP) & ~PRIM_RX);
    sleep_us(1500);                      // wait 1.5ms after powering up
    nrf_cmd(W_TX_PAYLOAD, buf, NULL, PAYLOAD);
    gpio_put(PIN_CE, 1);
    sleep_us(15);                        // hold CE H for 10us or more
    gpio_put(PIN_CE, 0);
    absolute_time_t limit = make_timeout_time_ms(500);
    uint8_t st;
    while (!((st = nrf_status()) & (TX_DS | MAX_RT))) {
        if (absolute_time_diff_us(get_absolute_time(), limit) < 0) {
            nrf_cmd(FLUSH_TX, NULL, NULL, 0);
            reg_write(REG_CONFIG, reg_read(REG_CONFIG) & ~PWR_UP);
            return false;
        }
    }
    reg_write(REG_STATUS, RX_DR | TX_DS | MAX_RT);
    reg_write(REG_CONFIG, reg_read(REG_CONFIG) & ~PWR_UP);
    return st & TX_DS;
}

static void nrf_start_listening(void) {
    reg_write(REG_CONFIG, reg_read(REG_CONFIG) | PWR_UP | PRIM_RX);
    reg_write(REG_STATUS, RX_DR | TX_DS | MAX_RT);
    nrf_cmd(FLUSH_RX, NULL, NULL, 0);
    nrf_cmd(FLUSH_TX, NULL, NULL, 0);
    gpio_put(PIN_CE, 1);
    sleep_us(130);
}
static bool nrf_any(void) { return !(reg_read(REG_FIFO_STATUS) & RX_EMPTY); }
static void nrf_recv(uint8_t buf[PAYLOAD]) {
    nrf_cmd(R_RX_PAYLOAD, NULL, buf, PAYLOAD);
    reg_write(REG_STATUS, RX_DR);
}
```

`nrf_tx.c` for the sending side (Fig. 1).

```c
#include <stdio.h>
#include "nrf24.h"

int main(void) {
    stdio_init_all();
    if (!nrf_init(76)) {
        while (true) { printf("nRF24L01+ Hardware not responding\n"); sleep_ms(1000); }
    }
    nrf_open_tx_pipe((const uint8_t[]){0xE1, 0xF0, 0xF0, 0xF0, 0xF0});
    nrf_open_rx_pipe1((const uint8_t[]){0xD2, 0xF0, 0xF0, 0xF0, 0xF0});

    gpio_init(15);
    gpio_set_dir(15, GPIO_IN);
    gpio_pull_up(15);

    int32_t count = 0;
    while (true) {
        int32_t data[2] = {count, !gpio_get(15)};        // sequence number, and 1 while pressed
        uint8_t buf[PAYLOAD];
        memcpy(buf, data, sizeof buf);                   // the Pico is little-endian
        if (nrf_send(buf)) printf("sent %ld %ld\n", (long)data[0], (long)data[1]);
        else               printf("no ACK\n");           // did not arrive after 8 resends
        count++;
        sleep_ms(200);
    }
}
```

`nrf_rx.c` for the receiving side (Fig. 2).

```c
#include <stdio.h>
#include "nrf24.h"

int main(void) {
    stdio_init_all();
    if (!nrf_init(76)) {
        while (true) { printf("nRF24L01+ Hardware not responding\n"); sleep_ms(1000); }
    }
    nrf_open_tx_pipe((const uint8_t[]){0xD2, 0xF0, 0xF0, 0xF0, 0xF0});
    nrf_open_rx_pipe1((const uint8_t[]){0xE1, 0xF0, 0xF0, 0xF0, 0xF0});
    nrf_start_listening();

    gpio_init(15);
    gpio_set_dir(15, GPIO_OUT);
    gpio_put(15, 0);

    while (true) {
        if (nrf_any()) {
            uint8_t buf[PAYLOAD];
            int32_t data[2];
            nrf_recv(buf);
            memcpy(data, buf, sizeof data);
            gpio_put(15, data[1] != 0);
            printf("recv %ld %ld\n", (long)data[0], (long)data[1]);
        }
    }
}
```

In the same folder put `pico_sdk_import.cmake` (copy the one in `external/` of the SDK) and
`CMakeLists.txt`. The example is for the sending side. For the receiving side, replace `nrf_tx` with `nrf_rx`.

```cmake
cmake_minimum_required(VERSION 3.13)
set(PICO_BOARD pico2 CACHE STRING "Board type")
include(pico_sdk_import.cmake)
project(nrf_tx C CXX ASM)
pico_sdk_init()
add_executable(nrf_tx nrf_tx.c)
target_link_libraries(nrf_tx pico_stdlib hardware_spi)
pico_enable_stdio_usb(nrf_tx 1)
pico_add_extra_outputs(nrf_tx)
```

Point the environment variable `PICO_SDK_PATH` at the SDK folder, and build with the following.

```sh
# bash on WSL2
cmake -B build -DPICO_BOARD=pico2
cmake --build build
```

This makes `build/nrf_tx.uf2`. **Connect the USB while holding down the BOOTSEL button**, and the Pico 2 appears
as a USB drive (the volume name is `RP2350` by default); copy the `.uf2` to it.
If you forget `PICO_BOARD=pico2`, it is built for the Pico (RP2040) and does not run on the Pico 2.
The `sent` and `recv` output goes to the USB serial, so view it with terminal software.

### MicroPython

Copy the `.uf2` of MicroPython for the Pico 2 (download page `RPI_PICO2`, a different file from the one for the Pico)
to the drive that appears when connected with BOOTSEL. Then put **nrf24l01.py** from MicroPython's official library collection
(micropython-lib) on the Pico 2, and in Thonny choose "MicroPython (Raspberry Pi Pico)" and run it.

Sending side (Fig. 1):

```python
import struct, time
from machine import Pin, SPI
from nrf24l01 import NRF24L01, POWER_0, SPEED_250K

spi = SPI(0, sck=Pin(2), mosi=Pin(3), miso=Pin(4))
csn = Pin(5, Pin.OUT, value=1)
ce = Pin(6, Pin.OUT, value=0)
nrf = NRF24L01(spi, csn, ce, channel=76, payload_size=8)
nrf.set_power_speed(POWER_0, SPEED_250K)     # -18dBm, 250kbps
nrf.open_tx_pipe(b"\xe1\xf0\xf0\xf0\xf0")
nrf.open_rx_pipe(1, b"\xd2\xf0\xf0\xf0\xf0")
nrf.stop_listening()

btn = Pin(15, Pin.IN, Pin.PULL_UP)
count = 0
while True:
    pressed = 1 if btn.value() == 0 else 0
    try:
        nrf.send(struct.pack("ii", count, pressed))
        print("sent", count, pressed)
    except OSError:
        print("no ACK")                      # did not arrive after 8 resends
    count += 1
    time.sleep_ms(200)
```

Receiving side (Fig. 2):

```python
import struct
from machine import Pin, SPI
from nrf24l01 import NRF24L01, POWER_0, SPEED_250K

spi = SPI(0, sck=Pin(2), mosi=Pin(3), miso=Pin(4))
csn = Pin(5, Pin.OUT, value=1)
ce = Pin(6, Pin.OUT, value=0)
nrf = NRF24L01(spi, csn, ce, channel=76, payload_size=8)
nrf.set_power_speed(POWER_0, SPEED_250K)
nrf.open_tx_pipe(b"\xd2\xf0\xf0\xf0\xf0")
nrf.open_rx_pipe(1, b"\xe1\xf0\xf0\xf0\xf0")
nrf.start_listening()

led = Pin(15, Pin.OUT, value=0)
while True:
    if nrf.any():
        count, pressed = struct.unpack("ii", nrf.recv())
        led.value(pressed)
        print("recv", count, pressed)
```

The C/C++ programs were confirmed in this environment to build through to the `.uf2` with `PICO_BOARD=pico2`
(`nrf_tx`, `nrf_rx` and `nrf_burst` below). **They have not been run on hardware**
(operation connected to an nRF24L01+ is not verified). The MicroPython was not run either (not verified).

- The output is set to the smallest, **POWER_0 (−18 dBm = about 16 µW)**. For two boards on a desk it reaches far enough, and
  it is less likely to disturb nearby wireless LAN. The default of the MicroPython driver is 0 dBm (1 mW), and the C code writes −18 dBm directly to RF_SETUP
- **The speed is 250kbps**. The slower, the better the receive sensitivity. One packet is a preamble of 1 byte (a mark at the head the receiving side uses to synchronize) +
  address 5 bytes + control 9 bits + data 8 bytes + CRC 2 bytes (a code for checking that finds errors) = **137 bits**
  (8 + 40 + 9 + 64 + 16), which at
  250kbps is **about 0.55 ms** (calculated value). It sends every 200 ms, so the radio waves are out for less than 0.3% of the time
- If at the start `nrf_init()` returns false and `nRF24L01+ Hardware not responding` is printed
  (in MicroPython, `NRF24L01(...)` raises an `OSError` with the same text),
  suspect the SPI wiring (MOSI and MISO are often swapped) or the 3.3 V. If only the communication fails now and then,
  suspect the bypass capacitors

## Instrument settings

The radio waves are viewed on a tinySA Ultra (ULTRA mode, up to 6 GHz. 2476 MHz is above the 800 MHz upper limit of normal mode). An ordinary packet ends in 0.55 ms and shows up only
as a dot in one sweep, so **the sending side keeps sending a packet every 5 ms, and they are piled up with MAX HOLD on the tinySA
(a display that holds the peaks)** to check the frequency and strength. The module runs in its ordinary way of use
(within the Giteki), with no special test transmission. **Stop after 5 seconds**. Run only this on the Pico of the sending side
(for C/C++, put `nrf_burst.c` in the same folder as `nrf24.h`, change the names in the `CMakeLists.txt` above, and build).

### C/C++ (Pico SDK)

```c
#include "nrf24.h"

int main(void) {
    if (!nrf_init(76)) return 1;
    nrf_open_tx_pipe((const uint8_t[]){0xE1, 0xF0, 0xF0, 0xF0, 0xF0});

    absolute_time_t end = make_timeout_time_ms(5000);   // stop after 5 seconds
    int32_t n = 0;
    while (absolute_time_diff_us(get_absolute_time(), end) > 0) {
        int32_t data[2] = {n++, 0};
        uint8_t buf[PAYLOAD];
        memcpy(buf, data, sizeof buf);
        nrf_send(buf);                                  // keep sending even with no receiver
        sleep_ms(5);
    }
    while (true) tight_loop_contents();
}
```

### MicroPython

```python
import time, struct
from machine import Pin, SPI
from nrf24l01 import NRF24L01, POWER_0, SPEED_250K

spi = SPI(0, sck=Pin(2), mosi=Pin(3), miso=Pin(4))
nrf = NRF24L01(spi, Pin(5, Pin.OUT, value=1), Pin(6, Pin.OUT, value=0), channel=76, payload_size=8)
nrf.set_power_speed(POWER_0, SPEED_250K)   # -18dBm, 250kbps
nrf.open_tx_pipe(b"\xe1\xf0\xf0\xf0\xf0")
t0 = time.ticks_ms()
n = 0
while time.ticks_diff(time.ticks_ms(), t0) < 5000:   # stop after 5 seconds
    try:
        nrf.send(struct.pack("ii", n, 0))
    except OSError:
        pass                     # keep sending even with no receiver
    n += 1
    time.sleep_ms(5)
```

With no receiving side, one transmission continues until the 8 resends are done, taking about 19 ms
(calculated as 9 × 0.55 ms + 8 × a wait of 1.75 ms). Sending every 5 ms is possible when the receiving side returns an ACK;
when there is none, one cycle stretches to about 25 ms. The radio waves are still going out, so the MAX HOLD peak piles up in the same place.

| Item | Setting |
| --- | --- |
| Center / span | 2476 MHz / 10 MHz |
| RBW | 100 kHz |
| Points | 450 |
| REF | −20 dBm |
| Antenna | The antenna supplied with the tinySA Ultra, 30 cm from the module |
| Display | MAX HOLD (piles up the peaks during the 5 seconds of sending) |
| Markers | peak |

![Spectrum analyzer screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/09-rf/spectrum/17-nrf24-pico.svg)

<details><summary>Figure source (spectrum fence)</summary>

```spectrum
# Spectrum analyzer screen (tommie-fence spectrum fence)
title: Fig. 5 RF_CH 76 packets piled up with MAX HOLD (30cm away)
device: tinysa-ultra
unit: dBm
center: 2476MHz
span: 10MHz
points: 450
rbw: 100kHz
ref: -20dBm
signal: sine 2476MHz -48dBm
markers: [peak]
```

</details>

- The position of the peak is **2400 + 76 = 2476 MHz**. Changing RF_CH by 1 moves it by 1 MHz
- The rough guide for the height is the output of −18 dBm minus the free-space loss over 30 cm. The wavelength is
  3×10⁸ ÷ 2476 MHz = 12.1 cm, the loss is 20 log₁₀(4π (π is pi) × 0.3 m ÷ 0.121 m) ≈ **29.9 dB**,
  and assuming a gain of 0 dBi for both antennas, **−18 − 29.9 ≈ −48 dBm** (rough guide).
  In reality it moves by about ±10 dB with the direction of the antenna and reflections from the desk and hands
- The real peak spreads to a little under 1 MHz with 250kbps GFSK (a modulation that sends 0 and 1 by shifting the frequency), but on a screen at RBW 100 kHz it looks like a single peak.
  The wide peaks of wireless LAN (20 MHz wide) may also appear beside it

## Values to check

| Measure | Expected value |
| --- | --- |
| LED on the receiving side | Lit only while SW1 is pressed |
| Output of the sending side | `sent 0 0`, `sent 1 0` … every 200 ms. `no ACK` when the receiving side is turned off |
| Output of the receiving side | The same sequence numbers as the sending side, in order with none missing |
| Current of D1 | About 3.9 mA (calculated value) |
| Length of one packet | 137 bits, about 0.55 ms at 250kbps (calculated value) |
| Frequency of the tinySA peak | 2.476 GHz (2400 MHz + RF_CH 76) |
| Height of the tinySA peak | About −48 dBm (−18 dBm, 30 cm, rough guide) |
| Remove the bypass capacitors C1 and C2 | The communication breaks off and `no ACK` increases (depends on the part and the length of the wiring) |

## Parts

| Part | Value / part number | Notes |
| --- | --- | --- |
| U1 | Raspberry Pi Pico 2 × 2 | Write the C/C++ `.uf2` or MicroPython |
| U2 | nRF24L01+ module × 2 | **One with the Giteki mark and number**. A small type with a PCB antenna |
| C1 | 10 µF electrolytic × 2 | Right beside the VCC and GND pins of the module |
| C2 | 0.1 µF ceramic × 2 | Same as above |
| SW1 | Tactile switch | Sending side |
| R1 | 330 Ω | Receiving side |
| D1 | Red LED | Receiving side |
| Power supply | USB 5 V → 3.3 V of the Pico 2 | The supply of the nRF24L01+ is 1.9–3.6 V, so it is taken from the 3V3 of the Pico 2 |
| Instrument | tinySA Ultra ZS405 | For checking Fig. 5 |

## Verification with LTspice

This exercise is **out of scope for SPICE**: the 2.4 GHz part exists only inside the nRF24L01+ module, the circuit on the breadboard is SPI, power, and the DC and digital signals of the LED and button, and its behavior depends on the SPI program and measurement of the radio waves.
Only the numbers set by the circuit were checked by arithmetic. There is no deck.

<details><summary>Results table</summary>

| What to check | Value in the text | Arithmetic value | Verdict |
| --- | --- | --- | --- |
| Current of D1 | About 3.9 mA ((3.3 V − 2.0 V) ÷ 330 Ω) | 3.94 mA | Agrees |
| Output −18 dBm | About 16 µW | 15.8 µW | Agrees |
| Free-space loss over 30 cm (2476 MHz) | 29.9 dB, peak height about −48 dBm | 29.86 dB, −47.9 dBm | Agrees |

</details>

The effect of the bypass capacitors (10 µF + 0.1 µF), the current jump when transmitting, the success of the communication and the shape of the tinySA peak depend on the real thing and cannot be checked by circuit calculation.

## Verification with the program (not applicable)

The MicroPython version uses the external library `nrf24l01` and a radio partner (another Pico 2), so it has not been checked with a model on a PC. The C version needs a radio partner too, so it has not been checked either. Check it on hardware with two boards, a sending side and a receiving side.

## Sources

Original work. The frequency, supply voltage, output, register addresses and bits, and SPI commands of the nRF24L01+ are from Nordic Semiconductor, "nRF24L01+ Single Chip 2.4 GHz Transceiver
Product Specification v1.0" (Table 20, Table 28). The C/C++ code was written by checking that procedure against
[nrf24l01 of micropython-lib](https://github.com/micropython/micropython-lib/tree/master/micropython/drivers/radio/nrf24l01).
The MicroPython driver and the SPI assignment for the Pico are from
nrf24l01 of micropython-lib (nrf24l01.py, nrf24l01test.py). The pin order of the Pico 2 and the current of the 3V3 pin are from Raspberry Pi, "Raspberry Pi Pico 2 Datasheet".
How to look up the Giteki number is from the Ministry of Internal Affairs and Communications' "search for equipment that has received technical conformity certification" (技術基準適合証明等を受けた機器の検索).
