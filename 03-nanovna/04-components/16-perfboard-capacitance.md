---
book: nanovna
chapter: 4
id: 4-16
title: perfboard のパターンの容量
tier: 100
source: 自作
board: [PF, BB]
device: H4
---

# 4-16 perfboard のパターンの容量

perfboard の上で**つながっていない 2 本の線**も、並んで走ればコンデンサになる。
この容量が、自作 Open (3-4) を理想の開放からずらし、フィルタ (第 6 章) の小さな容量に
足され、開いたスイッチ (4-15) の漏れを増やす。3-1 の直列治具で、CH0 から出た線と
CH1 から出た線を 2 穴離して並べ、その間の容量を S21 で読む。

S パラメータを見る題なので、オシロの図は使わない (vna の図にする)。

## 回路図

2 本の線の間の容量をコンデンサ C1 として描いた等価回路。部品は何も挿さない。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/circuit/16-perfboard-capacitance.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 並んだ 2 本の線は小さなコンデンサ (等価回路)
parts:
  J1: sma 2,2 mirror CH0
  C1: capacitor 4,2 6,2 0.5p
  J2: sma 8,2 CH1
  G1: ground 2,3
  G2: ground 8,3
wires:
  - J1.1 -- 4,2
  - 6,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
notes:
  - text 5,1 center: 線どうしの容量
```

</details>

## 実体配線図

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/perfboard/16-perfboard-capacitance.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
title: 図2 2 穴離して並べた 2 本の線 (つなげない)
unused: [J1.1, J2.1]
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
wires:
  - a10 -- m10
  - x10 -- x12
  - x12 -- d12
  - 09 -- y9 black
notes:
  - box d12 m10 blue
  - text h20: 並んだ 10 穴 (約 2.3 cm)
```

</details>

- 10 行 (CH0 側) と 12 行 (CH1 側) の線が、d〜m 列の 10 穴ぶん 2 穴 (5.08 mm) 離れて並ぶ。
  **2 本はどこでもつながっていない**。線はどちらも 0.5 mm のスズめっき線をユニバーサル基板に沿わせる
- 先に**線を張らない治具 (SMA だけ)** を測っておく。SMA どうしの漏れ (3-1 の「何も入れない」)
  が基準で、線を張って増えたぶんが線どうしの容量
- 間隔を 1 穴 (2.54 mm、12 行の代わりに 11 行) にしたときも測って比べる
- 2 本の線は片方の端が浮いている。部品をつながないのがこの題の中身なので、
  J1・J2 の中心導体は `unused:` に並べて、検査 (ERC) の「つながっていない」から外してある

## ブレッドボードと比べる

同じ測り方で、**ブレッドボードの隣り合う 2 列**も測って比べる。ブレッドボードの列は長い金属の板で、隣の列の板と
約 1.5 cm 並んで走る。perfboard の細い線 2 本より、向かい合う金属がずっと広い。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/breadboard/16-perfboard-capacitance.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図3 隣り合う 2 列に CH0 と CH1 の線を挿す (つなげない)
board: half
parts:
  P0:
    type: device
    at: top
    label: CH0 (SMA 変換基板)
    pins: [GND, RF]
  P1:
    type: device
    at: top
    label: CH1 (SMA 変換基板)
    pins: [GND, RF]
wires:
  - P0.GND -- -t1 black
  - P1.GND -- -t2 black
  - P0.RF -- e10 orange
  - P1.RF -- e11 yellow
```

</details>

- 10 列と 11 列は**どこでもつながっていない**。SMA の変換基板から出る線は 5 cm 以下にし、両方の線は離して挿す
- 校正と掃引の設定は perfboard と同じ。線を挿さない状態 (変換基板だけ) を先に測って基準にする
- 2.5 pF は [8-2](../../02-analog-discovery/08-breadboard-limits/02-row-capacitance.md) の列間容量の値 (仮定)。
  読んだ |S21| から 4-9 と同じ式で C を出し、perfboard の約 0.5 pF と比べる
- perfboard の 8-7 では、この差を AD3 の入力容量が隠していた。VNA の 50 Ω (オーム) の系なら、**差がそのまま S21 に出る**

計算値 (直列治具、S21 = 100 / (100 + 1/(jωC (ω はオメガ))))。

| 周波数 | perfboard 2 穴 (0.5 pF) | perfboard 1 穴 (0.7 pF) | ブレッドボード (2.5 pF) |
| --- | --- | --- | --- |
| 10 MHz | −50.1 dB | −47.1 dB | −36.1 dB |
| 100 MHz | −30.1 dB | −27.1 dB | −16.2 dB |
| 300 MHz | −20.6 dB | −17.7 dB | −7.4 dB |

- 1 穴の 0.7 pF は、上の式で D = 2.54 mm (arccosh(5.08) ≈ 2.31、C' ≈ 0.30 pF/cm)、長さ約 2.3 cm とした見積もり
- 100 MHz で、ブレッドボードは perfboard より **約 14 dB (5 倍) 多く漏れる**。
  読む周波数は 100 MHz がよい。300 MHz では変換基板の線のインダクタンスが乗り、容量だけの比べでなくなる
- 銅張り基板では、線の下に GND の面があるので向かいの線へは漏れにくい。島と GND 面の容量は 3-11、面で GND を取る差は 9-3 で扱う

## 容量の見積もり

平行な 2 本の線 (直径 d、中心の間隔 D) の、長さ 1 m あたりの容量は

```text
C' = π ε0 εeff / arccosh(D / d)
```

d = 0.5 mm、D = 5.08 mm で arccosh(10.2) ≈ 3.01。線の半分が空気、半分が基板
(紙フェノールやガラスエポキシ、比誘電率 4〜5) に接しているので εeff (ε はイプシロン) ≈ 2.5 と仮定すると、
C' ≈ 23 pF/m = 0.23 pF/cm。並んだ約 2.3 cm (10 穴の 9 間隔) で **約 0.5 pF** (見積もり)。

## 掃引の設定

| 項目 | 値 |
| --- | --- |
| 範囲 | 1 MHz〜300 MHz |
| 点数 | 201 |
| 校正 | SOLT。ケーブルの先 (治具の SMA) で Open / Short / Load / Thru |
| 表示 | S21 の Log Mag と位相 |

0.5 pF のときに見えるはずの画面 (直列治具に 0.5 pF)。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/vna/16-perfboard-capacitance.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-300M 201
title: 図4 0.5 pF の漏れ — 300 MHz で S21 は −20.6 dB
dut:
  - series C 0.5p
traces:
  - S21 logmag
  - S21 phase 2deg at 90deg
markers:
  - 10M
  - 100M
  - 300M
```

</details>

## 見るべき値

計算値。直列治具の S21 = 100 / (100 + 1/(jωC))。読んだ |S21| から 4-9 と同じ式で C を出す。

| 周波数 | 0.5 pF の X | S21 (計算値) | 位相 |
| --- | --- | --- | --- |
| 10 MHz | −31.8 kΩ | −50.1 dB | +89.8° |
| 100 MHz | −3.18 kΩ | −30.1 dB | +88.2° |
| 300 MHz | −1.06 kΩ | −20.6 dB | +84.6° |

分かること:

- **1 pF に満たない容量でも、300 MHz では −20 dB 台まで漏れる。** 300 MHz で 0.5 pF は
  約 1 kΩ しかない
- 位相は 300 MHz でも +84.6° で、+90° の近くからほとんど動かない。図4 の位相の線が
  平らなのは意図どおりで、**漏れの相手が容量だけ** (抵抗やコイルが混ざらない) という印
- 同じ漏れが、3-4 の自作 Open では「右端から時計回りに回る」ずれに、開いたスイッチ
  (4-15) ではアイソレーションの悪化になる
- 高い周波数の線どうしは**離す**、間に**GND の線を通す** (容量は GND へ逃げ、向かいの線へは
  漏れにくくなる)。治具の入力と出力の線をユニバーサル基板の両端に離して置くのはこのため
- 低い周波数 (10 MHz) では −50 dB と小さく、SMA どうしの漏れと区別しにくい。
  **容量は高い周波数で読む**

## LTspice での確かめ

`sim/16-perfboard-capacitance.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。LTspice のコイルに付く既定の直列抵抗は 1 µΩ (マイクロオーム) に固定)。
理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 図の読み値 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図4 | 10 MHz | S21 / S21 位相 | −50.06 dB / 89.82° | −50.06 dB / 89.8° | 合う |
| 図4 | 100 MHz | S21 / S21 位相 | −30.06 dB / 88.20° | −30.06 dB / 88.2° | 合う |
| 図4 | 300 MHz | S21 / S21 位相 | −20.55 dB / 84.62° | −20.55 dB / 84.6° | 合う |

</details>

3 点すべて図の読み値と合う。

## 出典

自作。平行 2 線の容量の式は電磁気学の教科書にある一般的なもの。

参考: [Wikipedia「寄生容量」](https://ja.wikipedia.org/wiki/寄生容量)、[Wikipedia「ユニバーサル基板」](https://ja.wikipedia.org/wiki/ユニバーサル基板)
