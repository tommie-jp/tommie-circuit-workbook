---
book: denken
chapter: 8
id: 8-3
title: 短絡試験 — 銅損とインピーダンス電圧
tier: 50
source: 自作
board: BB
---

# 8-3 短絡試験 — 銅損とインピーダンス電圧

2 次を短絡してから 1 次に少しずつ電圧をかけると、鉄心はほとんど磁化されず、
巻線の抵抗と漏れリアクタンスだけに電流が流れる。定格に近い電流を流すのに要る
1 次電圧を**インピーダンス電圧**、そのときの入力電力を**銅損**と呼ぶ。
8-1・8-2 と同じ小型トランス (10 kΩ (キロオーム):8 Ω) で確かめる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| Zeq = R1 + n²R2 + j(X1 + n²X2) | 2 次を 1 次に換算した等価インピーダンス |
| Vsc = I1 × \|Zeq\| | インピーダンス電圧。定格電流 I1 を流すのに要る 1 次電圧 |
| Pcu = I1² × Req | 銅損。巻線抵抗による損失 (Req = R1 + n²R2) |

無負荷試験 (8-2) と違い、短絡試験の電流はほぼ Req と Xeq だけで決まり、
鉄心の励磁は無視できるほど小さい。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/circuit/03-short-circuit-test-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 短絡試験の回路 (2 次を短絡)
style:
  standard: jis
  pitch: 1.8
parts:
  W1: sine 1,3 1,5 l=$\mathrm{W1}$
  Rs1: resistor 1,3 3,3 100 i=I1
  M2: voltmeter 1,2 3,2 l=$\mathrm{CH2}$
  M1: voltmeter 4,3.5 4,4.5 l=$\mathrm{CH1}$
  T1: transformer 5,4 10kto8
  G1: ground 1,5
wires:
  - 1,2 -- 1,3
  - 3,2 -- 3,3
  - 3,3 -- 4,3 -- 4,3.5
  - 4,3.5 -| T1.A1
  - T1.A2 -| 4,4.5
  - 4,4.5 -- 4,5
  - 1,5 -- 4,5
  - T1.B1 -| 6.5,3.5
  - T1.B2 -| 6.5,4.5
  - 6.5,3.5 -- 6.5,4.5
```

</details>

- T1.B1 と T1.B2 を線でつないで 2 次を短絡する
- Rs1 (100 Ω) は 1 次電流 I1 を読むシャント。短絡時のインピーダンス (約 970 Ω) に
  対して 1 割ほどなので、V1 は Rs1 の分を引いて読む
- M1 (CH1) は 1 次巻線の両端 (V1 = インピーダンス電圧)、M2 (CH2) は Rs1 の両端 (I1)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/breadboard/03-short-circuit-test.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery (2 次を短絡)
board: half
parts:
  Rs1: resistor e3 e7 100
  T1: transformer c15 c18 f15 f18 10kto8
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [W1, GND, 1+, 1-, 2+, 2-]
wires:
  - AD.W1 -- a3 yellow
  - AD.GND -- -t5 black
  - AD.1+ -- a7 orange
  - AD.1- -- -t9 black
  - AD.2+ -- a11 blue
  - AD.2- -- a15 white
  - c3 -- c11 yellow
  - b7 -- b15 orange
  - a18 -- -t18 black
  - i15 -- i18 green
```

</details>

- T1 の 2 次リード (下ブロックの 15 列・18 列) と同じ列の空いた穴 (i15・i18) を
  緑の線 1 本でつなぎ、2 次を短絡する (ピンの穴そのものには線を挿せないため)
- それ以外の配線は 8-1・8-2 と同じ。Rs1 は 8-3 用に 100 Ω に戻す

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、1 kHz、Amplitude 3.2 V (少しずつ上げて I1 が 3 mA 程度になる所まで) |
| Scope | CH1 = 1 次巻線の両端 (Vsc)。CH2 = Rs1 の両端 (差動、I1 = 読み ÷ 100 Ω) |
| Math | M1 = CH1 × (CH2 ÷ 100 Ω) の平均が銅損 Pcu |

**電流の目安**: この実験の Req ≒ 925 Ω、Xeq ≒ 300 Ω (漏れリアクタンス、実測して使う)
なので、I1 を 3 mA (振幅) にすると Vsc は Wavegen 側で約 3.2 V になる。
上げすぎない (AD3 の Wavegen は 30 mA まで。この本の目安は 10 mA、0-1)。

CH2 は CH1 の約 1/10 なので、CH2 だけ 100 mV/div に上げてある。Wavegen の 3.2 V のうち Rs1 に
取られた残りが CH1 に出る。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/scope/03-short-circuit-test.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 I1 の分 (CH2、100 mV/div) は Vsc (CH1、1 V/div) より 18° 遅れる
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 2.91V, range: 1V/div}
ch2: {wave: sine 1kHz 300mV phase -18deg, range: 100mV/div}
measure: [vmax, freq, phase]
```

</details>

### オシロスコープと信号発生器

汎用の計器での読み替えは[回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md) と
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)。

AD の CH2 は Rs1 の両端を差動で挟んでいる。Rs1 の電圧 (300 mV) は FG の出力 (3.2 V) の 1 割に
満たないので、2 本の先端で引くと分解能に埋もれやすい。8-1 と同じく **Rs1 を 1 次巻線の GND 側へ
移し**、CH2 の 1 本で直に読む (図4)。短絡した 2 次にはクリップを当てない
(当てても 1 点だけなら害は無いが、測る物が無い)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/circuit/03-short-circuit-test-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図4 汎用オシロでの測り方
style:
  standard: jis
parts:
  FG: sine 1,3 1,7 l=$\mathrm{FG}$
  M1: voltmeter 3,3 3,7 l=$\mathrm{CH1}$
  T1: transformer 7,4 10kto8
  M2: voltmeter 4,5 4,7 l=$\mathrm{CH2}$
  Rs1: resistor 6,5 6,7 100 i=I1
  G1: ground 1,7
wires:
  - 1,3 -- 3,3 -- 6,3 |- T1.A1
  - 6,5 |- T1.A2
  - 4,5 -- 6,5
  - 1,7 -- 3,7 -- 4,7 -- 6,7
  - T1.B1 -- T1.B2
```

</details>

- ブレッドボードは 8-1 と同じ組み替え: Rs1 (e3–e7) を抜いて 3 列と 7 列を線でつなぎ、
  18 列から − レールへの黒い線を Rs1 (100 Ω) に替える。2 次の短絡 (i15–i18) はそのまま
- CH1 の先端を 3 列 (FG の出力)、CH2 の先端を 18 列。グランドクリップはどちらも − レール
- Vsc は Math の **CH1 − CH2** で読む (Rs1 の分が 1 割あるので、CH1 のままでは大きく出る)

**FG の振幅。** 回路全体 (Rs1 + Zeq) は約 1.07 kΩ で、FG の 50 Ω が効き始める。FG は High-Z、Sine、1 kHz。
表示が 3.2 V (Vpp の機種なら 6.4 Vpp) のままだと I1 は 2.87 mA (計算値) に下がる。I1 を 3.00 mA に
するには表示で約 3.35 V (6.7 Vpp、計算値) まで上げる。AD の 30 mA の上限は無いが、CH2 を見ながら少しずつ上げるのは同じ。

**銅損。** CH1 − CH2 と CH2 の掛け算 (Math の入れ子) ができる機種は少ない。代わりに入力全体の
電力から Rs1 の損失を引く。

| 手順 | 計算値 |
| --- | --- |
| Math で CH1 × CH2、Measure の Mean ÷ 100 Ω = 入力の電力 (Rs1 + 変圧器) | 4.61 mW |
| CH2 の RMS ÷ 100 Ω = I1 の実効値、その 2 乗 × 100 Ω = Rs1 の損失 | 0.45 mW |
| 差 = 銅損 Pcu | 4.16 mW (≒ 4.2 mW) |

掛け算の無い機種は、CH1 と CH2 の RMS と、CH1 に対する CH2 の位相 (約 16°、計算値) から
入力の電力を V I cos θ (シータ) で出す。Vsc と I1 の位相差 (約 18°) は、Math の CH1 − CH2 に対する
CH2 の位相で読む。

## 見るべき値

計算値。R1 ≒ 300 Ω・R2 ≒ 0.5 Ω (巻線抵抗、実測して使う) として計算した。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| CH2 (Rs1 の両端、振幅) | 300 mV | I1 = 300 mV ÷ 100 Ω = 3.00 mA |
| CH1 (Vsc、振幅) | 約 2.92 V | インピーダンス電圧。定格電圧よりずっと低い |
| Zeq (= Vsc / I1) | 約 972 Ω | Req ≒ 925 Ω、Xeq ≒ 300 Ω の合成 |
| Pcu (= I1,rms² × Req) | 約 4.2 mW | 銅損。8-2 の鉄損 (約 1 µW (マイクロワット)) よりずっと大きい |
| Vsc と I1 の位相差 | 約 18° | 漏れリアクタンスの分だけ電流が電圧より遅れる |

**短絡試験の電圧は無負荷試験よりずっと低いのに、電流ははるかに大きい。**
これは短絡状態では鉄心の励磁インピーダンス (8-2 で見た数百 kΩ) がほぼ効かず、
巻線の抵抗とリアクタンスだけで電流が決まるため。銅損 (数 mW) が鉄損 (数 µW) より
何桁も大きいのは、通常の運転でも銅損が負荷の 2 乗で増えるのに対し鉄損が
ほぼ一定という、8-4 (効率) の伏線でもある。

## LTspice での確かめ

`sim/03-short-circuit-test.cir` (2 次を 1 mΩ で短絡) で 1 kHz の AC 解析。理想変成器 (n = √(10 kΩ / 8 Ω) = 35.36) に、1 次の R1 = 300 Ω・漏れ X = 300 Ω、2 次 R2 = 0.5 Ω (Req = 925 Ω)、励磁 (I0 = 10 µA、84° 遅れ。R_c = 1.92 MΩ、L_m = 32 H を 1 次端子に並列) を付けた等価回路。値は本文の仮定で、実物のトランスの測定値ではない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| CH2 (Rs1) / I1 | 300 mV / 3.00 mA | 300 mV / 3.00 mA | 合う |
| CH1 (Vsc) | 約 2.92 V | 2.914 V | 合う |
| Zeq | 約 972 Ω | 972 Ω | 合う |
| 位相差 | 約 18° | 18.2° | 合う |
| Pcu (算術 I1,rms² × 925 Ω) | 約 4.2 mW | 4.2 mW | 合う |

</details>

## 出典

自作。

参考: [変圧器 (Wikipedia)](https://ja.wikipedia.org/wiki/変圧器)、[Short-circuit test (Wikipedia)](https://en.wikipedia.org/wiki/Short-circuit_test)
