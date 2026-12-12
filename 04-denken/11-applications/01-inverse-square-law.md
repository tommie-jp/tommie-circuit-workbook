---
book: denken
chapter: 11
id: 11-1
title: 照度の逆二乗則 — LED からの距離とフォトダイオードの電流
tier: 50
source: 自作
board: BB
---

# 11-1 照度の逆二乗則 — LED からの距離とフォトダイオードの電流

点光源とみなせる LED からの距離を 2 倍にすると、そこに届く光の強さ (照度) は
1/4 になる。フォトダイオードで光を電流に変え、距離を変えて確かめる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| E ∝ 1 / d² | 照度 E は光源からの距離 d の 2 乗に反比例する (逆二乗則) |
| Iph = E × (受光面の感度) | フォトダイオードの光電流は照度にほぼ比例する |
| Vout = Iph × R | 光電流を抵抗に通して電圧に変え、AD で読む |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/11-applications/circuit/01-inverse-square-law.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 LED とフォトダイオード
style:
  standard: jis
parts:
  B1: battery 1,1 1,5 4.5
  R1: resistor 1,1 3,1 240
  D1: led 3,1 3,5
  G1: ground 1,5
  V2: vsource 7,1 7,5 5
  D2: photodiode 9,1 7,1
  R2: resistor 9,1 9,5 100k
  M1: voltmeter 11,1 11,5 l=$\mathrm{CH1}$
wires:
  - 1,5 -- 3,5
  - 7,5 -- 9,5 -- 11,5
  - 9,1 -- 11,1
```

</details>

- 左側 (B1・R1・D1) が発光側。電池で赤色 LED (V_F ≈ 2.0 V) を一定の電流
  (4.5 V で約 10 mA) で光らせる
- 右側 (V2・D2・R2) が受光側。D2 (フォトダイオード) を逆方向にバイアスし、
  光電流を R2 (100 kΩ (キロオーム)) で電圧に変える。CH1 がその電圧
- D1 と D2 を一直線上に向かい合わせ、間の距離 d を変えて測る

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/11-applications/breadboard/01-inverse-square-law.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  BAT:
    type: device
    at: top
    label: 電池 4.5V
    pins: ["+", "-"]
  R1: resistor d3 d8 240
  D1: led/5mm b8(A) b10(K) i=10mA vf=2.0V
  SUP:
    type: device
    at: top
    label: AD Supplies 5V
    pins: ["+", "-"]
  D2: photodiode f20(A) e20(K)
  R2: resistor h20 h24 100k
  AD:
    type: device
    at: bottom
    label: Analog Discovery (Scope)
    pins: [1+, 1-]
wires:
  - BAT.+ -- a3 red
  - BAT.- -- a10 black
  - SUP.+ -- a20 red
  - SUP.- -- a24 black
  - e24 -- f24 black
  - AD.1+ -- j20 orange
  - AD.1- -- j24 black
```

</details>

- 左 (BAT・R1・D1) が発光側。電池 4.5 V を R1 (240 Ω) で電流を決めて LED を光らせる
- 右 (SUP・D2・R2) が受光側。AD の Supplies 5 V で D2 (フォトダイオード) を
  逆バイアスし、光電流を R2 (100 kΩ) で電圧に変える
- D1 と D2 をブレッドボードの外で向かい合わせに固定し、間の距離を変える (ブレッドボードには距離は描けない)
- CH1 (1+/1−) は R2 の両端にあてる

## 計器の設定

この題はオシロの図を付けない — 直流の量 (R2 の両端の電圧) だけを見る。テスターの読みで足りる。

| 計器 | 設定 |
| --- | --- |
| 電源 | LED 側は 5 V (単 3 電池 3 本の 4.5 V でも可。図は電池。5 V なら LED の電流は約 13 mA)。フォトダイオード側は AD の Supplies 5 V |
| Scope | CH1 = R2 の両端の電圧。Average を取ってから読む |

### オシロスコープと信号発生器

GND 基準の題で、測る所は図1 のまま。1+ → CH1 の先端を j20 (下のブロックの 20 列)、1− → グランドクリップを j24
(受光側の電源の −) に当てる ([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md))。
SUP (AD の Supplies 5 V) は安定化電源の 5 V に替え、電流制限は 10 mA にする
([0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)。光電流は数十 µA (マイクロアンペア) で、
10 mA に届くなら配線の誤り)。発光側の電池はそのまま。

- R2 (100 kΩ) は高い抵抗なので、プローブの入力抵抗が並列に効く。×1 (1 MΩ) だと読みは約 9 % 低く、
  ×10 (10 MΩ) なら約 1 % (計算値。AD の入力も 1 MΩ で同じ)。比を確かめる実験なので結論は変わらないが、
  ×10 で測るほうが表の値に近い

## 見るべき値

計算値。d = 5 cm のときの読みを基準にした相対値 (絶対値は LED の明るさと
フォトダイオードの感度で変わるので、比だけを確かめる)。

| 距離 d | 期待する CH1 | 5 cm との比 |
| --- | --- | --- |
| 5 cm | 2.00 V (基準) | 1 |
| 10 cm (2 倍) | 0.50 V | 1/4 |
| 20 cm (4 倍) | 0.125 V | 1/16 |

**距離を 2 倍にするたびに、読みは 1/4 になる。** LED は完全な点光源でも
完全な平行光でもないので、近い距離ほど逆二乗則からのずれが大きくなりやすい
(LED の指向性、フォトダイオードの受光面の大きさの影響)。d を LED の大きさより
十分大きく取ると式に近づく。

## LTspice での確かめ (対象外)

距離による光の強さの変化 (逆二乗則) は SPICE にない。回路の部分は算術で確かめた。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | 算術 | 判定 |
| --- | --- | --- | --- |
| LED の電流 | 約 10 mA | (4.5 V − 2.0 V) ÷ 240 Ω = 10.4 mA | 合う |
| 10 cm の読み | 0.50 V (1/4) | 2.00 × (5/10)² = 0.50 | 合う |
| 20 cm の読み | 0.125 V (1/16) | 2.00 × (5/20)² = 0.125 | 合う |
| 5 cm の光電流 | — | 2.00 V ÷ 100 kΩ = 20 µA | D2 の逆電圧は 5 − 2 = 3 V が残り、バイアスは足りる |

</details>

## 出典

自作。

参考: [逆二乗の法則 (Wikipedia)](https://ja.wikipedia.org/wiki/逆二乗の法則)、[照度 (Wikipedia)](https://ja.wikipedia.org/wiki/照度)
