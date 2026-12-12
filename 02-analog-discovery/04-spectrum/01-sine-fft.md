---
book: analog-discovery
chapter: 4
id: 4-1
title: 正弦波の FFT — 基本波と高調波
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 4-1 正弦波の FFT — 基本波と高調波

**Spectrum** は Scope が取り込んだ時間波形を FFT にかけて、横軸を周波数にした
計器。W1 の純粋な正弦波を Spectrum で見て、**基本波の高さが振幅からどう
計算できるか**と、**周波数の分解能がどう決まるか**を確かめる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/04-spectrum/circuit/01-sine-fft.svg)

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

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/04-spectrum/breadboard/01-sine-fft.svg)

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
  - AD.W1 -- a5 yellow [h10]
  - AD.1+ -- b5 orange [h-19]
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
```

</details>

W1 と 1+ は 5 列に挿すだけで、列の内側でつながる。GND と 1− は上の − レールにまとめる。部品は無い。

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、**1000 Hz**、Amplitude 1 V、Offset 0 V |
| Spectrum | Source: Channel 1。**Start 0 Hz、Stop 20 kHz**、FFT 点数はできるだけ大きく (例: 32768)。Window: **Flat-top**。単位: dBm |

AD3 のサンプル周波数は、システムクロック (既定 100 MHz、50〜125 MHz で調整できる) を整数で割った値からしか選べないので、
分解能 (RBW) をちょうど 1 Hz のようなきりのいい値に手で合わせることはできない。
**Start・Stop は Spectrum の画面で直接決め** (Scope のサンプル周波数から逆算
しない)、実際の RBW は画面の表示を読む。信号の周波数がどの位置のビンに
乗るかも保証できないので、振幅を正しく読むために **Window は Flat-top**
にする (4-3 で理由を確かめる)。

画面は次のようになる。基本波 1 本だけが立ち、ほかの周波数には何も出ない (理想)。

![スペクトラムアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/04-spectrum/spectrum/01-sine-fft.svg)

<details><summary>図の元 (spectrum フェンス)</summary>

```spectrum
# スペクトラムアナライザの画面 (tommie-fence の spectrum フェンス)
title: 図3 1 kHz の基本波が +10.00 dBm に 1 本だけ立つ
device: ad3
sweep: 0-20kHz
samples: 32768
window: flattop
unit: dBm
ref: 13dBm
signal: sine 1kHz 1V
markers: [1kHz]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/04-spectrum/scope/01-sine-fft.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 同じ信号を時間で見ると 1 kHz・Vpp 2.00 V の正弦波
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
measure: [vpp, freq]
```

</details>

図4 は同じ信号を Scope の時間波形で見た画面。Spectrum はこの波形を FFT にかけて、1 kHz の 1 本の線として見せる。

## 見るべき値

計算値。dBm は 50 Ω (オーム) に流れる電力の基準 (**dBm = 10 log₁₀ (P / 1 mW)**、P = V<sub>rms</sub>² / 50 Ω)。WaveForms の dBV (= 20 log₁₀ (V<sub>rms</sub> / 1 V)) とは **+13.01 dB** 違う (実効値 1 V が +13.01 dBm)。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| 1000 Hz の基本波の高さ | +10.00 dBm (振幅 1 V → 実効値 0.707 V) | 振幅と dBm の変換 (振幅 1 V の正弦は 10 mW = +10.00 dBm)。Flat-top ならビンの位置によらずこの値に近く読める |
| 分解能 (RBW) | 画面の表示を読む (例として RBW ≈ 1 Hz、FFT 点数 32768 とする) | Start・Stop と FFT 点数から機器が決める。手計算のきりのいい値を当てにしない |
| 量子化だけで決まるノイズの下限 (1 ビンあたり、計算例) | 約 −110 dBm | 14 bit ADC (±2.5 V レンジ) の量子化雑音を FFT の処理利得ぶん下げた理論値の一例 |

量子化だけで決まる下限の計算例 (RBW ≈ 1 Hz、FFT 点数 N = 32768 の場合):
量子化ステップ q = 5 V / 2¹⁴ ≈ 0.31 mV、量子化雑音の実効値 q/√12 ≈ 88 µV (マイクロボルト)
(50 Ω の電力で −68.1 dBm。dBV なら −81.1 dBV)。AD3 の Scope の入力レンジは ±2.5 V と ±25 V の 2 段で、1 V の信号なら ±2.5 V 側が選ばれる。この雑音は全ビンに広がるので、1 ビンあたりの高さは
**処理利得 10 log₁₀ (N/2) ≈ 42.1 dB** ぶん下がり、−68.1 − 42.1 ≈ **−110 dBm**。
FFT 点数を画面の設定から変えたら、この処理利得も計算し直す。

分かること:

- **理想的な正弦波ならこの下限まで下がるはず。** 実際に見える 2000 Hz・
  3000 Hz などの小さな山は、Wavegen 自身の歪 (DAC の非直線性) が作った
  高調波で、理論の下限より高い所に出る — その大きさを測るのが 4-4
- **Window を Flat-top にしたのは、信号がどのビンに乗るか保証できないから。**
  Rectangular のままだとビンから外れた分だけ振幅が小さく読める (漏れ、
  leakage)。窓ごとの違いは 4-3 で確かめる

## LTspice での確かめ (対象外)

dBm の算術で確かめた。振幅 1 V の正弦波は実効値 0.707 V、50 Ω で 0.5 / 50 = 10 mW = +10.00 dBm。実効値 1 V は 20 mW = +13.01 dBm。量子化は q = 5 V / 2<sup>14</sup> = 0.305 mV、q / √12 = 88 µV (50 Ω で −68.1 dBm)、処理利得 10 log(32768 / 2) = 42.1 dB を引いて −110.2 dBm。本文の値と合う。

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Spectrum の節)。
