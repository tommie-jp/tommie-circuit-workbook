---
book: circuits
chapter: 1
id: 1-9
title: ダイオードのクリッパとクランパ
tier: 100
board: BB
source: 自作
---

# 1-9 ダイオードのクリッパとクランパ

ダイオードは 1-4 で見たとおり、一方向 (順方向) にしか電流を流さない。シリコンの小信号
ダイオード (1N4148) は、流れている間に両端に約 0.7 V が残る (LED の V<sub>F</sub> にあたる値)。
この 2 つの性質だけで、交流の波形を**加工**できる。振幅の一部を削る**クリッパ**と、
波形全体を上下にずらす**クランパ**の 2 つを組む。クリッパは入力を守る保護回路に、
クランパはテレビの映像信号の直流の位置合わせなどに使われてきた。

## 回路図

クリッパ (振幅を ±0.7 V あたりで削る)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/circuit/09-diode-clipper-clamper-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 ダイオードクリッパ (W1 で入れ、CH2 と CH1 で比べる)
parts:
  W1: square 2,1 2,3 l=$\mathrm{W1}$
  G3: ground 2,3
  M2: voltmeter 4,1 4,3 l=$\mathrm{CH2}$
  G4: ground 4,3
  R1: resistor 4,1 6,1 1k
  D1: diode 7,1 7,3
  G1: ground 7,3
  D2: diode 9,3 9,1
  G2: ground 9,3
  OUT: port 11,1
  M1: voltmeter 13,1 13,3 l=$\mathrm{CH1}$
  G5: ground 13,3
wires:
  - 2,1 -- 4,1
  - 6,1 -- 7,1
  - 7,1 -- 9,1
  - 9,1 -- 11,1
  - 11,1 -- 13,1
style:
  grid: on
```

</details>

クランパ (波形全体を上へずらす)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/circuit/09-diode-clipper-clamper-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 ダイオードクランパ (W1 で入れ、CH2 と CH1 で比べる)
parts:
  W1: square 2,1 2,3 l=$\mathrm{W1}$
  G1: ground 2,3
  M2: voltmeter 4,1 4,3 l=$\mathrm{CH2}$
  G2: ground 4,3
  C1: capacitor 4,1 6,1 1u
  D3: diode 7,3 7,1
  G3: ground 7,3
  RL: resistor 9,1 9,3 100k
  G4: ground 9,3
  OUT: port 11,1
  M1: voltmeter 13,1 13,3 l=$\mathrm{CH1}$
  G5: ground 13,3
wires:
  - 2,1 -- 4,1
  - 6,1 -- 7,1
  - 7,1 -- 9,1
  - 9,1 -- 11,1
  - 11,1 -- 13,1
style:
  grid: on
```

</details>

## 実体配線図

Analog Discovery (AD) の W1 から ±5 V・1 kHz の方形波を入れ、CH2 (2+) で入力を、
CH1 (1+) で出力を見る (図3・図4)。1−・2−・GND は上の − レールへ。直流の電源は要らない。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/breadboard/09-diode-clipper-clamper-1.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図3 クリッパの実体配線図 (W1 と CH2 を入力へ、CH1 を出力へ)
board: half
parts:
  R1: resistor b3 b8 1k
  D1: diode a8 -t8 1N4148
  D2: diode -t11 a11 1N4148
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [2-, 2+, W1, GND, 1-, 1+]
wires:
  - AD.2- -- -t1 black
  - AD.2+ -- a2 orange
  - e2 -- e3 orange
  - AD.W1 -- a3 yellow
  - AD.GND -- -t5 black
  - e8 -- e11 blue
  - d11 -- d13 blue
  - AD.1- -- -t10 black
  - AD.1+ -- a13 blue
```

</details>

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/breadboard/09-diode-clipper-clamper-2.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図4 クランパの実体配線図 (W1 と CH2 を入力へ、CH1 を出力へ)
board: half
parts:
  C1: capacitor b3 b8 1uF
  D3: diode -t8 a8 1N4148
  RL: resistor a12 -t12 100k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [2-, 2+, W1, GND, 1-, 1+]
wires:
  - AD.2- -- -t1 black
  - AD.2+ -- a2 orange
  - e2 -- e3 orange
  - AD.W1 -- a3 yellow
  - AD.GND -- -t5 black
  - e8 -- e12 blue
  - d12 -- d14 blue
  - AD.1- -- -t10 black
  - AD.1+ -- a14 blue
```

</details>

## 動作

**クリッパ (図1)**: 入力に ±5 V の方形波を想定する。`D1` は出力が +0.7 V を
超えると導通し、それ以上は流させない。`D2` は逆向きに入れてあるので、
出力が −0.7 V を下回ると導通する。

- 入力が +5 V のとき: `D1` が導通し、出力は **+0.7 V** に頭打ち (計算値)
- 入力が −5 V のとき: `D2` が導通し、出力は **−0.7 V** に頭打ち (計算値)
- 入力が −0.7 V 〜 +0.7 V の間: どちらのダイオードも導通せず、出力は
  **入力そのまま**

**クランパ (図2)**: 入力に ±5 V の方形波 (1 kHz) を想定する。`D3` は
出力が約 −0.5 V (流れる電流が数十 µA (マイクロアンペア) と小さく、V<sub>F</sub> は 0.7 V より低い) を下回ろうとすると導通し、それより下がらないように押さえる。
`C1` は交流を素通りさせつつ、`D3` が導通するたびにこの下限を保つ
ように充電される。

- 入力の最小 (−5 V) のときに出力が −0.5 V になるよう、`C1` は約
  **4.5 V** (= −0.5 − (−5)) に充電される (計算値。LTspice でも 4.5 V)
- 出力 = 入力 + 4.5 V のオフセットがかかるので、入力の最大 (+5 V) では出力は
  +5 + 4.5 = **+9.5 V** まで持ち上がる (計算値)。**波形の形は変えず、
  全体を +4.5 V だけ底上げする**のがクランパ
- `RL` (100 kΩ (キロオーム)) と `C1` (1 µF) の時定数 = 100 ms。1 kHz の半周期 (0.5 ms) は
  この 0.5% ほどなので、`D3` が導通していない間の電圧の垂れ下がりはごく
  わずか (計算値)

クリッパは**振幅を削り**、クランパは**振幅を保ったまま底上げする** —
似た部品構成でも働きがまったく違う。

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| R1 | 抵抗 (1/4 W) | 1 kΩ |
| D1, D2, D3 | 小信号ダイオード | 1N4148 |
| C1 | フィルムコンデンサ | 1 µF |
| RL | 抵抗 (1/4 W) | 100 kΩ |

## 見るべき値

W1 (か信号発生器) で ±5 V、1 kHz の方形波を入れ、オシロスコープの CH2 に入力、CH1 に出力をつないで
比べる (図5・図6)。結合は DC にする (AD3 本体の入力は DC 結合だけなので、そのままでよい)。汎用のオシロで AC 結合 (直流分を切って見る) にすると、クランパが
持ち上げた直流の分が消えて、入力と同じ高さに見えてしまう。

| 測る所 | 期待する値 (計算値) | 分かること |
| --- | --- | --- |
| 図1、入力 (CH2) の最大・最小 | +5 V・−5 V | 入力は ±5 V の方形波 |
| 図1、入力 +5 V のときの出力 (CH1) | 約 +0.7 V | D1 がクリップしている |
| 図1、入力 −5 V のときの出力 (CH1) | 約 −0.7 V | D2 がクリップしている |
| 図2、出力の最小値 (CH1、DC 結合で見る) | 約 −0.5 V | D3 が下限をクランプしている |
| 図2、出力の最大値 (CH1、DC 結合で見る) | 約 +9.5 V | 波形全体が +4.5 V 底上げされている |
| 図2、出力の振幅 (最大 − 最小) | 約 10 V (入力と同じ) | クランパは振幅を変えない (クリッパとの違い) |

## オシロで見る

CH1 (出力) と CH2 (入力) を同じ 2 V/div で重ねる (DC 結合)。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/scope/09-diode-clipper-clamper-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図5 クリッパの出力 (CH1) と入力 (CH2) — 出力は ±0.7 V で頭打ち
time: 200us/div
trigger: ch2 rising 0V
ch1: {wave: square 1kHz 5V | clip -0.7V 0.7V, range: 2V/div}
ch2: {wave: square 1kHz 5V, range: 2V/div}
measure: [vmax, vmin, vpp, freq]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/scope/09-diode-clipper-clamper-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図6 クランパの出力 (CH1) と入力 (CH2) — 形はそのまま +4.5 V 持ち上がる
time: 200us/div
trigger: ch2 rising 0V
ch1: {wave: square 1kHz 5V | offset 4.5V, range: 2V/div, position: -1div}
ch2: {wave: square 1kHz 5V, range: 2V/div, position: -1div}
measure: [vmax, vmin, vpp, freq]
```

</details>

## LTspice での確かめ

`sim/09-diode-clipper-clamper.cir` で、±5 V・1 kHz の方形波を図1・図2 に入れて定常状態の最大・最小を読んだ。ダイオードは 1N4148 の代用モデル (`09-rf/sim/agc.cir` の D4148。実測ではない)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| クリッパの出力 (最大・最小) | 約 +0.7 V・約 −0.7 V | +0.65 V・−0.65 V | 合う |
| クランパの出力の最小 | 約 −0.5 V | −0.50 V | 合う |
| クランパの出力の最大 | 約 +9.5 V | +9.57 V | 合う |
| クランパの振幅 | 約 10 V | 10.07 V | 合う |

</details>

クランパの下限は、1-1 の LED のように「0.7 V 残る」と見ると −0.7 V になるが、D3 に流れる電流は 100 kΩ の負荷を補う数十 µA しかなく、V<sub>F</sub> が低い (約 0.5 V)。
本文と図6 は最初 0.7 V の見積りで書いてあったのを、この結果に合わせて −0.5 V・+9.5 V (持ち上げ 4.5 V) に直した。

## 出典

自作。

参考: [クリッパー (Wikipedia)](https://ja.wikipedia.org/wiki/クリッパー)、[Clamper (electronics) (Wikipedia)](https://en.wikipedia.org/wiki/Clamper_(electronics))、[1N4148 データシート (Vishay, 81857)](https://www.vishay.com/docs/81857/1n4148.pdf)
