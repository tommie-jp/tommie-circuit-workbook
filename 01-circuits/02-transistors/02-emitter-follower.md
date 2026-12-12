---
book: circuits
chapter: 2
id: 2-2
title: エミッタフォロア
tier: 50
source: 自作
board: BB
reviewed: 2026-12-06
---

# 2-2 エミッタフォロア

コレクタを電源に直結し、エミッタから出力を取る回路。**電圧はほぼ 1 倍のまま
変えず、取り出せる電流だけを大きくする**。この題では W1 から 1 kHz の正弦波を入れ、
出力にほぼ同じ大きさの波が出ることをオシロで確かめる。

使いどころは、電流をあまり出せない信号源で、抵抗の小さい負荷を動かしたいとき。
交流に対する抵抗のような量をインピーダンス (単位 Ω (オーム)) と呼ぶと、
インピーダンスの高い信号源と低い負荷の間に入れる「橋渡し」役になる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/02-transistors/circuit/02-emitter-follower.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 エミッタフォロア (W1 で入れ、CH2 と CH1 で比べる)
parts:
  VCC: vcc 8,2 5V
  R1: resistor 6,2 6,4 22k
  R2: resistor 6,5 6,7 10k
  G2: ground 6,7
  Q1: npn 8,4
  CIN: ecap 6,5 4,5 10u
  W1: sine 2,5 2,7 l=$\mathrm{W1}$
  M2: voltmeter 4,5 4,7 l=$\mathrm{CH2}$
  G5: ground 4,7
  RE: resistor 8,6 8,8 1k
  G3: ground 8,8
  COUT: ecap 8,6 11,6 10u
  RL: resistor 11,6 11,8 1k
  G4: ground 11,8
  OUT: port 11,6
  M1: voltmeter 13,6 13,8 l=$\mathrm{CH1}$
wires:
  - 6,2 -- 8,2
  - 8,2 -- Q1.C
  - 6,4 -- Q1.B
  - 6,4 -- 6,5
  - Q1.E -- 8,6
  - 2,5 -- 4,5
  - 2,7 -- 4,7
  - 11,6 -- 13,6
  - 11,8 -- 13,8
style:
  grid: on
  pitch: 1.2
```

</details>

図1 の `+5V` は Analog Discovery の電源出力 V+。`R1` (22 kΩ) と `R2` (10 kΩ) でベースを分圧し、`RE` (1 kΩ) がエミッタの電位を決める。
`CIN` / `COUT` は直流を切って信号だけ通す結合コンデンサ。

- 分圧の開放電圧 (ベースをつながないとき): 5 V × 10k/(22k+10k) ≈ **1.56 V**。
  分圧回路を電源と抵抗 1 本に置き換えたときの抵抗 (等価内部抵抗) は 22 kΩ ∥ 10 kΩ ≈ 6.9 kΩ
- ベース電流 (hFE = 150 と仮定して約 5.5 µA (マイクロアンペア)) が 6.9 kΩ を流れる分だけ下がり、実際の Vb ≈ **1.52 V**
- エミッタ電圧: Ve = Vb − 0.7 ≈ **0.83 V**、Ie = Ve / RE ≈ **0.83 mA**
- Vce = 5 − 0.83 = **約 4.2 V**。飽和せず、コレクタ電流がベース電流に比例して動く範囲 (活性領域) にいる。
  コレクタは電源に直結なので、トランジスタの損失は Vce×Ic ≈ 3.4 mW
- 電圧利得: Av = (RE ∥ RL) / (RE ∥ RL + re)。re はエミッタの中の小さな抵抗に当たる値で、
  re = 26 mV / Ie ≈ 26 mV / 0.83 mA ≈ 31.3 Ω (26 mV は常温の熱電圧 V<sub>T</sub>)。
  交流では `COUT` を通して `RL` もエミッタにつながるので、RE ∥ RL = 1 kΩ ∥ 1 kΩ = 500 Ω。
  Av ≈ 500 / 531.3 ≈ **0.94 倍** (反転しない)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/02-transistors/breadboard/02-emitter-follower.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 エミッタフォロア (W1 と CH2 を入力へ、CH1 を出力へ)
# 5V は AD の V+ から上の + レールへ (下のレールは使わない)
board: half
parts:
  R1: resistor b5 b10 22k
  R2: resistor a10 -t10 10k
  CIN: capacitor/electrolytic d4(-) d10(+) 10uF v=16V
  Q1: transistor e10(B) e12(C) e14(E) 2SC1815
  RE: resistor a14 -t14 1k
  COUT: capacitor/electrolytic b14(+) b18(-) 10uF v=16V
  RL: resistor a18 -t18 1k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, 2+, W1, 2-, 1+, 1-]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - AD.2+ -- a3 blue
  - e3 -- e4 blue
  - AD.W1 -- a4 yellow
  - AD.2- -- -t7 black
  - AD.1+ -- c18 orange
  - AD.1- -- -t21 black
  - +t5 -- a5 red
  - +t12 -- a12 red
```

</details>

部品はすべて上半分に挿す。`Q1` は 2-1 と同じ向き (平らな面を奥) で、ピンを 1 列おきに広げて挿す。5 V は WaveForms の Supplies で V+ を 5 V にし、
上の + レールの左端 (`+t1`) へ赤線で入れる。この回路が流すのは 1 mA ほどなので V+ で足りる。

- **ベース (列 10)**: `R1` の右端・`R2` の上端・`CIN` の + 側・`Q1` の B が同じ列に
  並ぶので、線は要らない。`R1` の左端 (列 5) は赤線で +5 V へ
- **コレクタ (列 12)**: 赤線で +5 V レールへ直接
- **エミッタ (列 14)**: `RE` と `COUT` の + 側が同じ列
- **入力 (列 4)**: `CIN` の − 側。W1 (黄) を `a4` に、CH2 の 2+ (青) は `a3` に挿して
  `e3`–`e4` で渡す
- **出力 (列 18)**: `COUT` の − 側と `RL`。CH1 の 1+ (橙) は `c18` に挿す
- AD の GND・2−・1− (黒) は上の − レールへ (列 2・7・21)

## オシロで見る

W1 を 1 kHz・0.5 Vpp (WaveForms の Amplitude は 250 mV) の正弦波にし、CH2 (入力) と CH1 (出力) を同じ 100 mV/div で重ねる。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/02-transistors/scope/02-emitter-follower.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 入力 (CH2) と出力 (CH1) — 振幅はほぼ同じ、位相も揃う
time: 200us/div
trigger: ch2 rising 0V
ch1: {wave: sine 1kHz 0.47Vpp, range: 100mV/div}
ch2: {wave: sine 1kHz 0.5Vpp, range: 100mV/div}
measure: [vpp, freq, phase]
```

</details>

図3 の CH1 は CH2 の約 0.94 倍 (0.47 Vpp) で、2 本の山と谷がほぼ重なる。結合コンデンサ (10 µF) と 1 kΩ の
遮断周波数は約 16 Hz なので、1 kHz では位相のずれは 1° ほどで画面では見えない。入力を 1 Vpp まで上げると、出力の下側だけがつぶれる。出力が下がる向きでは Q1 の電流が減り、0 になると `RE` と `RL` だけが残って、出力は −Ie × (RE ∥ RL) ≈ −0.83 mA × 500 Ω ≈ −0.42 V より下がれない (計算値)。

## VNA で周波数特性を見る

50 Ω の VNA (LiteVNA64) で 50 kHz〜100 MHz の通り方 (S21) と入力 (S11) を見る話は、[おまけ: 2-2 エミッタフォロアを VNA で見る](02-emitter-follower-vna/README.md) に分けた。S21 は低い周波数で約 +1.5 dB (電圧利得は 1 倍未満なのに 1 を超える = インピーダンス変換) で、数 MHz から落ちる (計算)。

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| R1 | 抵抗 (1/4 W) | 22 kΩ |
| R2 | 抵抗 (1/4 W) | 10 kΩ |
| RE, RL | 抵抗 (1/4 W) | 1 kΩ |
| CIN, COUT | 電解コンデンサ | 10 µF |
| Q1 | NPN トランジスタ | 2SC1815 |
| — | 電源 | Analog Discovery の V+ (5 V) |

## 見るべき値

直流の電圧 (ベース・エミッタ・コレクタ) は、W1 を止めてテスターの直流電圧レンジで GND を基準に測る。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| ベース (R1/R2 の分圧点) の電圧 | 約 1.5 〜 1.6 V | 分圧の計算どおり |
| エミッタの電圧 | 約 0.83 V | ベースよりダイオード 1 個分 (0.6〜0.7 V) 低い |
| Q1 の C-E 間電圧 | 約 4.2 V | 活性領域で安定して動いている |
| 入力に 0.5 Vpp の交流を入れたときの出力 (RL の両端) | 約 0.47 Vpp、位相は同じ | 電圧はほぼそのまま、反転もしない |
| 入力を 1 Vpp に上げたときの出力 | 上は約 +0.47 V、下は約 −0.42 V でつぶれる (計算値) | 下向きに流せる電流は Ie (0.83 mA) まで。振幅の限界は Ie × (RE ∥ RL) |

## LTspice での確かめ

`sim/02-emitter-follower.cir` で図1 の動作点と交流の利得を読んだ。Q1 は 2SC1815 の代用モデル (`09-rf/sim/agc.cir` と同じ IS・BF・VAF・IKF に、
f<sub>T</sub> を 40 MHz 前後 (C<sub>π</sub> ≈ 125 pF) にする容量と TF を足した。目安から作った仮定で、実測ではない)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| ベース電圧 | 約 1.52 V | 1.54 V | 合う |
| エミッタ電圧・I<sub>E</sub> | 0.83 V・0.83 mA | 0.90 V・0.90 mA | 近い (モデルの V<sub>BE</sub> が 0.64 V。本文は 0.7 V で見積もった) |
| 電圧利得 (1 kHz、R<sub>L</sub> = 1 kΩ) | 0.94 倍 | 0.94 倍 (−0.51 dB) | 合う |
| 出力 (1 kHz、入力 0.5 Vpp。同じモデルを過渡解析に替えて読んだ) | 約 0.47 Vpp | 0.469 Vpp (+0.236 V / −0.232 V) | 合う |
| 出力 (1 kHz、入力 1 Vpp。同上) | 上 約 +0.47 V・下 約 −0.42 V | +0.468 V / −0.434 V (歪み率 2.9 %) | 合う (モデルの I<sub>E</sub> が 0.90 mA で、下の限界が 0.02 V 深い) |

</details>

エミッタ電圧が 0.07 V 高いのはモデルの V<sub>BE</sub> の差で、1 割以内。実物の 2SC1815 でも V<sub>BE</sub> は 0.6〜0.7 V の間で個体と温度によって動くので、
「約 0.8〜0.9 V」と読めばよい。

## 出典

自作。

参考: [エミッタフォロワ (Wikipedia)](https://ja.wikipedia.org/wiki/エミッタフォロワ)、[Lessons in Electric Circuits Vol. III 第 4 章 Bipolar junction transistors](https://www.ibiblio.org/kuphaldt/electricCircuits/Semi/SEMI_4.html)
