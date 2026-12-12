---
book: circuits
chapter: 1
id: 1-3
title: コンデンサの充放電 — RC 時定数を LED で見る
tier: 50
source: 自作
board: BB
reviewed: 2026-12-05
---

# 1-3 コンデンサの充放電 — RC 時定数を LED で見る

コンデンサは電荷を貯める部品で、容量 C (単位 F、ファラド) が大きいほど多く貯まる。
電圧をかけてもすぐには満タンにならず、抵抗を通して**じわじわ**充電・放電する。
その速さの目安が**時定数 τ (タウ) = R × C** (R が Ω (オーム)、C が F なら単位は秒)。
タイマーや発振 (第 3 章) は、この遅れを時間の物差しに使う。切替スイッチで
充電と放電を切り替え、放電時に LED を光らせて時定数を目で見る。
LED を使わず、オシロスコープで充電の曲線そのものを見て時定数を読む測り方は
後半の「オシロスコープで時定数を見る」。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/circuit/03-rc-charge-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 充電と放電を切り替える
parts:
  V1: vsource 1,1 1,4 5
  G1: ground 1,4
  S1: slide-switch 5,2 mirror
  R1: resistor 1,1 4,1 1k
  C1: ecap 7,2 7,4 1000u
  G2: ground 7,4
  R2: resistor 3,3 3,4 1k
  D1: led 3,4 3,5
  G3: ground 3,5
wires:
  - 4,1 |- S1.1
  - S1.in -- 7,2
  - S1.2 -| 3,3
style:
  grid: on
  pitch: 1.2
```

</details>

スイッチを **1 (R1) 側**にすると、電源 → R1 → C1 の道だけがつながり、
C1 は R1 を通して充電される。**2 (R2) 側**にすると電源から切り離され、
C1 に貯まった電荷が R2 と LED を通して放電する。

- 時定数: τ = R × C = 1 kΩ × 1000 µF (マイクロファラド) = **1.0 秒** (充電・放電とも同じ値になる)
- 充電: 1τ (1秒) で満充電の 63%、3τ (3秒) でほぼ 95%、5τ (5秒) でほぼ満タン
- 放電時の LED の電流 (放電の最初、C1 が 5 V まで充電されている前提):
  I = (5 V − V<sub>F</sub>) / R2 = (5 − 2) / 1k = **3 mA** (LED としては控えめな
  明るさだが、時定数を目で追うのが目的なのでこの程度でも十分見える)
- 放電の電流は (C1 の電圧 − V<sub>F</sub>) / R2 で、C1 の電圧が V<sub>F</sub> (約 2 V) に
  近づくほど減る。V<sub>F</sub> を一定と見ると、電流は 1τ (1 秒) ごとに 37 % に減る:
  3 mA → 1 秒後 約 1.1 mA → 2 秒後 約 0.41 mA → 3 秒後 約 0.15 mA (計算値)。
  LED は 1 秒ほどで目に見えて暗くなり、2〜3 秒で消えたように見える
  (見え方は LED と部屋の明るさによる目安)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/breadboard/03-rc-charge-1.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 スイッチで充電・放電を切り替える
# 5V は上の +/− レールへ。下の − レールは 28 列で上の − レールとつなぐ
board: half
parts:
  R1: resistor b10 b15 1k
  S1: slide-switch e15(1) e16(C) e17(2)
  C1: capacitor/electrolytic h18(+) h21(-) 1000uF v=16V
  R2: resistor a19 a24 1k
  D1: led b24(A) b25(K) red i=3mA vf=2.0V
  PS:
    type: device
    at: top
    label: Analog Discovery 3 (Supplies)
    pins: [V+, GND]
wires:
  - PS.V+ -- +t1 red
  - PS.GND -- -t2 black
  - +t10 -- a10 red
  - b16 -- b18 orange
  - e18 -- f18 orange
  - j21 -- -b21 black
  - c17 -- c19 green
  - a25 -- -t25 black
  - -t28 -- -b28 black
```

</details>

5 V の電源は Analog Discovery 3 (AD3) の Supplies の V+ (WaveForms で 5 V にして出力を入れる)。図2 の上の箱がそれで、
電流は充電の最初で最大 5 mA、LED の点灯で 3 mA ほど、AD3 の電源 (USB 給電の目安は 2 レールで 1 W、5 V で 200 mA) に収まる。

図2 の `R1` の下端 (`b15`) とスイッチの `1` 番 (`e15`) は同じ列 15 でつながる。
スイッチの `C` (共通) は列 16 から橙の線 2 本 (`b16`–`b18`、溝をまたぐ `e18`–`f18`) でコンデンサの + 側へ、`2` 番は放電側の `R2` へ配線した。
コンデンサは電解なので**帯のある側 (−) を GND 側**に挿す。C1 の − (下の − レール) と
LED のカソード (上の − レール) が同じ GND になるよう、28 列の黒線で上下の − レールを
つなぐ。

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| R1, R2 | 抵抗 (1/4 W) | 1 kΩ |
| C1 | 電解コンデンサ | 1000 µF (16 V 以上)。後半のオシロの測定 (図4) ではフィルムコンデンサ 1 µF に替える |
| D1 | LED (赤、5 mm) | V<sub>F</sub> ≈ 2.0 V |
| S1 | スライドスイッチ | 1 回路 2 接点 |
| — | 電源 | Analog Discovery 3 の V+ (5 V) |

## 見るべき値

C1 の電圧は、テスターの直流電圧レンジを C1 の両端に当てたまま、スイッチを切り替えて
表示の変わり方を見る (秒単位の読みは、テスターの表示の遅れで目安になる。正確に読むなら後半のオシロスコープ)。電解コンデンサの容量は ±20 % の幅でばらつくので、τ も 0.8〜1.2 秒の間でずれる。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| 充電開始 1 秒後の C1 の電圧 | 約 3.16 V (5 V × 0.632) | 1τ で 63% まで充電される (計算値) |
| 充電開始 5 秒後の C1 の電圧 | 約 4.97 V (ほぼ満充電) | 5τ でほぼ収束する |
| 放電に切り替えた瞬間の LED の電流 | 約 3 mA (計算値) | 抵抗を 470 Ω に替えると電流は約 6.4 mA に増えて明るくなるが、時定数 τ = 0.47 秒は逆に短くなる |
| LED の暗くなり方 | 1 秒で電流が約 37 % (約 1.1 mA、計算値) に減り、2〜3 秒で消えたように見える (目安) | 消えたように見えるまでの時間を、ストップウォッチや動画のコマ送りで測って比べる |

## オシロスコープで時定数を見る (LED なし)

LED の点き方を目で追う代わりに、コンデンサの電圧が上がっていく曲線をオシロスコープで
見て、時定数を**時間の目盛りで読む**。LED は使わない。オシロの基本の使い方は 0-3。

τ = 1 秒のままだと 1 回の充電を見るのに何秒も待つので、R はそのまま、C を
**1000 µF → 1 µF** に替えて τ = 1 kΩ × 1 µF = **1 ms** にする。スイッチの代わりに
信号発生器 (0-6) の**方形波 (0 V と 5 V を 100 Hz で繰り返す)** を入れる。5 V の間 (5 ms = 5τ) に
充電し、0 V の間に放電する、を 1 秒に 100 回繰り返すので、止まった波形として見られる。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/circuit/03-rc-charge-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図3 方形波で RC を充放電し、2 ch で見る
parts:
  V1: square 1,2 1,5 5
  M1: voltmeter 3,2 3,5 l=$\mathrm{CH1}$
  R1: resistor 4,2 6,2 1k
  C1: capacitor 7,2 7,5 1u
  M2: voltmeter 9,2 9,5 l=$\mathrm{CH2}$
  G1: ground 1,5
wires:
  - 1,2 -- 3,2 -- 4,2
  - 6,2 -- 7,2 -- 9,2
  - 1,5 -- 3,5 -- 7,5 -- 9,5
style:
  grid: on
  pitch: 1.2
```

</details>

図3 の CH1 で入力 (方形波)、CH2 で C1 の両端の電圧を見る。2 本のプローブの GND は
どちらも図の下の GND (信号発生器の GND と同じ点) に当てる。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/breadboard/03-rc-charge-2.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図4 R と C を 1 つずつ挿し、信号発生器とオシロをつなぐ
board: half
parts:
  R1: resistor b10 b15 1k
  C1: capacitor/film c15 c18 1u
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 1+, W1, 1-, 2+, 2-]
wires:
  - AD.W1 -- a10 yellow
  - AD.GND -- -t5 black
  - a18 -- -t18 black
  - AD.1+ -- e10 orange
  - AD.1- -- -t11 black
  - AD.2+ -- a15 green
  - AD.2- -- -t16 black
```

</details>

図4 の `R1` の右端 (`b15`) と `C1` の左端 (`c15`) は同じ列 15 でつながる。信号発生器の出力は
`R1` の左端の列 10 へ、`C1` の右端の列 18 は上の − レール (GND) へ落とす。
AD3 の W1 は列 10、Scope の 1+ も列 10、2+ は列 15 に当てる。GND と 1−・2− は上の − レールへ落とし、
信号発生器とオシロの GND を同じにする。

- C1 は**フィルムコンデンサ** (向きなし) を使う。積層セラミックの 1 µF は、
  直流の電圧がかかると容量が大きく減る品種 (高誘電率系) が多く、τ が短く出る
- 汎用の信号発生器は出力に 50 Ω を持つので、τ = (1 kΩ + 50 Ω) × 1 µF ≈ **1.05 ms** になる
  (5 % 長い)。信号発生器の負荷の設定は **High-Z** にしておく (50 Ω にすると
  表示の 2 倍の電圧が出る)。AD の W1 は出力の抵抗がほぼ 0 Ω なので τ = 1.00 ms のまま
- 電源装置の 5 V とスライドスイッチは使わない。信号発生器の方形波がスイッチの代わりになる

### 計器の設定

| 項目 | 値 |
| --- | --- |
| 信号発生器 (AD は W1) | 方形波、100 Hz、**0 V 〜 5 V** (振幅 2.5 V + オフセット 2.5 V。振幅を Vpp で入れる機種は 5 Vpp) |
| 結合 | CH1・CH2 とも DC |
| 電圧レンジ | CH1・CH2 とも 1 V/div、0 V の基準を下から 1 目盛りに揃える |
| 時間レンジ | 1 ms/div (1 目盛りが 1τ) |
| トリガ | CH1 の立ち上がり、レベル 2.5 V |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/scope/03-rc-charge-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図5 入力 (CH1) と C の電圧 (CH2)、カーソルで 1τ を読む
time: 1ms/div
trigger: ch1 rising 2.5V
ch1: {wave: square 100Hz 2.5V offset 2.5V, range: 1V/div, position: -3div}
ch2: {wave: ch1 | rc 1ms, range: 1V/div, position: -3div}
cursors: [0, 1ms]
measure: [vpp, vmax, rise]
```

</details>

### カーソルで τ を読む

1. 縦のカーソル X1 を CH1 の立ち上がり (トリガの点、t = 0) に置く
2. X2 を動かし、CH2 が **3.16 V (5 V の 63 %)** になる所で止める
3. X1 から X2 までの時間 ΔX (Δ はデルタ) が τ。計算では **1.00 ms** (50 Ω の信号発生器なら 1.05 ms)

逆に X2 を 1 ms に置いて CH2 の電圧を読んでもよい (約 3.16 V なら τ = 1 ms)。
Measurements に Rise (10 % → 90 % の時間) があれば、それは **2.2τ** になる
(τ × ln 9 ≈ 2.2 ms)。図5 の読み値は 2.14 ms で、少し短い。半周期 5 ms では CH2 が 0.03 V〜4.97 V の間しか振れず、
その振れの 10 % と 90 % の間で測るからである。

### 放電と、周波数を上げたときの画面

トリガを CH1 の**立ち下がり**に替えると、放電の曲線が画面の真ん中から始まる。
X1 を立ち下がり、X2 を 1 ms に置くと、CH2 は 4.97 V から **1.83 V (37 %)** まで下がる。
充電と同じ τ で、1τ ごとに残りが 37 % になる。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/scope/03-rc-charge-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図6 放電 — 立ち下がりから 1τ で 37 % まで下がる
time: 1ms/div
trigger: ch1 falling 2.5V
ch1: {wave: square 100Hz 2.5V offset 2.5V, range: 1V/div, position: -3div}
ch2: {wave: ch1 | rc 1ms, range: 1V/div, position: -3div}
cursors: [0, 1ms]
measure: [vpp, vmin, period]
```

</details>

信号発生器の周波数を **1 kHz** に上げると、半周期は 0.5 ms (0.5τ) しかない。C1 は満充電に
届く前に放電に切り替わり、CH2 は 1.89 V と 3.11 V の間を行き来する、角の丸い三角波になる。
平均はどちらも 2.50 V のまま。時間レンジは 200 µs/div にする。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/scope/03-rc-charge-3.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図7 1 kHz に上げると (半周期 0.5τ) 満充電に届かない
time: 200us/div
trigger: ch1 rising 2.5V
ch1: {wave: square 1kHz 2.5V offset 2.5V, range: 1V/div, position: -3div}
ch2: {wave: ch1 | rc 1ms, range: 1V/div, position: -3div}
measure: [vpp, vmax, vmin, avg]
```

</details>

### 見るべき値

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| 立ち上がりから 1 ms 後の CH2 | 約 3.16 V (5 V × 0.632、計算値) | 1τ で 63 % まで充電される |
| 立ち下がりから 1 ms 後の CH2 | 約 1.83 V (4.97 V × 0.368、計算値) | 放電も同じ τ で、1τ で 37 % まで下がる |
| CH2 の Rise (10〜90 %) | 約 2.2 ms (計算値) | 2.2τ。τ を Measurements の数字 1 つで確かめられる |
| 半周期 (5 ms) の終わりの CH2 | 約 4.97 V (計算値) | 5τ でほぼ満充電 |
| 1 kHz に上げたときの CH2 (図7) | 約 1.89 V 〜 3.11 V (Vpp 約 1.22 V、計算値) | 半周期が τ より短いと満充電に届かず、三角波に近づく |
| C1 を 0.47 µF に替えたとき | CH2 が 3.16 V になるまで約 0.47 ms | τ は C に比例する |

図1 の回路 (1000 µF、τ = 1 秒) のまま見ることもできる。LED を外して R2 の下端を
直接 GND につなぎ、CH1 を C1 の + に当てて、時間レンジを 1 s/div の**ロール表示**
(波形が右から左へ流れる表示。AD の WaveForms では Mode を Shift) にする。
スイッチを切り替えるたびに、1 目盛りで 63 % まで上がる (37 % まで下がる) 曲線が描かれる。

下の図は、放電側に 5 秒置いてから充電側へ切り替えた所。ロール表示はトリガで止まらない
ので、充電の曲線が画面に入ったら **Stop** で止め、X1 を充電の出だし (曲線が 0 V から
上がり始める所)、X2 をそこから 1 秒後に置く。C1 の電圧 (CH1) は約 3.18 V (63 %)。
図では充電の出だしを真ん中に揃えるため、立ち上がり 50 mV でトリガを掛けた形で描いた。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/scope/03-rc-charge-4.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図8 図1 のまま (τ = 1 秒)、5 秒ごとにスイッチを切り替える
time: 1s/div
trigger: ch1 rising 50mV
ch1: {wave: square 0.1Hz 2.5V offset 2.5V | rc 1s, range: 1V/div, position: -3div}
cursors: [0, 1s]
measure: [vmax, vmin, rise]
```

</details>

## LTspice での確かめ

`sim/03-rc-charge.cir` (図1: 1000 µF の充放電、5 s で放電へ切り替え) と `sim/03b-rc-scope.cir` (図3: 1 µF、方形波 0〜5 V) を過渡解析した。LED は 1-1 と同じ仮定のモデル (実測ではない)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 充電開始 1 秒後の C1 | 約 3.16 V | 3.161 V | 合う |
| 充電開始 5 秒後の C1 | 約 4.97 V | 4.966 V | 合う |
| 放電に切り替えた瞬間の LED の電流 | 約 3 mA | 2.99 mA | 合う |
| 放電 1 / 2 / 3 秒後の電流 | 約 1.1 / 0.41 / 0.15 mA (V<sub>F</sub> 一定の計算) | 1.15 / 0.45 / 0.20 mA | 合う (LED の V<sub>F</sub> は電流が減ると下がるので、本文の計算値より 1〜3 割多く流れ続ける。「2〜3 秒で消えたように見える」は変わらない) |
| 図3 (100 Hz) 立ち上がりから 1 ms 後 | 約 3.16 V | 3.17 V (前の周期の残り 0.03 V を含む) | 合う |
| 図3 立ち下がりから 1 ms 後 | 約 1.83 V | 1.83 V | 合う |
| 図3 半周期の終わり | 約 4.97 V | 4.97 V | 合う |
| 図3 Rise (10〜90 %) | 約 2.2 ms | 2.19 ms | 合う |
| 図7 (1 kHz) の振れ | 約 1.89 V 〜 3.11 V | 1.89 V 〜 3.11 V | 合う |

</details>

## 出典

自作。

参考: [時定数 (Wikipedia)](https://ja.wikipedia.org/wiki/時定数)、[RC回路 (Wikipedia)](https://ja.wikipedia.org/wiki/RC回路)、[Lessons in Electric Circuits Vol. I 第 16 章 RC and L/R time constants](https://www.ibiblio.org/kuphaldt/electricCircuits/DC/DC_16.html)
