---
book: analog-discovery
chapter: 5
id: 5-11
title: ツイン T ノッチ
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 5-11 ツイン T ノッチ

**ツイン T** は、R・R と 2C の T 字と、C・C と R/2 の T 字を並列にしただけの受動回路なのに、
ある 1 つの周波数だけをほぼ完全に落とす**ノッチ (帯域阻止) フィルタ**になる。
5-1〜5-9 のローパス・ハイパスとは違う「谷が 1 本だけ」という形を Network で見る。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/05-network/circuit/11-twin-t-notch.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 ツイン T ノッチ
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  Gv: ground 1,3
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  Gm1: ground 3,3
  R1: resistor 5,1 9,1 10k
  R2: resistor 9,1 13,1 10k
  C3: capacitor 9,1 9,3 20n l=$\mathrm{2C}$
  Gc3: ground 9,3
  C1: capacitor 5,5 9,5 10n
  C2: capacitor 9,5 13,5 10n
  R3: resistor 9,5 9,7 5k
  Gr3: ground 9,7
  M2: voltmeter 15,1 15,3 l=$\mathrm{CH2}$
  Gm2: ground 15,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 5,1 -- 5,5
  - 13,1 -- 13,5
  - 13,1 -- 15,1
```

</details>

- **上の T (R・R と 2C)**: R1・R2 (各 10 kΩ (キロオーム)) が入力から出力へ直列に並び、中点
  (`9,1`) から 2C (C3 = 20 nF) が GND へ落ちる
- **下の T (C・C と R/2)**: C1・C2 (各 10 nF) が入力から出力へ直列に並び、中点
  (`9,5`) から R/2 (R3 = 5 kΩ) が GND へ落ちる。入力 (x = 5) と出力 (x = 13) は上下の
  枝で共有 (`5,1 -- 5,5`、`13,1 -- 13,5` の縦線)
- ノッチ周波数 **f₀ = 1/(2πRC (π はパイ)) = 1/(2π × 10 kΩ × 10 nF) ≈ 1.59 kHz**
  (5-1 と同じ f<sub>c</sub> になるよう部品を選んだ)
- **分路の素子は種類が入れ替わる**のがツイン T の要。抵抗の T の中点には
  **コンデンサ** (2C)、コンデンサの T の中点には**抵抗** (R/2) を落とす。
  同じ種類 (2R・C/2) を落とすと、上の T は抵抗だけ・下の T はコンデンサだけの
  分圧器になり、谷はできない
- 20 nF は 10 nF を 2 個並列、5 kΩ は 10 kΩ を 2 個並列で作ると、C・R と
  ちょうど 2 倍・半分の比がそろう (E 系列の 22 nF・4.7 kΩ で代えると f₀ と谷の深さがずれる)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/05-network/breadboard/11-twin-t-notch.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: full
parts:
  R1: resistor c5 c12 10k
  R2: resistor b12 b20 10k
  C3a: capacitor d12 d14 10n
  C3b: capacitor a12 -t12 10n
  C1: capacitor h5 h12 10n
  C2: capacitor g12 g20 10n
  R3a: resistor i12 i16 10k
  R3b: resistor j12 -b12 10k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [W1, GND, 1+, 1-, 2+, 2-]
wires:
  - AD.GND -- -t9 black
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange [v10, h-20, v116]
  - AD.1- -- -t13 black
  - AD.2+ -- a20 blue
  - AD.2- -- -t22 black
  - e5 -- f5 yellow
  - e20 -- f20 blue
  - a14 -- -t14 black
  - j16 -- -b16 black
  - -t1 -- -b1 black
```

</details>

- **上の枝 (上のブロック)**: R1 (5〜12 列、行 c) → ノード A (12 列) → R2 (12〜20 列、行 b)。
  ノード A から C3 (2C = 20 nF) が上の − レール (AD.GND) へ。C3 は 10 nF の 2 本の並列で、
  C3a (12〜14 列、行 d) と、a12 と − レールの間に縦に立てた C3b
- **下の枝 (下のブロック)**: C1 (5〜12 列、行 h) → ノード B (12 列) → C2 (12〜20 列、行 g)。
  ノード B から R3 (R/2 = 5 kΩ) が下の − レールへ。R3 は 10 kΩ の 2 本の並列で、R3a (12〜16 列、行 i) と、
  j12 と − レールの間に縦に立てた R3b。下の − レールは
  1 列目の黒線 (`-t1 -- -b1`) で上の − レール (AD.GND) とつなぐ
- 入力 (5 列) と出力 (20 列) は、溝をまたぐ短い線 (`e5 -- f5` と `e20 -- f20`) で
  上下のブロックをつなぎ、R1・C1 の左端と R2・C2 の右端を共有する。
  ノード A (R の中点) とノード B (C の中点) は同じ 12 列だが、**溝で切れた上下の別の
  ブロック**にあるので互いにつながらない

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Amplitude 1 V |
| Network | Start 150 Hz、Stop 15 kHz、Log、Steps 201 (谷が細いので点数を増やす)、Reference: Channel 1 |

谷のすぐ手前、0.9 × f₀ = 1.432 kHz の 1 点を、オシロの時間波形で見たのが図3。
H(0.9 f₀) の大きさは 0.0527 (−25.6 dB)、位相は −87.0° なので、CH2 は CH1 (振幅 1 V) の
約 1/19 の 0.0527 V まで減り、山がほぼ 1/4 周期遅れる。f₀ ちょうどでは CH2 は理想の上では 0 V の
一直線になる (実機は部品の誤差で数十 mV ほど残る)。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/05-network/scope/11-twin-t-notch.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 谷の手前 (1.432 kHz) — CH2 は CH1 の 1/19 まで減る
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1.432kHz 1V, range: 500mV/div}
ch2: {wave: = 0.0527V * sin(2 * pi * 1.432kHz * t - 1.5184), range: 500mV/div}
measure: [vpp, freq]
```

</details>

## 見るべき値

計算値。回路方程式から求めた伝達関数
H(jω (ω はオメガ)) = (1 − (ωRC)²) / (1 − (ωRC)² + 4jωRC)。

| 周波数 | 利得 | 位相 |
| --- | --- | --- |
| 159 Hz (0.1×f₀) | −0.66 dB | −22.0° |
| 1.43 kHz (0.9×f₀) | −25.6 dB | −87.0° |
| **1.59 kHz (f₀)** | **理想は −∞ (深い谷)** | 谷の直前後で ±90° 付近から反転 |
| 1.75 kHz (1.1×f₀) | −26.4 dB | +87.3° |
| 15.9 kHz (10×f₀) | −0.66 dB | +22.0° |

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/05-network/graph/11-twin-t-notch.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図4 1.59 kHz だけに深い谷 — 谷の前後で位相が −90° 付近から +90° 付近へ跳ぶ
x: 周波数 Hz log 150..15k
y:
  - 利得 dB -50..0
  - 位相 deg -90..90
lines:
  利得 dB: -10*log10(1+16*(x/1591.5)^2/(1-(x/1591.5)^2)^2)
  位相 deg: -deg(atan(4*(x/1591.5)/(1-(x/1591.5)^2)))
notes:
  - mark 159
  - mark 1.432k
  - mark 1.751k
  - mark 15.9k
```

</details>

分かること:

- **f₀ をまたいで利得が急に深く落ち、また戻る。** ローパス・ハイパスのような
  「そこから先はずっと落ちたまま」ではなく、**1 点だけ落ちてすぐ回復する**のが
  ノッチの形。実測の谷の深さは部品の精度 (R・C のばらつき) で決まり、1%
  精度の部品でも −30〜−40 dB 程度が目安 (理論の −∞ には届かない)
- **谷の下側 (f < f₀) と上側 (f > f₀) で位相の符号が反転する。** 下側では
  入力より遅れ (−側)、上側では進み (+側) になり、ちょうど f₀ で符号が
  入れ替わる — 6-4 の自己共振 (SRF) でも同じ位相反転が出る
- **上下で対称な形。** 0.1×f₀ と 10×f₀、0.9×f₀ と 1.1×f₀ で利得の値がそれぞれ
  同じ (−0.66 dB、−25.6 / −26.4 dB とほぼ対称) になっている。ツイン T の
  R・R・2C と C・C・R/2 という部品比がこの対称性を作っている

## LTspice での確かめ

`sim/11-twin-t-notch.cir` で図1 (R 10 kΩ ×2・2C 20 nF、C 10 nF ×2・R/2 5 kΩ、理想の素子) を解いた。本文の計算は無負荷なので、無負荷 (表の値) と、CH2 の入力 1 MΩ ∥ 24 pF を付けた場合の両方を読んだ。

<details><summary>結果の表</summary>

| 周波数 | 本文の数字 | LTspice (無負荷) | LTspice (1 MΩ ∥ 24 pF) | 判定 |
| --- | --- | --- | --- | --- |
| 159 Hz (0.1 f₀) | −0.66 dB、−22.0° | −0.657 dB、−22.0° | −0.81 dB、−21.7° | 合う (入力の負荷で 0.15 dB 下がる) |
| 1.43 kHz (0.9 f₀) | −25.6 dB、−87.0° | −25.56 dB、−87.0° | −25.62 dB、−86.7° | 合う |
| 1.75 kHz (1.1 f₀) | −26.4 dB、+87.3° | −26.44 dB、+87.3° | −26.49 dB、+87.5° | 合う |
| 15.9 kHz (10 f₀) | −0.66 dB、+22.0° | −0.657 dB、+22.0° | −0.70 dB、+22.0° | 合う |
| 谷の深さ | 理想は −∞ | 約 −84 dB (格子 400 点/decade の刻みで f₀ に当たらない値) | 約 −84 dB | 合う (実機は部品の誤差で −30〜−40 dB) |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Network の節)。ツイン T の伝達関数は回路方程式による導出 (自分で確かめた)。
