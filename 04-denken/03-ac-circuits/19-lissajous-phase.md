---
book: denken
chapter: 3
id: 3-19
title: 位相の進み遅れをリサジュー図形で
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 3-19 位相の進み遅れをリサジュー図形で

オシロの横軸を時間ではなく CH1 の電圧にすると (XY 表示)、同じ周波数の 2 つの正弦波は楕円を描く。
これをリサジュー図形という。**楕円の縦の切片 ÷ 縦の最大が、位相差 θ (シータ) の sin** になる。
RC の回路 (遅れ) と CR の回路 (進み) の出力を入力と組にして楕円を描き、θ を読む。
楕円は進みでも遅れでも同じ形になるので、**向きは時間軸の画面で見分ける**ことも確かめる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| x = A sin ωt (ω はオメガ)、y = B sin(ωt + θ) | XY 表示の横 (CH1) と縦 (CH2) |
| sin θ = y0 / B | y0 は x = 0 (楕円が縦軸を切る所) の y、B は y の最大 |
| RC の低域: θ = −tan⁻¹(ωCR)、大きさ 1 / √(1 + (ωCR)²) | C の電圧は入力より遅れる |
| CR の高域: θ = 90° − tan⁻¹(ωCR)、大きさ ωCR / √(1 + (ωCR)²) | R の電圧は入力より進む |

θ を +θ に変えても −θ に変えても、点 (x, y) の集まりは同じ楕円になる (t を π (パイ) − t に置き換えると移り合う)。
違うのは点の回る向きだけで、進みなら時計回り、遅れなら反時計回り。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/circuit/19-lissajous-phase.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 RC (遅れ) と CR (進み) を同じ入力につなぐ
style:
  standard: jis
  pitch: 1.2
parts:
  V1: sine 1,2 1,7 l=$\mathrm{W1}$
  M1: voltmeter 3,2 3,7 l=$\mathrm{CH1}$
  R1: resistor 5,2 5,4.5 1k
  C1: capacitor 5,4.5 5,7 100n
  M2: voltmeter 8,4.5 8,7 l=$\mathrm{CH2}$
  C2: capacitor 11,2 11,4.5 100n
  R2: resistor 11,4.5 11,7 1k
  M3: voltmeter 14,4.5 14,7 l=$\mathrm{CH2}$
  G1: ground 1,7
wires:
  - 1,2 -- 3,2 -- 5,2 -- 11,2
  - 5,4.5 -- 8,4.5
  - 11,4.5 -- 14,4.5
  - 1,7 -- 3,7 -- 5,7 -- 8,7 -- 11,7 -- 14,7
notes:
  - text 8,3.8 small: 1 回目 (遅れ)
  - text 14,3.8 small: 2 回目 (進み)
```

</details>

- W1 は 1 V の正弦波。CH1 は入力そのもの。CH2 は 1 回目に C1 の電圧 (RC の出力)、2 回目に R2 の電圧 (CR の出力) へ当て替える
- R1 = R2 = 1 kΩ (キロオーム)、C1 = C2 = 100 nF で、どちらも fc = 1 / (2πCR) = 1.59 kHz

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| R1・R2 | 抵抗 (1/4 W) | 1 kΩ |
| C1・C2 | フィルムコンデンサ | 100 nF |

W1 から 2 つの枝へ流れる電流は、合わせても最大 1.4 mA (計算値) で、この本の目安 10 mA (0-1) に収まる。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/breadboard/19-lissajous-phase.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  R1: resistor c5 c10 1k
  C1: capacitor/film d10 d15 100n
  C2: capacitor/film g5 g10 100n
  R2: resistor h10 h15 1k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, "1-", "2-", W1, "1+", "2+"]
  SC:
    type: device
    at: bottom
    label: Analog Discovery (2 回目の CH2)
    pins: ["2+"]
wires:
  - AD.GND -- -t1 black
  - AD.1- -- -t2 black
  - AD.2- -- -t3 black
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange [h10]
  - AD.2+ -- a10 blue
  - a15 -- -t15 black
  - e5 -- f5 yellow
  - j15 -- -b15 black
  - SC.2+ -- j10 green
  - -t29 -- -b29 black
```

</details>

- 5 列が入力 (W1 と 1+)。上の半分が RC (R1 → 10 列 → C1 → 15 列 → GND)、溝を渡った下の半分が CR (C2 → 10 列 → R2 → 15 列 → GND)
- 1 回目は 2+ を上の 10 列 (C1 の上)、2 回目は 2+ を抜いて下の 10 列 (R2 の上) に挿す。図ではブレッドボードの下に分けた箱で 2 回目を示した

## 計器の設定

計器は Analog Discovery 3 (AD3)。Scope に XY 表示があり、同じ画面のまま時間軸の表示にも戻せるため。

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、Amplitude 1 V。周波数は 500 Hz・1.59 kHz・5 kHz |
| Scope (XY) | View の XY を開き、X = CH1、Y = CH2。どちらも 500 mV/div、Offset 0 V |
| Scope (時間) | Time base 200 µs/div。トリガは CH1 の立ち上がり 0 V |
| Measure | CH2 の Maximum (B)。y0 は XY の画面で、楕円が縦軸を切る点を読む。比べのために CH1 に対する CH2 の Phase |

1.59 kHz で、1 回目 (RC) の XY の画面。2 回目 (CR) も同じ楕円になる。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/scope/19-lissajous-phase-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 1.59 kHz の XY — 縦の切片 0.50 V ÷ 縦の最大 0.707 V = sin 45°
view: xy
ch1: {wave: sine 1.5915kHz 1V, range: 500mV/div}
ch2: {wave: sine 1.5915kHz 0.707V phase -45deg, range: 500mV/div}
xy: ch1 ch2
```

</details>

500 Hz の 1 回目 (RC)。θ が小さいので楕円は細く、右上がりの線に近い。2 回目 (CR) は縦の最大が 0.300 V に縮み、縦に太い楕円になる。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/scope/19-lissajous-phase-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 500 Hz、RC の XY — 細い楕円 (θ = 17.4°)
view: xy
ch1: {wave: sine 500Hz 1V, range: 500mV/div}
ch2: {wave: sine 500Hz 0.954V phase -17.4deg, range: 500mV/div}
xy: ch1 ch2
```

</details>

進みか遅れかは、時間軸に戻して見分ける。1.59 kHz の 1 回目は、CH2 が CH1 より 78.5 µs (1 周期 628 µs の 1/8) 後に 0 V を上へ横切る (遅れ)。2 回目は 78.5 µs 前に横切る (進み)。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/scope/19-lissajous-phase-3.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図5 1.59 kHz、RC の時間軸 — CH2 は CH1 より 78.5 µs (45°) 遅れる
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1.5915kHz 1V, range: 500mV/div}
ch2: {wave: sine 1.5915kHz 0.707V phase -45deg, range: 500mV/div}
cursors: [0, 78.5us]
measure: [vmax, freq, phase]
```

</details>

### オシロスコープと信号発生器

CH1・CH2 とも GND 基準なので、汎用のオシロでも先端を当てるだけでよい。端子の読み替えは
[回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md) と
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)。

- 汎用のオシロの XY は、Horizontal (または Display) のメニューの XY (X-Y モード)。CH1 が横、CH2 が縦になる機種が多い。
  2 つの ch の V/div を同じにし、位置 (Position) を 0 にして、画面の中心が原点になるのを確かめてから読む
- W1 は FG の OUT (High-Z)、Sine、振幅 1 V。FG の出力の 50 Ω は CH1 (入力) の手前に入るので、CH1 に対する
  比と位相は変わらない
- アナログのオシロでは、楕円の上を光の点が回るのが見える。周波数を下げる (数 Hz) と、デジタルのオシロでも
  点の回る向きが目で追える

## 見るべき値

計算値 (R = 1 kΩ、C = 100 nF、W1 は振幅 1 V)。B は CH2 の振幅、y0 は楕円が縦軸を切る点。

| 周波数 | 回路 | 位相 θ | B (CH2 の最大) | y0 | y0 / B = sin θ |
| --- | --- | --- | --- | --- | --- |
| 500 Hz | RC (遅れ) | −17.4° | 0.954 V | 0.286 V | 0.300 |
| 500 Hz | CR (進み) | +72.6° | 0.300 V | 0.286 V | 0.954 |
| 1.59 kHz | RC (遅れ) | −45.0° | 0.707 V | 0.500 V | 0.707 |
| 1.59 kHz | CR (進み) | +45.0° | 0.707 V | 0.500 V | 0.707 |
| 5 kHz | RC (遅れ) | −72.3° | 0.303 V | 0.289 V | 0.953 |
| 5 kHz | CR (進み) | +17.7° | 0.953 V | 0.289 V | 0.303 |

分かること:

- **sin θ = y0 / B で位相差の大きさが読める。** 時間の差を周期で割るより、目盛から直接読みやすい。
  θ = 0 なら右上がりの直線、90° なら縦横の軸にそろった楕円 (B = A なら円)、180° なら右下がりの直線になる
- **楕円の形だけでは進みと遅れを区別できない。** 1.59 kHz の RC と CR は同じ楕円を描く。向きは、時間軸の
  画面 (どちらが先に 0 V を上へ横切るか) か、点の回る向き (進みは時計回り) で見分ける
- y0 は RC と CR で同じ値になる。どちらの回路も、出力の虚部 (入力と 90° ずれた成分) が ωCR / (1 + (ωCR)²) で等しいため
- 位相差の測り方は、時間差から求める方法と合わせて 7-11 で比べる。XY 表示は 2-12 のヒステリシスの B-H 曲線にも使う

## LTspice での確かめ

`sim/19-lissajous-phase.cir` で RC と CR の 2 つの枝に 1 V を入れ、500 Hz・1.59 kHz・5 kHz の AC 解析をした。
y0 は出力の虚部の大きさで読んだ。位相は `.meas` の符号が当てにならないので、大きさだけを比べ、符号は式から決めた。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 500 Hz の B (RC / CR) | 0.954 / 0.300 V | 0.954 / 0.300 V | 合う |
| 500 Hz の θ の大きさ (RC / CR) | 17.4° / 72.6° | 17.44° / 72.56° | 合う |
| 1.59 kHz の B・θ (両方) | 0.707 V・45.0° | 0.7071 V・45.00° | 合う |
| 5 kHz の B (RC / CR) | 0.303 / 0.953 V | 0.303 / 0.953 V | 合う |
| y0 (500 Hz / 1.59 kHz / 5 kHz) | 0.286 / 0.500 / 0.289 V | 0.2859 / 0.5000 / 0.2890 V (RC・CR とも) | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の WaveForms リファレンスマニュアル (Wavegen・Scope の節。
機械からの取得を断るので URL は付けない)。

参考: [リサージュ図形](https://ja.wikipedia.org/wiki/%E3%83%AA%E3%82%B5%E3%83%BC%E3%82%B8%E3%83%A5%E5%9B%B3%E5%BD%A2)
