---
book: analog-discovery
chapter: 5
id: 5-2
title: RC ハイパス
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 5-2 RC ハイパス

5-1 と同じ R・C を使い、出力を C ではなく **R の両端**から取ると、低い周波数を
落とすハイパスになる。同じ部品で反対の性質が出ることを、Network の Bode 線図
で確かめる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/05-network/circuit/02-rc-highpass.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 RC ハイパス
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  C1: capacitor 5,1 7,1 100n
  R1: resistor 7,1 7,3 1k
  M2: voltmeter 9,1 9,3 l=$\mathrm{CH2}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 1,3 -- 3,3 -- 7,3 -- 9,3
  - 7,1 -- 9,1
```

</details>

C1 = 100 nF、R1 = 1 kΩ (キロオーム) → f<sub>c</sub> は 5-1 と同じ **≈ 1.59 kHz**
(直列の RC で f<sub>c</sub> = 1/(2πRC (π はパイ)) は R と C の順番によらない)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/05-network/breadboard/02-rc-highpass.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  C1: capacitor c5 c10 100n
  R1: resistor d10 d14 1k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, W1, 1+, 1-, 2+, 2-]
wires:
  - AD.GND -- -t3 black
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange [h10]
  - AD.1- -- -t8 black
  - AD.2+ -- a10 blue
  - AD.2- -- -t12 black
  - a14 -- -t14 black
```

</details>

5-1 の R1 と C1 を入れ替えただけの配置。**5-1 のブレッドボードから部品を
入れ替えるだけで作れる。**

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Amplitude 1 V |
| Network | Start 100 Hz、Stop 100 kHz、Log、Steps 101、Reference: Channel 1 |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/05-network/scope/02-rc-highpass.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 遮断周波数 (1.59 kHz) では CH2 (R の両端) が CH1 の 0.71 倍で 45° 進む
time: 100us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1.59kHz 1V, range: 500mV/div}
ch2: {wave: ch1 | hp 100us, range: 500mV/div}
cursors: [79us, 157us]
measure: [vpp]
```

</details>

図3 は f<sub>c</sub> の 1 点をオシロの時間波形で見た画面。CH2 の Vpp は 1.41 V (入力 2.00 V の 1/√2 倍 = −3.01 dB)。
CH2 の山 (79 µs (マイクロ秒)) が CH1 の山 (157 µs) より 79 µs 早く、1 周期 629 µs の 1/8 = 45° の進み。
5-1 のローパスは同じ 1 点で遅れる。

## 見るべき値

計算値。利得 (dB) = 20 log₁₀ ((f/f<sub>c</sub>) / √(1 + (f/f<sub>c</sub>)²))、
位相 = +arctan(f<sub>c</sub> / f)。

| 周波数 | 利得 | 位相 |
| --- | --- | --- |
| 100 Hz | −24.05 dB | +86.4° |
| 1.59 kHz (f<sub>c</sub>) | −3.01 dB | +45.0° |
| 10 kHz | −0.11 dB (ほぼ 0 dB) | +9.0° |
| 100 kHz | −0.001 dB (ほぼ 0 dB) | +0.9° |

図4 は 5-1 のローパスを同じ枠に重ねたもの。

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/05-network/graph/02-rc-highpass.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図4 ハイパスとローパスは 1.59 kHz で鏡写し — 利得は同じ −3 dB、位相は ±45°
x: 周波数 Hz log 100..100k
y:
  - 利得 dB
  - 位相 deg
lines:
  ハイパス 利得 dB: 20*log10((x/1.59k)/sqrt(1+(x/1.59k)^2))
  ローパス (5-1) 利得 dB: 20*log10(1/sqrt(1+(x/1.59k)^2))
  ハイパス 位相 deg: deg(atan(1.59k/x))
  ローパス (5-1) 位相 deg: -deg(atan(x/1.59k))
notes:
  - level -3dB
  - mark 100
  - mark 1.59k
  - mark 10k
  - mark 100k
```

</details>

分かること:

- **5-1 (ローパス) と 5-2 (ハイパス) は f<sub>c</sub> で鏡写しの形になる。**
  ローパスが高い周波数で落ちるのに対し、ハイパスは低い周波数で落ちる。
  f<sub>c</sub> ちょうどでは両方とも −3.01 dB、位相は符号が逆で大きさが同じ
  (±45°)
- **位相の符号がローパスと逆 (+側、進み)。** ハイパスは低域で入力より位相が
  進むのが特徴で、5-4 の「位相の読み方」で符号のルールを確認する
- 100 kHz でほぼ 0 dB (フルに通る) になっているのは、周波数が f<sub>c</sub> の
  約 63 倍まで上がり、C1 のインピーダンスが R1 に対して十分小さくなったため

## LTspice での確かめ

`sim/02-rc-highpass.cir` で図1 (C1 100 nF・R1 1 kΩ、理想の素子) を交流解析した。

<details><summary>結果の表</summary>

| 周波数 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 100 Hz | −24.05 dB、+86.4° | −24.054 dB、+86.41° | 合う |
| 1.59 kHz (f<sub>c</sub>) | −3.01 dB、+45.0° | −3.011 dB、+45.00° | 合う |
| 10 kHz | −0.11 dB、+9.0° | −0.109 dB、+9.04° | 合う |
| 100 kHz | −0.001 dB、+0.9° | −0.0011 dB、+0.91° | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Network の節)。
