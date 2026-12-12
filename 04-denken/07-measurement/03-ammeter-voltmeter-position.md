---
book: denken
chapter: 7
id: 7-3
title: 電圧計と電流計のつなぎ方で誤差が変わる (電圧計が先 / 電流計が先)
tier: 50
source: 自作
board: BB
---

# 7-3 電圧計と電流計のつなぎ方で誤差が変わる (電圧計が先 / 電流計が先)

未知の抵抗 R_x を電圧計と電流計で測るとき、つなぎ方には 2 通りある。どちらも
計器自身が理想ではない (電流計は 0 でない抵抗を持ち、電圧計は無限でない抵抗を
持つ) ので、どちらか一方の誤差が必ず乗る。切り替えスイッチ 1 つで両方を試す。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| R_測定 = R_x + R_a (電流計が先) | 電流計を R_x に直列にすると、電流計の抵抗ぶん大きく出る |
| R_測定 = R_x ∥ R_v (電圧計が先) | 電圧計を R_x に直接かけると、電圧計に漏れる電流のぶん小さく出る |
| 交点 R_x = √(R_a × R_v) | どちらの誤差も同じになる境目。R_x がこれより大きければ「電流計が先」が有利 |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/07-measurement/circuit/03-ammeter-voltmeter-position-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 電流計が先 (P に電圧計)
parts:
  V1: vsource 1,1 1,3 5
  Rlim: resistor 1,1 5,1 2k
  Ra: resistor 5,1 9,1 51 i=I
  Rx: resistor 9,1 13,1 1k
  G1: ground 1,3
  Rv: resistor 5,1 5,3 10k
wires:
  - 1,3 -- 5,3 -- 13,3
  - 13,1 -- 13,3
notes:
  - text 5,1 blue: P
  - text 9,1 blue: Q
style:
  standard: jis
  pitch: 1.3
```

</details>

- R_x (1 kΩ (キロオーム)) が測定物、R_a (51 Ω) が電流計の内部抵抗のモデル、R_v (10 kΩ) が
  電圧計の内部抵抗のモデル。実物の電流計の内部抵抗は 1 Ω に満たないが、
  つなぎ方による差を数 % の大きさで読めるように、モデルはわざと大きくしてある
- この図は**電流計が先** (電圧計 R_v が P、つまり R_a + R_x の直列全体に
  かかっている)。**電圧計が先**にするには、R_v の上側を P から Q (R_a の
  後ろ、R_x の直前) につなぎ替える — 実体配線図ではスイッチ 1 つで切り替える
- 電流計 (I の矢) は常に R_a の両端の差動で読む

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/07-measurement/breadboard/03-ammeter-voltmeter-position.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  Rlim: resistor c3 c7 2k
  Ra: resistor e7 e11 51
  Rx: resistor d11 d15 1k
  SW1: slide-switch e18(1) e19(C) e20(2)
  Rv: resistor a19 -t19 10k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, 1+, 1-, 2+, 2-]
wires:
  - AD.V+ -- +t4 red
  - +t3 -- a3 red
  - AD.GND -- -t5 black
  - AD.1+ -- a7 green
  - AD.1- -- a11 green
  - a15 -- -t15 black
  - b7 -- b18 blue
  - c11 -- c20 blue
  - AD.2+ -- b19 orange
  - AD.2- -- -t22 black
```

</details>

- SW1 はスライドスイッチで代用 (1 側が P = 電流計が先、2 側が Q = 電圧計が先)。
  実験では 1 と 2 の間で挿し替えてもよい
- CH1 (1+/1−) は R_a (電流計) の両端の差動。CH2 (2+) は R_v の手前
  (電圧計の読み、GND 基準)

## 計器の設定

この題はオシロの図を付けない — 直流の量だけを見る。テスターの読みで足りる。

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V |
| Scope | CH1 = R_a の両端 (差動、電流)、CH2 = 電圧計の読み (GND 基準) |

### オシロスコープと信号発生器

汎用の計器での読み替えは[回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md) と
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)。この題は直流なので信号発生器は使わない。

AD の CH1 は R_a (電流計のモデル) の両端を差動で挟んでいる。R_a の電圧は 80 mV ほどで、
CH2 (約 1.6 V) の 5 % ほどしかないので、2 本の先端で引くと 8 bit の分解能で読みが粗くなる。
そこで **R_a を GND 側へ移し** (R_x と R_a の順を入れ替え)、CH1 の 1 本で直に読む (図3)。
この本の [0-3 のシャント](../00-tools/03-shunt-2ch.md)と同じ考え方で、回路図は試験の図
(電流計が上) から変わる。直列の順を入れ替えただけなので、電流と R_測定 は変わらない。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/07-measurement/circuit/03-ammeter-voltmeter-position-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図3 汎用オシロでの測り方 (電流計が先)
parts:
  V1: vsource 2,2 2,6 5
  Rlim: resistor 2,2 4,2 2k
  M2: voltmeter 5,2 5,6 l=$\mathrm{CH2}$
  Rx: resistor 7,2 7,4 1k
  Ra: resistor 7,4 7,6 51 i=I
  M1: voltmeter 9,4 9,6 l=$\mathrm{CH1}$
  Rv: resistor 11,2 11,6 10k
  G1: ground 2,6
wires:
  - 4,2 -- 5,2 -- 7,2 -- 11,2
  - 7,4 -- 9,4
  - 2,6 -- 5,6 -- 7,6 -- 9,6 -- 11,6
notes:
  - text 7,2 blue: P
  - text 7,4 blue right: Q
style:
  standard: jis
  pitch: 1.3
```

</details>

- 図3 の P は R_x の上、Q は R_x と R_a の間。図3 は電流計が先で、R_v は P と GND の間
  (電流計を通らない)。**電圧計を先にするには、R_v の下の端を GND から Q へ挿し替える**
  (R_v が R_x だけにかかり、R_v の電流も R_a を通る)
- ブレッドボードは R_a (e7–e11) と R_x (d11–d15) を入れ替え、7〜11 列に R_x、11〜15 列に
  R_a を挿す。7 列が P、11 列が Q になる。スライドスイッチと b7–b18・c11–c20 の線は外し、
  R_v の上のピンを 7 列に、下のピンを − レール (電流計が先) か 11 列 (電圧計が先) に挿し替える
- CH1 の先端を 11 列、CH2 の先端を 7 列。グランドクリップはどちらも − レール。
  AD の 1+・1−・2+ の線は外す
- 電源は安定化電源 5 V、電流制限 10 mA (流れるのは 2 mA 弱)。入力の結合は DC、Measure の Mean で読む

電圧計が先のときは、電圧計の読み (R_x の両端) が CH2 − CH1 になる。計算値は次のとおり。

| 設定 | CH1 (R_a の電圧) | CH2 (P の電圧) | 電圧計の読み |
| --- | --- | --- | --- |
| 電流計が先 | 78.2 mV (1.533 mA) | 1.611 V | CH2 = 1.611 V |
| 電圧計が先 | 86.1 mV (1.689 mA) | 1.622 V | CH2 − CH1 = 1.536 V |

汎用オシロの直流の確度は数 % ある機種が多い (仕様を見る) が、電流計が先の +5.1 % も
電圧計が先の −9.1 % もそれより大きいので読み分けられる。CH1 は 20 mV/div にし、電源を切った時の
CH1 の Mean (オフセット) を引いてから電流に直す。

## 見るべき値

計算値。R_lim = 2 kΩ は電流を程よい大きさに抑えるための抵抗で、
どちらの設定でも R_測定 の値そのものには影響しない (電流計・電圧計の読みの
比だけで決まるため)。

| 設定 | CH1 (電流) | CH2 (電圧計の読み) | R_測定 (= CH2 / CH1) | 真の値 (1000 Ω) との誤差 |
| --- | --- | --- | --- | --- |
| P (電流計が先) | 1.533 mA | 1.611 V | 1051 Ω | +5.1 % |
| Q (電圧計が先) | 1.689 mA | 1.536 V | 909 Ω | −9.1 % |

分かること:

- **R_x (1 kΩ) では「電流計が先」のほうが誤差が小さい。** 交点は
  √(R_a × R_v) = √(51 × 10000) ≒ 714 Ω で、R_x (1 kΩ) はこれより大きいため
- R_x をもっと小さく (たとえば 100 Ω) すると、電圧計が先の誤差 (R_x/R_v が
  小さくなる) は減り、電流計が先の誤差 (R_a/R_x が大きくなる) は増える —
  小さい抵抗を測るときは電圧計を先にするほうが有利になる
- どちらのつなぎ方が有利かは、R_x と R_a・R_v の大小関係 (交点 √(R_a × R_v) との比べ合い) だけで決まる

## LTspice での確かめ

`sim/03-ammeter-voltmeter-position.cir` で P (電流計が先) と Q (電圧計が先) を直流で走らせた (R_a = 51 Ω、R_v = 10 kΩ)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| P CH1 / CH2 | 1.533 mA / 1.611 V | 1.533 mA / 1.611 V | 合う |
| Q CH1 / CH2 | 1.689 mA / 1.536 V | 1.689 mA / 1.536 V | 合う |
| R_測定 P / Q | 1051 / 909 Ω | 1051 / 909 Ω | 合う |

</details>

## 出典

自作。

参考: [電流計 (Wikipedia)](https://ja.wikipedia.org/wiki/電流計)、[電圧計 (Wikipedia)](https://ja.wikipedia.org/wiki/電圧計)
