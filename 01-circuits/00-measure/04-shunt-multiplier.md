---
book: circuits
chapter: 0
id: 0-4
title: 自作テスター — 分流器と倍率器
tier: 100
board: BB
source: 自作
era: 古
---

# 0-4 自作テスター — 分流器と倍率器

市販のテスターの中身は、**検流計 (ガルバノメータ)** に抵抗を 1 本足しただけの
ことが多い。検流計は「決まった小さな電流 (フルスケール電流) で針が振り切れる」
だけの部品で、これに**分流器 (シャント)** を並列に足すと電流計に、
**倍率器 (マルチプライヤ)** を直列に足すと電圧計になる。0-1 で使った理想の
電流計・電圧計の中身を、実際に計算して組んでみる。計器の内部抵抗が測る値をどう変えるかを知っておくと、
後の章でテスターやオシロの読みを疑うときの手がかりになる。

検流計は、フルスケール電流 I<sub>g</sub> = 1 mA、内部抵抗 R<sub>g</sub> = 100 Ω (オーム) の
ものを使う (昔の安いテスターによくあった値)。

## 回路図

分流器で 10 mA レンジの電流計を作り、5 V・510 Ω の回路に割り込ませて電流を測る。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/00-measure/circuit/04-shunt-multiplier-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 分流器で作った電流計
parts:
  V1: vsource 2,2 2,4 5
  R1: resistor 2,2 4,2 510
  GA: galvanometer 4,2 4,4
  RS: resistor 6,2 6,4 11
  G1: ground 4,4
wires:
  - 4,2 -- 6,2
  - 2,4 -- 4,4 -- 6,4
style:
  grid: on
  pitch: 1.2
```

</details>

10 mA レンジに必要な分流器の値は **R<sub>s</sub> = I<sub>g</sub>R<sub>g</sub> / (I<sub>max</sub> − I<sub>g</sub>)
= (1 mA × 100 Ω) / 9 mA ≈ 11.1 Ω**。抵抗は決まった値の並び (**E 系列**) で売られている。
E24 系列は 1 桁を 24 段に分けた並び (1.0・1.1・1.2・1.3・1.5 …) で、E12 系列はその 1 つおき
(1.0・1.2・1.5 …)。この本は抵抗を E24 から選ぶ。E24 系列の 11 Ω (1/4 W で十分) にすると、
実際のフルスケールは I<sub>g</sub> + I<sub>g</sub>R<sub>g</sub>/R<sub>s</sub> = 1 mA + (1 mA×100 Ω)/11 Ω
≈ 1 mA + 9.09 mA = **10.1 mA** (計算値。レンジの表示は「10 mA」のままでよい。
この値は電源電圧によらない)。

- 電流計の内部抵抗: R<sub>g</sub>∥R<sub>s</sub> = (100×11)/(111) ≈ **9.91 Ω**
- `R1` (510 Ω) の消費電力: 約 (9.62 mA)² × 510 Ω ≈ **0.047 W**。1/4 W 抵抗の
  定格 (0.25 W) の 19% ほどで、普通の 1/4 W 抵抗のまま余裕を持って収まる
- 試験回路 (5 V、R1 = 510 Ω) に割り込ませたときの電流:
  I = 5 V / (510 + 9.91) ≈ **9.62 mA**。メーターなしの理想値 5 V/510 Ω ≈ 9.80 mA
  よりわずかに少ない。電流計の内部抵抗が回路に足された分だけ、電流が減るためだ。
  電流計の両端で落ちる電圧 (9.62 mA × 9.91 Ω ≈ 95 mV) を**バーデン電圧**と呼ぶ
- 針の振れ: 9.62 / 10.1 ≈ **95 %** (ほぼフルスケール)

電流計は理想 (0 Ω) には遠くても、測る抵抗 (510 Ω) に対して内部抵抗 (約 9.9 Ω) が
十分小さいので、測定への影響はわずか (約 2%) で済む。

次に、倍率器で 5 V レンジの電圧計を作り、0-1 と同じ 5 V・10 kΩ+10 kΩ の分圧回路の
R2 の両端を測る (図2)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/00-measure/circuit/04-shunt-multiplier-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 倍率器で作った電圧計 (0-1 と同じ分圧回路に当てる)
parts:
  V1: vsource 2,2 2,5 5
  G1: ground 2,5
  R1: resistor 4,2 6,2 10k
  R2: resistor 6,2 9,2 10k
  GA: galvanometer 6,4 7.5,4
  RV: resistor 7.5,4 9,4 4.7k
wires:
  - 2,2 -- 4,2
  - 6,2 -- 6,4
  - 9,2 -- 9,4 -- 9,5
  - 2,5 -- 9,5
style:
  grid: on
  pitch: 1.2
```

</details>

5 V レンジに必要な倍率器の値は **R<sub>v</sub> = V<sub>max</sub>/I<sub>g</sub> − R<sub>g</sub>
= 5 V/1 mA − 100 Ω = 4900 Ω**。近い 4.7 kΩ (E12 系列にもある値) にすると、実際の
フルスケールは I<sub>g</sub> × (R<sub>v</sub> + R<sub>g</sub>) = 1 mA × 4.8 kΩ = **4.8 V**
(計算値。「5 V」の表示よりわずかに小さいが、測る電圧が 5 V 以下ならレンジ
内に収まる)。

この電圧計の内部抵抗は R<sub>v</sub> + R<sub>g</sub> = **4.8 kΩ**。0-1 では理想の
電圧計 (無限大の抵抗) を使ったので R2 の両端は計算どおり 2.5 V になったが、
この自作電圧計は R2 (10 kΩ) より低い内部抵抗しか持たないため、当てると
**測定対象そのものを大きく変えてしまう**。

- R2 と電圧計 (4.8 kΩ) の並列: R2∥R<sub>meter</sub> = (10k×4.8k)/14.8k ≈ **3.24 kΩ**
- 回路の全抵抗: R1 + 3.24k ≈ **13.2 kΩ**、電流: 5 V / 13.2 kΩ ≈ **0.378 mA**
- 電圧計が示す値: 0.378 mA × 3.24 kΩ ≈ **1.22 V** (針の振れは 1.22/4.8 ≈ 26%)

0-1 の真値 2.5 V に対して半分以下に低く出る。計器をつないだせいで測る値そのものが
変わることを**負荷効果**と呼ぶ。この自作テスターの感度は 1/I<sub>g</sub> = 1000 Ω/V で、
レンジの内部抵抗は 1000 Ω/V × フルスケールしかない。フルスケールの低いレンジほど
内部抵抗が小さく、測る回路の抵抗に比べて小さいと、**読みが大きくずれる**。
今どきのデジタルテスター (入力抵抗が数MΩ〜) は分圧回路をほとんど乱さないので、
この自作テスターのような大きな誤差は出ない。

## 実体配線図

検流計 `GA` はブレッドボードに挿せる部品ではないので、ブレッドボードの外の箱で描き、2 本の線でブレッドボードにつなぐ。
5 V の電源は Analog Discovery 3 (AD3) の Supplies の V+ (WaveForms で 5 V にして出力を入れる)。
図3・図4 とも電流は 10 mA 以下で、ブレッドボードの範囲 (1 穴 200 mA、ブレッドボード全体 500 mA) と AD3 の電源 (USB 給電の目安は 2 レールで 1 W、5 V で 200 mA) に収まる。

図3 は図1 の電流計。`R1` の下端 (列 10) に `RS` の上端と `GA` の + を、`RS` の下端 (列 14) に `GA` の − を同じ列で集めて、並列にする。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/00-measure/breadboard/04-shunt-multiplier-1.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図3 分流器 RS と検流計 GA を並列にして、R1 に直列に入れる
board: half
parts:
  R1: resistor b5 b10 510
  RS: resistor c10 c14 11
  GA:
    type: device
    at: bottom
    label: 検流計 GA (1 mA・100 Ω)
    pins: ["+", "-"]
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - +t5 -- a5 red
  - a14 -- -t14 black
  - GA.+ -- d10 orange
  - GA.- -- d14 gray
```

</details>

図4 は図2 の電圧計。0-1 と同じ分圧回路 (`R1`・`R2`) の `R2` の両端 (列 10 と列 15) に、
`GA` と倍率器 `RV` の直列を渡す。`GA` の + を列 10、`GA` の − を列 12 に当て、`RV` を列 12 から列 15 へ挿す。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/00-measure/breadboard/04-shunt-multiplier-2.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図4 R2 の両端に、検流計 GA と倍率器 RV の直列を当てる
board: half
parts:
  R1: resistor b5 b10 10k
  R2: resistor c10 c15 10k
  RV: resistor e12 e15 4.7k
  GA:
    type: device
    at: bottom
    label: 検流計 GA (1 mA・100 Ω)
    pins: ["+", "-"]
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - +t5 -- a5 red
  - a15 -- -t15 black
  - GA.+ -- d10 orange
  - GA.- -- d12 gray
```

</details>

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| GA | 検流計 (I<sub>g</sub> = 1 mA、R<sub>g</sub> = 100 Ω) | — |
| RS | 分流器 (電流計用) | 11 Ω |
| RV | 倍率器 (電圧計用) | 4.7 kΩ |
| R1 (図1) | 抵抗 (1/4 W) | 510 Ω |
| R1, R2 (図2) | 抵抗 (1/4 W) | 10 kΩ |
| — | 電源 | Analog Discovery 3 の V+ (5 V) |

## 計器の設定

この題の計器は、自作の検流計テスターと、電源の AD3 (Supplies) だけ。
オシロの図は付けない。電流も電圧も時間で変わらない直流の値で、検流計の針の振れ (または手持ちのテスターの読み) で足りるため。
手持ちのテスターは、図3 では `GA` の代わりに mA レンジで、図4 では `GA` と `RV` の直列の代わりに DC V レンジで当てて、読みを比べる。

## 見るべき値

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| 図1 の電流 (自作電流計の読み) | 約 9.6 mA (フルスケール 10.1 mA の 95%) | 分流器の計算どおり。理想値 9.8 mA との差は約 2% |
| 図1 の GA・RS それぞれの電流 | GA ≈ 0.95 mA、RS ≈ 8.7 mA (計算値) | 検流計の 8〜9 倍の電流を分流器が肩代わりしている |
| 図2 の電圧計の読み | 約 1.2 V | 0-1 の真値 2.5 V より大きく低い (負荷効果、計算値) |
| 図2 で RV を 100 kΩ に替えたとき | 約 2.4 V (計算値、内部抵抗 100.1 kΩ) | 内部抵抗が測定対象より十分大きくなり、真値 2.5 V に近づく |

## LTspice での確かめ

`sim/04-shunt-multiplier.cir` で図1・図2 を解いた。検流計は R<sub>g</sub> = 100 Ω の抵抗で表した (理想の針)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 図1 の電流 (R1 を通る) | 約 9.62 mA | 9.62 mA | 合う |
| 図1 の GA の電流 | ≈ 0.95 mA | 0.953 mA | 合う |
| 図1 の RS の電流 | ≈ 8.7 mA | 8.66 mA | 合う |
| 図2 の電圧計の読み (RV = 4.7 kΩ) | 約 1.2 V | 1.22 V | 合う |
| 図2 で RV を 100 kΩ にしたとき | 約 2.4 V | 2.38 V | 合う |

</details>

## 出典

自作。

参考: [分流器 (Wikipedia)](https://ja.wikipedia.org/wiki/分流器)、[倍率器 (Wikipedia)](https://ja.wikipedia.org/wiki/倍率器)、[Lessons in Electric Circuits Vol. I 第 8 章 DC metering circuits](https://www.ibiblio.org/kuphaldt/electricCircuits/DC/DC_8.html)
