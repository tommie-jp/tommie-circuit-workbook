---
book: circuits
chapter: 5
id: 5-13
title: ソーラー + スーパーキャパシタ
tier: 200
source: 自作
era: 今
---

# 5-13 ソーラー + スーパーキャパシタ

昼に太陽電池で電気をためて、暗くなったら LED を光らせる。ソーラーのガーデンライトの心臓部を、電池の代わりに**スーパーキャパシタ** (電気二重層コンデンサ、1 F) で作る。
スーパーキャパシタは何十万回でも充放電でき、化学反応を使わないので劣化が遅い。そのかわり、ためられるエネルギーは同じ大きさの電池よりずっと少なく、
放電すると電圧が下がり続ける。この題ではその性質を、充電と放電の電圧の波形で見る。

見るのは 3 つ。

1. **太陽電池はほぼ定電流の電源**。短絡電流 (約 60 mA の仮定) に近い電流を、電圧が上がってもほぼ同じだけ流す。1 F を 60 mA で充電すると、電圧は 1 秒に約 60 mV ずつ直線で上がる
   (ΔV (Δ はデルタ) = I × Δt ÷ C)
2. **ためすぎを止める**。スーパーキャパシタの定格は 5.5 V。太陽電池の開放電圧 (約 6 V) のまま掛け続けないように、5.1 V のツェナーダイオード DZ で止める
3. **放電は指数の形で下がる**。LED と 220 Ω (オーム) の負荷では、時定数 220 Ω × 1 F = 220 s ほどで、LED の順電圧 (約 1.85 V) へ近づくように下がる

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/05-power-supplies/circuit/13-solar-supercap.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 太陽電池でスーパーキャパシタを充電し、LED を光らせる
parts:
  PV1: solar 2,3 2,7 l=$\mathrm{PV1}$
  M2: voltmeter 4,3 4,7 l=$\mathrm{CH2}$
  D1: schottky 4,3 7,3 1N5819
  DZ: zener 8,7 8,3 5.1V
  C1: ecap 10,3 10,7 1F
  M1: voltmeter 12,3 12,7 l=$\mathrm{CH1}$
  SW1: switch 12,3 15,3
  R1: resistor 15,3 15,5 220
  D2: led 15,5 15,7 red
  G1: ground 2,7
wires:
  - 2,3 -- 4,3
  - 2,7 -- 4,7 -- 8,7 -- 10,7 -- 12,7 -- 15,7
  - 7,3 -- 8,3 -- 10,3 -- 12,3
style:
  grid: on
  pitch: 1.2
```

</details>

- PV1 は小型の太陽電池パネル (5 V 級。開放電圧 約 6 V・短絡電流 約 60 mA を仮定。机のライトの下での値はパネルと距離で変わる)
- D1 (1N5819、ショットキー) は逆流止め。暗くなるとパネルはただのダイオードの並びになり、C1 の電気がパネルへ戻ろうとする。D1 がそれを止める。
  順電圧はふつうのシリコンより低い約 0.3 V で、ためる電圧の損が小さい
- DZ (5.1 V、1 W) は C1 を 5.5 V の定格から守る。C1 がいっぱいになると、パネルの電流はほとんど DZ に流れる (約 49 mA × 5.1 V ≈ 0.25 W。1 W の定格の半分以下)
- C1 は 5.5 V・1 F のスーパーキャパシタ。+ と − の向きがあるので逆に挿さない
- SW1 を入れると、C1 から R1 (220 Ω) を通して赤い LED に電流が流れる (5.1 V で約 13.5 mA)
- CH1 は C1 の電圧、CH2 はパネルの電圧 (D1 の手前)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/05-power-supplies/breadboard/13-solar-supercap.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードに組む (太陽電池のパネルは基板の外)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Scope)
    pins: [2+, 2-, 1+, 1-]
  PV:
    type: device
    at: top
    label: 太陽電池パネル PV1
    pins: ["-", "+"]
  D1: schottky b4(A) b8(K) 1N5819
  DZ: zener a10(K) -t10 5.1V
  C1: capacitor/electrolytic c12(+) -t13 1F cap=below v=5.5V
  SW1: switch c16 c19
  R1: resistor b19 b23 220
  D2: led c23(A) c26(K) red i=13.5mA vf=1.9V
wires:
  - d8 -- d10 orange
  - e10 -- e12 orange
  - d12 -- d16 orange
  - a26 -- -t26 black
  - PV.+ -- a4 red
  - PV.- -- -t2 black
  - AD.2+ -- d4 yellow
  - AD.2- -- -t6 black
  - AD.1+ -- e16 green
  - AD.1- -- -t17 black
```

</details>

- パネルは基板の外に置き、+ (赤) を 4 列 (`a4`)、− (黒) を上の青いレールへ。D1 は 4 列から 8 列へ (`b4`–`b8`。帯のある側がカソードで 8 列)
- 8・10・12・16 列を橙の線でつなぐ (`d8`–`d10`、`e10`–`e12`、`d12`–`d16`)。ここが C1 の電圧の節点
- DZ はカソード (帯) を 10 列 (`a10`)、アノードを青いレールへ。C1 は + を 12 列 (`c12`)、− を青いレールへ
- SW1 (16〜19 列) の先に R1 (`b19`–`b23`) と D2 (`c23`–`c26`)、D2 のカソードを青いレールへ
- AD3 は Scope だけ使う。2+ はパネルの + (4 列)、1+ は C1 の電圧 (16 列)。1−・2− は青いレール

ブレッドボードを流れる電流はパネルの 60 mA が最大で、ブレッドボードの範囲 (1 穴 200 mA) に収まる。

## 計器の設定

計器は AD3 の Scope だけ (電源はパネル)。時間の長い波形なので、Scope の Mode を Screen にして画面を流しながら記録する。

1. 始める前に C1 を空にする。SW1 を入れて LED が消えるまで待ち、さらに 100 Ω を C1 の両端に 1 分ほど当てる
2. Scope は DC 結合、CH1・CH2 とも 1 V/div、0 V を下から 1 目盛 (−4 div)、時間軸 60 s/div。トリガは CH1 の立ち上がり 5 mV
3. パネルを机のライトか窓の光に向けると充電が始まる (t = 0)
4. 120 秒で、パネルを手か箱で覆い、同時に SW1 を入れる。あとは 600 秒まで待つ

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/05-power-supplies/scope/13-solar-supercap.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 充電 (0〜120 s) と、光を遮って LED を点けた放電 (120 s から)
time: 60s/div
trigger: ch1 rising 5mV at -5div
ch1: {wave: "= min(5.09V, 59.5mV * max(t / 1s, 0)) * (1 - step(t - 120s)) + (1.85V + 3.24V * exp(-(t - 120s) / 220s)) * step(t - 120s)", range: 1V/div, position: -4div}
ch2: {wave: "= (min(5.09V, 59.5mV * max(t / 1s, 0)) + 0.31V) * (1 - step(t - 120s))", range: 1V/div, position: -4div}
cursors: [33.6s, 348.7s]
measure: [vmax]
notes:
  - text 90s 5.09V: DZ で 5.1 V に止まる
  - text 350s 3V: C1 が LED を光らせる
```

</details>

図3 は理想 (計算) の画面で、下の LTspice の結果に合わせて描いた (パネルは仮定のモデル)。読み方は次のとおり。

- 0〜90 s: CH1 がほぼ直線で上がる。X1 (33.6 s) で 2.0 V。傾きは約 60 mV/s で、パネルの電流 ÷ 1 F そのもの。CH2 は CH1 より D1 の 0.3 V だけ上
- 90 s の後: DZ が効いて CH1 は 5.09 V で止まる。パネルの電流の行き先が C1 から DZ に替わる
- 120 s: 覆うと CH2 (パネル) は 0 V に落ちるが、D1 があるので CH1 は落ちない。SW1 で LED が点き、CH1 は指数の形で下がる。X2 (348.7 s) で 3.0 V
- 600 s で約 2.3 V。LED は 2.5 V あたり (490 s、電流 2.6 mA) でかなり暗くなる

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| PV1 | 太陽電池パネル (小型) | 5 V 級 (開放電圧 約 6 V・短絡電流 約 60 mA を仮定) |
| D1 | ショットキーダイオード | 1N5819 |
| DZ | ツェナーダイオード (1 W) | 5.1 V (1N4733A など。0.5 W 品では C1 がいっぱいのときの 0.25 W が定格の半分を超える) |
| C1 | スーパーキャパシタ (電気二重層コンデンサ) | 1 F・5.5 V、ESR 1 Ω 以下のもの (コイン形は ESR が数十 Ω のものが多く、この題には向かない) |
| SW1 | スライドスイッチ | — |
| R1 | 抵抗 (1/4 W) | 220 Ω (5.1 V のとき損失 約 32 mW) |
| D2 | LED (赤、5 mm) | V<sub>F</sub> ≈ 1.85〜2.0 V |
| — | 計器 | AD3 の Scope (1+ = C1、2+ = パネル) |

電源はパネルで、AD3 の Supplies は使わない (この題は光で充電するのが主題のため)。

## 見るべき値

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| 充電の傾き (CH1、0〜60 s) | 約 60 mV/s (2.0 V まで 34 s) | パネルの電流 ÷ C。パネルは定電流に近い |
| 5.0 V に届く時刻 | 約 93 s | 4 V を超えるとパネルの電流が少し減り、傾きが寝る (4 V で 56 mA) |
| いっぱいの電圧 (CH1) | 5.09 V | DZ が 5.5 V の定格の手前で止める |
| パネルの電圧 (CH2、いっぱいのとき) | 約 5.4 V | C1 + D1 の順電圧 0.3 V |
| 覆った直後の LED の電流 | 13.5 mA ((5.01 − 2.03) ÷ 220 Ω。LTspice の 1 秒後の電圧) | C1 が電池の代わりになる |
| 3.0 V まで下がる時間 | 229 s (覆ってから) | 時定数 約 220 s の指数の下がり方 |
| C1 にたまるエネルギー | ½ × 1 F × 5.09² ≈ 13 J | 単 3 のアルカリ電池 (数千 J) よりずっと少ない |

ガーデンライトにするには、明るさで LED を自動で点けるしかけ (8-18 の太陽電池を光センサーに使う回路) を足す。作品にまとめるのは 12-10。

## LTspice での確かめ

`sim/13-solar-supercap.cir` で図1 を 600 秒動かした。0〜120 s はパネルを 60 mA の電流源 + 開放電圧 6.0 V のダイオードとし (仮定)、
120 s で電流を 0 にして SW1 を入れる。C1 は 1 F + ESR 0.5 Ω、DZ は 1N4733A を「49 mA で 5.1 V・動作抵抗 7 Ω」に合わせた仮定、D1 は 1N5819 のモデル。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 2.0 V・4.0 V・5.0 V に届く時刻 | 34 s・69 s・93 s | 33.6 s・68.9 s・92.5 s | 本文の値は LTspice の読み |
| 充電の電流 (10 s・4 V のとき) | 60 mA・56 mA | 59.0 mA・55.6 mA | 合う |
| いっぱいの電圧 | 5.09 V | 5.089 V | 合う |
| DZ の電流 (いっぱいのとき) | 約 49 mA | 48.4 mA | 合う |
| パネルの電圧 (いっぱいのとき) | 約 5.4 V | 5.40 V | 合う |
| 覆った直後の LED の電流 | 13.5 mA | 13.5 mA | 合う |
| 3.0 V・2.5 V まで下がる時刻 | 348.7 s・490 s | 348.7 s・489.7 s | 本文の値は LTspice の読み |
| 600 s の電圧 | 約 2.3 V | 2.27 V | 合う |

</details>

図3 の放電の線は 1.85 V + 3.24 V × e<sup>−t/220 s</sup> で近似した (3.0 V の時刻は LTspice と一致、2.5 V では 0.05 V 低い)。
実物のパネルの電流は光で大きく変わるので、充電の時刻は測った値で読み替える。

## 出典

自作。

参考: [電気二重層コンデンサ (Wikipedia)](https://ja.wikipedia.org/wiki/電気二重層コンデンサ)、[太陽電池 (Wikipedia)](https://ja.wikipedia.org/wiki/太陽電池)、[ショットキーバリアダイオード (Wikipedia)](https://ja.wikipedia.org/wiki/ショットキーバリアダイオード)
