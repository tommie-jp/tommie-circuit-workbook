# おまけ: 2-2 エミッタフォロアを VNA で見る — 50 kHz〜100 MHz の S21 と、入力 (S11) の等価回路

[2-2 エミッタフォロア](../02-emitter-follower.md) のおまけ。題ではないので、目次と進み具合の表には出ない。回路と部品は 2-2 のまま (VNA をつなぐときの違いは下の 1 つめの箇条)。

AD の W1・CH1・CH2 の代わりに VNA (ベクトルネットワークアナライザ。この本の標準は LiteVNA64) をつなぎ (図1)、
50 kHz〜100 MHz の通り方 (S21) を見る (図2)。NanoVNA-H4 でも同じ手順で測れる。
S21 は CH0 から出した信号のうち CH1 に届いた割合で、
dB (1-5 で見た) で表す (0 dB が 1 倍)。S11 は入力で跳ね返ってきた割合。

- `CIN` の − 側 (入力の列 4) に CH0 (アッテネータを通す)、`COUT` の − 側 (出力の列 18) に
  CH1 をつなぐ (図1)。**RL は外す** — CH1 の 50 Ω がそのまま負荷になる。ブレッドボードへは SMA-クリップのケーブルで、**芯線と外皮を組で**挿す。外皮は信号の穴のすぐ隣の
  − レールへ、線はできるだけ短く (GND の戻りが長いと 10 MHz あたりから特性が崩れる)
- VNA の出力はこの回路には大きすぎる (出力が 50 Ω を駆動するとエミッタの
  0.83 mA では下の半分が切れる)。**CH0 に 20 dB の SMA アッテネータを付け、
  付けたまま THRU で校正する** (アッテネータの分は校正で消える)
- 電源は今までどおり AD の V+ (5 V) を左端の列 1・2 へ

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/02-transistors/02-emitter-follower-vna/breadboard/README.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図1 VNA をつなぐ (芯線と外皮を組で、RL は外す)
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

図2 は、トランジスタを小信号のモデル (ハイブリッド π (パイ)) に置き換えて**計算した** S21 のグラフ
(VNA の画面ではない)。

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/02-transistors/02-emitter-follower-vna/graph/README.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図2 エミッタフォロアの S21 (計算) — 低い所で +1.5 dB、数 MHz から落ちる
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
  - ベースの広がり抵抗 (rbb′ 約 50 Ω) と C<sub>ob</sub> (VCB 約 3.5 V で 3 pF) で、入力側にも極ができる
  - SMA-クリップのリード線 (10 cm で約 80 nH) とブレッドボードの穴の浮遊容量 (1 か所 数 pF)
- 図2 の計算に使った値: Ie 0.83 mA・hFE 150・fT 40 MHz・Cob 3 pF・rbb′ 50 Ω に、クリップのリード 80 nH (入力・出力)
  と各節点の浮遊容量 5 pF を足した。リードを短くするほど高い周波数まで平らに伸びる

入力側 (S11) は、ベースから見た回路を抵抗・コンデンサ・コイルだけの等価回路に置き換えると、
VNA の画面 (図3) にそのまま描ける。CH0 から順に、クリップのリード (80 nH)、ベースの節点の浮遊容量 (5 pF)、
バイアスの R1 ∥ R2 (6.9 kΩ)、C<sub>ob</sub> (3 pF)、rbb′ とエミッタ側の抵抗 (50 Ω + RE ∥ 50 Ω ≈ 98 Ω)、
最後にトランジスタの入力 (rπ ∥ Cπ) を置く。エミッタが信号といっしょに動くので、rπ (4.7 kΩ) は
1 + gm × 47.6 Ω ≈ 2.5 倍の 11.8 kΩ に大きく、Cπ (127 pF) は 1/2.5 の 50 pF に小さく見える
(gm = Ie / 26 mV ≈ 31.9 mA/V、Cπ = gm / (2π × fT))。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/02-transistors/02-emitter-follower-vna/vna/README.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: litevna64
sweep: 50k-100M 201
title: 図3 エミッタフォロアの入力の S11 (等価回路で計算) — 低い所は Smith の右端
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

- S11 (図3) は低い周波数で Smith の右端の近く。Smith チャートは S11 をインピーダンスの地図にした図で、
  右端が開放、中心が 50 Ω、左端が短絡。周波数が上がるとトランジスタの容量で
  下 (容量性) へ回り込む
- 図2 と図3 は計算で、実測ではない。測ったら、VNA の Touchstone (`.s2p`) を題のファイルの隣に置き、
  図3 のフェンスに `data: <ファイル名>.s2p` と書くと、測った線が実線で重なる

## LTspice での確かめ

2-2 と同じ `../sim/02-emitter-follower.cir` で S21 を読んだ。Q1 のモデルも 2-2 と同じ。信号源と負荷を 50 Ω にして R<sub>L</sub> を外した VNA の配置で、クリップのリード線と浮遊容量は入れていない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| S21 (1 MHz) | +1.5 dB | +1.7 dB | 合う |
| S21 (20 MHz) | 約 −0.2 dB | +0.1 dB | 合う |
| S21 (50 MHz) | 約 −2.3 dB | −2.3 dB | 合う |
| S21 (100 MHz) | 約 −2.6 dB | −3.5 dB | 傾向は合う (図2 はリード線 80 nH と浮遊容量 5 pF を含む計算で、1 dB 違う) |

</details>

## 出典

自作。
