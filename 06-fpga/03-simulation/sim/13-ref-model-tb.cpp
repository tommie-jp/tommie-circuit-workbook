// tb_gcd.cpp  gcd8 を C++ の参照モデル (std::gcd) と、65,536 組の全部で突き合わせる (3-13)
#include <cstdio>
#include <numeric>
#include "Vgcd8.h"

static Vgcd8 top;
static long cycles = 0;

static void tick() {                      // クロック 1 回
    top.clk = 1;
    top.eval();
    top.clk = 0;
    top.eval();
    cycles++;
}

int main() {
    const int limit = 600;                // これだけ待って done が来なければ止まったと見なす
    top.rst_n = 0;
    tick();
    tick();
    top.rst_n = 1;

    FILE* trace = std::fopen("trace.txt", "w");   // 12 と 18 の計算を図に使う
    int errors = 0;
    int worst = 0, worst_a = 0, worst_b = 0;
    for (int a = 0; a < 256; a++) {
        for (int b = 0; b < 256; b++) {
            const bool show = (a == 12 && b == 18);
            top.a_in = a;
            top.b_in = b;
            top.start = 1;
            tick();
            top.start = 0;
            int n = 0;                        // start の次のクロックから done までの数
            while (!top.done && n < limit) {
                if (show) std::fprintf(trace, "%d %d %d %d\n", n, top.busy, top.done, top.y);
                tick();
                n++;
            }
            if (show) std::fprintf(trace, "%d %d %d %d\n", n, top.busy, top.done, top.y);
            const int expected = std::gcd(a, b);          // 参照モデル
            if (!top.done || top.y != expected) {
                errors++;
                if (errors <= 3) {
                    if (!top.done) std::printf("NG: gcd(%d, %d) が %d クロック待っても終わらない\n", a, b, limit);
                    else std::printf("NG: gcd(%d, %d) = %d のはずが %d\n", a, b, expected, top.y);
                }
                top.rst_n = 0;                // 止まった回路は、リセットして次へ
                tick();
                top.rst_n = 1;
            }
            if (top.done && n > worst) {
                worst = n;
                worst_a = a;
                worst_b = b;
            }
            tick();                           // done を下ろす
        }
    }
    std::fclose(trace);
    std::printf("65536 組で不一致 %d 件。いちばん長いのは gcd(%d, %d) の %d クロック。合わせて %ld クロック\n",
                errors, worst_a, worst_b, worst, cycles);
    return errors == 0 ? 0 : 1;
}
