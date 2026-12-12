---
book: denken
chapter: 3
id: 3-16
title: 直列共振の電圧拡大 — L と C の電圧が電源より大きい
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 3-16 直列共振の電圧拡大 — L と C の電圧が電源より大きい

3-5 の終わりで、共振のとき L と C の電圧が電源の電圧より大きくなるのを計算で見た。ここではそれを測る。
振幅 1 V の電源で、コイルとコンデンサの両端にそれぞれ**電源の Q 倍の電圧**が出る (電圧拡大)。
2 つは逆位相なので、足すと打ち消し合って電源の電圧に収まる。コイルの巻線抵抗 r が Q を下げることも確かめる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| f0 = 1 / (2π (π はパイ) √(LC)) | 共振周波数 |
| I0 = V / (R + r) | 共振の電流。リアクタンスは打ち消し合う |
| V_L ≈ V_C = X I0 = Q V、X = ω0 (ω はオメガ) L = 1 / (ω0 C) | L と C の電圧は電源の Q 倍 (電圧拡大) |
| Q = X / (R + r) = (1 / (R + r)) √(L / C) | 尖鋭度 (3-11)。巻線抵抗 r も R に足される |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/circuit/16-voltage-magnification.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 RLC 直列 (L と C の電圧を別々に測る)
style:
  standard: jis
  pitch: 1.2
parts:
  V1: sine 1,3 1,7 l=$\mathrm{W1}$
  R1: resistor 2,3 4,3 100
  L1: inductor 5,3 7,3 100m
  M1: voltmeter 5,1 7,1 l=$\mathrm{CH1}$
  C1: capacitor 9,3 9,7 100n
  M2: voltmeter 12,3 12,7 l=$\mathrm{CH2}$
  G1: ground 1,7
wires:
  - 1,3 -- 2,3
  - 4,3 -- 5,3
  - 5,1 -- 5,3
  - 7,1 -- 7,3
  - 7,3 -- 9,3 -- 12,3
  - 1,7 -- 9,7 -- 12,7
```

</details>

- 3-5 と同じ L1 (100 mH)・C1 (100 nF) で、f0 = 1.59 kHz、共振のリアクタンス X = 1 kΩ (キロオーム)。
  R1 を 150 Ω (オーム) から 100 Ω に下げ、Q を 10 にした
- CH1 は L1 の両端を差動で (1+ が R1 の側、1− が C1 の側)、CH2 は C1 の両端を GND 基準で読む。
  CH1 には L1 の巻線抵抗 r の電圧も入る
- C1 を GND の側に置いたので、C1 の電圧は差動にしなくても読める

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| R1 | 抵抗 (1/4 W) | 100 Ω |
| L1 | 小さなコイル | 100 mH (3-5・3-11 と同じ。例: Bourns RL622-104K、直流抵抗 235 Ω 以下) |
| C1 | フィルムコンデンサ | 100 nF (耐圧 50 V 以上。共振で 10 V の振幅が掛かる) |

電流は共振で最大 10 mA (r = 0 のとき、計算値) で、この本の目安 10 mA (0-1) にちょうど収まる。
r があれば電流はそれより小さい。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/breadboard/16-voltage-magnification.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  R1: resistor c3 c7 100
  L1: inductor/axial d7 d14 100m
  C1: capacitor/film c15 c20 100n
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, "2-", W1, "1+", "1-", "2+"]
wires:
  - AD.GND -- -t1 black
  - AD.2- -- -t2 black
  - AD.W1 -- a3 yellow
  - AD.1+ -- a7 orange
  - AD.1- -- a14 white
  - AD.2+ -- a15 blue
  - e14 -- e15 green
  - a20 -- -t20 black
```

</details>

- 3 列が W1、7 列が R1 と L1 のつなぎ目 (1+)、14 列が L1 の右 (1−)、15 列が C1 の上 (2+)、20 列が GND 側
- 14 列と 15 列は e 行の短い緑の線でつなぐ (L1 と C1 のつなぎ目)。1− と 2+ を隣の列に分け、線が交わらないようにした

## 計器の設定

計器は Analog Discovery 3 (AD3)。Scope の 1 ch は差動の入力なので、GND に落ちていない L1 の両端もそのまま読めるため。

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、Amplitude 1 V、Offset 0 V。周波数は 1.59 kHz を中心に 1.0〜2.5 kHz で振る |
| Scope | CH1 = V_L、CH2 = V_C。どちらも 5 V/div (共振で ±10 V まで振れる)。Time base 200 µs/div |
| Measure | CH1・CH2 の Amplitude と、CH1 に対する CH2 の Phase |
| Math | CH1 + CH2 (L と C を合わせた電圧。共振でほぼ 0) |

周波数を 1.59 kHz の前後で少しずつ動かし、CH2 の振幅が一番大きくなる所を f0 とする。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/scope/16-voltage-magnification.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 共振 (1.59 kHz) — V_L と V_C は電源 1 V の 10 倍で、逆位相
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1.5915kHz 10V, range: 5V/div}
ch2: {wave: sine 1.5915kHz 10V phase 180deg, range: 5V/div}
measure: [vmax, freq, phase]
```

</details>

r = 0 の理想の画面。r = 235 Ω のコイルでは、CH1 が 3.07 V、CH2 が 2.99 V まで下がり、位相差は 167° になる (計算値)。

### オシロスコープと信号発生器

汎用のオシロのグランドクリップは大地につながっているので、L1 の両端 (7 列と 14 列) を 1 本で挟めない
([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)、
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。

- CH1 の先端を 7 列 (R1 と L1 の間)、CH2 の先端を 14 列 (C1 の上)、グランドクリップは 2 本とも GND のレール。
  V_C は CH2 のまま、**V_L は Math の CH1 − CH2** で出す。共振で CH1 は電源と同じ位相の 1 V ほど
  (R1 の分だけ下がる)、CH2 は 10 V なので、差の 10 V は 8 bit でも十分読める
- W1 は FG の OUT (High-Z)、Sine、振幅 1 V (Vpp で入れる機種なら 2 Vpp)
- FG の出力の 50 Ω が R1 に足され、Q は 1000 ÷ 150 = 6.7 に下がる (r = 0 で、計算値)。V_C は 6.7 V。
  電源の電圧を FG の設定ではなく**R1 の左 (3 列) で測った電圧**にすれば、比 V_C ÷ V は R1 + 50 Ω で決まる Q と合う

## 見るべき値

計算値 (R1 = 100 Ω、L1 = 100 mH、C1 = 100 nF、W1 は振幅 1 V)。巻線抵抗 r は 0 (理想) と 235 Ω (データシートの上限) の 2 通り。

| 周波数 | 電流の振幅 (r = 0) | V_L (CH1、r = 0) | V_C (CH2、r = 0) | V_L (CH1、r = 235 Ω) | V_C (CH2、r = 235 Ω) |
| --- | --- | --- | --- | --- | --- |
| 1.0 kHz | 1.03 mA | 0.65 V | 1.64 V | 0.66 V | 1.56 V |
| 1.4 kHz | 3.62 mA | 3.19 V | 4.12 V | 2.16 V | 2.69 V |
| **1.59 kHz (f0)** | **10.0 mA** | **10.0 V** | **10.0 V** | **3.07 V** | **2.99 V** |
| 1.8 kHz | 3.76 mA | 4.25 V | 3.32 V | 2.78 V | 2.13 V |
| 2.5 kHz | 1.06 mA | 1.67 V | 0.68 V | 1.60 V | 0.64 V |

| 量 | r = 0 | r = 235 Ω |
| --- | --- | --- |
| Q = 1000 Ω ÷ (R1 + r) | 10.0 | 2.99 |
| V_C の最大 (f0 より少し低い所) | 10.01 V | 3.03 V |
| 共振での V_L と V_C の位相差 | 180° | 167° (r の電圧が V_L に入るため) |

分かること:

- **共振では L と C の電圧が電源の Q 倍になる。** 1 V の電源から 10 V が出る。それでも 2 つは逆位相で、
  足すと (Math の CH1 + CH2) ほぼ 0 になり、電源の 1 V は R1 だけに掛かる (キルヒホッフの電圧則は成り立つ)
- **Q は R + r で決まる。** 測った V_C ÷ V から Q が出て、Q から r が逆算できる
  (r = X / Q − R1)。100 mH の小さなコイルは r が大きいので、データシートの上限なら Q は 3 まで下がる
- 低い周波数では V_C、高い周波数では V_L が大きい。V_C の山は f0 より少し下 (Q = 10 なら 1.588 kHz) に来るが、
  Q が大きければ f0 との差は小さい
- 電力系統でも、直列に入ったコンデンサとリアクトルが共振に近づくと、部品の電圧が電源より大きくなる。
  部品の耐圧は電源の電圧ではなく Q 倍の電圧で選ぶ (この題の C1 も 10 V の振幅に耐える物にした)

## LTspice での確かめ

`sim/16-voltage-magnification.cir` で R1 = 100 Ω、L1 = 100 mH、C1 = 100 nF、W1 = 1 V の AC 解析を、巻線抵抗 r = 0 と 235 Ω (データシートの上限と仮定) の 2 つの回路で行った。
位相は `.meas` の符号が当てにならないので、V_L と V_C の位相差 (180° と 167°) は算術で出した。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| f0 の電流・V_L・V_C (r = 0) | 10.0 mA・10.0 V・10.0 V | 9.999 mA・9.999 V・9.999 V | 合う |
| f0 の V_L・V_C (r = 235 Ω) | 3.07 V・2.99 V | 3.066 V・2.985 V | 合う |
| 1.0 / 1.4 / 1.8 / 2.5 kHz の V_C (r = 0) | 1.64 / 4.12 / 3.32 / 0.68 V | 1.643 / 4.120 / 3.321 / 0.678 V | 合う |
| 1.0 / 1.4 / 1.8 / 2.5 kHz の V_L (r = 0) | 0.65 / 3.19 / 4.25 / 1.67 V | 0.649 / 3.188 / 4.248 / 1.672 V | 合う |
| 1.0 / 1.4 / 1.8 / 2.5 kHz の V_C (r = 235 Ω) | 1.56 / 2.69 / 2.13 / 0.64 V | 1.561 / 2.692 / 2.125 / 0.641 V | 合う |
| V_C の最大 (r = 0 / 235 Ω) | 10.01 V / 3.03 V | 10.012 V / 3.028 V | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の WaveForms リファレンスマニュアル (Wavegen・Scope の節。
機械からの取得を断るので URL は付けない)。

参考: [RLC回路](https://ja.wikipedia.org/wiki/RLC%E5%9B%9E%E8%B7%AF)、[Q値](https://ja.wikipedia.org/wiki/Q%E5%80%A4)
