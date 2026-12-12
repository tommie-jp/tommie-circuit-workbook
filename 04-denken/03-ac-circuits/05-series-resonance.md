---
book: denken
chapter: 3
id: 3-5
title: RLC 直列共振 — 共振周波数で電流が最大
tier: 50
source: 自作
board: BB
---

# 3-5 RLC 直列共振 — 共振周波数で電流が最大

コイルとコンデンサを直列にすると、ある周波数で**リアクタンスがちょうど
打ち消し合い**、回路はまるで抵抗だけのように振る舞う。この周波数
(共振周波数) で電流が最大になることを、周波数を掃引して確かめる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| f0 = 1 / (2π√(LC) (π はパイ)) | 共振周波数。X_L = X_C になる周波数 |
| Z_min = R | 共振時のインピーダンスは R だけ (リアクタンスが打ち消し合う) |
| I_max = V / R | 共振時の電流は最大で、抵抗だけで決まる |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/circuit/05-series-resonance-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 RLC 直列
style:
  standard: jis
  pitch: 1.2
parts:
  V1: sine 1,3 1,7 l=$\mathrm{W1}$
  R1: resistor 1,3 3,3 150
  L1: inductor 3,3 5,3 100m
  C1: capacitor 5,3 7,3 100n
  M1: voltmeter 1,1 3,1 l=$\mathrm{CH1}$
  M2: voltmeter 3,5 7,5 l=$\mathrm{CH2}$
  G1: ground 1,7
wires:
  - 1,1 -- 1,3
  - 3,1 -- 3,3
  - 3,3 -- 3,5
  - 7,3 -- 7,5 -- 7,7
  - 1,7 -- 7,7
```

</details>

- CH1 が R1 の両端 (÷ R で電流になる)、CH2 が L1 + C1 をまとめた両端
  (共振ではここが 0 に近づく)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/breadboard/05-series-resonance.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  R1: resistor c5 c10 150
  L1: inductor/axial d10 d15 100m
  C1: capacitor/ceramic c15 c20 100n
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, W1, "1+", "1-", "2+", "2-"]
wires:
  - AD.GND -- -t2 black
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 blue [h10]
  - AD.1- -- a10 orange
  - AD.2+ -- b10 white [h10]
  - AD.2- -- b20 green [h-10]
  - a20 -- -t20 black
```

</details>

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、Amplitude 1 V。周波数を 500 Hz〜2 kHz の間で振る |
| Scope | CH1・CH2 とも DC 結合。Measure で CH1 の Amplitude (÷ R1 で電流) を読む |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/scope/05-series-resonance.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 共振 (1.59 kHz) — V_R (CH1) が 1 V、L + C (CH2) は 0 V
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1.59kHz 1V, range: 500mV/div}
ch2: {wave: dc 0V, range: 500mV/div}
measure: [vmax, freq]
```

</details>

### オシロスコープと信号発生器

AD の CH1 は R1 の両端を差動で挟む (1− が 10 列)。汎用オシロのグランドクリップは大地につながって
いるので、10 列には当てられない ([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)、
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。共振から外れると V_R は 50 mV ほど
(500 Hz) まで下がり、CH1 − CH2 で引くと 8 bit の分解能に埋もれる。そこで **R1 を GND 側へ移し**
(図4)、電流を 1 本の先端で直に読む。直列なので並べる順を変えても電流は変わらない。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/circuit/05-series-resonance-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図4 汎用オシロでの測り方
style:
  standard: jis
  pitch: 1.2
parts:
  V1: sine 1,3 1,7 l=$\mathrm{FG}$
  M2: voltmeter 3,3 3,7 l=$\mathrm{CH2}$
  L1: inductor 3,3 5,3 100m
  C1: capacitor 5,3 7,3 100n
  R1: resistor 9,3 9,7 150 i=I
  M1: voltmeter 12,3 12,7 l=$\mathrm{CH1}$
  G1: ground 1,7
wires:
  - 1,3 -- 3,3
  - 7,3 -- 9,3 -- 12,3
  - 1,7 -- 3,7 -- 9,7 -- 12,7
```

</details>

- W1 は FG の OUT (High-Z)。振幅 1 V は Vpp で入れる機種なら 2 Vpp。CH1 の先端は R1 の上
  (CH1 ÷ 150 Ω (オーム) が電流で、表と同じ読み方)、CH2 の先端は FG の出力、グランドクリップは 2 本とも GND。
  L1 + C1 の電圧は Math の CH2 − CH1
- ブレッドボードは図2 から、R1 を 5〜10 列から抜いて FG の芯を 10 列へ挿す。20 列から GND のレールへの
  黒い線を外し、R1 を 20〜25 列 (d20–d25) に挿して、25 列から GND のレールへ黒い線を渡す。
  CH1 の先端は 20 列、CH2 の先端は 10 列
- FG の出力の 50 Ω が R1 に足されて 200 Ω になり、共振の山が低く、なだらかになる。振幅の設定を
  変えないときの電流は、f0 で 5.0 mA (CH1 は 0.75 V)、1.3 kHz で 2.20 mA、2.0 kHz で 1.99 mA、
  500 Hz と 800 Hz は表とほぼ同じ (計算値)。共振のときの V_L と V_C は 5.0 V
- 表と同じ値にするなら、周波数を変えるたびに CH2 (FG の出力) の振幅が 1.00 V になるよう FG の振幅を
  合わせ直す (f0 では設定が約 1.33 V になる)

## 見るべき値

計算値 (R = 150 Ω、L = 100 mH、C = 100 nF、振幅 1 V)。共振周波数
f0 = 1 / (2π√(0.1 × 100×10⁻⁹)) ≈ **1.59 kHz**。

| 周波数 | 電流の振幅 (CH1 ÷ 150 Ω) | 備考 |
| --- | --- | --- |
| 500 Hz | 0.35 mA | 共振より低い (C が支配的) |
| 800 Hz | 0.67 mA | |
| 1.3 kHz | 2.30 mA | |
| **1.59 kHz (f0)** | **6.67 mA (最大)** | X_L = X_C = 1000 Ω で打ち消し合う |
| 2.0 kHz | 2.06 mA | 共振より高い (L が支配的) |

共振時: CH1 (V_R) = 1.00 V (= 電源電圧そのもの)、CH2 (V_L+C) ≈ 0 V。
V_L = V_C = I × X_L = 6.67 mA × 1000 Ω = 6.67 V (電源電圧の 1 V よりずっと
大きい。L と C の電圧が電源電圧を超える現象は 3-16 で扱う)。

分かること:

- **共振周波数で電流が最も大きくなる。** 低い周波数では C のリアクタンスが、
  高い周波数では L のリアクタンスが電流を妨げる
- **共振では L と C の電圧が互いに逆位相でほぼ打ち消し合う** (CH2 がほぼ 0 に
  なる)。個々の電圧 (6.67 V) は大きいのに、足し合わせると小さくなるのは
  ベクトル (フェーザ) で考える交流ならでは
- 巻線抵抗のある実物のコイルでは、R がもう少し大きくなるぶん、電流の
  ピークは表より少しなだらかになる

## LTspice での確かめ

`sim/05-series-resonance.cir` で R = 150 Ω、L = 100 mH、C = 100 nF、振幅 1 V の AC 解析を行った (理想のコイル)。電流 = V_R ÷ 150 Ω。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 500 Hz | 0.35 mA | 0.348 mA | 合う |
| 800 Hz | 0.67 mA | 0.669 mA | 合う |
| 1.3 kHz | 2.30 mA | 2.303 mA | 合う |
| 1.59 kHz | 6.67 mA、V_L+C ≈ 0 | 6.666 mA、V_L+C = 0.013 V (V_L = 6.66 V) | 合う |
| 2.0 kHz | 2.06 mA | 2.063 mA | 合う |

</details>

## 出典

自作。

参考: [RLC回路](https://ja.wikipedia.org/wiki/RLC%E5%9B%9E%E8%B7%AF)、[共振](https://ja.wikipedia.org/wiki/%E5%85%B1%E6%8C%AF)
