---
book: circuits
chapter: 6
id: 6-6
title: フライバックコンバータ (小型)
tier: 200
source: 自作
era: 今
---

# 6-6 フライバックコンバータ (小型)

6-2 では、コイルの電流を切った瞬間に高い電圧 (逆起電力) が出るのを見た。フライバックコンバータは、**その逆起電力を 2 次の巻線から取り出して、
電源とは違う電圧を作る**回路。スマートフォンの充電器 (AC アダプタ) の中身の多くがこの形で、1 次と 2 次が絶縁されている。

- **オンの間 (MOSFET が導通)**: 1 次の巻線に 5 V が掛かり、電流が直線で増えて、コアに磁気のエネルギーをためる。
  2 次にも電圧が出るが、向きが逆なので D2 は切れていて、2 次には電流が流れない
- **オフの間 (MOSFET が切れる)**: 1 次の電流が止まると、コアのエネルギーの行き場が 2 次だけになり、2 次の電圧が反転して D2 が導通し、CO と負荷 RL に電流を流す
- 2 次の巻き方の向きが大事。**2 次は巻き始め (B1) を GND に**つなぐ。逆にすると、オンの間に電流が流れる別の回路 (フォワード) になり、この題の数にならない

1 回のオンでためるエネルギーは ½ × L1 × I<sub>pk</sub>²、I<sub>pk</sub> = 5 V × t<sub>on</sub> / L1。毎回それを使い切る (電流が 0 に戻る) 使い方では、
出力の電力は ½ × L1 × I<sub>pk</sub>² × f で、負荷 RL に掛かる電圧はおよそ √(電力 × RL) に決まる。
信号発生器 W1 のデューティ (オンの割合) を変えると、出力の電圧が変わる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/06-transformers/circuit/06-flyback.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 フライバックコンバータ (T1 の 2 次は巻き始め B1 を GND へ)
parts:
  VCC: vcc 5,1 5V
  T1: transformer 7,3 20t-40t
  M1: nmos 5,6 2N7000
  G1: ground 5,7.5
  RG: resistor 2.5,6 3.5,6 100
  RGS: resistor 4,6.5 4,8 10k
  G2: ground 4,8
  W1: square 1.5,6 1.5,8 l=$\mathrm{W1}$
  G3: ground 1.5,8
  DC: diode 5,4.5 3.5,4.5 1N4148
  CC: capacitor 3.5,4.5 3.5,2.5 10n
  RC: resistor 2.5,4.5 2.5,2.5 10k
  D2: schottky 9.5,2 11,2 1N5819
  G4: ground 8.5,4.5
  CO: ecap 11,2 11,4 10u
  G5: ground 11,4
  RL: resistor 13,2 13,4 1.2k
  G6: ground 13,4
  M1V: voltmeter 6.5,6 6.5,8 l=$\mathrm{CH1}$
  G7: ground 6.5,8
  M2V: voltmeter 14.5,2 14.5,4 l=$\mathrm{CH2}$
  G8: ground 14.5,4
wires:
  - 5,1 -- 5,2
  - 5,2 -| T1.A1
  - T1.A2 -| 5,4.5
  - 5,4.5 -- M1.D
  - M1.S -- 5,7.5
  - 3.5,6 -- 4,6
  - 4,6 -- M1.G
  - 4,6 -- 4,6.5
  - 1.5,6 -- 2.5,6
  - 3.5,2.5 -- 3.5,1
  - 3.5,1 -- 5,1
  - 2.5,2.5 -- 3.5,2.5
  - 2.5,4.5 -- 3.5,4.5
  - T1.B1 -| 8.5,4.5
  - T1.B2 -| 9.5,2
  - 11,2 -- 13,2
  - 13,2 -- 14.5,2
  - 5,4.5 -- 6,4.5
  - 6,4.5 -- 6,6
  - 6,6 -- 6.5,6
style:
  grid: on
```

</details>

- 図1 の T1 は FT37-43 (フェライトのトロイダルコア) に 1 次 20 回・2 次 40 回を巻いた手巻きのトランス。巻き始めが A1 と B1 で、同じ向きに巻く (6-8 の極性の点)
- M1 (2N7000) が 1 次の巻線の下側をスイッチする。ゲートは W1 (0/5 V、50 kHz) から RG (100 Ω。Ω はオーム) で駆動し、RGS (10 kΩ) で W1 を外したときに切っておく
- DC・CC・RC は、1 次と 2 次の結合が完全でない分 (漏れ) のエネルギーでドレインが跳ね上がるのを抑えるクランプ。RC が CC のエネルギーを電源へ逃がす
- 2 次は D2 (ショットキー 1N5819) で整流し、CO (10 µF。µ はマイクロ) で平滑して RL (1.2 kΩ) へ。CH1 はドレイン、CH2 は出力
- T1 の 2 次の巻き始め B1 からの線は、B2 からの線と交わるが、交点に黒丸は無く、つながっていない

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/06-transformers/breadboard/06-flyback.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードに組む (T1 は手巻きのトロイダルトランス)
board: half
parts:
  AD:
    type: device
    at: top
    label: AD3 (Supplies 5V と Scope)
    pins: [V+, GND, 1+, 1-, 2+, 2-]
  AD1:
    type: device
    at: bottom
    label: AD3 (W1)
    pins: [W1]
  T1: transformer/toroid b6(A1) b9(A2) b18(B1) b21(B2) FT37-43 20t:40t
  M1: transistor h7 h8 h9 2N7000
  RG: resistor g4 g8 100
  RGS: resistor j8 -b8 10k cap=right:0,0.5
  DC: diode i9 i13 1N4148 cap=above
  CC: capacitor g13 g16 10n cap=above
  RC: resistor h13 h16 10k
  D2: schottky c21 c25 1N5819
  CO: capacitor/electrolytic d25(+) d28(-) 10uF v=25V
  RL: resistor b25 b29 1.2k
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - -t3 -- -b3 black
  - +t6 -- a6 red
  - e9 -- f9 white
  - j7 -- -b7 black
  - +t30 -- +b30 red
  - j16 -- +b16 red
  - -t18 -- a18 black
  - a28 -- -t28 black
  - a29 -- -t29 black
  - AD.1+ -- a9 orange
  - AD.1- -- -t10 black
  - AD.2+ -- a25 green
  - AD.2- -- -t26 black
  - AD1.W1 -- j4 yellow
```

</details>

図2 は上のブロックに T1 と 2 次の回路、下のブロックに M1 とゲート・クランプを置いた。

- 電源は AD3 の Supplies (V+ を 5 V)。上の + レールと − レールへ入れ、3 列と 30 列の線で下のレールへも渡す。
  電源の電流は約 13 mA (66 mW。LTspice の値) で、Supplies の範囲に収まる
- T1 は 4 本のピン (手巻きの線の端) を `b6` (A1)・`b9` (A2)・`b18` (B1)・`b21` (B2) に挿す。A1 は + レールへ、B1 は − レールへ
- **2N7000 は平らな面を手前にして左から S・G・D** (`h7`・`h8`・`h9`。2N7000 のピンの並びは資料で食い違うので、実物をテスターで確かめる)。
  D (9 列) は白の線で上の 9 列 (A2) へ。S は下の − レールへ。RGS は G から − レールへ縦に
- W1 (黄) は `j4` へ挿し、RG (`g4`–`g8`) でゲートへ
- クランプ: DC (`i9`–`i13`、カソードが 13 列)、CC (`g13`–`g16`)、RC (`h13`–`h16`)。16 列から下の + レールへ
- 2 次: D2 (`c21`–`c25`、カソードが 25 列)、CO (+ が 25 列、− が 28 列から − レールへ)、RL (`b25`–`b29`、29 列から − レールへ)
- Scope の 1+ (橙) はドレイン (`a9`)、2+ (緑) は出力 (`a25`)。1− と 2− は上の − レールへ
- **ブレッドボードの範囲**: ドレインの山は約 16 V (クランプあり、デューティ 20 %) で、ピーク 20 V 以下。1 次の電流の山は約 0.15 A で、1 穴 0.3 A 以下。
  **デューティを 30 % より上げない** (ドレインが 19 V を超え、20 V の範囲の縁に来る)。クランプを外さない

## 計器の設定

オシロには AD3 の Scope を使う。50 kHz のスイッチの波形と、出力の直流を見る題で、10 MHz より遅いから。

| 設定 | 値 |
| --- | --- |
| Wavegen W1 | Pulse (Square)、50 kHz、0〜5 V (振幅 2.5 V・オフセット 2.5 V)、デューティ 20 % |
| Scope CH1 (ドレイン、9 列) | DC、2 V/div、0 V を下から 1 目盛 |
| Scope CH2 (出力、25 列) | DC、2 V/div、0 V を下から 1 目盛 |
| Time | 5 µs/div (50 µs に 2.5 周期) |
| Trigger | CH1、立ち下がり、2.5 V |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/06-transformers/scope/06-flyback.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 ドレイン (CH1) は 4 µs のオンの後に 9 V へ跳ね、出力 (CH2) は約 7.8 V
time: 5us/div
trigger: ch1 falling 2.5V
ch1: {wave: "= 5V - 5V * step(sin(2 * pi * 50kHz * (t + 3us)) - 0.809) + 4.1V * step(sin(2 * pi * 50kHz * (t - 1.5us)) - 0.7071)", range: 2V/div, position: -3div}
ch2: {wave: dc 7.76V, range: 2V/div, position: -3div}
cursors: [0.5us, 4.5us]
measure: [vmax, vmin, avg]
```

</details>

図3 は LTspice の値で描いた想定の波形で、実測ではない。ドレインは、オンの 4 µs (0〜4 µs。カーソルの間隔 4 µs がその長さ) は 0 V 近く、オフになると 2 次の電圧の半分
(出力 7.8 V + D2 の 0.35 V を 2 で割った 4.1 V) が電源の 5 V に足されて約 9.1 V になる。2 次の電流が 0 になる (エネルギーを使い切る) と 5 V に戻る。
実際には、オフの瞬間に漏れのエネルギーで約 16 V の細い山が立ち、5 V に戻るところで揺れる (リンギング) が、ここでは描いていない。

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| T1 | 自作トランス (FT37-43 に手巻き) | 1 次 20 回 (約 140 µH)・2 次 40 回 (約 560 µH)。0.4 mm 前後のエナメル線。巻き始めをそろえる |
| M1 | N チャネル MOSFET | 2N7000 |
| RG | 抵抗 | 100 Ω |
| RGS | 抵抗 | 10 kΩ |
| DC | 小信号ダイオード | 1N4148 |
| CC | セラミックコンデンサ | 10 nF (103) |
| RC | 抵抗 | 10 kΩ |
| D2 | ショットキーダイオード | 1N5819 |
| CO | 電解コンデンサ | 10 µF・25 V |
| RL | 抵抗 (負荷) | 1.2 kΩ (1/4 W。消費 50 mW) |
| — | 電源 | 5 V (AD3 の Supplies の V+) |
| — | 信号源・計器 | AD3 の Wavegen W1 (ゲート)、Scope 1+/2+ |

L の値は FT37-43 の A<sub>L</sub> (350 nH/回²、許容差 ±25 %) からの目安。

## 見るべき値

1 次の電流の山 I<sub>pk</sub> = 5 V × 4 µs / 140 µH ≈ 0.143 A、1 回にためるエネルギー ½ × 140 µH × 0.143² ≈ 1.43 µJ、50 kHz で 71 mW。
損失が無ければ出力は √(71 mW × 1.2 kΩ) ≈ 9.3 V になる。実際は巻線・MOSFET・D2・クランプの損失で 7〜8 V になる。

| 測る所 | 期待する値 (LTspice) | 分かること |
| --- | --- | --- |
| 出力の電圧 (CH2、デューティ 20 %) | 約 7.8 V | 損失なしの計算 9.3 V より低い。効率 約 76 % |
| デューティ 10 % / 30 % のとき | 約 4.0 V / 約 11.5 V | デューティでほぼ比例して変わる (電流の山がオンの時間に比例) |
| ドレインのオフの間の平らな所 (CH1) | 約 9.1 V | 5 V + (出力 + D2) ÷ 巻数比 2 |
| ドレインの山 (CH1、細い山) | 約 16 V (30 % で 19 V) | 漏れのエネルギー。クランプが抑える |
| 1 次の電流の山 | 約 0.15 A | 5 V × t<sub>on</sub> / L1 |
| 電源の電流 (Supplies の V+) | 約 13 mA | 入力 66 mW、出力 50 mW |
| 出力のリップル (CH2 を AC で) | 約 18 mVpp | CO と RL |

RL を外す (負荷なし) と、ためたエネルギーの行き場が無くなり、出力が上がり続ける。**フライバックは負荷なしで動かさない** (CO と D2 の耐圧を超える)。
本物の電源は出力の電圧を測ってデューティを自動で下げる (帰還)。この題では W1 の手動のデューティがその代わり。

## LTspice での確かめ

`sim/06-flyback.cir` で図1 を 20 ms の過渡解析で走らせ、終わりの 2 ms で出力・ドレイン・電流を読んだ。デューティを 10・20・30 % に振った。
T1 の L は A<sub>L</sub> から、結合係数 0.95 と巻線の抵抗は仮定、2N7000 は 2-17 と同じ代用のモデル。実測ではない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 出力 (デューティ 20 %) | 約 7.8 V (損失なしの計算 9.3 V) | 7.76 V | 合う (計算との差は損失) |
| 出力 (10 % / 30 %) | 約 4.0 / 11.5 V | 4.00 / 11.50 V | 合う |
| 1 次の電流の山 (20 %) | 約 0.143 A (計算) | 0.145 A | 合う |
| ドレインの山 (20 % / 30 %) | 約 16 V / 19 V | 15.6 V / 19.2 V | 合う |
| 電源の電流 (20 %) | 約 13 mA | 13.3 mA | 合う |
| 効率 (20 %) | 約 76 % | 75.7 % | 本文の値は LTspice の読み |
| 出力のリップル (20 %) | 約 18 mVpp | 17.6 mVpp | 合う |

</details>

2 次の巻き方を逆 (B2 を GND) にしたモデルでは、出力は 7.6 V でも効率が 37 % に落ち、ドレインが 22 V まで上がった (同じデッキで L2 の向きだけを替えた)。
巻き始めを取り違えると、出力は出るが別の回路になる。

## 出典

自作。

参考: [フライバックコンバータ (Wikipedia 英語版: Flyback converter)](https://en.wikipedia.org/wiki/Flyback_converter)、[2N7000 データシート (Vishay 70226)](https://www.vishay.com/docs/70226/70226.pdf)、[1N5817〜1N5819 データシート (Vishay 88525)](https://www.vishay.com/docs/88525/1n5817.pdf)
