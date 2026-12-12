---
book: denken
chapter: 7
id: 7-2
title: 倍率器 — 電圧計の測定範囲を広げる
tier: 50
source: 自作
board: BB
---

# 7-2 倍率器 — 電圧計の測定範囲を広げる

電圧計の中身は検流計 (小さい電流までしか測れない) で、そこに**倍率器**
(高い抵抗) を直列に入れて、測れる電圧の範囲を広げる。分流器 (7-1) が並列・
低い抵抗だったのに対し、倍率器は**直列・高い抵抗**という対の関係になる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| R_m = r_g × (n − 1) | 測定範囲を n 倍にするための倍率器の抵抗 |
| n = (r_g + R_m) / r_g | 倍率。電流は直列なのでどちらにも同じ電流が流れる |
| V_測定物 = I × (r_g + R_m) | 全体にかかる電圧。フルスケール電流 I_g のとき最大測定電圧になる |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/07-measurement/circuit/02-voltmeter-multiplier-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 倍率器
parts:
  V1: vsource 1,1 1,3 5
  Rg: resistor 1,1 5,1 1k i=I
  Rm: resistor 5,1 5,3 9.1k
  G1: ground 1,3
wires:
  - 1,3 -- 5,3
style:
  standard: jis
```

</details>

- Rg (1 kΩ (キロオーム)、I_g = 1 mA でフルスケール) が電圧計の中身 (検流計) のモデル。
  Rg の両端の電圧が、そのまま検流計の振れに対応する
- Rm (9.1 kΩ、E24 系列) が倍率器。n = (1k + 9.1k) / 1k = 10.1 倍
- V1 (5 V) は試しに測る電圧。全体 (Rg + Rm) にこの電圧がかかる

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/07-measurement/breadboard/02-voltmeter-multiplier.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  Rg: resistor c5 c10 1k
  Rm: resistor e10 e16 9k1
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, 1+, 1-, 2+, 2-]
wires:
  - AD.V+ -- +t4 red
  - +t5 -- a5 red
  - AD.GND -- -t6 black
  - AD.1+ -- +t8 red
  - AD.1- -- a10 green
  - AD.2+ -- +t12 red
  - AD.2- -- -t14 black
  - a16 -- -t16 black
```

</details>

- Rg (1 kΩ) が電圧計の中身、Rm (9.1 kΩ、表記は `9k1`) が倍率器
- CH1 は Rg の両端の差動 (検流計が読む電圧)。CH2 は V1 の電圧そのもの
  (GND 基準、確かめ用)

## 計器の設定

この題はオシロの図を付けない — 直流の量だけを見る。テスターの読みで足りる。

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V |
| Scope | CH1 = Rg の両端 (差動)、CH2 = 全体の電圧 (GND 基準) |

### オシロスコープと信号発生器

汎用の計器での読み替えは[回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md) と
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)。この題は直流なので信号発生器は使わない。

AD の CH1 は Rg の両端を差動で挟んでいる。汎用オシロでは Rg の下の端にグランドクリップを
当てられない (当てると Rm が GND に落ちる)。Rg の電圧 0.495 V は電源 5 V の 1 割しかなく、
2 本の先端で引くと 8 bit の分解能に埋もれやすい。そこで **Rg と Rm の順を入れ替え、
Rg を GND 側に置く** (図3)。試験の図 (検流計が電源側) とは上下が逆になるが、直列なので
電流 I も倍率も変わらない。CH1 の 1 本で Rg の電圧を直に読める。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/07-measurement/circuit/02-voltmeter-multiplier-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図3 汎用オシロでの測り方
parts:
  V1: vsource 2,2 2,4 5
  M2: voltmeter 4,2 4,4 l=$\mathrm{CH2}$
  Rm: resistor 4,2 7,2 9.1k i=I
  Rg: resistor 7,2 7,4 1k
  M1: voltmeter 9,2 9,4 l=$\mathrm{CH1}$
  G1: ground 2,4
wires:
  - 2,2 -- 4,2
  - 7,2 -- 9,2
  - 2,4 -- 4,4 -- 7,4 -- 9,4
style:
  standard: jis
```

</details>

- ブレッドボードは 5〜10 列に Rm (9k1)、10〜16 列に Rg (1k) を挿し替える。
  10 列が Rm と Rg のつなぎ目になる
- AD の 1+ (+t8) と 1− (a10) の線を外し、CH1 の先端を 10 列、グランドクリップを − レールに当てる。
  CH2 は先端を + レール (2+ の所)、グランドクリップを − レール
- 電源は安定化電源を 5 V、電流制限 10 mA (流れるのは 0.5 mA)
- 入力の結合は DC、Measure の Mean で読む。CH1 と CH2 の読みは「見るべき値」の表と同じ

## 見るべき値

計算値。n = (1k + 9.1k) / 1k = 10.1。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| CH2 (かけた電圧) | 5.00 V | 試しにかけた電圧 |
| CH1 (Rg の両端) | 0.495 V | 検流計の振れに対応する電圧。I = 0.495 V ÷ 1 kΩ = 0.495 mA |
| CH1 / CH2 | 0.099 (= r_g / (r_g+R_m)) | 倍率器で 1/10.1 に分圧されている |
| フルスケール (I = 1 mA) に必要な CH2 | 10.1 V | この回路が測れる電圧の上限 |

分かること:

- **倍率器が無いと、5 V を検流計に直接つないだ場合 I = 5 mA** となり、
  フルスケール (1 mA) の 5 倍で振り切れる (壊れる可能性がある)。倍率器を
  入れることで安全に測れる
- 倍率器の抵抗を大きくするほど、測れる電圧の上限は上がるが、検流計に来る
  電流 (＝振れ) は小さくなる。感度と範囲は引き換えになる

## LTspice での確かめ

`sim/02-voltmeter-multiplier.cir` で 5 V、R_m = 9.1 kΩ、R_g = 1 kΩ を直流で走らせた。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| CH1 (R_g の両端) / I | 0.495 V / 0.495 mA | 0.4950 V / 0.4950 mA | 合う |
| CH1 / CH2 | 0.099 | 0.0990 | 合う |

</details>

## 出典

自作。

参考: [倍率器 (Wikipedia)](https://ja.wikipedia.org/wiki/倍率器)、[電圧計 (Wikipedia)](https://ja.wikipedia.org/wiki/電圧計)
