---
book: analog-discovery
chapter: 4
id: 4-7
title: AM 波のスペクトル — 搬送波と側波帯
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 4-7 AM 波のスペクトル — 搬送波と側波帯

3-3 で時間軸のエンベロープとして見た AM 波を、今度は Spectrum で見る。
DSB (両側波帯) の AM は、搬送波 1 本と、その両脇に変調周波数ぶん離れた
**側波帯 2 本**になる。3-3 で計算した側波帯の高さ (−12.0 dB) が FFT にそのまま
現れることを確かめる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/04-spectrum/circuit/07-am-spectrum.svg)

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

3-3 と同じ AM 波を W1 から出し、CH1 で読む。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/04-spectrum/breadboard/07-am-spectrum.svg)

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
    pins: [GND, 1+, W1, 1-]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
```

</details>

W1 と 1+ は同じ 5 列に挿し、GND と 1− は上の − レールにまとめる。部品は無く、電源も使わない。

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | Carrier: Sine **100 kHz**、Amplitude 1 V。AM: Modulation Sine **1 kHz**、Depth **50%** (3-3 と同じ) |
| Spectrum | Source: Channel 1。**Start 90 kHz、Stop 110 kHz**。サンプル周波数 250 kHz、FFT 点数 32768。Window: **Flat-top** (振幅を正しく読むため、4-1・4-3)。単位: dBm |

画面は次のようになる。搬送波の両側 1 kHz に側波帯が 1 本ずつ立つ。

![スペクトラムアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/04-spectrum/spectrum/07-am-spectrum.svg)

<details><summary>図の元 (spectrum フェンス)</summary>

```spectrum
# スペクトラムアナライザの画面 (tommie-fence の spectrum フェンス)
title: 図3 側波帯は搬送波の 12 dB 下に ±1 kHz で 1 本ずつ
device: ad3
sweep: 90kHz-110kHz
samples: 32768
window: flattop
unit: dBm
ref: 13dBm
signal:
  - sine 100kHz 1V
  - sine 99kHz 0.25V
  - sine 101kHz 0.25V
markers: [100kHz, 99kHz, 101kHz]
```

</details>

同じ AM 波を時間軸で見ると図4 になる。山は A<sub>c</sub>(1 + m) = 1.5 V、谷は A<sub>c</sub>(1 − m) = 0.5 V
(3-3 で見たエンベロープ)。図3 の側波帯の高さ −12.04 dB は、この山と谷の振れ幅 (m = 0.5) から決まっている。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/04-spectrum/scope/07-am-spectrum.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 AM 波 (深さ 50 %) のエンベロープは 1.5 V と 0.5 V の間
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: = 1V * (1 + 0.5 * sin(2 * pi * 1kHz * t)) * sin(2 * pi * 100kHz * t), range: 500mV/div}
measure: [vmax]
```

</details>

## 見るべき値

計算値。v(t) = A<sub>c</sub>[1 + m cos(2π (π はパイ) f<sub>m</sub>t)] cos(2π f<sub>c</sub>t) を展開すると、
搬送波 A<sub>c</sub>、側波帯 A<sub>c</sub>m/2 (f<sub>c</sub> ± f<sub>m</sub>) になる
(A<sub>c</sub> = 1 V、m = 0.5、f<sub>c</sub> = 100 kHz、f<sub>m</sub> = 1 kHz)。

| 山 | 周波数 | 振幅 (0-peak) | dBm | 搬送波との差 |
| --- | --- | --- | --- | --- |
| 搬送波 | 100 kHz | 1.000 V | +10.00 dBm | 0 dB (基準) |
| 下側側波帯 | 99 kHz | 0.250 V | −2.04 dBm | −12.04 dB |
| 上側側波帯 | 101 kHz | 0.250 V | −2.04 dBm | −12.04 dB |

分かること:

- **側波帯の高さは搬送波から m/2 = 0.25 倍 (−12.04 dB)、これは 3-3 で時間軸から
  求めた値とぴったり一致する。** 時間軸 (エンベロープ) と周波数軸 (側波帯) は
  同じ変調を 2 つの見方で見ているだけ
- 側波帯は搬送波からちょうど f<sub>m</sub> (1 kHz) だけ離れる。**Depth を変えても
  側波帯の位置 (99 kHz・101 kHz) は動かず、高さだけが変わる** — 位置を決めるのは
  f<sub>m</sub>、高さを決めるのは m
- Window を Flat-top にしないと、3 本ある山のどれかがビンの真ん中からずれて
  高さが低く読めることがある (4-3)。3 本を同時に正しい比で読みたいときほど
  Flat-top が要る

## LTspice での確かめ (対象外)

AM の側波帯の算術で確かめた。搬送波 1 V (実効値 0.707 V → +10.00 dBm)、側波帯 A<sub>c</sub> m / 2 = 0.25 V (実効値 0.177 V、50 Ω (オーム) で 0.625 mW = −2.04 dBm)、搬送波との差 20 log 0.25 = −12.04 dB。本文の値と合う。

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen・Spectrum の節)。AM の展開式は通信工学の教科書に載っている標準的な導出。
