---
book: denken
chapter: 11
id: 11-14
title: A-D 変換 — 分解能と量子化誤差
tier: 200
source: 自作 (ADC の値は RP2350 と Pico 2 のデータシート)
board: BB
---

# 11-14 A-D 変換 — 分解能と量子化誤差

A-D 変換器は、連続した電圧を飛び飛びの整数 (コード) に置き換える。n ビットなら基準電圧 V_ref を 2ⁿ 段に割り、
1 段の幅 (**分解能**、1 LSB) より細かい違いは区別できない。この丸めで生じる差が**量子化誤差**で、どんなに理想の変換器でも
±½ LSB は残る。Raspberry Pi Pico 2 の 12 ビットの ADC で Wavegen の三角波を読み、そのコードを
プログラムの中で 8・6・4 ビットに落として、ビット数で量子化誤差がどう変わるかを数で確かめる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| 1 LSB = V_ref / 2ⁿ | 分解能。V_ref = 3.3 V なら 12 ビットで 0.806 mV、4 ビットで 206 mV |
| コード = ⌊V_in / 1 LSB⌋ (⌊ ⌋ は切り捨て) | 入力をコードにする。段の真ん中 (コード + ½) × 1 LSB で電圧に戻す |
| 量子化誤差 = V_in − (コード + ½) × 1 LSB、−½ LSB 〜 +½ LSB | 段の中のどこにあったかの分だけずれる |
| 誤差の実効値 = 1 LSB / √12 | 誤差が段の中で一様に散らばるとき (三角波を入れたとき) |
| S/N (理想) = 6.02 n + 1.76 dB | フルスケールの正弦波と量子化雑音の比。1 ビット増やすと 6 dB よくなる |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/11-applications/circuit/14-adc-quantization.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 Wavegen の三角波を Pico 2 の ADC0 (GP26) で読む
style:
  standard: jis
  pitch: 1.2
parts:
  U1: pico2 3,6
  G2: ground 5,5.2 r270
  G3: ground 5,3.2 r270
  R1: resistor 6,6 9,6 1k
  C1: capacitor 6,6 6,8 100n
  G1: ground 6,8
  AD:
    type: device
    at: 12,5.6
    label: AD3
    pins: [2+, 1+, W1, 1-, 2-, GND]
  G4: ground 10.5,8
wires:
  - U1.GP26 -- 6,6
  - U1.AGND -| 5,5.2
  - U1.GND38 -| 5,3.2
  - U1.ADC_VREF -| 9.5,4.4
  - 9.5,4.4 |- AD.2+
  - 6,6 -- 6,4.8
  - 6,4.8 -- 8,4.8
  - 8,4.8 |- AD.1+
  - AD.W1 -| 9,6
  - AD.1- -| 10.5,8
  - AD.2- -| 10,8
  - AD.GND -| 9.5,8
  - 9.5,8 -- 10,8 -- 10.5,8
```

</details>

- W1 (AD3 の Wavegen) の三角波を R1 (1 kΩ (キロオーム)) を通して GP26 (ADC0) に入れる。R1 は W1 を誤って 5 V にしたときに、ADC の入力を守る抵抗
- C1 (100 nF) は、ADC が標本を取る瞬間の電流を受けるコンデンサ。R1・C1 の時定数は 0.1 ms で、1 Hz の三角波にはほとんど遅れを足さない
- ADC の入力は約 100 kΩ (RP2350 データシート) なので、R1 との分圧で入力は 1 % (1.65 V で 16 mV、12 ビットで 20 LSB) 低くなる。CH1 は ADC の側 (27 列) で測るので、ADC が見る電圧そのものを読める
- CH1 で ADC に入っている電圧そのもの、CH2 で ADC の基準電圧 ADC_VREF (Pico 2 の基板で 3.3 V から作る、約 3.27 V) を見る
- 回路は Analog Discovery の教科書の 7-21 と同じ。あちらは 12 ビットのコードの雑音と非直線性を見る題、こちらはビット数と量子化誤差を見る題

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/11-applications/breadboard/14-adc-quantization.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードに組む (Pico 2 は USB から給電)
board: full
parts:
  MCU: pico2 @ h5
  W1:
    type: usb-cable
    from: MCU.USB
  R1: resistor d27 d31 1k
  C1: capacitor c27 c29 100n cap=right
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [2+, 1+, W1, GND, 1-, 2-]
wires:
  - b14 -- b27 yellow
  - a29 -- -t29 black
  - a7 -- -t7 black
  - a12 -- -t12 black
  - AD.2+ -- a10 white
  - AD.1+ -- a27 yellow
  - AD.W1 -- a31 orange
  - AD.GND -- -t34 black
  - AD.1- -- -t35 black
  - AD.2- -- -t36 black
```

</details>

- Pico 2 は h5 に置き、ピン 21〜40 の列を上のブロック (a〜e 行) に出す。GP26 (ピン 31) は 14 列、ADC_VREF (ピン 35) は 10 列、AGND (ピン 33) は 12 列、GND (ピン 38) は 7 列
- 14 列 (GP26) から黄色の線で 27 列へ。27 列に R1 と C1 の片方、R1 のもう片方 (31 列) に W1、C1 のもう片方 (29 列) を GND のレールへ
- CH1 (1+) は 27 列、CH2 (2+) は 10 列 (ADC_VREF)。AD3 の GND・1−・2− は上の青いレール (GND)
- Pico 2 の電源は USB。PC につなぐと USB シリアルで結果が読める

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | ADC0 = GP26。USB から給電 |
| R1 | 抵抗 | 1 kΩ |
| C1 | 積層セラミックコンデンサ | 100 nF |

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1 = Triangle、1 Hz、Amplitude 1.5 V、Offset 1.65 V (0.15〜3.15 V)。**3.3 V を超えないことを出す前に確かめる** |
| Scope | CH1 (GP26)・CH2 (ADC_VREF) とも 500 mV/div、Offset −4 div。Time base 100 ms/div。Trigger は CH1 の立ち上がり 1.65 V、Position を左端へ |
| カーソル | X1 = 0、X2 = 250 ms (三角波の山) |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/11-applications/scope/14-adc-quantization.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 ADC0 に入れる三角波 (1 Hz、0.15〜3.15 V) と ADC_VREF
time: 100ms/div
trigger: ch1 rising 1.65V at -5div
ch1: {wave: triangle 1Hz 1.5V offset 1.65V phase 90deg, range: 500mV/div, position: -4div}
ch2: {wave: dc 3.3V, range: 500mV/div, position: -4div}
cursors: [0, 250ms]
measure: [vmax, vmin, freq]
```

</details>

## Pico 2 のプログラム

C/C++ (Pico SDK) が第 1、MicroPython が第 2 (同じ動き)。1 ms ごとに 2000 回 (2 s、三角波の 2 周期) 読み、12 ビットのコードを
下位から切り捨てて 4・6・8 ビットに落とす。段の真ん中で電圧に戻し、12 ビットの読みとの差の実効値を出す。
書き込み方は回路の教科書の 11-1。

### C/C++ (Pico SDK)

```c
#include <stdio.h>
#include <math.h>
#include "pico/stdlib.h"
#include "hardware/adc.h"

#define N_SAMPLES 2000          // 1 kS/s で 2 s
#define PERIOD_US 1000
#define VREF 3.3f               // 実物の ADC_VREF (約 3.27 V) を測って書き換えてよい

static uint16_t buf[N_SAMPLES];

int main(void) {
    stdio_init_all();
    adc_init();
    adc_gpio_init(26);
    adc_select_input(0);
    sleep_ms(3000);             // USB シリアルを開く時間

    absolute_time_t next = get_absolute_time();
    for (int i = 0; i < N_SAMPLES; i++) {
        buf[i] = adc_read();    // 12 ビット (0〜4095)
        next = delayed_by_us(next, PERIOD_US);
        while (time_us_64() < to_us_since_boot(next)) {
            tight_loop_contents();   // 次の標本の時刻まで待つ
        }
    }
    for (int bits = 4; bits <= 8; bits += 2) {
        int shift = 12 - bits;
        float lsb = VREF / (1 << bits);
        double sum2 = 0;
        for (int i = 0; i < N_SAMPLES; i++) {
            float v = buf[i] * VREF / 4096;              // 12 ビットの読み
            float vq = ((buf[i] >> shift) + 0.5f) * lsb; // n ビットの段の真ん中
            sum2 += (double)(v - vq) * (v - vq);
        }
        printf("bits %d lsb %.2f mV rms %.2f mV\n", bits, lsb * 1000, sqrt(sum2 / N_SAMPLES) * 1000);
    }
    while (true) {
        tight_loop_contents();
    }
}
```

`CMakeLists.txt` は回路の教科書の 11-1 と同じ形で、`target_link_libraries` に `hardware_adc` を足す。

### MicroPython

```python
from machine import ADC
from time import ticks_us, ticks_add, ticks_diff, sleep_us, sleep_ms
import math

N_SAMPLES = 2000
PERIOD_US = 1000
VREF = 3.3
adc = ADC(26)
sleep_ms(3000)

buf = []
next_t = ticks_us()
for i in range(N_SAMPLES):
    buf.append(adc.read_u16() >> 4)   # read_u16 は 16 ビットに広げて返すので 12 ビットに戻す
    next_t = ticks_add(next_t, PERIOD_US)
    wait = ticks_diff(next_t, ticks_us())
    if wait > 0:
        sleep_us(wait)

for bits in (4, 6, 8):
    shift = 12 - bits
    lsb = VREF / (1 << bits)
    s2 = 0.0
    for c in buf:
        e = c * VREF / 4096 - ((c >> shift) + 0.5) * lsb
        s2 += e * e
    print("bits %d lsb %.2f mV rms %.2f mV" % (bits, lsb * 1000, math.sqrt(s2 / N_SAMPLES) * 1000))
```

**実機では動かしていない。** 実物の 12 ビットの読み自体にも雑音と非直線性があり (有効ビット数は 9.5 ほど。Analog Discovery の教科書の 7-21)、
8 ビットの行はその分だけ下の表から外れうる。

## 見るべき値

計算値。V_ref = 3.3 V、誤差は 12 ビットの読みを基準にした値 (1 LSB / √12 に、12 ビットの段の幅の分がわずかに乗る)。

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/11-applications/graph/14-adc-quantization.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図4 4 ビットに落としたときの読みと量子化誤差 (段の幅 1 LSB = 206 mV)
x: 入力電圧 V 0..3.3
y:
  - 読み V 0..3.3
  - 誤差 mV -150..150
lines:
  入力そのまま V: x
  4 ビットの読み V: (floor(x / 0.20625) + 0.5) * 0.20625
  量子化誤差 mV: (x - (floor(x / 0.20625) + 0.5) * 0.20625) * 1000
notes:
  - mark 1.0
  - level 103.1mV
  - level -103.1mV
```

</details>

| ビット数 n | 段の数 2ⁿ | 1 LSB | 誤差の幅 (±½ LSB) | 誤差の実効値 1 LSB / √12 | プログラムの出力 (rms) | 理想の S/N |
| --- | --- | --- | --- | --- | --- | --- |
| 4 | 16 | 206.25 mV | ±103 mV | 59.5 mV | 59.53 mV | 25.8 dB |
| 6 | 64 | 51.56 mV | ±25.8 mV | 14.9 mV | 14.88 mV | 37.9 dB |
| 8 | 256 | 12.89 mV | ±6.45 mV | 3.72 mV | 3.73 mV | 49.9 dB |
| 12 (ADC そのもの) | 4096 | 0.806 mV | ±0.403 mV | 0.233 mV | — | 74.0 dB |

分かること:

- **1 ビット増やすと、段の幅も誤差も半分になる。** 2 ビット増やすごとに実効値は 1/4 (4 → 6 → 8 ビットで 59.5 → 14.9 → 3.7 mV)。S/N では 1 ビットで 6 dB
- **量子化誤差は鋸の歯。** 図4 の下の枠のように、入力が 1 段ぶん上がる間に −½ LSB から +½ LSB まで直線で動いて跳び戻る。三角波のように
  段の中をまんべんなく通る入力なら、誤差の実効値は 1 LSB / √12 になる
- 1.00 V を 4 ビットで読むと、コード 4 (段 0.825〜1.031 V) で、段の真ん中 0.928 V に戻るので誤差は 71.9 mV
- 12 ビットの ADC でも、雑音や非直線性があると下のほうのビットは当てにならない。データシートの「有効ビット数 (ENOB)」がその目安
- 電力量計 (スマートメータ)・保護継電器 (ディジタルリレー)・計器はみな、この A-D 変換で電圧と電流を数にしてから計算する

## LTspice での確かめ

量子化 (切り捨てて段の真ん中に戻す) は SPICE の対象外なので、表の 1 LSB・誤差の幅・実効値・S/N は算術で確かめた
(1 LSB = 3.3 V / 2ⁿ、実効値 = 1 LSB / √12、S/N = 6.02 n + 1.76 dB)。
プログラムの出力の列は下の「プログラムでの確かめ」の値。
`sim/14-adc-quantization.cir` では、R1・C1 と ADC の入力 (100 kΩ とした) が三角波に足す差を過渡解析した。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice / 算術 | 判定 |
| --- | --- | --- | --- |
| 1 LSB (4・8・12 ビット) | 206.25 mV・12.89 mV・0.806 mV | 3.3 / 16・3.3 / 256・3.3 / 4096 = 206.25・12.891・0.8057 mV (算術) | 合う |
| 誤差の実効値 (4 ビット) | 59.5 mV | 206.25 / √12 = 59.54 mV (算術) | 合う |
| S/N (12 ビット) | 74.0 dB | 6.02 × 12 + 1.76 = 74.00 dB (算術) | 合う |
| 1.65 V を上る所での W1 と ADC の入力の差 | 16.9 mV (分圧 16.3 mV + 遅れ 0.6 mV) | 16.92 mV | 合う |

</details>

## プログラムでの確かめ

本文のプログラムを PC で動かし、本文の表と同じ量を突き合わせた (C: Pico SDK のモック、MicroPython: `machine` のスタブ)。
入力は 1 Hz の三角波 (コード 0〜4095) を与えた。**実機では動かしていない。**

| 見た物 | 結果 |
| --- | --- |
| ADC の設定と待ち | GP26 を ADC0 にし、3 s 待ってから 1 ms ごとに 2000 回読む |
| 1 LSB の行 | `bits 4 lsb 206.25 mV`・`bits 6 lsb 51.56 mV`・`bits 8 lsb 12.89 mV` |
| 誤差の実効値 | 59.53 mV・14.88 mV・3.73 mV (MicroPython の出力。C も同じ範囲に入ることを確かめた) |

見ていない物: ADC の本当の雑音と非直線性 (モックは与えた値を返すだけ)、USB シリアルの表示。

## 出典

自作。ADC の 12 ビット・ENOB は [RP2350 データシート](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf) の 12.4 節、
ADC_VREF の作り方は [Pico 2 データシート](https://datasheets.raspberrypi.com/pico/pico-2-datasheet.pdf) の 5.3 節。

参考: [量子化誤差 (Wikipedia)](https://ja.wikipedia.org/wiki/量子化誤差)、[アナログ-デジタル変換回路 (Wikipedia)](https://ja.wikipedia.org/wiki/アナログ-デジタル変換回路)
