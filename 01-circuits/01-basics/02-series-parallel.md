---
book: circuits
chapter: 1
id: 1-2
title: 直列・並列と分圧
tier: 50
source: 自作
board: BB
reviewed: 2026-12-05
---

# 1-2 直列・並列と分圧

何本かの抵抗をまとめて 1 本と見たときの値を**合成抵抗**と呼ぶ。抵抗は**直列**
(一列につなぐ) なら足し算、**並列** (両端をそろえてつなぐ) なら逆数の足し算
(1/R = 1/R2 + 1/R3) で合成でき、並列の合成抵抗はどの 1 本より小さくなる。
直列の 1 本と並列の 2 本を組み合わせた回路で、計算した値と実測を突き合わせる。
電圧が抵抗の比で分かれる**分圧** (0-1) が、並列を含む回路でも成り立つことも確かめる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/circuit/02-series-parallel.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 直列 1 本と並列 2 本
parts:
  V1: vsource 1,1 1,3 5
  R1: resistor 1,1 3,1 1k
  R2: resistor 3,1 3,3 2k
  R3: resistor 5,1 5,3 2k
  G1: ground 1,3
wires:
  - 3,1 -- 5,1
  - 1,3 -- 3,3
  - 3,3 -- 5,3
style:
  grid: on
```

</details>

図1 の R2 と R3 (2 kΩ (キロオーム) ずつ) は並列で 1 kΩ になり、R1 (1 kΩ) と直列で合計 2 kΩ。
5 V は R1 と並列部分 (1 kΩ どうし) で半分ずつに分かれる。

- 合成抵抗: R2∥R3 = (2k×2k)/(2k+2k) = **1 kΩ**、全体 = R1 + 1k = **2 kΩ**
- 全体の電流: I = 5 V / 2 kΩ = **2.5 mA**
- R1 の両端: 2.5 mA × 1k = **2.5 V**
- 並列部分の両端: 2.5 mA × 1k = **2.5 V** (R1 の両端と偶然同じ値になる)
- R2, R3 それぞれの電流: 2.5 V / 2k = **1.25 mA** ずつ (合計で 2.5 mA)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/breadboard/02-series-parallel.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 直列 1 本と並列 2 本
# 上の赤いレール = +5V、青いレール = GND
board: half
parts:
  R1: resistor b5 b10 1k
  R2: resistor c10 c15 2k
  R3: resistor e10 e15 2k
  PS:
    type: device
    at: top
    label: Analog Discovery 3 (Supplies)
    pins: [V+, GND]
wires:
  - PS.V+ -- +t1 red
  - PS.GND -- -t2 black
  - +t5 -- a5 red
  - a15 -- -t15 black
```

</details>

5 V の電源は Analog Discovery 3 (AD3) の Supplies の V+ を使う (WaveForms で V+ を 5 V にして出力を入れる)。図2 の上の箱がそれで、V+ を上の + レール、GND を上の − レールへつなぐ。電流は全部で約 2.5 mA で、ブレッドボードの範囲と AD3 の電源 (USB 給電の目安は 2 レールで 1 W、5 V で 200 mA) に収まる。

図2 の `R2` と `R3` の上端はどちらも列 10 (上ブロック) なので、ジャンパ線なしで
`R1` の下端とつながる。下端も列 15 でつながっていて、そこから GND レールへ
1 本引くだけでよい。

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| R1 | 抵抗 (1/4 W) | 1 kΩ |
| R2, R3 | 抵抗 (1/4 W) | 2 kΩ |
| — | 電源 | Analog Discovery 3 の V+ (5 V) |

オシロスコープの図は付けない。この題は直流の電圧と電流だけを見るので、テスターの読み値で足りる (オシロは 0-3)。

## 見るべき値

電圧はテスターの直流電圧レンジで部品の両端に当てる。電流は、測る部品のピンを 1 本抜いて空いた列に挿し直し、
その列と元の列の間にテスターの電流レンジ (mA) を当てて、回路に割り込ませて測る (0-1)。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| R1 の両端 | 約 2.5 V | 計算値どおり |
| 並列部分 (R2∥R3) の両端 | 約 2.5 V | R1 の両端とほぼ同じ電圧になる (今回の値の組み合わせでは) |
| R2 単体、R3 単体を流れる電流 | 約 1.25 mA ずつ | 並列は電流が分かれる |
| 電源からの全電流 | 約 2.5 mA | 1.25 mA × 2 に一致する |

## LTspice での確かめ

`sim/02-series-parallel.cir` で図1 を直流で解いた。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| R1 の両端 | 2.5 V | 2.500 V | 合う |
| 並列部分の両端 | 2.5 V | 2.500 V | 合う |
| R2・R3 それぞれの電流 | 1.25 mA | 1.250 mA | 合う |
| 電源からの全電流 | 2.5 mA | 2.500 mA | 合う |

</details>

## 出典

自作。

参考: [分圧器 (Wikipedia)](https://ja.wikipedia.org/wiki/分圧器)、[Lessons in Electric Circuits Vol. I 第 5 章 Series-parallel combination circuits](https://www.ibiblio.org/kuphaldt/electricCircuits/DC/DC_5.html)
