---
book: circuits
chapter: 3
id: 3-8
title: シュミット CMOS (40106) の RC 発振
tier: 100
board: BB
source: 自作
---

# 3-8 シュミット CMOS (40106) の RC 発振

3-5 の水晶発振は CMOS インバータを**直線領域**で使ったが、
シュミットトリガ入りのインバータ (40106) はヒステリシス (入力の上がる方と
下がる方でしきい値が違う) を持つので、抵抗とコンデンサだけで発振できる。
IC のほかは部品 2 個 (Rf と C1) で組める手軽な CMOS 発振回路
(精度は 3-5 の水晶に劣るが、LED 点滅やブザーの音源には十分なことが多い)。
**しきい値**は、入力をそこから上 (下) に動かすと出力が反転する電圧のこと。
Analog Discovery 3 (AD3、0-3) の電源で動かし、Scope で C1 の電圧が 2 つのしきい値の間を往復し、
届くたびに出力が反転することを確かめる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/03-oscillators/circuit/08-schmitt-rc-oscillator.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 40106 の RC 発振
parts:
  U1: not 3,4 40106
  U2: not 6,4 40106
  Rf: resistor 2,2 4,2 100k
  C1: capacitor 2,4 2,6 10n
  GC1: ground 2,6
  R2: resistor 7,4 9,4 1k
  D1: led 9,4 9,6 red
  GD1: ground 9,6
  VDD: vcc 5,6 5V
  C2: capacitor 5,6 5,8 100n
  GC2: ground 5,8
wires:
  - 2,2 -- 2,4 -- U1.in
  - 4,2 -- 4,4
  - U1.out -- 4,4 -- U2.in
  - U2.out -- 7,4
notes:
  - text 7,7 blue left: "U1 の 14 番 (VDD) と 7 番 (VSS) の間"
style:
  grid: on
  pitch: 1.2
```

</details>

- 図1 の **U1 の入力と出力を Rf (100 kΩ (キロオーム)) でつなぎ、入力から GND へ C1 (10 nF) を
  入れた**のがこの発振の全て。C1 の電圧が U1 の**上のしきい値 V<sub>T+</sub>**
  を超えると出力が反転して Low になり、Rf 経由で C1 を放電し始める。
  **下のしきい値 V<sub>T-</sub>** まで下がると再び出力が反転して充電に戻る
- 3-5 のような直線バイアスと違い、**シュミットのヒステリシスそのものが
  発振の条件**なので、ヒステリシスの無いインバータ (74HC04 など) では
  発振しない (入力がしきい値の付近に落ち着いてしまう。3-5 の Rf で
  バイアスした状態と同じ)
- 周波数は 1 / (1.2 × Rf × C1) が目安 (100 kΩ・10 nF で約 833 Hz)。**係数 1.2 は電源電圧やロット差で
  しきい値が変わるための近似値**で、しきい値が分かれば周期は次のように計算できる
  - 出力が High (5 V) の間、C1 は Rf を通して 5 V へ向かって充電される。V<sub>T-</sub> から
    V<sub>T+</sub> まで上がる時間は、1-3 の充電の式から
    t<sub>H</sub> = Rf × C1 × ln((5 V − V<sub>T-</sub>) ÷ (5 V − V<sub>T+</sub>)) (ln は自然対数。関数電卓の ln キー)
  - 出力が Low (0 V) の間、C1 は 0 V へ向かって放電される。V<sub>T+</sub> から V<sub>T-</sub> まで
    下がる時間は t<sub>L</sub> = Rf × C1 × ln(V<sub>T+</sub> ÷ V<sub>T-</sub>)
  - TI の CD40106B の典型値 (5 V で V<sub>T+</sub> 2.9 V・V<sub>T-</sub> 1.9 V) と
    Rf × C1 = 100 kΩ × 10 nF = 1 ms を代入すると、t<sub>H</sub> = 1 ms × ln(3.1 ÷ 2.1) = 0.390 ms、
    t<sub>L</sub> = 1 ms × ln(2.9 ÷ 1.9) = 0.423 ms。周期は T = 0.812 ms (0.81 × Rf × C1) で、
    周波数は 1 ÷ T ≈ 1.23 kHz。目安の式より約 1.5 倍高い
- U2 は緩衝用 (3-5 と同じ理由。U1 の出力に直接 LED を繋ぐと波形が
  なまり、周波数がずれることがある)。U1・U2 は同じ 40106 (1 個) の中のインバータ
- R2 は 1 kΩ (LED の電流制限)。40106 の出力は電流を流すと電圧が下がるので、LED の電流は R2 だけで決まる 3 mA より少ない約 1.8 mA になる。その計算は 3-16
- 図1 には U1 の電源のピンを描いていない。電源は 14 番 (VDD) を +5 V、7 番 (VSS) を GND へつなぎ、
  その間に C2 (0.1 µF (マイクロファラド)) を入れる。C2 は**デカップリングのコンデンサ** (電源の揺れ止め) で、
  出力が切り替わる瞬間に IC が引く電流を近くから補う

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/03-oscillators/breadboard/08-schmitt-rc-oscillator.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードに組む (電源とオシロは Analog Discovery 3)
# 上の + レール = +5V (AD3 の V+)、上下の − レール = GND (左端の列 1 でつなぐ)。下の + レールは使わない
board: half
parts:
  AD:
    type: device
    at: top
    label: AD3 Supplies 5V
    pins: [V+, GND]
  U1: dip14 @ e12 CD40106B
  C2: capacitor/ceramic c9 c12 100n
  C1: capacitor/ceramic h4 h8 10n
  Rf: resistor i8 i13 100k
  R2: resistor h15 h20 1k
  D1: led f20(A) f22(K) red i=1.8mA vf=2.0V
  SC:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [2+, 2-, 1+, 1-]
wires:
  # 電源: V+ を上の + レール、GND を上の − レールへ。上下の − レールを左端でつなぐ
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - -t1 -- -b1 black
  # U1 の電源 (14 番 VDD・7 番 VSS) と C2 の GND
  - +t12 -- a12 red
  - a9 -- -t9 black
  - j18 -- -b18 black
  # 使わない 4 回路の入力 (13・11・9・5 番) を GND へ
  - a13 -- -t13 black
  - a15 -- -t15 black
  - a17 -- -t17 black
  - j16 -- -b16 black
  # 発振: 1 番 (入力) を列 8 へ延ばし、2 番 (出力) を 3 番 (U2 の入力) へ。C1 の左のピンを GND へ
  - g12 -- g8 blue
  - g13 -- g14 yellow
  - j4 -- -b4 black
  # LED のカソードを GND へ
  - j22 -- -b22 black
  # オシロ: CH2 = C1 の電圧 (列 8)、CH1 = U1 の出力 (列 14)
  - SC.2+ -- j8 blue
  - SC.1+ -- j14 yellow
  - SC.2- -- -b10 black
  - SC.1- -- -b24 black
```

</details>

図2 は図1 と同じ並びで、左から C1・Rf、40106、R2・D1 の順。

- **40106 は溝をまたいで挿す** (e 行と f 行、列 12〜18)。切り欠きを左に向けると、1 番 (A) が
  左下の f12、14 番 (VDD) が左上の e12 に来る。下の列 12〜18 が 1〜7 番、上の列 12〜18 が 14〜8 番
- **電源**: 14 番 (列 12) から赤線で上の + レールへ、7 番 (VSS、列 18) から黒線で下の − レールへ。
  C2 は c9〜c12 に挿し、列 9 から黒線で上の − レールへ (14 番のすぐ隣で +5 V と GND の間に入る)
- **使わない入力** (3-5 と同じ理由で GND へ): 13・11・9 番 (上の列 13・15・17) は a 行から上の − レールへ、5 番 (下の列 16) は
  j 行から下の − レールへ。出力 (6・8・10・12 番) は何もつながずに開けておく
- **発振**: 1 番 (列 12) を青の線 `g12 -- g8` で列 8 へ延ばす。列 8 に C1 (h4〜h8。列 4 から黒線で
  − レール) と Rf (i8〜i13) を挿す。Rf の胴は列 9〜12 の上を浮かせて渡し、右のピン (列 13) が 2 番 (出力)。
  2 番と 3 番 (U2 の入力、列 14) は黄の線 `g13 -- g14` でつなぐ
- **LED**: 4 番 (U2 の出力、列 15) → R2 (h15〜h20) → D1 (アノードが f20、カソードが f22) → 黒線で
  − レール (アノードはピンの長い方)
- 上下の − レールは左端の列 1 でつなぐ。下の + レールは使わない
- AD3 は、Supplies の V+ (赤) を上の + レールへ、GND (黒) を上の − レールへ。オシロは
  **2+ (青) を C1 の電圧の列 8 (`j8`) に、1+ (黄) を U1 の出力の列 14 (`j14`) に**挿し、1−・2− (黒) を
  下の − レールへ。図2 では AD3 1 台を、電源 (上) とオシロ (下) の 2 つの箱に分けて描いた
- ブレッドボードを流れる電流は、LED の約 1.8 mA に、Rf の最大 31 µA ((5 − 1.9) V ÷ 100 kΩ) と 40106 自身の電流を
  足しても 2 mA ほど (目安)。ブレッドボードの範囲にも、AD3 の Supplies を USB 給電だけで使うときの目安 (2 レールで 1 W、5 V で 200 mA) にも
  十分収まる。1.2 kHz も範囲 (3 MHz 以下) の内

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| U1, U2 | CMOS 6 回路入りシュミットインバータ (2 回路だけ使用) | 40106 (TI の CD40106B など) |
| Rf | 抵抗 (発振用) | 100 kΩ |
| C1 | セラミックコンデンサ (発振用) | 10 nF (103) |
| C2 | セラミックコンデンサ (デカップリング) | 0.1 µF (104) |
| R2 | 抵抗 (LED 電流制限) | 1 kΩ |
| D1 | LED (赤、5 mm) | V<sub>F</sub> ≈ 2.0 V |
| — | 電源・オシロ | Analog Discovery 3 (Supplies の V+ を 5 V、Scope の 1+・2+) |

## 計器の設定

出力の方形波と C1 の充放電を同じ時間軸で並べるので、AD3 の Scope の 2 ch を使う (1.2 kHz は範囲に十分収まる)。
入力は 1 MΩ で、C1 につないでも周期は計算で約 0.5 % しか変わらない
(C1 に 1 MΩ が並ぶぶん、充電がわずかに遅く、放電がわずかに速くなる)。

| 項目 | 値 |
| --- | --- |
| 電源 | Supplies の V+ を 5 V、V− は使わない |
| CH1 (1+) | U1 の出力 (2 番。図2 の列 14)。1 V/div、0 V を下から 1 目盛 |
| CH2 (2+) | C1 の電圧 (1 番。図2 の列 8)。CH1 と同じ 1 V/div・同じ 0 V の位置 (しきい値が 0〜5 V のどこにあるかを出力と比べるため) |
| 1−・2− | GND |
| 時間レンジ | 200 µs/div (2 周期半ほどが画面に入る) |
| トリガ | CH1 の立ち上がり、2.5 V (出力の振れの中ほど)。トリガの点を画面の左から 1 目盛に置く |
| Measurements | Frequency・Period・Maximum・Minimum |
| カーソル | X1 を CH1 の立ち上がりの直後、X2 を立ち下がりの直後に置く。CH2 の読みが V<sub>T-</sub>・V<sub>T+</sub>、ΔX (Δ はデルタ) が充電の時間 |

CH1 を U2 の出力 (4 番) ではなく U1 の出力にしたのは、U1 の出力が 0 V と 5 V の間をきれいに振れ、
High の間が充電・Low の間が放電と 1 対 1 に並ぶから。U2 の出力は向きが逆で、LED の電流で High が
約 3.8 V に下がる。

## オシロで見る

図3 は、見えるはずの画面 (しきい値の典型値で計算して描いた図)。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/03-oscillators/scope/08-schmitt-rc-oscillator.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 C1 の電圧 (CH2) が 1.9〜2.9 V を往復し、U1 の出力 (CH1) が反転
time: 200us/div
trigger: ch1 rising 2.5V at -4div
ch1: {wave: pulse 1.231kHz 2.5V offset 2.5V duty 47.94%, range: 1V/div, position: -3div}
ch2: {wave: ch1 | rc 1ms, range: 1V/div, position: -3div}
cursors: [0.5us, 390us]
measure: [freq, period, vmax, vmin]
notes:
  - band 0 389.5us: 充電
  - band 389.5us 812.3us: 放電
  - mark ch2 0 1.9V
  - mark ch2 812.3us 1.9V
  - text ch2 389.5us 2.9V: VT+ 2.9 V
```

</details>

- CH2 は上り坂 (充電) と下り坂 (放電) が交互に続く、三角に近い波。最大 2.90 V が V<sub>T+</sub>、
  最小 1.90 V が V<sub>T-</sub>。赤い丸の所 (CH2 が V<sub>T+</sub> か V<sub>T-</sub> に届いた瞬間) で CH1 が切り替わる
- カーソルの読みは X1 で CH2 = 1.90 V (CH1 が High になった直後)、X2 で CH2 = 2.90 V (Low になった直後)。
  ΔX = 389.5 µs は充電の時間 t<sub>H</sub> で、上の計算の 0.390 ms と同じ
- 周波数は 1.231 kHz、周期は 812.3 µs。CH2 が 1 V の幅しか動かないのは、しきい値の差 (ヒステリシス) が
  約 1 V だから
- 実物ではしきい値が典型値からずれるので、周波数・最大・最小はこの図と同じにはならない (下の表)

U1 の出力の方形波を AD3 の Spectrum で見て奇数倍の高調波を読む手順と、LED の電流の計算は 3-16 に分けた。

## 見るべき値

値はすべて計算値。しきい値は TI の CD40106B の典型値 (5 V で V<sub>T+</sub> 2.9 V・V<sub>T-</sub> 1.9 V) を使った。
周波数はオシロのほか、周波数レンジ (Hz) のあるテスターで U1 か U2 の出力を測ってもよい。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| U1 の出力の周波数 (CH1 の Frequency) | 約 1.23 kHz (周期 0.812 ms)。目安の式では約 833 Hz | データシートのしきい値の最小〜最大 (5 V・25 °C) で計算すると 0.66〜4.2 kHz まで開きうる。3-5 の水晶ほどの精度は無い |
| C1 の電圧の最大・最小 (CH2 の Maximum・Minimum) | 約 2.9 V と約 1.9 V | V<sub>T+</sub>・V<sub>T-</sub> そのもの。この 2 つを使えば、上の式で周期を計算し直せる |
| 波形 | CH1 は方形波 (立ち上がり・立ち下がりが明瞭)、CH2 は三角に近い波 | シュミットのヒステリシスで出力の遷移が速い。C1 は Rf を通して充放電するので曲線になる |
| Rf を 1 MΩ に替えたとき | 周波数が 1/10 (約 123 Hz。目安の式では約 83 Hz) に下がる | 周波数は Rf・C1 に反比例 |
| 電源電圧を変えたとき | 周波数がわずかに変わる | しきい値 V<sub>T+</sub>・V<sub>T-</sub> が電源電圧に依存するため (計算式の係数 1.2 が電源電圧ごとに違う) |

## LTspice での確かめ

この題は LTspice の対象外。周期は 40106 のしきい値 V<sub>T+</sub>・V<sub>T-</sub> だけで決まり、しきい値はデータシートの典型値を**仮定として置いた値**。
SPICE のモデルにしても、置いた値から式どおりの周期が出るだけで、実物の確かめにならない。算術で式を確かめた。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | 算術 | 判定 |
| --- | --- | --- | --- |
| 充電 t<sub>H</sub> | 0.390 ms | 1 ms × ln(3.1 ÷ 2.1) = 0.390 ms | 合う |
| 放電 t<sub>L</sub> | 0.423 ms | 1 ms × ln(2.9 ÷ 1.9) = 0.423 ms | 合う |
| 周期・周波数 | 0.812 ms・約 1.23 kHz | 0.812 ms・1.231 kHz | 合う |

</details>

## 出典

自作。しきい値と出力電流は Texas Instruments の
[CD40106B データシート](https://www.ti.com/lit/ds/symlink/cd40106b.pdf) (Electrical Characteristics: V<sub>P</sub>・V<sub>N</sub>・I<sub>OH</sub>。
ピンの並びは Pin Configuration and Functions)。
