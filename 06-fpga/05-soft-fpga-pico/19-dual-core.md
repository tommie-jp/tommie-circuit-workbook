---
book: fpga
chapter: 5
id: 5-19
title: 2 つのコアで回す — コア 1 を eval 専用にする
tier: 200
source: 自作
board: BB
device: PICO
---

# 5-19 2 つのコアで回す — コア 1 を eval 専用にする

> [!WARNING]
> **この題は実機で組んでいない。** Pico 2 のプログラムは `.uf2` までビルドし、PC とエミュレータ (picoemu) で行の並びと AUX の反転を確かめたが、実機には書き込んでいない。
> 1 クロックの時間と、字を出すクロックの伸びは**測っていない**。図1・図2 の時間の目盛は仮。

5-14 では、USB シリアルに字を出すと、その時間が 1 クロックに足された。Soft-FPGA の主ループが、回路の計算と字の送り出しの 2 つの仕事を 1 つのコアで順にしているからだ。
Pico 2 の RP2350 には Cortex-M33 のコアが 2 つある。**コア 1 には `eval()` だけを回させ、字を出す仕事はコア 0 に任せる。** 字を出す時間はコア 1 のクロックに入らない。

| 決め | 内容 |
| --- | --- |
| 回路 | 2-4 のカウンタを 32 ビットにした物 (`counter.v`、`-GW=32`。5-5 の `counter32`) |
| 1 クロック | 5-5 と同じ。CLK (GP16) を H にして立ち上がりの `eval()`、L にして立ち下がりの `eval()` |
| AUX (GP17) | 1000 クロックごとに反転 |
| 出す行 | 1000 クロックごとに `count=<count の値>` を USB シリアルへ |
| SW1 OFF (1 コア) | コア 0 が 1000 クロック回すたびに自分で `printf` する (5-14 と同じ形) |
| SW1 ON (2 コア) | コア 1 が回し、1000 クロックごとに `count` をコアの間の箱 (FIFO) に入れる。コア 0 は箱から出して `printf` するだけ |

SW1 は起動したときに 1 度だけ読む。替えたら Pico 2 をリセットする。

## コアの間の箱

RP2350 には、コア 0 とコア 1 の間で 32 ビットの値を渡す FIFO が向きごとに 1 つずつある。深さは数語で、Pico SDK 2.2.0 の `pico/multicore.h` の説明では RP2350 で 4 語 (同じ SDK のレジスタの定義の注釈は 8 語と書く。どちらでもこの題の形は変わらない)。
コア 1 は `multicore_fifo_wready()` で空きを見てから入れる。**満杯なら入れずに次へ進む。** コア 0 の字の送り出しが遅れても、コア 1 は待たない。
そのとき抜けるのは行で (`count=5000` の次が `count=9000` など)、クロックは止まらない。

回路の C++ のモデル `top` は、コア 1 を起こした後はコア 1 だけが触る。コア 0 は箱から出た値だけを使う。
5-1 の `pico_tls.cpp` は 2 つのコアに同じ `thread_local` の置き場を返すので、両方のコアでモデルを動かすと壊れる (この題の形なら起きない)。

## 図を載せない理由

回路図と実体配線図は載せない。5-5 の図1・図2 のブレッドボードをそのまま使い、プログラムと測り方だけが替わるから。

## 部品

5-5 と同じと USB ケーブル 1 本。電源は USB の 5 V から Pico 2 が 3.3 V を作る (GPIO は 3.3 V、0-3)。

## Pico 2 のプログラム

作業用のフォルダと `board.h` は 5-5 のまま、`counter32` も 5-5 の `verilate.sh` の行のまま。ビルドは [5-1 の「ビルドする」](01-verilator-on-pico.md#ビルドする)。

`dual519.cpp`:

```cpp
// 5-19 2 つのコアで回す — コア 1 は eval だけ、コア 0 は字を出す
#include <stdio.h>
#include "board.h"
#include "pico/multicore.h"
#include "Vcounter32.h"

constexpr uint32_t EVERY = 1000;    // 1000 クロックに 1 行

static Vcounter32 top;

static inline void one_clock() {    // 5-5 と同じ 1 クロック
    gpio_put(PIN_CLK, 1);
    top.clk = 1; top.eval();        // 立ち上がり: count が 1 進む
    put_leds(top.count >> 4);
    gpio_put(PIN_CLK, 0);
    top.clk = 0; top.eval();        // 立ち下がり
}

static void core1_main() {          // コア 1: eval だけを回す
    uint32_t n = 0;
    while (true) {
        one_clock();
        if (++n == EVERY) {
            n = 0;
            gpio_xor_mask(1u << PIN_AUX);
            if (multicore_fifo_wready())    // 箱が空いていれば count を渡す。満杯なら渡さずに進む
                multicore_fifo_push_blocking(top.count);
        }
    }
}

int main() {
    stdio_init_all();
    board_init();
    top.rst = 1;                    // 1 クロックだけリセットし、clk = 0 で止める
    top.clk = 0; top.eval();
    top.clk = 1; top.eval();
    top.clk = 0; top.eval();
    top.rst = 0;

    if (read_sw() & 0x8u) {         // SW1 ON: コア 1 が回し、コア 0 は字を出すだけ
        multicore_launch_core1(core1_main);
        while (true) {
            const uint32_t c = multicore_fifo_pop_blocking();
            printf("count=%lu\n", (unsigned long)c);
        }
    }
    uint32_t n = 0;                 // SW1 OFF: コア 0 が両方をする (5-14 と同じ形)
    while (true) {
        one_clock();
        if (++n == EVERY) {
            n = 0;
            gpio_xor_mask(1u << PIN_AUX);
            printf("count=%lu\n", (unsigned long)top.count);
        }
    }
}
```

- `multicore_launch_core1` がコア 1 で `core1_main` を走らせる。コア 0 はその後 `multicore_fifo_pop_blocking` で値を待ち、来たら 1 行出す
- 1000 クロックの数え方と AUX の反転は、どちらの道でも同じ。だから AUX の周期 ÷ 2000 で 2 つを比べられる
- リセットは `clk = 0` で終えるので、`count` は立ち上がりの数と同じ。行は `count=1000`、`count=2000` … と並ぶ

`CMakeLists.txt` の最後に次の 4 行を足す。`pico_multicore` がコア 1 を起こす部品、下の 2 行は 5-14 と同じ USB の指定。

```cmake
add_soft_fpga(dual519 dual519.cpp counter32)
target_link_libraries(dual519 pico_multicore)
pico_enable_stdio_usb(dual519 1)
pico_enable_stdio_uart(dual519 0)
```

USB を付けるには TinyUSB 入りの Pico SDK でビルドする (5-14 の「手元のビルド環境の注意」と同じ打ち方)。
`build_usb/dual519.uf2` は 122 368 バイト、`arm-none-eabi-size` は text 64 920・bss 7 076 バイト (Verilator 5.048、Pico SDK 2.2.0)。**実機では動かしていない。**

## 計器の設定

計器は AD3 の Logic。5-5 の測り方を 2 つの道で繰り返す。

| 計器 | 設定 |
| --- | --- |
| Logic | DIO0 (CLK)・DIO1 (AUX) を Enable。標本化 10 MHz から |
| トリガ | DIO1 の立ち上がり (AUX が反転したクロック、つまり字を出すクロックの前後を見る) |
| カーソル | AUX の反転の前の CLK の H の真ん中と、次の H の真ん中。ΔX (Δ はデルタ) がそのクロックの長さ |
| 平均 | 標本化を下げて AUX の 2 周期を窓に入れ、AUX の周期 ÷ 2000 を 1 クロックの平均にする |
| 端末 | 5-14 と同じく、開いた状態と閉じた状態の両方で測る |

## Logic に見えるはずの画面

図1・図2 は**時間の目盛も L の伸びも仮** (1 クロックを 10 µs (マイクロ秒)、字を出すクロックの L を 15 µs と置いた)。見るのは形の違いで、数は測って書く。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/05-soft-fpga-pico/logic/19-dual-core-1.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図1 SW1 OFF (1 コア)。字を出すクロックだけ L が伸びる (目盛と伸びは仮。実測ではない)
device: ad3
time: 5us/div
start: -5us
sample: 10MHz
signals:
  CLK: dio0 edges -5us=0 0s=1 5us=0 10us=1 15us=0 20us=1 25us=0 40us=1 45us=0
  AUX: dio1 edges -5us=0 25us=1
cursors: [22.5us, 42.5us]
trigger: CLK rising at 0s
```

</details>

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/05-soft-fpga-pico/logic/19-dual-core-2.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 SW1 ON (2 コア)。AUX が反転しても CLK の周期は変わらない (目盛は仮。実測ではない)
device: ad3
time: 5us/div
start: -5us
sample: 10MHz
signals:
  CLK: dio0 clock 100kHz
  AUX: dio1 edges -5us=0 25us=1
cursors: [22.5us, 32.5us]
trigger: CLK rising at 0s
```

</details>

- 図1 は 1 つのコアの形。AUX が反転したクロックだけ、L が `printf` の分だけ長い。カーソルの ΔX は普通のクロックより長い
- 図2 は 2 つのコアの形。字はコア 0 が出すので、AUX の反転の前後でも CLK の周期は変わらない

## 見るべき値

| 測る所 | 見るべき値 | 分かること |
| --- | --- | --- |
| 端末の行 | `count=1000`、`count=2000` … (PC・picoemu の値) | 1000 クロックごとに 1 行 |
| SW1 OFF の 1 クロックの平均 (AUX の周期 ÷ 2000) | (測って書く) µs | `printf` の時間が 1000 クロックに 1 回足される |
| SW1 OFF の AUX の反転のクロックの長さ (図1 の ΔX) | (測って書く) µs | 字を出す 1 回の時間 |
| SW1 ON の 1 クロックの平均 | (測って書く) µs | 5-6 の `counter32` の値に近いはず (見込み) |
| SW1 ON の AUX の反転のクロックの長さ (図2 の ΔX) | (測って書く) µs | 箱に入れる時間だけ。普通のクロックとほぼ同じはず (見込み) |
| SW1 ON で行が抜けるか | (測って書く) | 端末を閉じる・遅い端末で、コア 0 が追いつかないと行が飛ぶ |

2 つのコアに分けても、`eval()` そのものは速くならない。速くなるのは**ほかの仕事に取られていた時間**だけで、5-6 の回路の規模の差はそのまま残る。

## シミュレーションでの確かめ (対象外を含む)

SW1 OFF の道は、手元の Verilator 5.042 で `counter.v` を `-GW=32` で C++ にし、本文の `board.h`・`dual519.cpp` を替え玉の GPIO (`sim/pcstub/`) で PC で 3000 クロック回した
(`sim/19-dual-core-pc.cpp`。5-5 と同じ `sed` に、`pico/multicore.h` の行を消す行を足した)。2 つのコアの道は PC の替え玉では回せないので、picoemu で確かめた。
`.uf2` と `arm-none-eabi-size` は本文の Docker イメージ (5-14 と同じ。TinyUSB 入りの Pico SDK 2.2.0) でのビルド。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`counter.v -GW=32`、`-Wall`) | 警告なし | 警告なし | 合った |
| SW1 OFF の行 | `count=1000`・`2000`・`3000` | 3 行とも同じ。CLK の立ち上がり 3000、AUX の反転 3 回、コア 1 は起こさない | 合った |
| `.uf2` の大きさ | 122 368 バイト、text 64 920・bss 7 076 バイト | 同じ | 合った |

### エミュレータ (picoemu) での確かめ

picoemu (版と手順は [5-2](02-counter-led.md#エミュレータ-picoemu-での確かめ)) は USB の CDC が数行で止まる (5-14) ので、本文の `CMakeLists.txt` から USB の 2 行を外して字を UART0 に出す `.uf2` を別に作って載せた (本文のプログラムは同じ)。
2 つのコアは picoemu の `-cores 2` で動かした。確かめは `python3 sim/19-dual-core-emu.py ./picoemu dual519_uart.uf2`。

| 項目 | 本文の数字 | picoemu の結果 | 判定 |
| --- | --- | --- | --- |
| SW1 OFF の行 | 1000 ごとに抜けなし | 616 行 (`count=1000` 〜 `count=616000`)、抜けなし | 合った |
| SW1 OFF の AUX | 1000 クロックごとに反転 | 反転の間の CLK の立ち上がりはどれも 1000 | 合った |
| SW1 ON (コア 1 が回す) の行 | 1000 ごとの値 | 壁時計 20 s の打ち切りで 2527〜3015 行 (走らせるたびに変わる)、`count=1000` から抜けなし (箱が満杯にならなかった。picoemu の UART が待たないためと見ている) | 合った |
| SW1 ON の AUX | 1000 クロックごとに反転 | 反転の間の CLK の立ち上がりはどれも 1000。CLK はコア 1 だけが動かした | 合った |
| 1 クロックの時間・伸び・行の抜け | 測って書く | 2 つのコアの picoemu はスレッドで回り、時間はモデルの値にもならない | 対象外 (実時間) |

確かめられなかったもの。

- 2 つの道の 1 クロックの時間、字を出すクロックの伸び、USB の端末で行が抜けるか (実機)

## 出典

自作。コア 1 の起こし方と FIFO は Raspberry Pi の Pico SDK の `pico_multicore`、FIFO の深さは同じ SDK の `pico/multicore.h` と `hardware/regs/sio.h` の注釈。コアの間の FIFO の仕組みは [RP2350 Datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf) の SIO の章。測り方は 5-5、字を出す形は 5-14。

参考: [Raspberry Pi Pico SDK (GitHub)](https://github.com/raspberrypi/pico-sdk)
