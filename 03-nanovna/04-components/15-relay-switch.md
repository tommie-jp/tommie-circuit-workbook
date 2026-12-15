---
book: nanovna
chapter: 4
id: 4-15
title: リレー・スイッチの S21
tier: 100
source: 自作
board: PF
device: H4
---

# 4-15 リレー・スイッチの S21

リレーやスイッチは「つながる / 切れる」の 2 つの状態しか持たないように見えるが、
高い周波数では**閉じた接点がインダクタンス**に、**開いた接点がコンデンサ**に見える。
閉じていても通り切らず、開いていても漏れる。信号用のリレー G5V-2 の接点を 3-1 の
直列治具に入れ、閉じた接点の損失と、開いた接点の漏れ (アイソレーション) を S21 で測る。

コイルに電気を流さなくても両方の状態が測れる。G5V-2 は電気を流さないとき
**COM–NC が閉じ、COM–NO が開いている**ので、NC と NO のどちらを CH1 へ出すかで
つなぎ替える。

S パラメータを見る題なので、AD3 とオシロの図は使わない (vna の図にする)。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/circuit/15-relay-switch.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 リレーの接点 (コイルは使わない)
parts:
  J1: sma 2,5 mirror CH0
  K1: relay 6,4 G5V-2
  J2: sma 10,3 CH1
  G1: ground 2,6
  G2: ground 10,4
wires:
  - J1.1 -| K1.COM1
  - K1.NC1 |- J2.1
  - J1.2 -- 2,6
  - J2.2 -- 10,4
notes:
  - text 7,6 center: "閉じた接点 (COM1 と NC1) を測るつなぎ方"
```

</details>

- 図は電気を流さないときの接点。COM1–NC1 が閉じている
- 開いた接点を測るときは、CH1 へ出すピンを NC1 から **NO1** に替える
- コイル (A1・A2) と 2 つ目の接点 (COM2・NC2・NO2) はどこにもつながない

## 実体配線図

G5V-2 は実物を上から見て、切り欠きを左に置いた並びで描く。ピンの名前は胴の外に出る。

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/perfboard/15-relay-switch-1.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
title: 図2 閉じた接点 (COM1–NC1)
unused: [K1.A1, K1.A2, K1.NO1, K1.COM2, K1.NC2, K1.NO2]
points:
  GND: b7
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  K1: relay e13
wires:
  - a10 -- c10
  - c10 -- c9
  - c9 -- h9
  - h9 -- h10
  - j10 -- j9
  - j9 -- n9
  - n9 -- n10
  - n10 -- x10
  - 09 -- b9 black
  - b9 -- GND black
  - y9 -- o9 black
  - o9 -- o7 black
  - o7 -- GND black
```

</details>

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/perfboard/15-relay-switch-2.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
title: 図3 開いた接点 (COM1–NO1)
unused: [K1.A1, K1.A2, K1.NC1, K1.COM2, K1.NC2, K1.NO2]
points:
  GND: b7
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  K1: relay e13
wires:
  - a10 -- c10
  - c10 -- c9
  - c9 -- h9
  - h9 -- h10
  - l10 -- x10
  - 09 -- b9 black
  - b9 -- GND black
  - y9 -- o9 black
  - o9 -- o7 black
  - o7 -- GND black
```

</details>

- 入る線は A1 (e10) のピンを避けて 9 行を回り、下から COM1 (h10) に入る
- 図2 は NC1 (j10) から、NO1 (l10) のピンを避けて 9 行を回って J2 へ。図3 は NO1 (l10) から
  10 行をまっすぐ J2 へ
- 使わないピン (コイルと 2 つ目の接点、図ごとに使わない側の接点) は穴に挿すだけ。
  `unused:` に並べて ERC の「つながっていない」から外した
- 線を回したぶん、治具の線は 3-1 より長い。この長さも閉じた接点のインダクタンスに入って見える

## 掃引の設定

| 項目 | 値 |
| --- | --- |
| 範囲 | 1 MHz〜300 MHz |
| 点数 | 201 |
| 校正 | SOLT。ケーブルの先 (治具の SMA) で Open / Short / Load / Thru |
| 表示 | S21 と S11 の Log Mag (開いた接点は S21 だけ) |
| モデルの仮定 | 閉じた接点 = 15 nH (リレーの中の線と治具の線)、開いた接点 = 1 pF (接点の隙間とピンの間の容量)。どちらも見積もり |

**1. 閉じた接点** — 見えるはずの画面。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/vna/15-relay-switch-1.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-300M 201
title: 図4 閉じた接点 (15 nH) — 300 MHz で S11 が −11.3 dB まで上がる
dut:
  - series R 0 esl 15n
traces:
  - S21 logmag 10dB
  - S11 logmag
markers:
  - 10M
  - 100M
  - 300M
```

</details>

**2. 開いた接点** — 同じ掃引で。S11 は 300 MHz でも −0.15 dB (ほぼ全部が返る) で
0 dB の線から離れないので、漏れの S21 だけを出す。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/vna/15-relay-switch-2.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-300M 201
title: 図5 開いた接点 (1 pF) — 周波数が上がるほど漏れる
dut:
  - series C 1p
traces:
  - S21 logmag
markers:
  - 10M
  - 100M
  - 300M
```

</details>

## 見るべき値

計算値 (モデルから)。

| 周波数 | 閉じた接点の S21 | 閉じた接点の S11 | 開いた接点の S21 (アイソレーション) |
| --- | --- | --- | --- |
| 10 MHz | 0.00 dB | −40.5 dB | −44.0 dB |
| 100 MHz | −0.04 dB | −20.6 dB | −24.1 dB |
| 300 MHz | −0.33 dB | −11.3 dB | −14.6 dB |

分かること:

- **閉じた接点の損失 (S21) は小さいが、反射 (S11) は周波数とともに増える。** 信号用の
  リレーでも、100 MHz を超えると 50 Ω (オーム) の線の一部としては扱えなくなる。図4 の S21 が
  300 MHz まで 0 dB の線からほとんど離れない (0.33 dB) のは意図どおりで、動かないことを見る線
- **開いた接点の漏れは、10 倍の周波数でおよそ 20 dB 増える** (容量の X が 1/10 になる)。
  「切ったつもりでも漏れる」量が周波数で決まる
- 押しボタン・スライドスイッチも同じ治具で測れる。接点の間が広く、ピンの短い物ほど
  アイソレーションがよい。高い周波数を切り替えるなら、専用の RF スイッチや同軸リレーを使う

## LTspice での確かめ

`sim/15-relay-switch.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。LTspice のコイルに付く既定の直列抵抗は 1 µΩ (マイクロオーム) に固定)。
理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 図の読み値 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図4 | 10 MHz | S21 / S11 | 0.00 dB / −40.51 dB | 0.00 dB / −40.51 dB | 合う |
| 図4 | 100 MHz | S21 / S11 | −0.04 dB / −20.55 dB | −0.04 dB / −20.55 dB | 合う |
| 図4 | 300 MHz | S21 / S11 | −0.33 dB / −11.31 dB | −0.33 dB / −11.31 dB | 合う |
| 図5 | 10 MHz | S21 | −44.04 dB | −44.04 dB | 合う |
| 図5 | 100 MHz | S21 | −24.05 dB | −24.05 dB | 合う |
| 図5 | 300 MHz | S21 | −14.65 dB | −14.65 dB | 合う |

</details>

6 点すべて図の読み値と合う。

## 出典

自作。G5V-2 のピンの並びと接点の構成は[オムロンのデータシート G5V-2](https://omronfs.omron.com/en_US/ecb/products/pdf/en-g5v_2.pdf)による。
