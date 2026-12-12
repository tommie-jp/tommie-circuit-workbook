---
book: denken
chapter: 10
id: 10-3
title: 降圧チョッパ — 出力電圧 = デューティ比 × 入力
tier: 50
source: 自作
board: BB
---

# 10-3 降圧チョッパ — 出力電圧 = デューティ比 × 入力

MOSFET を高い周波数でオン・オフし、コイルとコンデンサで平らにならすと、
入力より低い直流電圧が出力に得られる。オンの割合 (デューティ比 D) で
出力電圧が決まることを確かめる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| Vout = D × Vin | 出力電圧はデューティ比に比例する (連続モード) |
| ΔI (Δ はデルタ) = Vin × D × (1−D) / (L × f) | コイルに流れる電流のリップル |
| ΔVout ≒ ΔI / (8 × f × C) | 出力電圧のリップル (コンデンサの ESR を無視) |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/circuit/03-buck-chopper-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 降圧チョッパ
style:
  standard: jis
  pitch: 1.2
parts:
  Vin: vsource 1,2 1,9 5
  D1: schottky 3,6 3,2 1N5819
  L1: inductor 5,6 5,4 1m
  Q1: nmos-e 5,7
  Vg: square 3,9 3,8 l=$\mathrm{PWM}$
  Cout: ecap 7,2 7,4 10u
  RL: resistor 10,4 10,2 100
  M1: voltmeter 13,2 13,4 l=$\mathrm{CH1}$
  G1: ground 1,9
wires:
  - 1,2 -- 3,2 -- 7,2 -- 10,2 -- 13,2
  - 5,4 -- 7,4 -- 10,4 -- 13,4
  - 3,6 -- 5,6
  - 5,6 -- Q1.D
  - Q1.G -| 3,8
  - Q1.S |- 5,9
  - 1,9 -- 3,9 -- 5,9
notes:
  - text 8,1 blue: P (Vin の +)
  - text 9,5 blue: X
```

</details>

- Vin は DC 5 V (AD の Supplies か電池)。Vg は AD の Wavegen で作る PWM
  (方形波、100 kHz、デューティ比 50 %、0〜5 V の振幅)
- Q1 (2N7000、N チャネル) が高速スイッチ。**ソースを GND に置く (ローサイド)** ので、
  0〜5 V の PWM でそのまま V_GS = 0 V / 5 V になり、確実にオン・オフする。
  N チャネルを + 側 (ハイサイド) に置くとソースフォロワになり、出力は
  ゲート電圧 − しきい値 (2 V 前後) までしか上がらず Vout = D × Vin にならない
- そのかわり負荷 (Cout・RL) は GND 側ではなく **Vin の + 側 (節点 P) と節点 X の
  間**に置く。Q1 がオンの間は P → 負荷 → L1 → Q1 → GND と流れて L1 に電流を
  ためる。オフの間は L1 の電流が D1 (1N5819、ショットキー) → P → 負荷 → L1 と
  回る (還流)。電流の流れ方はふつうの降圧チョッパと同じなので、
  Vout (P と X の間) = D × Vin がそのまま成り立つ
- L1 (1 mH) と Cout (10 µF (マイクロファラド)) で平らにならし、RL (100 Ω (オーム)) が負荷。CH1 は P と X の
  間の電圧 (出力) を差動で読む

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/breadboard/03-buck-chopper.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
# 上の赤レール (+t) = 電源 (5 V) の + (節点 P)、青レール (-t) = GND。電源は AD の Supplies (V+)
board: half
parts:
  Q1: transistor c5(S) c6(G) c7(D) 2N7000
  D1: schottky c9(A) c13(K) 1N5819
  L1: inductor/axial g9 g17 1m
  Cout: capacitor/electrolytic b13(+) b17(-) 10u v=16V
  RL: resistor i17 i13 100
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, W1, GND, 1+, 1-]
wires:
  - AD.V+ -- +t2 red
  - AD.W1 -- a6 yellow
  - a5 -- -t5 black
  - AD.GND -- -t8 black
  - b7 -- b9 green
  - e9 -- f9 green
  - a13 -- +t13 red
  - AD.1+ -- +t15 orange
  - AD.1- -- a17 blue
  - e13 -- f13 red
  - e17 -- f17 blue
```

</details>

- 電源は AD の Supplies (V+ = 5 V) を上の赤レールへ入れる (電池でもよい)。
  赤レールがそのまま節点 P になる
- Q1 (2N7000) は平らな面を手前にして左から S・G・D (5・6・7 列)。S (5 列) を
  青レール (GND) へ、G (6 列) を AD の Wavegen (W1) へ
  ※ **実物で確かめる: onsemi の 2007 年版の図は S G D、2022 年版の表は D G S で食い違う。この教科書の図のピンの名前は 2007 年版 (S G D) に従う。実物はテスタで確かめる**
- Q1.D (7 列) がスイッチの節点。短い線で 9 列へ延ばし、D1 (ショットキー) の A を
  9 列に、K を 13 列に挿す。13 列は赤レール (+5 V、節点 P) へつなぐ
- 9 列は溝をまたぐ線で下のブロックへ降ろし、L1 (9→17 列) がスイッチの節点から
  節点 X (17 列) へ。13 列・17 列も溝をまたいで上下つないであり、Cout (+ が 13 列、
  − が 17 列、上のブロック) と RL (13・17 列、下のブロック) が出力の平滑と負荷になる
- 出力は GND 基準ではなく、**赤レール (P、13 列) と節点 X (17 列) の間**に出る。
  CH1 は差動入力なので、1+ を赤レール、1− を 17 列にあてて Vout をそのまま読む

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| 電源 | Vin = 5 V (AD の Supplies か電池) |
| Wavegen | PWM: Square、100 kHz、Amplitude 2.5 V、Offset 2.5 V (Duty 50 %、0〜5 V を往復) |
| Scope | CH1 = 出力 (Cout・RL の両端、1+ を P、1− を X にあてる差動)。Time base は 5 µs/div 程度 |
| Measure | CH1 の Average (Vout) |

図3 は見えるはずの画面。上の 2 本は同じ 2 V/div で、CH1 は Q1 のドレイン (スイッチの節点) を P から
測った電圧 (オンで 5 V、オフで D1 の順電圧の −0.3 V)、CH2 がそれを L1・Cout で均した出力 (計器の設定の
CH1 に当たる)。下の CH3 は、CH1 の Offset を −2.35 V にして出力の直流を打ち消し、400 µV/div に上げた画面で、
リップルだけが 4 目盛ほどに広がる (AD3 本体のピンは DC 結合だけだが、0.5 V/div 以下の目盛でも Offset は ±2.5 V まで動かせるので、2.35 V は打ち消せる。
図の CH3 は、打ち消したあとの揺れだけを描いた)。振れ幅が 5.3 V あるぶん、リップルは 1.56 mV の 5.3/5 倍の 1.66 mV。
実機なら 5 µs/div で 5 周期を見るが、図は LC の過渡が消えるまで回す都合で 20 µs/div (20 周期) にした。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/scope/03-buck-chopper.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 出力 2.35 V に乗るリップルは 1.66 mVpp
time: 20us/div
trigger: ch1 rising 2.35V
ch1: {wave: square 100kHz 2.65V offset 2.35V, range: 2V/div, position: 1div}
ch2: {wave: ch1 | lc 1.59kHz 10, range: 2V/div, position: 1div}
ch3: {wave: ch2 | offset -2.35V, range: 400uV/div, position: -1.6div}
measure: [avg, vpp]
```

</details>

### オシロスコープと信号発生器

AD の CH1 は出力を P (赤レール) と X (17 列) の間で差動に読む。汎用オシロのグランドクリップは
大地につながっていて、FG の GND も同じ大地につながっている
([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)、
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。X にクリップを当てると X が GND に落ち、
Cout と RL が電源の 5 V にじかに掛かって、チョッパとして働かなくなる。Vout (約 2.35 V) は
P (5 V) の半分近くあり 8 bit でも埋もれないので、**回路はそのままで、2 本の先端を P と X に当て、
CH1 − CH2 で引く** (図4)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/circuit/03-buck-chopper-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図4 汎用オシロでの測り方
style:
  standard: jis
  pitch: 1.2
parts:
  Vin: vsource 1,2 1,9 5
  D1: schottky 3,6 3,2 1N5819
  L1: inductor 5,6 5,4 1m
  Q1: nmos-e 5,7
  Vg: square 3,9 3,8 l=$\mathrm{FG}$
  Cout: ecap 7,2 7,4 10u
  RL: resistor 10,4 10,2 100
  M2: voltmeter 12,4 12,9 l=$\mathrm{CH2}$
  M1: voltmeter 14,2 14,9 l=$\mathrm{CH1}$
  G1: ground 1,9
wires:
  - 1,2 -- 3,2 -- 7,2 -- 10,2 -- 14,2
  - 5,4 -- 7,4 -- 10,4 -- 12,4
  - 3,6 -- 5,6
  - 5,6 -- Q1.D
  - Q1.G -| 3,8
  - Q1.S |- 5,9
  - 1,9 -- 3,9 -- 5,9 -- 12,9 -- 14,9
notes:
  - text 8,1 blue: P (Vin の +)
  - text 9,5 blue: X
```

</details>

- Vin は安定化電源の 5 V。+ を赤レール (2 列)、− を青レールへ。電流制限は 100 mA
  (ふだんは平均 12 mA ほど、D = 75 % でも 30 mA 足らず。Q1 がオンのまま止まっても 50 mA ほど)
- PWM は FG の OUT (High-Z)。Square、100 kHz、Duty 50 %、High 5 V / Low 0 V
  (Amplitude と Offset で入れる機種なら 5 Vpp・2.5 V)。ゲートの容量は小さく、50 Ω でも波形は崩れない
- CH1 の先端は赤レール (15 列、P)、CH2 の先端は 17 列 (X)、グランドクリップは 2 本とも青レール
- Vout は Math (CH1 − CH2) の Mean か、CH1 と CH2 の Mean の差 (平均は引き算と順序を入れ替えられる)
- 出力のリップル (約 1.6 mV) は CH1 − CH2 では 8 bit の 1 段より小さく読めない。見たいときは CH2 だけを
  AC 結合にして 2 mV/div まで上げる。P を揺れない直流とみなせば、X の揺れが出力のリップル
  (P の揺れも混じる)

## 見るべき値

計算値 (Vin = 5 V、D = 50 %、f = 100 kHz、L = 1 mH、C = 10 µF、R_L = 100 Ω)。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| Vout (理想、D × Vin) | 2.50 V | デューティ比 50 % なら入力の半分 |
| Vout (実際、D1 の順電圧 0.3 V を考えた値) | 約 2.35 V | オフの間、電流は D1 を通るので、その分だけ理想より低くなる |
| Iout (= Vout / R_L) | 23.5 mA | 負荷抵抗を流れる直流分の電流 |
| コイルの電流リップル ΔI | 12.5 mA | Iout (23.5 mA) の半分 (6.25 mA) より大きいので、電流は 0 まで落ちずに連続して流れる (連続モード) |
| 出力電圧のリップル ΔVout | 約 1.6 mV | 100 kHz と 10 µF のおかげでとても平らになる (10-2 の整流の直後よりずっと小さい) |

デューティ比を変えると、Vout はほぼそれに比例して変わる (D = 25 % なら約 1.03 V、
D = 75 % なら約 3.68 V。どちらも D1 の順電圧の分だけ理想よりわずかに低い。
式にすると Vout ≒ D × Vin − (1 − D) × 0.3 V)。実物では Q1 のオン抵抗
(2N7000 は V_GS = 5 V で数 Ω) の電圧降下も加わり、さらに低く出る。Q1 を 3.4 Ω のスイッチとして状態の式を解くと、
D = 25 % で約 1.02 V、50 % で約 2.31 V、75 % で約 3.58 V (出力のリップルは約 1.7 mV、コイルのリップル電流は約 13 mA)。

分かること:

- **出力電圧はデューティ比だけで決まる。** 周波数や部品の値を変えなくても、
  PWM の Duty を変えるだけで出力電圧が変わる — これがモータの速度制御 (9-4) や
  電源の出力可変にそのまま使われる
- **コイルの電流が 0 まで落ちない (連続モード) なら、Vout = D × Vin がそのまま成り立つ。**
  負荷が非常に軽い (R_L が大きい) と電流が 0 まで落ちる不連続モードになり、
  この式から外れる
- スイッチング周波数を上げるほど、同じ L・C でも電流・電圧のリップルは小さくなる
  (ΔI も ΔVout も f に反比例)

## LTspice での確かめ (対象外)

LTspice は走らせず、スイッチ・ダイオード・コイル・コンデンサの 4 つの状態の式を Python で刻んで解いて突き合わせた (SPICE ではない)。
D = 50 % で Vout は 2.35 V (D1 の V<sub>F</sub> 0.3 V)、ΔI は 12.5 mA、ΔVout は約 1.6 mV で、本文の 2.35 V・12.5 mA・約 1.6 mV と合う。
Q1 のオン抵抗を 3.4 Ω にすると D = 25 / 50 / 75 % で 1.02 / 2.31 / 3.58 V、ΔI 約 13 mA、ΔVout 約 1.7 mV で、これは本文に書き足した。
算術でも、Vout = 5 V × 0.5 − 0.5 × 0.3 V = 2.35 V、ΔI = 5 V × 0.5 × 0.5 ÷ (1 mH × 100 kHz) = 12.5 mA、ΔVout = 12.5 mA ÷ (8 × 100 kHz × 10 µF) ≈ 1.6 mV。

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen・Supplies・Scope の節)。
