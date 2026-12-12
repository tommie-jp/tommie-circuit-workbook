---
book: analog-discovery
chapter: 4
id: 4-3
title: 窓関数 (矩形・Hann・Flat-top) の違い
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 4-3 窓関数 (矩形・Hann・Flat-top) の違い

FFT は「取り込んだ長さがちょうど 1 周期の整数倍」でないと、周波数がビンの
真ん中からずれて**漏れ (leakage)** が起き、読んだ振幅が小さく出る。窓関数は
この漏れの出方を変える。AD3 のサンプル周波数は、システムクロック (既定 100 MHz、50〜125 MHz で調整できる)
を整数で割った値からしか選べないので、**信号の周波数がビンのどこに乗るかはこちらで正確には
決められない**。4-1 では Flat-top を使ってこの問題を避けたが、ここでは
**乗る場所が一番悪いとき (半ビンぶんずれた最悪ケース) の理論値**で、
Rectangular・Hann・Flat-top の 3 つが振幅の読み値をどれだけ悪化させるかを
比べる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/04-spectrum/circuit/03-windows.svg)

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

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/04-spectrum/breadboard/03-windows.svg)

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
    pins: [GND, W1, 1+, 1-]
wires:
  - AD.W1 -- a5 yellow [h10, v106]
  - AD.1+ -- b5 orange [h-20, v126]
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
```

</details>

W1 と 1+ は 5 列に挿すだけで、列の内側でつながる。GND と 1− は上の − レールにまとめる。部品は無い。

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、**1000 Hz**、Amplitude 1 V |
| Spectrum | Source: Channel 1。**Start 0 Hz、Stop 20 kHz**。Window を Rectangular → Hann → Flat-top の順に切り替える。単位: dBm |

理想値は 4-1 と同じ +10.00 dBm (振幅 1 V の実効値)。実際にどれだけビンから
ずれるかは、その場の RBW と 1000 Hz の関係次第で決まり、こちらから正確には
選べない。ここではどれだけ悪くても (半ビンぶんずれても) この程度、という
**最悪ケースの理論値**でどれだけ振幅が下にずれるか (スキャロッピング損失) を
比べる。

図 3〜5 は最悪ケースを作って描いた画面である。FFT 点数を 8192 にすると
分解能は 6.25 Hz (1000 Hz はちょうど 160 番目のビン) になるので、信号を
半ビンずらした 1003.125 Hz にして、窓だけを替えて同じ尺度で並べた。

![スペクトラムアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/04-spectrum/spectrum/03-windows-1.svg)

<details><summary>図の元 (spectrum フェンス)</summary>

```spectrum
# スペクトラムアナライザの画面 (tommie-fence の spectrum フェンス)
title: 図3 Rectangular — 半ビンずれで山が +6.09 dBm まで下がる
device: ad3
sweep: 0-20kHz
samples: 8192
window: rect
unit: dBm
ref: 13dBm
signal: sine 1003.125Hz 1V
markers: [peak]
```

</details>

![スペクトラムアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/04-spectrum/spectrum/03-windows-2.svg)

<details><summary>図の元 (spectrum フェンス)</summary>

```spectrum
# スペクトラムアナライザの画面 (tommie-fence の spectrum フェンス)
title: 図4 Hann — 同じずれで +8.58 dBm
device: ad3
sweep: 0-20kHz
samples: 8192
window: hann
unit: dBm
ref: 13dBm
signal: sine 1003.125Hz 1V
markers: [peak]
```

</details>

![スペクトラムアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/04-spectrum/spectrum/03-windows-3.svg)

<details><summary>図の元 (spectrum フェンス)</summary>

```spectrum
# スペクトラムアナライザの画面 (tommie-fence の spectrum フェンス)
title: 図5 Flat-top — 同じずれでも +9.99 dBm とほぼ正しい
device: ad3
sweep: 0-20kHz
samples: 8192
window: flattop
unit: dBm
ref: 13dBm
signal: sine 1003.125Hz 1V
markers: [peak]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/04-spectrum/scope/03-windows.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図6 最悪ケースの 1003.125 Hz を時間で見ても、見かけは普通の正弦波
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1003.125Hz 1V, range: 500mV/div}
measure: [vpp, freq]
```

</details>

図6 は図3〜5 と同じ信号を時間波形で見た画面。半ビンずれは時間波形には現れず、FFT にかけたときだけ窓ごとの読み値の差になる。

## 見るべき値

計算値。半ビンずれ (最悪のケース) でのスキャロッピング損失は窓ごとに決まった
値を持つ (よく使われる値)。

| 窓関数 | 最悪ケースの損失 | 読める振幅 (理論値 +10.00 dBm から) | ENBW (ビン単位) |
| --- | --- | --- | --- |
| Rectangular | 3.91 dB | +6.09 dBm | 1.0 |
| Hann | 1.42 dB | +8.58 dBm | 1.5 |
| Flat-top | 0.01 dB (ほぼ無し) | +9.99 dBm | 約 3.8 |

分かること:

- **Rectangular は分解能が一番良い (山が細い) が、振幅の誤差が一番大きい。**
  信号の周波数がビンにきちんと乗っていると確かめられた、まれな場面でだけ使う
- **Flat-top はビンの位置によらず振幅がほぼ正しく読める** (だから "flat"-top)。
  代わりに山が広がる (ENBW が Rectangular の約 3.8 倍) ので、近くの 2 本の
  信号を分けて見る力は一番弱い。振幅の絶対値を正確に読みたい校正の場面 (4-4 の
  THD・SNR の基準づくりなど) で使う
- **Hann は両者の中間。** 既定の窓として使われるのはこのバランスの良さのため。
  半ビンずれでも 1.42 dB (振幅で 15%) の誤差で収まる
- ENBW (等価雑音帯域幅) が広い窓ほど、同じ入力雑音でもノイズフロアが高く
  見える (4-5 の平均化と合わせて使う)

## LTspice での確かめ (対象外)

窓の読みを数値 FFT (Python、numpy / scipy、8192 点、信号 1003.125 Hz = 半ビンずれ) で確かめた。LTspice の対象ではない。

<details><summary>結果の表</summary>

| 窓 | 本文の損失 | 数値 FFT の読み (理論 +10.00 dBm) | ENBW (ビン) | 判定 |
| --- | --- | --- | --- | --- |
| Rectangular | 3.91 dB (表の 3.92 dB は無限長の値) | +6.09 dBm | 1.0 | 合う。表を +6.08 → +6.09 dBm に直した |
| Hann | 1.42 dB | +8.58 dBm | 1.5 | 合う |
| Flat-top | 0.01 dB | +9.99 dBm | 3.77 | 合う。表を +9.98 → +9.99 dBm に直した (図5 の値と同じ) |

</details>

ビンの真ん中に乗せた場合 (1000 Hz) は、3 つとも +10.00 dBm になる。

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Spectrum の節)。窓関数のスキャロッピング損失・ENBW は信号処理の教科書に
載っている標準的な値 (Harris, "On the Use of Windows for Harmonic Analysis
with the Discrete Fourier Transform", 1978)。
