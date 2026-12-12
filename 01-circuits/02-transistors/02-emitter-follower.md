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

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/02-transistors/breadboard/02-emitter-follower-1.svg)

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

AD の W1・CH1・CH2 の代わりに VNA (ベクトルネットワークアナライザ。この本の標準は LiteVNA64) をつなぎ (図4)、
50 kHz〜100 MHz の通り方 (S21) を見る (図5)。NanoVNA-H4 でも同じ手順で測れる。
S21 は CH0 から出した信号のうち CH1 に届いた割合で、
dB (1-5 で見た) で表す (0 dB が 1 倍)。S11 は入力で跳ね返ってきた割合。

- `CIN` の − 側 (入力の列 4) に CH0 (アッテネータを通す)、`COUT` の − 側 (出力の列 18) に
  CH1 をつなぐ (図4)。**RL は外す** — CH1 の 50 Ω がそのまま負荷になる。ブレッドボードへは SMA-クリップのケーブルで、**芯線と外皮を組で**挿す。外皮は信号の穴のすぐ隣の
  − レールへ、線はできるだけ短く (GND の戻りが長いと 10 MHz あたりから特性が崩れる)
- VNA の出力はこの回路には大きすぎる (出力が 50 Ω を駆動するとエミッタの
  0.83 mA では下の半分が切れる)。**CH0 に 20 dB の SMA アッテネータを付け、
  付けたまま THRU で校正する** (アッテネータの分は校正で消える)
- 電源は今までどおり AD の V+ (5 V) を左端の列 1・2 へ

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/02-transistors/breadboard/02-emitter-follower-2.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図4 VNA をつなぐ (芯線と外皮を組で、RL は外す)
board: half
parts:
  R1: resistor b5 b10 22k
  R2: resistor a10 -t10 10k
  CIN: capacitor/electrolytic d4(-) d10(+) 10uF v=16V
  Q1: transistor e10(B) e12(C) e14(E) 2SC1815
  RE: resistor a14 -t14 1k
  COUT: capacitor/electrolytic b14(+) b18(-) 10uF v=16V
  AD:
    type: device
    at: top
    label: AD (電源)
    pins: [V+, GND]
  CH0:
    type: device
    at: top
    label: CH0 (20 dB ATT 経由)
    pins: [外皮, 芯線]
  CH1:
    type: device
    at: top
    label: CH1
    pins: [芯線, 外皮]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - CH0.芯線 -- a4 yellow
  - CH0.外皮 -- -t3 black
  - CH1.芯線 -- a18 orange
  - CH1.外皮 -- -t19 black
  - +t5 -- a5 red
  - +t12 -- a12 red
```

</details>

図5 は、トランジスタを小信号のモデル (ハイブリッド π (パイ)) に置き換えて**計算した** S21 のグラフ
(VNA の画面ではない)。

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/02-transistors/graph/02-emitter-follower.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図5 エミッタフォロアの S21 (計算) — 低い所で +1.5 dB、数 MHz から落ちる
x: 周波数 Hz log 50k..100M
y:
  - 大きさ dB
  - 位相 deg
lines:
  S21 (計算) dB:
    - 50k 1.52
    - 549.8k 1.52
    - 1.05M 1.51
    - 2.049M 1.49
    - 3.049M 1.46
    - 4.048M 1.41
    - 5.048M 1.36
    - 7.046M 1.22
    - 9.046M 1.04
    - 11.04M 0.84
    - 13.04M 0.63
    - 15.04M 0.40
    - 20.04M -0.17
    - 25.04M -0.70
    - 30.04M -1.16
    - 40.03M -1.85
    - 50.02M -2.29
    - 60.02M -2.55
    - 70.02M -2.68
    - 80.01M -2.71
    - 90M -2.68
    - 100M -2.59
  S21 の位相 (計算) deg:
    - 50k 0.1
    - 549.8k -1.0
    - 1.05M -2.0
    - 2.049M -3.9
    - 3.049M -5.8
    - 4.048M -7.6
    - 5.048M -9.4
    - 7.046M -12.9
    - 9.046M -16.2
    - 11.04M -19.3
    - 13.04M -22.1
    - 15.04M -24.7
    - 20.04M -30.2
    - 25.04M -34.6
    - 30.04M -38.3
    - 40.03M -44.6
    - 50.02M -50.3
    - 60.02M -56.0
    - 70.02M -62.0
    - 80.01M -68.5
    - 90M -75.5
    - 100M -83.2
notes:
  - level 0dB
  - mark 1M
  - mark 20M
  - mark 50M
```

</details>

- 0 dB の破線は CH0 と CH1 を直につないだスルー。S21 はそれより上にいて、
  **低い周波数で約 +1.5 dB (|S21| ≈ 1.19)**。電圧利得は 1 倍未満なのに S21 が 1 を超えるのは、
  入力が高インピーダンス (低い周波数で約 4.4 kΩ) で CH0 の 50 Ω をほとんど食わず、出力が低い
  インピーダンス (約 32 Ω) で CH1 の 50 Ω を駆動できるから。50 Ω の線路に直につないだ
  ときの 2 倍の電圧を受け、それを 0.6 倍にして 50 Ω へ渡している — これがインピーダンス変換
- **数 MHz から落ちる**。1 MHz で +1.5 dB、20 MHz で約 0 dB (スルーと同じ)、50 MHz で約 −2.3 dB。
  理由は 3 つ重なる:
  - 2SC1815 の fT は電流と V<sub>CE</sub> が小さいほど下がる。データシートの 80 MHz (最小) は
    V<sub>CE</sub> 10 V・I<sub>C</sub> 1 mA の値で、この回路 (0.83 mA・約 4.2 V) では 40 MHz 前後と仮定した。
    (fT は電流増幅率が 1 まで下がる周波数)。周波数が上がると交流の電流増幅率 β (ベータ) が下がり、出力のインピーダンスが上がる
  - ベースの広がり抵抗 (rbb′ 約 50 Ω) と C<sub>ob</sub> (VCB 約 4 V で 3 pF) で、入力側にも極ができる
  - SMA-クリップのリード線 (10 cm で約 80 nH) とブレッドボードの穴の浮遊容量 (1 か所 数 pF)
- 図5 の計算に使った値: Ie 0.83 mA・hFE 150・fT 40 MHz・Cob 3 pF・rbb′ 50 Ω に、クリップのリード 80 nH (入力・出力)
  と各節点の浮遊容量 5 pF を足した。リードを短くするほど高い周波数まで平らに伸びる

入力側 (S11) は、ベースから見た回路を抵抗・コンデンサ・コイルだけの等価回路に置き換えると、
VNA の画面 (図6) にそのまま描ける。CH0 から順に、クリップのリード (80 nH)、ベースの節点の浮遊容量 (5 pF)、
バイアスの R1 ∥ R2 (6.9 kΩ)、C<sub>ob</sub> (3 pF)、rbb′ とエミッタ側の抵抗 (50 Ω + RE ∥ 50 Ω ≈ 98 Ω)、
最後にトランジスタの入力 (rπ ∥ Cπ) を置く。エミッタが信号といっしょに動くので、rπ (4.7 kΩ) は
1 + gm × 47.6 Ω ≈ 2.5 倍の 11.8 kΩ に大きく、Cπ (127 pF) は 1/2.5 の 50 pF に小さく見える
(gm = Ie / 26 mV ≈ 31.9 mA/V、Cπ = gm / (2π × fT))。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/02-transistors/vna/02-emitter-follower.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: litevna64
sweep: 50k-100M 201
title: 図6 エミッタフォロアの入力の S11 (等価回路で計算) — 低い所は Smith の右端
dut:
  - series L 80n
  - shunt C 5p
  - shunt R 6k9
  - shunt C 3p
  - series R 98
  - shunt R 11k8
  - shunt C 50p
  - open
traces:
  - S11 logmag
  - S11 smith
markers:
  - 1M
  - 20M
  - 50M
```

</details>

- S11 (図6) は低い周波数で Smith の右端の近く。Smith チャートは S11 をインピーダンスの地図にした図で、
  右端が開放、中心が 50 Ω、左端が短絡。周波数が上がるとトランジスタの容量で
  下 (容量性) へ回り込む
- 図5 と図6 は計算で、実測ではない。測ったら、VNA の Touchstone (`.s2p`) を題のファイルの隣に置き、
  図6 のフェンスに `data: <ファイル名>.s2p` と書くと、測った線が実線で重なる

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
f<sub>T</sub> を 40 MHz 前後 (C<sub>π</sub> ≈ 125 pF) にする容量と TF を足した。目安から作った仮定で、実測ではない)。S21 は信号源と負荷を 50 Ω にして
R<sub>L</sub> を外した VNA の配置で、クリップのリード線と浮遊容量は入れていない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| ベース電圧 | 約 1.52 V | 1.54 V | 合う |
| エミッタ電圧・I<sub>E</sub> | 0.83 V・0.83 mA | 0.90 V・0.90 mA | 近い (モデルの V<sub>BE</sub> が 0.64 V。本文は 0.7 V で見積もった) |
| 電圧利得 (1 kHz、R<sub>L</sub> = 1 kΩ) | 0.94 倍 | 0.94 倍 (−0.51 dB) | 合う |
| 出力 (1 kHz、入力 0.5 Vpp。同じモデルを過渡解析に替えて読んだ) | 約 0.47 Vpp | 0.469 Vpp (+0.236 V / −0.232 V) | 合う |
| 出力 (1 kHz、入力 1 Vpp。同上) | 上 約 +0.47 V・下 約 −0.42 V | +0.468 V / −0.434 V (歪み率 2.9 %) | 合う (モデルの I<sub>E</sub> が 0.90 mA で、下の限界が 0.02 V 深い) |
| S21 (1 MHz) | +1.5 dB | +1.7 dB | 合う |
| S21 (20 MHz) | 約 −0.2 dB | +0.1 dB | 合う |
| S21 (50 MHz) | 約 −2.3 dB | −2.3 dB | 合う |
| S21 (100 MHz) | 約 −2.6 dB | −3.5 dB | 傾向は合う (図5 はリード線 80 nH と浮遊容量 5 pF を含む計算で、1 dB 違う) |

</details>

エミッタ電圧が 0.07 V 高いのはモデルの V<sub>BE</sub> の差で、1 割以内。実物の 2SC1815 でも V<sub>BE</sub> は 0.6〜0.7 V の間で個体と温度によって動くので、
「約 0.8〜0.9 V」と読めばよい。

## 出典

自作。

参考: [エミッタフォロワ (Wikipedia)](https://ja.wikipedia.org/wiki/エミッタフォロワ)、[Lessons in Electric Circuits Vol. III 第 4 章 Bipolar junction transistors](https://www.ibiblio.org/kuphaldt/electricCircuits/Semi/SEMI_4.html)
