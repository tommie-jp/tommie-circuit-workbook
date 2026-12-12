---
book: denken
chapter: 4
id: 4-4
title: 平衡負荷の中性線 — 平衡なら中性線の電流は 0
tier: 50
source: 自作
board: BB
---

# 4-4 平衡負荷の中性線 — 平衡なら中性線の電流は 0

4-2 の Y 結線に**中性線**を足す。中性点 N を電源の GND に抵抗 1 本 (シャント) で
つなぎ、その両端の電圧から中性線の電流を求める。3 本の負荷が等しい (平衡) なら、
中性線に電流はほとんど流れない。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| I_N = I_A + I_B + I_C | 中性線の電流は、3 本の相電流の和 (キルヒホッフの電流則) |
| I_A + I_B + I_C = 0 (平衡時) | 平衡三相は瞬時値の和が常に 0 なので、電流の和も 0 |
| I_N ≈ 0 | したがって、平衡負荷なら中性線の電流はほぼ 0 |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/circuit/04-neutral-wire.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 Y 結線に中性線を足す
parts:
  V1: sine 1,3 1,5 1 l=$\mathrm{W1}$
  G1: ground 1,5
  V2: sine 1,9 1,11 1 l=$\mathrm{W2}$
  G2: ground 1,11
  R1: resistor 3,3 3,5 10k
  R2: resistor 4,9 4,7 10k
  U1: opamp 8,6 +down TL071
  G3: ground 6,7
  Rf: resistor 7,4 10,4 10k
  R3: resistor 16,3 18,3 1k
  R5: resistor 16,6 18,6 1k
  R4: resistor 16,9 18,9 1k
  RN: resistor 20,9 20,11 10 i=IN
  G4: ground 20,11
wires:
  - 3,5 -- 4,5 -- 7,5
  - 4,5 -- 4,7
  - 7,4 -- 7,5
  - 7,5 |- U1.-
  - 6,7 |- U1.+
  - 10,4 -- 10,6
  - 1,3 -- 3,3 -- 16,3
  - 1,9 -- 4,9 -- 16,9
  - U1.out -- 10,6 -- 16,6
  - 18,3 -- 20,3 -- 20,6
  - 18,6 -- 20,6
  - 18,9 -- 20,9
  - 20,6 -- 20,9
notes:
  - text 12,2: 1 相目
  - text 12,7: 3 相目
  - text 12,8: 2 相目
  - text 20.3,4: N
style:
  standard: jis
  pitch: 1.2
```

</details>

- RN (10 Ω (オーム)) が中性線のシャント。中性点 N と GND (G4) の間に入れ、両端の電圧を
  読めば中性線の電流が分かる (4-2 では N を浮かせたまま、ここでは GND に落とす
  のが違い)
- 平衡なら N はもともと GND とほぼ同じ電圧 (4-2 の見るべき値) なので、
  RN を足しても回路の動きはほとんど変わらない

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/breadboard/04-neutral-wire.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
# 上のブロック: TL071 の入力側と R1・R2、右に Y 結線と中性線 RN。下のブロック: 出力側と Rf、g・h・j 行で 3 相を右へ運ぶ
board: full
parts:
  R1: resistor b17 b21 10k
  R2: resistor c25 c21 10k
  Rf: resistor i21 i14 10k
  U1: dip8 @ f13 r180 TL071
  R3: resistor b35 b39 1k cap=above
  R4: resistor b42 b46 1k
  R5: resistor b49 b53 1k
  RN: resistor d53 d57 10
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, 1-, 2-, V-, W1, 2+, W2, 1+]
wires:
  - AD.V+ -- +t6 red
  - AD.GND -- -t8 black
  - AD.1- -- -t10 black
  - AD.2- -- -t12 black
  - AD.V- -- a13 purple
  - AD.W1 -- c17 yellow [h-10]
  - AD.2+ -- a17 yellow
  - AD.W2 -- b25 orange [h-10]
  - a14 -- -t14 black
  - d15 -- d21 green
  - e21 -- f21 green
  - +t2 -- +b2 red
  - j15 -- +b15 red
  - e17 -- f17 yellow
  - g17 -- g35 yellow
  - e25 -- f25 orange
  - j25 -- j42 orange
  - h14 -- h49 blue
  - f35 -- e35 yellow
  - f42 -- e42 orange
  - f49 -- e49 blue
  - c28 -- c39 green
  - d39 -- d46 green
  - a46 -- a53 green
  - AD.1+ -- a28 pink
  - c57 -- -t57 black
notes:
  - text small: R3・R4・R5 が Y 結線。列 53 が中性点 N。RN が N と GND (−t レール) の間
```

</details>

- 中性点 N (列 53) から RN (10 Ω) を通って 57 列 (c57) へ、そこから GND レール (−t、AD.GND と同じ) へつなぐ。
  N を GND に直結せず、必ず RN を挟むことで電流を電圧として読める
- Scope の CH1 は 1+ を N (c 行の緑の線で 28 列まで延ばした a28)、1- を GND レール
  (RN の GND 側とつながる) に当てて RN の両端を差動で読む。CH2 (2+) は 1 相目 (W1、17 列) につなぐ

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、1 kHz、Amplitude 1 V、Phase 0°。W2: 同じく Phase −120° |
| Supplies | V+ = 5 V、V− = −5 V |
| Scope | CH1 = RN の両端 (差動)、CH2 = 1 相目 (AD.W1、GND 基準) |
| Measure | CH1 の Amplitude (RMS でも可) |

平衡のままなら CH1 は 0 V の平らな線のまま動かない。下の画面は R3 (1 相目) だけを
2 kΩ に替えたときのもので、RN の両端に 4.88 mV (計算値) が 1 相目と逆向きに立つ。
CH1 は 2 mV/div、CH2 は 500 mV/div と V/div を分けてある。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/scope/04-neutral-wire.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 R3 を 2 kΩ にすると RN (CH1) に 1 相目と逆向きの電圧が立つ
time: 200us/div
trigger: ch2 rising 0V
ch1: {wave: sine 1kHz 4.88mV phase 180deg, range: 2mV/div}
ch2: {wave: sine 1kHz 1V, range: 500mV/div}
measure: [vmax, phase]
```

</details>

### オシロスコープと信号発生器

RN の下の端は GND のレールなので、AD の 1− は GND で、測り方は GND 基準のままでよい。
信号発生器・電源の読み替えは 4-1 と同じ ([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)・
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。

| AD | 汎用の計器 |
| --- | --- |
| 1+ / 1− | CH1 の先端を N (28 列か 53 列)、グランドクリップを GND のレール |
| 2+ / 2− | CH2 の先端を 1 相目 (17 列)、グランドクリップを GND のレール |

- RN の両端は数 mV しか立たない。CH1 は **×1 のプローブ** (か ×1 に切り替えたもの) で
  最も細かいレンジ (1〜2 mV/div) にする。×10 では 10 倍粗くなる
- 信号発生器とオシロの GND はどちらも大地につながっていて、GND の線が輪になる。
  mV の読みには商用周波数 (50/60 Hz) のノイズが乗りやすい。トリガを CH2 (1 相目) に
  して Average を掛けると、1 kHz に同期しないノイズは平均で減る
- FG の 50 Ω が 1・2 相目に入っても、3 相目の OP アンプが同じだけ下がった電圧を作る
  (4-2 の「オシロスコープと信号発生器」)。負荷は平衡のままで、RN の両端は 0 V のまま (計算値)。
  残るのは FG の 2 つの ch の振幅の差 (機種の確度で 1 % 前後) と抵抗の誤差の分

## 見るべき値

計算値。オペアンプは理想として計算している。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| RN の両端の電圧 | 0 V (計算値) | I_N = 0 A なので RN があっても電圧は立たない |
| R3・R4・R5 を 1 本だけ 2 kΩ に変えたときの RN の両端 | 0 でない値が出る | 不平衡になると中性線に電流が流れる (4-6 で詳しく測る) |

分かること:

- **平衡なら中性線は無くても Y 結線の動きは変わらない。** 4-2 (中性線なし) と
  4-4 (中性線あり、電流 0) の結果が同じになることがその証拠
- 実際には RN の両端はぴったり 0 にならない。抵抗の誤差 (±5 %) と 3 つの相の振幅の差で、
  0.5 mV 前後 (目安) の交流が残る。TL071 のオフセット電圧 (データシートで数 mV) は、
  RN の両端では 0.1 mV 以下の直流になる (計算値)。どれも負荷の不平衡ではなく計器・部品の誤差

## AD3 を 2 台使う — 3 つの相電流と中性線の電流を同時に

AD3 を 2 台使うと、オシロの入力が 4 ch になる。2 台の配線・GND の共通化・T2 での同期は
[4-1 の「AD3 を 2 台使う」](01-three-phase-source.md) と同じ。W1・W2 と Supplies は AD-A だけが出し、
AD-B は測るだけ (Wavegen も Supplies も使わない)。
平衡なら 3 つの相電流の和が 0 で、中性線には流れない。3 つの相電流 (R3・R4・R5 の電圧 ÷ 1 kΩ) と
中性線の電流 (RN の電圧 ÷ 10 Ω) を 1 回で見られる。

| 台 | CH1 | CH2 |
| --- | --- | --- |
| AD-A | RN の両端 (差動、中性線) | R3 の両端 (差動、1 相目の電流) |
| AD-B | R4 の両端 (差動、2 相目の電流) | R5 の両端 (差動、3 相目の電流) |

計算値 (平衡、R3 = R4 = R5 = 1 kΩ)。

| 台 | 測る所 | 期待する値 |
| --- | --- | --- |
| AD-A | RN の両端 | 0 V (部品の誤差で 0.5 mV 前後残ることがある) |
| AD-A・AD-B | R3・R4・R5 の両端の振幅 | どれも 1.00 V (相電流 1.00 mA) |
| AD-B | CH1 (2 相目) に対する CH2 (3 相目) の位相 | −120° (= +240°) |

R3 だけを 2 kΩ に替えると、RN の両端に 4.88 mV (計算値) が立つ。そのとき 3 つの相電流の瞬時値の和が
中性線の電流になっていることを、2 台の画面の同じ時刻の値で確かめられる (4-6 で詳しく測る)。
実機では確かめていない。

## LTspice での確かめ

`sim/04-neutral-wire.cir` と `sim/04b-neutral-wire-unbalanced.cir` で Y 負荷 1 kΩ × 3 に RN = 10 Ω の中性線をつないだ。電源は 1 相目 0°、2 相目 −120°、反転加算 (R = 10 kΩ) の理想オペアンプで 3 相目 = −(v1 + v2) とした。TL071 の実物のオフセットや帯域は入れていない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| RN の両端 (平衡) | 0 V | 0.000 V (< 1 µV (マイクロボルト)) | 合う |
| R4 を 2 kΩ に | 0 でない値が出る | 4.88 mV (+60°) | 合う |

</details>

## 出典

自作。

参考: [三相交流 (Wikipedia)](https://ja.wikipedia.org/wiki/三相交流)、[Neutral conductor (Wikipedia)](https://en.wikipedia.org/wiki/Neutral_conductor)
