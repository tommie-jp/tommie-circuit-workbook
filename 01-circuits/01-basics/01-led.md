---
book: circuits
chapter: 1
id: 1-1
title: LED を点ける — 抵抗で電流を決める
tier: 50
source: 自作
board: BB
reviewed: 2026-12-05
---

# 1-1 LED を点ける — 抵抗で電流を決める

LED は電源に直につなぐと電流が流れすぎて壊れる。抵抗を 1 本はさんで電流を決める。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/circuit/01-led.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 LED と電流を決める抵抗
parts:
  V1: vsource 1,1 1,3 5
  R1: resistor 1,1 3,1 330 i=I
  D1: led 3,1 3,3 v=VF
  G1: ground 1,3
wires:
  - 1,3 -- 3,3
```

</details>

5 V のうち LED に約 2.0 V が残り、残りの 3.0 V が抵抗にかかる。
電流は 3.0 V ÷ 330 Ω ≈ **9.1 mA** になる。

## この題で確かめること

- 抵抗の両端が約 3.0 V、LED の両端が約 2.0 V になる
- 抵抗を 1 kΩ に替えると、電流が約 3 mA に減って LED が暗くなる

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| R1 | 抵抗 (1/4 W) | 330 Ω (確かめ用に 1 kΩ も) |
| D1 | LED (赤、5 mm) | V<sub>F</sub> ≈ 2.0 V |
| — | 電源 | Analog Discovery 3 の V+ (5 V)。単 3 電池 3 本の 4.5 V でもよく、そのとき電流は約 7.6 mA |

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/breadboard/01-led.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードに組む
# 上の赤いレール = +5 V、青いレール = GND
board: half
parts:
  R1: resistor b5 b10 330
  D1: led c10(A) c11(K) red i=9.1mA vf=2.0V
  PS:
    type: device
    at: top
    label: Analog Discovery 3 (Supplies)
    pins: [V+, GND]
wires:
  - PS.V+ -- +t1 red
  - PS.GND -- -t2 black
  - +t5 -- a5 red
  - a11 -- -t11 black
```

</details>

- 電源は Analog Discovery 3 (AD3) の Supplies を使う。WaveForms で V+ を 5 V にして出力を入れる。
  V+ を上の赤いレールに、GND を上の青いレールにつなぐ
- LED は足の長いほうがアノード (A)。アノードを抵抗の側に挿す。
  逆に挿すと点かない (5 V なら壊れはしない。1-4)

<details><summary>配線の細かいこと</summary>

- 同じ列の a〜e は中でつながっている (0-2)。抵抗の右の足と LED のアノードは 10 列でつながる
- 電流は全部で約 9 mA。ブレッドボードの範囲にも、AD3 の電源の目安 (USB 給電で 5 V なら 200 mA) にも収まる
- オシロスコープの図は付けない。直流の電圧と電流だけを見る題なので、テスターの読み値で足りる (オシロは 0-3)

</details>

## 見るべき値

テスターの直流電圧レンジで、抵抗と LED の両端をそれぞれ測る (0-1)。
電流は、抵抗の両端の電圧を 330 Ω で割って求める。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| 抵抗の両端の電圧 | 約 3.0 V | ÷ 330 Ω で電流 (約 9.1 mA) |
| LED の両端の電圧 | 約 2.0 V | 電流を変えてもほとんど変わらない (ダイオードの性質) |
| 抵抗を 1 kΩ に替えたときの抵抗の両端 | 約 3.0 V | 電流は約 3 mA に減り、暗くなる |

## 詳しく — 抵抗の値の決め方

LED は光っている間、両端にほぼ一定の電圧が残る。これを**順方向電圧** V<sub>F</sub> と呼ぶ。
赤色の LED なら約 2.0 V。残りの電圧 (V − V<sub>F</sub>) が抵抗にかかるので、抵抗の値は次の式で決める。

R = (V − V<sub>F</sub>) / I

電源 5 V、V<sub>F</sub> ≈ 2.0 V で 10 mA 流したいなら、R = (5 − 2.0) / 10 mA = 300 Ω (オーム)。
300 Ω は売っていないので、近くて手に入りやすい 330 Ω (E12 系列。0-4) を使う。
電流は (5 − 2.0) / 330 ≈ 9.1 mA になる。

## LTspice での確かめ

`sim/01-led.cir` で図1 を解いた。本文の数字はすべて合う。

<details><summary>結果の表</summary>

LED は 02-transistors と同じ仮定のモデル (V<sub>F</sub> 約 2.0 V @ 9 mA。実測ではない)。

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 抵抗の両端 (330 Ω) | 約 3.0 V | 3.00 V | 合う |
| LED の両端 | 約 2.0 V | 2.00 V | 合う |
| 電流 (330 Ω) | 約 9.1 mA | 9.08 mA | 合う |
| 抵抗を 1 kΩ にしたときの抵抗の両端・電流 | 約 3.0 V・約 3 mA | 3.06 V・3.06 mA (V<sub>F</sub> は 1.94 V に下がる) | 合う |

</details>

## 出典

自作。

参考: [発光ダイオード (Wikipedia)](https://ja.wikipedia.org/wiki/発光ダイオード)、[オームの法則 (Wikipedia)](https://ja.wikipedia.org/wiki/オームの法則)
