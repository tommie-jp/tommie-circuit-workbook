---
book: denken
chapter: 8
id: 8-9
title: 三相の結線 — Y-Δ で位相が 30° ずれる
tier: 200
source: 自作
board: BB
---

# 8-9 三相の結線 — Y-Δ で位相が 30° ずれる

単相の変圧器を 3 台並べると三相の変圧器になる。1 次と 2 次をそれぞれ Y (星形) か Δ (デルタ、三角形) に結び、
組み合わせで Y-Y・Y-Δ・Δ-Y・Δ-Δ の 4 通りがある。**Y-Δ では 2 次の線間電圧が 1 次の線間電圧から 30° ずれる**
(角変位)。1 台の巻線にかかるのが、1 次では相電圧 (線間の 1/√3)、2 次では線間電圧そのものだから。
8-1〜8-6 の小型トランス (10 kΩ (キロオーム):8 Ω (オーム)) を 3 台使い、4-1 で作った三相の信号を 1 次に入れて、
1 次と 2 次の線間電圧の大きさと位相を比べる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| V_UV = √3 V_U ∠30° | 1 次 (Y) の線間電圧は相電圧の √3 倍で、30° 進む (4-2) |
| V_uv = V_U / n | 2 次 (Δ) の線間電圧 = 1 台の 2 次巻線の電圧。1 次の相電圧と同じ位相 |
| V_UV / V_uv = √3 n | 線間電圧の比は巻数比の √3 倍 (n ≒ 35.4 なら 61.2) |
| ∠V_uv − ∠V_UV = −30° | この結び方では 2 次が 30° 遅れる。2 次の結び順を逆回りにすると 30° 進む |
| V_open = V_a + V_b + V_c = 0 | Δ を閉じる前の開いた角の電圧。3 台の極性が正しければ 0 |

V_U = 1 V (振幅) なら V_UV = 1.732 V、V_uv = 1 V ÷ 35.36 = 28.3 mV。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/circuit/09-y-delta.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 Y-デルタ結線 (1 次は Y で中性点を GND に、2 次はデルタ)
style:
  standard: jis
  pitch: 1.6
parts:
  U: port 1.5,2.5 in
  V: port 1.5,5.5 in
  W: port 1.5,8.5 in
  M1: voltmeter 3,2.5 3,5.5 l=$\mathrm{CH1}$
  T1: transformer 5,3 10kto8
  T2: transformer 5,6 10kto8
  T3: transformer 5,9 10kto8
  G1: ground 4.5,4
  G2: ground 4.5,7
  G3: ground 4.5,10
  M2: voltmeter 6.5,4.5 8.5,4.5 l=$\mathrm{CH2}$
wires:
  - 1.5,2.5 -- 3,2.5 -| T1.A1
  - 1.5,5.5 -- 3,5.5 -| T2.A1
  - 1.5,8.5 -| T3.A1
  - T1.A2 -| 4.5,4
  - T2.A2 -| 4.5,7
  - T3.A2 -| 4.5,10
  - T1.B1 -| 8.5,2.5
  - 8.5,2.5 -- 8.5,4.5 -- 8.5,9.5
  - 8.5,9.5 -| T3.B2
  - T1.B2 -| 6.5,4.5
  - 6.5,4.5 -- 6.5,5.5
  - 6.5,5.5 -| T2.B1
  - T2.B2 -| 6.5,7.5
  - 6.5,7.5 -- 6.5,8.5
  - 6.5,8.5 -| T3.B1
notes:
  - text 8.7,2.5 left: u
  - text 6.3,5 right: v
  - text 6.3,8 right: w
  - text 2.5,11 small: 1 次 Y (中性点は GND)
  - text 7.5,11 small: 2 次 デルタ
```

</details>

- U・V・W は 4-1 の回路の 3 相 (U = W1 の 0°、V = W2 の −120°、W = OP アンプの出力の +120°。振幅 1 V、1 kHz)。中性点は 4-1 の GND
- T1〜T3 は 8-1 と同じトランス。1 次 (10 kΩ 側) の A1 を U・V・W に、A2 を GND (中性点) につなぐ (Y)
- 2 次 (8 Ω 側) は T1 の B2 を T2 の B1 へ、T2 の B2 を T3 の B1 へ、T3 の B2 を T1 の B1 へ (Δ)。
  3 台とも A1 と B1 が同じ極性の端子 (8-6 の減極性で確かめた向き) にそろえる
- M1 (CH1) は 1 次の線間 U–V、M2 (CH2) は 2 次の線間 u–v。どちらも差動
- 2 次は GND につながず浮かせる。AD の差動入力はそのまま挟める (下の「オシロスコープと信号発生器」)

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| T1〜T3 | 小型の出力トランス | 10 kΩ:8 Ω (8-1 と同じ物を 3 台。巻数比 約 35:1) |
| — | 三相の信号 | 4-1 の回路をそのまま使う (TL071 と 10 kΩ 3 本、AD の W1・W2・Supplies ±5 V) |

1 次に流れるのは励磁電流 (1 台 10 µA (マイクロアンペア)、8-2) だけで、TL071 にも Wavegen にも軽い。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/breadboard/09-y-delta.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 Y-Δ の結線と Analog Discovery
board: half
parts:
  T1: transformer c6(A1) c3(A2) f3(B1) f6(B2) 10kto8
  T2: transformer c15(A1) c12(A2) f12(B1) f15(B2) 10kto8
  T3: transformer c24(A1) c21(A2) f21(B1) f24(B2) 10kto8
  SRC:
    type: device
    at: top
    label: 4-1 の三相の信号
    pins: [N, U, V, W]
  AD:
    type: device
    at: bottom
    label: Analog Discovery
    pins: [2+, 2-, 1+, 1-, GND]
wires:
  - SRC.N -- -t2 black
  - SRC.U -- a6 yellow
  - SRC.V -- a15 green
  - SRC.W -- b24 purple
  - a3 -- -t3 black
  - a12 -- -t12 black
  - a21 -- -t21 black
  - b6 -- b8 yellow
  - e8 -- f8 yellow
  - b15 -- b17 green
  - e17 -- f17 green
  - h6 -- h12 white
  - h15 -- h21 orange
  - i24 -- i3 blue
  - AD.2+ -- j3 blue
  - AD.2- -- j6 white
  - AD.1+ -- j8 yellow
  - AD.1- -- j17 green
  - AD.GND -- -b27 black
  - -t29 -- -b29 black
```

</details>

- 3 台のトランスは 1 次を上のブロック、2 次を下のブロックに挿す。T1 は A1 = c6・A2 = c3・B1 = f3・B2 = f6、
  T2・T3 は 9 列ずつ右へずらした同じ挿し方 (A1 を右の列にしたのは、A2 から − レールへの線と U の線を交差させないため)
- 4-1 のブレッドボードから U・V・W・N (GND) の 4 本を持ってくる。A2 (3・12・21 列) は上の − レールへ (中性点)
- 2 次の Δ は下のブロックの線 3 本: 6 列 → 12 列 (v)、15 列 → 21 列 (w)、24 列 → 3 列 (u)
- CH1 の U と V は、上の 6 列・15 列から 8 列・17 列へ延ばし、溝を渡って下のブロックの j8・j17 で取る
- CH2 は 2+ = j3 (u)・2− = j6 (v)。上下の − レールは 29 列で結ぶ (AD の GND と 4-1 の GND を共通にする)
- **Δ を閉じる前に**、24 列 → 3 列の線 (i 行) を挿さずに、CH2 を i24 と i3 (開いた角) に当てて 0 V に近いことを確かめる。
  1 台の 2 次を逆に挿していると 56.6 mV が出る。そのまま閉じると Δ の中を大きな電流が回る

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen と Supplies | 4-1 のまま (W1: Sine 1 kHz 1 V 0°、W2: Sine 1 kHz 1 V −120°、±5 V) |
| Scope | CH1 = U–V (差動)、500 mV/div。CH2 = u–v (差動)、10 mV/div。200 µs/div (マイクロ秒) |
| Measure | CH1・CH2 の Amplitude と、CH1 に対する CH2 の Phase。CH2 は Average を 16 回 |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/scope/09-y-delta.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 1 次の線間 U–V (CH1) に対して、2 次の線間 u–v (CH2) は 30° 遅れる
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1.732V, range: 500mV/div}
ch2: {wave: sine 1kHz 28.3mV phase -30deg, range: 10mV/div}
measure: [vmax, freq, phase]
```

</details>

### オシロスコープと信号発生器

汎用の計器での読み替えは[回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md) と
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)、三相の信号の作り方は 4-1 の同じ節 (2 ch の FG と ±5 V の電源)。

汎用のオシロは先端とクリップが大地でつながるので、差動の 2 本を 2 回に分ける。

- 1 回目: CH1 の先端を U (j8)、CH2 の先端を V (j17)、クリップは 2 本とも − レール。Math の CH1 − CH2 が V_UV で、
  CH1 (V_U) より 30° 進む。振幅は 1.732 V
- 2 回目: CH1 は U のまま。CH2 のクリップを v (j6)、先端を u (j3) に当てる。浮いた Δ を v の 1 点で大地につなぐだけなので、
  電流の輪はできない。CH2 (V_uv、28.3 mV) は CH1 (V_U) と同じ位相
- 2 回を合わせると、V_uv は V_UV より 30° 遅れる。2 回目の CH2 は 10 mV/div・Average を 16 回にする

## 見るべき値

計算値。8-1 の等価回路を 3 台並べた (2 次は無負荷なので、巻線の電圧降下は無い)。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| CH1 (V_UV、振幅) | 1.732 V | 1 次の線間 = 相電圧 (1 V) の √3 倍 |
| CH2 (V_uv、振幅) | 28.3 mV | 1 台の 2 次巻線の電圧 = 1 V ÷ 35.36 |
| CH1 に対する CH2 の位相 | −30° | Y-Δ の角変位 |
| V_UV / V_uv | 61.2 | 巻数比 35.36 の √3 倍 |
| Δ を閉じる前の開いた角 | 0 V (逆に挿すと 56.6 mV) | 3 つの 2 次電圧の和が 0 |

分かること:

- **Y 側の巻線にかかるのは相電圧、Δ 側の巻線にかかるのは線間電圧。** だから線間電圧の比は巻数比の √3 倍になり、
  位相は相電圧と線間電圧の差の 30° だけずれる。Y-Y と Δ-Δ ではずれない
- 30° のずれがあるので、**Y-Δ の変圧器と Y-Y の変圧器は並行運転できない** (8-8 の条件に「角変位が等しい」が加わる)。
  2 次どうしを並べると 30° の差の電圧 (線間電圧の約 52 %) で循環電流が流れる
- Y-Δ は送電の降圧に多い。Y 側は中性点を接地でき、Δ 側は励磁電流の第 3 高調波を Δ の中で回して、
  線の電圧の波形をひずませない。この題の 1 V では鉄心が飽和しないので、第 3 高調波は見えない
- 2 次の結び順を逆回り (T1 の B2 を T3 の B1 へ、…) にすると、CH2 は 30° 進む。どちらも Y-Δ で、
  2 次の向きで角変位の符号が決まる

## LTspice での確かめ

`sim/09-y-delta.cir` で 1 kHz の AC 解析。8-1〜8-5 と同じ等価回路 (理想変成器 n = 35.36、R1 = 300 Ω・漏れ X = 300 Ω・R2 = 0.5 Ω、
励磁 R_c = 1.92 MΩ・L_m = 32 H) を 3 台、1 次を Y、2 次を Δ にした。3 相は理想の電圧源 (1 V、0°・−120°・+120°)。
Δ を閉じる前は `sim/09-y-delta-open.cir` (T3 の B2 を開いた)。値は本文の仮定で、実物のトランスの測定値ではない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| V_UV | 1.732 V ∠30° | 1.7321 V (実部 1.500・虚部 0.866 = 30°) | 合う |
| V_uv | 28.3 mV ∠0° (−30° のずれ) | 28.28 mV (虚部 0) | 合う |
| 開いた角 | 0 V | 1 × 10⁻¹⁷ V | 合う |
| 逆に挿した開いた角 | 56.6 mV | 2 × 28.28 mV (算術。SPICE は回していない) | 合う |

</details>

## 出典

自作。

参考: [変圧器 (Wikipedia)](https://ja.wikipedia.org/wiki/変圧器)、[Vector group (Wikipedia)](https://en.wikipedia.org/wiki/Vector_group)、
[Delta-wye transformer (Wikipedia)](https://en.wikipedia.org/wiki/Delta-wye_transformer)
