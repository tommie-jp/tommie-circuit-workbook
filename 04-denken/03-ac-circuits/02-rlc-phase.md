---
book: denken
chapter: 3
id: 3-2
title: R・L・C の電圧と電流の位相
tier: 50
source: 自作
board: BB
---

# 3-2 R・L・C の電圧と電流の位相

抵抗・コイル・コンデンサはどれも電圧と電流の**大きさの関係**はオームの
法則に似ているが、**位相 (タイミング)** の関係がまったく違う。同じ治具
(シャント抵抗で電流を電圧に変える、0-3 の形) に部品を挿し替えるだけで、
3 つの位相差を測って比べる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| R: 位相差 0° | 電圧と電流はいつも同じ向き (同位相) |
| L: 電圧が電流より 90° 進む | 電流は電圧より 90° 遅れる |
| C: 電圧が電流より 90° 遅れる | 電流は電圧より 90° 進む |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/circuit/02-rlc-phase-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 DUT の電圧と電流を同時に見る (図は R のとき)
style:
  standard: jis
  pitch: 1.2
parts:
  V1: sine 1,3 1,7 l=$\mathrm{W1}$
  Rs: resistor 1,3 4,3 10 i=I
  M2: voltmeter 1,1 4,1 l=$\mathrm{CH2}$
  M1: voltmeter 6,3 6,7 l=$\mathrm{CH1}$
  R1: resistor 8,3 8,7 1k
  G1: ground 6,7
wires:
  - 1,1 -- 1,3
  - 4,1 -- 4,3
  - 4,3 -- 6,3 -- 8,3
  - 1,7 -- 6,7 -- 8,7
```

</details>

- CH1 が DUT (R1 の位置) の両端の電圧、CH2 が Rs (シャント、10 Ω (オーム)) の両端
  = 電流に比例した電圧。**CH1 と CH2 の位相差が DUT の位相差そのもの**
  (Rs は十分小さいので、電流の位相をほぼそのまま伝える)
- R1 の場所を、抵抗 (1 kΩ) → コイル (100 mH) → コンデンサ (100 nF) の順に
  差し替えて 3 回測る。図は抵抗を入れた状態

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/breadboard/02-rlc-phase.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  Rs: resistor c5 c10 10
  R1: resistor d10 d15 1k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, W1, "2+", "1+", "2-", "1-"]
wires:
  - AD.GND -- -t2 black
  - AD.W1 -- b5 yellow [h-10]
  - AD.2+ -- a5 blue
  - AD.1+ -- b10 orange [h-10]
  - AD.2- -- a10 white
  - AD.1- -- -t12 black
  - a15 -- -t15 black
notes:
  - text: "DUT (10〜15 列)。R (1kΩ)・L (100mH)・C (100nF) を順に挿し替える"
```

</details>

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、1 kHz、Amplitude 1 V |
| Scope | CH1・CH2 とも DC 結合。Measure で CH1 に対する CH2 の Phase を読む |

L と C の 2 つの画面。電流 (CH2) は mV の桁なので、CH1 と違う V/div で大きく見せている。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/scope/02-rlc-phase-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 L — 電流 (CH2、5 mV/div) が電圧 (CH1) より 90° 遅れる
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
ch2: {wave: sine 1kHz 15.9mV phase -90deg, range: 5mV/div}
measure: [vmax, phase]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/scope/02-rlc-phase-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 C — 電流 (CH2、2 mV/div) が電圧 (CH1) より 90° 進む
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
ch2: {wave: sine 1kHz 6.28mV phase 90deg, range: 2mV/div}
measure: [vmax, phase]
```

</details>

### オシロスコープと信号発生器

AD の CH2 は Rs の両端を差動で挟むが、汎用オシロのグランドクリップは大地につながっていて挟めない
([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)、
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。Rs の電圧は 6〜16 mV と小さく、
CH1 − CH2 の引き算では 8 bit の分解能に埋もれるので、0-3 の図3 と同じく **Rs を GND 側へ移す** (図5)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/circuit/02-rlc-phase-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図5 汎用オシロでの測り方
style:
  standard: jis
  pitch: 1.2
parts:
  V1: sine 1,3 1,7 l=$\mathrm{FG}$
  M1: voltmeter 3,3 3,7 l=$\mathrm{CH1}$
  R1: resistor 5,3 5,5 1k
  Rs: resistor 7,5 7,7 10 i=I
  M2: voltmeter 9,5 9,7 l=$\mathrm{CH2}$
  G1: ground 1,7
wires:
  - 1,3 -- 3,3 -- 5,3
  - 5,5 -- 7,5 -- 9,5
  - 1,7 -- 3,7 -- 7,7 -- 9,7
```

</details>

- W1 は FG の OUT (High-Z)。1 kHz、振幅 1 V は Vpp で入れる機種なら 2 Vpp。
  CH1 の先端は FG の出力 (DUT の上)、CH2 の先端は Rs の上、グランドクリップは 2 本とも GND
- ブレッドボードは図2 から、Rs を 5〜10 列から抜いて FG の芯を 10 列へ挿す。15 列から GND のレールへの
  黒い線を外し、Rs を 15〜20 列 (c15–c20) に挿して、20 列から GND のレールへ黒い線を渡す。
  DUT は 10〜15 列のまま差し替える。CH1 の先端は 10 列、CH2 の先端は 15 列
- CH1 は DUT と Rs を合わせた電圧になる。DUT だけの電圧は Math の CH1 − CH2。CH1 をそのまま使うと、
  位相差は L で −89.1°、C で +89.6° と読める (計算値)。90° を見る題なので、この 1° 弱のずれは気にしなくてよい
- FG の出力の 50 Ω で、R (1 kΩ) のときは電流が 0.94 mA、DUT の電圧が 0.94 V に下がる (計算値)。
  L と C では 1.58 mA、0.63 mA で表とほぼ同じ
- CH2 は 5〜10 mV/div、Average を 16 回。プローブは ×1 のほうが読みやすい (0-3)

## 見るべき値

計算値 (Wavegen 振幅 1 V、1 kHz、シャント Rs = 10 Ω)。

| DUT | 電流の振幅 (CH2 ÷ 10 Ω) | CH1 (DUT の電圧) | 位相 (CH1 基準の電流) |
| --- | --- | --- | --- |
| R = 1 kΩ | 0.99 mA | 0.99 V | 0° (同位相) |
| L = 100 mH | 1.59 mA | 1.00 V | −90° (電流が電圧より 90° 遅れる) |
| C = 100 nF | 0.63 mA | 1.00 V | +90° (電流が電圧より 90° 進む) |

分かること:

- **R では電圧と電流の波形がぴったり重なる。** L と C では波形が 1/4 周期
  (90°) だけずれる
- **L と C は位相のずれる向きが逆。** L では電流が電圧の「あとから」ついてくる (遅れる)。
  C では電流が「先に」流れ出す (進む)
- この位相差が、3-3・3-4 のインピーダンスのベクトル図の元になる

## LTspice での確かめ

`sim/02-rlc-phase.cir` で 1 kHz、振幅 1 V、Rs = 10 Ω の AC 解析を行った (理想の計器)。位相は電源に対する Rs の電圧 (= 電流) の角。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| R の電流 / CH1 | 0.99 mA / 0.99 V | 0.990 mA / 0.990 V (位相 0°) | 合う |
| L の電流 / CH1 | 1.59 mA / 1.00 V | 1.591 mA / 1.000 V (−89°) | 合う |
| C の電流 / CH1 | 0.63 mA / 1.00 V | 0.628 mA / 1.000 V (+90°) | 合う |

</details>

## 出典

自作。

参考: [RLC回路](https://ja.wikipedia.org/wiki/RLC%E5%9B%9E%E8%B7%AF)、[位相](https://ja.wikipedia.org/wiki/%E4%BD%8D%E7%9B%B8)
