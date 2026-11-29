// soft_timing.v を Pico 2 で回す。入力 a は GP16、出力は GP10〜GP13、周の印は GP14
// MASKED を 1 にすると、出力の 4 本を 1 回の書き込みで変える
#include "pico/stdlib.h"
#include "Vsoft_timing.h"

#ifndef MASKED
#define MASKED 0
#endif

#define PIN_A 16   // 入力 (AD3 の Patterns から)
#define PIN_Y 10   // y: glitch の出力
#define PIN_B 11   // b = ~a
#define PIN_C 12   // c = ~a
#define PIN_Q 13   // q: a を FF で受けた物
#define PIN_T 14   // 周ごとに反転する印

static const uint32_t MASK_OUT = (1u << PIN_Y) | (1u << PIN_B) | (1u << PIN_C) | (1u << PIN_Q);

int main() {
    gpio_init(PIN_A);
    gpio_set_dir(PIN_A, GPIO_IN);
    gpio_init_mask(MASK_OUT | (1u << PIN_T));
    gpio_set_dir_out_masked(MASK_OUT | (1u << PIN_T));

    VerilatedContext ctx;
    Vsoft_timing top{&ctx};

    while (true) {
        top.a = gpio_get(PIN_A);                 // 1. 読む (1 周に 1 回だけ)
        top.clk = 0; top.eval();                 // 2. eval (1 クロック)
        top.clk = 1; top.eval();
#if MASKED
        gpio_put_masked(MASK_OUT,                // 3. 書く: 4 本を一度に
            ((uint32_t)top.y << PIN_Y) | ((uint32_t)top.b << PIN_B) |
            ((uint32_t)top.c << PIN_C) | ((uint32_t)top.q << PIN_Q));
#else
        gpio_put(PIN_Y, top.y);                  // 3. 書く: 1 本ずつ順に
        gpio_put(PIN_B, top.b);
        gpio_put(PIN_C, top.c);
        gpio_put(PIN_Q, top.q);
#endif
        gpio_xor_mask(1u << PIN_T);              // 周の印
    }
}
