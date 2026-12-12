---
book: circuits
chapter: 2
id: 2-3
title: エミッタ接地増幅 (自己バイアス)
tier: 50
source: 自作
board: BB
reviewed: 2026-12-06
---

# 2-3 エミッタ接地増幅 (自己バイアス)

エミッタ接地 (2-1 で見た、エミッタを GND 側に置く形) で小さな交流の電圧を大きくする、
基本の 1 段アンプ。コレクタの抵抗でコレクタ電流の変化を電圧の変化に変え、
出力は**入力を反転して**大きく取り出す。10 mVpp の正弦波を入れ、
約 79 倍に増えて逆向きに出ることをオシロで確かめる。

増幅するには、信号が無いときにもトランジスタに適当な直流を流す。この直流の
電圧と電流の組を**動作点**と呼び、動作点を決めることをバイアスと呼ぶ。この回路は
`R1`・`R2` の分圧でベースの電圧を決め、エミッタに抵抗 `RE` を入れて、hFE の個体差が
あっても動作点が動かないようにする (自己バイアス)。コレクタ電流が増えようとすると
`RE` の電圧が上がってベース-エミッタ間の電圧が減り、電流が引き戻される。
2-8 ではこの形を分圧バイアスと呼び、別の方式と比べる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/02-transistors/circuit/03-common-emitter.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 自己バイアスのエミッタ接地増幅 (W1 で入れ、CH2 と CH1 で比べる)
parts:
  VCC: vcc 6,2 5V
  R1: resistor 6,2 6,4 20k
  R2: resistor 6,6 6,8 10k
  G2: ground 6,8
  RC: resistor 8,2 8,4 2.2k
  Q1: npn 8,5
  CIN: capacitor 6,6 4,6 1u
  W1: sine 2,6 2,8 l=$\mathrm{W1}$
  M2: voltmeter 4,6 4,8 l=$\mathrm{CH2}$
  G4: ground 4,8
  RE: resistor 8,7 8,9 1k
  G3: ground 8,9
  CE: ecap 10,7 10,9 100u
  COUT: capacitor 9,4 11,4 1u
  OUT: port 11,4
  M1: voltmeter 12,4 12,6 l=$\mathrm{CH1}$
  G5: ground 12,6
wires:
  - 6,2 -- 8,2
  - 2,6 -- 4,6
  - 2,8 -- 4,8
  - 11,4 -- 12,4
  - 6,5 -- Q1.B
  - 6,4 -- 6,6
  - 8,4 -- Q1.C
  - 8,4 -- 9,4
  - Q1.E -- 8,7
  - 8,7 -- 10,7
  - 8,9 -- 10,9
style:
  grid: on
  pitch: 1.2
```

</details>

入力は W1 から `CIN` へ入れ、CH2 で入力を、CH1 で出力を見る。`CE` (バイパスコンデンサ) は交流だけ
`RE` を迂回させて利得を最大にする。

9 V の電源でよく使う値 (R1 = 47 kΩ (キロオーム)) のまま電源を 5 V にすると、Vb が 0.9 V 弱まで下がって
Ve が 0.2 V 程度しか残らず、hFE のばらつきで動作点が大きく揺れる。
**R1 を 20 kΩ に下げた**。

- 分圧の開放電圧: 5 V × 10k/30k ≈ **1.67 V** (分圧の電流 167 µA (マイクロアンペア) は
  ベース電流よりずっと大きいので、この近似でよい)
- ベース電流 (hFE = 150 と仮定して約 6 µA) が分圧の等価内部抵抗 (20k ∥ 10k ≈ 6.7 kΩ) を流れる分だけ下がり、
  実際の Vb ≈ **1.63 V**
- Ve = Vb − 0.7 ≈ **0.93 V**、Ie = Ve / RE ≈ **0.93 mA**
- Vc = 5 − Ic×RC ≈ 5 − 0.93m×2.2k ≈ **2.95 V**、Vce ≈ **2.0 V** (活性領域。2-2 で見た)
- 電圧利得 (CE でバイパスあり): Av = −gm×RC。gm はベース-エミッタ間の電圧が 1 V 変わったときの
  コレクタ電流の変わり方 (相互コンダクタンス) で、gm = Ic / 26 mV (26 mV は 2-2 で見た熱電圧) ≈ 35.8 mA/V
  → Av ≈ −35.8m × 2.2k ≈ **−79 倍** (**反転**する。入力 10 mVpp → 出力
  約 790 mVpp、計算値)
- CE を外す (RE がそのまま利く) と Av ≈ −RC/RE = −2.2k/1k ≈ **−2.2 倍**
  まで下がる

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/02-transistors/breadboard/03-common-emitter.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 自己バイアスのエミッタ接地増幅 (W1 と CH2 を入力へ、CH1 を出力へ)
# 5V は AD の V+ から上の + レールへ、上の − レール = GND (下のレールは使わない)
board: half
parts:
  R1: resistor b3 b9 20k
  R2: resistor c9 c13 10k
  RC: resistor b15 b20 2.2k
  Q1: transistor e19(B) e20(C) e21(E) 2SC1815 cap=below
  CIN: capacitor/film d5 d9 1uF
  RE: resistor a21 -t21 1k cap=left
  CE: capacitor/electrolytic b21(+) b26(-) 100uF cap=above v=16V
  COUT: capacitor/film d20 d27 1uF
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, 2+, W1, 2-, 1+, 1-]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - AD.2+ -- a4 blue
  - e4 -- e5 blue
  - AD.W1 -- a5 yellow
  - AD.2- -- -t7 black
  - AD.1+ -- a27 orange
  - AD.1- -- -t28 black
  - +t3 -- a3 red
  - a13 -- -t13 black
  - e9 -- d19 orange [v-10]
  - +t15 -- a15 red
  - a26 -- -t26 black
```

</details>

5 V は WaveForms の Supplies で V+ を 5 V にし、上の + レールへ赤線で入れる。流れるのは 1 mA ほどで、V+ で足りる。

- **Q1 は上のブロック** (`e19` B・`e20` C・`e21` E)。溝をまたぐ線が要らない
- **ベース (列 9)**: `R1` の右端・`R2` の左端・`CIN` の右端が同じ列。橙の線 1 本 (`e9`–`d19`) で Q1 の B へ
- **コレクタ (列 20)**: `RC` の右端と `COUT` の左端が、Q1 の C と同じ列
- **エミッタ (列 21)**: `RE` と `CE` の + 側が同じ列
- **入力 (列 5)**: `CIN` の左端。W1 (黄) を `a5` に、CH2 の 2+ (青) は `a4` に挿して
  `e4`–`e5` で渡す
- **出力 (列 27)**: `COUT` の右端。CH1 の 1+ (橙) を `a27` に挿す
- AD の GND・2−・1− (黒) は上の − レールへ

## オシロで見る

W1 を 1 kHz・10 mVpp の正弦波にする。CH2 (入力) は 2 mV/div、CH1 (出力) は 200 mV/div
で並べる。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/02-transistors/scope/03-common-emitter.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 入力 (CH2、2 mV/div) と出力 (CH1、200 mV/div) — 約 79 倍で逆位相
time: 200us/div
trigger: ch2 rising 0V
ch1: {wave: sine 1kHz 790mVpp phase -180deg, range: 200mV/div}
ch2: {wave: sine 1kHz 10mVpp, range: 2mV/div}
measure: [vpp, freq, phase]
```

</details>

図3 の CH1 は約 790 mVpp で、CH2 (10 mVpp) の約 79 倍。CH2 の山で CH1 が谷になる (位相 180°、反転増幅)。10 mVpp は W1 には小さい設定で、
波形が細かく乱れて見えるときは平均 (Average) を使う。

## VNA で周波数特性を見る

50 Ω の VNA (LiteVNA64) で 50 kHz〜100 MHz の通り方 (S21) と入力 (S11) を見る話は、[おまけ: 2-3 エミッタ接地増幅を VNA で見る](03-common-emitter-vna/README.md) に分けた。CH1 の 50 Ω がコレクタの負荷になるので S21 は約 +10.6 dB (オシロの 79 倍よりずっと小さい) にとどまり、13 MHz で −3 dB になる (計算)。

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| R1 | 抵抗 (1/4 W) | 20 kΩ |
| R2 | 抵抗 (1/4 W) | 10 kΩ |
| RC | 抵抗 (1/4 W) | 2.2 kΩ |
| RE | 抵抗 (1/4 W) | 1 kΩ |
| CIN, COUT | フィルムコンデンサ | 1 µF |
| CE | 電解コンデンサ | 100 µF |
| Q1 | NPN トランジスタ | 2SC1815 |
| — | 電源 | Analog Discovery の V+ (5 V) |

## 見るべき値

直流の電圧 (ベース・エミッタ・コレクタ) は、W1 を止めてテスターの直流電圧レンジで GND を基準に測る。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| ベース電圧 | 約 1.6 〜 1.7 V | 分圧の計算どおり |
| エミッタ電圧 | 約 0.93 V | ベースより 0.6〜0.7 V 低い |
| コレクタ電圧 | 約 3.0 V | 動作点が VCC と GND の間の適当な位置にある |
| 入力 10 mVpp (1 kHz) のときの出力 (CH1) | 約 790 mVpp、入力と逆位相 (位相 180°) | 反転増幅、利得 約 79 倍 (計算値) |
| CE を外したときの出力 | 約 22 mVpp まで低下 | 利得が −RC/RE ≈ 2.2 倍まで落ちる |

## LTspice での確かめ

`sim/03-common-emitter.cir` で図1 の動作点と交流の利得を読んだ。Q1 は 2SC1815 の代用モデル (`09-rf/sim/agc.cir` と同じ IS・BF・VAF・IKF に、
f<sub>T</sub> を 45 MHz 前後 (C<sub>π</sub> ≈ 130 pF) にする容量と TF を足した。目安から作った仮定で、実測ではない)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| ベース電圧 | 約 1.63 V | 1.64 V | 合う |
| エミッタ電圧 | 約 0.93 V | 1.00 V | 近い (モデルの V<sub>BE</sub> が 0.64 V。本文は 0.7 V で見積もった) |
| コレクタ電圧 | 約 2.95 V | 2.80 V | 近い (I<sub>C</sub> が 1.0 mA でやや多い) |
| 電圧利得 (1 kHz、CE あり) | 約 −79 倍 | 78.5 倍 (37.9 dB)、反転 | 合う |
| CE を外した利得 | 約 −2.2 倍 | 2.1 倍 (6.6 dB) | 合う (10 mVpp なら約 21 mVpp) |

</details>

エミッタ・コレクタのずれ (0.07〜0.15 V) は 1 割以内で、本文の「約」の範囲に収まる。

## 出典

自作。

参考: [エミッタ接地回路 (Wikipedia)](https://ja.wikipedia.org/wiki/エミッタ接地回路)、[Common emitter (Wikipedia)](https://en.wikipedia.org/wiki/Common_emitter)
