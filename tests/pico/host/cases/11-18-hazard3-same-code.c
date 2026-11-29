// program: 06-fpga/11-cpu/18-hazard3-same-code-1.c
// FPGA 冊 11-18: RISC-V でないビルド (この PC のモックも) では、N = 1000 回のループごとに GP17 と GP4 を一緒に反転する。
// モックは tight_loop_contents を 1 µs と置くので、反転の間隔は 1000 µs。RISC-V の機械語の側は picoemu の命令の記録で見る (本文)。
#include "pico/stdlib.h"
int main(void) {
    mock_reset(0);
    mock_run(20500);
    mock_check(M.dir_out[17] && M.dir_out[4], "GP17・GP4 は出力");
    uint64_t last17 = 0, last4 = 0; uint n17 = 0, n4 = 0;
    for (uint i = 0; i < M.nev; i++) {
        // gpio_put_masked は番号の小さいピンから書くので、GP4 の次に GP17 が来る
        if (M.ev[i].pin == 4)  { if (n4++)  mock_check(M.ev[i].t_us - last4 == 1000, "GP4 は 1000 回のループごと"); last4 = M.ev[i].t_us; }
        if (M.ev[i].pin == 17) { if (n17++) mock_check(M.ev[i].t_us - last17 == 1000, "GP17 も同じ間隔"); last17 = M.ev[i].t_us; mock_check(last17 == last4, "GP17 は GP4 と同じ時刻"); }
    }
    mock_check(n17 == 20 && n4 == 20, "反転の数: %u %u", n17, n4);
    return mock_report();
}
