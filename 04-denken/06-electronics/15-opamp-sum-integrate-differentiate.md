---
book: denken
chapter: 6
id: 6-15
title: OP アンプの加算・積分・微分
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 6-15 OP アンプの加算・積分・微分

6-4 の反転増幅は、− 入力が仮想接地 (0 V) になるので、入力の抵抗に流れる電流 v / R がそのまま帰還の素子に
流れる。この性質を使うと、**入力の抵抗を 2 本にすれば電流が足されて加算**、**帰還の抵抗をコンデンサに替えれば
電流が電荷として溜まって積分**、**入力の抵抗をコンデンサに替えれば電流が電圧の変化に比例して微分**になる。
4 回路入りの OP アンプ LM324 の 3 回路で、この 3 つを並べて組み、波形で確かめる。5-7 の CR・RC 回路と違い、
出力が小さくならず、式どおりの「微分」「積分」に近い形になる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| v_out = −R_f (v₁ / R₁ + v₂ / R₂) | 加算。R₁ = R_f なら v₁ はそのまま、R₂ = 10 R_f なら v₂ は 1/10 の重みで足される |
| v_out = −(1 / (R_i C_i)) ∫ v_in dt | 積分。方形波 ±V (周期 T) は三角波になり、Vpp = V T / (2 R_i C_i) |
| v_out = −R_d C_d · dv_in / dt | 微分。三角波 (傾き ±s) は方形波になり、高さは ±R_d C_d s |
| i = v_in / R (仮想接地) | 3 つとも、− 入力が 0 V に保たれることから出てくる |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/06-electronics/circuit/15-opamp-sum-integrate-differentiate.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 LM324 の 3 回路で加算 (U1A)・積分 (U1B)・微分 (U1C)
parts:
  VP: vcc 4,1 5V
  R2: resistor 4,1 7,1 100k
  Rf: resistor 8,1 11,1 10k
  V1: sine 2,2 2,4 1 l=$\mathrm{W1}$
  G1: ground 2,4
  R1: resistor 3,2 6,2 10k
  U1A: opamp 9,3 +down LM324
  G2: ground 8,4
  OA: port 12,3
  Rp: resistor 8,6 11,6 1M
  Ci: capacitor 8,7 11,7 47n
  V2: square 2,8 2,10 1 l=$\mathrm{W2}$
  G3: ground 2,10
  Ri: resistor 3,8 6,8 10k
  U1B: opamp 9,9 +down
  G4: ground 8,10
  OB: port 12,9
  Rd: resistor 8,12 11,12 10k
  Rs: resistor 3,13 5,13 1k
  Cd: capacitor 5,13 7,13 10n
  U1C: opamp 9,14 +down
  G5: ground 8,15
  OC: port 12,14
wires:
  - 7,1 -- 8,1
  - 7,1 -- 7,2
  - 2,2 -- 3,2
  - 6,2 -- 7,2
  - 7,2 |- U1A.-
  - U1A.+ -| 8,4
  - 11,1 -- 11,3
  - U1A.out -- 11,3 -- 12,3
  - 7,6 -- 8,6
  - 7,7 -- 8,7
  - 7,6 -- 7,7
  - 7,7 -- 7,8
  - 2,8 -- 3,8
  - 6,8 -- 7,8
  - 7,8 |- U1B.-
  - U1B.+ -| 8,10
  - 11,6 -- 11,7
  - 11,7 -- 11,9
  - U1B.out -- 11,9 -- 12,9
  - 2,8 -- 1,8 -- 1,13 -- 3,13
  - 7,12 -- 8,12
  - 7,12 -- 7,13
  - 7,13 |- U1C.-
  - U1C.+ -| 8,15
  - 11,12 -- 11,14
  - U1C.out -- 11,14 -- 12,14
notes:
  - text 13,3 blue: 加算の出力
  - text 13,9 blue: 積分の出力
  - text 13,14 blue: 微分の出力
style:
  standard: jis
  grid: on
spice:
  U1A: vp=5 vn=-5
  U1B: vp=5 vn=-5
  U1C: vp=5 vn=-5
```

</details>

- U1 は LM324 (4 回路入り)。1 回路目 (U1A) が加算、2 回路目 (U1B) が積分、3 回路目 (U1C) が微分。4 回路目は使わない
- 加算: R₁ = R_f = 10 kΩ (キロオーム) で W1 を 1 倍、R₂ = 100 kΩ で +5 V を 1/10 倍 (0.5 V) にして足し、符号を返す。
  v_out = −(v_W1 + 0.5 V)
- 積分: R_i = 10 kΩ、C_i = 47 nF で R_i C_i = 470 µs (マイクロ秒)。R_p (1 MΩ (メガオーム)) は C_i に並列の抵抗で、
  入力のオフセット電圧で出力が電源まで振り切れるのを防ぐ (1 kHz では R_p のインピーダンスは C_i の 300 倍で、積分の形は変わらない)
- 微分: C_d = 10 nF、R_d = 10 kΩ で R_d C_d = 100 µs。R_s (1 kΩ) は C_d に直列の抵抗で、高い周波数で増幅度が
  上がりすぎて発振するのを防ぐ。方形波の角は R_s C_d = 10 µs で丸まる
- 入力は AD の Wavegen。W1 (正弦波、加算) と W2 (方形波は積分、三角波は微分)。電源は AD の Supplies の ±5 V

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/06-electronics/breadboard/15-opamp-sum-integrate-differentiate.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery (2 回目・3 回目のつなぎ方)
board: half
parts:
  U1: dip14 @ f10 r180 LM324
  Ri: resistor c3 c11 10k
  Ci: capacitor/film b10 b11 47n
  Rp: resistor d10 d11 1M cap=left
  R2: resistor a15 +t15 100k cap=right
  Rf: resistor b15 b16 10k
  R1: resistor c15 c24 10k
  Rs: resistor g3 g8 1k
  Cd: capacitor/ceramic h8 h11 10n
  Rd: resistor j10 j11 10k cap=left
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, W2, 1+, 1-, V+, 2+, 2-, W1]
  ADV:
    type: device
    at: bottom
    label: Analog Discovery (V-)
    pins: [V-]
wires:
  - AD.GND -- -t2 black
  - AD.W2 -- a3 yellow
  - AD.1+ -- b3 orange
  - AD.1- -- -t5 black
  - AD.V+ -- +t7 red
  - AD.2+ -- a10 blue
  - AD.2- -- -t20 black
  - AD.W1 -- a24 yellow
  - a12 -- -t12 black
  - a13 -- +t13 red
  - a14 -- -t14 black
  - e3 -- f3 yellow
  - g10 -- g18 green
  - f18 -- e18 green
  - j12 -- -b12 black
  - ADV.V- -- j13 purple
  - j14 -- -b14 black
  - h15 -- h16 green
  - -t1 -- -b1 black
notes:
  - text small: 1 回目 (加算) は AD.1+ を b24 (W1)、AD.2+ を a16 (加算の出力) へ。3 回目 (微分) は AD.2+ を a18 (微分の出力) へ
```

</details>

- LM324 は `r180` で置き、上の段 (e10〜e16) が 7〜1 番、下の段 (f10〜f16) が 8〜14 番。
  1 回路目 (14〜16 列、上) が加算、2 回路目 (10〜12 列、上) が積分、3 回路目 (10〜12 列、下) が微分
- 加算: W1 は 24 列。R₁ (15〜24 列) で 15 列 (1IN−) へ。R₂ は + のレール (+5 V) から 15 列へ、R_f は 15・16 列の間。出力は 16 列
- 積分: W2 は 3 列。R_i (3〜11 列) で 11 列 (2IN−) へ。C_i と R_p は 10・11 列の間に並べる。出力は 10 列
- 微分: W2 を黄色の短い線で下の段の 3 列へ渡し、R_s (3〜8 列)・C_d (8〜11 列) で 11 列 (3IN−) へ。
  R_d は 10・11 列の間。出力 (下の段の 10 列) は緑の線で 18 列へ運び、溝を渡って上の段の 18 列で測る
- 13 列は電源。上の段 (4 番) に + のレールから +5 V、下の段 (11 番) に AD の V− (紫、下の箱)。
  どの回路も + 入力 (12・14 列の上、12 列の下) は GND のレールへ。4 回路目は + 入力を GND、− 入力と出力 (15・16 列の下) をつなぐ

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V、V− = −5 V |
| Wavegen (1 回目) | W1: Sine、1 kHz、Amplitude 1 V、Offset 0 V |
| Wavegen (2 回目) | W2: Square、1 kHz、Amplitude 1 V、Offset 0 V |
| Wavegen (3 回目) | W2: Triangle、1 kHz、Amplitude 1 V、Offset 0 V |
| Scope | CH1 = その回の入力、CH2 = その回の出力。2 ch とも 500 mV/div。Time base 200 µs/div、Trigger は CH1 の立ち上がり 0 V |
| Measure | CH2 の Maximum・Minimum・Peak-Peak・Average |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/06-electronics/scope/15-opamp-sum-integrate-differentiate-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 1 回目 (加算) — 出力は −(W1 + 0.5 V)。山 +0.5 V、谷 −1.5 V
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
ch2: {wave: ch1 | offset 0.5V | invert, range: 500mV/div}
measure: [vmax, vmin, avg]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/06-electronics/scope/15-opamp-sum-integrate-differentiate-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 2 回目 (積分) — ±1 V の方形波が 1.06 Vpp の三角波に (向きは逆)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: square 1kHz 1V, range: 500mV/div}
ch2: {wave: ch1 | integrate 470us | invert, range: 500mV/div}
measure: [vpp, vmax, vmin]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/06-electronics/scope/15-opamp-sum-integrate-differentiate-3.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図5 3 回目 (微分) — 傾き ±4 V/ms の三角波が ±0.4 V の方形波に (向きは逆)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: triangle 1kHz 1V, range: 500mV/div}
ch2: {wave: ch1 | hp 10us | gain -10, range: 500mV/div}
measure: [vmax, vmin]
```

</details>

図5 の CH2 は、R_s を入れた微分回路の伝達関数 −(R_d / R_s) · sτ / (1 + sτ) (τ = R_s C_d = 10 µs) で描いた。
三角波の傾きが変わる所で、出力は 10 µs かけて向きを変える。

### オシロスコープと信号発生器

1− と 2− は GND のレールなので、測り方は GND 基準のままでよい
([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)・
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。

| AD | 汎用の計器 |
| --- | --- |
| W1 | FG の OUT。Sine、1 kHz、**2 Vpp**、Offset 0 V、出力は High-Z |
| W2 | 2 台目の FG か、FG の CH2。Square / Triangle、1 kHz、**2 Vpp**、Offset 0 V |
| V+ / V− | 2 出力の安定化電源で ±5 V。電流制限は各 20 mA (LM324 の消費電流 1 mA ほどと出力の電流に余裕を見た値) |
| 1+ / 2+ | CH1 をその回の入力、CH2 をその回の出力へ。グランドクリップは GND のレール |

FG が 1 台なら、1 回目の W1 と 2・3 回目の W2 を同じ FG でつなぎ替える (加算・積分・微分の入力は、測らない回は抜いておく)。
FG の 50 Ω (オーム) は R₁・R_i (10 kΩ) に 0.5 %、R_s (1 kΩ) に 5 % 足される。微分の角の丸まりが 10 µs から 10.5 µs になるだけで、
高さは変わらない。

## 見るべき値

計算値。OP アンプは理想として計算した。

| 回 | 入力 | 出力 | 式 |
| --- | --- | --- | --- |
| 1 加算 | 正弦波 ±1 V | 山 +0.50 V、谷 −1.50 V、平均 −0.50 V | −(R_f/R₁ · v_W1 + R_f/R₂ · 5 V) = −(v_W1 + 0.5 V) |
| 2 積分 | 方形波 ±1 V | 三角波 1.06 Vpp (+0.53 V〜−0.53 V)。入力が +1 V の間は下り | V T / (2 R_i C_i) = 1 V × 1 ms / 0.94 ms |
| 2 積分の傾き | — | ∓2.13 V/ms | V / (R_i C_i) = 1 V / 470 µs |
| 3 微分 | 三角波 ±1 V (傾き ±4 V/ms) | 方形波 ∓0.40 V。入力が上りの間は −0.40 V | R_d C_d × 4 V/ms = 100 µs × 4 V/ms |

分かること:

- **3 つとも同じ「反転増幅」の形で、素子を替えただけ。** 仮想接地のおかげで入力ごとの電流が互いに干渉しないので、
  加算の重みは抵抗の比だけで決まる (R₂ を 100 kΩ にすれば 5 V が 0.5 V ぶんだけ足される)
- **積分と微分は逆の操作**。方形波を積分すると三角波、三角波を微分すると方形波。2 回目の出力を 3 回目の入力に入れれば
  (つなぎ替えれば) 方形波に戻る。高さは R_d C_d / (R_i C_i) 倍
- 5-7 の RC の積分回路では、正確に積分するほど出力が小さくなった (0.1 Vpp)。OP アンプの積分回路は、
  C の電圧を OP アンプが打ち消し続けるので、時定数を短くしても形が崩れず、出力を大きくできる
- 実用の積分回路には R_p、微分回路には R_s が要る。理想の積分は直流の増幅度が無限大、理想の微分は高い周波数の
  増幅度が無限大で、どちらも小さなずれや雑音で出力が暴れるため。R_p は 1/(2π R_p C_i) = 3.4 Hz より下で、
  R_s は 1/(2π R_s C_d) = 16 kHz より上で、ふつうの反転増幅に戻す

## LTspice での確かめ

`sim/15-opamp-sum-integrate-differentiate.cir` で、1 次遅れの OP アンプのモデル (直流の増幅度 10⁵、GBW 1 MHz。
LM324 の代表値と仮定した。実測ではない) を 3 つ使い、加算・積分・微分を同時に走らせた。W2 は図1 と同じく積分と微分で共通で、方形波の回と三角波の回の 2 回に分けた。積分の R_p C_i (47 ms) の助走が消えた 1.0 s 以降を読んだ。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 加算の山 / 谷 | +0.50 V / −1.50 V | +0.500 V / −1.500 V | 合う |
| 積分の Peak-Peak / 平均 | 1.06 Vpp / 0 V | 1.063 Vpp / −0.2 mV | 合う |
| 微分の高さ (上り / 下りの間) | −0.40 V / +0.40 V | −0.400 V / +0.400 V (波形を 0.3 ms と 0.8 ms で読んだ) | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen・Supplies・Scope の節)。LM324 のピンの並びと電源の範囲は
[Texas Instruments LM324 のデータシート](https://www.ti.com/lit/ds/symlink/lm324.pdf)。

参考: [オペアンプ (Wikipedia)](https://ja.wikipedia.org/wiki/オペアンプ)
