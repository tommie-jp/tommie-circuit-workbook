---
book: fpga
chapter: 5
id: 5-22
title: 結線の表でゲートを真似る — Verilog を使わない方式
tier: 200
source: 自作
board: —
device: PICO
---

# 5-22 結線の表でゲートを真似る — Verilog を使わない方式

> [!WARNING]
> **この題は実機で動かしていない。** C 版は Pico 2 用の `.uf2` までビルドし、エミュレータ (picoemu) と PC で出る字を確かめた。MicroPython 版は PC のスタブで確かめた。
> Pico 2 の上で 1 時刻の計算に何 µs (マイクロ秒) かかるかは測っていない。

この題は実体配線図と Analog Discovery 3 を付けない。ピンに何もつながず、結果を USB シリアルの字で読む組まない題だから。

第 5 章のほかの題は、Verilog を Verilator で C++ にして回した。Verilator の C++ は**クロック 1 回で回路全体を計算し終える**。ゲートの遅れは無く、途中の値は見えない。
この題は別の方式を試す。回路を**結線の表** (どのゲートの入力がどの線で、出力がどの線か) で持ち、ゲート 1 つが **1 時刻遅れて**出力を変えるとして、線の変化 (事象) を 1 時刻ずつ追う。
この方式は Verilog を使わずに回路図から直に作れ、**ゲートの遅れで出るひげ (ハザード)** も見える。作者の [Software-Defined-FPGA](https://github.com/tommie-jp/Software-Defined-FPGA) (結線の表を C で辿る試作) と同じ考えを、1-6 の全加算器で小さく書き直した。

## 論理図

図1 は 1-6 の図2 と同じ全加算器。線の名前をこの題の表に合わせた。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/05-soft-fpga-pico/circuit/22-gate-netlist.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 結線の表の 5 行 (ゲートの名前と、出力の線の名前 X1・S・G1・G2・COUT)
parts:
  A: port 1,3
  B: port 1,11
  CIN: port 1,17
  X1: xor 8,3
  A1: and 8,7
  X2: xor 20,3
  A2: and 20,11
  O1: or 28,7
  S: port 34,3
  COUT: port 34,7
wires:
  - 1,3 -- 3,3
  - 3,3 -- 3,7
  - 3,3 |- X1.a
  - 3,7 |- A1.a
  - 1,11 -- 5,11
  - 5,11 -- 5,3
  - 5,3 |- X1.b
  - 5,11 |- A1.b
  - X1.out -- 14,3
  - 14,3 |- X2.a
  - 14,3 -- 14,11
  - 14,11 |- A2.a
  - 1,17 -- 17,17
  - 17,17 -- 17,3
  - 17,3 |- X2.b
  - 17,11 |- A2.b
  - A1.out -- 25,7
  - 25,7 |- O1.a
  - A2.out -- 25,11
  - 25,11 |- O1.b
  - X2.out -- 34,3
  - O1.out -- 34,7
notes:
  - text 12,2.2: X1
  - text 24,10.2: G2
  - text 12,6.2: G1
style:
  grid: off
  pitch: 1.2
```

</details>

## 結線の表

| 行 | 種類 | 入力 1 | 入力 2 | 出力 |
| --- | --- | --- | --- | --- |
| X1 | XOR | A | B | X1 |
| X2 | XOR | X1 | CIN | S |
| A1 | AND | A | B | G1 |
| A2 | AND | X1 | CIN | G2 |
| O1 | OR | G1 | G2 | COUT |

線は 8 本 (A・B・CIN・X1・S・G1・G2・COUT)。表を替えれば別の回路になり、プログラムは替えなくてよい。

## 進め方

時刻 t ごとに次の 2 つを繰り返し、線が 1 本も変わらなくなったら止める。

1. 予定の値を線に当てる。値が本当に変わった線に印を付ける
2. 印の付いた線を入力に持つゲートだけ計算し、出力の値を**次の時刻**の予定にする

変わった所から先だけを計算するので、事象で進める (イベント駆動の) シミュレーションと呼ぶ。Verilog の `#1` の遅れを付けたゲート (`xor #1` など) と同じ動きになる (下の確かめ)。
1 時刻の間に予定が書き換わると後の値が勝つので、1 時刻より短いひげは出ない。

## Pico 2 のプログラム

C (Pico SDK) が第 1、MicroPython が第 2。Verilator を使わないので、MicroPython でも書ける。

`gates.c`:

```c
// 5-22 結線の表でゲートを真似る — 全加算器を、ゲート 1 つで 1 時刻遅れる表で計算する
#include <stdio.h>
#include "pico/stdlib.h"

#define PIN_LED 25                                  // 基板の LED。表を出すたびに反転

enum { A, B, CIN, X1, S, G1, G2, COUT, NNET };      // 線 (ネット) の番号
static const char *NAME[NNET] = {"A", "B", "CIN", "X1", "S", "G1", "G2", "COUT"};

typedef struct { char op; uint8_t a, b, y; } gate_t; // 結線の表の 1 行: 種類・入力 2 本・出力
static const gate_t NET[] = {
    {'^', A,  B,   X1},     // X1   = A xor B
    {'^', X1, CIN, S},      // S    = X1 xor CIN
    {'&', A,  B,   G1},     // G1   = A and B
    {'&', X1, CIN, G2},     // G2   = X1 and CIN
    {'|', G1, G2,  COUT},   // COUT = G1 or G2
};
#define NGATE (int)(sizeof NET / sizeof NET[0])

static uint8_t val[NNET];   // 今の値
static int8_t next[NNET];   // 次の時刻に変わる値 (-1 = 予定なし)

static uint8_t gate_out(const gate_t *g) {
    const uint8_t a = val[g->a], b = val[g->b];
    return g->op == '&' ? (a & b) : g->op == '|' ? (a | b) : (a ^ b);
}

// 入力を a・b・c にし、変化が無くなるまで 1 時刻ずつ進める。最後に線が変わった時刻を返す
static int settle(int a, int b, int c, bool log) {
    next[A] = (int8_t)a; next[B] = (int8_t)b; next[CIN] = (int8_t)c;
    int last = 0;
    for (int t = 0;; t++) {
        bool changed[NNET] = {false}, any = false;
        for (int n = 0; n < NNET; n++) {            // 1. 予定の値を当てる
            if (next[n] >= 0 && next[n] != val[n]) {
                val[n] = (uint8_t)next[n];
                changed[n] = any = true;
                last = t;
                if (log) printf("  t=%d %s=%d\n", t, NAME[n], val[n]);
            }
            next[n] = -1;
        }
        if (!any) return last;
        for (int i = 0; i < NGATE; i++)             // 2. 入力が変わったゲートだけ計算し、次の時刻に予定する
            if (changed[NET[i].a] || changed[NET[i].b])
                next[NET[i].y] = (int8_t)gate_out(&NET[i]);
    }
}

int main(void) {
    stdio_init_all();
    gpio_init(PIN_LED);
    gpio_set_dir(PIN_LED, GPIO_OUT);
    bool led = false;
    while (true) {
        for (int n = 0; n < NNET; n++) { val[n] = 0; next[n] = -1; }   // 全部 0 (釣り合った状態) から
        printf("A B CIN | S COUT | t\n");
        for (int v = 0; v < 8; v++) {
            const int t = settle(v >> 2 & 1, v >> 1 & 1, v & 1, false);
            printf("%d %d %d   | %d %d    | %d\n", v >> 2 & 1, v >> 1 & 1, v & 1, val[S], val[COUT], t);
        }
        printf("111 -> 011:\n");                  // A だけを 1 から 0 に
        settle(0, 1, 1, true);
        gpio_put(PIN_LED, led = !led);
        sleep_ms(5000);                             // 5 s ごとに同じ表を出し直す
    }
}
```

- `NET[]` が結線の表。`gate_out` は表の 1 行を計算する。`settle` が「進め方」の 1・2 を回す
- 表を毎回はじめから見て、入力が変わったゲートを探す。大きい回路では、線ごとに「この線を入力に持つゲート」の表 (ファンアウトの表) を先に作る
- 入力の 8 通りを 000 から順に入れ、どの線も変わらなくなった時刻を `t` に出す。最後に 111 から A だけを 0 にした時の線の変化を全部出す
- USB の端末を開く前に出た字は捨てられるので、5 s ごとに同じ表を出し直す

`CMakeLists.txt` (Verilator は要らない。USB は 5-14 と同じく TinyUSB 入りの Pico SDK で):

```cmake
cmake_minimum_required(VERSION 3.13)
set(PICO_BOARD pico2 CACHE STRING "Board type")
include(pico_sdk_import.cmake)
project(gates C CXX ASM)
pico_sdk_init()
add_executable(gates gates.c)
target_link_libraries(gates pico_stdlib)
pico_enable_stdio_usb(gates 1)
pico_enable_stdio_uart(gates 0)
pico_add_extra_outputs(gates)
```

ビルドして `build/gates.uf2` (61 440 バイト、text 34 480 バイト) ができた。Verilator のランタイムが無いので、5-5 の `.uf2` の 3 分の 2 ほど。**実機では動かしていない。**

MicroPython 版 (`gates.py`):

```python
# 5-22 結線の表でゲートを真似る (MicroPython 版) — C 版と同じ表・同じ進め方
import time
from machine import Pin

A, B, CIN, X1, S, G1, G2, COUT = range(8)           # 線 (ネット) の番号
NAME = ("A", "B", "CIN", "X1", "S", "G1", "G2", "COUT")
NET = (                                             # 結線の表: 種類・入力 2 本・出力
    ("^", A, B, X1),        # X1   = A xor B
    ("^", X1, CIN, S),      # S    = X1 xor CIN
    ("&", A, B, G1),        # G1   = A and B
    ("&", X1, CIN, G2),     # G2   = X1 and CIN
    ("|", G1, G2, COUT),    # COUT = G1 or G2
)
val = [0] * 8               # 今の値
nxt = [-1] * 8              # 次の時刻に変わる値 (-1 = 予定なし)


def gate_out(op, a, b):
    x, y = val[a], val[b]
    return x & y if op == "&" else (x | y if op == "|" else x ^ y)


def settle(a, b, c, log=False):
    """入力を a・b・c にし、変化が無くなるまで 1 時刻ずつ進める。最後に線が変わった時刻を返す"""
    nxt[A], nxt[B], nxt[CIN] = a, b, c
    last, t = 0, 0
    while True:
        changed = [False] * 8
        for n in range(8):                          # 1. 予定の値を当てる
            if nxt[n] >= 0 and nxt[n] != val[n]:
                val[n] = nxt[n]
                changed[n] = True
                last = t
                if log:
                    print("  t=%d %s=%d" % (t, NAME[n], val[n]))
            nxt[n] = -1
        if not any(changed):
            return last
        for op, ia, ib, y in NET:                   # 2. 入力が変わったゲートだけ計算し、次の時刻に予定する
            if changed[ia] or changed[ib]:
                nxt[y] = gate_out(op, ia, ib)
        t += 1


led = Pin(25, Pin.OUT)                              # 基板の LED。表を出すたびに反転
while True:
    for n in range(8):                              # 全部 0 (釣り合った状態) から
        val[n], nxt[n] = 0, -1
    print("A B CIN | S COUT | t")
    for v in range(8):
        t = settle(v >> 2 & 1, v >> 1 & 1, v & 1)
        print("%d %d %d   | %d %d    | %d" % (v >> 2 & 1, v >> 1 & 1, v & 1, val[S], val[COUT], t))
    print("111 -> 011:")                            # A だけを 1 から 0 に
    settle(0, 1, 1, log=True)
    led.value(not led.value())
    time.sleep_ms(5000)                             # 5 s ごとに同じ表を出し直す
```

## 出る字

端末 (5-14 の「端末で読む」) に 5 s ごとに次が出る。C 版と MicroPython 版で同じ字。

```text
A B CIN | S COUT | t
0 0 0   | 0 0    | 0
0 0 1   | 1 0    | 1
0 1 0   | 1 0    | 2
0 1 1   | 0 1    | 2
1 0 0   | 1 0    | 2
1 0 1   | 0 1    | 2
1 1 0   | 0 1    | 2
1 1 1   | 1 1    | 1
111 -> 011:
  t=0 A=0
  t=1 X1=1
  t=1 G1=0
  t=2 S=0
  t=2 G2=1
  t=2 COUT=0
  t=3 COUT=1
```

- 表の S と COUT は全加算器の真理値表 (1-6) と同じ
- `t` は、前の行の入力から替えて、線が落ち着くまでの時刻。ゲートが 2 段 (X1 → X2・A1 → O1) なので 2 が多い。001 と 111 は X1 が変わらず、1 で落ち着く
- 111 → 011 では、COUT は前も後も 1 なのに、t=2 で 1 時刻だけ 0 に落ちる

## シミュレーションの波形

図2 は上の 111 → 011 の字を波形にした物 (1 時刻を 1 µs と置いた)。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/05-soft-fpga-pico/logic/22-gate-netlist.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 A だけを 1 から 0 にすると、COUT が 1 時刻だけ 0 に落ちる (1 µs を 1 時刻と置いた)
device: generic
time: 1us/div
start: -2us
signals:
  A: edges -2us=1 0s=0
  B: high
  CIN: high
  X1: edges -2us=0 1us=1
  G1: edges -2us=1 1us=0
  G2: edges -2us=0 2us=1
  S: edges -2us=1 2us=0
  COUT: edges -2us=1 2us=0 3us=1
cursors: [2.5us, 3.5us]
trigger: A falling at 0s
```

</details>

- A が落ちると、G1 は 1 時刻後に 0 になるが、G2 が 1 になるのは X1 を通るのでもう 1 時刻後。その 1 時刻の間、OR の入力が両方 0 になり COUT が落ちる
- このひげを**静的ハザード**と呼ぶ。Verilator の 1 クロックの計算では、COUT は 1 のままで見えない。実物のゲートでは遅れは ns (ナノ秒) で、ひげの幅もゲートの遅れの差で決まる

## 見るべき値

| 見る所 | 見るべき値 | 分かること |
| --- | --- | --- |
| S・COUT の 8 行 | 1-6 の真理値表と同じ (PC・picoemu の値) | 結線の表で回路が計算できる |
| 落ち着く時刻 `t` | 000 は 0、001 と 111 は 1、ほかは 2 | 段の数だけ遅れる |
| 111 → 011 の COUT | t=2 で 0、t=3 で 1 (図2 のカーソルの間 1 時刻) | ゲートの遅れでひげが出る |
| Pico 2 で 1 時刻の計算にかかる時間 | (測って書く) µs | Verilator の方式との速さの違い。表をなめる分だけ遅い見込み |

## シミュレーションでの確かめ

同じ全加算器を Icarus Verilog のゲート (`xor #1`・`and #1`・`or #1`、1 時刻の遅れ) で書き、同じ入力の並びを 10 時刻ごとに入れた (`sim/22-gate-netlist-tb.v`、Icarus Verilog 12.0 の iverilog と vvp。14.0 でも同じ出力)。
C の表の方式の出力と、`sim/22-gate-netlist-cmp.py` で突き合わせた。

| 項目 | C の表の方式 | Verilog の `#1` のゲート | 判定 |
| --- | --- | --- | --- |
| 8 行の S・COUT・落ち着く時刻 | 上の表 | 8 行とも同じ | 合った |
| 111 → 011 で変わる線と時刻 | t=0 A=0、t=1 X1=1・G1=0、t=2 S=0・G2=1・COUT=0、t=3 COUT=1 | 同じ 7 つ | 合った |

## プログラムでの確かめ

| 層 | 道具 | 何を見たか | 結果 |
| --- | --- | --- | --- |
| A | `tests/pico/host/cases/05-22-gate-netlist.c` (SDK のモック) | 6 s で表を 2 回、字が上の「出る字」と 1 字も違わない。GP25 (LED) が 2 回反転 | 通った |
| A' | `tests/pico/upy/cases/05-22-gate-netlist.py` (`machine` のスタブ) | MicroPython 版の字が C 版と同じ。LED が 2 回反転 | 通った |
| ビルド | 本文の Docker イメージ (`wb-pico-sdk` の Pico SDK 2.2.0、TinyUSB 入り) | `gates.uf2` が 61 440 バイト、text 34 480 バイト | 合った |
| D | picoemu (版は [5-2](02-counter-led.md#エミュレータ-picoemu-での確かめ))。USB の 2 行を外し、字を UART0 に出す `.uf2` で | 出る字が上と同じで、くり返し出る | 合った |

確かめられなかったもの。

- Pico 2 の実機での速さ (1 時刻の計算の時間)。picoemu の時間は機能のモデルで、実時間は対象外
- USB の端末で読んだ字 (実機)

## 出典

自作。結線の表と事象で進める考えは作者の [tommie-jp/Software-Defined-FPGA](https://github.com/tommie-jp/Software-Defined-FPGA) (コミット `11ac8b3`。時刻の輪 (タイムホイール) とファンアウトの表を C で持つ試作) に倣い、この題の大きさに書き直した。
全加算器は 1-6。Verilog の遅れのあるゲートは Icarus Verilog で回した。

参考: [ハザード (論理回路) - Wikipedia](https://ja.wikipedia.org/wiki/%E3%83%8F%E3%82%B6%E3%83%BC%E3%83%89_(%E8%AB%96%E7%90%86%E5%9B%9E%E8%B7%AF))、[Raspberry Pi Pico SDK (GitHub)](https://github.com/raspberrypi/pico-sdk)
