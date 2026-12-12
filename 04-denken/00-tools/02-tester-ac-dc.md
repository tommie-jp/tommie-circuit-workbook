---
book: denken
chapter: 0
id: 0-2
title: テスターの直流と交流 — 平均値形と真の実効値形で方形波の読みが違う
tier: 50
source: 自作
board: BB
---

# 0-2 テスターの直流と交流 — 平均値形と真の実効値形で方形波の読みが違う

安いテスターの交流電圧レンジは、波形を整流した**平均値**を測り、正弦波だと
仮定した係数 (波形率 1.11) を掛けて実効値として表示する (**平均値形**)。
高級なテスターは波形によらず実効値そのものを計算する (**真の実効値形**)。
正弦波ならどちらも同じ値を示すが、**方形波では違う値が出る**。この差を実際に見る。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| V_rms = V_m (対称な方形波) | 方形波の実効値は振幅そのもの (常に ±V_m だから) |
| 平均値形の表示 = 1.11 × (整流した平均値) | 波形率 1.11 は**正弦波専用**の係数。整流平均値は方形波でも V_m |
| 誤差 = (表示 − 真の値) / 真の値 | 方形波を平均値形で読んだときのずれ |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/00-tools/circuit/02-tester-ac-dc.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 方形波を 2 種類のテスターで読む
style:
  standard: jis
parts:
  V1: square 1,1 1,9 l=$\mathrm{W1}$
  R1: resistor 3,1 5,1 1k
  M1: voltmeter 3,5 5,5 l=$\mathrm{RMS}$
  M2: voltmeter 3,7 5,7 l=$\mathrm{AVG}$
  G1: ground 1,9
wires:
  - 1,1 -- 3,1
  - 5,1 -- 9,1
  - 9,1 -- 9,9
  - 9,9 -- 1,9
  - 3,1 -- 3,5
  - 5,1 -- 5,5
  - 3,5 -- 3,7
  - 5,5 -- 5,7
```

</details>

- V1 は AD の波形発生器 (W1)。方形波、振幅 1 V、オフセット 0 V (±1 V を往復する)
- R1 はただの負荷。値はテスターの入力インピーダンスより十分小さければよい
- M1 が真の実効値形、M2 が平均値形のテスター。**同じ R1 の両端を同時に測る**
  (実際にはテスターを 1 台ずつ順に当ててもよい)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/00-tools/breadboard/02-tester-ac-dc.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  R1: resistor c5 c10 1k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, W1, 1+, 1-]
wires:
  - AD.GND -- -t3 black
  - AD.W1 -- a5 yellow
  - c10 -- -t10 black
  - AD.1+ -- b5 blue [v20, h-17, v106]
  - AD.1- -- -t12 black
notes:
  - text: "R1 の両端 (5・10 列) にテスターを当てる。実効値形と平均値形を順に 2 回読む"
```

</details>

- R1 の両端 (5 列と 10 列) が測定点。テスターのリードをここに当てる
- AD3 の Scope は 1+ (青) を 5 列に、1− (黒) を GND のレールへ挿す (図3)。
- AD の GND とテスターの GND 側 (COM) は共通にする。別々の電源で浮かせない

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Square、1 kHz、Amplitude 1 V、Offset 0 V、Symmetry 50 % (デューティ比 50 %) |
| テスター 1 | 交流電圧レンジ、真の実効値形 (カタログに "True RMS" と書いてある機種) |
| テスター 2 | 交流電圧レンジ、平均値形 (無印の安価な機種。多くのアナログテスターもこちら) |

Wavegen の周波数は 1 kHz 程度までにする。安いテスターの交流レンジは
数百 Hz より上で応答が落ちる機種があるため。

### オシロスコープと信号発生器

W1 はファンクションジェネレータ (FG) の OUT に替え、出力を High-Z にする
([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)、[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。芯を 5 列 (R1 の左端)、外皮を GND のレールへ。
振幅を Vpp で入れる機種では、±1 V の方形波は 2 Vpp (Offset 0 V、Duty 50 %)。

- FG の出力の 50 Ω (オーム) と R1 (1 kΩ) で分かれて、R1 の両端は 1 V × 1000 / 1050 = 0.95 V に下がる。
  M1 は 0.95 V、M2 は 1.06 V になる (計算値)。M2 ÷ M1 = 1.11 は変わらない。
  表の値にそろえるなら、M1 が 1.00 V を示すまで振幅を上げる (約 2.1 Vpp)
- テスターは電池で動き、大地から浮いている。COM を GND のレールに当ててよい

### オシロスコープで波形を見る

テスターの読みの違いは、波形そのものは同じでも「何を計算するか」が違うことから生まれる。
AD3 の Scope で、R1 の両端の波形 (CH1) と、それを全波整流した形 (Scope の Math で |CH1| を作る) を並べて見る。

| 項目 | 値 |
| --- | --- |
| CH1 (1+) | R1 の左端 (5 列)。500 mV/div、0 V を画面の中央に置く (双極の波) |
| 1− | GND |
| Math | abs(CH1)。CH1 と同じ 500 mV/div |
| 時間レンジ | 500 µs/div (マイクロ秒、1 kHz が 2 周期) |
| トリガ | CH1 の立ち上がり、0 V |
| Measurements | CH1: RMS・DC (平均)。Math: DC (平均) |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/00-tools/scope/02-tester-ac-dc.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 方形波 (CH1) とその整流 (M) — 整流平均は 1 V、実効値も 1 V
time: 500us/div
ch1: {wave: square 1kHz 1V duty 50% offset 0V, range: 500mV/div, position: 0div}
math: {expr: abs(ch1), unit: V, range: 500mV/div, position: 0div}
trigger: ch1 rising 0V
cursors: [250us, 750us]
measure: [rms, avg]
```

</details>

- CH1 は ±1 V を行き来する方形波で、実効値 (RMS) は 1.00 V、平均 (DC) は 0 V。M1 (真の実効値形) の読みと同じ
- Math (|CH1|) は常に 1 V の一定値で、整流平均は約 1.00 V (check の読みは 999 mV、標本化の端数)。M2 (平均値形) はこの 1.00 V に 1.11 を掛けて 1.11 V と表示する
- カーソルは 250 µs (CH1 が +1 V の間) と 750 µs (−1 V の間)。CH1 は +1 V と −1 V、Math は両方とも 1 V と読める
- 図の振幅は表の値 (1 V) にそろえた。実際に FG の 50 Ω で 0.95 V に下がる分は、上の注のとおり振幅を上げて補う

## 見るべき値

計算値。振幅 1 V の対称な方形波 (デューティ比 50 %、平均 0 V) は、
整流すると常に 1 V なので整流平均値も 1 V。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| M1 (真の実効値形) | 1.00 V | 方形波の実効値は振幅そのもの (V_rms = V_m) |
| M2 (平均値形) | 1.11 V | 整流平均値 1 V に正弦波用の係数 1.11 を掛けてしまうため |
| M2 の誤差 | +11 % | 正弦波以外の波形では平均値形は正しい実効値を示さない |

分かること:

- **正弦波でしか校正が合わない。** 平均値形のテスターは方形波・三角波・
  ひずんだ波形で実効値から外れた値を示す (7-6 の波形率で一般化する)
- 方形波は R1 に流れる電流の実効値も 1 V ÷ R1 で正しく計算できる
  (電力の計算に実効値を使う理由は 3-1 で扱う)
- 三角波 (Symmetry 50 %) に替えると、整流平均値は 0.5 V、真の実効値は
  1/√3 ≈ 0.577 V になり、平均値形は 1.11 × 0.5 = 0.555 V を示す
  (真の値との誤差は約 −3.8 %。方形波より誤差が小さい)

## LTspice での確かめ

`sim/02-tester-ac-dc.cir` で、振幅 1 V・1 kHz の方形波と三角波を過渡解析し、実効値 (RMS) と整流平均値を読んだ。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 方形波の実効値 | 1.00 V | 1.000 V | 合う |
| 方形波の整流平均値 × 1.11 | 1.11 V | 1.000 × 1.11 = 1.11 V | 合う |
| 方形波の誤差 | +11 % | +11 % | 合う |
| 三角波の整流平均値 / 実効値 | 0.5 V / 0.577 V | 0.500 V / 0.577 V | 合う |
| 三角波の平均値形の表示と誤差 | 0.555 V、約 −3.8 % | 0.555 V、−3.9 % | 合う |

</details>

## 出典

自作。テスターの平均値形・実効値形の違いは市販テスターの取扱説明書に共通する
一般的な説明 (固有の製品名は挙げていない)。

参考: [テスター](https://ja.wikipedia.org/wiki/%E3%83%86%E3%82%B9%E3%82%BF%E3%83%BC)、[実効値](https://ja.wikipedia.org/wiki/%E5%AE%9F%E5%8A%B9%E5%80%A4)
