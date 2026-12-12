---
book: circuits
chapter: 1
id: 1-8
title: コンデンサの直列・並列と時定数の比較
tier: 100
board: BB
source: 自作
---

# 1-8 コンデンサの直列・並列と時定数の比較

抵抗は直列で足し算、並列で逆数の足し算 (1-2) だったが、コンデンサの容量 (1-3) は
**逆**になる。並列は容量が足し算で、直列は逆数の足し算 (1/C = 1/C1 + 1/C2) で**小さくなる**。
同じ 2 個のコンデンサを並列・直列にまとめ、同じ抵抗で充電して、
1-3 の時定数 τ (タウ) = RC がどう変わるかを比べる。

## 回路図

並列 (C1 = C2 = 100 µF (マイクロファラド) を並列にすると 200 µF)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/circuit/08-cap-series-parallel-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 並列にしたコンデンサを充電する
parts:
  V1: vsource 2,2 2,4 5
  G0: ground 2,4
  S1: switch 3,2 5,2
  R1: resistor 5,2 7,2 1k
  C1: ecap 7,2 7,4 100u
  C2: ecap 10,2 10,4 100u
  G1: ground 7,4
wires:
  - 2,2 -- 3,2
  - 7,2 -- 10,2
  - 7,4 -- 10,4
style:
  grid: on
  pitch: 1.2
```

</details>

直列 (C1 = C2 = 100 µF を直列にすると 50 µF)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/circuit/08-cap-series-parallel-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 直列にしたコンデンサを充電する
parts:
  V1: vsource 2,2 2,4 5
  G0: ground 2,4
  S1: switch 3,2 5,2
  R2: resistor 5,2 7,2 1k
  C3: ecap 7,2 7,4 100u
  C4: ecap 7,4 7,6 100u
  G2: ground 7,6
wires:
  - 2,2 -- 3,2
style:
  grid: on
  pitch: 1.2
```

</details>

`R1` = `R2` = 1 kΩ (キロオーム、同じ抵抗を使う)。

- 並列: C<sub>par</sub> = C1 + C2 = **200 µF**、τ<sub>par</sub> = R × C<sub>par</sub>
  = 1 kΩ × 200 µF = **0.20 秒**
- 直列: C<sub>ser</sub> = (C1×C2)/(C1+C2) = **50 µF**、τ<sub>ser</sub> = 1 kΩ × 50 µF
  = **0.05 秒** (並列の 1/4)

1-3 と同じ式 (1τ で 63%、3τ で 95%、5τ でほぼ満充電) を、この 2 つの
時定数にあてはめる。**直列のほうが容量が小さい分、同じ抵抗では 4 倍速く
充電が進む**。「大きい容量ほど時間がかかる」という 1-3 の教訓が、直列・並列でも
そのまま確かめられる。

## 実体配線図

図1 (並列) をブレッドボードに組むと図3 になる。回路図のスイッチ `S1` は、ブレッドボードでは押している間だけ
つながる押しボタンにした。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/breadboard/08-cap-series-parallel-1.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図3 並列にした C1・C2 を、押しボタンを押している間だけ充電する
board: half
parts:
  S1: button @ e5
  R1: resistor g7 g12 1k
  C1: capacitor/electrolytic h12(+) h15(-) 100uF v=16V
  C2: capacitor/electrolytic h18(+) h21(-) 100uF v=16V
  PS:
    type: device
    at: top
    label: 電源 5V
    pins: [+5V, GND]
wires:
  - PS.+5V -- +t1 red
  - PS.GND -- -t2 black
  - +t5 -- a5 red
  - -t28 -- -b28 black
  - j15 -- -b15 black
  - f12 -- f18 orange
  - j21 -- -b21 black
```

</details>

押しボタン `S1` は溝をまたいで `e5` に挿す。上側のピン (列 5 の上半分) に + レールから
赤線を下ろし、押すと下側のピン (列 7 の下半分) に 5 V が出る。`R1` はその列 7 の `g7` から
列 12 の `g12` へ。`C1` は + を `h12`、− (帯のある側) を `h15` に挿し、`C2` は + を `h18`、
− を `h21` に挿す。列 12 と列 18 を橙の線 (`f12`〜`f18`) で結ぶと 2 個の + がつながり、
並列になる。両方の − は黒線で下の − レールへ落とし、28 列の黒線で上下の − レールを
つなぐ。

図2 (直列) は、同じブレッドボードの `C2` と橙の線を外して図4 のように挿し替える。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/breadboard/08-cap-series-parallel-2.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図4 直列にした C3・C4 を充電する
board: half
parts:
  S1: button @ e5
  R2: resistor g7 g12 1k
  C3: capacitor/electrolytic h12(+) h15(-) 100uF v=16V
  C4: capacitor/electrolytic f15(+) f18(-) 100uF v=16V
  PS:
    type: device
    at: top
    label: 電源 5V
    pins: [+5V, GND]
wires:
  - PS.+5V -- +t1 red
  - PS.GND -- -t2 black
  - +t5 -- a5 red
  - -t28 -- -b28 black
  - j18 -- -b18 black
```

</details>

図4 の `C3` の − (`h15`) と `C4` の + (`f15`) は同じ列 15 の下半分でつながる。これが 2 個の
コンデンサの間の点。`C4` の − (`f18`) の列 18 から、黒線で − レールへ落とす。
充電し直す前には、`C` の + と − を 1 kΩ の抵抗で数秒つないで放電しておく。

### Analog Discovery で充電曲線を見る

τ = 0.05 秒は目では追えないので、充電の曲線は Analog Discovery (AD) で見る。
押しボタンと電源を外し、AD の W1 から 0 V ↔ 5 V の方形波を入れて、充電と放電を
くり返させる (W1 が 0 V の間は、同じ `R` を通して放電する)。図5 は並列の場合。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/breadboard/08-cap-series-parallel-3.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図5 並列の C1・C2 に Analog Discovery をつなぐ
board: half
parts:
  R1: resistor c5 c10 1k
  C1: capacitor/electrolytic d10(+) d13(-) 100uF v=16V
  C2: capacitor/electrolytic b10(+) b16(-) 100uF v=16V
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, 1+, W1, 1-, 2+, 2-]
wires:
  - AD.GND -- -t3 black
  - AD.W1 -- b5 yellow
  - AD.1+ -- a5 orange
  - AD.1- -- -t7 black
  - AD.2+ -- a10 blue
  - AD.2- -- -t12 black
  - a13 -- -t13 black
  - a16 -- -t16 black
```

</details>

`R1` は列 5 と列 10 の上半分。W1 (黄) と CH1 の 1+ (橙) を入力の列 5 に、CH2 の 2+ (青) を
コンデンサの + がある列 10 に挿す。`C1` は + を `d10`、− を `d13`、`C2` は + を `b10`、
− を `b16` に挿し、2 個の − は黒線で上の − レールへ。AD の GND、1−・2− も上の − レールへ
落とす。直列を見るときは、`C2` を外して `C1` の − (列 13) と `C2` の + を同じ列に、
`C2` の − を黒線で − レールへ、と図4 と同じ形に挿し替える。

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Square、**0.5 Hz** (半周期 1 秒 = 並列の 5τ)、Amplitude 2.5 V、Offset 2.5 V (0 V ↔ 5 V) |
| Scope | CH1・CH2 とも 1 V/div、時間 200 ms/div、Trigger: CH1 立ち上がり 2.5 V |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/scope/08-cap-series-parallel-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図6 並列 (200 µF、τ = 0.20 秒) — 1τ で 63 %
time: 200ms/div
trigger: ch1 rising 2.5V
ch1: {wave: square 0.5Hz 2.5V offset 2.5V, range: 1V/div, position: -3div}
ch2: {wave: ch1 | rc 200ms, range: 1V/div, position: -3div}
cursors: [0, 200ms]
measure: [vmax, rise]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/scope/08-cap-series-parallel-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図7 直列 (50 µF、τ = 0.05 秒) — 同じ尺度で 4 倍速く立ち上がる
time: 200ms/div
trigger: ch1 rising 2.5V
ch1: {wave: square 0.5Hz 2.5V offset 2.5V, range: 1V/div, position: -3div}
ch2: {wave: ch1 | rc 50ms, range: 1V/div, position: -3div}
cursors: [0, 50ms]
measure: [vmax, rise]
```

</details>

図6 と図7 は同じ 200 ms/div で並べてある。カーソル X2 の所で CH2 はどちらも約 3.16 V
(5 V × 0.63) で、そこまでにかかる時間が 0.20 秒と 0.05 秒と 4 倍違う。図7 は X1 と X2 が
近いので名札が重なる。値は図の下の読み値の表で読む。

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| R1, R2 | 抵抗 (1/4 W) | 1 kΩ |
| C1, C2, C3, C4 | 電解コンデンサ | 100 µF (16 V 以上) |
| S1 | 押しボタン (押している間だけ充電) | — |
| — | 電源 | 5 V (USB) |

## 見るべき値

| 経過時間 | 並列 (τ = 0.20秒) の充電率 | 直列 (τ = 0.05秒) の充電率 |
| --- | --- | --- |
| 0.05 秒 | 約 22% (計算値) | 約 63% (1τ) |
| 0.20 秒 (1τ<sub>par</sub>) | 約 63% | 約 98% (4τ) |
| 0.60 秒 (3τ<sub>par</sub>) | 約 95% | ほぼ 100% |
| 1.00 秒 (5τ<sub>par</sub>) | 約 99% (ほぼ満充電) | ほぼ 100% |
| CH2 が 3.16 V (63%) になる時間 (図6・図7 のカーソル) | 約 0.20 秒 | 約 0.05 秒 |
| CH2 の Rise (10〜90 %、図6・図7) | 約 0.44 秒 (2.2τ、計算値) | 約 0.11 秒 (2.2τ、計算値) |

同じ 1 秒待つと、直列 (50 µF) はとうに満充電で、並列 (200 µF) はようやく
99% に届く。**同じ部品でも、直列・並列で「充電にかかる時間」が大きく違う**。

## LTspice での確かめ

`sim/08-cap-series-parallel.cir` で、並列 (100 µF × 2) と直列 (100 µF × 2) を 1 kΩ で充電する過渡解析をした (5 V)。

<details><summary>結果の表</summary>

| 経過時間 | 並列の充電率 (本文) | 並列 (LTspice) | 直列の充電率 (本文) | 直列 (LTspice) | 判定 |
| --- | --- | --- | --- | --- | --- |
| 0.05 秒 | 約 22 % | 22.1 % | 約 63 % | 63.2 % | 合う |
| 0.20 秒 | 約 63 % | 63.2 % | 約 98 % | 98.2 % | 合う |
| 0.60 秒 | 約 95 % | 95.0 % | ほぼ 100 % | 100 % | 合う |
| 1.00 秒 | 約 99 % | 99.3 % | ほぼ 100 % | 100 % | 合う |

</details>

CH2 が 3.16 V になる時間は並列 0.200 秒・直列 0.050 秒。Rise (10〜90 %) は τ の 2.2 倍 (0.44 秒・0.11 秒) で、RC の式のとおり。

## 出典

自作。

参考: [コンデンサ (Wikipedia)](https://ja.wikipedia.org/wiki/コンデンサ)、[時定数 (Wikipedia)](https://ja.wikipedia.org/wiki/時定数)、[Lessons in Electric Circuits Vol. I 第 13 章 Capacitors](https://www.ibiblio.org/kuphaldt/electricCircuits/DC/DC_13.html)
