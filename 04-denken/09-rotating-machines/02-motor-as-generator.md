---
book: denken
chapter: 9
id: 9-2
title: 直流モータを発電機に — 回す速さと起電力
tier: 50
source: 自作
board: BB
---

# 9-2 直流モータを発電機に — 回す速さと起電力

9-1 と同じ小型 DC モータを、今度は電源を外して**指で軸を回し発電機として使う**。
出力には整流子のブラシによる細かいリップルが乗り、その周波数が回す速さそのものを
表す。リップルの周波数と出力電圧を同時に見て、起電力が回転数に比例することを
量として確かめる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| E = Ke × N | 起電力は回転数 N に比例する (9-1 と同じ式) |
| f_ripple = k × n | 整流子のリップル周波数。k は 1 回転あたりの切り替わりの数 (この実験では 6)、n は回転数 [rev/s] |

このモータは 3 極の整流子を持つ。極 (片) の数が奇数なら、2 本のブラシが片の境目を別々の時刻にまたぐので、
1 回転で 2 × 3 = 6 回の切り替わりがある (目安。モータの作りで違うことがある)。リップルの
周波数を測れば n = f_ripple / 6 として回転数が分かる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/09-rotating-machines/circuit/02-motor-as-generator.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 モータを発電機にして開放電圧を見る
style:
  standard: jis
parts:
  M1: motor 3,3 7,3
  M2: voltmeter 3,1 7,1 l=$\mathrm{CH1}$
  G1: ground 7,3
wires:
  - 3,1 |- 3,3
  - 7,1 -- 7,3
notes:
  - text 5,4: "指で軸を回す (発電機として使う)"
```

</details>

- 電源は無く、モータの軸を指で回すことで起電力が生じる
- CH1 はモータの両端をそのまま読む (開放電圧。負荷はつながない)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/09-rotating-machines/breadboard/02-motor-as-generator.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードとモータ (発電機として)
board: half
parts:
  MOT:
    type: device
    at: bottom
    label: DCモータ
    pins: ["+", "-"]
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: ["1+", "1-"]
wires:
  - MOT.+ -- j5 orange
  - MOT.- -- j8 black
  - AD.1+ -- f5 blue
  - AD.1- -- f8 white
```

</details>

- MOT (モータ) だけをブレッドボードの外の機器として描く。電源も他の部品も無い
- AD の CH1 (1+・1−) を下のブロックの 5 列・8 列 (f 行) につなぎ、モータの両端をそのまま読む。
  Wavegen も Supplies も使わない (電源は無く、指で回す)

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Scope | CH1 = モータの両端 (V)。Time/div は 5〜20 ms 程度 (リップルの山が見える範囲) |
| Measure | CH1 の Frequency (リップルの周波数 f_ripple)、Average や Peak-Peak (振幅の目安) |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/09-rotating-machines/scope/02-motor-as-generator.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 Offset で直流を打ち消すと、300 rpm のリップルは 30 Hz (振幅は目安)
time: 10ms/div
trigger: ch1 rising 0.2V
ch1: {wave: sine 30Hz 0.02V offset 0.2V, range: 10mV/div, position: -20div}
measure: [freq, vpp, avg]
```

</details>

図は遅く回した場合 (表の 300 rpm) のリップルを拡大したもの。AD3 本体のピンの入力は DC 結合だけなので、CH1 の Offset を −0.2 V にして
E の平均 0.20 V を画面の中央に寄せ、10 mV/div に上げた。E の平均は Measurements の Avg (0.20 V) で読める。
速く回したときは E に合わせて Offset を −0.8 V に変える (0.5 V/div 以下の目盛で Offset が動かせるのは ±2.5 V まで)。
速く回した場合 (1200 rpm) は周波数が 120 Hz、E が 0.80 V に変わる。リップルの振幅 (図では 0.04 Vpp) は仮の値で、モータの作りで違う。

指で軸を回すのは難しいので、遅く回す・速く回すの 2 段階で十分。**同じ向きに
回し続ける** (向きを変えると極性が反転する)。

### オシロスコープと信号発生器

GND 基準の題で、測る所は図1 のまま。1+ → CH1 の先端を 5 列、1− → グランドクリップを 8 列
(モータの −、図1 の GND) に当てる ([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md))。
電源も信号発生器も使わない。モータは大地から浮いているので、クリップで − が大地につながっても回路は変わらない。

- リップルの周波数は、CH1 を AC 結合にして 20 mV/div ほどに上げると山がはっきりし、Measure の
  Frequency が拾いやすい。AC 結合は数 Hz より下を削るので、E と振幅の比は DC 結合に戻して Mean と
  Peak-Peak で読む

## 見るべき値

計算値。この実験の Ke ≒ 0.67 mV/rpm、整流子は 3 極 (1 回転で 6 回の切り替わり) とした。

| 回し方 | 回転数の目安 | f_ripple (計算値) | E (計算値) | 分かること |
| --- | --- | --- | --- | --- |
| 遅く回す | 300 rpm (5 rev/s) | 30 Hz | 0.20 V | 遅い分、電圧もリップルの周波数も低い |
| 速く回す | 1200 rpm (20 rev/s) | 120 Hz | 0.80 V | 回転数が 4 倍になると、電圧も周波数も約 4 倍 |

**リップルの周波数が上がるのと同時に、振幅も同じ比率で大きくなる。** これが
E = Ke × N の直接の証拠になる。9-1 では電源電圧を手掛かりに間接的に確かめたが、
ここでは回転数そのもの (リップル周波数) と起電力を同時に測れる。

## LTspice での確かめ (対象外)

回路は電圧計を 1 つ付けただけのモータで、起電力は回転数から決まる量 (SPICE で解く回路ではない)。
式の算術だけ確かめた。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | 算術 | 判定 |
| --- | --- | --- | --- |
| 300 rpm の回転数 | 5 rev/s | 300 ÷ 60 = 5 | 合う |
| 300 rpm のリップル | 30 Hz | 6 × 5 = 30 Hz | 合う |
| 1200 rpm のリップル | 120 Hz | 6 × 20 = 120 Hz | 合う |
| E (300 rpm) | 0.20 V | 0.67 mV × 300 = 0.201 V | 合う |
| E (1200 rpm) | 0.80 V | 0.67 mV × 1200 = 0.804 V | 合う |
| 回転数 4 倍のときの E と周波数 | 約 4 倍 | 0.804 / 0.201 = 4.0、120 / 30 = 4.0 | 合う |
| 図3 の周期 (30 Hz、10 ms/div) | 山が 3 つ強 | 周期 33.3 ms = 3.3 div | 合う |

</details>

## 出典

自作。

参考: [直流モーター (Wikipedia)](https://ja.wikipedia.org/wiki/直流モーター)、[発電機 (Wikipedia)](https://ja.wikipedia.org/wiki/発電機)
