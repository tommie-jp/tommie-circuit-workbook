---
book: circuits
chapter: 9
id: 9-26
title: 送信のファイナルを並列にする — エミッタバラスト抵抗で電流をそろえる (2N3866)
tier: 200
source: 自作
board: PF
---

# 9-26 送信のファイナルを並列にする — エミッタバラスト抵抗で電流をそろえる (2N3866)

> **どれもシミュレーション (LTspice) で出した値で、実機では測っていない。** 2N3866 のモデルは hFE 80・f<sub>T</sub> 500 MHz・C<sub>ob</sub> 3.5 pF
> の目安から作った仮定で、実物の hFE のばらつきで動作点は変わる。

QRP の送信機で、1 石では足りない出力を**トランジスタを 2 石並列**にして稼ぐことがある。並列にするときの決まりが
**エミッタバラスト抵抗** — 各石のエミッタに小さな抵抗 (ここでは 22 Ω (オーム)) を 1 本ずつ入れて、**電流が 1 石に片寄らない**ようにする。
この題では、無線の自作で定番の 2N3866 (TO-39 の金属缶、小電力の送信用) を 2 石並列にした A 級の増幅段を 3.5 MHz で動かし、
各石の電流が等しく分かれること、片方を温めても片寄らないことを確かめる。

- **なぜ片寄るか**: 2 石のベースを共通にすると、ベース-エミッタ間の電圧 V<sub>BE</sub> が同じになる。ところが同じ V<sub>BE</sub> で流れる
  電流は石ごとに違い (2-2 で見た指数の曲線が個体で少しずれる)、しかも**温度が 1 °C 上がると V<sub>BE</sub> は約 2 mV 下がる**。
  電流の多い石は熱くなり、熱くなるとさらに電流が増える — **熱暴走** (thermal runaway) で、1 石に電流が集まって壊れる
- **バラストの働き**: エミッタに 22 Ω を入れると、電流が増えた石はその 22 Ω の電圧が上がって V<sub>BE</sub> が減り、電流が戻る
  (2-3 の `RE` と同じ負帰還)。ベースの 10 Ω は寄生発振を止める**ベースストッパ**で、並列のときの定番
- **どれくらい効くか**: 片方の石を 18 °C 温める (V<sub>BE</sub> が約 36 mV ずれる) と、バラストなしでは電流が 2 倍以上片寄るが、
  22 Ω があれば 6 % しか動かない (LTspice。下の表)

**3.5 MHz で組む理由**: アマチュア無線の 80 m バンドで、AD3 のオシロ (帯域 9 MHz) で波形がそのまま見え、
ユニバーサル基板の範囲 (10 MHz 以下) に入る。ブレッドボードの範囲 (3 MHz 以下) を超えるので、**ユニバーサル基板に組む**。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/circuit/26-parallel-final-ballast.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 2N3866 を 2 石並列にした A 級の増幅段 (各エミッタにバラスト 22 Ω)
parts:
  VCC: vcc 12,1 5V
  R1: resistor 7,1 7,4 680
  R2: resistor 7,11 7,14 220
  G1: ground 7,14
  CIN: capacitor 5,6 7,6 100n
  W1: sine 2,6 2,8 l=$\mathrm{W1}$
  M2: voltmeter 4,6 4,8 l=$\mathrm{CH2}$
  G2: ground 4,8
  RB1: resistor 7,4 9,4 10
  Q1: npn 10,4 2N3866
  RE1: resistor 10,6 10,8 22
  G3: ground 10,8
  RB2: resistor 7,11 9,11 10
  Q2: npn 10,11 2N3866
  RE2: resistor 10,13 10,15 22
  G4: ground 10,15
  L1: inductor 12,1 12,3 100u
  COUT: capacitor 12,6 14,6 100n
  RL: resistor 14,6 14,8 51
  G5: ground 14,8
  M1: voltmeter 16,6 16,8 l=$\mathrm{CH1}$
  G6: ground 16,8
wires:
  - 7,1 -- 12,1
  - 2,6 -- 4,6
  - 2,8 -- 4,8
  - 4,6 -- 5,6
  - 7,4 -- 7,11
  - 9,4 -- Q1.B
  - 9,11 -- Q2.B
  - 10,3 -- Q1.C
  - 10,3 -- 12,3
  - 12,3 -- 12,6
  - 12,6 -- 12,10
  - 12,10 -- 10,10
  - 10,10 -- Q2.C
  - Q1.E -- 10,6
  - Q2.E -- 10,13
  - 14,6 -- 16,6
style:
  grid: on
  pitch: 1.2
```

</details>

- `R1`・`R2` の分圧がベースを約 1.14 V に置き、各石のエミッタは約 0.44 V、**エミッタ電流は 1 石あたり約 20 mA** (0.44 V / 22 Ω)。
  2 石で 40 mA の A 級
- `RB1`・`RB2` (10 Ω) はベースストッパ。並列にした石どうしが UHF で寄生発振するのを止める
- コレクタは 2 石を直結し、`L1` (100 µH (マイクロヘンリー)、3.5 MHz で 2.2 kΩ) で電源から直流だけを流す。`COUT` を通して負荷 `RL` (51 Ω) へ。
  50 Ω の負荷を抵抗で置き換えたもので、実際の送信機ではここがローパスフィルタとアンテナになる
- 利得: 各石のエミッタから見た抵抗は 22 Ω + re (26 mV / 20 mA ≈ 1.3 Ω) ≈ 23 Ω。2 石並列なので 11.7 Ω、
  負荷 51 Ω との比で **約 4.4 倍 (12.8 dB)**、反転。0.5 Vpp の入力で約 2.1 Vpp の出力 (51 Ω に約 11 mW、+10 dBm)
- 頭打ち: コレクタ電流 40 mA が 0 まで振れる範囲は 40 mA × 51 Ω ≈ 2 V<sub>p</sub> (4 Vpp、+16 dBm) まで。入力 1 Vpp が目安

## 実体配線図

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/perfboard/26-parallel-final-ballast.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 5x7cm
  h: 1.6mm
  material: FR-4
  slots: on
title: 図2 ユニバーサル基板に組む (部品面。ジャンパ 2 本)
parts:
  Q1: transistor h7 g6 f7 2N3866
  Q2: transistor h14 g13 f14 2N3866
  L1: inductor a11 e11 100u
  R1: resistor a4 d4 680
  R2: resistor m8 p8 220
  RB1: resistor g3 g5 10
  RB2: resistor g10 g12 10
  RE1: resistor i7 l7 22
  RE2: resistor i14 l14 22
  CIN: capacitor r11 t11 100n
  COUT: capacitor f18 h18 100n
  RL: resistor i16 i18 51
  PSU:
    type: device
    at: -c1
    label: AD3 (Supplies 5V)
    pins: GND V+
  AD:
    type: device
    at: z11
    label: AD3 (W1・CH2)
    pins: W1 2+ 2-
  AD1:
    type: device
    at: z17
    label: AD3 (CH1)
    pins: 1- 1+
wires:
  - PSU.V+ -- a2 red
  - a2 -- a4 red
  - a4 -- a11 red
  - PSU.GND -- a1 black
  - a1 -- y1 black
  - y1 -- y9 black
  - y9 -- l9 black
  - d4 -- r4
  - f7 -- e7
  - e7 -- e11
  - e11 -- e14
  - e14 -- f14
  - e14 -- e18
  - e18 -- f18
  - g5 -- g6
  - g3 -- r3
  - g12 -- g13
  - g10 -- r10
  - h7 -- i7
  - h14 -- i14
  - l7 -- l8 black
  - l8 -- l9 black
  - l9 -- l14 black
  - l14 -- l16 black
  - i16 -- l16 black
  - l8 -- m8 black
  - p8 -- r8
  - r3 -- r4
  - r4 -- r8
  - r8 -- r10
  - r10 -- r11
  - h18 -- i18
  - AD1.1+ -- i18
  - AD1.1- -- y17 black
  - y17 -- y14 black
  - y14 -- l14 black
  - AD.W1 -- t11
  - AD.2+ -- u12
  - u12 -- u11
  - u11 -- t11
  - AD.2- -- y13 black
  - y13 -- y14 black
```

</details>

- **TO-39 の 3 本のピンは、E と C が向かい合い (0.2 インチ)、B がその間から直角に出る**。穴の格子にそのまま合うので、
  Q1 は `h7` (E)・`g6` (B)・`f7` (C) の L の字に挿す (型番を書くと E・B・C の順に穴を当てる)。出っ張り (タブ) の隣が E。
  **缶がどのピンとつながっているかは資料に書かれていないので、組む前にテスタで確かめ**、缶が触れそうな所に線を通さない
- **+ の筋は上 (行 A)、GND の筋は中 (行 L)、ベースの筋は下 (行 R)**。電源の − (AD3 の GND) は左端の列 1 を通って下の縁 (行 Y) へ、
  AD3 の 2− と 1− も下の縁へつなぎ、列 9 と列 14 で GND の筋へ上げる
- **2 石の並列は、どう置いても線を 1 本は跨がざるを得ない** (電源・コレクタ・ベース・GND の 4 つの節点に 2 石が
  同じようにつながる形は、平面に描けない)。この図では**被覆線のジャンパ 2 本**で跨ぐ: Q2 のベースへ下りる線 (列 10) が
  GND の筋 (行 L) を跨ぐ所と、電源の − の線 (列 9) がベースの筋 (行 R) を跨ぐ所。どちらも被覆線にする
- 信号は左から右: W1 は列 11 の `CIN` からベースの筋 (行 R) へ、出力は `COUT` (列 18) から `RL` へ。`COUT` と `RL` の間 (`h18`) が出力で、
  CH1 は列 18 を上がってここへ (1− は下の縁の `y17`)
- エミッタのバラスト `RE1`・`RE2` は各石のすぐ下に立て、GND の筋 (行 L) に落とす。**2 石のエミッタを先に結んでから 1 本の抵抗で
  落としてはいけない** (下の「見るべき値」の比較)

## 計器の設定

計器は AD3。3.5 MHz はオシロの帯域 (9 MHz) に入るので時間波形で見る。tinySA で高調波を見るときは、出力 +10 dBm なので
20 dB のアッテネータを挟む (tinySA Ultra の入力の上限は 0 dBm の目安)。

| 項目 | 値 |
| --- | --- |
| Supplies | V+ = 5 V (約 45 mA・225 mW で、USB 給電の目安 (2 レールで 1 W、5 V で 200 mA) に収まる) |
| Wavegen W1 | 正弦波 3.5 MHz・0.5 Vpp (ベースの筋は約 140 Ω なので W1 でそのまま駆動できる) |
| Scope CH2 | 入力 (W1)。100 mV/div |
| Scope CH1 | 出力 (`RL` の両端)。500 mV/div |
| 時間軸 | 100 ns/div (3.5 周期) |
| トリガ | CH2 の立ち上がり、0 V |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/scope/26-parallel-final-ballast.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 入力 (CH2) と出力 (CH1) — 3.5 MHz、出力は約 4.2 倍で逆位相
time: 100ns/div
trigger: ch2 rising 0V
ch1: {wave: sine 3.5MHz 2.1Vpp phase -180deg, range: 500mV/div}
ch2: {wave: sine 3.5MHz 0.5Vpp, range: 100mV/div}
measure: [vpp, freq, phase]
```

</details>

- CH1 は約 2.1 Vpp (計算値 2.10 Vpp) で、CH2 (0.5 Vpp) の約 4.2 倍。逆位相
- AD3 のオシロの帯域は 9 MHz なので、3.5 MHz では振幅が数 % 低く読める。入力と出力の比 (利得) はその影響を受けない

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| Q1, Q2 | NPN 高周波トランジスタ (TO-39) | 2N3866 (缶がどのピンとつながるかは資料に無い。テスタで確かめる) |
| R1 | 抵抗 (1/4 W) | 680 Ω |
| R2 | 抵抗 (1/4 W) | 220 Ω |
| RB1, RB2 | 抵抗 (1/4 W) | 10 Ω (ベースストッパ) |
| RE1, RE2 | 抵抗 (1/4 W) | 22 Ω (エミッタバラスト) |
| L1 | アキシアルのインダクタ | 100 µH |
| CIN, COUT | 積層セラミックコンデンサ | 0.1 µF |
| RL | 抵抗 (1/4 W) | 51 Ω (50 Ω の負荷の代わり。出力 11 mW なので 1/4 W でよい) |
| — | 電源 | 5 V (AD3 の Supplies の V+。約 45 mA) |

2N3866 のデータシートは `datasheets.md`。手に入らなければ 2N5109 (同じ TO-39、同じピンの並び) でも組める。

## 見るべき値

直流は W1 を止めてテスターで測る。各石の電流は**バラスト抵抗の両端の電圧**を 22 Ω で割って読む。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| ベース電圧 (R1・R2 の分かれ目) | 約 1.14 V | 分圧の計算どおり |
| RE1 の両端の電圧 | 約 0.44 V (20 mA) | Q1 のエミッタ電流 |
| RE2 の両端の電圧 | 約 0.44 V (20 mA) | Q2 のエミッタ電流。**RE1 と同じなら 2 石に等しく分かれている** |
| コレクタ電圧 | 約 5.0 V | L1 の直流抵抗はほぼ 0 なので電源電圧のまま |
| 入力 0.5 Vpp (3.5 MHz) のときの出力 (CH1) | 約 2.1 Vpp、逆位相 | 利得 約 4.2 倍 (12.5 dB)。51 Ω に約 11 mW (+10 dBm) |
| Q2 を指で温めたときの RE2 の電圧 | 約 0.47 V (21 mA、+6 %) | バラストが片寄りを抑える。RE1 は 20 mA のまま |

**比較**: RE1・RE2 を外し、2 石のエミッタを結んで 11 Ω 1 本で落とす (直流は同じ 40 mA) と、2 石が同じ温度のうちは 20 mA ずつに
分かれるが、Q2 を 18 °C 温めると **Q1 13 mA・Q2 28 mA** に片寄る (LTspice)。片寄った Q2 はさらに熱くなり、放っておくと
熱暴走に向かう。バラストのある回路では 20 mA・21 mA にとどまる。

## LTspice での確かめ

`sim/26-parallel-final-ballast.cir` で図1 を `.tran` (3.5 MHz、0.5 Vpp) にかけ、出力の振幅と各石のエミッタ電流 (平均) を読んだ。
Q2 だけ温度を 27 °C と 45 °C にして、バラストあり (`cfg=1`: 22 Ω × 2) とバラストなし (`cfg=2`: エミッタを結んで 11 Ω 1 本) を比べた。
2N3866 のモデルは hFE 80・f<sub>T</sub> 約 500 MHz・C<sub>ob</sub> 3.5 pF の目安から作った仮定で、実測ではない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| ベース電圧 | 約 1.14 V | 1.140 V | 合う |
| 各石のエミッタ電流 (27 °C) | 約 20 mA | 20.10 mA・20.10 mA | 合う |
| コレクタ電圧 | 約 5.0 V | 5.003 V | 合う |
| 出力 (入力 0.5 Vpp) | 約 2.1 Vpp | 2.099 Vpp | 合う (利得 4.20 倍、12.5 dB) |

温度の片寄り:

| 回路 | Q1 27 °C・Q2 27 °C | Q1 27 °C・Q2 45 °C |
| --- | --- | --- |
| バラスト 22 Ω × 2 (この題) | 20.10 mA・20.10 mA | 20.01 mA・21.26 mA (+6 %) |
| バラストなし (共通の 11 Ω 1 本) | 20.10 mA・20.10 mA | 12.97 mA・28.41 mA (2.2 倍) |

</details>

18 °C で V<sub>BE</sub> が約 36 mV ずれると、指数の曲線だけなら exp(36 / 26) ≈ 4 倍に片寄るはずで、LTspice の 2.2 倍はベースの 10 Ω と
モデルの内部抵抗が少し帰還として効いたぶん。バラストありの +6 % は、36 mV を 2 本の 22 Ω と re で割った値
(36 mV / (22 + 22 + 1.3 + 1.3) Ω ≈ 0.8 mA) と合う。

## 出典

自作。エミッタバラストとベースストッパは、トランジスタを並列にするパワーアンプの定石。

参考: [Thermal runaway (Wikipedia、Semiconductors の節)](https://en.wikipedia.org/wiki/Thermal_runaway)、[2N3866 のデータシート (Central Semiconductor)](https://www.triopak.fi/files/product/Central%20Semiconductor/2N3866_series.pdf)
