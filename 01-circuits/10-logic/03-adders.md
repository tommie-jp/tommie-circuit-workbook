---
book: circuits
chapter: 10
id: 10-3
title: 半加算器と全加算器 (XOR + AND)
tier: 50
source: 自作
board: BB
reviewed: 2026-12-05
---

# 10-3 半加算器と全加算器 (XOR + AND)

2 進数の足し算をゲートで組む。コンピュータの計算の中身は、この回路の積み重ねになっている。

まず 1 桁どうしの A + B を計算する半加算器を作る。1 + 1 = 10 (2 進数) のように、
1 桁の足し算は「その桁の和」と「上の桁への繰り上がり」の 2 つの出力を持つ。
和は XOR (排他的論理和: 2 つの入力が違うときだけ 1)、繰り上がりは AND (10-1) で作れる。
次に、もう 1 組の XOR・AND と OR を足して、下の桁からの繰り上がり (Cin) も足せる
全加算器に拡張する。3 つの CMOS IC (XOR・AND・OR) だけで組める。

式の記号は、⊕ が XOR、· が AND、+ が OR を表す。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/10-logic/circuit/03-adders.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 半加算器を全加算器に拡張する
parts:
  A: switch 3,4 3,6
  RpdA: resistor 3,6 1,6 10k
  GA: ground 1,6
  B: switch 6,3 6,5
  RpdB: resistor 6,5 4,5 10k
  GB: ground 4,5
  CIN: switch 9,2 9,4 l=$C_\mathrm{in}$
  RpdC: resistor 9,4 7,4 10k
  GC: ground 7,4
  VCC: vcc 3,4 5V
  VCC: vcc 6,3 5V
  VCC: vcc 9,2 5V
  U1A: xor 14,8 CD4070
  U2A: and 14,14 CD4081
  U1B: xor 24,8 CD4070
  U2B: and 24,12 CD4081
  U3A: or 30,13 CD4071
  RS1: resistor 17,8 17,10 1k l=$R_\mathrm{S1}$
  DS1: led 17,10 17,11 red l=$D_\mathrm{S1}$
  GS1: ground 17,11
  RC1: resistor 18,14 18,16 1k l=$R_\mathrm{C1}$
  DC1: led 18,16 18,17 red l=$D_\mathrm{C1}$
  GC1: ground 18,17
  RCO: resistor 34,13 34,15 1k l=$R_\mathrm{Cout}$
  DCO: led 34,15 34,16 red l=$D_\mathrm{Cout}$
  GCO: ground 34,16
  RS: resistor 37,8 37,10 1k
  DS: led 37,10 37,11 red
  GDS: ground 37,11
wires:
  - 3,6 -- 10,6 -- 12,6
  - 12,6 |- U1A.a
  - 10,6 |- U2A.a
  - 6,5 -- 9,5 -- 11,5
  - 11,5 |- U1A.b
  - 9,5 |- U2A.b
  - 9,4 -- 20,4 -- 21,4
  - 21,4 |- U1B.a
  - 20,4 |- U2B.a
  - U1A.out -- 17,8 -- 19,8
  - 19,8 |- U1B.b
  - 19,8 |- U2B.b
  - U2A.out -- 18,14 -- 28,14
  - 28,14 |- U3A.b
  - U2B.out -- 28,12
  - 28,12 |- U3A.a
  - U3A.out -- 34,13
  - U1B.out -- 37,8
notes:
  - text 16,7 blue: S1
  - text 21,13 blue: C1
  - text 26,11 blue: C2
  - text 32,12 blue: Cout
  - text 35,7 blue: S
  - text 1,18 small left: "数字は IC の PIN 番号"
  - text 1,19 small left: "VDD は 3 つとも PIN 14 (+5V)、VSS は PIN 7 (GND)"
  - text 1,20 small left: "使わない入力は GND へ (U1・U2: PIN 8・9・12・13、U3: PIN 5・6・8・9・12・13)"
style:
  grid: off
  pitch: 1.2
```

</details>

- 半加算器: U1A (XOR、PIN 1・2→3) が和 S1 = A⊕B、U2A (AND、PIN 1・2→3) が繰り上がり C1 = A·B
- 全加算器への拡張: U1B (XOR、PIN 5・6→4) が和 S = Cin⊕S1、U2B (AND、PIN 5・6→4)
  が C2 = Cin·S1、U3A (OR、PIN 1・2→3) が繰り上がり Cout = C2 + C1。
  C1 と C2 が同時に 1 になることは無いので、OR でまとめてよい
- 図1 はゲートを論理記号で描き、記号の入出力に IC の PIN 番号を添えた。U1A・U1B は同じ
  CD4070 (U1) の 2 回路、U2A・U2B は同じ CD4081 (U2) の 2 回路
- 電源の PIN は記号に出ないので図の下に書いた。3 つの IC とも PIN 14 が VDD (+5 V)、
  PIN 7 が VSS (GND)。つなぎ忘れると IC は動かない
- 使わない入力は GND へつなぐ (10-1)。U1・U2 は残り 2 ゲートの入力 (PIN 8・9・12・13)、
  U3 は残り 3 ゲートの入力 (PIN 5・6・8・9・12・13) が対象。出力の PIN (U1・U2 の
  PIN 10・11、U3 の PIN 4・10・11) は何もつながずに開けておく
- LED の直列抵抗 (RS1・RC1・RS・RCO) は 1 kΩ (キロオーム)。10-1 と同じく、5 V の CD4000 系の出力は
  数 mA しか流し出せないので、LED の電流を 1.5〜2.2 mA (10-1 で求めた目安) に抑える。
  暗いときは高輝度 LED にするか、74HC 系 (74HC86・74HC08・74HC32) に替える
- S1 と C1 は LED を点けながら次のゲートの入力にもなる。LED に電流を取られた分だけ
  H の電圧は下がり、10-1 の目安では標準の品で約 4.0 V、最小の品で約 3.3 V。データシートが
  H と読むことを保証する入力の電圧 (V<sub>IH</sub>、5 V のとき 3.5 V 以上) を最小の品はわずかに
  下回るが、CMOS の入力は実際には電源の半分 (約 2.5 V) の前後で 0 と 1 が切り替わる
  ので、表どおりに動く (目安)。330 Ω のままだと H が 3 V を切るおそれがある

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/10-logic/breadboard/03-adders.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードに組む
board: full
parts:
  A: switch d2 d4
  RpdA: resistor a4 -t4 10k
  B: switch d6 d8
  RpdB: resistor a8 -t8 10k
  CIN: switch d10 d12
  RpdC: resistor a12 -t12 10k
  U1: dip14 @ e14 CD4070
  RS1: resistor d21 d25 1k
  DS1: led e25(A) e26(K) red i=2.2mA vf=1.8V
  RS: resistor d28 d32 1k
  DS: led e32(A) e33(K) red i=2.2mA vf=1.8V
  U2: dip14 @ e37 CD4081
  RC1: resistor a45 a48 1k
  DC1: led b48(A) b49(K) red i=2.2mA vf=1.8V
  U3: dip14 @ e51 CD4071
  RCO: resistor a58 a61 1k
  DCO: led b61(A) b62(K) red i=2.2mA vf=1.8V
  PS:
    type: device
    at: top
    label: AD3 Supplies 5V
    pins: [V+, GND]
wires:
  # 電源: 上の + レール、下の - レール。- は 1 列で上下をつなぐ
  - PS.V+ -- +t1 red
  - PS.GND -- -t3 black
  - -t1 -- -b1 black
  - +t2 -- a2 red
  - +t6 -- a6 red
  - +t10 -- a10 red
  - +t14 -- a14 red
  - +t37 -- a37 red
  - +t51 -- a51 red
  - j20 -- -b20 black
  - j43 -- -b43 black
  - j57 -- -b57 black
  # 入力: スイッチの列を溝の下へ下ろして U1 へ、上の b・c 行で U2 へ
  - e4 -- f4 yellow
  - e8 -- f8 green
  - e12 -- f12 blue
  - g4 -- g14 yellow
  - h8 -- h15 green
  - j12 -- j19 blue
  - b4 -- b35 yellow
  - c8 -- c34 green
  - e35 -- f35 yellow
  - e34 -- f34 green
  - i35 -- i37 yellow
  - h34 -- h38 green
  # U1: PIN 3 → PIN 5 (S1)、S1 と S を LED へ、S1 と Cin を U2 へ
  - g16 -- g18 orange
  - i18 -- i21 orange
  - f21 -- e21 orange
  - j21 -- j41 orange
  - h17 -- h28
  - f28 -- e28
  - g19 -- g42 blue
  - a26 -- -t26 black
  - a33 -- -t33 black
  # U2: PIN 3 (C1) を LED と U3 の PIN 1 へ、PIN 4 (C2) を U3 の PIN 2 へ
  - h39 -- h45
  - f45 -- e45
  - a49 -- -t49 black
  - g45 -- g51
  - i40 -- i52
  # U3: PIN 3 (Cout) を LED へ
  - g53 -- g58
  - f58 -- e58
  - a62 -- -t62 black
  # 使わない入力を GND へ: 上側の PIN は a 行から上の − レール、下側は j 行から下の − レール
  - a15 -- -t15 black
  - a16 -- -t16 black
  - a19 -- -t19 black
  - a20 -- -t20 black
  - a38 -- -t38 black
  - a39 -- -t39 black
  - a42 -- -t42 black
  - a43 -- -t43 black
  - a52 -- -t52 black
  - a53 -- -t53 black
  - a56 -- -t56 black
  - a57 -- -t57 black
  - j55 -- -b55 black
  - j56 -- -b56 black
```

</details>

- U1 (CD4070, XOR) は 14〜20 列、U2 (CD4081, AND) は 37〜43 列、U3 (CD4071, OR)
  は 51〜57 列。どれも切り欠きが左で、PIN 1 が左下 (f 行)、PIN 14 が左上 (e 行)。
  左から入力 → U1・U2 → U3 → 出力 LED の順に並ぶ
- 電源は Analog Discovery 3 (AD3、0-3 で使った USB 計測器) の Supplies で、V+ を 5 V にする。
  ブレッドボードの左上の AD3 の V+ (赤) は上の + レールの 1 列、GND (黒) は上の − レールの 3 列へ
- 電源: 各 IC の PIN 14 (14・37・51 列) は a 行から上の + レールへ (赤)、PIN 7 (20・43・57
  列) は j 行から下の − レールへ (黒)。LED とプルダウン抵抗は上の − レールへ落とすので、1 列で
  上下の − レールをつなぐ
- スイッチ A・B・Cin (2〜4・6〜8・10〜12 列の d 行) は上の + レールから入れる。
  プルダウン抵抗はスイッチ側の列 (4・8・12 列) の a 行と上の − レールのあいだに
  縦に挿す。スイッチ側の列を
  e→f の短い線で溝の下へ下ろし、g・h・j 行で U1 の PIN 1・2・6 (14・15・19 列) へ入れる
- A (黄) と B (緑) は上のブロックの b 行・c 行を U1 の上を越えて 35・34 列まで運び、
  そこで溝の下へ下ろして i・h 行で U2 の PIN 1・2 (37・38 列) へ。Cin (青) は U1 の PIN 6
  (19 列) から g 行でそのまま U2 の PIN 6 (42 列) へ
- U1 の PIN 3 (S1、16 列) は g 行で PIN 5 (18 列) へ。S1 (橙) は i 行で 21 列へ運び、
  上へ上げて RS1・DS1 へ、同じ 21 列から j 行で U2 の PIN 5 (41 列) へ。U1 の PIN 4 (S、17 列) は
  h 行で 28 列へ運び、上へ上げて RS・DS へ。RS1・RS は d 行、DS1・DS は e 行に置き、
  b・c 行を通る A・B の線の下に並べる。LED のカソードは a 行から上の − レールへ
- U2 の PIN 3 (C1、39 列) は h 行で 45 列へ運び、上へ上げて RC1・DC1 へ、g 行で U3 の
  PIN 1 (51 列) へ。PIN 4 (C2、40 列) は i 行で U3 の PIN 2 (52 列) へ。U3 の PIN 3 (Cout、
  53 列) は g 行で 58 列へ運び、上へ上げて RCO・DCO へ
- 使わない入力は黒の短い線で GND へ。U1・U2・U3 の PIN 13・12・9・8 (15・16・19・20 列、
  38・39・42・43 列、52・53・56・57 列の上) は a 行から上の − レールへ、U3 の PIN 5・6
  (55・56 列の下) は j 行から下の − レールへ
- 線どうしの交差は無く、溝を横切るのは列をまっすぐ上下する短い線だけ
- 図1 と図2 で、3 つのゲートの 2 つの入力が入れ替わっている。図1 は U1B・U2B の PIN 5 に Cin、PIN 6 に S1、U3A の PIN 1 に C2、PIN 2 に C1 と
  描いてあるが、図2 は線が短くなるように S1 を PIN 5、Cin を PIN 6、C1 を PIN 1、C2 を PIN 2 に入れた。
  XOR・AND・OR は 2 つの入力を入れ替えても出力が変わらないので、動きは同じ。組むときは図2 と上の説明の PIN 番号に従う

## 計器の設定

計器は AD3 の Supplies (電源) だけを使い、和と繰り上がりは LED で読む。
この題はオシロの図を付けない — スイッチで決めた入力に対する直流の 0 と 1 だけを見る題で、時間で変わる量が無いため。

ブレッドボードを流れる電流は、LED 4 個が全部点いても約 2.2 mA × 4 ≈ 9 mA と、プルダウン 3 本の 0.5 mA × 3 で、
合わせて 11 mA ほど。ブレッドボードの範囲 (1 穴 200 mA・ブレッドボード全体 500 mA) にも、AD3 の V+ を USB 給電で使うときの目安
(2 レールで 1 W、5 V で 200 mA) にも収まる。

## 見るべき値

スイッチは閉じると 1。表の 1 は LED の点灯 (S1 は DS1、C1 は DC1、S は DS、Cout は DCO)。

| A | B | Cin | S1 | C1 | S (全体の和) | Cout | 10 進で |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 0 | 0 | 1 | 0 | 0 | 1 | 0 | 1 |
| 0 | 1 | 0 | 1 | 0 | 1 | 0 | 1 |
| 0 | 1 | 1 | 1 | 0 | 0 | 1 | 2 |
| 1 | 0 | 0 | 1 | 0 | 1 | 0 | 1 |
| 1 | 0 | 1 | 1 | 0 | 0 | 1 | 2 |
| 1 | 1 | 0 | 0 | 1 | 0 | 1 | 2 |
| 1 | 1 | 1 | 0 | 1 | 1 | 1 | 3 |

Cout を 2 の位、S を 1 の位として読むと、A + B + Cin の答えになる (最後の列)。
最後の行 (A=B=Cin=1) だけ S と Cout が両方光る。1+1+1 = 3 (2 進数で 11) になる
唯一の組み合わせで、Cin を足せる全加算器でないと表せない。

## LTspice での確かめ

`sim/03-adders.cir` で、全加算器を B 電源の理想の論理 (XOR・AND・OR) で組み、A・B・C<sub>in</sub> を 000〜111 に振って S と C<sub>out</sub>、S1・C1 を読んだ。

<details><summary>結果の表</summary>

| A B C<sub>in</sub> | S1 (本文 / LTspice) | C1 (本文 / LTspice) | S (本文 / LTspice) | C<sub>out</sub> (本文 / LTspice) | 判定 |
| --- | --- | --- | --- | --- | --- |
| 0 0 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 合う |
| 0 0 1 | 0 / 0 | 0 / 0 | 1 / 1 | 0 / 0 | 合う |
| 0 1 0 | 1 / 1 | 0 / 0 | 1 / 1 | 0 / 0 | 合う |
| 0 1 1 | 1 / 1 | 0 / 0 | 0 / 0 | 1 / 1 | 合う |
| 1 0 0 | 1 / 1 | 0 / 0 | 1 / 1 | 0 / 0 | 合う |
| 1 0 1 | 1 / 1 | 0 / 0 | 0 / 0 | 1 / 1 | 合う |
| 1 1 0 | 0 / 0 | 1 / 1 | 0 / 0 | 1 / 1 | 合う |
| 1 1 1 | 0 / 0 | 1 / 1 | 1 / 1 | 1 / 1 | 合う |

</details>

## 出典

自作。

参考: [CD4070B データシート](https://www.ti.com/lit/ds/symlink/cd4070b.pdf)、[CD4081B データシート](https://www.ti.com/lit/ds/symlink/cd4081b.pdf)、[加算器 (Wikipedia)](https://ja.wikipedia.org/wiki/加算器)
