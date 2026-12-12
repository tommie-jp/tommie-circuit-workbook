---
book: analog-discovery
chapter: 9
id: 9-6
title: "Tracer でトランジスタの Ic–Vce 曲線"
tier: 100
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 9-6 Tracer でトランジスタの Ic–Vce 曲線

WaveForms の **Tracer** (Curve Tracer) は、ベース電流 Ib を数段階に自動で振り
ながら Vce を掃引し、Ic–Vce の特性曲線を家族 (ファミリー) で描いてくれる計器。
AD3 の仕様書 (Specifications) の対応する計器の一覧に Tracer が載っている。ここでは
専用アダプタ (Digilent の Transistor Tester Adapter) を使わず、Rb・Rs だけの
自作の基準回路で Tracer 相当のことを**手動で**確かめる。Ib を固定して
Vce だけを掃引する「手動の 1 本」を、Ib を替えて何度か繰り返す。
2-13 でダイオードの順方向特性を XY 表示で描いたのと同じ考え方を、3 端子に
広げたもの。Tracer (自動) はこれを自動でまとめて重ねて描いてくれる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/09-amplifiers/circuit/06-tracer-ic-vce.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 Vce を掃引し、Ib を数段階に固定して測る (アダプタ無しのやり方)
parts:
  AD:
    type: device
    at: 1,2
    turn: mirror
    label: Analog Discovery
    pins: [GND, 1-, 2-, 1+, W1, 2+, V+]
  Rb: resistor 5,2.75 5,5 220k
  Q1: npn 9,6 2SC1815
  Rs: resistor 15,3 18,3 100
  G1: ground 21,6
wires:
  - AD.V+ -- 5,2.75
  - 5,5 |- Q1.B
  - AD.W1 -| 15,3
  - AD.2+ -| 15,3
  - 18,3 |- Q1.C
  - AD.2- -| 18,3
  - AD.1+ -| 18,3
  - Q1.E -| 21,6
  - AD.1- -| 21,6
  - AD.GND -| 21,6
```

</details>

- Rb (220 kΩ (キロオーム)) がベース電流を決める。Vcc = 5 V、Vbe ≒ 0.7 V とすると
  Ib = (5 − 0.7) / 220 k ≒ 19.5 µA (マイクロアンペア)。**別の値に差し替えて Ib を数段階に振る**
  (下の表)
- W1 は 0〜5 V の三角波 (Offset 2.5 V、振幅 2.5 V) にして、コレクタ側を
  Rs (100 Ω、電流検出用) 経由で掃引する。CH2 (2+/2−) が Rs の両端 (Ic に比例)、CH1 (1+/1−) がコレクタの対 GND 電圧 (Vce)。CH1 を X に取れるように 2-13 と同じ割り当てにした
- Rs は 6-1 などと同じ「基準抵抗」の考え方 — Ic = (CH2 の読み) / Rs。Ic は最大 8.6 mA なので、
  Wavegen の DC 電流の上限 (AD3 は 30 mA) に収まる。W1 の 0〜5 V は AD3 の出力範囲 ±5 V の内側

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/09-amplifiers/breadboard/06-tracer-ic-vce.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  Rb: resistor g6 g10 220k
  Q1: transistor h10(B) h11(C) h12(E) 2SC1815
  Rs: resistor c5 c11 100
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, W1, 2+, 2-, 1+, 1-]
wires:
  - AD.V+ -- +t2 red
  - AD.GND -- -t3 black
  - AD.W1 -- a5 yellow [h-10]
  - AD.2+ -- b5 orange [h10]
  - AD.2- -- a11 white [h27]
  - AD.1+ -- b11 purple [h10]
  - AD.1- -- -t13 black
  - e11 -- f11 gray
  - j6 -- +b6 red
  - g12 -- g14 black
  - j14 -- -b14 black
  - +t16 -- +b16 red
  - -t17 -- -b17 black
```

</details>

- Q1 の実際のピンの並びは平らな面を見て E・C・B。図のとおり左から B・C・E
  (h10〜h12) に挿すには平らな面を奥 (a〜e 側) に向ける (9-1 と同じ 2SC1815)。
  Q1 と Rb (g6〜g10、電源側を +b へ) は下ブロックに置き、コレクタ (11 列) だけを
  溝越しの灰の線 (`e11 -- f11`) で上ブロックの Rs へ渡す。エミッタ (12 列) は
  `g12 -- g14` で横へ逃がしてから −b へ落とす
- Rb を差し替えるたびに、その先の配線はそのまま (220 k → 470 k → 100 k の
  順に挿し替えるだけでよい)

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Tracer (自動、AD3) | DUT 種別 = NPN トランジスタ、Ib を 3 段階 (自動)、Vce 掃引 0〜5 V |
| 専用アダプタ無しの手動法 (この題の回路) | Wavegen: W1 Triangle、Offset 2.5 V、振幅 2.5 V、10 Hz (ゆっくり)。Scope: XY モード (X = CH1 = Vce、Y = CH2 = Rs の両端)。Rb を差し替えて 3 回繰り返す |

計器は Analog Discovery 3 の Supplies (V+ = 5 V。Ib の電流は数十 µA、Ic は最大 8.6 mA でUSB 給電の Supplies の目安 (2 レールで 1 W、5 V で 200 mA)に収まる)、Wavegen、Scope。

手動法の XY 画面 (Rb = 220 kΩ の 1 本) を図3 に示す。W1 の 0〜5 V の三角波から Rs の電圧降下 (3.91 mA × 100 Ω = 0.39 V) を引いた Vce は 0〜約 4.6 V の範囲を往復するので、X は 0〜4.6 V。
Y は Rs の両端で、Ic × 100 Ω = 3.91 mA × 100 Ω = 0.391 V の高さで頭打ち。立ち上がりは 0.2 V 付近 (飽和領域) で膝になる。
図の曲線は、図4 と同じ膝の丸みのモデル (Ic = 3.91 mA × (1 − e<sup>−Vce/0.0667 V</sup>)) を Y = 100 Ω × Ic にして描いた計算値。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/09-amplifiers/scope/06-tracer-ic-vce.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 Rb = 220 kΩ の Ic–Vce 曲線 (X = Vce、Y = Rs の電圧)
view: xy
ch1: {wave: triangle 10Hz 2.3V offset 2.3V, range: 1V/div, position: -2.5div}
ch2: {wave: = 0.391V * (1 - exp(-ch1 / 66.7mV)), range: 100mV/div, position: -2div}
xy: ch1 ch2
```

</details>

Rb を 470 kΩ・100 kΩ に差し替えると、頭打ちの高さが Y = 0.183 V・0.860 V になる (上の Ic × 100 Ω)。

## 見るべき値

計算値。Vcc = 5 V、Vbe = 0.7 V、hFE = 200 と仮定 (9-1 と同じ仮定)。
Vce が十分大きい領域では Ic ≒ hFE × Ib で頭打ちになるとみなす。

| Rb | Ib (計算値) | Ic = hFE × Ib (計算値) |
| --- | --- | --- |
| 470 kΩ | 9.15 µA | 1.83 mA |
| 220 kΩ | 19.55 µA | 3.91 mA |
| 100 kΩ | 43.0 µA | 8.60 mA |

**Vce が小さい所 (0〜0.2 V 付近、飽和領域)** では、Ic は Vce にほぼ比例して
立ち上がり、Vce ≒ 0.2 V (2SC1815 の代表的な Vce(sat)) を超えたところから
上の表の値でほぼ平らになる — これが Ic–Vce 曲線の「膝」。**Ib を変えるたびに
この平らな部分の高さが変わり、間隔がほぼ等しければ hFE がほぼ一定**だと
確かめられる。Tracer 計器 (AD3) ならこの 3 本
(またはもっと細かい段階) を自動で重ねて 1 枚の図にしてくれる。

3 本を 1 枚に重ねた形を計算で描く。膝の丸みは Vce が 0.2 V で平らな値の 95 % に
届くように置いたモデルで、平らな所の高さが上の表の hFE × Ib。

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/09-amplifiers/graph/06-tracer-ic-vce.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図4 平らな所が 1.83・3.91・8.60 mA に並ぶ (hFE 200 のモデル)
x: 電圧 Vce V 0..5
y: コレクタ電流 Ic mA 0..10
lines:
  Rb 470 kΩ mA: 1.83*(1-exp(-x/0.0667))
  Rb 220 kΩ mA: 3.91*(1-exp(-x/0.0667))
  Rb 100 kΩ mA: 8.60*(1-exp(-x/0.0667))
notes:
  - band 0 0.2
  - mark 2.5
```

</details>

分かること:

- 塗った帯 (0〜0.2 V) が飽和領域。Vce が 0.2 V を越えると、Ic は Vce によらずほぼ一定 (横に平ら) になる
- 平らな所の高さの比 (1.83 : 3.91 : 8.60) が Ib の比と同じなら hFE は一定。実物では
  アーリー効果で平らな所が右上がりに少し傾く

## LTspice での確かめ

`sim/06-tracer-ic-vce.cir` で図1 を直流で解いた (W1 を 0〜5 V に掃引、R<sub>b</sub> = 100 kΩ・220 kΩ・470 kΩ)。
Q1 は `09-rf/sim/agc.cir` と同じ 2SC1815 のモデル (BF だけ 200 にして本文の hFE 200 にそろえた)。**仮定で、実測の値ではない**。
Tracer 計器の設定と専用アダプタの要否は、この題では確かめていない (本文の注記のとおり。LTspice の対象外)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| I<sub>b</sub> (470・220・100 kΩ) | 9.15・19.55・43.0 µA | 9.2・19.6・43.0 µA | 合う |
| 平らな所の I<sub>c</sub> (V<sub>ce</sub> = 2.5 V) | 1.83・3.91・8.60 mA | 1.86・3.90・8.30 mA | 合う (100 kΩ は大電流側で hFE が少し下がる) |
| V<sub>ce</sub> の最大 (220 kΩ) | 約 4.6 V (5 V − 0.39 V) | 4.60 V | 合う |
| V<sub>ce</sub> = 0.2 V での I<sub>c</sub> (平らな所に対して) | 95 % (モデルの置き方) | 83 % (220 kΩ)、73 % (100 kΩ)、87 % (470 kΩ) | 膝はもっとなだらか。平らになるのは V<sub>ce</sub> が 0.5〜1 V から |
| V<sub>ce</sub> 1 V から 2.5 V での I<sub>c</sub> の増え | ほぼ平ら (アーリー効果で右上がり) | 220 kΩ で 3.84 → 3.90 mA (+1.5 %) | 合う |

</details>

図3・図4 の膝は本文のモデル (V<sub>ce</sub> = 0.2 V で 95 %) で描いてあり、実物 (と LTspice のモデル) の膝はこれより右へ寄る。

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Tracer の節)。AD3 が Tracer を持つことは
[Analog Discovery 3 Specifications](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
による (Tracer の設定や、専用アダプタが必要かどうかは、この題では確かめていない: **未確認**)。
専用アダプタ無しの手動法は 2-13
(ダイオードの順方向特性を XY で描く) と同じ考え方の応用。
