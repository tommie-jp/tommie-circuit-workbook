---
book: denken
chapter: 1
id: 1-17
title: 対称な回路 — 立方体に組んだ抵抗 12 本の合成抵抗
tier: 200
source: 自作
board: PF
---

# 1-17 対称な回路 — 立方体に組んだ抵抗 12 本の合成抵抗

同じ抵抗 R を立方体の 12 本の辺に置き、2 つの頂点の間の合成抵抗を求める。直列と並列の組み合わせには
ならないので、1-2 の手順では解けない。ところが**形の対称**を使うと、どの頂点が同じ電位になるかが
先に分かり、**同じ電位の頂点どうしの間には電流が流れない** (つないでも外しても変わらない) ので、
同じ電位の頂点を 1 つにまとめて直列・並列に直せる。

この題では、1.2 kΩ (キロオーム) の抵抗 12 本をユニバーサル基板に平らに組み、体対角線・面対角線・辺の
3 通りの合成抵抗と、5 V を掛けたときの頂点の電圧を測る。同じ電位になるはずの 2 つの頂点を線で短絡しても、
合成抵抗が変わらないことも確かめる。

見るのは時間で変わらない直流の電圧と抵抗なので、オシロの図は付けない。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| R<sub>AG</sub> = R/3 + R/6 + R/3 = 5R/6 | 体対角線。A から 3 本に分かれ、6 本を通り、3 本で G に集まる |
| R<sub>AC</sub> = 3R/4 | 面対角線。B と D、F と H がそれぞれ同じ電位 |
| R<sub>AB</sub> = 7R/12 | 辺。D と E、C と F がそれぞれ同じ電位 |
| 同じ電位の 2 点の間の電流 = 0 | 対称で同じ電位と分かった 2 点は、つないでも外しても回路は変わらない |

R = 1.2 kΩ にすると、5R/6 = 1000 Ω、3R/4 = 900 Ω、7R/12 = 700 Ω (オーム) と、きりのよい値になる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/01-dc-circuits/circuit/17-cube-resistors.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 抵抗 12 本の立方体 (平らに描いた形)
style:
  standard: jis
  pitch: 1.2
parts:
  R1: resistor 2,2 11,2 1.2k
  R2: resistor 11,2 11,11 1.2k
  R3: resistor 2,11 11,11 1.2k
  R4: resistor 2,2 2,11 1.2k
  R5: resistor 5,5 8,5 1.2k
  R6: resistor 8,5 8,8 1.2k
  R7: resistor 5,8 8,8 1.2k
  R8: resistor 5,5 5,8 1.2k
  R9: resistor 2,2 5,5 1.2k
  R10: resistor 11,2 8,5 1.2k
  R11: resistor 11,11 8,8 1.2k
  R12: resistor 2,11 5,8 1.2k
notes:
  - text 1.5,1.5: A
  - text 11.5,1.5: B
  - text 11.5,11.5: C
  - text 1.5,11.5: D
  - text 5.5,5.5: E
  - text 7.5,5.5: F
  - text 7.5,7.5: G
  - text 5.5,7.5: H
```

</details>

- 立方体を真上から覗いた形 (外の四角が手前の面、内の四角が奥の面)。斜めの R9〜R12 が奥行きの辺
- 体対角線は A-G (手前の左上と奥の右下)、面対角線は A-C (手前の面の対角)、辺は A-B
- 3 つの頂点 (B・D・E) は A から 1 本、3 つの頂点 (C・F・H) は A から 2 本、G は 3 本の辺の先にある

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| R1〜R12 | 金属皮膜抵抗 (1/4 W、誤差 ±1 %) | 1.2 kΩ を 12 本。誤差 ±5 % の炭素皮膜でも組めるが、対称が崩れて同じ電位のはずの頂点に数十 mV の差が出る |
| — | ユニバーサル基板 | 5×7 cm のパッド付き (24 列 × 18 行、1.6 mm の FR-4) |
| — | 電源 | 5 V (AD3 の Supplies の V+)。最大でも 7.1 mA (辺 A-B に掛けたとき) |

1 本の抵抗の電力は最大でも 5 V × 4.17 mA = 20.8 mW (辺 A-B に 5 V を掛けたときの R1。A-B に直に掛かる) で、1/4 W の定格に十分な余裕がある。

## 実体配線図

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/01-dc-circuits/perfboard/17-cube-resistors.svg)

<details><summary>図の元 (perf フェンス)</summary>

```perf
# ユニバーサル基板の実体配線図 (tommie-fence の perf フェンス)
title: 図2 ユニバーサル基板に平らに組む (部品面から見た図。黄色の丸は AD3 を挟む所)
board:
  size: 7x5cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
parts:
  R1: resistor j18 o18 1.2k
  R2: resistor w12 w7 1.2k
  R3: resistor j1 o1 1.2k
  R4: resistor b12 b7 1.2k
  R5: resistor k12 o12 1.2k
  R6: resistor q12 q7 1.2k
  R7: resistor k7 o7 1.2k
  R8: resistor h12 h7 1.2k
  R9: resistor d17 g17 1.2k
  R10: resistor r17 u17 1.2k
  R11: resistor r2 u2 1.2k
  R12: resistor d2 g2 1.2k
wires:
  - b17 -- b18 white
  - b18 -- j18 white
  - o18 -- w18 white
  - w18 -- w17 white
  - w17 -- w12 white
  - w7 -- w2 white
  - b2 -- b1 white
  - b1 -- j1 white
  - o1 -- w1 white
  - w1 -- w2 white
  - b17 -- b12 white
  - b7 -- b2 white
  - h12 -- k12 orange
  - o12 -- q12 orange
  - h7 -- k7 orange
  - o7 -- q7 orange
  - b17 -- d17 yellow
  - g17 -- h17 yellow
  - h17 -- h12 yellow
  - w17 -- u17 yellow
  - r17 -- q17 yellow
  - q17 -- q12 yellow
  - w2 -- u2 yellow
  - r2 -- q2 yellow
  - q2 -- q7 yellow
  - b2 -- d2 yellow
  - g2 -- h2 yellow
  - h2 -- h7 yellow
notes:
  - mark b17 yellow
  - mark q7 yellow
  - text c15 red large bold: A V+
  - text r6 red large bold: G GND
  - parts
style:
  back: on
```

</details>

- 図1 と同じ形に並べた。頂点は A = B17、B = W17、C = W2、D = B2 (外の四角)、E = H12、F = Q12、G = Q7、H = H7 (内の四角)
- 白い線が手前の面の辺 (R1〜R4) への線、橙が奥の面の辺 (R5〜R8)、黄色が奥行きの辺 (R9〜R12) への線
- 黄色の丸 (A と G) が体対角線を測るときに AD3 の V+ と GND を挟む所。面対角線は A と C (W2)、辺は A と B (W17) に挟み替える
- 頂点の電圧は Scope の 1+ を各頂点の穴に当てて読む (1− は GND を挟んだ頂点)

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| テスター | 抵抗レンジ。A-G・A-C・A-B の合成抵抗を、電源をつながずに測る |
| Supplies | V+ = 5 V を A に、GND を測る相手の頂点に。Enable してから Master Enable を入れる |
| Scope | CH1 の 1+ を各頂点に当て、1− は GND。DC、1 V/div、Average を読む |

電流は、Supplies の電圧 5 V を合成抵抗で割るか、テスターの電流レンジを V+ の線に直列に入れて読む。

## 見るべき値

計算値 (R = 1.2 kΩ、5 V)。

| 掛ける所 | 合成抵抗 (テスター) | 電流 (5 V のとき) | 頂点の電圧 (CH1) |
| --- | --- | --- | --- |
| 体対角線 A-G | 1000 Ω (5R/6) | 5.00 mA | B・D・E = 3.00 V、C・F・H = 2.00 V |
| 面対角線 A-C | 900 Ω (3R/4) | 5.56 mA | E = 3.33 V、B・D・F・H = 2.50 V、G = 1.67 V |
| 辺 A-B | 700 Ω (7R/12) | 7.14 mA | D・E = 3.21 V、H = 2.86 V、G = 2.14 V、C・F = 1.79 V |

体対角線の解き方: A から出る 3 本 (R1・R4・R9) は対称なので電流が 5.00 / 3 = 1.67 mA ずつに分かれ、
B・D・E は同じ 5 V − 1.67 mA × 1.2 kΩ = 3.00 V。同じく G に入る 3 本の手前の C・F・H は同じ 2.00 V。
中の 6 本には 1.67 / 2 = 0.83 mA ずつ流れて 1.00 V を受け持つ。合わせて 2 V + 1 V + 2 V = 5 V で、
抵抗にすると R/3 + R/6 + R/3 = 400 + 200 + 400 = 1000 Ω。

分かること:

- **同じ電位の頂点どうしを線で短絡しても、合成抵抗は変わらない。** 体対角線の測定で B と D をみの虫クリップの線でつないでも、
  テスターの読みは 1000 Ω のまま (B と D の間に電流が流れないから)。違う電位の B と C を短絡すると、合成抵抗は下がる
- 面対角線では、A と C の真ん中の B・D・F・H が全部 2.50 V。対称な回路では、**掛けた 2 点から見て同じ位置にある点は同じ電位**
- 辺 A-B は、B へ直に行く R1 と、遠回りの道が並列になるので 1.2 kΩ より小さい (700 Ω)。遠回りの道だけなら 7R/5 = 1680 Ω
  (1.2 kΩ と並列にして 700 Ω)
- 抵抗の誤差が ±1 % でも、同じ電位のはずの頂点に 10 mV ほどの差が出る (目安)。差が 0.1 V を超えるなら、抵抗の挿し間違いか半田の付け忘れを疑う

## LTspice での確かめ

`sim/17-cube.cir` で、図1 の 12 本に 5 V を体対角線 A-G・面対角線 A-C・辺 A-B の 3 通りに掛けて直流で解いた。電源は理想。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| A-G の合成抵抗・電流 | 1000 Ω・5.00 mA | 1000.0 Ω・5.000 mA | 合う |
| A-G の B・D・E / C・F・H の電圧 | 3.00 V / 2.00 V | 3.000 V・3.000 V・3.000 V / 2.000 V・2.000 V・2.000 V | 合う |
| A-C の合成抵抗・電流 | 900 Ω・5.56 mA | 900.0 Ω・5.556 mA | 合う |
| A-C の E / B・D・F・H / G の電圧 | 3.33 V / 2.50 V / 1.67 V | 3.333 V / 2.500 V (4 点とも) / 1.667 V | 合う |
| A-B の合成抵抗・電流 | 700 Ω・7.14 mA | 700.0 Ω・7.143 mA | 合う |
| A-B の D・E / H / G / C・F の電圧 | 3.21 V / 2.86 V / 2.14 V / 1.79 V | 3.214 V / 2.857 V / 2.143 V / 1.786 V | 合う |

</details>

## 出典

自作。

参考: [Resistance distance (Wikipedia)](https://en.wikipedia.org/wiki/Resistance_distance)
