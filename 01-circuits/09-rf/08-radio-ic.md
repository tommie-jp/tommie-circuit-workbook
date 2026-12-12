---
book: circuits
chapter: 9
id: 9-8
title: ラジオ IC (LMF501T / TA7642)
tier: 100
source: 自作
board: BB
reviewed: 2026-12-06
---

# 9-8 ラジオ IC (LMF501T / TA7642)

高周波増幅・検波・AGC (自動利得調整) を 1 個の 3 ピン IC にまとめた、
「1 チップ AM ラジオ」の定番が TA7642 (東芝、ZN414/MK484 と同じ系列) と
LMF501T (三ツ美電機)。どちらも製造は終わっているが、互換品 (UTC 7642 など) が
ラジオ工作向けに通販や部品店で手に入る。
9-3 で石と部品で組んだ増幅と検波を、IC 1 個に置き換える。

> [!NOTE]
> ピンの並びと定格は、互換品 [UTC 7642 のデータシート](https://www.kyohritsu.com/eclib/PDF/7/7642.pdf) (TO-92) で確かめた。
> 東芝の TA7642 の原本は入手できなかった。LMF501T や ZN414 系は並びが違う品種があるので、
> 必ず入手した個体のデータシートでピンを確かめる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/circuit/08-radio-ic.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 TA7642 の応用回路 (電源 1.5 V)
parts:
  ANT: antenna 1,4
  VC1: capacitor-var 2,4 2,6 l=$\mathrm{VC}_1$
  GVC: ground 2,6
  L1: inductor 4,4 4,6 250u
  Cb: capacitor 4,6 4,8 0.01u
  GCb: ground 4,8
  IC1:
    type: ic3
    model: TA7642
    at: 9,3
    label: TA7642
    pins: [GND, IN, OUT]
  GIC1: ground 7,3
  Rfb: resistor 6,6 8,6 100k
  Rload: resistor 12,3 12,1 1k
  VCC: vcc 12,1 1.5V
  Csup: capacitor 13,1 15,1 10u
  GCsup: ground 15,1
  Cdet: capacitor 13.5,3 13.5,5 0.1u
  GCdet: ground 13.5,5
  Cout: capacitor 15,3 16,3 0.1u
  EAR: earphone 18,3 18,5 l=$\mathrm{EAR}$
  GEAR: ground 18,5
wires:
  - 1,4 -- 8,4
  - 8,4 -| IC1.2
  - IC1.1 -- 7,3
  - 4,6 -- 6,6
  - 8,6 -- 11,6
  - 11,6 -- 11,3
  - IC1.3 -- 11,3
  - 11,3 -- 15,3
  - 12,1 -- 13,1
  - 16,3 -- 18,3
notes:
  - text 8,2.7 small blue center: "PIN 1"
  - text 8.8,3.7 small blue right: "PIN 2"
  - text 10,2.7 small blue center: "PIN 3"
  - text 11.3,6.6 small blue left: "PIN 3 (OUT) は出力と電源の入口"
```

</details>

IC のまわりの定数は、データシートの応用回路 (APPLICATION CIRCUIT) と試験回路 (TEST CIRCUIT) に合わせた。

- **PIN 1 = GND、PIN 2 = 入力、PIN 3 = 出力であり電源の入口でもある** (データシートの TO-92 のピン割り当て G・I・O)
- **同調回路**: L1 (250 µH (マイクロヘンリー)) と VC1 (20〜260 pF) は 9-2 と同じ。上端を PIN 2 へ直結する。
  入力抵抗は 3 MΩ (メガオーム。typ) と高く、同調回路をほとんど乱さない
- **Rfb (100 kΩ) と Cb (0.01 µF)**: PIN 2 の直流バイアスは、PIN 3 から Rfb と L1 を通して与える。
  そのため L1 の下端は GND へ直結せず、Cb で高周波だけを GND へ落とす。**L1 を GND へ直結すると PIN 2 が 0 V になり、IC は働かない**
- **電源は 1.5 V**: 電源電圧 VCC は 1.2〜1.6 V (typ 1.3 V)、絶対最大定格は 6 V。5 V では動作の範囲を超えるので、
  この題は Supplies の V+ を 1.5 V にする (単 3 電池 1 本でもよい)
- **Rload (1 kΩ)**: データシートの RAGC。電源と PIN 3 の間に入り、検波した音声はこの抵抗の電圧降下として PIN 3 に出る。
  静止電流は 0.14〜0.30 mA (typ 0.20 mA) なので、PIN 3 の直流は 1.5 V − 0.20 mA × 1 kΩ ≈ 1.3 V
- **Cdet (0.1 µF。試験回路の値)** が PIN 3 に残る高周波を GND へ落とす。**Cout (0.1 µF)** で直流を切って EAR へ渡す。
  スピーカーを鳴らすには、この後に LM386 (12-6) のような低周波増幅を足す
- **EAR** は 9-2 と同じクリスタルイヤホン (容量 約 15 nF、1 kHz で 1/(2π (π はパイ) × 1 kHz × 15 nF) ≈ 10.6 kΩ)。
  8 Ω や 32 Ω のダイナミック型は、この IC の小さな出力では鳴らない
- PIN 3 から見た容量は Cdet と、Cout・EAR の直列 (約 13 nF) の合計 約 113 nF。Rload との高域のカットオフは
  1/(2π × 1 kΩ × 113 nF) ≈ 1.4 kHz (IC の出力抵抗を数えない目安)。声は聞き取れるが、こもった音になる
- Csup (10 µF) は電源のバイパス。無いと「ボー」という発振 (モーターボーティング) を起こしやすい
- AGC の幅は typ 30 dB。強い局では利得が自動で下がる

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/breadboard/08-radio-ic.svg)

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
  EAR:
    type: device
    at: bottom
    label: クリスタルイヤホン
    pins: [B, A]
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [1+, W1, 2+, 2-, 1-, GND, V+]
  L1a: inductor/axial b9 b5 220u
  L1b: inductor/axial e5 g5 33u cap=left
  IC1: ic3 h10 h11 h12 TA7642 cap=left:0,-1
  Rfb: resistor j5 j12 100k cap=above
  Cb: capacitor/ceramic i5 i3 0.01u cap=above
  Ct: capacitor/ceramic d11 d14 0.01u
  RS: resistor c14 c19 1k cap=above
  Rload: resistor g12 g16 1k cap=right
  Cdet: capacitor/ceramic i12 i14 0.1u cap=right
  Cout: capacitor/ceramic f12 f15 0.1u cap=above
  Csup: capacitor/electrolytic b23 b27 10u v=16V
wires:
  - VC1.E -- -t7 black
  - VC1.A -- a9 yellow
  - ANT.1 -- a11 yellow
  - c9 -- c11 yellow
  - e11 -- f11 yellow
  - a10 -- -t10 black
  - e10 -- f10 black
  - j3 -- -b3 black
  - j14 -- -b14 black
  - j16 -- +b16 red
  - h15 -- h17 green
  - EAR.A -- j15 green
  - EAR.B -- -b13 black
  - e19 -- f19 orange
  - AD.W1 -- j19 orange
  - i19 -- i20 orange
  - AD.2+ -- j20 blue
  - AD.1+ -- j17 blue
  - AD.2- -- -b21 black
  - AD.1- -- -b22 black
  - AD.GND -- -b23 black
  - AD.V+ -- +b24 red
  - +t23 -- a23 red
  - a27 -- -t27 black
  - -t29 -- -b29 black
  - +t30 -- +b30 red
```

</details>

- 赤レール = +1.5 V、青レール = GND。上下の + レールは 30 列、− レールは 29 列の線でつなぐ
- IC1 は下のブロックの h 行の 10・11・12 列 (PIN 1・2・3)。印字のある平らな面を手前 (下) に向けると、左から PIN 1・2・3 (データシートの外形図)。
  PIN 1 (10 列) は溝をまたぐ黒い線で上の 10 列へ出し、`a10` から上の − レールへ
- 上の 9 列と 11 列が同調回路の上端。VC1 の A を `a9`、アンテナを `a11` に入れ、c 行の黄色の短い線でつなぐ。
  11 列は溝をまたぐ黄色の線で PIN 2 へ入る
- L1 は L1a (220 µH) と L1b (33 µH) の直列。L1a は b 行の 9 列から 5 列へ。L1b は 5 列で溝をまたいで縦に挿す (`e5` と `g5`)。
  下の 5 列が L1 の下端で、Cb (`i5`–`i3`。3 列は − レールへ) と Rfb (`j5`–`j12`) を挿す
- 下の 12 列が PIN 3。Rfb のほかに Cout (f 行、15 列へ)・Rload (g 行、16 列から + レールへ)・Cdet (i 行、14 列から − レールへ) を挿す。
  12 列の 5 つの穴はこれで埋まる
- 下の 15 列が Cout の出口で、EAR の A を `j15` に入れる。h 行の緑の線で 17 列へ分け、AD3 の 1+ を `j17` に当てる
- 試験では W1 (Wavegen) の AM 信号を RS (1 kΩ) と Ct (0.01 µF) を通して同調回路 (上の 11 列) へ入れ、ANT の線を外す。
  Ct が無いと、出力抵抗がほぼ 0 Ω の W1 が PIN 2 のバイアスを 0 V へ引く。W1 は `j19`、2+ は i 行の線で分けた `j20`、
  1−・2−・GND は下の − レール、V+ は下の + レールへ入れる
- 電流は 1 mA に満たず、周波数は 1 MHz 前後。どちらもブレッドボードの範囲に収まる

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| IC1 | ラジオ IC | TA7642 (UTC 7642) |
| L1 (図2 の L1a・L1b) | インダクタ (アキシャル) 2 本 | 250 µH (L1a 220 µH と L1b 33 µH の直列。9-2) |
| VC1 | ポリバリコン | 20〜260 pF |
| Rfb | 抵抗 | 100 kΩ |
| Rload | 抵抗 | 1 kΩ |
| Cb | セラミックコンデンサ | 0.01 µF |
| Cdet・Cout | セラミックコンデンサ 2 個 | 0.1 µF |
| Csup | 電解コンデンサ | 10 µF (16 V 以上) |
| EAR | クリスタルイヤホン | 容量 約 15 nF |
| RS・Ct | 抵抗・セラミックコンデンサ (試験用) | 1 kΩ・0.01 µF |
| — | 電源 | 1.5 V — TA7642 の電源電圧は 1.2〜1.6 V (Analog Discovery 3 の V+ を 1.5 V に。単 3 電池 1 本でもよい) |
| — | 試験用の信号源・オシロ | Analog Discovery 3 (W1、Scope の 1・2) |

## 計器の設定

計器は Analog Discovery 3 (AD3)。搬送波 1 MHz は Scope の範囲 (10 MHz 以下) に入り、見たいのは検波後の音声の波形なので、オシロを選ぶ。
VC1 は約 100 pF に回しておく (f<sub>0</sub> = 1 / (2π√(250 µH × 100 pF)) ≈ 1.007 MHz。Cb が直列に入る分は 0.5 % ほどで、同調で吸収する)。

| 項目 | 値 |
| --- | --- |
| Supplies V+ | **+1.5 V** (5 V にしない。先に電圧を設定してから出力を ON) |
| Wavegen W1 | 搬送波 Sine 1 MHz、振幅 10 mV<sub>p</sub>、Modulation: AM、変調波 Sine 1 kHz、変調度 50 % |
| Scope CH1 (1+ = Cout の出口) | Coupling DC、5 mV/div、Offset +10 mV (0 V を画面の中央より 2 目盛上へ) |
| Scope CH2 (2+ = W1 の出力側) | Coupling DC、10 mV/div、Offset −15 mV (0 V を中央より 1.5 目盛下へ) |
| Scope 時間軸・トリガ | 200 µs/div、CH1 の立ち上がり |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/scope/08-radio-ic.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 AM 試験信号 (CH2) と Cout の出口の検波出力 (CH1) — 出力の大きさは仮定
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: = 0.01V * sin(2 * pi * 1kHz * t), range: 5mV/div, position: 2div}
ch2: {wave: = 0.01V * (1 + 0.5 * sin(2 * pi * 1kHz * t)) * sin(2 * pi * 1MHz * t), range: 10mV/div, position: -1.5div}
measure: [vpp, freq]
cursors: [250us, 750us]
```

</details>

- 図3 は目安の画面で、実測ではない。CH2 は W1 に設定した AM 信号 (1 MHz は塗りつぶされた帯に見え、帯の太さが 1 kHz で太り細りする)。
  CH1 は Cout を通った検波後の 1 kHz で、振幅 10 mV (20 mVpp) は**仮定した値**。
  データシートの検波出力は、入力 10 mV・変調度 30 % で 5〜30 mV (typ 15 mV) と幅がある。実物の値で読み替える
- 見る点は、CH1 が CH2 の帯の太り細りと同じ 1 kHz で動くことと、W1 を止めると CH1 の 1 kHz が消えること。
  CH1 の向き (帯が太い所で上がるか下がるか) は実物で確かめる

### LTspice での確かめ (対象外とした範囲)

この題の LTspice のデッキはない。データシートに SPICE モデルがなく、PIN 3 の電圧・検波出力の大きさ (図3 の 10 mV は仮定)・AGC の効きは
IC 内部で決まるので対象外。式で決まる数字は手計算で確かめた: PIN 3 の直流は 1.5 V − 0.20 mA × 1 kΩ = 1.30 V
(静止電流 0.14〜0.30 mA で 1.36〜1.20 V)、f<sub>0</sub> は 1 / (2π√(250 µH × 100 pF)) = 1.007 MHz
(Cb との直列で VC1 が 99 pF に見える分を入れると 1.012 MHz)、高域のカットオフは 1/(2π × 1 kΩ × 113 nF) = 1.41 kHz。
同調回路 (L1・VC1) は 9-2 の `sim/02-crystal-radio.cir` と同じ素子。

### 同調回路だけを VNA で見る (補足)

L1 と VC1 だけを回路から外して LiteVNA64 で見る手順と画面は、
01-circuits/09-rf/02-crystal-radio.md (9-2) の「同調回路だけを VNA で見る」。

## 見るべき値

計算値。電源は 1.5 V。

| 測る所 | 期待する値 |
| --- | --- |
| PIN 3 の直流電圧 (テスターで GND 基準) | 約 1.3 V (1.2〜1.36 V。静止電流 0.14〜0.30 mA の幅) |
| Rload に流れる電流 (Rload の両端の電圧をテスターで測り ÷ 1 kΩ) | 約 0.2 mA (両端で約 0.2 V。データシートの静止電流 0.14〜0.30 mA) |
| PIN 2 の直流電圧 | 0 V でないこと (0 V なら Rfb・Cb の配線を見直す。値は IC 内部で決まり、データシートに無い) |
| VC1 を回す | 受かる局が変わる (9-2・9-3 と同じ同調の効き方) |
| 弱い局と強い局を切り替える | 音量差が 9-3 (AGC 無し) より小さい (AGC の幅は typ 30 dB) |

## 出典

自作。回路と数値は UTC 7642 のデータシート (Unisonic Technologies。TA7642 の互換品で、東芝の原本ではない) の
ピン割り当て・絶対最大定格・電気的特性・試験回路・応用回路による
([QW-R110-015.C](https://www.kyohritsu.com/eclib/PDF/7/7642.pdf)。旧版 [QW-R110-015,A](https://akizukidenshi.com/goodsaffix/UTC7642.pdf) も数値は同じ)。
クリスタルイヤホンの容量は、9-2 と同じく市販品の仕様 ([共立電子産業 CH905](https://eleshop.jp/shop/g/gE7P361/)) と
実測の例 ([セラミックイヤホンの特性](https://www.crystal-set.com/report/s100.htm)) による。
