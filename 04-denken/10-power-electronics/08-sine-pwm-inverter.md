---
book: denken
chapter: 10
id: 10-8
title: PWM インバータ — 正弦波 PWM と LC フィルタ
tier: 200
source: 自作
board: BB
---

# 10-8 PWM インバータ — 正弦波 PWM と LC フィルタ

10-6 の H ブリッジは、出力が ±Vd の方形波で、大きさを変えられなかった。そこでオン・オフを 50 Hz よりずっと速く
(ここでは 20 kHz) 繰り返し、その割合を正弦波に合わせて変える (**正弦波 PWM**)。割合は、正弦波 (信号波) と
三角波 (搬送波) を比較器で比べて決める。出力を LC の低域フィルタに通すと、細かい切り替えが均されて
正弦波だけが残る。出力の振幅は正弦波と三角波の振幅の比 (**変調率** m) で決まる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| 正弦波 > 三角波 で A が +Vd 側 (S1・S4 がオン)、逆なら B が +Vd 側 (S3・S2 がオン) | 比較器が切り替えを決める (両極性の PWM) |
| 1 周期の平均 v̄ = (2D − 1) Vd、D = (正弦波 − 三角波の底) / 三角波の幅 | A が +Vd 側の割合 D と、その周期の平均 |
| v₁ = m Vd sin ωt (ω はオメガ)、m = 正弦波の振幅 / 三角波の振幅 | 均した出力の基本波 (m ≤ 1) |
| f₀ = 1 / (2π (パイ) √(LC)) ≪ 搬送波の周波数 | LC フィルタは基本波を通し、搬送波を落とす |

W1 (正弦波) は 1.75 V ± 1.0 V、W2 (三角波) は 0.5〜3.0 V (1.75 V ± 1.25 V) なので、m = 1.0 / 1.25 = 0.8。
Vd = 5 V なら基本波の振幅は 4.0 V (実効値 2.83 V)。f₀ は 10 mH と 1 µF (マイクロファラド) で 1.59 kHz。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/circuit/08-sine-pwm-inverter-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 正弦波 (W1) と三角波 (W2) を LM393 で比べる
style:
  standard: jis
  pitch: 1.2
parts:
  W1: sine 1,4 1,7 l=$\mathrm{W1}$
  W2: triangle 1,10 1,13 l=$\mathrm{W2}$
  U1A: opamp 6,4.38 +up LM393
  U1B: opamp 6,10.38 +up LM393
  VCC: vcc 9,1 5V
  R1: resistor 9,1.5 9,4.38 10k
  VCC: vcc 11,6.5 5V
  R2: resistor 11,7 11,10.38 10k
  AIN1: port 13,4.38 out
  AIN2: port 13,10.38 out
  G1: ground 1,7
  G2: ground 1,13
wires:
  - 9,1 -- 9,1.5
  - 11,6.5 -- 11,7
  - 1,4 -- 3,4
  - 3,4 |- U1A.+
  - 3,4 -- 3,11
  - 3,11 -| U1B.-
  - 1,10 -- 2,10 -- 2,6
  - 2,6 -- 4,6
  - 4,6 |- U1A.-
  - 2,10 |- U1B.+
  - U1A.out -- 9,4.38 -- 13,4.38
  - U1B.out -- 11,10.38 -- 13,10.38
spice:
  U1A: vp=5 vn=0
  U1B: vp=5 vn=0
```

</details>

- U1A・U1B は LM393 (2 回路入りの比較器、TI) の 2 回路。U1A は + に正弦波、− に三角波で、正弦波が上なら出力が H (AIN1)。
  U1B は入力を逆につないだので、出力 (AIN2) はいつも AIN1 の反対
- LM393 の出力はオープンコレクタなので、R1・R2 (10 kΩ (キロオーム)) で 5 V へ引き上げる
- LM393 の入力は 0 V から電源 − 2 V (ここでは 3 V) までで比べる (TI のデータシートの同相入力電圧範囲)。
  三角波を 0.5〜3.0 V にしたのはそのため
- ピンは 1 番 1OUT・2 番 1IN−・3 番 1IN+・4 番 GND・5 番 2IN+・6 番 2IN−・7 番 2OUT・8 番 VCC

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/circuit/08-sine-pwm-inverter-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 H ブリッジ (DRV8833 の中) と LC フィルタ
style:
  standard: jis
  pitch: 1.2
parts:
  Vd: vsource 1,2 1,8 5
  S3: switch 4,2 4,5
  S4: switch 4,5 4,8
  S1: switch 8,2 8,5
  S2: switch 8,5 8,8
  L1: inductor 10,4 13,4 10m
  C1: capacitor 13,4 13,7 1u
  RL: resistor 15,4 15,7 470
  M1: voltmeter 17,4 17,7 l=$\mathrm{CH1}$
  G1: ground 1,8
  G2: ground 4,8
  G3: ground 8,8
wires:
  - 1,2 -- 4,2 -- 8,2
  - 4,5 -- 5,5 -- 5,10 -- 13,10 -- 13,7
  - 8,5 -- 10,5 -- 10,4
  - 13,4 -- 15,4 -- 17,4
  - 13,7 -- 15,7 -- 17,7
notes:
  - text 3.4,4.6 blue: B
  - text 8.6,4.6 blue: A
  - text 13.6,3.5 blue: F
```

</details>

- S1〜S4 は DRV8833 (TI) の中の MOSFET (10-6 と同じモジュール)。AIN1 = H・AIN2 = L で S1・S4 がオン (A が +5 V、B が GND)、
  逆なら S3・S2 がオン。Vd は AD の Supplies の 5 V
- L1 (10 mH) と C1 (1 µF、フィルム) が LC の低域フィルタ、RL (470 Ω (オーム)) が負荷。C1 は向きが入れ替わる交流が掛かるので、電解ではなくフィルムにする
- CH1 は F と B の間 (差動) で、均した出力を読む
- L1 は巻線の抵抗を 15 Ω ほどとした (仮定。買った物をテスターで測って計算をやり直す)。負荷の電流は山で 11 mA (計算値) で、
  10 mH のリード品の定格 (数十 mA) に収まる

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/breadboard/08-sine-pwm-inverter.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図3 ブレッドボードと Analog Discovery
# 赤レール = 5 V (AD の V+)、青レール = GND。上下は 29・30 列でつなぐ
board: half
parts:
  U1: dip8 @ e10 LM393
  R1: resistor h10 h4 10k
  R2: resistor b11 b7 10k
  L1: inductor/axial c20 c25 10m
  C1: capacitor/film b25 b28 1u
  RL: resistor d25 d28 470
  DRV:
    type: device
    model: DRV8833-POLOLU
    at: top
    label: DRV8833 モジュール
    pins: [AIN1, VIN, SLP, GND, AIN2, AOUT1, AOUT2]
  AD:
    type: device
    at: bottom
    label: Analog Discovery
    pins: [2-, GND, V+, W2, W1, 2+, 1+, 1-]
wires:
  - AD.2- -- -b1 black
  - AD.GND -- -b2 black
  - AD.V+ -- +b3 red
  - +b29 -- +t29 red
  - -b30 -- -t30 black
  - a10 -- +t10 red
  - j13 -- -b13 black
  - j4 -- +b4 red
  - a7 -- +t7 red
  - DRV.VIN -- +t4 red
  - DRV.SLP -- +t6 red
  - DRV.GND -- -t8 black
  - g10 -- g2 yellow
  - f2 -- e2 yellow
  - DRV.AIN1 -- a2 yellow
  - DRV.AIN2 -- a11 green
  - AD.W1 -- j12 blue
  - h12 -- h15 blue
  - f15 -- e15 blue
  - d15 -- d12 blue
  - AD.W2 -- j11 orange
  - i11 -- i17 orange
  - f17 -- e17 orange
  - c17 -- c13 orange
  - DRV.AOUT1 -- a20 purple
  - DRV.AOUT2 -- a28 white
  - e20 -- f20 purple
  - e25 -- f25 pink
  - e28 -- f28 white
  - AD.2+ -- j20 purple
  - AD.1+ -- j25 pink
  - AD.1- -- j28 white
```

</details>

- LM393 は切り欠きを左にして 10〜13 列。下の列が 1〜4 番 (f10〜f13)、上の列が右から 5〜8 番 (e13〜e10)
- 正弦波 (W1、青) は j12 の 3 番 (1IN+) から h 行で 15 列へ、溝を渡って d 行で 12 列の 6 番 (2IN−) へ。
  三角波 (W2、橙) は j11 の 2 番 (1IN−) から i 行で 17 列へ、溝を渡って c 行で 13 列の 5 番 (2IN+) へ
- 1OUT (f10) は R1 (h10〜h4) で下の赤レールへ引き上げ、g 行の黄の線で 2 列へ、溝を渡ってモジュールの AIN1 へ。
  2OUT (e11) は R2 (b11〜b7) で上の赤レールへ引き上げ、a11 からモジュールの AIN2 へ
- モジュールの VIN と SLP (nSLEEP) を赤レール、GND を青レールへ。SLP を 5 V にしないと眠ったまま (10-6)
- AOUT1 (A) は 20 列、AOUT2 (B) は 28 列。L1 が 20〜25 列、C1 と RL が 25 列 (F) と 28 列の間
- AD の 1+ は j25 (F)、1− は j28 (B)、2+ は j20 (A)、2− は下の青レール

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V |
| Wavegen | W1: Sine、50 Hz、Amplitude 1 V、Offset 1.75 V。W2: Triangle、20 kHz、Amplitude 1.25 V、Offset 1.75 V |
| Scope | CH1 = F − B (1+ を F、1− を B)。CH2 = A (2+ を A、2− を GND) |
| Measure | 図4: CH1 の Average、CH2 の Average・Duty Cycle・Frequency。図5: CH1 の Peak-Peak・RMS・Frequency |

図4 は 20 µs/div で、搬送波の 4 周期を見る。W1 が 2.25 V (正弦波の頂上から 30° 手前、sin = 0.5) の瞬間を描いた
(200 µs の間、W1 はほとんど動かない)。A は 70 % の間だけ 5 V になり、B はその逆なので、A − B の平均は
(2 × 0.7 − 1) × 5 V = 2.0 V。出力 (CH1) はそれを均した値で、L1 の巻線の抵抗の分だけ下がって 1.94 V。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/scope/08-sine-pwm-inverter-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 W1 が 2.25 V の瞬間 — A (CH2) は 70 % だけ 5 V、出力 (CH1) は 1.94 V
time: 20us/div
trigger: ch2 rising 2.5V
ch1: {wave: dc 1.94V, range: 1V/div, position: -3div}
ch2: {wave: "= 5V * clip((2.25V - 0.5V - 2.5V * abs(abs(abs(abs(t / 25us) - 4) - 2) - 1)) / 1mV, 0, 1)", range: 1V/div, position: -3div}
measure: [avg, duty, freq]
```

</details>

図5 は 5 ms/div。CH2 の 2+ を W1 (下のブロックの 12 列の空いた穴、g12) へ挿し替え、出力と W1 を並べる。
出力は W1 と同じ形の正弦波で、LC の遅れは 0.6° だけ (計算値)。図は搬送波の残り (山で 32 mVpp ほど) を描いていない。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/scope/08-sine-pwm-inverter-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図5 出力 (CH1) は振幅 3.88 V・50 Hz の正弦波、W1 (CH2) と同じ形
time: 5ms/div
trigger: ch2 rising 1.75V
ch1: {wave: sine 50Hz 3.88V phase -0.6deg, range: 2V/div}
ch2: {wave: sine 50Hz 1V offset 1.75V, range: 1V/div, position: -0.25div}
measure: [vpp, rms, freq, phase]
```

</details>

### オシロスコープと信号発生器

計器の読み替えは[回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md) と
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)。

- 信号発生器は 2 ch が要る (正弦波と三角波)。2 つの周波数は違ってよいので、位相をそろえる必要は無い。
  CH1 は Sine、50 Hz、2 Vpp、Offset 1.75 V。CH2 は Triangle (Ramp の Symmetry 50 %)、20 kHz、2.5 Vpp、Offset 1.75 V。出力は High-Z
- 電源は安定化電源の 5 V、電流制限 50 mA (ふだんは平均 3.3 mA ほど、計算値)
- **F も B も GND ではない** (B は 0 V と 5 V を 20 kHz で行き来する)。グランドクリップを B に当てると、S3 がオンの間 5 V を短絡する。
  10-6 と同じく、**CH1 の先端を F、CH2 の先端を B に当て、Math の CH1 − CH2 で出力を作る**。グランドクリップは 2 本とも青レール
- 2 ch で F と B を見ると A と W1 は見られない。図4 の A は、別に CH2 を A に挿して GND 基準で見る

## 見るべき値

計算値 (Vd = 5 V、m = 0.8、スイッチのオン抵抗 0.2 Ω ずつ、L1 の巻線の抵抗 15 Ω (仮定))。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| 図4: CH2 の Frequency | 20.00 kHz | 切り替えは三角波の周波数 |
| 図4: CH2 の Duty Cycle | 70.0 % | W1 = 2.25 V なら (2.25 − 0.5) / 2.5 = 0.70 |
| 図4: CH1 の Average | 1.94 V | (2D − 1) Vd = 2.0 V を巻線の抵抗で分けた値 |
| 図5: CH1 の振幅 (Peak-Peak の半分) | 3.88 V (理想 4.0 V) | m Vd。W1 の Amplitude を 0.5 V にすると m = 0.4 で約 1.94 V |
| 図5: CH1 の RMS | 2.74 V | 振幅 ÷ √2 |
| 図5: CH1 の Frequency | 50.00 Hz | 信号波 (W1) の周波数。三角波の周波数には依らない |

- **振幅は m で、周波数は W1 で、別々に決まる。** 10-6 の方形波のインバータは周波数しか変えられなかった。
  正弦波 PWM なら直流の 5 V から、大きさも周波数も選べる正弦波が作れる。これが VVVF (10-13) の土台
- W1 の Amplitude を 1.25 V より大きくすると (m > 1)、山の近くで三角波を超えたままになり、山が平らに削られる (過変調)
- フィルタを外すと (L1 を線に替える)、RL には ±5 V のパルスがそのまま掛かる。モータの巻線なら、巻線の L がこのフィルタの代わりをする

## LTspice での確かめ

`sim/08-sine-pwm-inverter.cir` で、W1・W2 を比べる理想の比較器、オン抵抗 0.2 Ω ずつのスイッチ (仮定)、
L1 10 mH (巻線の抵抗 15 Ω と仮定)・C1 1 µF・RL 470 Ω を過渡解析した。実測ではない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 出力の振幅 | 3.88 V | 3.89 V (山の 0.2 ms の平均 3.877 V) | 合う |
| 出力の RMS | 2.74 V | 2.742 V | 合う |
| 搬送波の残り (山) | 32 mVpp ほど | 31.7 mVpp | 合う |
| 出力の歪み (7 次まで) | — | 0.005 % (雑音と搬送波を含めて 0.71 %) | 正弦波になる |
| L1 の電流 (山) | 11 mA | 10.97 mA | 合う |
| 電源の平均電流 | 3.3 mA ほど | 3.32 mA | 合う |

</details>

図4 の 1.94 V と 70 % は算術 ((2.25 − 0.5) / 2.5 = 0.70、(2 × 0.7 − 1) × 5 V × 470 / 485.4 = 1.94 V)。

## 出典

自作。LM393 の同相入力電圧範囲とピンは TI の [LM393 のデータシート](https://www.ti.com/lit/ds/symlink/lm393.pdf)、
DRV8833 の入力の働きは TI の [DRV8833 のデータシート](https://www.ti.com/lit/ds/symlink/drv8833.pdf)。

参考: [インバータ (Wikipedia)](https://ja.wikipedia.org/wiki/インバータ)、[パルス幅変調 (Wikipedia)](https://ja.wikipedia.org/wiki/パルス幅変調)
