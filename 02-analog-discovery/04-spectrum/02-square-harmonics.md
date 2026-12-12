---
book: analog-discovery
chapter: 4
id: 4-2
title: 方形波の高調波 (奇数次)
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 4-2 方形波の高調波 (奇数次)

理想の方形波 (デューティ 50%) はフーリエ級数で書くと**奇数次の高調波だけ**を
持ち、n 次の振幅は基本波の 1/n で下がる。Spectrum で W1 の Square を見て、
1・3・5・7・9 次のレベルが計算どおりに並ぶかを確かめる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/04-spectrum/circuit/02-square-harmonics.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 ループバック (W1 を 1+ に直結)
parts:
  V1: square 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1
  - 1,3 -- 3,3
```

</details>

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/04-spectrum/breadboard/02-square-harmonics.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery 3 (W1 を 1+ に直結)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 1+, W1, 1-]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
```

</details>

W1 と 1+ は 5 列に挿すだけで、列の内側でつながる。GND と 1− は上の − レールにまとめる。部品は無い。

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Square、**1000 Hz**、Amplitude 1 V、Offset 0 V、Duty 50% |
| Spectrum | Source: Channel 1。**Start 0 Hz、Stop 20 kHz** (9 次の 9000 Hz まで余裕を持って収める)。Window: Flat-top (各次数の振幅を正しく読むため)。単位: dBm |

Stop を 9000 Hz よりだいぶ高い 20 kHz にしておくのは、9 次の山を画面の右端から
離し、11 次以降も並び続けることを見せるため。方形波の高調波は 11 次・13 次…と
限りなく続くので、Stop をいくつにしても画面の外に高調波は残る。

画面は次のようになる。奇数次の山が 1/n で下がりながら並び、偶数次には何も出ない (理想)。

![スペクトラムアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/04-spectrum/spectrum/02-square-harmonics.svg)

<details><summary>図の元 (spectrum フェンス)</summary>

```spectrum
# スペクトラムアナライザの画面 (tommie-fence の spectrum フェンス)
title: 図3 奇数次の山だけが 1/n で下がって並ぶ
device: ad3
sweep: 0-20kHz
samples: 32768
window: flattop
unit: dBm
ref: 13dBm
signal: square 1kHz 1V
markers: [1kHz, 3kHz, 5kHz, 9kHz]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/04-spectrum/scope/02-square-harmonics.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 同じ信号を時間で見ると 0〜2 V ではなく ±1 V の方形波 (Vpp 2.00 V)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: square 1kHz 1V, range: 500mV/div}
measure: [vpp, freq]
```

</details>

図4 は同じ信号を Scope の時間波形で見た画面。角ばった波形が奇数次の高調波の重なりでできている。

## 見るべき値

計算値。振幅 A = 1 V の理想方形波 (デューティ 50%) の n 次高調波 (n は奇数) の
**ピーク振幅は (4/π (π はパイ)) × A / n**。dBm は 50 Ω (オーム) の電力 (実効値 = ピーク / √2 から、P = V<sub>rms</sub>² / 50 Ω)。

| 次数 n | 周波数 | ピーク振幅 | dBm | 基本波との差 |
| --- | --- | --- | --- | --- |
| 1 (基本波) | 1000 Hz | 1.273 V | +12.10 dBm | 0 dB (基準) |
| 3 | 3000 Hz | 0.424 V | +2.56 dBm | −9.54 dB |
| 5 | 5000 Hz | 0.255 V | −1.88 dBm | −13.98 dB |
| 7 | 7000 Hz | 0.182 V | −4.80 dBm | −16.90 dB |
| 9 | 9000 Hz | 0.141 V | −6.99 dBm | −19.08 dB |
| 2・4・6・8 (偶数次) | 2000〜8000 Hz | (理想では 0) | ノイズフロアに埋もれる | デューティが正確に 50% なら現れない |

分かること:

- **基本波との差は 20 log₁₀(1/n) dB にきれいに一致する** (n = 3 で −9.54 dB、
  n = 5 で −13.98 dB…)。これはどの振幅・周波数でも成り立つ形なので、方形波を
  見たらまずこの並びを確かめるとよい
- **偶数次が見えたら、デューティが 50% からずれている証拠。** Wavegen の Duty
  を 55% などにずらして測り直すと、2 次・4 次が顔を出すのを確かめられる
- 基本波の振幅 1.273 V は元の方形波の振幅 1 V より**大きい**。方形波は
  同じ振幅の正弦波より肩が張っていて、その肩の分だけ基本波の成分が大きくなる
  (4/π ≈ 1.273 倍)。電力で比べると基本波は全体の 81% (8/π²) で、残りが高調波

## LTspice での確かめ (対象外)

高調波の算術で確かめた。方形波 ±1 V の n 次は (4 / π) / n [V]。基本波 1.273 V は実効値 0.900 V、50 Ω で 16.2 mW = +12.10 dBm、以降は 20 log(1 / n) を引いて 3 次 +2.56 dBm (−9.54 dB)、5 次 −1.88 dBm (−13.98 dB)、7 次 −4.80 dBm、9 次 −6.99 dBm。基本波の電力比 8 / π² = 81 %。本文の表と合う。

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Spectrum の節)。
