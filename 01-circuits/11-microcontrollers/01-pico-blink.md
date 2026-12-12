---
book: circuits
chapter: 11
id: 11-1
title: Pico 2 の L チカ
tier: 50
source: 自作
board: BB
era: 今
reviewed: 2026-12-05
---

# 11-1 Pico 2 の L チカ

マイコンは、プログラムで決めたとおりにピンの電圧を H・L に切り替えたり、ピンの
電圧を読んだりする IC。第 10 章ではスイッチと配線で決めていた 0・1 を、プログラムで
決められるようになる。

この題では、Raspberry Pi Pico 2 (マイコン RP2350 を載せた小さな基板。以下 Pico 2) の
GPIO (汎用入出力ピン。入力にも出力にも使える) 1 本に LED をつなぎ、C/C++ (Pico SDK) と
MicroPython の両方で点滅させる。LED を点滅させる (L チカ) のは、マイコンで最初に
書くプログラムの定番。基板上の LED は使わず、外付けの LED で行う
(基板上の LED は中で GP25 に固定されていて、配線の練習にならない)。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/11-microcontrollers/circuit/01-pico-blink.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 Pico2でLEDを点滅させる
parts:
  U1: pico2 3,5.2 mirror
  R1: resistor 6,9 8,9 330
  D1: led 8,9 8,11 red
  G1: ground 8,11
  G2: ground 5,8.2
wires:
  - U1.GP15 -| 6,9
  - U1.GND18 -| 5,8.2
style:
  pitch: 1.2
```

</details>

- GP15 (図1 の右下、ピン 20) を出力に設定し、プログラムで H (3.3 V) / L (0 V) を切り替える。
  Pico 2 の GPIO の H は 5 V ではなく 3.3 V
- LED の戻り道として、Pico 2 の GND (ここではピン 18) を GND につなぐ。
  これが無いと電流の帰り道が無く、LED は点かない
- R1 (330 Ω (オーム)) が電流を決める。I = (3.3 V − V<sub>F</sub>) / R1 = (3.3 V − 2.0 V) / 330 Ω ≈ 3.9 mA
  (V<sub>F</sub> は LED の順方向電圧。赤色 LED で約 2.0 V、計算値)。Pico 2 (RP2350) の
  GPIO は 1 本あたり最大 12 mA (既定の設定は 4 mA)、全ピンの合計 100 mA までなので余裕がある。
  3.9 mA は既定の 4 mA にも収まる

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/11-microcontrollers/breadboard/01-pico-blink.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードに組む
board: full
parts:
  MCU: pico2 @ h5
  W1:
    type: usb-cable
    from: MCU.USB
  R1: resistor i24 i28 330
  D1: led g28(A) g30(K) red i=3.9mA vf=2.0V
  SC:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [1+, 1-, 2-, 2+]
wires:
  - SC.1+ -- j24 yellow
  - SC.2+ -- j28 blue
  - SC.1- -- -b26 black
  - SC.2- -- -b27 black
  - j30 -- -b30 black
  - j22 -- -b22 black
  - -t50 -- -b50 black
```

</details>

- `pico2 @ h5` は基板の左端 (h 行、ピン 1 = GP0) を指す。USB を左に向けた
  ときの実物のピン配置のまま
- GP15 (ピン20) は下側のピン列にあるので、同じ列の `i` 行・`j` 行 (下ブロック) の空いた穴から
  配線する。`h5` に置いたとき 24 列が GP15 の列 (23 列は隣の GP14)。R1 は `i24` から `i28` へ挿す
- LED のアノードは R1 の右リードと同じ 28 列 (`g28`)、カソード (30 列、`g30`) は j30 から下の
  − レール (GND) へ
- Pico 2 の GND (ピン 18、22 列) を j22 から下の − レールへ渡す。これが無いと
  LED の電流が Pico 2 へ戻れず、点かない (Pico 2 の GND はどのピンも中でつながって
  いるので、どれか 1 本をレールへ出せばよい)。上下の − レールは 50 列で渡して
  おく
- 電源は Pico 2 の USB (VBUS ピン 40 に来る 5 V を、基板上のレギュレータが 3.3 V にして使う)。
  Analog Discovery 3 (AD3、0-3 で使った USB 計測器) は電源に使わず、**オシロ (Scope) だけ**を
  つなぐ。1+ (黄) を GP15 の列 (24 列、`j24`) に、2+ (青) を LED のアノードの列 (28 列、`j28`) に挿し、
  1− と 2− (黒) は下の − レール (GND) へ。ブレッドボードを流れる電流は LED の約 3.9 mA だけで、
  ブレッドボードの範囲 (1 穴 200 mA・ブレッドボード全体 500 mA) に収まる

## 計器の設定

計器は AD3 のオシロ (Scope)。**GP15 が 0.5 秒ごとに H・L を切り替え、LED のアノードが
H のときだけ約 2.0 V (LED の順方向電圧) に上がる**のを見る。1 周期 1 秒のゆっくりした波なので、
時間レンジは 200 ms/div (1 画面 2 秒、2 周期)。

| 項目 | 値 |
| --- | --- |
| 電源 | Pico 2 の USB (AD3 の Supplies は使わない) |
| CH1 (1+) | GP15 (ピン 20)。1 V/div、0 V を下から 1 目盛 |
| CH2 (2+) | LED のアノード (R1 と LED のあいだ)。CH1 と同じ 1 V/div・同じ 0 V の位置 |
| 1−・2− | GND |
| 時間レンジ | 200 ms/div |
| トリガ | CH1 の立ち上がり、1.5 V。トリガの点を左から 1 目盛に置く |
| Measurements | Frequency・Vmax |
| カーソル | X1 を点灯の中 (250 ms)、X2 を消灯の中 (750 ms) に置く。ΔX (Δ はデルタ) が半周期 500 ms |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/11-microcontrollers/scope/01-pico-blink.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 GP15 (CH1) と LED のアノード (CH2) — 0.5 秒ごとに切り替わる
time: 200ms/div
trigger: ch1 rising 1.5V at -4div
ch1: {wave: square 1Hz 1.65V offset 1.65V duty 50%, range: 1V/div, position: -3div}
ch2: {wave: square 1Hz 1V offset 1V duty 50%, range: 1V/div, position: -3div}
cursors: [250ms, 750ms]
measure: [freq, vmax]
```

</details>

- 図3 の CH1 (GP15) は 0 V と 3.3 V を行き来する。High が 0.5 秒、Low が 0.5 秒で、周波数は 1 Hz
  (プログラムの `sleep_ms(500)` の 2 回分が 1 周期)
- CH2 (LED のアノード) は GP15 が High のとき約 2.0 V。残りの約 1.3 V は R1 の両端にかかる
  (3.3 V − 2.0 V、下の「見るべき値」と同じ計算値)。Low のときは 0 V で LED は消える
- 0.5 秒の点滅はテスターでは追えないが、オシロなら 1 画面で High・Low の両方が見える

## 見るべき値

計算値。テスターの直流電圧レンジで、LED が点いている間に測る。0.5 秒の点滅では
読みにくいので、プログラムの `sleep_ms(500)` (MicroPython は `sleep(0.5)`) を 5 秒ほどに
延ばしてから測るとよい。

| 測る所 | 期待する値 |
| --- | --- |
| GP15 (ピン 20) と GND の間 (H のとき) | 約 3.3 V |
| GP15 が H のときの R1 の両端 | 約 1.3 V (3.3 V − 2.0 V) |
| R1 に流れる電流 | 約 3.9 mA (R1 の両端の電圧 ÷ 330 Ω) |
| LED の両端 | 約 2.0 V (順方向電圧、赤色) |

## プログラム

プログラムは C/C++ (Pico SDK) を第 1、MicroPython を第 2 として並べる。どちらも同じ動きをする。
C/C++ を先にするのはこの教科書の標準で、1 行の実行にかかる時間が読みやすく
(この章の PWM や I2C のタイミングにかかわる)、RAM も少なくて済むため。
MicroPython は書いてすぐ試せるのが利点。

### C/C++ (Pico SDK)

`main.c` (GP15 を出力にして 0.5 秒ごとに H/L を切り替える)。

```c
#include "pico/stdlib.h"

#define LED_PIN 15

int main(void) {
    gpio_init(LED_PIN);
    gpio_set_dir(LED_PIN, GPIO_OUT);

    while (true) {
        gpio_put(LED_PIN, 1);   // H (3.3V): LED 点灯
        sleep_ms(500);
        gpio_put(LED_PIN, 0);   // L (0V): LED 消灯
        sleep_ms(500);
    }
}
```

- `gpio_init(LED_PIN)` で GP15 を GPIO として使えるようにし、`gpio_set_dir(..., GPIO_OUT)` で出力にする
- `gpio_put(LED_PIN, 1)` で H、`gpio_put(LED_PIN, 0)` で L を出す
- `sleep_ms(500)` は 500 ms (0.5 秒) 待つ。`while (true)` で点灯と消灯をいつまでも繰り返す

同じフォルダに `pico_sdk_import.cmake` (SDK の `external/` にあるものをコピーする) と
`CMakeLists.txt` (ビルドの設定) を置く。

```cmake
cmake_minimum_required(VERSION 3.13)
set(PICO_BOARD pico2 CACHE STRING "Board type")
include(pico_sdk_import.cmake)
project(blink C CXX ASM)
pico_sdk_init()
add_executable(blink main.c)
target_link_libraries(blink pico_stdlib)
pico_add_extra_outputs(blink)
```

環境変数 `PICO_SDK_PATH` に SDK のフォルダを指しておき、次でビルド (プログラムを
Pico 2 で動く形に変換) する。

```sh
# WSL2 の bash
cmake -B build -DPICO_BOARD=pico2
cmake --build build
```

`build/blink.uf2` ができる。基板上の BOOTSEL ボタンを押しながら USB をつなぐと Pico 2 が
USB ドライブ (ボリューム名は既定で `RP2350`) として見えるので、`.uf2` をそこへ
コピーすれば書き込まれて動く。`PICO_BOARD=pico2` を付け忘れると Pico (RP2040) 用に
ビルドされ、Pico 2 では動かない。

### MicroPython

Pico 2 用の MicroPython (ダウンロードページ `RPI_PICO2`、Pico 用とは別のファイル) の
`.uf2` を、同じく BOOTSEL でつないで出てきたドライブへコピーする。あとは
Thonny (Python の開発環境) で「MicroPython (Raspberry Pi Pico)」を選び、次を実行する。
`Pin(15, Pin.OUT)` が GP15 を出力にし、`led.value(1)` / `led.value(0)` で H / L を出す。

```python
from machine import Pin
from time import sleep

led = Pin(15, Pin.OUT)

while True:
    led.value(1)   # H (3.3V): LED 点灯
    sleep(0.5)
    led.value(0)   # L (0V): LED 消灯
    sleep(0.5)
```

C/C++ のプログラムは、この環境で `PICO_BOARD=pico2` の `.uf2` までビルドが
通ることを確かめた。実機では動かしていない。MicroPython は実行していない
(未確認)。

## LTspice での確かめ

`sim/01-pico-blink.cir` で、GP15 が H (理想の 3.3 V 源) のときの図1 を解いた。LED は 1-1 と同じ仮定のモデル
(V<sub>F</sub> 約 2.0 V @ 9 mA。実測ではない)。GPIO の出力抵抗は入れていない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| R1 の両端 | 約 1.3 V | 1.34 V | 合う |
| LED の両端 | 約 2.0 V | 1.96 V (電流が 9 mA より少ないぶん V<sub>F</sub> も下がる) | 合う |
| 電流 | 約 3.9 mA | 4.06 mA | 合う (V<sub>F</sub> を 2.0 V と置いた算術との差 4 %) |

</details>

4.06 mA でも既定の 4 mA の設定の目安にほぼ収まる。H・L の切り替えと 1 Hz の周期は
プログラムの `sleep_ms(500)` の 2 回分で、回路の数値ではない (SPICE の対象外)。

## プログラムでの確かめ

本文のプログラムを PC で動かし、本文の表と同じ量を突き合わせた (`npm run pico:test`・`npm run pico`)。**実機では動かしていない。**

| 見た物 | 結果 | 道具 |
| --- | --- | --- |
| GP15 の反転の間隔 | 500 ms (周期 1 s)。最初は H | C: Pico SDK のモック・MicroPython: `machine` のスタブ・picoemu (Cortex-M33) |

見ていない物: LED の明るさ・電流。実機の点灯

## 出典

自作。Pico 2 の仕様 (RP2350A、4 MB フラッシュ、最大 150 MHz、SRAM 520 kB) は
[Raspberry Pi Pico 2 データシート](https://datasheets.raspberrypi.com/pico/pico-2-datasheet.pdf)、GPIO の電流 (最大 12 mA・全ピン合計 100 mA・既定 4 mA)
は [RP2350 データシート](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf) (14.9 電気的特性) による。
