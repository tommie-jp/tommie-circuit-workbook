---
book: nanovna
chapter: 4
id: 4-24
title: ケーブルを部品として — 容量 / m とインダクタンス / m
tier: 200
source: 自作
board: —
device: H4
---

# 4-24 ケーブルを部品として — 容量 / m とインダクタンス / m

第 5 章では同軸ケーブルを**伝送線路**として測る。ここでは同じケーブルを、**波長よりずっと短いときの部品**として見る。
長さ l の同軸は、先を開放すると芯線と外皮の間の**コンデンサ** (C = C′·l)、先を短絡すると芯線と外皮が作る
1 回巻きの**コイル** (L = L′·l) に見える。C′ (1 m あたりの容量) と L′ (1 m あたりのインダクタンス) が分かれば、

- 特性インピーダンス Z₀ (ゼット・ゼロ) = √(L′ / C′)
- 伝わる速さ v = 1 / √(L′C′)、速度係数 vf = v / c

が出る。データシートの「静電容量 100 pF/m」の欄が、Z₀ と vf とどう結び付いているかを確かめる題である。

この題で使うモデルは、50 Ω (オーム)・vf 0.66 の損失の無い同軸 (3D-2V や RG-58 の類) 1 m。

| 量 | 式 | 値 (計算値) |
| --- | --- | --- |
| C′ | 1 / (Z₀ · vf · c) | 101.1 pF/m |
| L′ | Z₀ / (vf · c) | 252.7 nH/m |
| λ/4 (λ はラムダ) になる周波数 | vf · c / (4 l) | 49.47 MHz |

S パラメータを見る題なので、AD3 とオシロの図は使わない (vna の図にする)。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/circuit/24-cable-lc-per-meter.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 1 m のケーブルの先を開放・短絡し、CH0 から Z を測る
parts:
  J1: sma 2,2 mirror CH0
  TL1: tline 3,2 6,2 50 l=$\mathrm{TL}_1$
  S1: switch 7,2 7,4
  G1: ground 2,3
  G2: ground 7,4
wires:
  - J1.1 -- 3,2
  - 6,2 -- 7,2
  - J1.2 -- 2,3
notes:
  - text 4.5,2.7 center: 1 m・vf 0.66
```

</details>

- S1 は「先を開放 (開) か短絡 (閉) にする」ことを表す (5-10 と同じ描き方)。実物にスイッチは入れず、
  先の SMA に何も挿さない (開放) か、校正キットの Short を挿す (短絡)
- 両端に SMA (オス) の付いた 1 m の既製のケーブルを使い、CH0 のケーブルの先 (校正した面) に直に繋ぐ

この題は実体配線図を付けない — ケーブルを直に CH0 に繋ぐ題で、基板に載せる回路が無い。

## 部品

| 部品 | 値 | 理由・注意 |
| --- | --- | --- |
| TL1 | 50 Ω の同軸 1 m (3D-2V や RG-58 の類、両端 SMA) | 長さはコネクタの先から先まで巻尺で測っておく。vf 0.66 は充実 PE の目安 |
| 短絡 | 校正キットの Short | 開放は何も挿さない |

## 掃引の設定

計器は VNA。この本の図は NanoVNA-H4 で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。

| 項目 | 値 |
| --- | --- |
| 範囲 | 2 MHz〜22 MHz |
| 点数 | 201 (0.1 MHz おき) |
| 校正 | SOLT。CH0 のケーブルの先 (TL1 を挿す手前) で Open / Short / Load |
| 表示 | S11 の \|Z\| (対数の目盛) と Smith。X の符号 (開放は −、短絡は +) は Smith の読み値で見る |

読む周波数は **5 MHz**。λ/4 (49.47 MHz) の 1/10 で、ケーブルがまだ「部品」に見える。
もっと下げると、開放の \|X\| が 1 kΩ を超え (1 MHz で 1.6 kΩ)、短絡の X が 2 Ω を切って、
どちらも反射の測り方では読みにくくなる。20 MHz は「部品」の見方が崩れていくのを見る点。

先を開放 — 見えるはずの画面。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/vna/24-cable-lc-per-meter-1.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 2M-22M 201
title: 図2 先を開放 — 5 MHz で X = −312 Ω (101.9 pF に見える)
dut:
  - line 50 1m vf 0.66
  - open
traces:
  - S11 z
  - S11 smith
markers:
  - 5M
  - 20M
```

</details>

先を短絡 — 掃引とマーカーは図2 と同じ。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/vna/24-cable-lc-per-meter-2.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 2M-22M 201
title: 図3 先を短絡 — 5 MHz で X = +8.0 Ω (255 nH に見える)
dut:
  - line 50 1m vf 0.66
  - short
traces:
  - S11 z
  - S11 smith
markers:
  - 5M
  - 20M
```

</details>

## 見るべき値

計算値 (損失の無い理想の線路。R は 0 Ω)。読み値から C = −1 / (2πf (π はパイ) X)、L = X / (2πf) と読む。

| 周波数 | 開放の X | 見える C | 短絡の X | 見える L | √(L/C) | 1/√(LC) から出す vf |
| --- | --- | --- | --- | --- | --- | --- |
| 5 MHz | −312.3 Ω | 101.9 pF | +8.0 Ω | 254.9 nH | 50.0 Ω | 0.654 |
| 20 MHz | −67.8 Ω | 117.3 pF | +36.8 Ω | 293.2 nH | 50.0 Ω | 0.569 |

5 MHz の読みは、1 m あたり C′ = 101.9 pF/m・L′ = 254.9 nH/m。モデルの値 (101.1 pF/m・252.7 nH/m) から
**0.8% 大きく**出る。これは測り違いではなく、短い線路の式 Zoc = −jZ₀ cot βl (β はベータ、βl = 2πl/λ) を部品の
式 1/(jωC (ω はオメガ)) に置き換えたときのずれで、見える C は C′l × tan(βl)/βl ≈ C′l × (1 + (βl)²/3) になる。

分かること:

- **短いケーブルは、開放ならコンデンサ、短絡ならコイル。** 1 m の同軸を測定器の入力に繋ぐと、
  それだけで 100 pF を背負わせることになる (高い抵抗の回路を同軸で引き出すと周波数特性が落ちる理由)
- **√(L/C) はどの周波数でも 50.0 Ω。** 5-10 の √(Zoc·Zsc) と同じ式で、ずれ (tan と cot) が割り算で消える。
  Z₀ だけが欲しいなら周波数を選ばない
- **速さ (vf) のほうは周波数で崩れる。** 5 MHz で 0.654 (モデルの 0.66 から −1%)、20 MHz で 0.569 (−14%)。
  1% の確かさで「部品」と見てよいのは、ケーブルの長さが λ の 1/40 くらいまで
  (5 MHz で λ = 39.6 m、1 m はその 1/40)。vf をきちんと測るなら 5-2 の λ/4 の谷で読む
- データシートの静電容量の欄 (3D-2V なら 100 pF/m 前後) と Z₀・vf は独立ではない。
  C′ = 1 / (Z₀ · vf · c) で、50 Ω・vf 0.66 なら 101 pF/m、50 Ω・発泡 PE (vf 0.8 前後) なら 83 pF/m になる
- 実物の同軸は損失があり、短絡の R が 0 Ω にならない (5 MHz で 1 m なら 0.1 Ω の桁、目安)。
  X だけを読めば C と L は出る

## LTspice での確かめ

`sim/24-cable-lc-per-meter.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (損失の無い T 素子で 50 Ω・遅れ 5.054 ns、
50 Ω の電源で CH0 を駆動。CH0 から見た Z = 50·V(n0) / (Vs − V(n0)))。理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 図の読み値 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図2 | 5 MHz | R / \|X\| | 0.0 Ω / 312.3 Ω (Smith の読み値) | 0.0 Ω / 312.26 Ω | 合う |
| 図2 | 20 MHz | R / \|X\| | 0.0 Ω / 67.8 Ω | 0.0 Ω / 67.85 Ω | 合う |
| 図3 | 5 MHz | R / \|X\| | 0.0 Ω / 8.0 Ω | 0.0 Ω / 8.006 Ω | 合う |
| 図3 | 20 MHz | R / \|X\| | 0.0 Ω / 36.8 Ω | 0.0 Ω / 36.85 Ω | 合う |

</details>

4 点すべて図の読み値と合う。LTspice の .meas の出力では X の符号を確かめていないので、大きさで比べた
(符号は開放が −、短絡が + で、図の読み値と式のとおり)。

## 出典

自作。

参考: [Wikipedia「同軸ケーブル」](https://ja.wikipedia.org/wiki/同軸ケーブル)、[Wikipedia "Telegrapher's equations"](https://en.wikipedia.org/wiki/Telegrapher%27s_equations)
