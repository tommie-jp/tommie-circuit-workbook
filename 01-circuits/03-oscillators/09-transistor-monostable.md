---
book: circuits
chapter: 3
id: 3-9
title: 単安定 (Tr 2 石)
tier: 200
source: 自作
era: 古
---

# 3-9 単安定 (Tr 2 石)

3-1 の非安定マルチバイブレータは、2 本の帰還がどちらもコンデンサで、どちらの状態にも留まれなかった。
片方の帰還をコンデンサから抵抗に替えると、**一方の状態 (安定) には留まり、もう一方 (準安定) には決まった時間だけ留まって戻る**回路になる。
これが単安定マルチバイブレータ (monostable) で、引き金 (トリガ) のパルスを 1 回入れると、**幅が R と C で決まるパルスを 1 回だけ出す**。
3-3 の 555 単安定と同じ働きを、トランジスタ 2 石で組む古典の形である。

- **安定な状態**: Q2 がオン、Q1 がオフ。Q2 のベースは R2 から電流をもらい続けるので、放っておけばこのまま動かない
- **引き金**: Q1 のベースへ正のパルスを入れると Q1 がオンになり、Q1 のコレクタが下がる。その下がりが C1 を通って Q2 のベースを GND より下へ押し下げ、Q2 がオフになる
- **準安定な状態**: Q2 がオフの間、Q2 のコレクタは R3 を通して Q1 のベースに電流を流し、Q1 をオンに保つ (抵抗の帰還)。
  Q2 のベースは R2 を通して C1 に充電され、約 0.6 V まで戻ると Q2 がオンになり、Q1 はベースの電流を失ってオフになる。元の安定な状態に戻る

パルスの幅は 3-1 の片側の点灯時間と同じ式で決まる。この題では、W1 で 1 秒ごとに引き金を入れ、
Q2 のコレクタ (出力) に約 0.26 秒のパルスが出ること、そのあいだ Q2 のベースがゆっくり戻る形をオシロで見る。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/03-oscillators/circuit/09-transistor-monostable.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 単安定マルチバイブレータ (C1 の帰還と R3 の帰還、引き金は DT から Q1 のベースへ)
parts:
  VCC: vcc 1,1 5V
  R1: resistor 1,1 1,3 330
  D1: led 1,3 1,4 red
  Q1: npn 1,6 mirror 2SC1815
  G1: ground 1,7
  C1: ecap 2,4 3,4 10u
  R2: resistor 7,1 7,3 47k
  RC2: resistor 10,1 10,3 1k
  Q2: npn 10,6 2SC1815
  G2: ground 10,7
  R3: resistor 9,5 8,5 10k
  DT: diode 4,9 4,7 1N4148
  CT: capacitor 3,9 4,9 10n
  W1: square 2,9 2,11 l=$\mathrm{W1}$
  G3: ground 2,11
  RT: resistor 5,9 5,11 10k
  G4: ground 5,11
  M1: voltmeter 12,4 12,6 l=$\mathrm{CH1}$
  G5: ground 12,6
  M2: voltmeter 8,7 8,9 l=$\mathrm{CH2}$
  G6: ground 8,9
wires:
  - 1,1 -- 7,1
  - 7,1 -- 10,1
  - 1,4 |- Q1.C
  - Q1.E |- 1,7
  - 1,4 -- 2,4
  - 3,4 -- 7,4
  - 7,3 -- 7,4
  - 7,4 -- 7,6
  - 7,6 -- 8,6
  - 8,6 -- Q2.B
  - 8,6 -- 8,7
  - 10,3 -- 10,4
  - 10,4 -- 10,5
  - 10,5 |- Q2.C
  - 10,4 -- 12,4
  - Q2.E |- 10,7
  - 10,5 -- 9,5
  - 8,5 -- 4,5
  - 4,5 -- 4,6
  - 4,6 -- Q1.B
  - 4,7 -- 4,6
  - 2,9 -- 3,9
  - 4,9 -- 5,9
style:
  grid: on
```

</details>

- 図1 の左が Q1、右が Q2。**C1 は Q1 のコレクタから Q2 のベースへ** (3-1 と同じコンデンサの帰還)、
  **R3 は Q2 のコレクタから Q1 のベースへ** (抵抗の帰還)。R3 の線 (5 行目) が R2 から Q2 のベースへ下りる線 (7 列) と交わる所に黒丸は無く、つながっていない
- 引き金の入り口は左下。W1 の方形波の立ち上がりを CT (10 nF) と RT (10 kΩ。Ω はオーム) で微分して、幅 0.1 ms ほどの山にする (時定数 τ (タウ) = 0.1 ms)。
  DT (1N4148) は正の山だけを Q1 のベースへ通し、立ち下がりの負の山は止める
- LED (D1) は Q1 のコレクタにあり、パルスの間 (Q1 がオン) だけ点く。CH1 は Q2 のコレクタ (出力)、CH2 は Q2 のベース (時間を決める点)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/03-oscillators/breadboard/09-transistor-monostable.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードに組む (左に Q1 と引き金、右に Q2)
board: half
parts:
  AD3:
    type: device
    at: top
    label: AD3 Supplies 5V
    pins: [V+, GND]
  SC:
    type: device
    at: bottom
    label: AD3 Wavegen と Scope
    pins: [W1, 1-, 2-, 2+, 1+]
  R1: resistor b2 b5 330
  D1: led c5(A) c7(K) red i=8.6mA vf=2.0V
  C1: capacitor/electrolytic a7(+) a11(-) 10uF v=16V
  R2: resistor b11 b15 47k
  RC2: resistor b18 b21 1k
  Q1: transistor h6 h7 h8 2SC1815 cap=right
  Q2: transistor h17(B) h18(C) h19(E) 2SC1815
  R3: resistor g13 g18 10k
  DT: diode g3 g8 1N4148 cap=above:-1,0
  CT: capacitor i1 i3 10n
  RT: resistor j3 -b3 10k
wires:
  - AD3.V+ -- +t1 red
  - AD3.GND -- -t4 black
  - +t2 -- a2 red
  - +t15 -- a15 red
  - +t21 -- a21 red
  - -t29 -- -b29 black
  - j6 -- -b6 black
  - j19 -- -b19 black
  - e7 -- f7 orange
  - d11 -- d17 green
  - e17 -- f17 green
  - e18 -- f18 orange
  - j8 -- j13 yellow
  - SC.W1 -- j1 yellow
  - SC.1+ -- j18 orange
  - SC.2+ -- j17 green
  - SC.1- -- -b10 black
  - SC.2- -- -b12 black
```

</details>

図2 は回路図と同じく左に Q1、右に Q2 を置いた。上のブロック (a〜e 行) に抵抗・LED・C1、下のブロック (f〜j 行) にトランジスタと引き金を置く。

- 電源は AD3 の Supplies (V+ を 5 V)。V+ は上の + レール、GND は上の − レールへ入れ、29 列の黒い線で下の − レールとつなぐ。
  流れる電流は LED の約 8.6 mA と Q2 の約 4.9 mA で、V+ の範囲に収まる
- **2SC1815 は平らな面を見て左から E・C・B。** Q1 は平らな面を手前 (j 行側) に向けて 6・7・8 列に E・C・B。
  Q2 は平らな面を奥に向けて 17・18・19 列に B・C・E (3-1 の Q2 と同じ向き)
- 7 列 (Q1 のコレクタ) は溝をまたぐ橙の線で上へ持ち上げ、D1 のカソードと C1 の + を挿す。C1 の − (11 列) が Q2 のベース側で、
  R2 の片方も 11 列に挿す。11 列から緑の線 (d 行) で 17 列へ渡し、溝をまたいで Q2 のベース (`h17`) へ
- 18 列 (Q2 のコレクタ) は橙の線で上の RC2 へつなぐ。R3 (`g13`–`g18`) と黄の線 (`j8`–`j13`) が Q2 のコレクタから Q1 のベース (8 列) へ戻る抵抗の帰還
- 引き金は左下。W1 (黄) を `j1` に挿し、CT (`i1`–`i3`) と RT (3 列から下の − レール) で微分し、DT (`g3`–`g8`、カソードが 8 列) で Q1 のベースへ
- Scope の 1+ (橙) は Q2 のコレクタ (`j18`)、2+ (緑) は Q2 のベース (`j17`)。1− と 2− は下の − レールへ

## 計器の設定

オシロには AD3 の Scope を使う。0.26 秒のパルスの幅と、Q2 のベースの戻り方 (時間の波形) を見る題で、10 MHz よりずっと遅いから。
引き金は Wavegen の W1 から入れる。

| 設定 | 値 |
| --- | --- |
| Wavegen W1 | Square、1 Hz、振幅 2.5 V・オフセット 2.5 V (0〜5 V) |
| Scope CH1 (Q2 のコレクタ、18 列) | DC、1 V/div |
| Scope CH2 (Q2 のベース、17 列) | DC、1 V/div |
| Time | 100 ms/div、トリガの位置を左から 1 目盛。2 ch とも 0 V を中央から 1 目盛下に |
| Trigger | CH1、立ち上がり、2.5 V |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/03-oscillators/scope/09-transistor-monostable.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 出力 (CH1) は約 0.26 秒の 1 回のパルス、Q2 のベース (CH2) は −2.7 V から戻る
time: 100ms/div
trigger: ch1 rising 2.5V at -4div
ch1: {wave: "= 0.14V + 4.47V * step(t) * (1 - step(t - 264.5ms))", range: 1V/div, position: -1div}
ch2: {wave: "= 0.7V * (1 - step(t)) + step(t) * (1 - step(t - 264.5ms)) * (5V - 7.71V * exp(-t / 470ms)) + 0.7V * step(t - 264.5ms)", range: 1V/div, position: -1div}
cursors: [1ms, 265.5ms]
measure: [vmax, vmin]
```

</details>

図3 は LTspice の値 (下の「LTspice での確かめ」) で描いた想定の波形で、実測ではない。引き金で CH1 が 0.14 V から 4.6 V へ上がり、
カーソルの間隔 264.5 ms のあと元に戻る。同じ瞬間に CH2 は 0.7 V から −2.7 V へ跳び、R2 と C1 の時定数 (0.47 秒) で 5 V へ向かって上がる。
0.6 V に届いた所でパルスが終わる。W1 の次の立ち上がり (1 秒後) で同じことを繰り返す。

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| Q1, Q2 | NPN トランジスタ | 2SC1815 |
| R1 | 抵抗 (LED 電流制限) | 330 Ω |
| R2 | 抵抗 (時間を決める) | 47 kΩ |
| C1 | 電解コンデンサ (時間を決める) | 10 µF (µ はマイクロ) |
| RC2 | 抵抗 (Q2 のコレクタ) | 1 kΩ |
| R3 | 抵抗 (帰還) | 10 kΩ |
| CT | セラミックコンデンサ (引き金の微分) | 10 nF (103) |
| RT | 抵抗 (引き金の微分) | 10 kΩ |
| DT | 小信号ダイオード | 1N4148 |
| D1 | LED (赤、5 mm) | V<sub>F</sub> ≈ 2.0 V |
| — | 電源 | 5 V (AD3 の Supplies の V+) |
| — | 信号源・計器 | AD3 の Wavegen W1 (引き金)、Scope 1+/2+ |

## 見るべき値

パルスの幅は、Q2 のベースが押し下げられた所 (約 −2.7 V) から、5 V へ向かう充電で 0.6 V に届くまでの時間:

t ≈ R2 × C1 × ln((5 − (−2.7)) / (5 − 0.6)) = 47 kΩ × 10 µF × ln(7.7 / 4.4) ≈ **0.263 秒**

押し下げが 5 V でなく 2.7 V ほどにとどまるのは、3-1 と同じく、Q1 のコレクタに LED があってオフのとき 3.5 V までしか上がらないから。
よく見る式 0.693 × R2 × C1 (0.33 秒) は、押し下げが電源と同じ 5 V の前提で、この回路では 2 割長く出る。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| 出力 (CH1) のパルスの幅 | 約 0.26 秒 | R2 × C1 で決まる。引き金の幅 (0.1 ms) にはよらない |
| 出力の高さ (パルスの間 / 待っている間) | 約 4.6 V / 約 0.14 V | パルスの間は Q2 がオフ。4.6 V にとどまるのは R3 から Q1 のベースへ流す 0.4 mA が RC2 に落ちるから |
| Q2 のベースの一番低い所 (CH2) | 約 −2.7 V | C1 が Q1 のコレクタの下がり (3.5 V → 0.14 V) をそのまま伝える |
| パルスの間の LED の電流 | 約 8.6 mA | (5 V − 0.14 V − 2.0 V) ÷ 330 Ω |
| hFE の違う個体に替えたときのパルスの幅 | 変わらない (1 % 以内) | 幅は Q2 のベースの充電で決まり、hFE はほとんど効かない |

パルスの間にもう一度引き金を入れても、Q1 はすでにオンなので幅は延びない。R2 を 2 倍 (100 kΩ) にすると幅も約 2 倍になる。
パルスが終わったあと、C1 は R1 と LED を通して数 ms で元の電圧に戻るので、次の引き金は 1 秒後でなくてもよい
(引き金の間隔がパルスの幅より長ければ、毎回同じ幅が出る)。

## LTspice での確かめ

`sim/09-transistor-monostable.cir` で図1 を過渡解析で走らせ、2 回目のパルスの幅と各点の電圧を読んだ。
Q1・Q2 は 3-1 と同じ 2SC1815 のモデル (BF を 120・250・400 に振る)、LED は 2 V (8 mA 付近) の赤のモデル、1N4148 は汎用のモデルで、どれも仮定であり実測ではない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| パルスの幅 (hFE 250) | 約 0.263 秒 (式) | 0.2646 秒 | 合う |
| hFE 120 / 400 のときの幅 | 変わらない | 0.2642〜0.2647 秒 (差 0.2 %) | 合う |
| 出力の高さ (パルスの間) | 約 4.6 V | 4.61 V | 合う |
| 出力の低さ (待っている間) | 約 0.14 V | 0.14 V | 合う |
| Q2 のベースの一番低い所 | 約 −2.7 V | −2.71 V | 合う |
| パルスの間の LED の電流 | 約 8.6 mA | 8.6 mA | 合う |
| パルスの間の Q1 のコレクタ | 約 0.14 V | 0.14 V | 合う |
| 待っている間の Q1 のコレクタ | 約 3.5 V | 3.48 V | 合う |

</details>

## 出典

自作。3-1 の回路の帰還の片方を抵抗に替えたもの。

参考: [マルチバイブレータ (Wikipedia)](https://ja.wikipedia.org/wiki/マルチバイブレータ)、[Multivibrator (Wikipedia)](https://en.wikipedia.org/wiki/Multivibrator) (Monostable の節)
