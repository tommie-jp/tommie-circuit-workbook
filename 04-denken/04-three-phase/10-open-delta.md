---
book: denken
chapter: 4
id: 4-10
title: V 結線 — 2 台で三相を作る、出力は Δ の 1/√3
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 4-10 V 結線 — 2 台で三相を作る、出力は Δ の 1/√3

単相変圧器 3 台を Δ (デルタ) に結んだ三相の電源から 1 台を外しても、残りの 2 台で三相を送り続けられる。
これが **V 結線 (開放 Δ 結線)** だ。2 つの巻線の電圧が 60° ずれていれば、3 本目の線間電圧は
2 つの差として自然に出てくる。代わりに、2 台で出せる電力は Δ の 1/√3 に下がる。

この題では Analog Discovery (AD) の W1・W2 を 2 台の変圧器の二次巻線に見立てる。W1 を a-b 間、
W2 を c-b 間に置き、b 線を GND にする。4-1 では 3 相目を OP アンプで作ったが、**V 結線なら 2 ch だけで三相が揃う**。
変圧器そのものの結線 (Y-Δ の位相のずれ) は 8-9 で扱う。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| V̇_ab = V∠0°、V̇_cb = V∠60° | 2 台の巻線の電圧 (W1・W2)。b 端を共通にする |
| V̇_ca = V̇_cb − V̇_ab = V∠120° | 3 本目の線間電圧は差として出る。大きさは同じ V |
| P_V = √3 V I | V 結線の出力。I は巻線 (= 線) の電流 |
| P_Δ = 3 V I | 同じ巻線 3 台を Δ に結んだときの出力 |
| P_V / P_Δ = 1/√3 = 0.577 | 1 台を外すと出力は 2/3 ではなく 0.577 倍 |
| 利用率 √3 V I / (2 V I) = 0.866 | 2 台の定格の和に対して出せる割合 |
| P_1 = V I cos(θ (シータ) + 30°)、P_2 = V I cos(θ − 30°) | 2 つの巻線の電力。力率 1 の負荷でも各巻線の力率は 0.866 |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/circuit/10-open-delta.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 V 結線の電源 (W1・W2) と Y 負荷 (N は浮かせる)
style:
  standard: jis
  pitch: 1.2
parts:
  V1: sine 2,3 2,6 l=$\mathrm{W1}$
  V2: sine 2,9 2,6 l=$\mathrm{W2}$
  G1: ground 4,7
  Ra: resistor 9,3 11,3 1k
  Rb: resistor 9,6 11,6 1k
  Rc: resistor 9,9 11,9 1k
  M1: voltmeter 6,3 6,6 l=$\mathrm{CH1}$
  M2: voltmeter 9,1 11,1 l=$\mathrm{CH2}$
wires:
  - 2,3 -- 6,3 -- 9,3
  - 2,6 -- 4,6 -- 6,6 -- 9,6
  - 4,6 -- 4,7
  - 2,9 -- 9,9
  - 9,1 -- 9,3
  - 11,1 -- 11,3
  - 11,3 -- 13,3 -- 13,6 -- 13,9
  - 11,6 -- 13,6
  - 11,9 -- 13,9
notes:
  - text 7,2.5: a 線
  - text 7,5.5: b 線 (GND)
  - text 7,8.5: c 線
  - text 13.3,4: N
```

</details>

- V1 (W1) が a-b 間の巻線、V2 (W2) が c-b 間の巻線。2 つの下の端 (b) は共通で GND。b 線の電流は GND を通って戻る
- Ra・Rb・Rc (1 kΩ (キロオーム)) が平衡な Y 負荷。N はどこにもつながない
- CH1 は W1 の電圧 (a 線、GND 基準)、CH2 は Ra の両端 (差動) で、÷ 1 kΩ が a 線の電流 = W1 の巻線の電流

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| Ra・Rb・Rc | 抵抗 (1/4 W) | 1 kΩ |
| V1・V2 | AD の Wavegen | W1・W2。1 kHz、振幅 1 V。W2 は W1 より 60° 進める |

OP アンプも Supplies も使わない。線電流は振幅 0.577 mA で、Wavegen の上限 (この本は 10 mA で組む、0-1) に十分小さい。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/breadboard/10-open-delta.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery (1 つ目の巻線の電力を測る)
board: half
parts:
  Ra: resistor b12 b16 1k
  Rb: resistor b19 b23 1k
  Rc: resistor b26 b30 1k cap=above
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [2+, 1+, W1, 2-, GND, 1-, W2]
wires:
  - AD.W1 -- a12 yellow
  - c12 -- c9 yellow
  - d9 -- d6 yellow
  - AD.1+ -- a9 yellow
  - AD.2+ -- a6 pink
  - AD.2- -- a16 white
  - AD.GND -- -t18 black
  - AD.1- -- -t20 black
  - a19 -- -t19 black
  - AD.W2 -- a26 orange
  - d16 -- d23 green
  - c23 -- c30 green
notes:
  - text small: 12 列が a 線 (6・9 列へ延ばす)、19 列が b 線 (GND)、26 列が c 線。16・23・30 列を束ねた緑の線が N
```

</details>

- Ra (12〜16 列)・Rb (19〜23 列)・Rc (26〜30 列) の右の端を d 行と c 行の緑の線で束ねて N にする。N は GND につながない
- a 線 (12 列) は黄の線で 9 列と 6 列へ延ばし、1+ (a9) と 2+ (a6) を挿す。2− は N (a16)
- b 線は 19 列から黒い線で GND のレール (−t) へ。W1・W2 の戻りは AD の GND を通る
- 2 つ目の巻線を測るときは、1+ を c 線 (e26)、2+ を c 線 (d26)、2− を N (e30) に挿し替える。1− は GND のまま

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、1 kHz、Amplitude 1 V、Phase 0°。W2: Sine、1 kHz、Amplitude 1 V、**Phase +60°** |
| Scope (1 回目) | 線間電圧: CH1 = a 線 (a9)、CH2 = c 線 (2+ を e26、2− を GND のレール)。どちらも 500 mV/div |
| Math (1 回目) | M1 = C2 − C1 (= v_ca、3 本目の線間電圧) |
| Scope (2・3 回目) | 巻線の電力: CH1 = 巻線の電圧 (500 mV/div)、CH2 = R の両端 (差動、500 mV/div)。Average を 16 回 |
| Math (2・3 回目) | M1 = C1 × C2 / 1000 (単位 W、100 µW/div (マイクロワット))。Measure で Average |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/scope/10-open-delta-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 1 回目 — W2 (CH2) は W1 (CH1) より 60° 進み、差 (Math) は 120° 進む
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
ch2: {wave: sine 1kHz 1V phase 60deg, range: 500mV/div}
math: {expr: ch2 - ch1, unit: V, range: 500mV/div}
measure: [vmax, phase]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/scope/10-open-delta-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 2 回目 — a 線の電流 (CH2) は巻線の電圧より 30° 遅れ、P_1 = 0.250 mW
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
ch2: {wave: sine 1kHz 0.5774V phase -30deg, range: 500mV/div}
math: {expr: ch1 * ch2 / 1000, unit: W, range: 100uW/div, position: -2div}
measure: [vmax, avg, phase]
```

</details>

3 回目 (2 つ目の巻線、W2 と c 線の電流) は、CH1 を W2 にしてトリガを取る。図4 の CH2 の位相が −30° から **+30° (進み)** に
替わるだけで、Math の Average は同じ P_2 = 0.250 mW になる。

### オシロスコープと信号発生器

信号発生器・電源の読み替えは 4-1 と同じ ([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)・
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。要るのは 2 ch で位相を決められる FG で、
W2 の Phase を +60° にする (符号の約束は機種で違う。1 回目の Math の振幅が 1 V になるほうが正しい。逆なら √3 V になる)。

- CH2 で R の両端を差動で測る所は、汎用オシロでは N にグランドクリップを当てられない。2 本の先端を R の両端に当て、Math の CH1 − CH2 で引く
- 電力 (2・3 回目) は、汎用オシロの 2 ch では「巻線の電圧」と「R の両端の差」の 3 点が要る。4-8 のように N を GND につなぐ手は使えない
  (この題は b 線が GND なので、N をつなぐと Rb が短絡される)。巻線の電圧を CH1、R の 2 つの端を CH2 と CH3 に入れて
  Math で (CH2 − CH3) × CH1 を作れる 4 ch のオシロで測るか、電力の回は AD の差動の入力に任せる

## 見るべき値

計算値 (W1・W2 の振幅 1 V、R = 1 kΩ)。

| 量 | 値 |
| --- | --- |
| 3 つの線間電圧 v_ab・v_bc・v_ca の振幅 | 1.000 V (3 つとも) |
| v_ca (Math C2 − C1) の位相 (W1 に対して) | +120° |
| 相電圧 (各 R の両端) の振幅 | 0.577 V (= 1/√3) |
| 線電流 = 巻線の電流の振幅 | 0.577 mA |
| a 線の電流の、W1 に対する位相 | −30° (遅れ) |
| c 線の電流の、W2 に対する位相 | +30° (進み) |
| P_1 (W1 の巻線) | 0.250 mW (= 0.707 V × 0.408 mA × cos 30°) |
| P_2 (W2 の巻線) | 0.250 mW |
| 負荷の電力 3 V_p² / R | 0.500 mW (P_1 + P_2 と同じ) |

Δ と比べる (巻線の電流の実効値を同じ 0.408 mA にそろえる)。

| 結線 | 巻線の数 | 線電流 | 出力 | 巻線の皮相電力の和 |
| --- | --- | --- | --- | --- |
| V (この題) | 2 | 0.408 mA | 0.500 mW (√3 V I) | 0.577 mVA |
| Δ | 3 | 0.707 mA (√3 倍) | 0.866 mW (3 V I) | 0.866 mVA |
| 比 V / Δ | — | — | **0.577 = 1/√3** | — |

分かること:

- **2 つの電源だけで、大きさの等しい 3 つの線間電圧が 120° ずつずれて出る。** 3 本目は 2 つの差 (Math) で、OP アンプは要らない
- V 結線では**巻線の電流がそのまま線電流**になる。Δ では巻線の電流は線電流の 1/√3 (4-3) で済む。同じ巻線で比べると、V の出力は Δ の 1/√3
- 負荷の力率が 1 でも、2 つの巻線の電流は電圧より 30° ずれる。各巻線は力率 0.866 で働き、定格 (皮相電力) の 86.6 % しか有効電力にできない (利用率)
- P_1・P_2 は二電力計法 (4-8) の 2 つの読みと同じ形。θ = 0 で等しく、力率が下がると片方が大きくなる
- 実物の変圧器は巻線のインピーダンスで電圧が下がり、V 結線は 2 台なので 3 つの線間電圧が少し不平衡になる。この題の Wavegen は出力のインピーダンスが小さく、不平衡は見えない

## LTspice での確かめ

`sim/10-open-delta.cir` で 1 kHz の AC 解析を行った。W1 = 1 V∠0°、W2 = 1 V∠60° の理想の電圧源と 1 kΩ の Y 負荷で、
電力は `.meas` で 0.5 Re(V I*) を出した。位相は `.meas` が符号を落とすので、フェーザの算術で符号を確かめた。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| v_ca の振幅・位相 | 1.000 V、+120° | 1.0000 V、120.0° | 合う |
| 相電圧 (a・b・c) | 0.577 V | 0.5774 / 0.5774 / 0.5774 V | 合う |
| 巻線の電流 (W1・W2) | 0.577 mA | 0.5774 / 0.5774 mA | 合う |
| a 線の電流の位相 (W1 に対して) | −30° | 大きさ 30.0° (算術で V̇_an = 0.5 − j0.289 = ∠−30°) | 合う |
| c 線の電流の位相 (W2 に対して) | +30° | V̇_cn = 90.0°、W2 = 60° で +30° | 合う |
| P_1 / P_2 | 0.250 / 0.250 mW | 0.2500 / 0.2500 mW | 合う |
| Δ との比 | 0.577 | 算術 0.500 / 0.866 = 0.577 | 合う (算術) |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen・Scope の節)。

参考: [三相交流](https://ja.wikipedia.org/wiki/%E4%B8%89%E7%9B%B8%E4%BA%A4%E6%B5%81)
