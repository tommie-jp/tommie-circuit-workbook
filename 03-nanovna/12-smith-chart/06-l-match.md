---
book: nanovna
chapter: 12
id: 12-6
title: L 形の整合を Smith チャート上で作る — 24 Ω を 50 Ω にする
tier: 200
source: 自作
board: [PF, BB]
device: LV64
---

# 12-6 L 形の整合を Smith チャート上で作る — 24 Ω を 50 Ω にする

12-5 で、**直列の部品は r の円の上を、並列の部品は g の円の上を動く**ことを見た。この 2 つの動きを順に使えば、**24 Ω (オーム、z = 0.48) の負荷を中心 (50 Ω) へ運べる**。
コイル 1 つとコンデンサ 1 つだけの **L 形整合回路**で、1 MHz の SWR を 2.08 から約 1.02 に下げる。手順は 2 手:

1. **直列にコイル**を足す。r = 0.48 の円の上を**上へ**動かす。**この円が、中心を通る g = 1 の円と交わる所**まで
2. **並列にコンデンサ**を足す。**g = 1 の円の上を下へ**動かして、**中心に着く**

> **この章の図は理想のモデルから計算した画面で、実機では測っていない。** 回路の値 (L = 3.9 µH (マイクロヘンリー)・C = 3.3 nF) は E12 の値で、計算上は 1 MHz で 49.0 + j0.2 Ω、SWR 1.02。
> 周波数は 3 MHz 以下なので、perfboard でもブレッドボードでも組める。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/12-smith-chart/circuit/06-l-match.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 L 形整合回路 (24 Ω を 50 Ω に見せる)
parts:
  J1: sma 2,3 mirror
  G0: ground 2,4
  C1: capacitor 5,3 5,5 3.3n
  G1: ground 5,5
  L1: inductor 5,3 9,3 3.9u
  R1: resistor 9,3 9,5 24
  G2: ground 9,5
wires:
  - J1.1 -- 5,3
  - J1.2 -- 2,4
notes:
  - text 7,2 small center: 入口
  - text 9,7 small center: 負荷
style:
  pitch: 1.0
```

</details>

- 負荷 R1 (24 Ω) の**先に直列で L1 (3.9 µH)、入口に並列で C1 (3.3 nF)**。ケーブルの側から見ると、C1 が先、L1 がその次、R1 が最後
- 値の求め方 (1 MHz): 負荷が R_L = 24 Ω、基準が 50 Ω のとき、**Q = √(50 / 24 − 1) = 1.04**。直列のリアクタンス X_L = Q × R_L = 25 Ω → L = X_L / (2π (π はパイ) × 1 MHz) = **3.98 µH**
  (E12 の 3.9 µH)。並列のリアクタンス X_C = 50 / Q = 48 Ω → C = 1 / (2π × 1 MHz × 48 Ω) = **3.31 nF** (E12 の 3.3 nF)
- **Smith チャート上の手順と式は同じこと**を見ている。チャートは、式の Q と X をグラフにしたもの

## 実体配線図

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/12-smith-chart/perfboard/06-l-match.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
title: 図2 L 形整合回路 (perfboard、端面 SMA)
points:
  GND: 011
parts:
  J1: sma/female-edge a10 011 09
  C1: capacitor/ceramic e9 e4 3.3n
  L1: inductor f10 k10 3.9u
  R1: resistor k9 k4 24
wires:
  - a10 -- e10
  - e10 -- f10
  - k10 -- k9
  - e9 -- e10
  - e4 -- e3 black
  - k4 -- k3 black
  - e3 -- e2 black
  - k3 -- k2 black
  - 09 -- 02 black
  - 02 -- e2 black
  - e2 -- k2 black
```

</details>

- SMA (A10) から、10 行の線で E10 へ。**E10 が C1 の上端** (E9〜E4 の縦のコンデンサ) で、そのまま F10 から K10 の **L1 (3.9 µH)**。K10 の先が **R1 (24 Ω)** の上端 (K9〜K4 の縦の抵抗)
- GND は 2 行の線で、C1 の下端 (E2) と R1 の下端 (K2) と SMA の GND (09 → 02) をつなぐ。**C1 と R1 のリードは短く**する
- 負荷の R1 は、**測るための模擬の負荷** (実際は、アンテナなど 24 Ω 前後の負荷を K9 の線に付け替える)
- 値は **L1 3.9 µH (E12)・C1 3.3 nF (E12)・R1 24 Ω (E24)**。コイルは軸付きの小さなインダクタ。C はセラミック (C0G)

## ブレッドボードで組む

perfboard の治具を作る前に、同じ回路をブレッドボードで組んで試せる。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/12-smith-chart/breadboard/06-l-match.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2b L 形整合回路をブレッドボードで組む
board: half
parts:
  VNA:
    type: device
    at: top
    label: VNA (SMA ケーブルの先)
    pins: [GND, RF]
  C1: capacitor/ceramic a6 -t6 3.3n
  L1: inductor c6 c11 3.9u
  R1: resistor a11 -t11 24
wires:
  - VNA.GND -- -t1 black
  - VNA.RF -- e6 orange
```

</details>

- 6 列目が入口 (オレンジの線が VNA の RF)。**C1 (3.3 nF) が 6 列目から上の − レール (GND) へ、L1 (3.9 µH) が 6 列目から 11 列目へ渡り、R1 (24 Ω) が 11 列目から GND へ**。回路図の C1 → L1 → R1 の並びそのまま
- 上の − レールが GND で、黒い線で VNA の GND へ。校正はこのブレッドボードの上で取り、オレンジの線は校正したときのまま替えない ([03-nanovna/12-smith-chart/01-map.md](01-map.md) の「測る前に」)
- 下の手順の「R1 だけ」「L1 を足す」は、C1 と L1 を抜き差しして作る。R1 だけのときは、オレンジの線を 11 列目へ挿し替える

## 掃引の設定

計器は VNA。この本の図は LiteVNA64 の画面に合わせて書いてあり、NanoVNA-H4 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

| 項目 | 値 |
| --- | --- |
| 範囲 | 500 kHz〜2 MHz |
| 点数 | 151 |
| 校正 | SOLT (1-1)。perfboard は**ケーブルの先 (治具の SMA に挿す手前)** で Open / Short / Load。ブレッドボードは**ブレッドボードの上で**取る ([03-nanovna/12-smith-chart/01-map.md](01-map.md) の「測る前に」) |
| 表示 | S11 の Smith チャートと SWR。マーカーは 1 MHz |

手順は **部品を 1 つずつ足して、その都度測る**:

0. 組む前に L1 と C1 を 1 本ずつ測る ([03-nanovna/12-smith-chart/01-map.md](01-map.md) の「測る前に」)。値が 3.9 µH・3.3 nF から外れていたら、その値で上の式を計算し直し、最良の周波数の見当を付けておく
1. R1 だけ (L1 の線も C1 の線も外す。ブレッドボードでは C1 と L1 を抜き、RF の線を 11 列目へ): 24 Ω の点を見る (図 3)
2. L1 を足す (RF の線は 6 列目へ戻す): 点が上へ動く (図 4)
3. C1 を足す: 点が中心へ着く (図 5)

以下は、**理想のモデルから計算した画面**。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/12-smith-chart/vna/06-l-match-1.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
sweep: 500k-2M 151
title: 図3 整合の前 — 24 Ω だけ (z = 0.48、SWR 2.08)
dut:
  - series R 24
  - short
traces:
  - S11 smith
  - S11 swr
markers:
  - 1M
```

</details>

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/12-smith-chart/vna/06-l-match-2.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
sweep: 500k-2M 151
title: 図4 直列に L 3.9 µH を足す — r = 0.48 の円を上へ
dut:
  - series L 3.9u
  - series R 24
  - short
traces:
  - S11 smith
  - S11 swr
markers:
  - 1M
```

</details>

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/12-smith-chart/vna/06-l-match-3.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
sweep: 500k-2M 151
title: 図5 入口に並列に C 3.3 nF を足す — g の円を下へ、中心に着く
dut:
  - shunt C 3.3n
  - series L 3.9u
  - series R 24
  - short
traces:
  - S11 smith
  - S11 swr
markers:
  - 700k
  - 1M
  - 1.4M
```

</details>

- 図 3 から図 4 への動きは**直列の L**で、実部が 24 Ω のまま上へ (24 + j24.5 Ω)。図 4 から図 5 への動きは**並列の C**で、g の円の上を中心へ
- 図 5 の SWR は **1 MHz でほぼ 1**、その周波数から離れると上がる。**整合は 1 つの周波数でしか完全には取れない**。SWR が 1.5 以下に収まるのは**約 680 kHz〜1.26 MHz** (計算)。図の 700 kHz は 35 + j6.6 Ω (SWR 1.48)、1.4 MHz は 49 − j34 Ω (SWR 1.96)

## 見るべき値

計算値 (基準 50 Ω)。

| 段 | 1 MHz の Z | z | SWR |
| --- | --- | --- | --- |
| R1 だけ (図 3) | 24 Ω | 0.48 | 2.08 |
| + L1 (図 4) | 24 + j24.5 Ω | 0.48 + j0.49 | 2.69 |
| + C1 (図 5) | 49.0 + j0.2 Ω | 0.98 + j0.00 | 1.02 |

- **手順を逆にすると着かない**: 先に並列の C を足し、次に直列の L を足しても、ふつうは中心に着かない。**どの円の上を動くか**が決まっているため、足す順に意味がある
- 上の 2 手の順は、**負荷が 50 Ω より小さいとき** (z < 1)。**50 Ω より大きいとき** (z > 1) は、**先に並列、次に直列**に変わる (考え方は同じで、左右が入れ替わる)
- 実物で測ると、**最良の周波数が 1 MHz から少しずれる**ことがある。主な原因は部品の誤差 (コイルは ±10 % が多い)。リード線や線のインダクタンス (数十 nH) は 3.9 µH の 1 % ほどで、1 MHz では効きが小さい。ずれたぶんは、L1 か C1 を E12 の隣の値 (3.3 µH・4.7 µH、2.7 nF・3.9 nF) に替えて、SWR が小さいほうを選ぶ

## LTspice での確かめ

`sim/06-l-match.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。LTspice のコイルに付く既定の直列抵抗は 1 µΩ に固定)。
理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 図の読み値 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図3 | 1 MHz | SWR | 2.08 | 2.08 | 合う |
| 図4 | 1 MHz | SWR | 2.69 | 2.69 | 合う |
| 図5 | 700 kHz | SWR | 1.48 | 1.48 | 合う |
| 図5 | 1 MHz | SWR | 1.02 | 1.02 | 合う |
| 図5 | 1.4 MHz | SWR | 1.96 | 1.96 | 合う |

</details>

5 点すべて図の読み値と合う。

## 出典

自作。L 形整合回路の値の式 (Q = √(R_高 / R_低 − 1)) は、整合回路の教科書に共通する内容による。

参考: [インピーダンス整合](https://ja.wikipedia.org/wiki/%E3%82%A4%E3%83%B3%E3%83%94%E3%83%BC%E3%83%80%E3%83%B3%E3%82%B9%E6%95%B4%E5%90%88)、[スミスチャート](https://ja.wikipedia.org/wiki/%E3%82%B9%E3%83%9F%E3%82%B9%E3%83%81%E3%83%A3%E3%83%BC%E3%83%88)
