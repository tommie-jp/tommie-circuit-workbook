// tb_barrel_cmp.cpp  din = 0xB5 を 0〜7 ずらした結果と、全数 (256 × 8 通り) の突き合わせ
#include <cstdio>
#include "Vbarrel_cmp.h"

int main() {
    Vbarrel_cmp top;
    std::printf("# sh shl rol same\n");
    for (int s = 0; s < 8; s++) {
        top.din = 0xB5;
        top.sh = s;
        top.eval();
        std::printf("%d %02x %02x %d\n", s, top.shl, top.rol, top.same);
    }
    long bad = 0;
    long tried = 0;
    for (int d = 0; d < 256; d++) {
        for (int s = 0; s < 8; s++) {
            top.din = d;
            top.sh = s;
            top.eval();
            int shl = (d << s) & 0xFF;
            int rol = ((d << s) | (d >> ((8 - s) & 7))) & 0xFF;
            if (s == 0) rol = d;
            if (!top.same || top.shl != shl || top.rol != rol) bad++;
            tried++;
        }
    }
    std::printf("%ld 通りを試し、食い違いは %ld 件\n", tried, bad);
    return bad != 0;
}
