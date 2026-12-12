---
book: circuits
chapter: 9
id: 9-29
title: AM 変調を測る — 音声の通り道とスペアナの側波
tier: 100
source: 自作
board: BB
---

# 9-29 AM 変調を測る — 音声の通り道とスペアナの側波

9-7 で組んだ AM 変調器 (555 の電源に音声を混ぜる) を、そのまま測る題。
音声が信号発生器から PIN 8 に届くまでの分圧をオシロで見て、変調された搬送波をスペクトラムアナライザで
周波数の線として見る。図2 の音声が、周波数の軸では搬送波の両側の 2 本の側波になる。

回路図と Analog Discovery 3 の図は入れない (9-7 と同じ基板と信号発生器をそのまま使い、測り方だけを足す題。回路は 9-7 の図1)。

> [!WARNING]
> 9-7 と同じく、出力は**電波法の微弱無線局**の範囲 (322 MHz 以下、距離 3m で電界強度 500 µV/m (マイクロボルト毎メートル) 以下、
> 電波法施行規則第 6 条) に収める。**ループ線を伸ばしたり、後段を増幅したりしない**。

## 音声の通り道

- **音声源 (V1) の想定**: 0-6 のファンクションジェネレータを **1 kHz の正弦波・
  振幅 0.5 V** (発生器の表示値) にしたものを想定する。1 kHz は試験音の定番で、
  AM ラジオが通す音声の帯域 (数 kHz まで) の中にあり、スペアナで側波 (9-4 で見た、搬送波の両側に立つ線) を搬送波と
  分けて見られる (中心 686 kHz・スパン 10 kHz)。声や音楽を入れたければ、
  スマホのイヤホン出力やマイクアンプの出力でもよい (次の項目の負荷の条件つき)
- **音声源のインピーダンス**: 多くのファンクションジェネレータは出力に 50 Ω (オーム) の
  抵抗を持つ (9-1 と同じ)。計算はその **50 Ω** で行い、出力抵抗がほぼ 0 Ω の
  発生器 (Analog Discovery の W1 など) では PIN 8 の振れが 15 % ほど大きく出る。
  V1 から見た負荷は Cmod (1 kHz で約 159 Ω) と Rmod (220 Ω。VCC は交流では
  GND と同じ) の直列で、**1 kHz で約 270 Ω** (555 自身が流す電流の分は無視)。PIN 8 に届く振れは V1 の 220/√((50+220)² + 159²) ≈ **0.70 倍** (0.5 V → 約 0.35 V)。
  約 270 Ω は、10 kΩ 以上の負荷を前提にしたライン出力には重いが、32 Ω のイヤホンを
  鳴らせるスマホのイヤホン出力 (振幅は最大でも 1 V 前後なので、変調度は 20 % ほどまで) や、
  OP アンプのマイクアンプの出力 (LM358 でも 10 mA ほど流せる) なら、振幅 2 V くらいまで駆動できる
- **音声の周波数で分圧が変わる**: Cmod と (50 + 220) Ω はハイパスで、−3 dB は
  約 590 Hz (1/(2π (π はパイ)×270 Ω×1 µF))。1 kHz で 0.70 倍のものが 300 Hz で 0.37 倍、
  100 Hz で 0.14 倍になり、声を入れると低音が細い電話のような音になる。低い音まで
  通したいなら Cmod を 10 µF (電解) にする。−3 dB が約 59 Hz へ下がり、1 kHz の分圧は
  0.81 倍に上がるので、下の表の PIN 8 の振れは 1.16 倍で読み替える

## 実体配線図

9-7 の図2 の基板に、スペアナの入力を絞る Rsa と Csa を足す。オシロだけで見るときは足さなくてよい。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/breadboard/29-am-modulation-measure.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図1 スペアナをつなぐ (10 kΩ と 0.01 µF を通す)
board: half
parts:
  GEN:
    type: device
    at: top
    label: 信号発生器 1kHz 0.5V
    pins: [GND, OUT]
  PS:
    type: device
    at: top
    label: 電源 5V
    pins: [+5V, GND]
  SA:
    type: device
    at: bottom
    label: スペアナ (tinySA)
    pins: [IN, GND]
  ANT:
    type: device
    at: bottom
    label: ループ線
    pins: ["1"]
  U555: dip8 @ e20 TLC555
  Rmod: resistor b16 b12 220
  Cmod: capacitor/ceramic d10 d16 1u
  R1: resistor c16 c21 1k
  R2: resistor a21 a25 10k
  C1: capacitor/ceramic d25 d29 100p
  Cant: capacitor/ceramic i22 i27 100p
  Rsa: resistor i19 i14 10k
  Csa: capacitor/ceramic f14 f10 0.01u
wires:
  - GEN.OUT -- a10 green
  - GEN.GND -- -t8 black
  - PS.+5V -- +t3 red
  - PS.GND -- -t4 black
  - +t12 -- a12 red
  - a20 -- a16 orange
  - e16 -- f16 orange
  - g23 -- g16 orange
  - c22 -- c25 blue
  - e25 -- f25 blue
  - h21 -- h25 blue
  - a29 -- -t29 black
  - h20 -- h13 black
  - j13 -- -b13 black
  - ANT.1 -- j27 yellow
  - -t30 -- -b30 black
  - j22 -- j19 purple
  - SA.IN -- h10 purple
  - SA.GND -- -b12 black
notes:
  - circle j22
  - circle h10
  - circle -b12
```

</details>

- 9-7 の図2 から足したのは Rsa (i14〜i19)・Csa (f10〜f14)・紫の線 (j19〜j22) と、スペアナの 2 本。赤い丸は線をつなぐ穴
  (PIN 3 の取り出し口 j22、入力の h10、GND の − レール)。Rsa (10 kΩ) と Csa (0.01 µF) で PIN 3 の方形波を小さくし、直流を切ってから入力へ渡す。
  **PIN 3 を直に入力へつながない**
- 上の赤いレールに 5 V を入れる (9-7 と同じく AD3 の Supplies の V+ でよい)。Rmod (220 Ω) を通して 555 の電源 (PIN 8) へ届く
- オシロのプローブ (9-7 の図3) を外してからつなぐ。どちらも PIN 3 の j22 を使う

## 部品

9-7 の部品に、次の 2 つを足す。

| 記号 | 部品 | 値 |
| --- | --- | --- |
| Rsa | 抵抗 (スペアナの入力を絞る。測るときだけ) | 10 kΩ |
| Csa | セラミックコンデンサ (スペアナの入力の直流を切る。測るときだけ) | 0.01 µF |

## 計器の設定

オシロスコープ (2 チャンネル) と、スペクトラムアナライザ (tinySA など) で調べる。
どちらのグランドも − レールに取る。オシロのつなぎ方は 9-7 の図3 で、プローブを下の穴へ付け替える。

| 項目 | 設定 |
| --- | --- |
| 音声 (発生器の端子) | Cmod の発生器側、10 列の空き穴 (c10)。DC 結合 |
| PIN 8 (555 の電源) | 16 列の空き穴 (j16)。AC 結合で音声の揺れだけを見る |
| 音声を見るとき (図2) | CH1 音声、CH2 PIN 8。どちらも 200 mV/div、200 µs/div、トリガは CH1 の立ち上がり |
| スペアナのつなぎ方 | PIN 3 の空き穴 (j22) から **10 kΩ (Rsa) と 0.01 µF (Csa) を直列に**通して入力 (50 Ω) へ (図1。j22 → j19 の線 → Rsa → Csa → h10)。入力に届くのは搬送波で約 −27 dBm (計算値) で、入力の上限に十分収まる。**PIN 3 を直に入力へつながない** (4〜5 V の方形波は入力の上限を超える) |
| スペアナの掃引 | 無変調の高調波を見るとき: 開始 100 kHz・終了 4 MHz。側波を見るとき: 中心 686 kHz・スパン 10 kHz、RBW 300 Hz 以下 (tinySA Ultra は 200 Hz まで絞れる) |

- RBW を 1 kHz より十分細くできないスペアナでは、V1 を 10 kHz にすると、
  側波が搬送波から 10 kHz 離れて見分けやすい (Cmod の分圧が緩むので、PIN 8 の振れは
  0.5 V × 0.81 ≈ 0.41 V に増える)

## 見るべき値

計算値。VCC = 5 V、V1 は出力 50 Ω の発生器、PIN 8 の直流は約 4.4 V (9-7 の回路図の項目)。

### オシロスコープで見る

V1 を 1 kHz・0.5 V にして、音声が PIN 8 に届くまでを見る。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/scope/29-am-modulation-measure.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図2 音声の通り道 — 発生器の端子 (CH1) と PIN 8 (CH2、AC結合)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.43V, range: 200mV/div}
ch2: {wave: sine 1kHz 0.35V phase 36deg, range: 200mV/div}
measure: [vpp, freq, phase]
```

</details>

- 発生器の端子 (CH1) は 0.5 V ではなく **約 0.43 V** (0.86 Vpp)。負荷 (約 270 Ω) に
  電流を流すぶん、発生器の中の 50 Ω で落ちる
- PIN 8 (CH2) は端子の 0.81 倍 (0.35 V) で、**位相が 36° 進む**。Cmod (159 Ω) と Rmod (220 Ω) の
  分圧で、コンデンサを通った電流は電圧より進むため (tan⁻¹(159/220) ≈ 36°)
- 実機の CH2 には、686 kHz の細かい揺れ (0.2 V ほど) が太く乗る (下の表)。図は音声の成分だけ

| 確かめること | 期待する値 |
| --- | --- |
| V1 を 1 kHz・0.5 V にしたときの発生器の端子 | 1 kHz の正弦波、振幅 約 0.43 V (発生器の 50 Ω で落ちる。図2) |
| V1 を 1 kHz・0.5 V にしたときの PIN 8 (CH2) | 1 kHz の正弦波、振幅 約 0.35 V (0.5 V × 0.70。Cmod の 159 Ω と、発生器の 50 Ω + Rmod の 220 Ω の分圧)。端子より位相が 36° 進む (図2)。その上に 686 kHz の細かい揺れが 0.2 V ほど乗る (R1 の約 4.4 mA の脈動が Cmod を通して発生器の 50 Ω に落ちるため。出力 0 Ω の発生器ではほとんど乗らない) |

### スペクトラムアナライザで見る

レベルは 10 kΩ + 0.01 µF で取り出したときの入力 (50 Ω) での値。
入力に届くのは、PIN 3 の方形波 (±2.2 V) の約 1/200 (50 Ω ÷ 10 kΩ)、peak 約 10.9 mV の方形波。

![スペクトラムアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/spectrum/29-am-modulation-measure-1.svg)

<details><summary>図の元 (spectrum フェンス)</summary>

```spectrum
# スペクトラムアナライザの画面 (tommie-fence の spectrum フェンス)
title: 図3 無変調の高調波 (100 kHz〜4 MHz)
device: tinysa-ultra
unit: dBm
sweep: 100k-4M 450
rbw: 10kHz
ref: -20dBm
signal: square 686kHz 10.9mV duty 52%
markers: [686k, 1372k, 2058k, 3430k]
```

</details>

- マーカーは 1 = 基本波 (686 kHz)、2 = 2 次、3 = 3 次、4 = 5 次 (3430 kHz)。4 次 (2744 kHz) には置いていない
- 方形波なので奇数次 (3 次・5 次) が大きく、1/n で並ぶ。デューティが 50 % から少し
  ずれているぶん、偶数次 (2 次 1372 kHz、4 次 2744 kHz) も小さく出る
- 2 次 (1372 kHz) は AM 放送帯の中。ラジオでも弱く受かる

![スペクトラムアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/spectrum/29-am-modulation-measure-2.svg)

<details><summary>図の元 (spectrum フェンス)</summary>

```spectrum
# スペクトラムアナライザの画面 (tommie-fence の spectrum フェンス)
title: 図4 1 kHz・0.5 V で変調した側波 (中心 686 kHz・スパン 10 kHz)
device: tinysa-ultra
unit: dBm
center: 686kHz
span: 10kHz
rbw: 200Hz
points: 450
ref: -20dBm
signal:
  - sine 686kHz -27.1dBm
  - sine 685kHz -55.1dBm
  - sine 687kHz -55.1dBm
markers: [peak, 685k, 687k]
```

</details>

- 搬送波の両側 ±1 kHz (音声の周波数) に側波が立つ。側波の大きさは搬送波の m/2 = 0.04 倍 (−28 dB)
- 図2 で見た音声が、周波数の軸ではこの 2 本の側波になる。音声の周波数を変えると側波の間隔が、
  振幅を変えると側波の高さが変わる

| 確かめること | 期待する値 |
| --- | --- |
| 無変調の搬送波 | 686 kHz に線、約 −27 dBm |
| 無変調の高調波 (100 kHz〜4 MHz) | 3 次 (2058 kHz) が搬送波より約 −10 dB、5 次 (3430 kHz) が約 −14 dB。デューティが 50 % に近いので、偶数次 (2 次の 1372 kHz、4 次の 2744 kHz) は約 −24 dB と小さい (図3) |
| 2 次の高調波の周波数 | 1372 kHz は AM 放送帯の中。ラジオを 1372 kHz 付近に合わせても、弱く聞こえる |
| V1 を 1 kHz・0.5 V (スパン 10 kHz) | 685 kHz と 687 kHz に側波、約 −55 dBm。搬送波より約 −28 dB (側波の大きさは m/2 = 0.04。図4) |
| V1 の振幅を 2 倍にする | 側波が約 6 dB 上がる。搬送波の大きさは変わらない |

## LTspice での確かめ

`sim/07-am-modulation.cir` (交流解析) で、音声の通り道 (V1 の出力 50 Ω → Cmod 1 µF → PIN 8、Rmod 220 Ω で VCC に吊る。VCC は交流では GND) を走らせた。
555 自身の消費は、直流の約 2.4 mA を 4.5 V で割った 1.9 kΩ の抵抗に置いた (仮定。実測ではない)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 発生器の端子 (1 kHz、V1 = 0.5 V) | 約 0.43 V | 0.433 V | 合う |
| PIN 8 の振れ (1 kHz) | 0.35 V (0.5 V × 0.70)、端子の 0.81 倍 | 0.351 V (555 の消費を入れても 0.335 V) | 合う |
| PIN 8 の位相 (端子に対して) | 36° 進む | V1 に対して 30.5° 進み、端子 (V1 から 50 Ω で落ちた後) に対しては tan⁻¹(159/220) = 36° | 合う |
| −3 dB の周波数 | 約 590 Hz | 603 Hz (格子が 2 % 刻み) | 合う |
| 300 Hz・100 Hz の分圧 | 0.37 倍・0.14 倍 (1 kHz は 0.70 倍) | 0.37 倍・0.14 倍 (0.5 V に対する比) | 合う |

</details>

スペアナの値は python のフーリエ級数で確かめた: H = 4.4 V、デューティ 52 % の方形波を 10 kΩ + 0.01 µF 越しに 50 Ω で受けると、基本波 −27.1 dBm、
2 次 −24.0 dB、3 次 −9.7 dB、5 次 −14.4 dB (基本波に対して)。側波は m/2 = 0.04 倍 (−28 dB)。すべて本文の数字と合う。判定: 合う (本文は直さない)。

## 出典

自作。電波法の微弱無線局の技術基準は総務省電波法施行規則第 6 条による。
ファンクションジェネレータの出力抵抗 50 Ω は 9-1 と同じ前提、Analog Discovery 3 の
Wavegen の出力インピーダンス (0 Ω) は Digilent の仕様書による。
参考: [TLC555 のデータシート (Texas Instruments、SLFS043K)](https://www.ti.com/lit/ds/symlink/tlc555.pdf)
