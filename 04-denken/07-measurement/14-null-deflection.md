---
book: denken
chapter: 7
id: 7-14
title: 零位法と偏位法
tier: 200
source: 自作
board: BB
---

# 7-14 零位法と偏位法

計器の測り方は 2 つに分けられる。**偏位法**は、測る量で計器の針を振らせ (偏位させ)、その振れを目盛で読む。
テスターの抵抗レンジや、電圧計・電流計で読む測り方がこれで、読みの確かさは計器の目盛と、計器の中の電源の確かさで決まる。
**零位法**は、測る量と、値の分かった量 (標準) を突き合わせ、差が 0 になるように標準を合わせる。計器は「0 かどうか」だけを
見るので、計器の目盛の確かさは要らず、読みの確かさは標準で決まる。ホイートストンブリッジ (1-6)・交流ブリッジ (7-8)・
電位差計 (7-9) は零位法、天秤も零位法である。

1 つのブリッジの回路で、同じ 4.7 kΩ (キロオーム) を 2 通りに測る。CH2 で R2 の電流を読んで「電源は 5.00 V のはず」として
抵抗を出すのが偏位法、CH1 が 0 になるまで R3 を回すのが零位法。電源の電圧を 5 V から 4.5 V に下げて、どちらが狂うかを見る。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| I = V_CH2 ÷ R2 | R2 (1 kΩ) の電圧から、右の辺の電流を読む |
| R_x (偏位法) = E_0 ÷ I − R2 | 電源を E_0 = 5.00 V と決めて抵抗を出す。テスターの抵抗レンジと同じ考え |
| V_CH1 = E (R3 ÷ (R1 + R3) − R_x ÷ (R2 + R_x)) | 検出器 (CH1、P − Q) の電圧 |
| V_CH1 = 0 ⇔ R_x = R2 R3 ÷ R1 | 零位法。平衡の条件に E は入らない |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/07-measurement/circuit/14-null-deflection.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 1 つの回路で零位法 (CH1) と偏位法 (CH2) を比べる
parts:
  V1: vsource 1,2 1,8 5
  R1: resistor 4,2 4,5 1k
  R3: resistor-var 4,5 4,8 10k
  M1: voltmeter 5,5 7,5 l=$\mathrm{CH1}$
  R2: resistor 8,2 8,4 1k
  RX: resistor 8,5 8,8 4.7k l=$\mathrm{R_x}$
  M2: voltmeter 10.5,2 10.5,4 l=$\mathrm{CH2}$
  G1: ground 1,8
wires:
  - 1,2 -- 4,2 -- 8,2 -- 10.5,2
  - 4,5 -- 5,5
  - 7,5 -- 8,5
  - 8,4 -- 8,5
  - 8,4 -- 10.5,4
  - 1,8 -- 4,8 -- 8,8
notes:
  - text 4.4,4.6 blue: P
  - text 7.6,4.6 blue: Q
style:
  standard: jis
  pitch: 1.2
```

</details>

- V1 は AD の Supplies の V+。5.0 V と 4.5 V の 2 段にする (4.5 V は「電池が減った」ときのモデル)
- 左の辺は R1 (1 kΩ) と R3 (半固定抵抗 10 kΩ を可変抵抗として使う)、右の辺は R2 (1 kΩ) と測る R_x (4.7 kΩ)
- CH1 は P と Q の間 (差動、零位法の検出器)。CH2 は R2 の両端 (差動、偏位法の電流計)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/07-measurement/breadboard/14-null-deflection.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  R1: resistor b3 b8 1k
  R3: potentiometer/trimmer h8(1) h9(w) h10(3) 10k
  R2: resistor b14 b19 1k
  RX: resistor g19 g24 4.7k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, 1+, 2+, 1-, 2-]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t4 black
  - +t3 -- a3 red
  - e8 -- f8 green
  - j9 -- -b9 black
  - AD.1+ -- a8 green
  - +t14 -- a14 red
  - AD.2+ -- +t17 red
  - e19 -- f19 blue
  - AD.1- -- a19 blue
  - c19 -- c21 blue
  - AD.2- -- a21 blue
  - j24 -- -b24 black
  - -t29 -- -b29 black
```

</details>

- 上の + レールが V+。3 列から R1 (3〜8 列)、8 列が P で CH1 の 1+。8 列から緑の線で溝を渡って R3 の 1 番 (h8)。
  R3 のワイパー w (9 列) を下の GND のレールへ。R3 の 3 番 (h10) は使わない (1 番と w の間を可変抵抗として使う)
- 14 列から R2 (14〜19 列)、19 列が Q で CH1 の 1− と、短い青の線で 21 列へ出して CH2 の 2−。CH2 の 2+ は + レール (17 列)
- 19 列から青の線で溝を渡り、R_x (19〜24 列) を下の GND のレールへ。上と下の GND のレールは 29 列でつなぐ

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| R1・R2 | 抵抗 1/4 W | 1 kΩ (±1 % の金属皮膜。ブリッジの比の辺) |
| R3 | 半固定抵抗 | 10 kΩ (B10K)。多回転形 (10 回転) があれば合わせやすい |
| R_x | 抵抗 1/4 W | 4.7 kΩ (測る物) |
| — | 電源 | AD の V+ 5.0 V と 4.5 V (4.5 V は電源の変化のモデル。流れるのは 2 mA 以下) |

## 手順

1. **0 点を取る** — V+ を切ったまま CH1・CH2 の Average を読み、以後の読みから引く (AD3 のオシロのずれは ±10 mV。
   零位法でもこれを引かないと、0 の位置が 65 Ω ずれる)
2. V+ = 5.0 V。CH2 の Average を読み、I = CH2 ÷ 1 kΩ、R_x = 5.00 V ÷ I − 1 kΩ を出す (偏位法)
3. R3 を回して CH1 を 0 に合わせる。最後は 10 mV/div・Average 16 回で 0 ± 1 mV に入れる (零位法)
4. V+ を 4.5 V に下げる。R3 には触れずに CH1 と CH2 を読む。偏位法の答えは変わり、CH1 は 0 のまま
5. V+ を切り、R3 を回路から抜いて 1 番と w の間をテスターで測る。これが零位法の答え (R_x = R2 R3 ÷ R1 = R3)

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5.0 V、のちに 4.5 V |
| Scope | CH1 = P − Q (差動)、10 mV/div。CH2 = R2 の両端 (差動)、200 mV/div。Average を 16 回 |
| Measure | CH1・CH2 の Average |

この題はオシロの図を付けない — 見るのは直流の電圧だけ。R3 と CH1 の関係を図3 のグラフにした。

### オシロスコープと信号発生器

AD 版は CH1 も CH2 も差動。汎用オシロのグランドクリップを Q に当てると、Q が GND に落ちて R_x が短絡され、
回路が変わる ([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md))。**汎用の計器なら、検出器は
テスターの直流電圧レンジ** (200 mV レンジ、入力は GND から浮いている) を P と Q に当てる。0 を見るだけなので、
テスターの確度は問わない。偏位法の電流は、テスターの mA レンジを R2 の上に直列に入れて読む。直流電源は電流制限を
10 mA に ([0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。

## 見るべき値

計算値。R1 = R2 = 1 kΩ、R_x = 4.7 kΩ。

偏位法 (CH2 から、電源を 5.00 V として計算):

| 電源 E | CH2 (R2 の電圧) | 電流 I | 偏位法の答え R_x | 誤差 |
| --- | --- | --- | --- | --- |
| 5.0 V | 0.877 V | 0.877 mA | 4.70 kΩ | 0 |
| 4.5 V | 0.789 V | 0.789 mA | 5.33 kΩ | +13.5 % |

零位法 (CH1、R3 を変えたとき):

| R3 | CH1 (E = 5.0 V) | CH1 (E = 4.5 V) |
| --- | --- | --- |
| 4.3 kΩ | −66.2 mV | −59.6 mV |
| **4.7 kΩ** | **0** | **0** |
| 5.1 kΩ | +57.5 mV | +51.8 mV |

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/07-measurement/graph/14-null-deflection.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図3 零位法 — 電源が 5.0 V でも 4.5 V でも CH1 は R3 = 4.7 kΩ で 0
x: R3 kΩ 4..5.5
y: CH1の電圧 mV -150..150
lines:
  E 5.0V mV: 5000 * (x / (1 + x) - 4.7 / 5.7)
  E 4.5V mV: 4500 * (x / (1 + x) - 4.7 / 5.7)
notes:
  - mark 4.3
  - mark 4.7
  - mark 5.1
```

</details>

分かること:

- **偏位法の答えは、計器と電源の確かさで決まる。** 電源が 1 割下がると、同じ R_x が 13.5 % 大きく読める。
  アナログのテスターの抵抗レンジに「0 Ω 調整」のつまみがあるのは、電池の減りを測るたびに合わせ直すため
- **零位法の答えは、電源の電圧によらない。** 図3 の 2 本は同じ 4.7 kΩ で 0 を横切る。電源が変えるのは傾き (感度) だけ
- 零位法の確かさは、比べる標準 (R1・R2・R3 の値) で決まる。CH1 の目盛が数 % 狂っていても、0 は 0 なので答えは変わらない。
  要るのは 0 の近くでの感度 (5 V で 0.15 mV/Ω、R3 の 1 % が 7.2 mV)
- 偏位法は、合わせる手間が無く速い。変化する量を追う (時間で動く波形を見る) には偏位法しか使えない。
  電力量計 (7-13) やディジタル計器 (7-16) も偏位法で、確度は計器の仕様で決まる

## LTspice での確かめ

`sim/14-null-deflection.cir` で、E = 5 V と 4.5 V、R3 = 4.3・4.7・5.1 kΩ の直流の動作点を求めた (オシロの入力は開放)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| CH2 (5.0 V / 4.5 V) | 0.877 V / 0.789 V | 0.8772 V / 0.7895 V | 合う |
| 偏位法の答え (算術) | 4.70 / 5.33 kΩ | 5 ÷ 0.8772 mA − 1 k = 4.70 k、5 ÷ 0.7895 mA − 1 k = 5.33 k | 合う |
| CH1、E = 5.0 V | −66.2 / 0 / +57.5 mV | −66.20 / 0.000 / +57.52 mV | 合う |
| CH1、E = 4.5 V | −59.6 / 0 / +51.8 mV | −59.58 / 0.000 / +51.77 mV | 合う |

</details>

## 出典

自作。AD3 のオシロの確度 (±10 mV ± 0.5 %) は Digilent の
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)。

参考: [零位法 (Wikipedia)](https://ja.wikipedia.org/wiki/零位法)、[偏位法 (Wikipedia)](https://ja.wikipedia.org/wiki/偏位法)
