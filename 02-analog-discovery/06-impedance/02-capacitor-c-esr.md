---
book: analog-discovery
chapter: 6
id: 6-2
title: コンデンサの C と ESR
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 6-2 コンデンサの C と ESR

実物のコンデンサは、理想の C だけでなく**直列に小さな抵抗 (ESR)** を持つ。
6-1 と同じ基準抵抗の仕組みで、電解コンデンサの Z = ESR − j/(ωC (ω はオメガ)) を測り、
振幅比から |Z|、位相から ESR と C を分けて取り出す。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/06-impedance/circuit/02-capacitor-c-esr.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 基準抵抗と電解コンデンサ
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [GND, 2-, 2+, 1-, W1, 1+]
  Rref: resistor 3,3 6,3 33
  Cdut: ecap 9,3 12,3 4.7u l=$\mathrm{C_{DUT}}$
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

- C<sub>DUT</sub> は 4.7 µF (マイクロファラド) の小型電解コンデンサ。**電解は極性がある**ので、
  帯 (−側) を GND 側に向ける
- Rref は 33 Ω (オーム)。ESR (数 Ω) と Xc (数十 Ω) を足した |Z| に近い値を選ぶと、
  1ch と 2ch の振幅が同じ桁になって読みやすい

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/06-impedance/breadboard/02-capacitor-c-esr.svg)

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

- 電解コンデンサは**帯のある側 (−) を 14 列 = GND 側**に挿す。逆に挿すと壊れる
- 配線の考え方は 6-1 と同じ。10 列が Rref とコンデンサの中点

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、1 kHz、Amplitude 0.4 V、**Offset 0.5 V** (電解に逆電圧をかけないため) |
| Scope | CH1 = Rref の両端、CH2 = C<sub>DUT</sub> の両端。Range は両方 100 mV/div (CH2 は Offset 0.5 V を 5 目盛下げて中央に) |
| Measure | CH1・CH2 の Amplitude、CH2 の CH1 に対する Phase |

**W1 にオフセットを足す理由。** オフセット無しの正弦波だと、C<sub>DUT</sub> の両端は
0 V を中心に ±0.26 V 振れ、半周期ごとに電解の − 側が + 側より高くなる (逆電圧)。
Offset 0.5 V を足すと、コンデンサは 0.5 V に充電された上で ±0.26 V 振れる
(約 0.24〜0.76 V) ので、+ 側が常に高いまま測れる。Rref には直流が流れないので
(充電は 33 Ω × 4.7 µF ≈ 0.16 ms で終わる) CH1 は 0 V 中心のまま、CH2 だけ
0.5 V 持ち上がる。Amplitude と Phase は交流分だけを見るので、下の値は変わらない。

Xc がまだ ESR より大きいので、位相は −90° に近いがぴったりではない。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/06-impedance/scope/02-capacitor-c-esr.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 CH2 (C の電圧) が CH1 (電流) より 76.7° 遅れる — 90° に足りないぶんが ESR
time: 500us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.248V, range: 100mV/div}
ch2: {wave: sine 1kHz 0.262V offset 0.5V phase -76.7deg, range: 100mV/div, position: -5div}
measure: [vpp, avg, phase]
```

</details>

Vpp の半分が表の振幅 (CH1 0.248 V・CH2 0.262 V)。CH2 の Avg 0.5 V がオフセットの分。

## 見るべき値

計算値。ESR はデータシートに載っていないことが多く、ここでは小型電解 (4.7 µF) の
目安として **ESR ≈ 8 Ω** を仮定した (実測すると個体差で変わる)。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| Xc = 1/(2πfC (π はパイ)) | 33.9 Ω | 理想のリアクタンス |
| CH1 (Rref の両端) | 0.248 V | I ≈ 7.5 mA |
| CH2 (C<sub>DUT</sub> の両端) | 0.262 V、位相 −76.7° | \|Z\| = 34.8 Ω |
| 分けた ESR と C | ESR ≈ \|Z\|cos(76.7°) = 8 Ω、Xc ≈ \|Z\|sin(76.7°) = 33.9 Ω → C ≈ 4.7 µF | 位相が −90° より浅いぶんが ESR |

位相が −90° にどれだけ足りないかで ESR の大きさが分かる。**セラミックコンデンサに
差し替えると位相はほぼ −90° になる** (6-6 で比べる)。

## LTspice での確かめ

`sim/02-capacitor-c-esr.cir` で図1 (Rref 33 Ω、4.7 µF に ESR 8 Ω を直列、W1 の振幅 0.4 V) を 1 kHz で解いた。ESR は本文の仮定 (8 Ω) で、**実測ではない**。0.5 V のオフセットは直流なので交流解析には出ない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| CH1 (Rref の両端) | 0.248 V | 0.248 V | 合う |
| CH2 (C の両端) | 0.262 V | 0.262 V | 合う |
| \|Z\| | 34.8 Ω | 34.8 Ω (= 33 Ω × 1.054) | 合う |
| 位相 (CH2 − CH1) | −76.7° | −76.7° | 合う |
| ESR の逆算 | 8 Ω | \|Z\| cos 76.7° = 8.0 Ω | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Impedance の節)。
