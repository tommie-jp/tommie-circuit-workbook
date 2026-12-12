---
book: circuits
chapter: 2
id: 2-11
title: PNP のハイサイドスイッチ
tier: 100
board: BB
source: 自作
---

# 2-11 PNP のハイサイドスイッチ

2-1 の NPN スイッチは負荷の**GND 側**に割り込む「ローサイド」だった。
PNP (2-10 で見た、NPN と向きが逆のトランジスタ) は逆に、負荷の**電源側**に割り込む
「ハイサイド」スイッチに向く。負荷の片方を GND につないだまま、電源側で入り切りできる。

PNP は「エミッタよりベースを下げる」と導通する。ロジック信号 (0 V/5 V) でベースを直接動かすと、
0 V で点いて 5 V で消える逆の動きになり、負荷の電源がロジックより高い (12 V など) ときは 5 V でも
切れない。そこで間に NPN (`Q2`) を 1 石はさみ、NPN が導通したときだけ PNP のベースを引き下げる。
この題では W1 の方形波で入り切りし、入力とコレクタの電圧が同じ向きに動くことをオシロで確かめる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/02-transistors/circuit/11-pnp-high-side.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 PNP ハイサイドスイッチ (W1 で入れ、CH2 で入力、CH1 でコレクタを見る)
parts:
  VCC: vcc 4,2 5V
  RB1: resistor 7,2 7,4 10k
  RB2: resistor 7,4 7,6 4.7k
  Q1: pnp 9,4
  Q2: npn 8,7
  RB3: resistor 5,7 7,7 10k
  W1: square 2,7 2,9 l=$\mathrm{W1}$
  G0: ground 2,9
  M2: voltmeter 4,7 4,9 l=$\mathrm{CH2}$
  G3: ground 4,9
  RL: resistor 11,5 13,5 470
  D1: led 13,5 13,7
  G1: ground 13,7
  G2: ground 8,8
  M1: voltmeter 10,6 10,8 l=$\mathrm{CH1}$
  G4: ground 10,8
wires:
  - 4,2 -- 7,2 -- 9,2
  - 9,2 -- Q1.E
  - 7,4 -- Q1.B
  - 7,6 -| Q2.C
  - 2,7 -- 4,7 -- 5,7
  - 7,7 -- Q2.B
  - Q1.C -- 9,5 -- 10,5 -- 11,5
  - 10,5 -- 10,6
  - Q2.E -- 8,8
style:
  grid: on
  pitch: 1.2
```

</details>

図1 の +5 V は Analog Discovery の電源出力 V+ (WaveForms の Supplies で 5 V にして入れる)。
流れるのは LED の 6 mA ほどなので V+ で足りる。ロジック入力の代わりに W1 の 0 V / 5 V の方形波を
`RB3` に入れる。CH2 は入力 (`RB3` の左端)、CH1 は `Q1` のコレクタ (負荷の上端) の電圧を GND から測る。

`Q1` (PNP) のエミッタは +5 V に直結。`RB1` (10 kΩ (キロオーム)) はベースをエミッタと
同電位に保つ「切る」抵抗、`RB2` (4.7 kΩ) は `Q2` (NPN) が導通したときに
`Q1` のベースを引き下げる電流を決める。ロジック入力もこの回路の電源と
同じ 5 V 系とする (W1 = 0 V / 5 V)。

- **W1 = 0 V (Q2 OFF)**: `Q2` に電流が流れないので `RB2` にも電流が流れず、
  `Q1` のベースは `RB1` を通じて +5 V と同電位 → V<sub>EB</sub> = 0 V → **Q1 OFF**
- **W1 = 5 V (Q2 ON)**: `Q2` のベース電流 = (5−0.7)/10 kΩ ≈ 0.43 mA で
  `Q2` は飽和。`Q1` のベースは V<sub>EB</sub> ≈ 0.7 V (導通に必要な電圧) に
  クランプされるので、V<sub>B</sub>(Q1) ≈ 5 − 0.7 = **4.3 V**
  - `RB2` に流れる電流: (4.3 − 0.2) / 4.7 kΩ ≈ **0.87 mA** (Q2 の
    V<sub>CE(sat)</sub> ≈ 0.2 V として計算)
  - `RB1` からベースへ流れ込む電流: (5 − 4.3) / 10 kΩ ≈ 0.07 mA。
    差し引き `Q1` のベース電流 I<sub>B1</sub> ≈ 0.87 − 0.07 ≈ **0.80 mA**
  - 負荷: `RL` (470 Ω) + LED (V<sub>F</sub> ≈ 2.0 V)。Q1 が飽和
    (V<sub>EC(sat)</sub> ≈ 0.2 V) すると、コレクタ電圧 = 5 − 0.2 = 4.8 V、
    I<sub>C1</sub> = (4.8 − 2.0) / 470 Ω ≈ **6.0 mA**
  - 飽和に要る最小ベース電流 (hFE = 70 の最悪値でも): 6.0 mA/70 ≈
    0.085 mA。実際のベース電流 0.80 mA はその約 **9 倍**ある。この余裕を
    オーバードライブと呼び、これだけあれば確実に飽和する

`RB2` を小さくしすぎると `Q1` のベース電流が過大になって無駄が大きく、
大きくしすぎると飽和しない — 4.7 kΩ はこの回路の負荷電流 (約 6.0 mA) に対して
十分なオーバードライブを残しつつ、`RB2`・`Q2` の負担を抑える値。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/02-transistors/breadboard/11-pnp-high-side.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 PNP ハイサイドスイッチ (W1 と CH2 を入力へ、CH1 をコレクタへ)
# 上の + レール = +5V (AD の V+)、上の − レール = GND (下のレールは使わない)
board: half
parts:
  RB3: resistor c4 c8 10k
  Q2: transistor e8(B) e9(C) e10(E) 2SC1815
  RB2: resistor b9 b14 4.7k
  Q1: transistor e14(B) e15(C) e16(E) 2SA1015
  RB1: resistor a14 +t14 10k
  RL: resistor b15 b21 470
  D1: led c21(A) c23(K) red i=6.0mA vf=2.0V
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, W1, 2+, 2-, 1+, 1-]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - AD.W1 -- a4 yellow
  - AD.2+ -- a5 blue
  - e5 -- e4 blue
  - AD.2- -- -t6 black
  - a10 -- -t10 black
  - AD.1+ -- a17 orange
  - d17 -- d15 orange
  - +t16 -- a16 red
  - a23 -- -t23 black
  - AD.1- -- -t25 black
```

</details>

図2 のとおり、5 V は Analog Discovery の V+ (赤) から上の + レールの `+t1` へ、GND (黒) は `-t2` へ入れる。

- **Q2 (2SC1815) と Q1 (2SA1015) は上のブロックの e 行に、180 度回して挿す**。どちらも平らな面を
  見て左から E・C・B なので、回すと左から B・C・E になる (Q2 は `e8`–`e10`、Q1 は `e14`–`e16`)
- **入力 (列 4)**: W1 (黄) を `a4` に、`RB3` の左端を `c4` に。CH2 の 2+ (青) は `a5` に挿し、
  `e5`–`e4` の青線で入力の列へ渡す。`RB3` の右端 (`c8`) が Q2 のベース
- **Q2 のコレクタ (列 9)** から `RB2` (`b9`–`b14`) で Q1 のベース (列 14) へ。同じ列の `a14` から
  `RB1` を上の + レール (`+t14`) へ縦に挿す
- **Q1 のエミッタ (列 16)**: `a16` から + レールへ赤線
- **Q1 のコレクタ (列 15)**: `RL` の左端 (`b15`) と CH1 の 1+ (橙)。1+ は `a17` に挿し、`d17`–`d15` の橙線でコレクタの列へ渡す。`RL` の右端 (列 21) に
  LED のアノード、カソード (列 23) は `a23` から − レールへ黒線
- **Q2 のエミッタ (列 10)**: `a10` から − レールへ黒線
- 2− と 1− (黒) は上の − レール (`-t6` `-t25`) へ。下のレールは使わない

## オシロで見る

W1 を 100 Hz・0 V / 5 V の方形波にし (目には半分の明るさで点きっぱなしに見える。点滅を目で見たいときは 1 Hz に下げる)、
CH2 (入力) と CH1 (Q1 のコレクタ) を同じ 1 V/div で重ねる (図3)。トリガは CH2 の立ち上がり 2.5 V (Normal)。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/02-transistors/scope/11-pnp-high-side.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 入力 (CH2) とコレクタ (CH1) — 入力が 5 V の間だけコレクタが 4.8 V に上がる
time: 2ms/div
trigger: ch2 rising 2.5V
ch1: {wave: square 100Hz 2.4V offset 2.4V, range: 1V/div, position: -3div}
ch2: {wave: square 100Hz 2.5V offset 2.5V, range: 1V/div, position: -3div}
measure: [vmax, vmin, freq]
```

</details>

- CH2 は 0 V と 5 V を 100 Hz で行き来する
- CH1 は入力と**同じ向き**に動く (2-1 の NPN ローサイドは逆向きだった)。入力 5 V の間は
  Q1 が飽和してコレクタが約 4.8 V (5 − V<sub>EC(sat)</sub>)
- 入力 0 V の間は Q1 がオフで、コレクタは RL と LED を通って GND へ落ち、約 0 V になる。
  コレクタの電圧が「ある・ない」で切り替わる = 負荷の電源側を入り切りしている (ハイサイド)

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| RB1 | 抵抗 (1/4 W) | 10 kΩ |
| RB2 | 抵抗 (1/4 W) | 4.7 kΩ |
| RB3 | 抵抗 (1/4 W) | 10 kΩ |
| RL | 抵抗 (1/4 W) | 470 Ω |
| Q1 | PNP トランジスタ | 2SA1015 |
| Q2 | NPN トランジスタ | 2SC1815 |
| D1 | LED (赤、5 mm) | V<sub>F</sub> ≈ 2.0 V |
| — | 電源 | Analog Discovery の V+ (5 V) |
| W1 | ロジック入力 | Analog Discovery の W1 (0 V / 5 V の方形波、100 Hz) |

## 見るべき値

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| W1 = 0 V のときの Q1 のベース電圧 | 約 5 V (Vcc と同じ) | RB1 が Q1 を確実に OFF にしている |
| W1 = 0 V のときのコレクタ電圧 (CH1) | 約 0 V | Q1 OFF で負荷の電源側が切り離されている |
| W1 = 0 V のときの LED | 消灯 | Q1 OFF で負荷に電流が流れない |
| W1 = 5 V のときの Q1 のベース電圧 | 約 4.3 V | Q1 が導通 (V<sub>EB</sub> ≈ 0.7 V) |
| W1 = 5 V のときのコレクタ電圧 (CH1) | 約 4.8 V | Q1 が飽和 (V<sub>EC(sat)</sub> ≈ 0.2 V)。入力と同じ向きに動く |
| W1 = 5 V のときの LED の電流 (RL の両端 ÷ 470 Ω) | 約 6.0 mA (計算値) | 十分なオーバードライブで飽和している |

## LTspice での確かめ

`sim/11-pnp-high-side.cir` で図1 を過渡解析し、W1 = 5 V / 0 V の値を読んだ。
Q1 は 2SA1015、Q2 は 2SC1815 の代用モデル (`09-rf/sim/agc.cir` と同じ IS・BF・VAF・IKF の PNP と NPN。目安から作った仮定で、実測ではない)、
LED は V<sub>F</sub> が約 1.5 V (1 µA (マイクロアンペア))・約 2.0 V (8.5 mA) になる仮定のモデル、CH1 は 1 MΩ の負荷として置いた。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| W1 = 5 V の Q1 のベース電圧 | 約 4.3 V | 4.28 V | 合う |
| W1 = 5 V の RB2 の電流 | 約 0.87 mA | 0.90 mA | 合う (Q2 の V<sub>CE(sat)</sub> が 0.04 V と小さい分) |
| W1 = 5 V のコレクタ (CH1) | 約 4.8 V | 4.90 V | 合う (V<sub>EC(sat)</sub> は 0.1 V。本文は 0.2 V の目安) |
| W1 = 5 V の LED の電流 | 約 6.0 mA | 6.2 mA | 合う |
| W1 = 0 V のコレクタ・Q1 のベース・LED の電流 | 約 0 V・約 5 V・流れない | 0.000005 V・5.0 V・0 | 合う |

</details>

## 出典

自作。

参考: [バイポーラトランジスタ (Wikipedia)](https://ja.wikipedia.org/wiki/バイポーラトランジスタ)、[Lessons in Electric Circuits Vol. III 第 4 章 Bipolar junction transistors](https://www.ibiblio.org/kuphaldt/electricCircuits/Semi/SEMI_4.html)
