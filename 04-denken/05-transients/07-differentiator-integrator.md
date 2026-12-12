---
book: denken
chapter: 5
id: 5-7
title: 微分回路と積分回路
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 5-7 微分回路と積分回路

5-4 では、方形波の周期と時定数の比で RC 回路の波形が変わるのを見た。この題では、その両端を
回路の名前として覚える。**C を先に置いて R の両端を出力にした CR 回路**は、時定数 τ (タウ) が
方形波の半周期よりずっと短いと、入力の跳びの所にだけ鋭い山を出す (**微分回路**)。
**R を先に置いて C の両端を出力にした RC 回路**は、τ が半周期よりずっと長いと、方形波を
三角波に変える (**積分回路**)。同じ方形波を 2 つの回路に入れて比べる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| v_R = v_in − v_C | 直列の RC では、R の電圧と C の電圧の和がいつも入力に等しい |
| τ ≪ T/2 のとき v_R ≒ CR · dv_in/dt | 微分回路。跳び ΔV のたびに ±ΔV の山が立ち、τ で 0 に落ちる |
| τ ≫ T/2 のとき v_C ≒ (1/CR) ∫ (v_in − V_avg) dt + V_avg | 積分回路。方形波は三角波になり、傾きは (V − V_avg) / τ |
| Vpp = ΔV · tanh(T / (4τ)) | 積分回路の出力の山と谷の差 (方形波の跳び ΔV、周期 T)。τ ≫ T なら ΔV · T / (4τ) |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/05-transients/circuit/07-differentiator-integrator.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 微分回路 (上) と積分回路 (下) に同じ方形波を入れる
parts:
  V1: square 1,4 1,8 1 l=$\mathrm{W1}$
  C1: capacitor 2,2 4,2 10n
  R1: resistor 6,2 6,4 10k
  G2: ground 6,4
  R2: resistor 2,6 4,6 10k
  C2: capacitor 6,6 6,8 1u
  G1: ground 1,8
wires:
  - 1,4 -- 2,4
  - 2,4 -- 2,2
  - 2,4 -- 2,6
  - 4,2 -- 6,2
  - 4,6 -- 6,6
  - 1,8 -- 6,8
notes:
  - text 1,3.3 blue: 入力 (CH1)
  - text 7,1.5 blue: 微分の出力 v_R (CH2、1 回目)
  - text 7,5.5 blue: 積分の出力 v_C (CH2、2 回目)
style:
  standard: jis
  grid: on
```

</details>

- 上が CR の微分回路。C1 (10 nF) と R1 (10 kΩ (キロオーム)) で τ = 100 µs (マイクロ秒)
- 下が RC の積分回路。R2 (10 kΩ) と C2 (1 µF) で τ = 10 ms
- 入力は AD の Wavegen (W1) の方形波、500 Hz (半周期 1 ms)、0 V と 2 V を行き来する。
  半周期は微分回路の τ の 10 倍、積分回路の τ の 1/10 で、どちらの条件も満たす
- W1 が流す電流は、微分回路の山で 2 V / 10 kΩ = 0.2 mA、積分回路で 0.1 mA。10 mA よりずっと小さい

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/05-transients/breadboard/07-differentiator-integrator.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  C1: capacitor/ceramic c5 c8 10n
  R1: resistor a8 -t8 10k
  R2: resistor g5 g12 10k
  C2: capacitor/film j12 -b12 1u
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, 1+, W1, 2+, 1-, 2-]
wires:
  - AD.GND -- -t2 black
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange
  - AD.1- -- -t11 black
  - e5 -- f5 yellow
  - -t1 -- -b1 black
  - AD.2+ -- b8 blue
  - AD.2- -- -t13 black
notes:
  - text small: 2 回目は AD.2+ を h12 (C2 の上の端) に挿し替える
```

</details>

- 5〜8 列が C1、8 列から − のレールへ R1。8 列が微分回路の出力
- 入力の 5 列は黄色の短い線で溝を渡り、下の段の 5〜12 列に R2、12 列から下の − のレールへ C2。
  下の段の 12 列が積分回路の出力。上下の − のレールは左端の黒い線でつなぐ
- CH1 (1+) は入力 (5 列)。CH2 (2+) は 1 回目に上の段の 8 列 (b8)、2 回目に下の段の 12 列 (h12) へ挿す。1− と 2− は GND のレール

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Square、500 Hz、Amplitude 1 V、Offset 1 V (0 V〜2 V) |
| Scope (1 回目) | CH1 = 入力 (1 V/div)、CH2 = 微分の出力 (1 V/div)。Time base 200 µs/div、Trigger は CH1 の立ち上がりで、位置を左から 1 目盛 |
| Scope (2 回目) | CH2 = 積分の出力。CH1 は 0 V を下の端に寄せ、CH2 を 20 mV/div、Offset −0.98 V (中央から 1 目盛上が 1 V) |
| Cursors | 1 回目は X1 = 0、X2 = 100 µs (1 τ)。2 回目は X1 = 0、X2 = 1 ms (半周期) |
| Measure | CH2 の Maximum・Minimum (1 回目)、Peak-Peak・Average (2 回目) |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/05-transients/scope/07-differentiator-integrator-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 微分回路 — 跳びのたびに ±2 V の山、1 τ (100 µs) で 0.74 V
time: 200us/div
trigger: ch1 rising 1V at -4div
ch1: {wave: square 500Hz 1V offset 1V, range: 1V/div, position: 1div}
ch2: {wave: ch1 | hp 100us, range: 1V/div, position: -1div}
cursors: [0, 100us]
measure: [vmax, vmin]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/05-transients/scope/07-differentiator-integrator-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 積分回路 — 1 V を中心に 0.1 Vpp の三角波 (CH2 は 20 mV/div)
time: 200us/div
trigger: ch1 rising 1V at -4div
ch1: {wave: square 500Hz 1V offset 1V, range: 1V/div, position: -4div}
ch2: {wave: ch1 | rc 10ms, range: 20mV/div, position: -49div}
cursors: [0, 1ms]
measure: [vpp, avg]
```

</details>

図3 の CH2 は 1 次の高域 (CR) の式、図4 は 1 次の低域 (RC) の式で描いた理想の波形である。
図4 の CH2 の 0 V は画面のずっと下にあり、見えているのは 1 V のまわりの ±50 mV だけ (1 V を中央から 1 目盛上に置き、CH1 と重ならないようにした)。

### オシロスコープと信号発生器

1− と 2− は GND のレールなので、測り方は GND 基準のままでよい
([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)・
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。

| AD | 汎用の計器 |
| --- | --- |
| W1 | FG の OUT。Square、500 Hz、**2 Vpp、Offset 1 V** (AD の Amplitude 1 V は山の高さ)、出力は High-Z |
| 1+ | CH1 の先端を 5 列 (入力)、グランドクリップを GND のレール |
| 2+ | CH2 の先端を上の段の 8 列 (1 回目)、下の段の 12 列 (2 回目)。グランドクリップは GND のレール |

- FG の 50 Ω (オーム) は R1・R2 に直列に足されるが、10 kΩ に対して 0.5 % で、表はそのまま使える
- 2 回目の 0.1 Vpp は、汎用のオシロなら CH2 を **AC 結合**にして 20 mV/div で見る
  (直流の 1 V を落とし、三角波だけが画面の中央に来る)。AC 結合の入口の時定数は 0.1 s 前後と
  長いので、500 Hz の三角波の形は変わらない
- 8 bit のオシロで 20 mV/div なら、1 段は 1 mV ほど。0.1 Vpp は 100 段ほどで、形ははっきり見える

## 見るべき値

計算値。入力は 0 V ↔ 2 V (跳び ΔV = 2 V)、500 Hz の方形波。

| 回路 | 測る所 | 期待する値 | 分かること |
| --- | --- | --- | --- |
| 微分 (τ = 100 µs) | 山の高さ (Maximum / Minimum) | +2.00 V / −2.00 V | 跳びの大きさ ΔV がそのまま R に出る。C の電圧はその瞬間には変わらない (5-6) |
| 微分 | 跳びから 1 τ (100 µs) の電圧 | 0.74 V (= 2 V × e^(−1)) | 山は τ で 37 % に落ちる |
| 微分 | 半周期の終わり (1 ms = 10 τ) | 0.09 mV | 次の跳びの前にほぼ 0 に戻る。だから山は ±ΔV のまま並ぶ |
| 積分 (τ = 10 ms) | Peak-Peak | 0.100 V (= 2 V × tanh(0.05)) | 式 ΔV · T/(4τ) でも 0.100 V。τ ≫ T なので近似とほぼ同じ |
| 積分 | Average | 1.00 V | 入力の平均 (直流分) がそのまま出る |
| 積分 | 上りの傾き | 100 mV/ms | (2 V − 1 V) / 10 ms。入力が一定の間は一定の傾き = 一定の値の積分 |

分かること:

- **同じ R と C の直列で、どこを出力にするかと τ と周期の比で名前が決まる。** τ ≪ T/2 の CR は微分、
  τ ≫ T/2 の RC は積分。v_R + v_C = v_in なので、積分回路の R の両端を見ると、ほぼ入力そのもの
  (方形波から直流分を除いたもの) になる
- 微分回路の出力は**入力の変化だけ**に反応する。入力が平らな間は 0 で、方形波の振幅ではなく跳びで山の高さが
  決まる。パルスの縁を取り出す回路 (トリガの縁の検出) はこの形
- 積分回路の出力は小さい。積分を正確にするほど (τ を長くするほど) 出力の三角波は 1/τ で小さくなる。
  大きな出力で正確に積分したいときは、OP アンプの積分回路を使う (6-15)
- 半周期を τ と同じくらいにすると、どちらの回路も「微分」「積分」と言えない丸い形になる (5-4 の中間の姿)

## LTspice での確かめ

`sim/07-differentiator-integrator.cir` で 0 → 2 V、500 Hz の方形波を微分回路 (10 nF・10 kΩ) と
積分回路 (10 kΩ・1 µF) に同時に加え、定常になった 0.2 s 以降を読んだ (理想の計器)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 微分の山 (最大 / 最小) | +2.00 V / −2.00 V | +2.000 V / −2.000 V | 合う |
| 微分の 1 τ 後 | 0.74 V | 0.737 V (波形を 99.8 µs で読んだ) | 合う |
| 微分の半周期の終わり | 0.09 mV | 0.091 mV (波形を読んだ) | 合う |
| 積分の Peak-Peak | 0.100 V | 0.0999 V | 合う |
| 積分の Average | 1.00 V | 1.000 V | 合う |
| 積分の上りの傾き | 100 mV/ms | 0.950 V → 1.050 V (1 ms) | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen・Scope の節)。

参考: [微分回路 (Wikipedia)](https://ja.wikipedia.org/wiki/微分回路)、[積分回路 (Wikipedia)](https://ja.wikipedia.org/wiki/積分回路)
