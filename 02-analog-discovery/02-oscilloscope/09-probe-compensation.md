---
book: analog-discovery
chapter: 2
id: 2-9
title: 10:1 プローブの補正と入力容量の影響
tier: 100
source: 自作
board: BB
---

# 2-9 10:1 プローブの補正と入力容量の影響

オシロの入力は 1 MΩ (メガオーム) ∥ 24 pF（これまで「1 MΩ」と呼んできた入力の内訳）。**24 pF の
入力容量**は、信号源のインピーダンスが高いほど波形をなまらせる。10:1 プローブは
「9 MΩ の抵抗＋補正用の可変コンデンサ」を直列に足すことで、入力容量を約 1/10 に
見せかけつつ、電圧を 1/10 にして読む道具。ここでは breadboard 上に簡単な
10:1 分圧網を組んで、補正の合わせ方と、容量の効果そのものを確かめる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/02-oscilloscope/circuit/09-probe-compensation.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 10 kΩ の信号源に直結した場合とプローブ経由の場合
parts:
  W1: square 1,1 1,3 1.65
  Rs: resistor 3,1 5,1 10k
  M1: voltmeter 7,1 7,3 l=$\mathrm{CH1}$
  Rp: resistor 9,1 11,1 9.1M
  Cp: capacitor 9,2 11,2 2.6p l=$C_\mathrm{trim}$
  M2: voltmeter 13,1 13,3 l=$\mathrm{CH2}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1
  - 5,1 -- 7,1 -- 9,1
  - 9,1 -- 9,2
  - 11,1 -- 11,2
  - 11,1 -- 13,1
  - 1,3 -- 7,3 -- 13,3
```

</details>

- W1（1 kHz、0〜3.3 V の方形波）→ Rs（10 kΩ、信号源の内部抵抗のつもり）→ 節点 TP。
- CH1 は TP に**ワイヤで直結**（プローブなし）。AD の入力そのもの（1 MΩ ∥ 24 pF）が
  TP にぶら下がる。
- CH2 は TP から **Rp（9.1 MΩ）と Cp（補正用の可変コンデンサ）の並列**を通して
  つなぐ。Cp は図では固定コンデンサの記号で描くが、実体はトリマ（可変）で、
  ドライバーで容量を変えられる。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/02-oscilloscope/breadboard/09-probe-compensation.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードで信号源と 2 つの入力経路を組む
board: half
parts:
  Rs: resistor c5 c10 10k
  Rp: resistor a10 a14 9.1M
  Cp: capacitor e10 e14 2.6p
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [W1, 1+, 2+, 1-, GND, 2-]
wires:
  - AD.W1 -- b5 yellow
  - AD.GND -- -t18 black
  - AD.1+ -- b10 orange
  - AD.1- -- -t16 black
  - AD.2+ -- b14 blue
  - AD.2- -- -t20 black
```

</details>

Rs は 5〜10 列に挿し、10 列の側が信号源の節点 TP。CH1（`1+`）は TP と同じ 10 列（b10）に
直結。Rp（`a` 行）と Cp（`e` 行）は 10〜14 列で上下に離して並べて並列にし、
14 列側を CH2（`2+`）へ。GND は `1-`・`2-` とともに上の − レール（16〜20 列）にまとめる。

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen (W1) | 方形波、1 kHz、振幅 1.65 V、オフセット 1.65 V（0〜3.3 V） |
| Scope (CH1) | DC、Range 0〜3.3 V (1 V/div)、Time/div は角の形が見える 20 µs/div (マイクロ秒) 程度 |
| Scope (CH2) | DC、Range 0〜0.4 V (200 mV/div、1/10 に減衰されるため) |

C<sub>trim</sub> の 3 つの設定で CH2 に出る立ち上がりを重ねる。角の形は
プローブの時定数 (R<sub>p</sub> ∥ R<sub>in</sub>) × (C<sub>trim</sub> + C<sub>in</sub>) ≈ 23〜31 µs で決まる。
Time/div を 20 µs/div 程度にするのはこのためで、1 µs/div では角の後の平らな所しか映らない。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/02-oscilloscope/scope/09-probe-compensation.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 合った 2.6 pF (CH2) は平ら、1 pF (CH3) は丸く、10 pF (CH4) は跳ねる
time: 20us/div
trigger: ch1 rising 1.65V at -4div
ch1: {wave: square 1kHz 1.65V offset 1.65V, range: 1V/div, position: -3div}
ch2: {wave: = 0.099 * ch1, range: 200mV/div, position: -3div}
ch3: {wave: = 3.3V * step(t) * (0.099 - 0.059 * exp(-t / 22.5us)), range: 200mV/div, position: -3div}
ch4: {wave: = 3.3V * step(t) * (0.099 + 0.195 * exp(-t / 30.6us)), range: 200mV/div, position: -3div}
cursors: [1us, 100us]
measure: [vmax]
```

</details>

ここで 1 pF は立ち上がり直後が 3.3 V × 1/(1 + 24) ≈ 0.13 V、10 pF は
3.3 V × 10/(10 + 24) ≈ 0.97 V で、どちらも数十 µs かけて 3.3 V ÷ 10.1 ≈ 0.33 V に落ち着く。

## 見るべき値

補正が合う条件は R<sub>p</sub> × C<sub>trim</sub> = R<sub>in</sub> × C<sub>in</sub>
（R<sub>in</sub> = 1 MΩ、C<sub>in</sub> = 24 pF）。

C<sub>trim</sub> = (1 MΩ × 24 pF) / 9.1 MΩ ≈ **2.6 pF（計算値）**

| C<sub>trim</sub> の設定 | 見え方 | 分かること |
| --- | --- | --- |
| 2.6 pF（合った状態） | CH2 は CH1 と同じ形の方形波（振幅は 1/10）。角も同じ速さで立つ | 抵抗の分圧比（1/10.1 ≈ 1/10）と容量の分圧比が一致し、周波数によらず一定の減衰になる |
| 1 pF（小さすぎ＝補正不足） | 角が丸くなる（低域通過フィルタがかかったように見える） | 高域で容量分圧が効きすぎず、抵抗分圧（遅い）が支配的になる |
| 10 pF（大きすぎ＝補正過多） | 立ち上がり直後に一瞬跳ね上がってから落ち着く（オーバーシュート） | 高域で容量分圧が勝ちすぎる |

補正が合うと、プローブ側から見た入力容量は
C<sub>trim</sub> と C<sub>in</sub> の直列 ≈ (2.6 pF × 24 pF) / (2.6 pF + 24 pF)
**≈ 2.3 pF** まで下がる（直結の 24 pF の約 1/10）。

| 経路 | TP に見える容量 | 時定数 τ (タウ) = R<sub>s</sub> × C（計算値） | 立ち上がり時間 t<sub>r</sub> ≈ 2.2τ |
| --- | --- | --- | --- |
| CH1（直結） | 24 pF | 10 kΩ × 24 pF = 240 ns | 約 528 ns |
| CH2（10:1 プローブ、補正済み） | 約 2.3 pF | 10 kΩ × 2.3 pF = 23 ns | 約 52 ns |

同じ 10 kΩ の信号源でも、**プローブを使うほうが TP 自体への負荷が軽く**、
立ち上がりが約 10 倍速く見える。プローブは「電圧を小さくする道具」であると同時に
「入力容量による負荷を減らす道具」でもあることが、この時定数の差で分かる。

## LTspice での確かめ

`sim/09-probe-compensation.cir` (補正の効き) と `sim/09-probe-rise.cir` (経路ごとの立ち上がり) で、信号源 10 kΩ、Scope の入力 1 MΩ ∥ 24 pF、プローブ 9.1 MΩ ∥ C<sub>trim</sub> を解いた (理想の素子、過渡解析)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 補正の条件 C<sub>trim</sub> = 1 MΩ × 24 pF / 9.1 MΩ | 2.6 pF | (式) | 合う (2.64 pF) |
| 補正済みのプローブ側から見た入力容量 | 約 2.3 pF | (式) 2.6 pF と 24 pF の直列 = 2.35 pF | 合う |
| 直結の TP の立ち上がり (10→90 %) | 約 528 ns (τ = 240 ns) | 522 ns | 合う |
| プローブ経由の TP の立ち上がり | 約 52 ns | 51.5 ns | 合う |
| C<sub>trim</sub> = 1 pF の CH2 (直後) | 約 0.13 V → 0.33 V へ数十 µs かけて | 0.116〜0.135 V (0.5〜1 µs 後) → 0.323 V | 合う (TP 自身の立ち上がり 0.24 µs が先に乗る) |
| C<sub>trim</sub> = 10 pF の CH2 (ピーク) | 約 0.97 V で跳ねてから落ち着く | ピーク 0.928 V → 0.323 V | 合う (TP が立ち切る前にピークが来るぶん少し低い) |
| C<sub>trim</sub> = 2.6 pF の CH2 (終値) | 3.3 V / 10.1 ≈ 0.33 V | 0.323 V | 合う (信号源 10 kΩ と TP の分圧で 0.99 倍。本文の 0.33 V は 10:1 の理想値) |

</details>

## 出典

自作。入力インピーダンスの値（1 MΩ ∥ 24 pF）は Digilent の
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
（Analog Input の Input Impedance の項）による。
