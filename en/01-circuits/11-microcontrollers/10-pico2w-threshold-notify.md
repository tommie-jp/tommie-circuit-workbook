---
book: circuits
chapter: 11
id: 11-10
title: Threshold Notification with the Pico 2 W
tier: 200
source: 自作
era: 今
ja: bf9dbd9890b43031d280be2b0767710decd53b1e
---

# 11-10 Threshold Notification with the Pico 2 W

The Pico 2 W is a Pico 2 board with a Wi-Fi (wireless LAN) chip (Infineon CYW43439) added, and its pinout is the same as the Pico 2.
The Pico 2 W reads the CdS divider of 11-3 unchanged, and **when it gets dark, it sends a one-line notice to a PC on the same LAN**.
It sends with UDP (the simplest way to send: one packet, without waiting for a reply from the other side).

With a single threshold, a stream of "dark" and "bright" notices comes out every time the voltage wanders around the threshold.
So **the threshold for getting dark (0.5 V) and the threshold for returning to bright (1.0 V) are separate** (hysteresis, the same idea as the Schmitt trigger in 10-9).

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/circuit/10-pico2w-threshold-notify.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 CdS divider on ADC0 (GP26) of a Pico 2 W, as 11-3
parts:
  U1: pico2-w 3,4
  P3V3: vcc 6,1.8 3.3V
  P3V3: vcc 5,1.8 3.3V
  CDS1: photoresistor 6,1.8 6,3.8 GL5528 l=$\mathrm{CDS1}$
  R1: resistor 6,3.8 6,5.8 10k
  G1: ground 6,5.8
wires:
  - U1.3V3 -| 5,1.8
  - U1.GP26 -| 6,3.8
style:
  pitch: 1.2
```

</details>

- The circuit is the same as 11-3. GP26 (ADC0) reads a divider with the CdS cell (GL5528) on the 3.3 V side and R1 (10 kΩ (ohms)) on the GND side. The darker it is, the lower the voltage
- From the rough guide in the table of 11-3, it is about 1.65 V indoors (CdS about 10 kΩ) and about 0.16 V in total darkness (about 200 kΩ). The threshold of 0.5 V is reached when the CdS is about 56 kΩ,
  and 1.0 V when it is about 23 kΩ (calculated: 10 kΩ × (3.3 V − V) ÷ V)
- On the Pico 2 W, GP23 to GP25 and GP29 are used to talk to the wireless chip (Pico 2 W datasheet). GP26 can be used as it is

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/breadboard/10-pico2w-threshold-notify.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 As 11-3, with a Pico 2 W for the Pico 2
board: full
parts:
  MCU: pico2-w @ h5
  W1:
    type: usb-cable
    from: MCU.USB
  CDS1: photoresistor b33 b30 GL5528 cap=right
  R1: resistor c30 c40 10k
  SC:
    type: device
    at: top
    label: AD3 Scope
    pins: [1+, 1-]
wires:
  - MCU.3V3 -- +t9 red
  - MCU.GND38 -- -t7 black
  - +t33 -- a33 red
  - MCU.GP26 -- e30 yellow [v-48, h310, v92]
  - d40 -- -t40 black
  - SC.1+ -- a30 yellow [v10, h-80, v92]
  - SC.1- -- -t42 black
```

</details>

- The wiring is the same as Fig. 2 of 11-3; just plug in a Pico 2 W in place of the Pico 2. The Pico 2 W is also powered over USB (a PC or a USB adapter)
- On the AD3 only the Scope is used. Connect 1+ to the divider point (`a30` in column 30) and 1− to the top − rail
- The current through the breadboard is 3.3 V ÷ 11 kΩ ≈ 0.3 mA even when it is bright (CdS about 1 kΩ)

## Parts

| Symbol | Part | Value |
| --- | --- | --- |
| U1 | Microcontroller | Raspberry Pi Pico 2 W (powered over USB) |
| CDS1 | CdS cell (resistance changes with light) | GL5528 |
| R1 | Resistor (divider) | 10 kΩ |
| — | PC | A PC on the same Wi-Fi (LAN). Receives on UDP port 5005 |
| — | Instrument | Scope of the Analog Discovery 3 (1+ = divider point, 1− = GND) |

## Instrument settings

The instrument is the AD3 oscilloscope (Scope). Cover the CdS cell with your hand, uncover it 1.2 s later, catch the voltage with Single, and see **the times at which it crosses the two thresholds**.
The program reads every 0.1 s, so the notice comes out within 0.1 s after a threshold is crossed.

| Item | Value |
| --- | --- |
| Power | USB of the Pico 2 W (Supplies on the AD3 is not used) |
| CH1 (1+) | Divider point (GP26). 500 mV/div, 0 V one division up from the bottom |
| Time range | 200 ms/div (2 s per screen) |
| Trigger | Falling edge of CH1, 0.5 V (the dark threshold), Single. Place the trigger point two divisions from the left |
| Cursors | X1 at 0 (where it falls below 0.5 V = the trigger point), X2 where it rises above 1.0 V (about 1.17 s) |

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/01-circuits/11-microcontrollers/scope/10-pico2w-threshold-notify.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 Below 0.5V sends dark, above 1.0V bright
time: 200ms/div
trigger: ch1 falling 0.5V at -3div
ch1: {wave: = 1.65V - 1.49V * step(t) + 1.49V * step(t - 1.2s) | rc 50ms, range: 500mV/div, position: -3div}
cursors: [0, 1.17s]
measure: [vmax, vmin]
notes:
  - text 0 0.5V: sends dark (fell below 0.5 V)
  - text 1.17s 1V: sends bright (rose above 1.0 V)
```

</details>

- Before covering it is about 1.65 V, and while covered about 0.16 V (the same as 11-3). The motion of the hand and the lag of the CdS cell are drawn as a smooth change with a time constant of 50 ms (the figure shows the ideal shape)
- Going down, the notice is sent where the voltage falls below 0.5 V (X1); going up, where it rises above 1.0 V (X2). Between 0.5 and 1.0 V the state does not change, so even if the voltage wanders there is one notice each
- It was covered for 1.2 s. With the time constant of the figure, it takes 50 ms × ln(1.49 ÷ 0.34) ≈ 74 ms from covering to falling below 0.5 V, and 50 ms × ln(1.49 ÷ 0.65) ≈ 41 ms from uncovering to rising above 1.0 V, so X2 is at 1.2 s − 74 ms + 41 ms ≈ 1.17 s (calculated)

## Program

Replace the network name (SSID), the password and the IP address of the PC to notify with your own.
On the PC, listen on UDP port 5005 with `nc -ul 5005` (Linux, macOS) or similar, and each line that arrives is shown.

### C/C++ (Pico SDK)

<!-- program: skip -->
```c
#include <stdio.h>
#include <string.h>
#include "pico/stdlib.h"
#include "pico/cyw43_arch.h"
#include "hardware/adc.h"
#include "lwip/udp.h"

#define WIFI_SSID     "your-ssid"
#define WIFI_PASSWORD "your-password"
#define PC_IP         "192.168.1.10"   // PC to notify (same LAN)
#define PC_PORT       5005
#define DARK_V        0.5f             // below this it is "dark"
#define BRIGHT_V      1.0f             // above this it returns to "bright"

static void notify(struct udp_pcb *pcb, const ip_addr_t *dst, const char *msg) {
    size_t len = strlen(msg);
    cyw43_arch_lwip_begin();                       // lock while touching lwIP
    struct pbuf *p = pbuf_alloc(PBUF_TRANSPORT, len, PBUF_RAM);
    if (p != NULL) {
        memcpy(p->payload, msg, len);
        udp_sendto(pcb, p, dst, PC_PORT);
        pbuf_free(p);
    }
    cyw43_arch_lwip_end();
    printf("%s\n", msg);
}

int main(void) {
    stdio_init_all();
    if (cyw43_arch_init()) {
        printf("cyw43 init failed\n");
        return 1;
    }
    cyw43_arch_enable_sta_mode();
    while (cyw43_arch_wifi_connect_timeout_ms(WIFI_SSID, WIFI_PASSWORD,
                                              CYW43_AUTH_WPA2_AES_PSK, 30000)) {
        printf("connect failed, retry\n");
    }
    adc_init();
    adc_gpio_init(26);
    adc_select_input(0);

    struct udp_pcb *pcb = udp_new();
    ip_addr_t dst;
    ipaddr_aton(PC_IP, &dst);
    bool dark = false;
    char msg[32];
    while (true) {
        float v = adc_read() * 3.3f / 4096.0f;
        if (!dark && v < DARK_V) {                 // bright -> dark
            dark = true;
            snprintf(msg, sizeof msg, "dark %.2f V", (double)v);
            notify(pcb, &dst, msg);
        } else if (dark && v > BRIGHT_V) {         // dark -> bright
            dark = false;
            snprintf(msg, sizeof msg, "bright %.2f V", (double)v);
            notify(pcb, &dst, msg);
        }
        sleep_ms(100);
    }
}
```

- `CMakeLists.txt` has the same form as in 11-2, with `PICO_BOARD` set to `pico2_w` and `target_link_libraries` set to
  `pico_stdlib hardware_adc pico_cyw43_arch_lwip_threadsafe_background`. The lwIP settings file `lwipopts.h` is needed;
  copy `pico_w/wifi/lwipopts_examples_common.h` from [pico-examples](https://github.com/raspberrypi/pico-examples) and use it
- Reconnect until `cyw43_arch_wifi_connect_timeout_ms()` returns 0. Wrap the call to `udp_sendto()` with `cyw43_arch_lwip_begin()` and `end()`
  (the wireless processing runs in the background as interrupts, and this keeps it from touching lwIP at the same time)

### MicroPython

Write the MicroPython build for the Pico 2 W (the `RPI_PICO2_W` version) to the board first.

```python
import network
import socket
import time
from machine import ADC, Pin

SSID = "your-ssid"
PASSWORD = "your-password"
PC = ("192.168.1.10", 5005)   # PC to notify (same LAN)
DARK_V = 0.5                  # below this it is "dark"
BRIGHT_V = 1.0                # above this it returns to "bright"

wlan = network.WLAN(network.STA_IF)
wlan.active(True)
wlan.connect(SSID, PASSWORD)
while not wlan.isconnected():
    time.sleep(0.5)
print("connected", wlan.ifconfig()[0])

sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
adc = ADC(Pin(26))
dark = False
while True:
    v = adc.read_u16() * 3.3 / 65535
    if not dark and v < DARK_V:            # bright -> dark
        dark = True
        msg = "dark %.2f V" % v
        sock.sendto(msg.encode(), PC)
        print(msg)
    elif dark and v > BRIGHT_V:            # dark -> bright
        dark = False
        msg = "bright %.2f V" % v
        sock.sendto(msg.encode(), PC)
        print(msg)
    time.sleep(0.1)
```

## Values to check

| Measure | Expected value |
| --- | --- |
| On start-up, when it joins the Wi-Fi | `connected 192.168.…` (the assigned address) |
| Cover the CdS cell | one line like `dark 0.16 V` arrives at the PC (within 0.1 s) |
| Take your hand away | one line like `bright 1.65 V` arrives at the PC |
| While it stays covered or stays bright | nothing arrives (it sends only when the state changes) |

If nothing arrives, check that the firewall of the PC is not blocking UDP port 5005, and that the PC and the Pico 2 W are on the same network.
UDP does not confirm delivery, so if the notice must get through, have the PC send a reply and resend when none comes.

## Verification with LTspice

`sim/10-pico2w-threshold-notify.cir` reads the voltage of the divider of 11-3 with the CdS cell at four values, 10 kΩ, 200 kΩ, 56 kΩ and 23 kΩ, and checks the CdS resistance that gives the thresholds of 0.5 V and 1.0 V.
The CdS cell is represented by a resistor (the same rough-guide values as 11-3). These are not measured values.

<details><summary>Results table</summary>

| Item | Value in the text | LTspice | Verdict |
| --- | --- | --- | --- |
| Voltage indoors (CdS 10 kΩ) | about 1.65 V | 1.65 V | Agrees |
| Voltage in total darkness (CdS 200 kΩ) | about 0.16 V | 0.157 V | Agrees |
| Voltage at CdS 56 kΩ | 0.5 V (threshold) | 0.500 V | Agrees |
| Voltage at CdS 23 kΩ | 1.0 V (threshold) | 1.000 V | Agrees |

</details>

The cursor times were checked by arithmetic (with the figure's time constant of 50 ms, it falls below 0.5 V 73.9 ms after covering and rises above 1.0 V 41.5 ms after uncovering; X2 = 1.2 s − 73.9 ms + 41.5 ms = 1.168 s).

## Verification with the program

The MicroPython version was run on a PC. The ADC reading was 1.65 V until 1.0 s, 0.16 V until 2.0 s and 1.65 V after that,
and `network` and `socket` were replaced by stand-ins that only record the destination and the content of what was sent (`npm run pico:test`). **It has not yet been tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| Content and number of sends | only two, `dark 0.16 V` and `bright 1.65 V`. Destination 192.168.1.10, port 5005 | MicroPython: stub of `machine` |
| Time of sending | within 0.1 s after it gets dark, within 0.1 s after it gets bright | MicroPython: stub of `machine` |

Not checked: the C/C++ version (not extracted because there is no mock of the wireless chip and lwIP; its build was not checked either); real Wi-Fi; whether UDP arrives

## Sources

Original work. That GP23 to GP25 and GP29 are used for the wireless chip comes from the [Pico 2 W datasheet](https://datasheets.raspberrypi.com/picow/pico-2-w-datasheet.pdf).

References: [pico-examples (pico_w/wifi)](https://github.com/raspberrypi/pico-examples), [MicroPython network.WLAN](https://docs.micropython.org/en/latest/library/network.WLAN.html), [User Datagram Protocol (Wikipedia, Japanese)](https://ja.wikipedia.org/wiki/User_Datagram_Protocol)
