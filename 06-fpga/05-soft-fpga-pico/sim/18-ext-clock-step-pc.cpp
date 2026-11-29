// 5-18 の step518.cpp を替え玉の GPIO (pcstub) で PC で回す。
// step518_pc.cpp は本文の step518.cpp の int main() を void target_main() に、
// while (true) を while (g_run()) に sed で替えた物。GP22 の端は g_step から割り込みを呼んで入れる。
#include <cstdio>
#include "pico/stdlib.h"
enum { GPIO_IRQ_EDGE_FALL = 4u, GPIO_IRQ_EDGE_RISE = 8u };
typedef void (*gpio_irq_callback_t)(uint, uint32_t);
static gpio_irq_callback_t g_irq = nullptr;
inline void gpio_pull_down(uint p) { g_gpio &= ~(1u << p); }
inline void gpio_set_irq_enabled_with_callback(uint, uint32_t, bool, gpio_irq_callback_t cb) { g_irq = cb; }
#include "step518_pc.cpp"

static long rises = 0, falls = 0, bad = 0;
static void hook(uint p, int v) { if (p == PIN_CLK) { if (v) rises++; else falls++; } }
static unsigned mon() { return (g_gpio >> PIN_MON0) & 0xFu; }
static unsigned leds() { return rev4((g_gpio >> PIN_OUT3) & 0xFu); }
static void edge(int v) {                    // GP22 を v にして、割り込みを 1 回呼ぶ
    if (v) g_gpio |= 1u << PIN_EXT; else g_gpio &= ~(1u << PIN_EXT);
    g_irq(PIN_EXT, v ? GPIO_IRQ_EDGE_RISE : GPIO_IRQ_EDGE_FALL);
}
static void step(long i) {
    if (i < 20) {                            // 1〜20 歩: 端をきれいに 1 つずつ
        edge(1);
        if (mon() != (unsigned)((i + 1) % 16) || leds() != mon()) bad++;
        edge(0);
    } else if (i == 20) {                    // 21 歩め: 立ち上がりと立ち下がりが続けて来て、割り込みは 1 回だけ
        g_gpio |= 1u << PIN_EXT; g_gpio &= ~(1u << PIN_EXT);
        g_irq(PIN_EXT, GPIO_IRQ_EDGE_RISE | GPIO_IRQ_EDGE_FALL);
        printf("both edges in one call: count stays %u (CLK rises so far %ld)\n", mon(), rises);
    } else {                                 // 22〜24 歩
        edge(1);
        printf("step %ld: count[3:0] = %u, LED = %u\n", i + 1, mon(), leds());
        edge(0);
    }
}
int main() {
    g_hook = hook; g_step = step; g_limit = 24;
    target_main();
    printf("clean steps 1-20: mismatches %ld\n", bad);
    printf("CLK copy rises %ld, falls %ld (edges given: 24 pairs, 1 pair lost)\n", rises, falls);
}
