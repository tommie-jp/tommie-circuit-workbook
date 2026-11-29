// program: 04-denken/11-applications/14-adc-quantization-1.c
// 電験 11-14: 1 Hz の三角波 (コード 0〜4095) を 1 kS/s で 2000 回読み、4・6・8 ビットに落とした誤差の実効値を出す。
#include "pico/stdlib.h"
#include "hardware/adc.h"
#include <math.h>
#include <stdio.h>
#include <string.h>
static uint64_t first_us = 0, last_us = 0;
static uint32_t nread = 0;
static uint16_t prev = 0xffff;
static void feed(void) {
    double ph = (double)(M.now_us % 1000000) / 1e6;
    double tri = ph < 0.5 ? 2 * ph : 2 - 2 * ph;
    uint16_t v = (uint16_t)lround(tri * 4095);
    M.adc_value = v;
    if (M.now_us >= 3000000 && !first_us) first_us = M.now_us;
    (void)prev; (void)nread; (void)last_us;
}
static double rms_of(const char *out, int bits) {
    char key[32]; snprintf(key, sizeof key, "bits %d lsb ", bits);
    const char *p = strstr(out, key);
    if (!p) return -1;
    double lsb, rms;
    if (sscanf(p + strlen(key), "%lf mV rms %lf mV", &lsb, &rms) != 2) return -1;
    return rms;
}
int main(void) {
    mock_reset(0);
    M.idle_hook = feed;
    mock_run(6000000);
    mock_check(M.adc_inited && M.adc_input == 0 && M.adc_gpio_mask == 1u << 26, "GP26 を ADC0 にする");
    mock_check(first_us >= 3000000 && first_us < 3000200, "3 s 待ってから読む: %llu", (unsigned long long)first_us);
    mock_check(strstr(M.out, "bits 4 lsb 206.25 mV") != NULL, "4 ビットの 1 LSB = 206.25 mV: [%.80s]", M.out);
    mock_check(strstr(M.out, "bits 6 lsb 51.56 mV") != NULL, "6 ビットの 1 LSB = 51.56 mV");
    mock_check(strstr(M.out, "bits 8 lsb 12.89 mV") != NULL, "8 ビットの 1 LSB = 12.89 mV");
    double r4 = rms_of(M.out, 4), r6 = rms_of(M.out, 6), r8 = rms_of(M.out, 8);
    mock_check(fabs(r4 - 59.5) < 0.6, "4 ビットの誤差の実効値 59.5 mV: %.2f", r4);
    mock_check(fabs(r6 - 14.9) < 0.2, "6 ビット 14.9 mV: %.2f", r6);
    mock_check(fabs(r8 - 3.74) < 0.06, "8 ビット 3.74 mV: %.2f", r8);
    printf("%s", M.out);
    return mock_report();
}
