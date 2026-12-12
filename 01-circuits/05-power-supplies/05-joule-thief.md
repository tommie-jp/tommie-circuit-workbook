---
book: circuits
chapter: 5
id: 5-5
title: 昇圧 — Joule thief
tier: 50
source: 自作
board: BB
era: 古
reviewed: 2026-12-05
---

# 5-5 昇圧 — Joule thief

単 3 電池 1 本 (1.5 V) で、順方向電圧 (1-4 で見た) が 3 V 前後の白色 LED を光らせる。
1.5 V のままでは白色 LED は光らないので、電源より高い電圧を作る**昇圧**の回路が要る。
Joule thief (ジュールシーフ) はトランジスタ 1 石と手巻きのトランス (1 個の磁芯に 2 つの巻線) だけで、
外から信号を入れなくても ON と OFF を自分で繰り返す (自励式)。
「使い切った電池」からもう一絞り電気を取り出せることで有名な回路で、コイルにエネルギーをためて
高い電圧で吐き出す、スイッチング電源の基本の動きが見られる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/05-power-supplies/circuit/05-joule-thief.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 Joule thief (CH1 は Q1 のコレクタの電圧)
parts:
  B1: battery 2,2.25 2,4 1.5
  G1: ground 2,4
  VBAT: vcc 2,2.25 1.5V
  T1: transformer 5,3
  D1: led 5,5 5,7 white
  G3: ground 5,7
  Q1: npn 7,7 mirror 2SC1815
  G2: ground 7,8
  Rb: resistor 8,3 8,5 2.2k
  VBAT: vcc 6,4 1.5V
  M1: voltmeter 3,5 3,7 l=$\mathrm{CH1}$
  G4: ground 3,7
wires:
  - 2,2.25 |- T1.A1
  - T1.A2 |- 5,5
  - 5,5 -- 7,5 -- Q1.C
  - 5,5 -- 3,5
  - T1.B2 -| 6,4
  - T1.B1 -| 8,3
  - 8,5 |- Q1.B
  - Q1.E -- 7,8
style:
  grid: on
  pitch: 1.2
```

</details>

- T1 は、同じ磁芯に 2 本の線を撚り合わせて巻いた (バイファイラ巻き) トランス。
  A 巻線は巻き始め (A1)、B 巻線は巻き終わり (B2) を電池の + に結ぶ。
  こうすると、Q1 のコレクタ電流が増えるときに B 巻線のベース側 (B1) の電圧が持ち上がり、
  Q1 の ON を後押しする。出力の変化が入力を同じ向きに押すこの形を正帰還という。
  両方の巻き始めを + にまとめると逆向き (負帰還) になって発振しない
- LED (D1) は Q1 のコレクタ-エミッタ間に並列に入れる。Q1 が ON の間は LED に電圧が
  ほとんど掛からず、A 巻線に電流が流れて磁芯にエネルギーがたまる。
  LED をコレクタと直列に入れると、1.5 V では LED の V<sub>F</sub> (約 3 V) を
  越えられず電流が流れ出さないので、発振が始まらない
- コイルは、流れていた電流を急に止められると、流し続けようとして高い電圧を出す
  (フライバック電圧。6-2 で詳しく見る)。Q1 が ON から OFF に変わるたびに、A2 側 (コレクタ) にこの電圧が出る。
  電池電圧 (1.5 V) より高い電圧が LED に加わり、LED が光る
- Rb (2.2 kΩ (キロオーム)) は、B 巻線からベースへの電流を制限する抵抗。Q1 のコレクタ電流の山は、
  おおよそベース電流 × 電流増幅率で決まる。Rb を 1 kΩ にするとベース電流の山が約 2.2 mA、
  コレクタ電流の山が約 130 mA になり (下の SPICE の目安)、2SC1815 の最大定格 150 mA に近づく
  (hFE の高い個体では超える)。2.2 kΩ ではそれぞれ約 1.0 mA・約 90 mA に収まる

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/05-power-supplies/breadboard/05-joule-thief.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードに組む (1+ を Q1 のコレクタ 17 列へ、1− を GND へ)
board: half
parts:
  T1: transformer c5(A1) c7(A2) c9(B1) c11(B2)
  Rb: resistor b9 b18 2.2k
  D1: led g7(A) g3(K) white vf=3.0V
  Q1: transistor g16(E) g17(C) g18(B) 2SC1815
  BAT:
    type: device
    at: top
    label: 電池 1.5V (単 3)
    pins: ["+", "-"]
  AD:
    type: device
    at: bottom
    label: Analog Discovery (Scope)
    pins: [1+, 1-]
wires:
  - BAT.+ -- +t2 red
  - BAT.- -- -t3 black
  - +t5 -- a5 red
  - +t11 -- a11 red
  - e7 -- f7 orange
  - i7 -- i17 orange
  - e18 -- f18 green
  - j3 -- -b3 black
  - j16 -- -b16 black
  - -t29 -- -b29 black
  - AD.1+ -- j17 orange
  - AD.1- -- -b20 black
```

</details>

- T1 は、同じ磁芯にエナメル線 2 本を一緒に (バイファイラで) 10 回ずつ巻いた
  自作トランス。FT37-43 のような、フェライトのドーナツ形の磁芯 (トロイダルコア) が定番。
  線の端の被膜を紙やすりではがしてから、上のブロックの c 行に挿す
- A1 (5 列) と B2 (11 列) は、上の + レールから赤の線で電池の + へつなぐ
- A2 (7 列) はオレンジの線で下のブロックの 7 列へ渡し、i7 からの線で Q1 のコレクタ (17 列) へつなぐ
- B1 (9 列) は Rb (9→18 列) を通り、緑の線で下のブロックのベース (18 列) へつなぐ。エミッタ (16 列) は下の − レールへ
- Analog Discovery の 1+ (橙) は Q1 のコレクタの 17 列 (`j17`)、1− (黒) は下の − レール (`-b20`) へ。
  電源は、この題の主役の単 3 電池 1 本 (電流は平均で約 50 mA、SPICE。山は約 90 mA)。AD3 の Supplies は使わず Scope だけにする
- Q1 (2SC1815) は、平らな面を手前 (j 行側) にして見ると左から E・C・B。そのまま g 行の 16・17・18 列に挿す
- LED はアノードを 7 列 (コレクタと同じつながり)、カソードを 3 列に挿し、3 列を下の − レールへつなぐ。
  これで LED が C-E 間 (エミッタも GND) に並列に入る。上下の − レールは 29 列でつなぐ

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| T1 | トランス (フェライトトロイダルコアに 2 本の線を 10 回ずつバイファイラ巻き) | 1:1 |
| Q1 | NPN トランジスタ | 2SC1815 |
| Rb | 抵抗 (ベース電流の制限) | 2.2 kΩ |
| D1 | 白色 LED (5 mm) | V<sub>F</sub> ≈ 3.0〜3.2 V |
| — | 計器 | Analog Discovery 3 の Scope (1+ = Q1 のコレクタ、1− = GND) |
| — | 電源 | 単 3 電池 1 本、1.5 V。使いかけの電池でもよい。「乾電池 1 本からでも LED を光らせる」のが主題なので、既定の 5 V は使わない |

## 計器の設定

波形は Analog Discovery 3 (AD3) のオシロ (Scope) で、1+ を Q1 のコレクタ (図2 の 17 列。LED のアノードの 7 列でも同じ)、1− を GND に当てて見る。
周波数が約 200 kHz で、AD3 のオシロの範囲 (10 MHz 以下) に入る。
電池からの電流は、テスターの電流 (mA) レンジを、電池の + と + レールの間に直列に入れて測る。

コレクタの波形を図3 に示す。Q1 が ON の間は 0 V 近くに落ち、OFF の瞬間に LED を光らせるフライバックの電圧まで跳ね上がる。
図3 は SPICE (下の「LTspice での確かめ」の条件、Rb = 2.2 kΩ) の読み値 (周期約 5.0 µs (マイクロ秒) = 約 200 kHz、LED が点く 2 V 超の時間が約 1/3、山 約 3.5 V) に合わせて、
方形波で近似した形である。実物の谷は 0 V から 0.8 V まで斜めに持ち上がり、山は LED の電圧に向けて下がるので、
平均 (SPICE で約 1.49 V。コイルの直流の電圧は 0 なので、電池の 1.5 V に等しい) は方形波の 1.15 V より高い。
実物の周波数はコアと巻数で変わるので、時間軸 (5 µs/div) は測った周期に合わせて直す。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/05-power-supplies/scope/05-joule-thief.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 Q1 のコレクタ (SPICE をもとにした近似の形)
time: 5us/div
trigger: ch1 rising 1.8V
ch1: {wave: pulse 199kHz 1.73V offset 1.73V duty 33%, range: 1V/div, position: -2div}
measure: [vmax, vmin, freq, duty]
```

</details>

| 設定 | 値 |
| --- | --- |
| Scope CH1 (Q1 のコレクタ、17 列) | DC、1 V/div。0 V の線を画面の中央から 2 目盛下げる (WaveForms の Offset は −2 V) |
| Time | 5 µs/div (200 kHz なら 10 周期。測った周期に合わせて直す) |
| Trigger | CH1、立ち上がり、1.8 V |

## 見るべき値

Joule thief の発振は磁芯の性質 (どこまで磁気をためられるか) に左右されるので、周波数や電流は計算だけでは決まらず、
測って確かめるのが基本になる。表は代表的な値の目安。

| 測る所 | 目安の値 | 分かること |
| --- | --- | --- |
| 発振周波数 | 約 200 kHz (SPICE)。実物は数十〜数百 kHz (コアと巻数で変わる) | Q1 が ON → OFF → ON を 1 秒に何回くり返すか |
| 電池からの平均電流 | 約 47 mA (SPICE、1.5 V) | 電池の電力 1.5 V × 47 mA = 71 mW のうち、約 45 mW (LED の平均電流 約 14 mA、電圧 約 3.3 V) が LED に届く。残りは Q1 と巻線で熱になる |
| Q1 のコレクタ電流の山 | 約 90 mA (SPICE) | 2SC1815 の最大定格 150 mA の内側。Q1 の平均の損失は約 24 mW で 400 mW に遠い |
| LED にかかる電圧 (コレクタの波形の山) | 約 3.5 V (SPICE) | フライバックで電池電圧より高く持ち上がっている証拠。2SC1815 の V<sub>CEO</sub> 50 V に遠い |
| 電池電圧が 0.8 V まで下がった場合 | 発振は続き、LED の平均電流は約 2.6 mA (SPICE。周波数は約 340 kHz に上がる) | 「使い切った電池」から電気を絞り出す、という触れ込みの理由 |

2SC1815 で足りる理由: 周波数は数百 kHz で、2SC1815 の f<sub>T</sub> (最小 80 MHz) の 1/3 = 27 MHz (この教科書の
スイッチの上限) よりずっと低い。電流の山 (約 90 mA)・電圧の山 (約 3.5 V)・損失 (約 24 mW) も、
最大定格 (150 mA・50 V・400 mW) の内側に入る。

### なぜ発振するのか

Q1 が ON のとき A 巻線に電流が増え続け、磁芯にエネルギーを
蓄える。電流の増え方が頭打ちになると B 巻線の帰還電圧が消え、Q1 が
OFF に切り替わる。頭打ちになるのは、磁芯が飽和したときか、コレクタ電流がベース電流 × 電流増幅率に届いて
Q1 がそれ以上流せなくなったときで、上の SPICE (飽和なし) では後者で切り替わっている。OFF の瞬間、A 巻線は電流を流し続けようとして電圧を
跳ね上げ (フライバック)、その高い電圧が LED を光らせる。OFF の間に磁芯の
エネルギーを使い切ると、また Rb 経由でベース電流が流れて ON に戻る。

## LTspice での確かめ

表の「目安の値」の数は、LTspice で確かめた値。巻線は FT37-43 (A<sub>L</sub> = 350 nH/回²) に 10 回で
L = 350 nH × 10² = 35 µH、結合係数 0.98 とし、2SC1815 は電流増幅率 250 (小電流)・約 130 (100 mA 前後) になる近似のモデル (9 章の `sim/agc.cir` と同じ)、
白色 LED は 10 mA で約 3 V になるダイオードのモデルにした。磁芯の飽和は入れていないので、実物とは数十 % ずれうる
(デッキは `sim/05-joule-thief.cir`。電流増幅率の仮定を変えると、周波数は 200〜250 kHz、電池の電流は 37〜47 mA の範囲で動く)。

## 出典

自作。[Talking Electronics の Joule Thief 系の回路](https://www.talkingelectronics.com/projects/LEDTorchCircuits/LEDTorchCircuits-P1.html) (バイファイラトランス +
Tr 1 石) を参考に構成した。
参考: [Joule thief (Wikipedia)](https://en.wikipedia.org/wiki/Joule_thief)
