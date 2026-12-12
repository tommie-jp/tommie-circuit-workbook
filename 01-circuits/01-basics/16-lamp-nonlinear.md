---
book: circuits
chapter: 1
id: 1-16
title: 電球の非線形 — 抵抗の温度係数
tier: 200
source: 自作
board: BB
---

# 1-16 電球の非線形 — 抵抗の温度係数

1-1 から使ってきた抵抗は、電圧を 2 倍にすれば電流も 2 倍になる (**線形**)。白熱電球はそうならない。
電球のフィラメント (タングステンの細い線) は、電流で 2000 °C 近くまで熱くなって光る。金属の抵抗は温度が上がると増えるので
(**正の温度係数**)、電圧を上げるほど抵抗が増え、電流は電圧ほどには増えない。

- **冷えているとき**の抵抗は、光っているときの **約 1/10**。テスターで測る (電流がほとんど流れず冷えたまま) と 12 Ω (オーム) ほどの電球が、5 V では 120 Ω になる
- そのため、スイッチを入れた瞬間は冷えた抵抗で決まる大きな電流 (**突入電流**) が流れ、フィラメントが温まる数十 ms の間に定格の電流まで下がる。
  電球が切れるのがたいてい「点けた瞬間」なのはこのため
- タングステンの抵抗はおおむね絶対温度の 1.2 乗に比例する (目安)。抵抗の比から、光っているときの温度が見積もれる

この題では、5 V の電球に直列の抵抗を替えて**電圧と電流の関係 (V–I 特性)** を点で描き、スイッチを入れた瞬間の**突入電流**をオシロで撮る。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/circuit/16-lamp-nonlinear.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 電球の V-I 特性と突入電流を測る。RX を替えて点を取り、SW1 で突入を撮る
parts:
  VCC: vcc 2,1 5V
  SW1: button 2,1 4,1
  RX: resistor 4,1 6,1 l=$\mathrm{R_X}$
  LP1: lamp 7,2 7,4
  RS: resistor 7,4 7,6 10
  G1: ground 7,6
  M2: voltmeter 9,2 9,4 l=$\mathrm{CH2}$
  M1: voltmeter 11,4 11,6 l=$\mathrm{CH1}$
  G2: ground 11,6
wires:
  - 6,1 -- 7,1
  - 7,1 -- 7,2
  - 7,2 -- 9,2
  - 7,4 -- 9,4
  - 9,4 -- 11,4
style:
  grid: on
  pitch: 1.2
```

</details>

電源は 5 V の USB の AC アダプタ。`SW1` (押しボタン) を押している間だけ電球に電流が流れる。`RS` (10 Ω) は電流を読む検出抵抗で、
CH1 が `RS` の電圧 (電流 × 10 Ω)、CH2 が電球の両端の電圧 (差動で測る)。`RX` は V–I 特性の点を取るために替える抵抗で、突入電流を撮るときは線 (0 Ω) にする。

- **5 V で光っているとき** (`RX` = 0): 電球には 4.62 V がかかり、38 mA が流れる。抵抗は 4.62 / 0.0383 = **120 Ω**
- **冷えた抵抗** (12 Ω と仮定) と `RS` 10 Ω で決まる、押した瞬間の電流は 5 / 22 = **0.23 A** (定格の約 6 倍)
- `RX` を 470 Ω にすると電流は 10 mA で、電球は 0.22 V・**22 Ω**。ほとんど光らず、抵抗も冷えたときに近い

数は「定格 5 V・40 mA、冷えたとき 12 Ω」の電球を仮定したモデルの計算値 (下の LTspice)。手持ちの電球を先にテスターで測り、比べ方の目安にする。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/breadboard/16-lamp-nonlinear.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 USB-C の 5 V を SW1 から下の RX・LP1・RS へ
board: half
parts:
  J1: usb-c/female e3 e4 e5 e6
  SW1: button @ e9
  RX: resistor h11 h15 l=Rx
  LP1: lamp i15 i19
  RS: resistor h19 h23 10
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3 (Scope のみ)
    pins: [2+, 2-, 1+, 1-]
wires:
  - a3 -- -t3 black
  - a6 -- +t6 red
  - +t9 -- a9 red
  - -t29 -- -b29 black
  - AD.2+ -- j15 blue
  - AD.2- -- j19 green
  - g19 -- g20 orange
  - AD.1+ -- j20 orange
  - j23 -- -b23 black
  - AD.1- -- -b25 black
```

</details>

- **電源**: USB-C の受け口の基板 (`J1`) に 5 V の AC アダプタ (0.5 A 以上) をつなぐ。GND (列 3) を − レールへ、VBUS (列 6) を + レールへ。D+・D− (列 4・5) は使わない
- **押しボタン** `SW1` は溝をまたいで列 9〜11。上のブロックの側 (列 9・11 の上) と下のブロックの側 (列 9・11 の下) が、押したときだけつながる。
  上の列 9 を + レールへつなぐので、押すと下のブロックの列 9・11 に 5 V が来る
- 下のブロックで、`RX` は列 11 から列 15、電球 `LP1` は列 15 から列 19、`RS` は列 19 から列 23、列 23 を下の − レールへ。上下の − レールは列 29 でつなぐ
- CH2 は電球の両端 (2+ が列 15、2− が列 19)。CH1 の 1+ は `RS` の上 (列 19 を列 20 へ渡して)、1− は GND
- **RX を 0 にする**ときは、`RX` を抜いて列 11 と列 15 を線でつなぐ

電流は押した瞬間の 0.23 A (数 ms) が最大で、ブレッドボードの 1 穴のピーク 300 mA 以下。定常では 38 mA。
突入電流の 0.23 A は USB 給電の Supplies の目安 (2 レールで 1 W、5 V で 200 mA) を超えるので、AD3 を守るため電源は USB の AC アダプタにした。AD3 は Scope だけを使う。

## 計器の設定

計器は AD3 の Scope。押した瞬間からの数十 ms の電流の変化を、1 回だけ撮る (Single)。V–I 特性の点はテスターでもよい。

| 項目 | 値 |
| --- | --- |
| Scope CH1 (RS、電流 × 10 Ω) | DC、500 mV/div、Position −3 div |
| Scope CH2 (電球の両端) | DC、1 V/div、Position −3 div |
| 時間 | 10 ms/div、トリガの点を画面の左から 1 目盛 |
| トリガ | CH1 の立ち上がり、0.2 V、Single |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/scope/16-lamp-nonlinear.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 SW1 を押した瞬間 — 電流 (CH1) は 0.23 A から 38 mA へ、電球の電圧 (CH2) は 2.7 V から 4.6 V へ (計算値)
time: 10ms/div
trigger: ch1 rising 200mV at -4div
ch1: {wave: = step(t) * (0.383V + 0.99V * exp(-t/3.03ms) + 0.90V * exp(-t/15.3ms)), range: 500mV/div, position: -3div}
ch2: {wave: = step(t) * 5V - ch1, range: 1V/div, position: -3div}
cursors: [10ms, 50ms]
measure: [vmax]
```

</details>

図3 の CH1 は、押した瞬間に 2.27 V (= 227 mA × 10 Ω、Vmax) まで跳び、10 ms で 0.89 V (89 mA、X1)、50 ms で 0.42 V (42 mA、X2) まで下がる。
CH2 は逆に、冷えた電球の 2.7 V から、温まるにつれて 4.6 V へ上がる。曲線は LTspice のモデルの結果に 2 つの指数を当てはめた形で、時間の目安は電球の大きさで変わる。
もう一度押すと、フィラメントが冷めきる前 (1 秒以内) なら突入電流は小さい。

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| LP1 | 小型電球 (麦球など) | 定格 5 V・40 mA 前後 (6 V 品でもよい)。冷えたときの抵抗をテスターで測っておく |
| RS | 抵抗 (1/2 W) | 10 Ω (定常 15 mW。押した瞬間の 0.5 W は数 ms) |
| RX | 抵抗 (1/4 W) | 22 Ω・47 Ω・100 Ω・220 Ω・470 Ω (V–I 特性の点を取る。突入電流のときは線で 0 Ω) |
| SW1 | タクトスイッチ | 1 個 |
| J1 | USB-C の受け口の DIP 化基板 | 1 個 |
| — | 電源 | 5 V の USB の AC アダプタ (0.5 A 以上)。突入電流が AD3 の Supplies を超えるため |

## 見るべき値

`RX` を替えるたびに SW1 を 1 秒ほど押し続け、落ち着いたところの CH2 (電球の電圧) と CH1 (÷ 10 Ω で電流) を読む。

| RX | 電球の電圧 | 電流 | 電球の抵抗 | フィラメントの温度 (目安) |
| --- | --- | --- | --- | --- |
| 470 Ω | 0.22 V | 10.0 mA | 22 Ω | 約 490 K (220 °C) |
| 220 Ω | 1.03 V | 17.3 mA | 59 Ω | 約 1140 K |
| 100 Ω | 2.18 V | 25.6 mA | 85 Ω | 約 1540 K |
| 47 Ω | 3.21 V | 31.5 mA | 102 Ω | 約 1780 K |
| 22 Ω | 3.88 V | 34.9 mA | 111 Ω | 約 1920 K |
| 0 Ω | 4.62 V | 38.3 mA | 120 Ω | 約 2050 K (1780 °C) |
| 冷えたまま (テスター) | — | — | 12 Ω | 室温 (300 K) |

温度は抵抗の比から R / R<sub>冷</sub> = (T / 300 K)<sup>1.2</sup> で逆算した目安 (仮定のモデルの値)。
電圧を 21 倍 (0.22 → 4.62 V) にしても、電流は 3.8 倍 (10 → 38 mA) にしかならない。電球は「電流をあまり変えない抵抗」として、
発振回路の振幅を整える部品 (4 章のウィーンブリッジ発振回路の振幅の安定化) に古くから使われてきた。

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/graph/16-lamp-nonlinear.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図4 電球の V-I 特性 (計算値) — 抵抗のように直線にならず、上で寝る
x: 電球の電圧 V 0..5
y:
  - 電流 mA 0..50
  - 電球の抵抗 Ω 0..140
lines:
  電球 mA:
    - 0 0
    - 0.218 9.96
    - 1.025 17.28
    - 2.184 25.60
    - 3.206 31.48
    - 3.883 34.90
    - 4.617 38.31
  120 Ω の抵抗 mA: 1000*x/120
  電球の抵抗 Ω:
    - 0 12
    - 0.218 21.9
    - 1.025 59.3
    - 2.184 85.3
    - 3.206 101.8
    - 3.883 111.3
    - 4.617 120.5
notes:
  - mark 4.617
  - mark 1.025
```

</details>

図4 の上の枠は電流で、同じ 4.62 V で同じ電流になる 120 Ω の抵抗の直線と比べてある。下の枠は電球の抵抗で、電圧とともに 12 Ω から 120 Ω まで増える。

## LTspice での確かめ

`sim/16-lamp.cir` で、電球を「抵抗 = 12 Ω × (T / 300 K)<sup>1.2</sup>、放射で逃げる電力 ∝ T<sup>4</sup> − 300<sup>4</sup>、熱の時定数 約 20 ms」のモデルで表し
(仮定。5 V・40 mA 前後になるように係数を決めた。実測ではない)、t = 1 ms に 5 V を入れる .tran を `RX` 6 通りで回した。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 押した瞬間の電流 (RX 0) | 0.23 A | 227 mA | 合う |
| 10 ms 後・50 ms 後の電流 | 89 mA・42 mA | 88.8 mA・42.2 mA | 合う |
| 1 s 後 (RX 0) の電圧・電流・抵抗 | 4.62 V・38.3 mA・120 Ω | 4.617 V・38.31 mA・120.5 Ω | 合う |
| RX 470 Ω の電圧・電流 | 0.22 V・10.0 mA | 0.218 V・9.96 mA | 合う |
| 図4 の点 (RX 22〜220 Ω) | 表の値 | 表の値は LTspice の 1 s 後の値そのもの | 合う |
| RX 220 Ω の突入電流 | (参考) | 20.7 mA → 17.3 mA (冷えた抵抗は 220 Ω に比べ小さく、突入はほとんど無い) | — |

</details>

図3 の曲線は、RX 0 の電流の 11 点に 2 つの指数 (3.0 ms と 15.3 ms) を当てはめたもので、どの点でも 1 mA 以内で LTspice と合う。

## 出典

自作。

参考: [白熱電球 (Wikipedia)](https://ja.wikipedia.org/wiki/白熱電球)、[Incandescent light bulb (Wikipedia)](https://en.wikipedia.org/wiki/Incandescent_light_bulb)、[Temperature coefficient (Wikipedia)](https://en.wikipedia.org/wiki/Temperature_coefficient)
