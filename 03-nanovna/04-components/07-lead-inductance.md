---
book: nanovna
chapter: 4
id: 4-7
title: リード線 1 cm のインダクタンス
tier: 50
source: 自作
board: PF
device: H4
---

# 4-7 リード線 1 cm のインダクタンス

部品の値ではなく、**部品を挿すためのただの導線**にもインダクタンスがある。
3-1 のスルー治具の解説で触れた「太い銅線を入れる」実験をやり直し、直径
0.5 mm・長さ 1 cm の裸銅線 (部品のリード線と同じくらいの太さ) 自体の
インダクタンスを読む。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/circuit/07-lead-inductance.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 直列治具に 1 cm の裸銅線
parts:
  J1: sma 2,2 mirror CH0
  J2: sma 8,2 CH1
  G1: ground 2,3
  G2: ground 8,3
wires:
  - J1.1 -- 4,2
  - 4,2 -- 6,2
  - 6,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
notes:
  - text 5,2.7 center: "1 cm の裸銅線"
```

</details>

部品を置かず、ただの配線でつなぐ。

## 実体配線図

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/perfboard/07-lead-inductance.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
title: 図2 perfboard の直列治具を裸銅線でつなぐ
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
wires:
  - a10 -- f10
  - f10 -- i10 yellow
  - i10 -- x10
  - 09 -- y9 black
```

</details>

f10〜i10 (3 穴ぶん、2.54 mm 間隔で約 0.76 cm) を裸銅線でまたぐ。3-1 の R1 の
ピンの長さとほぼ同じで、**「部品を挿すと本当は何が増えるか」**を、部品そのものを
外して確かめる形。

直線の導線のインダクタンスは近似式 L ≈ (µ₀l (µ₀ (ミュー) は真空の透磁率) / 2π (π はパイ))(ln(2l/r) − 0.75) で見積もれる。
直径 0.5 mm (半径 0.25 mm)・長さ 1 cm の銅線では L ≈ 7 nH (ここでは切りのよい 1 cm で見積もる。
実際の 0.76 cm なら約 5 nH)。

## 掃引の設定

計器は VNA。この本の図は NanoVNA-H4 で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

| 項目 | 値 |
| --- | --- |
| 範囲 | 10 MHz〜1.5 GHz |
| 点数 | 301 |
| 校正 | SOLT。ケーブルの先 (治具の SMA) で Open / Short / Load / Thru |
| 表示 | S11 の X (Ω (オーム))。最後を短絡にして 1 端子の Z 測定にする |

見えるはずの画面 (理想のモデル)。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/vna/07-lead-inductance.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 10M-1500M 301
title: 図3 1 cm の裸銅線 (L ≈ 7 nH) の X は周波数に比例する
dut:
  - series L 7n
  - short
traces:
  - S11 x
markers:
  - 10M
  - 100M
  - 500M
  - 1G
notes:
  - text 100M 60Ω: ただの導線でも 1 GHz で 44 Ω
```

</details>

## 見るべき値

計算値。X = ωL (ω はオメガ)、R ≈ 0 (裸銅線の抵抗は無視できるほど小さい)。

| 周波数 | X |
| --- | --- |
| 10 MHz | 0.44 Ω |
| 100 MHz | 4.40 Ω |
| 500 MHz | 22.0 Ω |
| 1 GHz | 44.0 Ω |

分かること:

- **「ただの導線」でも、1 GHz では 44 Ω ものリアクタンスになる。** 3-1 で
  100 Ω の抵抗を挿したときに周波数を上げると値がずれていったのは、抵抗の
  ESL の前に、まずこのリード線ぶんのインダクタンスがある
- 部品を治具に挿すときの**リードは短いほど正しい値に近づく**。4-1〜4-6 で
  見積もった ESL の多くは、この裸銅線の値 (7 nH/cm) をリード長で比例させた
  ものに近い
- 逆に言えば、**この 7 nH/cm という数字さえ覚えておけば**、他の部品の ESL が
  リード線由来なのか部品自身の構造 (巻線や溝) 由来なのかの見当が付く

## LTspice での確かめ

`sim/07-lead-inductance.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。LTspice のコイルに付く既定の直列抵抗は 1 µΩ に固定)。
理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 図の読み値 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図3 | 10 MHz | X | 0.4 Ω | 0.44 Ω | 合う |
| 図3 | 100 MHz | X | 4.4 Ω | 4.4 Ω | 合う |
| 図3 | 500 MHz | X | 22.0 Ω | 22.0 Ω | 合う |
| 図3 | 1 GHz | X | 44.0 Ω | 44.0 Ω | 合う |

</details>

4 点すべて図の読み値と合う。

## 出典

自作。

参考: [Wikipedia「インダクタ」](https://ja.wikipedia.org/wiki/インダクタ)、[Wikipedia「インピーダンス」](https://ja.wikipedia.org/wiki/インピーダンス)
