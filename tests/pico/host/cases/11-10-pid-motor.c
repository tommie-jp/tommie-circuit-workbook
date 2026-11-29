// program: 04-denken/11-applications/10-pid-motor-1.c
// 電験 11-10: モータを一次遅れ (50 ms) のモデルで動かし、PI 制御で 3000 rpm に保つか、2 s の負荷 (+0.1 A) から戻るかを見る。
#include "pico/stdlib.h"
#include "hardware/pwm.h"
#include "hardware/adc.h"
#include <math.h>
#include <stdio.h>
static double N = 0, Nat19 = -1, Nat29 = -1, Dat19 = -1;
static uint64_t last = 0;
static uint64_t flag_rise = 0, flag_fall = 0;
static double duty_now(void) {
    uint s = 7;   /* GP15 は slice 7・channel B */
    if (!M.pwm[s].enabled) return 0;
    return (double)M.pwm[s].level[1] / (M.pwm[s].wrap + 1);
}
static void plant(void) {
    uint64_t now = M.now_us;
    double dt = (now - last) * 1e-6; last = now;
    double load = now >= 2000000 ? 0.1 : 0.0;
    double nss = (duty_now() * 4.5 - (0.015 + load) * 3.0) / 0.00067;
    if (nss < 0) nss = 0;
    N += (nss - N) * dt / 0.05;
    double v = M.level[14] ? (4.5 - 0.00067 * N) / 2 : 4.5 / 2;  /* 測っている間はドレイン、ほかは電池 */
    M.adc_value = (uint16_t)lround(v / 3.3 * 4096);
    static bool was = false;
    bool fl = M.level[14];
    if (was && !fl) {                     /* 測り終えた瞬間の速さ (プログラムが読んだ速さ) */
        if (Nat19 < 0 && now >= 1900000) Nat19 = N;
        if (Nat29 < 0 && now >= 2900000) Nat29 = N;
    }
    if (!fl && Dat19 < 0 && now >= 1905000 && duty_now() > 0) Dat19 = duty_now();
    was = fl;
    if (fl && !flag_rise && now > 100000) flag_rise = now;
    if (flag_rise && !fl && !flag_fall) flag_fall = now;
}
int main(void) {
    mock_reset(0);
    M.idle_hook = plant;
    mock_run(3000000);
    double f = 1.0 / mock_pwm_period_s(7);
    mock_check(fabs(f - 20000) < 50, "PWM 20 kHz: %.1f Hz", f);
    mock_check(M.adc_gpio_mask == ((1u << 26) | (1u << 27)), "GP26・GP27 を ADC にする");
    mock_check(flag_fall > flag_rise && fabs((double)(flag_fall - flag_rise) - 2000) < 20, "止めて測る時間 2 ms: %llu us", (unsigned long long)(flag_fall - flag_rise));
    mock_check(fabs(Nat19 - 3000) < 30, "1.9 s に測った速さ 3000 rpm: %.0f", Nat19);
    mock_check(fabs(Dat19 - 0.52) < 0.04, "1.9 s の D 約 0.50: %.3f", Dat19);
    mock_check(fabs(Nat29 - 3000) < 30, "負荷の後 (2.9 s) に測った速さも 3000 rpm: %.0f", Nat29);
    return mock_report();
}
