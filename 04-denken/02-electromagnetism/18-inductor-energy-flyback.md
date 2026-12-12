---
book: denken
chapter: 2
id: 2-18
title: コイルの蓄えるエネルギー — 切った瞬間の逆起電力
tier: 200
source: 自作 (インダクタの定格は Bourns RLB シリーズのデータシート)
board: BB
---

# 2-18 コイルの蓄えるエネルギー — 切った瞬間の逆起電力

電流 I の流れるコイル (インダクタンス L) は、磁界に **W = L I² / 2** のエネルギーを蓄える。電流を急に切ると、
コイルは電流を流し続けようとして大きな電圧 (**逆起電力** e = −L di/dt) を出し、蓄えたエネルギーをどこかへ
吐き出す。逃げ道が無ければ、その電圧はスイッチ (トランジスタ) を壊すほど高くなる。この題では、コイルの両端に
ダイオードと抵抗 R_d を付けて逃げ道を作り、R_d を変えると**跳ねる電圧と消える速さは変わるが、消えるエネルギーの合計は
L I² / 2 のまま**であることを確かめる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| W = L I0² / 2 | 電流 I0 のコイルが蓄えるエネルギー |
| e = −L di/dt | 自己誘導の起電力。電流を急に減らすほど大きい |
| V_X = 5 V + V_F + I0 R_d | 切った瞬間のコイルの下の端 X の電圧 (V_F はダイオードの電圧) |
| i(t) ≈ I0 e^(−t/τ (タウ))、τ = L / (R_d + R_L) | 逃げ道を回る電流の減り方。R_L はコイルの巻線の抵抗 |
| W = W_Rd + W_D + W_RL | 蓄えたエネルギーは R_d・ダイオード・巻線の抵抗で熱になる |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/02-electromagnetism/circuit/18-inductor-energy-flyback.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 コイルの電流をトランジスタで切る (Rd とダイオードで受ける)
style:
  standard: jis
  pitch: 1.2
parts:
  VCC: vcc 4,1 5V
  L1: inductor 4,2 4,6 10m l=$\mathrm{L_1}$
  Rd: resistor 7,2 7,4 330 l=$\mathrm{R_d}$
  D1: diode 7,6 7,4
  R1: resistor 4,6 4,8 100 l=$\mathrm{R_1}$
  Q1: npn 4,9
  RB: resistor 1,9 2.8,9 1k l=$\mathrm{R_B}$
  W1: square 1,9 1,12 l=$\mathrm{W1}$
  M1: voltmeter 10,6 10,12 l=$\mathrm{CH1}$
  M2: voltmeter 10,4 10,2 l=$\mathrm{CH2}$
  G1: ground 4,12
wires:
  - 4,1 -- 4,2 -- 7,2 -- 10,2
  - 7,4 -- 10,4
  - 4,6 -- 7,6 -- 10,6
  - 4,8 -- Q1.C
  - 2.8,9 -- Q1.B
  - Q1.E -- 4,12
  - 1,12 -- 4,12 -- 10,12
notes:
  - text 4.4,6.4 left small: X
```

</details>

- VCC は AD3 の Supplies の V+ (5 V)。W1 (50 Hz、0 V と 5 V の方形波) が R_B = 1 kΩ (オーム) を通して Q1 (2SC1815) を
  オン・オフする。オンの間 10 ms で、コイルの電流は I0 = 41.7 mA に達する (L / (R1 + R_L) = 89 µs (µ はマイクロ) の 100 倍以上)
- Q1 が切れると、コイルの電流は D1 (1N4148) と R_d を回って 5 V の線へ戻り、コイルの上の端に帰る
- CH1 (1+) が X (コイルの下の端) の電圧、CH2 (2+ を D1 のカソード、2− を 5 V) が R_d の電圧。逃げ道の電流 = CH2 / R_d
- R_d を 0 (線でつなぐ)・100 Ω・330 Ω と替える。**D1 を外して切らない** (下の注意)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/02-electromagnetism/breadboard/18-inductor-energy-flyback.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  RB: resistor b2 b6 1k
  Q1: transistor e6(B) e7(C) e8(E) 2SC1815
  R1: resistor c7 c12 100
  L1: inductor/radial d12 d15 10m
  D1: diode b12 b18
  Rd: resistor e18 e23 330
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [W1, GND, 1-, 1+, 2+, 2-, V+]
wires:
  - AD.W1 -- a2 yellow
  - AD.GND -- -t5 black
  - a8 -- -t8 black
  - AD.1- -- -t10 black
  - AD.1+ -- a12 blue
  - a15 -- +t15 red
  - AD.2+ -- a18 white
  - AD.2- -- +t20 white
  - a23 -- +t23 red
  - AD.V+ -- +t26 red
```

</details>

- 上の + レールが AD3 の V+ (5 V)、上の − レールが GND
- W1 は 2 列。R_B (2〜6 列) が Q1 のベース (6 列)。Q1 は平らな面を向こうにして、左から B・C・E (6・7・8 列)。8 列 (E) から GND
- R1 (7〜12 列) の右の 12 列が X。L1 (12・15 列) の 15 列から + レールへ
- D1 は 12 列 (アノード) から 18 列 (カソード、帯の側)。R_d (18〜23 列) の 23 列から + レールへ
- CH1 (1+) は 12 列、CH2 は 2+ を 18 列、2− を + レール。R_d を 0 にするときは、R_d の代わりに 18 列と 23 列を線でつなぐ

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| L1 | インダクタ | 10 mH。Bourns RLB1314-103KL (ラジアル、巻線の抵抗 12 Ω 以下、定格 100 mA) |
| R1 | 抵抗 (1/4 W) | 100 Ω (オンの間 0.17 W、平均 0.09 W) |
| Rd | 抵抗 (1/4 W) | 100 Ω・330 Ω (切った直後だけ 0.57 W。平均は 0.4 mW) |
| RB | 抵抗 (1/4 W) | 1 kΩ (ベースの電流 4.3 mA。W1 の 10 mA に収まる) |
| Q1 | NPN トランジスタ | 2SC1815 (V_CEO 50 V、I_C 150 mA) |
| D1 | ダイオード | 1N4148 |
| — | 電源 | 5 V (AD3 の Supplies の V+。平均 21 mA) |

**ダイオードを外して切ると、X の電圧は数十〜数百 V まで跳ね、Q1 のコレクタとエミッタの間が降伏する。AD3 の Scope
(±25 V) も超える。逃げ道を付けたまま実験する。**

## 手順

1. R_d = 330 Ω で組み、W1 を 50 Hz・Square・Amplitude 2.5 V・Offset 2.5 V にする
2. Scope で CH1 と CH2 を見て、X が跳ねる高さ、CH2 が 1/e (37 %) に落ちるまでの時間を読む
3. Q1 が切れる直前の CH1 は 4.50 V (5 V から巻線の 12 Ω の分が下がる)。I0 は、CH2 を R1 の両端に差動でつなぎ替え、
   R1 の電圧 (4.17 V) を 100 Ω で割って確かめる
4. R_d を 100 Ω、0 Ω にして 2 をくり返す
5. (比べる) Math で C2 × C2 / R_d を作り、CSV に書き出して時間で足す (R_d で消えたエネルギー)

## 計器の設定

計器は Analog Discovery 3 (AD3)。W1 でトランジスタを切り替え、Scope の 2 ch で跳ねる電圧と逃げ道の電流を同時に見るため。

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V |
| Wavegen | W1: Square、50 Hz、Amplitude 2.5 V、Offset 2.5 V |
| Scope | CH1 = X (5 V/div)、CH2 = R_d (差動、5 V/div)、どちらも Offset −15 V。Time base 20 µs/div、Position 60 µs |
| Trigger | CH1 の立ち上がり、10 V |

R_d = 330 Ω の画面 (図3)。X は 4.50 V から 19.5 V に跳ね、R_d の電圧は 13.7 V から 28.8 µs で 1/e になる。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/02-electromagnetism/scope/18-inductor-energy-flyback.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 Rd = 330 Ω — 切った瞬間に X が 19.5 V に跳ね、29 µs で 1/e に落ちる
time: 20us/div
trigger: ch1 rising 10V at -3div
ch1: {wave: "= 4.5V + step(t) * (0.5V + 14.49V * exp(-t / 28.8us))", range: 5V/div, position: -3div}
ch2: {wave: "= step(t) * 13.72V * exp(-t / 28.8us)", range: 5V/div, position: -3div}
cursors: [0.1us, 28.9us]
measure: [vmax, vmin]
```

</details>

### オシロスコープと信号発生器

汎用の計器への読み替えの全体は [回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md) と
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)。CH2 は R_d の両端 (D1 のカソードと 5 V) を差動で読むが、
汎用オシロのグランドクリップは 5 V に当てられない。

- **CH1 で X、CH2 で D1 のカソードを読み (どちらも GND 基準)、R_d の電圧は CH2 − 5 V、または CH2 − (5 V の線) を Math で引く**。
  20 V に跳ねるので ×10 のプローブで、5 V/div
- 信号発生器は High-Z、Square、50 Hz、0〜5 V (Offset 2.5 V、5 Vpp)。5 V は安定化電源 (電流制限 100 mA)
- 跳ねの幅は数十 µs なので、帯域は足りる。トリガは CH1 の立ち上がり 10 V

## 見るべき値

計算値 (LTspice。L1 = 10 mH・巻線 12 Ω、2SC1815 と 1N4148 は代用のモデルで仮定。I0 = 41.7 mA で、
蓄えたエネルギーは W = 10 mH × (41.7 mA)² / 2 = 8.70 µJ)。

| R_d | X の跳ねる高さ | 電流が 1/e になる時間 | L / (R_d + R_L) | R_d の熱 | ダイオードの熱 | 巻線の熱 | 合計 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | 5.78 V | 246 µs | 833 µs | 0 | 6.10 µJ | 2.64 µJ | 8.74 µJ |
| 100 Ω | 9.94 V | 72 µs | 89 µs | 6.08 µJ | 1.89 µJ | 0.77 µJ | 8.74 µJ |
| 330 Ω | 19.5 V | 28.8 µs | 29.2 µs | 7.65 µJ | 0.76 µJ | 0.32 µJ | 8.73 µJ |

分かること:

- **R_d が大きいほど電圧は高く跳ね、早く消える。** 跳ねる高さは I0 R_d、消える時間は L / R_d に比例する。
  電流 I0 はどの R_d でも同じ所から始まる (コイルの電流は急に変わらない、5-6)
- **消えるエネルギーの合計は、R_d によらず L I0² / 2 = 8.7 µJ。** 熱になる場所が変わるだけ
- R_d = 0 (ダイオードだけ) では、ダイオードの 0.7 V が電流を減らすので、L / R_L (833 µs) より速く消える。
  R_d が大きいときは R_d が主役になり、L / (R_d + R_L) とよく合う
- リレーやモータのコイルを切る回路に付けるダイオード (フライホイールダイオード) は、この逃げ道。ダイオードだけだと
  リレーが離れるのが遅くなるので、早く切りたいときは R_d やツェナーダイオードを直列にして電圧を高めに許す
- 電流を急に切ってエネルギーを高い電圧で取り出す仕組みは、昇圧チョッパ (10-4) やエンジンの点火コイルで使う

## LTspice での確かめ

`sim/18-inductor-energy.cir` で過渡解析を行った (R_d = 0・100・330 Ω の 3 つの回路を並べ、Q1 が切れた後の
9 ms でエネルギーを積んだ)。2SC1815・1N4148 は教科書のほかの題と同じ代用のモデルで仮定、L1 の浮遊容量は入れていない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| I0 (切る直前の電流) | 41.7 mA | 41.72 mA | 合う |
| 切る直前の X | 4.50 V | 4.499 V | 合う |
| X の跳ねる高さ (0・100・330 Ω) | 5.78・9.94・19.5 V | 5.777・9.940・19.49 V | 合う |
| R_d の電圧の山 (330 Ω) | 13.7 V | 13.72 V | 合う |
| 1/e になる時間 (0・100・330 Ω) | 246・72・28.8 µs | 245.5・72.3・28.8 µs | 合う |
| エネルギーの合計 (0・100・330 Ω) | 8.74・8.74・8.73 µJ | 8.737・8.733・8.722 µJ | 合う |
| L I0² / 2 (算術) | 8.70 µJ | 8.702 µJ | 合う (合計との差は切り替えの数 µs の分) |

</details>

## 出典

自作。L1 の巻線の抵抗と定格電流は Bourns の
[RLB シリーズのデータシート](https://www.bourns.com/docs/Product-Datasheets/RLB.pdf) (RLB1314-103KL)。
計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Supplies・Wavegen・Scope の節)。

参考: [インダクタ](https://ja.wikipedia.org/wiki/%E3%82%A4%E3%83%B3%E3%83%80%E3%82%AF%E3%82%BF)、[フライバックダイオード](https://en.wikipedia.org/wiki/Flyback_diode)
