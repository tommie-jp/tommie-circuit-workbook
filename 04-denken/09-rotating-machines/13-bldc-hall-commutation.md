---
book: denken
chapter: 9
id: 9-13
title: ブラシレスモータの転流 — ホール素子で相を切り替える
tier: 200
source: 自作
board: BB
---

# 9-13 ブラシレスモータの転流 — ホール素子で相を切り替える

9-6 では、決まった周波数の三相で BLDC を回した。回転子は磁界に付いて回るだけなので、強く押さえると**脱調**して止まる (同期電動機)。
**ブラシレス DC モータ**は、回転子の磁石の位置を**ホール素子**で読み、その信号で相を切り替える (転流)。
直流モータのブラシと整流子がしていた仕事を、ホール素子と半導体のスイッチが受け持つ。切り替えの時刻を回転子が決めるので、
負荷を掛けると速さは落ちるが脱調しない。速さは電圧で決まり、直流モータと同じ性質になる。
9-6 の基板で、AD の Patterns の 3 本をホール素子 (A3144) 3 つの出力に替えて確かめる。

## この実験で確かめる式

| 式・関係 | 意味 |
| --- | --- |
| 電気角 = 機械角 × p / 2 | 14 極なら機械角 1° が電気角 7°。電気角 120° は機械角 120° / 7 = 17.1° |
| f = p N / 120 | ホール素子の信号の周波数 (= 相を切り替える周波数) と回転数の関係。9-6 の同期速度と同じ式で、向きが逆 (N から f が決まる) |
| N ≒ (V − I R) / Ke | 速さは電圧で決まる (9-1 の直流モータと同じ形) |

ホール素子 3 つを、回転子の磁石の縁に沿って**機械角 17.1° おき** (電気角 120° おき) に並べると、3 つの出力は 120° ずつずれた方形波になる。
9-6 の Patterns の 3 本と同じ形なので、そのまま L293D の 3 つの入力につなげば 6 ステップの転流になる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/09-rotating-machines/circuit/13-bldc-hall-commutation.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 3 つのホール素子の出力で L293D の 3 相を切り替える
style:
  standard: jis
  pitch: 1.2
parts:
  VCC: vcc 1,1.5 5V
  VCC: vcc 6,1.2 5V
  VCC: vcc 6,4.2 5V
  VCC: vcc 6,7.2 5V
  H1:
    type: ic3
    model: A3144
    at: 3,3
    label: A3144
    pins: [VCC, GND, OUT]
  H2:
    type: ic3
    model: A3144
    at: 3,6
    label: A3144
    pins: [VCC, GND, OUT]
  H3:
    type: ic3
    model: A3144
    at: 3,9
    label: A3144
    pins: [VCC, GND, OUT]
  G1: ground 3,4
  G2: ground 3,7
  G3: ground 3,10
  R1: resistor 6,1.2 6,3 10k
  R2: resistor 6,4.2 6,6 10k
  R3: resistor 6,7.2 6,9 10k
  U1A: buffer 10,3
  U1B: buffer 10,6
  U1C: buffer 10,9
  M1:
    type: device
    at: 16,6
    label: BLDC 14P
    pins: [U, V, W]
wires:
  - 1,1.5 -- 1,3 -- 1,6 -- 1,9
  - 1,3 -- H1.VCC
  - 1,6 -- H2.VCC
  - 1,9 -- H3.VCC
  - H1.GND -- 3,4
  - H2.GND -- 3,7
  - H3.GND -- 3,10
  - H1.OUT -- 6,3 -- U1A.in
  - H2.OUT -- 6,6 -- U1B.in
  - H3.OUT -- 6,9 -- U1C.in
  - U1A.out -- 13,3 |- M1.U
  - U1B.out -- M1.V
  - U1C.out -- 13,9 |- M1.W
notes:
  - text 9.5,3.8 small: L293D 2 番から 3 番
  - text 9.5,6.8 small: L293D 7 番から 6 番
  - text 9.5,9.8 small: L293D 10 番から 11 番
```

</details>

- H1〜H3 は A3144 (ホールスイッチ IC、回路の本の 8-8 と同じ部品)。出力はオープンコレクタで、磁石の S 極が近いと L、離れると R1〜R3 (10 kΩ) で 5 V に引き上げられて H。
  14 極の回転子は N・S が交互に並ぶので、出力はほぼデューティ比 50 % の方形波になる
- U1A〜U1C と M1 (BLDC) は 9-6 と同じ L293D と 2804 サイズの 14 極の BLDC。L293D の電源と許可のピン (16・8・1・9 番を 5 V、4・5・12・13 番を GND) も 9-6 のまま
- CH1 は H1 (L293D の 2 番)、CH2 は U (L293D の 3 番、9-6 の CH1 と同じ所)

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| H1〜H3 | ホールスイッチ IC | A3144 (UA パッケージ。印字の面を手前にして左から VCC・GND・OUT)。3 本の線を 15 cm ほど延ばしてモータの脇に置く |
| R1〜R3 | 抵抗 1/4 W | 10 kΩ (引き上げ。L のとき 0.5 mA) |
| U1 | ハーフブリッジ 4 回路 | L293D (9-6 と同じ) |
| M1 | BLDC | 9-6 と同じ 2804 サイズ、14 極、相間の抵抗 約 10 Ω |
| — | 型紙 | 厚紙に、モータの中心から 17.1° おきに 3 本の線を引いた物。ホール素子をこの線に沿ってテープで留める |
| — | 電源 | USB 5 V (1 A 以上) — 9-6 と同じく、巻線の電流 0.4 A が USB 給電の AD3 の Supplies の目安 (5 V で 200 mA) を超えるため |
| — | 計器 | Analog Discovery 3 の Scope (2 ch) |

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/09-rotating-machines/breadboard/13-bldc-hall-commutation.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery 3 (ホール素子はモータの脇)
board: half
parts:
  U1: dip16 @ e10 L293D
  R1: resistor g10 g11 10k
  R2: resistor g16 g17 10k cap=left
  R3: resistor d16 d17 10k cap=above:3,0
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
  ADA:
    type: device
    at: bottom
    label: AD3 CH1
    pins: [1-, 1+]
  HALL:
    type: device
    at: bottom
    label: A3144 3個
    pins: [H1, GND, VCC, H2, H3]
  ADB:
    type: device
    at: bottom
    label: AD3 CH2
    pins: [2+, 2-, GND]
wires:
  - USB.+5V -- +t2 red
  - USB.GND -- -t3 black
  - +t29 -- +b29 red
  - -t30 -- -b30 black
  - a10 -- +t10 red
  - a17 -- +t17 red
  - a13 -- -t13 black
  - a14 -- -t14 black
  - j10 -- +b10 red
  - j17 -- +b17 red
  - j13 -- -b13 black
  - j14 -- -b14 black
  - c16 -- c18 blue
  - e18 -- f18 blue
  - i12 -- i20 orange
  - e20 -- f20 orange
  - MOT.U -- a20 orange
  - h15 -- h24 purple
  - e24 -- f24 purple
  - MOT.V -- a24 purple
  - b15 -- b26 white
  - MOT.W -- a26 white
  - i9 -- i11 yellow
  - ADA.1+ -- j9 yellow
  - ADA.1- -- -b6 black
  - HALL.GND -- -b12 black
  - HALL.VCC -- +b15 red
  - HALL.H1 -- j11 yellow
  - HALL.H2 -- j16 green
  - HALL.H3 -- j18 blue
  - ADB.2+ -- j20 orange
  - ADB.2- -- -b22 black
  - ADB.GND -- -b23 black
```

</details>

- L293D・電源・モータの線は 9-6 の図2 と同じ。9-6 で AD の DIO0〜2 を挿した所 (j11・j16・j18) に、ホール素子の H1・H2・H3 を挿す
- 引き上げ: R1 は 10 列 (1 番、5 V) と 11 列 (2 番 1A) の間、R2 は 16 列 (7 番 2A) と 17 列 (8 番、5 V) の間 (下のブロック)。
  R3 は上のブロックの 16 列 (10 番 3A) と 17 列 (9 番、5 V) の間
- ホール素子の VCC は下の赤レール (15 列)、GND は下の青レール (12 列)
- AD3 の CH1 は、11 列から i 行の黄の線で 9 列へ延ばし、j9 に 1+ を挿す。CH2 (2+) は j20 (U)。箱は CH1 と CH2 に分けて描いた (どちらも同じ AD3)

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Scope | CH1 = H1、CH2 = U。2 V/div、Time base 5 ms/div (速さで替える) |
| Measure | CH1 の Frequency (f)。CH1 に対する CH2 の Phase |
| 回転数 | N = 120 f / 14 [rpm] |

手順:

1. **USB を挿す前に**、指でモータを回しながら CH1 と、H2 (CH2 を j16 へ挿し替える) を見る。どちらも方形波になり、H2 が H1 から 120° ずれていれば並びは正しい。
   方形波にならなければ、ホール素子を磁石に 1〜2 mm まで寄せる (A3144 の動作点は 9〜17.5 mT ほど。回路の本の 8-8)。CH2 を j20 に戻す
2. USB を挿す。回り出せば転流は合っている。震えるだけ・逆に回るなら、USB を抜き、H1〜H3 の 3 本の線を 1 つずつずらして挿し直す (H1→j16・H2→j18・H3→j11 など)。
   1 つずらすと切り替えの時刻が電気角 120° 動く。型紙を手で少し回すと時刻を細かく動かせる (**進み角**)。一番速く回る角度に留める
3. 指で軸を軽く押さえる。速さは落ちる (f が下がる) が、止まらずに回り続ける (9-6 では脱調した)

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/09-rotating-machines/scope/13-bldc-hall-commutation.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 600 rpm (f 70 Hz) — U (CH2) は H1 (CH1) と同じ時刻で切り替わる
time: 5ms/div
trigger: ch1 rising 2.5V
ch1: {wave: square 70Hz 2.5V offset 2.5V, range: 2V/div, position: 0.5div}
ch2: {wave: square 70Hz 2.5V offset 2.5V, range: 2V/div, position: -3.5div}
measure: [freq, phase]
```

</details>

図は理想 (0 V と 5 V) で描いた。f と回転数は**目安** (モータの起電力定数で決まる。2804 の BLDC で 5 V なら数百 rpm)。
実物の U は 9-6 と同じく H が約 3.8 V、L が約 1 V になる。U が H1 と同じ時刻で切り替わるのは、L293D が入力をそのまま出すだけで、
**切り替えの時刻を決めているのが回転子の位置 (H1)** だから。9-6 では時刻を Patterns の周波数が決めていた。

### オシロスコープと信号発生器

GND 基準の題で、測る所は図1 のまま ([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)、
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。CH1 の先端を j9 (H1)、CH2 の先端を j20 (U)、
グランドクリップは 2 本とも下の青レール。モータの 3 本の線はどれも GND ではないので、クリップを当てない。
信号発生器は使わない (9-6 で要った 3 本の方形波を、ホール素子が作る)。

- 電源は安定化電源の 5 V、電流制限 0.8 A (9-6 と同じ)
- 電源の電圧を 4.0・4.5・5.0 V と変えて f を読むと、f (回転数) が電圧とともに上がる。9-6 では電圧を変えても速さは変わらなかった

## 見るべき値

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| 指で回したときの H1 と H2 (CH2 を j16) | 方形波、120° ずれる | ホール素子が電気角 120° おきに並んでいる |
| 回っているときの CH1 の Frequency | 70 Hz なら N = 120 × 70 / 14 = 600 rpm (目安) | ホール素子の信号の周波数が回転数を言う |
| CH2 の Phase (CH1 に対して) | 0° (L293D の遅れは数 µs で、70 Hz の 0.1° 以下) | 相を切り替える時刻は回転子の位置が決める |
| 指で押さえたとき | f が下がるが止まらない | 脱調しない。負荷で速さが落ちるのは直流モータ (9-5) と同じ |
| 電源の電圧を上げたとき | f が上がる | 速さは電圧で決まる (9-4 の PWM で速さを変えられる理由) |

- **ブラシレスモータ = 同期電動機 + 位置の検出 + インバータ**。9-6 の同期電動機に、回転子の位置を読む耳を付けた形。
  電気角 120° おきに 3 つのホール素子を置くのは、3 相を 6 ステップで切り替えるのに必要な最少の数
- 線の並びを 1 つずらす (電気角 120° ずれる) と、回らないか逆に回る。トルクは、巻線の作る磁界が回転子の磁石より電気角 90° ほど先にあるとき最大になる。
  型紙を回して一番速い角度を探すのは、この角度を合わせる作業

## LTspice での確かめ (対象外)

ホール素子と回転子の動きは SPICE の対象外。式の算術だけ確かめた。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | 算術 | 判定 |
| --- | --- | --- | --- |
| 電気角 120° の機械角 (14 極) | 17.1° | 120° ÷ (14 / 2) = 17.14° | 合う |
| 70 Hz の回転数 | 600 rpm | 120 × 70 / 14 = 600 | 合う |
| 図3 の周期 (5 ms/div) | 3.5 周期ほど | 1 / 70 Hz = 14.3 ms、50 ms ÷ 14.3 ms = 3.5 | 合う |
| L293D の遅れの位相 | 0.1° 以下 | 遅れを 2 µs (目安) として 360° × 2 µs × 70 Hz = 0.05° | 合う |
| 引き上げの電流 | 0.5 mA | 5 V ÷ 10 kΩ | 合う |

</details>

## 出典

自作。L293D のピンの並びと入力の電圧は TI の L293D のデータシート (9-6 と同じ)、A3144 のピンの並びと動作点は回路の本の 8-8 と同じ。

参考: [ブラシレスモーター (Wikipedia)](https://ja.wikipedia.org/wiki/ブラシレスモーター)、[ホール効果 (Wikipedia)](https://ja.wikipedia.org/wiki/ホール効果)
