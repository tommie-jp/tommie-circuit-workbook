---
book: denken
chapter: 3
id: 3-18
title: 相互誘導回路の等価回路 — T 形に置き換える
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 3-18 相互誘導回路の等価回路 — T 形に置き換える

磁気で結合した 2 つのコイルは、**片方の端どうしをつなげば**、3 つのコイルを T の字に並べた回路
(T 形等価回路) に置き換えられる。左の脚が L1 − M、右の脚が L2 − M、真ん中の縦の脚が M。
2-7 の 2 つのコイル (M = 12.0 µH (マイクロヘンリー)) で 2 次側に負荷をつないで電流と電圧を測り、
次に市販のコイル 3 つで組んだ T 形でも同じ値が出ることを確かめる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| V1 = jωL1 I1 + jωM I2 (ω はオメガ)、V2 = jωM I1 + jωL2 I2 | 相互誘導の式 (I1・I2 は ● の側から入る向き) |
| T 形: 左 L1 − M、右 L2 − M、縦 M | 上の式を、共通の端を持つ 3 つのコイルで書き直した回路 |
| L1 − M = 95.9 − 12.0 = 83.9 µH | この題の T の横の脚。市販の 82 µH で組む |
| V2 (開放) = ωM I1 | 2 次側を開くと、縦の脚 M の電圧がそのまま出る (2-7) |

T 形は、2 つの巻線の片方の端どうし (図1 の下) が同じ電位になっているときだけ成り立つ。変圧器のように
1 次と 2 次が絶縁されていれば、片方の端どうしをつないでも 1 次・2 次の電流は変わらないので、つないで考えてよい。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/circuit/18-mutual-t-equivalent-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 結合した 2 つのコイル (2-7 のコイルを突き合わせる)
style:
  standard: jis
  pitch: 1.2
parts:
  V1: sine 1,3 1,8 l=$\mathrm{W1}$
  R1: resistor 2,3 4,3 150
  M1: voltmeter 2,1 4,1 l=$\mathrm{CH1}$
  L1: inductor 5,4.5 5,5.5 95.9u
  L2: inductor 8,4.5 8,5.5 95.9u
  R2: resistor 10,3 10,8 47
  M2: voltmeter 12,3 12,8 l=$\mathrm{CH2}$
  G1: ground 1,8
wires:
  - 1,3 -- 2,3
  - 2,1 -- 2,3
  - 4,1 -- 4,3
  - 4,3 -- 5,3 -- 5,4.5
  - 8,4.5 -- 8,3 -- 10,3 -- 12,3
  - 5,5.5 -- 5,8
  - 8,5.5 -- 8,8
  - 1,8 -- 5,8 -- 8,8 -- 10,8 -- 12,8
notes:
  - text 5.3,4.45 left small: 始め
  - text 8.3,4.45 left small: 始め
  - text 6.9,5.8 small: M
```

</details>

- L1・L2 は 2-7 の 100 回のコイル (95.9 µH ずつ)。筒を一直線に並べて端を突き合わせる (d = 0、k = 0.125、M = 12.0 µH)。
  「始め」は巻線の始め (試験の図の ●。2-8 で和動の向きにそろえた側)
- 2 つの巻線の下の端は、どちらも GND につながる (T 形の共通の端)
- W1 は 100 kHz・振幅 1 V。R1 (150 Ω (オーム)) は電流を読む抵抗で、CH1 が R1 の両端を差動で読む (I1 = CH1 ÷ 150 Ω)。
  CH2 は 2 次側の負荷 R2 (47 Ω) の電圧 V2

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/circuit/18-mutual-t-equivalent-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 T 形等価回路 (市販のコイル 3 つで組む)
style:
  standard: jis
  pitch: 1.2
parts:
  V1: sine 1,3 1,8 l=$\mathrm{W1}$
  R1: resistor 2,3 4,3 150
  M1: voltmeter 2,1 4,1 l=$\mathrm{CH1}$
  L3: inductor 5,3 7,3 82u
  L5: inductor 8,4 8,6 12u
  L4: inductor 9,3 11,3 82u
  R2: resistor 12,3 12,8 47
  M2: voltmeter 14,3 14,8 l=$\mathrm{CH2}$
  G1: ground 1,8
wires:
  - 1,3 -- 2,3
  - 2,1 -- 2,3
  - 4,1 -- 4,3
  - 4,3 -- 5,3
  - 7,3 -- 8,3 -- 9,3
  - 8,3 -- 8,4
  - 8,6 -- 8,8
  - 11,3 -- 12,3 -- 14,3
  - 1,8 -- 8,8 -- 12,8 -- 14,8
```

</details>

- L3 が L1 − M、L4 が L2 − M、L5 が M。計算の 83.9 µH に近い E12 の 82 µH と、M と同じ 12 µH を使う
- 3 つのコイルどうしが磁気で結合すると T 形が崩れる。ブレッドボードの上で 2 cm 以上離し、軸の向きをそろえない

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| L1・L2 | 手巻きのコイル | 2-7 の 100 回のコイル 2 つ (直径 20 mm の紙筒、φ0.3 (φ はファイ) mm を 33 mm に 100 回、95.9 µH、巻線の抵抗 1.55 Ω) |
| L3・L4 | 小さなコイル (アキシャル) | 82 µH (L1 − M = 83.9 µH の代わり。E12) |
| L5 | 小さなコイル (アキシャル) | 12 µH (M) |
| R1 | 抵抗 (1/4 W) | 150 Ω |
| R2 | 抵抗 (1/4 W) | 47 Ω |

W1 の電流は 6.1 mA (計算値) で、この本の目安 10 mA (0-1) に収まる。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/breadboard/18-mutual-t-equivalent-1.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図3 結合した 2 つのコイル (コイルはブレッドボードの外の机に置く)
board: half
parts:
  R1: resistor c3 c8 150
  R2: resistor c14 c19 47
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, "2-", "1+", W1, "1-", "2+"]
  L1:
    type: device
    at: bottom
    label: "L1 (100 回、始め ●)"
    pins: ["終", "●"]
  L2:
    type: device
    at: bottom
    label: "L2 (100 回、始め ●)"
    pins: ["●", "終"]
wires:
  - AD.GND -- -t1 black
  - AD.2- -- -t2 black
  - AD.1+ -- a3 orange
  - AD.W1 -- b3 yellow [h10]
  - AD.1- -- a8 white
  - AD.2+ -- a14 blue
  - a19 -- -t19 black
  - e8 -- f8 white
  - e14 -- f14 blue
  - L1.● -- j8 white
  - L1.終 -- -b5 black
  - L2.● -- j14 blue
  - L2.終 -- -b17 black
  - -t28 -- -b28 black
```

</details>

- 3 列が W1、8 列が R1 の右 (1− と L1 の始め)、14 列が L2 の始めと R2 (2+)。8 列と 14 列は溝の下へ渡し、
  コイルのリードを j 行に挿す
- 2 つのコイルの終わりは下の − レールへ。上下の − レールは 28 列でつなぐ

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/breadboard/18-mutual-t-equivalent-2.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図4 T 形等価回路
board: half
parts:
  R1: resistor c3 c9 150
  L3: inductor/axial d9 d14 82u
  L4: inductor/axial c14 c21 82u
  L5: inductor/axial h14 h19 12u
  R2: resistor d21 d26 47
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, "2-", "1+", W1, "1-", "2+"]
wires:
  - AD.GND -- -t1 black
  - AD.2- -- -t2 black
  - AD.1+ -- a3 orange
  - AD.W1 -- b3 yellow [h10]
  - AD.1- -- a9 white
  - AD.2+ -- a21 blue
  - a26 -- -t26 black
  - e14 -- f14 green
  - j19 -- -b19 black
  - -t29 -- -b29 black
```

</details>

- 9 列が R1 と L3 のつなぎ目、14 列が T の真ん中 (L3・L4 と、溝の下の L5)、21 列が L4 と R2 のつなぎ目 (2+)
- L5 は下の半分に置き、19 列から下の − レールへ。L3・L4 と L5 の間はブレッドボードの上でできるだけ離す

## 計器の設定

計器は Analog Discovery 3 (AD3)。Scope の 1 ch は差動なので R1 の両端をそのまま挟め、2 ch で V2 を同時に読めるため。

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、100 kHz、Amplitude 1 V |
| Scope | CH1 = R1 (500 mV/div)、CH2 = R2 (V2、20 mV/div)。Time base 2 µs/div。Average 16 回 |
| Measure | CH1・CH2 の Amplitude と、CH1 に対する CH2 の Phase |
| 手順 | 図3 で R2 あり・R2 を抜いた開放の 2 回を読み、図4 で同じ 2 回を読む |

図3 (R2 = 47 Ω) の画面。図4 でもほぼ同じ画面になる。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/scope/18-mutual-t-equivalent.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図5 R2 = 47 Ω — V2 (CH2) は 28.0 mV、I1 の分 (CH1) より 38.9° 進む
time: 2us/div
trigger: ch1 rising 0V
ch1: {wave: sine 100kHz 919mV, range: 500mV/div}
ch2: {wave: sine 100kHz 28.0mV phase 38.9deg, range: 20mV/div}
measure: [vmax, freq, phase]
```

</details>

### オシロスコープと信号発生器

汎用のオシロのグランドクリップは大地につながっているので、R1 の両端 (3 列と 8 列。図4 は 9 列) を 1 本で挟めない
([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)、
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。

- CH1 の先端を 3 列 (W1)、CH2 の先端を R1 の右 (図3 は 8 列、図4 は 9 列)。R1 の電圧は **Math の CH1 − CH2** で出す。
  V2 は 3 つ目の ch か、CH2 の先端を 14 列 (図4 は 21 列) へ移して読む
- V2 は数十 mV と小さい。×1 のプローブで 10 mV/div 以下、Average を掛ける。グランドリードの輪がコイルの
  磁束を拾うので、リードは短く、コイルから離す
- FG の出力の 50 Ω で I1 と V2 は同じ割合で 25 % ほど下がる (計算値)。V2 ÷ I1 の比は変わらないので、比で比べる

## 見るべき値

計算値 (100 kHz、W1 は振幅 1 V。コイルの巻線抵抗は各 1.55 Ω と仮定。82 µH も 1.55 Ω、12 µH は 0 Ω と仮定)。
I1 = CH1 ÷ 150 Ω。

| 測る所 | 図3 結合コイル、R2 あり | 図4 T 形、R2 あり | 図3 結合コイル、開放 | 図4 T 形、開放 |
| --- | --- | --- | --- | --- |
| CH1 (R1、振幅) | 0.919 V | 0.921 V | 0.920 V | 0.922 V |
| I1 | 6.12 mA | 6.14 mA | 6.13 mA | 6.15 mA |
| V2 (CH2、振幅) | 28.0 mV | 28.5 mV | 46.2 mV | 46.4 mV |
| CH1 に対する V2 の位相 | +38.9° | +39.4° | +90° | +90° |

分かること:

- **T 形で組んだ回路は、結合した 2 つのコイルと同じ I1・V2 を出す。** 差の 1〜2 % は 83.9 µH を 82 µH にした分
- 2 次側を開くと、T 形の右の脚 (L4) には電流が流れず、V2 は縦の脚 M の電圧 ωM I1 (46.2 mV) になる。2-7 の値と同じ
- 負荷をつなぐと V2 は 28.0 mV に下がる。T 形でみると、右の脚 L2 − M (ω(L2 − M) = 52.7 Ω) と R2 (47 Ω) で M の電圧を分けた形で、
  位相も 90° から 38.9° に変わる
- この題は k = 0.125 と結合が弱いので、2 次側に負荷をつないでも I1 はほとんど変わらない (6.13 → 6.12 mA)。
  変圧器 (第 8 章) は k ≈ 1 で、L1 − M・L2 − M は小さく (漏れインダクタンス)、M は大きい (励磁インダクタンス)。
  変圧器の等価回路は、この T 形に巻数比を入れて書いたもの
- ● の向きを片方だけ逆にすると M の符号が変わり、T の脚は L1 + M・L2 + M・−M になる。−M のコイルは
  実在しないが、式の上の等価回路としては使える (電験の問題は ● の向きで符号を読ませる)

## LTspice での確かめ

`sim/18-mutual-t-equivalent.cir` で、2-7 のコイル (L1 = L2 = 95.9 µH、k = 0.125、巻線抵抗 1.55 Ω は仮定) と、
82 µH・82 µH・12 µH の T 形 (直流抵抗は仮定) を、R2 = 47 Ω と開放 (1 GΩ) の 4 つの回路で 100 kHz の AC 解析をした。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 結合コイル、R2 あり: CH1 / V2 / 位相 | 0.919 V / 28.0 mV / +38.9° | 0.9185 V / 28.01 mV / +38.86° | 合う |
| T 形、R2 あり: CH1 / V2 / 位相 | 0.921 V / 28.5 mV / +39.4° | 0.9209 V / 28.46 mV / +39.42° | 合う |
| 結合コイル、開放: CH1 / V2 | 0.920 V / 46.2 mV | 0.9197 V / 46.18 mV | 合う |
| T 形、開放: CH1 / V2 | 0.922 V / 46.4 mV | 0.9222 V / 46.36 mV | 合う |

</details>

## 出典

自作。コイルは 2-6・2-7 のもの。計器の名前と操作は Digilent の WaveForms リファレンスマニュアル (Wavegen・Scope の節。
機械からの取得を断るので URL は付けない)。

参考: [相互インダクタンス](https://ja.wikipedia.org/wiki/%E7%9B%B8%E4%BA%92%E3%82%A4%E3%83%B3%E3%83%80%E3%82%AF%E3%82%BF%E3%83%B3%E3%82%B9)
