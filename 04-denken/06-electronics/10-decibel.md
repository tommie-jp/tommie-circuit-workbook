---
book: denken
chapter: 6
id: 6-10
title: デシベル — 増幅度と減衰を dB で
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 6-10 デシベル — 増幅度と減衰を dB で

増幅度や減衰を倍率のまま扱うと、何段もつないだときに掛け算が続く。**デシベル (dB)** は倍率の
対数で、段をつなぐと**足し算**になる。抵抗の分圧で 1/2 に減らす段 (−6 dB) と、OP アンプで 4 倍にする段
(+12 dB) をつなぎ、全体が 2 倍 (+6 dB) になることを、各段の振幅を測って確かめる。電圧の dB は
20 log₁₀、電力の dB は 10 log₁₀ で、同じ抵抗の上なら同じ値になることも数で見る。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| G_v = 20 log₁₀ (V₂ / V₁) [dB] | 電圧の利得。V₂ / V₁ が 1 より小さければ負 (減衰) |
| G_p = 10 log₁₀ (P₂ / P₁) [dB] | 電力の利得。同じ抵抗 R の上なら P = V² / R なので G_p = G_v |
| G = G₁ + G₂ + … | 段をつなぐと、倍率は掛け算、dB は足し算 |
| 2 倍 = +6.02 dB、1/2 = −6.02 dB、10 倍 = +20 dB、1/√2 = −3.01 dB | よく使う値。電力の 1/2 も −3.01 dB |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/06-electronics/circuit/10-decibel.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 1/2 に減らす分圧 (A) と 4 倍の非反転増幅 (B) をつなぐ
parts:
  V1: sine 1,2 1,6 0.5 l=$\mathrm{W1}$
  Ra: resistor 2,2 4,2 10k
  Rb: resistor 5,2 5,6 10k
  U1: opamp 8,3 +up TL072
  R1: resistor 7,4 7,6 10k
  Rf: resistor 7,4 10,4 30k
  OUT: port 12,3
  G1: ground 1,6
wires:
  - 1,2 -- 2,2
  - 4,2 -- 5,2 |- U1.+
  - 7,4 |- U1.-
  - U1.out -- 10,3 -- 12,3
  - 10,4 -- 10,3
  - 1,6 -- 5,6 -- 7,6
notes:
  - text 1,1.3 blue: 入力 (CH1)
  - text 5,1.3 blue: A (CH2、1 回目)
  - text 11,2.3 blue: B (CH2、2 回目)
style:
  standard: jis
  grid: on
spice:
  U1: vp=5 vn=-5
```

</details>

- Ra と Rb (どちらも 10 kΩ (キロオーム)) の分圧で、A の電圧は入力の 1/2 (**−6.02 dB**)
- U1 (TL072 の 1 回路目) は非反転増幅。増幅度 1 + Rf / R1 = 1 + 30k/10k = 4 倍 (**+12.04 dB**)。
  OP アンプの + 入力には電流がほぼ流れないので、増幅の段をつないでも A の電圧は変わらない
- 入力は AD の Wavegen (W1) の正弦波、1 kHz、振幅 0.5 V。電源は AD の Supplies の ±5 V

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/06-electronics/breadboard/10-decibel.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  Ra: resistor c5 c12 10k
  Rb: resistor j12 -b12 10k
  U1: dip8 @ f20 r180 TL072
  R1: resistor a26 -t26 10k
  Rf: resistor d26 d29 30k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, 1+, W1, 1-, 2+, 2-, V-, V+]
wires:
  - AD.GND -- -t3 black
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange
  - AD.1- -- -t9 black
  - AD.2+ -- a12 blue
  - AD.2- -- -t15 black
  - AD.V- -- a20 purple
  - AD.V+ -- +t28 red
  - e12 -- f12 green
  - d12 -- d21 green
  - c22 -- c26 green
  - b23 -- b29 green
  - j23 -- +b23 red
  - j20 -- -b20 black
  - g21 -- g22 green
  - -t2 -- -b2 black
  - +t30 -- +b30 red
notes:
  - text small: 2 回目は AD.2+ を a29 (出力 B) に挿し替える。使わない 2 回路目は 5 番を GND、6・7 番をつなぐ
```

</details>

- 5〜12 列が Ra。12 列が A で、緑の短い線で溝を渡り、下の段の 12 列から Rb を下の − のレールへ
- TL072 は `r180` で置き、上の段 (e20〜e23) が 4・3・2・1 番。A から緑の線 (d 行) で 21 列 (3 番、IN1+) へ
- 2 番 (IN1−、22 列) から緑の線で 26 列へ運び、R1 (− のレールへ) と Rf (26〜29 列) を集める。
  1 番 (OUT1、23 列) から緑の線 (b 行) で 29 列へ。29 列が出力 B
- 4 番 (V−、20 列) に AD の V− (紫)。8 番 (V+) は下の段の f23 で、j23 から + のレール (下) へ。
  上下の + のレールと − のレールは右端・左端の線でつなぐ

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V、V− = −5 V |
| Wavegen | W1: Sine、1 kHz、Amplitude 0.5 V、Offset 0 V |
| Scope (1 回目) | CH1 = 入力、CH2 = A。2 ch とも 200 mV/div。Time base 200 µs/div (マイクロ秒)、Trigger は CH1 の立ち上がり 0 V |
| Scope (2 回目) | CH2 = B (出力) |
| Measure | CH1・CH2 の Amplitude。比を dB にする (WaveForms の Network を使えば dB で直接出る) |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/06-electronics/scope/10-decibel-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 1 回目 — A (CH2) は入力の 1/2。20 log₁₀ 0.5 = −6.02 dB
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 500mV, range: 200mV/div}
ch2: {wave: ch1 | gain 0.5, range: 200mV/div}
measure: [vpp, vmax]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/06-electronics/scope/10-decibel-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 2 回目 — B (CH2) は入力の 2 倍。−6.02 dB + 12.04 dB = +6.02 dB
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 500mV, range: 500mV/div}
ch2: {wave: ch1 | gain 2, range: 500mV/div}
measure: [vpp, vmax]
```

</details>

2 枚とも、2 ch を同じ V/div にそろえ、高さの比がそのまま倍率になるようにした。

### オシロスコープと信号発生器

1− と 2− は GND のレールなので、測り方は GND 基準のままでよい
([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)・
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。

| AD | 汎用の計器 |
| --- | --- |
| W1 | FG の OUT。Sine、1 kHz、**1 Vpp** (AD の Amplitude 0.5 V は山の高さ)、Offset 0 V、出力は High-Z |
| V+ / V− | 2 出力の安定化電源で ±5 V。電流制限は各 10 mA |
| 1+ | CH1 の先端を 5 列 (入力)、グランドクリップを GND のレール |
| 2+ | CH2 の先端を 12 列 (A)、2 回目は 29 列 (B)。グランドクリップは GND のレール |

- **FG の 50 Ω (オーム) は Ra に直列に足される** (計算値)。A は 10k / (10k + 10k + 50) = 0.4988 倍 (−6.04 dB) になり、
  入力を CH1 で FG の端子で測るなら差は 0.02 dB で無視できる
- 汎用のオシロの Math に dB の換算が無ければ、Measure の Vpp を読んで電卓で 20 log₁₀ をとる

## 見るべき値

計算値。OP アンプは理想として計算した。

| 測る所 | 振幅 | 入力に対する倍率 | dB | 分かること |
| --- | --- | --- | --- | --- |
| 入力 | 0.50 V | 1 | 0 dB | 基準 |
| A (分圧の後) | 0.25 V | 0.5 | −6.02 dB | 1/2 は −6 dB |
| B ÷ A (増幅の段だけ) | — | 4 | +12.04 dB | 4 = 2 × 2 なので 6 dB の 2 倍 |
| B (出力) | 1.00 V | 2 | +6.02 dB | −6.02 + 12.04 = +6.02。倍率の 0.5 × 4 = 2 と同じ |

同じ数を電力で見る: B に 10 kΩ の負荷をつないだとすると、電力は入力を 10 kΩ にかけたときの 2² = 4 倍。
10 log₁₀ 4 = **6.02 dB** で、電圧の 20 log₁₀ 2 と同じになる (同じ抵抗の上だから)。抵抗が違えば電力の dB と
電圧の dB は一致しない。

| 倍率 (電圧) | dB | 倍率 (電力) |
| --- | --- | --- |
| 10 | +20 dB | 100 |
| 2 | +6.02 dB | 4 |
| √2 = 1.414 | +3.01 dB | 2 |
| 1/√2 = 0.707 | −3.01 dB | 1/2 |
| 1/10 | −20 dB | 1/100 |

分かること:

- **dB は足し算で済む。** 増幅 40 dB、ケーブルの損失 −6 dB、減衰器 −20 dB をつなげば、全体は 14 dB。
  倍率なら 100 × 0.5 × 0.1 = 5 倍 (= 14 dB)。電験の計算でも、段ごとの dB を足して全体を出す
- 「−3 dB」は電圧で 0.707 倍、電力で 1/2。フィルタの遮断周波数 (6-9 の f_H) は、この −3 dB の所で決める
- 0 dB は 1 倍、負の dB は減衰。dB は比なので、基準 (入力) を決めないと数にならない

## LTspice での確かめ

`sim/10-decibel.cir` で理想のオペアンプ (利得 10⁶) を使い、0.5 V、1 kHz で AC 解析を行った。
dB は LTspice の振幅から 20 log₁₀ で出した (`.meas` の dB の向きを当てにしないため)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| A の振幅 / dB | 0.25 V / −6.02 dB | 0.2500 V / −6.021 dB | 合う |
| B の振幅 / dB | 1.00 V / +6.02 dB | 1.0000 V / +6.021 dB | 合う |
| 増幅の段 (B ÷ A) | 4 倍 / +12.04 dB | 4.000 倍 / +12.04 dB | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen・Supplies・Scope・Network の節)。TL072 のピンの並びと電源の範囲は
[Texas Instruments TL07x のデータシート](https://www.ti.com/lit/ds/symlink/tl071.pdf)。

参考: [デシベル (Wikipedia)](https://ja.wikipedia.org/wiki/デシベル)
