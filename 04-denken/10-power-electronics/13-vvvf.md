---
book: denken
chapter: 10
id: 10-13
title: VVVF — 周波数と電圧を一緒に変えて BLDC を回す
tier: 200
source: 自作
board: BB
---

# 10-13 VVVF — 周波数と電圧を一緒に変えて BLDC を回す

9-6 では、三相の方形波の**周波数**で BLDC の速さ (同期速度 N = 120 f / p) を決めた。電圧はいつも 5 V だったので、
ゆっくり回すときも巻線には同じ大きな電流 (0.4 A ほど) が流れ、L293D とモータが温まった。電車やエアコンのインバータは、
周波数を下げるときに電圧も一緒に下げる (**VVVF**: 可変電圧・可変周波数)。比 V / f を一定にすると、誘導モータでは
磁束が一定に保たれ、低い速さで電流が流れすぎない。ここでは 9-6 の回路の L293D の前に 74HCT08 (AND) を入れ、
三相の H の間を 20 kHz の PWM で刻んで電圧を D (デューティ比) 倍にする。f と D を比例させて回す。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| N = 120 f / p | 速さは周波数だけで決まる (9-6)。p = 14 |
| V = D × 5 V | H の相に掛かる電圧の平均。PWM のデューティ比で決まる (10-3 の降圧と同じ考え) |
| V / f = 一定 | VVVF。ここでは 5 V / 14 Hz ≒ 0.36 V/Hz にそろえる |
| I ≒ V / R (低い速さ) | この小さなモータは低い速さでは逆起電力が小さく、電流はほぼ電圧に比例する |
| P (電源) = 5 V × D × I | 電源から出る電力。D を下げると D² で減る |

| f | D | N | V = D × 5 V |
| --- | --- | --- | --- |
| 3.5 Hz | 25 % | 30 rpm | 1.25 V |
| 7 Hz | 50 % | 60 rpm | 2.5 V |
| 14 Hz | 100 % | 120 rpm | 5 V |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/circuit/13-vvvf.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 三相の 3 本 (DIO0-2) と PWM (DIO3) を 74HCT08 で AND して L293D へ
style:
  standard: jis
  pitch: 1.2
parts:
  A1:
    type: device
    at: 1,2
    label: AD Patterns
    pins: [DIO0, DIO1, DIO2, DIO3, GND]
    turn: mirror
  U2A: and 8,3 74HCT08
  U2B: and 8,5.5 74HCT08
  U2C: and 8,8 74HCT08
  U1A: buffer 11,3
  U1B: buffer 11,5.5
  U1C: buffer 11,8
  M1:
    type: device
    at: 16,1
    label: BLDC 14P
    pins: [U, V, W]
  PWM: port 3.9,4.6
  PWM: port 6.3,3.6
  PWM: port 6.3,6.1
  PWM: port 6.3,8.6
  G1: ground 2.6,5
wires:
  - A1.DIO0 -| 5.5,2.5
  - 5.5,2.5 |- U2A.a
  - A1.DIO1 -| 5,5
  - 5,5 |- U2B.a
  - A1.DIO2 -| 4.5,7.5
  - 4.5,7.5 |- U2C.a
  - A1.DIO3 -| 3.9,4.6
  - A1.GND -| 2.6,5
  - 6.3,3.6 |- U2A.b
  - 6.3,6.1 |- U2B.b
  - 6.3,8.6 |- U2C.b
  - U2A.out -- U1A.in
  - U2B.out -- U1B.in
  - U2C.out -- U1C.in
  - U1A.out -- 13,3
  - 13,3 |- M1.U
  - U1B.out -- 13.6,5.5
  - 13.6,5.5 |- M1.V
  - U1C.out -- 14.2,8
  - 14.2,8 |- M1.W
notes:
  - text 6.85,2.6 small center: "1"
  - text 6.85,3.01 small center: "2"
  - text 8.3,2.82 small center: "3"
  - text 6.85,5.1 small center: "4"
  - text 6.85,5.51 small center: "5"
  - text 8.3,5.32 small center: "6"
  - text 6.85,7.6 small center: "9"
  - text 6.85,8.01 small center: "10"
  - text 8.3,7.82 small center: "8"
  - text 10.3,3.9 small: L293D 2 番から 3 番
  - text 10.3,6.4 small: L293D 7 番から 6 番
  - text 10.3,8.9 small: L293D 10 番から 11 番
```

</details>

- A1 は AD の Patterns (3.3 V の出力)。DIO0〜DIO2 は 9-6 と同じ 120° ずつずれた方形波 (周波数 f)、DIO3 は 20 kHz・デューティ比 D の PWM
- U2A〜U2C は 74HCT08 (2 入力 AND が 4 回路)。相の信号が H で PWM も H のときだけ出力が H になる。
  **74HC08 ではなく 74HCT08** にする。5 V で動かす 74HC08 は H と読む入力が 3.5 V 以上で、AD の 3.3 V では足りない。74HCT08 は 2.0 V 以上で H (TTL の入力)。
  ピンの並びは 74HC08 と同じ。使わない 4 回路目の入力 (12・13 番) は GND へ、電源は 14 番 (VCC) と 7 番 (GND)
- U1A〜U1C は L293D の 3 回路で、つなぎ方は 9-6 と同じ (電源と許可のピンも 9-6 のとおり)。L293D の入力が L の間は出力が GND につながるので、
  PWM の L の間、巻線の電流は L293D の下側を通って回り続ける (10-10 の還流と同じ)
- M1 は 9-6 と同じジンバル用の BLDC (2804、14 極、相間 約 10 Ω (オーム))。電源は USB の 5 V (1 A 以上)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/breadboard/13-vvvf.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
# 赤レール = 5 V (USB)、青レール = GND。上下は 30・31 列でつなぐ
board: full
parts:
  U2: dip14 @ e3 74HCT08
  U1: dip16 @ e14 L293D
  USB:
    type: device
    at: top
    label: USB 5V
    pins: ["+5V", GND]
  MOT:
    type: device
    at: top
    label: BLDC 14P
    pins: [U, V, W]
  AD:
    type: device
    at: bottom
    label: Analog Discovery
    pins: [DIO0, DIO3, DIO1, GND, DIO2, 1-, 1+, 2+, 2-]
wires:
  - USB.+5V -- +t1 red
  - USB.GND -- -t2 black
  - +t30 -- +b30 red
  - -t31 -- -b31 black
  - a3 -- +t3 red
  - a4 -- -t4 black
  - a5 -- -t5 black
  - j9 -- -b9 black
  - a14 -- +t14 red
  - a21 -- +t21 red
  - a17 -- -t17 black
  - a18 -- -t18 black
  - j14 -- +b14 red
  - j21 -- +b21 red
  - j17 -- -b17 black
  - j18 -- -b18 black
  - AD.DIO0 -- j3 yellow
  - AD.DIO3 -- j4 white
  - AD.DIO1 -- j6 green
  - AD.DIO2 -- j11 blue
  - f11 -- e11 blue
  - d11 -- d8 blue
  - g4 -- g7 white
  - h4 -- h2 white
  - f2 -- e2 white
  - c2 -- c7 white
  - i5 -- i15 yellow
  - g8 -- g20 green
  - c9 -- c20 blue
  - h16 -- h24 orange
  - f24 -- e24 orange
  - MOT.U -- a24 orange
  - i19 -- i26 purple
  - f26 -- e26 purple
  - MOT.V -- a26 purple
  - b19 -- b28 gray
  - MOT.W -- a28 gray
  - AD.GND -- -b10 black
  - AD.1- -- -b13 black
  - AD.1+ -- j16 orange
  - AD.2+ -- j19 purple
  - AD.2- -- -b20 black
```

</details>

- フルサイズのブレッドボード。左に 74HCT08 (3〜9 列)、右に L293D (14〜21 列)。どちらも切り欠きを左にし、下の列が 1 番から
- 74HCT08 の電源: 14 番 (e3) を赤、7 番 (f9) を青、使わない 12・13 番 (e5・e4) を青へ。L293D の電源と GND は 9-6 と同じ (16・9・1・8 番を赤、4・5・12・13 番を青)
- DIO0 → 1 番 (j3)、DIO1 → 4 番 (j6)、DIO2 → 11 列から溝を渡って d 行で 9 番 (8 列の上)。PWM (DIO3、白) は j4 の 2 番から、
  g 行で 5 番 (7 列)、h 行と 2 列で溝を渡って c 行で 10 番 (7 列の上) へ
- AND の出力: 3 番 (5 列) → i 行で L293D の 2 番 (1A、15 列)。6 番 (8 列) → g 行で 7 番 (2A、20 列)。8 番 (9 列の上) → c 行で 10 番 (3A、20 列の上)
- L293D の出力: 3 番 (1Y、16 列) → h 行で 24 列へ、溝を渡ってモータの U。6 番 (2Y、19 列) → i 行で 26 列へ、溝を渡って V。11 番 (3Y、19 列の上) → b 行で 28 列の W
- CH1 (1+) は 1Y の j16、CH2 (2+) は 2Y の j19。1−・2−・GND は下の青レール。74HCT08 の型番はピンの名前の表に無いので、図は番号だけ

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Patterns | DIO0・DIO1・DIO2: Clock、f、Duty 50 %、Phase 0°・120°・240°。DIO3: Clock、20 kHz、Duty D |
| Scope | CH1 = U (1Y)、CH2 = V (2Y)。2 V/div。図4 は 50 ms/div、図5 は 20 µs/div |
| 電源の電流 | USB の電流計 (USB チェッカー) を USB の 5 V の途中に挟む |
| 回転数 | 9-6 と同じく軸の小旗を 30 秒数える |

f と D を上の表の組で変える。D をそのままにして f だけ下げると、9-6 と同じ 0.4 A が流れ続ける。
図は 7 Hz・D 50 % のとき。L293D の出力の段で電圧が下がるので、H は約 4.3 V (0.23 A のとき、3 Ω のスイッチとみた計算値)。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/scope/13-vvvf-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 7 Hz・D 50 % — V (CH2) は U (CH1) より 120° (47.6 ms) 遅れる
time: 50ms/div
trigger: ch1 rising 2V
ch1: {wave: "= 4.3V * step(sin(2 * pi * 7Hz * t)) * step(sin(2 * pi * 20kHz * t))", range: 2V/div, position: 0.5div}
ch2: {wave: "= 4.3V * step(sin(2 * pi * 7Hz * t - 2.0944)) * step(sin(2 * pi * 20kHz * t))", range: 2V/div, position: -3.5div}
cursors: [0, 47.6ms]
measure: [vmax]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/scope/13-vvvf-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図5 U が H の間を拡大 — 20 kHz・D 50 % で 0 V と 4.3 V を行き来する
time: 20us/div
trigger: ch1 rising 2V
ch1: {wave: square 20kHz 2.15V offset 2.15V, range: 2V/div, position: -3div}
measure: [freq, duty, avg]
```

</details>

### オシロスコープと信号発生器

計器の読み替えは[回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md) と
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)。U と V は GND 基準なので、先端を j16 と j19、グランドクリップを下の青レールに当てる。

- AD の Patterns の代わりに要るのは、**120° ずつずれた 3 本の方形波と、20 kHz の PWM の 4 本**。9-6 の「Pico 2 で 3 本の方形波を出す」の
  プログラムに 4 本目の PWM を足すか (Pico 2 のハードウェアの PWM で 20 kHz を出す)、20 kHz・Duty D の方形波を FG から DIO3 の代わりに入れる。
  FG の出力は High 3.3 V か 5 V / Low 0 V (74HCT08 はどちらでも H と読む)
- 電源は安定化電源の 5 V、電流制限 0.8 A (D = 100 % で 0.41 A ほど、計算値)

## 見るべき値

電流は LTspice の値 (巻線は 1 相 5 Ω + 1 mH、L293D の出力は 3 Ω のスイッチ、逆起電力なし。どれも仮定)。回転数は 9-6 と同じ算術。

| f / D | 回転数 (30 秒) | U の H の平均 | 巻線の電流 (山) | 電源の電流 (平均) | 電源の電力 |
| --- | --- | --- | --- | --- | --- |
| 3.5 Hz / 25 % | 15 回 | 1.2 V ほど | 0.12 A | 26 mA | 0.13 W |
| 7 Hz / 50 % | 30 回 | 2.15 V | 0.23 A | 104 mA | 0.52 W |
| 14 Hz / 100 % | 60 回 | 3.8 V ほど | 0.42 A | 413 mA | 2.1 W |
| (比べる) 3.5 Hz / 100 % | 15 回 | 3.8 V ほど | 0.42 A | 413 mA | 2.1 W |

- **速さは f で決まり、D に依らない。** D を変えても 30 秒の回転数は同じ (脱調しない限り)。VVVF の「周波数」の側
- **V / f を一定にすると、低い速さで電流と電力が減る。** 3.5 Hz で D を 100 % のままにすると 0.13 W のところ 2.1 W を使い、ほとんどが巻線と L293D の熱になる
- D を下げすぎるとトルクが足りず、回転子が磁界に付いて行けなくなる (脱調)。f ごとに、回り続ける一番小さい D を探して表にする。
  実際の VVVF も、とても低い周波数では V / f の直線より少し高い電圧を掛ける (巻線の抵抗の電圧降下を補う)
- 誘導モータでは、V / f が一定なら磁束が一定になり、同じトルクを出せる。磁束 Φ (ファイ) ∝ V / f で、f だけを下げると磁束が増えて鉄心が飽和し、
  電流が大きく増える。この BLDC は磁石の回転子で鉄心も小さいので飽和は見えないが、電圧を周波数に合わせる制御の形は同じ

## LTspice での確かめ

`sim/13-vvvf.cir` で、6 ステップの三相 (3.5・7・14 Hz) と 20 kHz の PWM (D = 25・50・100 %) を理想の AND で合わせ、
L293D を 3 Ω のスイッチ、モータを星形の 1 相 5 Ω + 1 mH (逆起電力なし) とみて過渡解析した (どれも仮定)。モータの回転と脱調は SPICE に無い。実測ではない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 巻線の電流の山 (25 / 50 / 100 %) | 0.12 / 0.23 / 0.42 A | 0.120 / 0.229 / 0.416 A | 合う |
| 電源の電流の平均 | 26 / 104 / 413 mA | 26.0 / 103.7 / 412.8 mA | 合う |

</details>

算術: 6 ステップの 1 つの状態では、2 相が並列で 1 相に直列なので 5 + 2.5 = 7.5 Ω、スイッチも 3 + 1.5 = 4.5 Ω で、合わせて 12 Ω。
電流は D × 5 V ÷ 12 Ω = 0.42 × D A。電源の電流は PWM の H の間だけ流れるので、その D 倍 (0.42 × D² A)。回転数は 120 × f / 14 × 0.5 分。

## 出典

自作。74HCT08 の入力の電圧は TI の [SN74HCT08 のデータシート](https://www.ti.com/lit/ds/symlink/sn74hct08.pdf)、
L293D のピンは TI の [L293D のデータシート](https://www.ti.com/lit/ds/symlink/l293d.pdf)。

参考: [VVVF インバータ制御 (Wikipedia)](https://ja.wikipedia.org/wiki/VVVFインバータ制御)
