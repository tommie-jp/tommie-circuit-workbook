# おまけ: 2-3 エミッタ接地増幅を VNA で見る — CH1 の 50 Ω が負荷になる S21 と、入力 (S11) の等価回路

[2-3 エミッタ接地増幅](../03-common-emitter.md) のおまけ。題ではないので、目次と進み具合の表には出ない。回路と部品は 2-3 のまま (VNA をつなぐときの違いは下の 1 つめの箇条)。

AD の W1・CH1・CH2 の代わりに VNA (LiteVNA64) をつなぎ (図1)、50 kHz〜100 MHz の通り方 (S21) を見る (図2)。
S21・S11・Smith チャートの読み方と THRU の校正は [2-2 のおまけ](../02-emitter-follower-vna/README.md) と同じ。

- `CIN` の左端 (入力の列 5) に CH0 (アッテネータを通す)、`COUT` の右端 (出力の列 27) に
  CH1 をつなぐ (図1)。ブレッドボードへは SMA-クリップのケーブルで、**芯線と外皮を組で**挿す。外皮は信号の穴のすぐ隣の
  − レールへ、線はできるだけ短く (GND の戻りが長いと 10 MHz あたりから特性が崩れる)
- VNA の出力は 0 dBm (1 mW) より小さいが、機種と周波数で変わる (NanoVNA の教科書の 0-3)。
  目安に −7 dBm とすると、50 Ω に 0.28 Vpp で、この回路には大きすぎる。利得が 79 倍ある
  アンプの入力は数 mV までに抑えたい。**CH0 に 20 dB の SMA アッテネータを 2 個 (計 40 dB) 重ね、
  付けたまま THRU で校正する** (アッテネータの分は校正で消える)。40 dB でベースの振幅は約 6 mVpp
  (20 dB 1 個だと約 55 mVpp で、コレクタ電流が振り切れて波形がつぶれる)

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/02-transistors/03-common-emitter-vna/breadboard/README.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図1 VNA をつなぐ (芯線と外皮を組で)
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
    label: AD (電源)
    pins: [V+, GND]
  CH0:
    type: device
    at: top
    label: CH0 (20 dB ATT ×2 経由)
    pins: [外皮, 芯線]
  CH1:
    type: device
    at: top
    label: CH1
    pins: [芯線, 外皮]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - CH0.芯線 -- a5 yellow
  - CH0.外皮 -- -t4 black
  - CH1.芯線 -- a27 orange
  - CH1.外皮 -- -t28 black
  - +t3 -- a3 red
  - a13 -- -t13 black
  - e9 -- d19 orange [v-10]
  - +t15 -- a15 red
  - a26 -- -t26 black
```

</details>

図2 は、トランジスタを小信号のモデル (ハイブリッド π (パイ)) に置き換えて**計算した** S21 のグラフ
(VNA の画面ではない)。

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/02-transistors/03-common-emitter-vna/graph/README.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図2 エミッタ接地増幅の S21 (計算) — 低い所で +10.6 dB・位相 180°、13 MHz で −3 dB
x: 周波数 Hz log 50k..100M
y:
  - 大きさ dB
  - 位相 deg
lines:
  S21 (計算) dB:
    - 50k 10.60
    - 549.8k 10.60
    - 1.05M 10.58
    - 2.049M 10.50
    - 3.049M 10.37
    - 4.048M 10.20
    - 5.048M 9.99
    - 7.046M 9.48
    - 9.046M 8.89
    - 11.04M 8.24
    - 13.04M 7.58
    - 15.04M 6.92
    - 20.04M 5.35
    - 25.04M 3.94
    - 30.04M 2.69
    - 40.03M 0.63
    - 50.02M -1.01
    - 60.02M -2.32
    - 70.02M -3.39
    - 80.01M -4.28
    - 90M -5.04
    - 100M -5.71
  S21 の位相 (計算) deg:
    - 50k 180.0
    - 549.8k 177.2
    - 1.05M 174.6
    - 2.049M 169.5
    - 3.049M 164.5
    - 4.048M 159.7
    - 5.048M 155.0
    - 7.046M 146.3
    - 9.046M 138.4
    - 11.04M 131.4
    - 13.04M 125.2
    - 15.04M 119.7
    - 20.04M 108.2
    - 25.04M 99.0
    - 30.04M 91.2
    - 40.03M 78.2
    - 50.02M 67.0
    - 60.02M 56.5
    - 70.02M 46.2
    - 80.01M 35.9
    - 90M 25.1
    - 100M 13.8
notes:
  - level 0dB
  - level 7.6dB
  - mark 1M
  - mark 13M
  - mark 50M
```

</details>

- 0 dB の破線はスルー。S21 は低い周波数で **約 +10.6 dB
  (|S21| ≈ 3.4)、位相 180°** (反転)。オシロで見た 79 倍 (+38 dB) よりずっと小さいのは、
  **CH1 の 50 Ω が `COUT` を通してコレクタの負荷になる**から。利得は gm × (RC ∥ 50 Ω)
  = 35.8 mA/V × 48.9 Ω ≈ **1.75 倍**まで下がる
- 入力側は、CH0 の 50 Ω から見たアンプの入力インピーダンスが R1 ∥ R2 ∥ β·re
  = 6.7 kΩ ∥ 4.2 kΩ ≈ **2.6 kΩ** と高い (β (ベータ) = hFE = 150、re = 26 mV ÷ Ie ≈ 28 Ω は 2-2 で見たエミッタの中の抵抗)。50 Ω をほとんど食わないので、ベースには 50 Ω の線路に
  直につないだときの約 2 倍の電圧がかかる。S21 ≈ 2 × 1.75 ≈ 3.4 (+10.6 dB) はこの 2 つの積。
  S11 (図3) が Smith の右端の近くにいるのも、入力が高インピーダンスだから
- **低い側に角はない**。`CIN` は 50 Ω + 2.6 kΩ と組んで約 60 Hz、`COUT` は 2.2 kΩ + 50 Ω と組んで
  約 70 Hz、`CE` はエミッタから見た約 29 Ω (re と信号源の分) と組んで約 56 Hz。どれも VNA の
  下限 50 kHz よりずっと下なので、50 kHz から平ら。低い角を見たいときは AD のネットワーク
  アナライザ (1 Hz〜) を使う
- **高い側は 13 MHz で −3 dB** (+7.6 dB)、50 MHz で約 −1.0 dB (スルーより下)。位相も 180° から
  遅れていく。効くのは入力側の極:
  - 2SC1815 の fT は電流と V<sub>CE</sub> が小さいほど下がる。データシートの 80 MHz (最小) は
    V<sub>CE</sub> 10 V・I<sub>C</sub> 1 mA の値で、この回路 (0.93 mA・約 2 V) では 45 MHz 前後と仮定した。
    gm が大きいので、ベース-エミッタ間の容量 Cπ = gm / (2π fT) ≈ 127 pF と大きい
  - C<sub>ob</sub> (Cµ) は VCB 約 1.3 V で 4 pF。ミラー効果 (ベースとコレクタの間の容量が、
    利得の分だけ大きく見える現象) で (1 + gm × 48.9 Ω) ≈ 2.8 倍の約 11 pF に見える (2.2 kΩ 負荷の約 80 倍よりずっと軽い)
  - その合計をベースの広がり抵抗 (rbb′ 約 50 Ω) と信号源の 50 Ω で充電するので、
    1 / (2π × 約 100 Ω × 約 138 pF) ≈ 12 MHz あたりに極 (利得が落ち始める周波数) ができる
  - SMA-クリップのリード線 (10 cm で約 80 nH) とブレッドボードの穴の浮遊容量 (1 か所 数 pF)
- 図2 の計算に使った値: Ic 0.93 mA・hFE 150・fT 45 MHz・Cob 4 pF・rbb′ 50 Ω に、クリップのリード 80 nH (入力・出力)
  と各節点の浮遊容量 5 pF を足した。実際の落ち始めはリード線の長さと組み方で変わる

入力側 (S11) は、2-2 と同じく等価回路に置き換えて図3 に描く。CH0 から順に、クリップのリード (80 nH)、ベースの節点の浮遊容量 (5 pF)、
バイアスの R1 ∥ R2 (6.7 kΩ)、rbb′ (50 Ω)、最後にトランジスタの入力 rπ (= β / gm ≈ 4.2 kΩ) と、
Cπ にミラー効果の分を足した容量 (127 pF + 11 pF ≈ 138 pF) を並列に置く。エミッタは `CE` で交流の GND に落ちている。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/02-transistors/03-common-emitter-vna/vna/README.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: litevna64
sweep: 50k-100M 201
title: 図3 エミッタ接地増幅の入力の S11 (等価回路で計算) — 低い所は Smith の右端
dut:
  - series L 80n
  - shunt C 5p
  - shunt R 6k7
  - series R 50
  - shunt R 4k2
  - shunt C 138p
  - open
traces:
  - S11 logmag
  - S11 smith
markers:
  - 1M
  - 13M
  - 50M
```

</details>

- 図2 と図3 は計算で、実測ではない。測ったら Touchstone (`.s2p`) を題のファイルの隣に置き、図3 に `data:` で重ねる

## LTspice での確かめ

2-3 と同じ `../sim/03-common-emitter.cir` で S21 を読んだ。Q1 のモデルも 2-3 と同じ。信号源と負荷を 50 Ω にした VNA の配置 (20 dB ATT なしの小信号) で、クリップのリード線と浮遊容量は入れていない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| S21 (1 MHz、50 Ω 負荷) | +10.6 dB | +10.9 dB | 合う |
| S21 (13 MHz) | +7.6 dB (−3 dB の点) | +7.6 dB | 合う |
| S21 (50 MHz) | 約 −1.0 dB | −1.7 dB | 合う (図2 はリード線 80 nH と浮遊容量 5 pF を含む) |

</details>

## 出典

自作。
