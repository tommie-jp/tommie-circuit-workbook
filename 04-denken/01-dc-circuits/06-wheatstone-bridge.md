---
book: denken
chapter: 1
id: 1-6
title: ホイートストンブリッジの平衡条件
tier: 50
source: 自作
board: BB
---

# 1-6 ホイートストンブリッジの平衡条件

4 本の抵抗をひし形につなぎ、対角線に検流計を入れる。**検流計の電流が
ちょうど 0 になるように 1 本を調整すると、4 本の抵抗の比だけから
未知の抵抗が分かる**。電源の電圧にも検流計の感度にも左右されない、
精度の良い測り方。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| R1 / R2 = R3 / Rx (平衡条件) | 検流計の電流が 0 になる条件。対辺の比が等しい |
| R3 = Rx × R1 / R2 | R1 = R2 のとき、可変抵抗 R3 の目盛りがそのまま未知抵抗 Rx |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/01-dc-circuits/circuit/06-wheatstone-bridge.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 ホイートストンブリッジ
style:
  standard: jis
parts:
  R1: resistor 9,3 5,5 1k
  R2: resistor 5,5 9,7 1k
  R3: resistor-var 9,3 13,5 5k
  Rx: resistor 13,5 9,7 3300
  GA1: galvanometer 5,5 13,5
  E1: battery 1,3 1,7 5
  G1: ground 9,7
wires:
  - 9,3 -| 1,3
  - 9,7 -| 1,7
```

</details>

- R1・R2 (ともに 1 kΩ (キロオーム)) が比較の基準の枝。R3 は 0〜5 kΩ の可変抵抗、
  Rx は値を知りたい抵抗 (ここでは 3.3 kΩ の実物を入れて確かめる)
- E1 は 5 V の電源 (USB の 5 V か AD の Supplies。単 3 電池 3 本の 4.5 V でも可)
- 検流計 GA1 が対角線 (節点 B・D の間)。R3 を回して GA1 の針が 0 になる点を探す

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/01-dc-circuits/breadboard/06-wheatstone-bridge.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードに組む
board: full
parts:
  R1: resistor c5 c10 1k
  R2: resistor d10 d15 1k
  Rx: resistor b33 b38 3300
  R3: potentiometer/trimmer d30(1) d33(W) d36(2) 5k cap=below:-2,0
  GA:
    type: device
    at: bottom
    label: "検流計"
    pins: ["+", "-"]
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND]
wires:
  - AD.V+ -- a5 red
  - AD.GND -- -t8 black
  - b5 -- b30 red
  - a15 -- -t15 black
  - a38 -- -t38 black
  - GA.+ -- e10 orange
  - GA.- -- e33 orange
```

</details>

- R1 (c 行) と R2 (d 行) が 10 列でつながり、節点 B を作る。R3 (半固定抵抗器) が節点 A
  (30 列、電源の + 側から b 行の赤い線で渡る) から分かれて節点 D (R3 のワイパー) を
  作り、Rx が節点 D から GND (38 列) へつながる
- GA (検流計) はブレッドボードの外の機器として描き、節点 B (10 列) と節点 D (R3 のワイパー、
  33 列) を直接つなぐ。ここが対角線
- R3 は 3 ピンの半固定抵抗器を**片方の端 + ワイパーの 2 本だけ**使う
  (もう片方の端は使わない。ERC が未使用のピンを言うが、これは意図した配線)
- 63 列の full サイズを使う (4 本の枝と検流計を並べるため半分のブレッドボードでは狭い)

## 計器の設定

この題の計器は Analog Discovery 3 (AD3) の Supplies (電源) とテスター。電流は 1 辺あたり 1.5 mA 前後で、USB 給電の Supplies の目安 (2 レールで 1 W、5 V で 200 mA) とブレッドボードの 1 穴 200 mA に収まる。

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V。Enable してから Master Enable を入れる |
| テスター | 直流電流レンジ (最小レンジ、µA (マイクロアンペア) まで読めるとよい)。GA の位置で読む |
| R3 | 0〜5 kΩ の半固定抵抗器。目盛りかテスターの抵抗レンジで読む |

この題はオシロの図を付けない — 直流の量だけを見る (テスターの読みで足りる)。

## 見るべき値

計算値 (E1 = 5 V、R1 = R2 = 1 kΩ、Rx = 3.3 kΩ)。節点の電圧は検流計を外したときの値。

| R3 の値 | 検流計の電流 | 節点 B の電圧 | 節点 D の電圧 |
| --- | --- | --- | --- |
| 2.0 kΩ | 0 でない (振れる) | 2.50 V | 3.11 V |
| 3.3 kΩ (平衡) | **0** | 2.50 V | 2.50 V |
| 4.5 kΩ | 0 でない (逆に振れる) | 2.50 V | 2.12 V |

分かること:

- **平衡したときの R3 の目盛りがそのまま Rx (3.3 kΩ) になる。** R1 = R2 なので
  R3 = Rx × R1 / R2 = Rx
- 平衡が取れている限り、電源の電圧 (5 V) を変えても検流計は 0 のまま
  (両方の節点電圧が電源の電圧に比例して動くだけなので、差は常に 0)
- 交流ブリッジ (7-8) も同じ考え方で、抵抗の代わりにコンデンサやコイルの
  インピーダンスを比べる

## LTspice での確かめ

`sim/06b-wheatstone-open.cir` (検流計なし) と `sim/06-wheatstone-bridge.cir` (検流計を 100 Ω の抵抗と仮定) で走らせた。検流計の内部抵抗 100 Ω は仮定で、実測ではない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 節点 B / D (R3 = 2.0 kΩ、検流計なし) | 2.50 V / 3.11 V | 2.500 V / 3.113 V | 合う |
| 節点 B / D (R3 = 3.3 kΩ) | 2.50 V / 2.50 V | 2.500 V / 2.500 V | 合う |
| 節点 B / D (R3 = 4.5 kΩ) | 2.50 V / 2.12 V | 2.500 V / 2.115 V | 合う |
| 検流計の電流 (100 Ω を付ける) | 2.0 kΩ と 4.5 kΩ で逆向きに振れ、平衡で 0 | −0.33 mA / 0 / +0.15 mA (向きは B→D を正) | 合う (向きは B と D の高低で決まる) |

</details>

## 出典

自作。

参考: [ホイートストンブリッジ](https://ja.wikipedia.org/wiki/%E3%83%9B%E3%82%A4%E3%83%BC%E3%83%88%E3%82%B9%E3%83%88%E3%83%B3%E3%83%96%E3%83%AA%E3%83%83%E3%82%B8)
