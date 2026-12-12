---
book: denken
chapter: 3
id: 3-21
title: 移相回路 — RC で位相を 90° ずらす
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 3-21 移相回路 — RC で位相を 90° ずらす

1 つの交流から、位相が 90° ずれた 2 つの交流を作る。R と C の向きを入れ替えた 2 つの枝 (RC と CR) を
同じ電源につなぐと、**2 つの出力の位相差はどの周波数でもちょうど 90°** になる。さらに fc = 1 / (2πCR) では
大きさもそろう。単相の電源から 2 相を作るこの考えは、コンデンサで補助巻線の電流をずらして回転磁界を作る
単相誘導電動機 (コンデンサモータ) や、コンデンサで相回転を見分ける相順の検出 (4-9) の土台になる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| A = 1 / (1 + jωCR) (ω はオメガ)、角 −tan⁻¹(ωCR) | RC の枝の出力 (C の電圧)。遅れる |
| B = jωCR / (1 + jωCR)、角 90° − tan⁻¹(ωCR) | CR の枝の出力 (R の電圧)。進む |
| B / A = jωCR | 比は純虚数。B は A よりいつも 90° 進む |
| \|A\| = \|B\| のとき ωCR = 1、fc = 1 / (2π (π はパイ) CR) | 大きさがそろう周波数。どちらも 0.707 倍 |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/circuit/21-rc-phase-shifter.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 RC と CR の 2 つの枝で 90° ずれた 2 つの出力を作る
style:
  standard: jis
  pitch: 1.2
parts:
  V1: sine 1,2 1,7 l=$\mathrm{W1}$
  R1: resistor 4,2 4,4.5 3.3k
  C1: capacitor 4,4.5 4,7 1u
  M1: voltmeter 7,4.5 7,7 l=$\mathrm{CH1}$
  C2: capacitor 10,2 10,4.5 1u
  R2: resistor 10,4.5 10,7 3.3k
  M2: voltmeter 13,4.5 13,7 l=$\mathrm{CH2}$
  G1: ground 1,7
wires:
  - 1,2 -- 4,2 -- 10,2
  - 4,4.5 -- 7,4.5
  - 10,4.5 -- 13,4.5
  - 1,7 -- 4,7 -- 7,7 -- 10,7 -- 13,7
notes:
  - text 7.3,3.8 small: A (遅れ)
  - text 13.3,3.8 small: B (進み)
```

</details>

- W1 は振幅 1 V。R1 = R2 = 3.3 kΩ (キロオーム)、C1 = C2 = 1 µF (マイクロファラド) で、fc = 48.2 Hz。商用の 50 Hz の近くで
  大きさがそろう値にした (3-20 の RC と同じ組)
- CH1 は A (C1 の電圧)、CH2 は B (R2 の電圧)。どちらも GND 基準。入力 (W1) は測らなくてよい
  (3-19 で入力に対する位相を測った)

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| R1・R2 | 抵抗 (1/4 W) | 3.3 kΩ |
| C1・C2 | フィルムコンデンサ | 1 µF |

W1 から流れる電流は 100 Hz で最大 0.55 mA (計算値) で、この本の目安 10 mA (0-1) に十分収まる。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/breadboard/21-rc-phase-shifter.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  R1: resistor c5 c10 3.3k
  C1: capacitor/film d10 d15 1u
  C2: capacitor/film g5 g10 1u
  R2: resistor h10 h15 3.3k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, "1-", W1, "1+"]
  SC:
    type: device
    at: bottom
    label: Analog Discovery (CH2)
    pins: ["2-", "2+"]
wires:
  - AD.GND -- -t1 black
  - AD.1- -- -t2 black
  - AD.W1 -- a5 yellow
  - AD.1+ -- a10 orange
  - a15 -- -t15 black
  - e5 -- f5 yellow
  - j15 -- -b15 black
  - SC.2- -- -b7 black
  - SC.2+ -- j10 blue
  - -t29 -- -b29 black
```

</details>

- 5 列が入力 (W1)。上の半分が A の枝 (R1 → 10 列 → C1 → 15 列 → GND)、溝を渡った下の半分が B の枝
  (C2 → 10 列 → R2 → 15 列 → GND)。並びは 3-19 の図2 と同じで、R と C を 3.3 kΩ と 1 µF に替え、CH2 を下の 10 列に固定した
- CH1 (1+) は上の 10 列、CH2 (2+) はブレッドボードの下に分けた箱から下の 10 列へ

## 計器の設定

計器は Analog Discovery 3 (AD3)。Scope の 2 ch で A と B を同時に読め、XY 表示で 90° を円として見られるため。

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、Amplitude 1 V。周波数は 30 Hz・48.2 Hz・50 Hz・100 Hz |
| Scope | CH1・CH2 とも 200 mV/div。Time base 5 ms/div (50 Hz で 2.5 周期)。トリガは CH1 の立ち上がり 0 V |
| Measure | CH1・CH2 の Amplitude と、CH1 に対する CH2 の Phase |
| Scope (XY) | X = CH1、Y = CH2。どちらも 200 mV/div |

50 Hz の画面。B (CH2) は A (CH1) より 90° 進み、大きさはほぼ同じ。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/scope/21-rc-phase-shifter-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 50 Hz — B (CH2) は A (CH1) より 90° 進む
time: 5ms/div
trigger: ch1 rising 0V
ch1: {wave: sine 50Hz 0.694V, range: 200mV/div}
ch2: {wave: sine 50Hz 0.720V phase 90deg, range: 200mV/div}
measure: [vmax, freq, phase]
```

</details>

大きさのそろう 48.2 Hz で XY 表示にすると、円になる。90° ずれた同じ大きさの 2 つは、回る 1 本の矢 (回転磁界) と同じ。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/scope/21-rc-phase-shifter-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 48.2 Hz の XY — A と B が同じ大きさで 90° ずれ、円を描く
view: xy
ch1: {wave: sine 48.23Hz 0.707V, range: 200mV/div}
ch2: {wave: sine 48.23Hz 0.707V phase 90deg, range: 200mV/div}
xy: ch1 ch2
```

</details>

### オシロスコープと信号発生器

CH1・CH2 とも GND 基準なので、汎用のオシロでも先端を当てるだけでよい。端子の読み替えは
[回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md) と
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)。

- W1 は FG の OUT (High-Z)、Sine、振幅 1 V。CH1 の先端は上の 10 列 (C1 の上)、CH2 の先端は下の 10 列 (R2 の上)、
  グランドクリップは 2 本とも GND のレール
- FG の出力の 50 Ω は 2 つの枝の両方の手前に入るので、A と B は同じ割合で変わり、位相差の 90° は崩れない
- 汎用のオシロの位相の Measure は、低い周波数では 1 周期ぶんを画面に入れないと出ない機種がある。5 ms/div 以上にする

## 見るべき値

計算値 (W1 は振幅 1 V、R = 3.3 kΩ、C = 1 µF、fc = 48.2 Hz)。

| 周波数 | A (CH1、振幅) | A の位相 (入力から) | B (CH2、振幅) | B の位相 (入力から) | B − A の位相差 |
| --- | --- | --- | --- | --- | --- |
| 30 Hz | 0.849 V | −31.9° | 0.528 V | +58.1° | 90.0° |
| 48.2 Hz (fc) | 0.707 V | −45.0° | 0.707 V | +45.0° | 90.0° |
| 50 Hz | 0.694 V | −46.0° | 0.720 V | +44.0° | 90.0° |
| 100 Hz | 0.434 V | −64.3° | 0.901 V | +25.7° | 90.0° |

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/graph/21-rc-phase-shifter.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図5 A と B の大きさは周波数で入れ替わるが、位相差は 90° のまま
x: 周波数 Hz log 10..500
y:
  - 振幅 V 0..1
  - 位相差 deg 0..120
lines:
  A (RC) V: 1/sqrt(1+(x/48.23)^2)
  B (CR) V: (x/48.23)/sqrt(1+(x/48.23)^2)
  B − A deg: 90+0*x
notes:
  - mark 48.23
  - mark 100
```

</details>

分かること:

- **RC と CR の出力の位相差は、周波数に依らず 90°。** B / A = jωCR で、比が純虚数だから。周波数で変わるのは大きさの比 ωCR だけ
- **fc では大きさもそろう** (どちらも 0.707 V)。XY 表示で円になるのは、大きさが等しく 90° ずれた 2 つの交流だけ
- 単相の誘導電動機は、主巻線と、コンデンサを直列に入れた補助巻線に、位相のずれた電流を流して回転磁界を作る。
  この題の B が補助巻線、A が主巻線の役。巻線はコイル (誘導性) なので、実物の位相差は 90° より小さく、
  コンデンサの値で 90° に近づける
- 4-9 の相順の検出は、三相の 2 相の間にコンデンサを入れ、ずれた電圧でランプの明るさの違いを作る。同じく C で位相を動かす使い方

## LTspice での確かめ

`sim/21-rc-phase-shifter.cir` で A (R1・C1) と B (C2・R2) に 1 V を入れ、30・48.2・50・100 Hz の AC 解析をした。位相差は V(B) / V(A) の角で読んだ。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 30 Hz: A / B / 位相差 | 0.849 / 0.528 V / 90.0° | 0.8491 / 0.5282 V / 90.00° | 合う |
| 48.2 Hz: A / B / 位相差 | 0.707 / 0.707 V / 90.0° | 0.7071 / 0.7071 V / 90.00° | 合う |
| 50 Hz: A / B / 位相差 | 0.694 / 0.720 V / 90.0° | 0.6942 / 0.7197 V / 90.00° | 合う |
| 100 Hz: A / B / 位相差 | 0.434 / 0.901 V / 90.0° | 0.4344 / 0.9007 V / 90.00° | 合う |
| W1 の電流 (100 Hz) | 0.55 mA | 0.546 mA | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の WaveForms リファレンスマニュアル (Wavegen・Scope の節。
機械からの取得を断るので URL は付けない)。

参考: [RC回路](https://ja.wikipedia.org/wiki/RC%E5%9B%9E%E8%B7%AF)、[単相誘導電動機](https://ja.wikipedia.org/wiki/%E5%8D%98%E7%9B%B8%E8%AA%98%E5%B0%8E%E9%9B%BB%E5%8B%95%E6%A9%9F)
