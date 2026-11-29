// program: 06-fpga/05-soft-fpga-pico/22-gate-netlist-1.c
// 5-22: 結線の表 (ゲート 5 つ・1 つで 1 時刻遅れる) で全加算器を回し、真理値表と落ち着く時刻、
// 111 -> 011 で COUT が 1 時刻だけ 0 に落ちる並びを USB シリアルに出す。5 s ごとに出し直し、LED (GP25) を反転。
#include <string.h>
#include "pico/stdlib.h"

static const char *WANT =
    "A B CIN | S COUT | t\n"
    "0 0 0   | 0 0    | 0\n"
    "0 0 1   | 1 0    | 1\n"
    "0 1 0   | 1 0    | 2\n"
    "0 1 1   | 0 1    | 2\n"
    "1 0 0   | 1 0    | 2\n"
    "1 0 1   | 0 1    | 2\n"
    "1 1 0   | 0 1    | 2\n"
    "1 1 1   | 1 1    | 1\n"
    "111 -> 011:\n"
    "  t=0 A=0\n"
    "  t=1 X1=1\n"
    "  t=1 G1=0\n"
    "  t=2 S=0\n"
    "  t=2 G2=1\n"
    "  t=2 COUT=0\n"
    "  t=3 COUT=1\n";

int main(void) {
    mock_reset(0);
    mock_run(6000000);                      // 6 s: 0 s と 5 s の 2 回
    const size_t n = strlen(WANT);
    mock_check(M.nout == 2 * n, "6 s で表を 2 回出す (%u 字)", M.nout);
    mock_check(M.nout >= n && memcmp(M.out, WANT, n) == 0, "1 回目の表と 111 -> 011 の並びが本文どおり");
    mock_check(M.nout >= 2 * n && memcmp(M.out + n, WANT, n) == 0, "2 回目も同じ");
    mock_check(M.dir_out[25], "GP25 (LED) を出力にする");
    uint flips = 0;
    for (uint i = 0; i < M.nev; i++)
        if (M.ev[i].pin == 25) flips++;
    mock_check(flips == 2, "LED は表ごとに反転 (%u 回)", flips);
    return mock_report();
}
