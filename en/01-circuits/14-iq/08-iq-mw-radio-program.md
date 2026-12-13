---
book: circuits
chapter: 14
id: 14-8
title: Program for the I/Q MW Radio — Demodulating AM with a PIO LO and a DMA ADC
tier: 300
source: 自作
board: BB
era: 今
ja: f30dd14d402f6df71d50efcfb1f4ae446281aa05
---

# 14-8 Program for the I/Q MW Radio — Demodulating AM with a PIO LO and a DMA ADC

This exercise **reuses as it is** the board of the I/Q medium wave (MW) radio built in 14-7 (bar antenna, Tayloe detector with a 74HC4052, MCP6002 amplifier, LM386),
and writes the Pico 2 program. The program outputs the LO (S0, S1) from the PIO, reads I and Q from the ADC by DMA,
demodulates AM by calculation and turns it into sound with PWM. Tuning picks the sys clock again for each station to bring the LO close to the station, and the remaining offset is removed by calculation.

- The schematic and the wiring diagram are the same as Fig. 1 to Fig. 6 of 14-7, so they are not shown (a circuit repeated from a previous exercise is not shown again; the previous exercise is referred to)
- The oscilloscope screens are also the same as in 14-7, so they are not shown
- The AD3 settings and the instrument screens (the LO on Logic, I and Q on Scope) are also the same as in 14-7, so they are not shown (viewing the content of I on Spectrum is 14-10). What this exercise looks at is the serial output and the sound you hear

**Bringing the LO close to the station — picking the sys clock again for each station.**

If sys is fixed at 150 MHz and divided only by an integer M, the LO can take only the discrete values 150 MHz ÷ 4M.
Near 1602 kHz, M = 23 gives 1630.4 kHz and M = 24 gives 1562.5 kHz; the gap between them is as much as 68 kHz, and the LO is off from the station by nearly 30 kHz.

So **the sys clock itself is picked again for each station**. The sys PLL of the RP2350 is

f<sub>sys</sub> = 12 MHz × FBDIV ÷ PD1 ÷ PD2 (VCO = 12 MHz × FBDIV is 750–1600 MHz, PD1 and PD2 are 1–7)

and there are 157 combinations (FBDIV, PD1, PD2) that keep sys within 100–150 MHz. One of them, paired with an integer M, can put the LO near the station.
At every tuning the program tries all these combinations and chooses **the LO closest to the station among those at least 1 kHz away from it** (the reason for keeping 1 kHz or more away is in the next section).
For all 120 stations from 531 to 1602 kHz, the remaining offset Δf (delta) stays within **1.0–2.9 kHz** (calculated value; the largest is 2.88 kHz at 1503 kHz).

| Station | sys | PLL (VCO ÷ PD1 ÷ PD2) | M | LO | Δf = station − LO |
| --- | --- | --- | --- | --- | --- |
| 531 kHz | 127.200 MHz | 1272 MHz ÷ 5 ÷ 2 | 60 | 530.000 kHz | +1.000 kHz |
| **594 kHz** | **142.800 MHz** | **1428 MHz ÷ 5 ÷ 2** | **60** | **595.000 kHz** | **−1.000 kHz** |
| 693 kHz | 102.400 MHz | 1536 MHz ÷ 5 ÷ 3 | 37 | 691.892 kHz | +1.108 kHz |
| 954 kHz | 129.600 MHz | 1296 MHz ÷ 5 ÷ 2 | 34 | 952.941 kHz | +1.059 kHz |
| 1134 kHz | 126.857 MHz | 888 MHz ÷ 7 ÷ 1 | 28 | 1132.653 kHz | +1.347 kHz |
| 1503 kHz | 102.400 MHz | 1536 MHz ÷ 5 ÷ 3 | 17 | 1505.882 kHz | −2.882 kHz |
| 1602 kHz | 108.857 MHz | 1524 MHz ÷ 7 ÷ 2 | 17 | 1600.840 kHz | +1.160 kHz |

- The table shows calculated values. The figures and numbers of 14-7 are written for **594 kHz** (bold in the table)
- **The ADC is not disturbed when sys changes**. The ADC clock comes from the USB PLL (48 MHz), so picking sys again does not affect it.
  The USB serial port also runs from the same 48 MHz, so it does not drop when you tune
- **PWM runs from sys**, so the division (the wrap value) is recalculated every time sys is picked again. `tune()` in the program does this
- The remaining Δf is removed by calculation. Treating I + jQ as a complex number and multiplying each sample by e<sup>+j2πΔf (pi) t</sup> rotates it back so that the station lands exactly on 0 Hz (a numerical oscillator)

**Why the LO is kept at least 1 kHz away from the station.**

An offset Δf of 0 looks best, but the LO is deliberately kept 1 kHz or more away.
I and Q carry **DC** from the offset of the amplifier (up to ±4.5 mV for the MCP6002; the first stage multiplies it by 11 to about 50 mV, but C10 (Fig. 2 of 14-7) blocks it, and only about 4.5 mV reaches the second stage) and from charge injection in the 74HC4052.
The program first subtracts the DC (a 3.9 Hz high-pass filter), but if the carrier of the station sits at 0 Hz, **the carrier disappears together with the DC**.
The AM envelope is referenced to the carrier, so losing it distorts the sound. With the station kept 1 kHz or more away, it can be rotated back after the DC is subtracted.

**The core experiment of this exercise — why listening with I alone is not enough.**

The program has one switch (send `i` or `e` over the USB serial port).

- **`i` = I alone** (the same as direct conversion with a single multiplication): after rotating back, I = m(t) · cos(2πδ (delta) t + φ (phi)). δ is the remaining offset that the calculation cannot remove;
  it comes from the difference between the crystals of the Pico 2 and of the broadcast station (a rough guide of tens of ppm, which is a few Hz to a few tens of Hz at 600 kHz).
  **The sound swells and fades at the rate δ**. If `o` turns off the rotating back, δ becomes Δf (1–2.9 kHz), and a beat overlaps the voice so that it cannot be understood
- **`e` = √(I² + Q²)** (the default in this exercise): the sum of the squares of cos and sin is 1, so both δ and φ disappear and the AM envelope m(t) comes out as it is.
  Turning off the rotating back does not change the envelope (only the adjacent stations come through the low-pass filter)

"A single multiplication is not enough", seen in 9-12 and 14-2, can be heard here.

## Program

The **C/C++ (Pico SDK) program is the main one**; the MicroPython program only tunes and displays the sizes of I and Q.
**MicroPython cannot keep up with the audio calculation**: for every sample of 25 kS/s × 2 channels, rotating back (sin, cos), two 4th-order low-pass filters and a square root
do not fit in 40 µs at the speed of MicroPython, which takes a few µs (microseconds) to more than ten µs per line. Having DMA read the ADC at 500 kS/s also cannot be set up from the standard `machine.ADC` of MicroPython.

**C/C++ (Pico SDK)**. `iqradio.c`.

```c
// iqradio.c — I/Q MW radio (Pico 2)
#include <stdio.h>
#include <math.h>
#include "pico/stdlib.h"
#include "hardware/adc.h"
#include "hardware/clocks.h"
#include "hardware/dma.h"
#include "hardware/pio.h"
#include "hardware/pwm.h"

#define PIN_S0     2              // GP2 = S0, GP3 = S1
#define PIN_ENC_A  10
#define PIN_ENC_B  11
#define PIN_PWM    15
#define FS         25000.0f       // sampling rate of each of I and Q (Hz)
#define AVG        10             // average 10 per channel (250 kS/s → 25 kS/s)
#define OUT_N      50             // samples output per block (2 ms)
#define BLOCK      (2 * AVG * OUT_N)  // raw ADC samples (I and Q alternate)
#define PWM_HZ     100000.0       // PWM carrier
#define MIN_OFS    1000.0         // keep the LO at least 1 kHz away from the station
#define F_FIRST    531000
#define F_STEP     9000
#define N_CH       120            // 531–1602 kHz

// set pins, 0 → 1 → 3 → 2 (S1 S0 = 00 → 01 → 11 → 10). The 4 lines written in .pio, assembled by hand
static const uint16_t lo_insn[] = {0xe000, 0xe001, 0xe003, 0xe002};
static const pio_program_t lo_prog = {.instructions = lo_insn, .length = 4, .origin = -1};

typedef struct { uint32_t vco; uint pd1, pd2, m; double sys, lo; } tune_t;
typedef struct { float b0, b1, b2, a1, a2, z1, z2; } biquad_t;

static uint16_t buf[2][BLOCK];
static uint dma_ch[2], sm, slice;
static volatile uint pwm_wrap = 1000;
static volatile float ring[256];
static volatile uint8_t wr, rd;   // 8-bit indices, so they wrap around at 256
static float dphi;                // angle per sample for rotating back
static int mode = 'e';            // 'e' = √(I² + Q²), 'i' = I alone
static bool fix_ofs = true;       // 'o' turns off rotating back by Δf

// find the PLL and M that make the LO closest to station f (at least 1 kHz away)
static tune_t find_tune(double f) {
    tune_t best = {0};
    double best_e = 1e9;
    for (uint fb = 63; fb <= 133; fb++) {                // VCO = 12 MHz × fb = 756–1596 MHz
        for (uint p1 = 1; p1 <= 7; p1++) {
            for (uint p2 = 1; p2 <= p1; p2++) {
                double sys = 12e6 * fb / (p1 * p2);
                if (sys < 100e6 || sys > 150e6) continue;
                uint m0 = (uint)(sys / (4.0 * f));
                for (uint m = m0 - 1; m <= m0 + 2; m++) {
                    double lo = sys / (4.0 * m), e = fabs(lo - f);
                    if (e < MIN_OFS) continue;           // do not put the station at 0 Hz
                    if (e < best_e - 1e-6 || (e < best_e + 1e-6 && sys > best.sys)) {
                        best = (tune_t){12000000u * fb, p1, p2, m, sys, lo};
                        best_e = e;
                    }
                }
            }
        }
    }
    return best;
}

static void tune(double f) {
    tune_t t = find_tune(f);
    set_sys_clock_pll(t.vco, t.pd1, t.pd2);              // the ADC and USB use the 48 MHz PLL, so they do not change
    pio_sm_set_clkdiv(pio0, sm, (float)t.m);             // divide by an integer (fraction 0)
    pio_sm_clkdiv_restart(pio0, sm);
    pwm_wrap = (uint)(t.sys / PWM_HZ) - 1;               // PWM runs from sys, so correct it
    pwm_set_wrap(slice, pwm_wrap);
    double df = f - t.lo;                                // Δf = station − LO
    dphi = (float)(2.0 * M_PI * df / FS);
    printf("%.0f kHz  sys %.3f MHz  LO %.3f kHz  M %u  df %+.0f Hz\n",
           f / 1e3, t.sys / 1e6, t.lo / 1e3, t.m, df);
}

static biquad_t lowpass(float fc, float q) {             // 2nd-order low-pass (bilinear transform)
    float w = 2.0f * (float)M_PI * fc / FS, al = sinf(w) / (2.0f * q), c = cosf(w), a0 = 1.0f + al;
    return (biquad_t){(1 - c) / 2 / a0, (1 - c) / a0, (1 - c) / 2 / a0, -2 * c / a0, (1 - al) / a0, 0, 0};
}

static float run(biquad_t *b, float x) {
    float y = b->b0 * x + b->z1;
    b->z1 = b->b1 * x - b->a1 * y + b->z2;
    b->z2 = b->b2 * x - b->a2 * y;
    return y;
}

static bool pwm_tick(repeating_timer_t *t) {             // one sample at a time to PWM at 25 kHz
    float a = (rd != wr) ? ring[rd++] : 0.0f;
    float lv = 0.5f * (1.0f + 0.8f * a);
    lv = lv < 0.0f ? 0.0f : (lv > 1.0f ? 1.0f : lv);
    pwm_set_gpio_level(PIN_PWM, (uint16_t)(lv * pwm_wrap));
    return true;
}

static void setup(void) {
    uint off = pio_add_program(pio0, &lo_prog);          // LO: 4 states of the PIO
    sm = pio_claim_unused_sm(pio0, true);
    pio_sm_config c = pio_get_default_sm_config();
    sm_config_set_wrap(&c, off, off + 3);
    sm_config_set_set_pins(&c, PIN_S0, 2);
    pio_gpio_init(pio0, PIN_S0);
    pio_gpio_init(pio0, PIN_S0 + 1);
    pio_sm_set_consecutive_pindirs(pio0, sm, PIN_S0, 2, true);
    pio_sm_init(pio0, sm, off, &c);
    pio_sm_set_enabled(pio0, sm, true);

    gpio_set_function(PIN_PWM, GPIO_FUNC_PWM);           // audio PWM
    slice = pwm_gpio_to_slice_num(PIN_PWM);
    pwm_set_enabled(slice, true);

    gpio_init(PIN_ENC_A);                                // encoder (built-in pull-ups)
    gpio_pull_up(PIN_ENC_A);
    gpio_init(PIN_ENC_B);
    gpio_pull_up(PIN_ENC_B);

    adc_init();                                          // ADC0 = I, ADC1 = Q, alternately at 500 kS/s
    adc_gpio_init(26);
    adc_gpio_init(27);
    adc_set_round_robin(0x3);
    adc_select_input(0);
    adc_fifo_setup(true, true, 1, false, false);
    adc_set_clkdiv(0);                                   // 48 MHz ÷ 96 = 500 kS/s
    dma_ch[0] = dma_claim_unused_channel(true);
    dma_ch[1] = dma_claim_unused_channel(true);
    for (int k = 0; k < 2; k++) {                        // two DMA channels fill buf[0] and buf[1] in turn
        dma_channel_config d = dma_channel_get_default_config(dma_ch[k]);
        channel_config_set_transfer_data_size(&d, DMA_SIZE_16);
        channel_config_set_read_increment(&d, false);
        channel_config_set_write_increment(&d, true);
        channel_config_set_dreq(&d, DREQ_ADC);
        channel_config_set_chain_to(&d, dma_ch[k ^ 1]);
        dma_channel_configure(dma_ch[k], &d, buf[k], &adc_hw->fifo, BLOCK, false);
    }
}

int main(void) {
    stdio_init_all();
    setup();
    int ch = (594000 - F_FIRST) / F_STEP;                // start at 594 kHz
    tune(F_FIRST + ch * F_STEP);
    static repeating_timer_t timer;
    add_repeating_timer_us(-40, pwm_tick, NULL, &timer); // 25 kHz
    dma_channel_start(dma_ch[0]);
    adc_run(true);

    biquad_t lp[4] = {lowpass(4000, 0.5412f), lowpass(4000, 1.3066f),   // 4th-order Butterworth
                      lowpass(4000, 0.5412f), lowpass(4000, 1.3066f)};
    float dci = 2048, dcq = 2048, qprev = 2048, ph = 0, car = 1;
    int k = 0, last_a = 1;
    while (true) {
        dma_channel_wait_for_finish_blocking(dma_ch[k]);
        const uint16_t *b = buf[k];
        for (int n = 0; n < OUT_N; n++) {
            float si = 0, sq = 0;
            for (int j = 0; j < AVG; j++) {
                si += b[2 * (n * AVG + j)];              // even entries are ADC0 (I)
                sq += b[2 * (n * AVG + j) + 1];          // odd entries are ADC1 (Q), 2 µs later than I
            }
            si /= AVG;
            sq /= AVG;
            float qa = sq - 0.05f * (sq - qprev);        // move Q back by 2 µs (1/20 of 40 µs)
            qprev = sq;
            dci += (si - dci) * (1.0f / 1024);           // subtract the DC (1.65 V and offset), corner 3.9 Hz
            dcq += (qa - dcq) * (1.0f / 1024);
            float i = si - dci, q = qa - dcq;
            if (fix_ofs) {                               // multiply I + jQ by e^(+j2πΔf t) to bring the station to 0 Hz
                float c = cosf(ph), s = sinf(ph), i2 = i * c - q * s;
                q = i * s + q * c;
                i = i2;
                ph += dphi;
                if (ph > (float)M_PI) ph -= 2.0f * (float)M_PI;
                if (ph < -(float)M_PI) ph += 2.0f * (float)M_PI;
            }
            i = run(&lp[1], run(&lp[0], i));             // pass only ±4 kHz (drop the adjacent stations at ±9 kHz)
            q = run(&lp[3], run(&lp[2], q));
            float env = sqrtf(i * i + q * q);
            car += (env - car) * (1.0f / 2048);          // carrier size (82 ms average). Dividing by it is the AGC
            float a = (mode == 'e') ? (env - car) / car : i / car;
            ring[wr++] = a;
        }
        dma_channel_set_write_addr(dma_ch[k], buf[k], false);  // reset the write address for its next turn
        k ^= 1;

        int a = gpio_get(PIN_ENC_A);                     // look at B on the falling edge of A
        if (last_a && !a) {
            ch += gpio_get(PIN_ENC_B) ? 1 : -1;
            ch = ch < 0 ? 0 : (ch >= N_CH ? N_CH - 1 : ch);
            tune(F_FIRST + ch * F_STEP);
        }
        last_a = a;
        int key = getchar_timeout_us(0);                 // i / e / o from the USB serial port
        if (key == 'i' || key == 'e') printf("mode %c\n", mode = key);
        if (key == 'o') printf("offset fix %s\n", (fix_ofs = !fix_ofs) ? "on" : "off");
    }
}
```

Put `pico_sdk_import.cmake` (the one in `external/` of the SDK) and `CMakeLists.txt` in the same folder. The build and the write are the same as in 9-16
(`cmake -B build -DPICO_BOARD=pico2`, `cmake --build build`, connect USB while holding BOOTSEL and copy `build/iqradio.uf2`).

```cmake
cmake_minimum_required(VERSION 3.13)
set(PICO_BOARD pico2 CACHE STRING "Board type")
include(pico_sdk_import.cmake)
project(iqradio C CXX ASM)
pico_sdk_init()
add_executable(iqradio iqradio.c)
target_link_libraries(iqradio pico_stdlib hardware_adc hardware_clocks hardware_dma hardware_pio hardware_pwm)
pico_enable_stdio_usb(iqradio 1)
pico_add_extra_outputs(iqradio)
```

- **Alternate ADC reads and the 2 µs skew**: there is only one ADC, and it reads ADC0 and ADC1 alternately, one at a time. At 500 kS/s, I and Q are taken **2 µs** apart.
  At the edge of the audio band, 7.4 kHz (4.5 + 2.9 kHz), this is a phase error of 360° × 7.4 kHz × 2 µs ≈ **5.3°** (calculated value).
  The skew is a constant 2 µs, so the program moves Q back toward the previous value by 1/20 of one sample (40 µs) (the `qa` line).
  Reading alternately at a slow rate (for example 48 kS/s per channel) makes the skew 10 µs, about 27° at 7.4 kHz. That is why the ADC runs fast and the samples are averaged
- **The average of 10** also works as a simple low-pass filter before dropping to 25 kS/s (zeros at multiples of 25 kHz). Together with the 9 kHz corner of the Tayloe detector in front, it suppresses aliasing
- The build was confirmed to go as far as the `.uf2` with `PICO_BOARD=pico2` (no warnings) in this environment. **It has not been run on hardware** (not verified).
  The numbers checked go only as far as the table of PLL and M (120 stations calculated in Python)

**MicroPython** (tuning and display of the sizes of I and Q only). Install MicroPython for the Pico 2 (`RPI_PICO2`) and run it in Thonny.

```python
import machine, rp2, time
from machine import Pin, ADC

@rp2.asm_pio(set_init=(rp2.PIO.OUT_LOW, rp2.PIO.OUT_LOW))
def lo():                     # S1 S0 = 00 → 01 → 11 → 10
    set(pins, 0)
    set(pins, 1)
    set(pins, 3)
    set(pins, 2)

MIN_OFS = 1000                # keep the LO at least 1 kHz away from the station
SM0_CLKDIV = 0x50200000 + 0x0C8   # clock divider register of SM0 of PIO0

def find_tune(f):
    best = None
    for fb in range(63, 134):                    # VCO = 12 MHz × fb
        for p1 in range(1, 8):
            for p2 in range(1, p1 + 1):
                if (12_000_000 * fb) % (p1 * p2 * 1000):
                    continue                     # machine.freq() takes whole kHz only
                sys_hz = 12_000_000 * fb // (p1 * p2)
                if not 100_000_000 <= sys_hz <= 150_000_000:
                    continue
                m0 = sys_hz // (4 * f)
                for m in range(m0 - 1, m0 + 3):
                    lo_hz = sys_hz / (4 * m)
                    e = abs(lo_hz - f)
                    if e >= MIN_OFS and (best is None or e < best[0]):
                        best = (e, sys_hz, m, lo_hz)
    return best

def tune(f):
    e, sys_hz, m, lo_hz = find_tune(f)
    machine.freq(sys_hz)
    sm = rp2.StateMachine(0, lo, freq=sys_hz // m, set_base=Pin(2))
    machine.mem32[SM0_CLKDIV] = m << 16          # set the divider to the integer M (fraction 0)
    sm.active(1)
    print("%d kHz  sys %.3f MHz  LO %.3f kHz  df %+d Hz" % (f // 1000, sys_hz / 1e6, lo_hz / 1e3, f - lo_hz))

adc_i, adc_q = ADC(26), ADC(27)
def levels(n=2000):                              # RMS of the AC part of I and Q (V)
    xi, xq = [], []
    for _ in range(n):
        xi.append(adc_i.read_u16())
        xq.append(adc_q.read_u16())              # 10–20 µs after I (rough guide)
    def rms(x):
        m = sum(x) / len(x)
        return (sum((v - m) ** 2 for v in x) / len(x)) ** 0.5 * 3.3 / 65535
    return rms(xi), rms(xq)

ch = (594_000 - 531_000) // 9_000
tune(531_000 + ch * 9_000)
while True:
    i, q = levels()
    print("I %.3f V  Q %.3f V" % (i, q))
    time.sleep(0.5)
```

- `machine.freq()` accepts sys only in whole kHz, so the usable PLL combinations drop from 157 to 100.
  The LO offset grows accordingly, up to **5.4 kHz** over the 120 stations (calculated value). No sound is output, so the offset only shows up in the display
- `freq=` of `rp2.StateMachine` may set a fractional divider, so after creating it, M is written directly to the divider register (SM0_CLKDIV, the upper 16 bits are the integer part)
- I and Q are each read once per Python line, so the two are 10–20 µs apart (rough guide; not measured). This does not matter for looking only at the size (RMS).
  Looking at phase needs the 2 µs of the C/C++ program. **The MicroPython program has not been run** (not verified)

**You can also listen with a PC sound card.** On a PC with a stereo line input, feed I and Q of Fig. 5 of 14-7 (with the DC blocked by 1 µF) into left and right,
and listen with SDR software (such as HDSDR). This is the old SoftRock form. Today's PCs often have only a microphone (mono) input, so this exercise was closed with the Pico 2.
What an SDR receiver such as an RTL-SDR sends to a PC is also this stream of I and Q samples (14-6).

## Values to check

Calculated values. How the sound is heard is a rough guide.

| What to check | Expected value |
| --- | --- |
| Serial output when 594 kHz is selected | `594 kHz  sys 142.800 MHz  LO 595.000 kHz  M 60  df -1000 Hz` |
| LO offset Δf over the 120 stations | 1.0–2.9 kHz (C/C++; the largest is 2.88 kHz at 1503 kHz). Up to 5.4 kHz for MicroPython |
| 2 µs skew between I and Q | 5.3° at 7.4 kHz. Corrected by the program |
| Listening with `i` (I alone) | the sound swells and fades at a few Hz to a few tens of Hz (the remaining offset δ; rough guide) |
| Listening with `e` (√(I² + Q²)) | the sound does not break up |
| Turning off rotating back with `o` and listening with `i` | a beat at Δf (1–2.9 kHz) overlaps |

## Verification with the program

The program from the text was run on a PC, and the same quantities as in the text's table were compared (`npm run pico:test`, `npm run pico`). **It has not yet been tested on hardware.**

| What was checked | Result | Tool |
| --- | --- | --- |
| PIO LO | 4 set pins instructions (0xe000, 0xe001, 0xe003, 0xe002). S1 S0 goes 00 → 01 → 11 → 10, one round in 4 cycles | C: mock of the Pico SDK, rp2040-pio-emulator |
| Tuning | At 594 kHz, sys is 100–150 MHz and the LO is at least 1 kHz and less than 1.5 kHz away from the station. The PIO divider is an integer | C: mock of the Pico SDK; MicroPython: stub of `machine` |

Not checked: PLL lock tracking, audio, the encoder, dropped DMA samples. The PIO cycle count comes from a model of one state machine; the FIFO and interrupts were not checked

- The following numbers were checked with arithmetic in Python: there are 157 PLL combinations that keep sys within 100–150 MHz (FBDIV 63–133, PD1 and PD2 1–7).
  Δf for the 120 stations from 531 to 1602 kHz is 1.0–2.88 kHz, with the largest at 1503 kHz. The LO and Δf of the 7 stations in the table also match (the PLL combination may be another one that gives the same LO).
  With sys fixed at 150 MHz, M = 23 and 24 give 1630.4 and 1562.5 kHz. 2 µs at 7.4 kHz is 5.3°

## Sources

Original work. The circuit is the same as in 14-7.
The Pico 2 pins come from the [Raspberry Pi Pico 2 datasheet](https://datasheets.raspberrypi.com/pico/pico-2-datasheet.pdf);
the equation and ranges of the RP2350 PLL (VCO 750–1600 MHz, PD1 and PD2 1–7), the PIO instructions and divider, and the 500 kS/s and alternate reads of the ADC come from the
[RP2350 datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf).
The SDK functions come from the [Raspberry Pi Pico SDK documentation](https://www.raspberrypi.com/documentation/pico-sdk/), and `rp2.StateMachine` and
`machine.freq()` of MicroPython from the MicroPython rp2 documentation. The table of PLL and M is calculated values.
