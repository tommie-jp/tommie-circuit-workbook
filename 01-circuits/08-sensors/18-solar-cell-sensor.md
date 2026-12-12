---
book: circuits
chapter: 8
id: 8-18
title: 太陽電池を光センサーに
tier: 200
source: 自作
board: BB
---

# 8-18 太陽電池を光センサーに

太陽電池は、面積の大きなフォトダイオードを何枚か直列につないだものである (8-19 の BPW34 と同じ PN 接合)。
電源として使うのが本来の用途だが、光の強さを測るセンサーにもなる。ソーラーガーデンライト (12-10) は、太陽電池の電圧で
昼と夜を見分けて、夜だけ LED を点ける。

太陽電池から光の強さを読むには、**どちらの量を読むか**が大事である。

- **短絡電流** (端子を抵抗の小さな負荷でつないだときの電流): 光の強さに**比例**する。光が 5 倍なら 5 倍
- **開放電圧** (何もつながないときの電圧): 光の強さの**対数**でしか増えない。光が 5 倍でも 2 割ほどしか上がらず、
  暗くなっても、なかなか 0 V に戻らない (接合の容量にたまった電荷が、ダイオードの小さな電流でしか逃げない)

この題では、小型の太陽電池に 100 Ω (オーム) を並べて短絡電流を電圧として読み、Analog Discovery 3 (AD3) の W1 で点滅させた白い LED の光で比べる。
100 Ω を外して開放電圧で読むと、比例しないことと、遅いことも確かめる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/08-sensors/circuit/18-solar-cell-sensor.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 太陽電池 (PV1) に 100 Ω を並べて短絡電流を読む
parts:
  W1: square 2,5 2,7 l=$\mathrm{W1}$
  G0: ground 2,7
  M2: voltmeter 3,3 3,5 l=$\mathrm{CH2}$
  G5: ground 3,5
  R2: resistor 4,3 6,3 220
  D2: led 6,3 6,5 white
  G6: ground 6,5
  PV1: solar 9,3 9,5 l=$\mathrm{PV1}$
  G1: ground 9,5
  R1: resistor 11,3 11,5 100
  G2: ground 11,5
  M1: voltmeter 14,3 14,5 l=$\mathrm{CH1}$
  G3: ground 14,5
wires:
  - 2,5 -- 2,3 -- 3,3 -- 4,3
  - 9,3 -- 11,3 -- 14,3
notes:
  - text 2,8.5 blue left: "D2 (光源) の光を PV1 に当てる (1 cm ほど離して向ける)"
  - text 2,9.5 blue left: "開放電圧を読むときは R1 を外す"
style:
  grid: on
  pitch: 1.2
```

</details>

- **PV1** は小型の太陽電池 (4 セル直列。開放 約 2 V・晴天の短絡 数十 mA の品の目安)。+ 側を CH1 の点、− 側を GND へ
- **R1 (100 Ω)** を並べると、太陽電池の両端の電圧は I × 100 Ω と小さく (0.5 mA で 50 mV)、4 セルの接合のどれも 0.1 V に届かない。
  接合のダイオードにはほとんど電流が流れず、光電流がそのまま R1 を流れる。**CH1 の電圧は光の強さに比例**する
- **R1 を外す**と、太陽電池は AD3 の 1 MΩ だけを相手にする。光電流のほぼ全部が接合のダイオードに流れ、電圧は
  開放電圧 (光の強さの対数) になる
- **応答の速さ**: 太陽電池は接合の面積が大きく、容量も大きい (4 セルで数十 nF と**仮定**)。R1 を並べると時定数は 100 Ω × 50 nF = 5 µs (マイクロ秒) と速いが、
  外すと、暗くなったときに容量の電荷が 1 MΩ とダイオードの小さな電流でしか抜けず、ms から秒の単位で遅れる
- **光源**: W1 の 0〜5 V の方形波で、R2 (220 Ω) を通して白い LED D2 を点滅させる。点いているときの電流は (5 − 3.0) V ÷ 220 Ω ≈ 9 mA で、
  W1 が出せる電流 (10 mA ほど) の内側

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/08-sensors/breadboard/18-solar-cell-sensor.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 太陽電池と 100 Ω を組む (D2 は太陽電池に向けて曲げる)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (W1・CH2)
    pins: [GND, 2+, W1, 2-]
  R2: resistor c22 c26 220
  D2: led b26(A) b28(K) white i=9mA vf=3.0V
  PV1: solar g14 g8
  R1: resistor i14 -b14 100
  SC:
    type: device
    at: bottom
    label: Analog Discovery 3 (CH1)
    pins: [1+, 1-]
wires:
  - AD.GND -- -t2 black
  - -t1 -- -b1 black
  - j8 -- -b8 black
  - AD.W1 -- a22 yellow
  - b22 -- b20 yellow
  - AD.2+ -- a20 blue
  - AD.2- -- -t24 black
  - a28 -- -t28 black
  - h14 -- h17 orange
  - SC.1+ -- j17 orange
  - SC.1- -- -b16 black
```

</details>

- この題は電源を使わない (太陽電池が電源)。AD3 の GND を上の − レールへつなぎ、上下の − レールを左端でつなぐ
- **PV1**: 太陽電池の線を、− 側を `g8` (列 8 は − レールへ)、+ 側を `g14` に挿す。線の無い品は、端子にリード線を半田付けしてから挿す。
  太陽電池そのものはブレッドボードの横に置き、受光面を上に向ける
- **R1**: 列 14 と下の − レールの間に挿す。開放電圧を読むときは R1 だけを抜く
- **光源**: W1 (黄) を `a22`、R2 (列 22〜26) を通して D2 (白、アノード `b26`・カソード `b28`、列 28 は − レールへ)。CH2 (2+) は列 22 から黄の線で延ばした `a20`。
  D2 はピンを長く残して曲げ、太陽電池の受光面の中ほどの上 1 cm に向ける。最初は太陽電池と D2 を箱か手で覆い、部屋の明かりを入れない
- オシロの CH1 (1+、橙) は、列 14 から橙の線で延ばした列 17 (`j17`)
- 電流は D2 の 9 mA (W1 から) だけ。太陽電池の出す電流は 1 mA 以下 (室内の光と LED)

## 計器の設定

計器は AD3。W1 を方形波・100 Hz・振幅 2.5 V・オフセット 2.5 V (0〜5 V)。Scope は CH1 を太陽電池 (列 14)、CH2 を W1 (列 20) にして、
横 2 ms/div、CH1 は 10 mV/div、CH2 は 2 V/div。トリガは CH2 の立ち上がり 2.5 V。Measurements で CH1 の Maximum と Minimum を読む。

見えるはずの画面 (R1 を挿した状態。D2 の光で光電流が 0.5 mA 流れると**仮定**した計算値で、実測ではない)。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/08-sensors/scope/18-solar-cell-sensor.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 R1 (100 Ω) で受けると、光の点滅がそのまま 50 mV の方形波になる
time: 2ms/div
trigger: ch2 rising 2.5V at -4div
ch1: {wave: square 100Hz 25mV offset 25mV, range: 10mV/div, position: -3div}
ch2: {wave: square 100Hz 2.5V offset 2.5V, range: 2V/div, position: 0div}
measure: [vmax, vmin, freq]
cursors: [1ms, 6ms]
```

</details>

- CH1 は CH2 と同じ 100 Hz の方形波で、高さは 50 mV (= 0.5 mA × 100 Ω)。高さを 100 Ω で割った値が、D2 の光による短絡電流
- 手で影を作ると高さが減り、影の濃さに比例する。部屋の明かりを入れると、方形波全体が持ち上がる (室内の光の分の短絡電流)
- **R1 を外す**と、CH1 (縦を 500 mV/div に) は 1 V を超える所まで上がり、D2 が消えても 0 V に戻らない。光電流を 0.1 mA と 0.5 mA で比べると、
  R1 ありでは 10 mV と 50 mV (5 倍)、R1 なしでは約 1.07 V と 1.32 V (2 割増し) にしかならない (下の LTspice の表)
- R1 ありの立ち上がりは 5 µs ほどで、2 ms/div では角が立って見える。R1 なしでは、点いてから 0.2〜0.6 ms かけて上がる

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| PV1 | 小型の太陽電池 (多結晶か単結晶) | 4 セル直列の品 (開放 約 2 V、晴天の短絡 数十 mA の目安)。品の表示を確かめる |
| R1 | 抵抗 (1/4 W) | 100 Ω (晴天の屋外なら 10 Ω に下げる。下の注) |
| R2 | 抵抗 (1/4 W) | 220 Ω |
| D2 | LED (白、光源) | V<sub>F</sub> ≈ 3.0 V。高輝度の 5 mm 品 |
| — | 信号 | AD3 の W1 (0〜5 V・100 Hz の方形波、点灯中 約 9 mA) |

R1 の決め方: 両端の電圧が 1 セルあたり 0.1 V (4 セルで 0.4 V) を超えないようにする。晴天の短絡電流が 40 mA の品なら、
0.4 V ÷ 40 mA = 10 Ω。そのとき R1 の電力は 40 mA × 0.4 V = 16 mW で、1/4 W の半分 (125 mW) の内側。

## 見るべき値

光電流は仮定 (D2 と太陽電池の距離・向き、太陽電池の大きさで大きく変わる)。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| CH1、R1 あり、D2 点灯 (光電流 0.5 mA) | 約 50 mV | 短絡電流 × 100 Ω。光の強さに比例 |
| CH1、R1 あり、光電流 0.1 mA | 約 10 mV | 光が 1/5 なら電圧も 1/5 |
| CH1、R1 あり、D2 消灯 | 約 0 V (部屋の明かりの分だけ浮く) | 光が無ければ短絡電流も 0 |
| CH1、R1 なし、光電流 0.5 mA / 0.1 mA | 約 1.32 V / 約 1.07 V | 開放電圧は光の対数。5 倍で 2 割しか上がらない |
| CH1、R1 なし、D2 が消えて 5 ms 後 | 約 0.48 V (0 V に戻らない) | 接合の容量の電荷が抜けにくい |
| 立ち上がり、R1 あり | 約 11 µs (10〜90 %) | 2.2 × 100 Ω × 50 nF |

## LTspice での確かめ

`sim/18-solar-cell-sensor.cir` で図1 の太陽電池の側を解いた。太陽電池は「光電流 + ダイオード + 接合容量 50 nF」の等価回路で、
ダイオードは 1 セルで「短絡 40 mA のとき開放 0.5 V」になるよう決めた (4 セル直列。どれも仮定)。R1 (100 Ω と 1 MΩ) と光電流 (0.1 mA と 0.5 mA) を `.step` で振った。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| R1 あり、0.5 mA | 約 50 mV | 50.0 mV | 合う |
| R1 あり、0.1 mA | 約 10 mV | 10.0 mV | 合う |
| R1 なし、0.5 mA | 約 1.32 V | 1.322 V | 合う |
| R1 なし、0.1 mA | 約 1.07 V | 1.071 V | 合う (5 倍の光で 1.23 倍) |
| R1 なし、消えて 5 ms 後 | 0 V に戻らない | 0.48 V | 合う |
| 立ち上がり (10〜90 %)、R1 あり | 約 11 µs | 11.2 µs | 合う |
| 立ち上がり (10〜90 %)、R1 なし | 0.2〜0.6 ms | 0.16 ms (0.5 mA)・0.60 ms (0.1 mA) | 合う |

</details>

太陽電池の中の値 (ダイオードの係数・容量) は仮定で、品によって大きく違う。開放電圧の数字は品ごとに変わるが、
「短絡電流は比例し、開放電圧は対数で遅い」という傾向は変わらない。

## 出典

自作。

参考: [太陽電池 (Wikipedia)](https://ja.wikipedia.org/wiki/太陽電池)、[フォトダイオード (Wikipedia)](https://ja.wikipedia.org/wiki/フォトダイオード)
