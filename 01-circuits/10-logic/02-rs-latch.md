---
book: circuits
chapter: 10
id: 10-2
title: RS ラッチ (NAND)
tier: 50
source: 自作
board: BB
reviewed: 2026-12-05
---

# 10-2 RS ラッチ (NAND)

10-1 のゲートは、入力を変えると出力もすぐ変わった。この題では、ゲート 2 つの出力を
互いの入力に戻して、ボタンを離しても状態を覚え続ける回路 (**ラッチ**) を作る。
カウンタやメモリなど「覚える」回路の出発点になる。

使うのは NAND (AND の出力を反転したゲート。入力が両方 1 のときだけ 0 を出す)。
CD4011 (2 入力 NAND が 4 回路入り) の 2 つのゲートだけを使う。入力の S̄・R̄ は
負論理 (0 のときに働く) で、ボタンを押している間だけ 0 になり、離すとプルアップ
(RS・RR、10 kΩ (キロオーム) で +5 V へ引き上げる抵抗) で 1 に戻る。出力は Q と Q̄ (Q バー、Q の反対の値)。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/10-logic/circuit/02-rs-latch.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 NANDたすき掛けのRSラッチ
parts:
  VCC: vcc 5,2 5V
  RS: resistor 5,2 5,5 10k
  SWS: button 5,5 5,7 l=$\mathrm{SW}_\mathrm{S}$
  GSWS: ground 5,7
  VCC: vcc 3,10 5V
  RR: resistor 3,10 3,14 10k
  SWR: button 3,14 3,16 l=$\mathrm{SW}_\mathrm{R}$
  GSWR: ground 3,16
  U1A: nand 14,8 CD4011
  U1B: nand 14,13 CD4011
  RQ: resistor 20,8 23,8 1k
  DQ: led 23,8 23,10 red
  GDQ: ground 23,10
  RQb: resistor 20,13 23,13 1k
  DQb: led 23,13 23,15 red
  GDQb: ground 23,15
wires:
  - 5,5 -- 11,5
  - 11,5 |- U1A.a
  - U1A.out -- 17,8 -- 20,8
  - 17,8 -- 17,10 -- 11,10
  - 11,10 |- U1B.a
  - 3,14 -- 11,14
  - 11,14 |- U1B.b
  - U1B.out -- 18,13 -- 20,13
  - 18,13 -- 18,11 -- 9,11
  - 9,11 |- U1A.b
notes:
  - text 8,4 blue: "S (Low で有効)"
  - text 7,13 blue: "R (Low で有効)"
  - text 18,7 blue: "Q"
  - text 20,12 blue: "Qバー"
  - text 1,18 small left: "数字は IC の PIN 番号 (U1A・U1B は同じ CD4011)"
  - text 1,19 small left: "VDD は PIN 14 (+5V)、VSS は PIN 7 (GND)。使わない入力は GND へ"
style:
  grid: on
  pitch: 1.2
```

</details>

- U1A (CD4011 のゲート1、PIN 1・2→3) が Q を出す NAND、U1B (ゲート2、
  PIN 5・6→4) が Q̄ を出す NAND。互いの出力を相手の入力に戻す (PIN 4→PIN 2、
  PIN 3→PIN 5) のがラッチの仕掛け。図1 の中ほどで 2 本の戻り線が 1 回交わる
  (黒丸が無いのでつながってはいない)
- SWS (Set) を押すと PIN 1 が 0 になり、Q (PIN 3) が 1 になる。SWR (Reset) を押すと
  PIN 6 が 0 になり、Q̄ (PIN 4) が 1 (= Q が 0) になる
- 両方離しているあいだは、直前に決まった Q・Q̄ をそのまま保持する
  (だから「ラッチ」= 掛け金)
- ゲートは論理記号で描き、記号のピンに IC の PIN 番号を添えた。電源のピンは記号に
  出ないので図の下に書いた。PIN 14 (VDD) を +5 V へ、PIN 7 (VSS) を GND へつなぐ
- 使わないゲート3・4 の入力 (PIN 8・9・12・13) は GND につなぐ (図1 には描かず、
  図の下に書いた)。CMOS の入力は浮かせると勝手に振れて電流を食う (10-1)。
  出力の PIN 10・11 は何もつながずに開けておく
- LED の直列抵抗 RQ・RQb は 1 kΩ。10-1 と同じく、5 V の CD4000 系の出力は数 mA しか
  流し出せない (TI の CD4011B のデータシートで I<sub>OH</sub> は出力 2.5 V のとき最小 1.6 mA)。
  1 kΩ なら LED の電流は 1.5〜2.2 mA (10-1 で求めた目安)。暗いときは高輝度 LED にするか、
  74HC00 (74HC 系の NAND) に替える

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/10-logic/breadboard/02-rs-latch.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードに組む
board: full
parts:
  SWS: button @ e5
  RS: resistor b3 b5 10k
  SWR: button @ e32
  RR: resistor b36 b34 10k
  U1: dip14 @ e20 CD4011
  RQ: resistor h16 h11 1k
  DQ: led g11(A) g8(K) red i=2.2mA vf=1.8V
  RQb: resistor h30 h35 1k
  DQb: led i35(A) i39(K) red i=2.2mA vf=1.8V
  PS:
    type: device
    at: top
    label: AD3 Supplies 5V
    pins: [V+, GND]
wires:
  - PS.V+ -- +t1 red
  - PS.GND -- -t2 black
  - -t1 -- -b1 black
  - +t3 -- a3 red
  - +t36 -- a36 red
  - a20 -- +t20 red
  # S: 5 列 → PIN 1 (20 列)
  - d5 -- d18 yellow
  - e18 -- f18 yellow
  - g18 -- g20 yellow
  # R: 34 列 → PIN 6 (25 列)
  - d34 -- d28 green
  - e28 -- f28 green
  - g28 -- g25 green
  # たすき掛け: PIN 4 → PIN 2、PIN 3 → PIN 5
  - g23 -- g21 orange
  - h22 -- h24 orange
  # Q (PIN 3) → RQ、Qバー (PIN 4) → RQb
  - i22 -- i16 blue
  - i23 -- i30 orange
  - j7 -- -b7 black
  - j32 -- -b32 black
  - j26 -- -b26 black
  - j8 -- -b8 black
  - j39 -- -b39 black
  # 使わない入力 (PIN 8・9・12・13) を上の青レール (GND) へ
  - a21 -- -t21 black
  - a22 -- -t22 black
  - a25 -- -t25 black
  - a26 -- -t26 black
```

</details>

- 電源は Analog Discovery 3 (AD3、0-3 で使った USB 計測器) の Supplies で、V+ を 5 V にする。
  左上の AD3 の V+ を上の赤レール (+t1) へ赤、GND を上の青レール (-t2) へ黒で入れる。
  下の青レールは 1 列で上の青レールとつなぐ
- SWS (e5)・SWR (e32) はタクトスイッチで、溝をまたいで 4 ピンを挿す。**対角の 2 ピンを使う**:
  SWS は左上 (5 列の上) にプルアップの節点 (RS と S の線)、右下 (7 列の下、`j7`) に GND。
  SWR は右上 (34 列の上) にプルアップの節点 (RR と R の線)、左下 (32 列の下、`j32`) に GND。
  4 ピンは 2 本ずつ中でつながっていて、どの 2 本かは品と向きで変わるが、対角の 2 ピンは必ず押した間だけつながる。
  押している間だけ入力の PIN が 0 になる
- U1 (CD4011) は 20〜26 列。切り欠きが左で、PIN 1 が左下 (f 行)、PIN 14 が左上
  (e 行)。PIN 14 (20 列の上) を a20 から赤レールへ、PIN 7 (26 列の下) を j26 から
  下の青レールへ
- S (黄) は d5→d18、e18→f18 で溝を渡り、g18→g20 で PIN 1 へ。R (緑) は
  d34→d28、e28→f28 で溝を渡り、g28→g25 で PIN 6 へ。1 つの穴には線かピンを 1 本だけ挿す
- たすき掛けは下のブロックで、PIN 4→PIN 2 (g23→g21、オレンジ)、PIN 3→PIN 5
  (h22→h24、オレンジ)
- PIN 3 (Q、22 列) は i 行の青の線 (i22→i16) で RQ・DQ へ。PIN 4 (Q̄、
  23 列) は i 行のオレンジの線 (i23→i30) で RQb・DQb へ
- 使わないゲート3・4 の入力 (PIN 13・12・9・8 = 21・22・25・26 列の上) は、a 行から
  黒の短い線で上の青レール (GND) へ。PIN 11・10 (23・24 列の上) は出力なので開けておく

## 計器の設定

計器は AD3 の Supplies (電源) だけを使い、Q・Q̄ は LED で読む。
この題はオシロの図を付けない — ボタンを押す・離すたびに変わる直流の 0 と 1 (保持された状態) を見る題で、
画面に残す時間の波形が無いため。

ブレッドボードを流れる電流は、LED 1 個 (1 kΩ で約 2 mA) と押したボタンのプルアップ (5 V / 10 kΩ = 0.5 mA) を合わせて
数 mA。ブレッドボードの範囲 (1 穴 200 mA・ブレッドボード全体 500 mA) にも、AD3 の V+ を USB 給電で使うときの目安 (2 レールで 1 W、5 V で 200 mA) にも収まる。

## 見るべき値

| 操作 | Q (DQ) | Q̄ (DQb) |
| --- | --- | --- |
| SWS を押す | 点灯 (1) | 消灯 (0) |
| 両方離す (直後) | 前のまま保持 | 前のまま保持 |
| SWR を押す | 消灯 (0) | 点灯 (1) |
| SWS と SWR を同時に押す | 点灯 (1、禁止入力) | 点灯 (1、禁止入力) |

最後の行は NAND ラッチの禁止入力。両方を 0 にすると、Q・Q̄ がどちらも 1 になって
「反対の値」という約束が崩れる。そのまま同時に離すと、どちらへ落ち着くかは 2 つの
ゲートのわずかな差と離すタイミングで決まり、試すたびに変わりうる (不定)。

## LTspice での確かめ

`sim/02-rs-latch.cir` で、NAND 2 個のたすき掛け (B 電源の理想の NAND + 100 ns の遅れ) に、S・R を順に入れた。

<details><summary>結果の表</summary>

| 操作 | Q (本文) | Q (LTspice) | Qバー (本文) | Qバー (LTspice) | 判定 |
| --- | --- | --- | --- | --- | --- |
| SWS を押す | 1 | 5 V | 0 | 0 V | 合う |
| 両方離す (直後) | 保持 | 5 V | 保持 | 0 V | 合う |
| SWR を押す | 0 | 0 V | 1 | 5 V | 合う |
| 両方押す | 1 (禁止入力) | 5 V | 1 (禁止入力) | 5 V | 合う |

</details>

両方を同時に離したあとは、理想の NAND では落ち着き先が決まらず計算が収束しない。本文の「不定」と同じ。

## 出典

自作。

参考: [CD4011B データシート](https://www.ti.com/lit/ds/symlink/cd4011b.pdf)、[ラッチ回路 (Wikipedia)](https://ja.wikipedia.org/wiki/ラッチ回路)、[SR latch (Wikipedia)](https://en.wikipedia.org/wiki/SR_latch)
