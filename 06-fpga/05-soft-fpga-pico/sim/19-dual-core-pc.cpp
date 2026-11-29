// 5-19 の dual519.cpp の SW1 OFF (1 つのコア) の道を替え玉の GPIO (pcstub) で PC で回す。
// dual519_pc.cpp は本文の dual519.cpp に 5-5 と同じ sed を当て、pico/multicore.h の行を消した物。
// SW1 ON (2 つのコア) の道は picoemu で確かめる (19-dual-core-emu.py)。
#include <cstdio>
#include "pico/stdlib.h"
inline void stdio_init_all() {}
static void (*g_core1)() = nullptr;
inline void multicore_launch_core1(void (*f)()) { g_core1 = f; }
inline bool multicore_fifo_wready() { return true; }
inline void multicore_fifo_push_blocking(uint32_t) {}
inline uint32_t multicore_fifo_pop_blocking() { return 0; }
#include "dual519_pc.cpp"

static long clks = 0, aux = 0;
static void hook(uint p, int v) { if (p == PIN_CLK && v == 1) clks++; if (p == PIN_AUX) aux++; }
int main() {
    g_hook = hook; g_gpio = 0xFu << PIN_SW1; g_limit = 3001;      // SW1〜SW4 OFF、3000 クロック
    target_main();
    printf("clocks %ld, AUX toggles %ld, core1 launched: %s\n", clks, aux, g_core1 ? "yes" : "no");
}
