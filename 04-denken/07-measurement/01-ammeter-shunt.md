---
book: denken
chapter: 7
id: 7-1
title: 分流器 — 電流計の測定範囲を広げる
tier: 50
source: 自作
board: BB
---

# 7-1 分流器 — 電流計の測定範囲を広げる

検流計 (ガルバノメータ) は流せる電流がとても小さい。もっと大きい電流を測るには、
**分流器** (低い抵抗) を並列に入れて、大部分の電流を分流器に逃がす。実験用の
本物の検流計は手元に無いので、抵抗 r_g (100 Ω (オーム)) を検流計の内部抵抗のモデルとして使い、
その両端の電圧を AD で読んで電流に換算する。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| R_s = r_g / (n − 1) | 測定範囲を n 倍にするための分流器の抵抗 (r_g は検流計の内部抵抗) |
| I_s / I_g = r_g / R_s | 分流器と検流計を流れる電流の比 (抵抗の逆比) |
| I = I_g + I_s | 全電流は検流計と分流器の電流の和 |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/07-measurement/circuit/01-ammeter-shunt-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 分流器
parts:
  V1: vsource 1,1 1,3 5
  Rt: resistor 1,1 5,1 1k i=Itot
  Rg: resistor 5,1 8,1 100 i=Ig
  G1: galvanometer 8,1 8,3
  Rs: resistor 5,1 5,3 50 i=Is
  G2: ground 1,3
wires:
  - 1,3 -- 5,3 -- 8,3
notes:
  - text 5.2,2.4 left small: (100 Ω を 2 本並列)
style:
  standard: jis
```

</details>

- Rg (100 Ω) が検流計の内部抵抗のモデル。実物の検流計の記号 (G1) は電流の道筋を
  示すためだけに置き、抵抗の値は Rg が持つ
- Rs (50 Ω) が分流器。Rg と並列に入れる。50 Ω は E24 に無いので、100 Ω を 2 本並列にして作る
  (ブレッドボードの Rs1・Rs2)
- Rt (1 kΩ) は回路の外側の抵抗 (負荷) の代わり。値そのものは分流の比に関係しない

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/07-measurement/breadboard/01-ammeter-shunt.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  Rt: resistor c3 c8 1k
  Rg: resistor c15 c19 100
  Rs1: resistor g15 g19 100
  Rs2: resistor i15 i19 100
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, 1+, 1-, 2+, 2-]
wires:
  - AD.V+ -- +t5 red
  - +t3 -- a3 red
  - AD.GND -- -t7 black
  - AD.1+ -- a8 green
  - b8 -- b15 green
  - AD.1- -- -t11 black
  - AD.2+ -- +t13 red
  - AD.2- -- a15 blue
  - a19 -- -t19 black
  - e15 -- f15 green
  - e19 -- f19 black
```

</details>

- Rt (1 kΩ) の先で、Rg (100 Ω、検流計のモデル) と Rs (50 Ω、分流器) が並列になる。
  Rs は 100 Ω の 2 本 (Rs1・Rs2) を下のブロックに挿し、15 列 (緑) と 19 列 (黒、GND) の線で
  上のブロックの Rg と同じ列につなぐ
- CH1 (1+) は Rg (= Rs) の両端 (GND 基準)。CH2 は Rt の両端の差動 (全電流)

## 計器の設定

この題はオシロの図を付けない — 直流の量だけを見る。テスターの読みで足りる。

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V |
| Scope | CH1 = 並列部分の電圧 (GND 基準)、CH2 = Rt の両端 (差動、全電流) |

### オシロスコープと信号発生器

汎用の計器での読み替えは[回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md) と
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)。この題は直流なので信号発生器は使わない。

AD の CH2 は Rt の両端を差動で挟んでいる。汎用オシロのグランドクリップを Rt の下の端
(並列部分) に当てると、並列部分が GND に落ちる。Rt の電圧は 4.84 V と電源の 9 割を超えるので、
**回路はそのまま**、2 本の先端を Rt の両端に当てて CH2 − CH1 で引く (図3)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/07-measurement/circuit/01-ammeter-shunt-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図3 汎用オシロでの測り方
parts:
  V1: vsource 2,2 2,4 5
  M2: voltmeter 4,2 4,4 l=$\mathrm{CH2}$
  Rt: resistor 4,2 7,2 1k i=Itot
  M1: voltmeter 8,2 8,4 l=$\mathrm{CH1}$
  Rs: resistor 10,2 10,4 50 i=Is
  Rg: resistor 10,2 13,2 100 i=Ig
  G1: galvanometer 13,2 13,4
  G2: ground 2,4
wires:
  - 2,2 -- 4,2
  - 7,2 -- 8,2 -- 10,2
  - 2,4 -- 4,4 -- 8,4 -- 10,4 -- 13,4
notes:
  - text 10.2,3.4 left small: (100 Ω を 2 本並列)
style:
  standard: jis
```

</details>

| AD | 汎用の計器 |
| --- | --- |
| V+ = 5 V | 安定化電源 5 V、電流制限 10 mA (流れるのは 4.84 mA) |
| 1+ (8 列) / 1− (− レール) | CH1 の先端を 8 列、グランドクリップを − レール |
| 2+ (+ レール) / 2− (15 列) | CH2 の先端を + レール、グランドクリップを − レール。15 列の 2− の線は外す |
| Scope | 入力の結合は DC。Measure の Mean で読む。Rt の電圧は CH2 − CH1 (Math か、2 つの Mean の差) |

CH2 は Rt の電圧ではなく電源の電圧 (5.00 V、計算値) を読む。引いた 4.84 V は
振れの 9 割あるので、8 bit のオシロでも分解能に埋もれない。

## 見るべき値

計算値。Rg (100 Ω) と Rs (50 Ω) の並列 = 33.3 Ω。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| CH1 (並列部分の電圧) | 0.161 V | I_g = 0.161 V ÷ 100 Ω = 1.61 mA |
| CH2 (Rt の両端、全電流) | 4.84 V | I_total = 4.84 V ÷ 1 kΩ = 4.84 mA |
| I_s (= I_total − I_g) | 3.23 mA | 分流器を流れる電流 |
| I_s / I_g | 2.00 (= r_g / R_s = 100/50) | 抵抗の逆比どおりに分かれる |
| I_total / I_g (= n) | 3.00 | 分流器のおかげで測定範囲が 3 倍になる |

分かること:

- **分流器の抵抗が小さいほど、逃がせる電流の割合が増える。** R_s を半分 (25 Ω、100 Ω を 4 本並列)
  にすると n はさらに増える (n = 1 + r_g/R_s の関係)
- 実際の分流器は、検流計の個体ごとの r_g に合わせて精密な抵抗 (シャント抵抗)
  を使う。電流計の切り替えレンジは、この分流器を切り替えて作る

## LTspice での確かめ

`sim/01-ammeter-shunt.cir` で 5 V、Rt = 1 kΩ、Rg = 100 Ω、Rs = 50 Ω を直流で走らせた (理想の計器)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| CH1 / I_g | 0.161 V / 1.61 mA | 0.1613 V / 1.613 mA | 合う |
| CH2 / I_total | 4.84 V / 4.84 mA | 4.839 V / 4.839 mA | 合う |
| I_s | 3.23 mA | 3.226 mA | 合う |
| n = I_total / I_g | 3.00 | 3.00 | 合う |

</details>

## 出典

自作。

参考: [分流器 (Wikipedia)](https://ja.wikipedia.org/wiki/分流器)、[電流計 (Wikipedia)](https://ja.wikipedia.org/wiki/電流計)
