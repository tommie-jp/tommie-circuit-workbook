---
book: denken
chapter: 10
id: 10-10
title: 還流ダイオード — 誘導負荷の電流が途切れない
tier: 200
source: 自作
board: BB
---

# 10-10 還流ダイオード — 誘導負荷の電流が途切れない

コイル (誘導負荷) の電流は急には変われない。スイッチを切った瞬間も、コイルは同じ電流を流し続けようとして、
行き先が無ければ大きな電圧を作る。負荷と逆向きに並べたダイオード (**還流ダイオード**、フリーホイールダイオード) が
その行き先になり、電流はダイオードを回りながらゆっくり減る。チョッパ (10-3) の D1 も、モータを PWM で回すとき (9-4) の
ダイオードも、この働きをしている。ここでは 2N7000 で 10 mH と 100 Ω (オーム) の負荷を 10 kHz で切り、
ダイオードがあるときと、470 Ω の抵抗に替えたときの電流とドレインの電圧を比べる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| v = L di/dt | コイルの電圧。電流を急に止めようとすると大きな電圧が出る |
| i(t) = I₀ e^(−t/τ (タウ))、τ = L / R | 還流の間の電流。回る輪の抵抗 R で決まる時定数で減る |
| τ = 10 mH / 115 Ω = 87 µs (マイクロ秒) (D1 で還流)、10 mH / 585 Ω = 17 µs (470 Ω で吸収) | 輪の抵抗は R1 100 Ω + 巻線 15 Ω (+ 470 Ω) |
| ΔI ≒ Vd D (1 − D) / (L f) | 還流するときの電流の揺れ (連続のとき)。Vd 5 V・D 0.5・f 10 kHz で 12.5 mA |
| V_DS (峰) = Vd + I₀ R | 抵抗で吸収するときのドレインの電圧の山 |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/circuit/10-freewheel-diode.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 誘導負荷 (L1 と R1) を 2N7000 で切る。D1 が還流ダイオード
style:
  standard: jis
  pitch: 1.2
parts:
  Vd: vsource 1,2 1,10 5
  L1: inductor 6,2 6,5 10m
  R1: resistor 6,5 6,7 100
  D1: schottky 9,7 9,2 1N5819
  M1: voltmeter 4,5 4,7 l=$\mathrm{CH1}$
  Q1: nmos-e 6,9 2N7000
  Vg: square 3,10 3,11 l=$\mathrm{W1}$
  M2: voltmeter 11,7 11,10 l=$\mathrm{CH2}$
  G1: ground 1,11
wires:
  - 1,2 -- 6,2 -- 9,2
  - 6,7 -- 9,7 -- 11,7
  - 6,7 -- Q1.D
  - 4,5 -- 6,5
  - 4,7 -- 6,7
  - Q1.G -| 3,10
  - Q1.S |- 6,11
  - 1,10 -- 1,11 -- 3,11 -- 6,11 -- 11,11 -- 11,10
notes:
  - text 6.5,4.6 blue: X
  - text 9.5,7.6 blue: D
```

</details>

- L1 (10 mH) と R1 (100 Ω) が誘導負荷。L1 は巻線の抵抗を 15 Ω ほどとした (仮定。10-8 と同じ物。買った物をテスターで測って計算をやり直す)
- Q1 (2N7000) はローサイドのスイッチ。ゲートに W1 (方形波、10 kHz、0〜5 V、デューティ比 50 %)
- D1 (1N5819) が還流ダイオード。Q1 がオフの間、L1 の電流は L1 → R1 → D1 → L1 と輪になって回る。カソードを +5 V に向ける
- CH1 は R1 の両端 (差動)。R1 は 100 Ω なので、1 V が 10 mA。CH2 はドレイン (D) を GND から測る
- 比べる回路: D1 を抜き、同じ穴に 470 Ω の抵抗 (R2) を挿す。電流は R2 を通って回り、470 Ω で熱になる

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/breadboard/10-freewheel-diode.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
# 赤レール = 5 V (AD の V+)、青レール = GND。上下の赤レールは 29 列でつなぐ
board: half
parts:
  Q1: transistor c5(S) c6(G) c7(D) 2N7000
  R1: resistor g7 g12 100
  L1: inductor/axial h12 h18 10m
  D1: schottky b7(A) b18(K) 1N5819
  ADT:
    type: device
    at: top
    label: Analog Discovery (V+・W1・CH2)
    pins: [V+, GND, W1, 2+, 2-]
  ADB:
    type: device
    at: bottom
    label: Analog Discovery (CH1)
    pins: [1-, 1+]
wires:
  - ADT.V+ -- +t2 red
  - ADT.GND -- -t3 black
  - a5 -- -t5 black
  - ADT.W1 -- a6 yellow
  - ADT.2+ -- a7 green
  - ADT.2- -- -t10 black
  - e7 -- f7 green
  - +t29 -- +b29 red
  - j18 -- +b18 red
  - a18 -- +t18 red
  - ADB.1+ -- j12 blue
  - ADB.1- -- j7 green
```

</details>

- Q1 (2N7000) は平らな面を手前にして左から S・G・D (5・6・7 列)。S を青レール、G に W1
  ※ **実物で確かめる: onsemi の 2007 年版の図は S G D、2022 年版の表は D G S で食い違う。この教科書の図のピンの名前は 2007 年版 (S G D) に従う。実物はテスタで確かめる**
- ドレイン (7 列) は、上で D1 のアノード (b7) と CH2 (a7)、溝を渡って下で R1 (g7) と CH1 の 1− (j7)
- R1 (7〜12 列) と L1 (12〜18 列) を直列にして、18 列から下の赤レールへ。D1 のカソード (b18) は a18 から上の赤レールへ
- 470 Ω に替えるときは、D1 を抜いて同じ b7・b18 に挿す

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V |
| Wavegen | W1: Square、10 kHz、Amplitude 2.5 V、Offset 2.5 V (0〜5 V)、Duty 50 % |
| Scope | CH1 = R1 の両端 (1+ を X、1− を D の差動)。CH2 = ドレイン。Time base 10 µs/div、CH2 の立ち上がりでトリガ |
| Measure | CH1 の Maximum・Minimum・Average、CH2 の Maximum |

図は Q1 を切った瞬間 (ドレインが立ち上がる所) を中央に置いた 1 周期 (左半分がオン、右半分がオフ)。
CH1 の 0.5 V/div は 5 mA/div に当たる。2 つの図は同じ目盛で並べた。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/scope/10-freewheel-diode-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 D1 あり — 切っても電流 (CH1) は流れ続け、ゆっくり下がる
time: 10us/div
trigger: ch2 rising 2.5V
ch1: {wave: "= step(-t) * (4.16V - 2.79V * exp(-(t + 50us) / 84.5us)) + step(t) * (-0.29V + 2.93V * exp(-t / 87us))", range: 500mV/div, position: -2div}
ch2: {wave: = step(t) * 5.33V + step(-t) * 0.034 * ch1, range: 2V/div, position: -3.5div}
measure: [vmax, vmin, avg]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/scope/10-freewheel-diode-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 470 Ω に替える — 電流はすぐ消え、ドレインは 14 V に跳ねる
time: 10us/div
trigger: ch2 rising 2.5V
ch1: {wave: "= step(-t) * (4.16V - 4.06V * exp(-(t + 50us) / 84.5us)) + step(t) * 1.93V * exp(-t / 17.1us)", range: 500mV/div, position: -2div}
ch2: {wave: = step(t) * (5V + 4.7 * ch1) + step(-t) * 0.034 * ch1, range: 2V/div, position: -3.5div}
measure: [vmax, vmin, avg]
```

</details>

### オシロスコープと信号発生器

計器の読み替えは[回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md) と
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)。

- W1 は FG の OUT (High-Z)。Square、10 kHz、High 5 V / Low 0 V、Duty 50 %
- 電源は安定化電源の 5 V、電流制限 50 mA (ふだんは平均 10 mA ほど、計算値)
- CH2 (ドレイン) は GND 基準なので、そのまま先端をドレイン、グランドクリップを青レールへ
- **R1 の両端は GND ではない。** X にグランドクリップを当てると、X が GND になって L1 に 5 V がじかに掛かる。
  そこで CH1 の先端を X (12 列)、CH2 の先端を D (7 列) に当て、Math の CH1 − CH2 で R1 の電圧を作る。
  この Math は ±数 V の 2 つの差で、1 段 0.04 V (8 bit、10 V の幅) は電流で 0.4 mA に当たり、13〜26 mA の揺れが読める
- ドレインの山 (14 V) は 10:1 のプローブで 2 V/div なら画面に収まる

## 見るべき値

計算値 (Q1 のオン抵抗 3.4 Ω、D1 の順電圧 0.33 V、L1 の巻線の抵抗 15 Ω (仮定))。電流は CH1 の電圧 ÷ 100 Ω。

| 測る所 | D1 あり (図3) | 470 Ω (図4) | 分かること |
| --- | --- | --- | --- |
| CH1 の Maximum (電流の山) | 2.64 V (26.4 mA) | 1.93 V (19.3 mA) | 切る瞬間の電流 |
| CH1 の Minimum (電流の谷) | 1.36 V (13.6 mA) | 0.10 V (1.0 mA) | D1 ありは谷でも 0 にならない (連続) |
| CH1 の Average (平均の電流) | 2.00 V (20.0 mA) | 0.86 V (8.6 mA) | D1 ありは 2 倍以上の電流が負荷に流れる |
| CH2 の Maximum (ドレインの山) | 5.33 V | 14.1 V | D1 ありは 5 V + 順電圧で止まる |
| オフの間の時定数 | 87 µs | 17 µs | 輪の抵抗が大きいほど速く消える |

- **還流ダイオードがあると、負荷の電流は途切れない。** オンで増え、オフで減るだけで、平均の電流は D Vd / R に近い
  (2.5 V / 116.7 Ω ≒ 21 mA から順電圧の分を引いた 20.0 mA)。チョッパの出力電圧がデューティ比で決まるのは、この連続した電流のおかげ
- 抵抗に替えると、オフの間に電流がすぐ消え、エネルギーは抵抗で熱になる。ドレインの電圧は 5 V + 19.3 mA × 470 Ω ≒ 14 V に跳ねる
- **D1 も抵抗も無いと、電流の逃げ場は Q1 の出力容量 (20 pF ほど) だけになる。** 計算では山が 400 V を超え、2N7000 の
  耐圧 (60 V) を大きく超えて壊れる。この組み方はしない (LTspice の計算だけ。下の表)
- 電源から出る平均の電流は、D1 ありで 10.3 mA。負荷に流れる 20 mA の半分は電源からではなく、L1 の還流から来る

## LTspice での確かめ

`sim/10-freewheel-diode.cir` で、2N7000 を V_GS = 5 V でオン抵抗 3.4 Ω ほどの LEVEL 1 のモデル、ドレインの容量 20 pF、
1N5819 に似せたモデル (どちらも仮定)、L1 10 mH (巻線の抵抗 15 Ω、仮定) で、D1 あり・470 Ω・どちらも無しの 3 通りを
過渡解析した。実測ではない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| D1 あり: CH1 の Max / Min / Avg | 2.64 / 1.36 / 2.00 V | 2.642 / 1.367 / 2.005 V | 合う |
| D1 あり: ドレインの山 | 5.33 V | 5.335 V | 合う |
| D1 あり: 電源の平均の電流 | 10.3 mA | 10.34 mA | 合う |
| 470 Ω: CH1 の Max / Min / Avg | 1.93 / 0.10 / 0.86 V | 1.930 / 0.104 / 0.867 V | 合う |
| 470 Ω: ドレインの山 | 14.1 V | 14.05 V | 合う |
| どちらも無し: ドレインの山 | 400 V 超 | 426.7 V (降伏を入れないモデル) | 壊れる大きさ |

</details>

## 出典

自作。2N7000 のピンと耐圧は Vishay の [2N7000 のデータシート](https://www.vishay.com/docs/70226/70226.pdf)、
1N5819 は Vishay の [1N5817〜1N5819 のデータシート](https://www.vishay.com/docs/88525/1n5817.pdf)。

参考: [Flyback diode (Wikipedia)](https://en.wikipedia.org/wiki/Flyback_diode)
