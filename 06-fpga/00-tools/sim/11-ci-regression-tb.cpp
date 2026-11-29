// tb_adder4.cpp  a・b・cin の全部 (512 通り) を C++ の a + b + cin と比べる。食い違いがあれば終了コード 1
#include <cstdio>
#include "Vadder4.h"

int main() {
    Vadder4 top;
    int bad = 0;
    for (int i = 0; i < 512; i++) {
        top.a = (i >> 5) & 0xF;
        top.b = (i >> 1) & 0xF;
        top.cin = i & 1;
        top.eval();
        int want = top.a + top.b + top.cin;
        int got = (top.cout << 4) | top.sum;
        if (got != want) {
            if (bad == 0)
                std::printf("NG: a=%x b=%x cin=%d -> %02x (want %02x)\n", top.a, top.b, top.cin, got, want);
            bad++;
        }
    }
    std::printf("adder4: 512 通り中 %d 件が食い違い\n", bad);
    return bad == 0 ? 0 : 1;
}
