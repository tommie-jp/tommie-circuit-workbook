---
book: denken
chapter: 1
id: 1-4
title: 重ね合わせの理 — 電源を 1 つずつ残して足す
tier: 50
source: 自作
board: BB
---

# 1-4 重ね合わせの理 — 電源を 1 つずつ残して足す

1-3 と同じ回路を、今度は別の解き方で解く。**電源を 1 つだけ残し、
他の電源は 0 V (電圧源は短絡) にして電流を計算する。これを電源の数だけ
繰り返し、最後に足し合わせる**。線形な回路なら、この足し算が必ず成り立つ。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| I = I' + I'' | 各電源だけを残したときの電流 I'・I'' の和が、全部の電源を入れたときの電流 I |
| 電圧源を 0 V にする → 短絡 | 電圧源は内部抵抗 0 なので、消すと素の線になる |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/01-dc-circuits/circuit/04-superposition-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 E1 だけを残す (E2 は短絡)
style:
  standard: jis
  pitch: 1.2
parts:
  E1: battery 1,1 1,5 5
  R1: resistor 1,1 3,1 400
  R3: resistor 5,1 5,5 100
  R2: resistor 7,1 9,1 200
  SH1: short 9,1 9,5
  G1: ground 5,5
wires:
  - 3,1 -- 5,1
  - 5,1 -- 7,1
  - 1,5 -- 5,5
  - 5,5 -- 9,5
```

</details>

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/01-dc-circuits/circuit/04-superposition-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 E2 だけを残す (E1 は短絡)
style:
  standard: jis
  pitch: 1.2
parts:
  SH1: short 1,1 1,5
  R1: resistor 1,1 3,1 400
  R3: resistor 5,1 5,5 100
  R2: resistor 7,1 9,1 200
  E2: battery 9,1 9,5 3
  G1: ground 5,5
wires:
  - 3,1 -- 5,1
  - 5,1 -- 7,1
  - 1,5 -- 5,5
  - 5,5 -- 9,5
```

</details>

- 図1 は 1-3 の E2 (3 V) を短絡 (素の線 SH1) に置き換えた回路
- 図2 は 1-3 の E1 (5 V) を短絡に置き換えた回路
- どちらも R1・R2 が節点で並列になり、そこに R3 がつながる形

## 実体配線図

1-3 と同じブレッドボードを使う。電源を 1 つ止める代わりに、
**電源を外してその 2 つの穴を線でつなぐ** (短絡)。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/01-dc-circuits/breadboard/04-superposition.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図3 E1 だけを残す配線 (E2 の代わりに線)
board: half
parts:
  R1a: resistor c5 c8 200
  R1b: resistor e8 e11 200
  R2: resistor c13 c18 200
  R3: resistor f15 f20 100
  AD:
    type: device
    at: top
    label: "Analog Discovery (E1)"
    pins: [V+, GND]
wires:
  - AD.V+ -- c3 red
  - AD.GND -- -t6 black
  - b11 -- b13 orange
  - d13 -- f13 green
  - g20 -- -b20 black
  - -b27 -- -t27 black
  - c20 -- -t20 black
notes:
  - text: "A1 (mA)。3 列と 5 列の間に直列に入れる"
  - text: "A3 (mA)。下段 13 列と 15 列の間に直列に入れる"
  - text: "A2 (mA)。18 列と 20 列の間に直列に入れる (使わないときは線でつなぐ)"
  - text: "E2 を外し、20 列を GND レールへ直結した (最後の黒い線)"
```

</details>

- R1 (400 Ω (オーム)) は 1-3 と同じく 200 Ω の 2 本 (R1a・R1b) の直列。電源と抵抗の値は
  1-3 の部品の表のとおり (E1 = 5 V、E2 = 3 V)
- E2 をブレッドボードから外し、E2 がつながっていた 20 列を GND レール (−t) に直結する
  (最後の 1 行)。3〜5 列・13〜15 列 (下段)・18〜20 列の隙間には引き続きテスター
  (A1・A3・A2) を直列に入れる。18〜20 列は R2 の枝なので、A2 を入れないときも
  線でつなぐ (開けたままだと R2 の枝が切れ、I2' が 0 になる)。E2 だけを残すときは、逆に E1 側 (3 列) を GND レールへ直結する

## 計器の設定

この題の計器は Analog Discovery 3 (AD3) の Supplies (電源) とテスター。E1 が Supplies の V+ (5 V)。E2 を残す測り方では E2 は単 3 電池 2 本 (3 V) で、E1 側 (3 列) を GND レールへ直結する。電流は最大でも 10.7 mA で、USB 給電の Supplies の目安 (2 レールで 1 W、5 V で 200 mA) とブレッドボードの 1 穴 200 mA に収まる。

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V (E1)。Enable してから Master Enable を入れる |
| テスター | 直流電流レンジ (mA)。1-3 と同じ隙間で、E1 のみ・E2 のみをそれぞれ測る |

この題はオシロの図を付けない — 直流の量だけを見る (テスターの読みで足りる)。

## 見るべき値

計算値。1-3 の値 (I1 = 8.57 mA、I2 = 7.14 mA、I3 = 15.71 mA) と比べる。

| 状態 | I1' (R1 の枝) | I2' (R2 の枝) | I3' (R3 の枝) |
| --- | --- | --- | --- |
| E1 だけ (図1) | 10.71 mA | −3.57 mA (E2 の枝を逆向きに流れる) | 7.14 mA |
| E2 だけ (図2) | −2.14 mA (E1 の枝を逆向きに流れる) | 10.71 mA | 8.57 mA |
| 足し合わせ | 10.71 − 2.14 = **8.57 mA** | 10.71 − 3.57 = **7.14 mA** | 7.14 + 8.57 = **15.71 mA** |

分かること:

- **足し合わせると 1-3 で測った値 (8.57 mA・7.14 mA・15.71 mA) にぴったり戻る。**
  重ね合わせの理が成り立つことが確かめられる
- 一方の電源だけを残すと、もう一方の枝には**逆向きの電流**が流れる
  (マイナスの符号)。テスターで測るときは針の振れる向き (デジタルなら
  表示のマイナス符号) に注意する
- 重ね合わせが使えるのは**線形な回路** (抵抗・コイル・コンデンサ) だけ。
  ダイオードやトランジスタが入ると使えない (6 章で扱う)

## LTspice での確かめ

`sim/04-superposition.cir` で E1 のみ・E2 のみ・両方を走らせた。計器は理想。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| E1 のみ (I1' / I2' / I3') | 10.71 / −3.57 / 7.14 mA | 10.714 / −3.571 / 7.143 mA | 合う |
| E2 のみ | −2.14 / 10.71 / 8.57 mA | −2.143 / 10.714 / 8.571 mA | 合う |
| 両方 | 8.57 / 7.14 / 15.71 mA | 8.571 / 7.143 / 15.714 mA (足し合わせと一致) | 合う |

</details>

## 出典

自作。

参考: [重ね合わせの原理](https://ja.wikipedia.org/wiki/%E9%87%8D%E3%81%AD%E5%90%88%E3%82%8F%E3%81%9B%E3%81%AE%E5%8E%9F%E7%90%86)
