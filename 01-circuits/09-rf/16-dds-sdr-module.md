---
book: circuits
chapter: 9
id: 9-16
title: DDS モジュール — Pico 2 で 7 MHz を出して tinySA で見る
tier: 300
source: 自作
board: BB
era: 今
---

# 9-16 DDS モジュール — Pico 2 で 7 MHz を出して tinySA で見る

**DDS (Direct Digital Synthesis、直接デジタル合成)** は、クロックごとに位相を足し込み、
その位相で正弦の表を引いて DAC (数値を電圧に変える変換器) から出す発振回路だ。9-4 や 9-6 の LC 発振回路は
コイルとコンデンサで周波数が決まり、温度や手の近さでずれたが、DDS は
**マイコンから数値を書くだけで周波数が決まり、水晶の精度で止まる**。
ここでは定番の **AD9833 モジュール** (25 MHz の水晶発振器と AD9833 を載せた小基板) を
Raspberry Pi Pico 2 (RP2350) から SPI (クロックの線に合わせてデータを 1 ビットずつ送る、マイコンと周辺の IC をつなぐ通信) で 7.000 MHz に設定し、その出力を
**tinySA Ultra** (手のひらのスペクトラムアナライザ、通常モードで 100 kHz〜800 MHz、入力は SMA) で見る。
送る側は「モジュール + マイコン」、見る側は市販の計器、という今のラジオ工作の形だ。

この題の流れは次のとおり。

- なぜ tinySA で見るか、DDS の周波数の決まり方 (式と設定値)、DDS の出力に出る「像」を先に説明する
- 回路図 (図1) と実体配線図 (図2)。ブレッドボードの上は Pico 2 とモジュールをつなぐ SPI と 3.3 V だけ
- 「計器の設定」で Pico 2 のプログラム (C/C++ と MicroPython) と tinySA の設定を示し、7 MHz と像のスペクトル (図3) を見る

**なぜ tinySA か。** 見たいのは 7 MHz の線だけでなく、その上に出る像 (18・32・43 MHz、下の節)。
Analog Discovery 3 (AD3) の入力は BNC アダプタ付きで帯域が 30 MHz 以上 (−3 dB)、2×15 ピンのヘッダだけだと 9 MHz (−3 dB) なので、
32 MHz と 43 MHz の像は帯域の縁か外で、大きさを信用できない
(7 MHz の線だけを見るなら使える)。RTL-SDR は 1 画面が 2.4MS/s で ±1.2 MHz 幅しかなく、
7 MHz は V4 でなければダイレクトサンプリングの設定も要る。tinySA Ultra なら 0〜50 MHz を
1 画面で掃引でき、4 本の線が同じ画面に並ぶ。

> [!WARNING]
> この題は**電波を出さない**。DDS の出力は**同軸ケーブルで直接** tinySA に入れる。
> 7 MHz はアマチュア無線の帯で、アンテナをつないで出すのは免許が要る。
> 日本の電波法で免許の要らない微弱無線局は、322 MHz 以下なら**距離 3m で 500 µV/m (マイクロボルト毎メートル) 以下**
> (電波法施行規則第 6 条)。ケーブルでつなぐかぎり、この範囲の心配はいらない。

**DDS の周波数の決まり方。**

AD9833 の中には 28 bit の**位相アキュムレータ** (位相を足し込んでいく数のレジスタ) がある。MCLK (マスタークロック、ここでは 25 MHz) の
1 クロックごとに周波数レジスタの値 FREQREG を足し、あふれたら 1 周期。だから

f<sub>out</sub> = FREQREG × f<sub>MCLK</sub> ÷ 2<sup>28</sup>

- **分解能** = 25 MHz ÷ 2<sup>28</sup> **≈ 0.093 Hz** (計算値)。この細かさで周波数を選べる
- 7.000 MHz なら FREQREG = 7 MHz × 2<sup>28</sup> ÷ 25 MHz = 75161927.68 → 整数に丸めて
  **75161928 (0x47AE148)**。実際に出るのは **7,000,000.03 Hz** (計算値)
- 28 bit は SPI の 16 bit の語 2 つに 14 bit ずつ分けて書く。
  下位 = 0x2148、上位 = 0x11EB で、どちらにも FREQ0 を指す印 0x4000 を足して
  **0x6148 と 0x51EB** を送る

**DDS の出力に出る「像」。**

DAC は 1 クロックの間、同じ値を保つ (ゼロ次ホールド)。このため出力には f<sub>out</sub> の
ほかに、クロックの周りに**像 (イメージ)** f<sub>MCLK</sub> ± f<sub>out</sub>、2f<sub>MCLK</sub> ± f<sub>out</sub> … が出る
(9-10 のスーパーヘテロダインの「イメージ周波数」とは別のもの)。
大きさは sinc 関数 |sin(πf/f<sub>MCLK</sub> (π はパイ)) ÷ (πf/f<sub>MCLK</sub>)| で決まる (計算値、低い周波数の振幅を 0 dB として)。

| 周波数 | 何か | sinc による大きさ |
| --- | --- | --- |
| 7 MHz | 目的の正弦 | −1.2 dB |
| 18 MHz (25 − 7) | 1 つ目の像 | −9.4 dB |
| 32 MHz (25 + 7) | 2 つ目の像 | −14.4 dB |
| 43 MHz (50 − 7) | 3 つ目の像 | −16.9 dB |

f<sub>out</sub> が MCLK の半分 (12.5 MHz) に近づくほど、像が目的の周波数に寄ってきて
区別しにくくなる。**実用になるのは MCLK の 1/3〜1/4 くらいまで** (目安)。
7 MHz は MCLK の 0.28 倍で、1 つ目の像は目的の波のわずか 8.2 dB 下にある。
安い AD9833 モジュールの多くは出力に LC の低域フィルタを持たないので、
**計器で見る前に像があることを知っておく**のがこの題の要点の 1 つ。
波形をきれいにしたいなら、出力に 10 MHz 程度の LC 低域フィルタ を入れる。

見る物は周波数の成分なので、オシロではなくスペクトラムの画面にした。 計器は tinySA で、AD3 は使わない。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/circuit/16-dds-sdr-module.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 Pico 2でAD9833を7MHzに設定しtinySAで見る
parts:
  U1: pico2 3,11 mirror
  U2:
    type: device
    model: GY-9833
    at: 11,9
    label: AD9833
    pins: [VCC, SCLK, SDATA, FSYNC, DGND, AGND, OUT]
  G1: ground 8.5,12
  U3:
    type: device
    at: 19,13.2
    label: tinySA Ultra
    pins: [RF, GND]
  GU3: ground 17,15
  V3V3: vcc 1,8 3.3V
  V3V3: vcc 7,7.8 3.3V
wires:
  - U1.3V3 -| 1,8
  - 7,7.8 -- U2.VCC
  - U1.GP2 -| 5.5,8.3 |- U2.SCLK
  - U1.GP3 -| 6.5,8.7 |- U2.SDATA
  - U1.GP5 -| 7.5,9.3 |- U2.FSYNC
  - U2.DGND -| 8.5,9.8
  - U2.AGND -- 8.5,9.8
  - 8.5,9.8 -- 8.5,10.2
  - U1.GND8 -- 8.5,10.2
  - 8.5,10.2 -- 8.5,12
  - U2.OUT |- U3.RF
  - U3.GND -| 17,15
notes:
  - text 17,11.5 blue: ブレッドボードの外 (SMAケーブルでtinySAへ)
style:
  pitch: 1.2
```

</details>

- **U2 (AD9833 モジュール)** は 2.3〜5.5 V で動く。ここでは Pico 2 の **3V3 OUT (PIN 36)** から
  3.3 V を取る。Pico 2 の GPIO も 3.3 V (固定) なので、信号の電圧がそのまま合う。
  Pico 2 本体は PC の USB から給電する (5 V を使わない理由はこれ)
- **SPI0** を使う: **SCLK = GP2 (PIN 4)**、**SDATA = GP3 (PIN 5、SPI0 TX)**、
  **FSYNC = GP5 (PIN 7)**。FSYNC は AD9833 のチップセレクトにあたり、L の間だけ 16 bit の語を受け取る。
  GND は Pico 2 の **GND (PIN 8)** からモジュールの DGND・AGND へ
- AD9833 は SCLK の**立ち下がり**でデータを読み、SCLK は H で待つ (SPI のモード 2、
  CPOL = 1・CPHA = 0)。Pico SDK では `spi_set_format()` に `SPI_CPOL_1, SPI_CPHA_0`、MicroPython では `polarity=1, phase=0` と書く
- 図1 の **出力 OUT** は 0.038 V〜0.65 V を振れる正弦 (約 0.6 Vpp、中心 約 0.34 V。データシートの値)。
  チップの中の 200 Ω (オーム) を通して出てくるので、**開放 0.6 Vpp・出力抵抗 200 Ω の源**とみなす。
  直流分 (中心 約 0.34 V) は、tinySA Ultra の入力の許す直流 (±5 V まで) に収まる
- **減衰器は入れない。** 源は 200 Ω の出力抵抗を持つが、tinySA の入力は 50 Ω なので、
  0.3 V<sub>p</sub> の源を 200 Ω と 50 Ω で分けて 0.060 V<sub>p</sub> = **−14.4 dBm** (計算値。
  P = 0.060² ÷ (2 × 50 Ω) = 36 µW)。7 MHz は sinc で −1.2 dB 下がって **−15.6 dBm**。
  tinySA Ultra の入力の上限の目安は +0 dBm 程度 (絶対最大 +6 dBm) なので、この値は
  **上限より 15 dB 以上低く、フロア (RBW 100 kHz で約 −97 dBm) より 80 dB 以上高い**。
  読みやすいレベルなので、40 dB の減衰器は要らない。U2 の OUT から U3 の SMA へは
  短い SMA 変換ケーブルで直接つなぐ。GND は同軸の外皮
- 像の 43 MHz でも −31.4 dBm あり、フロアから 65 dB 上に見える。減衰器を入れると
  この余裕が減るだけなので入れない (源を替えて出力が 0 dBm に近づくなら、
  そのときは 10〜20 dB の SMA 減衰器を先に挟む)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/breadboard/16-dds-sdr-module.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードに組む
board: half
parts:
  U1: pico2 @ h2
  W1:
    type: usb-cable
    from: U1.USB
  U2:
    type: device
    model: GY-9833
    at: bottom
    label: AD9833モジュール
    pins: [SCLK, SDATA, FSYNC, DGND, AGND, VCC, OUT]
  U3:
    type: device
    at: bottom
    label: tinySA Ultra (SMA入力)
    pins: [RF, GND]
wires:
  - a6 -- +t6 red
  - a4 -- -t4 black
  - j9 -- -b9 black
  - +t23 -- +b23 red
  - -t27 -- -b27 black
  - U2.SCLK -- j5 yellow
  - U2.SDATA -- j6 green
  - U2.FSYNC -- j8 blue
  - U2.DGND -- -b10 black
  - U2.AGND -- -b11 black
  - U2.VCC -- +b12 red
  - U2.OUT -- U3.RF orange
  - U3.GND -- -b20 black
```

</details>

- ブレッドボードは **half (30 列)**。Pico 2 と数本の線だけなので、収まる最小のブレッドボードにした
- U1 (Pico 2) は h2 に挿す。上の列 (c 行) が PIN 40〜21、下の列 (h 行) が PIN 1〜20
- **上の赤レール = 3.3 V**。Pico 2 の **3V3 (PIN 36、6 列)** から a6 → 上の + レールへ赤線を引き、
  23 列で下の + レールへ渡す。**AD9833 モジュールはこの 3.3 V で動く** (5 V は使わない)
- 青レール = GND。GND38 (4 列) を上の − レールへ、GND8 (9 列) を下の − レールへ。27 列で上下の − レールを渡している
- U2 (AD9833 モジュール) はブレッドボードの外に置き、ジャンパ線で SCLK → j5 (GP2)、SDATA → j6 (GP3)、
  FSYNC → j8 (GP5)、VCC → 下の + レール (12 列)、DGND・AGND → 下の − レール (10・11 列)。
  図のピンの並びは線が交わらない順にした。実物のピンヘッダの並びは基板の印字で確かめる
- U2 の OUT はブレッドボードに挿さず、**ブレッドボードの外で** SMA ケーブルにより U3 (tinySA Ultra) の SMA へ
  つなぐ (図では橙の線)。ブレッドボードの上には 7 MHz の線も部品もない。U3 の GND は同軸の外皮で、便宜上、
  下の − レール (20 列) にも寄せてある (回路図の GND と同じ節)

**ブレッドボードで組んでよい理由。** 7 MHz は AD9833 モジュールの**中**で作られ、
ブレッドボードの外の SMA ケーブルを通って tinySA に入る。ブレッドボードを通るのは Pico 2 とモジュールの間の
SPI (1 MHz) と 3.3 V の電源だけで、ブレッドボードの上の回路は 3 MHz 以下に収まる。電流もモジュールと
Pico 2 を合わせて数十 mA で、ブレッドボード全体の 500 mA にも遠く及ばない。

## 計器の設定

### プログラム

プログラムは **C/C++ (Pico SDK) を第 1、MicroPython を第 2** として並べる。
C/C++ を先にするのは、この教科書の標準がそうだからで、SPI の形式 (モード・ビット数) や
FSYNC を上げ下げする順が、コードにそのまま出るため。どちらも同じ動きで、Pico 2 に書くと
7.000 MHz を出し続ける。

**C/C++ (Pico SDK)**。`dds7mhz.c` (SPI0 を 16 ビット・モード 2 で使い、FSYNC は GPIO で上げ下げする)。

```c
#include <stdio.h>
#include <stdint.h>
#include "pico/stdlib.h"
#include "hardware/spi.h"

#define MCLK      25000000u   // モジュールの水晶発振器
#define PIN_SCK   2
#define PIN_MOSI  3
#define PIN_FSYNC 5

static void write16(uint16_t word) {
    gpio_put(PIN_FSYNC, 0);
    spi_write16_blocking(spi0, &word, 1);   // 16 bit を出し終えてから戻る
    gpio_put(PIN_FSYNC, 1);
}

static double set_freq(double f) {
    uint32_t freqreg = (uint32_t)(f * (1u << 28) / MCLK + 0.5);  // 7MHz なら 75161928
    write16(0x2100);                                  // B28 = 1 (28 bit を 2 語で書く)、RESET = 1
    write16(0x4000 | (freqreg & 0x3FFF));             // FREQ0 下位 14 bit
    write16(0x4000 | ((freqreg >> 14) & 0x3FFF));     // FREQ0 上位 14 bit
    write16(0xC000);                                  // PHASE0 = 0
    write16(0x2000);                                  // RESET を解いて正弦を出す
    return (double)freqreg * MCLK / (1u << 28);
}

int main(void) {
    stdio_init_all();
    spi_init(spi0, 1000 * 1000);
    spi_set_format(spi0, 16, SPI_CPOL_1, SPI_CPHA_0, SPI_MSB_FIRST);  // SCLK は H で待つ、立ち下がりで読む
    gpio_set_function(PIN_SCK, GPIO_FUNC_SPI);
    gpio_set_function(PIN_MOSI, GPIO_FUNC_SPI);
    gpio_init(PIN_FSYNC);
    gpio_set_dir(PIN_FSYNC, GPIO_OUT);
    gpio_put(PIN_FSYNC, 1);

    double actual = set_freq(7000000.0);
    while (true) {
        printf("%.2f\n", actual);                     // 7000000.03 と出る
        sleep_ms(1000);
    }
}
```

同じフォルダに `pico_sdk_import.cmake` (SDK の `external/` にあるものをコピーする) と
`CMakeLists.txt` を置く。

```cmake
cmake_minimum_required(VERSION 3.13)
set(PICO_BOARD pico2 CACHE STRING "Board type")
include(pico_sdk_import.cmake)
project(dds7mhz C CXX ASM)
pico_sdk_init()
add_executable(dds7mhz dds7mhz.c)
target_link_libraries(dds7mhz pico_stdlib hardware_spi)
pico_enable_stdio_usb(dds7mhz 1)
pico_add_extra_outputs(dds7mhz)
```

環境変数 `PICO_SDK_PATH` に SDK のフォルダを指しておき、次でビルドする。

```sh
# WSL2 の bash
cmake -B build -DPICO_BOARD=pico2
cmake --build build
```

`build/dds7mhz.uf2` ができる。**BOOTSEL ボタンを押しながら USB をつなぐ**と Pico 2 が
USB ドライブ (ボリューム名は既定で `RP2350`) として見えるので、`.uf2` をそこへコピーする。
`PICO_BOARD=pico2` を付け忘れると Pico (RP2040) 用になり、Pico 2 では動かない。
表示 (`7000000.03`) は USB のシリアルに出るので、ターミナルソフトで見る。

**MicroPython**。Pico 2 用の MicroPython (ダウンロードページ `RPI_PICO2`、Pico 用とは別のファイル) の
`.uf2` を BOOTSEL でつないだドライブへコピーし、Thonny で「MicroPython (Raspberry Pi Pico)」を選んで実行する。

```python
from machine import Pin, SPI

MCLK = 25_000_000                 # モジュールの水晶発振器
spi = SPI(0, baudrate=1_000_000, polarity=1, phase=0,
          sck=Pin(2), mosi=Pin(3))
fsync = Pin(5, Pin.OUT, value=1)

def write16(word):
    fsync.value(0)
    spi.write(bytes([word >> 8, word & 0xFF]))
    fsync.value(1)

def set_freq(f):
    freqreg = round(f * 2**28 / MCLK)  # 7MHz なら 75161928
    write16(0x2100)                    # B28 = 1 (28 bit を 2 語で書く)、RESET = 1
    write16(0x4000 | (freqreg & 0x3FFF))          # FREQ0 下位 14 bit
    write16(0x4000 | ((freqreg >> 14) & 0x3FFF))  # FREQ0 上位 14 bit
    write16(0xC000)                    # PHASE0 = 0
    write16(0x2000)                    # RESET を解いて正弦を出す
    return freqreg * MCLK / 2**28

print(set_freq(7_000_000))             # 7000000.03 と出る
```

C/C++ のプログラムは、この環境で `PICO_BOARD=pico2` の `.uf2` までビルドが
通ることを確かめた。**実機では動かしていない。** MicroPython は実行していない (未確認)。
制御語 (0x2100・0x4000・0xC000・0x2000) と SPI のモードは AD9833 データシートの
制御レジスタ・周波数レジスタ・68HC11 との接続例 (SCLK は H で待ち、立ち下がりで読む) と突き合わせた。

### tinySA Ultra の設定

通常モード (100 kHz〜800 MHz) の入力 (LOW) に SMA ケーブルでつなぐ。

| 項目 | 設定 | 理由 |
| --- | --- | --- |
| 開始 / 終了 | 100 kHz / 50 MHz | 7 MHz と、43 MHz までの像が 1 画面に入る (43 MHz は右端から約 1.4 目盛) |
| 点数 | 450 | 1 点 = 約 111 kHz。像は 11 MHz 以上離れているので分かれる |
| RBW | 100 kHz | 隣の線との間隔より十分狭い。フロアは約 −97 dBm (−102 dBm @ 30 kHz から換算) |
| 基準レベル (REF) | 0 dBm | 一番高い 7 MHz の線 (−15.6 dBm) が上端から 1.6 目盛下。像 (−31.4 dBm) も画面に入る |
| 縦の目盛 | 10 dB/div | 既定 |
| 減衰 (ATT) | 自動 | 入力は −15.6 dBm と上限より小さい |
| マーカー | 1 = 7 MHz、2 = 18 MHz、3 = 32 MHz、4 = 43 MHz | 本文の順。peak で 1 を取り、周波数で 2〜4 を置く |

7 MHz の線だけを **Analog Discovery 3 のスペクトラム表示** (BNC アダプタ付きで帯域 30 MHz 以上) で見ることもできる
(43 MHz の像は帯域の外、32 MHz は縁)。

**周波数のずれを読むとき。** 50 MHz の掃引では 1 点が約 111 kHz なので、7.000 MHz の
±350 Hz (モジュールの水晶の誤差を ±50ppm と仮定した値。7 MHz × 50ppm = 350 Hz) は読めない。中心を 7 MHz、幅を 20 kHz 程度に狭め RBW を 300 Hz くらいにして読む。
ただし tinySA 自身の基準の誤差も同じ桁にあるので、絶対値の確かめには周波数カウンタが要る (この題は像の確認が主)。
`set_freq()` を 1 秒ごとに 7.000 MHz → 7.001 MHz と書き換えると、線が 1 kHz ずつ
右へ動く (幅 20 kHz の掃引で見える)。これが「周波数を数値で書く」DDS の効き目だ。

![スペクトラムアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/spectrum/16-dds-sdr-module.svg)

<details><summary>図の元 (spectrum フェンス)</summary>

```spectrum
# スペクトラムアナライザの画面 (tommie-fence の spectrum フェンス)
title: 図3 7MHzの正弦と、MCLK 25MHzの周りの像
device: tinysa-ultra
unit: dBm
sweep: 100k-50M 450
rbw: 100kHz
ref: 0dBm
signal:
  - sine 7MHz -15.6dBm
  - sine 18MHz -23.8dBm
  - sine 32MHz -28.8dBm
  - sine 43MHz -31.4dBm
markers: [7M, 18M, 32M, 43M]
```

</details>

- 図3 の値は理想 (計算)。低い周波数の出力 −14.4 dBm (50 Ω に入れたとき) に、上の表の sinc の大きさ (dB) を足した
- 実物はこのほかに、位相を 12 bit に切り詰めて正弦の表を引くことによる小さなスプリアスや、
  MCLK (25 MHz) そのものの漏れが出る (大きさはモジュールの作りで変わる)

## 見るべき値

計算値。MCLK = 25 MHz、FREQREG = 75161928、減衰器なし (50 Ω に直接)。

| 測る所 | 期待する値 |
| --- | --- |
| `set_freq()` の表示 (7 MHz を指定) | 7000000.03 (Hz) |
| 周波数の分解能 | 0.093 Hz (25 MHz ÷ 2<sup>28</sup>) |
| tinySA のマーカー 1 (7 MHz) | −15.6 dBm |
| マーカー 2 (18 MHz、1 つ目の像) | −23.8 dBm (7 MHz の 8.2 dB 下) |
| マーカー 3 (32 MHz) | −28.8 dBm (7 MHz の 13.2 dB 下) |
| マーカー 4 (43 MHz) | −31.4 dBm (7 MHz の 15.8 dB 下) |
| 18 MHz の像 | 7 MHz を 7.001 MHz にすると 17.999 MHz へ**逆向きに**動く |
| 線の数 | 25 MHz の漏れ (MCLK 自体) を除き、7・18・32・43 MHz の 4 本 |

- 図の読みは理想で、実機は ±2 dB ほど動くことがある (モジュールの出力・ケーブルの損失。目安)
- **周波数のずれの大半は DDS 側の水晶**から来る (7 MHz の読みのずれ ≒ モジュールの 25 MHz の誤差 × 0.28)
- 像が 25 − f で**逆向きに動く**ことで、どの線が本物でどれが像かを見分けられる

## 部品

| 部品 | 値・型番 | 備考 |
| --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | C/C++ の `.uf2` か MicroPython を書き込む。USB から給電 |
| U2 | AD9833 モジュール (GY-9833) | 25 MHz 水晶発振器つき。VCC・DGND・SDATA・SCLK・FSYNC・AGND・OUT のピンヘッダ。※ **実物で確かめる: 製造元の図が無く、並びは個人の KiCad データ 5 つの一致による。CJMCU-9833 の名の基板は REF VCC GND DAT CLK FNC OUT の別の並びが多い。実物は基板の印字で確かめる** |
| U3 | tinySA Ultra ZS405 | SMA 入力。通常モード 100 kHz〜800 MHz。ブレッドボードの外 |
| SMA ケーブル | 50 Ω | U2 の OUT から U3 へ (SMA 変換ケーブル)。減衰器は入れない |

- 電源は既定の 5 V ではなく 3.3 V (Pico の 3V3 OUT)。Pico の GPIO と電圧を合わせるため
- 同じ使い方で **Si5351 モジュール** (I2C、アドレス 0x60、8 kHz〜160 MHz 程度の方形波を 3 本) も
  動く。方形波なので奇数次の高調波が強く、tinySA の 800 MHz までの範囲で高調波を並べて見られるのが利点 (強さは +10 dBm 未満に抑える)

## LTspice での確かめ

この題は **SPICE の対象外**: 7 MHz の線は AD9833 の内部で作られ、決まる値は DDS の式 (位相アキュムレータと sinc) と、源の 200 Ω と tinySA の 50 Ω の分圧だけで、回路を組んで走らせる部分が無い。
そこで回路で決まる数字だけを算術 (Python) で確かめた。デッキは無い。

<details><summary>結果の表</summary>

| 確かめること | 本文の数字 | 算術の値 | 判定 |
| --- | --- | --- | --- |
| FREQREG (7 MHz) と実際の周波数 | 75161928、7,000,000.03 Hz | 75161927.68 → 75161928、7,000,000.0298 Hz | 合う |
| 分解能 | 0.093 Hz | 0.0931 Hz | 合う |
| sinc: 7・18・32・43 MHz | −1.2・−9.4・−14.4・−16.9 dB | −1.15・−9.35・−14.35・−16.92 dB | 合う |
| 50 Ω への出力 (0.3 V<sub>p</sub>、200 Ω の出力抵抗) | 0.060 V<sub>p</sub>、−14.4 dBm、7 MHz は −15.6 dBm | 0.060 V、−14.44 dBm、−15.64 dBm | 合う |

</details>

アナログ部 (AD9833 の出力段、モジュールの水晶の誤差、tinySA のフロア) は、実物とデータシートに依る値で、SPICE のモデルが無い。

## プログラムでの確かめ

本文のプログラムを PC で動かし、本文の表と同じ量を突き合わせた (`npm run pico:test`・`npm run pico`)。**実機では動かしていない。**

| 見た物 | 結果 | 道具 |
| --- | --- | --- |
| SPI の設定 | 1 MHz・16 bit・CPOL=1・CPHA=0。GP2 が SCK、GP3 が MOSI | C: Pico SDK のモック・MicroPython: `machine` のスタブ |
| 送る 16 bit 語 | 0x2100・FREQ0 下位 14 bit・上位 14 bit・0xC000・0x2000 の 5 語。FREQ0 は 75161928 | C: Pico SDK のモック・MicroPython: `machine` のスタブ |
| 実際の周波数 | 7000000.03 Hz | C: Pico SDK のモック・MicroPython: `machine` のスタブ |

見ていない物: AD9833 の出力波形・振幅

## 出典

自作。AD9833 の周波数レジスタ・制御語・SPI の読み取りの向き・出力電圧は
[Analog Devices AD9833 データシート](https://www.analog.com/media/en/technical-documentation/data-sheets/ad9833.pdf)、
DDS の像と sinc の減衰は [Analog Devices の DDS 解説 (MT-085)](https://www.analog.com/media/en/training-seminars/tutorials/MT-085.pdf)、
Pico 2 の SPI0 のピンは [Raspberry Pi Pico 2 のピン配置 (データシート)](https://datasheets.raspberrypi.com/pico/pico-2-datasheet.pdf)、
Pico SDK の SPI 関数は [Raspberry Pi Pico SDK のドキュメント (hardware_spi)](https://www.raspberrypi.com/documentation/pico-sdk/hardware.html)、
tinySA Ultra の範囲・入力の上限・フロアは [tinySA wiki の仕様](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.Specification) による。
微弱無線局の範囲は電波法施行規則第 6 条。
