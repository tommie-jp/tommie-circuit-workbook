---
book: circuits
chapter: 3
id: 3-16
title: シュミット発振の出力を調べる — 方形波の高調波と LED の電流
tier: 100
source: 自作
board: BB
---

# 3-16 シュミット発振の出力を調べる — 方形波の高調波と LED の電流

**先に 3-8 (シュミット CMOS (40106) の RC 発振) を組んでおく。** この題は 3-8 の 40106 の出力を 2 つの面から調べる。
U1 の出力 (約 1.23 kHz の方形波) は、時間軸のオシロではなく AD3 の Spectrum (FFT) で周波数ごとに見る。
U2 の出力は、LED に流せる電流が R2 だけでは決まらないことを計算で見る。回路・しきい値と周期の計算・オシロの見方は 3-8 のまま。

3-8 の図2 の基板と AD3 のつなぎ方をそのまま使い、測り方だけを足す題なので、回路図・実体配線図・AD3・オシロの図は再掲しない。

## LED の電流は 40106 の出力で決まる

3-8 の R2 は 1 kΩ (キロオーム)。R2 だけなら (5 − 2.0) V ÷ 1 kΩ = 3 mA だが、40106 の出力は電流を流すと電圧が下がる。
TI CD40106B (5 V・25 °C) の I<sub>OH</sub> は、出力 4.6 V で典型 1 mA (最小 0.51 mA)、2.5 V で典型 3.2 mA
(最小 1.6 mA)。この 2 点の直線と R2・LED の線 (出力 = 2.0 V + 1 kΩ × 電流) の交点は約 1.8 mA
(出力 約 3.8 V)、最小値では約 1.2 mA。R2 を小さくしても出力のほうで頭打ちになる。LED が暗いときは、
高輝度の LED か、ピンの並びが同じ 74HC14 に替える (しきい値が違うので周波数も変わる)。

## 計器の設定

方形波は、基本波とその奇数倍 (3・5・7 倍…) の高調波の和でできている。AD3 の Spectrum (FFT) を U1 の出力に当てると、
その並びが山の列として見える。周波数 0〜10 kHz、窓 Flat top、点数 32768 にして、基本波 (約 1.23 kHz) と 3 倍 (約 3.69 kHz) の山の高さを読む。

見えるはずの画面 (3-8 の図3 と同じ約 1.231 kHz・デューティ 47.94 % の方形波の計算値で、実測ではない)。

![スペクトラムアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/03-oscillators/spectrum/16-schmitt-square-spectrum.svg)

<details><summary>図の元 (spectrum フェンス)</summary>

```spectrum
# スペクトラムアナライザの画面 (tommie-fence の spectrum フェンス)
title: 図1 方形波のスペクトル — 3 倍・5 倍の山が並び、偶数倍は小さい
device: ad3
sweep: 0-10kHz
samples: 32768
window: flattop
unit: dBm
ref: 33dBm
signal: pulse 1231Hz 2.5V offset 2.5V duty 47.94%
markers: [1231Hz, 2462Hz, 3693Hz, 6155Hz]
```

</details>

## 見るべき値

- 基本波 (1.231 kHz) は約 +20.0 dBm。3 倍 (3.693 kHz) は約 +10.3 dBm で、基本波より約 9.7 dB 低い (理想の方形波の 1/3 = −9.5 dB に近い)
- 5 倍 (6.155 kHz) は約 +5.6 dBm (基本波より約 14.4 dB 低い。理想は 1/5 = −14 dB)
- 2 倍 (2.462 kHz) は約 −3.8 dBm。デューティ比が 50 % からずれているので、偶数倍が残る。ずれが大きいほど、2 倍の山は高くなる
- 0 Hz の線は直流分 (平均約 2.4 V)

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| LED の電流 (点灯中) | 約 1.8 mA (最小値では約 1.2 mA) | 40106 の出力は 5 V で数 mA しか出せない。R2 だけで決まる 3 mA は流れず、LED は少し暗い |

## LTspice での確かめ

この題は LTspice の対象外 (回路は 3-8 のまま)。LED の電流は 40106 の出力電流 I<sub>OH</sub> の 2 点を結んだ直線を**仮定として置いた値**で決まるので、算術で式を確かめた。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | 算術 | 判定 |
| --- | --- | --- | --- |
| LED の電流 | 約 1.8 mA | I = 1 + (4.6 − 2.0 − I) × 1.048 より 1.82 mA | 合う |

</details>

## 出典

自作。出力電流は Texas Instruments の
[CD40106B データシート](https://www.ti.com/lit/ds/symlink/cd40106b.pdf) (Electrical Characteristics: I<sub>OH</sub>)。

参考: [矩形波 (Wikipedia)](https://ja.wikipedia.org/wiki/矩形波)
