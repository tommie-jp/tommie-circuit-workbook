// program: 06-fpga/00-tools/09-debug-probe-uart-1.c
// FPGA 冊 0-9: 1 s ごとに "tick N" を 1 行、printf (UART0 の stdio) で出す。
// \n を \r\n に直すのは SDK の stdio なので、モックの M.out は \n のまま。
#include <string.h>
#include "pico/stdlib.h"
int main(void) {
    mock_reset(0);
    mock_run(3500000);
    const char *want = "tick 0\ntick 1\ntick 2\ntick 3\n";
    uint n = (uint)strlen(want);
    mock_check(M.nout == n && memcmp(M.out, want, n) == 0, "3.5 s で 4 行: [%.*s]", (int)M.nout, M.out);
    return mock_report();
}
