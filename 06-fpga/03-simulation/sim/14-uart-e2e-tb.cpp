// tb_e2e.cpp  エコーバック (7-7 の echo_top) に字の列を流し、返った字の列を比べる回帰試験 (3-14)
// 1 クロック = 13 µs (76,923 Hz)、1 ビット = 16 クロック = 208 µs (4800 bps)、8N1
#include <cstdio>
#include <string>
#include <vector>
#include "Vecho_top.h"

static const int kBit = 16;                     // 1 ビットのクロック数

struct Case {
    const char* name;
    std::vector<int> bytes;
    int gap;                                    // 字と字の間のクロック数
    bool known_fail;                            // 既知の失敗 (直すまで、落ちるのが正しい)
};

// C++ の UART の受け手。txd を毎クロック見て、字を拾う
struct Receiver {
    int prev = 1, count = -1, bit = 0, shreg = 0;
    std::vector<int> got;
    int frame_errors = 0;
    void step(int line) {
        if (count < 0) {
            if (prev == 1 && line == 0) { count = 0; bit = 0; shreg = 0; }   // スタートビットの頭
        } else {
            count++;
            if (count == kBit / 2 + bit * kBit) {                        // ビットの真ん中
                if (bit >= 1 && bit <= 8) shreg |= line << (bit - 1);
                if (bit == 9) {                                         // ストップビット
                    if (line == 1) got.push_back(shreg);
                    else frame_errors++;
                    count = -1;
                }
                bit++;
            }
        }
        prev = line;
    }
};

static Vecho_top top;
static long t = 0;                              // クロックの数
static FILE* trace = nullptr;

static void tick(Receiver* rx) {
    top.clk = 1;
    top.eval();
    top.clk = 0;
    top.eval();
    t++;
    if (rx) rx->step(top.txd);                 // リセットの間は受け手を動かさない
    if (trace && t * 13 <= 6000) std::fprintf(trace, "%ld %d %d\n", t * 13, top.rxd, top.txd);
}

static bool run(const Case& c, bool first) {
    top.rst = 1;
    top.rxd = 1;
    for (int i = 0; i < 4; i++) tick(nullptr);
    top.rst = 0;
    Receiver rx;
    t = 0;
    trace = first ? std::fopen("trace.txt", "w") : nullptr;
    for (int i = 0; i < 2 * kBit; i++) tick(&rx);
    for (int b : c.bytes) {                     // C++ の UART の送り手。8N1、下位ビットから
        const int frame = (1 << 9) | (b << 1);  // {ストップ, データ, スタート}
        for (int k = 0; k < 10; k++) {
            top.rxd = (frame >> k) & 1;
            for (int i = 0; i < kBit; i++) tick(&rx);
        }
        top.rxd = 1;
        for (int i = 0; i < c.gap; i++) tick(&rx);
    }
    for (int i = 0; i < 30 * kBit; i++) tick(&rx);     // 返りを待つ
    if (trace) std::fclose(trace);
    trace = nullptr;

    int first_diff = -1;
    for (size_t i = 0; i < c.bytes.size(); i++) {
        if (i >= rx.got.size() || rx.got[i] != c.bytes[i]) { first_diff = (int)i; break; }
    }
    const bool ok = first_diff < 0 && rx.got.size() == c.bytes.size() && rx.frame_errors == 0;
    const char* verdict = ok ? (c.known_fail ? "XPASS" : "PASS ") : (c.known_fail ? "XFAIL" : "FAIL ");
    std::printf("%s %-14s 送った %3zu 字、返った %3zu 字、フレームエラー %d、err=%d",
                verdict, c.name, c.bytes.size(), rx.got.size(), rx.frame_errors, top.err);
    if (first_diff >= 0) {
        std::printf("、最初の違いは %d 字め (送った 0x%02X", first_diff, c.bytes[first_diff]);
        if (first_diff < (int)rx.got.size()) std::printf("、返った 0x%02X", rx.got[first_diff]);
        std::printf(")");
    }
    std::printf("\n");
    return ok != c.known_fail;                  // 予想どおりなら true
}

int main() {
    std::vector<int> text, all;
    for (char ch : std::string("Hello, FPGA!\r\n")) text.push_back((unsigned char)ch);
    for (int i = 0; i < 256; i++) all.push_back(i);
    const std::vector<Case> cases = {
        {"text-gap4",    text, 4, false},
        {"all256-gap4",  all,  4, false},
        {"text-gap0",    text, 0, false},
        {"all256-gap0",  all,  0, true},       // 7-7: 字の間が 0 だと 3 字落ちる
    };
    int unexpected = 0;
    for (size_t i = 0; i < cases.size(); i++) {
        if (!run(cases[i], i == 0)) unexpected++;
    }
    std::printf("%zu 件中、予想と違う結果 %d 件\n", cases.size(), unexpected);
    return unexpected == 0 ? 0 : 1;
}
