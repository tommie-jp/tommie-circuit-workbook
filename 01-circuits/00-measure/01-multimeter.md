---
book: circuits
chapter: 0
id: 0-1
title: テスターで電圧・電流・抵抗を測る — 分圧回路を相手に
tier: 50
source: 自作
board: BB
reviewed: 2026-12-05
---

# 0-1 テスターで電圧・電流・抵抗を測る — 分圧回路を相手に

テスター (デジタルマルチメータ) は、つまみで**レンジ** (何を・どの範囲で測るか) を選び、
電圧・電流・抵抗を測る。この本の実験はほとんどがテスターで値を確かめるので、最初に
3 つの当て方を身につける。当て方はレンジごとに違う。電圧は測りたい部品の両端に**並列**に当て、
電流は回路を切って**直列**に割り込ませる。抵抗は電源を切ってから測る。
抵抗 2 本を直列にした**分圧回路** (電圧を抵抗の比で分ける回路) を相手に、この 3 つを 1 つずつ試す。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/00-measure/circuit/01-multimeter.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 分圧回路とテスターの当て方
parts:
  V1: vsource 2,2 2,4 5
  A1: ammeter 2,2 4,2
  R1: resistor 4,2 6,2 10k
  R2: resistor 6,2 8,2 10k
  V2: voltmeter 6,3 8,3
  G1: ground 2,4
  G2: ground 8,4
wires:
  - 8,2 -- 8,3 -- 8,4
  - 6,2 -- 6,3
style:
  grid: on
  pitch: 1.2
```

</details>

図1 の電流計 (`A1`) は電源と `R1` の間に割り込ませて直列に、電圧計 (`V2`) は
`R2` の両端に並列に当ててある。抵抗は R1 = R2 = 10 kΩ (キロオーム)、電源は 5 V。
直列なので電流はどこでも同じで、電圧は 2 つの抵抗で半分ずつに分かれる。
電流はオームの法則 (I = V / R) で求める。

- 電流: I = 5 V / (10k + 10k) = **0.25 mA**
- R2 の両端の電圧: 5 V × 10k/(10k+10k) = **2.5 V**

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/00-measure/breadboard/01-multimeter.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 分圧回路をテスターで当たる
# 上の赤いレール = +5V、青いレール = GND
board: half
parts:
  R1: resistor b5 b10 10k
  R2: resistor c10 c15 10k
  MULT:
    type: device
    at: bottom
    label: テスター (DCV)
    pins: ["+", COM]
  PS:
    type: device
    at: top
    label: Analog Discovery (Supplies)
    pins: [V+, GND]
wires:
  - PS.V+ -- +t1 red
  - PS.GND -- -t2 black
  - +t5 -- a5 red
  - a15 -- -t15 black
  - MULT.+ -- d10 orange
  - MULT.COM -- d15 gray
```

</details>

5 V の電源は Analog Discovery 3 (以下 AD) の Supplies の V+ を使う (WaveForms で V+ を 5 V にして出力を入れる)。
図2 の上の箱がそれで、V+ を上の + レール、GND を上の − レールにつなぐ。
この題の電流は 0.25 mA で、AD の電源 (USB 給電の目安は 2 レールで 1 W、5 V で 200 mA) に十分収まる。

ブレッドボードは、縦に並んだ 5 つの穴 (同じ列の a〜e) がブレッドボードの中でつながっている
(しくみは次の 0-2 で詳しく見る)。図2 の穴の番地は「行の英字 + 列の数字」で書いてある。

- `b10` と `c10` は同じ列 10 (上ブロック) なので、ジャンパ線を渡さなくても
  `R1` の下端と `R2` の上端はつながっている。同じ列の `d10` `d15` に
  テスターの線を挿せば、`R1` `R2` のピンと同じ穴を取り合わずに当てられる。
- テスターの赤 (+) を `R2` の上端と同じネット (`d10`)、黒 (COM) を下端の GND
  (`d15`) に当てて、`R2` の両端の電圧を読む。

電流を測るときは、`R1` の上端 (`b5`) につながる赤レールの線 (`a5`) を一度抜く。
抜いた線の先 (+5 V 側) にテスターの電流端子 (mA) の棒を、`a5` に COM の棒を当てて、
テスターを回路の一部にする。赤の棒は電圧のときと別の端子 (mA) に挿し替え、測り終えたら電圧の端子へ戻す (mA の端子のまま電圧を測ると、テスターが電源を短絡してヒューズが切れる)。
抵抗を測るときは電源を外し、`R1` と `R2` をブレッドボードから抜いてから 1 本ずつ
テスターの Ω レンジで当てる。

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| R1 | 抵抗 (1/4 W) | 10 kΩ |
| R2 | 抵抗 (1/4 W) | 10 kΩ |
| — | 電源 | Analog Discovery 3 の V+ (5 V) |
| — | テスター | デジタルマルチメータ (DC 電圧・DC mA・Ω) |

## 計器の設定

| 測定 | レンジ | 当て方 |
| --- | --- | --- |
| 電圧 (R2 の両端) | DC 20 V (オートレンジなら自動) | R2 に並列 |
| 電流 (回路の電流) | DC mA | 回路を切って直列 |
| 抵抗 (R1 単体、電源を外して) | 20 kΩ | 部品の両端 |

オシロスコープの図は付けない。この題は直流の電圧・電流・抵抗だけを見るので、テスターの読み値で足りる (オシロは 0-3)。

## 見るべき値

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| R2 の両端の電圧 | 約 2.5 V | 分圧の計算どおり (半分ずつ) |
| 回路の電流 | 約 0.25 mA | 電圧計を差し込んでも変わらない (電圧計の抵抗はとても大きい) |
| R1 単体の抵抗 (電源を外して) | 約 10 kΩ | 抵抗値の実測。R1 と R2 を直列にしたまま測ると約 20 kΩ |

## LTspice での確かめ

`sim/01-multimeter.cir` で図1 の分圧回路を解いた (電流計は 0 Ω、電圧計は理想)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 回路の電流 | 0.25 mA | 0.250 mA | 合う |
| R2 の両端の電圧 | 2.5 V | 2.50 V | 合う |

</details>

実機のテスターの内部抵抗の影響は 0-4 で扱う。

## 出典

自作。

参考: [テスター (Wikipedia)](https://ja.wikipedia.org/wiki/テスター)、[オームの法則 (Wikipedia)](https://ja.wikipedia.org/wiki/オームの法則)、[Lessons in Electric Circuits Vol. I 第 8 章 DC metering circuits](https://www.ibiblio.org/kuphaldt/electricCircuits/DC/DC_8.html)
