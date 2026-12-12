---
book: denken
chapter: 7
id: 7-10
title: 低い抵抗の測定 — 4 端子法
tier: 200
source: 自作
board: BB
---

# 7-10 低い抵抗の測定 — 4 端子法

1 Ω (オーム) を下回るような低い抵抗をテスターの 2 本のリードで測ると、リード線と接触の抵抗 (合わせて 0.1〜1 Ω ほど)
が読みに足される。**4 端子法**は、電流を流す線 (電流端子) と電圧を測る線 (電圧端子) を分け、電圧の線を
測る抵抗の根元に当てる。電圧計の入力抵抗は高いので電圧の線にはほとんど電流が流れず、電圧の線の抵抗は読みに
入らない。電流の線の抵抗は、電流を決めるだけで読みには入らない。

1 Ω の抵抗の先に、φ (ファイ) 0.2 mm の銅線 1 m を往きと帰りに付けて「長いリード線」にし、線の手前で測る 2 端子と、
抵抗の根元で測る 4 端子の読みを比べる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| R_2 端子 = V_S1S2 ÷ I = R_x + r_1 + r_2 | 線の手前 (S1・S2) で測ると、線の抵抗が足される |
| R_4 端子 = V_x ÷ I = R_x | 抵抗の根元で電圧を測ると、R_x だけ |
| r = ρ (ロー) L ÷ A | 線の抵抗。銅 (ρ = 1.72 × 10⁻⁸ Ω·m)、φ0.2 mm、1 m で 0.55 Ω |
| I = V_CH2 ÷ R_S | 電流は 10 Ω の電流検出抵抗 R_S の電圧から読む |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/07-measurement/circuit/10-four-terminal.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 4 端子法。電流の線と電圧の線を分ける
parts:
  V1: vsource 1,2 1,8 5
  RL: resistor 1,2 4,2 150 l=$\mathrm{R_L}$
  r1: resistor 5,2 8,2 0.55 l=$r_1$
  RX: resistor 9,2 9,5 1 l=$\mathrm{R_x}$
  M1: voltmeter 11,2 11,5 l=$\mathrm{CH1}$
  r2: resistor 8,5 5,5 0.55 l=$r_2$
  RS: resistor 4,5 4,8 10 l=$\mathrm{R_S}$
  M2: voltmeter 2.6,5 2.6,8 l=$\mathrm{CH2}$
  G1: ground 1,8
wires:
  - 4,2 -- 5,2
  - 8,2 -- 9,2 -- 11,2
  - 9,5 -- 11,5
  - 9,5 -- 8,5
  - 5,5 -- 4,5
  - 1,8 -- 2.6,8 -- 4,8
  - 4,5 -- 2.6,5
notes:
  - text 4.5,1.5 blue: S1
  - text 4.5,4.5 blue: S2
  - text 3.6,3.5 left orange: r は線の抵抗 (等価回路)
style:
  standard: jis
  pitch: 1.2
```

</details>

- V1 は AD の Supplies の V+ (5 V)。R_L (150 Ω) で電流を約 31 mA に決める
- r_1・r_2 は電流の線 (φ0.2 mm の銅線 1 m を往きと帰りに 1 本ずつ) の抵抗で、部品ではない (等価回路。1 本 0.55 Ω、計算値)
- R_x (1 Ω) が測る抵抗。CH1 を R_x の根元に差動でつなぐ (4 端子)。CH1 の線 (AD の 1+・1−) がそのまま電圧の線になる
- R_S (10 Ω) は電流を読むための抵抗。CH2 で R_S の電圧を読み、10 Ω で割って電流にする
- **2 端子の読み**は、CH1 を S1 と S2 (線の手前) に付け替えて取る。テスターの 2 本のリードで測るのと同じ形

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/07-measurement/breadboard/10-four-terminal.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery (4 端子で測る形)
board: half
parts:
  RL: resistor b3 b8 150
  RX: resistor b14 b18 1
  RS: resistor b23 b27 10
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, 1+, 1-, 2+, 2-]
  L1:
    type: device
    at: bottom
    label: 電流の線 φ0.2 1m
    pins: ["1", "2"]
  L2:
    type: device
    at: bottom
    label: 電流の線 φ0.2 1m
    pins: ["1", "2"]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t5 black
  - +t3 -- a3 red
  - e8 -- f8 orange
  - L1.1 -- j8 orange
  - L1.2 -- j14 orange
  - f14 -- e14 orange
  - AD.1+ -- a14 green
  - AD.1- -- a18 white
  - e18 -- f18 blue
  - L2.1 -- j18 blue
  - L2.2 -- j23 blue
  - f23 -- e23 blue
  - AD.2+ -- a23 yellow
  - AD.2- -- -t25 black
  - a27 -- -t27 black
```

</details>

- 5 V を 3 列から R_L (3〜8 列) に入れる。8 列が S1。橙の線で下の段へ降り、電流の線 L1 (1 m、巻いたままでよい) を通って
  14 列へ戻り、R_x (14〜18 列) へ。18 列から電流の線 L2 を通って 23 列 (S2)、R_S (23〜27 列) から GND のレールへ
- CH1 の 1+ を 14 列、1− を 18 列 (R_x の根元)。CH2 の 2+ を 23 列
- **2 端子で測る段**では、1+ を 8 列 (c8)、1− を 23 列 (c23) に挿し替える
- ブレッドボードの穴の接触の抵抗 (1 か所 10 mΩ 前後が目安) も、2 端子では読みに入り、4 端子では入らない

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| R_L | 抵抗 1/2 W | 150 Ω (消費 0.14 W) |
| R_x | 抵抗 1/4 W | 1 Ω (測る物。±1 % の金属皮膜なら値を確かめやすい) |
| R_S | 抵抗 1/4 W | 10 Ω (±1 % の金属皮膜。電流を読む) |
| L1・L2 | ポリウレタン線 (UEW) | φ0.2 mm を 1 m × 2 本。両端 1 cm の被膜を剥がす (1-9 と同じ線) |
| — | 電源 | AD の V+ 5 V (31 mA、0.15 W。USB 給電の Supplies の目安 1 W に収まる) |

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V |
| Scope | CH1 = R_x の両端 (差動)、10 mV/div。CH2 = R_S の上の端、100 mV/div。Average を 16 回 |
| Measure | CH1・CH2 の Average |

**先に 0 点を取る**: V+ を切った状態で CH1 の Average を読み、以後の読みから引く。AD3 のオシロの確度は
±10 mV ± 0.5 % (500 mV/div 以下の範囲) で、ずれ (オフセット) の ±10 mV が 31 mV の読みに比べて大きいため。
ずれは時間でほとんど変わらないので、引けば残るのは分解能 (0.336 mV) と雑音で、Average で小さくなる。

この題はオシロの図を付けない — 見るのは直流の電圧と電流だけ。

### オシロスコープと信号発生器

汎用のオシロは入力が GND 基準なので、CH1 の差動 (R_x の両端) はそのまま当てられない。グランドクリップを R_x の
下の端 (18 列) に当てると、18 列が GND に落ちて L2 と R_S が短絡され、電流が変わる
([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md))。2 本の先端を R_x の両端に当てて CH1 − CH2 を Math で引くと、
差は 31 mV で振れ (0.37 V) の 8 % しかなく、8 bit では分解能が足りない。

**汎用の計器で測るなら、電圧はテスターの 200 mV レンジ** (入力 10 MΩ、0.1 mV の桁) で取る。テスターのリードを
R_x の根元に当てれば 4 端子、S1・S2 に当てれば 2 端子になる。電流はテスターの mA レンジを R_L と直列に入れて読むか、
R_S の電圧から出す。直流電源は 5 V、電流制限を 50 mA に ([0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。

## 見るべき値

計算値。線の抵抗は 20 °C の銅、ブレッドボードの接触の抵抗は入れていない。

| 測り方 | 電流 I (CH2 ÷ 10 Ω) | 電圧 (CH1) | 読んだ抵抗 V ÷ I | R_x に対する誤差 |
| --- | --- | --- | --- | --- |
| 2 端子 (S1・S2) | 30.8 mA | 64.6 mV | 2.09 Ω | +109 % |
| **4 端子 (R_x の根元)** | **30.8 mA** | **30.8 mV** | **1.00 Ω** | **0** |

CH2 の読みは 0.308 V。CH1 の電圧の線 (1+・1−) に流れる電流は 31 mV ÷ 1 MΩ = 31 nA で、AD の線の抵抗
(0.1 Ω 程度) で 3 nV しか落ちない。

分かること:

- **2 端子は線の抵抗を足して読む。** 1 m の細い線 2 本 (1.1 Ω) で、1 Ω の抵抗が 2.09 Ω に読める。テスターの
  リード (数十 cm、太い線) でも 0.1〜0.3 Ω は足されるので、1 Ω 以下の測定では 10〜30 % の誤差になる
- **4 端子は線の長さによらない。** 電流の線をもっと長く・細くしても、電流が少し減るだけで、V_x ÷ I は 1.00 Ω のまま
- 電流を大きくすると読む電圧が大きくなり、ずれと分解能の誤差が小さくなる。ただし R_x の発熱で抵抗が変わる
  (13-5)。実物の低抵抗計 (ミリオームメータ) は、4 端子で数 mA〜1 A を流し、µV (マイクロボルト) まで読む
- 分流器 (7-1) や電流検出用の抵抗には、電流の端子と電圧の端子を別に出した 4 端子の品がある。
  電線の接続部や接地線の抵抗を測るのも 4 端子法 (ケルビン接続)

## LTspice での確かめ

`sim/10-four-terminal.cir` で直流の動作点を求めた。線の抵抗は 0.5475 Ω (ρ L ÷ A の計算値)、オシロの入力は 1 MΩ。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 電流 I | 30.8 mA | 30.85 mA | 合う |
| CH2 (R_S の電圧) | 0.308 V | 0.3085 V | 合う |
| 4 端子の電圧 | 30.8 mV | 30.85 mV | 合う |
| 2 端子の電圧 | 64.6 mV | 64.62 mV | 合う |
| 読んだ抵抗 (算術) | 2.09 Ω / 1.00 Ω | 64.62 ÷ 30.85 = 2.095、30.85 ÷ 30.85 = 1.000 | 合う |

</details>

## 出典

自作。AD3 のオシロの確度・分解能・入力抵抗は Digilent の
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)。
銅の抵抗率は 1-9 と同じ (JIS C 3001 の標準軟銅)。

参考: [Four-terminal sensing (Wikipedia 英語版)](https://en.wikipedia.org/wiki/Four-terminal_sensing)
