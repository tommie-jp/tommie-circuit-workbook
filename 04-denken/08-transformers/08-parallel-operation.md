---
book: denken
chapter: 8
id: 8-8
title: 並行運転 — 巻数比がずれると循環電流
tier: 200
source: 自作
board: BB
---

# 8-8 並行運転 — 巻数比がずれると循環電流

1 台で足りない負荷には、2 台の変圧器の 1 次どうし・2 次どうしをつないで並べて使う (**並行運転**)。
並べる条件は 4 つある: **極性が同じ**、**巻数比 (変圧比) が同じ**、**百分率インピーダンスが同じ**、
**抵抗とリアクタンスの比が同じ**。この題では 2 つめを破る。2 次の巻数が 30 回と 33 回の 2 台を並べると、
負荷をつながなくても 2 台の間を電流が回り (**循環電流**)、負荷をつなぐと分担が偏る。

8-7 と同じフェライトのリング (FT37-43) に巻いた変圧器を 500 kHz で使う。2 次に直列に入れた 10 Ω (オーム) は
変圧器の内部インピーダンス (巻線の抵抗と漏れリアクタンス) のモデルで、電流を読むシャントも兼ねる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| I_c = (E_B − E_A) / (Z_A + Z_B) | 循環電流。E_A・E_B は無負荷の 2 次電圧、Z_A・Z_B は 2 次側から見た内部インピーダンス |
| I_A = I_L Z_B / (Z_A + Z_B) − I_c | 負荷をつないだときの TA の分担。巻数比が等しければ I_c = 0 で、分担はインピーダンスの逆比 |
| I_B = I_L Z_A / (Z_A + Z_B) + I_c | TB の分担。2 次電圧の高い TB が多く持つ |
| I_c / I_n = ΔE (%) / (%Z_A + %Z_B) | 定格電流 I_n に対する循環電流の割合。電圧の差 1 % でも %Z が 5 % なら定格の 10 % が回る |

W1 = 0.5 V なら E_A = 0.5 V、E_B = 0.55 V。差 0.05 V が 20 Ω に掛かり、I_c ≒ 2.5 mA。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/circuit/08-parallel-operation.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 2 台の変圧器の並行運転 (TB だけ 2 次が 33 回)
style:
  standard: jis
  pitch: 1.8
parts:
  W1: sine 1,3.5 1,5.5 l=$\mathrm{W1}$
  G1: ground 1,5.5
  TA: transformer 4,3.5
  TB: transformer-ct 4,6.5
  GA1: ground 3.5,4.5
  GA2: ground 4.5,4.5
  GB1: ground 3.5,7.5
  GB2: ground 4.5,7.5
  RA: resistor 5.5,3 7.5,3 10 i=IA
  M1: voltmeter 5.5,2 7.5,2 l=$\mathrm{CH1}$
  RB: resistor 5.5,6 7.5,6 10 i=IB
  M2: voltmeter 5.5,5 7.5,5 l=$\mathrm{CH2}$
  RL: resistor 9.5,4 9.5,5.5 100 i=IL
  G2: ground 9.5,5.5
wires:
  - 1,3.5 -- 1,3 -- 2,3
  - 2,3 -| TA.A1
  - 2,3 -- 2,6 -| TB.A1
  - TA.B1 -| 5.5,3
  - TB.B1 -| 5.5,6
  - 5.5,2 -- 5.5,3
  - 7.5,2 -- 7.5,3
  - 5.5,5 -- 5.5,6
  - 7.5,5 -- 7.5,6
  - 7.5,3 -- 8.5,3 -- 9.5,3 -- 9.5,4
  - 7.5,6 -- 8.5,6 -- 8.5,3
  - TA.A2 -| 3.5,4.5
  - TA.B2 -| 4.5,4.5
  - TB.A2 -| 3.5,7.5
  - TB.B2 -| 4.5,7.5
notes:
  - text 3.3,3.5 right small: 30 回
  - text 4.7,3.5 left small: 30 回
  - text 4.7,6.4 left small: 33 回
  - text 3.3,6.5 right small: 30 回
  - text 5.1,6.9 left small: 30 回目にタップ (CT)
  - text 8.7,4.5 left small: X
```

</details>

- W1 は AD の波形発生器 (Wavegen)。500 kHz、振幅 0.5 V。TA・TB の 1 次 (どちらも 30 回) に並べて掛ける
- TA は 2 次 30 回、TB は 2 次 33 回 (30 回目にタップ CT を出す)。どちらも 1 次と同じ向きに巻く (極性をそろえる。8-6)
- RA・RB (10 Ω) は内部インピーダンスのモデル兼シャント。2 つの 2 次は RA・RB を通って節点 X で並ぶ。RL (100 Ω) が負荷
- M1 (CH1) は RA の両端 (I_A = 読み ÷ 10 Ω)、M2 (CH2) は RB の両端 (I_B)。どちらも差動
- 1 回目は RL を外し、2 回目は RL をつなぐ。3 回目は TB の出力を B1 (33 回) から CT (30 回) へ挿し替え、巻数比をそろえる。
  1・2 回目は CT がどこにもつながらないので、ERC が「ピン ct をどの配線も指していません」と言う

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| TA | FT37-43 に 2 つの巻線 | 1 次 30 回・2 次 30 回 (約 315 µH (マイクロヘンリー))。φ0.2 mm のポリウレタン線 |
| TB | FT37-43 に 2 つの巻線 | 1 次 30 回・2 次 33 回。2 次は 30 回巻いた所で線を撚って引き出し (CT)、続けて 3 回巻く |
| RA・RB | 抵抗 | 10 Ω |
| RL | 抵抗 | 100 Ω |
| — | 電源 | 使わない (AD3 の Wavegen だけ。流す電流は最大 5.6 mA) |

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/breadboard/08-parallel-operation.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery (TB は 33 回の端 B1 から出す)
board: half
parts:
  TA: transformer/toroid g2(A1) g5(A2) g8(B1) g11(B2) FT37-43 30t:30t
  TB: transformer-ct/toroid g15(A1) g18(A2) g22(B1) g24(CT) g26(B2) FT37-43 30t:33t
  RA: resistor b8 b14 10
  RB: resistor b22 b16 10
  RL: resistor d16 d20 100
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [W1, 1+, 1-, 2-, 2+, GND]
wires:
  - AD.W1 -- a2 yellow
  - AD.1+ -- a8 orange
  - AD.1- -- a14 white
  - AD.2- -- a16 purple
  - AD.2+ -- a22 blue
  - AD.GND -- -t25 black
  - e2 -- f2 yellow
  - d2 -- d15 yellow
  - e15 -- f15 yellow
  - e8 -- f8 orange
  - e22 -- f22 blue
  - c14 -- c16 green
  - a20 -- -t20 black
  - j5 -- -b5 black
  - j11 -- -b11 black
  - j18 -- -b18 black
  - j26 -- -b26 black
  - -t29 -- -b29 black
```

</details>

- TA・TB のリングは下のブロックの g 行に挿す。TA は A1 = g2・A2 = g5・B1 = g8・B2 = g11、TB は A1 = g15・A2 = g18・B1 = g22・CT = g24・B2 = g26
- 1 次の A1 どうし (2 列と 15 列) は上のブロックの d 行の黄の線で結び、W1 は a2。A2・B2 は j 行から下の − レールへ
- 2 次の B1 (8 列・22 列) は溝を渡る線で上のブロックへ上げ、RA (8〜14 列)・RB (16〜22 列) につなぐ。14 列と 16 列を緑の線で結んだのが X
- RL は 16〜20 列、20 列を上の − レールへ。上下の − レールは 29 列で結ぶ。1 回目は RL の片ピンを抜く
- 3 回目は TB の g22 と g24 のリードを入れ替える (CT が RB に、33 回の端が空きに)
- CH1 は 1+ = a8・1− = a14、CH2 は 2+ = a22・2− = a16

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、500 kHz、Amplitude 0.5 V |
| Scope | CH1 = RA の両端、CH2 = RB の両端 (どちらも差動)。500 ns/div (ナノ秒)。Average を 16 回 |
| Measure | CH1・CH2 の Amplitude と、CH1 に対する CH2 の Phase |

1 回目 (無負荷): 2 本は同じ大きさで向きが逆。これが循環電流で、TB から出て TA へ入る。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/scope/08-parallel-operation-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 1 回目 (無負荷) — I_A (CH1) と I_B (CH2) は同じ大きさで逆相
time: 500ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 500kHz 23.9mV, range: 10mV/div}
ch2: {wave: sine 500kHz 23.9mV phase 180deg, range: 10mV/div}
measure: [vmax, phase]
```

</details>

2 回目 (RL = 100 Ω): TB がほぼ全部を持ち、TA は 0.5 mA しか流さない。CH1 だけ 2 mV/div に上げてある。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/scope/08-parallel-operation-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 2 回目 (RL 100 Ω) — I_B (CH2) は 4.9 mA ぶん、I_A (CH1) は 0.5 mA ぶん
time: 500ns/div
trigger: ch2 rising 0V
ch1: {wave: sine 500kHz 5.0mV phase 75deg, range: 2mV/div}
ch2: {wave: sine 500kHz 48.7mV, range: 20mV/div}
measure: [vmax, phase]
```

</details>

### オシロスコープと信号発生器

汎用の計器での読み替えは[回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md) と
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)。

AD の CH1・CH2 は RA・RB を差動で挟んでいる。汎用のオシロは先端とクリップが大地でつながるので、
**RA・RB を 2 次の GND 側 (B2 と − レールの間) へ移し**、先端 2 本で RA・RB の上を読む (8-1 と同じ組み替え)。
ループの中の順を入れ替えただけなので、電流は変わらない。読みは 2 本とも符号が反転するが、2 本の位相の関係は同じ。

- ブレッドボードは j11 と j26 の黒い線を RA・RB (10 Ω) に替え、RA・RB の元の場所は線にする
- FG は High-Z、Sine、500 kHz、振幅 0.5 V (Vpp の機種なら 1 Vpp)。2 回目に W1 が流す 5.6 mA (計算値) で
  FG の 50 Ω に 0.28 V が落ちるので、CH を 1 本 W1 に当てて振幅を 0.5 V に戻してから読む
- 23.9 mV の山は 10 mV/div で十分読める。5 mV は Average を 64 回にする

## 見るべき値

LTspice の計算値 (A<sub>L</sub> の目安と結合係数 0.999 の仮定)。電流は CH の読み ÷ 10 Ω。

| 回 | TB の出力 | RL | I_A | I_B | I_L | 分かること |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 33 回 | なし | 2.39 mA | 2.39 mA (I_A と逆相) | 0 | 負荷が無くても循環電流が回る |
| 2 | 33 回 | 100 Ω | 0.50 mA | 4.87 mA | 4.99 mA | 分担が偏り、TB がほぼ全部を持つ |
| 3 | 30 回 (CT) | 100 Ω | 2.36 mA | 2.39 mA (同相) | 4.75 mA | 巻数比がそろえば半分ずつ |
| 4 | 30 回 (CT) | なし | 0 | 0 | 0 | 循環電流は消える |

分かること:

- **循環電流は無負荷でも流れ、熱になるだけで負荷には届かない。** 1 回目の 2.39 mA は 2 回目の負荷電流の約半分で、
  I_c / I_n ≒ 10 % / (10 % + 10 %) = 50 % の式どおり (RA・RB の 10 Ω は負荷 100 Ω に対して 10 % のインピーダンス)。
  実物の変圧器では電圧の差 0.5 % と %Z 5 % で定格の 5 % ほどが回り、その分だけ銅損が増えて容量が減る
- 2 回目の I_A は I_L / 2 (2.5 mA) から I_c (2.39 mA) を引いた分。位相が少しずれるので 0.1 mA でなく 0.5 mA になる。
  負荷を重くすると TB が先に定格を超える
- 3 回目は、同じ値の 10 Ω で負荷を半分ずつ持つ。分担はインピーダンスの逆比なので、%Z の違う 2 台では %Z の小さいほうが多く持つ
- 極性を逆に並べると、2 次どうしが 0.5 + 0.5 V で短絡し、20 Ω で 50 mA (計算値) が回る。W1 の 30 mA を超えるので試さない

## LTspice での確かめ

`sim/08-parallel-operation.cir` で 500 kHz の AC 解析。30 回 = 315 µH・3 回 = 3.15 µH (A<sub>L</sub> 350 nH/回² の目安)、
結合 k = 0.999、巻線抵抗 0.15 Ω。負荷と TB の出力の端を変えて 4 通り回した。どれも仮定で、実物の測定値ではない。
位相は同じ回路を Python の複素数で解いて確かめた (LTspice の大きさと 1 % で一致)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 1 回目 I_A / I_B | 2.39 / 2.39 mA、逆相 | 2.388 / 2.388 mA | 合う |
| 2 回目 I_A / I_B / I_L | 0.50 / 4.87 / 4.99 mA、I_A は I_B より 75° 進み | 0.501 / 4.870 / 4.989 mA (Python で 75.2°) | 合う |
| 3 回目 I_A / I_B / I_L | 2.36 / 2.39 / 4.75 mA | 2.359 / 2.393 / 4.752 mA | 合う |
| 4 回目 | 0 | 0.25 nA | 合う |
| W1 の電流 (2 回目) | 5.6 mA | 5.58 mA | 合う |

</details>

## 出典

自作。

参考: [変圧器 (Wikipedia)](https://ja.wikipedia.org/wiki/変圧器)、[Transformer types (Wikipedia)](https://en.wikipedia.org/wiki/Transformer_types)、
[Per-unit system (Wikipedia)](https://en.wikipedia.org/wiki/Per-unit_system)
