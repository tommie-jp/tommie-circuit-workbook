---
book: denken
chapter: 8
id: 8-11
title: 計器用変成器の比誤差 — 負担を変える
tier: 200
source: 自作
board: BB
---

# 8-11 計器用変成器の比誤差 — 負担を変える

計器用変成器 (変流器 CT・変圧器 VT) の 2 次につなぐ計器と線をまとめて**負担**という。負担が大きいほど、
2 次の値が公称の変成比からずれる (**比誤差**) し、位相もずれる (**位相角**)。7-7 で作った CT のモデル
(フェライトのリング、1 次 5 回・2 次 100 回、変流比 1:20) の 2 次の抵抗 R_B を 10 Ω (オーム) から 220 Ω まで替えて、
比誤差と位相角を測る。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| ε (イプシロン) = (K_n I2 − I1) / I1 × 100 % | 比誤差。K_n は公称の変流比 (ここでは 20) |
| I2 = (I1 / K_n) × jX_m / (R_B + jX_m) | 1 次の電流のうち、励磁リアクタンス X_m (2 次から見た値) と R_B に分かれて R_B へ流れる分 |
| \|I2\| K_n / I1 = X_m / √(R_B² + X_m²) | だから比誤差は負 (2 次が少なく出る)。R_B ≪ X_m なら ε ≒ −R_B² / (2X_m²) |
| β (ベータ) = arctan(R_B / X_m) | 位相角。I2 が I1 より進む角 |
| 負担 (VA) = I2² × R_B | 負担の大きさ。定格の負担を超えると、決められた確度の階級に入らない |

X_m は 2 次の巻線のリアクタンス: A<sub>L</sub> 350 nH/回² (FT37-43 の目安) なら 100 回で 3.5 mH、10 kHz で X_m = 220 Ω。
7-7 は A<sub>L</sub> を 420 nH/回² と置いた (L₂ = 4.2 mH)。誤差は X_m で決まるので、7-7 の Impedance で測った L₂ から
X_m を出し直して使う。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/circuit/11-ct-ratio-error.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 CT の負担 R_B を変える (7-7 の S1 を外した形)
parts:
  V1: sine 1,2 1,6 5 l=$\mathrm{W1}$
  RLN: resistor 1,2 4,2 510 l=$\mathrm{R_{line}}$ i=I1
  T1: transformer 6,4
  RS: resistor 3,6 5,6 10 l=$\mathrm{R_S}$
  RB: resistor 11,2 11,6 10 l=$\mathrm{R_B}$ i=I2
  G1: ground 1,6
  G2: ground 8,6
wires:
  - 4,2 -| T1.A1
  - T1.A2 |- 5,6
  - 1,6 -- 3,6
  - T1.B1 -| 9,2
  - 9,2 -- 11,2
  - T1.B2 -| 8,6
  - 8,6 -- 11,6
notes:
  - text 2,5 blue: CH1 (RS の電圧)
  - text 9.5,3.7 blue: CH2
  - text 11.3,4.6 left small: 10・47・100・220 Ω
style:
  standard: jis
```

</details>

- 7-7 と同じ CT のモデル。W1 (10 kHz、振幅 5 V) から R_line (510 Ω) を通して 1 次に 9.6 mA を流す (1 次から見ると電流源)
- 7-7 の S1 を外し、R_B を 2 次に直につなぐ。R_B を 10・47・100・220 Ω と挿し替える
- CH1 は R_S (10 Ω) の電圧 (I1 × 10 Ω)、CH2 は R_B の電圧 (I2 × R_B)。どちらも GND 基準
- 2 次を開いてはいけないのは 7-7 のとおり。R_B は抜く前に次の抵抗を並べて挿してから抜く (2 次を開かない)

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| T1 | 7-7 の CT (FT37-43 に 2 次 100 回、1 次は 5 回通す) | 変流比 1:20。L₂ は 7-7 の Impedance の測定値を使う |
| R_line・R_S | 抵抗 | 510 Ω・10 Ω (7-7 のまま) |
| R_B | 抵抗 (負担) | 10・47・100・220 Ω |
| — | 電源 | 使わない (AD3 の Wavegen だけ。9.6 mA) |

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/breadboard/11-ct-ratio-error.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 7-7 の配線から S1 を外し R_B を直につなぐ
board: half
parts:
  RLN: resistor e3 e7 510
  T1: transformer c10 c13 f10 f13 5to100
  RS: resistor d13 d18 10
  RB: resistor h10 h19 10
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: ["2+", GND, W1, "1+", "1-", "2-"]
wires:
  - AD.GND -- -t2 black
  - AD.W1 -- a3 yellow
  - b7 -- b10 yellow
  - AD.1+ -- a13 orange
  - AD.1- -- -t14 black
  - a18 -- -t18 black
  - AD.2+ -- j10 blue [h-103, v323, h190]
  - AD.2- -- -b22 black
  - j13 -- -b13 black
  - j19 -- -b19 black
  - -t29 -- -b29 black
```

</details>

- 7-7 の配線から S1 (h10–h14) と R_B (i14–i19) を抜き、R_B を h10–h19 に挿す。19 列は j19 から下の − レールへ (7-7 のまま)
- R_B を替えるときは、次の抵抗を i10–i19 に挿してから h 行の抵抗を抜く (一瞬 2 本の並列になるが、2 次は開かない)
- CH1 (1+) は 13 列 (R_S の上)、CH2 (2+) は j10 (R_B の上)。1−・2− は − レール

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、10 kHz、Amplitude 5 V |
| Scope | CH1 = R_S の電圧 (25 mV/div)、CH2 = R_B の電圧。50 µs/div (マイクロ秒)。Average を 16 回 |
| Measure | CH1・CH2 の Amplitude と、CH1 に対する CH2 の Phase |

R_B = 10 Ω では CH2 は 4.8 mV しかなく、位相もほとんど進まない。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/scope/11-ct-ratio-error-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 R_B 10 Ω — I2 × R_B (CH2、2 mV/div) は 4.80 mV、2.6° 進む
time: 50us/div
trigger: ch1 rising 0V
ch1: {wave: sine 10kHz 96.1mV, range: 25mV/div}
ch2: {wave: sine 10kHz 4.80mV phase 2.6deg, range: 2mV/div}
measure: [vmax, phase]
```

</details>

R_B = 220 Ω (X_m と同じくらい) では I2 が 3 割減り、位相は 45° 進む。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/scope/11-ct-ratio-error-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 R_B 220 Ω — CH2 は 74.7 mV (I2 は 0.340 mA)、45° 進む
time: 50us/div
trigger: ch1 rising 0V
ch1: {wave: sine 10kHz 96.1mV, range: 25mV/div}
ch2: {wave: sine 10kHz 74.7mV phase 45deg, range: 25mV/div}
measure: [vmax, phase]
```

</details>

### オシロスコープと信号発生器

7-7 と同じく 1− と 2− は GND なので、汎用のオシロでもそのまま測れる。FG の設定と 50 Ω の影響は 7-7 の同じ節
(FG の 50 Ω で I1 は 0.91 倍になるが、比誤差は I2 と I1 の比なので変わらない)。
読み替えの全体は[回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md) と
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)。

- 比誤差は 2 本の振幅の比で出るので、2 本を同じ Average の回数で読む。8 bit のオシロでは 2 mV/div の 1 段が約 0.06 mV で、10 Ω の 4.8 mV は 80 段ほど。
  0.1 % の誤差は読めない。読めるのは 47 Ω から上

## 見るべき値

LTspice の計算値 (A<sub>L</sub> 350 nH/回²、結合 k = 0.9999 の仮定)。I1 = CH1 ÷ 10 Ω、I2 = CH2 ÷ R_B (いずれも振幅)。

| R_B | CH2 (振幅) | I2 | K_n I2 (= 20 I2) | 比誤差 ε | 位相角 β |
| --- | --- | --- | --- | --- | --- |
| 10 Ω | 4.80 mV | 0.480 mA | 9.60 mA | −0.11 % | 2.6° |
| 47 Ω | 22.1 mV | 0.470 mA | 9.40 mA | −2.2 % | 12.1° |
| 100 Ω | 43.7 mV | 0.437 mA | 8.75 mA | −9.0 % | 24.4° |
| 220 Ω | 74.7 mV | 0.340 mA | 6.79 mA | −29 % | 45.0° |

I1 はどの R_B でも 9.61 mA (CH1 = 96.1 mV)。R_line が電流を決めているので、負担を変えても 1 次は変わらない。

分かること:

- **負担が大きいほど 2 次の電流が減り、比誤差は負に大きくなる。** 1 次の電流 (アンペアターン) のうち、2 次を回る分と
  鉄心を磁化する分 (励磁電流) の分け方が、R_B と X_m の比で決まるから。R_B が X_m の 1/20 (10 Ω) なら誤差は 0.1 %、
  X_m と同じ (220 Ω) なら 3 割
- 位相角は R_B / X_m に比例して大きくなる。電力量計のように電圧と電流の掛け算で測る計器では、位相角も誤差になる
- 実物の CT は鉄心の X_m が負担の数百倍あり、定格の負担 (たとえば 5 VA) の範囲で比誤差を ±0.5 % などの階級に収める。
  2 次の線を長く細くすると、線の抵抗も負担に入る
- VT (計器用変圧器) は逆で、負担の**電流が大きいほど** (負担のインピーダンスが小さいほど) 巻線の電圧降下で 2 次が下がる。
  8-5 の 10 kΩ:8 Ω のトランスを VT に見立てると、8 Ω をつないだときの −9.3 % がそれに当たる。
  CT は 2 次を短絡に近く、VT は開放に近く使うと誤差が小さい

## LTspice での確かめ

`sim/11-ct-ratio-error.cir` で 10 kHz の AC 解析。1 次 5 回 (8.75 µH)・2 次 100 回 (3.5 mH) を k = 0.9999 で結合し、
R_B を 4 通りに替えて回した。比誤差と位相角は、I1・I2 の実部と虚部から計算した。A<sub>L</sub> は目安で、実物の測定値ではない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| I1 | 9.61 mA | 9.610〜9.615 mA | 合う |
| R_B 10 Ω の I2 / ε / β | 0.480 mA / −0.11 % / 2.6° | 0.4802 mA / −0.11 % / 2.60° | 合う |
| R_B 47 Ω | 0.470 mA / −2.2 % / 12.1° | 0.4700 mA / −2.22 % / 12.06° | 合う |
| R_B 100 Ω | 0.437 mA / −9.0 % / 24.4° | 0.4374 mA / −8.98 % / 24.43° | 合う |
| R_B 220 Ω | 0.340 mA / −29 % / 45.0° | 0.3397 mA / −29.3 % / 44.95° | 合う |

</details>

式 X_m / √(R_B² + X_m²) (X_m = 220 Ω) の値 (−0.10・−2.21・−8.97・−29.3 %) とも合う。

## 出典

自作。

参考: [計器用変成器 (Wikipedia)](https://ja.wikipedia.org/wiki/計器用変成器)、[Current transformer (Wikipedia)](https://en.wikipedia.org/wiki/Current_transformer)、
[Instrument transformer (Wikipedia)](https://en.wikipedia.org/wiki/Instrument_transformer)
