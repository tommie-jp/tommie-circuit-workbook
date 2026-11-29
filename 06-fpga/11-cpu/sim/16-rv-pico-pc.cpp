// 11-16 の rv116.cpp を PC で回す (替え玉の GPIO は 05-soft-fpga-pico/sim/pcstub)。
// CLK (GP16) の立ち上がりを数え、TXD (GP18) を 16 クロック 1 ビットで字に戻し、出力ピン (GP17) の反転の間隔を見る。
// おまけに、PC で 1 秒に何クロック回るかを測る (参考。Pico 2 の速さではない)
#include <chrono>
#include <cstdio>
#include <string>
#include <vector>
#include "pico/stdlib.h"
#include "rv116_pc.cpp"

static const int DIV = 16;
static long rises = 0;
static std::vector<int> txd;
static std::vector<long> toggles;

static void hook(uint pin, int v) {
    if (pin == 16 && v == 1) { rises++; txd.push_back((g_gpio >> 18) & 1); }
    if (pin == 17) toggles.push_back(rises);
}

int main() {
    g_gpio = (0xFu << 10) | (1u << 18);
    g_limit = 100000;                      // 主ループを 10 万周 (10 万クロック)
    g_hook = hook;
    auto t0 = std::chrono::steady_clock::now();
    target_main();
    double sec = std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();

    std::string text;
    for (size_t i = 1; i < txd.size();) {
        if (txd[i - 1] == 1 && txd[i] == 0 && i + DIV * 9 + DIV / 2 < txd.size()) {
            int b = 0;
            for (int k = 0; k < 8; k++) b |= txd[i + DIV + DIV / 2 + DIV * k] << k;
            text += char(b);
            i += DIV * 9 + DIV / 2;
        } else i++;
    }
    int fails = 0;
    bool ok = text == "Hello, RISC-V!\n";
    fails += !ok;
    std::printf("%s TXD (GP18) から読んだ字: ", ok ? "PASS" : "FAIL");
    for (char c : text) { if (c == '\n') std::printf("\\n"); else std::putchar(c); }
    std::printf(" (%zu 字)\n", text.size());
    ok = toggles.size() >= 3;
    for (size_t k = 1; k < toggles.size(); k++) ok = ok && (toggles[k] - toggles[k - 1] == 15019);
    fails += !ok;
    std::printf("%s 出力ピン (GP17) の反転 %zu 回。1 回めは %ld 番めの立ち上がり、間隔は 15019 クロック\n",
                ok ? "PASS" : "FAIL", toggles.size(), toggles.empty() ? -1 : toggles[0]);
    ok = ((g_gpio >> 4) & 1) == ((g_gpio >> 19) & 1) && ((g_gpio >> 5) & 1) == ((g_gpio >> 18) & 1);
    fails += !ok;
    std::printf("%s LED (GP4・GP5) は GP19・GP18 と同じ値\n", ok ? "PASS" : "FAIL");
    std::printf("参考: PC では %ld クロックに %.3f s (1 秒に約 %.0f 万クロック)\n", rises, sec, rises / sec / 1e4);
    std::puts(fails ? "FAIL" : "ALL PASS");
    return fails;
}
