---
book: circuits
chapter: 9
id: 9-5
title: 1 石レフレックスラジオ
tier: 100
source: 自作
board: BB
era: 古
reviewed: 2026-12-06
---

# 9-5 1 石レフレックスラジオ

9-3 の 1 石ラジオは、トランジスタで**高周波を増幅してから**検波するだけだった。
**レフレックス**は、検波した後の**音声をもう一度同じトランジスタのベースへ
戻して**、同じ 1 石で 2 回目の増幅 (今度は低周波) をさせる方式。石を増やさずに
利得を稼げる、昔のラジオの工夫。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/circuit/05-reflex-radio.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 検波した音声をベースへ戻す1石レフレックス
parts:
  ANT: antenna 1,7
  L1: inductor 2,7 2,9 250u
  GL: ground 2,9
  VC1: capacitor-var 4,7 4,9 l=$\mathrm{VC}_1$
  GVC: ground 4,9
  C1: capacitor 6,7 7,7 22p
  Q1: npn 10,7
  VCC: vcc 10,1 5V
  Rc: resistor 10,1 10,3 1.5k
  Rb: resistor 10,6 8,6 180k
  GE: ground 10,8
  D1: diode 11,5 13,5 1N60
  C3: capacitor 14,5 14,7 0.001u
  GC3: ground 14,7
  R3: resistor 16,5 16,7 100k
  GR3: ground 16,7
  Cf: capacitor 18,9 16,9 0.1u
  Rf: resistor 15,9 11,9 470k
  L2: inductor 11,3 13,3 1m
  C5: capacitor 13,3 15,3 0.1u
  EAR: earphone 23,3 23,5 l=$\mathrm{EAR}$
  C6: capacitor 20,3 20,5 0.001u
  GC6: ground 20,5
wires:
  - 1,7 -- 6,7
  - 7,7 -- 8,7
  - 8,7 -- Q1.B
  - 8,6 -- 8,7
  - Q1.C -- 10,6
  - 10,6 -- 10,5
  - 10,5 -- 10,3
  - 10,3 -- 11,3
  - 10,5 -- 11,5
  - Q1.E -- 10,8
  - 13,5 -- 18,5
  - 18,5 -- 18,9
  - 16,9 -- 15,9
  - 11,9 -- 7.5,9
  - 7.5,9 -- 7.5,7
  - 15,3 -- 21,3
  - 21,3 -- 23,3
  - 23,5 -- 22,5
  - 22,5 -- 20,5
```

</details>

- **前段は 9-3 と同じ**: L1・VC1 のタンクで選局し、小さな結合コンデンサ C1 (22 pF) で Q1 のベースへ渡す。
  ベースの入力抵抗は約 1.2 kΩ (キロオーム) と低く (r<sub>π</sub> (π はパイ) ≈ 2.9 kΩ と、Rb が利得ぶん小さく見える 180 kΩ / 86 ≈ 2.1 kΩ の並列)、
  C1 を 0.01 µF (マイクロファラド) にすると同調回路の Q は 1 ほどに落ちて局が分かれない。
  22 pF なら、ベースへ届く電圧は約 1/11 になる代わりに、負荷を付けた Q は約 55 (帯域 約 18 kHz。L1 の無負荷の Q を 100 と仮定) 残る。
  計算は 01-circuits/09-rf/03-one-transistor-radio.md (9-3)
- **バイアス**も 9-3 と同じコレクタ帰還で、Rb だけ 180 kΩ に下げてある
  (hFE = 200 と仮定して Ic = (5 V − 0.6 V) / (180 kΩ/200 + 1.5 kΩ) = 4.4 V / 2.4 kΩ ≈ 1.8 mA、
  Vc = 5 V − 1.8 mA × 1.5 kΩ ≈ 2.3 V)
- **検波も 9-3 と同じ**: D1 がコレクタから検波し、C3 が高周波を GND へ落とし、R3 が検波の負荷になる
- **ここからがレフレックス**: 検波した音声 (D1 のカソード側) を
  **Cf (0.1 µF) と Rf (470 kΩ) を通してもう一度 Q1 のベースへ戻す**。Cf は直流を切る。
  高周波は C3 が落としてあるので、戻るのはほぼ音声だけ。ベースには「タンクからの高周波」と「戻ってきた音声」が
  **重なって**乗る
- コレクタには**増幅された高周波 (もう使わない) と増幅された音声の両方**が出る。L2 が
  高周波を止め、C5 が直流を切り、C6 が残った高周波を GND へ逃がすと、
  **2 回増幅された音声**だけが EAR に届く
- **EAR** は 9-2 と同じクリスタルイヤホン (容量 約 15 nF、1 kHz で約 10.6 kΩ)。ダイナミック型のイヤホンでは鳴らない
- 音声では、C5 とイヤホン + C6 (合わせて約 16 nF) が直列の分圧になり、
  イヤホンに届くのはコレクタの音声の約 0.86 倍 (約 −1.3 dB)。Rc から見た
  高域のカットオフは約 7.7 kHz で、声の帯域 (〜3 kHz) は落ちない
- **L2 は高周波のせき止め (RFC)**: EAR と C6 の約 16 nF は 1 MHz で約 10 Ω しかなく、コレクタから直につなぐと
  高周波が GND へ抜けて、利得が 1 を下回る。
  L2 は 1 MHz で約 6.3 kΩ (531 kHz でも約 3.3 kΩ) あるので、高周波の負荷は
  Rc と並べて約 1.2 kΩ に戻り、利得は約 85 倍になる (g<sub>m</sub> ≈ 70 mS。D1 と Rb の負荷を除いた上限の計算値で、
  実効は下の「LTspice での確かめ」の 45〜81 倍)。1 kHz の音声には約 6 Ω で、ほぼそのまま通る
- Rf (470 kΩ) は帰還の量を絞る。小さすぎると高周波も回り込んで発振しやすく、大きすぎると音声が戻らず効果が薄れる

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/breadboard/05-reflex-radio.svg)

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
    pins: [W1, V+, GND, 2-, 2+, 1-, 1+]
  EAR:
    type: device
    at: bottom
    label: クリスタルイヤホン
    pins: [A, B]
  L1a: inductor/axial b8 b4 220u
  L1b: inductor/axial e4 i4 33u cap=left
  C1: capacitor/ceramic d8 d14 22p
  RS: resistor e8 i8 100k cap=left
  Q1: transistor j14(B) j15(C) j16(E) 2SC1815 cap=left
  Rf: resistor b14 b19 470k
  Rc: resistor d18 d15 1.5k
  D1: diode a18(A) a24(K) 1N60
  Cf: capacitor/ceramic c19 c24 0.1u
  C3: capacitor/ceramic b24 b28 0.001u
  R3: resistor d24 d28 100k
  Rb: resistor h14 h18 180k cap=left
  L2: inductor/axial i18 i21 1m
  C5: capacitor/ceramic f21 f24 0.1u
  C6: capacitor/ceramic h24 h28 0.001u
wires:
  - ANT.1 -- a10 yellow
  - AD.W1 -- j8 orange
  - AD.2+ -- j18 blue
  - i24 -- AD.1+ blue [h-10]
  - AD.V+ -- +b10 red
  - AD.GND -- -b12 black
  - AD.1- -- -b20 black
  - AD.2- -- -b13 black
  - +t29 -- +b29 red
  - c8 -- c10 yellow
  - VC1.A -- a8 yellow
  - VC1.E -- -t6 black
  - j4 -- -b4 black
  - e14 -- f14 orange
  - e18 -- f18 blue
  - +t15 -- a15 red
  - a28 -- -t28 black
  - g15 -- g18 blue
  - f16 -- f17 black
  - j17 -- -b17 black
  - EAR.A -- j24 green
  - EAR.B -- -b29 black
  - j28 -- -b28 black
  - -t30 -- -b30 black
```

</details>

- AD3 は下に置き、V+ (Supplies の 5 V) を下の赤レール (10 列)、
  GND を下の青レール (12 列) へ入れる。29 列で上下の + レールを、30 列で上下の − レールを渡している
- 前段は 9-3 と同じく、8 列に VC1・L1a・C1 をまとめる。アンテナは 10 列 (`a10`) に入れ、c 行の黄色の短い線で 8 列へ
- L1a は b 行の 8 列から左の 4 列へ。
  L1b は 4 列で溝をまたいで縦に挿し (`e4` と `i4`)、`j4` から下の − レールへ。上の 4 列にはほかに何も挿さない
- Q1 は 9-3 と同じ向き (平らな面を上のブロック側、左から B・C・E) で、j 行の 14〜16 列に挿す
- ベース (14 列) は e–f の短い線で上のブロックへも出す。コレクタ (15 列) は g 行の青い線で 18 列へ渡し、
  18 列から e–f の線で上のブロックへ出す。エミッタ (16 列) は f 行の短い線で 17 列へ渡し、17 列から下の − レールへ
- レフレックスの帰還は D1 のカソード (24 列) → Cf → 19 列 → Rf → ベース (14 列)。
  コレクタ (i18) から L2 で 21 列へ、C5 で EAR の A 端子 (下の 24 列) へ
- 試験では 9-3 と同じく、AD3 の W1 を RS (100 kΩ) 経由で同調回路の 8 列へ入れ、ANT の線を外す。放送を聞くときは RS を抜く。
  RS は溝をまたいで縦に挿し (`e8` と `i8`)、W1 は下の 8 列 (`j8`) へ入れる。1+ はイヤホンの A 端子 (`i24`)、
  2+ はコレクタの 18 列 (`j18`)、1−・2− は下の − レール (20・13 列) へ入れる

## 計器の設定

計器は Analog Discovery 3。搬送波 1 MHz は Scope の範囲 (10 MHz 以下)、消費電流 約 1.8 mA は
電源の目安 (200 mA) 内。VC1 は、CH2 (コレクタ) の帯がいちばん太くなる所へ回す
(計算では約 81 pF。C1 からの約 20 pF と合わせて f<sub>0</sub> ≈ 1.00 MHz。配線の容量の分だけ、実際はもう少し絞る)。

| 項目 | 値 |
| --- | --- |
| Supplies | V+ = 5 V、出力 ON |
| Wavegen W1 | 搬送波 Sine 1 MHz、振幅 200 mV<sub>p</sub>、Modulation: AM、変調波 Sine 1 kHz、変調度 50 % |
| Scope CH1 (1+ = イヤホンの A 端子) | Coupling DC、50 mV/div (振れは 1.8 目盛。細かくすると CH2 と重なる)、Offset +100 mV (0 V を画面の中央より 2 目盛上へ) |
| Scope CH2 (2+ = コレクタ) | Coupling DC、500 mV/div、Offset −3.2 V (直流の 2.2 V を画面の中央より 2 目盛下へ) |
| Scope 時間軸・トリガ | 200 µs/div、CH1 の立ち上がり |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/scope/05-reflex-radio.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 AM 信号の試験 — イヤホン (CH1) に 1 kHz、コレクタ (CH2) には搬送波と音声が重なる
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: = 0.0447V * sin(2 * pi * 1kHz * t), range: 50mV/div, position: 2div}
ch2: {wave: = 2.20V + 0.052V * sin(2 * pi * 1kHz * t) + 0.58V * (1 - 0.52 * sin(2 * pi * 1kHz * t)) * sin(2 * pi * 1MHz * t), range: 500mV/div, position: -6.4div}
measure: [vpp, avg, freq]
cursors: [250us, 750us]
```

</details>

- 図3 は下の「LTspice での確かめ」の結果をもとにした見込みの画面で、実測ではない
- CH1 (イヤホン) は 1 kHz、約 0.09 Vpp (LTspice で 89 mVpp)。C5 で直流を切った後なので 0 V を中心に振れる。
  Cf を外すと 1 kHz は約 2.5 mVpp まで小さくなり (約 31 dB)、50 mV/div ではほぼ平らに見える。帰還の効果を目で比べられる
- CH2 (コレクタ) は直流 約 2.2 V (計算の 2.3 V に近い) に 1 MHz の搬送波が乗り、振幅は 1 kHz で約 0.28〜0.88 V<sub>p</sub> と太り細りする。
  戻した音声の分 (約 0.1 Vpp) だけ、帯の中心も 1 kHz で揺れる。LTspice ではコレクタの山と谷は 1.25〜2.94 V。
  このとき同調回路は最大 約 0.15 V<sub>p</sub>、ベースは最大 約 11 mV<sub>p</sub>
- **CH2 の帯がいちばん太い所で、CH1 は谷になる。** 検波した音声は帯が太いほど高いが、ベースへ戻すと Q1 が反転して増幅するため
- **同調を確かめる**: W1 の Modulation を切って周波数を上下へ動かすと、CH2 の振幅が山の 0.71 倍になる 2 点は
  約 984 kHz と約 1018 kHz (幅 約 34 kHz、Q ≈ 29。小さい信号の計算)。試験では RS (100 kΩ) も負荷になるので、受信のとき (Q ≈ 55) より山がゆるい

## 同調回路だけを VNA で見る (補足)

L1 と VC1 だけを回路から外して LiteVNA64 で見る手順と画面は、
01-circuits/09-rf/02-crystal-radio.md (9-2) の「同調回路だけを VNA で見る」。

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| L1 (図2 の L1a・L1b) | インダクタ (アキシャル) 2 本 | 250 µH (L1a 220 µH と L1b 33 µH の直列。9-2) |
| VC1 | ポリバリコン | 20〜260 pF |
| C1 | セラミックコンデンサ | 22 pF |
| Rb | 抵抗 | 180 kΩ |
| Rc | 抵抗 | 1.5 kΩ |
| Q1 | NPN トランジスタ | 2SC1815 |
| D1 | ゲルマニウムダイオード | 1N60 |
| C3・C6 | セラミックコンデンサ 2 個 | 1 nF |
| R3 | 抵抗 | 100 kΩ |
| Cf・C5 | セラミックコンデンサ 2 個 | 0.1 µF |
| Rf | 抵抗 | 470 kΩ |
| L2 | インダクタ (アキシャル) | 1 mH |
| EAR | クリスタルイヤホン | 容量 約 15 nF |
| RS | 抵抗 (試験用) | 100 kΩ |
| — | 電源・試験用の信号源・オシロ | Analog Discovery 3 (V+ = 5 V、W1、Scope の 1・2) |

## 見るべき値

聞いて比べる目安。先にテスターで、Q1 のコレクタの電圧が計算値の約 2.3 V の近くにあることを確かめる。

| 確かめること | 期待する値 |
| --- | --- |
| 局を受信し、Cf を外す (帰還を切る) | **音が小さくなる** (レフレックスの効果が消える。LTspice の試験信号で約 31 dB) |
| VC1 を回して局を選ぶ | 局ごとに分かれて聞こえる (負荷を付けた Q ≈ 55、帯域 約 18 kHz の計算。アンテナ線の負荷は数えていない) |
| Rf を 100 kΩ に下げる | 音が大きくなるが、局によっては「ボー」という発振音が混ざることがある (帰還が強すぎる目安) |

## LTspice での確かめ

`sim/05-reflex-radio.cir` で、図1 の回路全体に AM 試験信号 (計器の設定の表のとおり。RS 100 kΩ 越し、VC1 81 pF) を入れ、
過渡解析 (最後の 6 ms を読む) でイヤホン (EAR + C6) の 1 kHz の成分を読んだ。同調の幅は `sim/05-reflex-radio-ac.cir` の AC 解析。
L1 の損失は並列の 158 kΩ (無負荷の Q = 100)、Q1 は 2SC1815 の代用モデル (`sim/agc.cir` と同じ。BF だけ 200)、
1N60 は IS = 0.2 µA・RS = 25 Ω。どれも目安から作った仮定で、実測の値ではない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| コレクタの直流 | 約 2.3 V | 2.20〜2.26 V (信号の有無で動く) | 合う (1 割以内) |
| コレクタ電流 | 約 1.8 mA | 1.8〜1.9 mA | 合う |
| 試験 (RS 100 kΩ) の同調の幅 | 984〜1018 kHz (Q ≈ 29) | 山 1.001 MHz、984.1〜1018.1 kHz | 合う |
| 受信のとき (RS を外し、電流で駆動) | 幅 約 18 kHz (Q ≈ 55) | 991.9〜1010 kHz。L1 の Q が 50 なら Q ≈ 35 | 合う |
| C1 を 0.01 µF にしたとき (VC1 100 pF、RS 1 kΩ) | Q は 1 ほど | 0.6〜1.4 MHz に、−3 dB の幅を読める山が出ない | 合う (選局できない) |
| Cf を外したときのイヤホンの 1 kHz | 音が小さくなる (約 31 dB) | 帰還あり 89 mVpp、Cf を外すと 2.5 mVpp | 合う |
| Rf を 100 kΩ に下げる | 音が大きくなる。局によっては発振音 | 0.25 Vpp (約 2.8 倍)。この信号では持続する発振は出なかった | 大きくなる向きは合う。発振は信号と配線次第で、ここでは確かめられない |
| 高周波の利得 (無変調、ベースの振幅を変えて) | 約 85 倍 (D1 と Rb の負荷を除いた計算値) | ベース 0.5 mV で 45 倍、1.3 mV で 57 倍、3.9 mV で 75 倍、7.1 mV で 81 倍 | 85 倍は上限。D1 と C3 が負荷に並ぶ実効は、弱い信号ほど小さい |

</details>

図3 の振幅は L1 の損失の仮定で動く (L1 の Q が 50 なら、イヤホンの 1 kHz は約 67 mVpp)。
分圧の 0.86 倍、L2 の 6.3 kΩ、カットオフ 約 7.7 kHz は式の計算。放送の聞こえ方は対象外。

## 出典

自作。
クリスタルイヤホンの容量は、9-2 と同じく市販品の仕様 ([共立電子産業 CH905](https://eleshop.jp/shop/g/gE7P361/)) と
実測の例 ([セラミックイヤホンの特性](https://www.crystal-set.com/report/s100.htm)) による。
