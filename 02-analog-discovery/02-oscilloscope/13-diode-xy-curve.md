---
book: analog-discovery
chapter: 2
id: 2-13
title: ダイオードの順方向特性を XY で描く (Tracer の前段)
tier: 100
source: 自作
board: BB
---

# 2-13 ダイオードの順方向特性を XY で描く (Tracer の前段)

2-5 の XY 表示を使うと、電圧をゆっくり掃引しながら電流を同時に読むだけで
**部品の V-I 特性そのもの**が画面に描ける。ここではダイオードで試す。
AD3 の Tracer（9-6）はこれを自動でやってくれる専用の計器だが、仕組みは
今回の「三角波で掃引 + 電流検出抵抗」と同じ。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/02-oscilloscope/circuit/13-diode-xy-curve.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 ダイオードの順方向特性を掃引する
parts:
  W1: triangle 1,1 1,5 1.5
  R1: resistor 1,1 4,1 330
  D1: diode 4,1 4,3
  Rs: resistor 4,3 4,5 22
  M2: voltmeter 6,3 6,5 l=$\mathrm{CH2}$
  M1: voltmeter 9,1 9,5 l=$\mathrm{CH1}$
  G1: ground 1,5
wires:
  - 4,1 -- 9,1
  - 4,3 -- 6,3
  - 1,5 -- 4,5 -- 6,5 -- 9,5
```

</details>

W1（三角波、1.5 V の振幅・1.5 V のオフセットで 0〜3 V を往復）→ R1（330 Ω (オーム)、電流
制限）→ D1（1N4148）→ Rs（22 Ω、電流検出）→ GND。CH1 は R1 の**先**（D1 と Rs を
合わせた両端）、CH2 は Rs の両端だけ（電流を電圧で表したもの）。ダイオードの順電圧
V<sub>D</sub> は Math で CH1 − CH2 として取り出す。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/02-oscilloscope/breadboard/13-diode-xy-curve.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードでダイオードの特性を測る
board: half
parts:
  R1: resistor b8 b12 330
  D1: diode c12(A) c14(K) 1N4148
  Rs: resistor e14 e18 22
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [W1, 1+, 2+, 1-, 2-, GND]
wires:
  - AD.W1 -- a8 yellow
  - AD.1+ -- a12 orange
  - AD.2+ -- a14 blue
  - a18 -- -t18 black
  - AD.1- -- -t19 black
  - AD.2- -- -t20 black
  - AD.GND -- -t22 black
```

</details>

CH1（`1+` / `1-`）は R1 の**先**（12 列＝D1 のアノード側）と GND の間で、D1 と
Rs を合わせた電圧を読む。ピークでは Rs に約 0.14 V かかるので、CH1 のままでは
順電圧より 2 割ほど大きく出る。
CH2（`2+` / `2-`）は Rs の両端（14 列と GND）だけで、電流を mV の値として読む
（2-4 と同じ考え方）。

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen (W1) | 三角波、10 Hz（ゆっくり）、振幅 1.5 V、オフセット 1.5 V（0〜3 V） |
| Scope (CH1) | DC、Range 0〜1 V 程度 |
| Scope (CH2) | DC、Range 0〜200 mV 程度 |
| Math | `CH1 − CH2`（ダイオードの両端の電圧 V<sub>D</sub>） |
| 表示 | XY モード。X = Math（V<sub>D</sub>）、Y = CH2（電流 × 22 Ω） |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/02-oscilloscope/scope/13-diode-xy-curve.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 0.6 V あたりから立ち上がり、0.7 V で CH2 が約 143 mV (6.5 mA)
view: xy
ch1: {wave: triangle 10Hz 0.35V offset 0.35V, range: 100mV/div, position: -3.5div}
ch2: {wave: = 0.204uV * (exp(ch1 / 52mV) - 1), range: 20mV/div, position: -3.5div}
xy: ch1 ch2
```

</details>

図3 は、X (V<sub>D</sub>) が 0〜0.7 V を往復するとして、Y = 22 Ω × I<sub>S</sub>(e<sup>V<sub>D</sub>/nV<sub>T</sub></sup> − 1)
(n V<sub>T</sub> = 52 mV、0.7 V で 6.5 mA になるよう I<sub>S</sub> を選んだ理想) を描いたもの。

## 見るべき値

シリコンダイオードは V<sub>D</sub> ≈ 0.6〜0.7 V あたりから急に電流が増える
「ひざ」を持つ。ピーク付近（W1 が 3 V のとき）で見積もると：

I<sub>peak</sub> ≈ (3 V − 0.7 V) / (330 Ω + 22 Ω) ≈ **6.5 mA（計算値・近似）**

| V<sub>D</sub>（X 軸） | 見え方 | 分かること |
| --- | --- | --- |
| 0〜0.4 V | ほぼ 0（X 軸に張り付いた横線） | この範囲ではダイオードはほとんど電流を流さない |
| 0.5〜0.6 V | わずかに立ち上がり始める | 電流が指数関数的に増え始める領域 |
| 0.65〜0.7 V | 急に立ち上がる「ひざ」 | シリコンダイオードの順方向特性の目印 |
| ピーク（V<sub>D</sub> ≈ 0.7 V 付近） | Y 軸（CH2）が 22 Ω × 6.5 mA ≈ 143 mV 付近まで達する（計算値） | 22 Ω は 330 Ω に対して小さいので、掃引そのものをほとんど乱さない |

三角波を使うのは、電圧が単調に増えて減るので同じ曲線を**上りと下りの 2 回**
描き、重なることでダイオードに目立った容量成分（遅れ）が無いことも確かめられる
ため。

## LTspice での確かめ

`sim/13-diode-xy-curve.cir` で、0〜3 V の直流を R1 330 Ω・1N4148・Rs 22 Ω に掃引した (ダイオードは `09-rf/sim/agc.cir` の D4148 のモデルで、仮定。**実測ではない**)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| ピーク (3 V) の電流 | 約 6.5 mA ((3 − 0.7) / 352) | 6.61 mA | 合う |
| そのときのダイオードの電圧 | 約 0.7 V | 0.674 V | モデルは 0.67 V。V<sub>D</sub> を 0.7 V と置いた本文より 1 割ほど電流が多い |
| CH2 (Rs の両端) | 約 143 mV (22 Ω × 6.5 mA) | 145 mV | 合う |

</details>

図3 の理想 (n V<sub>T</sub> = 52 mV、0.7 V で 6.5 mA) は「ひざ」の形を見せるためのもの。1N4148 のモデルでは同じ電流がもう少し低い電圧 (約 0.67 V) で流れる。

## 出典

自作。

参考: [WaveForms Oscilloscope (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope)、[ダイオード (Wikipedia)](https://ja.wikipedia.org/wiki/ダイオード)
