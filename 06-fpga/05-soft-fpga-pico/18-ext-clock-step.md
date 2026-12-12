---
book: fpga
chapter: 5
id: 5-18
title: 外から来るクロックで 1 歩ずつ動かす
tier: 200
source: 自作
board: BB
device: PICO
---

# 5-18 外から来るクロックで 1 歩ずつ動かす

> [!WARNING]
> **この題は実機で組んでいない。** Pico 2 のプログラムは `.uf2` までビルドし、PC とエミュレータ (picoemu) で端の数と LED の値を確かめたが、実機には書き込んでいない。
> 端から計算までの遅れ、BUSY の幅、取りこぼし始める周波数は**測っていない** (表の空欄は測って書く)。

5-7 と 5-11 では、Pico 2 の中のタイマが Soft-FPGA のクロックを決めた。実物の FPGA では、クロックは**外から来る** (ボードの発振器・ほかの回路・押しボタン)。
この題では Pico 2 の外から来る方形波の端 1 つにつき `eval()` を 1 回呼ぶ。外のクロックを止めれば回路も止まり、ボタンで 1 回押せば 1 歩だけ進む。

| 決め | 内容 |
| --- | --- |
| 外のクロック (EXT) | GP22 に入れる。AD3 の DIO6 から Patterns の 1 kHz か、StaticIO のボタンで 1 回ずつ |
| 回すしかた | GP22 の立ち上がりと立ち下がりの割り込み。端ごとに、そのときのピンの値を `clk` にして `eval()` を 1 回 |
| 回路 | 2-4 の 8 ビットのカウンタ (`counter.v`、`-GW=8`)。LED と GP18〜GP21 に `count[3:0]` を出す |
| CLK のピン (GP16) | 回路が受け取ったクロックの写し。EXT と並べて、取りこぼしを見る |
| BUSY のピン (GP17、AUX) | `eval()` を計算している間だけ H |

条件は 5-9 と同じく、**1 回の計算が EXT の半周期より短いこと**。長いと端が割り込みの来ないうちに 2 つ重なる。

## 端を取りこぼすと

RP2350 の GPIO は、立ち上がりと立ち下がりを別々の印としてレジスタに覚える。Pico SDK の割り込みの処理は、印を読んで消してからコールバックを呼ぶ。計算の間に端が 2 つ (立ち上がりと立ち下がり) 来ると、次の割り込みで両方の印が立ち、ピンの値は元に戻っている。
このプログラムは**ピンの値**で決める。値が回路のクロックと同じなら何もしない。だから取りこぼしは**半クロックではなく 1 クロック丸ごと**の抜けになり、カウンタは 1 つ少なく数える。
Logic では EXT と CLK の立ち上がりの数の差で見える。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/05-soft-fpga-pico/circuit/18-ext-clock-step.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 5-5 の回路に、AD3 の DIO6 から GP22 へ外のクロックを足す
parts:
  U1: pico2 8,8 mirror
  R1: resistor 13,2 15,2 330
  D1: led 15,2 17,2
  R2: resistor 13,3.2 15,3.2 330
  D2: led 15,3.2 17,3.2
  R3: resistor 13,4.4 15,4.4 330
  D3: led 15,4.4 17,4.4
  R4: resistor 13,5.6 15,5.6 330
  D4: led 15,5.6 17,5.6
  G1: ground 17.6,6.4
  G3: ground 10.2,7.6
  SW1: dip-switch4 13,10
  G2: ground 15.4,11.2
  AD:
    type: device
    at: 2,10.4
    label: AD3
    pins: [DIO6, DIO5, DIO4, DIO3, DIO2, GND, DIO1, DIO0]
    turn: mirror
wires:
  - U1.GP2 -| 10,2
  - 10,2 -- 13,2
  - U1.GP3 -| 10.5,3.2
  - 10.5,3.2 -- 13,3.2
  - U1.GP4 -| 11,4.4
  - 11,4.4 -- 13,4.4
  - U1.GP5 -| 11.5,5.6
  - 11.5,5.6 -- 13,5.6
  - 17,2 -- 17.6,2 -- 17.6,3.2
  - 17,3.2 -- 17.6,3.2 -- 17.6,4.4
  - 17,4.4 -- 17.6,4.4 -- 17.6,5.6
  - 17,5.6 -- 17.6,5.6 -- 17.6,6.4
  - U1.GND8 -| 10.2,7.6
  - U1.GP10 -| 9.8,9.4
  - 9.8,9.4 |- SW1.A1
  - U1.GP11 -| 10,9.8
  - 10,9.8 |- SW1.A2
  - U1.GP12 -| 10.2,10.2
  - 10.2,10.2 |- SW1.A3
  - U1.GP13 -| 10.4,10.6
  - 10.4,10.6 |- SW1.A4
  - SW1.B1 -| 15.4,9.4
  - SW1.B2 -| 15.4,9.8
  - SW1.B3 -| 15.4,10.2
  - SW1.B4 -| 15.4,10.6
  - 15.4,9.4 -- 15.4,9.8 -- 15.4,10.2 -- 15.4,10.6 -- 15.4,11.2
  - AD.DIO5 -- U1.GP21
  - AD.DIO4 -- U1.GP20
  - AD.DIO3 -- U1.GP19
  - AD.DIO2 -- U1.GP18
  - AD.GND -- U1.GND23
  - AD.DIO1 -- U1.GP17
  - AD.DIO0 -- U1.GP16
  - AD.DIO6 |- U1.GP22
notes:
  - text 9,12.6: GP10-GP13 は内蔵プルアップ (ON で L)、GP22 は内蔵プルダウン
style:
  pitch: 1.2
```

</details>

- 5-5 の図1 に DIO6 → GP22 の 1 本を足しただけ。GP22 は Pico 2 の 29 番ピン
- GP22 は内蔵のプルダウンで、AD3 を外しても L に決まる。AD3 の DIO は 3.3 V で、Pico 2 の GPIO とそろう (0-4)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/05-soft-fpga-pico/breadboard/18-ext-clock-step.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図2 5-5 のブレッドボードに、DIO6 から GP22 への線 (紫) を 1 本足す
board: full
parts:
  U1: pico2 @ g15
  R4: resistor g3 c3 330
  D4: led b3(A) b4(K) red i=4mA vf=2.0V
  R3: resistor g6 c6 330
  D3: led b6(A) b7(K) red i=4mA vf=2.0V
  R2: resistor g9 c9 330
  D2: led b9(A) b10(K) red i=4mA vf=2.0V
  R1: resistor g12 c12 330
  D1: led b12(A) b13(K) red i=4mA vf=2.0V
  SW1: dip-switch4 @ e37 r180
  AD:
    type: device
    at: top
    label: AD3 Logic
    pins: [DIO6, DIO5, DIO4, DIO3, DIO2, GND, DIO1, DIO0]
wires:
  - j22 -- -b22 black
  - -t1 -- -b1 black
  - a4 -- -t4 black
  - a7 -- -t7 black
  - a10 -- -t10 black
  - a13 -- -t13 black
  - h18 -- h12 yellow
  - i19 -- i9 yellow
  - j20 -- j6 yellow
  - j21 -- j3 yellow [v15]
  - a37 -- -t37 black
  - a38 -- -t38 black
  - a39 -- -t39 black
  - a40 -- -t40 black
  - h31 -- h37 blue
  - i30 -- i38 blue
  - j29 -- j39 blue
  - j28 -- j40 blue [v15]
  - AD.DIO5 -- a28 green
  - AD.DIO4 -- a29 green
  - AD.DIO3 -- a30 green
  - AD.DIO2 -- a31 green
  - AD.GND -- -t32 black
  - AD.DIO1 -- a33 orange
  - AD.DIO0 -- a34 white
  - AD.DIO6 -- a26 purple

```

</details>

- 足すのは AD3 の DIO6 から a26 (GP22) への紫の線 1 本。ほかは 5-5 の図2 と同じ
- DIO6 は、この題では AD3 から**出す**側 (Patterns か StaticIO)。DIO0〜DIO5 は読む側

## 部品

5-5 と同じ (Pico 2、330 Ω (オーム) の抵抗 4 本、赤の LED 4 個、4 連の DIP スイッチ、full のブレッドボード、AD3) とジャンパ線 1 本。
電源は 3.3 V (Pico 2 の GPIO。5 V を入れない理由は 0-3)。DIP スイッチはこの題では使わない。

## Pico 2 のプログラム

作業用のフォルダと `board.h` は 5-5 のまま、`counter.v` は 2-4 のもの。ビルドは [5-1 の「ビルドする」](01-verilator-on-pico.md#ビルドする)。

`step518.cpp`:

```cpp
// 5-18 外から来るクロックで 1 歩ずつ動かす — GP22 の端ごとに eval を 1 回
#include "board.h"
#include "Vcounter8.h"

constexpr uint PIN_EXT = 22;        // GP22: AD3 の DIO6 から来るクロック

static Vcounter8 top;
static unsigned g_clk = 0;          // 回路に渡したクロックの値

static void on_edge(uint gpio, uint32_t) {
    if (gpio != PIN_EXT) return;
    const unsigned lv = gpio_get(PIN_EXT);   // 今のピンの値で決める
    if (lv == g_clk) return;                 // 端を 2 つ続けて取りこぼし、値が戻っていた
    g_clk = lv;
    gpio_put(PIN_CLK, g_clk);                // 回路が受け取ったクロックの写し
    gpio_put(PIN_AUX, 1);                    // BUSY: 計算している間だけ H
    top.clk = g_clk;
    top.eval();
    if (g_clk) put_leds(top.count);          // count[3:0] を LED へ
    gpio_put(PIN_AUX, 0);
}

int main() {
    board_init();
    gpio_init(PIN_EXT);
    gpio_set_dir(PIN_EXT, GPIO_IN);
    gpio_pull_down(PIN_EXT);        // AD3 を外しても L に落ちる

    top.rst = 1;                    // 1 クロックだけリセットし、clk = 0 で止める
    top.clk = 0; top.eval();
    top.clk = 1; top.eval();
    top.clk = 0; top.eval();
    top.rst = 0;
    put_leds(top.count);

    gpio_set_irq_enabled_with_callback(PIN_EXT, GPIO_IRQ_EDGE_RISE | GPIO_IRQ_EDGE_FALL,
                                       true, &on_edge);
    while (true) tight_loop_contents();     // 仕事は割り込みの中だけ
}
```

- `gpio_set_irq_enabled_with_callback` が GP22 の両方の端で `on_edge` を呼ぶ。主ループは何もしない
- `clk` に入れるのは「どちらの端が来たか」ではなく**今のピンの値**。上の「端を取りこぼすと」の理由
- 立ち上がりで `count` が 1 進む。リセットは `clk = 0` で終えるので、最初の EXT の立ち上がりで `count` は 1 になる

`CMakeLists.txt` の最後に次の 1 行を足す (`verilate.sh` は 5-5 の `counter8` の行のまま)。

```cmake
add_soft_fpga(step518 step518.cpp counter8)
```

5-1 の手順でビルドし、`build/step518.uf2` (96 768 バイト) ができた。`arm-none-eabi-size` は text 52 112・bss 2 472 バイト。**実機では動かしていない。**

## 計器の設定

AD3 の DIO6 を出す側に、ほかを Logic で読む。Patterns と StaticIO は同じ DIO6 を同時には使わない (どちらか一方を開く)。

| 計器 | 設定 |
| --- | --- |
| Patterns (連続で回す) | DIO6 を Clock、1 kHz・デューティ 50 %。図3 はこれ |
| StaticIO (1 歩ずつ) | DIO6 を Button (押して 1・離して 0)。1 回押すと LED の 2 進数が 1 増える |
| Logic | DIO6 (EXT)・DIO0 (CLK)・DIO1 (BUSY)・DIO2〜DIO5 (MON0〜MON3) を Enable。MON3..MON0 をバス (hex) にする。標本化 1 MHz、1 ms/div |
| トリガ | DIO6 の立ち上がり |
| カーソル | EXT の続く 2 つの H の真ん中 (250 µs (マイクロ秒) と 1.25 ms)。ΔX (Δ はデルタ) が EXT の 1 周期 |

取りこぼしを探すときは、Patterns の周波数を 1 kHz から上げ、Logic の窓の中の EXT と CLK の立ち上がりの数を比べる。差が出始めた周波数が、この回し方の上限。

## Logic に見えるはずの画面

図3 は PC とエミュレータで確かめた値の並び (EXT の立ち上がりごとに 1 増える)。**CLK と MON の EXT からの遅れは測っていないので描いていない** (同じ時刻に描いた)。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/05-soft-fpga-pico/logic/18-ext-clock-step.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図3 EXT の立ち上がりごとに count[3:0] が 1 進む (Patterns の 1 kHz)
device: ad3
time: 1ms/div
start: -500us
sample: 1MHz
signals:
  EXT: dio6 clock 1kHz
  CLK: dio0 clock 1kHz
  MON0: dio2 edges -500us=0 0s=1 1ms=0 2ms=1 3ms=0 4ms=1 5ms=0 6ms=1 7ms=0 8ms=1 9ms=0
  MON1: dio3 edges -500us=0 1ms=1 3ms=0 5ms=1 7ms=0 9ms=1
  MON2: dio4 edges -500us=0 3ms=1 7ms=0
  MON3: dio5 edges -500us=0 7ms=1
buses:
  COUNT: MON3..MON0 hex
cursors: [250us, 1.25ms]
trigger: EXT rising at 0s
```

</details>

- t = 0 の立ち上がりで `count` が 0 から 1 になる。9 ms までに 10 回立ち上がり、COUNT は 0xA
- EXT を止めれば COUNT も止まる。クロックを決めているのは Pico 2 ではなく AD3

## 見るべき値

| 測る所 | 見るべき値 | 分かること |
| --- | --- | --- |
| EXT の周期 (図3 の ΔX) | 1.000 ms (Patterns の設定値) | 回路のクロックを外の信号が決める |
| COUNT の並び | EXT の立ち上がりごとに 1 増え、16 回で 0 に戻る (PC・picoemu の値) | 1 つの端で 1 歩 |
| StaticIO のボタン 1 回 | COUNT が 1 増える | 1 歩ずつ動かせる |
| EXT の端から CLK の端までの遅れ | (測って書く) µs | 割り込みに入るまでの時間 |
| BUSY の H の幅 | (測って書く) µs | 1 回の `eval()` の時間。5-7 の BUSY と近いはず (見込み) |
| EXT と CLK の立ち上がりの数が合わなくなる周波数 | (測って書く) kHz | この回し方の上限。5-9 の上限と比べる |

外のクロックで回すと、Pico 2 のタイマも水晶も関わらない。正確さは AD3 の発振器で決まり、FPGA のボードに発振器のクロックを入れるのと同じ形になる (第 8 章)。

## シミュレーションでの確かめ (対象外を含む)

`counter.v` (2-4) を手元の Verilator 5.042 で C++ にし、本文の `board.h`・`step518.cpp` を替え玉の GPIO (`sim/pcstub/`) で PC で回した (`sim/18-ext-clock-step-pc.cpp`)。
PC 用の `step518_pc.cpp` は 5-5 と同じ `sed` (`int main()` → `void target_main()`、`while (true)` → `while (g_run())`) で作り、GP22 の割り込みは替え玉から呼んだ。
`.uf2` と `arm-none-eabi-size` は本文の Docker イメージ (`sfa-dev:local` の Verilator 5.048、`wb-pico-sdk` の Pico SDK 2.2.0、`arm-none-eabi-gcc` 13.2.1) でのビルド。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`counter.v -GW=8`、`-Wall`) | 警告なし | 警告なし | 合った |
| 端を 1 つずつ 20 歩 | 立ち上がりごとに `count[3:0]` = 歩数 mod 16、LED も同じ | 不一致 0 | 合った |
| 立ち上がりと立ち下がりが 1 回の割り込みに重なる | 1 クロック丸ごと抜ける | `count` は 4 のまま。続く 3 歩で 5・6・7 | 合った |
| CLK の写し | 入れた 24 組のうち抜けた 1 組を除く数 | 立ち上がり 23・立ち下がり 23 | 合った |
| `.uf2` の大きさ | 96 768 バイト、text 52 112・bss 2 472 バイト | 同じ | 合った |

### エミュレータ (picoemu) での確かめ

picoemu (版と手順は [5-2](02-counter-led.md#エミュレータ-picoemu-での確かめ)) に `step518.uf2` を載せ、`-script` で GP22 を 1 ms ごとに H・L にして 20 回立ち上げた。
確かめは `python3 sim/18-ext-clock-step-emu.py ./picoemu step518.uf2`。picoemu は台本の最初の行の変化を拾わなかったので、値の変わらない行を先頭に置いた (picoemu 側の癖。本文のプログラムは替えていない)。

| 項目 | 本文の数字 | picoemu の結果 | 判定 |
| --- | --- | --- | --- |
| CLK の写し (GP16) | EXT と同じ数の端 | 立ち上がり 20・立ち下がり 20 | 合った |
| 立ち上がりごとの GP18〜GP21 と LED (GP2〜GP5、`rev4`) | 歩数 mod 16 | 20 歩とも不一致 0 | 合った |
| 遅れ・BUSY の幅・上限の周波数 | 測って書く | モデルの値しか出ない | 対象外 (実時間) |

確かめられなかったもの。

- 遅れ・BUSY の幅・取りこぼし始める周波数 (実機)。「見るべき値」の空欄のまま
- AD3 の StaticIO のボタンの押し方 (実機)

## 出典

自作。GPIO の端の割り込みは Raspberry Pi の Pico SDK の `hardware_gpio` (`gpio_set_irq_enabled_with_callback`)、端の印の覚え方は RP2350 のデータシートの GPIO の章。`counter.v` は 2-4、ピンの割り当ては 5-5。

参考: [Raspberry Pi Pico SDK (GitHub)](https://github.com/raspberrypi/pico-sdk)、[RP2350 Datasheet](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf)
