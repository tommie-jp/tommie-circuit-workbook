---
book: analog-discovery
chapter: 3
id: 3-2
title: 周波数掃引 (Sweep) をオシロで追う
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 3-2 周波数掃引 (Sweep) をオシロで追う

Wavegen の **Sweep** 機能は、W1 の周波数を時間とともに自動で変える (チャープ)。
RC ローパスに通して Scope で眺めると、周波数が上がるにつれて出力の振幅が
小さくなっていく様子が**時間軸のまま**見える。第 5 章のネットワークアナライザが
自動でやることを、まず手動で追いかける実験。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/03-wavegen/circuit/02-sweep.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 RC ローパス (Sweep で追う)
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

- R1 (1 kΩ (キロオーム)) と C1 (100 nF) で **f<sub>c</sub> = 1 / (2πRC (π はパイ)) ≈ 1.59 kHz**
- CH1 が入力 (W1 そのもの)、CH2 が C1 の両端 (出力)。掃引の間、CH2 の振幅が
  f<sub>c</sub> を境に小さくなっていく

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/03-wavegen/breadboard/02-sweep.svg)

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

- 6 列が入力 (W1 と CH1)、10 列と 15 列を緑のジャンパでつなぎ R1 と C1 を直列にする、
  20 列が C1 の GND 側。CH2 (2+) は 15 列 (C1 の上側 = 出力) に挿す
- CH1・CH2 の − 側 (1−・2−) と AD の GND は同じ青いレールにまとめる

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、Amplitude 1 V、Offset 0 V。Sweep: Start 100 Hz、Stop 20 kHz、Time 1 s、Type **Log**、Repeat: Run を 1 回 |
| Scope | Time/div 100 ms/div (10 div で 1 s、掃引 1 回ぶんが画面に収まる)。CH1・CH2 とも Range 500 mV/div。Trigger: Wavegen の Sync 出力 (掃引の開始に同期) |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/03-wavegen/scope/02-sweep.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 掃引の中ほど (1.59 kHz) を切り出すと CH2 は CH1 の 0.71 倍で 45° 遅れる
time: 100us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1.59kHz 1V, range: 500mV/div}
ch2: {wave: ch1 | rc 100us, range: 500mV/div}
cursors: [157us, 236us]
measure: [vpp]
```

</details>

図3 は掃引の途中の 1 点 (f<sub>c</sub> = 1.59 kHz、掃引の約 0.52 s) を、
RC の定常応答として切り出した画面。掃引中の画面は周波数が毎周期変わる 1 s ぶんの帯になるので、
1 周期ごとの波形はこのように 1 つの周波数で止めて読む。CH2 は CH1 の
1/√2 ≈ 0.71 倍 (Vpp 1.41 V)、カーソルの間の 79 µs (マイクロ秒) が 1 周期 629 µs の 1/8 = 45° の遅れ。

## 見るべき値

計算値。ゲイン (dB) = 20 log₁₀ (CH2 の振幅 ÷ CH1 の振幅)。Log 掃引なので、
時刻 t での周波数は f(t) = 100 Hz × (20 kHz / 100 Hz)^(t / 1 s)。

| 時刻 | 周波数 | ゲイン | CH2 の Vpp (CH1 は 2 V 一定) |
| --- | --- | --- | --- |
| 0 s (掃引の頭) | 100 Hz | −0.02 dB (ほぼ 0) | 2.00 V (減衰なし) |
| 0.52 s (掃引の中ほど) | 1.59 kHz (f<sub>c</sub>) | −3.01 dB | 1.41 V (√2 分の 1、折れ点) |
| 1 s (掃引の末尾) | 20 kHz | −22.0 dB | 0.16 V (ほとんど見えない) |

横軸を掃引の時刻にして CH2 の Vpp を描くと、Scope の画面で見える包絡線 (外形) になる。

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/03-wavegen/graph/02-sweep.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図4 CH2 の Vpp は掃引の中ほど (0.52 s) で 1.41 V に下がる
x: 時刻 s 0..1
y: 振幅 V 0..2.2
lines:
  CH1 Vpp V: 2
  CH2 Vpp V: 2/sqrt(1+(100*exp(5.2983*x)/1592)^2)
notes:
  - mark 0.522
  - mark 1
```

</details>

分かること:

- **掃引の前半 (低い周波数) は CH2 がほぼ CH1 と重なる**。f<sub>c</sub> の少し手前から
  差が付き始め、f<sub>c</sub> を過ぎると急に小さくなる — Log 掃引なら折れ点が
  ちょうど時間軸の真ん中あたりに来るように Start・Stop を選んだ (幾何平均
  √(100 Hz × 20 kHz) ≈ 1.41 kHz が f<sub>c</sub> に近い)
- Time/div を掃引の Time (1 s) に合わせておくと、画面いっぱいに 1 回の掃引が
  収まる。合っていないと波形が途中で切れたり、何回も重なって見づらくなる
- 同じ RC を Log ではなく Linear 掃引にすると、低い周波数の変化がほんの一瞬で
  終わり、折れ点の様子が見えにくくなる (掃引時間のほとんどが高い周波数側に
  使われるため)

## LTspice での確かめ

`sim/02-sweep.cir` で、f(t) = 100 Hz × 200<sup>t</sup> のチャープ (1 s) を R1 1 kΩ・C1 100 nF に流し、掃引中の出力のピークを読んだ (理想の素子、過渡解析)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 掃引の頭 (100 Hz) の CH2 | 振幅 1.00 V (Vpp 2.00 V) | 0.998 V | 合う |
| 掃引の中ほど (0.52 s、約 1.59 kHz) の CH2 | 0.71 倍 (Vpp 1.41 V) | 0.72 倍 (Vpp 1.45 V) | 合う (周波数が動きながらの値で、定常より 2 % 高い) |
| 掃引の末尾 (20 kHz) の CH2 | Vpp 0.16 V (−22.0 dB) | 振幅 0.081 V (Vpp 0.16 V) | 合う |
| f<sub>c</sub> の時刻 | 0.52 s | ln(1591.5 / 100) / ln 200 = 0.522 s | 合う |

</details>

定常の利得 (−0.02・−3.01・−22.0 dB) は 5-1 と同じ回路の値で、`05-network/sim/01-rc-lowpass-bode.cir` (−0.017・−3.010 dB) と合う。

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen の節)。
