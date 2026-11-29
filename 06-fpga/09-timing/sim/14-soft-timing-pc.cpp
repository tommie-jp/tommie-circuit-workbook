// 14-soft-timing-pc.cpp  本文の main.cpp を、替え玉の GPIO (05-soft-fpga-pico/sim/pcstub) で PC で回す。
// while (true) を周の数で止め、ピンが変わった順を書き出す。MASKED は -D で与える
#include <cstdio>
#include <cstdlib>
#include "pico/stdlib.h"
#include "Vsoft_timing.h"   // 下の while の置き換えより前に読む

static long g_loop = 0;
static int  n_y = 0;
static int  g_seq = 0;
static void hook(uint pin, int v) {
    const char *name = pin == 10 ? "y" : pin == 11 ? "b" : pin == 12 ? "c" : pin == 13 ? "q" : pin == 14 ? "T" : "?";
    if (pin != 14 && g_loop <= 6) printf("  周 %ld: %d 番目に %s (GP%u) が %d\n", g_loop, ++g_seq, name, pin, v);
}
static void count(uint pin, int) { if (pin == 10) n_y++; }
static void both(uint pin, int v) { hook(pin, v); count(pin, v); }
static const long N_LOOP = 3000;
static void step(long i) {
    g_loop = i + 1;
    if (g_loop > N_LOOP) {           // 本文の main() は戻らないので、ここで止める
        printf("MASKED=%d: %ld 周で y が変わった回数 %d\n", MASKED, N_LOOP, n_y);
        exit(0);
    }
    g_seq = 0;
    // 入力 a: 周 2 で 1、周 5 で 0、あとは 3 周ごとに反転 (AD3 の Patterns の代わり)
    int a = (g_loop >= 2 && g_loop < 5) ? 1 : (g_loop >= 5 && g_loop < 8) ? 0 : ((g_loop / 3) & 1);
    if (a) g_gpio |= 1u << 16; else g_gpio &= ~(1u << 16);
}
#define main soft_main
#define while(x) while (g_run())
#include "14-soft-timing-main.cpp"
#undef while
#undef main

int main() {
    g_hook = both;
    g_step = step;
    g_limit = N_LOOP + 10;
    soft_main();
    return 1;                        // ここには来ない
}
