---
book: analog-discovery
chapter: 9
id: 9-4
title: 2 トーン IMD (Wavegen 2 ch + FFT)
tier: 100
source: 自作 (計器の操作は Digilent の Using the Waveform Generator と Using the Spectrum Analyzer)
board: BB
---

# 9-4 2 トーン IMD (Wavegen 2 ch + FFT)

W1・W2 に周波数の近い 2 つの正弦波を出し、抵抗で足し合わせてから 9-2 と同じ
LM358 の非反転増幅に入れる。**増幅回路がわずかでも非線形なら**、出力の FFT に
元の 2 つの周波数 (基本波) だけでなく、その組み合わせでできる**相互変調
(IMD) 成分**が現れる。3 次の相互変調は基本波のすぐ近くに出るので、フィルタで
は取り除けない — 無線機やミキサーで嫌われる歪みの入口をここで見る。

見る物は出力の周波数の成分なので、オシロではなくスペクトルのグラフにした。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/09-amplifiers/circuit/04-two-tone-imd.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 W1・W2 を抵抗で足し合わせて増幅回路へ
parts:
  AD:
    type: device
    at: 2,6
    label: Analog Discovery
    pins: [2+, V+, W1, W2, 1+, 1-, 2-, GND]
    turn: mirror
  Rsuma: resistor 6,5 8,5 10k
  Rsumb: resistor 10,7 8,7 10k
  Cin: capacitor 10,5 12,5 1u
  R1: resistor 14,3 14,5 100k
  R2: resistor 14,5 14,7 100k
  U1: opamp 17,5.35 +up LM358
  Rf: resistor 20,7 16,7 10k
  Rg: resistor 16,7 16,9 1k
  Cg: capacitor 16,9 16,11 10u
  G1: ground 16,11
  G2: ground 14,7
  G3: ground 5,8
wires:
  - AD.W1 -| 6,5
  - AD.W2 -| 8,7
  - 8,5 -- 10,5
  - 10,7 -- 10,5
  - AD.V+ -| 5,3
  - 5,3 -- 14,3
  - 12,5 -- 13,5 -- 14,5
  - AD.1+ -| 7,9
  - 7,9 -- 13,9 -- 13,5
  - 14,5 -| U1.+
  - U1.- -| 16,7
  - U1.out -| 20,7
  - AD.2+ -| 4,2
  - 4,2 -- 21,2 -- 21,7
  - 20,7 -- 21,7
  - AD.GND -| 4,8
  - AD.2- -| 5,8
  - AD.1- -| 6,8
  - 4,8 -- 5,8 -- 6,8
style:
  pitch: 1.2
spice:
  U1: vp=5 vn=0
```

</details>

- Rsuma・Rsumb (各 10 kΩ (キロオーム)) が W1・W2 を足し合わせる抵抗。**足し合わせる時点で
  それぞれの振幅は半分になる** (等しい抵抗どうしの分圧) ので、Wavegen 側の
  振幅は狙う振幅の 2 倍にしておく
- 増幅回路そのものは 9-2・9-3 と同じ LM358 非反転増幅 (利得 11 倍)
- 1+ が入力のバイアス点、2+ が出力

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/09-amplifiers/breadboard/04-two-tone-imd.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  Rsuma: resistor b3 b7 10k
  Rsumb: resistor d7 d4 10k
  Cin: capacitor/ceramic a7 a10 1u
  U1: dip8 @ e14 r180 LM358
  R1: resistor e13 e10 100k
  R2: resistor c10 c14 100k
  Rf: resistor h19 h22 10k
  Rg: resistor i22 i26 1k
  Cg: capacitor/electrolytic g26(+) g29(-) 10uF v=16V
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [W1, W2, V+, GND, 1-, 1+, 2+, 2-]
wires:
  - AD.V+ -- +t7 red
  - AD.GND -- -t9 black
  - AD.W1 -- a3 yellow
  - AD.W2 -- a4 green
  - AD.1+ -- a15 orange
  - AD.1- -- -t11 black
  - AD.2+ -- a17 gray
  - AD.2- -- -t19 black
  - a13 -- +t13 red
  - a14 -- -t14 black
  - b10 -- b15 orange
  - b17 -- b19 gray
  - c16 -- c22 blue
  - e19 -- f19 gray
  - e22 -- f22 blue
  - j14 -- -b14 black
  - g15 -- g16 green
  - j17 -- +b17 red
  - j29 -- -b29 black
  - +t30 -- +b30 red
  - -t1 -- -b1 black
```

</details>

- Rsuma (W1 側、3 列) と Rsumb (W2 側、4 列) の先を 7 列で合流させる。ここが
  2 つの正弦波を足した節点で、Cin (7〜10 列) を通って 9-2 と同じバイアス点
  (10 列、`b10 -- b15` で 3=IN1+ へ) へ入る
- チップを `r180` で置き、帰還 (Rf・Rg・Cg) を右の下ブロックで組むのは 9-2 と同じ。
  左に Rsuma・Rsumb を足したぶん、チップを 2 列右 (e14) へずらしてある
- LM358 の使わない 2 回路目は 9-2 と同じくフォロワにして固定する (7=OUT2 と 6=IN2− を
  `g15 -- g16` で短絡、5=IN2+ を `j14 -- -b14` で GND へ)

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V、Master Enable を入れる |
| Wavegen | W1: Sine 10 kHz、W2: Sine 11 kHz。どちらも振幅 40 mV (抵抗で半分になるので、入力に実際に乗るのは各 20 mV) |
| Spectrum | Range 0〜20 kHz、窓 Flat-top (振幅を正しく読むため)、CH2 (出力) を表示 |

## 見るべき値

計算値。基本波は W1・W2 の設定どおり 10 kHz・11 kHz。3 次相互変調成分の
周波数は 2f1 − f2、2f2 − f1 の公式で決まる (計算値、掃引の設定に依らない)。

| 周波数 | 何が見えるか | 由来 |
| --- | --- | --- |
| 9 kHz | IM3 成分の 1 つ | 2×10k − 11k |
| 10 kHz | 基本波 (W1) | — |
| 11 kHz | 基本波 (W2) | — |
| 12 kHz | IM3 成分の 1 つ | 2×11k − 10k |

**IM3 の絶対的な大きさは LM358 固有の非線形性で決まるので測って確かめるしか
ないが、入力を変えたときの「傾き」は理論から言える。** 弱い非線形性
(3 次までの多項式) を仮定すると、基本波の振幅は入力に比例 (傾き 1)、IM3 の
振幅は入力の 3 乗に比例 (傾き 3) する。**入力振幅を 2 倍 (6 dB 上げる) すると、
基本波は 6 dB 上がるが、IM3 は 18 dB 上がる** — 入力を上げるほど IM3 が
急に育つのが 2 トーン IMD 測定の基本の見方。9-3 の 1 dB 圧縮点に近づくほど
この傾きも崩れてくる (非線形性が強くなるため)。

IM3 の高さそのものは実測でしか決まらないので、図には「入力を上げたときの増え方」
だけを描く (どちらも今の入力を 0 dB とした増し分)。

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/09-amplifiers/graph/04-two-tone-imd.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図3 入力を 6 dB 上げると、基本波は 6 dB、IM3 は 18 dB 上がる (弱い非線形の計算)
x: 入力の増し分 dB 0..12
y: 出力の増し分 dB 0..40
lines:
  基本波 (傾き 1) dB: x
  IM3 (傾き 3) dB: 3*x
notes:
  - mark 6
```

</details>

分かること:

- 2 本の差 (基本波と IM3 の開き) は入力 1 dB ごとに 2 dB ずつ縮む
- 実測で IM3 がこの傾き 3 から外れ始めたら、9-3 の圧縮に近づいている

## LTspice での確かめ

この題は LTspice の対象外。確かめたいのは LM358 の弱い非線形性が作る IM3 の高さだが、簡易な SPICE のモデルは出力が 3.5 V に届くまで完全に直線で、
IM3 は出ない (出るのは切れてからの歪みだけ)。メーカーの詳細なモデルを使っても、実物の個体差は入らない。
周波数と傾きは算術で確かめられる。

- 周波数: 2 × 10 kHz − 11 kHz = 9 kHz、2 × 11 kHz − 10 kHz = 12 kHz (本文の表のとおり)
- 傾き: 3 次の項は入力の 3 乗なので、入力 6 dB 増で 18 dB 増 (本文の図3 のとおり)

## 出典

自作。計器の名前と操作は Digilent の
[Using the Waveform Generator](https://digilent.com/reference/test-and-measurement/guides/waveforms-waveform-generator)
と
[Using the Spectrum Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-spectrum-analyzer)。
