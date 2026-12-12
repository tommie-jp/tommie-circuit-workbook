---
book: nanovna
chapter: 3
id: 3-4
title: 自作校正キット — Open / Short / Load (50 Ω) を perfboard で
tier: 50
source: 自作
board: PF
device: H4
---

# 3-4 自作校正キット — Open / Short / Load (50 Ω) を perfboard で

市販の校正キットが無くても、**端面 SMA 1 つずつの小さな perfboard 3 枚**
で Open・Short・Load を自作できる。1-2 で見た理想の位置 (Smith チャートの
右端・左端・真ん中) に、どれだけ近い標準器が作れるかを確かめる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/03-fixtures/circuit/04-diy-cal-kit.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 自作の Open・Short・Load
points:
  open1: 2,1
  open2: 1,2
parts:
  J1: sma 1,1 mirror
  J2: sma 4,1 mirror
  G2: ground 5,3
  J3: sma 8,1 mirror
  R1: resistor 9,1 9,3 100
  R2: resistor 11,1 11,3 100
  G3: ground 11,3
wires:
  - J1.1 -- open1
  - J1.2 -- open2
  - J2.1 -- 5,1
  - 5,1 -- 5,3
  - J2.2 -- 4,3 -- 5,3
  - J3.1 -- 9,1 -- 11,1
  - J3.2 -- 8,3 -- 9,3 -- 11,3
notes:
  - text 1,4 blue center: Open
  - text 4.5,4 blue center: Short
  - text 9.5,4 blue center: "Load (50 Ω)"
```

</details>

- **Open** は中心導体をどこにもつながず、外皮 (シェル) だけの部品。
  ほかに何もつながる先が無いのは意図どおりで、3 本のピンを `unused:` に並べて、ERC の「つながっていない」から外した
- **Short** は中心導体を最短距離で外皮 (GND) へ落とす。ピンが全部同じネットになるのは意図どおりなので、`shorted: [J2]` に並べて、ERC の短絡のお知らせから外した
- **Load** は中心導体と外皮の間に 50 Ω (オーム) を入れる。50 Ω は E24 に無いので、
  **100 Ω を 2 本並列**にする (R1 ∥ R2 = 50 Ω)。2 本を並べると、リード線の
  インダクタンスも 2 本の並列で半分になり、1 本より高い周波数まで 50 Ω に近い

## 実体配線図

3 枚とも 8×8 の小さな基板 1 枚に SMA 端面コネクタ 1 つだけを載せる。

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/03-fixtures/perfboard/04-diy-cal-kit-1.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
title: 図2 Open
unused: [J1.1, J1.2, J1.3]
points:
  GND: b8
parts:
  J1: sma/female-edge a10 011 09
```

</details>

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/03-fixtures/perfboard/04-diy-cal-kit-2.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
shorted: [J2]
title: 図3 Short
points:
  GND: 09
parts:
  J2: sma/female-edge a10 011 09
wires:
  - a10 -- a9
  - a9 -- 09
```

</details>

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/03-fixtures/perfboard/04-diy-cal-kit-3.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
title: 図4 Load (50 Ω)
points:
  GND: c7
parts:
  J3: sma/female-edge a10 011 09
  R1: resistor c10 c7 100
  R2: resistor e10 e7 100
wires:
  - a10 -- c10
  - c10 -- e10
  - 09 -- b9 black
  - b9 -- b7 black
  - b7 -- c7 black
  - c7 -- e7 black
```

</details>

- Short は**中心導体からシェルまでの線をできるだけ短く**する。長い線が
  誘導性のオフセットになり、高い周波数ほど Smith の左端から回っていく
- Load の 100 Ω 2 本は**リード線も短く**。2 本並列の抵抗値 (50 Ω) は DC で
  テスターでも確かめられる (1-8)

## 掃引の設定

計器は VNA。この本の図は NanoVNA-H4 で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

| 項目 | 値 |
| --- | --- |
| 範囲 | 1 MHz〜300 MHz |
| 点数 | 101 |
| 校正 | この題は自作標準器**そのもの**を見る (校正前) |
| 表示 | S11 の Smith チャート |

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/03-fixtures/vna/04-diy-cal-kit-1.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-300M 101
title: 図5 自作 Open — Smith の右端 (理想)
dut: open
traces:
  - S11 smith
markers:
  - 300M
```

</details>

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/03-fixtures/vna/04-diy-cal-kit-2.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-300M 101
title: 図6 自作 Short — Smith の左端 (理想)
dut: short
traces:
  - S11 smith
markers:
  - 300M
```

</details>

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/03-fixtures/vna/04-diy-cal-kit-3.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-300M 101
title: 図7 自作 Load (50 Ω) — Smith の真ん中 (理想)
dut:
  - series R 50
  - short
traces:
  - S11 smith
markers:
  - 300M
```

</details>

## 見るべき値

| 標準器 | 理想の位置 | perfboard で作ったときのずれやすい原因 |
| --- | --- | --- |
| Open | 右端 (∞ Ω) | シェルと中心導体の間の浮遊容量 (パターンの容量、4-16) |
| Short | 左端 (0 Ω) | 中心導体から GND までの線のインダクタンス (リード線 1 cm、4-7) |
| Load (50 Ω) | 真ん中 | 抵抗のリード線のインダクタンスと実際の抵抗値のずれ (100 Ω 2 本の誤差の平均) |

**300 MHz に近い周波数ほど、この自作キットは理想から離れていく。**
市販キットとの違いや、どこまで信じてよいかは 1-7 と 3-6 で扱う。

## LTspice での確かめ (対象外)

自作の Open・Short・Load の位置を見る題で、計算する回路が無い。Load は 100 Ω 2 本の並列 = 100 × 100 / 200 = 50 Ω (算術)。
寄生分を入れた Load の反射は 1-7 の `sim/07-cal-kit-quality.cir` (50 Ω + 2 nH は 300 MHz で −28.48 dB) で確かめた。図5〜図7 の理想の位置は 1-2 と同じ (Γ (ガンマ) = 1∠0°・1∠180°・0)。

## 出典

自作。

参考: [scikit-rf Documentation: Calibration](https://scikit-rf.readthedocs.io/en/latest/tutorials/Calibration.html)、[Network analyzer (electrical) (Wikipedia)](https://en.wikipedia.org/wiki/Network_analyzer_(electrical))
