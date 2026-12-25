---
book: denken
chapter: 11
id: 11-2
title: オン・オフ制御 — 温度を一定に保つ (サーミスタ + 比較器 + ヒータ)
tier: 50
source: 自作
board: BB
---

# 11-2 オン・オフ制御 — 温度を一定に保つ (サーミスタ + 比較器 + ヒータ)

NTC サーミスタで温度を電圧に変え、比較器で決めた温度としきい値を比べて、
高ければヒータを切り、低ければ入れる。これが最も簡単な温度制御 (オン・オフ制御、
バンバン制御) の形。正帰還の抵抗を少し足すと、切り替わりのばたつき (チャタリング)
も防げる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| R(T) = R0 × exp{β (β はベータ、1/T − 1/T0)} | NTC サーミスタの抵抗と温度の関係 (β 定数式) |
| Vsense = Vcc × R(T) / (R(T) + Rfix) | サーミスタの分圧。温度が上がると Vsense は下がる |
| ヒータ ON ⟺ Vsense > Vref | 比較器の出力条件。設定温度より低ければ入れる |

この NTC は 25 °C で 10 kΩ (キロオーム)、β ≒ 3950 K とする。Rfix も 10 kΩ にして、
25 °C で分圧がちょうど半分になるようにした。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/11-applications/circuit/02-on-off-control.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 サーミスタ + 比較器 + ヒータ
style:
  standard: jis
parts:
  V1: vsource 1,1 1,10 5
  Rfix: resistor 3,1 3,5 10k
  NTC1: thermistor-ntc 3,5 3,10 10k
  VR1: potentiometer 5,1 5,10 10k
  U1: opamp 7,5 +up LM358
  Rb: resistor 9,5 9,7 4.7k
  Q1: npn 11,7
  Rh: resistor 13,1 13,5 100
  G1: ground 1,10
wires:
  - 3,5 |- U1.+
  - VR1.w |- U1.-
  - U1.out -| 9,5
  - 9,7 |- Q1.B
  - 13,5 |- Q1.C
  - Q1.E -| 11,10
  - 1,1 -- 3,1 -- 5,1 -- 13,1
  - 1,10 -- 3,10 -- 5,10 -- 11,10
spice:
  U1: vp=5 vn=0
```

</details>

- V1 (5 V) が電源。Rfix + NTC1 が温度センサーの分圧。VR1 (10 kΩ) の摺動子で
  しきい値 Vref を決める
- U1 (LM358) が比較器。+ 入力が温度センサー、− 入力が Vref。出力が高いとき
  Q1 (2SC1815) がヒータ Rh をオンにする
- 実際にはチャタリングを防ぐため、U1 の出力から + 入力へ 1 MΩ ほどの正帰還
  抵抗を足す (この図では省略。本文の見るべき値で効果だけ計算する)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/11-applications/breadboard/02-on-off-control.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードとヒータ
board: half
parts:
  Rfix: resistor d3 d6 10000
  NTC1: thermistor-ntc a6 -t6
  VR1: potentiometer e8(1) e9(W) e10(3) 10k
  U1: dip8 @ e12 r180 LM358
  Rb: resistor c15 c19 4700
  Q1: transistor e19(B) e20(C) e21(E) 2SC1815
  Rh: resistor b20 b25 100
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND, 1+, 1-, 2+, 2-]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - +t3 -- a3 red
  - b6 -- b13 orange
  - +t8 -- a8 red
  - c9 -- c14 yellow
  - a10 -- -t10 black
  - a12 -- -t12 black
  - a21 -- -t21 black
  - +t25 -- a25 red
  - AD.1+ -- a13 yellow
  - AD.1- -- -t14 black
  - AD.2+ -- a15 green
  - AD.2- -- -t16 black
  - j15 -- +b15 red
  - +t29 -- +b29 red
```

</details>

- AD3 の V+ (5 V) と GND を上の赤・青レールへ入れる。U1 の V+ (8 番) だけが下のブロックに
  出るので、右端 (29 列) の赤い線で下の赤レールにも 5 V を渡してある
- U1 (LM358) は 8 ピンの DIP を 180° 回して置く (アンカー e12、`r180`)。1〜4 番が
  上側に右から並ぶ。1 番 (OUT1、15 列の上側) を Rb へ、2 番 (IN1−、14 列の上側) を
  VR1 の摺動子 (9 列) へ、3 番 (IN1+、13 列の上側) を NTC1 と Rfix の分圧点 (6 列) へ、
  4 番 (V−、12 列の上側) を GND、8 番 (V+、15 列の下側) を +5 V に挿す
- Rfix (3〜6 列) と NTC1 (6 列と青レールの間に立てる) が分圧、VR1 (8〜10 列) の
  摺動子がしきい値。信号は左から右へ、分圧・しきい値 → U1 → Rb → Q1 → Rh と流れる
- AD の Scope: CH1 の 1+ は分圧点 (橙の線でつないだ U1 の 3 番の列、13 列の a)、CH2 の 2+ は U1 の出力 (15 列)、
  1−・2− は − レール。ヒータの電流 (約 50 mA) を足しても V+ は 0.26 W ほどで、USB 給電の Supplies の目安 (2 レールで 1 W) に収まる
- Rb (4.7 kΩ、15〜19 列) が Q1 のベース抵抗。Rh (100 Ω、20〜25 列、セメント抵抗
  などヒータ役。オンで約 0.23 W 出るので 1 W 以上のもの) が Q1 のコレクタ (20 列) から +5 V (25 列) への負荷。100 Ω に
  したのは、2SC1815 の I_C 定格 (150 mA) に対して余裕を持たせるため
  (Rh が小さすぎると、オンのときの電流が定格を超えてしまう)

## 計器の設定

この題はオシロの図を付けない — 見るのは分圧点と比較器出力の直流の量で、温度の変化は秒から分の遅さ。テスターの読みで足りる。

| 計器 | 設定 |
| --- | --- |
| Supplies (AD) | V+ = 5 V。ヒータ Rh の約 50 mA を含めて 52 mA ほど (0.26 W) で、USB 給電の Supplies の目安 (2 レールで 1 W、5 V で 200 mA) に収まる |
| Scope (AD) | CH1 = 分圧点 (6 列と橙の線でつながる 13 列の a 行、GND 基準で Vsense)、CH2 = 比較器の出力 (U1 の 1 番、15 列)。グランドクリップ (1−・2−) は − レール |
| テスター | NTC1 の両端の抵抗、または分圧点の電圧を読む |
| VR1 | 摺動子を回して Vref を設定温度に合わせる |

## 見るべき値

計算値。Rfix = NTC1 = 10 kΩ (25 °C)、β = 3950 K とした。

| 温度 T | R(NTC) | Vsense (Vcc=5 V) | 分かること |
| --- | --- | --- | --- |
| 25 °C | 10.0 kΩ | 2.50 V | 分圧の基準点 |
| 28 °C | 8.76 kΩ | 2.34 V | 温度が上がると Vsense が下がる |
| 32 °C | 7.38 kΩ | 2.12 V | さらに下がる |

正帰還抵抗 Rf = 1 MΩ を足すと、出力が Hi (約 3.5 V。LM358 は 5 V 電源で Vcc − 1.5 V ほどまでしか上がらない) と Lo (約 0.1 V) で
切り替わるたびに + 入力の電圧が約 15 mV (±8 mV ほど) 動く (分圧点から見た
抵抗 Rfix // NTC1 ≒ 4.5 kΩ と Rf の分圧: 3.4 V × 4.5 kΩ / 1 MΩ)。30 °C 付近の
Vsense の傾きは約 −53 mV/°C なので、温度に直すと約 ±0.15 °C の帯
(ヒステリシス) にあたり、Vref を 30 °C 相当に合わせておけば、
約 29.85 °C で入り、約 30.15 °C で切れるようになる。この帯が無いと、しきい値
ぴったりでヒータが小刻みに入り切りを繰り返す (チャタリング)。

## LTspice での確かめ

`sim/02-on-off-control.cir` で、Rfix = 10 kΩ と NTC (10 kΩ、β = 3950 K、β 定数式) の分圧 (5 V) を解いた。
`sim/02b-on-off-hysteresis.cir` で、30 °C で Rf = 1 MΩ を出力 3.5 V (Hi) と 0.1 V (Lo) につないだときの + 入力を解いた。
比較器の出力の電圧は LM358 の目安で、実測ではない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 25 °C の R(NTC) / Vsense | 10.0 kΩ / 2.50 V | 10.00 kΩ / 2.500 V | 合う |
| 28 °C | 8.76 kΩ / 2.34 V | 8.764 kΩ / 2.335 V | 合う |
| 32 °C | 7.38 kΩ / 2.12 V | 7.379 kΩ / 2.123 V | 合う |
| 30 °C の傾き | 約 −53 mV/°C | (2.335 − 2.123) V ÷ 4 °C = −53 mV/°C | 合う |
| 正帰還による + 入力の動き | 約 15 mV | 2.2185 V → 2.2336 V = 15.1 mV | 合う |
| ヒステリシスの帯 | 約 ±0.15 °C | 15.1 mV ÷ 53 mV/°C = 0.28 °C (±0.14 °C) | 合う |

</details>

## 出典

自作。

参考: [Bang-bang control (Wikipedia)](https://en.wikipedia.org/wiki/Bang%E2%80%93bang_control)、[ヒステリシス (Wikipedia)](https://ja.wikipedia.org/wiki/ヒステリシス)、[サーミスタ (Wikipedia)](https://ja.wikipedia.org/wiki/サーミスタ)
