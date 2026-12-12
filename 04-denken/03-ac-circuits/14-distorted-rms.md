---
book: denken
chapter: 3
id: 3-14
title: 歪み波の実効値 — 各調波の実効値の二乗和の平方根
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 3-14 歪み波の実効値 — 各調波の実効値の二乗和の平方根

3-13 では方形波を基本波と高調波に分けた。ここでは逆に、**基本波と 3 次の高調波を足して歪み波を作り**、
その実効値を測る。実効値は各調波の実効値を足した値にはならず、**二乗して足してから平方根を取った値**になる。
3 次の位相を 180° 変えると波の形 (山の高さ) は大きく変わるが、実効値も抵抗の電力も変わらないことを確かめる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| v = √2 V1 sin ωt (ω はオメガ) + √2 V3 sin(3ωt + φ (φ はファイ)) | 基本波と 3 次の和。V1・V3 はそれぞれの実効値 |
| V = √(V1² + V3²) | 歪み波の実効値。位相 φ に依らない |
| P = V² / R = V1² / R + V3² / R | 抵抗の電力は調波ごとの電力の和 (違う周波数の積は平均すると 0) |
| 歪み率 = √(V2² + V3² + …) / V1 | 高調波の実効値 (二乗和の平方根) ÷ 基本波の実効値。この題は V3 だけ |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/circuit/14-distorted-rms.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 2 つの正弦波を抵抗で足し合わせる
style:
  standard: jis
  pitch: 1.2
parts:
  V1: sine 1,3 1,7 l=$\mathrm{W1}$
  R1: resistor 2,3 4,3 1k
  R3: resistor 5,3 5,7 1k
  M1: voltmeter 7,3 7,7 l=$\mathrm{CH1}$
  R2: resistor 8,3 10,3 1k
  V2: sine 11,3 11,7 l=$\mathrm{W2}$
  G1: ground 1,7
wires:
  - 1,3 -- 2,3
  - 4,3 -- 5,3 -- 7,3 -- 8,3
  - 10,3 -- 11,3
  - 1,7 -- 5,7 -- 7,7 -- 11,7
```

</details>

- W1 は 1 kHz・振幅 3 V、W2 は 3 kHz・振幅 1.5 V (AD の波形発生器の 2 ch)。2 つの源は R1・R2 を通して
  R3 の上の節点で足し合わされる。R1・R2・R3 が同じ 1 kΩ (キロオーム) なので、節点の電圧は (W1 + W2) / 3
- 節点の波は v = 1 V sin ωt + 0.5 V sin 3ωt (φ = 0°)。V1 = 0.707 V、V3 = 0.354 V。CH1 で節点を GND 基準で見る
- W2 だけを右に描いたのは、2 つの源が対等に節点へ入る形を見せるため

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| R1・R2・R3 | 抵抗 (1/4 W) | 1 kΩ |

W1 から流れる電流は最大 2.5 mA (計算値) で、この本の目安 10 mA (0-1) に収まる。R3 の電力は 0.625 mW。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/breadboard/14-distorted-rms.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  R1: resistor c3 c8 1k
  R2: resistor d8 d13 1k
  R3: resistor h8 h13 1k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, "1-", W1, "1+", W2]
wires:
  - AD.GND -- -t1 black
  - AD.1- -- -t2 black
  - AD.W1 -- a3 yellow
  - AD.1+ -- a8 blue
  - AD.W2 -- a13 orange
  - e8 -- f8 blue
  - j13 -- -b13 black
  - -t25 -- -b25 black
```

</details>

- 3 列が W1、13 列 (上) が W2、8 列が足し合わせの節点 (CH1)。節点は青い線で溝の下へ渡し、R3 (8〜13 列の下) から
  下の − レールへ落とす。上下の − レールは 25 列でつなぐ
- 13 列は上下で別の組なので、W2 (上の 13 列) と R3 の下 (下の 13 列) はつながらない

## 計器の設定

計器は Analog Discovery 3 (AD3)。波形発生器の 2 ch で周波数と位相のそろった 2 つの正弦波を作り、Scope の Measure で実効値を読めるため。

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、1 kHz、Amplitude 3 V、Phase 0°。W2: Sine、3 kHz、Amplitude 1.5 V、Phase 0° (2 回目は 180°)。2 つの ch を同期 (Synchronized) で出す |
| Scope | CH1 = 節点、500 mV/div、Time base 200 µs/div (基本波 2 周期)。トリガは CH1 の立ち上がり 0 V |
| Measure | CH1 の Maximum・RMS (交流の実効値)・Frequency |
| Math | CH1 × CH1 / 1000 (R3 の瞬時電力)。その平均が R3 の電力 |
| Spectrum (確かめ) | 3-13 と同じ読み方で、1 kHz と 3 kHz の山から V1・V3 を読む |

1 回目 (φ = 0°) の画面。山は 1.08 V で、正弦波だけのとき (1 V) とあまり変わらない。
Math の平均は図の読みで 628 µW と出る (画面の点の粗さによる差で、計算値は 0.625 mW)。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/scope/14-distorted-rms-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 φ = 0° — 平らな肩の波。実効値 0.791 V、R3 の電力 0.625 mW
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: = 1V * sin(2 * pi * 1kHz * t) + 0.5V * sin(2 * pi * 3kHz * t), range: 500mV/div}
math: {expr: ch1 * ch1 / 1000, unit: W, range: 500uW/div, position: -3div}
measure: [vmax, rms, avg, freq]
```

</details>

2 回目 (φ = 180°) の画面。山は 1.5 V に尖るが、実効値と電力は 1 回目と同じ。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/scope/14-distorted-rms-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 φ = 180° — 尖った波。山は 1.5 V でも実効値は同じ 0.791 V
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: = 1V * sin(2 * pi * 1kHz * t) - 0.5V * sin(2 * pi * 3kHz * t), range: 500mV/div}
math: {expr: ch1 * ch1 / 1000, unit: W, range: 500uW/div, position: -3div}
measure: [vmax, rms, avg, freq]
```

</details>

### オシロスコープと信号発生器

CH1 は GND 基準なので、汎用のオシロでも先端を 8 列、グランドクリップを − レールに当てればよい。端子の読み替えは
[回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md) と
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)。

- 2 ch の FG なら、CH1 を 1 kHz・6 Vpp、CH2 を 3 kHz・3 Vpp、位相を合わせる (Align Phase などの名前の機能)。
  FG の出力の 50 Ω が R1・R2 に足されるので、節点の振幅は 1.6 % ほど下がる (計算値)
- **FG が 1 ch ずつ 2 台でもよい。** 2 台は同期しないので、3 次の位相がゆっくり回り、波の形が図3 と図4 の間を
  行き来する。そのあいだも実効値 (Measure の RMS) は動かない。これがこの題の主張そのもの
- 実効値は真の実効値 (True RMS) の Measure で読む。Math の平均の電力が無い機種は、RMS の二乗 ÷ 1 kΩ で出す

## 見るべき値

計算値 (節点 v = 1 V sin ωt ± 0.5 V sin 3ωt、R3 = 1 kΩ)。

| 量 | 計算 | 1 回目 (φ = 0°) | 2 回目 (φ = 180°) |
| --- | --- | --- | --- |
| 基本波の実効値 V1 | 1 / √2 | 0.707 V | 0.707 V |
| 3 次の実効値 V3 | 0.5 / √2 | 0.354 V | 0.354 V |
| 実効値 V (CH1 の RMS) | √(V1² + V3²) | **0.791 V** | **0.791 V** |
| 単純に足した V1 + V3 | (誤り) | 1.061 V | 1.061 V |
| 山の値 (CH1 の Maximum) | — | 1.08 V | 1.50 V |
| R3 の電力 (Math の平均) | V² / R3 | 0.625 mW | 0.625 mW |
| 歪み率 | V3 / V1 | 50 % | 50 % |
| 平均値形のテスターの読み | 整流の平均 × 1.11 | 0.825 V | 0.635 V |

分かること:

- **歪み波の実効値は、調波の実効値の二乗和の平方根。** 0.707 V と 0.354 V を足した 1.061 V ではなく 0.791 V。
  電力で考えると分かりやすい。R3 の電力は基本波の 0.5 mW と 3 次の 0.125 mW の和で、
  違う周波数の電流と電圧の積は 1 周期で平均すると 0 になる
- **実効値と電力は位相に依らない。** 図3 と図4 は形も山の高さも違うのに、RMS と電力は同じ。歪み波の問題で
  各調波の位相が書かれていなくても実効値が出せるのはこのため
- 平均値形のテスター (0-2) は正弦波を前提に「整流の平均 × 1.11」を示すので、同じ実効値でも形で読みが
  0.825 V と 0.635 V に分かれる。歪み波の実効値は真の実効値形の計器で読む
- 歪み率 50 % は大きい値。電力系統の電圧の歪み率は数 % ほどで、3-15 と 10-14 で整流回路の電流の歪みを見る

## LTspice での確かめ

`sim/14-distorted-rms.cir` で W1 (3 V、1 kHz) と W2 (1.5 V、3 kHz) を 1 kΩ の 3 本で足し合わせ、W2 の位相 0° と 180° の 2 つの回路を並べて過渡解析した (5〜10 ms の 5 周期で `.meas`)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 実効値 (0° / 180°) | 0.791 V / 0.791 V | 0.7905 V / 0.7906 V | 合う |
| 山の値 (0° / 180°) | 1.08 V / 1.50 V | 1.076 V / 1.500 V | 合う |
| R3 の電力 (0° / 180°) | 0.625 mW / 0.625 mW | 0.6250 mW / 0.6250 mW | 合う |
| 整流の平均 (× 1.11 の前、0° / 180°) | 0.743 V / 0.572 V | 0.7427 V / 0.5721 V | 合う |
| W1 の電流の最大 | 2.5 mA | 2.500 mA | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の WaveForms リファレンスマニュアル (Wavegen・Scope の節。
機械からの取得を断るので URL は付けない)。

参考: [実効値](https://ja.wikipedia.org/wiki/%E5%AE%9F%E5%8A%B9%E5%80%A4)、[全高調波歪](https://ja.wikipedia.org/wiki/%E5%85%A8%E9%AB%98%E8%AA%BF%E6%B3%A2%E6%AD%AA)
