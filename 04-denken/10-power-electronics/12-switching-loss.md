---
book: denken
chapter: 10
id: 10-12
title: スイッチング損失 — MOSFET の発熱と周波数
tier: 200
source: 自作
board: BB
---

# 10-12 スイッチング損失 — MOSFET の発熱と周波数

理想のスイッチは、オンなら電圧が 0、オフなら電流が 0 で、電力を消費しない。実物の MOSFET には 2 つの損失がある。
オンの間にオン抵抗で失う**導通損失**と、オンとオフを切り替える途中、電圧と電流が両方とも 0 でない短い間に失う**スイッチング損失**。
スイッチング損失は 1 回の切り替えごとに決まった量のエネルギーを失うので、**周波数に比例して**増える。
チョッパやインバータの周波数を上げすぎない理由がこれ。ここでは 2N7000 のゲートに 100 kΩ (キロオーム) を入れて切り替えをわざと遅くし、
損失をオシロの Math (v × i) で測る。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| P_cond = I_D² R_on × D | 導通損失。周波数に依らない |
| E_sw ≒ Vd I_D t_sw / 6 | 抵抗の負荷を 1 回切り替えるときのエネルギー (電圧と電流がまっすぐ入れ替わるとき) |
| P_sw = 2 E_sw × f | スイッチング損失。1 周期にオンとオフの 2 回 |
| P = P_cond + P_sw | 合計は周波数の 1 次式。2 つが等しくなる周波数より上ではスイッチング損失が主になる |
| ΔT = P × R_thJA | 温度の上がり。2N7000 (TO-92) の R_thJA は 312.5 °C/W (Vishay) |

Vd = 5 V、RL = 100 Ω (オーム) なら、オンの電流は約 48 mA。切り替えに 1.4 µs (マイクロ秒) かかると E_sw ≒ 5 V × 48.3 mA × 1.4 µs ÷ 6 = 56 nJ。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/circuit/12-switching-loss.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 2N7000 で 100 Ω を切る。Rg でゲートを遅くする
style:
  standard: jis
  pitch: 1.2
parts:
  Vd: vsource 1,2 1,10 5
  RL: resistor 6,2 6,5 100
  Q1: nmos-e 6,7 2N7000
  Rg: resistor 2.5,8 4.5,8 100k
  Vg: square 2.5,8 2.5,10 l=$\mathrm{W1}$
  M1: voltmeter 8,5 8,10 l=$\mathrm{CH1}$
  M2: voltmeter 4.5,8 4.5,10 l=$\mathrm{CH2}$
  G1: ground 1,10
wires:
  - 1,2 -- 6,2
  - 6,5 -- Q1.D
  - 6,5 -- 8,5
  - Q1.G -| 4.5,8
  - Q1.S |- 6,10
  - 1,10 -- 2.5,10 -- 4.5,10 -- 6,10 -- 8,10
notes:
  - text 6.4,4.6 blue: D
```

</details>

- Q1 (2N7000) が 100 Ω の負荷 RL をローサイドで切る (10-3 と同じ置き方)。Vd は AD の Supplies の V+ (5 V)
- Rg (100 kΩ) がゲートへの電流を絞る。ゲートの容量 (Ciss 22 pF、Vishay の典型値) を 100 kΩ で充放電するので、
  ゲートの電圧はなまり、ドレインの電圧と電流は 1 µs ほどかけて入れ替わる。実際の回路では Rg を数 Ω〜数十 Ω にして速く切る
- CH1 はドレイン (V_DS)、CH2 はゲート。電流は I_D = (5 V − V_DS) / 100 Ω で CH1 から計算できるので、Q1 の損失は
  Math の CH1 × (5 − CH1) / 100 で 1 ch だけから出る

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/breadboard/12-switching-loss.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
# 上の赤レール (+t) = 5 V (AD の V+)、上の青レール (-t) = GND
board: half
parts:
  Q1: transistor c5(S) c6(G) c7(D) 2N7000
  Rg: resistor b6 b1 100k
  RL: resistor b7 b15 100
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [W1, 2-, 2+, 1+, 1-, V+, GND]
wires:
  - AD.W1 -- a1 yellow
  - AD.2- -- -t3 black
  - a5 -- -t5 black
  - AD.2+ -- a6 green
  - AD.1+ -- a7 orange
  - AD.1- -- -t9 black
  - AD.V+ -- +t12 red
  - AD.GND -- -t13 black
  - a15 -- +t15 red
```

</details>

- Q1 は平らな面を手前にして左から S・G・D (5・6・7 列)。S は a5 から青レールへ
  ※ **実物で確かめる: onsemi の 2007 年版の図は S G D、2022 年版の表は D G S で食い違う。この教科書の図のピンの名前は 2007 年版 (S G D) に従う。実物はテスタで確かめる**
- Rg (b1〜b6) は W1 (a1) からゲート (6 列) へ。RL (b7〜b15) はドレイン (7 列) から 15 列、a15 から赤レールへ
- AD の 2+ はゲート (a6)、1+ はドレイン (a7)。1−・2−・GND は青レール。V+ は赤レール (12 列)

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V |
| Wavegen | W1: Square、1 kHz・10 kHz・20 kHz・50 kHz、Amplitude 2.5 V、Offset 2.5 V (0〜5 V)、Duty 50 % |
| Scope | CH1 = ドレイン、CH2 = ゲート (どちらも GND 基準)。Math = C1 × (5 − C1) / 100 (単位は W と読む) |
| Measure | 図3: CH1 の立ち上がりの時間、Math の Maximum。損失: Math の Average (Time base を 1 周期の整数倍にする) |

図3 は 500 ns/div で、Q1 を切る瞬間を拡大した。V_DS は 1.4 µs かけて 0.17 V から 5 V へ上がり (図は直線で描いた。実物は曲がる)、
その間だけ電圧と電流が両方とも残って、損失が山になる。山の高さは V_DS = 2.5 V のときの 2.5 V × 25 mA = 62.5 mW。
左の平らな所の 8.2 mW (Math) はオンの間の導通損失 (0.17 V × 48 mA)。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/scope/12-switching-loss.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 切る瞬間 — V_DS (CH1) が上がる 1.4 µs の間だけ、損失 (Math) が山になる
time: 500ns/div
trigger: ch1 rising 2.5V
ch1: {wave: "= clip(2.585V + 4.83V * t / 1.4us, 0.17V, 5V)", range: 1V/div, position: -3div}
ch2: {wave: "= min(5V, 5V * exp(-(t + 1us) / 2.4us))", range: 1V/div, position: -3div}
math: {expr: ch1 * (5V - ch1) / 100, unit: W, range: 20mW/div, position: -3div}
cursors: [-700ns, 700ns]
measure: [vmax, vmin]
```

</details>

周波数を 1・10・20・50 kHz と変え、Math の Average を読む。切り替えのエネルギーは周波数に依らないので、損失は周波数の 1 次式になる (図4)。

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/graph/12-switching-loss.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図4 Q1 の損失は周波数に比例して増える (Rg = 100 kΩ)
x: 周波数 kHz 0..60
y: 損失 mW 0..12
lines:
  合計 mW: 4.14 + 0.109 * x
  導通の損失 mW: 4.14 + 0 * x
  切り替えの損失 mW: 0.109 * x
notes:
  - mark 38
```

</details>

### オシロスコープと信号発生器

計器の読み替えは[回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md) と
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)。ドレインもゲートも GND 基準なので、先端をそれぞれに、グランドクリップを青レールに当てる。

- W1 は FG の OUT (High-Z)。Square、High 5 V / Low 0 V、Duty 50 %。FG の 50 Ω は Rg (100 kΩ) に比べて無視できる
- 電源は安定化電源の 5 V、電流制限 100 mA (ふだんは平均 25 mA ほど、計算値)
- 汎用オシロの Math に CH1 × (5 − CH1) が書けないときは、CH2 を RL の上 (+5 V の側) に移して CH1 × (CH2 − CH1) を 0.01 倍する。
  プローブは 10:1 で、ゲートを見るときは容量 (10 pF ほど) が Ciss に足されてゲートがさらに遅くなる点に気をつける

## 見るべき値

計算値と LTspice の値 (Q1 のモデルと容量は仮定、下の節)。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| オンの V_DS / 電流 | 0.17 V / 48.3 mA | R_on ≒ 3.5 Ω。導通損失 0.17 V × 48.3 mA × 0.5 = 4.14 mW |
| V_DS の立ち上がりの時間 (図3 の ΔX) | 1.4 µs | Rg とゲートの容量で決まる |
| Math の Maximum (損失の山) | 62.5 mW | Vd² / (4 RL)。V_DS がちょうど半分のとき |
| 損失の平均 (1 kHz) | 4.25 mW | ほとんど導通損失 |
| 損失の平均 (10 kHz / 20 kHz) | 5.24 mW / 6.34 mW | 10 kHz ごとに約 1.09 mW 増える |
| 損失の平均 (50 kHz) | 9.57 mW | スイッチング損失 (5.4 mW) が導通損失を超える |
| 1 周期の切り替えのエネルギー | 109 nJ | 図4 の傾き。1 回ぶん 55 nJ は式の 56 nJ に合う |
| 温度の上がり (1 kHz / 50 kHz) | 1.3 °C / 3.0 °C | P × 312.5 °C/W。指では分からない |

- **スイッチング損失は周波数に比例し、導通損失は周波数に依らない。** 2 つが等しくなる周波数 (ここでは 4.14 mW ÷ 0.109 µJ = 38 kHz) より上では、
  切り替えの損失が主になる
- 損失を減らすには切り替えを速くする。Rg を 1 kΩ にすると切り替えの時間は 1/100 ほどになり (見積り)、50 kHz でも
  スイッチング損失は 0.1 mW に満たない。パワー回路がゲートドライバ (大きな電流でゲートを充放電する IC) を使うのはこのため
- 温度の上がりはこの電流では小さい。電流を 10 倍にすると、導通損失は 100 倍、スイッチング損失は 10 倍になる
  (この題の Supplies と 2N7000 の 200 mA では試せない。大きな電流は別の素子と電源で)

## LTspice での確かめ

`sim/12-switching-loss.cir` で、2N7000 を V_GS = 5 V でオン抵抗 3.4 Ω ほどの LEVEL 1 のモデルに、Vishay の典型値から決めた
一定の容量 (Cgs 20 pF・Cgd 2 pF・Cds 11 pF) を付け (どれも仮定。実物の Crss は V_DS が低いほど大きく、切り替えはもっと遅くなりうる)、
Rg 100 kΩ・RL 100 Ω・Vd 5 V で、1・10・20・50 kHz を過渡解析し、V_DS × I_D を平均した。実測ではない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| オンの V_DS | 0.17 V | 0.1715 V | 合う |
| 損失の平均 1 / 10 / 20 / 50 kHz | 4.25 / 5.24 / 6.34 / 9.57 mW | 4.253 / 5.239 / 6.335 / 9.566 mW | 合う |
| 1 周期の切り替えのエネルギー | 109 nJ | (9.566 − 4.253) mW ÷ 49 kHz = 108.4 nJ | 合う |
| V_DS の立ち上がり | 1.4 µs ほど | 0.4 V → 5.0 V が約 1.4 µs | 合う |
| 損失の山 | 62.5 mW | 62.5 mW | 合う |

</details>

温度の上がりは算術 (9.57 mW × 312.5 °C/W = 3.0 °C)。2N7000 の熱は SPICE のモデルに入っていない。

## 出典

自作。2N7000 の容量 (Ciss・Coss・Crss) と熱抵抗 R_thJA は Vishay の [2N7000 のデータシート](https://www.vishay.com/docs/70226/70226.pdf)。

参考: [Power MOSFET (Wikipedia、損失の節)](https://en.wikipedia.org/wiki/Power_MOSFET)
