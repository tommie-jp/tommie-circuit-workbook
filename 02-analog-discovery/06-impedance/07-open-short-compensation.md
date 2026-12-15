---
book: analog-discovery
chapter: 6
id: 6-7
title: Open / Short 補償
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 6-7 Open / Short 補償

6-1〜6-6 は基準抵抗だけで測ってきたが、ブレッドボードの配線自体にも
寄生 (8-2 の列間容量、8-3 のジャンパのインダクタンス) がある。**DUT を挟む前に
「何もつながない (Open)」「ショートする (Short)」の 2 回測っておく**と、
この寄生を計算で差し引ける。10 kΩ (キロオーム) という比較的大きな抵抗を、補償の
あり・なしで比べる。

## 回路図

DUT の位置 (2+/2− の手前) だけを 3 通りに変える。回路そのものは 6-1 と同じ。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/06-impedance/circuit/07-open-short-compensation.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 DUT の位置を Open・Short・実測の 3 通りに
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [GND, 2-, 2+, 1-, W1, 1+]
  Rref: resistor 3,3 6,3 10k
  Rdut: resistor 9,3 12,3 10k l=$\mathrm{R_{DUT}}$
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

- **Open**: R<sub>DUT</sub> の場所に**何も挿さない** (`9,3` と `12,3` の間を空けたまま)
- **Short**: R<sub>DUT</sub> の場所を**ジャンパ線 1 本**に差し替える (`9,3` と `12,3` の間を導線に)
- **実測**: R<sub>DUT</sub> (10 kΩ) を挿す

## 実体配線図

6-1 と同じ配線。R<sub>DUT</sub> の場所だけ、何も挿さない・ジャンパ 1 本・
10 kΩ の抵抗、の 3 通りに差し替える。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/06-impedance/breadboard/07-open-short-compensation.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  Rref: resistor c5 c10 10k
  Rdut: resistor d10 d14 10k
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

R<sub>DUT</sub> (10〜14 列) を空ける・ジャンパにする・10 kΩ にする、の 3 通り。
Open のとき、14 列 (2− 側) は浮かず、**GND と 2− にはそのままつながっている** ので、Open は「R<sub>DUT</sub> の 2 端子間だけが開いている」
状態になる。

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、**1 MHz**、Amplitude 1 V |
| Scope | CH1 = Rref の両端、CH2 = R<sub>DUT</sub> の両端 |
| Measure | CH1・CH2 の Amplitude、CH2 の CH1 に対する Phase |

低い周波数では寄生が小さすぎて見えないので、**あえて 1 MHz**で測る
(6-1〜6-6 の 1 kHz よりずっと高い)。
計器は Analog Discovery 3 の Wavegen と Scope (6-1 と同じ。1 MHz は 2×15 ヘッダ直の帯域 9 MHz に収まる)。

実測 (補償前) のオシロの画面。R<sub>DUT</sub> = 10 kΩ を挿し、寄生 (C<sub>stray</sub> = 2.5 pF、L<sub>stray</sub> = 43 nH) が乗った生の読み。
Z<sub>meas</sub> = 9.88 kΩ ∠−8.9° を使うと、電流は 1 V / \|10 kΩ + Z<sub>meas</sub>\| = 50.5 µA (マイクロアンペア)、
CH1 は 50.5 µA × 10 kΩ = 0.505 V、CH2 は 50.5 µA × 9.88 kΩ = 0.498 V。
CH2 が CH1 より約 9° 遅れるぶんが、Open で測った寄生容量の効き。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/06-impedance/scope/07-open-short-compensation.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 補償前は CH2 が CH1 より 8.9° 遅れる
time: 500ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 1MHz 0.505V, range: 200mV/div}
ch2: {wave: sine 1MHz 0.498V phase -8.9deg, range: 200mV/div}
measure: [vpp, phase]
```

</details>

## 見るべき値

計算値。8-2 の列間容量 (**C<sub>stray</sub> ≈ 2.5 pF**) と 8-3 のジャンパの
インダクタンス (**L<sub>stray</sub> ≈ 43 nH**) を、それぞれ Open・Short 測定の
寄生モデルとして使う。1 MHz、R<sub>DUT</sub> = 10 kΩ (実測値) として計算。

| 測定 | 計算に使う寄生 | 結果 |
| --- | --- | --- |
| Open (Z<sub>open</sub>) | C<sub>stray</sub> = 2.5 pF | Z<sub>open</sub> = 1/(2πfC (π はパイ)) ≈ −j63.7 kΩ |
| Short (Z<sub>short</sub>) | L<sub>stray</sub> = 43 nH | Z<sub>short</sub> = 2πfL ≈ +j0.27 Ω (ほぼ 0) |
| 補償前 (生の測定値) | Z<sub>meas</sub> = Z<sub>short</sub> + (R<sub>DUT</sub> ∥ Z<sub>open</sub>) | \|Z<sub>meas</sub>\| ≈ 9.88 kΩ、位相 ≈ −8.9° |
| **補償後** | Z<sub>DUT</sub> = (Z<sub>meas</sub> − Z<sub>short</sub>) × Z<sub>open</sub> / (Z<sub>open</sub> − (Z<sub>meas</sub> − Z<sub>short</sub>)) | **10.00 kΩ、位相 0.0°** (元の 10 kΩ に戻る) |

同じ計算を周波数に対して並べると、補償の効きが周波数とともに大きくなるのが分かる (図4)。

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/06-impedance/graph/07-open-short-compensation.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図4 補償前は 1 MHz で −8.9°・9.88 kΩ にずれ、補償後は 10 kΩ・0° に戻る
x: 周波数 Hz log 10k..10M
y:
  - インピーダンス kΩ 0..11
  - 位相 deg -90..10
lines:
  "補償前 |Z| kΩ": sqrt((10/(1+(2*pi*x*10k*2.5p)^2))^2 + (2*pi*x*43n/1k - 10*(2*pi*x*10k*2.5p)/(1+(2*pi*x*10k*2.5p)^2))^2)
  "補償後 |Z| kΩ": 10 + 0*x
  補償前 位相 deg: deg(atan2(2*pi*x*43n - 10k*(2*pi*x*10k*2.5p)/(1+(2*pi*x*10k*2.5p)^2), 10k/(1+(2*pi*x*10k*2.5p)^2)))
  補償後 位相 deg: 0*x
notes:
  - mark 1M
```

</details>

分かること:

- **補償しないと、ただの抵抗のはずが「約 8.9° の位相を持つ何か」に見えてしまう。**
  実際は R<sub>DUT</sub> = 10 kΩ の純抵抗なのに、Open で測った並列の寄生容量が
  1 MHz では無視できなくなり、見かけの \|Z\| も 9.88 kΩ とわずかに低く出る
- **Open (並列の漏れ) と Short (直列のリード) は効き方が逆。** 大きい R<sub>DUT</sub>
  (この題の 10 kΩ) では Open の寄生が支配的で、Short の寄生 (0.27 Ω) は
  ほぼ無視できる。小さい R<sub>DUT</sub> (6-3 のような数十〜数百 Ω) では逆に
  Short の寄生のほうが効いてくる
- **この Open/Short の考え方は、VNA (NanoVNA・LiteVNA64 など) の校正 (Open・Short・Load) と同じ
  発想**。測定治具そのものの寄生を先に測って引き算する、という基本は
  計測全般で共通する

## LTspice での確かめ

`sim/07-open-short-compensation.cir` で、Rref 10 kΩ に L<sub>stray</sub> 43 nH を直列、R<sub>DUT</sub> 10 kΩ に C<sub>stray</sub> 2.5 pF を並列にして 1 MHz で解いた (寄生は本文の仮定で、**実測ではない**)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 補償前の \|Z<sub>meas</sub>\| | 9.88 kΩ | 9.88 kΩ | 合う |
| 補償前の位相 | −8.9° | −8.9° | 合う |
| CH1 (Rref の両端) | 0.505 V | 0.504 V | 合う |
| CH2 | 0.498 V | 0.498 V | 合う |
| Z<sub>open</sub> = 1 / (2πfC) | −j63.7 kΩ | (式) 63.66 kΩ | 合う |
| Z<sub>short</sub> = 2πfL | +j0.27 Ω | (式) 0.270 Ω | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Impedance の節)。Open/Short 補償の式 Z<sub>DUT</sub> = (Z<sub>meas</sub> − Z<sub>short</sub>) ×
Z<sub>open</sub> / (Z<sub>open</sub> − (Z<sub>meas</sub> − Z<sub>short</sub>)) は LCR メータで一般に使われる
2 端子補償の式 (自分で確かめた)。寄生の値は 8-2・8-3 の仮定値を流用。
