---
book: denken
chapter: 5
id: 5-10
title: LC の自由振動 — 周波数と減衰
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 5-10 LC の自由振動 — 周波数と減衰

5-5 では直列 RLC の R を変えて、減衰振動・臨界・過制動の 3 つの姿を見た。この題では R を
コイルの巻線抵抗と電流を見る 10 Ω (オーム) だけに減らし、**ほぼ LC だけで振動させる**。入力の段が
跳んだ後、電源は一定の電圧のまま何もしないので、回路は蓄えたエネルギーだけで揺れる (**自由振動**)。
揺れの周波数が f = 1/(2π√(LC)) (π はパイ) で決まり C を変えると変わること、揺れが R で
**e^(−Rt/(2L)) の形で減る**ことを、山の高さから確かめる。エネルギーが C (電圧) と L (電流) の間を
行き来する様子も、電流と電圧を並べて見る。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| f₀ = 1 / (2π√(LC)) | 揺れの周波数 (固有周波数)。R が小さければ減衰振動の周波数もほぼ同じ |
| v_C(t) = V {1 − e^(−αt) cos(2π f t)}、α (アルファ) = R / (2L) | 0 → V の段の後のコンデンサの電圧。揺れの中心は V |
| 1 周期ごとの振れの比 = e^(−αT) | T = 1 / f。指数の αT = RT / (2L) を対数減衰率 δ (デルタ) と呼ぶ |
| Q = √(L/C) / R | 揺れの鋭さ。振れが e^(−1) に減るまでにおよそ Q/π 回揺れる |
| C V²/2 ↔ L I²/2 | 電流が 0 の瞬間にエネルギーは全部 C に、電圧が中心 (V) を通る瞬間に全部 L にある |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/05-transients/circuit/10-lc-free-oscillation.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 L と C の直列に方形波を加え、跳びの後の自由振動を見る
parts:
  V1: square 1,2 1,5 1 l=$\mathrm{W1}$
  Rs: resistor 2,2 4,2 10
  L1: inductor 5,2 7,2 10m
  C1: capacitor 8,2 8,5 10n
  G1: ground 1,5
wires:
  - 1,2 -- 2,2
  - 4,2 -- 5,2
  - 7,2 -- 8,2
  - 1,5 -- 8,5
notes:
  - text 3,1.2 blue: Rs の両端 (CH1、差動)
  - text 8,1.5 blue: v_C (CH2)
style:
  standard: jis
  grid: on
```

</details>

- L1 = 10 mH、C1 = 10 nF で f₀ = 15.9 kHz。2 回目は C1 を 47 nF に替える (f₀ = 7.34 kHz)
- Rs (10 Ω) は電流を見る抵抗。AD の CH1 を差動にして Rs の両端を測る (1 mA が 10 mV)
- 回路の抵抗 R は Rs とコイルの巻線抵抗 r の和。**r = 20 Ω と仮定**して R = 30 Ω で計算した。
  使うコイルの r をテスターで測り、R を計算し直す (減衰の速さは R に比例する)
- 入力は AD の Wavegen (W1) の方形波 (0 V ↔ 2 V、100 Hz)。半周期 5 ms の間に、揺れは e^(−7.5) まで消える。
  電流の山はおよそ 2 V / √(L/C) で、10 nF で 2.0 mA、47 nF で 4.3 mA。どちらも 10 mA より小さい

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/05-transients/breadboard/10-lc-free-oscillation.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  Rs: resistor c5 c8 10
  L1: inductor/axial d8 d14 10m
  C1: capacitor/film j14 -b14 10n
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [W1, 1+, 1-, GND, 2+, 2-]
wires:
  - AD.1+ -- b5 orange
  - AD.W1 -- a5 yellow
  - AD.1- -- a8 orange
  - AD.GND -- -t10 black
  - AD.2+ -- b14 blue
  - AD.2- -- -t17 black
  - e14 -- f14 blue
  - -t1 -- -b1 black
```

</details>

- 5〜8 列が Rs、8〜14 列が L1 (軸物のインダクタ)。14 列から青の短い線で溝を渡り、下の段の 14 列から C1 を下の − のレールへ
- CH1 は Rs の両端を差動で測る (1+ を 5 列、1− を 8 列)。CH2 (2+) は 14 列 (C1 の上の端)、2− は GND のレール
- 上下の − のレールは左端の黒い線でつなぐ。2 回目は C1 を 47 nF に挿し替える

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Square、100 Hz、Amplitude 1 V、Offset 1 V (0 V〜2 V) |
| Scope | CH1 = Rs の両端 (差動、10 mV/div。47 nF では 20 mV/div)、CH2 = v_C (1 V/div、0 V を下の端)。Time base 200 µs/div (マイクロ秒)、Trigger は CH1 の立ち上がり 1 mV (電流が流れ始めた所)、位置を左から 1 目盛 |
| Cursors | X1 = 最初の山、X2 = X1 から 10 周期後 (10 nF) か 5 周期後 (47 nF) の山 |
| Measure | CH2 の Maximum。山の時刻の差から周期を、山の高さの比から減衰を読む |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/05-transients/scope/10-lc-free-oscillation-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 C1 = 10 nF — 15.9 kHz で揺れ、10 周期 (628 µs) で振れが 0.39 倍に
time: 200us/div
trigger: ch1 rising 1mV at -4div
ch1: {wave: = 20mV * step(t) * exp(-t / 667us) * sin(2 * pi * 15.914kHz * t), range: 10mV/div, position: 2div}
ch2: {wave: = 2V * step(t) * (1 - exp(-t / 667us) * (cos(2 * pi * 15.914kHz * t) + 0.015 * sin(2 * pi * 15.914kHz * t))), range: 1V/div, position: -4div}
cursors: [31.42us, 659.8us]
measure: [vmax]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/05-transients/scope/10-lc-free-oscillation-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 C1 = 47 nF — 7.34 kHz に下がり、5 周期 (681 µs) で 0.36 倍に
time: 200us/div
trigger: ch1 rising 1mV at -4div
ch1: {wave: = 43.4mV * step(t) * exp(-t / 667us) * sin(2 * pi * 7.3374kHz * t), range: 20mV/div, position: 1.8div}
ch2: {wave: = 2V * step(t) * (1 - exp(-t / 667us) * (cos(2 * pi * 7.3374kHz * t) + 0.0325 * sin(2 * pi * 7.3374kHz * t))), range: 1V/div, position: -4div}
cursors: [68.14us, 749.6us]
measure: [vmax]
```

</details>

図の 2 本は、R = 30 Ω・L = 10 mH の直列 RLC に 0 → 2 V の段を加えた式で描いた理想の波形である。
上が電流 (CH1)、下がコンデンサの電圧 (CH2)。どちらも包絡線は同じ e^(−t/667 µs) で縮む。

### オシロスコープと信号発生器

| AD | 汎用の計器 |
| --- | --- |
| W1 | FG の OUT。Square、100 Hz、**2 Vpp、Offset 1 V**、出力は High-Z |
| 1+ / 1− | 汎用のオシロは差動で測れない。電流は、CH1 の先端を 5 列、CH2 の先端を 8 列に当て (グランドクリップは 2 本とも GND のレール)、Math の CH1 − CH2 で読む。その後で CH2 を 14 列に当て直して v_C を測る |
| 2+ | CH2 の先端を 14 列 (C1 の上の端)、グランドクリップを GND のレール |

**FG の 50 Ω は R に足される** (計算値)。R = 80 Ω になり、包絡線の時定数は 667 µs から 250 µs に縮む
(10 周期で 0.39 倍のはずが 0.08 倍)。周波数はほとんど変わらない (ζ (ゼータ) が小さいため)。FG を使うときは
「見るべき値」の α を R = 80 Ω で計算し直す。これは「抵抗が減衰を決める」ことの実験にもなる。

## 見るべき値

計算値。L = 10 mH、R = 30 Ω (Rs 10 Ω + 巻線抵抗 20 Ω の仮定)、入力は 0 → 2 V の段。

| 量 | C1 = 10 nF | C1 = 47 nF | 分かること |
| --- | --- | --- | --- |
| 固有周波数 f₀ | 15.9 kHz | 7.34 kHz | C を 4.7 倍にすると f は 1/√4.7 = 0.46 倍 |
| 周期 T | 62.8 µs | 136 µs | 山と山の時刻の差 |
| v_C の最初の山 | 3.91 V (31.4 µs) | 3.81 V (68.1 µs) | 中心 2 V から上へ 2 V 近く行き過ぎる |
| 1 周期ごとの振れの比 e^(−αT) | 0.910 | 0.815 | T が長いほど 1 周期の間に多く減る |
| X2 の山 (10 周期後 / 5 周期後) | 2.74 V (659.8 µs) | 2.65 V (749.6 µs) | 中心からの振れが 0.39 倍 / 0.36 倍 |
| 包絡線の時定数 2L / R | 667 µs | 667 µs | C によらない。R だけで決まる |
| Q = √(L/C) / R | 33 | 15 | 同じ R でも、C が小さいほど鋭い |
| 電流の最初の山 | 1.95 mA (CH1 で 19.5 mV) | 4.12 mA (41.2 mV) | およそ V / √(L/C) (2.0 mA・4.3 mA)。1/4 周期の間に少し減ってから山になる |

読んだ値から R を出す: 2 つの山の振れ (2 V を引いた値) の比を k、その間の周期の数を n とすると
R = −2L ln k / (n T)。10 nF で k = 0.743 / 1.908 = 0.39、n = 10 なら R = 30 Ω。テスターで測った r + 10 Ω より
大きければ、その差はコイルの交流の損失 (鉄心の損失や表皮効果) である。

分かること:

- **自由振動の周波数は L と C だけで決まり**、入力の大きさや R にほとんどよらない。電験の「共振周波数」と同じ式で、
  直列共振の回路を外から揺らさずに放っておくと、その周波数で鳴る
- **減衰は R が決める。** 抵抗が無ければ (超伝導のコイルでもなければ) 揺れは続かない。CH1 と CH2 を並べると、
  電流が 0 の所で電圧が山 (エネルギーは C に)、電圧が 2 V を通る所で電流が山 (エネルギーは L に) になっており、
  1/4 周期ずつずれている。行き来するたびに R が i²R で熱に変える
- 5-5 の R = 100 Ω (ζ = 0.16) では数回で揺れが消えたが、ここでは ζ = 0.015 なので何十回も揺れる

## LTspice での確かめ

`sim/10-lc-free-oscillation.cir` で、0 → 2 V の段を R = 30 Ω (Rs 10 Ω と巻線抵抗 20 Ω の仮定)・L = 10 mH・C1 に
加え、C1 = 10 nF と 47 nF を 1 回ずつ走らせた (W1 の出力の抵抗は 0)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 10 nF の最初の山 / 10 周期後の山 | 3.91 V / 2.74 V | 3.908 V / 2.743 V | 合う |
| 10 nF の周期 | 62.8 µs | 62.84 µs (2 V を上へ横切る時刻の差) | 合う |
| 47 nF の最初の山 / 5 周期後の山 | 3.81 V / 2.65 V | 3.806 V / 2.650 V | 合う |
| 47 nF の周期 | 136 µs | 136.3 µs | 合う |
| 電流の最初の山 (10 nF / 47 nF) | 1.95 mA / 4.12 mA | 1.954 mA / 4.124 mA | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen・Scope の節)。

参考: [LC回路 (Wikipedia)](https://ja.wikipedia.org/wiki/LC回路)
