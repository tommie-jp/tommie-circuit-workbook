---
book: nanovna
chapter: 4
id: 4-2
title: セラミックコンデンサの SRF と ESL
tier: 50
source: 自作
board: PF
device: H4
---

# 4-2 セラミックコンデンサの SRF と ESL

コンデンサは低い周波数では容量どおりに振る舞うが、リード線と電極が持つ
わずかなインダクタンス (ESL) のせいで、ある周波数から先はコイルのように見える。
容量とインダクタンスが打ち消し合って |Z| が最小になる周波数が**自己共振周波数
(SRF)**。3-1 の直列治具に積層セラミックコンデンサ 0.1 µF (マイクロファラド) を挿して確かめる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/circuit/02-ceramic-capacitor.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 直列治具にセラミックコンデンサを挿す
parts:
  J1: sma 2,2 mirror CH0
  C1: capacitor 4,2 6,2 100n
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

## 実体配線図

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/perfboard/02-ceramic-capacitor.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
title: 図2 perfboard の直列治具に積層セラミックコンデンサ
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  C1: capacitor/ceramic f10 i10 100n
wires:
  - a10 -- f10
  - i10 -- x10
  - 09 -- y9 black
```

</details>

部品はリード付きの積層セラミック (ラジアル形) を使い、リードを数 mm に切りつめて
挿す。リードが短いほど ESL は小さい。ここでは短いリードと基板の穴までの配線を
含めて ESL ≈ 2 nH、ESR ≈ 0.05 Ω (オーム) と見積もる (目安)。

## 掃引の設定

計器は VNA。この本の図は NanoVNA-H4 で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

| 項目 | 値 |
| --- | --- |
| 範囲 | 1 MHz〜300 MHz |
| 点数 | 401 |
| 校正 | SOLT。ケーブルの先 (治具の SMA) で Open / Short / Load / Thru |
| 表示 | S11 の \|Z\| (対数)。最後を短絡にして 1 端子の Z 測定にする |

見えるはずの画面 (理想のモデル)。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/vna/02-ceramic-capacitor-1.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-300M 401
title: 図3 0.1 µF セラミックの |Z| — 11.25 MHz の SRF で谷、上は誘導性
dut:
  - series C 100n esr 0.05 esl 2n
  - short
traces:
  - S11 z
markers:
  - 1M
  - 11.25M
  - 100M
notes:
  - text 60M 0.2Ω: 谷の底 0.05 Ω (ESR) は枠の下端 0.1 Ω より下
```

</details>

SRF の近く (5〜17.5 MHz) を広げ、|Z| に X を重ねて線形の目盛で見る。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/vna/02-ceramic-capacitor-2.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 5M-17.5M 401
title: 図4 SRF の近くを広げる — X が 0 を横切り、|Z| は ESR まで下がる
dut:
  - series C 100n esr 0.05 esl 2n
  - short
traces:
  - S11 z
  - S11 x
markers:
  - 11.25M
notes:
  - text 9M -0.15Ω: SRF で X = 0、|Z| = ESR (0.05 Ω)
```

</details>

## 見るべき値

計算値。SRF = 1 / (2π√(ESL·C) (π はパイ))。

| 周波数 | \|Z\| | 支配する成分 |
| --- | --- | --- |
| 1 MHz | 1.58 Ω | 容量性 (1 / ωC (ω はオメガ)) |
| 11.25 MHz (SRF) | 0.05 Ω | ESR のみ (谷) |
| 100 MHz | 1.24 Ω | 誘導性 (ωL) |

分かること:

- SRF より下では |Z| は周波数に**反比例**して下がり (容量性)、SRF より上では
  周波数に**比例**して上がる (誘導性)。谷の深さが ESR
- **0.1 µF は「低い周波数用」の容量**。SRF (約 11 MHz) より高い周波数では
  もはやコンデンサとして働かず、コイルとして振る舞う。デカップリングに
  もっと高い周波数まで効かせたいなら、もっと小さい容量 (ESL が同じなら SRF は
  1/√C で上がる) を足す — 4-8 で確かめる
- 治具のリード分もこの ESL に含まれる。**測る部品のリードは短いほど正しい値に近づく**
  (3-1 の注意と同じ)

## LTspice での確かめ

`sim/02-ceramic-capacitor.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。LTspice のコイルに付く既定の直列抵抗は 1 µΩ に固定)。
理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 図の読み値 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図3 | 1 MHz | \|Z\| | 1.6 Ω | 1.58 Ω | 合う |
| 図3 | 11.25 MHz | \|Z\| | 0.1 Ω | 0.05 Ω (図の 0.1 Ω は表示の丸め) | 合う |
| 図3 | 100 MHz | \|Z\| | 1.2 Ω | 1.24 Ω | 合う |
| 図4 | 11.25 MHz | \|Z\| / X | 0.1 Ω / 0.0 Ω | 0.05 Ω / 0.00 Ω (図の 0.1 Ω は表示の丸め) | 合う |

</details>

4 点すべて図の読み値と合う。

## 出典

自作。

参考: [Wikipedia「セラミックコンデンサ」](https://ja.wikipedia.org/wiki/セラミックコンデンサ)、[Wikipedia "Equivalent series resistance"](https://en.wikipedia.org/wiki/Equivalent_series_resistance)
