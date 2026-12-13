---
book: analog-discovery
chapter: 7
id: 7-21
title: Characteristics of the Pico ADC (linearity and noise)
tier: 200
source: 自作 (計器の操作は Digilent の Using the Waveform Generator・Using the Oscilloscope)
board: BB
ja: ecf6cc98deb2723f7fb60890d344f65012396b72
---

# 7-21 Characteristics of the Pico ADC (linearity and noise)

Use the AD3 to find out how accurately the ADC of the Raspberry Pi Pico 2 (the 12-bit, 500 kS/s ADC of the RP2350) turns an input voltage into a code.
**Wavegen** W1 feeds a slow 0.1–3.2 V triangle wave into GP26 (ADC0), and **Scope** CH1 reads the same point as the "true voltage".
The Pico 2 reads at 10 kS/s for 60 s and sends the count of each code (a histogram), the mean and the standard deviation over USB serial.
A triangle wave passes every voltage at the same speed, so with an ideal ADC **every code comes out the same number of times** (the code density test).
The unevenness of the counts is the DNL (differential nonlinearity, the error in the width of one code), and the standard deviation with a DC input is the noise.
11-3 of the circuits book used the ADC. Here the ADC itself is measured.

## Schematic

![Schematic](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/circuit/21-pico-adc-linearity.svg)

<details><summary>Figure source (circuit fence)</summary>

```circuit
# Schematic (tommie-fence circuit fence)
title: Fig. 1 Pico 2 ADC0 (GP26) and Scope read the Wavegen voltage
parts:
  U1: pico2 3,6
  G2: ground 5,5.2 r270
  G3: ground 5,3.2 r270
  R1: resistor 6,6 9,6 1k
  C1: capacitor 6,6 6,8 100n
  G1: ground 6,8
  AD:
    type: device
    at: 12,5.6
    label: AD3
    pins: [2+, 1+, W1, 1-, 2-, GND]
  G4: ground 10.5,8
wires:
  - U1.GP26 -- 6,6
  - U1.AGND -| 5,5.2
  - U1.GND38 -| 5,3.2
  - U1.ADC_VREF -| 9.5,4.4
  - 9.5,4.4 |- AD.2+
  - 6,6 -- 6,4.8
  - 6,4.8 -- 8,4.8
  - 8,4.8 |- AD.1+
  - AD.W1 -| 9,6
  - AD.1- -| 10.5,8
  - AD.2- -| 10,8
  - AD.GND -| 9.5,8
  - 9.5,8 -- 10,8 -- 10.5,8
style:
  grid: on
  pitch: 1.2
```

</details>

- R1 (1 kΩ (kilohm)) is protection. W1 can put out up to ±5 V, so even if a wrong setting goes above 3.3 V, the current into GP26 is held to (5 − 3.3) / 1 kΩ = 1.7 mA
- C1 (100 nF) supplies the current at the moment the ADC takes a sample. The time constant of R1 and C1 is 0.1 ms, which delays the 3.3 Hz triangle wave by only 0.1 ms
- **Put Scope 1+ after R1 (on GP26).** The input impedance of the ADC is at least 100 kΩ (datasheet), so the drop across R1 can be 1 % at worst,
  but 1+ reads the same point, so both sides of the comparison see the same voltage
- **The ADC scale is set by ADC_VREF** (pin 35). The Pico 2 makes it by filtering 3.3 V through 200 Ω and 2.2 µF (microfarads), and the ADC consumption (about 150 µA) lowers it by about 30 mV
  (Pico 2 datasheet). 2+ reads ADC_VREF, and the value is used to convert codes to voltages

## Wiring diagram

![Breadboard wiring diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/breadboard/21-pico-adc-linearity.svg)

<details><summary>Figure source (breadboard fence)</summary>

```breadboard
# Breadboard wiring diagram (tommie-fence breadboard fence)
title: Fig. 2 On the breadboard (Pico 2 powered from USB)
board: full
parts:
  MCU: pico2 @ h5
  W1:
    type: usb-cable
    from: MCU.USB
  R1: resistor d27 d31 1k
  C1: capacitor c27 c29 100n cap=right
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [2+, 1+, W1, GND, 1-, 2-]
wires:
  - b14 -- b27 yellow
  - a29 -- -t29 black
  - a7 -- -t7 black
  - a12 -- -t12 black
  - AD.2+ -- a10 white
  - AD.1+ -- a27 yellow
  - AD.W1 -- a31 orange
  - AD.GND -- -t34 black
  - AD.1- -- -t35 black
  - AD.2- -- -t36 black
```

</details>

The Pico 2 sits at h5 (USB on the left). In the upper row, column 14 is GP26 (pin 31), column 10 is ADC_VREF (pin 35), column 12 is AGND (pin 33) and column 7 is GND (pin 38).
GP26 is brought out to the right with b14–b27 (yellow), and R1 (d27–d31) and C1 (c27–c29) sit at column 27. The other end of C1 goes from a29 to −t.
AGND and GND are joined at −t, and GND, 1− and 2− of the AD3 also go to −t. W1 goes to a31, 1+ to a27 and 2+ to a10.

## Instrument settings

| Instrument | Setting |
| --- | --- |
| Wavegen | W1 = Triangle, 3.3 Hz, Amplitude 1.55 V, Offset 1.65 V (0.1–3.2 V). **Check Amplitude and Offset before turning the output on** |
| Scope | CH1 (GP26) and CH2 (ADC_VREF) both 500 mV/div, Time 50 ms/div. Add Maximum, Minimum, Frequency and Average in Measure |
| For the noise | Change W1 to DC 1.65 V and take 60 s with the same program |

3.3 Hz does not divide 10 kS/s evenly (3030.3 samples per period), so the voltages the samples land on shift from period to period, and in 60 s every code is hit evenly.

![Oscilloscope screen](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/scope/21-pico-adc-linearity.svg)

<details><summary>Figure source (scope fence)</summary>

```scope
# Oscilloscope screen (tommie-fence scope fence)
title: Fig. 3 GP26 triangle (CH1, 0.1–3.2 V) and ADC_VREF (CH2)
time: 50ms/div
trigger: ch1 rising 1.65V
ch1: {wave: triangle 3.3Hz 1.55V offset 1.65V, range: 500mV/div, position: -3.3div}
ch2: {wave: dc 3.27V, range: 500mV/div, position: -3.3div}
cursors: [-75.76ms, 75.76ms]
measure: [vmax, vmin, freq]
```

</details>

The 3.27 V of CH2 is a rough guide (3.3 V lowered by 30 mV). Read the real value and use it in place of 3.27 V in the equations below.

## Pico 2 program

C/C++ (Pico SDK) comes first, MicroPython second (same behavior). Both read 600,000 times at 10 kS/s and
print on the first line the number of samples, the mean, the standard deviation (in codes) and the mean converted to a voltage on the 3.3 V scale, followed by "code count" lines for the codes that appeared.

### C/C++ (Pico SDK)

```c
#include <stdio.h>
#include <math.h>
#include "pico/stdlib.h"
#include "hardware/adc.h"

#define RATE_HZ   10000u
#define PERIOD_US (1000000u / RATE_HZ)   // once every 100 µs
#define N_SAMPLES (RATE_HZ * 60u)        // 60 s
static uint32_t hist[4096];              // count for each code

int main(void) {
    stdio_init_all();
    adc_init();
    adc_gpio_init(26);                   // GP26 = ADC0
    adc_select_input(0);
    sleep_ms(3000);                      // time to open the USB serial

    double sum = 0.0, sum2 = 0.0;
    uint64_t next = time_us_64();
    for (uint32_t i = 0; i < N_SAMPLES; i++) {
        next += PERIOD_US;
        while (time_us_64() < next) tight_loop_contents();
        uint16_t code = adc_read() & 0x0fff;
        hist[code]++;
        sum += code;
        sum2 += (double)code * code;
    }
    double mean = sum / N_SAMPLES;
    double sd = sqrt(sum2 / N_SAMPLES - mean * mean);
    printf("N %lu mean %.2f sd %.2f V %.4f\n",
           (unsigned long)N_SAMPLES, mean, sd, mean * 3.3 / 4096.0);
    for (int c = 0; c < 4096; c++)
        if (hist[c]) printf("%d %lu\n", c, (unsigned long)hist[c]);
    while (true) tight_loop_contents();
}
```

`CMakeLists.txt` has the same form as in 7-3: write `pico_stdlib hardware_adc` in `target_link_libraries`
and send the output to USB serial with `pico_enable_stdio_usb(<name> 1)`. Build and flash as in 7-3 (`PICO_BOARD=pico2`).

### MicroPython

```python
from machine import ADC, Pin
import math
import time

RATE_HZ = 10_000
PERIOD_US = 1_000_000 // RATE_HZ        # once every 100 µs
N_SAMPLES = RATE_HZ * 60                # 60 s

adc = ADC(Pin(26))                      # GP26 = ADC0
hist = [0] * 4096
time.sleep(3)                           # time to open the serial

s = 0
s2 = 0
nxt = time.ticks_us()
for i in range(N_SAMPLES):
    nxt = time.ticks_add(nxt, PERIOD_US)
    d = time.ticks_diff(nxt, time.ticks_us())
    if d > 0:
        time.sleep_us(d)
    code = adc.read_u16() >> 4          # read_u16 is the value stretched to 0-65535
    hist[code] += 1
    s += code
    s2 += code * code

mean = s / N_SAMPLES
sd = math.sqrt(s2 / N_SAMPLES - mean * mean)
print('N %d mean %.2f sd %.2f V %.4f' % (N_SAMPLES, mean, sd, mean * 3.3 / 4096))
for c in range(4096):
    if hist[c]:
        print(c, hist[c])
```

In MicroPython the interval grows when one pass does not fit in 100 µs (with the code density test uneven intervals do not change the result, but the run takes longer than 60 s; rough guide).

## Parts

| Part | Value / part number | Note |
| --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | Powered from USB. ADC0 = GP26 |
| R1 | 1 kΩ | Protection. 1.7 mA and 2.9 mW even if W1 is at 5 V |
| C1 | 100 nF (104) | Ceramic. Supplies the current at the moment of sampling |
| Power supply | USB 5 V (the 3.3 V of the Pico 2 is made on its board) | The AD3 Supplies are not used |

## Values to check

Calculated values and rough guides. 1 LSB = 3.3 V / 4096 = 0.806 mV (with ADC_VREF at 3.3 V).

| Measure | Expected value | What it shows |
| --- | --- | --- |
| CH1 maximum, minimum and frequency | 3.20 V, 0.100 V, 3.300 Hz | The voltage into the ADC (the true value) |
| CH2 (ADC_VREF) | around 3.27 V (rough guide) | The ADC scale. Code = 4096 × V / ADC_VREF |
| Range of codes from the triangle wave | 124–3972 (3.3 V scale), 125–4008 (3.27 V) | ADC_VREF can be worked back from the end codes |
| Count per code | 600,000 / 3848 ≈ 156 (spread of ±8 % at 1σ (sigma)) | Count / 156 − 1 is the DNL. A code beyond ±0.5 has the wrong width |
| Mean at DC 1.65 V | 2048 (3.3 V), 2067 (3.27 V) | The slope error in Fig. 4 (18.8 LSB) |
| Standard deviation at DC 1.65 V | 1–2 LSB rms (rough guide) | The noise. The ENOB of 9–9.5 bits (datasheet) converted to noise and distortion is 2.3–1.6 LSB rms |

![Graph](https://tommie-jp.github.io/tommie-circuit-workbook/en/02-analog-discovery/07-logic/graph/21-pico-adc-linearity.svg)

<details><summary>Figure source (graph fence)</summary>

```graph
# Graph (tommie-fence graph fence)
title: Fig. 4 Error vs 4096 × V / 3.3 — VREF 3.27 V tilts it
x: Input voltage V 0..3.3
y: Error LSB -10..40
lines:
  ADC_VREF 3.300 V (ideal) LSB: 0*x
  ADC_VREF 3.270 V LSB: 4096*x/3.27 - 4096*x/3.3
notes:
  - mark 0.1
  - mark 1.65
  - mark 3.2
```

</details>

**How to read the linearity**: set W1 to DC, step it from 0.1 V to 3.2 V in 0.1 V steps, and plot the mean code at each point against the CH1 voltage.
The deviation from a straight line is the INL (integral nonlinearity). A difference in ADC_VREF shows up as a slope (gain error), so fit a straight line first and look at what remains.
The RP2350 datasheet does not yet give INL and DNL values ("Details to follow"). The measured values are the characteristics of the chip you have.
**If it does not work**: if the counts stick at 0 or 4095, check the GP26 wiring or the W1 amplitude; if the mean differs a lot from CH1, check the connection between AGND and GND.

## Verification with LTspice

`02-analog-discovery/07-logic/sim/21-pico-adc-input.cir`. The W1 triangle wave (3.3 Hz, 0.1–3.2 V) → R1 → GP26 and C1, with the ADC input modeled as a resistor R<sub>in</sub> (assumption).

<details><summary>Results table</summary>

| Value in the text | LTspice | Verdict |
| --- | --- | --- |
| Delay 0.1 ms (time constant of R1 and C1) | 0.101 ms (R<sub>in</sub> 100 MΩ) | agrees |
| GP26 swing 0.1–3.2 V | 0.101–3.199 V (R<sub>in</sub> 100 MΩ) | agrees |
| About 1 % lower with the worst-case input impedance of 100 kΩ | top 3.167 V (−1.0 %), delay 0.91 ms | agrees (1+ reads the same point, so the comparison sees the same voltage) |

</details>

The count of 156 per code and the errors of 18.8 LSB and 36.4 LSB are arithmetic (600,000 / (3972 − 124), 4096 × V × (1/3.27 − 1/3.3)).

## Verification with the program

The program in the text was run on a PC and the same quantities as in the tables of the text were compared (`npm run pico:test`). **Not yet tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| ADC setup | GP26 is set to ADC and input 0 is selected | C: Pico SDK mock; MicroPython: `machine` stub |
| Sample interval and count | 600,000 times every 100 µs (10 kS/s), 60 s after a 3 s wait | C: Pico SDK mock; MicroPython: `machine` stub |
| Mean, standard deviation and counts | With an input repeating 2047, 2048, 2049, 2048: mean 2048.00, sd 0.71, counts 150,000, 300,000, 150,000 | C: Pico SDK mock; MicroPython: `machine` stub |

Not checked: the real noise and nonlinearity of the ADC (the mock only returns the values it is given).

## Sources

Original work. Instrument names and operation from Digilent's
[Using the Waveform Generator](https://digilent.com/reference/test-and-measurement/guides/waveforms-waveform-generator) and
[Using the Oscilloscope](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope).
The 12 bits of the ADC, the ENOB (minimum 9, typ 9.5), the 100 kΩ input impedance and the fact that INL and DNL are not given come from
section 12.4 and Table 1685 of the [RP2350 datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf);
how ADC_VREF is made (201 Ω and 2.2 µF, a drop of about 30 mV) from section 5.3 of the [Pico 2 datasheet](https://datasheets.raspberrypi.com/pico/pico-2-datasheet.pdf).
See also: [Analog-to-digital converter, DNL and INL (Wikipedia)](https://en.wikipedia.org/wiki/Analog-to-digital_converter)
