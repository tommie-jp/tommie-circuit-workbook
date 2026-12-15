---
book: analog-discovery
chapter: 2
id: 2-14
title: 平均化と 14 bit の分解能
tier: 100
source: 自作
board: BB
---

# 2-14 平均化と 14 bit の分解能

AD3 の Scope の ADC は 14 bit。公式仕様では「平均化を使うと 16 bit」ともあり、
リファレンスマニュアルには、サンプルを 16 bit で保存しているので**サンプルレートを
下げるほど分解能が上がる**（システムクロックの半分で 15 bit、4 分の 1 以下で 16 bit）と
ある。ここでは 2-4 で見た、ほとんど 1 本の線にしか見えなかった 9.1 mV の信号を
題材に、**Sampling Mode を Average にして Sample Rate を下げる**とどう変わるかを確かめる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/02-oscilloscope/circuit/14-averaging-resolution.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 LED の電流を 1 Ω で測る (2-4 と同じ)
parts:
  V1: vsource 1,1 1,4 5
  R1: resistor 1,1 3,1 330
  D1: led 3,1 5,1
  Rs: resistor 5,1 5,4 1
  M1: voltmeter 7,1 7,4 l=$\mathrm{CH1}$
  G1: ground 1,4
wires:
  - 5,1 -- 7,1
  - 1,4 -- 5,4 -- 7,4
```

</details>

2-4 とまったく同じ回路。V+（5 V）→ R1（330 Ω (オーム)）→ LED → Rs（1 Ω）→ GND。V+ は AD3 の Supplies で、流れる電流は約 9 mA で、USB 給電の Supplies の目安 (2 レールで 1 W、5 V で 200 mA) に収まる。CH1 は
Rs の両端（≈ 9.1 mV、mV の値がそのまま mA の値）。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/02-oscilloscope/breadboard/14-averaging-resolution.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードで LED の電流を測る (2-4 と同じ)
board: half
parts:
  R1: resistor b8 b12 330
  D1: led c12(A) c14(K) red i=9.1mA vf=2.0V
  Rs: resistor e14 e18 1R
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, 1+, 1-, GND]
wires:
  - AD.V+ -- a8 red
  - AD.1+ -- a14 orange
  - a18 -- -t18 black
  - AD.1- -- -t20 black
  - AD.GND -- -t22 black
```

</details>

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V、Master Enable |
| Scope (CH1) | DC、**Range を最も細かい帯（≤ 0.5 V/div）まで絞る**、Sampling Mode は Average。Sample Rate を 100 MS/s（既定のシステムクロックのまま）→ 50 MS/s → 25 MS/s 以下と下げて比べる。Normal との比較もする |

この題はオシロの波形の図を付けない — 見るのは約 9.1 mV の直流で、時間とともに変わらない。違いは量子化の刻み (0.336 mV → 約 0.084 mV) の細かさで、理想の計算では描き分けられないため、下の表の数で示す。

## 見るべき値

CH1 の期待値は 2-4 のとおり **約 9.1 mV（計算値）**。公式仕様の
Absolute Resolution（≤ 0.5 V/div の帯）は **0.336 mV** — これが 14 bit の ADC 1 ステップ
ぶんの電圧（ハードウェアの範囲 5.5 V ÷ 2<sup>14</sup> = 0.3357 mV。仕様の脚注に
「ハードウェア設計上の範囲 5.5 V と 55 V に基づく理想値」とある）。

システムクロックが既定の 100 MHz のとき、マニュアルの記述と、同じ範囲 5.5 V から
計算した 1 ステップの電圧は次のとおり。

| Sample Rate | 分解能（マニュアル） | 1 LSB の電圧（計算値） | 9.1 mV は何 LSB か |
| --- | --- | --- | --- |
| 100 MS/s（システムクロックと同じ） | 14 bit | 0.336 mV（仕様の値） | 約 27 LSB（9.1 ÷ 0.336） |
| 50 MS/s（クロックの半分） | 15 bit | 約 0.168 mV（5.5 V ÷ 2<sup>15</sup>） | 約 54 LSB |
| 25 MS/s 以下（クロックの 4 分の 1 以下） | 16 bit | 約 0.084 mV（5.5 V ÷ 2<sup>16</sup>） | 約 108 LSB |

2<sup>16</sup> / 2<sup>14</sup> = 4 なので、14 bit → 16 bit は 1 ステップが **1/4** になる
ということで、これが仕様の「平均化で 16 bit」の中身になる。

| 項目 | 値 | 計算 |
| --- | --- | --- |
| 14 bit の 1 LSB | 0.336 mV | 仕様（0.3357 mV） |
| 16 bit の 1 LSB | 約 0.084 mV | 0.336 mV ÷ 4 |
| 線の見え方 | Normal より Average・低いサンプルレートのほうが細くなる**はず** | 量子化の刻みが 1/4 になる分。実際の太さはノイズにも左右され、**変化の大きさは未確認** |

平均化は**直流や、変化がゆっくりな信号**でこそ効く（1-9 の LM35 の出力もその
一例）。速く変化する波形を平均すると、変化そのものがならされてしまうので
使い所を選ぶ。

## LTspice での確かめ (対象外)

量子化の算術で確かめた。5.5 V / 2<sup>14</sup> = 0.336 mV、15 bit で 0.168 mV、16 bit で 0.084 mV、9.1 mV は 0.336 mV の 27 倍 (15 bit で 54 倍、16 bit で 108 倍)。本文の表と合う。

## 出典

自作。分解能（14 bit・平均化で 16 bit・Absolute Resolution 0.336 mV・範囲 5.5 V）は Digilent の
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
（Analog Input の Vertical System）、15 bit・16 bit とサンプルレートの関係と既定のシステムクロック
100 MHz は
[Reference Manual](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf)
（Oscilloscope の節、Adjustable System Clock Frequency の節）による。
