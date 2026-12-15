---
book: nanovna
chapter: 6
id: 6-9
title: ダイプレクサ
tier: 100
source: 自作
board: PF
device: H4
---

# 6-9 ダイプレクサ

1 本の線に乗った信号を、周波数で 2 つの出口に振り分けるのが**ダイプレクサ**。
入口の 1 点からローパス (LPF) とハイパス (HPF) を枝分かれさせる。
ここでは分かれ目 (クロスオーバー) を 50 MHz にして、短波 (〜30 MHz) を LPF の
出口へ、FM 放送や 144 MHz を HPF の出口へ分ける。

ただの LPF と HPF を並べただけでは、互いの入口のインピーダンスが邪魔をして
分かれ目で整合が崩れる。**2 つを組にしたときに入口が 50 Ω (オーム) になるよう
設計した (相補形の) 組**を作り、1 つずつ測ったときと 2 つ組んだときの違いを見る。

S パラメータを見る題なので、AD3 とオシロの図は使わない (vna の図にする)。

## この実験で確かめる式

片側だけ終端した 3 次バターワースの g 値 (入口の側から) g1 = 1.5、g2 = 1.333、
g3 = 0.5 を使う。LPF と HPF の入口の素子が**どちらも直列**になる並べ方
(LPF は L-C-L、HPF は C-L-C) にすると、クロスオーバーで 2 つの入口の
インピーダンスが足し合って 50 Ω になる。f_c = 50 MHz、R = 50 Ω で:

| 枝 | 入口の直列 (g1) | 真ん中の並列 (g2) | 出口の直列 (g3) |
| --- | --- | --- | --- |
| LPF: L = gR / (2πf_c (π はパイ))、C = g / (2πf_c R) | L1 = 238.7 nH → **220 nH** (E12) | C2 = 84.9 pF → **82 pF** (E12) | L3 = 79.6 nH → **82 nH** (E12) |
| HPF: C = 1 / (2πf_c R g)、L = R / (2πf_c g) | C1 = 42.4 pF → **43 pF** (E24) | L2 = 119.4 nH → **120 nH** (E12) | C3 = 127.3 pF → **130 pF** (E24) |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/06-filters/circuit/09-diplexer.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 ダイプレクサ (上が LPF の枝、下が HPF の枝)
parts:
  J1: sma 2,4 mirror CH0
  L1: inductor 4,2 6,2 220n
  C2: capacitor 7,2 7,4 82p
  L3: inductor 8,2 10,2 82n
  J2: sma 12,2 CH1
  C1: capacitor 4,6 6,6 43p
  L2: inductor 7,6 7,8 120n
  C3: capacitor 8,6 10,6 130p
  J3: sma 12,6 Load
  G1: ground 2,5
  G2: ground 7,4
  G3: ground 12,3
  G4: ground 7,8
  G5: ground 12,7
wires:
  - J1.1 -- 3,4
  - 3,4 -- 3,2 -- 4,2
  - 3,4 -- 3,6 -- 4,6
  - 6,2 -- 7,2 -- 8,2
  - 10,2 -- J2.1
  - 6,6 -- 7,6 -- 8,6
  - 10,6 -- J3.1
  - J1.2 -- 2,5
  - J2.2 -- 12,3
  - J3.2 -- 12,7
```

</details>

- 図は LPF の出口を CH1 につなぎ、HPF の出口を校正キットの Load (50 Ω) で
  終端した測り方。HPF の側を測るときは、CH1 と Load を入れ替える
- 1 つずつ測るときは、測らない側の入口の素子 (L1 か C1) を片ピンだけ外しておく

## 実体配線図

部品面から見た図。3 つの SMA は端面に付ける (J1 は左、J2・J3 は右)。

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/06-filters/perfboard/09-diplexer.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
title: 図2 perfboard に組む (12 行 LPF・8 行 HPF)
parts:
  J1: sma/female-edge a10 011 09
  L1: inductor d12 g12 220n
  C2: capacitor h12 h15 82p
  L3: inductor i12 l12 82n
  J2: sma/female-edge x12 y11
  C1: capacitor d8 g8 43p
  L2: inductor h8 h5 120n
  C3: capacitor i8 l8 130p
  J3: sma/female-edge x8 y7
wires:
  - a10 -- c10
  - c10 -- c12
  - c12 -- d12
  - g12 -- h12
  - h12 -- i12
  - l12 -- x12
  - c10 -- c8
  - c8 -- d8
  - g8 -- h8
  - h8 -- i8
  - l8 -- x8
  - 011 -- b11 black
  - b11 -- b15 black
  - b15 -- h15 black
  - h15 -- s15 black
  - s15 -- s13 black
  - s13 -- y13 black
  - 09 -- b9 black
  - b9 -- b5 black
  - b5 -- h5 black
  - h5 -- s5 black
  - s5 -- s7 black
  - s7 -- y7 black
```

</details>

- 入力の J1 はユニバーサル基板の高さの真ん中 (10 行)、出力の J2 (12 行)・J3 (8 行) は 10 行を挟んで上下に分けた。
  GND は 15 行 (LPF の上) と 5 行 (HPF の下) の 2 本の筋。2 本は左の J1 の凹の
  上下の先端でつながり、右では 15 行が J2 の凹に、5 行が J3 の凹に落ちる。信号の線と交差しないように、
  LPF の並列の C2 は上へ、HPF の並列の L2 は下へ落とした
- 分かれ目 (c10) から LPF と HPF の入口の素子までは短く。ここが長いと、
  2 つの枝の足し合わせがずれる

## 掃引の設定

| 項目 | 値 |
| --- | --- |
| 範囲 | 1 MHz〜200 MHz |
| 点数 | 199 (約 1 MHz おき) |
| 校正 | SOLT (Thru はケーブル 2 本を直結) |
| 表示 | S21 と S11 の Log Mag |

vna フェンスのモデルは部品を 1 列に縦続する形しか書けず、枝分かれした
ダイプレクサ全体は描けない。そこで図は**それぞれの枝を 1 つずつ測ったときの
見えるはずの画面**にし、2 つを組んだときの値は見るべき値の表に計算で書く。
2 枚とも掃引とマーカー (30・50・100 MHz) を同じにする。LPF の枝だけ。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/06-filters/vna/09-diplexer-1.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-200M 199
title: 図3 LPF の枝だけ — 50 MHz で −1.26 dB、S11 は −6 dB (単独では整合しない)
dut:
  - series L 220n
  - shunt C 82p
  - series L 82n
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 30M
  - 50M
  - 100M
```

</details>

HPF の枝だけ。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/06-filters/vna/09-diplexer-2.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-200M 199
title: 図4 HPF の枝だけ — 50 MHz で −1.63 dB、S11 は −5 dB
dut:
  - series C 43p
  - shunt L 120n
  - series C 130p
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 30M
  - 50M
  - 100M
```

</details>

## 見るべき値

計算値 (無損失として)。「1 つずつ」は図3・図4 と同じモデルの値 (30・50・100 MHz はマーカーの読み値)、「組んだとき」は
測らない側の出口を 50 Ω で終端した値 (手で計算した)。

| 周波数 | LPF の S21 (1 つずつ → 組んだとき) | HPF の S21 (1 つずつ → 組んだとき) | 入口の S11 (組んだとき) |
| --- | --- | --- | --- |
| 10 MHz | −0.02 → −0.00 dB | −35.67 → −41.61 dB | −42.4 dB |
| 30 MHz | −0.20 → −0.21 dB | −8.56 → −13.42 dB | −27.8 dB |
| 50 MHz | −1.26 → **−2.59 dB** | −1.63 → **−3.52 dB** | −23.1 dB |
| 100 MHz | −11.86 → −17.05 dB | −0.16 → −0.09 dB | −32.1 dB |
| 150 MHz | −21.98 → −27.73 dB | −0.06 → −0.01 dB | −37.0 dB |

- 1 つずつ測ると、どちらの枝も **50 MHz で入口の S11 が −5〜−6 dB** と整合していない
  (片側だけ終端する設計なので、単独では 50 Ω にならない)
- 2 つを組むと、**入口の S11 は 1〜200 MHz のどこでも −23 dB 以下**になる。
  50 MHz では電力がほぼ半分ずつ (−2.6 dB と −3.5 dB) 2 つの出口に分かれる。
  理想の値 (丸める前) なら両方 −3.01 dB。E12/E24 に丸めたので少しずれる
- 組むと阻止側の減衰も深くなる (30 MHz の HPF は −8.6 → −13.4 dB)。
  もう片方の枝がその周波数の電力を引き受けるから

分かること:

- **ダイプレクサは 2 つのフィルタの組で 1 つの回路**。片方だけ測って
  「整合していない」と判断しない。組んで入口の S11 を見る
- 出口の片方を開放のままにすると、その枝の入口のインピーダンスが変わって
  もう片方の特性が崩れる。**使わない出口も 50 Ω で終端**して測る
- 同じ考え方で、送信機の高調波をフィルタで反射せずに吸収させる
  (HPF の側を 50 Ω の抵抗で終える) 回路が作れる

## LTspice での確かめ

`sim/09-diplexer.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。LTspice のコイルに付く既定の直列抵抗は 1 µΩ (マイクロオーム) に固定)。
理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 図の読み値 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図3 | 30 MHz | S21 / S11 | −0.20 dB / −13.44 dB | −0.20 dB / −13.44 dB | 合う |
| 図3 | 50 MHz | S21 / S11 | −1.26 dB / −6.00 dB | −1.26 dB / −6.00 dB | 合う |
| 図3 | 100 MHz | S21 / S11 | −11.86 dB / −0.29 dB | −11.86 dB / −0.29 dB | 合う |
| 図4 | 30 MHz | S21 / S11 | −8.56 dB / −0.65 dB | −8.56 dB / −0.65 dB | 合う |
| 図4 | 50 MHz | S21 / S11 | −1.63 dB / −5.04 dB | −1.63 dB / −5.04 dB | 合う |
| 図4 | 100 MHz | S21 / S11 | −0.16 dB / −14.46 dB | −0.16 dB / −14.46 dB | 合う |

6 点すべて図の読み値と合う。

「組んだとき」の列は、図の 2 つの枝を入口でつないだ回路 (`sim/09-diplexer-combined.cir`、出口はどちらも 50 Ω で終端) を LTspice で解いて確かめた。

| 周波数 | LPF の S21 (本文) | LPF (LTspice) | HPF の S21 (本文) | HPF (LTspice) | 入口の S11 (本文) | S11 (LTspice) | 判定 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 10 MHz | −0.00 dB | −0.00 dB | −41.61 dB | −41.61 dB | −42.4 dB | −42.4 dB | 合う |
| 30 MHz | −0.21 dB | −0.21 dB | −13.42 dB | −13.42 dB | −27.8 dB | −27.8 dB | 合う |
| 50 MHz | −2.59 dB | −2.59 dB | −3.52 dB | −3.52 dB | −23.1 dB | −23.1 dB | 合う |
| 100 MHz | −17.05 dB | −17.05 dB | −0.09 dB | −0.09 dB | −32.1 dB | −32.1 dB | 合う |
| 150 MHz | −27.73 dB | −27.73 dB | −0.01 dB | −0.01 dB | −37.0 dB | −37.0 dB | 合う |

</details>

## 出典

自作。片側終端のバターワースの g 値は[標準的なフィルタ設計表](https://en.wikipedia.org/wiki/Prototype_filter)による。

参考: [Diplexer (Wikipedia)](https://en.wikipedia.org/wiki/Diplexer)
