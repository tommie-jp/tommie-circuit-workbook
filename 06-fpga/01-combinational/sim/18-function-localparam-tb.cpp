// tb_fn_cmp.cpp  書き直した物と元の物を v の全部 (256 通り) で比べ、例を 8 つ出す
#include <cstdio>
#include "Vfn_cmp.h"

int main() {
    Vfn_cmp top;
    const int ex[] = {0x00, 0x01, 0x06, 0x28, 0x80, 0xFF, 0x13, 0x4A};
    std::printf("# v seg_hi seg_lo code8 valid8 same_seg same_pri4\n");
    for (int i = 0; i < 8; i++) {
        top.v = ex[i];
        top.eval();
        std::printf("%02x %02x %02x %d %d %d %d\n", top.v, top.seg_hi, top.seg_lo,
                    top.code8, top.valid8, top.same_seg, top.same_pri4);
    }
    int bad = 0;
    for (int v = 0; v < 256; v++) {
        top.v = v;
        top.eval();
        int msb = -1;  // C++ で求めた、1 のビットのいちばん大きい番号
        for (int k = 0; k < 8; k++)
            if ((v >> k) & 1) msb = k;
        int want_code = msb < 0 ? 0 : msb;
        int want_valid = msb < 0 ? 0 : 1;
        if (!top.same_seg || !top.same_pri4 || top.code8 != want_code || top.valid8 != want_valid) bad++;
    }
    std::printf("256 通りを試し、食い違いは %d 件\n", bad);
    return bad != 0;
}
