---
book: fpga
chapter: 5
id: 5-21
title: 最適化で何倍速くなるか
tier: 200
source: 自作
board: BB
device: PICO
---

# 5-21 最適化で何倍速くなるか

> [!WARNING]
> **この題は実機で組んでいない。** 7 通りの `.uf2` をビルドし、大きさと、エミュレータ (picoemu) のモデルの時間と、PC での時間を出したが、Pico 2 には書き込んでいない。
> **Pico 2 の実機で何倍速くなるかは測っていない** (表の空欄は測って書く)。picoemu と PC の数は比べ方の見当で、実機の値ではない。

5-6 で、Soft-FPGA の 1 クロックは回路の規模で長くなることを見た。回路を替えずに速くする手は、**C++ にするとき・機械語にするときの最適化**と、**どこから命令を読むか**の 2 つ。
この題では同じ回路を 7 通りにビルドし、5-5 の測り方で 1 クロックの長さを比べる。

| 決め | 内容 |
| --- | --- |
| 回路 | 5-6 の `many` (32 ビットのカウンタ 256 本、`-GN=256`)。計算が重く、最適化の差が出やすい |
| 主ループ | 5-5 の `clock55.cpp` と同じ形。CLK (GP16) が 1 クロック、AUX (GP17) が 1000 クロックごとに反転 |
| 比べ方 | AUX の周期 ÷ 2000 を 1 クロックの平均にする (5-5 と同じ) |

## 比べる 7 通り

| 名前 | gcc | Verilator | 置き場 | 何を見るか |
| --- | --- | --- | --- | --- |
| `opt521` (基準) | `-O2` | 既定 (`-O1`) | フラッシュ | 5-1 の `add_soft_fpga` のまま |
| `opt521_o0` | `-O0` | 既定 | フラッシュ | 最適化しない機械語 |
| `opt521_os` | `-Os` | 既定 | フラッシュ | 大きさを優先した機械語 |
| `opt521_o3` | `-O3` | 既定 | フラッシュ | 速さを優先した機械語 |
| `opt521_v0` | `-O2` | `-O0` | フラッシュ | Verilator が C++ を書くときの最適化を切る |
| `opt521_v3` | `-O2` | `-O3` | フラッシュ | Verilator の強い最適化 |
| `opt521_ram` | `-O2` | 既定 | RAM | 起動時に全部を RAM に写し、フラッシュから読まない |

Pico 2 はふだん外付けのフラッシュから命令を読む (XIP)。キャッシュに無い命令はフラッシュから取るので遅い。`copy_to_ram` は起動時にプログラムを RAM に写す。
Verilator の最適化の既定は `-O1` (Verilator の利用者の手引きの `-O` の項)。

## 図を載せない理由

回路図と実体配線図は載せない。5-5 の図1・図2 のブレッドボードをそのまま使い、プログラムだけが替わるから。

## 部品

5-5 と同じ。電源は 3.3 V (Pico 2 の GPIO。5 V を入れない理由は 0-3)。

## Pico 2 のプログラム

作業用のフォルダと `board.h` は 5-5、`many.v` は 5-6 のまま。ビルドは [5-1 の「ビルドする」](01-verilator-on-pico.md#ビルドする)。

`opt521.cpp`:

```cpp
// 5-21 最適化で何倍速くなるか — 5-5 の測り方で many (N = 256) を空回しする
#include "board.h"
#include "Vmany.h"

int main() {
    board_init();
    static Vmany top;

    top.rst = 1;                    // 1 クロックだけリセットし、clk = 0 で止める
    top.clk = 0; top.eval();
    top.clk = 1; top.eval();
    top.clk = 0; top.eval();
    top.rst = 0;

    unsigned n = 0;
    while (true) {
        gpio_put(PIN_CLK, 1);
        top.clk = 1; top.eval();    // 立ち上がり: 256 本のカウンタが進む
        put_leds(top.sum >> 28);    // sum[31:28] を LED へ
        gpio_put(PIN_CLK, 0);
        top.clk = 0; top.eval();    // 立ち下がり
        if (++n == 1000) {          // 1000 クロックごとに AUX を反転
            n = 0;
            gpio_xor_mask(1u << PIN_AUX);
        }
    }
}
```

`verilate.sh` の最後に、Verilator の最適化を替えた 2 行を足す。クラスの名前は同じ `Vmany` で、置くフォルダだけを分ける。

```bash
# WSL2 の bash
verilator --cc --no-timing --no-trace -Wall --prefix Vmany -GN=256 -O0 --Mdir v_many_vo0 many.v
verilator --cc --no-timing --no-trace -Wall --prefix Vmany -GN=256 -O3 --Mdir v_many_vo3 many.v
```

`CMakeLists.txt` の最後に次を足す。`add_soft_fpga` は `-O2` を付けるので、その後ろに別の `-O` を足すと後ろのほうが効く。

```cmake
add_soft_fpga(opt521     opt521.cpp many)       # 基準
add_soft_fpga(opt521_o0  opt521.cpp many)
target_compile_options(opt521_o0 PRIVATE -O0)
add_soft_fpga(opt521_os  opt521.cpp many)
target_compile_options(opt521_os PRIVATE -Os)
add_soft_fpga(opt521_o3  opt521.cpp many)
target_compile_options(opt521_o3 PRIVATE -O3)
add_soft_fpga(opt521_v0  opt521.cpp many_vo0)   # Verilator -O0
add_soft_fpga(opt521_v3  opt521.cpp many_vo3)   # Verilator -O3
add_soft_fpga(opt521_ram opt521.cpp many)
pico_set_binary_type(opt521_ram copy_to_ram)    # 全部を RAM に写してから走る
```

5-1 の手順で 7 つともビルドできた。**実機では動かしていない。**

| 名前 | `.uf2` (バイト) | text (バイト) |
| --- | --- | --- |
| `opt521` | 94 720 | 51 020 |
| `opt521_o0` | 171 520 | 89 508 |
| `opt521_os` | 89 600 | 48 468 |
| `opt521_o3` | 97 792 | 52 628 |
| `opt521_v0` | 96 256 | 51 780 |
| `opt521_v3` | 94 720 | 51 020 |
| `opt521_ram` | 94 208 | 50 912 |

`opt521_v3` は基準と同じ大きさで、Verilator の出した C++ も `-O1` と 1 字も違わなかった (この回路では `-O3` で増える最適化が無い)。

## 計器の設定

計器は AD3 の Logic。7 つの `.uf2` を 1 つずつ書き込み、同じ設定で測る。

| 計器 | 設定 |
| --- | --- |
| Logic | DIO1 (AUX) を Enable。AUX の 2 周期が窓 (32 768 標本) に入る標本化。図1 は 50 kHz、50 ms/div |
| トリガ | DIO1 の立ち上がり |
| カーソル | 続く 2 つの H の真ん中。ΔX (Δ はデルタ) ÷ 2000 が 1 クロックの平均 |
| `opt521_o0` | 1 クロックが長い (下の見当で 20 倍ほど) ので、窓を 5 s ほどに広げる |

## Logic に見えるはずの画面

図1 は基準 (`opt521`) を picoemu のモデルの値 (1 クロック 105.8 µs (マイクロ秒)) で描いた。**実機の値ではない**。見るのは読み方 (ΔX ÷ 2000)。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/05-soft-fpga-pico/logic/21-optimize-speed.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図1 AUX の 1 周期は 2000 クロック (picoemu のモデルの値。実測ではない)
device: ad3
time: 50ms/div
start: -50ms
sample: 50kHz
signals:
  AUX: dio1 clock 4.7259Hz
cursors: [52.9ms, 264.5ms]
trigger: AUX rising at 0s
```

</details>

- ΔX = 211.6 ms ÷ 2000 = 105.8 µs が 1 クロック (picoemu のモデルの値)

## 見るべき値

picoemu の列は、命令ごとの周期のモデルで数えた時間 (フラッシュの待ちが無い)。PC の列は手元の PC (x86-64) で同じ `many` を回した時間の比。**どちらも Pico 2 の実測ではない。**

| 名前 | picoemu の 1 クロック | 基準より何倍速いか (picoemu) | 何倍速いか (PC) | Pico 2 の 1 クロック (実測) | 何倍速いか (実測) |
| --- | --- | --- | --- | --- | --- |
| `opt521` (基準) | 105.8 µs | 1 | 1 | (測って書く) µs | 1 |
| `opt521_o0` | 2154.5 µs | 0.049 (20 倍遅い) | 0.26 | (測って書く) µs | (測って書く) |
| `opt521_os` | 125.2 µs | 0.85 | 0.99 | (測って書く) µs | (測って書く) |
| `opt521_o3` | 100.7 µs | 1.05 | 1.00 | (測って書く) µs | (測って書く) |
| `opt521_v0` | 119.1 µs | 0.89 | 0.92 | (測って書く) µs | (測って書く) |
| `opt521_v3` | 105.8 µs | 1 (C++ が同じ) | 1.00 | (測って書く) µs | (測って書く) |
| `opt521_ram` | 105.8 µs | 1 (picoemu にフラッシュの待ちが無い) | — | (測って書く) µs | (測って書く) |

見るとよいこと:

- **最適化を切る (`-O0`) と桁で遅くなる**。基準の `-O2` から上は、`-O3` でも 1 割に届かない見当。速さが足りないときに最初に見るのは、最適化が付いているか
- `-Os` は text を 5 % 減らし、picoemu では 1 クロックが 18 % 長い。フラッシュのキャッシュに収まりやすくなるので、実機では差が縮むかもしれない (見込み)
- `copy_to_ram` の効き目は picoemu では出ない。実機ではフラッシュの読み出しの待ちが消えるはずで、**この列だけは実測でしか分からない**
- どれも数割の話で、回路を半分にすれば (5-6) クロックはほぼ倍になる。最適化は回路の規模の代わりにはならない

## シミュレーションでの確かめ (対象外を含む)

| 何を | 道具 | 何が出たか |
| --- | --- | --- |
| lint | Verilator 5.048 (`verilate.sh`、`-Wall`) | `-O0`・`-O1`・`-O3` とも警告なし |
| ビルドと大きさ | 本文の Docker イメージ (`sfa-dev:local` の Verilator 5.048、`wb-pico-sdk` の Pico SDK 2.2.0、`arm-none-eabi-gcc` 13.2.1) | 上の大きさの表 |
| Verilator の `-O3` | `diff` | `v_many` と `v_many_vo3` の C++ が同じ。`v_many_vo0` は違う |
| picoemu の時間 | picoemu (版は [5-2](02-counter-led.md#エミュレータ-picoemu-での確かめ))、1 億命令 | `python3 sim/21-optimize-speed-emu.py ./picoemu <.uf2 のフォルダ>` が CLK の立ち上がりの間の平均を出す。上の表の値 |
| PC の時間 | 手元の Verilator 5.042 と g++ (x86-64)、`sim/21-optimize-speed-pc.cpp` で 20 万クロック、3 回 | 基準 (`-O1`・`-O2`) 1278〜1291 ns、gcc `-O0` 4973〜5018 ns、`-Os` 1290〜1293 ns、`-O3` 1276〜1293 ns、Verilator `-O0` 1380〜1452 ns、`-O3` 1274〜1304 ns。比は中ほどの値で出した |
| 回路の答え | PC の 6 通り | 20 万クロックの後の `sum` はどれも `03194000` で同じ |

確かめられなかったもの。

- Pico 2 の実機の 1 クロックの時間 (7 通りとも)。とくに `copy_to_ram` の効き目 (picoemu にも PC にもフラッシュの待ちが無い)
- picoemu の時間が実機とどれだけ合うか。picoemu の比は命令の数の比に近く、実機の比はキャッシュとフラッシュで変わる

## 出典

自作。gcc の `-O` は [GCC の Optimize Options](https://gcc.gnu.org/onlinedocs/gcc/Optimize-Options.html)、Verilator の `-O` は [Verilator User's Guide](https://veripool.org/guide/latest/) の実行の項、`copy_to_ram` は Raspberry Pi の Pico SDK の `pico_set_binary_type`。
回路の `many.v` は 5-6、測り方は 5-5。

参考: [Raspberry Pi Pico SDK (GitHub)](https://github.com/raspberrypi/pico-sdk)
