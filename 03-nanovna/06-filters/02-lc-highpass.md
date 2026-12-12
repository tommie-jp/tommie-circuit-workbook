---
book: nanovna
chapter: 6
id: 6-2
title: LC ハイパス
tier: 50
source: 自作
board: PF
device: H4
---

# 6-2 LC ハイパス

ローパス (6-1) の**双対**。直列と並列を入れ替え、コンデンサとコイルも入れ替えると、
低い周波数を落として高い周波数を通すハイパスになる。3 次のバターワースで
カットオフ 10 MHz を狙う。

## この実験で確かめる式

3 次バターワースの g 値は g1 = g3 = 1.000、g2 = 2.000 (次数が奇数なので両端の g が等しい)。
ローパスの π (パイ) 型 (shunt C1 - series L2 - shunt C3) を双対変換すると、
ハイパスは **shunt L1 - series C2 - shunt L3** になる。

**L = R / (2π f_c g)**、**C = 1 / (2π f_c R g)** (R = 50 Ω (オーム)、f_c = 10 MHz)

計算値: L1 = L3 = 795.8 nH、C2 = 159.2 pF。E12 系列に丸めると
L1 = L3 = 820 nH、C2 = 150 pF になる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/06-filters/circuit/02-lc-highpass.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 3 次 LC ハイパス (L-C-L)
parts:
  J1: sma 2,2 mirror CH0
  L1: inductor 4,2 4,4 820n
  C1: capacitor 5,2 7,2 150p
  L2: inductor 8,2 8,4 820n
  J2: sma 10,2 CH1
  G1: ground 2,3
  G2: ground 4,4
  G3: ground 8,4
  G4: ground 10,3
wires:
  - J1.1 -- 4,2 -- 5,2
  - 7,2 -- 8,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 10,3
```

</details>

- shunt (地へ落とす) の 2 つがコイル、直列の 1 つがコンデンサ。ローパス (6-1) と
  ちょうど逆

## 実体配線図

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/06-filters/perfboard/02-lc-highpass.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
title: 図2 perfboard に組む (端面 SMA 2 つ)
parts:
  J1: sma/female-edge a10 09
  L1: inductor c10 c8 820n
  C1: capacitor e10 h10 150p
  L2: inductor j10 j8 820n
  J2: sma/female-edge x10 y9
wires:
  - a10 -- c10
  - c10 -- e10
  - h10 -- j10
  - j10 -- x10
  - 09 -- b9 black
  - b9 -- b7 black
  - b7 -- c7 black
  - c7 -- c8 black
  - c7 -- j7 black
  - j7 -- j8 black
  - j7 -- q7 black
  - y9 -- q9 black
  - q9 -- q7 black
```

</details>

## 掃引の設定

計器は VNA。この本の図は NanoVNA-H4 で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

| 項目 | 値 |
| --- | --- |
| 範囲 | 1 MHz〜50 MHz (遷移域の 1〜15 MHz が画面の左 3 割に入る) |
| 点数 | 201 |
| 校正 | SOLT |
| 表示 | S21 の Log Mag、S11 の Log Mag |

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/06-filters/vna/02-lc-highpass.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-50M 201
title: 図3 3 次ハイパス (E12 丸め後) — −3 dB は 10.3 MHz
dut:
  - shunt L 820n
  - series C 150p
  - shunt L 820n
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 1M
  - 10.3M
  - 30M
notes:
  - band 10.3M 50M
  - text 48M -45dB: 帯は通過帯域 (−3 dB から上)
```

</details>

- 丸めた値での実際のカットオフ (−3 dB) は**約 10.3 MHz** (設計は 10 MHz。C2 を 159 pF から 150 pF へ小さく丸めたぶん上がる)
- 1 MHz では −60 dB とよく落ちる。中波帯や短波の低い方を切り、それより上を通す
  ような用途に向く

## 見るべき値

計算値。

| 周波数 | S21 (計算値) | 分かること |
| --- | --- | --- |
| 1 MHz | −60.0 dB | 阻止帯域。中波を強く落とす |
| 5 MHz | −18.3 dB | 遷移域 |
| 10.3 MHz | −3.0 dB | 実際のカットオフ |
| 15 MHz | −0.52 dB | 通過帯域に入る |
| 30 MHz | −0.02 dB | ほぼ 0 dB |

ローパス (6-1) と比べると、通過・阻止が周波数の高い低いで入れ替わっているだけで、
次数と急峻さの考え方は同じ。

## LTspice での確かめ

`sim/02-lc-highpass.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。LTspice のコイルに付く既定の直列抵抗は 1 µΩ (マイクロオーム) に固定)。
理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 図の読み値 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図3 | 1 MHz | S21 / S11 | −60.00 dB / 0.00 dB | −60.00 dB / 0.00 dB | 合う |
| 図3 | 10.3 MHz | S21 / S11 | −3.02 dB / −3.00 dB | −3.02 dB / −3.00 dB | 合う |
| 図3 | 30 MHz | S21 / S11 | −0.02 dB / −23.47 dB | −0.02 dB / −23.47 dB | 合う |

</details>

3 点すべて図の読み値と合う。

## 出典

自作。3 次バターワースの g 値、双対変換の式は標準的なフィルタ設計表による。

参考: [Wikipedia「ハイパスフィルタ」](https://ja.wikipedia.org/wiki/ハイパスフィルタ)、[Wikipedia「バターワースフィルタ」](https://ja.wikipedia.org/wiki/バターワースフィルタ)
