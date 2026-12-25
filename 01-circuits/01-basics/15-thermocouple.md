---
book: circuits
chapter: 1
id: 1-15
title: 熱電対 — 2 種の金属で電圧
tier: 200
source: Lessons in Electric Circuits Vol. VI 第 3 章 (Thermocouple) を参考に自作
board: BB
era: 古
---

# 1-15 熱電対 — 2 種の金属で電圧

種類の違う 2 本の金属線の端を溶接してつなぎ (**測温接点**)、そこを温めると、反対側の 2 本の端 (**冷接点**) の間に小さな電圧が出る。
これを**ゼーベック効果**といい、この線の組を**熱電対**という。1-14 の電池は化学の反応で電圧を出したが、熱電対は**温度の差**で電圧を出す。
テスターの温度のレンジやオーブンの温度計の先に付いているのはたいてい K 形 (クロメルとアルメル) で、

- 電圧は**測温接点と冷接点の温度の差**で決まり、K 形は 1 °C の差で約 **41 µV** (マイクロボルト)。100 °C の差でも 4 mV ほどしかない
- 電圧の大きさは線の太さや長さによらない。金属の組と、2 つの接点の温度だけで決まる
- 冷接点 (熱電対の線がブレッドボードの金具に触れる所) も温度計の一部。冷接点が 25 °C のとき、測温接点を 25 °C にすると 0 V になる

数 mV ではテスターの mV のレンジでやっと読める。この題では LM358 の非反転増幅 (4-2) で **101 倍**にして、Analog Discovery 3 (AD3) の Scope で読む。
指でつまむ (37 °C)・湯に入れる (80 °C)・氷水に入れる (0 °C) の 3 つで、出力が温度の差に比例することを確かめる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/circuit/15-thermocouple.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 K 形熱電対 (TC) の電圧を LM358 の非反転増幅で 101 倍にする
parts:
  TC: vsource 2,4 2,6 l=$\mathrm{TC}$
  G1: ground 2,6
  U1: opamp 6,4 +up
  R2: resistor 6,7 8,7 100k
  R1: resistor 5,7.5 5,9.5 1k
  G2: ground 5,9.5
  M1: voltmeter 11,4 11,6 l=$\mathrm{CH1}$
  G3: ground 11,6
wires:
  - 2,4 |- U1.+
  - 5,7 |- U1.-
  - 5,7 -- 6,7
  - 5,7 -- 5,7.5
  - 8,7 -- 9,7
  - U1.out -- 9,4
  - 9,4 -- 9,7
  - 9,4 -- 11,4
notes:
  - text 1.2,3.3 left: 測温接点
style:
  grid: on
  pitch: 1.2
spice:
  U1: vp=5 vn=-5
```

</details>

`TC` が熱電対 (+ がクロメル、− がアルメル。− を GND に)。`U1` は LM358 の 1 回路目で、電源は AD3 の V+ (+5 V) と V− (−5 V) (図には描いていない。8 番と 4 番)。

- **利得**: 1 + `R2` / `R1` = 1 + 100 k / 1 k = **101 倍**。1 °C の差で 41 µV × 101 ≈ **4.1 mV** が出る
- **温度ごとの出力** (冷接点 25 °C。K 形の熱起電力は国際温度目盛 ITS-90 の基準の式から計算):
  80 °C は 3.267 − 1.000 = 2.267 mV → **0.229 V**、0 °C は 0 − 1.000 = −1.000 mV → **−0.101 V**、37 °C は 0.489 mV → **0.049 V**
- **0 °C で負になる**: 測温接点が冷接点より冷たいと電圧の向きが逆になる。出力を負にも振れるよう、電源を ±5 V にした
- 熱電対の長い線は 50 Hz・60 Hz の商用電源のハムを拾う。気になるときは `R2` に 0.1 µF を並列に足す (100 k × 0.1 µ で約 16 Hz から上を落とす)。温度はゆっくりしか変わらないので、速さは要らない
- **入力オフセット**: LM358 は入力に典型 2 mV (最大 7 mV) のずれ (オフセット) があり、101 倍で **約 0.2 V** になる。80 °C の信号 (0.229 V) と同じくらい大きい。
  そこで、最初に測温接点を室温 (冷接点と同じ温度) にしたときの出力を「0」と読み、以後の読みから差し引く

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/breadboard/15-thermocouple.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 LM358 の左に帰還、右に熱電対。V- は下の - レール
board: half
parts:
  U1: dip8 @ e10 LM358
  R2: resistor g6 g10 100k
  R1: resistor h11 h15 1k
  TC: sip2 @ j14
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (V+・GND・1-)
    pins: [V+, GND, 1-]
  AD1:
    type: device
    at: bottom
    label: Analog Discovery 3 (V-・1+)
    pins: [V-, 1+]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - AD.1- -- -t4 black
  - a10 -- +t10 red
  - a13 -- -t13 black
  - c11 -- c12 white
  - i6 -- i11 orange
  - g12 -- g14 green
  - a15 -- -t15 black
  - e15 -- f15 black
  - AD1.V- -- -b5 blue
  - j13 -- -b13 blue
  - AD1.1+ -- j10 orange
```

</details>

LM358 (U1) は列 10〜13。下の列の左から 1 番 (OUT1)・2 番 (IN1−)・3 番 (IN1+)・4 番 (V−)、上の列の右から 5〜8 番。

- **電源**: V+ (+5 V) を上の + レールへ、8 番 (列 10 の上) を + レールへ。**V− (−5 V) は下の − レール**に入れ (青)、4 番 (列 13 の下) をそこへ。
  下の − レールはこの図では GND ではなく **−5 V** (青の線だけがつながる)。GND は上の − レールだけ
- **使わない 2 回路目**: 5 番 (IN2+、列 13 の上) を GND へ、6 番 (IN2−) と 7 番 (OUT2) を白の線でつなぐ (ボルテージフォロワにして発振させない)
- **帰還**: `R2` を 1 番 (OUT1、列 10) と列 6 の間に挿し、列 6 を橙の線で 2 番 (IN1−、列 11) へ。`R1` は 2 番 (列 11) から列 15 (GND) へ
- **熱電対**: 2 本の線を列 14 (+、クロメル) と列 15 (−、アルメル) の j 行に挿す。列 14 を緑の線で 3 番 (IN1+、列 12) へ。列 15 は黒の線で上の GND へ渡す
- CH1 の 1+ は 1 番 (OUT1、列 10 の下)、1− は GND

熱電対の被覆の色は規格や品で違う。線の刻印か、指でつまんで出力が + に動くほうを + とする。

## 計器の設定

計器は AD3 の Supplies (V+ = +5 V、V− = −5 V) と Scope。温度はゆっくり変わるので、Scope を長い時間で回して記録計のように使う。

| 項目 | 値 |
| --- | --- |
| Supplies | V+ を +5.0 V、V− を −5.0 V |
| Scope CH1 | DC、100 mV/div |
| 時間 | 2 s/div (画面 20 s)。Mode を Scan (Screen) にして、波形を左から右へ書き続ける |
| 読み方 | 最初に測温接点を室温にして平均を読み、その値 (オフセット) を以後の読みから引く |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/scope/15-thermocouple.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 測温接点を 80 °C の湯に入れる — 出力はオフセット 0.2 V から 0.23 V 上がる (目安)
time: 2s/div
trigger: ch1 rising 205mV at -3div
ch1: {wave: = 0.202V + step(t) * 0.229V * (1 - exp(-t/1.5s)), range: 100mV/div, position: -3div}
cursors: [-4s, 10s]
measure: [vmax, vmin]
```

</details>

図3 は、LM358 のオフセットが 0.2 V (典型) の個体で、t = 0 に測温接点を湯に入れたとき。X1 が室温の読み (0.202 V)、X2 が湯の読みで、
差の **0.229 V** が 80 − 25 = 55 °C の差 (2.267 mV の 101 倍)。上がり方の速さ (時定数 1.5 s) は線の太さや接点の大きさで決まる目安。

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| TC | K 形熱電対 | テスターの温度測定用の玉形 (ビード) の品。線の先の小さな玉が測温接点 |
| U1 | オペアンプ (2 回路、DIP-8) | LM358 |
| R1 | 抵抗 (1/4 W) | 1 kΩ (キロオーム) |
| R2 | 抵抗 (1/4 W) | 100 kΩ |
| — | 電源 | AD3 の V+ (+5 V) と V− (−5 V)。出力を 0 V より下にも振るため ±5 V |
| — | 温度 | 湯 (80 °C 前後)・氷水 (0 °C)・料理用の温度計 (読みの確かめ) |

## 見るべき値

数は冷接点 (ブレッドボード) が 25 °C、オフセットを差し引いた値。冷接点の温度が違えば、その温度との差で読み替える (K 形の約 41 µV/°C)。

| 測温接点 | 熱起電力 (計算値) | 出力 − オフセット (計算値) | 分かること |
| --- | --- | --- | --- |
| 室温 (25 °C) | 0 mV | 0 V | 冷接点と同じ温度では電圧が出ない |
| 指でつまむ (約 37 °C) | 0.489 mV | 約 0.049 V | 12 °C の差でも読める |
| 80 °C の湯 | 2.267 mV | 約 0.229 V | 55 °C の差。温度計の読みと比べる |
| 氷水 (0 °C) | −1.000 mV | 約 −0.101 V | 冷接点より冷たいと向きが逆 |
| オフセット (室温の読みそのもの) | — | 典型 0.2 V (−0.7〜+0.7 V) | LM358 の入力のずれが 101 倍で見える |

80 °C と 0 °C の読みの差 (約 0.33 V) を 80 °C で割ると、1 °C あたり約 4.1 mV (熱電対で約 41 µV)。
冷接点を 0 °C の氷水に入れて測温接点を測るのが、熱電対の本来の測り方 (**冷接点補償**の始まり)。テスターの温度のレンジは、中で冷接点の温度を測って足している。

## LTspice での確かめ

`sim/15-thermocouple.cir` で、熱電対を熱起電力の電圧源 (冷接点 25 °C で 0 V・−1.000 mV・2.267 mV・3.096 mV) とし、オフセット 0 と 2 mV の 2 通りで .op を解いた。
オペアンプは 4-2 と同じ汎用モデル (LM358 相当の仮定。実測ではない)、オフセットは入力に直列の電圧源で足した。熱起電力の値は ITS-90 の K 形の式で計算した。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice (オフセット 0 / 2 mV) | 判定 |
| --- | --- | --- | --- |
| 室温 (0 mV) | 0 V / 0.2 V | 0 V / 0.202 V | 合う |
| 80 °C (2.267 mV) | 0.229 V | 0.229 V / 0.431 V | 合う (差は 0.229 V) |
| 0 °C (−1.000 mV) | −0.101 V | −0.101 V / 0.101 V | 合う |
| 100 °C (3.096 mV) | (参考) 0.313 V | 0.312 V / 0.514 V | 合う |

</details>

利得は 100.9 倍 (モデルの開ループ利得 10<sup>5</sup> の分だけ 101 より小さい)。オフセットが 2 mV だと、0 °C でも出力が正のままになる。
差し引かずに読むと、氷水を「室温より熱い」と読み違える。

## 出典

[Lessons in Electric Circuits Vol. VI 第 3 章 Thermocouple](https://www.ibiblio.org/kuphaldt/electricCircuits/Exper/EXP_3.html) を参考に、増幅とオフセットの差し引きを足して自作。

参考: [熱電対 (Wikipedia)](https://ja.wikipedia.org/wiki/熱電対)、[Thermocouple (Wikipedia)](https://en.wikipedia.org/wiki/Thermocouple)、[LM358 データシート (TI, SLOS068)](https://www.ti.com/lit/ds/symlink/lm358.pdf)
