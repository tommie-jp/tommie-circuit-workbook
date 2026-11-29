// tb_speed.cpp  1 秒に何クロック回るかを測る (3-16)
// 使い方: ./obj_dir/Vspeed_top <クロック数>
#include <chrono>
#include <cstdio>
#include <cstdint>
#include <cstdlib>
#include "Vspeed_top.h"
#include "verilated.h"
#ifdef TRACE
#include "verilated_vcd_c.h"
#endif

int main(int argc, char** argv) {
    const long n = argc > 1 ? std::atol(argv[1]) : 10000000;
    Verilated::commandArgs(argc, argv);
    Vspeed_top top;
#ifdef TRACE
    Verilated::traceEverOn(true);
    VerilatedVcdC vcd;
    top.trace(&vcd, 99);
    vcd.open("speed.vcd");
#endif
    top.clk = 0;
    top.rst_n = 0;
    top.eval();
    uint64_t t = 0;                              // 波形の時刻 (反転ごとに 1)
    const auto t0 = std::chrono::steady_clock::now();
    for (long c = 0; c < n; c++) {
        if (c == 2) top.rst_n = 1;
        top.clk = 1;
        top.eval();
#ifdef TRACE
        vcd.dump(t++);
#endif
        top.clk = 0;
        top.eval();
#ifdef TRACE
        vcd.dump(t++);
#endif
    }
    const auto t1 = std::chrono::steady_clock::now();
    const double sec = std::chrono::duration<double>(t1 - t0).count();
#ifdef TRACE
    vcd.close();
#endif
    std::printf("%ld クロック、%.3f 秒、%.3g クロック/秒、out=0x%08x\n", n, sec, n / sec, top.out);
    (void)t;
    return 0;
}
