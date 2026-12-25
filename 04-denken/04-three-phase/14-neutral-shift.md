---
book: denken
chapter: 4
id: 4-14
title: 中性点の移動 — 中性線を外した不平衡 Y
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 4-14 中性点の移動 — 中性線を外した不平衡 Y

4-6 では、不平衡な Y 負荷に中性線をつなぎ、足りない電流が中性線を流れるのを見た。中性線があれば、
各相の負荷には電源の相電圧がそのままかかる。**中性線を外すと**、負荷の中性点 N は電源の中性点から離れて動き
(**中性点の移動**)、各相の電圧が不ぞろいになる。軽い負荷 (抵抗の大きい相) ほど電圧が上がる。

家庭の単相 3 線式で中性線が切れると、片側の電灯が暗く、もう片側が明るくなって機器が壊れることがある。
理由はこの題と同じだ。4-6 と同じ 1 kΩ (キロオーム)・2 kΩ・1 kΩ の Y で、中性線を外して測る。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| V̇_N = (V̇_a / R_a + V̇_b / R_b + V̇_c / R_c) / (1/R_a + 1/R_b + 1/R_c) | 浮いた中性点の電圧 (ミルマンの定理、1-11)。電源の中性点 (GND) が基準 |
| 平衡 (R がそろう) なら V̇_N = 0 | 1 + a² + a = 0 (4-6) |
| 各相の負荷の電圧 = V̇_k − V̇_N | 移動した N から測った電圧 |
| R_b を大きくすると V̇_N は b 相と逆向き (+60°) へ動く | b 相の負荷の電圧が上がる。R_b → ∞ で 1.5 V (欠相、4-13) |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/circuit/14-neutral-shift.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 三相電源と不平衡な Y 負荷 (中性線なし)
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
  M1: voltmeter 12,3 12,5 l=$\mathrm{CH1}$
  G4: ground 12,5
  Ra: resistor 16,3 18,3 1k
  Rc: resistor 16,6 18,6 1k
  Rb: resistor 16,9 18,9 2k
  M2: voltmeter 22,9 22,11 l=$\mathrm{CH2}$
  G5: ground 22,11
wires:
  - 1,3 -- 3,3 -- 12,3 -- 16,3
  - 1,9 -- 4,9 -- 16,9
  - 3,5 -- 4,5 -- 7,5
  - 4,5 -- 4,7
  - 7,4 -- 7,5
  - 7,5 |- U1.-
  - 6,7 |- U1.+
  - 10,4 -- 10,6
  - U1.out -- 10,6 -- 16,6
  - 18,3 -- 20,3 -- 20,6 -- 20,9
  - 18,6 -- 20,6
  - 18,9 -- 20,9 -- 22,9
notes:
  - text 9,2: 1 相目 (a)
  - text 11,7: 3 相目 (c)
  - text 9,8: 2 相目 (b)
  - text 20.3,4: N
spice:
  U1: vp=5 vn=-5
```

</details>

- 左は 4-1 の三相電源。3 つの相電圧の和は 0 なので、電源の中性点は GND
- Ra・Rc (1 kΩ) と Rb (2 kΩ) が不平衡な Y 負荷。N は**どこにもつながない** (4-6 の RN を外した形)
- CH1 は 1 相目 (GND 基準、位相の基準)、CH2 は N の電圧 (GND 基準) = 中性点の移動 V_N

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| R1・R2・Rf | 抵抗 (1/4 W) | 10 kΩ (4-1 の三相電源) |
| U1 | オペアンプ | TL071 (4-1) |
| Ra・Rc | 抵抗 (1/4 W) | 1 kΩ |
| Rb | 抵抗 (1/4 W) | 2 kΩ。替えて 10 kΩ・470 Ω も使う |
| — | 電源 | AD の Supplies の ±5 V (TL071)。三相は Wavegen の W1・W2 (1 kHz、振幅 1 V) |

線電流は最大 1.2 mA (Rb = 470 Ω のとき a・c 相) で、Wavegen と TL071 の出力に十分小さい。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/breadboard/14-neutral-shift.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery (Rb = 2 kΩ、1 回目)
# 上のブロック: TL071 の入力側と R1・R2、右に Y 負荷。下のブロック: 出力側と Rf、g・j・h 行で 3 相を右へ運ぶ
board: full
parts:
  R1: resistor b17 b21 10k
  R2: resistor c25 c21 10k
  Rf: resistor i21 i14 10k
  U1: dip8 @ f13 r180 TL071
  Ra: resistor b35 b39 1k
  Rb: resistor b42 b46 2k
  Rc: resistor b49 b53 1k cap=above
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V-, W1, V+, GND, W2, 1-, 2-, 1+, 2+]
wires:
  - AD.V+ -- +t19 red
  - AD.GND -- -t21 black
  - AD.1- -- -t27 black
  - AD.2- -- -t29 black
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
  - d39 -- d46 green
  - c46 -- c53 green
  - AD.1+ -- a35 yellow
  - AD.2+ -- a39 pink
notes:
  - text small: 35・42・49 列が a・b・c 相。39・46・53 列を束ねた緑の線が N (GND につながない)
```

</details>

- 三相電源の部分 (13〜25 列) は 4-6 と同じ。負荷も 4-6 と同じ並びで、RN と N から GND への線が無い
- 1 回目: 1+ を 35 列 (a 相)、2+ を 39 列 (N)。1− と 2− は GND のレール
- 2 回目 (各相の負荷の電圧): 1+ を 35 列、1− を 39 列 (Ra の両端)、2+ を 42 列、2− を 46 列 (Rb の両端) に挿し替える。
  Rc は 2+ を 49 列、2− を 53 列にして測る
- Rb を 10 kΩ・470 Ω に替えて、1 回目と 2 回目を繰り返す

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、1 kHz、Amplitude 1 V、Phase 0°。W2: 同じく Phase −120° |
| Supplies | V+ = 5 V、V− = −5 V |
| Scope (1 回目) | CH1 = a 相 (500 mV/div)、CH2 = N (100 mV/div)。Trigger は CH1 の立ち上がり 0 V |
| Scope (2 回目) | CH1 = Ra の両端 (差動)、CH2 = Rb の両端 (差動)。どちらも 500 mV/div |
| Measure | CH1・CH2 の Amplitude、CH1 に対する CH2 の Phase |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/scope/14-neutral-shift-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 1 回目 (Rb = 2 kΩ) — N (CH2) は 0.200 V、a 相より 60° 進む
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
ch2: {wave: sine 1kHz 0.2V phase 60deg, range: 100mV/div}
measure: [vmax, phase]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/scope/14-neutral-shift-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 2 回目 (Rb = 2 kΩ) — Ra (CH1) 0.917 V、Rb (CH2) 1.200 V
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.9165V, range: 500mV/div}
ch2: {wave: sine 1kHz 1.2V phase -109.1deg, range: 500mV/div}
measure: [vmax, phase]
```

</details>

### オシロスコープと信号発生器

信号発生器・電源の読み替えは 4-1 と同じ ([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)・
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。1 回目は GND 基準なので、汎用オシロでもそのまま測れる
(CH1 の先端を 35 列、CH2 の先端を 39 列、グランドクリップは 2 本とも GND のレール)。

- 2 回目の差動の所は、グランドクリップを N に当てない (当てると N が GND に落ち、4-6 の中性線つきに戻る)。
  2 本の先端を R の両端に当て、Math の CH1 − CH2 で引く
- N の電圧は 0.2〜0.43 V で、1 V の CH1 と V/div を分けて読む

## 見るべき値

計算値 (相電圧の振幅 1 V、Ra = Rc = 1 kΩ、オペアンプは理想)。位相は 1 相目 (W1) に対する値。

| Rb | N の電圧 (CH2、1 回目) | Ra の電圧 | Rb の電圧 | Rc の電圧 | 負荷の電力 |
| --- | --- | --- | --- | --- | --- |
| 1 kΩ (平衡) | 0 V | 1.000 V | 1.000 V | 1.000 V | 1.500 mW |
| **2 kΩ** | **0.200 V、+60°** | **0.917 V、−10.9°** | **1.200 V、−120°** | **0.917 V、+130.9°** | 1.200 mW |
| 10 kΩ | 0.429 V、+60° | 0.869 V | 1.429 V | 0.869 V | 0.857 mW |
| 470 Ω | 0.273 V、−120° | 1.161 V | 0.727 V | 1.161 V | 1.910 mW |
| 外す (4-13) | 0.500 V、+60° | 0.866 V | 1.500 V (切れ目) | 0.866 V | 0.750 mW |

中性線があれば (4-6)、どの Rb でも 3 つの負荷の電圧は 1.000 V のまま。

分かること:

- **中性線が無いと、不平衡で中性点が動き、各相の電圧が変わる。** 動く向きは「重い相に寄り、軽い相から離れる」。Rb が大きい (軽い) と N は b 相と逆向き (+60°) へ、Rb が小さい (重い) と b 相の向き (−120°) へ動く
- **軽い負荷ほど電圧が上がる。** Rb = 10 kΩ では Rb に 1.43 倍の電圧がかかる。電灯の数が少ない側の電球が切れやすいのはこのため
- 重い相の電圧は下がる (Rb = 470 Ω で 0.727 V)
- 電圧が変わるので、Y の 3 相の電力も中性線ありとは違う (Rb = 2 kΩ で 1.25 mW → 1.20 mW)
- 4-13 の欠相は、この題の Rb → ∞ に当たる。N は a と c の中点へ動く

## LTspice での確かめ

`sim/14-neutral-shift.cir` で 1 kHz の AC 解析を行った。Rb = 2 kΩ・10 kΩ・470 Ω の 3 組を 1 つのデッキに並べ、
電源は 4-1 と同じく理想オペアンプの反転加算で 3 相目を作った。位相は `.meas` の符号が当てにならないので、
符号はミルマンの式の算術 (Python) で確かめた。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| Rb = 2 kΩ の N | 0.200 V、+60° | 0.2000 V、60.0° | 合う |
| Rb = 2 kΩ の Ra / Rb / Rc | 0.917 / 1.200 / 0.917 V | 0.9165 / 1.2000 / 0.9165 V | 合う |
| Rb = 10 kΩ の N / Ra / Rb | 0.429 / 0.869 / 1.429 V | 0.4286 / 0.8690 / 1.4286 V | 合う |
| Rb = 470 Ω の N | 0.273 V、−120° | 0.2732 V、(−)120.0° (算術で −120°) | 合う |
| Rb = 470 Ω の Ra / Rb | 1.161 / 0.727 V | 1.1610 / 0.7268 V | 合う |
| 図4 の位相差 | −109.1° | 算術 −120° − (−10.9°) | 合う (算術) |
| 電力 | 1.200 / 0.857 / 1.910 mW | 算術 Σ V² / (2R) | 合う (算術) |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen・Supplies・Scope の節)。

参考: [ミルマンの定理](https://ja.wikipedia.org/wiki/%E3%83%9F%E3%83%AB%E3%83%9E%E3%83%B3%E3%81%AE%E5%AE%9A%E7%90%86)
