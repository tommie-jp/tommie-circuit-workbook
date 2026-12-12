---
book: nanovna
chapter: 4
id: 4-3
title: 電解コンデンサの ESR vs 周波数
tier: 50
source: 自作
board: PF
device: H4
---

# 4-3 電解コンデンサの ESR vs 周波数

電解コンデンサは容量が大きいぶん、直列の抵抗分 (ESR) も無視できない。3-1 の
直列治具にアルミ電解コンデンサ 100 µF (マイクロファラド) を挿し、|Z| が容量・ESR・リードの
インダクタンス (ESL) のどれに支配されているかを、周波数ごとに読み分ける。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/circuit/03-electrolytic-capacitor.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 直列治具に電解コンデンサを挿す
parts:
  J1: sma 2,2 mirror CH0
  C1: ecap 4,2 6,2 100u
  J2: sma 8,2 CH1
  G1: ground 2,3
  G2: ground 8,3
wires:
  - J1.1 -- 4,2
  - 6,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
```

</details>

C1 は極性がある。先に書いたピン (J1 側) が +。

## 実体配線図

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/perfboard/03-electrolytic-capacitor.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
title: 図2 perfboard の直列治具にアルミ電解コンデンサ
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  C1: capacitor/electrolytic f10 i10 100u v=16V
wires:
  - a10 -- f10
  - i10 -- x10
  - 09 -- y9 black
```

</details>

リード品の電解コンデンサは積層セラミックより ESL が大きい。ここでは
ESR ≈ 0.8 Ω (オーム、汎用品の代表値)、ESL ≈ 8 nH と見積もる。

## 掃引の設定

計器は VNA。この本の図は NanoVNA-H4 で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

| 項目 | 値 |
| --- | --- |
| 範囲 | 50 kHz〜50 MHz |
| 点数 | 401 |
| 校正 | SOLT。ケーブルの先 (治具の SMA) で Open / Short / Load / Thru |
| 表示 | S11 の \|Z\| (対数)。最後を短絡にして 1 端子の Z 測定にする |

見えるはずの画面 (理想のモデル)。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/vna/03-electrolytic-capacitor.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 50k-50M 401
title: 図3 100 µF 電解の |Z| — ESR 0.8 Ω で平ら、15.9 MHz から ESL で上がる
dut:
  - series C 100u esr 0.8 esl 8n
  - short
traces:
  - S11 z
markers:
  - 1M
  - 15.9M
  - 50M
notes:
  - text 1M 0.4Ω: 178 kHz (SRF)〜1 MHz は ESR の 0.8 Ω で平ら
```

</details>

## 見るべき値

計算値。容量性から ESR の谷 (SRF = 1 / (2π√(ESL·C) (π はパイ))) を経て誘導性に移る。

| 周波数 | \|Z\| | 支配する成分 |
| --- | --- | --- |
| 178 kHz (SRF) | 0.80 Ω | ESR のみ (谷の底) |
| 1 MHz | 0.80 Ω | ほぼ ESR (X はまだ 0.05 Ω) |
| 15.9 MHz (X = ESR) | 1.13 Ω | ESR と ESL が同じ大きさ |
| 50 MHz | 2.64 Ω | 誘導性 (ωL (ω はオメガ)) |

容量性から ESR に変わる周波数 (Xc = ESR となる点) は
1 / (2π·C·ESR) ≈ 2 kHz で、**H4 の下限 (50 kHz) より下**。つまりこの容量と
ESR の組み合わせでは、H4 で掃引できる範囲はほぼ最初から ESR (または ESL) が
支配していて、容量性の下り坂は掃引の外にある。

分かること:

- **大きい容量の電解コンデンサは、低い周波数のほとんどで「ただの抵抗 (ESR)」
  として振る舞う。** |Z| が周波数によらずほぼ一定なのはこのため
- 178 kHz〜1 MHz あたりは ESR がそのまま読める区間。データシートが ESR を
  1 点の周波数 (100 kHz や 120 Hz) で書くのはこの理由
- 15.9 MHz を超えると ESL が効き始め、電解コンデンサはもう高い周波数の
  デカップリングコンデンサとしては使えない。4-8 の並列デカップリングにつながる

## LTspice での確かめ

`sim/03-electrolytic-capacitor.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。LTspice のコイルに付く既定の直列抵抗は 1 µΩ に固定)。
理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 図の読み値 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図3 | 1 MHz | \|Z\| | 0.8 Ω | 0.801 Ω | 合う |
| 図3 | 15.9 MHz | \|Z\| | 1.1 Ω | 1.13 Ω | 合う |
| 図3 | 50 MHz | \|Z\| | 2.6 Ω | 2.64 Ω | 合う |

</details>

3 点すべて図の読み値と合う。

## 出典

自作。

参考: [Wikipedia「電解コンデンサ」](https://ja.wikipedia.org/wiki/電解コンデンサ)、[Wikipedia "Equivalent series resistance"](https://en.wikipedia.org/wiki/Equivalent_series_resistance)
