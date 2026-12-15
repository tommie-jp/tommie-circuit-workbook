---
book: nanovna
chapter: 3
id: 3-1
title: 直列治具 — 部品を CH0 と CH1 の間に入れる
tier: 50
source: 自作
board: PF
device: H4
---

# 3-1 直列治具 — 部品を CH0 と CH1 の間に入れる

部品 1 つを **CH0 と CH1 の間に直列**に入れて、通り抜ける量 (S21) と跳ね返る量
(S11) を測るための治具。端面の SMA を 2 つ、perfboard の両端に載せる。
部品の章 (第 4 章) とフィルタの章 (第 6 章) で使い回す。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/03-fixtures/circuit/01-series-fixture.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 直列治具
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

- R1 が測る部品 (DUT)。ここでは 100 Ω (オーム) の抵抗を入れて、治具が正しく作れたかを確かめる
- 2 つの SMA の外皮 (GND) は治具の上でつなぐ。つながないと、GND の戻り道が
  ケーブルの外側を回って値が狂う

## 実体配線図

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/03-fixtures/perfboard/01-series-fixture.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
title: 図2 perfboard に端面 SMA を 2 つ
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

- 端面 SMA の凹の腕 (GND) をユニバーサル基板の縁の銅箔に半田付けし、中心導体をユニバーサル基板の穴に通す
- **中心導体から部品までの線はできるだけ短く**。長い線はそのぶんインダクタンスに
  なり、高い周波数で値がずれる (どこまで信じられるかは 3-6 で測る)
- GND は信号の線のすぐ隣の 9 行を 1 本の線で通し、両方の SMA の凹の腕 (09〜y9) をつなぐ。
  帰り道を信号の線と同じ長さに抑えるため
- 5×7 cm のユニバーサル基板の両端に SMA を置くので、線は左が a10〜f10 の 5 穴 (1.27 cm)、右が
  i10〜x10 の 15 穴 (3.81 cm) で、左右が対称でない。8-3 の経験式で見積もると、
  ピンを含めて一直線に並んだ 23 穴の線全体で約 52 nH。長さで割り振ると左が約 11 nH、
  右が約 34 nH で、300 MHz で合わせて約 +j85 Ω になる。値の引き方と、
  対称でないことの扱いは 3-8 で計算する

## 掃引の設定

計器は VNA。この本の図は NanoVNA-H4 で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

| 項目 | 値 |
| --- | --- |
| 範囲 | 1 MHz〜300 MHz |
| 点数 | 101 |
| 校正 | SOLT。ケーブルの先 (治具の SMA に挿す手前) で Open / Short / Load / Thru |
| 表示 | S21 の Log Mag、S11 の Log Mag と Smith チャート |

100 Ω を入れたときに**見えるはずの画面** (理想のモデルから計算した破線)。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/03-fixtures/vna/01-series-fixture.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-300M 101
title: 図3 100 Ω を直列に入れた治具の理想 (平らに −6.02 dB)
dut: series R 100
traces:
  - S21 logmag
  - S11 logmag
  - S11 smith
markers:
  - 10M
  - 300M
notes:
  - text 20M -20dB: S21 も S11 も −6.02 dB で重なる
```

</details>

- S21 と S11 はどちらも −6.02 dB で重なる。Smith では実軸の r = 3 (150 Ω) の 1 点
- 測ったら NanoVNA-Saver で Touchstone (`.s2p`) に保存してこのファイルの隣に置き、
  フェンスに `data: <ファイル名>.s2p` を書き足すと**実測が実線で重なる**
  (読み値の表も実測の値になる)。300 MHz へ向かって破線から離れた所が治具の限界

## 見るべき値

50 Ω 系に直列に Z を入れると、S21 = 2·50 / (2·50 + Z)、S11 = Z / (2·50 + Z)。

| 入れる物 | S21 | S11 | 分かること |
| --- | --- | --- | --- |
| 100 Ω の抵抗 | −6.0 dB | −6.0 dB | 治具が正しく作れている (低い周波数で合えばよい) |
| 太い銅線 (0 Ω) | 0 dB | 小さいほど良い | 治具だけの損失と反射。3-3 のスルー治具と同じ |
| 何も入れない (開放) | 小さいほど良い | 0 dB | SMA どうしの漏れ (容量で高い周波数ほど増える) |

周波数を上げていくと 100 Ω の値が −6.0 dB から離れていく。そこが治具と
部品のリードの限界で、3-6 でその周波数を測って決める。

## LTspice での確かめ

`sim/01-series-fixture.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。1 端子の `dut:` は最後を短絡か開放。LTspice のコイルに付く既定の直列抵抗は 1 µΩ (マイクロオーム) に固定)。理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 図の読み値 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図3 (直列 100 Ω) | 10 MHz・300 MHz | S21 / S11 | −6.02 dB / −6.02 dB | −6.02 dB / −6.02 dB | 合う |
| 同 | 同 | Smith | r = 3 (150 Ω) | 150.0 Ω + j0.0 Ω | 合う |
| 0 Ω (太い銅線) | 10 MHz | S21 / S11 | 0 dB / 検出限界以下 | 0.00 dB / 検出限界以下 | 合う |

</details>

本文の「左が約 11 nH、右が約 34 nH で、300 MHz で約 +j85 Ω」も、(11.3 + 34.0) nH × 2π (π はパイ) × 300 MHz = 85.4 Ω と合う (算術)。

## 出典

自作。

参考: [S パラメータ (Wikipedia)](https://ja.wikipedia.org/wiki/Sパラメータ)、[Network analyzer (electrical) (Wikipedia)](https://en.wikipedia.org/wiki/Network_analyzer_(electrical))
