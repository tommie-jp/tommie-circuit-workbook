---
book: nanovna
chapter: 6
id: 6-3
title: LC バンドパス
tier: 50
source: 自作
board: PF
device: H4
---

# 6-3 LC バンドパス

ローパスの素子を**並列共振**と**直列共振**に置き換えると、ある帯域だけを通す
バンドパスになる。3 共振器 (シャント・直列・シャント) で中心 21 MHz、
比帯域 10% (帯域幅 2.1 MHz) を狙う。

## この実験で確かめる式

3 次バターワース (g1 = g3 = 1、g2 = 2) をバンドパス変換する。
比帯域 Δ (デルタ) = 帯域幅 / 中心周波数として、

シャント側 (LPF のコンデンサ): **C = g / (2π (π はパイ) f₀ R Δ)**、**L = R Δ / (2π f₀ g)**
(並列共振、f₀ で共振)

直列側 (LPF のコイル): **L = g R / (2π f₀ Δ)**、**C = Δ / (2π f₀ R g)**
(直列共振、f₀ で共振)

f₀ = 21 MHz、Δ = 0.10、R = 50 Ω (オーム) での計算値: シャント L = 37.9 nH、C = 1516 pF、
直列 L = 7.58 µH (マイクロヘンリー)、C = 7.58 pF。E12 系列に丸めると
シャント L = 39 nH、C = 1500 pF、直列 L = 6.8 µH、C = 8.2 pF になる。
丸めたので共振は 21 MHz ちょうどにならない — シャント側は 20.8 MHz、
直列側は 21.3 MHz で共振する。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/06-filters/circuit/03-lc-bandpass.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 3 共振器バンドパス (シャント-直列-シャント)
parts:
  J1: sma 2,2 mirror CH0
  L1: inductor 4,2 4,4 39n
  C1: capacitor 7,2 7,4 1500p
  L2: inductor 9,2 11,2 6.8u
  C2: capacitor 11,2 13,2 8.2p
  L3: inductor 16,2 16,4 39n
  C3: capacitor 19,2 19,4 1500p
  J2: sma 21,2 CH1
  G1: ground 2,3
  G2: ground 4,4
  G3: ground 7,4
  G4: ground 16,4
  G5: ground 19,4
  G6: ground 21,3
wires:
  - J1.1 -- 4,2 -- 7,2 -- 9,2
  - 13,2 -- 16,2 -- 19,2 -- 21,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 21,3
```

</details>

- L1・C1 が並列で入口のシャント共振器、L3・C3 が出口のシャント共振器 (どちらも
  21 MHz で並列共振し、そこだけ高いインピーダンスで地に落とさない)
- L2・C2 は信号経路に直列に入る直列共振器 (21 MHz で直列共振し、そこだけ
  インピーダンスがほぼ 0 になって通す)

## 実体配線図

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/06-filters/perfboard/03-lc-bandpass.svg)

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
  L1: inductor c10 c8 39n
  C1: capacitor e10 e8 1500p
  L2: inductor h10 l10 6.8u
  C2: capacitor n10 p10 8.2p
  L3: inductor r10 r8 39n
  C3: capacitor t10 t8 1500p
  J2: sma/female-edge x10 y9
wires:
  - a10 -- c10
  - c10 -- e10
  - e10 -- h10
  - l10 -- n10
  - p10 -- r10
  - r10 -- t10
  - t10 -- x10
  - 09 -- b9 black
  - b9 -- b7 black
  - b7 -- c7 black
  - c7 -- c8 black
  - c7 -- e7 black
  - e7 -- e8 black
  - e7 -- r7 black
  - r7 -- r8 black
  - r7 -- t7 black
  - t7 -- t8 black
  - t7 -- w7 black
  - y9 -- w9 black
  - w9 -- w7 black
```

</details>

- L1/C1 と L3/C3 はそれぞれ k 行で 1 本にまとめてから GND バス (l 行) へ落とす
  (2 素子が同じ節点から並列に地へ落ちる)

## 掃引の設定

計器は VNA。この本の図は NanoVNA-H4 で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

| 項目 | 値 |
| --- | --- |
| 範囲 | 1 MHz〜60 MHz |
| 点数 | 301 |
| 校正 | SOLT |
| 表示 | S21 の Log Mag (S11 は帯域の中の 2 MHz ほどでしか動かず、1〜60 MHz の掃引では針になるので出さない) |

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/06-filters/vna/03-lc-bandpass-1.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-60M 301
title: 図3 バンドパスの全体 (1〜60 MHz) — 通過帯域の外を見る
dut:
  - shunt L 39n
  - shunt C 1500p
  - series L 6.8u
  - series C 8.2p
  - shunt L 39n
  - shunt C 1500p
traces:
  - S21 logmag
markers:
  - 21.91M
  - 40M
```

</details>

通過帯域の中を見るには、掃引を 16〜26 MHz に狭める (帯域幅の約 5 倍)。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/06-filters/vna/03-lc-bandpass-2.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 16M-26M 201
title: 図4 16〜26 MHz に狭めた S21 — 塗った所が −3 dB の帯域 (2.27 MHz)
dut:
  - shunt L 39n
  - shunt C 1500p
  - series L 6.8u
  - series C 8.2p
  - shunt L 39n
  - shunt C 1500p
traces:
  - S21 logmag
markers:
  - 20.04M
  - 21.22M
  - 21.91M
  - 22.3M
notes:
  - band 20.04M 22.3M
```

</details>

- 丸めた値でのピークは**約 21.91 MHz** (ほぼ 0 dB)。−3 dB の帯域は
  約 20.04 MHz〜22.30 MHz (帯域幅 約 2.27 MHz、比帯域 約 11%。計算値)
- 2 つのシャント共振器の共振 (20.8 MHz) と直列共振器の共振 (21.3 MHz) が
  E12 の丸めでずれ、通過帯域の中 (21.22 MHz) に小さな谷ができる (次項で読む)

## 見るべき値

計算値 (無損失として)。

| 周波数 | S21 (計算値) | 分かること |
| --- | --- | --- |
| 1 MHz | −138.1 dB | 阻止帯域 (下側) |
| 20.04 MHz | −3.0 dB | 通過帯域の下端 (−3 dB) |
| 21.22 MHz | −0.89 dB | 通過帯域内。2 つの共振周波数がずれてできた谷 |
| 21.91 MHz | 約 0 dB | 通過帯域のピーク |
| 22.30 MHz | −2.95 dB | 通過帯域の上端 (−3 dB) |
| 40 MHz | −67.3 dB | 阻止帯域 (上側) |

E12 の丸めで理論どおりぴったり 1 点には共振しないので、通過帯域の中に
0.9 dB ほどの小さな谷が出る。これは設計ミスではなく部品の丸め誤差。

## LTspice での確かめ

`sim/03-lc-bandpass.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。LTspice のコイルに付く既定の直列抵抗は 1 µΩ に固定)。
理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 図の読み値 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図3 | 21.91 MHz | S21 | 0.00 dB | 0.00 dB | 合う |
| 図3 | 40 MHz | S21 | −67.28 dB | −67.28 dB | 合う |
| 図4 | 20.04 MHz | S21 | −3.00 dB | −3.00 dB | 合う |
| 図4 | 21.22 MHz | S21 | −0.89 dB | −0.89 dB | 合う |
| 図4 | 21.91 MHz | S21 | 0.00 dB | 0.00 dB | 合う |
| 図4 | 22.3 MHz | S21 | −2.95 dB | −2.95 dB | 合う |

</details>

6 点すべて図の読み値と合う。

## 出典

自作。バンドパス変換の式は[標準的なフィルタ設計表](https://en.wikipedia.org/wiki/Prototype_filter)による。
