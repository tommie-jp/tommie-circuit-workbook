---
book: denken
chapter: 2
id: 2-12
title: ヒステリシス — 鉄心の B-H 曲線を XY 表示で
tier: 200
source: 自作 (フェライトの材料の値は Fair-Rite の 43 材の資料)
board: BB
---

# 2-12 ヒステリシス — 鉄心の B-H 曲線を XY 表示で

鉄心の磁束密度 B は、磁界の強さ H に比例しない。H を増やすと B は頭打ちになり (**磁気飽和**)、H を 0 に戻しても
B が残り (**残留磁気** B_r)、B を 0 に戻すには逆向きの H (**保磁力** H_c) が要る。H を交流で振ると、行きと帰りで
違う道を通る輪 (**ヒステリシスループ**) を描き、その面積が 1 周ごとに熱になる**ヒステリシス損**になる。
フェライトのトロイダルコアに 2 つの巻線を巻き、一次の電流から H、二次の電圧を積分して B を作り、
AD3 の Scope の XY 表示で輪を描く。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| H = N₁ i / l_e | 一次の電流 i が作る磁界の強さ。l_e は鉄心の磁路の長さ |
| e₂ = N₂ S dB/dt | 二次の誘導起電力 (S は鉄心の断面積)。B の変化の速さに比例する |
| v_C = (1 / (R_i C_i)) ∫ e₂ dt = N₂ S B / (R_i C_i) | RC の積分回路の出力は B に比例する (ω (オメガ) R_i C_i ≫ 1 のとき) |
| H = N₁ v_R / (R_s l_e)、B = R_i C_i v_C / (N₂ S) | 横 (CH1 = R_s の電圧 v_R) と縦 (CH2 = v_C) を H と B に読み替える |
| W_h = ∮ H dB (1 周、体積 1 m³ あたり)、P_h = W_h V f | ループの面積が 1 周の損失。周波数 f と体積 V を掛けるとヒステリシス損 |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/02-electromagnetism/circuit/12-hysteresis-bh-curve.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 B-H 曲線を描く回路
style:
  standard: jis
  pitch: 1.2
parts:
  U1:
    type: device
    at: 1.5,5
    label: "BUF 0-4"
    pins: [OUT, GND]
    turn: mirror
  T1: transformer 8,5
  Rs: resistor 6,7 6,10 47 l=$\mathrm{R_s}$
  M1: voltmeter 4,7 4,10 l=$\mathrm{CH1}$
  Ri: resistor 11,4 14,4 10k l=$\mathrm{R_i}$
  Ci: capacitor 14,6 14,9 1u l=$\mathrm{C_i}$
  M2: voltmeter 16,6 16,9 l=$\mathrm{CH2}$
  G1: ground 6,10
  G2: ground 14,9
wires:
  - U1.OUT -| 5,5
  - 5,5 |- T1.A1
  - T1.A2 -| 6,7
  - 4,7 -- 6,7
  - 4,10 -- 6,10
  - U1.GND -| 3,10
  - 3,10 -- 4,10
  - T1.B1 -| 11,4
  - 14,4 -- 14,6 -- 16,6
  - 14,9 -- 16,9
  - T1.B2 -| 12,9
  - 12,9 -- 14,9
notes:
  - text 6.6,7.2 left small: FT-50-43 (100 回・100 回)
```

</details>

- U1 は 0-4 の OP アンプとプッシュプルのバッファ。入力に AD3 の W1 (Sine、500 Hz、振幅 2.5 V) を入れ、電源は AD3 の
  Supplies (±5 V)。一次の電流は最大 49 mA で、W1 の 10 mA を超えるのでバッファを通す
- T1 は FT-50-43 (外径 12.7 mm のフェライトのトロイダルコア) に一次 N₁ = 100 回、二次 N₂ = 100 回を巻いた物
- R_s = 47 Ω (オーム) が一次の電流を電圧にする。CH1 (R_s の両端) が H に比例する
- R_i = 10 kΩ と C_i = 1 µF (µ はマイクロ) が積分回路。CH2 (C_i の両端) が B に比例する
- CH1・CH2 とも GND 基準。U1 の GND は AD3 の GND と同じ

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/02-electromagnetism/breadboard/12-hysteresis-bh-curve.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  T1: transformer/toroid e17 e16 e10 e11 FT50-43 100t:100t
  Rs: resistor b12 b16 47
  Ri: resistor b4 b10 10k
  Ci: capacitor/film c1 c4 1u
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [2-, 2+, GND, 1-, 1+]
  BUF:
    type: device
    at: top
    label: 0-4 のバッファ
    pins: [OUT, GND]
wires:
  - a1 -- -t1 black
  - AD.2- -- -t3 black
  - AD.2+ -- a4 white
  - AD.GND -- -t7 black
  - a11 -- -t11 black
  - a12 -- -t12 black
  - AD.1- -- -t14 black
  - AD.1+ -- a16 blue
  - BUF.OUT -- a17 yellow
  - BUF.GND -- -t19 black
```

</details>

- T1 の 4 本のリードは、一次 (A1 が 17 列、A2 が 16 列) と二次 (B1 が 10 列、B2 が 11 列) を分けて挿す。
  巻き始めの向きをそろえないと縦が逆さになる (逆なら二次の 2 本を入れ替える)
- 16 列から R_s (12〜16 列) を通って 12 列が GND。CH1 (1+) は 16 列
- 10 列から R_i (4〜10 列)、4 列に C_i (1〜4 列) と CH2 (2+)。1 列が GND
- 0-4 のバッファは別のブレッドボード (0-4 の図2)。W1・V+・V− は 0-4 の図のとおりにつなぎ、OUT を 17 列へ

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| T1 | トロイダルコア | FT-50-43 (Fair-Rite 5943000301 相当。外径 12.7 mm・内径 7.15 mm・高さ 4.9 mm、l_e = 29.5 mm、S = 12.9 mm²) |
| — | 一次の巻線 | φ0.3 (φ はファイ) mm のポリウレタン線を 100 回 (内側で 2 層) |
| — | 二次の巻線 | φ0.2 mm のポリウレタン線を 100 回 (一次の上に重ねる。電流は 0.2 mA 以下) |
| Rs | 抵抗 (1/4 W) | 47 Ω (平均 30 mW) |
| Ri | 抵抗 (1/4 W) | 10 kΩ |
| Ci | フィルムコンデンサ | 1 µF (電解は使わない。極性と漏れ電流で積分がずれる) |
| U1 | 0-4 のバッファ | LM358 + 2SC1815・2SA1015。±5 V は AD3 の Supplies |

## 手順

1. 0-4 のバッファを組んで、出力が W1 と同じ振幅になることを確かめる。LM358 は +5 V の側で 3.5 V までしか振れないので、
   バッファの出力の山は 2.7 V ほどが上限 (目安)。CH1 の山が平らに切れたら W1 の振幅を下げる
2. 図2 のとおりにつなぎ、W1 を 500 Hz・振幅 2.5 V にする。Scope を XY 表示にして輪を描く
3. 振幅を 0.5 V・1 V・2.5 V と上げ、輪が細い楕円から、先が寝た S 字の輪に育つのを見る
4. 振幅 2.5 V で、輪の先 (CH1・CH2 の最大)、縦軸との交点 (CH1 = 0 の CH2)、横軸との交点 (CH2 = 0 の CH1) を読む
5. 周波数を 200 Hz にして、輪の形がほとんど変わらないのを見る (R_i C_i は 200 Hz でも 6.3 倍の余裕)

## 計器の設定

計器は Analog Discovery 3 (AD3)。W1 でバッファを動かし、Scope の 2 ch を XY 表示にして H と B を同時に描くため。

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V・V− = −5 V (0-4 のバッファ) |
| Wavegen | W1: Sine、500 Hz、Amplitude 2.5 V |
| Scope | CH1 = R_s (1 V/div)、CH2 = C_i (20 mV/div)。View → XY (横 C1・縦 C2)。Time base 2 ms/div (輪を 5 周ぶん重ねる) |

振幅 2.5 V のときの画面 (図3)。輪の先が横に寝るのが飽和、縦軸を切る所が残留磁気、横軸を切る所が保磁力。
図は電流を正弦とした形の目安で、実際は飽和の所で電流がとがる分だけ、輪の先が横に伸びる。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/02-electromagnetism/scope/12-hysteresis-bh-curve.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 XY 表示の B-H 曲線 (横 CH1 = H、縦 CH2 = B)
view: xy
ch1: {wave: sine 500Hz 2.3V, range: 1V/div}
ch2: {wave: "= 41.5mV * (1 - 2 / (exp(9.1 * sin(2 * pi * 500Hz * t - 0.1677)) + 1))", range: 20mV/div}
xy: ch1 ch2
```

</details>

### オシロスコープと信号発生器

汎用の計器への読み替えの全体は [回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md) と
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)。CH1・CH2 はどちらも GND 基準なので、回路はそのままでよい。

- 信号発生器は High-Z、Sine、500 Hz、振幅 2.5 V (5 Vpp) を 0-4 のバッファの入力へ。±5 V は 2 出力の安定化電源 (電流制限 100 mA)
- 2 本のプローブの先端を 16 列 (CH1) と 4 列 (CH2)、グランドクリップを GND。表示を XY モード (Display → XY など)
- CH2 は 41.5 mV と小さいので 10〜20 mV/div。8 bit でも 1 段 0.8 mV ほどで、輪の形は読める。
  帯域制限 (20 MHz) を入れると雑音が減る
- 縦と横の 0 の位置 (位置のつまみ) を画面の中央に合わせてから読む

## 見るべき値

計算値 (LTspice の Chan モデルで、43 材の値 H_c = 28.6 A/m・B_r = 0.22 T・飽和 0.35 T を当てた仮定。f = 500 Hz、
振幅 2.5 V。読み替えは H = 100 × v_R / (47 Ω × 29.5 mm) = 72.1 (A/m)/V、B = 10 ms × v_C / (100 × 12.9 mm²) = 7.75 T/V)。

| 読む所 | 画面の値 | 読み替え | 鉄心の値 (モデル) |
| --- | --- | --- | --- |
| 輪の先の横 (CH1 の最大) | 2.30 V (電流 49.0 mA) | H_m = 166 A/m | 166 A/m |
| 輪の先の縦 (CH2 の最大) | 41.5 mV | B_m = 0.322 T | 0.317 T |
| CH1 = 0 の所の CH2 | 26.5 mV | B_r = 0.205 T | 0.215 T |
| CH2 = 0 の所の CH1 | −0.385 V | H_c = 27.7 A/m | 28.3 A/m |
| 1 周の損失 | — | P_h = 6.3 mW | W_h = 33 J/m³ (体積 0.38 cm³、500 Hz) |

分かること:

- **B は H に比例しない。** H が 100 A/m を超えると B はほとんど増えず、輪の先が寝る (飽和)。フェライトは
  0.3〜0.4 T、変圧器の珪素鋼板は 1.5〜2 T で飽和する
- **H を 0 に戻しても B が 0.2 T 残る** (残留磁気)。永久磁石は、この B_r と H_c がずっと大きい材料
- **輪の面積が 1 周ごとの損失。** 周波数を 2 倍にすると、1 周の面積はほぼ同じなので損失は 2 倍
  (ヒステリシス損は f に比例し、B_m の約 1.6 乗に比例する。スタインメッツの実験式)。
  変圧器の鉄損 (8-2) の一部がこれで、残りはうず電流損 (2-13)
- 輪が細い材料 (H_c の小さい材料) ほど損失が少ない。変圧器やモータの鉄心には、輪の細い珪素鋼板や
  アモルファスを使う
- 読み替えの値 (0.322・0.205 T) が鉄心の値 (0.317・0.215 T) から数 % ずれるのは、積分回路の R_i C_i が
  有限 (500 Hz で ωR_iC_i = 31) で、積分が少し遅れるから。R_i C_i を大きくするとずれは減るが、CH2 が小さくなる

## LTspice での確かめ

`sim/12-hysteresis.cir` で過渡解析を行った。0-4 のバッファは理想の電圧源 (500 Hz、2.5 V)、鉄心は LTspice の
Chan モデル (43 材の表の値を当てた仮定)。Chan モデルは結合 (K) を書けないので、二次の電圧は一次の電圧を
N₂ / N₁ = 1 倍した電圧源で作った (巻線の抵抗・漏れ磁束は無視)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| CH1 の最大 (電流) | 2.30 V (49.0 mA) | 2.304 V (49.0 mA) | 合う |
| CH2 の最大 | 41.5 mV | 41.52 mV | 合う |
| CH1 = 0 の CH2 | 26.5 mV | 26.46 mV | 合う |
| CH2 = 0 の CH1 | −0.385 V | −0.3846 V | 合う |
| 鉄心の B_m・B_r・H_c | 0.317 T・0.215 T・28.3 A/m | 0.3171 T・0.2148 T・28.34 A/m | 合う |
| 鉄心で消える電力 | 6.3 mW | 6.26 mW | 合う |
| 図3 の形 | 正弦の電流と tanh の輪で描いた目安 | 実際の電流はとがる | 目安 |

</details>

## 出典

自作。43 材の初透磁率・B_r・H_c は Fair-Rite の
[43 材の資料](https://fair-rite.com/43-material-data-sheet/)、FT-50-43 の寸法と l_e・S は
[5943000301 の資料](https://fair-rite.com/product/toroids-5943000301/)。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen・Scope の節)。

参考: [ヒステリシス](https://ja.wikipedia.org/wiki/%E3%83%92%E3%82%B9%E3%83%86%E3%83%AA%E3%82%B7%E3%82%B9)、[磁気ヒステリシス](https://en.wikipedia.org/wiki/Magnetic_hysteresis)
