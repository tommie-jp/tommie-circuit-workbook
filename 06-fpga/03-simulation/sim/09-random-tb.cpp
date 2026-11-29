// tb_random.cpp  乱数で 32 ビットの加算器を試す (3-9)
// 使い方: ./obj_dir/Vadder32 [種] [c]   c を付けると端の値を混ぜる
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <random>
#include "Vadder32.h"

int main(int argc, char** argv) {
    const unsigned seed = argc > 1 ? std::strtoul(argv[1], nullptr, 0) : 1;
    const bool corner = argc > 2 && argv[2][0] == 'c';
    const int n = 100000;
    std::mt19937 rng(seed);                       // 種が同じなら同じ並びが出る
    const uint32_t corners[] = {0x00000000, 0x00000001, 0x7FFFFFFF, 0x80000000, 0xFFFFFFFF};
    auto pick = [&]() -> uint32_t {
        if (corner && rng() % 4 == 0) return corners[rng() % 5];   // 4 回に 1 回は端の値
        return rng();
    };

    Vadder32 top;
    FILE* log = std::fopen("vec.txt", "w");      // 最初の 12 通り (図に使う)
    int errors = 0;
    for (int i = 0; i < n; i++) {
        const uint32_t a = pick();
        const uint32_t b = pick();
        const unsigned cin = rng() & 1;
        top.a = a;
        top.b = b;
        top.cin = cin;
        top.eval();
        const uint64_t expected = (uint64_t)a + b + cin;            // C++ の足し算が正解
        const uint64_t got = ((uint64_t)top.cout << 32) | top.sum;
        const bool ng = got != expected;
        if (i < 12) std::fprintf(log, "%08x %08x %u %08x %u %d\n", a, b, cin, top.sum, top.cout, ng);
        if (ng) {
            errors++;
            if (errors <= 3) {
                std::printf("NG: %d 番め a=0x%08x b=0x%08x cin=%u で 0x%09llx、期待は 0x%09llx\n",
                            i, a, b, cin, (unsigned long long)got, (unsigned long long)expected);
            }
        }
    }
    std::fclose(log);
    std::printf("種 %u・%s・%d 通りで不一致 %d 件\n", seed, corner ? "端を混ぜる" : "一様", n, errors);
    return errors == 0 ? 0 : 1;
}
