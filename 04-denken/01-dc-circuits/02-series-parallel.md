---
book: denken
chapter: 1
id: 1-2
title: 直列・並列の合成抵抗と分圧・分流
tier: 50
source: 自作
board: BB
---

# 1-2 直列・並列の合成抵抗と分圧・分流

同じ 2 本の抵抗 (1 kΩ (キロオーム) と 2 kΩ) を、直列につなぐか並列につなぐかで、
合成抵抗も電圧・電流の分かれ方もまったく違う値になる。両方を同じ抵抗で
組んで比べる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| R = R1 + R2 (直列) | 直列の合成抵抗。個々の抵抗より必ず大きくなる |
| V1 = V × R1 / (R1 + R2) | 分圧の式。直列では抵抗の比で電圧が分かれる |
| R = R1 R2 / (R1 + R2) (並列) | 並列の合成抵抗。個々の抵抗より必ず小さくなる |
| I1 = I × R2 / (R1 + R2) | 分流の式。並列では抵抗の比が**逆**になって電流が分かれる |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/01-dc-circuits/circuit/02-series-parallel-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 直列つなぎ (分圧)
style:
  standard: jis
parts:
  B1: battery 3,1 1,1 5
  R1: resistor 3,1 5,1 1k
  R2: resistor 5,1 7,1 2k
  V1: voltmeter 3,5 5,5
  V2: voltmeter 5,7 7,7
  G1: ground 1,9
wires:
  - 1,1 -- 1,9
  - 7,1 -- 11,1
  - 11,1 -- 11,9
  - 11,9 -- 1,9
  - 3,1 -- 3,5
  - 5,1 -- 5,5
  - 5,1 -- 5,7
  - 7,1 -- 7,7
```

</details>

- B1 は 5 V の電源 (USB の 5 V か AD の Supplies。単 3 電池 3 本の 4.5 V でも可)
- B1 の電流は R1 → R2 と 1 本道を通る。V1 が R1 の両端、V2 が R2 の両端

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/01-dc-circuits/circuit/02-series-parallel-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 並列つなぎ (分流)
style:
  standard: jis
parts:
  B1: battery 1,1 1,3 5
  A0: ammeter 1,1 3,1
  A1: ammeter 5,1 5,3
  R1: resistor 5,3 5,5 1k
  A2: ammeter 9,1 9,3
  R2: resistor 9,3 9,5 2k
  G1: ground 1,3
wires:
  - 3,1 -- 9,1
  - 1,3 -- 1,5
  - 1,5 -- 5,5
  - 5,5 -- 9,5
```

</details>

- A0 が電源から出る全電流。A1・A2 がそれぞれの抵抗の枝を流れる電流

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/01-dc-circuits/breadboard/02-series-parallel-1.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図3 直列のブレッドボード
board: half
parts:
  R1: resistor a5 a10 1k
  R2: resistor a12 a17 2k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: ["1+", V+, GND, "1-"]
wires:
  - AD.V+ -- b5 red
  - d10 -- d12 orange
  - b17 -- -t17 black
  - AD.GND -- -t7 black
  - AD.1+ -- c5 blue
  - AD.1- -- c10 white
notes:
  - text: "R1 の両端 (5・10 列) と R2 の両端 (12・17 列) にテスターの電圧レンジを当てる"
  - text: "共通の電流を読むにはここ (10-12 列の橙の線) を外してテスターの電流レンジを挟む"
```

</details>

- AD の Scope の 1+ / 1− を R1 の両端 (5 列・10 列) に挿してある。テスターの電圧レンジの代わりに R1 の電圧を読める

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/01-dc-circuits/breadboard/02-series-parallel-2.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図4 並列のブレッドボード
board: half
parts:
  R1: resistor b14 b19 1k
  R2: resistor b23 b28 2k
  AM0:
    type: device
    at: top
    label: "テスター (mA、全電流)"
    pins: ["+", "-"]
  AM1:
    type: device
    at: bottom
    label: "テスター (mA、R1)"
    pins: ["+", "-"]
  AM2:
    type: device
    at: bottom
    label: "テスター (mA、R2)"
    pins: ["+", "-"]
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, V+]
wires:
  - AD.GND -- -t2 black
  - AD.V+ -- b6 red [h-10]
  - AM0.+ -- a6 orange
  - AM0.- -- b12 orange
  - d12 -- d21 orange
  - AM1.+ -- e12 orange
  - AM1.- -- e14 orange
  - AM2.+ -- e21 orange
  - AM2.- -- e23 orange
  - a19 -- -t19 black
  - a28 -- -t28 black
```

</details>

- AD の Supplies V+ = 5 V を電源に使う。電流は直列で 1.67 mA、並列で 7.5 mA で、USB 給電の Supplies の目安 (2 レールで 1 W、5 V で 200 mA) に収まる。基板を流れる電流もブレッドボードの範囲 (1 穴 200 mA) に収まる
- 図4 は 12 列が節点 (電源と AM0 の先。d 行の橙の線で 21 列へ延ばす)。
  AM1 を介して R1 が、AM2 を介して R2 がそれぞれ GND に落ちる。AM0 が全電流、AM1・AM2 が枝の電流をそのまま示す

## 計器の設定

この題の計器は Analog Discovery 3 (AD3) の Supplies (電源) とテスター。

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V。Enable してから Master Enable を入れる |
| Scope | 図3 の直列で、CH1 (1+ / 1−) を R1 の両端に。DC 結合で Measure の Average が 1.67 V |
| テスター | 直流電圧レンジ (分圧) と直流電流レンジ (分流) を、図に合わせて当て替える |

この題はオシロの図を付けない — 直流の量だけを見る (テスターの読みで足りる)。

## 見るべき値

計算値 (V = 5 V、R1 = 1 kΩ、R2 = 2 kΩ)。単 3 電池 3 本 (4.5 V) なら電圧・電流とも 0.9 倍になる。

| 配線 | 測る所 | 期待する値 |
| --- | --- | --- |
| 直列 | 合成抵抗 | 3 kΩ |
| 直列 | 電流 (共通) | 1.67 mA |
| 直列 | V1 (R1 の電圧) | 1.67 V |
| 直列 | V2 (R2 の電圧) | 3.33 V (V1 + V2 = 5 V) |
| 並列 | 合成抵抗 | 667 Ω |
| 並列 | 全電流 (A0) | 7.5 mA |
| 並列 | R1 の電流 (A1) | 5.0 mA |
| 並列 | R2 の電流 (A2) | 2.5 mA (A1 + A2 = 7.5 mA) |

分かること:

- **直列では大きいほうの抵抗 (R2) に大きい電圧が掛かる。** 分圧の比は
  抵抗の比そのもの (1 : 2 なら電圧も 1 : 2 で 1.67 V : 3.33 V)
- **並列では小さいほうの抵抗 (R1) に大きい電流が流れる。** 分流の比は
  抵抗の比の**逆** (1 : 2 の抵抗に 2 : 1 の電流)
- 並列の合成抵抗 (667 Ω) は、小さいほう (1 kΩ) よりさらに小さくなる

## LTspice での確かめ

`sim/02-series-parallel.cir` で図1・図2 を直流で走らせた。計器は理想。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 直列 電流 | 1.67 mA | 1.667 mA | 合う |
| V1 / V2 | 1.67 V / 3.33 V | 1.667 V / 3.333 V | 合う |
| 並列 A1 / A2 / A0 | 5.0 / 2.5 / 7.5 mA | 5.00 / 2.50 / 7.50 mA | 合う |

</details>

## 出典

自作。

参考: [直列回路と並列回路](https://ja.wikipedia.org/wiki/%E7%9B%B4%E5%88%97%E5%9B%9E%E8%B7%AF%E3%81%A8%E4%B8%A6%E5%88%97%E5%9B%9E%E8%B7%AF)
