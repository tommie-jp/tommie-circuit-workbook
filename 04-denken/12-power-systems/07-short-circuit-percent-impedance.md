---
book: denken
chapter: 12
id: 12-7
title: 短絡電流と % インピーダンス
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 12-7 短絡電流と % インピーダンス

変圧器や線路のインピーダンスを Ω (オーム) で書くと、電圧の違う所どうしで比べにくい。そこで電力の計算では、
定格電流 In を流したときにインピーダンス Z で落ちる電圧が、定格電圧 Vn の何 % かで表す。これが
**% インピーダンス (%Z)**。%Z が分かると、短絡したときの電流が **Is = In × 100 / %Z** の 1 行で出る。
変圧器 (%Z 7.8 %) と線路 (%Z 2.2 %) のモデルを抵抗で組み、線路の先と変圧器のすぐ後ろの 2 か所で短絡して、
電流が定格の何倍になるかを測る。8-3 の短絡試験で測った「インピーダンス電圧」が、ここの %Z そのもの。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| %Z = Z In / Vn × 100 = Z / Zb × 100 | % インピーダンス。Zb = Vn / In は基準インピーダンス |
| %Z = %Z₁ + %Z₂ | 同じ基準で表せば、直列の %Z はそのまま足せる |
| Is = In × 100 / %Z | 短絡電流。故障点より電源側の %Z だけで決まる |
| Ps = Pn × 100 / %Z | 短絡容量。遮断器はこれを切れる大きさを選ぶ |

この題の基準は Vn = 0.5 V (振幅)、In = 0.5 mA (振幅) で、Zb = 1 kΩ (キロオーム)。振幅の比も実効値の比も
同じなので、%Z と倍率は実効値で考えても変わらない。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/12-power-systems/circuit/07-short-circuit-percent-impedance.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 変圧器 (ZT と Rs) と線路 (Rline) の先の負荷、短絡は F1 と F2
style:
  standard: jis
  pitch: 1.2
parts:
  W1: sine 1,3 1,9 l=$\mathrm{W1}$
  M1: voltmeter 3,3 3,9 l=$\mathrm{CH1}$
  ZT: resistor 4,3 6,3 68 l=$\mathrm{Z_T}$
  Rline: resistor 8,3 10,3 22
  S2: switch 7,3 7,6 l=$\mathrm{F2}$
  S1: switch 11,3 11,6 l=$\mathrm{F1}$
  Rn: resistor 13,3 13,6 910
  Rs: resistor 13,7 13,9 10 i=I
  M2: voltmeter 15,7 15,9 l=$\mathrm{CH2}$
  G1: ground 1,9
wires:
  - 1,3 -- 3,3 -- 4,3
  - 6,3 -- 7,3 -- 8,3
  - 10,3 -- 11,3 -- 13,3
  - 7,6 -- 11,6 -- 13,6 -- 13,7 -- 15,7
  - 1,9 -- 3,9 -- 13,9 -- 15,9
notes:
  - text 5,1.8 blue: 変圧器
  - text 9,1.8 blue: 線路
  - text 14.5,4.5 blue: 負荷
```

</details>

- W1 は AD の波形発生器。1 kHz、振幅 0.5 V (定格電圧 Vn のモデル)
- 変圧器のインピーダンスは Z_T (68 Ω) と、戻りの線に入れた電流検出用の Rs (10 Ω) を合わせた 78 Ω
  (%Z = 7.8 %)。線路は Rline (22 Ω、2.2 %)。合わせて 100 Ω、%Z = 10 %
- Rn (910 Ω) がほぼ定格の負荷 (電流 0.495 mA ≒ In)
- S1 (F1) は線路の先 (負荷の端子) の短絡、S2 (F2) は変圧器のすぐ後ろの短絡。どちらも負荷の戻りの側
  (Rs の上) へ落とすので、故障の電流も Rs を通り、CH2 で読める
- CH1 が W1 の電圧、CH2 が Rs の電圧 (I × 10 Ω)。どちらも GND 基準
- 実物の %Z はほとんどリアクタンスだが、%Z の大きさと短絡電流の計算は同じなので、抵抗で模した
  (コイルの巻線抵抗の不確かさが入らない)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/12-power-systems/breadboard/07-short-circuit-percent-impedance.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  ZT: resistor c3 c8 68
  Rline: resistor d8 d12 22
  Rn: resistor c12 c18 910
  Rs: resistor b18 b22 10
  S1: switch g12 g18
  S2: switch i8 i18
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 1+, W1, 1-, 2+, 2-]
wires:
  - AD.GND -- -t1 black
  - AD.W1 -- a3 yellow
  - AD.1+ -- b3 orange
  - AD.1- -- -t6 black
  - AD.2+ -- a18 blue
  - AD.2- -- -t20 black
  - a22 -- -t22 black
  - e8 -- f8 green
  - e12 -- f12 white
  - e18 -- f18 blue
```

</details>

- 3 列が W1 (CH1 の 1+ も)。Z_T (3〜8 列) → Rline (8〜12 列) → Rn (12〜18 列) → Rs (18〜22 列) → 上の青い
  レール (GND) と進む。18 列が負荷の戻り (CH2 の 2+)
- 8 列 (変圧器の後ろ)・12 列 (負荷の端子)・18 列 (戻り) を、溝をまたぐ短い線で下のブロックへ降ろす
- S1 (F1、12〜18 列) を挿すと線路の先の短絡、S2 (F2、8〜18 列) を挿すと変圧器の後ろの短絡
- W1 の電流は最大 6.41 mA (F2、計算値)。この本の目安の 10 mA (0-1) に収まる

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| Z_T | 抵抗 | 68 Ω (変圧器のインピーダンスの大部分) |
| Rs | 抵抗 | 10 Ω (電流を読むシャント。変圧器の %Z に数える) |
| Rline | 抵抗 | 22 Ω (線路のインピーダンス) |
| Rn | 抵抗 | 910 Ω (ほぼ定格の負荷) |
| S1・S2 | スイッチ (ジャンパ線でもよい) | 短絡の F1・F2 |
| — | 計器・電源 | Analog Discovery 3 の W1 と Scope (CH1・CH2) |

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、1 kHz、Amplitude 0.5 V、Offset 0 V |
| Scope | CH1 = W1 の電圧 (200 mV/div)、CH2 = Rs の電圧 (I × 10 Ω)。CH2 は通常 2 mV/div、短絡で 20 mV/div。Average を 16 回 |
| Measure | CH1・CH2 の Maximum (振幅) |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/12-power-systems/scope/07-short-circuit-percent-impedance-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 通常 (負荷だけ) — 電流は 0.495 mA (CH2 4.95 mV、2 mV/div)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.5V, range: 200mV/div}
ch2: {wave: sine 1kHz 4.95mV, range: 2mV/div}
measure: [vmax]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/12-power-systems/scope/07-short-circuit-percent-impedance-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 F1 を短絡 — 電流は 5.00 mA (CH2 50.0 mV、20 mV/div)、定格の 10 倍
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.5V, range: 200mV/div}
ch2: {wave: sine 1kHz 50mV, range: 20mV/div}
measure: [vmax]
```

</details>

2 枚は CH2 の V/div が 10 倍違う。波形の高さがほぼ同じに見えることが、電流がほぼ 10 倍になったことを表す。

### 短絡試験で %Z を測る

F1 を閉じたまま、W1 の Amplitude を下げていき、CH2 が 5.00 mV (I = In = 0.5 mA) になる所で止める。
そのときの W1 は 50 mV で、Vn (0.5 V) の 10 %。**定格電流を流すのに要る電圧 (インピーダンス電圧) の
定格電圧に対する割合が %Z** で、8-3 の変圧器の短絡試験と同じ測り方になる。

### オシロスコープと信号発生器

CH1 も CH2 も GND 基準なので、汎用オシロでも図1 のまま測れる
([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md))。グランドクリップは 2 本とも GND。
W1 は FG の OUT (Sine、1 kHz、High-Z) に読み替える。**FG の出力の 50 Ω は、電源の内部インピーダンスとして
%Z に 5 % 足される**。CH1 は FG の出力端を見ているので、CH1 の振幅が 0.500 V になるよう FG を合わせ直せば
(短絡のたびに)、表の値がそのまま使える。Vpp で入れる機種は CH1 が 1.00 Vpp になるよう合わせる。
合わせ直さないと、F1 の電流は 0.5 V ÷ 150 Ω = 3.33 mA になる。これは電源 (上位の系統) の %Z が短絡電流を
抑える例で、実物の系統でも短絡電流の計算に入れる。

## 見るべき値

計算値。Vn = 0.5 V、In = 0.5 mA、Zb = 1 kΩ。%Z は変圧器 7.8 % (Z_T + Rs = 78 Ω)、線路 2.2 % (22 Ω)。
電流は振幅。

| 状態 | 電源から故障点までの %Z | 電流 (CH2 ÷ 10 Ω) | In に対する倍率 | 100 / %Z |
| --- | --- | --- | --- | --- |
| 通常 (Rn だけ) | — | 0.495 mA | 0.99 | — |
| F1 (線路の先で短絡) | 7.8 + 2.2 = 10 % | 5.00 mA | 10.0 | 10.0 |
| F2 (変圧器の後ろで短絡) | 7.8 % | 6.41 mA | 12.8 | 12.8 |
| 短絡試験 (F1、W1 = 50 mV) | 10 % | 0.500 mA | 1.00 | — |

分かること:

- **短絡電流は、定格電流を %Z で割って 100 倍するだけで出る。** Ω に直さなくてよい。変圧器と線路の
  %Z を同じ基準で表しておけば、足すだけで故障点までの %Z になる
- **故障点が電源に近いほど %Z が小さく、短絡電流が大きい。** F2 は F1 の 1.28 倍。遮断器は、その
  場所で起こりうる最大の短絡電流 (短絡容量) を切れるものを選ぶ
- 変圧器の %Z は小さすぎると短絡電流が大きくなり、大きすぎると負荷の電流で電圧が下がる (電圧変動率、8-5)。
  配電用の変圧器では数 % が多い
- 基準を変えると %Z の数も変わる。基準の容量を 2 倍にすると In が 2 倍、Zb が 1/2 になり、同じ Z が 20 % になる。
  足す前に**同じ基準容量に換算する** (%Z は基準容量に比例する)
- 短絡容量は Ps = Pn × 100 / %Z。この題の Pn を 1 とすれば、F1 の点の短絡容量は 10、F2 の点は 12.8

## LTspice での確かめ

`sim/07-short-circuit-percent-impedance.cir` で、振幅 0.5 V・1 kHz の AC 解析を通常・F1・F2 と、
F1 で振幅 50 mV (短絡試験) について行った (理想の計器)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 通常の電流 | 0.495 mA | 0.495 mA | 合う |
| F1 の短絡電流 | 5.00 mA | 5.00 mA | 合う |
| F2 の短絡電流 | 6.41 mA | 6.41 mA | 合う |
| 短絡試験 (50 mV) の電流 | 0.500 mA | 0.500 mA | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen・Scope の節)。

参考: [短絡 (Wikipedia)](https://ja.wikipedia.org/wiki/短絡)
