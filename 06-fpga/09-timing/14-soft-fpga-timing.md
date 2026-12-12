---
book: fpga
chapter: 9
id: 9-14
title: Soft-FPGA にタイミングはあるか — 計算の順と遅れ
tier: 200
source: 自作
board: BB
device: PICO
---

# 9-14 Soft-FPGA にタイミングはあるか — 計算の順と遅れ

> [!WARNING]
> **この題は実機で組んでいない。** Verilog の lint、`.uf2` のビルド、同じ主ループを PC で回して出力の変わる順を確かめるところまでを行った。
> Pico 2 に書き込んで測ってはいない。1 周の時間・入力から出力までの遅れ・ピンの間のずれは、測って表に書く。

9-1 で「Soft-FPGA には窓 (セットアップとホールド) が無い」と書いた。9-2〜9-13 で見た実物の FPGA のタイミングの話は、
Soft-FPGA (第 5 章) ではどうなるか。この題では、実物の FPGA で問題になった 3 つを、同じ Verilog で Soft-FPGA に載せて確かめる。

| 実物の FPGA で見たこと | Soft-FPGA では |
| --- | --- |
| 組み合わせの出力のグリッチ (9-5) | 出ない。`eval()` は回路を最後まで計算し終えてからピンに書く |
| 窓とメタステーブル (9-1・9-6) | 無い。入力は 1 周に 1 回、`eval()` の前に読むだけ |
| 出力の遅れとずれ (9-13) | **ある**。入力から出力までは最大で 1 周ぶん遅れ、出力の 2 本は**書く順に**変わる |

Soft-FPGA のタイミングは「線の遅れ」ではなく「**計算の順**」で決まる。主ループの 3 手 (読む・eval・書く。5-3) の順と、書き方で変わる。

## 説明

- 入力は 1 周に 1 回だけ読む。周の途中で入力が変わっても、次の周の頭まで回路は知らない。入力から出力までの遅れは、
  「次に読むまで (0〜1 周)」と「読んでから書くまで (eval の時間)」の和になる。1 周の時間は回路の規模で変わる (5-6)
- 組み合わせの出力 (`b = ~a`) も、FF の出力 (`q`) も、同じ周の終わりに書く。実物の FPGA では `b` は ns で、`q` はクロックの立ち上がりまで待って変わるが、
  Soft-FPGA では**同じ周に一緒に出る** (主ループの 1 周が 1 クロックで、読んだ値はその周の立ち上がりで FF に入るから)
- 出力を `gpio_put` で 1 本ずつ書くと、ピンは書いた順に、命令の数ぶんずれて変わる。`gpio_put_masked` で書けば、まとめて 1 回で変わる
- 9-5 の glitch (`y = a ^ 遅れた a`) を載せても、Verilator は遅れを持たない (9-15) ので `y` は 0 のまま

## ピンの対応 (表1)

| Verilog のポート | 向き | GPIO (ピンの番号) | AD3 | 中身 |
| --- | --- | --- | --- | --- |
| `a` | 入力 | GP16 (21 番) | DIO0 (Patterns の出力、Logic でも読む) | 10 kHz の方形波 |
| `y` | 出力 | GP10 (14 番) | DIO1 | 9-5 の glitch の出力 |
| `b` | 出力 | GP11 (15 番) | DIO2 | `~a` |
| `c` | 出力 | GP12 (16 番) | DIO3 | `~a` (b と同じ値) |
| `q` | 出力 | GP13 (17 番) | DIO4 | `a` を FF で受けた物 |
| (なし) | 出力 | GP14 (19 番) | DIO5 | 周ごとに反転する印 T。主ループが書く |

## Verilog

`soft_timing.v` (全文は `sim/14-soft-timing.v`)。`glitch` は 9-5 の `glitch.v` (`sim/05-glitch.v`) をそのまま使う。

```verilog
module soft_timing #(
    parameter M = 16
) (
    input  wire clk,
    input  wire a,
    output wire y,
    output wire b,
    output wire c,
    output reg  q
);
    initial q = 1'b0;

    glitch #(.M(M)) g (.a(a), .y(y));

    assign b = ~a;
    assign c = ~a;

    always @(posedge clk)
        q <= a;
endmodule
```

## Pico 2 のプログラム

ビルドは [5-1 の「ファイル」と「ビルドする」](../05-soft-fpga-pico/01-verilator-on-pico.md#ファイル)のとおり。替えるのは次の 3 つ。

```bash
# verilate.sh の最後の行
verilator --cc --no-timing --no-trace -Wall --prefix Vsoft_timing --Mdir v_soft_timing --top-module soft_timing glitch.v soft_timing.v
```

```cmake
add_soft_fpga(soft_timing_pico main.cpp soft_timing)
```

`main.cpp` (`sim/14-soft-timing-main.cpp`):

```cpp
// soft_timing.v を Pico 2 で回す。入力 a は GP16、出力は GP10〜GP13、周の印は GP14
// MASKED を 1 にすると、出力の 4 本を 1 回の書き込みで変える
#include "pico/stdlib.h"
#include "Vsoft_timing.h"

#ifndef MASKED
#define MASKED 0
#endif

#define PIN_A 16   // 入力 (AD3 の Patterns から)
#define PIN_Y 10   // y: glitch の出力
#define PIN_B 11   // b = ~a
#define PIN_C 12   // c = ~a
#define PIN_Q 13   // q: a を FF で受けた物
#define PIN_T 14   // 周ごとに反転する印

static const uint32_t MASK_OUT = (1u << PIN_Y) | (1u << PIN_B) | (1u << PIN_C) | (1u << PIN_Q);

int main() {
    gpio_init(PIN_A);
    gpio_set_dir(PIN_A, GPIO_IN);
    gpio_init_mask(MASK_OUT | (1u << PIN_T));
    gpio_set_dir_out_masked(MASK_OUT | (1u << PIN_T));

    VerilatedContext ctx;
    Vsoft_timing top{&ctx};

    while (true) {
        top.a = gpio_get(PIN_A);                 // 1. 読む (1 周に 1 回だけ)
        top.clk = 0; top.eval();                 // 2. eval (1 クロック)
        top.clk = 1; top.eval();
#if MASKED
        gpio_put_masked(MASK_OUT,                // 3. 書く: 4 本を一度に
            ((uint32_t)top.y << PIN_Y) | ((uint32_t)top.b << PIN_B) |
            ((uint32_t)top.c << PIN_C) | ((uint32_t)top.q << PIN_Q));
#else
        gpio_put(PIN_Y, top.y);                  // 3. 書く: 1 本ずつ順に
        gpio_put(PIN_B, top.b);
        gpio_put(PIN_C, top.c);
        gpio_put(PIN_Q, top.q);
#endif
        gpio_xor_mask(1u << PIN_T);              // 周の印
    }
}
```

- `MASKED` が 0 (既定) なら出力を `gpio_put` で y → b → c → q の順に書く。1 なら `gpio_put_masked` で 4 本を一度に書く
- 空のフォルダから 5-1 の手順でビルドし、`soft_timing_pico.uf2` (93 696 バイト) ができた。`MASKED` を 1 にした物も同じ大きさだった。**実機では動かしていない**
- Pico SDK 2.2.0 の `gpio_put_masked` は、出力のレジスタの今の値と書きたい値の違う所だけを 1 回で反転する
  (`hardware/gpio.h`。RP2350 では GPIO のコプロセッサの命令)。逆アセンブルすると、主ループの書き込みの命令は
  `MASKED` = 0 で出力 4 本に 4 つ (その間に 5 命令ずつ)、`MASKED` = 1 で 1 つ (マスク 0x3C00) だった

README の決まりは C/C++ と MicroPython の併記だが、5-1 と同じく C++ だけで書く。MicroPython からは Verilator の C++ を呼べない。

### PC で主ループを回す

5-3 と同じく、GPIO の関数を PC の替え玉 (`05-soft-fpga-pico/sim/pcstub`) に差し替えて `main.cpp` を PC で回した (`sim/14-soft-timing-pc.cpp`)。
`a` を周 2 で 1、周 5 で 0 にし、出力のピンが変わるたびに、その周の何番目の書き込みかを出した (T は省いた)。

```text
  周 1: 1 番目に b (GP11) が 1
  周 1: 2 番目に c (GP12) が 1
  周 2: 1 番目に b (GP11) が 0
  周 2: 2 番目に c (GP12) が 0
  周 2: 3 番目に q (GP13) が 1
  周 5: 1 番目に b (GP11) が 1
  周 5: 2 番目に c (GP12) が 1
  周 5: 3 番目に q (GP13) が 0
MASKED=0: 3000 周で y が変わった回数 0
```

- `a` が変わった周 (2・5) のうちに、`b`・`c`・`q` が全部変わった。FF の `q` も、組み合わせの `b` と同じ周に出る
- `y` は 3000 周で 1 度も変わらなかった (グリッチは出ない)
- `MASKED` = 1 でも同じ行が出た。替え玉の `gpio_put_masked` はピンを 1 本ずつ書くので、PC では順番の違いは見えない (実機の違いは逆アセンブルで見た)

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/circuit/14-soft-fpga-timing.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 GP16 に AD3 の Patterns、GP10 から GP14 を AD3 の Logic で読む
parts:
  MCU: pico2 9,6
  LOG:
    type: device
    at: 2,11
    label: AD3 Logic
    pins: [DIO1, DIO2, DIO3, DIO4, DIO5, GND]
    turn: mirror
  PAT:
    type: device
    at: 14,10.5
    label: AD3 Patterns
    pins: [DIO0, GND]
  G1: ground 11.5,4
  G2: ground 4,13.5
  G3: ground 12,12.5
wires:
  - LOG.DIO1 -| 5,7.6
  - 5,7.6 -- MCU.GP10
  - LOG.DIO2 -| 5.4,8
  - 5.4,8 -- MCU.GP11
  - LOG.DIO3 -| 5.8,8.4
  - 5.8,8.4 -- MCU.GP12
  - LOG.DIO4 -| 6.2,8.8
  - 6.2,8.8 -- MCU.GP13
  - LOG.DIO5 -| 6.6,9.6
  - 6.6,9.6 -- MCU.GP14
  - LOG.GND -| 4,13.5
  - MCU.GND38 -| 11.5,4
  - MCU.GP16 -- 12,10
  - 12,10 |- PAT.DIO0
  - PAT.GND -| 12,12.5
style:
  pitch: 1.2
```

</details>

- 1 台の AD3 を 2 つの箱に分けて描いた (5-3 と同じ)。Patterns の DIO0 を、Logic でも `A` として読む
- 電源は Pico 2 の USB。ピンは全部 3.3 V で、AD3 の DIO も 3.3 V にそろえる (0-3・0-4)

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| MCU | Raspberry Pi Pico 2 | 1 | Soft-FPGA。USB から給電と書き込み |
| — | ブレッドボード (full、63 列) | 1 | |
| — | ジャンパ線 | 10 本 | DIO 6 本、GND 4 本 |
| AD | Analog Discovery 3 | 1 | Patterns で `a` を出し、Logic で 6 本を読む |

電源は教科書の既定の 5 V ではなく **3.3 V** (Pico 2 のピン)。ピンに 5 V を入れると壊れるため (0-3)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/breadboard/14-soft-fpga-timing.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図3 GP16 に Patterns の DIO0、GP10 から GP14 を Logic へ
board: full
parts:
  MCU: pico2 @ h5
  W1:
    type: usb-cable
    from: MCU.USB
  PAT:
    type: device
    at: top
    label: AD3 Patterns
    pins: [DIO0, GND]
  LOG:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO1, DIO2, DIO3, DIO4, DIO5, GND]
wires:
  - a7 -- -t7 black
  - -t2 -- -b2 black
  - PAT.DIO0 -- a24 green
  - PAT.GND -- -t28 black
  - LOG.DIO1 -- j18 yellow
  - LOG.DIO2 -- j19 blue
  - LOG.DIO3 -- j20 orange
  - LOG.DIO4 -- j21 purple
  - LOG.DIO5 -- j23 white
  - LOG.GND -- -b27 black
```

</details>

- Pico 2 は USB を左に向けて `@ h5` (5-3 と同じ)。下の列の 14〜17 番 (GP10〜GP13) が 18〜21 列、19 番 (GP14) が 23 列。上の列の 21 番 (GP16) が 24 列、38 番 GND が 7 列
- 上下の − レールは左端の 2 列でつなぐ。信号は 10 kHz と Pico 2 の書き込みの速さで、ブレッドボードの範囲 (3 MHz 以下) に収まる見込み (1 周の時間は測って書く)

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Patterns | DIO0 を Clock 10 kHz、デューティ 50 %。AD3 の内部のクロックで動き、Pico 2 の周とは無関係 |
| Logic | DIO0〜DIO5 を Enable。DIO は 3.3 V |
| 時間軸 | 3 µs/div (窓 30 µs)。窓の左端は −7 µs |
| 標本化 | 100 MS/s (1 標本 10 ns)。b と c のずれ (数十 ns の見込み) を読むため。30 µs は 3 000 標本 |
| トリガ | DIO0 (A) の立ち上がり (繰り返し) |

## Logic に見えるはずの画面

図4 は、**1 周を 5 µs、周の頭で読んでから 5 µs 後に書く**と置いた仮の例。実物の周の長さは `eval()` の時間で決まり、測るまで分からない (5-5)。
b と c のずれは、この目盛 (3 µs/div) では見えない。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/logic/14-soft-fpga-timing.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図4 仮の例 (1 周 5 µs)。A の変化は次に読む周で B・C・Q に同時に出て、Y は動かない
device: ad3
time: 3us/div
start: -7us
sample: 100MHz
signals:
  T: dio5 edges -7us=1 -3us=0 2us=1 7us=0 12us=1 17us=0 22us=1
  A: dio0 edges -7us=0 0s=1
  Y: dio1 low
  B: dio2 edges -7us=1 7us=0
  C: dio3 edges -7us=1 7us=0
  Q: dio4 edges -7us=0 7us=1
cursors: [4.5us, 9.5us]
trigger: A rising at 0s
```

</details>

## 見るべき値

PC で回した結果と、測って書く欄。

| 項目 | 見るべき値 | どこで得たか |
| --- | --- | --- |
| `y` のパルス | 0 個 (3000 周) | PC で回した結果。実機でも Logic で 0 個のはず |
| `b`・`c`・`q` が変わる周 | `a` を読んだ周 (同じ周) | PC で回した結果 |
| 1 周の時間 (T の半周期) | 測って書く | Logic で T の変わり目の間隔を読む |
| A の変化から B の変化まで | 測って書く (最小と最大) | トリガを繰り返し、ΔX を読む。差が 1 周の時間の目安 (5-3) |
| B から C までのずれ (`MASKED` = 0) | 測って書く。書き込みの命令の間は 5 命令 (逆アセンブル)。150 MHz なら 40 ns 前後の見込み (目安) | 0.5 µs/div に広げ、B と C の変わり目の差を 10 ns 刻みで読む |
| B から C までのずれ (`MASKED` = 1) | 0 (1 回の書き込み)。Logic の 1 標本 (10 ns) より小さいはず | 同上 |

実機で測ったら、9-13 の表と並べる。実物の FPGA の出力のずれはピンと配線の数 ns、Soft-FPGA は書く命令の順で数十 ns。
**Soft-FPGA の出力を外の IC のクロックに使うなら、データを先に書き、クロックを後で書く** (9-13 の正しい出し方を、命令の順で作る)。

## シミュレーションでの確かめ (対象外を含む)

置き場は `sim/14-soft-timing.v`・`sim/14-soft-timing-main.cpp`・`sim/14-soft-timing-pc.cpp` (と 9-5 の `sim/05-glitch.v`)。

| 項目 | 実行結果 | 判定 |
| --- | --- | --- |
| lint (手元の Verilator 5.042、`-Wall`) | 警告 0 件 (`sim/` ではファイル名が違うので `-Wno-DECLFILENAME` を足した) | 合った |
| C++ への変換 (5-1 の `sfa-dev:local`、Verilator 5.048、`-Wall`) | 警告なし | 合った |
| ビルド (`wb-pico-sdk`、Pico SDK 2.2.0) | エラーなし。`.uf2` は 2 つとも 93 696 バイト、text は 50 532 バイト (`MASKED` = 0)・50 516 バイト (1) | 合った |
| PC で回した 3000 周 (g++、`MASKED` = 0 と 1) | 本文の `text` と同じ (1 でも同じ行) | 合った |
| 書き込みの命令の数 (`arm-none-eabi-objdump`) | `MASKED` = 0 は主ループに GPIO の書き込みが 4 つ、間に 5 命令ずつ。1 は 1 つ | 合った |
| `gpio_put_masked` の中身 | Pico SDK 2.2.0 の `hardware/gpio.h` で、1 回の反転の書き込み | 合った |

確かめていないこと: 実機の 1 周の時間・遅れ・ずれ (測って書く)。150 MHz で 5 命令が何 ns かは、命令ごとのクロック数を数えていない (目安)。
picoemu (5-2) では回していない。

## 出典

自作。主ループの読む・eval・書くの形は 5-3、ビルドの手は 5-1 による
([tommie-jp/Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4)・[tommie-jp/Soft-FPGA-Reversi](https://github.com/tommie-jp/Soft-FPGA-Reversi) に倣った物)。
`gpio_put`・`gpio_put_masked` は [raspberrypi/pico-sdk](https://github.com/raspberrypi/pico-sdk) 2.2.0 の `src/rp2_common/hardware_gpio/include/hardware/gpio.h`。
