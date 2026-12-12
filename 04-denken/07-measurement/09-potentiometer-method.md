---
book: denken
chapter: 7
id: 7-9
title: 電位差計法 — 電流を流さずに電圧を測る
tier: 200
source: 自作
board: BB
---

# 7-9 電位差計法 — 電流を流さずに電圧を測る

電圧計は、測る所から少しだけ電流を取る。測る電源に内部抵抗があると、その電流で内部抵抗に電圧降下ができ、
電圧計は起電力より低く読む (7-2 の倍率器・7-3 のつなぎ方と同じ話)。**電位差計**は、別の電源で作った
分かっている電圧 (摺動抵抗の途中の電圧) を測る電圧に突き合わせ、**検流計の電流が 0 になる所**を探す。
0 のときは測る電源から電流を 1 µA (マイクロアンペア) も取っていないので、内部抵抗がいくら大きくても起電力そのものが読める。
これが零位法 (7-14) の代表例である。

単 3 電池に 100 kΩ (キロオーム) の抵抗を直列にして「内部抵抗の大きい電源」のモデルにし、AD のオシロの入力 (1 MΩ) で
直に読んだ値と、電位差計で読んだ値を比べる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| V_W = k × V_T | 摺動抵抗の途中 W の電圧。k は下の端からの割合、V_T は摺動抵抗の両端の電圧 |
| V_N = (V_W − E_x) × R_in ÷ (R_in + r) | 検出器 (CH1、入力抵抗 R_in = 1 MΩ) の読み。E_x は測る起電力、r は内部抵抗 |
| V_W = E_x のとき V_N = 0、電流 0 | 平衡。読みは r によらない |
| V_直 = E_x × R_in ÷ (R_in + r) | 電圧計 (R_in) で直に読んだ値。r が大きいほど低く読む |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/07-measurement/circuit/09-potentiometer-method.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 電位差計。摺動抵抗の電圧と電池の電圧を比べる
parts:
  V1: vsource 1,2 1,8 5
  RA: resistor 3,2 3,4 10k l=$\mathrm{R_A}$
  RP: potentiometer 3,4 3,7 l=$\mathrm{R_P}$
  M2: voltmeter 6,5.5 6,8 l=$\mathrm{CH2}$
  Ri: resistor 6,5.5 9,5.5 100k l=$r$
  B1: battery 10,5.5 12,5.5 1.55 l=$E_x$
  GA: galvanometer 13,5.5 13,8 l=$\mathrm{CH1}$
  G1: ground 1,8
wires:
  - 1,2 -- 3,2
  - 3,7 -- 3,8
  - RP.w -- 6,5.5
  - 9,5.5 -- 10,5.5
  - 12,5.5 -- 13,5.5
  - 1,8 -- 3,8 -- 6,8 -- 13,8
notes:
  - text 3.3,6.4 left small: 10 kΩ
  - text 5,5 blue: W
  - text 12.7,5 blue: N
  - text 9.5,4.3 orange: 測る電池 (内部抵抗 r)
style:
  standard: jis
  pitch: 1.2
```

</details>

- V1 は AD の Supplies の V+ (5 V)。R_A (10 kΩ) と R_P (半固定抵抗 10 kΩ) に約 0.25 mA の**作業電流**を流す。
  R_P が摺動抵抗 (すべり線) にあたり、両端の電圧は約 2.5 V。ワイパー W の電圧を CH2 で読む
- 測る電池は単 3 電池 1 本 (起電力 E_x、新しいアルカリなら 1.55 V 前後) と、内部抵抗のモデル r (100 kΩ) の直列。
  電池の + を r を通して W に、電池の − (N) を CH1 につなぐ
- CH1 (入力抵抗 1 MΩ) が検流計の代わり。N の電圧は、ループを流れる電流 × 1 MΩ。**電流が 0 なら N は 0 V**
- 電池は GND から浮かせて使う。電池の − を GND につながない (つなぐと CH1 が短絡され、平衡が分からない)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/07-measurement/breadboard/09-potentiometer-method.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  RA: resistor b5 b10 10k
  RP: potentiometer/trimmer h10(1) h11(w) h12(3) 10k
  Ri: resistor b14 b19 100k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, 2+, 2-, 1-, 1+]
  BAT:
    type: device
    at: top
    label: 単3電池 1本
    pins: ["-", "+"]
wires:
  - AD.V+ -- +t2 red
  - AD.GND -- -t3 black
  - +t5 -- a5 red
  - e10 -- f10 yellow
  - j12 -- -b12 black
  - f11 -- e11 blue
  - AD.2+ -- a11 blue
  - AD.2- -- -t13 black
  - d11 -- d14 blue
  - d19 -- d26 orange
  - BAT.+ -- a26 orange
  - BAT.- -- a23 green
  - c23 -- c21 green
  - AD.1+ -- a21 green
  - AD.1- -- -t17 black
  - -t29 -- -b29 black
```

</details>

- 5 列から R_A (5〜10 列)、10 列から黄色の線で溝を渡って R_P の 1 番 (h10)。R_P の 3 番 (h12) を下の GND のレールへ。
  上と下の GND のレールは 29 列でつなぐ
- R_P のワイパー (h11) は青の線で上の段の 11 列へ上げる。11 列が W で CH2 (2+)。W から青の線で 14 列へ出し、
  r (100 kΩ、14〜19 列) と橙の線で 26 列の電池の + へ
- 電池の − (23 列) は緑の線で 21 列へ渡し、CH1 (1+) を挿す。21〜23 列が N
- **r を 0 にする段**では、14 列と 19 列の間に線を 1 本足す (e14〜e19)

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| R_A | 抵抗 1/4 W | 10 kΩ |
| R_P | 半固定抵抗 (1 回転) | 10 kΩ (B10K)。多回転形 (10 回転) があれば合わせやすい |
| r | 抵抗 1/4 W | 100 kΩ (内部抵抗のモデル) |
| 電池 | 単 3 アルカリ電池 1 本と電池ボックス | 1.5 V (起電力は 1.55 V 前後と見た。個体で違う) |
| — | 電源 | AD の V+ 5 V (流れるのは 0.25 mA) |

## 手順

1. **直に読む** — 電池の − (23 列) を GND のレールへつなぎ替え、CH1 を r の左の端 (14 列) に挿し替える。
   11 列と 14 列の間の青の線は抜く。CH1 の読みが「1 MΩ の電圧計で直に読んだ値」
2. 図2 の形に戻す。R_P を回し、CH1 の読みが 0 V をまたぐ所を探す。最後は 10 mV/div・Average 16 回で、0 ± 0.5 mV に入れる
3. 平衡したときの CH2 (W の電圧) が E_x。CH1 の読みが 0 の間、電池からは電流が出ていない
4. W の電圧を平衡から ±50 mV ずらし、CH1 の読みを書き取る (図3 の傾き)
5. r を短絡する線を足して 2〜4 をくり返す。平衡する W の電圧は変わらず、傾きだけが変わる

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V |
| Scope | CH1 = N (GND 基準、検流計の代わり)、10 mV/div。CH2 = W、500 mV/div。Average を 16 回 |
| Measure | CH1・CH2 の Average |

この題はオシロの図を付けない — 見るのは直流の電圧だけ。代わりに、W の電圧と CH1 の読みの関係をグラフにした (図3)。

### オシロスコープと信号発生器

CH1・CH2 とも GND 基準なので、汎用のオシロなら先端を N と W に、グランドクリップを GND のレールに当てる
([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md))。汎用オシロの入力も 1 MΩ が多く、表はそのまま使える。
10 MΩ の入力のテスターを CH1 の代わりにしてもよい (傾きが少し大きくなるだけで、平衡の点は同じ)。
直流電源は電流制限を 10 mA に ([0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。

## 見るべき値

計算値。E_x = 1.55 V、r = 100 kΩ、オシロの入力 1 MΩ。

| 測り方 | W の電圧 (CH2) | CH1 の読み | 電池から取る電流 | E_x として読む値 |
| --- | --- | --- | --- | --- |
| 直に読む (手順 1) | — | 1.409 V | 1.41 µA | 1.409 V (−9.1 %) |
| 電位差計、平衡から −50 mV | 1.500 V | −45.5 mV | −0.045 µA | — |
| **電位差計、平衡** | **1.550 V** | **0 V** | **0** | **1.550 V** |
| 電位差計、平衡から +50 mV | 1.600 V | +45.5 mV | +0.045 µA | — |

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/07-measurement/graph/09-potentiometer-method.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図3 CH1 の読みが 0 になる W の電圧が起電力 — r によらず 1.55 V
x: Wの電圧 V 1.45..1.65
y: CH1の読み mV -100..100
lines:
  r 100kΩ mV: 909.1 * (x - 1.55)
  r 0 mV: 1000 * (x - 1.55)
notes:
  - mark 1.5
  - mark 1.55
  - mark 1.6
```

</details>

平衡したとき R_P の割合 k は約 0.62 (下の端から 6.2 kΩ)。

分かること:

- **電位差計は、測る電源に電流を流させない。** 平衡では電池の電流が 0 なので、r (100 kΩ) の電圧降下も 0 で、
  読みは起電力そのもの。直に読むと 1 MΩ の入力が 1.41 µA を取り、r で 0.14 V 落ちて 9.1 % 低く読む
- **平衡の点は r によらない。** 図3 の 2 本の線は同じ 1.55 V で 0 を横切る。r が変えるのは傾き (感度) だけで、
  r が大きいほど平衡の近くで振れが小さく、合わせにくくなる
- 読みの確かさは、W の電圧の確かさで決まる。本物の電位差計は、起電力の分かった標準電池を先につないで作業電流を
  合わせ (標準化)、目盛を長さの比 E_x = E_s × l_x ÷ l_s で読む。ここでは CH2 が目盛の代わり
- 8 bit のオシロや分解能の粗いテスターでも、0 を見るだけなら確度は要らない。0 の近くで感度の高い計器が要る

## LTspice での確かめ

`sim/09-potentiometer-method.cir` で、R_P の割合 k を 3 通り (0.6024・0.6227・0.6429) にした回路と、直に読む回路の
直流の動作点を求めた。オシロの入力は 1 MΩ の抵抗。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 直に読む | 1.409 V | 1.4091 V | 合う |
| W = 1.500 V の CH1 | −45.5 mV | −45.6 mV (W = 1.4999 V) | 合う |
| 平衡 W = 1.550 V の CH1 | 0 V | 0.09 mV (k を 4 桁に丸めた分) | 合う |
| W = 1.600 V の CH1 | +45.5 mV | +45.5 mV | 合う |
| r = 0 の傾き (算術) | 1000 mV/V | 1 MΩ ÷ (1 MΩ + 0) = 1 | 合う |

</details>

## 出典

自作。

参考: [電位差計 (Wikipedia)](https://ja.wikipedia.org/wiki/電位差計)、[零位法 (Wikipedia)](https://ja.wikipedia.org/wiki/零位法)、
[Analog Discovery 3 の仕様 (入力抵抗 1 MΩ)](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Specifications_1123.pdf)
