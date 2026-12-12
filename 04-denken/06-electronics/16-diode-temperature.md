---
book: denken
chapter: 6
id: 6-16
title: 半導体の温度特性 — ダイオードの順電圧は約 −2 mV/°C
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 6-16 半導体の温度特性 — ダイオードの順電圧は約 −2 mV/°C

シリコンのダイオードに一定の電流を流すと、両端の電圧 (順電圧 V_F) は温度が 1 °C 上がるごとに
**約 2 mV 下がる**。温度が上がると半導体の中の電子と正孔が増え、同じ電流を少ない電圧で流せるようになるためである。
同じ 1N4148 を 2 本並べて同じ電流を流し、片方だけを温めたり冷やしたりして、2 本の順電圧の差を AD の差動入力で
直接読む。トランジスタのベースとエミッタの間 (V_BE) も同じ性質を持ち、増幅回路の動作点が温度で動く原因になる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| I = I_S(T) e^(V_F / (n V_T)) | ダイオードの式 (6-1)。飽和電流 I_S は温度でとても大きく変わる (約 10 °C で 2 倍以上) |
| dV_F / dT ≒ −(V_G0 − V_F) / T − 3k/q ≒ −2 mV/°C | 電流を一定にしたときの順電圧の温度係数。V_G0 ≒ 1.2 V はシリコンのバンドギャップの電圧、T は絶対温度 |
| ΔV = V_F(D2) − V_F(D1) ≒ −2 mV/°C × (T₂ − T₁) | 2 本の差を見ると、ばらつきの大きい V_F そのものではなく、温度の差だけが残る |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/06-electronics/circuit/16-diode-temperature.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 同じ電流を流した 2 本のダイオード。D2 だけを温める・冷やす
parts:
  VCC: vcc 5,1 5V
  R1: resistor 3,1 3,3 4.3k
  D1: diode 3,3 3,5 1N4148
  R2: resistor 7,1 7,3 4.3k
  D2: diode 7,3 7,5 1N4148
  G1: ground 5,5
wires:
  - 3,1 -- 5,1
  - 5,1 -- 7,1
  - 3,5 -- 5,5
  - 5,5 -- 7,5
notes:
  - text 1.6,3 blue: D1 (CH1)
  - text 8.3,3 blue: D2
  - text 5,2.6: CH2 は差 (D2 と D1)
style:
  standard: jis
  grid: on
```

</details>

- R1・R2 (4.3 kΩ (キロオーム)) は AD の Supplies の +5 V から、それぞれ (5 V − 0.59 V) / 4.3 kΩ = 1.03 mA を流す (計算値)。
  順電圧が数十 mV 動いても電流の変化は 1 % 以下なので、電流は一定とみなせる
- D1 は室温に置いたままの基準。D2 を指でつまむ・温かい水・氷の水で温度を変える。水に入れるときは、D2 を 20 cm ほどの
  線 2 本で基板から延ばし、薄いポリ袋に入れて足が水に触れないようにする
- CH1 は D1 の順電圧そのもの、CH2 は AD の差動入力で D2 と D1 のアノードの差を読む

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/06-electronics/breadboard/16-diode-temperature.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  R1: resistor c2 c5 4.3k
  D1: diode j5(A) -b5(K) 1N4148
  R2: resistor c9 c12 4.3k
  D2: diode j12(A) -b12(K) 1N4148
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, 2-, 1+, V+, 1-, 2+]
wires:
  - a2 -- +t2 red
  - a9 -- +t9 red
  - e5 -- f5 green
  - e12 -- f12 green
  - -t30 -- -b30 black
  - AD.GND -- -t3 black
  - AD.1+ -- a5 orange
  - AD.2- -- b5 blue
  - AD.V+ -- +t7 red
  - AD.1- -- -t8 black
  - AD.2+ -- a12 blue
```

</details>

- 2〜5 列が R1、9〜12 列が R2。どちらも左の端を赤い線で + のレール (+5 V) へ
- 5 列・12 列は緑の線で溝を渡り、下の段の j 行から D1・D2 を下の − のレール (GND) へ。カソード (帯) をレールの側に向ける
- 上下の − のレールは右端の黒い線でつなぐ
- CH1 は 1+ を 5 列、1− を GND のレール。CH2 は 2+ を 12 列 (D2)、2− を 5 列 (D1) にして差を読む

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V |
| Scope | CH1 = D1 の順電圧 (DC、100 mV/div、Offset −0.6 V)、CH2 = D2 − D1 (DC、10 mV/div)。Mode を Scan (Roll) にして 1 s/div、1 分ほど流しっぱなしで見る |
| Measure | CH1・CH2 の Average (平均を 100 回ほど) |
| 温度 | テスターの熱電対か料理用の温度計で、D2 のそばの温度 (水の温度) を読む |

手順: 1) 2 本とも室温で CH2 を読む (2 本のばらつき。数 mV) 2) D2 を指でつまんで 1 分 3) 温かい水 (約 45 °C) に 1 分
4) 氷の水 (約 0 °C) に 1 分。2)〜4) の CH2 から 1) の値を引き、温度の差で割る。

オシロの図は載せない。見るのは時間で変わらない直流の電圧 (温度ごとの順電圧) で、温度に対する変わり方を図3 のグラフにした。

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/06-electronics/graph/16-diode-temperature.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図3 1N4148 (1.03 mA) の順電圧と温度 (計算) — 傾き −1.98 mV/°C
x: 温度 °C 0..50
y: 順電圧 V 0.53..0.66
lines:
  1N4148 V: 0.590 - 0.00198 * (x - 25)
notes:
  - mark 0
  - mark 25
  - mark 33
  - mark 45
```

</details>

25 °C の 0.590 V は代用のモデルの値で、1N4148 の個体と電流で 0.55〜0.65 V ほどばらつく。傾きのほうは個体によらず
ほぼ同じになる。D2 − D1 の差を読むのは、このばらつきを打ち消すため。

### オシロスコープと信号発生器

| AD | 汎用の計器 |
| --- | --- |
| V+ | 安定化電源で 5 V。電流制限は 10 mA |
| 1+ | テスター (DC の mV の範囲) で D1 の両端を測ってもよい |
| 2+ / 2− | 汎用のオシロは差動で測れない。テスターの赤を 12 列 (D2)、黒を 5 列 (D1) に当てて mV を読む。テスターは GND から浮いているので差をそのまま測れ、1 mV まで読めれば十分 |

順電圧の変化はゆっくりなので、この題はオシロよりテスターのほうが読みやすい。

## 見るべき値

計算値 (LTspice。1N4148 の代用のモデル)。D1 は 25 °C のまま、D2 の温度を変えた。

| D2 の温度 | V_F(D2) | CH2 = D2 − D1 | 1 °C あたり |
| --- | --- | --- | --- |
| 25 °C (室温、そろえたとき) | 0.590 V | 0 mV (+ 個体の差) | — |
| 33 °C (指でつまむ、目安) | 0.574 V | −16 mV | −1.98 mV/°C |
| 45 °C (温かい水) | 0.550 V | −40 mV | −1.99 mV/°C |
| 0 °C (氷の水) | 0.639 V | +49 mV | −1.97 mV/°C |

式で確かめる: T = 298 K、V_F = 0.59 V、V_G0 = 1.21 V とすると、−(1.21 − 0.59) / 298 − 0.26 mV = −2.3 mV/°C (目安)。
モデルの値 −1.98 mV/°C と同じ程度で、どちらも「約 −2 mV/°C」に入る。

分かること:

- **ダイオードの順電圧は温度計になる。** 傾きがほぼ一定なので、1 本を定電流で駆動して電圧を読めば温度が分かる。
  IC の中の温度センサーや、CPU の温度を測るダイオードはこの原理で、2 つの電流で測った V_F の差を使う形もある
- **トランジスタの V_BE も同じ −2 mV/°C。** 6-3 のエミッタ接地でベースの電圧を固定すると、温度が上がるにつれて
  同じ V_BE でコレクタ電流が増え、発熱でさらに温度が上がる (熱暴走)。エミッタに抵抗 R_E を入れて負帰還をかけるのは、
  この動きを抑えるためでもある
- 指でつまむと、温度は数十秒かけて上がって止まる。熱は電気より遅く、部品の温度は時定数を持って変わる

## LTspice での確かめ

`sim/16-diode-temperature.cir` で、+5 V から 4.3 kΩ を通して 1N4148 の代用モデル (10-2 と同じ IS・N。温度の係数は
SPICE の既定の EG = 1.11 eV・XTI = 3。実測ではない) に電流を流し、温度を 0 / 25 / 45 °C に替えて動作点を出した。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 25 °C の V_F / 電流 | 0.590 V / 1.03 mA | 0.5899 V / 1.026 mA | 合う |
| 0 °C の V_F | 0.639 V | 0.6393 V | 合う |
| 45 °C の V_F | 0.550 V | 0.5501 V | 合う |
| 傾き (0〜25 °C / 25〜45 °C) | −1.98 mV/°C | −1.97 / −1.99 mV/°C | 合う |

</details>

33 °C の行は、25〜45 °C の傾きから出した計算値で、LTspice では走らせていない。

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Supplies・Scope の節)。

参考: [ダイオード (Wikipedia)](https://ja.wikipedia.org/wiki/ダイオード)
