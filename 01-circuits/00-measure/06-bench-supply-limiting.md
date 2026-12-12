---
book: circuits
chapter: 0
id: 0-6
title: 安定化電源とファンクションジェネレータ — 電流制限を掛けて実験する
tier: 100
board: BB
source: 自作
era: 今
---

# 0-6 安定化電源とファンクションジェネレータ — 電流制限を掛けて実験する

実験用の安定化電源 (ラボ電源) は電圧を決めるだけでなく、**電流制限**を掛けられる。
負荷 (電源につないだ回路) が軽い、つまり抵抗が大きく流れる電流が小さいうちは、決めた電圧を
そのまま出す **CV** (Constant Voltage、定電圧) で動く。電流が制限値に達すると、電圧を下げてでも
電流を制限値に抑える **CC** (Constant Current、定電流) に切り替わる。配線を間違えたときの
保険として、電源を入れる前に**電流制限を低めに決めておく**のが実験の作法。
この題では、その切り替わりを負荷の抵抗を変えて確かめ、ファンクションジェネレータ
(決まった形の波を出す信号発生器。以下 FG) と組み合わせて回路を動かす。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/00-measure/circuit/06-bench-supply-limiting-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 安定化電源の CV / CC の切り替わり
parts:
  V1:
    type: device
    at: 2,2
    label: PSU
    pins: ["+", "-"]
    turn: mirror
  RL: resistor-var 4,2 4,4 1k
  G1: ground 4,4
wires:
  - V1.+ -| 4,2
  - V1.- -| 3,4
  - 3,4 -- 4,4
style:
  grid: on
  pitch: 1.2
```

</details>

図1 の電源を **5 V、電流制限 10 mA** に設定し、負荷 `RL` (1 kΩ (キロオーム) の可変抵抗) を 1 kΩ と 100 Ω に
合わせて、出力の電圧を電源の表示かテスターで読む。

- **RL = 1 kΩ のとき**: 5 V を出すのに必要な電流は 5 V/1 kΩ = 5 mA。制限値 10 mA
  より小さいので **CV のまま** — 出力は設定どおり **5.0 V**、電流 **5 mA**
- **RL = 100 Ω のとき**: 必要な電流は 5 V/100 Ω = 50 mA。制限値 10 mA を超えるので
  **CC に切り替わり** — 電源は電流を 10 mA に抑えたまま電圧を下げる。
  出力電圧は I<sub>limit</sub> × RL = 10 mA × 100 Ω = **1.0 V** (計算値、
  設定した 5 V よりずっと低い)

CC に入ると出力電圧が設定値より下がる。これが**電流制限が効いている**サイン。
ここでは可変抵抗で負荷を変えて確かめたが、実際の実験では
「配線を間違えてほぼ短絡した」状態も同じように CC が守ってくれる。

次に、電流制限を掛けたまま、トランジスタで LED を点滅させる回路 (図2) を FG の方形波で動かす。
トランジスタ Q1 は、ベースに電流が入っている間だけ LED の電流を通すスイッチとして働く
(しくみは 2-1 で扱う。ここでは電源と FG の使い方だけを見る)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/00-measure/circuit/06-bench-supply-limiting-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 電流制限を掛けた電源と FG で、トランジスタで LED を点滅させる
parts:
  V1:
    type: device
    at: 2,2
    label: PSU
    pins: ["+", "-"]
    turn: mirror
  R1: resistor 6,2 6,4 330
  D1: led 6,4 6,6
  Q1: npn 6,7
  RB: resistor 3,6 5,6 10k
  V2:
    type: device
    at: 1.5,7
    label: FuncGen
    pins: [OUT, GND]
    turn: mirror
  G2: ground 6,8
  G3: ground 3,3
wires:
  - V1.+ -| 6,2
  - 6,6 -- Q1.C
  - 5,6 |- Q1.B
  - Q1.E -- 6,8
  - V2.OUT -| 3,6
  - V1.- -| 3,3
  - V2.GND -| 3,8
  - 3,8 -- 6,8
style:
  grid: on
  pitch: 1.2
```

</details>

回路の中身は 2-1 と同じ (`R1` = 330 Ω、`RB` = 10 kΩ、Q1 = 2SC1815)。
2-1 では電池と手で切り替えるスイッチで動かす回路を、ここでは安定化電源と FG の方形波で動かす。
FG は **0 V/5 V の方形波、1 Hz** に設定する (人の目で点滅が分かる速さ)。

- LED 点灯時の電流は (5 − V<sub>F</sub> 2.0 − Q1 の両端に残る 0.2) V ÷ 330 Ω ≈ **8.5 mA**
- 電源の電流制限 (20 mA) はこの 8.5 mA よりずっと大きいので、**CC は効かず
  CV のまま**動く — 電流制限は「もしもの保険」であって、正常時の動作には
  影響しない
- もし `R1` を短絡するなど配線を間違えても、電流は 20 mA までしか流れない
  ので、電源やブレッドボードの配線が高温になる前に守られる

## 実体配線図

図2 をブレッドボードに組むと図3 になる (図1 は抵抗を 1 本つなぐだけなのでブレッドボードの図は付けない)。配置と配線は 2-1 の図2 と同じで、
2-1 で Analog Discovery の V+ と W1 から取っていた 5 V と入力を、ここでは安定化電源 (PSU) と FG から取る。
Analog Discovery 3 (AD3) は電源にも信号発生器にも使わず、Scope だけで波形を見る。この題は安定化電源そのものが題材で、
AD3 の Supplies には電流制限を決める設定が無いため、電源は PSU を使う。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/00-measure/breadboard/06-bench-supply-limiting.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図3 PSU と FG で LED を点滅させ、AD3 の Scope で入力とコレクタを見る
# 上の + レール = +5V (PSU)、上の − レール = GND。PSU・FG・AD3 の GND は同じ − レールへ
board: half
parts:
  R1: resistor b5 b11 330
  D1: led c11(A) c13(K) red cap=left i=8.5mA vf=2.0V
  Q1: transistor e12(B) e13(C) e14(E) 2SC1815
  RB: resistor b12 b17 10k
  V1:
    type: device
    at: top
    label: 安定化電源 (5 V、制限 20 mA)
    pins: ["+", "-"]
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Scope)
    pins: [1-, 1+, 2+, 2-]
  V2:
    type: device
    at: top
    label: FG (0〜5 V、1 Hz)
    pins: [OUT, GND]
wires:
  - V1.+ -- +t1 red
  - V1.- -- -t2 black
  - V2.GND -- -t20 black
  - V2.OUT -- a17 yellow
  - +t5 -- a5 red
  - a14 -- -t14 black
  - AD.1+ -- a13 orange
  - AD.1- -- -t11 black
  - AD.2+ -- a15 blue
  - e15 -- e17 blue
  - AD.2- -- -t16 black
```

</details>

LED の電流は 8.5 mA で、ブレッドボードの範囲 (1 穴 200 mA、ブレッドボード全体 500 mA) と PSU の電流制限 20 mA に収まる。
`Q1` は平らな面を奥に向けて挿す (2-1 と同じ)。

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| R1 | 抵抗 (1/4 W) | 330 Ω |
| RL (図1) | 可変抵抗 | 1 kΩ (B1K)。1 kΩ と 100 Ω の固定抵抗を差し替えてもよい |
| RB | 抵抗 (1/4 W) | 10 kΩ |
| D1 | LED (赤、5 mm) | V<sub>F</sub> ≈ 2.0 V |
| Q1 | NPN トランジスタ | 2SC1815 |
| — | 安定化電源 | CV/CC 機能つき (5 V、電流制限可変) |
| — | ファンクションジェネレータ | 方形波、0〜5 V |

## 計器の設定

| 項目 | 値 |
| --- | --- |
| 電源の電圧設定 | 5.0 V |
| 電源の電流制限 (図1) | 10 mA |
| 電源の電流制限 (図2) | 20 mA (8.5 mA の動作に十分な余裕) |
| FG の波形 | 方形波、0〜5 V |
| FG の周波数 | 1 Hz |

### ファンクションジェネレータの出力と、Analog Discovery との読み替え

汎用のファンクションジェネレータは、出力に **50 Ω** の抵抗が直列に入っている。
振幅の表示は「50 Ω の負荷をつないだときの値」が既定の機種が多く、ブレッドボードの
回路 (数 kΩ、ほぼ開放) につなぐと**表示の 2 倍**が出る。出力の設定を **High-Z** に
切り替えると、表示どおりの電圧が出る。この本の信号発生器の電圧は High-Z の値で書いてある。
負荷が数十 Ω〜数百 Ω と小さいときは、50 Ω で電圧が分かれて振幅が下がる (9-1 の表)。

振幅の数え方にも気を付ける。AD の Wavegen の **Amplitude は片振幅** (0 V から山の頂まで、
1 V なら −1〜+1 V) だが、汎用の FG の多くは **Vpp** (谷から山まで) で設定する。
AD で Amplitude 1 V の題は、FG では 2 Vpp にする。

この本と電験三種の本の Analog Discovery (AD) の端子は、次のように読み替える
(オシロの入力の読み替えは 0-3)。

| AD の端子 | 汎用の計器 | 気を付けること |
| --- | --- | --- |
| W1 / W2 (波形発生器) | ファンクションジェネレータの OUT (2 ch の機種なら CH1 / CH2) | AD の出力抵抗はほぼ 0 Ω で、AD3 は 30 mA まで歪みなく出せる。汎用の FG は 50 Ω なので、小さな負荷では振幅が下がる |
| V+ / V− (±5 V の電源) | 安定化電源 (± が要る題は 2 出力の機種か 2 台) | 汎用の電源は電流制限を掛けられる (この題)。AD の Supplies には利用者が決める電流制限が無い |
| GND | 電源の −、FG の出力の外側 | FG の GND はオシロの GND と同じく大地につながっている (0-3 の落とし穴) |

### オシロで見る

計器は、図3 の入力 (CH2) とコレクタ (CH1) を見る AD3 の Scope。FG の 1 Hz は 10 MHz よりずっと遅く、Scope の範囲に収まる。
時間は 200 ms/div (2 周期が画面に入る)、電圧は両方 1 V/div、トリガは CH2 の立ち上がり 2.5 V。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/00-measure/scope/06-bench-supply-limiting.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 FG の 1 Hz 方形波 (CH2) と、点滅するコレクタ (CH1)
time: 200ms/div
trigger: ch2 rising 2.5V
ch1: {wave: square 1Hz 1.65V offset 1.85V phase 180deg, range: 1V/div, position: -3div}
ch2: {wave: square 1Hz 2.5V offset 2.5V, range: 1V/div, position: -3div}
cursors: [0, 500ms]
measure: [vmax, vmin, freq]
```

</details>

CH2 が 5 V の 0.5 秒だけ LED が点き、その間コレクタは約 0.2 V に落ちる。CH2 が 0 V の間は LED が消え、コレクタは約 3.5 V (2-1 と同じ値)。

## 見るべき値

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| 図1、RL = 1 kΩ のときの出力電圧 | 5.0 V (CV) | 制限電流 (10 mA) より必要な電流 (5 mA) が小さい |
| 図1、RL = 100 Ω のときの出力電圧 | 約 1.0 V (CC、計算値) | 電源が電流を 10 mA に抑えるため、電圧が大きく下がる |
| 図2、LED 点灯時の R1 の両端 | 約 2.8 V (÷330 Ω で約 8.5 mA) | 2-1 と同じ値。電流制限は動作に影響していない |
| 図2 で電流制限を 5 mA まで下げたとき | LED が暗くなる (CC に入り、出力電圧が下がる) | 電流制限を動作電流より低く設定すると、正常時でも動きが変わってしまう例 |

電源装置の使い方 (定電圧と定電流の切り替わり、±電源の作り方、突入電流) は第 13 章で
詳しく扱う。

## LTspice での確かめ

`sim/06-bench-supply-limiting.cir` で図1・図2 を解いた。電源は 10 mA の定電流源を 5 V でクランプした等価 (CV/CC の切り替わりを表す)。
図2 の LED は 1-1 と同じ仮定のモデル (V<sub>F</sub> 約 2.0 V @ 9 mA)、Q1 は 2SC1815。実測ではない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 図1、RL = 1 kΩ の出力 | 5.0 V (CV) | 5.0 V | 合う |
| 図1、RL = 100 Ω の出力 | 約 1.0 V (CC) | 1.00 V | 合う |
| 図2、点灯時の R1 の両端 | 約 2.8 V | 2.86 V | 合う |
| 図2、点灯時の電流 | 約 8.5 mA | 8.67 mA | 合う |
| 図2、点灯時のコレクタ | 約 0.2 V | 0.14 V | 合う (飽和の深さはモデルで 0.1〜0.2 V と動く) |

</details>

消灯時のコレクタ約 3.5 V (オシロの入力抵抗 1 MΩ を含む) は 2-1 で確かめてある。

## 出典

自作。

参考: [安定化電源 (Wikipedia)](https://ja.wikipedia.org/wiki/安定化電源)、[ファンクションジェネレータ (Wikipedia)](https://ja.wikipedia.org/wiki/ファンクションジェネレータ)、[Bench power supply (Wikipedia)](https://en.wikipedia.org/wiki/Bench_power_supply)
