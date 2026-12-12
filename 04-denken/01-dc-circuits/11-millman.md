---
book: denken
chapter: 1
id: 1-11
title: ミルマンの定理 — 並列の電源の電圧
tier: 200
source: 自作
board: BB
---

# 1-11 ミルマンの定理 — 並列の電源の電圧

内部抵抗のある電源をいくつも並列につなぐと、つないだ所 (節点 P) の電圧はいくらになるか。
1-3 のようにキルヒホッフの法則で連立方程式を立てても解けるが、**枝が全部 2 つの節点の間に並んでいる**
ときは、式 1 本で答えが出る。それが**ミルマンの定理**で、「各枝の E / R の和を、各枝の 1 / R の和で割る」。
電源の無い枝 (負荷の抵抗だけ) は E = 0 の枝として分母にだけ入り、向きが逆の電源は E を負で入れる。

この題では、+5 V・3 V・−5 V の 3 つの電源と負荷 1 本を並列にし、節点 P の電圧と各枝の電流を測って、
式 1 本で出した値と比べる。負荷を外したときの値も比べる。

見るのは時間で変わらない直流の電圧と電流なので、オシロの図は付けない。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| V<sub>P</sub> = (E1/R1 + E2/R2 + E3/R3 + 0/R4) / (1/R1 + 1/R2 + 1/R3 + 1/R4) | ミルマンの定理。分子は各枝を短絡したときの電流の和、分母はコンダクタンス (1/R) の和 |
| I<sub>k</sub> = (E<sub>k</sub> − V<sub>P</sub>) / R<sub>k</sub> | 枝 k の電流 (電源から節点 P へ向かう向きを正) |
| I1 + I2 = I3 + I4 | 節点 P の電流則。式が合っていれば測った電流もこれを満たす |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/01-dc-circuits/circuit/11-millman.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 3 つの電源と負荷を節点 P に並列につなぐ
style:
  standard: jis
  pitch: 1.2
parts:
  R1: resistor 1,4 1,1 1k i=I1
  E1: battery 1,4 1,7 5
  R2: resistor 4,4 4,1 1k i=I2
  E2: battery 4,4 4,7 3
  R3: resistor 7,1 7,4 2k i=I3
  E3: battery 7,7 7,4 5
  R4: resistor 10,1 10,7 2k i=I4
  V1: voltmeter 13,1 13,7 l=$\mathrm{CH1}$
  G1: ground 7,7
wires:
  - 1,1 -- 4,1 -- 7,1 -- 10,1 -- 13,1
  - 1,7 -- 4,7 -- 7,7 -- 10,7 -- 13,7
notes:
  - text 5.5,1.5: P
```

</details>

- 上の横線が節点 P、下の横線が GND。どの枝も P と GND の間に並ぶ
- E1 は AD3 の Supplies の V+ (+5 V)、E3 は V− (−5 V。記号の + が GND 側を向く)、E2 は単 3 電池 2 本 (3 V)
- R4 は電源の無い枝 (負荷)。ミルマンの式では E = 0 の枝になる
- 矢の向きが、計算で正になる電流の向き。I3 は P から E3 (−5 V) へ流れ込む

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| E1 | 電源 | +5 V (AD3 の Supplies の V+) |
| E2 | 電池 | 3 V (単 3 電池 2 本と電池ボックス)。電源を見分けるため E1 と電圧を変える (1-3 と同じ) |
| E3 | 電源 | −5 V (AD3 の Supplies の V−)。負の電源の枝を入れるため |
| R1・R2 | 抵抗 (1/4 W) | 1 kΩ (キロオーム) |
| R3・R4 | 抵抗 (1/4 W) | 2 kΩ |

どの抵抗も 25 mW 以下で、1/4 W の定格に十分な余裕がある (R3 で 23 mW)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/01-dc-circuits/breadboard/11-millman.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードに組む
board: half
parts:
  R1: resistor b9 b15 1k
  R2: resistor c15 c21 1k cap=above
  R4: resistor d15 d25 2k
  R3: resistor g9 g15 2k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V-, V+, GND, 1-, 1+, 2-, 2+]
  E2:
    type: device
    at: top
    label: "電池 3V (E2)"
    pins: ["+", "-"]
wires:
  - AD.V- -- -b1 purple
  - AD.V+ -- +t3 red
  - AD.GND -- -t5 black
  - a9 -- +t9 red
  - AD.1+ -- a15 yellow
  - AD.1- -- -t13 black
  - e15 -- f15 green
  - j9 -- -b9 purple
  - E2.+ -- a21 red
  - AD.2+ -- b21 blue
  - AD.2- -- -t19 black
  - E2.- -- -t23 black
  - a25 -- -t25 black
```

</details>

- 上の + レールが +5 V (E1)、上の − レールが GND、下の − レールが −5 V (E3、紫の線)。下の + レールは使わない
- 15 列が節点 P。上のブロックに R1・R2・R4 と CH1、緑の線で下のブロックへ渡して R3
- R1 は 9 列を + レールへ、R3 は下の 9 列を −5 V のレールへ、R4 は 25 列を GND へ
- E2 (電池) の + は 21 列 (R2 の先)、− は GND。CH2 で E2 の実際の電圧を読む
- 枝の電流は、抵抗の両端の電圧をテスターで測って R で割る (回路を切らずに済む)

## 計器の設定

この題の計器は AD3 の Supplies と Scope、それにテスター。電流は V+ で 3.2 mA、V− で 3.4 mA で、
USB 給電の Supplies の目安 (2 レールで 1 W) とブレッドボードの 1 穴 200 mA に収まる。

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V、V− = −5 V。Enable してから Master Enable を入れる |
| Scope | CH1 = 節点 P (15 列)、CH2 = 電池 E2 の + (21 列)。どちらも DC、2 V/div、Average を読む |
| テスター | 直流電圧レンジ。R1〜R4 の両端を順に当て、電圧を R で割って電流にする |

電池の電圧は 3.0 V ちょうどとは限らない (新品は 3.2 V ほど)。CH2 で読んだ値を E2 に入れて計算し直すと、
P の電圧は CH2 の読みの 1/3 ずつ動く (E2 の係数は (1/R2) / (1/R1 + … + 1/R4) = 1/3)。

## 見るべき値

計算値 (E1 = 5 V、E2 = 3.0 V、E3 = −5 V、R1 = R2 = 1 kΩ、R3 = R4 = 2 kΩ)。

ミルマンの式の分子と分母:

| 枝 | E / R (短絡電流) | 1 / R (コンダクタンス) |
| --- | --- | --- |
| 1 (E1, R1) | 5 mA | 1 mS |
| 2 (E2, R2) | 3 mA | 1 mS |
| 3 (E3, R3) | −2.5 mA | 0.5 mS |
| 4 (R4 だけ) | 0 | 0.5 mS |
| 和 | 5.5 mA | 3.0 mS |

V<sub>P</sub> = 5.5 mA / 3.0 mS = 1.833 V。R4 を抜くと分母から 0.5 mS が減り、V<sub>P</sub> = 5.5 / 2.5 = 2.200 V。

| 測る所 | R4 あり | R4 を抜く | 測り方 |
| --- | --- | --- | --- |
| V<sub>P</sub> (CH1) | 1.833 V | 2.200 V | CH1 の Average |
| I1 (R1 の両端 ÷ 1 kΩ) | 3.167 mA | 2.800 mA | R1 の両端 3.167 V / 2.800 V |
| I2 (R2 の両端 ÷ 1 kΩ) | 1.167 mA | 0.800 mA | R2 の両端 1.167 V / 0.800 V |
| I3 (R3 の両端 ÷ 2 kΩ) | 3.417 mA | 3.600 mA | R3 の両端 6.833 V / 7.200 V |
| I4 (R4 の両端 ÷ 2 kΩ) | 0.917 mA | 0 | R4 の両端 = V<sub>P</sub> |
| 電流則 I1 + I2 − I3 − I4 | 0 | 0 | 4.333 − 4.333 = 0 / 3.600 − 3.600 = 0 |

分かること:

- **ミルマンの式は、各枝を電流源 E/R と抵抗 R の並列に置き換えて足しただけ**。電流源の和 5.5 mA が、
  並列のコンダクタンス 3.0 mS に流れ込んで V<sub>P</sub> を作る。電圧源と電流源の置き換えは 1-12 で測る
- 負荷 R4 を外すと V<sub>P</sub> が上がる。負荷も「E = 0 の電源」として分母にだけ効く
- E2 の枝は、R4 があってもなくても電池から外へ電流が出る (I2 > 0)。**V<sub>P</sub> が E2 を超えると電流が電池へ逆に流れ込み、
  一次電池を充電することになる** (液漏れや発熱のもと)。たとえば E1 を 5 V のまま R3 の枝を外すと、V<sub>P</sub> = 8 / 2.5 = 3.2 V で、
  I2 = (3.0 − 3.2) V / 1 kΩ = −0.2 mA と逆に流れる。この組み方はしない
- 同じ回路を 1-3 の電流則と電圧則で解いても同じ値になる。未知数が節点 P の電圧 1 つだけなので、ミルマンの式のほうが早い
  (節点の電圧を未知数にする**節点電圧法**を、節点 1 つの回路で書いたもの)

## LTspice での確かめ

`sim/11-millman.cir` で図1 を直流で解いた。電源と計器は理想。R4 は 2 kΩ と 1 GΩ (抜いた状態) の 2 通り。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| V<sub>P</sub> (R4 あり / 抜く) | 1.833 V / 2.200 V | 1.8333 V / 2.2000 V | 合う |
| I1 | 3.167 mA / 2.800 mA | 3.1667 mA / 2.8000 mA | 合う |
| I2 | 1.167 mA / 0.800 mA | 1.1667 mA / 0.8000 mA | 合う |
| I3 | 3.417 mA / 3.600 mA | 3.4167 mA / 3.6000 mA | 合う |
| I4 | 0.917 mA / 0 | 0.9167 mA / 2.2 nA (1 GΩ の分) | 合う |

</details>

## 出典

自作。

参考: [ミルマンの定理](https://ja.wikipedia.org/wiki/%E3%83%9F%E3%83%AB%E3%83%9E%E3%83%B3%E3%81%AE%E5%AE%9A%E7%90%86)
