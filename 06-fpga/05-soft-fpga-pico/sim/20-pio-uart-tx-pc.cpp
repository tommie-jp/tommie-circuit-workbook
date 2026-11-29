// 5-20 の uart520.cpp を替え玉の GPIO・タイマ (pcstub) と、PIO を記録するだけの替え玉で PC で回す。
// uart520_pc.cpp は本文の uart520.cpp に 5-5 と同じ sed を当て、hardware/pio.h・hardware/clocks.h・tx8n1.pio.h の行を消した物。
// PIO が線に出すビットの並びは 20-pio-uart-pio.py (pioemu) で別に確かめる。
#include <cstdio>
#include <vector>
#include "pico/stdlib.h"
typedef struct pio_hw* PIO;
#define pio0 ((PIO)0)
struct pio_program { int n; };
struct pio_sm_config { float div; int join; };
static const pio_program tx8n1_program = {6};
enum { PIO_FIFO_JOIN_TX = 1 };
enum clock_index { clk_sys = 5 };
static float g_div = 0; static int g_join = 0; static bool g_enabled = false;
static long g_half = 0;                                  // 何回目の半周期か
static std::vector<std::pair<long, unsigned>> g_put;     // (立ち上がりの番号, 字)
inline uint pio_add_program(PIO, const pio_program*) { return 0; }
inline pio_sm_config tx8n1_program_get_default_config(uint) { return {1.0f, 0}; }
inline void sm_config_set_out_pins(pio_sm_config*, uint, uint) {}
inline void sm_config_set_set_pins(pio_sm_config*, uint, uint) {}
inline void sm_config_set_out_shift(pio_sm_config*, bool, bool, uint) {}
inline void sm_config_set_fifo_join(pio_sm_config* c, int j) { c->join = j; }
inline void sm_config_set_clkdiv(pio_sm_config* c, float d) { c->div = d; }
inline uint32_t clock_get_hz(clock_index) { return 150000000u; }
inline void pio_gpio_init(PIO, uint) {}
inline void pio_sm_set_pins_with_mask(PIO, uint, uint32_t, uint32_t) {}
inline void pio_sm_set_pindirs_with_mask(PIO, uint, uint32_t, uint32_t) {}
inline void pio_sm_init(PIO, uint, uint, const pio_sm_config* c) { g_div = c->div; g_join = c->join; }
inline void pio_sm_set_enabled(PIO, uint, bool e) { g_enabled = e; }
inline bool pio_sm_is_tx_fifo_full(PIO, uint) { return false; }
inline void pio_sm_put(PIO, uint, uint32_t d) { g_put.push_back({(g_half + 1) / 2, d}); }
#include "uart520_pc.cpp"

static void hook(uint p, int) { if (p == PIN_CLK) g_half++; }
int main() {
    g_hook = hook; g_limit = 3001;                        // 3000 半周期 = 1500 クロック
    target_main();
    printf("PIO: clkdiv %.5f (sys 150 MHz / (8 x 115200)), FIFO join TX %d, enabled %d, timer half period %lld us\n",
           g_div, g_join, g_enabled, (long long)g_delay);
    for (auto& e : g_put) printf("rising edge #%ld: put 0x%02X\n", e.first, e.second);
}
