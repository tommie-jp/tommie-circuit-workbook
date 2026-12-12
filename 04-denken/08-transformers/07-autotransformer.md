---
book: denken
chapter: 8
id: 8-7
title: 単巻変圧器 — 分路巻線と直列巻線
tier: 200
source: 自作
board: BB
---

# 8-7 単巻変圧器 — 分路巻線と直列巻線

1 次と 2 次で巻線の一部を共用する変圧器を**単巻変圧器**という。共用する部分を**分路巻線**、
2 次だけが通る残りを**直列巻線**と呼ぶ。電圧比が 1 に近いとき、同じ電力を送るのに要る巻線の
大きさ (自己容量) が普通の変圧器より小さく済む。フェライトのリング (FT37-43) に分路巻線 40 回と
直列巻線 20 回を巻いて直列につなぎ、1 V を 1.5 V に上げる単巻変圧器を作って、電圧・電流・容量の比を測る。

8-1〜8-6 の小型トランス (10 kΩ (キロオーム):8 Ω (オーム)) は巻数比が 35 と大きく、単巻にしても得が見えないので、
この題では巻数を自分で決められるリングを使う。リングは 1 kHz ではインダクタンスが足りないので、500 kHz で駆動する。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| a = V2 / V1 = (N_A + N_B) / N_A | 昇圧の比。N_A は分路巻線、N_B は直列巻線の巻数。40 回 + 20 回なら a = 1.5 |
| I1 / I2 = a | 電流は電圧の逆の比 (損失を無視) |
| I_A = I1 − I2 = (a − 1) I2 | 分路巻線に流れるのは 1 次と 2 次の電流の差だけ |
| 自己容量 = (V2 − V1) × I2 | 巻線の大きさを決める容量。直列巻線の電圧 × 電流 (分路巻線の V1 × I_A と同じ) |
| 線路容量 = V2 × I2 | 負荷に送る容量 (負荷容量)。普通の変圧器ならこれがそのまま自己容量 |
| 自己容量 / 線路容量 = (V2 − V1) / V2 = 1 − 1/a | a = 1.5 なら 1/3。a が 1 に近いほど小さい |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/circuit/07-autotransformer.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 単巻変圧器の回路 (分路巻線 40 回・直列巻線 20 回)
style:
  standard: jis
  pitch: 1.8
parts:
  W1: sine 1,3 1,6 l=$\mathrm{W1}$
  Rs1: resistor 1,3 3,3 10 i=I1
  M1: voltmeter 3,4 3,6 l=$\mathrm{CH1}$
  T1: transformer 5.5,4.5
  Rc: resistor 5,5.75 5,7 10 i=IA
  RL: resistor 7.5,5.5 7.5,7 470 i=I2
  M2: voltmeter 9,5.5 9,7 l=$\mathrm{CH2}$
  G1: ground 1,7.5
wires:
  - 3,3 -- 4,3 -| T1.A1
  - 3,3 -- 3,4
  - 4,3 -| T1.B1
  - T1.A2 -| 5,5.75
  - T1.B2 -| 7.5,5
  - 7.5,5 -- 7.5,5.5
  - 7.5,5 -- 9,5 -- 9,5.5
  - 1,6 -- 1,7.5 -- 3,7.5 -- 5,7.5 -- 7.5,7.5 -- 9,7.5
  - 3,6 -- 3,7.5
  - 5,7 -- 5,7.5
  - 7.5,7 -- 7.5,7.5
  - 9,7 -- 9,7.5
notes:
  - text 4.9,3.8 right small: 巻始め
  - text 6.1,5.2 left small: 巻始め
  - text 4,2.6 small: タップ
  - text 6.3,4.5 left small: 直列巻線 20 回
  - text 4.7,4.5 right small: 分路巻線 40 回
```

</details>

- W1 は AD の波形発生器 (Wavegen)。500 kHz、振幅 1 V。Rs1 (10 Ω) は 1 次電流 I1 を読むシャント
- T1 は 1 つのリングに巻いた 2 つの巻線。A1–A2 が分路巻線 (40 回)、B1–B2 が直列巻線 (20 回)。
  分路巻線の巻始め (A1) と直列巻線の巻終わり (B1) をタップでつなぎ、**分路巻線の上に直列巻線を足す向き**
  (和動。8-6 の加極性) に重ねる。出力 V2 は直列巻線の巻始め (B2) と GND の間
- Rc (10 Ω) は分路巻線の電流 I_A を読むシャント。RL (470 Ω) が負荷
- 1 回目は CH1 = V1 (タップ)、CH2 = V2 (出力)。2 回目は CH1 を Rs1 の両端 (差動)、CH2 を Rc の上に挿し替えて I1 と I_A を読む。
  I2 は V2 ÷ 470 Ω で出す

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| T1 | フェライトのトロイダルコア FT37-43 | 分路巻線 40 回 (約 560 µH (マイクロヘンリー))・直列巻線 20 回 (約 140 µH)。φ0.2 mm のポリウレタン線、同じ向きに 1 層で並べて巻く。A<sub>L</sub> 350 nH/回² は目安 (±25 %) |
| Rs1・Rc | 抵抗 | 10 Ω |
| RL | 抵抗 | 470 Ω |
| — | 電源 | 使わない (AD3 の Wavegen だけ。流す電流は 4.6 mA) |

巻き方: 2 本の線を同じ向きに巻き、巻始めの 2 本に印 (テープ) を付ける。分路巻線の巻始め = A1、直列巻線の巻始め = B2。
向きを取り違えて差動につなぐと、出力は V1 × (40 − 20) / 40 = 0.5 倍に下がる (1 回目の CH2 で分かる)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/breadboard/07-autotransformer.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery (1 回目の挿し方)
board: half
parts:
  Rs1: resistor h2 h6 10
  T1: transformer/toroid f6(A1) f20(A2) f8(B1) f22(B2) FT37-43 40t:20t
  Rc: resistor i20 -b20 10
  RL: resistor h22 h27 470
  AD:
    type: device
    at: bottom
    label: Analog Discovery
    pins: [W1, 1+, GND, 1-, 2-, 2+]
wires:
  - g6 -- g8 green
  - AD.W1 -- j2 yellow
  - AD.1+ -- j6 orange
  - AD.2+ -- j22 blue
  - AD.GND -- -b10 black
  - AD.1- -- -b12 black
  - AD.2- -- -b14 black
  - j27 -- -b27 black
```

</details>

- T1 のリングは溝の上に置き、4 本のリードを下のブロックに挿す。A1 = f6、B1 = f8、A2 = f20、B2 = f22
- 6 列と 8 列を緑の線でつなぐ (タップ)。Rs1 (2〜6 列) の先がタップ、W1 は 2 列
- Rc は 20 列 (A2) から下の − レールへ、RL は 22 列 (B2、出力) から 27 列へ渡し、27 列を − レールへ
- 1 回目は 1+ を j6 (V1)、2+ を j22 (V2)。1−・2−・GND は − レール
- 2 回目は 1+ を j2、1− を i6 に移して Rs1 を差動で挟み、2+ を i20 (Rc の上) に移す

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、500 kHz、Amplitude 1 V |
| Scope (1 回目) | CH1 = V1、CH2 = V2。どちらも 500 mV/div、500 ns/div (ナノ秒) |
| Scope (2 回目) | CH1 = Rs1 の両端 (差動、I1 = 読み ÷ 10 Ω)、CH2 = Rc の電圧 (I_A = 読み ÷ 10 Ω) |
| Measure | Amplitude と CH1 に対する CH2 の Phase。2 回目は Average を 16 回 |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/scope/07-autotransformer-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 1 回目 — V2 (CH2) は V1 (CH1) の 1.49 倍、位相はそろう
time: 500ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 500kHz 955mV, range: 500mV/div}
ch2: {wave: sine 500kHz 1.423V, range: 500mV/div}
measure: [vmax, freq, phase]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/scope/07-autotransformer-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 2 回目 — I_A の分 (CH2) は I1 の分 (CH1) の 1/3 ほどで 13° 遅れる
time: 500ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 500kHz 45.7mV, range: 20mV/div}
ch2: {wave: sine 500kHz 16.1mV phase -12.7deg, range: 20mV/div}
measure: [vmax, phase]
```

</details>

### オシロスコープと信号発生器

汎用の計器での読み替えは[回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md) と
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)。単巻変圧器は 1 次と 2 次が GND でつながっているので、
1 回目はグランドクリップを 2 本とも − レールに当て、先端を j6 と j22 に当てればよい。

- FG は High-Z、Sine、500 kHz、振幅 1 V (Vpp の機種なら 2 Vpp)。回路の入力は約 210 Ω (V1 ÷ I1) なので、
  FG の 50 Ω で V1 は 2 割ほど下がる。CH1 で V1 を見ながら振幅を上げ、0.95 V に戻してから読む
- I_A は 2 回目の CH2 と同じく、先端を i20、クリップを − レールで読める
- I1 は Rs1 の両端 (j2 と i6) を CH1・CH2 の先端で取り、Math の CH1 − CH2 で読む。差は 46 mV で
  振れ (1 V) の 5 % しか無いので、8 bit のオシロでは Average を 64 回にする。読みにくければ I1 = a × I2 で代える

## 見るべき値

LTspice の計算値 (A<sub>L</sub> の目安と結合係数 0.999 の仮定)。I2 = V2 ÷ 470 Ω。容量は実効値 (振幅 ÷ √2) の積。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| CH1 (V1、振幅) | 0.955 V | Rs1 で 1 V から 5 % 下がる |
| CH2 (V2、振幅) | 1.423 V | V2 / V1 = 1.49 ≒ a = 1.5 |
| I1 (2 回目の CH1 ÷ 10 Ω) | 4.57 mA | I1 / I2 = 1.51 ≒ a |
| I2 (V2 ÷ 470 Ω) | 3.03 mA | |
| I_A (2 回目の CH2 ÷ 10 Ω) | 1.61 mA、I1 より 13° 遅れ | I2 / 2 = 1.51 mA に、90° 遅れの励磁電流 0.53 mA が加わった分 |
| 線路容量 V2 I2 | 2.15 mVA | 負荷に送る分 |
| 自己容量 (V2 − V1) I2 | 0.71 mVA | 線路容量の 0.33 倍 ≒ 1 − 1/a = 1/3 |

分かること:

- **分路巻線には I1 と I2 の差しか流れない。** 1.5 倍の昇圧では差は I2 の半分で、分路巻線の線は細くてよい。
  直列巻線は I2 を流すが、かかる電圧は V2 − V1 (0.47 V) だけ。どちらの巻線も、扱う電力は線路容量の 1/3
- 同じ 1 V → 1.5 V を普通の変圧器 (2 巻線) で作ると、1 次も 2 次も線路容量 (2.15 mVA) ぶんの巻線が要る。
  単巻にすると銅も鉄も約 1/3 で済む。送電の 275 kV / 154 kV のように電圧の近い系統どうしをつなぐのに単巻変圧器が使われるのはこのため
- 欠点は **1 次と 2 次が絶縁されていない** こと。直列巻線が切れると、2 次に 1 次の電圧がそのまま出る。
  比が大きい所 (100 V から 5 V) には使わない
- I_A の大きさは差の I2 / 2 より 6 % 大きい。リングの励磁電流 (V1 ÷ ωL_A = 0.94 V ÷ 1.76 kΩ) が分路巻線にだけ流れるため。
  周波数を上げると励磁電流が減り、I_A は I2 / 2 に近づく

## LTspice での確かめ

`sim/07-autotransformer.cir` で 500 kHz の AC 解析。L_A = 560 µH・L_B = 140 µH (A<sub>L</sub> 350 nH/回² の目安)、結合 k = 0.999、
巻線抵抗 0.3 Ω・0.15 Ω、鉄損なし。どれも仮定で、実物のリングの測定値ではない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| V1 / V2 | 0.955 V / 1.423 V | 0.9546 V / 1.4231 V | 合う |
| I1 / I2 / I_A | 4.57 / 3.03 / 1.61 mA | 4.575 / 3.028 / 1.607 mA | 合う |
| I1 と I_A の位相 (W1 に対して) | 6.4° 遅れ・19.1° 遅れ (差 12.7°) | 6.39°・19.09° | 合う |
| 自己容量 / 線路容量 | 0.33 | 0.329 (算術) | 合う |

</details>

## 出典

自作。

参考: [単巻変圧器 (Wikipedia)](https://ja.wikipedia.org/wiki/単巻変圧器)、[Autotransformer (Wikipedia)](https://en.wikipedia.org/wiki/Autotransformer)、
[Fair-Rite 43 Material Data Sheet](https://fair-rite.com/43-material-data-sheet/)
