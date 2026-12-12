---
book: denken
chapter: 2
id: 2-15
title: コンデンサの蓄えるエネルギー — 充電して LED を何秒光らせるか
tier: 200
source: 自作
board: BB
---

# 2-15 コンデンサの蓄えるエネルギー — 充電して LED を何秒光らせるか

電圧 V まで充電した容量 C のコンデンサは、**W = CV² / 2** のエネルギーを蓄える。4700 µF (µ はマイクロ) を
5 V まで充電すると 58.8 mJ で、赤の LED (2 mA で約 3.8 mW) なら 15 秒ほど光らせる量だ。
充電したコンデンサを LED と抵抗の直列で放電し、光っている時間を測る。放電の電流を AD3 で記録して、
エネルギーが LED・抵抗・コンデンサの残りにどう分かれたかを確かめる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| W = C V² / 2 = Q V / 2 | コンデンサが蓄えるエネルギー。Q = CV は電荷 |
| W = ∫ v i dt | 放電で各部品が受け取るエネルギー。電圧 × 電流を時間で積む |
| W_C(始め) = W_LED + W_R + W_C(残り) | エネルギーの保存。LED は 1.8 V あたりで止まるので、C に少し残る |
| t ≈ C R ln (I0 / I) | LED の電圧を一定と見たときの、電流が I0 から I に落ちるまでの時間 (R は直列の抵抗) |
| W_R1 = C V² / 2 | 抵抗を通して 0 V から充電すると、蓄えたのと同じだけ抵抗で熱になる |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/02-electromagnetism/circuit/15-capacitor-energy-led.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 充電 (S1 を上) と LED での放電 (S1 を下)
style:
  standard: jis
  pitch: 1.2
parts:
  VCC: vcc 2,2 5V
  R1: resistor 2,3 2,5 220 l=$\mathrm{R_1}$
  S1: spdt 5,6 mirror
  C1: ecap 8,6 8,9 4700u
  D1: led 3,7 3,9
  R2: resistor 3,9 3,11 1k l=$\mathrm{R_2}$
  M1: voltmeter 11.5,6 11.5,9 l=$\mathrm{CH1}$
  M2: voltmeter 1,9 1,11 l=$\mathrm{CH2}$
  G1: ground 3,11
  G2: ground 8,9
wires:
  - 2,2 -- 2,3
  - 2,5 |- S1.1
  - S1.2 -| 3,7
  - S1.in -- 8,6 -- 11.5,6
  - 8,9 -- 11.5,9
  - 3,9 -- 1,9
  - 1,11 -- 3,11
```

</details>

- VCC は AD3 の Supplies の V+ (5 V)。S1 を上にすると R1 = 220 Ω (オーム) を通して C1 を充電する (最大 22.7 mA、
  時定数 1.03 s。6 秒で 99.7 %)
- S1 を下にすると、C1 が赤の LED (D1) と R2 = 1 kΩ を通して放電する
- CH1 (1+) が C1 の電圧、CH2 (2+) が R2 の電圧。電流は CH2 / 1 kΩ、LED の電圧は CH1 − CH2。1−・2− は GND
- C1 を 2200 µF に替えて比べる

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/02-electromagnetism/breadboard/15-capacitor-energy-led.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  R1: resistor e12 e17 220
  S1: slide-switch b10(2) b11(C) b12(1)
  D1: led/5mm e10 e9 red
  R2: resistor d4 d9 1k
  C1: capacitor/electrolytic h11(+) h14(-) 4700u
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 2+, 1+, 1-, 2-, V+]
wires:
  - AD.GND -- -t3 black
  - a4 -- -t4 black
  - AD.2+ -- a9 white
  - AD.1+ -- a11 blue
  - AD.1- -- -t13 black
  - AD.2- -- -t15 black
  - a17 -- +t17 red
  - AD.V+ -- +t20 red
  - e11 -- f11 orange
  - j14 -- -b14 black
  - -t29 -- -b29 black
```

</details>

- 上の + レールが AD3 の V+ (5 V)、上の − レールが GND。下の − レールは右端の黒い線で上の − レールとつなぐ
- R1 は 12〜17 列 (17 列から + レール)。S1 はスライドスイッチで、1 が 12 列、C (共通) が 11 列、2 が 10 列
- 11 列から下半分の 11 列へオレンジの線を渡し、C1 (+ が 11 列、− が 14 列) を挿す。14 列から下の − レール
- LED は 10 列 (アノード) と 9 列 (カソード)。R2 は 4〜9 列で、4 列から GND
- CH1 (1+) は 11 列、CH2 (2+) は 9 列

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| C1 | 電解コンデンサ | 4700 µF・耐圧 10 V (E6)。比べる用に 2200 µF・10 V |
| R1 | 抵抗 (1/4 W) | 220 Ω (充電の最初に 0.11 W) |
| R2 | 抵抗 (1/4 W) | 1 kΩ |
| D1 | LED | 赤、φ5 (φ はファイ) mm。2 mA で 1.9 V 前後 (目安) |
| S1 | スライドスイッチ | 1 回路 2 接点 (ブレッドボードに挿せる 2.54 mm ピッチの物) |
| — | 電源 | 5 V (AD3 の Supplies の V+) |

## 手順

1. S1 を上にして 10 秒待つ (C1 が 5 V になる)。CH1 が 5.00 V になったことを確かめる
2. Scope を Single で待たせ、S1 を下に切り替える。LED が光り、だんだん暗くなる
3. 部屋を暗くして、LED が見えなくなるまでの時間をストップウォッチで測る
4. 記録から、CH2 が 1 V (1 mA) と 0.1 V (0.1 mA) になる時刻をカーソルで読む
5. Math で (CH1 − CH2) × CH2 / 1 kΩ (LED の電力) を作り、時間で積む (Measure の積分か、CSV に書き出して足す)
6. C1 を 2200 µF に替えて 1〜4 をくり返す

## 計器の設定

計器は Analog Discovery 3 (AD3)。Supplies で充電の 5 V を出し、Scope の 2 ch で C の電圧と放電の電流を 20 秒記録するため。

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V |
| Scope | CH1 = C1 (1 V/div)、CH2 = R2 (1 V/div)、Offset はどちらも 3 V 下げる。Time base 2 s/div、Position 9 s (左から 0.5 目盛にトリガ) |
| Trigger | CH2 の立ち上がり、1 V、Single |
| Math | (C1 − C2) × C2 / 1000 (LED の電力、W) |

4700 µF の放電 (図3)。電流は 3.06 mA から落ち、5.44 s で 1 mA、18.4 s で 0.1 mA になる。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/02-electromagnetism/scope/15-capacitor-energy-led.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 放電 — C の電圧 (CH1) と R2 の電圧 = 電流 × 1 kΩ (CH2)
time: 2s/div
trigger: ch2 rising 1V at -4.5div
ch1: {wave: "= 5V + step(t) * (1.615V + 2.921V * exp(-t / 4.642s) + 0.464V * exp(-t / 20.03s) - 5V)", range: 1V/div, position: -3div}
ch2: {wave: "= step(t) * (2.963V * exp(-t / 4.663s) + 0.0996V * exp(-t / 21.30s))", range: 1V/div, position: -3div}
cursors: [5.44s, 18.39s]
measure: [vmax, vmin]
```

</details>

### オシロスコープと信号発生器

汎用の計器への読み替えの全体は [回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md) と
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)。信号発生器は使わない。CH1・CH2 は GND 基準なので回路はそのままでよい。

- V+ は安定化電源の 5 V (電流制限 50 mA)。USB の 5 V や単 3 電池 3 本 (4.5 V) でもよく、そのときは W が (4.5 / 5)² 倍になる
- 2 s/div は多くの機種で Roll 表示になる。Single で止まらない機種は Roll のまま 20 秒見て Stop を押す
- 電力の積分の無い機種は、カーソルで 1 秒ごとに CH1・CH2 を読み、表計算で (CH1 − CH2) × CH2 / 1 kΩ を足す

## 見るべき値

計算値 (LTspice。LED は赤の LED のモデル (仮定)、C1 の漏れ電流と ESR は無視)。

| 量 | 4700 µF | 2200 µF |
| --- | --- | --- |
| 蓄えたエネルギー C V² / 2 (5 V) | 58.8 mJ | 27.5 mJ |
| 放電の始めの電流 | 3.06 mA (LED 1.94 V) | 3.06 mA |
| 1 mA になる時刻 (明るく光るのはここまで) | 5.44 s | 2.55 s |
| 0.1 mA になる時刻 (暗い部屋でかすかに見えるのはここまで) | 18.4 s | 8.61 s |
| 0.1 mA の所の C1 の電圧 | 1.86 V | 1.86 V |

4700 µF のエネルギーの行き先 (0〜60 s):

| 行き先 | エネルギー | 割合 |
| --- | --- | --- |
| LED | 29.6 mJ | 50 % |
| R2 (1 kΩ) | 22.8 mJ | 39 % |
| C1 に残る (60 s で 1.64 V) | 6.3 mJ | 11 % |
| 合計 | 58.7 mJ | 100 % |

分かること:

- **光る時間は C に比例する** (5.44 s と 2.55 s の比 2.13 は 4700 / 2200 = 2.14)。V を 2 倍にすると W は 4 倍だが、
  LED の電圧 1.8 V より上の分しか使えないので、時間は 4 倍より長くなる
- **蓄えたエネルギーの半分ほどしか LED に行かない。** 電流を決める R2 が 4 割を熱にし、1.8 V より下の 1 割余りは
  LED を光らせられずに C に残る
- 概算「58.8 mJ ÷ 3.8 mW = 15 秒」は、かすかに見える時間 (18 s) とおおむね合う。電流が下がるほど LED の電力も
  下がるので、時間は電流で決めて数える
- **充電でも同じだけ熱が出る。** 0 V から R1 を通して充電すると、R1 で 58.8 mJ (蓄えた量と同じ) が熱になる
  (R1 の値によらない)。充電したコンデンサどうしをつなぐと半分が消える話 (5-8) も同じ理由
- 電気二重層コンデンサ (1 F・5.5 V) なら W = 12.5 J で、同じ回路で LED を 1 時間近く光らせる (目安)。
  カメラのストロボは、数百 V に充電した数百 µF を一瞬で放電する

## LTspice での確かめ

`sim/15-capacitor-energy.cir` で過渡解析を行った (C1 を 5 V から放電。4700 µF と 2200 µF、
充電の回路も並べた)。LED のモデル (IS = 3 × 10⁻²⁰ A、N = 1.9、RS = 5 Ω) は赤の LED を当てた仮定。
図3 の波形は、この放電の式 (下の算術) を指数 2 つの和に当てはめて描いた。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 始めの電流 | 3.06 mA | 3.059 mA | 合う |
| 1 mA・0.1 mA の時刻 (4700 µF) | 5.44 s・18.4 s | 5.438 s・18.39 s | 合う |
| 1 mA・0.1 mA の時刻 (2200 µF) | 2.55 s・8.61 s | 2.545 s・8.610 s | 合う |
| 0.1 mA の所の C1 の電圧 | 1.86 V | 1.857 V | 合う |
| LED・R2 のエネルギー (0〜60 s) | 29.6 mJ・22.8 mJ | 29.64 mJ・22.82 mJ | 合う |
| 60 s の C1 の電圧 | 1.64 V | 1.635 V | 合う |
| R1 で消える充電の熱 | 58.8 mJ | 58.76 mJ | 合う |
| 時刻の式 t = C (R ln (I0 / I) + nV_T (1/I − 1/I0)) (算術、R = 1005 Ω、nV_T = 49.1 mV) | 5.44 s・18.4 s | 5.44 s・18.39 s | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Supplies・Scope の節)。

参考: [コンデンサ](https://ja.wikipedia.org/wiki/コンデンサ)、[静電エネルギー](https://ja.wikipedia.org/wiki/%E9%9D%99%E9%9B%BB%E3%82%A8%E3%83%8D%E3%83%AB%E3%82%AE%E3%83%BC)
