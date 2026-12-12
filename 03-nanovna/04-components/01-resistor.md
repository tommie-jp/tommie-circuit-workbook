---
book: nanovna
chapter: 4
id: 4-1
title: 抵抗 (カーボン・金属皮膜) の |Z|
tier: 50
source: 自作
board: PF
device: H4
---

# 4-1 抵抗 (カーボン・金属皮膜) の |Z|

「抵抗は抵抗」と思いがちだが、高い周波数ではリード線と抵抗体そのものが持つ
わずかなインダクタンス (ESL) のせいで、抵抗値どおりの値からずれていく。ここでは
同じ 100 Ω (オーム) でも作り方が違う 2 種類 —**金属皮膜**と**炭素皮膜 (カーボン)** — を
3-1 で作った直列治具に挿し替えて、その差を見る。

金属皮膜抵抗は精密な値に合わせるため、抵抗体をらせん状に溝切り (トリミング) して
値を微調整することが多く、これがわずかなコイルになる。炭素皮膜抵抗も溝を切るが、
ここでは溝の巻数が少なく、この効果が小さい品を仮定する。ここではリード線ぶんも含めて、金属皮膜は
ESL ≈ 15 nH、炭素皮膜は ESL ≈ 6 nH と見積もる (実測ではなく代表的な値の見積もり。
実物の差は個体やリード長で変わる)。

## 回路図

3-1 の直列治具をそのまま使う。R1 の位置に測る抵抗を挿す。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/circuit/01-resistor.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 直列治具に抵抗を挿す
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 4,2 6,2 100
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

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/perfboard/01-resistor.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
title: 図2 perfboard の直列治具 (3-1 と同じ)
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  R1: resistor f10 i10 100
wires:
  - a10 -- f10
  - i10 -- x10
  - 09 -- y9 black
```

</details>

R1 を金属皮膜 100 Ω と炭素皮膜 100 Ω で挿し替えて、2 回測る。

## 掃引の設定

計器は VNA。この本の図は NanoVNA-H4 で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

| 項目 | 値 |
| --- | --- |
| 範囲 | 1 MHz〜1.5 GHz (H4 の上限いっぱい) |
| 点数 | 301 |
| 校正 | SOLT。ケーブルの先 (治具の SMA) で Open / Short / Load / Thru |
| 表示 | S11 の R と X (Ω)。最後を短絡にして 1 端子の Z 測定にする |

CH1 側の SMA には結線せず、代わりに校正キットの Short を挿す
(フェンスのモデルでは最後に `short` と書いて表す)。R1 単体のインピーダンス
Z = R + jωL (ω はオメガ) が S11 から直接読める。

金属皮膜 (ESL 15 nH) — 見えるはずの画面。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/vna/01-resistor-1.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-1500M 301
title: 図3 金属皮膜 100 Ω (ESL 15 nH) — R は平ら、X が伸びる
dut:
  - series R 100 esl 15n
  - short
traces:
  - S11 r
  - S11 x
markers:
  - 300M
  - 1G
  - 1.4G
notes:
  - text 50M 140Ω: 1 GHz で |Z| = 137.4 Ω (公称から +37%)
```

</details>

炭素皮膜 (ESL 6 nH) — 見えるはずの画面。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/vna/01-resistor-2.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-1500M 301
title: 図4 炭素皮膜 100 Ω (ESL 6 nH) — X の伸びは金属皮膜の 4 割
dut:
  - series R 100 esl 6n
  - short
traces:
  - S11 r
  - S11 x
markers:
  - 300M
  - 1G
  - 1.4G
notes:
  - text 50M 140Ω: 1 GHz で |Z| = 106.9 Ω (公称から +7%)
```

</details>

## 見るべき値

計算値。|Z| = √(R² + X²)、X = ωL。

| 周波数 | 金属皮膜 (ESL 15 nH) の \|Z\| | 炭素皮膜 (ESL 6 nH) の \|Z\| |
| --- | --- | --- |
| 300 MHz | 103.9 Ω | 100.6 Ω |
| 1 GHz | 137.4 Ω | 106.9 Ω |
| 1.4 GHz | 165.6 Ω | 113.1 Ω |

分かること:

- **R (実部) はどちらもほぼ 100 Ω のまま一定。** ずれているのは X (虚部) —
  ESL によるインダクタンス性のリアクタンス
- **1 GHz では金属皮膜が公称値から 37% もずれる**のに対し、炭素皮膜は 7% ほど。
  VHF 帯までの実験では気にしなくてよいが、UHF 帯 (300 MHz〜) では抵抗の種類も
  効いてくる
- 治具そのものの限界 (3-1 で見た SMA 間の漏れ) と、抵抗自身の ESL は別の要因。
  どちらも高い周波数で |Z| をずらす

## LTspice での確かめ

`sim/01-resistor.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。LTspice のコイルに付く既定の直列抵抗は 1 µΩ (マイクロオーム) に固定)。
理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 図の読み値 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図3 | 300 MHz | R / X | 100.0 Ω / 28.3 Ω | 100.0 Ω / 28.3 Ω | 合う |
| 図3 | 1 GHz | R / X | 100.0 Ω / 94.2 Ω | 100.0 Ω / 94.2 Ω | 合う |
| 図3 | 1.4 GHz | R / X | 100.0 Ω / 131.9 Ω | 100.0 Ω / 131.9 Ω | 合う |
| 図4 | 300 MHz | R / X | 100.0 Ω / 11.3 Ω | 100.0 Ω / 11.3 Ω | 合う |
| 図4 | 1 GHz | R / X | 100.0 Ω / 37.7 Ω | 100.0 Ω / 37.7 Ω | 合う |
| 図4 | 1.4 GHz | R / X | 100.0 Ω / 52.8 Ω | 100.0 Ω / 52.8 Ω | 合う |

</details>

6 点すべて図の読み値と合う。

## 出典

自作。

参考: [Wikipedia「抵抗器」](https://ja.wikipedia.org/wiki/抵抗器)、[Wikipedia「寄生容量」](https://ja.wikipedia.org/wiki/寄生容量)
