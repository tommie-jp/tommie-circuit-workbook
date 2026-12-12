---
book: analog-discovery
chapter: 6
id: 6-6
title: 電解とセラミックの違い
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 6-6 電解とセラミックの違い

6-2 では電解コンデンサの ESR を測った。同じ 4.7 µF (マイクロファラド) でも**セラミック**なら
ESR がずっと小さく、位相は −90° にほぼぴったり近づく。同じ回路・同じ Rref で
部品だけを差し替え、2 種類のコンデンサの違いを数字で比べる。

## 回路図

6-2 と同じ回路。C<sub>DUT</sub> を電解 → セラミックに差し替える。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/06-impedance/circuit/06-electrolytic-vs-ceramic.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 基準抵抗と DUT (電解からセラミックに差し替え)
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [GND, 2-, 2+, 1-, W1, 1+]
  Rref: resistor 3,3 6,3 33
  Cdut: capacitor 9,3 12,3 4.7u l=$\mathrm{C_{DUT}}$
  G1: ground 14,3
wires:
  - AD.W1 -| 3,3
  - AD.1+ -| 3,3
  - AD.1- -| 6,3
  - 6,3 -- 9,3
  - AD.2+ -| 9,3
  - AD.2- -| 12,3
  - 12,3 -- 14,3
  - AD.GND -| 14,3
```

</details>

## 実体配線図

6-2 と同じ配線。**電解 (帯を GND 側に) → セラミック (極性なし、向きは自由)**
に差し替えるだけ。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/06-impedance/breadboard/06-electrolytic-vs-ceramic.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  Rref: resistor c5 c10 33
  Cdut: capacitor/electrolytic d10(+) d14(-) 4.7uF v=16V
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [W1, 1+, 1-, 2+, 2-, GND]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange [h10]
  - AD.1- -- a10 green
  - AD.2+ -- b10 white [h10]
  - AD.2- -- b14 gray
  - a14 -- -t14 black
  - AD.GND -- -t17 black
```

</details>

セラミックに差し替えるときは `capacitor/ceramic` (極性なし。どちら向きでもよい)。

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、1 kHz、Amplitude 0.4 V、**Offset 0.5 V** (電解に逆電圧をかけないため) |
| Scope | CH1 = Rref の両端、CH2 = C<sub>DUT</sub> の両端。Range は両方 200 mV/div |
| Measure | CH1・CH2 の Amplitude、CH2 の CH1 に対する Phase |

**W1 にオフセットを足す理由。** オフセット無しの正弦波だと、C<sub>DUT</sub> の両端は
0 V を中心に ±0.26 V 振れ、半周期ごとに電解の − 側が + 側より高くなる (逆電圧)。
Offset 0.5 V を足すと、コンデンサは 0.5 V に充電された上で ±0.26 V 振れる
(約 0.24〜0.76 V) ので、+ 側が常に高いまま測れる。Rref には直流が流れないので
(充電は 33 Ω (オーム) × 4.7 µF ≈ 0.16 ms で終わる) CH1 は 0 V 中心のまま、CH2 だけ
0.5 V 持ち上がる。Amplitude と Phase は交流分だけを見るので、下の値は変わらない。
セラミックに差し替えたときも同じ設定のまま測る (比べる条件を揃える)。
計器は Analog Discovery 3 の Wavegen と Scope (6-2 と同じ。Impedance 計器を使わずに値を自分で読むため)。

セラミックに差し替えたときのオシロの画面。電流は 6-2 の電解のときより大きい。
ESR が 8 Ω から 0.02 Ω に減り、回路全体の \|Z\| が 53.2 Ω から 47.3 Ω に下がるため、
I = 0.4 V / 47.3 Ω = 8.46 mA、CH1 は 8.46 mA × 33 Ω = 0.279 V (電解は 0.248 V)、
CH2 は 8.46 mA × 33.86 Ω = 0.286 V (電解は 0.262 V)。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/06-impedance/scope/06-electrolytic-vs-ceramic.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 セラミックの CH2 は CH1 より 90° 近く遅れる
time: 500us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.279V, range: 100mV/div}
ch2: {wave: sine 1kHz 0.286V offset 0.5V phase -89.97deg, range: 100mV/div, position: -5div}
measure: [vpp, avg, phase]
```

</details>

図3 の位相は CH1 に対して −90.0°。6-2 の図3 (電解) の −76.7° より 13° 深い。

## 見るべき値

計算値。Xc = 1/(2πfC (π はパイ)) = 33.86 Ω (両方共通、1 kHz・4.7 µF)。電解の ESR は
6-2 と同じ **目安 8 Ω**、セラミックの ESR は **目安 0.02 Ω** とした
(データシートに明記されないことが多く、良質なセラミックの代表値として仮定)。

| 部品 | \|Z\| | 位相 | ESR (逆算) |
| --- | --- | --- | --- |
| 電解 4.7 µF | 34.8 Ω | −76.7° | 8.0 Ω |
| セラミック 4.7 µF | 33.9 Ω | **−89.97°** | 0.02 Ω |

同じモデル (C + ESR) で周波数を振ると、ESR の差は位相にだけはっきり出る (図4)。

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/06-impedance/graph/06-electrolytic-vs-ceramic.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図4 |Z| はほぼ同じでも、電解の位相は 1 kHz で −76.7° まで浅い
x: 周波数 Hz log 100..100k
y:
  - インピーダンス Ω log
  - 位相 deg -90..0
lines:
  "電解 |Z| Ω": sqrt(8^2+(1/(2*pi*x*4.7u))^2)
  "セラミック |Z| Ω": sqrt(0.02^2+(1/(2*pi*x*4.7u))^2)
  電解 位相 deg: -deg(atan2(1/(2*pi*x*4.7u), 8))
  セラミック 位相 deg: -deg(atan2(1/(2*pi*x*4.7u), 0.02))
notes:
  - mark 1k
```

</details>

周波数が上がって X<sub>C</sub> が ESR に近づくほど電解の位相は 0° へ戻り、\|Z\| は
8 Ω で下げ止まる。セラミックは 100 kHz でも −86.6° にとどまる (ESL はモデルに入れていない)。

分かること:

- **セラミックは位相がほぼ −90° ぴったり。** 6-2 の電解 (−76.7°) と比べて
  13° 以上も理想に近い — ESR が 400 分の 1 程度しかないことが、位相の差に
  はっきり表れる
- **\|Z\| はほとんど同じ (34.8 Ω vs 33.9 Ω) なのに、位相は大きく違う。**
  振幅だけを見ていては ESR の違いに気づけない。**位相まで見て初めて
  「良いコンデンサ」かどうかが分かる**、というのがこの題の要点
- 用途への含み: **電源のデカップリング**のように高周波でインピーダンスを
  低く保ちたい用途では、ESR の小さいセラミックが有利。**大容量が必要な平滑**
  用途では、価格・体積の面で電解が有利 (10 章で電源のリップルを扱うときに
  この違いが効いてくる)

## LTspice での確かめ

`sim/02-capacitor-c-esr.cir` (6-2 と同じ回路、ESR を 8 Ω と 0.02 Ω に振る) で解いた。ESR は本文の仮定で、**実測ではない**。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 電解 (ESR 8 Ω) の \|Z\|、位相 (1 kHz) | 34.8 Ω、−76.7° | 34.8 Ω、−76.7° | 合う |
| セラミック (ESR 0.02 Ω) の \|Z\|、位相 (1 kHz) | 33.9 Ω、−89.97° | 33.9 Ω、−90.0° | 合う |
| セラミックの CH1・CH2 | 0.279 V・0.286 V | 0.279 V・0.287 V | 合う |
| セラミックの位相 (100 kHz) | −86.6° | −86.6° | 合う |
| 電解の位相 (100 kHz) | 0° 側へ戻る | −2.4° (X<sub>C</sub> 0.34 Ω が ESR 8 Ω よりずっと小さい) | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Impedance の節)。ESR の代表値は一般的な部品の傾向による仮定 (実測すると
個体差・周波数依存で変わる)。
