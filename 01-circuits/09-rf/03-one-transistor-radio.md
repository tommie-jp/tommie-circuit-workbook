---
book: circuits
chapter: 9
id: 9-3
title: 1 石ラジオ — トランジスタの高周波増幅とダイオード検波
tier: 50
source: 自作
board: BB
reviewed: 2026-12-06
era: 古
---

# 9-3 1 石ラジオ — トランジスタの高周波増幅とダイオード検波

ゲルマラジオ (9-2) の同調タンクはそのままに、**検波の前にトランジスタ 1 石で高周波を
増幅**する。検波はダイオード D1 が受け持ち、D1 には直流のバイアス電流をあらかじめ流しておく。
この 2 つで、弱い電波でも音が大きくなる。電池が要る代わりに、アンテナが短くても聞こえる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/circuit/03-one-transistor-radio.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 1石ラジオ
parts:
  ANT: antenna 1,5
  L1: inductor 2,5 2,7 250u
  GL: ground 2,7
  VC1: capacitor-var 4,5 4,7 l=$\mathrm{VC}_1$
  GVC: ground 4,7
  C1: capacitor 6,5 7,5 22p
  Q1: npn 10,5
  VCC: vcc 10,1 5V
  Rc: resistor 10,3 10,1 1.5k
  Rb: resistor 10,4 8,4 220k
  GE: ground 10,6
  D1: diode 11,3 13,3 1N60
  C3: capacitor 14,3 14,5 0.001u
  GC3: ground 14,5
  R3: resistor 16,3 16,5 100k
  GR3: ground 16,5
  EAR: earphone 19,3 19,5 l=$\mathrm{EAR}$
  GEAR: ground 19,5
wires:
  - 1,5 -- 6,5
  - 7,5 -- 8,5
  - 8,5 -- Q1.B
  - 8,4 -- 8,5
  - Q1.C -- 10,4
  - 10,4 -- 10,3
  - Q1.E -- 10,6
  - 10,3 -- 11,3
  - 13,3 -- 17,3
  - 17,3 -- 19,3
```

</details>

- **タンク → C1 → ベース**: L1・VC1 の並列タンクで選んだ電波を、小さな結合コンデンサ
  C1 (22 pF) で Q1 のベースへ渡す
- **コレクタ帰還バイアス**: Rb (220 kΩ (キロオーム)) がコレクタからベースへ戻る。hFE が
  100〜300 に散っても動作点が安定する (2-8 と同じ考え方)
- **検波**: D1 は Q1 のコレクタに直結。Rc → コレクタ → D1 → R3 → GND の道が
  常に電流を流すので、D1 は立ち上がりの所に乗り、弱い電波でも検波が始まる
- C3 が残った高周波を GND へ落とす。R3 は検波の負荷で、D1 のバイアス電流の道も兼ねる。
  EAR (クリスタルイヤホン。直流を通さない。9-2) は R3 と並列につなぐ
- **C1 を小さくする理由 (同調回路の Q)**: Q1 のベース側の入力抵抗は約 1.6 kΩ しかない
  (r<sub>π</sub> (π はパイ) = hFE / g<sub>m</sub> ≈ 3 kΩ と、Rb が利得 (約 60 倍) ぶん小さく見える 220 kΩ / 61 ≈ 3.6 kΩ の並列)。
  1 MHz の L1 のリアクタンス (2π × 1 MHz × 250 µH (マイクロヘンリー) ≈ 1.57 kΩ) と同じくらいで、
  大きな C1 (0.01 µF など) で直に付けると同調回路の Q は 1 ほどに落ち、局が分かれない
- C1 = 22 pF のリアクタンスは 1 MHz で約 7.2 kΩ。ベース側は入力抵抗と入力容量 (代用モデルで約 200 pF) の並列で
  約 0.7 kΩ なので、ベースに届くのは同調回路の電圧の**約 1/11**。その代わり、同調回路から見たベース側は
  並列の約 190 kΩ と軽い。L1 の損失を並列の 158 kΩ (無負荷の Q = 100 の仮定) とすると合わせて約 86 kΩ で、
  **負荷を付けた Q は 86 kΩ / 1.57 kΩ ≈ 55** (帯域 約 18 kHz)。アンテナ線の負荷でさらに下がる
- 同じアンテナ電流で比べたコレクタの振幅は、Q が高いぶん C1 = 0.01 µF のときの約 4 倍になる (LTspice)
- C1 は同調回路に約 20 pF の固定の容量として足される。同調の範囲は VC1 = 20〜260 pF で約 1.59 MHz〜600 kHz

**動作点の計算値** (V<sub>CC</sub> = 5 V、hFE = 200、V<sub>BE</sub> = 0.6 V と仮定):

- I<sub>C</sub> = (V<sub>CC</sub> − V<sub>BE</sub>) / (R<sub>b</sub>/hFE + R<sub>c</sub>)
  = (5 V − 0.6 V) / (220 kΩ/200 + 1.5 kΩ) = 4.4 V / 2.6 kΩ ≈ 1.7 mA
- V<sub>C</sub> = 5 V − 1.7 mA × 1.5 kΩ ≈ 2.5 V。電源のほぼ半分で、信号が上下どちらにも振れる
- 電圧利得 = g<sub>m</sub> × R<sub>c</sub>。g<sub>m</sub> = I<sub>C</sub> / 26 mV (2-3 で見た) なので、
  1.7 mA / 26 mV × 1.5 kΩ ≈ 98 倍 (20 log 98 ≈ 40 dB)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/breadboard/03-one-transistor-radio.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードに組む
board: half
parts:
  VC1:
    type: device
    at: top
    label: ポリバリコン 260pF
    pins: [E, A]
  ANT:
    type: device
    at: top
    label: アンテナ
    pins: ["1"]
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [W1, V+, 1-, 2-, GND, 2+, 1+]
  EAR:
    type: device
    at: bottom
    label: クリスタルイヤホン
    pins: [A, B]
  L1a: inductor/axial b12 b8 220u
  L1b: inductor/axial e8 i8 33u cap=left
  C1: capacitor/ceramic d12 d18 22p
  RS: resistor e12 i12 100k cap=left
  Rb: resistor b18 b22 220k
  Rc: resistor c22 c26 1.5k
  Q1: transistor h18(B) h19(C) h20(E) 2SC1815
  D1: diode e22(A) f22(K) 1N60 cap=left
  C3: capacitor/ceramic f24 f28 0.001u
  R3: resistor i24 i28 100k
wires:
  - VC1.E -- -t10 black
  - VC1.A -- a12 yellow
  - ANT.1 -- a14 yellow
  - c12 -- c14 yellow
  - AD.W1 -- j12 orange
  - AD.2+ -- j19 blue
  - AD.1+ -- j22 blue
  - AD.V+ -- +b14 red
  - AD.1- -- -b15 black
  - AD.2- -- -b16 black
  - AD.GND -- -b18 black
  - +t30 -- +b30 red
  - j8 -- -b8 black
  - e18 -- f18 orange
  - f19 -- e19 blue
  - a19 -- a22 blue
  - +t26 -- a26 red
  - j20 -- -b20 black
  - g22 -- g24 green
  - j28 -- -b28 black
  - EAR.A -- j24 green
  - EAR.B -- -b29 black
  - -t30 -- -b30 black
```

</details>

- AD3 の V+ (Supplies の 5 V) を下の赤レール (14 列)、GND を下の青レール (18 列) へ入れる。
  30 列で上下の + どうし、− どうしを渡している
- 12 列に VC1・L1a・C1 をまとめる。アンテナは `a14` に入れ、c 行の黄色の短い線で 12 列へ
- L1 は、9-2 と同じく L1a (220 µH) と L1b (33 µH) の直列。L1a は b 行の 12 列から左の 8 列へ。
  L1b は 8 列で溝をまたいで縦に挿し (`e8` と `i8`)、`j8` から下の − レールへ
- Q1 は下のブロックの h 行の 18〜20 列 (B・C・E) に挿す。
  2SC1815 は、平らな面を上のブロック側へ向けて挿すと左から B・C・E になる。エミッタ (20 列) は下の − レールへ
- ベース (18 列) は e–f の短い線で上の 18 列へ出し、C1 と Rb の左リードをそこに挿す。
  コレクタ (19 列) も e–f の線で上の 19 列へ出し、a 行の青い線で 22 列へ渡す
- Rc の右リード (26 列) は上の + レールへ。D1 は 22 列で溝をまたぎ、アノードが上 (コレクタ)、
  カソードが下 (検波出力)。下の 22 列は g 行の緑の短い線で 24 列へ渡し、24 列に C3・R3 の左リードと EAR の A 端子 (`j24`) を挿す。
  C3・R3 の右リード (28 列) は `j28` から、EAR の B 端子はじかに、下の − レールへ
- 試験では、放送の代わりに AD3 の W1 を RS (100 kΩ) 経由で 12 列へ入れ、ANT の線を外す。
  RS が大きいのは、出力抵抗がほぼ 0 Ω の W1 で同調回路の Q を落とさないため。
  RS は溝をまたいで縦に挿し (`e12` と `i12`)、W1 は `j12` へ入れる
- 1+ は検波出力 (`j22`)、2+ は Q1 のコレクタ (`j19`)、1−・2− は下の − レール (15・16 列) へ入れる

## 計器の設定

計器は Analog Discovery 3。搬送波 1 MHz は Scope の範囲 (10 MHz 以下)、消費電流 約 1.7 mA は
Supplies の目安 (200 mA) 内。VC1 は、CH2 (コレクタ) の帯がいちばん太くなる所へ回す
(計算では約 81 pF。C1 からの約 20 pF と合わせて f<sub>0</sub> ≈ 1.00 MHz。配線の容量の分だけ、実際はもう少し絞る)。

| 項目 | 値 |
| --- | --- |
| Supplies | V+ = 5 V、出力 ON |
| Wavegen W1 | 搬送波 Sine 1 MHz、振幅 200 mV<sub>p</sub>、Modulation: AM、変調波 Sine 1 kHz、変調度 50 % |
| Scope CH1 (1+ = 検波出力) | Coupling DC、200 mV/div、Offset −2.4 V (2.8 V の高さを画面の中央より 2 目盛上へ) |
| Scope CH2 (2+ = コレクタ) | Coupling DC、500 mV/div、Offset −3.5 V (2.5 V の高さを画面の中央より 2 目盛下へ) |
| Scope 時間軸・トリガ | 200 µs/div、CH1 の立ち上がり |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/scope/03-one-transistor-radio.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 AM 信号の試験 — コレクタ (CH2) は増幅され、検波出力 (CH1) は 1 kHz
time: 200us/div
trigger: ch1 rising 2.80V
ch1: {wave: = 2.80V + 0.243V * sin(2 * pi * 1kHz * t), range: 200mV/div, position: -12div}
ch2: {wave: = 2.46V + 0.55V * (1 + 0.5 * sin(2 * pi * 1kHz * t)) * sin(2 * pi * 1MHz * t), range: 500mV/div, position: -7div}
measure: [vpp, avg, freq]
cursors: [250us, 750us]
```

</details>

- 図3 は下の「LTspice での確かめ」の計算をもとにした画面で、実測ではない
- CH2 (コレクタ) は直流 約 2.46 V に 1 MHz の搬送波が乗り、振幅は 1 kHz で太り細りして最大 約 0.83 V<sub>p</sub>。
  このとき同調回路は約 0.14 V<sub>p</sub>、ベースは約 13 mV<sub>p</sub> で、実効の利得は約 66 倍。
  上の 98 倍より小さいのは、Rc に D1・C3・R3・イヤホンの負荷が付くため
- CH1 は平均 約 2.8 V、1 kHz の振れ 約 0.49 Vpp (2.55〜3.04 V)
- **同調を確かめる**: W1 の Modulation を切って周波数を上下へ動かし、CH2 の振幅が山の 0.71 倍になる 2 点を読む
  (値は「見るべき値」)。試験では RS も負荷になるので、受信のときより山がゆるい
- L1 と VC1 だけを回路から外して LiteVNA64 で見る手順と画面は、
  01-circuits/09-rf/02-crystal-radio.md (9-2) の「同調回路だけを VNA で見る」

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| L1 (図2 の L1a・L1b) | インダクタ (アキシャル) 2 本 | 250 µH (L1a 220 µH と L1b 33 µH の直列。9-2) |
| VC1 | ポリバリコン | 20〜260 pF |
| C1 | セラミックコンデンサ | 22 pF |
| Rb | 抵抗 | 220 kΩ |
| Rc | 抵抗 | 1.5 kΩ |
| Q1 | NPN トランジスタ | 2SC1815 |
| D1 | ゲルマニウムダイオード | 1N60 |
| C3 | セラミックコンデンサ | 1 nF |
| R3 | 抵抗 | 100 kΩ |
| EAR | クリスタルイヤホン | 容量 約 15 nF |
| RS | 抵抗 (試験用) | 100 kΩ |
| — | 電源・試験用の信号源・オシロ | Analog Discovery 3 (V+ = 5 V、W1、Scope の 1・2) |

## 見るべき値

計算値。

| 測る所 | 期待する値 |
| --- | --- |
| Q1 のコレクタ電圧 (テスターの DC 電圧、GND 基準) | 約 2.5 V |
| Q1 のコレクタ電流 (Rc の両端の電圧をテスターで測り ÷ 1.5 kΩ) | 約 1.7 mA |
| ベースからコレクタの電圧利得 (g<sub>m</sub>·R<sub>c</sub>) | 約 98 倍 (40 dB) が上限。負荷を入れた実効は LTspice で 39〜68 倍 (信号が弱いほど小さい) |
| 同調の幅 (変調を切り、CH2 が 0.71 倍になる 2 点) | 約 985 kHz と約 1019 kHz、幅 約 34 kHz (Q ≈ 29) |
| 受信のとき (RS を外す) の負荷を付けた Q | 約 55 (帯域 約 18 kHz)。アンテナ線の負荷は数えていない |

- 高周波を増幅してから検波するので、ゲルマラジオ (9-2) より弱い局まで聞こえる
- コレクタ帰還の効果は、Rb のコレクタ側のピンを +5 V へつなぎ替えて固定バイアスにすると分かる。ベース電流は
  (5 V − 0.6 V) ÷ 220 kΩ ≈ 20 µA に決まり、I<sub>C</sub> は hFE に比例する。
  hFE 100 なら 2 mA で Vc ≈ 2 V。hFE 200 なら 4 mA のはずが、Rc で 6 V は落とせないので
  Q1 が飽和し、Vc は 0 V 近くに張り付く

## LTspice での確かめ

`sim/03-one-transistor-radio.cir` で、図1 の回路全体 (RS 100 kΩ 越しの AM 信号、VC1 81 pF、EAR 15 nF) を
過渡解析で走らせ、最後の 4 ms を読んだ。同調の幅は `sim/03-one-transistor-radio-ac.cir` の AC 解析。
L1 の損失は並列の 158 kΩ (無負荷の Q = 100)、Q1 は 2SC1815 の代用モデル (`sim/agc.cir` と同じで BF だけ 200)、
1N60 は IS = 0.2 µA・RS = 25 Ω。どれも目安から作った仮定で、実測の値ではない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice (BF = 200) | 判定 |
| --- | --- | --- | --- |
| コレクタの直流・電流 | 約 2.5 V・約 1.7 mA | 2.46 V・1.69 mA | 合う |
| 同調回路・ベースの振幅 (最大) | 約 0.14 V<sub>p</sub>・約 13 mV<sub>p</sub> | 0.141 V<sub>p</sub>・12.6 mV<sub>p</sub> | 合う |
| コレクタの搬送波の振幅 (最大) | 約 0.83 V<sub>p</sub> (利得 約 66 倍) | 1.57〜3.22 V の振れ | 合う |
| 実効の利得 (無変調、ベースの振幅を変えて) | 39〜68 倍 | 0.5 mV で 39 倍、1.4 mV で 49 倍、4.1 mV で 64 倍、8 mV 以上で 68 倍 | 合う |
| 検波出力 (CH1) | 約 2.8 V、0.49 Vpp | 2.80 V、2.55〜3.04 V | 合う |
| 試験 (RS 100 kΩ) の同調の幅 | 985〜1019 kHz (Q ≈ 29) | 山 1.002 MHz、984.9〜1019.3 kHz | 合う |
| 受信のとき (RS を外し、電流で駆動) | 幅 約 18 kHz (Q ≈ 55)。L1 の Q が 50 なら Q ≈ 36 | 992.8〜1011 kHz。Q 50 では 987.8〜1016 kHz | 合う |
| C1 を 0.01 µF にしたとき (VC1 100 pF) | Q は 1 ほど | 山は約 600 kHz へ下がり、−3 dB の下の端は 0.5 MHz より下 | 合う (選局できない) |

</details>

図3 の振幅と同調の幅は、石の容量と L1 の損失の仮定で動くので目安として読む
(L1 の Q が 50 なら、図3 のコレクタの振幅は約 0.63 V<sub>p</sub>)。放送の受信は対象外。

## 出典

自作。
クリスタルイヤホンの容量は、9-2 と同じく市販品の仕様 ([共立電子産業 CH905](https://eleshop.jp/shop/g/gE7P361/)) と
実測の例 ([セラミックイヤホンの特性](https://www.crystal-set.com/report/s100.htm)) による。
