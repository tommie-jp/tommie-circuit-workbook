---
book: denken
chapter: 10
id: 10-11
title: 昇降圧チョッパ — 出力の極性が反転する
tier: 200
source: 自作
board: BB
---

# 10-11 昇降圧チョッパ — 出力の極性が反転する

降圧チョッパ (10-3) と昇圧チョッパ (10-4) と同じ部品 (2N7000・1N5819・1 mH・10 µF (マイクロファラド)) を、もう一通りに並べる。
スイッチがオンの間にコイルへ電流をため、オフの間にその電流をダイオードから出力へ流す。コイルの電流は向きを変えないので、
出力は入力と**逆の極性**になる。大きさはデューティ比 D で入力より小さくも大きくもでき (**昇降圧**)、D = 50 % で入力と同じになる。
ここでは入力に AD の Supplies の V− (−5 V) を使い、出力を GND より上 (正) に取り出す。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| \|Vout\| = \|Vin\| × D / (1 − D) | 出力電圧の大きさ (連続モード)。極性は入力と逆 |
| D × \|Vin\| = (1 − D) × (Vout + VF) | コイルの電圧の平均は 0。オンの間は \|Vin\|、オフの間は Vout + VF (D1 の順電圧) が逆向きに掛かる |
| I_L (平均) = Iout / (1 − D) | 出力の電流はオフの間だけ流れ込むので、コイルの電流はそれより大きい |
| ΔI (Δ はデルタ) = \|Vin\| × D / (L × f) | コイルの電流のリップル。10-4 と同じ形 |
| ΔVout ≒ Iout × D / (f × C) | 出力電圧のリップル |

D = 25 % で 1/3 倍 (1.67 V)、50 % で 1 倍 (5.00 V)、60 % で 1.5 倍 (7.50 V) (理想)。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/circuit/11-buck-boost.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 昇降圧チョッパ。入力は -5 V、出力 Y は GND より上
style:
  standard: jis
  pitch: 1.2
parts:
  Vin: vsource 1,6 1,11 5
  L1: inductor 6,6 6,8 1m
  Q1: nmos-e 6,9 2N7000
  Vg: square 3,9 3,10 l=$\mathrm{W1}$
  D1: schottky 8,8 10,8 1N5819
  M2: voltmeter 8,8 8,10 l=$\mathrm{CH2}$
  C1: ecap 12,4 12,7 10u
  RL: resistor 14,4 14,7 470
  M1: voltmeter 16,4 16,7 l=$\mathrm{CH1}$
  G1: ground 3.5,6
  G2: ground 12,7
  G3: ground 14,7
  G4: ground 16,7
  G5: ground 8,10
wires:
  - 1,6 -- 6,6
  - 6,8 -- 8,8
  - 6,8 -- Q1.D
  - Q1.G -| 3,9
  - Q1.S |- 6,11
  - 1,11 -- 3,11 -- 6,11
  - 3,10 -- 3,11
  - 10,8 -- 10,4 -- 12,4 -- 14,4 -- 16,4
notes:
  - text 5.4,7.6 blue: X
  - text 10.4,3.5 blue: Y
  - text 1.4,11.6 blue: -5 V
```

</details>

- Vin は AD の Supplies の V− (−5 V)。電源の + が GND、− が −5 V の線
- Q1 (2N7000) のソースを −5 V に置く。ゲートの W1 は −5 V と 0 V を行き来する方形波 (100 kHz)。V_GS は 0 V と 5 V になり、
  10-3 と同じく確実にオン・オフする
- Q1 がオンの間、X は −5 V で、L1 (1 mH) に GND から X へ向かう電流がたまる。オフになると L1 は同じ向きの電流を流し続けようとして
  X を押し上げ、電流は X → D1 → Y → C1・RL → GND → L1 と回る。だから Y は GND より上 (正) になる
- C1 (10 µF、25 V の電解) と RL (470 Ω (オーム)) が出力。C1 の + は Y
- CH1 は出力 Y、CH2 はスイッチの節点 X。どちらも GND から測る

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/breadboard/11-buck-boost.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
# 上の青レール (-t) = GND、下の青レール (-b) = -5 V (AD の V-)
board: half
parts:
  Q1: transistor h5(S) h6(G) h7(D) 2N7000
  L1: inductor/axial c7 c11 1m
  D1: schottky g7(A) g13(K) 1N5819
  C1: capacitor/electrolytic d13(+) d16(-) 10u v=25V
  RL: resistor b13 b19 470
  ADT:
    type: device
    at: top
    label: Analog Discovery (GND・CH1・2-)
    pins: [GND, 2-, 1+, 1-]
  ADB:
    type: device
    at: bottom
    label: Analog Discovery (V-・W1・2+)
    pins: [V-, W1, 2+]
wires:
  - ADT.GND -- -t3 black
  - ADT.2- -- -t9 black
  - ADB.V- -- -b2 blue
  - j5 -- -b5 blue
  - ADB.W1 -- j6 yellow
  - ADB.2+ -- j7 green
  - e7 -- f7 green
  - a11 -- -t11 black
  - e13 -- f13 orange
  - a16 -- -t16 black
  - a19 -- -t19 black
  - ADT.1+ -- a13 orange
  - ADT.1- -- -t22 black
```

</details>

- 上の青レールが GND、下の青レールが −5 V (AD の V−)。下の青レールへの線は、負の電源なので青にした。赤レールは使わない
- Q1 は平らな面を手前にして左から S・G・D (5・6・7 列、下のブロック)。S (j5) を下の青レール (−5 V)、G (j6) に W1、D (7 列) が X
  ※ **実物で確かめる: onsemi の 2007 年版の図は S G D、2022 年版の表は D G S で食い違う。この教科書の図のピンの名前は 2007 年版 (S G D) に従う。実物はテスタで確かめる**
- X (7 列) は、下で D1 のアノード (g7) と CH2 の 2+ (j7)、溝を渡って上で L1 (c7〜c11)。L1 の 11 列は上の青レール (GND) へ
- D1 のカソード (13 列) が Y。溝を渡って上の 13 列で RL (b13〜b19) と C1 (+ が d13、− が d16)。19 列・16 列を GND へ。CH1 の 1+ は a13
- **C1 の向きに気をつける。** 出力は正なので + が Y。−5 V の側ではない

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Supplies | V− = −5 V (V+ は使わない) |
| Wavegen | W1: Square、100 kHz、Amplitude 2.5 V、Offset −2.5 V (−5〜0 V)、Duty 50 % (25 %・60 % にも変える) |
| Scope | CH1 = Y、CH2 = X。どちらも GND 基準。Time base 5 µs/div |
| Measure | CH1 の Average、CH2 の Maximum・Minimum・Frequency |

**D は 60 % より上げない。** D を上げるほど出力と電流が急に増え、75 % では理想で 15 V・入力 0.48 W (計算値。60 % の 4 倍あまり)、100 % では L1 が −5 V を短絡する。
Offset を 0 V にすると (0〜5 V)、V_GS が 5〜10 V になってオンのままになり、L1 が −5 V を GND へ短絡する。必ず −2.5 V にしてから Supplies を入れる。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/scope/11-buck-boost.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 D 50 % — X (CH2) は -4.9 V と +4.8 V を行き来し、出力 (CH1) は +4.50 V
time: 5us/div
trigger: ch2 rising 0V
ch1: {wave: dc 4.50V, range: 2V/div}
ch2: {wave: square 100kHz 4.87V offset -0.06V, range: 2V/div}
measure: [avg, vmax, vmin, freq]
```

</details>

### オシロスコープと信号発生器

計器の読み替えは[回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md) と
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)。どちらの点も GND 基準なので、先端を Y と X、グランドクリップを上の青レールに当てる。

- −5 V は安定化電源の出力を逆につないで作る: **+ を GND (上の青レール)、− を下の青レール**。電流制限は 50 mA
  (ふだんは D = 50 % で 10 mA、60 % で 22 mA ほど、計算値)。2 出力の電源なら、トラッキングの負の側でもよい
- W1 は FG の OUT (High-Z)。Square、100 kHz、**High 0 V / Low −5 V** (Amplitude 5 Vpp・Offset −2.5 V)、Duty 50 %。
  FG の GND は安定化電源の GND (上の青レール) と同じ所につなぐ。電源を入れる前に、FG の出力が −5〜0 V になっているかオシロで確かめる

## 見るべき値

D = 50 % は計算値 (Q1 のオン抵抗 3.4 Ω、L1 の巻線の抵抗 3 Ω (仮定)、D1 の順電圧 0.31 V)。25 %・60 % は LTspice の値。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| CH1 の Average (D = 50 %) | +4.50 V (理想 +5.00 V) | 入力 −5 V と同じ大きさで逆の極性。D1 の順電圧の分だけ低い |
| CH2 の Minimum / Maximum | −4.93 V / +4.81 V | オンで \|Vin\|、オフで Vout + VF が L1 に逆向きに掛かる |
| CH2 の Average | 0 V ほど (−0.06 V) | X の平均は GND。L1 の電圧の平均が 0 だから |
| CH2 の Frequency | 100.0 kHz | W1 の周波数 |
| L1 の電流 (平均 / 谷 / 山) | 19 mA / 7 mA / 31 mA | Iout 9.6 mA の 2 倍。谷が 0 より上なので連続 |
| 出力のリップル | 5 mVpp ほど | 9.6 mA × 0.5 ÷ (100 kHz × 10 µF) = 4.8 mV |
| CH1 の Average (D = 25 %) | +1.80 V (理想 +1.67 V) | 電流が軽く、L1 の電流が 0 まで落ちる (不連続)。式より高く出る |
| CH1 の Average (D = 60 %) | +6.70 V (理想 +7.50 V) | 電流が増え、抵抗と順電圧の損が大きくなる |

- **極性が反転する。** オフの間、L1 の電流は X から出ていく向きのまま D1 を通るので、出力側を GND より上へ押し上げる。
  入力を +5 V にすれば (高い側のスイッチが要る)、出力は −V になる。試験の図の昇降圧チョッパはこちらの形
- **D = 50 % を境に、降圧にも昇圧にもなる。** 10-3 の降圧 (D) と 10-4 の昇圧 (1 / (1 − D)) の積の形 D / (1 − D)
- D = 25 % で式から外れるのは、10-3 で触れた不連続モード。軽い負荷では、D だけで出力が決まらない

## LTspice での確かめ

`sim/11-buck-boost.cir` で、Vin = −5 V、2N7000 を V_GS = 5 V でオン抵抗 3.4 Ω ほどの LEVEL 1 のモデル、
1N5819 に似せたモデル (どちらも仮定)、L1 1 mH (巻線の抵抗 3 Ω と仮定)、C1 10 µF、RL 470 Ω を、D = 25・50・60 % で過渡解析した。実測ではない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| Vout (D = 50 %) | +4.50 V | +4.502 V | 合う |
| X の Min / Max (D = 50 %) | −4.93 V / +4.81 V | −5.20 V / +4.84 V (切り替えの瞬間の跳ねを含む) | 合う (跳ねは図に描いていない) |
| L1 の電流 (D = 50 %) | 19 / 7 / 31 mA | 19.3 / 7.1 / 31.5 mA | 合う |
| 出力のリップル (D = 50 %) | 5 mVpp ほど | 5.2 mVpp | 合う |
| Vout (D = 25 % / 60 %) | +1.80 V / +6.70 V | +1.797 V / +6.697 V | 合う (LTspice の値を書いた) |
| 電源の平均の電流 (D = 50 % / 60 %) | 10 mA / 22 mA | 9.7 mA / 21.5 mA | 合う |

</details>

D = 50 % の 4.50 V は算術でも出る: I_L = 4.5 V ÷ 470 Ω ÷ 0.5 = 19.1 mA、0.5 × (5 − 19.1 mA × 6.4 Ω) = 0.5 × (Vout + 0.31 V + 19.1 mA × 3 Ω) から Vout = 4.51 V。

## 出典

自作。2N7000 は Vishay の [2N7000 のデータシート](https://www.vishay.com/docs/70226/70226.pdf)、
1N5819 は Vishay の [1N5817〜1N5819 のデータシート](https://www.vishay.com/docs/88525/1n5817.pdf)。

参考: [Buck–boost converter (Wikipedia)](https://en.wikipedia.org/wiki/Buck%E2%80%93boost_converter)
