---
book: analog-discovery
chapter: 3
id: 3-7
title: ノイズ波形と RC フィルタ
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 3-7 ノイズ波形と RC フィルタ

Wavegen の Function には **Noise** (乱数のような波形) もある。3-2 と同じ RC
ローパスに通し、**フィルタの遮断周波数を変えると、通り抜けてくる雑音の量が
どう変わるか**を確かめる。4 章で FFT を使う前の、時間領域からの下ごしらえ。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/03-wavegen/circuit/07-noise-rc-filter.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 RC ローパス (ノイズを通す)
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  R1: resistor 5,1 7,1 1k
  C1: capacitor 7,1 7,3 100n
  M2: voltmeter 9,1 9,3 l=$\mathrm{CH2}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 1,3 -- 3,3 -- 7,3 -- 9,3
  - 7,1 -- 9,1
```

</details>

V1 の記号は正弦だが、実際は Wavegen の Function を **Noise** にして使う (3-1 と
同じ考え方)。R1 (1 kΩ (キロオーム))・C1 で 3-2 と同じ RC ローパス。CH1 が入力 (ノイズその
もの)、CH2 が出力 (フィルタを通ったあと)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/03-wavegen/breadboard/07-noise-rc-filter.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery 3
board: half
parts:
  R1: resistor c6 c10 1k
  C1: capacitor c15 c20 100n
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 1+, W1, 1-, 2+, 2-]
wires:
  - AD.GND -- -t2 black
  - AD.W1 -- a6 yellow
  - AD.1+ -- b6 orange
  - AD.1- -- -t8 black
  - b10 -- b15 green
  - AD.2+ -- a15 blue
  - AD.2- -- -t18 black
  - a20 -- -t20 black
```

</details>

3-2 と同じ配線 (R1 1 kΩ、C1 100 nF)。この後の測定で C1 を 1 µF (マイクロファラド) に差し替える。

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Function **Noise**、Amplitude 2 V、Frequency 1 MHz (Noise では Frequency が DAC の更新の速さになる (出典の手引き)。雑音はこの速さで出し直されるので、f<sub>c</sub> より十分高くしておく) |
| Scope | CH1・CH2 とも DC 結合、Range ±2 V 程度。**Persistence** (2-7) を on にすると、帯の太さで振幅のばらつきが見える。Measure に **RMS** (AC) を出す |

雑音は乱数の波形で、1 画面ごとに形が変わるので、理想の波として描けない。そこで図3 は、
**1.59 kHz の正弦波 1 つ**を 2 つのフィルタに通した画面にした。雑音のうち 1.59 kHz の成分が、
フィルタ 1 (C1 = 100 nF) では 1/√2 倍、フィルタ 2 (C1 = 1 µF) では約 1/10 倍になることを、時間波形で見せる。
CH1 は入力、CH2 はフィルタ 1 の出力、CH3 はフィルタ 2 の出力で、3 本とも 500 mV/div にそろえた。Vpp は CH1 が 2.00 V、CH2 が 1.41 V (2.00 × 0.707)、CH3 が 199 mV (2.00 × 0.0996) で、計算値と一致する。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/03-wavegen/scope/07-noise-rc-filter.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 1.59 kHz の成分は 0.71 倍 (100 nF)、約 0.1 倍 (1 µF) に減る
time: 100us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1.59kHz 1V, range: 500mV/div}
ch2: {wave: ch1 | rc 100us, range: 500mV/div}
ch3: {wave: ch1 | rc 1ms, range: 500mV/div}
measure: [vpp]
```

</details>

## 見るべき値

計算値。1 次 RC ローパスの**等価雑音帯域幅 (ENBW)** は ENBW = (π/2 (π はパイ)) f<sub>c</sub> =
1 / (4RC) — 「白色雑音をこのフィルタに通すと、理想の矩形フィルタで幅 ENBW だけ
切り出したのと同じ電力になる」という、フィルタ自身が持つ値 (信号の中身によらない)。

| 測る所 | 期待する値 (計算値) | 分かること |
| --- | --- | --- |
| フィルタ 1 (C1 = 100 nF) の f<sub>c</sub> | 1.59 kHz (= 1/(2πRC)、3-2 と同じ) | R1・C1 で決まる |
| フィルタ 1 の ENBW | **2500 Hz** (= 1/(4×1 kΩ×100 nF)) | このフィルタを通した雑音の実効帯域 |
| フィルタ 2 (C1 → 1 µF) の f<sub>c</sub> | 159 Hz (10 倍の C で 1/10) | |
| フィルタ 2 の ENBW | **250 Hz** | |
| CH2 の RMS の比 (フィルタ 1 出力 ÷ フィルタ 2 出力) | 約 **3.16 倍 (10.0 dB)** = √(2500/250) | ENBW の比の平方根。同じノイズ源を通した 2 つの RC の比較で使える |

2 つのフィルタの利得を同じ図 (図4) に描くと、f<sub>c</sub> が 10 倍違う分だけ、雑音を通す帯域が狭くなるのが分かる。

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/03-wavegen/graph/07-noise-rc-filter.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図4 C1 を 1 µF にすると遮断周波数が 1/10 になり、雑音を通す帯域も 1/10
x: 周波数 Hz log 10..100k
y: 利得 dB -50..5
lines:
  フィルタ 1 (100 nF) dB: 20*log10(1/sqrt(1+(x/1592)^2))
  フィルタ 2 (1 µF) dB: 20*log10(1/sqrt(1+(x/159.2)^2))
notes:
  - level -3dB
  - mark 159
  - mark 1.59k
```

</details>

分かること:

- **ENBW は RC だけで決まり、ノイズ源の中身 (絶対レベル) を知らなくても計算できる。**
  だから「フィルタ 1 出力 と フィルタ 2 出力 の比」という**相対値**なら、
  Wavegen の Noise が実際どんな分布・帯域を持つか (非公開) を仮定しなくても
  確かめられる — Wavegen の出力帯域 (BNC アダプタ有りで 12 MHz、付属ワイヤ (ヘッダ) で 9 MHz。0-5) は両方の f<sub>c</sub>
  よりずっと広いので、「広い帯域に平らに広がった雑音」という前提は妥当
- CH1 (フィルタ前) の RMS は、C1 をどちらに替えても変わらないはず。**変わって
  しまったら、ノイズ源ではなく配線や負荷を疑う**
- Persistence (2-7) で見ると、フィルタ後 (CH2) は帯の太さがフィルタ前 (CH1) より
  はっきり細くなる — 高い周波数成分が削られて振れ幅が小さくなった証拠
- 4-5 の平均化 (Average) はここでは使えない。Average は「同じ位相でくり返す
  周期信号」が前提で、ランダムなノイズは平均するとノイズごと小さくなってしまう

## LTspice での確かめ

`sim/07-noise-rc-filter.cir` で、1 V/√Hz の理想の白色雑音源を R1 1 kΩ + C1 (100 nF / 1 µF) に通し、出力の雑音電力 ∫|H|² df を読んだ (交流解析)。Wavegen の Noise の中身 (分布・帯域) は非公開なので、白色と仮定したモデルで、**実測ではない**。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| フィルタ 1 (100 nF) の f<sub>c</sub> | 1.59 kHz | 1591.5 Hz | 合う |
| フィルタ 1 の ENBW | 2500 Hz | 2499 Hz | 合う |
| フィルタ 2 (1 µF) の f<sub>c</sub> | 159 Hz | 159.15 Hz | 合う |
| フィルタ 2 の ENBW | 250 Hz | 249 Hz | 合う |
| RMS の比 (フィルタ 1 ÷ 2) | 3.16 倍 (10.0 dB) | √(2499 / 249) = 3.17 倍 | 合う |
| 1.59 kHz の成分の減衰 | 0.71 倍 (100 nF)、約 0.1 倍 (1 µF) | −3.01 dB、−20.03 dB (= 0.0996 倍) | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen の節)。ENBW = 1/(4RC) は 1 次 RC ローパスの標準的な導出。
