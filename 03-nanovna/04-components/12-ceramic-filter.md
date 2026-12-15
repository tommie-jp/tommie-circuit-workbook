---
book: nanovna
chapter: 4
id: 4-12
title: セラミックフィルタ / SAW (部品として)
tier: 100
source: 自作
board: PF
device: H4
---

# 4-12 セラミックフィルタ / SAW (部品として)

FM ラジオの中間周波 (10.7 MHz) の**セラミックフィルタ**は、圧電セラミックの機械的な
共振で狭い帯域だけを通す 3 ピンの部品。コイルとコンデンサで組むフィルタ (第 6 章) を
1 個に収めた物として、通す幅と、**50 Ω (オーム) ではない入出力のインピーダンス**の扱いを見る。
同じ考え方の部品に、数百 MHz〜GHz で使う **SAW フィルタ** (表面弾性波) がある。

S パラメータを見る題なので、AD3 とオシロの図は使わない (vna の図にする)。

## 回路図

セラミックフィルタは入出力が **330 Ω** で作られている。50 Ω の NanoVNA にそのまま
繋ぐと、通過帯域の形が崩れる。そこで**直列に 270 Ω** を入れ、フィルタから見た相手を
50 + 270 = 320 Ω (≈ 330 Ω) にする。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/circuit/12-ceramic-filter.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 10.7 MHz のセラミックフィルタを 270 Ω で 330 Ω 系に
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 3,2 5,2 270
  FL1:
    type: ic3
    at: 7,2
    label: SFELF10M7
    pins: [IN, GND, OUT]
  R2: resistor 9,2 11,2 270
  J2: sma 12,2 CH1
  G1: ground 2,3
  G2: ground 7,4
  G3: ground 12,3
wires:
  - J1.1 -- 3,2
  - 5,2 -- FL1.IN
  - FL1.GND -- 7,4
  - FL1.OUT -- 9,2
  - 11,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 12,3
```

</details>

| 部品 | 値 | 注意 |
| --- | --- | --- |
| FL1 | 村田製作所 SFELF10M7FA00-B0 (10.700 MHz ± 30 kHz、3 dB 幅 280 ± 50 kHz、挿入損失 4.0 ± 2.0 dB、入出力 330 Ω) | ピンは ① 入力・② GND・③ 出力 (カタログの外形図。6-12 と同じ) |
| R1・R2 | 270 Ω (E24) | 330 − 50 = 280 Ω に近い E24 |

## 実体配線図

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/perfboard/12-ceramic-filter.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
title: 図2 セラミックフィルタと 270 Ω 2 本
points:
  GND: b7
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  R1: resistor b10 f10 270
  FL1: ic3 g10 h10 i10 SFELF10M7
  R2: resistor j10 n10 270
wires:
  - a10 -- b10
  - f10 -- g10
  - i10 -- j10
  - n10 -- x10
  - h10 -- h7 black
  - 09 -- b9 black
  - b9 -- GND black
  - GND -- h7 black
  - h7 -- o7 black
  - y9 -- o9 black
  - o9 -- o7 black
```

</details>

- FL1 の真ん中のピン (h10) を 7 行の GND へ最短で落とす。GND のピンが長いと、帯域の外の
  減衰が浅くなる (入力と出力が GND の線を通して結合する)
- R1・R2 はフィルタのピンのすぐ隣に。フィルタから見た 330 Ω の相手はこの抵抗の位置で決まる

## 掃引の設定

| 項目 | 値 |
| --- | --- |
| 範囲 | 10.3 MHz〜11.1 MHz (中心 10.7 MHz、幅 800 kHz。3 dB 幅の約 3 倍。これより広げると S11 の X の振れが目盛を決め、R の山が潰れる) |
| 点数 | 401 |
| 校正 | SOLT。ケーブルの先 (治具の SMA) で Open / Short / Load / Thru |
| 表示 | S21 の Log Mag と S11 の R・X |
| モデルの仮定 | 等価回路。フィルタを 330 Ω 系の 2 段バターワース (中心 10.7 MHz・幅 280 kHz) とし、損失は入れない |

見えるはずの画面 (R1・R2 も入れた理想のモデル)。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/vna/12-ceramic-filter.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 10.3M-11.1M 401
title: 図3 セラミックフィルタの等価回路 — 中心 10.7 MHz で −16.1 dB、幅 280 kHz
dut:
  - series R 270
  - series L 265.3u
  - series C 0.834p
  - shunt L 90.83n cp 2.436n
  - series R 270
traces:
  - S21 logmag
  - S11 r
  - S11 x
markers:
  - 10.56M
  - 10.7M
  - 10.84M
notes:
  - band 10.56M 10.84M
```

</details>

## SAW フィルタ

SAW フィルタ (315 MHz・433.92 MHz などの受信機の前段用) も同じ考え方で測れる。

- ほとんどが**面実装** (数 mm 角) なので、変換基板に載せてから 3-1 の治具に挿す
- 多くは入出力が 50 Ω で作られていて、270 Ω のような抵抗は要らない (データシートで確かめる)
- 周波数が高いぶん、治具の線の長さが効く。**3-6 で見た治具の限界 (300 MHz くらい) に
  近い**ので、ポート延長 (3-7) か De-embedding (3-8) を入れてから読む

## 見るべき値

計算値 (等価回路と R1・R2 から)。

| 周波数 | S21 | S11 の R + jX | 読み方 |
| --- | --- | --- | --- |
| 10.56 MHz | −19.2 dB | 380.6 Ω − j316.4 Ω | 帯域の下の端 (中心から −3 dB) |
| 10.7 MHz | −16.1 dB | 590.0 Ω − j0.1 Ω | 中心 |
| 10.84 MHz | −19.1 dB | 381.6 Ω + j312.5 Ω | 帯域の上の端 (中心から −3 dB) |

- **中心でも S21 は −16.1 dB。** 270 Ω の抵抗 2 本で電力の多くを熱にしている
  (フィルタから見た相手を 330 Ω にするための代償。S21 = 50 / 320 = 0.156)。実物はこれにフィルタ自身の挿入損失
  (カタログで 4.0 ± 2.0 dB) が加わり、理想の破線より下に出る
- **帯域の幅は中心の値から 3 dB 下がった所で読む** (0 dB からではない)。
  データシートの「3 dB 帯域幅」と比べる
- **S11 は中心でも小さくならない。** 270 Ω で合わせたのはフィルタの側で、NanoVNA の
  50 Ω から見ると中心で 590 Ω (270 + 320) の負荷のまま (S11 は −1.5 dB)。S11 を小さくしたいなら 50 Ω と 330 Ω の
  間を L 型の整合回路 (7-4) にする
- 270 Ω を外して 50 Ω に直に繋ぐと、帯域の中に山と谷 (リップル) が出て幅も変わる。
  外して測り比べると、**相手のインピーダンスで形が変わる部品**だと分かる

## LTspice での確かめ

`sim/12-ceramic-filter.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。LTspice のコイルに付く既定の直列抵抗は 1 µΩ (マイクロオーム) に固定)。
理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 図の読み値 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図3 | 10.56 MHz | S21 / R / X | −19.17 dB / 380.6 Ω / −316.4 Ω | −19.17 dB / 380.6 Ω / −316.4 Ω | 合う |
| 図3 | 10.7 MHz | S21 / R / X | −16.12 dB / 590.0 Ω / −0.1 Ω | −16.12 dB / 590.0 Ω / −0.0522 Ω | 合う |
| 図3 | 10.84 MHz | S21 / R / X | −19.11 dB / 381.6 Ω / 312.5 Ω | −19.11 dB / 381.6 Ω / 312.5 Ω | 合う |

</details>

3 点すべて図の読み値と合う。

## 出典

自作。SFELF10M7FA00-B0 の値 (中心 10.700 MHz ± 30 kHz、3 dB 帯域幅 280 ± 50 kHz、
挿入損失 4.0 ± 2.0 dB、入出力 330 Ω) とピンの並びは、村田製作所のカタログ
「CERAFIL (Filters/Traps/Discriminators) for Audio/Visual」(Cat.No.P50E) による。

参考: [Wikipedia「圧電」](https://ja.wikipedia.org/wiki/圧電)
