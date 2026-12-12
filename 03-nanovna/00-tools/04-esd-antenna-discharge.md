---
book: nanovna
chapter: 0
id: 0-4
title: 静電気とアンテナの帯電 — 放電してから繋ぐ
tier: 100
source: 自作
board: —
device: H4
---

# 0-4 静電気とアンテナの帯電 — 放電してから繋ぐ

NanoVNA の CH0・CH1 の入口は、小さな信号を測るための部品に直につながっていて、
**静電気に強くない**。屋外のアンテナや長い同軸ケーブルは、風や乾いた空気で
帯電していることがある。そのまま CH0 に挿すと、たまった電荷が一気に CH0 へ流れ込む。
**繋ぐ前に放電する**のを習慣にする。

## どれだけの電荷がたまるか

同軸ケーブルは、それ自体がコンデンサになる。50 Ω (オーム) の同軸 (RG-58 など) は
1 m あたり約 100 pF (目安) なので、10 m で約 1 nF。

| 帯電したもの | 容量 (目安) | 電圧 (仮定) | 電荷 Q = CV | エネルギー ½CV² |
| --- | --- | --- | --- | --- |
| 同軸 10 m + アンテナ | 1 nF | 1 kV | 1 µC (マイクロクーロン) | 0.5 mJ |
| 人の体 (人体モデル) | 100 pF | 2 kV | 0.2 µC | 0.2 mJ |

0.5 mJ は指先の「パチッ」と同じくらいの量だが、それが数 ns〜数十 ns で小さな
部品に流れ込む。人体モデル (100 pF を 1.5 kΩ を通して放電) でも、2 kV なら
流れ始めの電流は 2 kV / 1.5 kΩ ≈ **1.3 A** になる (計算値)。

**ダイポールのように DC で浮いたアンテナは、電荷の逃げ道が無い。** 一度帯電すると、
繋ぐまでたまったままになる。

## 放電のしかた

| # | 手順 | なぜ |
| --- | --- | --- |
| 1 | 雷が近いときはアンテナを繋がない。屋外のアンテナは測る日まで外しておく | 雷の誘導は放電の手順では防げない |
| 2 | まず自分が NanoVNA の SMA の外皮 (GND) に触る。できればリストストラップ (1 MΩ 入り) を付ける | 人の体の電荷を先に逃がす |
| 3 | ケーブルの先の中心導体と外皮を**短絡してから**繋ぐ (校正キットの Short をいったん挿す、など) | 同軸とアンテナの電荷を NanoVNA の外で逃がす |
| 4 | 何度も測るアンテナは、給電点に**放電抵抗** (1 MΩ) を付けたままにする | 中心導体から GND へ DC の逃げ道ができ、電荷がたまらない |
| 5 | 挿すときも外すときも、指で中心導体に触れない。回すのは SMA のナットだけ (0-2) | 帯電した指から中心導体へ直に放電させない |

放電抵抗 1 MΩ と同軸 1 nF の時定数は τ (タウ) = 1 MΩ × 1 nF = **1 ms** (計算値)。
放電抵抗が付いていれば、電荷は繋ぐ前に抜けきっている。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/00-tools/circuit/04-esd-antenna-discharge.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 アンテナの給電点に 1 MΩ の放電抵抗
parts:
  M1:
    type: device
    at: 2,2
    label: NanoVNA
    pins: [CH0, CH1]
    turn: mirror
  R1: resistor 6,1.88 6,3.88 1M
  G1: ground 6,3.88
  A1: antenna 8,1.88
wires:
  - M1.CH0 -| 6,1.88
  - 6,1.88 -- 8,1.88
notes:
  - text 4.5,1 blue center: 同軸ケーブル
```

</details>

- R1 (1 MΩ) は給電点の中心導体と外皮 (GND) の間に付ける。1/4 W の炭素皮膜でよい
- R1 は DC では電荷の逃げ道、高周波では 50 Ω に比べてずっと大きいので
  **ほとんど見えない** (下の図 3)
- 給電点が DC で GND につながったアンテナ (折り返しダイポール、ガンマ整合など)
  は、それ自体が逃げ道になっている。それでも同軸の手元の短絡 (手順 3) はしておく

## 実体配線図

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/00-tools/perfboard/04-esd-antenna-discharge.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
title: 図2 perfboard の放電抵抗 (1 MΩ を T の分岐に付ける)
points:
  GND: b7
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  R1: resistor h10 h7 1M
wires:
  - a10 -- h10
  - h10 -- x10
  - h7 -- GND black
  - 09 -- b9 black
  - b9 -- GND black
  - y9 -- o9 black
  - o9 -- o7 black
  - o7 -- h7 black
```

</details>

J1 に NanoVNA 側の同軸ケーブル、J2 にアンテナの同軸ケーブルをつなぐ。R1 (1 MΩ、1/4 W) は中心導体から GND へ立てて付ける。
アンテナを繋ぎっぱなしにする測定ではこの基板を挟む。T 型の BNC・SMA アダプタの先に抵抗をねじ込んでもよい。
1 MΩ に流れる電流は NanoVNA の出力 (0 dBm 以下) で 1 µA 以下、静電気の放電でも数 µA なので、ユニバーサル基板の範囲に収まる。

## 掃引の設定

計器は VNA。この本の図は NanoVNA-H4 で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

| 項目 | 値 |
| --- | --- |
| 範囲 | 120 MHz〜170 MHz |
| 点数 | 101 |
| 校正 | ケーブルの先 (給電点の手前) で SOLT (1-1) |
| 表示 | S11 の SWR、S11 の X (リアクタンス) |

測るアンテナは、144 MHz 帯のアンテナを R 45 Ω・L 220 nH・C 5.6 pF の直列共振で
表した**等価回路** (共振 143.4 MHz)。その給電点に 1 MΩ の放電抵抗を足した画面。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/00-tools/vna/04-esd-antenna-discharge.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 120M-170M 101
title: 図3 1 MΩ の放電抵抗を付けたままでも SWR は 1.11
dut:
  - shunt R 1M
  - series R 45
  - series L 220n
  - series C 5.6p
  - short
traces:
  - S11 swr
  - S11 x
markers:
  - 143.4M
notes:
  - text 158M 4: 放電抵抗の有無で差が出ない
```

</details>

- 放電抵抗を外した等価回路 (`shunt R 1M` の行を消す) でも、読み値は同じ
  SWR 1.11・X 0.0 Ω になる。1 MΩ ∥ 45 Ω の差は 0.002 Ω で、画面の桁に出ない
- アンテナの読み方 (SWR と X) は 7-1、144 MHz のダイポールは 7-2 で扱う

## 見るべき値

| 見る所 | 値 | 分かること |
| --- | --- | --- |
| 同軸 10 m の容量 | 約 1 nF (目安) | 帯電した同軸は小さなコンデンサ |
| 1 MΩ と 1 nF の時定数 | 1 ms (計算値) | 放電抵抗があれば電荷は一瞬で抜ける |
| 143.4 MHz の SWR (放電抵抗あり) | 1.11 (計算値) | 放電抵抗は測定に影響しない |
| 143.4 MHz の X (放電抵抗あり) | 0.0 Ω (計算値) | 共振点も動かない |
| 放電の後に Load (50 Ω) を測った S11 | 校正したときと同じ | CH0 が傷んでいない (傷むと Load が真ん中からずれる、1-2) |

**静電気で CH0 を傷めると、校正しても値がおかしいままになる。** 挿す前の数秒の
放電で防げる。

## LTspice での確かめ

`sim/04-esd-antenna-discharge.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。1 端子の `dut:` は最後を短絡か開放。LTspice のコイルに付く既定の直列抵抗は 1 µΩ に固定)。理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 図の読み値 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図3 (放電抵抗 1 MΩ あり) | 143.4 MHz | SWR / X | 1.11 / 0.0 Ω | 1.11 / +0.03 Ω | 合う |
| 同 | 120 MHz / 170 MHz | R + jX | — | 45.0 Ω − j71.0 Ω / 45.0 Ω + j67.8 Ω | 追記 (共振から離れると X が効く) |
| 放電抵抗なし | 143.4 MHz | SWR / X | 同じ値 | 1.11 / +0.03 Ω | 合う (1 MΩ ∥ 45 Ω の差 0.002 Ω は桁に出ない) |

</details>

共振 f = 1 / (2π√(220 nH × 5.6 pF)) (π はパイ) = 143.4 MHz も合う。静電気の数字は算術で確かめた: 1 nF × 1 kV = 1 µC、½ × 1 nF × (1 kV)² = 0.5 mJ、
人体モデル 100 pF × 2 kV = 0.2 µC・0.2 mJ、2 kV ÷ 1.5 kΩ ≈ 1.3 A、放電抵抗の時定数 1 MΩ × 1 nF = 1 ms で、表と合う。

## 出典

自作。人体モデルの 100 pF・1.5 kΩ は静電気放電の試験で広く使われる値。

参考: [静電気放電 (Wikipedia)](https://ja.wikipedia.org/wiki/静電気放電)、[Human-body model (Wikipedia)](https://en.wikipedia.org/wiki/Human-body_model)
