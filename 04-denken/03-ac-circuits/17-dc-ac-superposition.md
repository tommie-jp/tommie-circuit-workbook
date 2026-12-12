---
book: denken
chapter: 3
id: 3-17
title: 直流と交流の重ね合わせ — 実効値の合成
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 3-17 直流と交流の重ね合わせ — 実効値の合成

直流の電源と交流の電源を 1 つの抵抗に同時につなぐと、抵抗の電圧は直流に交流が乗った波になる。
この波の実効値は、**直流分の二乗と交流分の実効値の二乗を足した平方根**になる。直流は周波数 0 の成分と
みれば、3-14 の「調波の実効値の二乗和の平方根」と同じ式である。コンデンサで直流分を切り離すと、
交流分だけが残ることも確かめる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| v = V0 + √2 V1 sin ωt (ω はオメガ) | 直流分 V0 に、実効値 V1 の交流分が乗った波 |
| V = √(V0² + V1²) | 重ね合わせた波の実効値 |
| P = V² / R = V0² / R + V1² / R | 抵抗の電力は直流の電力と交流の電力の和 |
| V0 = (1/T)∫v dt | 直流分は 1 周期の平均値 |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/circuit/17-dc-ac-superposition.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 直流 (V+) と交流 (W1) を抵抗で重ね、コンデンサで交流分を取り出す
style:
  standard: jis
  pitch: 1.2
parts:
  V1: vsource 1,3 1,7 5 l=$\mathrm{Supplies}$
  R1: resistor 2,3 4,3 2k
  R3: resistor 5,3 5,7 1k
  M1: voltmeter 7,3 7,7 l=$\mathrm{CH1}$
  C1: capacitor 9,3 9,5 1u
  R4: resistor 9,5 9,7 100k
  M2: voltmeter 12,5 12,7 l=$\mathrm{CH2}$
  R2: resistor 13,3 15,3 1k
  V2: sine 16,3 16,7 l=$\mathrm{W1}$
  G1: ground 1,7
wires:
  - 1,3 -- 2,3
  - 4,3 -- 5,3 -- 7,3 -- 9,3 -- 13,3
  - 9,5 -- 12,5
  - 15,3 -- 16,3
  - 1,7 -- 5,7 -- 7,7 -- 9,7 -- 12,7 -- 16,7
```

</details>

- Supplies は AD の V+ の 5 V、W1 は波形発生器の 1 kHz・振幅 2.5 V。R1 (2 kΩ (キロオーム))・R2 (1 kΩ)・R3 (1 kΩ) の
  節点で 2 つが重なる。重ね合わせの理 (1-4) で、直流分は 5 V × 1 kΩ‖1 kΩ ÷ (2 kΩ + 500 Ω) = 1 V、
  交流分は 2.5 V × 2 kΩ‖1 kΩ ÷ (1 kΩ + 667 Ω) = 1 V (振幅)。節点の波は v = 1 V + 1 V sin ωt
- CH1 は節点 (R3 の電圧)。CH2 は C1 (1 µF) と R4 (100 kΩ) の高域通過の後ろで、直流分を除いた交流分
- C1・R4 の時定数は 0.1 s で、1 kHz の交流はほぼそのまま通る。R4 は節点に比べて十分大きいので、節点の波を
  ほとんど変えない (交流分が 0.4 % 下がる)

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| R1 | 抵抗 (1/4 W) | 2 kΩ |
| R2・R3 | 抵抗 (1/4 W) | 1 kΩ |
| R4 | 抵抗 (1/4 W) | 100 kΩ |
| C1 | フィルムコンデンサ | 1 µF (マイクロファラド)。直流 1 V が掛かるので、極性の無いフィルムにする |
| 電源 | AD の Supplies | V+ = 5 V |

V+ と W1 から流れる電流はどちらも最大 2.5 mA (計算値) で、この本の目安 10 mA (0-1) に収まる。
W1 には V+ からの直流 1 mA が流れ込むが、波形発生器はこれを吸い込める (出力は電圧源として働く)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/breadboard/17-dc-ac-superposition.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  R1: resistor c4 c10 2k
  R2: resistor d10 d16 1k
  R3: resistor h6 h10 1k
  C1: capacitor/film i10 i15 1u
  R4: resistor h15 h20 100k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, "1-", "1+", W1]
  SC:
    type: device
    at: bottom
    label: Analog Discovery (CH2)
    pins: ["2-", "2+"]
wires:
  - AD.V+ -- +t2 red
  - AD.GND -- -t3 black
  - AD.1- -- -t5 black
  - AD.1+ -- a10 blue
  - AD.W1 -- a16 yellow
  - +t4 -- a4 red
  - e10 -- f10 blue
  - j6 -- -b6 black
  - j20 -- -b20 black
  - SC.2- -- -b12 black
  - SC.2+ -- j15 green
  - -t29 -- -b29 black
```

</details>

- 4 列が V+ (上の + レールから赤い線)、16 列 (上) が W1、10 列が重ね合わせの節点 (1+)。節点は青い線で溝の下へ渡す
- 下の半分: R3 は 10 列から 6 列へ、C1 は 10 列から 15 列へ、R4 は 15 列から 20 列へ。6 列と 20 列から下の − レールへ落とす
- CH2 の 2 本はブレッドボードの下に分けた箱から入れる (2+ は 15 列、2− は下の − レール)。上下の − レールは 29 列でつなぐ

## 計器の設定

計器は Analog Discovery 3 (AD3)。Supplies の直流と Wavegen の交流を同時に出せ、Scope の Measure が平均値 (直流分) と実効値を同時に読めるため。

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V (V− は使わない) |
| Wavegen | W1: Sine、1 kHz、Amplitude 2.5 V、Offset 0 V |
| Scope | CH1・CH2 とも DC 結合、500 mV/div。CH1・CH2 とも 0 V を下から 2.5 目盛に置く。Time base 200 µs/div |
| Measure | CH1・CH2 の Average (直流分)・RMS (実効値)・Maximum・Minimum |
| Math | CH1 × CH1 / 1000 (R3 の瞬時電力)。その平均が R3 の電力 |

C1 と R4 は時定数 0.1 s なので、つないでから 1 s ほど待ち、CH2 の平均が 0 V に落ち着いてから読む。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/03-ac-circuits/scope/17-dc-ac-superposition.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 CH1 は 1 V の直流に 1 V の交流 (実効値 1.22 V)、CH2 は交流分だけ (0.707 V)
time: 200us/div
trigger: ch1 rising 1V
ch1: {wave: sine 1kHz 1V offset 1V, range: 500mV/div, position: -1.5div}
ch2: {wave: sine 1kHz 1V, range: 500mV/div, position: -1.5div}
math: {expr: ch1 * ch1 / 1000, unit: W, range: 1mW/div, position: -3.5div}
measure: [avg, rms, vmax, vmin]
```

</details>

CH2 の 0 V も CH1 と同じ位置 (下から 2.5 目盛) に置いたので、2 つの波の差が直流分 1 V に見える。

### オシロスコープと信号発生器

CH1・CH2 とも GND 基準なので、汎用のオシロでも先端を当てるだけでよい。端子の読み替えは
[回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md) と
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)。

- V+ は直流の電源装置で 5 V (電流制限は 10 mA ほど)。W1 は FG の OUT (High-Z)、Sine、1 kHz、振幅 2.5 V
- FG の出力の 50 Ω は R2 に足され、交流分は 0.98 V ほどになる (計算値)
- **オシロの入力の結合 (Coupling) を DC と AC で切り替えて見比べる。** AC 結合にすると、オシロの中の
  コンデンサが C1 と同じ働きをして、CH1 も CH2 と同じ交流分だけの波になる。平均値と実効値の読みも 0 V と 0.707 V に
  変わる。測っている物が「直流分も含めた実効値」か「交流分だけの実効値」かは、結合の設定で決まる
- テスターでも同じ区別がある。DC レンジは平均値 (1 V)、AC レンジは直流分を切った交流分 (0.707 V) を読む。
  AC+DC の真の実効値が読める機種なら 1.22 V

## 見るべき値

計算値 (節点 v = 1 V + 1 V sin ωt、R3 = 1 kΩ)。括弧は C1・R4 の枝の負荷を入れた値。

| 量 | 式 | CH1 (節点) | CH2 (C1・R4 の後ろ) |
| --- | --- | --- | --- |
| 直流分 (Average) | V0 | 1.00 V | 0 V |
| 交流分の実効値 | V1 = 1 / √2 | 0.707 V | 0.707 V (0.704 V) |
| 実効値 (RMS) | √(V0² + V1²) | **1.22 V** (1.223 V) | 0.707 V (0.704 V) |
| 単純な和 V0 + V1 | (誤り) | 1.71 V | — |
| Maximum / Minimum | V0 ± √2 V1 | 2.00 V / 0 V | 1.00 V / −1.00 V |
| R3 の電力 | V² / R3 | 1.50 mW (直流 1.00 mW + 交流 0.50 mW) | — |

分かること:

- **直流と交流を重ねた波の実効値は √(V0² + V1²)。** 1 V と 0.707 V の和の 1.71 V ではなく 1.22 V になる
- **電力は直流分と交流分の電力の和。** 直流と交流の積は 1 周期で平均すると 0 なので、2 つの電力は干渉しない。
  3-14 の調波どうしと同じ理由
- コンデンサは直流分を通さず、交流分だけを通す。CH2 の平均は 0 V で、実効値は交流分の 0.707 V だけ。
  トランジスタの増幅回路の結合コンデンサ (6-3) が、バイアスの直流を切って信号だけを渡すのも同じ働き
- 整流した電圧 (第 10 章) も直流分と交流分 (リップル) に分けて考える。リップルの多さを、交流分の実効値 ÷ 直流分で表した値がリップル率

## LTspice での確かめ

`sim/17-dc-ac-superposition.cir` で V+ = 5 V (R1 = 2 kΩ)、W1 = 2.5 V・1 kHz (R2 = 1 kΩ)、R3 = 1 kΩ、C1 = 1 µF と R4 = 100 kΩ の枝を過渡解析した (10〜20 ms の 10 周期で `.meas`)。C1 は動作点で 1 V に充電された所から始まる。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| CH1 の平均 (直流分) | 1.00 V | 1.000 V | 合う |
| CH1 の実効値 | 1.22 V (枝の負荷を入れて 1.223 V) | 1.223 V | 合う |
| CH1 の Maximum / Minimum | 2.00 V / 0 V | 1.996 V / 0.004 V | 合う (枝の負荷で 0.4 % 小さい) |
| R3 の電力 | 1.50 mW | 1.496 mW | 合う |
| CH2 の平均 / 実効値 | 0 V / 0.704 V | −1.4 mV / 0.704 V | 合う (平均の −1.4 mV は C1 の充電の残り) |
| V+・W1 の電流の最大 | 2.5 mA | 2.50 mA / 2.50 mA | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の WaveForms リファレンスマニュアル (Supplies・Wavegen・Scope の節。
機械からの取得を断るので URL は付けない)。

参考: [実効値](https://ja.wikipedia.org/wiki/%E5%AE%9F%E5%8A%B9%E5%80%A4)、[重ね合わせの原理](https://ja.wikipedia.org/wiki/%E9%87%8D%E3%81%AD%E5%90%88%E3%82%8F%E3%81%9B%E3%81%AE%E5%8E%9F%E7%90%86)
