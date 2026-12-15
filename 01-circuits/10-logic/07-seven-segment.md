---
book: circuits
chapter: 10
id: 10-7
title: 7 セグメントとデコーダ (4511)
tier: 100
source: 自作
board: PF
---

# 10-7 7 セグメントとデコーダ (4511)

7 セグメント LED は、8 の字に並んだ 7 本の棒 (セグメント a〜g) の LED を点け分けて
数字を表す表示器。2 進数のままでは人が読みにくいので、数字の形に直す IC (デコーダ) を
間に入れる。

CD4511 は、2 進数 4 桁で表した 0〜9 (BCD: 10 進の 1 桁を 2 進数 4 桁で表す形) を、
7 セグメントの「0〜9 の形」に変換する IC。10-4 のバイナリカウンタの出力をここへ
つなげば、数字がそのまま見える表示器になる。この題ではまず、スイッチで直接 BCD を
入れてデコーダ単体の働きを確かめる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/10-logic/circuit/07-seven-segment.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 CD4511でBCDを7セグメントに変換する
parts:
  VCC: vcc 17,1 5V
  SWA: switch 17,1 17,3 l=$\mathrm{SW}_\mathrm{A}$
  RpdA: resistor 17,3 15,3 10k
  GA: ground 15,3
  VCC: vcc 13,1 5V
  SWB: switch 13,1 13,3 l=$\mathrm{SW}_\mathrm{B}$
  RpdB: resistor 13,3 11,3 10k
  GB: ground 11,3
  VCC: vcc 9,1 5V
  SWC: switch 9,1 9,3 l=$\mathrm{SW}_\mathrm{C}$
  RpdC: resistor 9,3 7,3 10k
  GC: ground 7,3
  VCC: vcc 5,1 5V
  SWD: switch 5,1 5,3 l=$\mathrm{SW}_\mathrm{D}$
  RpdD: resistor 5,3 3,3 10k
  GD: ground 3,3
  U1: ic 20,8 CD4511B
  VCC: vcc 20,4 5V
  GU1: ground 20,11
  Ra: resistor 36,11 36,13 330
  Rb: resistor 34,11 34,13 330
  Rc: resistor 32,11 32,13 330
  Rd: resistor 30,11 30,13 330
  Re: resistor 28,11 28,13 330
  Rf: resistor 26,11 26,13 330
  Rg: resistor 24,11 24,13 330
  DS1: seg7 41,17
  GCOM: ground 38,20
wires:
  # 電源: VDD (PIN 16)・LT (PIN 3)・BL (PIN 4) を +5V、VSS (PIN 8)・LE (PIN 5) を GND へ
  - U1.VDD |- 19.5,4
  - U1.LT |- 20,4
  - U1.BL |- 20.5,4
  - 19.5,4 -- 20,4 -- 20.5,4
  - U1.VSS |- 20,11
  - U1.5 |- 20.5,11
  - 20,11 -- 20.5,11
  # 入力: SWA〜SWD から BCD の A〜D へ (D が最も左)
  - U1.INA -| 17,3
  - U1.INB -| 13,3
  - U1.INC -| 9,3
  - U1.IND -| 5,3
  # 出力 a〜g: 下りて電流制限の抵抗 (Ra〜Rg) を通り、DS1 へ
  - U1.Oa -| 36,11
  - 36,13 |- DS1.a
  - U1.Ob -| 34,11
  - 34,13 |- DS1.b
  - U1.Oc -| 32,11
  - 32,13 |- DS1.c
  - U1.Od -| 30,11
  - 30,13 |- DS1.d
  - U1.Oe -| 28,11
  - 28,13 |- DS1.e
  - U1.Of -| 26,11
  - 26,13 |- DS1.f
  - U1.Og -| 24,11
  - 24,13 |- DS1.g
  - DS1.COM1 -| 38,20
  - DS1.COM2 -| 38,20
notes:
  - text 1,21 small left: "VDD は PIN 16 (+5V)、VSS は PIN 8 (GND)"
  - text 1,22 small left: "LT (PIN 3)・BL (PIN 4) は +5V、LE (PIN 5) は GND に固定"
style:
  grid: off
  pitch: 1.2
```

</details>

- SWA〜SWD が BCD の A (LSB、1 の位)〜D (MSB、8 の位)。開けると 0、閉じると 1
  (プルダウン抵抗が、開いたときの入力を 0 V に決める)
- LT̄ (PIN 3) と BĪ (PIN 4) は +5 V に固定する。どちらも負論理 (10-2) の検査用のピンで、
  LT̄ を GND に落とすと全セグメント点灯 (ランプテスト)、BĪ を GND に落とすと全消灯になる。
  ここでは使わないので無効にする
- LE (PIN 5) は GND に固定する。LE = 0 の間は、今の BCD がそのまま表示に出る (素通し)。
  LE を H にすると、そのときの表示のまま固定される (ラッチ、10-2)。10-5 の D フリップ
  フロップがクロックの立ち上がりの瞬間にだけ値を取り込むのに対し、LE は L の間ずっと
  素通しにする点が違う
- 4511 は BCD が 10〜15 (1010〜1111) のとき、どのセグメントも点けない
  (無効なコードとして空白にする)。数字の表示に絞った 4511 ならではの性質
- 出力 (PIN 9〜15、セグメント a〜g) は H で点灯させる向きに電流を出す。そのため DS1 は
  コモンカソード (全セグメントの LED のカソードを共通のピン COM1・COM2 にまとめた品) を使い、
  COM を GND へつなぐ。コモンアノード品 (アノードが共通) では向きが逆で点かない
- セグメントは 1 本ずつが LED なので、1-1 の LED と同じく電流を決める抵抗が要る。
  出力ごとに Ra〜Rg (330 Ω (オーム)) を 1 本ずつ直列に入れる (図1 の中ほどの 7 本)。抵抗を
  省いて直結すると、電流を決めるものが 4511 の出力の内部だけになり、セグメントと
  4511 の両方に無理な電流が流れる
- 4511 の出力は、H のとき電源の 5 V より 1 V 弱低い。データシートの典型値は、
  5 V 電源で 5 mA を流したとき 4.25 V、10 mA で 4.10 V なので、ここでは V<sub>OH</sub> ≈ 4.2 V とする。
  セグメントの順方向電圧 V<sub>F</sub> は、赤の 7 セグメントで約 2.0 V (使う品のデータシートで
  確かめる)。1 セグメントの電流は
  I = (V<sub>OH</sub> − V<sub>F</sub>) / R = (4.2 V − 2.0 V) / 330 Ω ≈ 6.7 mA (計算値)。
  5〜10 mA の範囲に入る。出力が落ちないと仮定して 5 V で見積もっても
  (5 V − 2.0 V) / 330 Ω ≈ 9.1 mA で、10 mA を超えない。330 Ω は E24 の値
- 電流がいちばん多いのは「8」を出して 7 セグメントが全部点くときで、
  7 × 6.7 mA ≈ 47 mA (5 V で見積もっても 7 × 9.1 mA ≈ 64 mA)。プルダウン抵抗の 4 本
  (閉じたとき 1 本 0.5 mA) を足しても 70 mA に届かない。4511 の 1 出力あたりの
  上限 25 mA にも十分余裕がある。基板に組んだときの電流の扱いは、図2 の説明に書く

## 実体配線図

出力が 7 本 (a〜g) あり、ブレッドボードでは線が重なって追えない。配線が多いので perfboard に組む。
7 セグメントの 7 本の線は、ピンの並びの向きが U1 と逆なので、そのままでは交差が避けられない。
電流は約 50 mA (5 V で約 0.25 W) で、USB 給電の AD3 の Supplies の目安 (2 レールで 1 W、5 V で 200 mA) には収まる。
ただしこの題の計器はテスターだけで、AD3 の計器を使わない。そこで電源は別の 5 V (USB アダプタ) にし、AD3 は図に入れない。

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/10-logic/perfboard/07-seven-segment.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
unused: [DS1.dp]
title: 図2 perfboard に組む (部品面と半田面。電源は USB アダプタ)
board:
  size: 9x7cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
style:
  back: on
parts:
  PSU:
    type: device
    at: c-1
    label: 5V USB アダプタ
    pins: [+5V, GND]
  U1: dip16 s17 r90 CD4511B
  DS1: seg7 z15
  Rf: resistor t16 v16 330
  Rg: resistor w15 y15 330
  Ra: resistor t14 v14 330
  Rb: resistor w13 y13 330
  Rc: resistor t12 v12 330
  Rd: resistor w11 y11 330
  Re: resistor t10 v10 330
  SWB: switch c21 f21
  RpdB: resistor g21 g18 10k
  SWC: switch n15 k15
  RpdC: resistor k14 h14 10k
  SWD: switch c12 f12
  RpdD: resistor f11 f8 10k
  SWA: switch c6 f6
  RpdA: resistor f5 f2 10k
notes:
  - text aa17: DS1 5161AS
wires:
  # 電源 (+ は左の縁の C 列と上の 25 行、GND は下の 2 行)
  - PSU.+5V -- c2 red
  - c2 -- c6 red
  - c6 -- c12 red
  - c12 -- c21 red
  - c21 -- c25 red
  - c25 -- n25 red
  - n25 -- s25 red
  - s25 -- s17 red
  - n25 -- n15 red
  - n15 -- p15 red
  - p15 -- p14 red
  - PSU.GND -- d2 black
  - d2 -- f2 black
  - f2 -- g2 black
  - g2 -- p2 black
  - p2 -- ab2 black
  - ab2 -- ae2 black
  - ae16 -- ae2 black
  - ab16 -- ae16 black
  - ab15 -- ab16 black
  - ab9 -- ab2 black
  # LE と VSS を GND へ
  - p13 -- h13 black
  - h13 -- g13 black
  - g13 -- g8 black
  - g8 -- g2 black
  - p10 -- p2 black
  - g18 -- g13 black
  - h14 -- h13 black
  - f8 -- g8 black
  # 入力
  - f21 -- g21 gray
  - g21 -- m21 gray
  - m21 -- m17 gray
  - m17 -- p17 gray
  - p16 -- k16 pink
  - k16 -- k15 pink
  - k15 -- k14 pink
  - "f12 -- p12 #00aaaa"
  - "f12 -- f11 #00aaaa"
  - "p11 -- h11 #c8a000"
  - "h11 -- h6 #c8a000"
  - "h6 -- f6 #c8a000"
  - "f6 -- f5 #c8a000"
  # 出力
  - s16 -- t16 yellow
  - s15 -- w15 orange
  - s14 -- t14 green
  - s13 -- w13 blue
  - s12 -- t12 purple
  - s11 -- w11 brown
  - s10 -- t10 white
  - v16 -- aa16 yellow
  - aa16 -- aa15 yellow
  - y15 -- z15 orange
  - v14 -- ac14 green
  - ac14 -- ac15 green
  - y13 -- ad13 blue
  - ad13 -- ad15 blue
  - v12 -- ac12 purple
  - ac12 -- ac9 purple
  - y11 -- aa11 brown
  - aa11 -- aa9 brown
  - v10 -- y10 white
  - y10 -- y9 white
  - y9 -- z9 white
```

</details>

- ユニバーサル基板は 7×9 cm (1.6mm の FR-4) を横に置く。5×7 cm は、外周の 1 穴と電源の筋を残すと、入力の 4 組と出力の 7 本を線が重ならない間隔で置けない。
  番地は基板の刷りどおりで、英字が列 (左から A〜AE、縁の銅箔は左が 0、右が AF)、数字が行 (下から 1〜26)。
  左から入力 (スイッチと 10 kΩ)・U1・Ra〜Rg・DS1 の順に並べ、信号が左から右へ流れる
- U1 (CD4511B) は縦に立てて切り欠きを上にする。左の P 列が上から PIN 1 (INB、P17)〜PIN 8 (VSS、P10)、右の S 列が上から PIN 16 (VDD、S17)〜PIN 9 (Oe、S10)
- 電源は左下の 5 V USB アダプタ。+5 V (赤) は左の縁の C 列を C2 から C25 まで上り、25 行を右へ運んで S 列を VDD (S17) へ下りる。
  途中の N25 から N 列を N15 まで下ろし、LT・BL (P15・P14) へ配る。スイッチの + の側は、SWB・SWD・SWA が C 列 (C21・C12・C6)、SWC が N 列の下の端 (N15)
- GND (黒) は下の 2 行 (D2〜AE2)。LE (P13) は 13 行を左へ G13 まで出て、G 列を G2 まで下る。VSS (P10) は P 列を P2 へ下る。
  プルダウンの下のピンは、RpdB (G18) が G 列を G13 へ、RpdC (H14) が H13 へ、RpdD (F8) が G8 へつなぎ、RpdA (F2) は 2 行に直に挿す。
  DS1 の COM2 (AB15) は AB16 から 16 行を右へ出て AE 列を下り、COM1 (AB9) は AB 列を下って、どちらも 2 行へ
- 入力のスイッチは左の縁に寄せ、スイッチと 10 kΩ の間 (節) から色の付いた線で U1 の入力へ運ぶ。
  灰 (INB) は SWB (C21〜F21) の節から 21 行を M21 まで、M 列を M17 まで下って P17 へ (RpdB は G21〜G18)。
  桃 (INC) は SWC (K15〜N15) の節 K15 から K16 を通り、16 行を P16 へ (RpdC は K14〜H14)。
  水色 (IND) は SWD (C12〜F12) の節 F12 から 12 行を P12 へ (RpdD は F11〜F8)。
  金 (INA) は SWA (C6〜F6) の節 F6 から H6 へ、H 列を H11 まで上って 11 行を P11 へ (RpdA は F5〜F2)
- 出力 Ra〜Rg は、U1 の右の列から 1 行ずつ右へ出る。隣の行の字が重ならないよう、Rf・Ra・Rc・Re と Rg・Rb・Rd を 2 列にずらして置いた。
  線は実物の被覆の色で描き分ける (f 黄・g 橙・a 緑・b 青・c 紫・d 茶・e 白)
- DS1 は 5161AS (コモンカソード)。上の列 (15 行) が左から g・f・COM2・a・b (Z15〜AD15)、下の列 (9 行) が左から e・d・COM1・c・dp (Z9〜AD9)。dp は使わない (`unused:` に並べて、ERC の「つながっていない」から外した)
- DS1 のピンは上と下の 2 列だけで、間の穴は空いている。a・b・c・d の 4 本は半田面で DS1 の下を通し、
  上の列の a・b と下の列の c・d のピンへ運ぶ。f・g・e は DS1 の外を通る
- 跨ぎは、どれも信号の線が電源の枝を被覆線で跨ぐ所。灰 (INB) と桃 (INC) が N 列の + (LT・BL への枝) を、
  水色 (IND) と金 (INA) が G 列の GND (LE からの線) を跨ぐ。
  入力のピンの間に LT・BL (+) と LE (GND) が挟まっているので、このピンの並びでは入力の線がこの 2 本を跨ぐ
- ユニバーサル基板を流れる電流は、セグメント 7 本で最大約 47 mA (回路図の見積もり)、プルダウンで約 2 mA で、合計は 50 mA 前後
  (5 V で見積もっても 7 × 9.1 mA ≈ 64 mA)。perfboard の範囲 (1 本の線・ランドごとに 500 mA、ユニバーサル基板全体で 2A) には余裕で収まる。
  USB アダプタは 500 mA 以上のものを使う

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| U1 | BCD → 7 セグメント デコーダ | CD4511 (DIP-16) |
| DS1 | 7 セグメント LED (赤、コモンカソード) | 5161AS など。V<sub>F</sub> 約 2.0 V |
| Ra〜Rg | 抵抗 (1/4 W)、セグメントの電流制限 | 330 Ω × 7 本 |
| RpdA〜RpdD | 抵抗 (1/4 W)、プルダウン | 10 kΩ × 4 本 |
| SWA〜SWD | スライドスイッチかトグルスイッチ | 4 個 |
| — | 電源 | 5 V の USB アダプタ (500 mA 以上)。計器はテスターだけで AD3 を使わないので、電源も USB アダプタにする |

## 計器の設定

計器はテスターだけ。電源は 5 V の USB アダプタで、AD3 は使わない (計器の役が無いため)。
スイッチで決めた BCD を 7 セグメントの形に直す回路は、時間で動かず、
入力の組で表示が決まるので、オシロやロジックの画面は付けない (見るのは表示器の形と、テスターで測る電圧)。
テスターの直流電圧レンジで、Ra など抵抗の両端を測る。

## 見るべき値

| D C B A | 10進 | 表示 |
| --- | --- | --- |
| 0 0 0 0 | 0 | **0** |
| 0 0 0 1 | 1 | **1** |
| 0 1 0 0 | 4 | **4** |
| 1 0 0 1 | 9 | **9** |
| 1 0 1 0 | 10 | **空白** (無効なコード) |
| 1 1 1 1 | 15 | **空白** (無効なコード) |

スイッチは閉じると 1。10 進で 9 まではふつうの数字の形、10 以上はセグメントが全部消える。
点いているセグメントの抵抗 (Ra など) の両端をテスターの直流電圧レンジで測ると約 2.2 V で、
330 Ω で割ると約 6.7 mA (計算値) になる。
LE を GND から外して +5 V につなぎ替えてから BCD を変えると、表示は変わらないままになる
(直前の値を保持している)。

## LTspice での確かめ

CD4511 のデコード (BCD → 7 セグメント) は SPICE の対象外で、データシートの真理値表のとおり。出力段だけを `sim/07-seven-segment.cir` に置いた (出力抵抗 100 Ω の仮定、LED は仮定のモデル。実測ではない)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 点いているセグメントの抵抗 (330 Ω) の両端 | 約 2.2 V | 2.31 V | 合う (出力抵抗の仮定で 1 割ほど動く) |
| セグメントの電流 | 約 6.7 mA | 7.0 mA | 合う |

</details>

## 出典

自作。

参考: [TI CD4511B データシート](https://www.ti.com/lit/ds/symlink/cd4511b.pdf)、[7セグメントディスプレイ (Wikipedia)](https://ja.wikipedia.org/wiki/7セグメントディスプレイ)、[デコーダ (Wikipedia)](https://ja.wikipedia.org/wiki/デコーダ)
