---
book: denken
chapter: 9
id: 9-16
title: 始動電流 — モータを入れた瞬間の電流
tier: 200
source: 自作
board: BB
---

# 9-16 始動電流 — モータを入れた瞬間の電流

止まっているモータには逆起電力 E が無い (E = Ke × N で N = 0)。入れた瞬間に電流を抑えるのは
電機子抵抗 Ra (と線の抵抗) だけなので、回っているときの何十倍もの**始動電流**が流れる。
回り出すと E が増え、電流は無負荷の値まで下がる。大きな直流機では、この電流で整流子や電源を傷めないよう
**始動抵抗**を直列に入れて始動し、回り出したら短絡する。9-1 と同じ小型 DC モータで、直入れと始動抵抗の
2 通りの電流を Analog Discovery 3 (AD3) のオシロで 1 回ずつ記録する。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| Is = V / (Ra + R) | 入れた瞬間 (E = 0) の電流。R は直列の抵抗 (シャント Rs と始動抵抗 Rst) |
| I = (V − E) / (Ra + R) | 回り出すと E が増え、電流が下がる |
| τm = J (Ra + R) / (Ke × Kt) | 電流が下がる速さ (機械的時定数、τ はタウ)。J は回る部分の慣性モーメント |
| I∞ = I0 | 回り切ったあとは、摩擦の分の無負荷電流 I0 だけになる |

この題の値は 9-1・9-5 のモデル: Ra ≒ 3 Ω (オーム)、Ke = Kt ≒ 6.4 mV/(rad/s) (= 0.67 mV/rpm)、I0 ≒ 15 mA。
巻線のインダクタンスは 9-4 と同じ 2 mH、慣性モーメントは J ≒ 2 × 10⁻⁷ kg·m² (回転子と軸、**仮定**) とした。
τm は図3 から読んで J を逆算できる (J = τm × Ke × Kt / (Ra + R))。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/09-rotating-machines/circuit/16-starting-current.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 S2 を開けば Rst を通して、閉じれば直入れで始動する
style:
  standard: jis
  pitch: 1.2
parts:
  B1: battery 1,3 1,9 4.5
  S1: switch 1,3 3,3
  S2: switch 4,1 7,1
  Rst: resistor 4,3 7,3 10
  M1: motor 9,3 9,6
  Rs: resistor 9,6 9,9 1 i=I
  M2: voltmeter 7,6 7,9 l=$\mathrm{CH1}$
  M3: voltmeter 11,3 11,9 l=$\mathrm{CH2}$
  G1: ground 1,9
wires:
  - 3,3 -- 4,3
  - 4,1 -- 4,3
  - 7,1 -- 7,3
  - 7,3 -- 9,3 -- 11,3
  - 7,6 -- 9,6
  - 1,9 -- 7,9 -- 9,9 -- 11,9
```

</details>

- B1 は単 3 電池 3 本 (4.5 V)。始動の一瞬に 1 A を超えて流れ、USB 給電の AD3 の Supplies の目安 (5 V で 200 mA) を超えるので 9-1 と同じ電池にする
- S1 が電源のスイッチ。S2 は始動抵抗 Rst (10 Ω) を短絡するスイッチで、**閉じておけば直入れ、開いておけば Rst を通した始動**
- Rs (1 Ω) は電流を読むシャント。モータの GND 側に置いたので、CH1 は GND 基準で I × 1 Ω を読む (1 mV = 1 mA)
- CH2 はモータの + 側 (GND 基準)。直入れなら電池の 4.5 V のまま、Rst を通すと 4.5 V − I × Rst まで下がる。モータの両端の電圧は CH2 − CH1

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| M1 | 小型 DC モータ | 9-1 と同じ (Ra ≒ 3 Ω、無負荷 15 mA)。軸には何も付けない |
| Rst | 抵抗 1/4 W | 10 Ω (始動の山で 1 W ほどだが 0.1 秒ほどで下がる。熱は 0.03 J ほど) |
| Rs | 金属皮膜抵抗 1 W | 1 Ω (直入れの山で 1.1 W、0.02 秒ほど) |
| S1・S2 | スライドスイッチ | 1 A 以上。S2 が無ければ 8 列と 13 列を線でつないで代える |
| — | 電源 | 単 3 電池 3 本 4.5 V — 始動の 1 A を流すため (9-1 と同じ) |
| — | 計器 | Analog Discovery 3 の Scope (2 ch) |

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/09-rotating-machines/breadboard/16-starting-current.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery 3
board: half
parts:
  S1: switch c4 c8
  Rst: resistor b8 b13 10
  S2: switch d8 d13
  Rs: resistor c17 c21 1
  BAT:
    type: device
    at: top
    label: 電池 3本 4.5V
    pins: ["+", "-"]
  MOT:
    type: device
    at: top
    label: DCモータ
    pins: ["+", "-"]
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [GND, 2+, 1+, 1-, 2-]
wires:
  - BAT.+ -- +t2 red
  - BAT.- -- -t3 black
  - +t4 -- a4 red
  - MOT.+ -- a13 orange
  - MOT.- -- a17 green
  - a21 -- -t21 black
  - e13 -- f13 orange
  - e17 -- f17 green
  - AD.2+ -- j13 orange
  - AD.1+ -- j17 green
  - -t29 -- -b29 black
  - AD.GND -- -b9 black
  - AD.1- -- -b19 black
  - AD.2- -- -b24 black
```

</details>

- 電池は上の赤・青レール。S1 (4〜8 列) の先の 8 列から、Rst (b 行) と S2 (d 行) が並んで 13 列へ渡る
- 13 列がモータの + (橙)、17 列がモータの − (緑)。Rs (17〜21 列) の先は 21 列から上の青レールへ
- 13 列と 17 列は溝を渡して下のブロックへ延ばし、AD3 の 2+ (j13) と 1+ (j17) を挿す。1−・2−・GND は下の青レール。上下の青レールは 29 列でつなぐ
- 直入れの山 (1 A ほど) は、ブレッドボードの 1 穴の目安 (ピーク 300 mA) を超える。**電源を入れた瞬間の 20 ms ほどだけ**なので許すが、
  入り切りを何度も続けない (1 回ごとに数秒あける)。回っている間は 15 mA で、目安の内側

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Scope | CH1 = Rs の電圧 (I = 読み ÷ 1 Ω)、200 mV/div。CH2 = モータの + 側、1 V/div。Time base 20 ms/div |
| Trigger | CH1 の立ち上がり、0.1 V、Mode は Single (1 回だけ取る)。Position を左へ寄せ、t = 0 を左から 1 目盛に置く |
| Measure | CH1 の Maximum (始動電流の山)。半分に下がる時刻はカーソルで読む |

手順: S1 を切り、S2 を閉じる (直入れ)。Scope を Single で待たせて S1 を入れる (図3)。S1 を切ってモータが止まるのを待ち、
S2 を開いてもう一度 (図4)。図4 のあと、回り切ってから S2 を閉じると、Rst の分の電圧が戻って少し速くなる (始動器の操作そのもの)。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/09-rotating-machines/scope/16-starting-current-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 直入れ — 始動電流の山は 1.05 A、16 ms で半分に下がる
time: 20ms/div
trigger: ch1 rising 0.1V at -4div
ch1: {wave: "= step(t) * (15mV + 1.16V * exp(-t/19.5ms)) * (1 - exp(-t/0.5ms))", range: 200mV/div, position: -3div}
ch2: {wave: = step(t) * 4.5V, range: 1V/div, position: -3div}
cursors: [1.8ms, 15.9ms]
measure: [vmax]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/09-rotating-machines/scope/16-starting-current-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 Rst 10 Ω — 山は 0.32 A、半分は 52 ms (CH1 は 100 mV/div)
time: 20ms/div
trigger: ch1 rising 0.1V at -4div
ch1: {wave: "= step(t) * (15mV + 0.306V * exp(-t/68.4ms)) * (1 - exp(-t/0.14ms))", range: 100mV/div, position: -3div}
ch2: {wave: = step(t) * 4.5V - 10 * ch1, range: 1V/div, position: -3div}
cursors: [1ms, 51.8ms]
measure: [vmax]
```

</details>

図はモデルの理想の形。電流の立ち上がりは巻線のインダクタンス (L / (Ra + R) = 0.5 ms・0.14 ms) で少し丸まり、
その間にも回り出すので、山は Is = V / (Ra + R) より少し低い。図4 の CH1 だけ縦を 100 mV/div に上げた (200 mV/div では 1.6 目盛しか振れない)。
図4 の CH2 は、入れた瞬間に Rst が 3.2 V を受け持ち、モータには 1.3 V しか掛からないことを示す。

### オシロスコープと信号発生器

GND 基準の題で、測る所は図1 のまま ([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)、
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。CH1 の先端を 17 列 (Rs の上)、CH2 の先端を 13 列 (モータの +)、
グランドクリップは 2 本とも青レール。電池は大地から浮いているので、青レールが大地につながっても回路は変わらない。

- トリガは Normal か Single、CH1 の立ち上がり 0.1 V。Horizontal Position でトリガ点を左へ寄せる
- 電池を安定化電源 (4.5 V) に替えるなら、電流制限を 1.5 A 以上にする。制限が低いと電源の制限で山が削れ、始動電流の代わりに電源の制限値を見ることになる

## 見るべき値

計算値 (LTspice のモデル)。V = 4.5 V、Ra = 3 Ω、Rs = 1 Ω、J = 2 × 10⁻⁷ kg·m² (仮定)。

| 始動 | Is = V / (Ra + R) | 山 (CH1 の Maximum) | τm | 半分に下がる時刻 | 100 ms 後 | 回り切った後 |
| --- | --- | --- | --- | --- | --- | --- |
| 直入れ (R = 1 Ω) | 1.13 A | 1.05 A | 19.5 ms | 15.9 ms | 21 mA | 15 mA |
| Rst 10 Ω (R = 11 Ω) | 0.321 A | 0.318 A | 68.4 ms | 51.8 ms | 86 mA | 15 mA |

- **始動電流は回っているときの 70 倍** (1.05 A ÷ 15 mA)。始動抵抗で 3 分の 1 以下に下がる
- 代わりに始動が遅い。τm は直列の抵抗に比例して延びる (14 Ω ÷ 4 Ω = 3.5 倍)。電流が小さい分、加速のトルク (Kt × I) が小さいため
- Rst を入れたまま回すと、無負荷でも Rst で 15 mA × 10 Ω = 0.15 V 落ちる (E は 4.44 V → 4.29 V)。負荷を掛けると落ちる分が増えるので、回り出したら S2 で短絡する
- 実物の電池には内部抵抗 (3 本で 0.5 Ω ほど) があり、直入れの山はこれでも削れ、CH2 が一瞬下がる。山が表より低ければ、その分を Ra に足した値が実際の抵抗

## LTspice での確かめ

`sim/16-starting-current.cir` で過渡解析した。モータは Ra 3 Ω・L 2 mH と逆起電力で置き、回る部分の慣性 J を
コンデンサ J / (Ke × Kt) = 4.88 mF に置き換えた (その電圧が E)。摩擦は回っている間だけ流れる 15 mA。電池は内部抵抗なし。
**モータの値はモデルの仮定で、実測ではない。** Rst = 0 と 10 Ω を別々に回した。

<details><summary>結果の表</summary>

| 始動 | 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- | --- |
| 直入れ | 山 | 1.05 A | 1.047 A | 合う |
| 直入れ | 半分に下がる時刻 | 15.9 ms | 15.87 ms | 合う |
| 直入れ | 100 ms 後 / 400 ms 後 | 21 mA / 15 mA | 21.1 mA / 15.0 mA | 合う |
| 直入れ | 回り切った E | 4.44 V | 4.440 V | 合う |
| Rst 10 Ω | 山 | 0.318 A | 0.318 A | 合う |
| Rst 10 Ω | 半分に下がる時刻 | 51.8 ms | 51.78 ms | 合う |
| Rst 10 Ω | 100 ms 後 | 86 mA | 86.0 mA | 合う |

</details>

図3・図4 は、この結果を 2 つの指数の式で近づけて描いた (山と半分の時刻を LTspice に合わせた)。

## 出典

自作。

参考: [直流電動機 (Wikipedia)](https://ja.wikipedia.org/wiki/直流電動機)、[突入電流 (Wikipedia)](https://ja.wikipedia.org/wiki/突入電流)
