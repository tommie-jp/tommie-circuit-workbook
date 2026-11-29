// tb_adder16_cmp.cpp  リップルと桁上げ先見の 16 ビットを、例 5 つと乱数 100 万通りで突き合わせる
#include <cstdio>
#include <random>
#include "Vadder16_cmp.h"

int main() {
    Vadder16_cmp top;
    const unsigned a_list[]   = {0xFFFF, 0x1234, 0x8000, 0x7FFF, 0xABCD};
    const unsigned b_list[]   = {0x0001, 0x4321, 0x8000, 0x0000, 0x5432};
    const unsigned cin_list[] = {0, 0, 0, 1, 1};
    std::printf("# a b cin sum cout same\n");
    for (int i = 0; i < 5; i++) {
        top.a = a_list[i];
        top.b = b_list[i];
        top.cin = cin_list[i];
        top.eval();
        std::printf("%04x %04x %d %04x %d %d\n", top.a, top.b, top.cin, top.sum, top.cout, top.same);
    }
    std::mt19937 rng(1);
    long bad = 0;
    const long n = 1000000;
    for (long i = 0; i < n; i++) {
        unsigned a = rng() & 0xFFFF;
        unsigned b = rng() & 0xFFFF;
        unsigned c = rng() & 1;
        top.a = a;
        top.b = b;
        top.cin = c;
        top.eval();
        unsigned total = a + b + c;
        if (!top.same || top.sum != (total & 0xFFFF) || top.cout != (total >> 16)) bad++;
    }
    std::printf("%ld 通りを試し、食い違いは %ld 件\n", n, bad);
    return bad != 0;
}
