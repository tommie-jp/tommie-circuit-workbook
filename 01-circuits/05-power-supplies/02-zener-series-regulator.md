---
book: circuits
chapter: 5
id: 5-2
title: ツェナー + Tr のシリーズレギュレータ
tier: 50
source: 自作
board: BB
era: 古
reviewed: 2026-12-05
---

# 5-2 ツェナー + Tr のシリーズレギュレータ

12 V の電源から、負荷の電流が変わっても約 4.3 V を保つ電源を、ツェナーダイオードとトランジスタ 1 石で作る。
入力の電圧を一定の出力電圧に整える回路を**レギュレータ**という。次の 5-3 で使う 3 端子レギュレータ (IC) が
無かった時代の定番で、IC の中で起きていることを部品単位で目で追える。

ツェナーダイオードは、逆向き (カソードを + 側) に電圧を掛けると、決まった電圧 (ツェナー電圧) で電流を通し始める。
通す電流が多少変わっても、両端の電圧はほぼツェナー電圧のまま保たれる。この性質を基準電圧に使う。
負荷と直列に入れたトランジスタで電圧を落として出力を保つので、この方式を**シリーズレギュレータ**という。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/05-power-supplies/circuit/02-zener-series-regulator.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 ツェナー + Tr のシリーズレギュレータ (CH1 は出力の電圧)
parts:
  V1: vsource 1,1 1,6 12
  G1: ground 1,6
  Rz: resistor 3,1 3,3 1.2k
  DZ: zener 3,6 3,3 5V1
  Q1: npn 6,3 2SC1815
  RL: resistor 8,4 8,6 220
  M1: voltmeter 10,4 10,6 l=$\mathrm{CH1}$
wires:
  - vin -- 3,1 -- 6,1
  - 6,1 |- Q1.C
  - 3,3 -| Q1.B
  - Q1.E |- 8,4
  - gnd -- 3,6 -- 8,6 -- 10,6
  - 8,4 -- 10,4
points:
  vin: 1,1
  gnd: 1,6
style:
  grid: on
```

</details>

- Rz は DZ に電流を流す抵抗で、DZ (5.1 V 品) が基準になる。Q1 のベースは
  DZ の両端の電圧に固定される。この回路の DZ の電流は約 5.8 mA で、そのときのツェナー電圧は
  約 4.9 V (下の「ツェナー電圧の確かめ」)
- 出力電圧 = ツェナー電圧 − V<sub>BE</sub> ≈ 4.9 − 0.6 = 4.3 V。V<sub>BE</sub> はベースとエミッタの間の電圧で、
  エミッタはベースよりダイオード 1 個分 (約 0.6 V) 低くなる (2-2 のエミッタフォロアと同じ形)
- Q1 はベース電流の hFE 倍 (hFE は直流の電流増幅率 = コレクタ電流 ÷ ベース電流) を、
  コレクタ (V<sub>in</sub> 側) から負荷へ流す。DZ と Rz は小さなベース電流を出すだけで済む
- 入力 (12 V) と出力 (4.3 V) の差はすべて Q1 で熱になる。負荷電流が大きいと
  Q1 が発熱するのがこの方式の弱点で、3 端子レギュレータも同じ弱点を持つ

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/05-power-supplies/breadboard/02-zener-series-regulator.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードに組む (1+ を出力の 7 列へ、1− を GND へ)
board: half
parts:
  Rz: resistor b5 b9 1.2k
  DZ: zener/do35 d13(A) d9(K) 1N5231B
  Q1: transistor g7(E) g8(C) g9(B) 2SC1815
  RL: resistor i7 i13 220
  PSU:
    type: device
    at: top
    label: 電源 12V (AC アダプタ)
    pins: ["+", "-"]
  AD:
    type: device
    at: bottom
    label: Analog Discovery (Scope)
    pins: [1+, 1-]
wires:
  - PSU.+ -- +t2 red
  - PSU.- -- -t3 black
  - +t5 -- a5 red
  - a13 -- -t13 black
  - e9 -- f9 orange
  - j8 -- +b8 red
  - j13 -- -b13 black
  - +t29 -- +b29 red
  - -t30 -- -b30 black
  - AD.1+ -- j7 orange
  - AD.1- -- -b20 black
```

</details>

- ツェナー (DZ) は帯のある側 (カソード) を 9 列、アノードを 13 列に挿す。
  アノードは a13 から − レールへ、カソードは Rz とベースへつなぐ
- Q1 は E・C・B を g 行の 7・8・9 列に挿す。コレクタ (8 列) は j8 から下の + レール (+12 V) へ直結し、
  ベース (9 列) は e9 から f9 への溝をまたぐ線で DZ・Rz の接続点へつなぐ。エミッタ (7 列) が出力で、
  RL (220 Ω (オーム)、7→13 列) が負荷。13 列は j13 から − レールへ落とす
- 12 V は AC アダプタ (または電源装置) から入れる。Analog Discovery の Supplies は ±5 V までで、
  12 V は出せない。AD3 は出力を見る計器だけに使う (1+ を出力の 7 列 `j7`、1− を GND の − レール `-b20` へ)
- 上下のレールは右端 (+ は 29 列、− は 30 列) でつなぐ

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| Rz | 抵抗 (ツェナー電流) | 1.2 kΩ |
| DZ | ツェナーダイオード (0.5 W) | 5.1 V (1N5231B など。20 mA で 5.1 V の品) |
| Q1 | NPN トランジスタ | 2SC1815 |
| RL | 抵抗 (負荷、出力電流 19.5 mA 相当) | 220 Ω |
| — | 計器 | Analog Discovery 3 の Scope (1+ = 出力、1− = GND)。直流の電圧を読む電圧計として使う |
| — | 入力電源 | 12 V (AC アダプタ。AD3 の Supplies は 5 V までなので使わない) — レギュレータは入力と出力の差を Q1 の発熱で捨てる方式なので、出力 (約 4.3 V) より高い入力が要る |

## 計器の設定

計器は Analog Discovery 3 の Scope (1+ = 出力、1− = GND) か、テスター。この題は直流の電圧と電流だけを見るので、
オシロの波形の図は付けない (時間で変わる量が無く、読み値の数字で足りる)。Scope は DC カップリング・1 V/div で出力の電圧を読む。

## 見るべき値

表の値は計算値。hFE ≈ 150 (2SC1815 の代表値) とする。電圧はテスターの DC 電圧レンジで、− 側の棒を GND (− レール) に当てて測る。
出力電流は、測った出力電圧を 220 Ω で割って求める。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| DZ の両端 (ベース電圧) | 約 4.9 V | 5.8 mA でのツェナー電圧 (目安。下の確かめ) |
| 出力電圧 (エミッタ、RL の両端) | 約 4.3 V | 4.9 V − V<sub>BE</sub> (0.6 V) |
| 出力電流 (RL = 220 Ω) | 約 19.5 mA | 4.3 V ÷ 220 Ω |
| ツェナー電流 | 約 5.8 mA | (Rz を流れる電流 5.9 mA、(12 − 4.9) / 1.2 kΩ) − (ベース電流 約 0.13 mA、19.5 mA ÷ 150) |
| DZ の損失 | 約 28 mW | 4.9 V × 5.8 mA。0.5 W 品の 1/10 以下 |
| Q1 の損失 | 約 150 mW | (12 V − 4.3 V) × 19.5 mA。2SC1815 の 400 mW 以内 |

**ツェナー電圧の確かめ**: ツェナーダイオードの品番の電圧は、決まった試験電流 I<sub>ZT</sub> で測った値。
[Vishay の 1N5221〜1N5267 のデータシート](https://www.vishay.com/docs/85588/1n5221.pdf)では、1N5231B は I<sub>ZT</sub> = 20 mA で V<sub>Z</sub> = 5.1 V
(B は ±5 %、4.85〜5.36 V)、そこでの動作抵抗 Z<sub>ZT</sub> は最大 17 Ω。電流が 20 mA より少ないと
電圧は少し下がる。下がり方を Z<sub>ZT</sub> で見積もると、

- 式: V<sub>Z</sub>(5.8 mA) ≈ V<sub>Z</sub>(20 mA) − Z<sub>ZT</sub> × (20 mA − 5.8 mA)
- 代入: 5.1 V − 17 Ω × 14.2 mA = 5.1 V − 0.24 V
- 結果: 約 4.86 V → 約 4.9 V

データシートの曲線 (Fig. 7) はこの差を読める細かさが無いので、これは目安。±5 % の個体差 (±0.26 V) と
同じくらいの大きさなので、組んだら DZ の両端を測って、表の値をその実測から計算し直すとよい。
1 W 品 (1N4733A など) は I<sub>ZT</sub> が 49 mA と大きく、5.8 mA ではさらに大きく下がるので、この回路には 0.5 W 品を使う。

電源を 9〜12 V の範囲で変えても、出力はほぼ 4.3 V のままになる (ツェナーが基準を保つ限り)。
V<sub>in</sub> を 6 V 以下に下げると、Rz を流れる電流 (V<sub>in</sub> − 4.9 V) / 1.2 kΩ が 1 mA を割る (6 V で約 0.9 mA)。
ここからベース電流 (約 0.13 mA) を引いた残りがツェナーの電流で、少なくなるほどツェナー電圧は下がる
(ツェナーは電流が少ない所では電圧を保つ力が弱い)。基準電圧が下がるので、出力も下がり始める。
入力が下がって出力を保てなくなることを**ドロップアウト**という。

## LTspice での確かめ

LTspice (入力 12 V、DZ は 20 mA で 5.1 V・動作抵抗 17 Ω に合わせたモデル、Q1 は 2SC1815 の近似のモデル。実測ではない) では、
DZ の両端は 4.84 V、DZ の電流は 5.9 mA で、上の計算 (4.9 V・5.8 mA) と合う。出力は 4.11 V、出力電流は 18.7 mA で、表の 4.3 V・19.5 mA より少し低い。
表は V<sub>BE</sub> を 0.6 V としたが、19 mA 流れる Q1 の V<sub>BE</sub> はモデルで 0.73 V になるため。実物の出力は 4.1〜4.3 V の間に入る。
入力を 9 V にすると出力は 4.05 V、6 V でも 3.98 V で、入力を 6 V 下げても出力は 0.13 V しか動かない。
ツェナー電流は 6 V で 1.0 mA まで下がり、上の見積もり (0.9 mA) と合う (デッキは `sim/02-zener-series-regulator.cir`)。

## 出典

自作。
参考: [ツェナーダイオード (Wikipedia)](https://ja.wikipedia.org/wiki/ツェナーダイオード)、[Linear regulator (Wikipedia)](https://en.wikipedia.org/wiki/Linear_regulator)、[Lessons In Electric Circuits Vol. III 第 3 章 (ダイオードと整流)](https://www.ibiblio.org/kuphaldt/electricCircuits/Semi/SEMI_3.html)
