---
book: circuits
chapter: 8
id: 8-12
title: 圧電 (ノック)
tier: 200
source: 自作
board: BB
---

# 8-12 圧電 (ノック)

圧電ブザーの中身の、真鍮の円板に圧電セラミックを貼った**圧電素子**を、音を出す側ではなく**センサー**として使う。
圧電セラミックは、力を加えて歪ませると両面に電荷が出る (圧電効果)。机を指で叩くと素子の円板が振動し、
数 kHz で揺れながら減っていく電圧が出る。ノックセンサー (叩くと反応する入力)、電子ドラムのパッド、
自動車のエンジンのノッキングの検出が同じ原理である。

圧電素子の扱いで大事なのは次の 2 つ。

1. **電圧が大きい**: 指で弾くだけで十数 V、落とすと数十 V が出る。そのまま IC の入力に入れると壊れるので、
   抵抗とダイオードで 0〜5 V の範囲に押さえる (クランプ)
2. **出るのは一瞬**: 振動は数 ms で消える。LED を点けて目で見るには、山の電圧をコンデンサに貯めて
   ゆっくり逃がす (ピークホールド) で、0.2 秒ほどに引き延ばす

この題では、ノックの振動をクランプし、ピークホールドで延ばし、比較器 LM393 で LED を点ける。
Analog Discovery 3 (AD3) のオシロで、クランプ後の振動とホールドの電圧を同時に見る。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/08-sensors/circuit/12-piezo-knock.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 圧電素子のノックをクランプして延ばし、LM393 で LED を点ける
parts:
  PZ1: buzzer 2,4 2,6 l=$\mathrm{PZ1}$
  G1: ground 2,6
  R1: resistor 3.5,4 3.5,6 1M
  G2: ground 3.5,6
  R2: resistor 5,4 7,4 10k
  D2: diode 7,6 7,4
  G3: ground 7,6
  D1: diode 8,4 8,2
  VCC: vcc 8,2 5V
  M2: voltmeter 9,4 9,6 l=$\mathrm{CH2}$
  G6: ground 9,6
  D3: diode 10,4 12,4
  C1: capacitor 12,4 12,6 100n
  G4: ground 12,6
  R3: resistor 14,4 14,6 1M
  G5: ground 14,6
  M1: voltmeter 16,4 16,6 l=$\mathrm{CH1}$
  G7: ground 16,6
  U1A: opamp 19,5 +down LM393
  VCC: vcc 17,7 5V
  R4: resistor 17,7 17,9 100k
  R5: resistor 17,9 17,11 10k
  G8: ground 17,11
  VCC: vcc 22,1 5V
  R6: resistor 22,1 22,3 1k
  D4: led 22,3 22,5 red
  VCC: vcc 24,1 5V
  C2: capacitor 24,1 24,3 100n
  G9: ground 24,3
wires:
  - 2,4 -- 3.5,4 -- 5,4
  - 7,4 -- 8,4 -- 9,4 -- 10,4
  - 12,4 -- 14,4 -- 16,4 -- 17,4
  - 17,4 |- U1A.-
  - 17,9 -- 17.5,9
  - 17.5,9 |- U1A.+
  - U1A.out -| 22,5
notes:
  - text 20,8 blue left: "U1 は LM393 (8 番 +5V・4 番 GND)"
  - text 20,9 blue left: "C2 は 8 番と 4 番の間"
style:
  grid: on
  pitch: 1.2
spice:
  U1A: vp=5 vn=0
```

</details>

- **PZ1 と R1**: 圧電素子は電荷を出す部品で、電気の上では「起電力と直列の容量 (直径 27 mm の素子で 20 nF ほど)」とみなせる
  (等価回路)。R1 (1 MΩ (メガオーム)) は、たまった電荷を逃がして、ふだんの電圧を 0 V に戻す
- **R2 と D1・D2 (クランプ)**: 振動の電圧が 5 V + 0.6 V を超えると D1 が、−0.6 V を下回ると D2 が導通し、
  CH2 の点 (以下 Q) を −0.6〜5.6 V に押さえる。そのとき流れる電流を R2 (10 kΩ) が決める。20 V の山でも (20 − 5.6) V ÷ 10 kΩ ≈ 1.4 mA で、
  1N4148 (200 mA) にも 5 V の電源にも小さい
- **D3・C1・R3 (ピークホールド)**: Q が C1 の電圧 (CH1 の点、以下 H) より 0.6 V 高い間だけ D3 が導通し、C1 を充電する。
  振動が消えると D3 は止まり、C1 は R3 を通してゆっくり放電する。時定数は R3 × C1 = 1 MΩ × 100 nF = **0.1 s**
- **U1A (比較器)**: LM393 の − 入力に H、+ 入力に R4・R5 で割った 5 V × 10 ÷ 110 ≈ **0.45 V** を入れる。H が 0.45 V を超えると
  出力が L になり、R6 から D4 に電流が流れて点く。LM393 の出力は開放コレクタ (8-8 の A3144 と同じ) で、L のときだけ電流を引き込む
- H の山が約 3.5 V なら、0.45 V まで下がるのに 0.1 s × ln(3.5 ÷ 0.45) ≈ **0.2 s** かかる。これが LED の点く時間
- LM393 の入力の同相範囲は 0〜(5 V − 1.5 V) だが、データシートは「片方の入力が範囲の中にあれば、もう片方は電源電圧まで上がってよい」としている。
  この回路では + 入力の 0.45 V が範囲の中にあるので、H が 3.5 V まで上がっても出力は正しい

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/08-sensors/breadboard/12-piezo-knock.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 圧電素子・クランプ・ピークホールド・LM393 を組む
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Supplies)
    pins: [V+, GND]
  PZ1: buzzer b3 b6
  R1: resistor a3 -t3 1M
  R2: resistor d3 d9 10k
  D2: diode -t9 a9
  D1: diode b9 b12
  D3: diode g9 g14
  C1: capacitor/ceramic j14 -b14 100n
  R3: resistor h14 h17 1M cap=above
  U1: dip8 @ e20 LM393
  R4: resistor g25 g29 100k
  R5: resistor j25 -b25 10k
  R6: resistor d15 d19 1k
  D4: led h19(A) h20(K) red cap=above i=3mA vf=2.0V
  C2: capacitor/ceramic b18 b20 100n
  SC:
    type: device
    at: bottom
    label: Analog Discovery 3 (Scope)
    pins: [2+, 2-, 1+, 1-]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - -t1 -- -b1 black
  - a6 -- -t6 black
  - a12 -- +t12 red
  - e9 -- f9 orange
  - j17 -- -b17 black
  - i14 -- i21 yellow
  - a20 -- +t20 red
  - a18 -- -t18 black
  - a22 -- -t22 black
  - a23 -- -t23 black
  - j23 -- -b23 black
  - +t29 -- a29 red
  - e29 -- f29 red
  - h22 -- h25 green
  - a15 -- +t15 red
  - e19 -- f19 orange
  - SC.2+ -- j9 blue
  - SC.2- -- -b11 black
  - SC.1+ -- j21 yellow
  - SC.1- -- -b27 black
```

</details>

- 5 V は AD3 の Supplies の V+ から上の + レールへ、GND は上の − レールへ。上下の − レールを左端でつなぐ
- **入力 (列 3)**: 圧電素子の 2 本の線を `b3` (信号) と `b6` (GND、黒の線で − レールへ) に挿す。素子は両面テープで机に貼る。
  赤い線のある側が信号のことが多いが、極性はどちらでもよい (振動は正にも負にも振れる)。R1 は列 3 と − レールの間
- **クランプ (列 9 = Q)**: R2 (3→9 列、d 行)。D2 はアノードを − レール、カソードを `a9` に。D1 はアノードを `b9`、カソード (帯のある側) を列 12 に挿し、
  列 12 を赤の線で + レールへ。列 9 は橙の線で下のブロックへ渡す
- **ピークホールド (下の列 14 = H)**: D3 (アノード `g9`・カソード `g14`)、C1 (`j14` と下の − レール)、R3 (14→17 列、17 列から − レール)
- **LM393** は溝をまたいで、切り欠きを左に。1 番 (1OUT) が左下の `f20`、8 番 (VCC) が左上の `e20`。
  H は黄の線 `i14 -- i21` で 2 番 (1IN−) へ。+ 入力の 3 番 (列 22) は緑の線で列 25 へ渡し、そこに R4 (25→29 列、29 列は赤の線で + レールから) と
  R5 (列 25 と − レールの間) をつなぐ。4 番 (GND、列 23 下) は − レールへ。使わない 2 回路目の入力 (5・6 番 = 上の列 23・22) は − レールへ落とし、7 番 (2OUT) は開けておく
- **LED**: R6 (上の 15→19 列、15 列は + レールから) の右端を橙の線で下の列 19 へ渡し、D4 のアノードを `h19`、カソードを `h20` (1 番と同じ列) に挿す
- C2 は上の 18〜20 列で、8 番のすぐ隣に入れる (18 列は − レールへ)
- オシロは 2+ (青) を Q (`j9`)、1+ (黄) を H (LM393 の 2 番の列 21 の `j21`) に挿す
- 電流は LED の約 3 mA、R4・R5 の 45 µA (マイクロアンペア)、LM393 の 1 mA 以下で、合わせて 4 mA ほど。AD3 の Supplies とブレッドボードの範囲に収まる

## 計器の設定

計器は AD3。Supplies の V+ を 5 V。Scope は CH1 を H (列 21)、CH2 を Q (列 9) にし、横 1 ms/div、縦はどちらも 1 V/div。
叩く強さは毎回違うので、**Single** にして CH2 の立ち上がり 1 V でトリガを掛け、トリガの位置を左から 1 目盛にする。
素子を貼った机を指先で軽く叩く。

見えるはずの画面 (叩いた振動を「20 V・4 kHz・1 ms で減衰」と**仮定**し、LTspice で解いた形を式で写した目安で、実測ではない)。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/08-sensors/scope/12-piezo-knock.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 クランプ後の振動 (CH2) とホールドの電圧 (CH1)
time: 1ms/div
trigger: ch2 rising 1V at -4div
ch1: {wave: = 3.55V * step(t) * (1 - exp(-t/0.5ms)), range: 1V/div, position: -3div}
ch2: {wave: "= max(min(16V * step(t) * exp(-t/1ms) * sin(2 * pi * 4kHz * t), ch1 + 0.5V), -0.6V)", range: 1V/div, position: -3div}
cursors: [0, 2ms]
measure: [vmax, vmin]
notes:
  - text 3ms 3.8V: H は 0.1 s かけて下がる
```

</details>

- CH2 (Q) は 4 kHz で上下に振れ、下は −0.6 V で切れる。上の山は、C1 がまだ低いうちは C1 の充電に食われて低く、
  C1 が満ちるにつれて 4 V 近くまで上がる (D3 を通して C1 に流れ込む分だけ、Q の山が押さえられる)
- CH1 (H) は山のたびに階段のように上がり、約 2 ms で 3.5 V に届く。その後は 0.1 s の時定数で下がり、1 ms/div の画面ではほぼ平らに見える
- **LED の点く時間を見る**: 横を 50 ms/div にすると、H が 3.5 V から下がり、約 0.2 s で 0.45 V を切って LED が消える。
  CH2 を LM393 の 1 番 (列 20) に挿し替えると、その 0.2 s だけ L になった方形のパルスが見える
- **R1 を外して比べる**: R1 が無いと、圧電素子の電荷の逃げ道が R2 とクランプだけになり、叩いたあとに直流がずれて残ることがある
  (素子に温度の変化でも電荷が出る。焦電効果。8-6 の人感センサーの原理)

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| PZ1 | 圧電素子 (圧電ブザーの素子、線つき) | 直径 27 mm 程度。容量 20 nF 前後 (目安。品ごとに違う) |
| R1, R3 | 抵抗 (1/4 W) | 1 MΩ |
| R2 | 抵抗 (1/4 W) | 10 kΩ |
| R4 | 抵抗 (1/4 W) | 100 kΩ |
| R5 | 抵抗 (1/4 W) | 10 kΩ |
| R6 | 抵抗 (1/4 W) | 1 kΩ |
| D1, D2, D3 | 小信号ダイオード | 1N4148 |
| C1, C2 | 積層セラミックコンデンサ | 0.1 µF (104) |
| U1 | コンパレータ | LM393 (2 回路のうち 1 回路を使う) |
| D4 | LED (赤) | V<sub>F</sub> ≈ 2.0 V |
| — | 電源 | 5 V (AD3 の Supplies の V+。合わせて約 4 mA) |

## 見るべき値

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| Q (CH2) の下の端 | 約 −0.6 V | D2 のクランプ。IC の入力より前で負の山を切る |
| Q (CH2) の上の山 | 4 V 前後まで (C1 が満ちてから) | D1 のクランプ (5.6 V) より、D3 から C1 への充電で押さえられる |
| H (CH1) の山 | 約 3.5 V (叩く強さで変わる) | ピークホールドで振動の山を貯める |
| H が 3.5 V から 0.45 V まで下がる時間 | 約 0.2 s | R3 × C1 = 0.1 s の放電 |
| LM393 の + 入力 (3 番) | 約 0.45 V | 5 V × 10 kΩ ÷ 110 kΩ。叩いたと判定するしきい値 |
| D4 の電流 (点いている間) | 約 3 mA | (5 − 2.0) V ÷ 1 kΩ |

## LTspice での確かめ

`sim/12-piezo-knock.cir` で図1 を解いた。圧電素子は「起電力 + 直列の 20 nF」の等価回路で置き、
起電力は 20 V・4 kHz・減衰の時定数 1 ms の振動と**仮定**した (指で叩いた目安で、実測ではない)。LM393 は
開放コレクタの出力を電圧制御スイッチで置き、1N4148 は LTspice 標準のモデルを使った。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| Q の下の端 | 約 −0.6 V | −0.61 V | 合う |
| Q の上の山 | 4 V 前後 | 4.02 V | 合う |
| H の山 | 約 3.5 V | 3.56 V | 合う |
| しきい値 (+ 入力) | 約 0.45 V | 0.455 V | 合う |
| 叩いてから LED が消えるまで | 約 0.2 s | 0.207 s | 合う |
| D4 の電流 | 約 3 mA | 3.6 mA | 近い (LED のモデルの V<sub>F</sub> が 2.0 V より低い) |
| 圧電素子の端子 (R2 の左) の山 | 十数 V | 15.9 V | 合う (この点に IC をつながない理由) |
| D1 に流れる電流の山 | 1 mA 程度以下 | 1 µA | 合う (この強さでは上のクランプはほとんど働かない。強く叩くと働く) |

</details>

起電力の大きさと振動の周波数は仮定で、素子の大きさ・貼り方・叩き方で大きく変わる。H の山は叩く強さで変わるが、
0.45 V を超えれば LED が点き、時間は H の山の対数でしか延びない (山が 2 倍で +0.07 s)。

## 出典

自作。LM393 の同相範囲の扱いは Texas Instruments の [LM393 データシート](https://www.ti.com/lit/ds/symlink/lm393.pdf)
(Electrical Characteristics の注: 片方の入力が同相範囲の中にあれば、もう片方は電源電圧まで上げてよい)。

参考: [圧電効果 (Wikipedia)](https://ja.wikipedia.org/wiki/圧電効果)
