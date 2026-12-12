---
book: denken
chapter: 10
id: 10-14
title: 整流回路の力率 — 電流の歪みで力率が下がる
tier: 200
source: 自作
board: BB
---

# 10-14 整流回路の力率 — 電流の歪みで力率が下がる

力率は「有効電力 P ÷ (電圧の実効値 × 電流の実効値)」。3-6・3-7 では、電流が電圧より遅れる (位相がずれる) と力率が下がった。
コンデンサ入力の整流回路 (10-2) では、電流は位相こそずれないが、電圧の山の前後だけにパルスのように流れる。
パルスの電流は高調波を多く含み (3-13)、実効値が大きくなるので、同じ電力を送るのに大きな電流が要り、**力率が下がる**。
ここでは 10-2 の回路の電源の側に 100 Ω (オーム) を入れて電流を見て、コンデンサの有無で力率を比べる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| 力率 = P / (V × I) | V・I は実効値、P は瞬時電力 v × i の平均 |
| I = √(I₁² + I₃² + I₅² + …) | 歪んだ電流の実効値は、各調波の実効値の二乗和の平方根 (3-14) |
| 力率 = (I₁ / I) × cos φ₁ (φ はファイ) | 電圧が正弦波なら、電力を運ぶのは基本波 I₁ だけ。I₁ / I を歪み率の項という |
| I₁ / I = 1 / √(1 + THD²) | THD (総合高調波歪み) = √(I₃² + I₅² + …) / I₁ |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/circuit/14-rectifier-power-factor.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 全波整流とコンデンサ。Rs (100 Ω) の電圧で電源の電流を見る
style:
  standard: jis
  pitch: 1.2
parts:
  W1: sine 1,5 1,9 l=$\mathrm{W1}$
  M1: voltmeter 3,5 3,9 l=$\mathrm{CH1}$
  Rs: resistor 1,3 4,3 100
  M2: voltmeter 1,1 4,1 l=$\mathrm{CH2}$
  D2: diode 6,7 9,5 1N4148
  D3: diode 12,7 9,5 1N4148
  D4: diode 9,9 6,7 1N4148
  D5: diode 9,9 12,7 1N4148
  C1: ecap 14,5 14,9 47u
  RL: resistor 16,5 16,9 4.7k
  G1: ground 1,9
  G2: ground 12,9
wires:
  - 1,5 -- 3,5
  - 1,9 -- 3,9
  - 1,5 -- 1,3
  - 1,3 -- 1,1
  - 4,1 -- 4,3 -- 6,3 -- 6,7
  - 12,7 -- 12,9
  - 9,5 -- 14,5 -- 16,5
  - 9,9 -- 9,11 -- 14,11 -- 14,9
  - 14,9 -- 16,9
notes:
  - text 5.4,3.6 blue: A
```

</details>

- 10-2 と同じ 1N4148 の全波ブリッジ。C1 (47 µF (マイクロファラド)) と RL (4.7 kΩ (キロオーム)) が平滑と負荷
- W1 は AD の Wavegen (振幅 5 V、50 Hz)。電流は山で 3.6 mA ほど (計算値) で、AD3 の上限 10 mA の内。RL を 4.7 kΩ にしたのはそのため
- Rs (100 Ω) は電流を電圧に替える抵抗。CH2 は Rs の両端 (差動) で、1 mA が 0.1 V。CH1 は W1 の電圧 (GND 基準)
- 比べる回路: C1 を抜く (抵抗の負荷だけの全波整流、10-1 と同じ形)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/breadboard/14-rectifier-power-factor.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
# 上の青レール (-t) = GND (ブリッジの右の角)。赤レールは使わない
board: half
parts:
  Rs: resistor h2 h4 100
  D2: diode c4(A) c12(K) 1N4148
  D3: diode -t12(A) a12(K) 1N4148
  D4: diode g18(A) g4(K) 1N4148
  D5: diode a18(A) -t18(K) 1N4148
  C1: capacitor/electrolytic d12(+) d18(-) 47u v=16V
  RL: resistor i12 i18 4.7k
  ADT:
    type: device
    at: top
    label: Analog Discovery (W1・CH1)
    pins: [W1, 1+, 1-, GND]
  ADB:
    type: device
    at: bottom
    label: Analog Discovery (CH2)
    pins: [2+, 2-]
wires:
  - ADT.W1 -- a2 yellow
  - c2 -- c3 yellow
  - ADT.1+ -- a3 orange
  - ADT.1- -- -t6 black
  - ADT.GND -- -t8 black
  - e2 -- f2 yellow
  - e4 -- f4 green
  - e12 -- f12 white
  - e18 -- f18 blue
  - ADB.2+ -- j2 yellow
  - ADB.2- -- j4 green
```

</details>

- 10-2 の図2 の配置に Rs を足した。W1 は a2 から入り、溝を渡って下の 2 列へ。Rs (h2〜h4) を通って 4 列 (ブリッジの入口 A) へ戻る
- c2〜c3 の短い線で W1 を 3 列にも出し、CH1 (1+) を a3 に当てる。CH2 は下から 2+ を j2 (W1 の側)、2− を j4 (A の側)
- C1 は + を 12 列 (ブリッジの +)、− を 18 列。C1 を抜くと抵抗の負荷だけになる

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、50 Hz、Amplitude 5 V |
| Scope | CH1 = W1 (2 V/div)。CH2 = Rs の両端 (図3 は 100 mV/div、図4 は 25 mV/div)。Time base 5 ms/div |
| Math | C1 × C2 / 100 (瞬時電力。単位は W と読む) |
| Measure | CH1 の RMS、CH2 の RMS・Maximum、Math の Average |

力率は Measure の読みから P / (V × I) で計算する。I は CH2 の RMS ÷ 100 Ω。図の電流は、山の形を式で近づけて描いた (下の LTspice の値に合わせた)。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/scope/14-rectifier-power-factor-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 C1 あり — 電流 (CH2) は山の前後だけの細い山、力率 0.70
time: 5ms/div
trigger: ch1 rising 0V
ch1: {wave: sine 50Hz 5V, range: 2V/div}
ch2: {wave: "= 0.362V * (max(0, (sin(2 * pi * 50Hz * t) - 0.84) / 0.16) ^ 2 - max(0, (-sin(2 * pi * 50Hz * t) - 0.84) / 0.16) ^ 2)", range: 100mV/div}
math: {expr: ch1 * ch2 / 100, unit: W, range: 5mW/div, position: -3div}
measure: [rms, avg, vmax]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/scope/14-rectifier-power-factor-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 C1 を外す — 電流は電圧とほぼ同じ形、力率 0.99 (CH2 と Math は拡大)
time: 5ms/div
trigger: ch1 rising 0V
ch1: {wave: sine 50Hz 5V, range: 2V/div}
ch2: {wave: "= 0.0214 * (max(0V, 5V * sin(2 * pi * 50Hz * t) - 1.23V) - max(0V, -5V * sin(2 * pi * 50Hz * t) - 1.23V))", range: 25mV/div}
math: {expr: ch1 * ch2 / 100, unit: W, range: 1mW/div, position: -2div}
measure: [rms, avg, vmax]
```

</details>

### オシロスコープと信号発生器

計器の読み替えは[回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md) と
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)。

- W1 は FG の OUT (High-Z、50 Hz、10 Vpp)。10-1 と同じく、ブリッジの − (18 列) は GND ではないので、グランドクリップを当てない
- Rs の両端はどちらも GND ではない。CH1 の先端を W1 の側 (3 列)、CH2 の先端を A (4 列) に当て、Math の CH1 − CH2 で Rs の電圧を作る。
  グランドクリップは 2 本とも青レール (ブリッジの右の角、FG の GND と同じ)
- この Math は 5 V の振れどうしの差 (山で 0.36 V) で、8 bit (10 V の幅で 1 段 0.04 V) では粗い。C1 なしの山 0.08 V は 2 段しかないので、
  Rs を 1 kΩ に替えて読む (C1 ありの山で約 3 V の差)。電流と力率は Rs の分だけ少し変わる
- 電力は Math を 2 つ重ねられる機種なら CH1 × (CH1 − CH2) / Rs の平均

## 見るべき値

計算値 (LTspice。下の節)。

| 測る所 | C1 あり (図3) | C1 なし (図4) | 分かること |
| --- | --- | --- | --- |
| V (CH1 の RMS) | 3.54 V | 3.54 V | 電源は同じ |
| I (CH2 の RMS ÷ 100 Ω) | 1.39 mA | 0.53 mA | |
| 電流の山 (CH2 の Maximum ÷ 100 Ω) | 3.6 mA | 0.80 mA | C1 ありは実効値の 2.6 倍の尖った山 |
| P (Math の Average) | 3.42 mW | 1.85 mW | |
| 皮相電力 V × I | 4.92 mVA | 1.87 mVA | |
| 力率 P / (V × I) | 0.70 | 0.99 | **歪んだ電流で力率が下がる** |
| 電流の THD | 102 % | 12 % | I₁ / I = 1 / √(1 + 1.02²) = 0.70 |

- **C1 ありの電流は電圧とほとんど同じ位相で流れる** (山の真ん中が電圧の山とほぼ重なる)。それでも力率は 0.70。
  下がった分は位相のずれ (cos φ₁ ≒ 0.99) ではなく、歪み (I₁ / I ≒ 0.70) から来る
- 3-7 のように**コンデンサを並列に足しても直らない**。直すには電流の形そのものを正弦波に近づける (チョークを入れる、
  10-4 の昇圧チョッパで電流を電圧に沿わせる力率改善回路にする)
- 電源の側で見れば、同じ 3.4 mW を送るのに 1.39 mA の電流が要る。正弦波の電流なら 0.97 mA (= 3.42 mW ÷ 3.54 V) で済む。
  余分な電流が配線と変圧器を温める。大きな整流器が電力の系統に高調波の電流を流すのが問題になるのはこのため
- C1 ありの直流は 3.35 V (リップル 0.11 Vpp)、C1 なしは平均 2.10 V (10-1・10-2 と同じ傾向)

## LTspice での確かめ

`sim/14-rectifier-power-factor.cir` で、振幅 5 V・50 Hz の理想の電源、Rs 100 Ω、1N4148 のモデル (10-1 と同じ、仮定) の全波ブリッジ、
C1 47 µF・RL 4.7 kΩ と、C1 を外した場合を過渡解析した (立ち上がりの 1.8 s を捨てて 10 周期を見た)。実測ではない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| C1 あり: I / 電流の山 | 1.39 mA / 3.6 mA | 1.395 mA / 3.617 mA | 合う |
| C1 あり: P | 3.42 mW | 3.440 mW | 合う (図の式は 3.42 mW) |
| C1 あり: 力率 | 0.70 | 3.440 ÷ (3.536 × 1.395) = 0.697 | 合う |
| C1 あり: 電流の THD (9 次まで) | 102 % | 101.8 % | 合う |
| C1 なし: I / 電流の山 / P | 0.53 mA / 0.80 mA / 1.85 mW | 0.529 mA / 0.802 mA / 1.845 mW | 合う |
| C1 なし: 力率 / THD | 0.99 / 12 % | 0.986 / 11.7 % | 合う |
| C1 ありの直流 / リップル | 3.35 V / 0.11 Vpp | 3.347 V / 0.105 Vpp | 合う |

</details>

## 出典

自作。

参考: [力率 (Wikipedia)](https://ja.wikipedia.org/wiki/力率)、[Power factor (Wikipedia、非線形の負荷の節)](https://en.wikipedia.org/wiki/Power_factor)
