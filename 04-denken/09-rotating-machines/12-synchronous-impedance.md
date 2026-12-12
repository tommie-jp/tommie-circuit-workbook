---
book: denken
chapter: 9
id: 9-12
title: 同期発電機の負荷特性 — 同期インピーダンス
tier: 200
source: 自作
board: BB
---

# 9-12 同期発電機の負荷特性 — 同期インピーダンス

同期発電機の 1 相は、起電力 E と**同期インピーダンス** Zs = Ra + jXs の直列で表せる (Xs は同期リアクタンス。電機子の漏れリアクタンスと電機子反作用をまとめた物)。
負荷の電流が流れると Zs で電圧が落ちるので、端子電圧 V は負荷で変わる。変わり方は負荷の力率で違い、**遅れ力率では下がり、進み力率ではかえって上がる**。
これを**負荷特性** (外部特性) と呼ぶ。Zs は、無負荷の E と短絡したときの電流 Is から Zs = E / Is で求める。

小型の BLDC を DC モータで回して発電機にすると (4-12)、負荷を掛けたとたんに回転数が大きく下がり、E も周波数も変わってしまう。
ここでは回転を止めて、**1 相分の等価回路**をそのまま組む。E は Analog Discovery 3 (AD3) の波形発生器、Xs はコイル (10 mH)、Ra はそのコイルの巻線の抵抗。
E と周波数が一定のまま、負荷だけを R・L・C・短絡と替えられる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| E = V + I (Ra + jXs) | 1 相の電圧の式 (ベクトル)。I は負荷の電流 |
| Zs = E / Is | 同期インピーダンス。Is は短絡電流 (同じ E のとき) |
| E² = (V + I Ra)² + (I Xs)² | 力率 1 (抵抗負荷) のときの大きさの関係。V・I・Ra から Xs が出る |
| V ≒ E − Xs I (遅れ力率 0)、V ≒ E + Xs I (進み力率 0) | 純粋な L・C の負荷では、Xs の電圧降下が E と同じ向きか逆向きに並ぶ |

値: E = 振幅 2 V (10 kHz)、Xs = 2π × 10 kHz × 10 mH = 628 Ω、Ra = 20 Ω (L1 の巻線の抵抗、**仮定**。組む前にテスターで測る)。
周波数を 10 kHz にしたのは、手に入るコイル (10 mH) で Xs を Ra の 30 倍にし、短絡しても電流が AD3 の波形発生器の目安 (10 mA) の内に収まるため。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/09-rotating-machines/circuit/12-synchronous-impedance.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 同期発電機の 1 相分 (起電力 E と同期リアクタンス Xs)
style:
  standard: jis
  pitch: 1.2
parts:
  W1: sine 3,3 3,7 l=$E$
  M1: voltmeter 5,3 5,7 l=$\mathrm{CH1}$
  L1: inductor 6,3 9,3 10m i=I
  RL: resistor 12,3 12,7 1k
  M2: voltmeter 14,3 14,7 l=$\mathrm{CH2}$
  G1: ground 3,7
wires:
  - 3,3 -- 5,3 -- 6,3
  - 9,3 -- 12,3 -- 14,3
  - 3,7 -- 5,7 -- 12,7 -- 14,7
notes:
  - text 6.2,4.6 small left: E と L1 が発電機の 1 相分 (等価回路)
  - text 6.2,5.2 small left: Ra は L1 の巻線の抵抗 20 Ω
  - text 12.5,8 small: RL を R・L・C・短絡に替える
```

</details>

- E は AD3 の W1 (正弦波、10 kHz、振幅 2 V)。CH1 は W1 の出口で E そのものを読む
- L1 (10 mH) が同期リアクタンス Xs。巻線の抵抗 (20 Ω ほど) が電機子抵抗 Ra の役をする
- RL が負荷。1 kΩ (力率 1)、L2 15 mH (遅れ、942 Ω)、C 15 nF (進み、1061 Ω)、10 Ω (短絡の代わり。電流を読むシャントを兼ねる) と差し替える。CH2 が端子電圧 V

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| L1 | インダクタ (ラジアル) | 10 mH (巻線の抵抗 20 Ω ほど。自己共振が 30 kHz より上の品) |
| RL | 抵抗 1/4 W | 1 kΩ |
| L2 | インダクタ (ラジアル) | 15 mH (巻線の抵抗 30 Ω ほど)。RL の代わりに挿す |
| C1 | フィルムコンデンサ | 15 nF。RL の代わりに挿す |
| Rsc | 抵抗 1/4 W | 10 Ω (短絡試験。RL の代わりに挿す) |
| — | 電源 | 不要 (信号は AD3 の W1。流れる電流は 4.6 mA まで) |
| — | 計器 | Analog Discovery 3 の Wavegen (W1) と Scope (2 ch)。テスター (L1・L2 の巻線の抵抗) |

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/09-rotating-machines/breadboard/12-synchronous-impedance.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery 3 (RL は差し替える)
board: half
parts:
  L1: inductor c5 c10 10m
  RL: resistor d10 d14 1k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 1+, W1, 1-, 2+, 2-]
wires:
  - d5 -- d3 yellow
  - AD.1+ -- a3 yellow
  - AD.W1 -- a5 yellow
  - AD.2+ -- a10 blue
  - a14 -- -t14 black
  - AD.GND -- -t1 black
  - AD.1- -- -t7 black
  - AD.2- -- -t12 black
```

</details>

- L1 (5〜10 列) の左が E、右が端子 V。RL (10〜14 列) の先は 14 列から上の青レールへ
- W1 は a5、CH1 (1+) は 5 列から d 行の黄の線で 3 列へ出して a3。CH2 (2+) は a10。1−・2−・GND は上の青レール
- 負荷を替えるときは RL を抜き、同じ d10〜d14 に L2・C1・Rsc を挿す

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、10 kHz、Amplitude 2 V、Offset 0 V |
| Scope | CH1 = E、CH2 = V。どちらも 1 V/div (Rsc のときの CH2 は 10 mV/div)、Time base 20 µs/div |
| Measure | CH1・CH2 の Maximum (振幅)、CH1 に対する CH2 の Phase |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/09-rotating-machines/scope/12-synchronous-impedance.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 R 1 kΩ — V (CH2) は E (CH1) より小さく、31.6° 遅れる
time: 20us/div
trigger: ch1 rising 0V
ch1: {wave: sine 10kHz 2V, range: 1V/div}
ch2: {wave: sine 10kHz 1.669V phase -31.6deg, range: 1V/div}
measure: [vmax, freq, phase]
```

</details>

図は RL = 1 kΩ の画面。I は V と同じ向き (抵抗負荷) なので、V が E から 31.6° 遅れるのは、電流が Xs で遅らされたため。

### オシロスコープと信号発生器

GND 基準の題 ([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)、
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。CH1 の先端を 3 列 (E)、CH2 の先端を 10 列 (V)、グランドクリップは 2 本とも青レール。

- W1 の代わりは信号発生器 (Sine、10 kHz、振幅 2 V)。**出力インピーダンス 50 Ω の機種は、表示の振幅が「50 Ω で終端したとき」の値**のことがある。
  開放で 2 V になっているかを CH1 で確かめ、E は CH1 の読みを使う (50 Ω は Zs の Ra に足される)
- 進み (C1) のとき端子電圧は 4.9 V になる。プローブの 10:1 の切り替えと尺度を確かめる

## 見るべき値

計算値 (LTspice)。振幅 (V<sub>p</sub>) で書く。I は V ÷ |ZL| (Rsc は V ÷ 10 Ω)。

| 負荷 | 力率 | V (CH2) | I | V と E の比 | 分かること |
| --- | --- | --- | --- | --- | --- |
| 開放 | — | 2.00 V | 0 | 1.00 | 無負荷では V = E |
| R 1 kΩ | 1 | 1.67 V | 1.67 mA | 0.83 | 位相が 31.6° 遅れ、少し下がる |
| L2 15 mH (942 Ω) | 遅れ 0 | 1.20 V | 1.27 mA | 0.60 | 大きく下がる (Xs の降下が E と逆向き) |
| C1 15 nF (1061 Ω) | 進み 0 | 4.90 V | 4.62 mA | 2.45 | **E より高くなる** (Xs の降下が E と同じ向き) |
| Rsc 10 Ω (短絡) | — | 31.8 mV | 3.18 mA | — | 短絡電流 Is |

Zs の 2 通りの出し方:

- 短絡試験: Zs = E / Is = 2 V ÷ 3.18 mA = 629 Ω (Rsc の 10 Ω を含む。|20 + 10 + j628| = 629 Ω)
- 抵抗負荷: Xs = √(E² − (V + I Ra)²) ÷ I = √(4 − 1.703²) ÷ 1.67 mA = 628 Ω

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/09-rotating-machines/graph/12-synchronous-impedance.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図4 外部特性 — 遅れ力率で下がり、進み力率で上がる (Ra は無視)
x: 電流の振幅 mA 0..5
y: 端子電圧の振幅 V 0..6
lines:
  力率 1 (R) V:
    - 0.0 2.000
    - 0.1 1.999
    - 0.2 1.996
    - 0.3 1.991
    - 0.4 1.984
    - 0.5 1.975
    - 0.6 1.964
    - 0.7 1.951
    - 0.8 1.936
    - 0.9 1.918
    - 1.0 1.899
    - 1.1 1.877
    - 1.2 1.852
    - 1.3 1.825
    - 1.4 1.796
    - 1.5 1.764
    - 1.6 1.729
    - 1.7 1.691
    - 1.8 1.649
    - 1.9 1.604
    - 2.0 1.555
    - 2.1 1.502
    - 2.2 1.445
    - 2.3 1.382
    - 2.4 1.313
    - 2.5 1.237
    - 2.6 1.153
    - 2.7 1.058
    - 2.8 0.950
    - 2.9 0.823
    - 3.0 0.666
    - 3.1 0.450
    - 3.15 0.282
    - 3.17 0.171
    - 3.18 0
  遅れ力率 0 (L) V:
    - 0 2
    - 3.18 0
  進み力率 0 (C) V: 2 + 0.6286 * x
notes:
  - mark 1.27
  - mark 4.62
```

</details>

- 図4 は Ra を無視した理想の外部特性で、印は L2 の負荷 (1.27 mA、1.20 V) と C1 の負荷 (4.62 mA、4.90 V)。R の負荷の 1.67 V は、Ra の分だけ線 (1.70 V) より少し低い
- **遅れ力率の負荷 (モータや変圧器) が多いと発電機の電圧は下がり、進み力率 (長い送電線の充電電流、進相コンデンサ) では上がる。**
  実際の発電機は界磁の電流を増減して E を変え、V を一定に保つ。進み力率で E を下げすぎて起こる**自己励磁**も、この上がり方が元になる
- 短絡電流は Zs ≒ Xs で決まり、Ra によらない。同期発電機の持続短絡電流が定格電流の 1 倍前後 (短絡比 0.5〜1.2 ほど) にとどまるのは、Xs が大きいため

## LTspice での確かめ

`sim/12-synchronous-impedance.cir` で、10 kHz の 1 点の AC 解析をした。L1 は 10 mH・巻線の抵抗 20 Ω、L2 は 15 mH・30 Ω (どちらも仮定)。
負荷を 5 通りに替えて別々に回した。位相は `.meas` の符号を当てにせず、手で式から出した (−31.6°)。

<details><summary>結果の表</summary>

| 負荷 | 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- | --- |
| 開放 | V | 2.00 V | 2.000 V | 合う |
| R 1 kΩ | V / I | 1.67 V / 1.67 mA | 1.669 V / 1.669 mA | 合う |
| L2 15 mH | V / I | 1.20 V / 1.27 mA | 1.200 V / 1.273 mA | 合う |
| C1 15 nF | V / I | 4.90 V / 4.62 mA | 4.899 V / 4.617 mA | 合う |
| Rsc 10 Ω | V / I | 31.8 mV / 3.18 mA | 31.79 mV / 3.179 mA | 合う |
| R 1 kΩ | V の位相 (E に対して) | −31.6° | 算術: −atan(628 / 1020) = −31.6° | 合う |

</details>

図4 の線は Ra を無視した式 (力率 1 は √(E² − (Xs I)²)、遅れ・進みは E ∓ Xs I) で、LTspice の L2・C1 の点はこの線の上に乗る (1.20 V・4.90 V)。

## 出典

自作。

参考: [同期発電機 (Wikipedia)](https://ja.wikipedia.org/wiki/同期発電機)、[同期インピーダンス (Wikipedia)](https://ja.wikipedia.org/wiki/同期インピーダンス)
