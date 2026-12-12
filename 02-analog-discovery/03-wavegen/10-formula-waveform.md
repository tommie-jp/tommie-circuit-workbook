---
book: analog-discovery
chapter: 3
id: 3-10
title: 数式で波形 (sin x + sin 3x) を作って FFT へ
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 3-10 数式で波形 (sin x + sin 3x) を作って FFT へ

3-4 の Custom は CSV を読み込むだけなので、**数式で計算した値**を並べれば
好きな波形が作れる。y = sin x + sin 3x という単純な式で、基本波と 3 次高調波が
**同じ大きさ**で混ざった波形を作り、4 章の FFT でその通りに 2 本立つかを
確かめる (4-2 の方形波は 1/n で下がる高調波だったのと対照的)。

## 波形を作る

x を 0〜2π (π はパイ) まで N = 16 点で等間隔に取り、y = sin x + sin 3x を計算する。
Wavegen の Amplitude は −1〜1 に正規化した値に掛かるので、**全体を最大値で割って**
±1 に収める。最大値は **1.5396** (x ≈ 0.6155 rad)。16 点のどれもこの x に
当たらないので、点の値ではなく式から求める。

| k | x = 2πk/16 | y = sin x + sin 3x | 正規化 (y ÷ 1.5396) |
| --- | --- | --- | --- |
| 0 | 0.000 | 0.0000 | 0.0000 |
| 1 | 0.393 | 1.3066 | 0.8486 |
| 2 | 0.785 | 1.4142 | 0.9186 |
| 3 | 1.178 | 0.5412 | 0.3515 |
| 4 | 1.571 | 0.0000 | 0.0000 |
| 5 | 1.963 | −0.5412 | −0.3515 |
| 6 | 2.356 | −1.4142 | −0.9186 |
| 7 | 2.749 | −1.3066 | −0.8486 |
| 8 | 3.142 | 0.0000 | 0.0000 |
| 9 | 3.534 | 1.3066 | 0.8486 |
| 10 | 3.927 | 1.4142 | 0.9186 |
| 11 | 4.320 | 0.5412 | 0.3515 |
| 12 | 4.712 | 0.0000 | 0.0000 |
| 13 | 5.105 | −0.5412 | −0.3515 |
| 14 | 5.498 | −1.4142 | −0.9186 |
| 15 | 5.890 | −1.3066 | −0.8486 |

右の列 (正規化した値) を 1 行 1 値の CSV にする。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/03-wavegen/circuit/10-formula-waveform.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 ループバック (W1 を 1+ に直結)
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1
  - 1,3 -- 3,3
```

</details>

V1 の記号は正弦だが、実際は上の CSV を Custom で出す。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/03-wavegen/breadboard/10-formula-waveform.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery 3 (W1 を 1+ に直結。0-3 と同じ)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, W1, 1+, 1-]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange [v126]
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
```

</details>

W1 と 1+ は同じ 5 列に挿し、GND と 1− は上の − レールにまとめる。部品は無く、電源も使わない。

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | Function: Custom、上の CSV (16 点) を読み込む。**Frequency 1000 Hz**、Amplitude 1 V、Offset 0 V |
| Spectrum | Source: Channel 1。Start 0 Hz、Stop 5 kHz。Window: Flat-top (4-1・4-3)。単位: dBm |

Custom は CSV の 1 周期を Frequency の速さでくり返す (3-4)。CSV の中に
sin x (1 周期ぶん) と sin 3x (3 周期ぶん) が同時に入っているので、出力の
周波数成分は **1000 Hz (基本波、sin x の分) と 3000 Hz (3 次、sin 3x の分)**
の 2 本になる。

![スペクトラムアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/03-wavegen/spectrum/10-formula-waveform.svg)

<details><summary>図の元 (spectrum フェンス)</summary>

```spectrum
# スペクトラムアナライザの画面 (tommie-fence の spectrum フェンス)
title: 図3 1000 Hz と 3000 Hz に同じ高さ (+6.25 dBm) の 2 本が立つ
device: ad3
sweep: 0-5kHz
samples: 8192
window: flattop
unit: dBm
ref: 13dBm
signal:
  - sine 1kHz 0.6495V
  - sine 3kHz 0.6495V
markers: [1kHz, 3kHz]
```

</details>

実機の CH1 に映るのは、この 2 つの和の波形 (図4 の中央の線、MATH)。
和の中身が見えるように、図4 では成分の 1 kHz (上) と 3 kHz (下) も別に並べた。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/03-wavegen/scope/10-formula-waveform.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 1 kHz と 3 kHz の和 — 実機の CH1 はこの中央の線 (Vpp 約 2 V)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.6495V, range: 500mV/div, position: 2.7div}
ch2: {wave: sine 3kHz 0.6495V, range: 500mV/div, position: -2.7div}
math: {expr: ch1 + ch2, unit: V, range: 500mV/div}
measure: [vpp, freq]
```

</details>

## 見るべき値

計算値。正規化で両方の項を同じ係数 (1/1.5396) で割っているので、**2 つの
高調波の振幅は元の式のとおり等しいまま**残る。

| 測る所 | 期待する値 (計算値) | 分かること |
| --- | --- | --- |
| 1000 Hz (基本波、sin x) | 振幅 0.6495 V、+6.25 dBm | Amplitude 1 V ÷ 1.5396 |
| 3000 Hz (3 次、sin 3x) | 振幅 0.6495 V、+6.25 dBm | 基本波と**同じ高さ** |
| 上記以外のビン | ノイズフロア付近 | 元の式に 2・4・5 次…の成分は無い |

分かること:

- **4-2 の理想方形波は高調波が 1/n で下がったが、ここでは 1 次と 3 次が
  ちょうど同じ高さになる。** 式に書いた sin x と sin 3x の係数がどちらも 1 だから
  (正規化は両方に同じ倍率をかけるだけで、比は変わらない)
- 係数を変えて y = sin x + (1/3) sin 3x のような式にすれば、3 次を基本波の
  1/3 (4-2 の方形波の式そのもの) にできる — 高調波の組み立て方を自分で
  決められるのが数式波形の利点
- N = 16 点は 3 次高調波まで表せる (1 周期に 16 点、3 次は 1 周期に
  3 回振動するので余裕がある)。もっと高い次数を混ぜるなら点数を増やす
- Wavegen が各点の値を次の点まで保つ階段で出すなら、高い成分ほど少し低く出る。
  その場合の目安は、基本波が −0.06 dB、3 次が −0.51 dB (sinc の計算値)。
  2 本の差が 0.5 dB ほど開いたら、この階段の効果を疑う

## LTspice での確かめ (対象外)

数値の算術 (Python) で確かめた。y = sin x + sin 3x の最大値は 1.5396 (x ≈ 0.6155 rad)、16 点の値と正規化値 (÷ 1.5396) は本文の表と合う。振幅 1 V / 1.5396 = 0.6495 V は正弦波の実効値 0.4593 V、50 Ω (オーム) で 4.22 mW = +6.25 dBm。階段で出したときの sinc は 1 kHz で sin(π/16) / (π/16) = 0.9936 (−0.056 dB)、3 kHz で 0.9433 (−0.51 dB)。本文の値と合う。

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen の節)。
