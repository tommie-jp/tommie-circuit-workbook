---
book: denken
chapter: 8
id: 8-4
title: 効率 — 負荷を変えて最大効率 (鉄損 = 銅損)
tier: 100
source: 自作
board: BB
---

# 8-4 効率 — 負荷を変えて最大効率 (鉄損 = 銅損)

変圧器の損失は、負荷によらずほぼ一定の**鉄損**と、負荷電流の 2 乗で増える**銅損**の 2 つに分かれる。
軽い負荷では鉄損が、重い負荷では銅損が効くので、効率はその間のどこかで最大になる。
8-1〜8-3 と同じ小型トランス (10 kΩ (キロオーム):8 Ω) の 2 次に抵抗を替えてつなぎ、出力を測って、
8-2 の鉄損と 8-3 の等価抵抗から効率を出す。**効率が最大になるのは銅損が鉄損に等しい所**であることを確かめる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| P2 = V2² / RL | 出力。2 次の電圧 V2 (実効値) と負荷 RL から |
| Pc = I2² × Req2 | 銅損。I2 は 2 次の電流 (= V2 / RL)、Req2 は 2 次に換算した巻線抵抗 |
| η (イータ) = P2 / (P2 + Pi + Pc) | 効率 (規約効率)。損失を測った値から計算する |
| Pc = Pi のとき η が最大 | 最大効率の条件。そのときの電流は I2 = √(Pi / Req2) |

この題の値 (8-2・8-3 の計算値を使う):

| 量 | 値 | どこから |
| --- | --- | --- |
| 鉄損 Pi | 1.05 µW (マイクロワット) | 8-2 の P0 (1 次に振幅 2 V、1 kHz) |
| 等価抵抗 Req (1 次換算) | 925 Ω | 8-3 |
| Req2 = Req / n² | 0.74 Ω | n² = 10000 / 8 = 1250 |
| 最大効率の電流 I2 = √(Pi / Req2) | 1.19 mA (実効値) | 負荷にすると RL ≒ 33 Ω |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/circuit/04-efficiency.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 負荷 RL を替えて出力を測る回路
style:
  standard: jis
  pitch: 1.8
parts:
  W1: sine 1,3 1,5 l=$\mathrm{W1}$
  M2: voltmeter 3,3 3,5 l=$\mathrm{CH2}$
  T1: transformer 5,4 10kto8
  RL: resistor 7,3.5 7,4.5 33
  M1: voltmeter 9,3.5 9,4.5 l=$\mathrm{CH1}$
  G1: ground 1,5
wires:
  - 1,3 -- 3,3 -- 4,3 -- 4,3.5
  - 4,3.5 -| T1.A1
  - T1.A2 -| 4,4.5
  - 4,4.5 -- 4,5
  - 1,5 -- 3,5 -- 4,5
  - T1.B1 -| 7,3.5
  - T1.B2 -| 7,4.5
  - 7,3.5 -- 9,3.5
  - 7,4.5 -- 9,4.5
notes:
  - text 7,5 small: (3.3 から 330 Ω に替える)
```

</details>

- W1 は AD の波形発生器 (Wavegen)。1 kHz、振幅 2 V。8-2 の無負荷試験と同じ電圧にする
  (鉄損は電圧で決まるので、8-2 の Pi がそのまま使える)
- 8-1 と違い、1 次にシャントを入れない。W1 の出力抵抗はほぼ 0 Ω なので、V1 は負荷によらず 2 V に保たれる
- RL は 3.3・8・33・100・330 Ω に替える。8 Ω は 8-1 と同じく 16 Ω を 2 本並列にして作る
- M1 (CH1) は RL の両端 (V2)、M2 (CH2) は 1 次巻線の両端 (V1)。V1 は 2 V のままかを見るだけ

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/breadboard/04-efficiency.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery (RL は h 行で差し替える)
# 上のブロックの 15・18 列が 1 次、下のブロックの 15・18 列が 2 次
board: half
parts:
  T1: transformer c15 c18 f15 f18 10kto8
  RL: resistor h15 h18 33
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, 2-, 1-, W1, 2+, 1+]
wires:
  - AD.W1 -- a15 yellow [h13, v106]
  - AD.GND -- -t5 black
  - a18 -- -t18 black
  - AD.1+ -- a21 orange
  - e21 -- f21 orange
  - j21 -- j18 orange
  - AD.1- -- a12 white
  - e12 -- f12 white
  - j12 -- j15 white
  - AD.2+ -- b15 blue [h-7, v126]
  - AD.2- -- -t9 black
```

</details>

- T1 は 8-1 と同じ挿し方。1 次 (10 kΩ 側) を上のブロックの 15・18 列、2 次 (8 Ω 側) を下のブロックの 15・18 列
- W1 は 15 列 (1 次の上)、18 列は青レール (GND) へ。CH2 (2+) は 15 列、2− は青レール
- CH1 は 2 次を差動で読む。1+ は 21 列を通して溝を渡り、j 行で 18 列へ。1− は 12 列を通して 15 列へ。
  上のブロックの 12・21 列は線の中継だけで、ほかに何も挿さない
- RL は h15–h18 に 1 本挿し、測るたびに差し替える。8 Ω のときは 16 Ω の 2 本を g 行と h 行に挿す (j 行は CH1 の線が使っている)

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、1 kHz、Amplitude 2 V |
| Scope | CH1 = RL の両端 (V2、差動)。CH2 = 1 次巻線の両端 (V1) |
| Measure | CH1・CH2 の Amplitude。V2 は数十 mV なので Average を 16 回にして雑音を減らす |

RL を 5 通りに替え、そのたびに V2 を読む。表の計算で使うのは実効値 (振幅 ÷ √2)。

RL = 33 Ω (最大効率の所) の画面。V2 は V1 の 1/36 ほどなので、CH1 だけ 20 mV/div に上げてある。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/scope/04-efficiency.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 RL 33 Ω — V2 (CH1、20 mV/div) は 55.3 mV、V1 (CH2) は 2 V
time: 200us/div
trigger: ch2 rising 0V
ch1: {wave: sine 1kHz 55.3mV phase -0.4deg, range: 20mV/div}
ch2: {wave: sine 1kHz 2V, range: 1V/div}
measure: [vmax, freq]
```

</details>

### オシロスコープと信号発生器

汎用の計器での読み替えは[回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md) と
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)。

CH2 (V1) は GND 基準で、先端を 15 列 (上のブロック)、グランドクリップを青レールに当てる。
CH1 (V2) は 2 次の両端を差動で挟んでいるが、2 次は 1 次から絶縁されていて、どこにもつながっていない。
そこで 8-1 の 2 回目と同じく、**CH1 のグランドクリップを 2 次の片側 (j15) の 1 か所にだけ当て**、先端を j18 に当てる。
2 次が 1 点で大地につながるだけなので、電流の輪はできない。2 次の両端にクリップを当てると 2 次が短絡する。

- W1 は FG の OUT (High-Z、Sine、1 kHz、振幅 2 V。Vpp で入れる機種なら 4 Vpp)。FG の GND は青レール
- FG から見た負荷は、一番重い RL = 3.3 Ω でも 1 次で約 5 kΩ (3.3 Ω × 1250 + 925 Ω)。FG の 50 Ω で V1 が
  下がるのは 1 % ほど (計算値)。V1 は CH2 で読んでいるので、下がった分は読みで分かる
- CH1 は 20 mV/div (55 mV の山を 10 mV/div にすると画面の外に出る)、Average を 16 回以上。8 bit のオシロでは 55 mV の読みに ±1 mV ほどの幅が残る。
  効率の差 (1 %) より V2 の読みの幅 (2 %) のほうが大きいので、V2 は Measure の RMS を 10 回ほど読んで平均する

## 見るべき値

計算値。8-3 の Req = 925 Ω・Xeq = 300 Ω と 8-2 の励磁アドミタンスを使った等価回路で計算した。
Pi は 8-2 の値 (1.05 µW) を全部の行で同じに使う。

| RL | V2 (振幅) | I2 (実効値) | P2 | Pc | η |
| --- | --- | --- | --- | --- | --- |
| 無負荷 | 56.6 mV | 0 | 0 | 0 | 0 % |
| 3.3 Ω | 46.1 mV | 9.88 mA | 322 µW | 72.3 µW | 81.5 % |
| 8 Ω | 51.8 mV | 4.58 mA | 167 µW | 15.5 µW | 91.0 % |
| 33 Ω | 55.3 mV | 1.19 mA | 46.4 µW | 1.04 µW | **95.7 %** (最大) |
| 100 Ω | 56.2 mV | 0.397 mA | 15.8 µW | 0.117 µW | 93.1 % |
| 330 Ω | 56.4 mV | 0.121 mA | 4.83 µW | 0.011 µW | 82.0 % |

- **RL = 33 Ω で Pc (1.04 µW) が Pi (1.05 µW) とほぼ等しく、η が最大 (95.7 %)** になる。
  それより重い負荷 (RL が小さい) では銅損が、軽い負荷では鉄損が効率を下げる
- 8 Ω (このトランスの定格の負荷) での銅損は 15.5 µW。最大効率になる負荷の割合は
  √(Pi / Pc) = √(1.05 / 15.5) ≒ 0.26 で、**定格の約 26 % の負荷で効率が最大**になる。
  電験の式「最大効率の負荷率 = √(鉄損 / 全負荷銅損)」と同じ形
- 無負荷の V2 (56.6 mV) から、負荷をつなぐと V2 が下がる。この下がり方が 8-5 の電圧変動率

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/graph/04-efficiency.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図4 効率は銅損と鉄損が等しい 1.19 mA で最大 (縦軸の効率は 70 % から)
x: 二次電流 mA log 0.05..20
y:
  - 効率 % 70..100
  - 損失 µW log 0.001..1000
lines:
  効率 %:
    - 0.085 76.4
    - 0.121 82.0
    - 0.181 87.1
    - 0.265 90.6
    - 0.397 93.1
    - 0.582 94.7
    - 0.838 95.5
    - 1.186 95.7
    - 1.759 95.3
    - 2.389 94.6
    - 3.139 93.4
    - 4.575 91.0
    - 7.346 86.1
    - 9.884 81.5
    - 13.56 74.7
  鉄損 µW:
    - 0.085 1.05
    - 13.56 1.05
  銅損 µW: 0.74 * (x / 1000)^2 * 1000000
notes:
  - mark 1.186
```

</details>

実物の小型トランスで測ると、鉄損がこのモデルと違えば最大の位置も動く。**どこで最大になっても、
その所で Pc ≒ Pi になっていること**を確かめる。効率を V1 × I1 から直に測る方法 (入力 − 出力) は、
差が数 µW しか無く、測った値の誤差に埋もれる。損失を別々に測って効率を出すのはそのため
(試験の「規約効率」がこれ)。

## LTspice での確かめ

`sim/04-efficiency-*.cir` (RL = 3.3・100・330・1G Ω)、`sim/04-efficiency.cir` (33 Ω)、`sim/04b-efficiency-8.cir` (8 Ω) で、電源の内部抵抗 0 の W1 = 2 V に対して 1 kHz の AC 解析。理想変成器 (n = √(10 kΩ / 8 Ω) = 35.36) に、1 次の R1 = 300 Ω・漏れ X = 300 Ω、2 次 R2 = 0.5 Ω (Req = 925 Ω)、励磁 (I0 = 10 µA、84° 遅れ。R_c = 1.92 MΩ、L_m = 32 H を 1 次端子に並列) を付けた等価回路。値は本文の仮定で、実物のトランスの測定値ではない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 無負荷 V2 | 56.6 mV | 56.57 mV | 合う |
| 3.3 Ω V2 / I2 / P2 | 46.1 mV / 9.88 mA / 322 µW | 46.13 mV / 9.88 mA / 322 µW | 合う |
| 8 Ω | 51.8 mV / 4.58 mA / 167 µW | 51.76 mV / 4.58 mA / 167 µW | 合う |
| 33 Ω | 55.3 mV / 1.19 mA / 46.4 µW | 55.33 mV / 1.19 mA / 46.4 µW | 合う |
| 100 Ω | 56.2 mV / 0.397 mA / 15.8 µW | 56.15 mV / 0.397 mA / 15.8 µW | 合う |
| 330 Ω | 56.4 mV / 0.121 mA / 4.83 µW | 56.44 mV / 0.121 mA / 4.83 µW | 合う |
| η (33 Ω、算術 P2 / (P2 + Pc + Pi)) | 95.7 % | 46.4 / (46.4 + 1.04 + 1.05) = 95.7 % | 合う |

</details>

## 出典

自作。

参考: [変圧器 (Wikipedia)](https://ja.wikipedia.org/wiki/変圧器)、[Transformer (Wikipedia)](https://en.wikipedia.org/wiki/Transformer)
