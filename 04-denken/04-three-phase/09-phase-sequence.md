---
book: denken
chapter: 4
id: 4-9
title: 相順 — コンデンサと 2 つのランプで相回転を見分ける
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 4-9 相順 — コンデンサと 2 つのランプで相回転を見分ける

三相の 3 本の線のどれが 1 相目・2 相目・3 相目かは、電圧の大きさを測っても分からない。
3 本とも同じ大きさで、違うのは**どの順に山が来るか (相順・相回転)** だけだからだ。
相順を取り違えると三相の電動機は逆に回る。電験では「相回転計」や「コンデンサと 2 つの電球の相順検定器」として出る。

検定器は、1 本の線にコンデンサ、残りの 2 本にランプをつなぎ、3 つの他端を 1 点に束ねただけの不平衡な Y 負荷だ。
中性点が浮いているので、不平衡で中性点が動き (4-14)、**コンデンサの相の次に来る相のランプが明るく、もう 1 つは暗く**なる。
ここでは 4-1 の三相電源につなぎ、ランプの代わりに 1.6 kΩ (キロオーム) の抵抗を使って、その両端の電圧で明るさを読む。
AD の W2 の位相を −120° から +120° に替えると相順が逆になり、明るい側が入れ替わる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| V̇_N = (jωC (ω はオメガ) V̇_a + V̇_b / R + V̇_c / R) / (jωC + 2 / R) | 浮いた中性点の電圧 (ミルマンの定理) |
| 1/(ωC) = R のとき V_b − V_N = 1.50 V、V_c − V_N = 0.40 V | 相電圧 1 V に対する、2 つのランプの電圧 (相順 a → b → c) |
| P ∝ V² | ランプの明るさ (電力) は電圧の 2 乗。比は 14 倍 |
| 相順を逆にすると b と c が入れ替わる | V̇_N は変わらず、明るいランプが反対側に移る |

規則は「**コンデンサの相 → 明るいランプの相 → 暗いランプの相** が相順」。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/circuit/09-phase-sequence-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 三相電源と相順検定器 (C と 2 本の R の Y、中性点は浮かせる)
style:
  standard: jis
  pitch: 1.2
parts:
  V1: sine 1,3 1,5 l=$\mathrm{W1}$
  G1: ground 1,5
  V2: sine 1,9 1,11 l=$\mathrm{W2}$
  G2: ground 1,11
  R1: resistor 3,3 3,5 10k
  R2: resistor 4,9 4,7 10k
  U1: opamp 8,6 +down TL071
  G3: ground 6,7
  Rf: resistor 7,4 10,4 10k
  Ca: capacitor 16,3 18,3 100n
  Rc: resistor 16,6 18,6 1.6k
  Rb: resistor 16,9 18,9 1.6k
  M2: voltmeter 16,4.5 18,4.5 l=$\mathrm{CH2}$
  M1: voltmeter 16,11 18,11 l=$\mathrm{CH1}$
wires:
  - 1,3 -- 3,3 -- 16,3
  - 1,9 -- 4,9 -- 14,9
  - 3,5 -- 4,5 -- 7,5
  - 4,5 -- 4,7
  - 7,4 -- 7,5
  - 7,5 |- U1.-
  - 6,7 |- U1.+
  - 10,4 -- 10,6
  - U1.out -- 10,6 -- 14,6
  - 14,6 -- 16,6
  - 14,9 -- 16,9
  - 18,3 -- 20,3 -- 20,6 -- 20,9
  - 18,6 -- 20,6
  - 18,9 -- 20,9
  - 16,4.5 -- 16,6
  - 18,4.5 -- 18,6
  - 16,11 -- 16,9
  - 18,11 -- 18,9
notes:
  - text 9,2: 1 相目 (a)
  - text 11,7: 3 相目 (c)
  - text 9,8: 2 相目 (b)
  - text 20.3,4: N
spice:
  U1: vp=5 vn=-5
```

</details>

- 左は 4-1 の三相電源 (W1 = 1 相目 0°、W2 = 2 相目 −120°、U1 が 3 相目 +120°)
- Ca (100 nF) が 1 相目、Rb・Rc (1.6 kΩ) が 2 相目・3 相目の「ランプ」。3 つの右の端を束ねた N は **どこにもつながない**
- CH1 は Rb の両端、CH2 は Rc の両端 (どちらも差動)。1 kHz で Ca のリアクタンスは 1/(ωC) = 1,592 Ω で、R とほぼ等しい

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/circuit/09-phase-sequence-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 試験の図の形 (コンデンサと 2 つの電球)
style:
  standard: jis
  pitch: 1.2
parts:
  PA: port 1,3
  PB: port 1,6
  PC: port 1,9
  CX: capacitor 4,3 6,3 l=$\mathrm{C}$
  LB: lamp 4,6 6,6 l=$\mathrm{L_1}$
  LC: lamp 4,9 6,9 l=$\mathrm{L_2}$
wires:
  - 1,3 -- 4,3
  - 1,6 -- 4,6
  - 1,9 -- 4,9
  - 6,3 -- 8,3 -- 8,6 -- 8,9
  - 6,6 -- 8,6
  - 6,9 -- 8,9
notes:
  - text 1,2: a 線
  - text 1,5: b 線
  - text 1,8: c 線
  - text 8.3,4: N
```

</details>

- 相順が a → b → c なら L₁ が明るく L₂ が暗い。L₂ が明るければ相順は a → c → b

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| R1・R2・Rf | 抵抗 (1/4 W) | 10 kΩ (4-1 の三相電源) |
| U1 | オペアンプ | TL071 (4-1) |
| Ca | フィルムコンデンサ | 100 nF |
| Rb・Rc | 抵抗 (1/4 W) | 1.6 kΩ (E24)。ランプの代わり。1/(ωC) = 1,592 Ω に合わせた |
| — | 電源 | AD の Supplies の ±5 V (TL071)。三相は Wavegen の W1・W2 (1 kHz、振幅 1 V) |

**ランプを抵抗にした理由**: AD の Wavegen は 10 mA で組む決まり (0-1) で、豆電球 (数十 mA) は点かない。
抵抗の電力 V²/R が明るさに当たる。電圧で比べれば同じことが分かる。線電流は最大 0.84 mA (1 相目) で、
Wavegen と TL071 の出力に十分小さい。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/breadboard/09-phase-sequence.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図3 ブレッドボードと Analog Discovery
# 上のブロック: TL071 の入力側と R1・R2、右に検定器 (Ca・Rb・Rc)。下のブロック: 出力側と Rf、g・h・j 行で 3 相を右へ運ぶ
board: full
parts:
  R1: resistor b17 b21 10k
  R2: resistor c25 c21 10k
  Rf: resistor i21 i14 10k
  U1: dip8 @ f13 r180 TL071
  Ca: capacitor/film b35 b38 100n
  Rb: resistor b42 b46 1.6k
  Rc: resistor b49 b53 1.6k cap=above
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V-, W1, V+, GND, W2, 1+, 1-, 2+, 2-]
wires:
  - AD.V+ -- +t19 red
  - AD.GND -- -t21 black
  - AD.V- -- a13 purple
  - AD.W1 -- a17 yellow
  - AD.W2 -- a25 orange
  - a14 -- -t14 black
  - d15 -- d21 green
  - e21 -- f21 green
  - +t2 -- +b2 red
  - j15 -- +b15 red
  - e17 -- f17 yellow
  - g17 -- g35 yellow
  - e25 -- f25 orange
  - j25 -- j42 orange
  - h14 -- h49 blue
  - f35 -- e35 yellow
  - f42 -- e42 orange
  - f49 -- e49 blue
  - d38 -- d46 green
  - c46 -- c53 green
  - AD.1+ -- a42 pink
  - AD.1- -- a46 white
  - AD.2+ -- a49 pink
  - AD.2- -- a53 white
notes:
  - text small: 35・42・49 列が 1・2・3 相目。38・46・53 列を束ねた緑の線が N (GND につながない)
```

</details>

- 三相電源の部分 (13〜25 列) は 4-6 と同じ。g・j・h 行の線で 1・2・3 相目を 35・42・49 列へ運ぶ
- Ca (35〜38 列)・Rb (42〜46 列)・Rc (49〜53 列) の右の端を d 行と c 行の緑の線で束ねて N にする。**N を GND のレールにつながない**
- 1+ を 42 列 (b 線)、1− を 46 列 (N)、2+ を 49 列 (c 線)、2− を 53 列 (N)。1− と 2− は同じ N の別の列
- 相順を逆にするときは配線を変えず、Wavegen の W2 の Phase を +120° にする

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、1 kHz、Amplitude 1 V、Phase 0°。W2: 同じく Phase −120° (正相)。逆相の回は +120° |
| Supplies | V+ = 5 V、V− = −5 V |
| Scope | CH1 = Rb の両端 (差動、500 mV/div)、CH2 = Rc の両端 (差動、500 mV/div)。Trigger は CH1 の立ち上がり 0 V |
| Measure | CH1・CH2 の Amplitude と RMS、CH1 に対する CH2 の Phase |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/scope/09-phase-sequence-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 正相 (W2 −120°) — Rb (CH1) 1.50 V、Rc (CH2) 0.40 V
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1.4988V, range: 500mV/div}
ch2: {wave: sine 1kHz 0.4016V phase -119.5deg, range: 500mV/div}
measure: [vmax, rms, phase]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/scope/09-phase-sequence-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図5 逆相 (W2 +120°) — Rb (CH1) 0.40 V、Rc (CH2) 1.50 V
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.4016V, range: 500mV/div}
ch2: {wave: sine 1kHz 1.4988V phase 119.5deg, range: 500mV/div}
measure: [vmax, rms, phase]
```

</details>

### オシロスコープと信号発生器

信号発生器・電源の読み替えは 4-1 と同じ ([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)・
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。AD 版は 1− と 2− を浮いた N に挿す差動の測り方で、
汎用オシロのグランドクリップは N に当てられない (当てると N が GND に落ち、4-4 の中性線つきの Y になって検定器が働かない)。

- 汎用オシロでは、CH1 の先端を 42 列 (b 線)、CH2 の先端を 46 列 (N) に当て、グランドクリップは 2 本とも GND のレールにする。
  Math の CH1 − CH2 が Rb の電圧。Rc は CH1 を 49 列に移して同じように引く
- 差は 0.4〜1.5 V あり、8 bit でも埋もれない。プローブの 1 MΩ (メグオーム) は N の 1 kΩ 台のインピーダンスに比べて十分大きい
- 2 ch の FG の位相の符号は機種で違う (4-1)。「W2 を −120°」の代わりに、FG の CH2 の位相を逆にした 2 つの回で明るい側が入れ替わることを確かめればよい

## 見るべき値

計算値 (相電圧の振幅 1 V、1 kHz、Ca = 100 nF、Rb = Rc = 1.6 kΩ。オペアンプは理想)。

| 量 | 正相 (W2 −120°) | 逆相 (W2 +120°) |
| --- | --- | --- |
| Rb の電圧 (CH1 の振幅) | **1.499 V** | 0.402 V |
| Rc の電圧 (CH2 の振幅) | 0.402 V | **1.499 V** |
| CH1 に対する CH2 の Phase | −119.5° | +119.5° |
| Rb の電力 (平均) | 0.702 mW | 0.050 mW |
| Rc の電力 (平均) | 0.050 mW | 0.702 mW |
| 浮いた N の電圧 (GND に対して) | 0.633 V、+108.2° | 0.633 V、+108.2° |

C の値を替えたとき (正相、R = 1.6 kΩ のまま)。

| Ca | 1/(ωC) | Rb の電圧 | Rc の電圧 | 電力の比 Rb / Rc |
| --- | --- | --- | --- | --- |
| 47 nF | 3,386 Ω | 1.204 V | 0.536 V | 5.0 |
| 100 nF | 1,592 Ω | 1.499 V | 0.402 V | 13.9 |
| 220 nF | 723 Ω | 1.811 V | 0.834 V | 4.7 |

分かること:

- **コンデンサの相の次の相 (正相では b) のランプが明るい。** 相順を逆にすると明るい側が入れ替わる。電圧の大きさの比は 3.7 倍、電力では 14 倍
- 浮いた N は、どちらの相順でも同じ所 (0.633 V、+108°) に動く。変わるのは b と c の電圧の差し引き
- 1/(ωC) = R の近くで明暗の差が最も大きい。C を倍や半分にずらしても比は 5 倍ほど残り、向きは変わらない。周波数を変えたときも同じ
- 2 つの電圧の位相差はほぼ 120° のまま。相順を読むのは明るさの差であり、位相ではない
- 抵抗の代わりにランプ (電球) を使うと、熱で抵抗が増えるので明るい側の電圧はさらに上がる。向きは同じ

## LTspice での確かめ

`sim/09-phase-sequence.cir` で 1 kHz の AC 解析を行った。正相と逆相の 2 組を 1 つのデッキに並べ、電源は 4-1 と同じく理想オペアンプの反転加算で 3 相目を作った。
位相は `.meas` の符号が当てにならない (ツールの癖) ので、大きさを LTspice で、位相はフェーザの算術で確かめた。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 正相の Rb / Rc の電圧 | 1.499 / 0.402 V | 1.4988 / 0.4016 V | 合う |
| 逆相の Rb / Rc の電圧 | 0.402 / 1.499 V | 0.4016 / 1.4988 V | 合う |
| N の電圧 | 0.633 V、+108.2° | 0.6335 V、108.16° | 合う |
| 1 相目の線電流 | 0.84 mA | 0.842 mA | 合う |
| CH2 の位相 (CH1 に対して) | −119.5° | 算術 138.88° − (−101.65°) = 240.5° = −119.5° | 合う (算術) |
| C を替えた表 (47 / 220 nF) | 1.204・0.536 / 1.811・0.834 V | 算術 (Python のフェーザ計算) | 合う (算術) |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen・Supplies・Scope の節)。

参考: [三相交流](https://ja.wikipedia.org/wiki/%E4%B8%89%E7%9B%B8%E4%BA%A4%E6%B5%81)
