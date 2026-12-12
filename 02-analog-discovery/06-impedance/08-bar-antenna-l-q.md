---
book: analog-discovery
chapter: 6
id: 6-8
title: バーアンテナの L と Q
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 6-8 バーアンテナの L と Q

AM ラジオのフェライトバーアンテナは、フェライト棒に巻いた**コイル**そのもの。
6-3 (10 mH のリード付きインダクタ) と同じ基準抵抗の仕組みで、バーアンテナの
コイル (代表的な値 L ≈ 330 µH (マイクロヘンリー)) の L と Q を測る。5-21 (バーアンテナ+バリコンの
同調曲線) の下ごしらえになる測定。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/06-impedance/circuit/08-bar-antenna-l-q.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 基準抵抗とバーアンテナのコイル
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [GND, 2-, 2+, 1-, W1, 1+]
  Rref: resistor 3,3 6,3 220
  Lant: inductor 9,3 12,3 330u l=$\mathrm{L_{ANT}}$
  G1: ground 14,3
wires:
  - AD.W1 -| 3,3
  - AD.1+ -| 3,3
  - AD.1- -| 6,3
  - 6,3 -- 9,3
  - AD.2+ -| 9,3
  - AD.2- -| 12,3
  - 12,3 -- 14,3
  - AD.GND -| 14,3
```

</details>

- Rref は 220 Ω (オーム)。**100 kHz** で測るので、XL (約 207 Ω) に近い値を選んだ
- L<sub>ANT</sub> はバーアンテナの巻線 (代表的な値として 330 µH を使う。実物は
  タップ付きのことが多く、ここでは巻線全体の両端を測る)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/06-impedance/breadboard/08-bar-antenna-l-q.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  Rref: resistor c5 c10 220
  Lant:
    type: device
    at: bottom
    label: Bar Antenna
    pins: [A, B]
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [W1, 1+, 1-, 2+, 2-, GND]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange [h10]
  - AD.1- -- a10 green
  - AD.2+ -- b10 white [h10]
  - Lant.A -- e10 brown
  - Lant.B -- e14 brown
  - AD.2- -- b14 gray
  - a14 -- -t14 black
  - AD.GND -- -t17 black
```

</details>

- バーアンテナは基板に載る 2 ピンの部品ではないので、AD と同じ**ブレッドボードの外の
  機器**として下辺 (`at: bottom`) に描いた。2 本の巻線の端 (A・B) をワイヤで
  10・14 列に渡す
- 配線の考え方は 6-3 と同じ。10 列がコイルと Rref の中点

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、**100 kHz**、Amplitude 1 V |
| Scope | CH1 = Rref の両端、CH2 = L<sub>ANT</sub> の両端。Range は両方 200 mV/div |
| Measure | CH1・CH2 の Amplitude、CH2 の CH1 に対する Phase |

AM 放送帯 (526.5 kHz〜1606.5 kHz、日本) より下の 100 kHz で測る。同調前の
コイル単体の様子が見やすい。
計器は Analog Discovery 3 の Wavegen と Scope (6-3 と同じ。100 kHz は 2×15 ヘッダ直の帯域 9 MHz に収まる)。

計算値 (下の表) どおりのオシロの画面。CH2 は CH1 より約 90° **進む** (コイルの電圧は電流より進むため。コンデンサの 6-2 とは逆)。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/06-impedance/scope/08-bar-antenna-l-q.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 CH2 (コイルの電圧) は CH1 (電流) より 89.4° 進む
time: 5us/div
trigger: ch1 rising 0V
ch1: {wave: sine 100kHz 0.724V, range: 200mV/div}
ch2: {wave: sine 100kHz 0.683V phase 89.4deg, range: 200mV/div}
measure: [vpp, phase]
```

</details>

図3 の Vpp は CH1 1.45 V・CH2 1.37 V (振幅の 2 倍)。

## 見るべき値

計算値。巻線の Q はここでは**目安 Q ≈ 100** と仮定した (バーアンテナの
コイルは一般に Q が高く、100〜300 程度のものが多い。実測で確かめる)。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| XL = 2πfL (π はパイ、100 kHz) | 207 Ω | 理想のリアクタンス |
| Rs = XL / Q | 2.07 Ω | 巻線抵抗の見積もり |
| CH1 (Rref の両端) | 0.724 V | I ≈ 3.29 mA |
| CH2 (L<sub>ANT</sub> の両端) | 0.683 V、位相 89.4° | \|Z\| ≈ 207 Ω |
| L = \|Z\|sin(89.4°) / ω (オメガ) | 約 330 µH | 表示値どおり |
| Q = XL / Rs | 約 100 | 6-3 (Q ≈ 78.5、10 mH の小型インダクタ) より高い |

分かること:

- **バーアンテナは 6-3 の小型インダクタより Q が高い。** 太い線を大きな
  フェライト棒に巻いてあるぶん巻線抵抗 Rs が小さく、Q = XL/Rs が大きくなる —
  同調回路 (5-21) で鋭い山を作るのに向いている理由
- **100 kHz でもまだ理想的な L として振る舞う** (位相はほぼ 90°)。6-4 で見た
  自己共振はもっと高い周波数 (バーアンテナなら数 MHz 以上) で起きる。AM
  放送帯 (〜1.6 MHz) の中では自己共振の影響は小さい
- 実際のバーアンテナはタップ (中間の引き出し線) を持つことが多く、タップを
  使うとインピーダンス変換 (トランスの巻数比と同じ考え方) ができる —
  5-18 のトランスの周波数特性と同じ仲間

## LTspice での確かめ

`sim/08-bar-antenna-l-q.cir` で図1 (Rref 220 Ω、330 µH に Rs = XL / Q = 2.07 Ω を直列、W1 の振幅 1 V) を 100 kHz で解いた。Q = 100 は本文の仮定で、**実測ではない**。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| XL (100 kHz) | 207 Ω | (式) 207.3 Ω | 合う |
| CH1 (Rref の両端) | 0.724 V | 0.724 V | 合う |
| CH2 (L の両端) | 0.683 V | 0.682 V | 合う |
| \|Z\| | 約 207 Ω | 207.3 Ω | 合う |
| 位相 (CH2 − CH1) | +89.4° | +89.4° | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Impedance の節)。バーアンテナの代表的な L (330 µH 前後) と Q の目安は、
一般的な AM ラジオ用フェライトバーアンテナの特性による。
