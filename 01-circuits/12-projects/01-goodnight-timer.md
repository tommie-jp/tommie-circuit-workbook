---
book: circuits
chapter: 12
id: 12-1
title: おやすみタイマー — 555 単安定 + MOSFET
tier: 50
source: 自作
board: [BB, PF]
reviewed: 2026-12-06
---

# 12-1 おやすみタイマー — 555 単安定 + MOSFET

555 の単安定 (3-3。トリガから決まった時間だけ出力を H にする) と
MOSFET スイッチ (2-5) を組み合わせた実用回路。ボタンを押すと常夜灯の LED が点き、
約 19 分後に自動で消える「おやすみタイマー」。第 12 章はこれまでの回路を組み合わせて作品にする章で、
ブレッドボードで確かめたあと、ユニバーサル基板に半田付けして残す。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/12-projects/circuit/01-goodnight-timer.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 555単安定(CMOS版)でMOSFETを約19分だけON
parts:
  VCC: vcc 5,2 5V
  U1: ic 8,7 TLC555
  Gu1: ground 8,9
  Rt: resistor 5,2 5,4 4.7M
  Ct: ecap 5,7 5,8 220u
  Get: ground 5,8
  VCC: vcc 3,7 5V
  Rtrig: resistor 3,7 3,9 100k l=$R_\mathrm{trig}$
  SWtrig: button 3,9 3,11 l=$\mathrm{SW_{trig}}$
  Gtrig: ground 3,11
  Rg: resistor 10,7 12,7 220
  Q1: nmos-e 13,6.88
  Gq1: ground 13,8
  VCC: vcc 13,2 5V
  RLED: resistor 13,2 13,4 470 l=$R_\mathrm{LED}$
  DLED: led 13,4 13,5 red l=$D_\mathrm{LED}$
wires:
  - 5,2 -- 8,2 -- 8.5,2
  - U1.VDD |- 8,2
  - U1.RESET |- 8.5,2
  - 5,4 -- 5,6.5
  - U1.DISCH -| 5,6.5
  - U1.THRES -| 5,7
  - 5,6.5 -- 5,7
  - U1.TRIG -| 6,7.5
  - 6,7.5 -- 6,9 -- 3,9
  - U1.GND |- 8,9
  - U1.OUT -| 10,7
  - 12,7 |- Q1.G
  - 13,5 -- Q1.D
  - Q1.S -- 13,8
style:
  grid: on
```

</details>

- U1 の PIN 2 (TRIG) は Rtrig (100 kΩ (キロオーム)) で普段は H。SWtrig を押した瞬間に L になり、
  単安定が始まる
- PIN 6・7 (THRES・DISCH) につながる Rt (4.7 MΩ)・Ct (220 µF (マイクロファラド)) が時間を決める:
  T = 1.1 × Rt × Ct = 1.1 × 4.7 MΩ × 220 µF ≈ 1137 秒 (約 19 分、計算値)
- U1 はバイポーラの NE555 ではなく、CMOS 版の TLC555 を使う。
  THRES・TRIG の入力に流れ込む電流 (入力バイアス電流) は、NE555 では数百 nA になることがあり、
  4.7 MΩ では電圧の誤差になる。CMOS 版は pA の桁で無視できる
- 電解コンデンサの漏れ電流 (直流を少しずつ通す電流) にも注意する。
  Rt を流れる充電電流は 5 V / 4.7 MΩ ≈ 1.06 µA しかない。漏れがこれに近づくと
  Ct は電源電圧の 2/3 (555 が止まる電圧) になかなか届かず時間が延び、超えるとタイマーが終わらない
- データシートの漏れの上限 0.01 × C × V (V は定格電圧、電圧をかけて 2 分後) は、
  220 µF・25 V 品で 55 µA にもなる。ただ、定格 25 V 以上か低漏れ品を 5 V で使い、組んだら数分電圧をかけておくと、
  実際の漏れは 1 µA を大きく下回るのがふつう (目安)。
  漏れは容量にほぼ比例するので、時間は C より Rt で稼ぎ、C は 220 µF に留める
- PIN 3 (OUT) は単安定の間 H になり、Rg (220 Ω) を通して Q1 (2N7000) のゲートを
  駆動する。Q1 が ON の間、常夜灯の DLED が点く
- PIN 4 (RESET) は PIN 8 (VDD) にそのまま結んで無効にする

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/12-projects/breadboard/01-goodnight-timer.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードに組む
board: half
parts:
  U1: dip8 @ e10 TLC555
  Rtrig: resistor b2 b5 100k
  SWtrig: button @ e3
  Rt: resistor b15 b12 4.7M
  Ct: capacitor/electrolytic c11 c8 220u v=25V
  Rg: resistor g22 g17 220
  Q1: transistor b16(S) b17(G) b18(D) 2N7000
  RLED: resistor b28 b25 470
  DLED: led c25(A) c22(K) red i=6.4mA vf=2.0V
  PS:
    type: device
    at: top
    label: AD3 Supplies 5V
    pins: [V+, GND]
  SC:
    type: device
    at: bottom
    label: AD3 Scope 1
    pins: [1+, 1-]
wires:
  - PS.V+ -- +t1 red
  - PS.GND -- -t1 black
  - SC.1+ -- j12 yellow
  - SC.1- -- -b21 black
  - -t29 -- -b29 black
  - +t30 -- +b30 red
  - a10 -- +t10 red
  - j10 -- -b10 black
  - j13 -- +b13 red
  - d11 -- d12 orange
  - a15 -- +t15 red
  - a8 -- -t8 black
  - h11 -- h6 orange
  - g6 -- d6 orange
  - c6 -- c5 orange
  - a2 -- +t2 red
  - j3 -- -b3 black
  - i12 -- i22 blue
  - e17 -- f17 blue
  - e16 -- f16 black
  - j16 -- -b16 black
  - e18 -- e22 green
  - a28 -- +t28 red
```

</details>

- 上下のレールは右端 (29・30 列) でつなぐ。U1 (e10) の PIN 8 (10 列の上) と
  PIN 4 (13 列の下) を + レール、PIN 1 (10 列の下) を − レールへ
- PIN 2 (TRIG、11 列の下) はオレンジの線で 6 列を通って上ブロックの 5 列へ上げる。
  そこで Rtrig が + レールへプルアップし、SWtrig (e3) を押すと下の − レールへ落ちる。
  SWtrig は**対角の 2 ピンを使う**: 右上 (5 列の上) に TRIG の節点、左下 (3 列の下、`j3`) に GND。
  対角の 2 ピンは、向きによらず押した間だけつながる
- PIN 6・7 (THRES・DISCH、12 列・11 列の上) は d 行で結ぶ。Rt は 12 列から + レールへ、
  Ct は 11 列から 8 列の − レールへ
- PIN 3 (OUT、12 列の下) は青の線 (i 行) で 22 列へ運び、Rg を通して Q1 のゲート
  (17 列) へ。Q1 は上ブロック (16〜18 列の b 行) に挿し、e 行から溝をまたぐ
  短い線で下へ (S は GND、G は Rg)。D (18 列) は緑の線で 22 列へ
  渡し、DLED のカソードへ (アノードは RLED を通して + レール)。
  2N7000 は平らな面を見て左から S・G・D。平らな面を下のブロック側 (溝の側) へ向けて挿す
  ※ **2N7000 のピンの並びは実物で確かめる。** onsemi のデータシートは版で食い違い (2007 年版の外形図は S・G・D、2022 年版の本文の表は D・G・S)、この教科書の図は 2007 年版に従う。挿す前にテスターで確かめる
- 電源は AD3 (0-3) の Supplies で、V+ を 5 V にして上の赤レール (1 列)、
  GND を上の青レール (1 列の下) へ。AD3 の Scope は 1+ (黄) を OUT の列 (12 列の下、`j12`) に挿し、
  1− (黒) は下の − レール (GND) へ。
  **Ct の列 (11 列の上) には Scope もテスターも当てない** (理由は「計器の設定」)。
  電流は DLED と TLC555 で 7 mA ほどで、USB 給電の AD3 の V+ で足りる (5-4)

## ユニバーサル基板に組む

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/12-projects/perfboard/01-goodnight-timer.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
title: 図3 perfboardに組む (部品面から見た図)
unused: [U1.CONT]
points:
  VCC: a18
  GND: a5
parts:
  U1: dip8 e14 TLC555
  Rtrig: resistor b18 b15 100k
  SWtrig: button b9
  Rt: resistor g18 g15 4.7M
  Ct: capacitor/electrolytic u15 u13 220u v=25V
  Rg: resistor l10 p10 220
  Q1: transistor o8 p8 q8 2N7000
  RLED: resistor r14 r12 470
  DLED: led r11 r9 red i=6.4mA vf=2.0V
wires:
  # 電源 (上の 18 行) と GND (下の 5 行) の筋
  - VCC -- b18 red
  - b18 -- e18 red
  - e18 -- g18 red
  - g18 -- j18 red
  - GND -- b5 black
  - b5 -- e5 black
  - e5 -- m5 black
  - m5 -- u5 black
  # U1 の電源: PIN 8 (VDD) は上へ、PIN 1 (GND) は下へ
  - e14 -- e18 red
  - e11 -- e5 black
  # PIN 4 (RESET) は J 列を上って VCC へ。途中の j14 から出力段へも配る
  - h11 -- j11 red
  - j11 -- j14 red
  - j14 -- j18 red
  - j14 -- r14 red
  # TRIG (PIN 2): Rtrig で VCC へ、SWtrig で GND へ
  - b15 -- b9 yellow
  - b7 -- b5 black
  - f11 -- f9 yellow
  - f9 -- d9 yellow
  # THRES・DISCH (PIN 6・7): Rt で VCC へ、Ct で GND へ
  - f14 -- f15 orange
  - f15 -- g15 orange
  - g14 -- g15 orange
  - g15 -- u15 orange
  - u13 -- u5 black
  # OUT (PIN 3) → Rg → Q1 のゲート。Q1 のドレイン → DLED → RLED → VCC
  - g11 -- g10
  - g10 -- l10
  - p10 -- p8
  - r12 -- r11
  - r9 -- r8
  - r8 -- q8
  - o8 -- m8 black
  - m8 -- m5 black
```

</details>

- 電源は上の 18 行 (赤)、GND は下の 5 行 (黒) に 1 本ずつ筋を通し、
  左端の a18・a5 に電源をつなぐ
- U1 (e14、DIP8) は切り欠きを左にして挿す (上の列 e14〜h14 が PIN 8〜5、下の列 e11〜h11 が PIN 1〜4)
- PIN 4 (RESET) は 11 行で J 列へ出て、J 列を上って 18 行 (VCC) へ。途中の j14 から
  14 行を右へ、出力段の RLED へ VCC を配る。PIN 5 (CONT) は浮かせたままでも動く
  (つなぐならここから 0.01 µF を GND へ)
- PIN 2 (TRIG、黄) は f11 から 9 行を左へ運んで SWtrig (b9) へ。SWtrig の下のピンは b7 から
  5 行の GND へ、上のピン b9 は B 列を上って Rtrig (b18〜b15) で 18 行の VCC へプルアップする
- SWtrig は半田付けの前に、テスターの導通で押さなくてもつながっている 2 ピンの組を探し、
  1 組が上の 2 穴 (b9 と d9)、もう 1 組が下の 2 穴 (b7 と d7) に来る向きに挿す。
  90 度回すと b9 と b7 が中でつながり、TRIG が GND に落ちたままになる
- PIN 6・7 (THRES・DISCH、橙) はそれぞれ 15 行へ上げて f15〜g15 で結び、Rt (g18〜g15) で VCC へ。
  同じ g15 から 15 行を右へ運んで Ct (u15、+ が上) へ、Ct の − は U 列を下って GND へ
- PIN 3 (OUT) は 10 行で Rg (l10〜p10) へ、Rg から P 列を下って Q1 のゲート (p8) へ。
  Q1 (2N7000) は平らな面を見て左から S・G・D (o8・p8・q8)。ソースは M 列を下って GND へ、ドレインは r8 から R 列を上って
  DLED のカソード (r9) へ。DLED のアノード (r11) は RLED (r14〜r12) を通して 14 行の VCC へ
- 被覆線の跨ぎは 2 か所。橙の 15 行 (Ct へ) が J 列の赤 (RESET) を、
  黄の 9 行 (TRIG) が E 列の黒 (U1 の GND) を跨ぐ

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| U1 | タイマー IC (CMOS 版の 555、DIP-8) | TLC555 |
| Rt, Rtrig, Rg, RLED | 抵抗 (1/4 W) | 4.7 MΩ, 100 kΩ, 220 Ω, 470 Ω |
| Ct | 電解コンデンサ (極性あり。定格 25 V 以上か低漏れ品) | 220 µF |
| DLED | LED (赤、5 mm) | V<sub>F</sub> ≈ 2.0 V |
| Q1 | N チャネル MOSFET (TO-92) | 2N7000 |
| SWtrig | タクトスイッチ (4 ピン) | — |
| — | 基板 | ブレッドボード (ハーフ)、ユニバーサル基板 5×7 cm (パッド付き) |
| — | 電源・計器 | AD3 の Supplies と Scope |

## 計器の設定

計器は AD3 の Supplies (V+ = 5 V) と Scope。**SWtrig を押した瞬間から OUT が H になり、約 19 分後に L へ戻る**のを、
1 回の押下で見る。長い現象なので Scope を Record モード (Analog Discovery の本の 2-11) にする。
図4 は押してから最初の 9 分 (60 s/div は図に描ける最長のレンジ)。

**Ct の電圧 (U1 の PIN 6・7) は Scope でもテスターでも測らない。** 充電電流は約 1 µA しかなく、計器の入力抵抗がそれを奪う。
AD3 の Scope (入力 1 MΩ) では、Ct は Rt との分圧の 5 V × 1 MΩ / (4.7 MΩ + 1 MΩ) ≈ 0.88 V までしか上がらず、
555 が止まる電圧 (電源の 2/3 ≈ 3.33 V) に届かないので LED が消えなくなる。入力 10 MΩ のテスターでも
5 V × 10 / 14.7 ≈ 3.40 V 止まりで 3.33 V にやっと届くので、T は約 46 分に延びる (計算値)。
見るのは OUT (PIN 3) だけにする。

| 項目 | 値 |
| --- | --- |
| CH1 (1+・1−) | OUT (U1 の PIN 3) と GND。1 V/div、0 V を下から 1 目盛 |
| 時間レンジ | 60 s/div (Record モード)。T まで見るなら記録を 20 分以上に延ばす |
| トリガ | CH1 の立ち上がり、2.5 V。トリガの点を左から 1 目盛に置く (SWtrig を押した時刻が t = 0) |
| Measurements | Maximum |
| カーソル | 記録を延ばしたとき、X1 を OUT の立ち上がり、X2 を立ち下がりに置く。ΔX が T |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/12-projects/scope/01-goodnight-timer.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 押してから最初の 9 分 — OUT は H のまま
time: 60s/div
trigger: ch1 rising 2.5V at -4div
ch1: {wave: = 5V * step(t), range: 1V/div, position: -3div}
measure: [vmax]
```

</details>

- 図4 の CH1 (OUT) は押した瞬間 (t = 0) に約 5 V へ上がり、図の間ずっと H のまま
- その間、Ct の電圧は 0 V から 5 V に向かって曲線で上がっている。
  時定数 τ (タウ) = Rt × Ct = 4.7 MΩ × 220 µF = 1034 秒で、60 秒後に 5 V × (1 − e<sup>−60/1034</sup>) ≈ 0.28 V、
  480 秒後に約 1.86 V (計算値)
- T = 1.1 × τ ≈ 1137 秒のとき Ct は 5 V × (1 − e<sup>−1.1</sup>) ≈ 3.33 V (電源の 2/3) になり、555 が止まって OUT が L に戻る。
  この変化は図4 の外 (原点から約 19 目盛) で、実機の記録で確かめる
- 実物の T は、電解コンデンサの容量誤差 (±20 % ほど) と漏れで変わる

## 見るべき値

値は計算値。電圧はテスターの直流レンジで GND との間を、時間は時計で測る。

| 測る所 | 期待する値 |
| --- | --- |
| SWtrig を押した直後の U1 の PIN 3 (OUT) | H に変わり、DLED が点く。約 5 V |
| 点灯している時間 | T ≈ 1137 秒 (約 19 分) |
| DLED の電流 | 約 6.4 mA ((5 V − 2.0 V) / 470 Ω)。RLED の両端の電圧 (約 3.0 V) を 470 Ω で割って確かめる |
| 約 19 分後の PIN 3 | L (0 V) に戻り、DLED が消える |

Ct (220 µF) を 100 µF に替えると T ≈ 8.6 分になる。

30 分たっても LED が消えないときは、漏れが充電電流に勝っている。Rt を
2.2 MΩ に下げる (充電電流 約 2.3 µA、T ≈ 9 分) と余裕ができる。40 分ほどの長い
時間が要るなら、555 の発振を 4040 などのカウンタで数える形 (10-4) が確実。

## LTspice での確かめ

`sim/01-goodnight-timer.cir` で、図1 の時定数の部分 (R<sub>t</sub> = 4.7 MΩ、C<sub>t</sub> = 220 µF、5 V) を過渡解析で走らせ、
C<sub>t</sub> が 2/3 V<sub>CC</sub> に届くまでの時間 T を読んだ。555 は理想 (CMOS 版なので入力バイアス電流なし)、Q1 は 2N7000 の代用モデル
(02-transistors/sim と同じ。しきい値 2.1 V)、LED は 1-1 と同じ仮定のモデル。実測ではない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| T (漏れなし) | 約 1137 秒 (約 19 分) | 1136 秒 | 合う |
| 60 秒のときの C<sub>t</sub> | 約 0.28 V | 0.28 V | 合う |
| 480 秒のときの C<sub>t</sub> | 約 1.86 V | 1.86 V | 合う |
| DLED の電流 (OUT = 5 V) | 約 6.4 mA | 6.37 mA (Q1 の D-S 間 0.02 V) | 合う |
| 電解コンデンサの漏れを 20 MΩ の並列抵抗 (約 0.25 µA @ 5 V) で表したときの T | 「延びる」(数字なし) | 1451 秒 (約 24 分) | 追記 (下) |

</details>

漏れが 0.25 µA 程度でも T は 3 割ほど延びる。
R<sub>t</sub> = 2.2 MΩ のときは T ≈ 532 秒 (約 9 分)・充電電流 ≈ 2.3 µA、C<sub>t</sub> = 100 µF のときは T ≈ 517 秒 (約 8.6 分) で、本文の数字と合う (算術)。

## 出典

自作。

参考: [TI TLC555 データシート](https://www.ti.com/lit/ds/symlink/tlc555.pdf)、[Vishay 2N7000 データシート](https://www.vishay.com/docs/70226/70226.pdf)、[NE555 (Wikipedia)](https://ja.wikipedia.org/wiki/NE555)
