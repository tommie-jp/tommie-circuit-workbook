---
book: denken
chapter: 6
id: 6-11
title: 差動増幅と同相除去
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 6-11 差動増幅と同相除去

トランジスタ 2 個のエミッタをつなぎ、1 本の抵抗 (テール抵抗 R_E) で負の電源へ落とすと、
**2 つのベースの電圧の差**だけを大きく増幅し、2 つに共通に乗った電圧 (同相の信号) はほとんど
増幅しない回路になる。これが**差動増幅回路**で、OP アンプの入口もこの形である。
差の信号 (差動入力) と共通の信号 (同相入力) を順に加え、増幅度の比 (**同相除去比 CMRR**) を測る。
回路の教科書の 2-6 では同じ差動対で電流の振り分けを LED で見た。ここでは小さな交流の増幅度を数で見る。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| I_C1 = I_C2 ≒ (0 − V_BE − V_EE) / (2 R_E) | 動作点。ベースが 0 V のとき、テールの電流を 2 個で半分ずつ分ける |
| r_e = V_T / I_C (V_T ≒ 26 mV) | エミッタの小信号の抵抗 |
| A_d (片側) = R_C / (2 r_e) | 差動入力 v_d = v_B1 − v_B2 に対する、片方のコレクタの増幅度。両方のコレクタの差を出力にすると 2 倍 |
| A_c (片側) ≒ −R_C / (2 R_E) | 同相入力に対する、片方のコレクタの増幅度。R_E が大きいほど小さい |
| CMRR = A_d / A_c、[dB] では 20 log₁₀ (A_d / A_c) | 差をどれだけ選んで増幅するか。大きいほどよい |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/06-electronics/circuit/11-differential-amp-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 差動対 (差動のつなぎ方)。B1 に W1、B2 は GND
parts:
  VCC: vcc 7,1 5V
  RC1: resistor 5,1 5,3 4.7k
  RC2: resistor 9,1 9,3 4.7k
  Q1: npn 5,5 2SC1815
  Q2: npn 9,5 mirror
  RE: resistor 7,7 7,10 4.7k
  VEE: vee 7,10 5V
  V1: sine 2,6 2,9 0.01 l=$\mathrm{W1}$
  G1: ground 2,9
  G2: ground 11,7
wires:
  - 5,1 -- 9,1
  - 5,3 -- Q1.C
  - 9,3 -- Q2.C
  - Q1.E -- 5,7
  - Q2.E -- 9,7
  - 5,7 -- 9,7
  - 2,6 |- Q1.B
  - Q2.B -| 11,7
notes:
  - text 4.4,3.5 blue: C1
  - text 10,3.5 blue: C2 (CH2)
  - text 3,4.6 blue: B1 (CH1)
  - text 10.5,4.6 blue: B2
style:
  standard: jis
  grid: on
```

</details>

- Q1・Q2 は 2SC1815 (2 個は同じランクのものを選ぶ。図1 は Q1 だけに型番を書いた)。R_C1 = R_C2 = 4.7 kΩ (キロオーム)、R_E = 4.7 kΩ
- 電源は AD の Supplies の +5 V と −5 V (両電源。ベースを 0 V に置けるので、入力に直流を足さなくてよい)
- 動作点 (計算値): テールの電流 (5 V − 0.62 V) / 4.7 kΩ = 0.93 mA、各コレクタ 0.47 mA、
  コレクタの電圧 5 V − 0.47 mA × 4.7 kΩ = 2.82 V
- B2 は線 1 本で、**差動のとき GND**、**同相のとき B1** につなぎ替える (図1 は差動、図1b は同相のつなぎ方)
- W1 の電流はベースの電流 (数 µA (マイクロアンペア)) だけで、10 mA よりずっと小さい

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/06-electronics/circuit/11-differential-amp-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1b 同相のつなぎ方。B2 を B1 につなぎ替える
parts:
  VCC: vcc 7,1 5V
  RC1: resistor 5,1 5,3 4.7k
  RC2: resistor 9,1 9,3 4.7k
  Q1: npn 5,5 2SC1815
  Q2: npn 9,5 mirror
  RE: resistor 7,7 7,10 4.7k
  VEE: vee 7,10 5V
  V1: sine 2,6 2,9 1 l=$\mathrm{W1}$
  G1: ground 2,9
wires:
  - 5,1 -- 9,1
  - 5,3 -- Q1.C
  - 9,3 -- Q2.C
  - Q1.E -- 5,7
  - Q2.E -- 9,7
  - 5,7 -- 9,7
  - 2,6 -- 2,5 -- 3,5
  - 3,5 -- Q1.B
  - 3,5 -- 3,12 -- 11,12
  - Q2.B -| 11,12
notes:
  - text 4.4,3.5 blue: C1
  - text 10,3.5 blue: C2 (CH2)
  - text 3,4.6 blue: B1 (CH1)
  - text 10.5,4.6 blue: B2
style:
  standard: jis
  grid: on
```

</details>

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/06-electronics/breadboard/11-differential-amp.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery (差動のつなぎ方)
board: half
parts:
  Q1: transistor e6(B) e7(C) e8(E) 2SC1815 cap=below
  Q2: transistor e12(E) e13(C) e14(B) 2SC1815 cap=below
  RC1: resistor a7 +t7 4.7k cap=right
  RC2: resistor a13 +t13 4.7k cap=left
  RE: resistor j10 -b10 4.7k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V-, GND, V+, W1, 1+, 1-, 2-, 2+]
wires:
  - AD.V- -- -b1 purple
  - AD.GND -- -t2 black
  - AD.V+ -- +t3 red
  - AD.1+ -- b6 orange
  - AD.W1 -- a6 yellow
  - AD.1- -- -t9 black
  - AD.2- -- -t11 black
  - AD.2+ -- a16 blue
  - c8 -- c10 green
  - d12 -- d10 green
  - e10 -- f10 green
  - b13 -- b16 blue
  - c7 -- c4 green
  - a14 -- -t14 black
notes:
  - text small: 下の − のレールは −5 V (AD の V−)。GND ではない
  - text small: 同相のときは a14 の線を抜き、c14 と c6 を線でつなぐ。差の出力を見るときは AD.2− を a4 (C1) へ
```

</details>

- Q1 は平らな面を奥に向けて、左から B (6 列)・C (7 列)・E (8 列)。Q2 は平らな面を手前に向けて、
  左から E (12 列)・C (13 列)・B (14 列)。2 つのエミッタは緑の線で 10 列に集め、溝を渡って
  下の段の 10 列から R_E を下の − のレール (−5 V) へ
- R_C1 (7 列)・R_C2 (13 列) は + のレール (+5 V) から。C1 は緑の線で 4 列に、C2 は青い線で 16 列に引き出す
- B2 (14 列) は黒い線で GND のレールへ (差動)。CH1 (1+) は B1 (6 列)、CH2 (2+) は C2 (16 列)
- **下の − のレールは −5 V にした** (上の − のレール (GND) とつながない)。AD の V− は紫の線で左端から入れる

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V、V− = −5 V |
| Wavegen | 差動: W1 Sine、1 kHz、Amplitude 10 mV、Offset 0 V。同相: Amplitude 1 V |
| Scope | CH1 = B1 (入力。差動は 5 mV/div、同相は 500 mV/div)、CH2 = C2 (差動は 200 mV/div・Offset −3.22 V、同相は 500 mV/div・Offset −3.82 V。どちらも中央から 2 目盛下がコレクタの直流 2.82 V)。Time base 200 µs/div、Trigger は CH1 の立ち上がり 0 V |
| 差の出力 | CH2 の 2− を GND から C1 (4 列) に替えると、CH2 は C2 − C1 になる (AD の入力は差動) |
| Measure | CH1・CH2 の Peak-Peak。Average を 16 回掛ける |

測るのは次の 4 回。

| 回 | B2 | W1 の振幅 | CH2 (2+ / 2−) |
| --- | --- | --- | --- |
| 1 | GND (差動) | 10 mV | C2 / GND |
| 2 | GND (差動) | 10 mV | C2 / C1 |
| 3 | B1 (同相) | 1 V | C2 / GND |
| 4 | B1 (同相) | 1 V | C2 / C1 |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/06-electronics/scope/11-differential-amp-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 1 回目 (差動) — 20 mVpp の入力が C2 で 0.79 Vpp (約 40 倍)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 10mV, range: 5mV/div, position: 2div}
ch2: {wave: ch1 | gain 39.7 | offset 2.82V, range: 200mV/div, position: -16.1div}
measure: [vpp, avg]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/06-electronics/scope/11-differential-amp-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 3 回目 (同相) — 2 Vpp の入力が C2 で 0.99 Vpp (約 0.5 倍、上下が逆)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div, position: 2div}
ch2: {wave: ch1 | gain -0.495 | offset 2.82V, range: 500mV/div, position: -7.64div}
measure: [vpp, avg]
expect:
  - match: CH2 の振れは
    why: CH1 と重ならないよう、CH2 を図3 より粗い 500 mV/div にして下へ寄せた
```

</details>

図3 の入力は図4 の 1/100 なのに、出力は同じくらいの大きさになる。これが「差は増幅し、共通分は増幅しない」の意味である。
CH2 は 2.82 V を中心から 2 目盛下に置き、CH1 と重ならないようにした。図4 は CH2 を 500 mV/div にしてある (図3 の 200 mV/div では画面に収まらない)。

### オシロスコープと信号発生器

| AD | 汎用の計器 |
| --- | --- |
| W1 | FG の OUT。Sine、1 kHz、差動は **20 mVpp**、同相は **2 Vpp**、Offset 0 V、出力は High-Z |
| V+ / V− | 2 出力の安定化電源で ±5 V。電流制限は各 10 mA (この回路の電流は 1 mA ほど) |
| 1+ | CH1 の先端を 6 列 (B1)、グランドクリップを GND のレール |
| 2+ | CH2 の先端を 16 列 (C2)、グランドクリップを GND のレール。**AC 結合**にして 200 mV/div |
| 差の出力 | 汎用のオシロは差動で測れない。CH1 を 16 列 (C2)、CH2 を 4 列 (C1) に当て、Math の CH1 − CH2 で読む。入力の振幅は FG の表示で読む |

- 20 mVpp は CH1 で読みにくい。FG の表示の値を入力として使う (B1 には電流がほぼ流れず、FG の 50 Ω (オーム) による低下は無い)
- 4 回目の差 (数 mVpp) は、2 本のプローブの倍率の違い (1 % で約 10 mV) に埋もれる。倍率を合わせてから測る

## 見るべき値

計算値 (LTspice。2SC1815 は代用のモデルで、2 個は同じ特性)。式の値も添える。

| 回 | 入力 | CH2 | 増幅度 | dB | 式での値 |
| --- | --- | --- | --- | --- | --- |
| 1 (差動、片側) | 20 mVpp | 0.79 Vpp (同じ向き) | 40 | 32.0 dB | R_C / (2 r_e) = 4.7k / (2 × 55 Ω) = 42 |
| 2 (差動、差の出力) | 20 mVpp | 1.60 Vpp | 80 | 38.1 dB | 片側の 2 倍 |
| 3 (同相、片側) | 2 Vpp | 0.99 Vpp (逆向き) | 0.49 | −6.1 dB | R_C / (2 R_E) = 0.5 |
| 4 (同相、差の出力) | 2 Vpp | ほぼ 0 | ほぼ 0 | — | 2 つの側がそろっていれば 0。部品の差だけ残る |

CMRR (片側の出力) = 40 / 0.49 = 80 (**38 dB**)。差の出力では 4 回目が部品のばらつきで決まり、R_C が 1 % 違うと
同相の増幅度は 0.5 × 0.01 = 0.005 ほど (目安) で、CMRR は 80 / 0.005 = 16,000 (84 dB) ほどになる。

分かること:

- **差動増幅は、2 つの入力に共通に乗った電圧を捨てる。** 長い線に乗る雑音や電源のゆれは 2 本に同じように乗るので、
  差を取る回路ではほとんど出てこない。センサーの信号を差動で運ぶのはこのため
- 片側の出力の同相の増幅度は R_C / (2 R_E)。R_E を大きくするほど CMRR が上がる。抵抗の代わりに定電流回路
  (回路の教科書の 2-9 などの定電流源) を使うと、R_E がとても大きいのと同じになる
- 差の出力 (2 つのコレクタの差) を取ると、同相の分は左右で打ち消し合う。残るのは左右の部品の差だけ。OP アンプの
  CMRR が 80〜100 dB と大きいのは、1 枚のシリコンの上で左右をそろえているから
- 入力の差を ±50 mV より大きくすると、電流がほとんど片側に寄って頭打ちになる (回路の教科書の 2-6)。
  差動の入力を 10 mV にとどめたのはこのため

## LTspice での確かめ

`sim/11-differential-amp.cir` で、2SC1815 の代用モデル (6-8 と同じ。h_FE = 250 と仮定、実測ではない) の差動対を
±5 V で動かし、差動 (図1、振幅 10 mV、B2 = GND) と、`-cm.cir` で同相 (図1b、振幅 1 V、B2 = B1) を 1 回ずつ走らせた。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| テールの電流 / C2 の直流 | 0.93 mA / 2.82 V | 0.933 mA / 2.817 V | 合う |
| 1 回目 C2 (差動、片側) | 0.79 Vpp | 0.794 Vpp | 合う |
| 2 回目 C2 − C1 (差動) | 1.60 Vpp | 1.598 Vpp | 合う |
| 3 回目 C2 (同相、片側) | 0.99 Vpp | 0.989 Vpp | 合う |
| 4 回目 C2 − C1 (同相) | ほぼ 0 | 0 V (2 個が同じモデルなので) | 合う |

</details>

式の 42 倍と LTspice の 40 倍の差は、モデルのベースとエミッタの抵抗 (RB = 30 Ω、RE = 1 Ω) が r_e に足される分と、
10 mV の入力で差動対が少し曲がり始める分である。

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen・Supplies・Scope の節)。

参考: [差動増幅回路 (Wikipedia)](https://ja.wikipedia.org/wiki/差動増幅回路)
