---
book: analog-discovery
chapter: 8
id: 8-3
title: ジャンパ線のインダクタンス
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 8-3 ジャンパ線のインダクタンス

8-2 はブレッドボードの**容量**、この題はブレッドボードに挿す**ジャンパ線自体のインダクタンス**を測る。
長さ約 5 cm のジャンパ線は、基準抵抗の先につなぎ、もう一端を GND へ落として 1 本の小さなコイルとして
扱うと、基準抵抗の仕組みでインダクタンスが測れる。

ブレッドボードの目安 (3 MHz 以下) の根拠を測る章なので、この題はわざと 3 MHz を超える 10 MHz を流す。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/08-breadboard-limits/circuit/03-jumper-inductance.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 基準抵抗とジャンパ線 (先を GND へ)
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [GND, 2-, 2+, 1-, W1, 1+]
  Rref: resistor 3,3 6,3 2.7
  Ljumper: inductor 9,3 12,3 43n l=$\mathrm{L_{jumper}}$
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

- L<sub>jumper</sub> は**部品ではなく、ジャンパ線 (約 5 cm) の自己インダクタンスの
  モデル**。実際にはただの銅線 1 本
- 経験式 L (nH) ≈ 0.2 l {ln(2l/d) − 0.75} (l, d は mm) で見積もると、
  5 cm・AWG22 (直径 0.64 mm) のジャンパは **約 43 nH**
- Rref (2.7 Ω (オーム)) は 10 MHz での XL (約 2.7 Ω) に合わせた、E12 系列で最も近い値

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/08-breadboard-limits/breadboard/03-jumper-inductance.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  Rref: resistor c5 c10 2.7
  Ljumper: inductor/axial c15 c20 43nH
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, W1, 1+, 1-, 2+, 2-]
wires:
  - AD.W1 -- a5 yellow [h-10]
  - AD.GND -- -t2 black
  - AD.1+ -- b5 orange [h10]
  - e10 -- e15 blue
  - AD.1- -- a10 green
  - AD.2+ -- a15 white
  - AD.2- -- b20 gray
  - a20 -- -t20 black
```

</details>

図のインダクタ記号は**測る対象のジャンパ線そのもの**を指す (実物のインダクタは
使わない)。配線の考え方は 6-3 と同じ。

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、**10 MHz**、**Amplitude 30 mV** (振幅を絞らないと電流が過大になる) |
| Scope | CH1 = Rref の両端、CH2 = ジャンパの両端。Range は両方 10 mV/div |
| Measure | CH1・CH2 の Amplitude、CH2 の CH1 に対する Phase |

**電流の確認**: I = 30 mV / \|Rref + jXL\| ≈ 30 mV / 3.8 Ω ≈ 7.9 mA。
Wavegen の DC 電流の上限 (AD3 は 30 mA) の範囲内。10 MHz は AD3 の 2×15 ヘッダ直の帯域
(9 MHz @ −3 dB) を超えるので、BNC アダプタ (Scope 30+ MHz、Wavegen 12 MHz @ −3 dB) を付ける。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/08-breadboard-limits/scope/03-jumper-inductance.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 ジャンパの電圧 (CH2) が電流 (CH1) より 90° 進み、振幅は Rref と同じ
time: 50ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 10MHz 21.2mV, range: 10mV/div}
ch2: {wave: sine 10MHz 21.2mV phase 90deg, range: 10mV/div}
measure: [vpp, freq, phase]
```

</details>

## 見るべき値

計算値。ジャンパ 5 cm、L ≈ 43 nH と仮定 (実測は個体差で数十% 変わりうる)。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| XL = 2πfL (π はパイ、10 MHz) | 2.70 Ω | 経験式からの予想リアクタンス |
| CH1 (Rref の両端) | 21.2 mV | I ≈ 7.9 mA |
| CH2 (ジャンパの両端) | 21.2 mV、位相 +90° 付近 | \|Z\| ≈ 2.7 Ω → L ≈ 43 nH |
| ジャンパを 2 本 (10 cm 相当) に延ばしたとき | XL がおよそ 2 倍以上 (長さの対数分だけ余計に増える) | 長いジャンパほど高い周波数で無視できなくなる |

**数 Ω レベルの小さいインピーダンスは測定誤差が大きい。** Average を増やし、
Rref をジャンパの予想インピーダンスに近い値に選ぶのが精度を上げるコツ —
6-1〜6-3 と同じ「基準抵抗は DUT と桁を合わせる」という考え方がここでも効く。

## LTspice での確かめ (対象外)

経験式と交流の算術で確かめた。L (nH) = 0.2 × 50 × (ln(2 × 50 / 0.64) − 0.75) = 43.0 nH。10 MHz で XL = 2π × 10 MHz × 43 nH = 2.70 Ω、電流 30 mV / |2.7 + j2.7| = 7.85 mA、CH1 = 7.85 mA × 2.7 Ω = 21.2 mV (= 30 mV / √2)、位相 +90°。本文の値と合う。

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Impedance の節)。ジャンパ線のインダクタンスの経験式は電線のインダクタンスに
関する一般的な近似式による。
