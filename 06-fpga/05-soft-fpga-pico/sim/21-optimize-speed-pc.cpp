// 5-21 の参考: many (N = 256) の 1 クロック (eval 2 回) が PC で何 ns かを、最適化を替えて測る。
// Pico 2 の数ではない (CPU が違う)。比だけを Pico 2 の見込みと並べる。
#include <chrono>
#include <cstdio>
#include "Vmany.h"
int main() {
    Vmany top;
    top.rst = 1; top.clk = 0; top.eval(); top.clk = 1; top.eval(); top.clk = 0; top.eval(); top.rst = 0;
    const long N = 200000;
    const auto t0 = std::chrono::steady_clock::now();
    for (long i = 0; i < N; i++) { top.clk = 1; top.eval(); top.clk = 0; top.eval(); }
    const auto t1 = std::chrono::steady_clock::now();
    printf("%.1f ns/clock  sum=%08x\n", std::chrono::duration<double, std::nano>(t1 - t0).count() / N, top.sum);
}
