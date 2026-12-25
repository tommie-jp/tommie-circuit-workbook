---
book: circuits
chapter: 9
id: 9-33
title: 電子レンジの検知器 — 2.45 GHz をダイオードで検波し、50/60 Hz の断続を増幅して LED を点ける
tier: 200
source: 自作
era: 今
board: [CB, PF]
---

# 9-33 電子レンジの検知器 — 2.45 GHz をダイオードで検波し、50/60 Hz の断続を増幅して LED を点ける

電子レンジが動いている間だけ LED が点く検知器を組む。扉から漏れるごく弱い 2.45 GHz の電波を、半波長のダイポールと
ショットキーダイオード (1SS154) で検波し、検波の出力を MCP6002 で約 800 倍に増幅する。
9-31 の受信機 (同調 → 検波 → コンパレータ → LED) と同じ骨組みで、違いは 2 つ。同調回路の代わりに**アンテナの長さ**で
周波数を選ぶことと、検波の出力が 1 mV に満たないので**交流だけを増幅する段**を挟むこと。

- **何を手がかりにするか**: 2.45 GHz は Wi-Fi と同じ帯域で、周波数だけでは区別できない。トランス式の電子レンジは
  マグネトロンが電源の半周期だけ発振するので、電波が **50 Hz か 60 Hz で断続する**。この断続を増幅して判定する
- **読者が測るのは 50 Hz**: 2.45 GHz は検波器の小片 (図4) の中だけで、その先は Analog Discovery 3 (AD3) のオシロで見える。
  電子レンジが無くても、W1 の方形波を 1/1000 に分けて入れれば、増幅と判定を机の上で確かめられる (図6)
- 中級に置く理由: 2.45 GHz を扱い、検波器は面実装のダイオードを小片に半田付けする

> [!WARNING]
> **検知器を電子レンジの中に入れない** (金属で火花が出る)。扉を開けたまま動かす細工もしない。使うのは扉の外側だけ。
> これは「動いているか」を知らせる工作で、**漏れの量を測る計器ではない**。LED が点く・点かないで安全を判断しない。

## 全体の構成

電子レンジから LED までの信号の流れ。枠が 2 枚の基板で、下の数字はその所の信号の周波数と大きさの目安。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/plantuml/33-microwave-oven-detector.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "電子レンジ\nマグネトロン 2.45 GHz\n電源の半周期だけ発振\n(50 / 60 Hz で断続)" as OVEN #FFF8E1

package "検波器の小片 (図4、銅張り基板)" {
  rectangle "ダイポール\nアンテナ\n腕 28mm × 2" as ANT
  rectangle "検波\n1SS154\n(バイアス 2.4 µA)" as DET
}

package "低周波部 (図5、ユニバーサル基板)" {
  rectangle "交流増幅\nMCP6002 の 1 回路目\n約 800 倍・27〜307 Hz" as AMP
  rectangle "ピークホールド\n1N4148・1 µF\n(約 0.8 秒)" as HOLD
  rectangle "コンパレータ\nMCP6002 の 2 回路目\nVR1・ヒステリシス" as CMP
  rectangle "LED" as LED #FFF8E1
}

rectangle "試験の信号\nAD3 の W1\n50 Hz 方形波を 1/1000" as TEST
rectangle "電池 3 V\n(単 3 × 2)" as BAT

OVEN ..> ANT : 扉の縁から漏れる電波\n(空間、10〜40cm)
ANT --> DET : 2.45 GHz
DET --> AMP : IN・RTN (より線)\n50 / 60 Hz、1 mV 未満
AMP --> HOLD : 50 / 60 Hz\n0.1〜1 V
HOLD --> CMP : 直流\n(HOLD)
CMP --> LED : H で点灯
TEST ..> DET : 机の上の試験\n(RTN に直列)
BAT --> AMP : 電源 3 V
@enduml
```

</details>

- 2.45 GHz が通るのはアンテナと検波までで、その先は 50 / 60 Hz と直流だけ。基板を 2 枚に分ける境目もここ
- 点線は基板の外から来るもの: 電子レンジの電波 (空間を伝わる) と、電子レンジの代わりに入れる試験の信号 (AD3)

### 全体の実体図

電子レンジ・検波器・電池・AD3 の置き方と、低周波部の配線を 1 枚にした図。低周波部 (340 Hz 以下) はブレッドボードに組める。
検波器 (2.45 GHz) はブレッドボードに挿せないので、図4 の小片に組んで、IN・RTN の 2 本をより合わせてブレッドボードへ渡す
(理由は「実体配線図」)。半田付けで仕上げるなら図5 のユニバーサル基板にする。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/breadboard/33-microwave-oven-detector.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図1 全体の実体図 (電子レンジ・検波器・ブレッドボードの低周波部)
board: full
parts:
  BAT:
    type: device
    at: top
    label: 単 3 ×2 (3 V)
    pins: ["+", "-"]
  OVEN:
    type: device
    at: bottom
    label: 電子レンジ
    pins: [RF]
  DET:
    type: device
    at: bottom
    label: 検波器 (図4)
    pins: [ANT, IN, RTN]
  SC:
    type: device
    at: bottom
    label: AD3 Scope CH2
    pins: [2+, 2-]
  AD:
    type: device
    at: bottom
    label: AD3 (W1・Scope CH1)
    pins: [1+, W1, 1-, GND]
  U1: dip8 @ e30 MCP6002
  D2: diode g26(A) g22(K) 1N4148
  C5: capacitor h22 h19 1u
  R7: resistor j22 -b22 1M
  R6: resistor i31 i26 1M cap=left
  C4: capacitor j31 j26 470p cap=left
  R5: resistor g31 g34 1k cap=right
  C3: capacitor/electrolytic i41 i34 10u cap=left
  C2: capacitor/film g37 g44 0.1u cap=above:-2,0
  R4: resistor j37 j41 1M
  R3: resistor h44 h41 470k cap=right
  Rt1: resistor h48 h51 100k
  Rt2: resistor i48 i45 100
  Rs: resistor a22 a26 100k cap=above
  Rh: resistor b31 b26 4.7M cap=left
  C7: capacitor d30 d27 0.1u cap=left
  R8: resistor a31 a34 330 cap=above
  LED: led c34(A) c35(K) red cap=below:-2,0
  R9: resistor a41 +t41 100k cap=right
  C6: capacitor/electrolytic b41 b44 10u cap=right
  R10: resistor c41 c44 100k cap=right
  VR1: potentiometer e37(1) e36(W) e35(3) 10k
wires:
  - BAT.+ -- +t3 red
  - BAT.- -- -t4 black
  - -t1 -- -b1 black
  - OVEN.RF -- DET.ANT
  - DET.IN -- j44 green
  - DET.RTN -- j48 gray
  - j45 -- -b45 black
  - j19 -- -b19 black
  - f22 -- e22 purple
  - h30 -- h26 blue
  - h32 -- h37 green
  - j33 -- -b33 black
  - f41 -- e41 orange
  - SC.2+ -- f26 blue
  - SC.2- -- -b32 black
  - AD.W1 -- j51 yellow
  - AD.1+ -- i51 orange
  - AD.1- -- -b54 black
  - AD.GND -- -b55 black
  - a27 -- -t27 black
  - a30 -- +t30 red
  - c33 -- c26 white
  - b32 -- b36 brown
  - a35 -- -t35 black
  - a44 -- -t44 black
  - a37 -- +t37 red
```

</details>

- 上の 2 本のレールが電池の +3 V (赤) と GND (青)。下の青いレールは 1 列目の黒い線で上の GND とつなぐ (下の赤いレールは使わない)
- U1 (MCP6002) は 30〜33 列。下の f 行が PIN 1〜4 (増幅)、上の e 行が PIN 8〜5 (判定)。下が増幅、上が判定・LED・VREF の分圧
- **VREF は 41 列**。下の 41 列 (C3・R4・R3) と上の 41 列 (R9・C6・R10) を、溝を渡る橙の短い線でつなぐ
- **HOLD は 22 列**。下の 22 列 (D2・C5・R7) と上の 22 列 (Rs) を、紫の短い線でつなぐ
- 電子レンジと検波器の間の灰色の線は電線ではなく、**空間を伝わる電波**を表す。検波器のダイポールを扉の縁に向け、10〜40cm 離す
- 机の上の試験では AD3 の W1・CH1・CH2 をつなぎ、電子レンジで試すときは AD3 の線を全部外す (USB からハムが回り込む)

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/circuit/33-microwave-oven-detector-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 検波と増幅 (ダイポール・1SS154・MCP6002 の 1 回路目)
parts:
  TEST: port 1,7 in
  Rt1: resistor 2,7 4,7 100k
  Rt2: resistor 7,7 7,9 100
  GRt2: ground 7,9
  ANTA: antenna 5,4
  ANTB: antenna 8,4
  D1: schottky 8,4 5,4 1SS154
  R2: resistor 5,4 5,7 10k
  R1: resistor 8,4 10,4 10k
  C1: capacitor 10,4 10,7 33p
  R3: resistor 11.5,5 11.5,9 470k
  C2: capacitor 12,4 14,4 0.1u
  R4: resistor 15,5 15,9 1M
  U1A: opamp 18.5,4.21 +up
  R6: resistor 16.5,6 20.5,6 1M
  C4: capacitor 16.5,7 20.5,7 470p
  R5: resistor 16.5,7 16.5,8.5 1k
  C3: ecap 16.5,8.5 16.5,10 10u
  P1: port 22,4.21 out
  VCC: vcc 24,6 3V
  R9: resistor 24,6 24,9 100k
  R10: resistor 24,10 24,12 100k
  GR10: ground 24,12
  C6: ecap 25.5,10 25.5,12 10u
  GC6: ground 25.5,12
wires:
  - 1,7 -- 2,7
  - 4,7 -- 5,7 -- 7,7 -- 10,7
  - 10,4 -- 11.5,4 -- 12,4
  - 11.5,4 -- 11.5,5
  - 11.5,9 -- 11.5,10
  - 14,4 -- 15,4 -| U1A.+
  - 15,4 -- 15,5
  - 15,9 -- 15,10
  - 16.5,6 |- U1A.-
  - 16.5,6 -- 16.5,7
  - 20.5,6 -- 20.5,7
  - U1A.out -- 20.5,4.21 -- 22,4.21
  - 20.5,4.21 -- 20.5,6
  - 11.5,10 -- 24,10 -- 25.5,10
  - 24,9 -- 24,10
notes:
  - text 17,2.6 blue: "MCP6002 PIN 3:+ PIN 2:- PIN 1:出力"
  - text 18.5,10.5 blue: "VREF (約 1.4 V)"
  - text 8,7.5 blue: "RTN"
  - text 10.2,3.5 blue: "IN"
spice:
  U1A: vp=3 vn=0
```

</details>

- **アンテナ**: 腕 A・腕 B はスズメッキ線 28mm ずつのダイポール。2.45 GHz の波長 λ (ラムダ) は 122mm で、全長 58mm は半波長より少し短い
  (線の端の容量のぶん、0.95 倍ほどに縮めるのが普通)
- **検波**: D1 は腕の間に入れる。R1・R2 (10 kΩ (オーム)) は 2.45 GHz に対して高い抵抗で、アンテナを乱さずに直流と 50 Hz だけを通す。
  C1 (33 pF) は残った高周波を帰りの線 RTN へ逃がす
- **バイアス**: R3 (470 kΩ) で VREF から D1 に順方向の電流を流す。(1.38 − 0.18) V / (470 + 20) kΩ **≈ 2.4 µA (マイクロアンペア)**。
  ショットキーでも 0 V の近くは曲がりが弱く、少し電流を流した所のほうが小さい電波で電圧が動く。このとき D1 は約 11 kΩ の抵抗に見える (26 mV / 2.4 µA)。
  **VCC からではなく VREF から取る**のは、LED が点いたときの電池の電圧の揺れを 1000 倍の入口に入れないため (VREF は C6 でならしてある)
- **増幅**: U1A は非反転増幅で、交流の利得は 1 + R6/R5 = **1001 倍**、直流は C3 で切れて 1 倍 (オフセットを増幅しない)。
  高域は C4 と R6 で **339 Hz**、低域は R5 と「C3 と C6 の直列 5 µF」で **約 32 Hz** (C3 の下端の VREF が C6 でしか接地されていないため)。
  50 Hz の利得は LTspice で 835 倍
- **試験の入口**: 帰りの線 RTN は Rt2 (100 Ω) で GND へ落とす。TEST に入れた電圧は Rt1・Rt2 で 1/1001 になり、検波器と直列に入る。
  W1 を外せば Rt2 は 100 Ω の線と同じ

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/circuit/33-microwave-oven-detector-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図3 ピークホールドと判定 (MCP6002 の 2 回路目・LED・電池)
parts:
  P1: port 1,4 in
  D2: diode 2,4 4,4 1N4148
  C5: capacitor 5,4 5,6.5 1u
  GC5: ground 5,6.5
  R7: resistor 6.5,4 6.5,6.5 1M
  GR7: ground 6.5,6.5
  Rs: resistor 7.5,4 9.5,4 100k
  U1B: opamp 13,4.21 +up
  Rh: resistor 10.5,2.5 15,2.5 4.7M
  VCC: vcc 9,6 3V
  VR1: potentiometer 9,6 9,8.5 l=$\mathrm{VR1}$
  GVR1: ground 9,8.5
  R8: resistor 15.5,4.21 17.5,4.21 330
  LED: led 18.5,4.21 18.5,6.5 l=$\mathrm{LED}$
  GLED: ground 18.5,6.5
  VCC: vcc 21,3.5 3V
  BT1: battery 21,3.5 21,6 3V l=$\mathrm{BT1}$
  GBT1: ground 21,6
  C7: capacitor 22.5,3.5 22.5,6 0.1u
wires:
  - 1,4 -- 2,4
  - 4,4 -- 5,4 -- 6.5,4 -- 7.5,4
  - 9.5,4 -- 10.5,4 -| U1B.+
  - 10.5,4 -- 10.5,2.5
  - 15,2.5 -- 15,4.21
  - U1B.out -- 15,4.21 -- 15.5,4.21
  - 17.5,4.21 -- 18.5,4.21
  - VR1.w -| U1B.-
  - 21,3.5 -- 22.5,3.5
  - 21,6 -- 22.5,6
notes:
  - text 12,7.6 blue: "MCP6002 PIN 5:+ PIN 6:- PIN 7:出力"
  - text 12,8.2 blue: "PIN 8:+3 V PIN 4:GND"
  - text 5.5,3.5 blue: "HOLD"
  - text 7.4,7.4 blue: "10 kΩ"
spice:
  U1B: vp=3 vn=0
```

</details>

- **ピークホールド**: D2 と C5 (1 µF) で増幅の出力の山を覚える。放電は R7 と Rs + Rh の並列 0.83 MΩ で、時定数 τ (タウ) は **0.83 秒**
- **判定**: U1B はコンパレータ。HOLD が VR1 の電圧を超えると PIN 7 が H になり LED が点く。信号が無いときの HOLD は
  VREF − D2 の順電圧 ≈ **1.09 V** なので、VR1 はそれより少し上 (約 1.2 V) に合わせる
- **ヒステリシス**: Rs (100 kΩ) と Rh (4.7 MΩ) で、点いたとき PIN 5 を 3 V × 100 k / 4.8 M **≈ 62 mV** 持ち上げる。境目で LED がちらつかない
- LED の電流は (3.0 − 1.9) V / 330 Ω **≈ 3.4 mA**
- 電源は**単 3 電池 2 本の 3 V** (標準の 5 V から外す)。50 Hz を 800 倍にする回路なので、AC アダプタや USB の電源だとハムで点いてしまう

## 実体配線図

検波器 (図4) は銅張り基板の小片、低周波部 (図5) はユニバーサル基板に組み、2 本の線 (IN・RTN) をより合わせてつなぐ。

**検波器をブレッドボードやユニバーサル基板に組まない理由**: 2.45 GHz では 2 pF が約 32 Ω に見える。隣の列やランドの間の容量が
ダイポールの隙間を短絡し、数 mm のリードもアンテナの長さ (28mm) に対して無視できない。低周波部は 340 Hz 以下なのでユニバーサル基板で足りる。

### 検波器の小片 (銅張り基板)

![銅張り基板の寸法図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/copper/33-microwave-oven-detector.svg)

<details><summary>図の元 (copper フェンス)</summary>

```copper
# 銅張り基板の寸法図 (tommie-fence の copper フェンス)
board:
  size: 30x22mm
  ground: none
title: 図4 検波器の小片 (片面の銅張り基板、部品面)
copper:
  B: pad 11.6,5.9 5.2x2mm
  NC: pad 13.2,3.3 2x1.6mm
  A: pad 18.4,5 5.2x2mm
  IN: pad 11.6,16 6x4mm
  RTN: pad 18.4,16 6x4mm
parts:
  D1: ic3/sot346 15,5 r270 mirror 1SS154
  R1: resistor 10.5,5.9 10.5,15 10k
  R2: resistor 19.5,5 19.5,15 10k
  C1: capacitor/1608 15,16 33p
  ARMB:
    type: device
    at: -18,5.5
    label: 腕 B 28mm
    pins: B
    face: right
  ARMA:
    type: device
    at: 48,5.5
    label: 腕 A 28mm
    pins: A
    face: left
  NEXT:
    type: device
    at: 15,34
    label: 図5 の基板へ
    pins: IN RTN
    face: top
wires:
  - ARMB.B -- 9.5,5.5 gray
  - ARMA.A -- 20.5,5.5 gray
  - NEXT.IN -- 11.6,17 green
  - NEXT.RTN -- 18.4,17 black
```

</details>

- 片面の銅張り基板を 30×22mm に切り、カッターで溝を切って島を 5 つ残す。**裏に銅のある両面基板は使わない** (裏の銅がアンテナを殺す)
- D1 (1SS154、SC-59) は印字 `BA` を上にして、**ピンが 2 本の側を左**に置く。左上のピン 1 は NC (島 NC。どこにもつながない)、左下のピン 2 がアノード (島 B)、
  右のピン 3 がカソード (島 A)
- 腕 B・腕 A のスズメッキ線は島 B・島 A に半田付けし、左右へまっすぐ 28mm 伸ばす。R1・R2 は腕と直角に下ろす
- C1 は 1608 のチップ (CH 特性)。島 IN と島 RTN の隙間 0.8mm をまたいで付ける
- 図の D1 は 3 ピンの IC の形 (`ic3`) で描いてある (ピン 2 → 島 B、ピン 3 → 島 A)

### 低周波部 (ユニバーサル基板)

**範囲の確認**: 電圧 3 V、電流は LED の 3.4 mA、信号は 340 Hz 以下。5×7cm (18×24 穴、1.6mm の FR-4) 1 枚に収まる。図は部品面から見た図。

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/perfboard/33-microwave-oven-detector.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 5x7cm
  h: 1.6mm
  material: FR-4
  slots: on
title: 図5 低周波部 (ユニバーサル基板 5×7cm、部品面)
parts:
  BAT:
    type: device
    at: -c6
    label: 単 3 ×2 (3 V)
    pins: + -
  SC:
    type: device
    at: -c11
    label: AD3 Scope CH2
    pins: 2+ 2-
  DET:
    type: device
    at: z2
    label: 図4 の基板から
    pins: IN RTN
  AD:
    type: device
    at: z6
    label: AD3 (W1・Scope CH1)
    pins: 1+ W1 GND 1-
  U1: dip8 k10 r90 MCP6002
  R9: resistor b5 f5 100k
  R10: resistor b2 f2 100k
  C6: capacitor/electrolytic e3 d3 10u
  C7: capacitor d8 a8 0.1u
  R5: resistor l3 i3 1k
  C3: capacitor/electrolytic h3 h2 10u
  R6: resistor i7 i4 1M
  C4: capacitor j7 j4 470p
  R4: resistor m6 m2 1M
  C2: capacitor/film o6 o4 0.1u
  R3: resistor q4 q1 470k
  Rt2: resistor t6 p6 100
  Rt1: resistor t5 x5 100k
  D2: diode g11 g14 1N4148
  R7: resistor c14 c18 1M
  C5: capacitor e16 e18 1u
  Rs: resistor q17 q13 100k
  Rh: resistor l12 p12 4.7M
  R8: resistor l11 i11 330
  LED: led i14 i15 red i=3.4mA vf=1.8V
  VR1: potentiometer/trimmer l15 m14 n15 10k
wires:
  - BAT.+ -- b6 red
  - b5 -- b6 red
  - b6 -- b7 red
  - b7 -- d7 red
  - d7 -- d8 red
  - d8 -- d10 red
  - d10 -- k10 red
  - k10 -- k15 red
  - k15 -- l15 red
  - BAT.- -- a7 black
  - a2 -- a3 black
  - a3 -- a7 black
  - a7 -- a8 black
  - a8 -- a12 black
  - a12 -- a18 black
  - a2 -- b2 black
  - d3 -- a3 black
  - a18 -- c18 black
  - c18 -- e18 black
  - e18 -- n18 black
  - n18 -- w18 black
  - w7 -- w8 black
  - w8 -- w9 black
  - w9 -- w18 black
  - n7 -- p7 black
  - p7 -- w7 black
  - p6 -- p7 black
  - w8 -- x8 black
  - AD.GND -- x8 black
  - i15 -- i16 black
  - i16 -- n16 black
  - n15 -- n16 black
  - n16 -- n18 black
  - SC.2- -- a12 black
  - w9 -- x9 black
  - AD.1- -- x9 black
  - f1 -- f2 orange
  - f2 -- f3 orange
  - f3 -- f5 orange
  - f3 -- e3 orange
  - f1 -- h1 orange
  - h1 -- h2 orange
  - h1 -- m1 orange
  - m1 -- q1 orange
  - m2 -- m1 orange
  - i3 -- h3 white
  - l3 -- l4 yellow
  - l4 -- l5 yellow
  - l5 -- l7 yellow
  - i4 -- j4 yellow
  - j4 -- l4 yellow
  - k7 -- j7 blue
  - j7 -- i7 blue
  - i7 -- h7 blue
  - h7 -- g7 blue
  - g7 -- g11 blue
  - SC.2+ -- g11 blue
  - m7 -- m6 green
  - m6 -- o6 green
  - o4 -- q4 green
  - q4 -- r4 green
  - r4 -- r2 green
  - DET.IN -- r2 green
  - DET.RTN -- t3 gray
  - t3 -- t5 gray
  - t5 -- t6 gray
  - AD.W1 -- x7 yellow
  - x7 -- x6 yellow
  - x6 -- x5 yellow
  - AD.1+ -- x6 orange
  - g14 -- g16 purple
  - g16 -- g17 purple
  - c14 -- g14 purple
  - e16 -- g16 purple
  - g17 -- q17 purple
  - n10 -- n11 white
  - n11 -- q11 white
  - q11 -- q12 white
  - q12 -- q13 white
  - p12 -- q12 white
  - l10 -- l11 pink
  - l11 -- l12 pink
  - i11 -- i14 pink
  - m10 -- m14 brown
```

</details>

- 上の a 行の黒い筋が GND。+3 V の赤い筋は b 行を 7 列まで進み、d 行へ下りて 10 列で U1 の PIN 8 (k10) へ下る。GND は右端の 18 列を下り、w 行で U1 の PIN 4 (n7) へ回る
- C7 (0.1 µF) は 8 列に立て、上のリードを GND の筋 (a8)、下のリードを +3 V の筋 (d8) に付ける
- 左の 1 列の橙が VREF。R9・R10・C6 (左上) で作り、C3・R4・R3 の端へ配る
- U1 (MCP6002) は 7 列と 10 列をまたぐ。左が上から PIN 1〜4、右が上から PIN 8〜5
- **線が交わる所は 2 か所** (図の半円。被覆線で跨ぐ): 増幅の出力 (青) が +3 V の 10 列を g10 で、LED と VR1 の GND (黒) が HOLD (紫) の 17 列を n17 で跨ぐ。
  ほかに R8 が k 行の +3 V の線を、Rh が m 行の PIN 6 の線を、部品の胴で跨ぐ。
  PIN 5・6・7 がこの順に並び、PIN 7 から PIN 5 へ Rh を戻すので、交わりを 0 にはできない
- 基板の外の箱は、上が電池と AD3 の CH2、下が検波器 (図4) と AD3 (W1・CH1)。電池と CH2 の + の線は a 行の GND の筋を 1 か所ずつ渡る
- **AD3 をつなぐのは机の上の試験のときだけ**。USB から 50 Hz のハムが回り込むので、電子レンジで試すときは AD3 の線を外す
- HOLD を見るときは CH2 の 2+ を c14 (R7 の左のピン) へ移す

図4・図5 のネットリストを合わせると、図2・図3 と同じつながりになる (IN と RTN が 2 枚の間の線)。

## 計器の設定

机の上の試験。電子レンジは使わず、W1 を検波の出力の代わりに入れる。電源は電池のまま。

| 計器 | 設定 |
| --- | --- |
| Wavegen W1 | Square・50 Hz・Amplitude 500 mV・Offset 0 V (±0.5 V)。Rt1・Rt2 で約 ±0.5 mV になる |
| Scope CH1 | W1 (TEST)。500 mV/div |
| Scope CH2 | U1 の PIN 1 (増幅の出力)。500 mV/div |
| Scope 時間軸 | 5 ms/div、トリガ CH1 の立ち上がり 0 V |

## 計器の画面

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/09-rf/scope/33-microwave-oven-detector.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図6 試験の方形波 W1 (CH1) と増幅の出力 (CH2)
time: 5ms/div
trigger: ch1 rising 0V
ch1: {wave: square 50Hz 0.5V, range: 500mV/div, position: 2div}
ch2: {wave: ch1 | gain 0.944 | hp 5.5ms | rc 0.6ms | offset 1.38V, range: 500mV/div, position: -4div}
measure: [vmax, vmin, vpp, freq]
```

</details>

CH2 は 1.38 V (VREF) を中心に、方形波の跳びのたびに約 ±0.6 V 振れて、数 ms で戻る。平らな部分が傾くのは低域 (約 30 Hz) を切っているため、
角が丸いのは 339 Hz の高域のため。図は 1 次の高域 (τ = 5.5 ms) と低域 (τ = 0.6 ms) で LTspice の波形に合わせた近似。

## 見るべき値

LTspice の値 (実機では測っていない)。

| 測る所 | 期待する値 |
| --- | --- |
| VREF (R9 と R10 の間) | 1.38 V (R3 が 2.4 µA を引くので 1.5 V より低い) |
| IN の直流 | 0.23 V (D1 の 0.18 V + R1・R2 の 0.05 V) |
| 増幅の出力 CH2、W1 = ±0.5 V | 最大 1.98 V・最小 0.78 V (1.20 Vpp)、50 Hz |
| HOLD、W1 = 0 / ±0.1 / ±0.2 / ±0.5 V | 1.09 / 1.14 / 1.26 / 1.57 V |
| LED、VR1 = 1.2 V | W1 が ±0.1 V で消え、±0.2 V で点く (IN で約 0.4 mVpp が境目) |
| 電源を入れた直後 | 約 3 秒 LED が点き、5 秒ほどで落ち着く (C3・C6 の充電) |
| W1 を止める | 約 1 秒で LED が消える (τ = 0.83 秒) |

**調整と実地**: 信号の無い所で VR1 を回し、LED が消える位置から少し先で止める。電子レンジにコップ 1 杯の水を入れて動かし、
扉の縁の近くでダイポールの向きを変えながら点く所を探す。**点く距離は測っていない**。漏れの上限は表面から 5cm で 5 mW/cm² で、BfS の測定では平均がその 1% ほど、30cm 離れると表面の 5〜10% に減る。
この回路が点くのは上限の 0.1% ほどからという見積りで、10〜40cm が目安 (アンテナと検波の効率を仮定した見積りで、±10 dB の幅がある)。次のことは確かめていない。

- **Wi-Fi のルーターの近くでも点くことがある**。ビーコンは約 0.1 秒ごとの短いパルスで、その高調波が 30〜340 Hz に入る
- **インバーター式の電子レンジ**は断続が浅い機種があり、反応が弱いかもしれない (電源の 2 倍の 100 / 120 Hz で脈動する機種なら帯域に入る)
- 誤って点くときは、AC のコードから離し、R6 を 470 kΩ に下げる (利得が約半分)

## LTspice での確かめ

デッキは `sim/33-microwave-oven-detector.cir` (時間波形) と `sim/33-microwave-oven-detector-ac.cir` (利得と帯域)。
2.45 GHz の検波そのものは対象外で、TEST から 50 Hz の方形波を入れた。1SS154 はデータシートの I<sub>F</sub>–V<sub>F</sub> の曲線から作った仮定
(I<sub>S</sub> = 2 nA・n = 1・R<sub>S</sub> = 10 Ω)、MCP6002 は GBW 1 MHz の 1 次のモデルで、どちらも実測の値ではない。

<details><summary>結果の表</summary>

| 項目 | 本文の計算値 | LTspice | 判定 |
| --- | --- | --- | --- |
| D1 のバイアス電流 | 2.4 µA | 2.44 µA (D1 の電圧 0.184 V) | 合う |
| VREF | — | 1.378 V | 表に書いた |
| 利得の山 | 1001 倍 | 904 倍 (91 Hz)。50 Hz で 835 倍・60 Hz で 870 倍・100 Hz で 902 倍 | 帯域の両端が近いので山が下がる。本文を「約 800 倍」にした |
| 帯域 (−3 dB) | 32〜339 Hz | 27〜307 Hz | ほぼ合う |
| TEST から IN | 1/1001 | 0.923/1000 (R3 と D1 の分圧が入る) | 合う |
| 増幅の出力、W1 = ±0.5 V | — | 最大 1.979 V・最小 0.777 V | 図6 は 1.99 V・0.772 V (近似) |
| LED が点く境目 | — | W1 = ±0.1 V で消灯・±0.2 V で点灯 (VR1 = 1.2 V) | 表に書いた |
| LED の電流 | 3.4 mA | 3.45 mA (LED のモデルは仮定) | 合う |

</details>

計算だけの値: ヒステリシス 62 mV、HOLD の時定数 0.83 秒、λ = 122mm。電波の強さから検波の電圧までと、点く距離は対象外。

## 部品

| 部品 | 値・型番 | メモ |
| --- | --- | --- |
| D1 | 1SS154 (ショットキー、SC-59) | UHF〜S バンドの検波用。端子間容量 0.8 pF。1N4148 や 1N60 では代わりにならない (容量が大きく、リードが長い) |
| D2 | 1N4148 | |
| U1 | MCP6002 (DIP8) | 1.8 V から動き、入出力がレール to レール。LM358 は 3 V では出力が 1.5 V までしか上がらない |
| R1・R2 / R3 / R5 / R8 | 10 kΩ / 470 kΩ / 1 kΩ / 330 Ω | |
| R4・R6・R7 / Rh | 1 MΩ / 4.7 MΩ | |
| R9・R10・Rs・Rt1 / Rt2 | 100 kΩ / 100 Ω | |
| C1 | 33 pF (1608、CH 特性) | |
| C2 / C5 / C7 | 0.1 µF (フィルム) / 1 µF / 0.1 µF | C2 は積層セラミックだと振動を拾うのでフィルム |
| C3・C6 / C4 | 10 µF (電解) / 470 pF | C3 の両端は同じ電位なので向きはどちらでもよい |
| VR1 | 半固定抵抗 10 kΩ | |
| LED | 赤 LED (V<sub>F</sub> 約 1.9 V) | |
| 電源 | 単 3 電池 2 本と電池ボックス (3 V) | 5 V にしない理由は上のとおり (ハム) |
| アンテナ | スズメッキ線 28mm を 2 本 | |
| 基板 | 片面の銅張り基板 30×22mm、ユニバーサル基板 5×7cm | |

## 出典

自作。1SS154 のピンの並び (1 = NC、2 = アノード、3 = カソード)・印字 `BA`・端子間容量は
[東芝のデータシート (1SS154、2007-11-01)](https://akizukidenshi.com/goodsaffix/1SS154.pdf)、MCP6002 のピンの並びは
[Microchip のデータシート (DS20001733L)](https://ww1.microchip.com/downloads/en/DeviceDoc/MCP6001-1R-1U-2-4-1-MHz-Low-Power-Op-Amp-DS20001733L.pdf) による。

参考: [トランジスタ技術 2026 年 12 月号「2.4GHz レクテナの製作」(冒頭の PDF)](https://toragi.cqpub.co.jp/wp-content/uploads/2612p122.pdf) (作るきっかけ。回路は別物)、
[BfS (ドイツ連邦放射線防護庁) Microwave ovens](https://www.bfs.de/EN/topics/emf/hff/sources/microwave/microwave.html) (漏れの上限 5 mW/cm²、測定の平均、距離での減り方)
