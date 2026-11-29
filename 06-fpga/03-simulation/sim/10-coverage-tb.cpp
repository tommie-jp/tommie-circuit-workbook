// tb_cov.cpp  alu4 を試し、カバレッジを書き出す (3-10)
// 使い方: ./obj_dir/Valu4 [試す op の数]   2 なら足す・引くだけ、4 なら全部
#include <cstdio>
#include <cstdlib>
#include "Valu4.h"
#include "verilated.h"
#include "verilated_cov.h"

static int model(int op, int a, int b) {           // 参照モデル
    switch (op) {
        case 0: return (a + b) & 0xF;
        case 1: return (a - b) & 0xF;
        case 2: return a & b;
        default: return a | b;
    }
}

int main(int argc, char** argv) {
    const int nop = argc > 1 ? std::atoi(argv[1]) : 4;
    Verilated::commandArgs(argc, argv);
    Valu4 top;
    FILE* trace = std::fopen("trace.txt", "w");   // 図に使う 2 組 (a=5,b=3 と a=12,b=10)
    int tried = 0;
    int errors = 0;
    for (int a = 0; a < 16; a++) {
        for (int b = 0; b < 16; b++) {
            for (int op = 0; op < nop; op++) {
                top.op = op;
                top.a = a;
                top.b = b;
                top.eval();
                const int y = model(op, a, b);
                const bool ng = top.y != y || top.zero != (y == 0);
                if (ng) errors++;
                if ((a == 5 && b == 3) || (a == 12 && b == 10)) {
                    std::fprintf(trace, "%d %x %x %x %x %d\n", op, a, b, (int)top.y, y, ng);
                }
                tried++;
            }
        }
    }
    std::fclose(trace);
    std::printf("op %d 種類・%d 通りで不一致 %d 件\n", nop, tried, errors);
    VerilatedCov::write("coverage.dat");          // 通った行と、変わったビットの回数
    return errors == 0 ? 0 : 1;
}
