---
book: nanovna
chapter: 4
id: 4-4
title: コイルの SRF と Q
tier: 50
source: 自作
board: PF
device: H4
---

# 4-4 コイルの SRF と Q

コイルも巻線の間にわずかな容量 (Cp) を持つので、コンデンサと同じように
自己共振周波数 (SRF) を持つ — ただし今度は SRF より上で**容量性**に変わる
(コンデンサとは逆)。あわせて、コイルの良さを表す **Q = X / R** も周波数ごとに
読む。3-1 の直列治具に小型の 10 µH (マイクロヘンリー) コイルを挿す。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/circuit/04-inductor.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 直列治具にコイルを挿す
parts:
  J1: sma 2,2 mirror CH0
  L1: inductor 4,2 6,2 10u
  J2: sma 8,2 CH1
  G1: ground 2,3
  G2: ground 8,3
wires:
  - J1.1 -- 4,2
  - 6,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
```

</details>

## 実体配線図

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/perfboard/04-inductor.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
title: 図2 perfboard の直列治具に小型コイル
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  L1: inductor/axial f10 i10 10u
wires:
  - a10 -- f10
  - i10 -- x10
  - 09 -- y9 black
```

</details>

小型の軸型コイル (10 µH) は巻線抵抗 (ESR) ≈ 1.2 Ω (オーム)、巻線間の容量 (Cp) ≈ 2 pF と
見積もる。

## 掃引の設定

計器は VNA。この本の図は NanoVNA-H4 で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

| 項目 | 値 |
| --- | --- |
| 範囲 | SRF のまわり 35.4 MHz〜35.8 MHz (図3)、SRF より下 100 kHz〜25 MHz (図4) |
| 点数 | 401 |
| 校正 | SOLT。ケーブルの先 (治具の SMA) で Open / Short / Load / Thru |
| 表示 | S11 の R と X (Ω)。最後を短絡にして 1 端子の Z 測定にする |

見えるはずの画面 (理想のモデル)。まず SRF のまわりだけを見る。このモデルの共振はとても鋭く
(幅は数十 kHz)、100 kHz〜40 MHz で掃引すると R の山が 1 本の針になって形が見えない。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/vna/04-inductor-1.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 35.4M-35.8M 401
title: 図3 10 µH コイル — 35.6 MHz の SRF で X が符号を変える
dut:
  - series L 10u esr 1.2 cp 2p
  - short
traces:
  - S11 r
  - S11 x
notes:
  - mark 35.6M 0Ω
  - text 35.79M 1000000Ω: SRF 35.6 MHz で X が + から − へ
```

</details>

SRF より下 (100 kHz〜25 MHz) を掃引し直すと、表の 3 点が読める。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/vna/04-inductor-2.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 100k-25M 401
title: 図4 SRF より下を広げる — X は 20 MHz で 1.84 kΩ まで伸びる
dut:
  - series L 10u esr 1.2 cp 2p
  - short
traces:
  - S11 x
markers:
  - 1M
  - 10M
  - 20M
notes:
  - text 1M 3500Ω: R は印 1〜3 で 1.2 / 1.4 / 2.6 Ω (この目盛では 0 に重なる)
  - text 1M 3000Ω: Q = X / R は約 52 / 480 / 716
```

</details>

## 見るべき値

計算値。Q = X / R、SRF ≈ 1 / (2π√(L·Cp) (π はパイ)) (Cp による並列共振)。

| 周波数 | X | R | Q = X/R |
| --- | --- | --- | --- |
| 1 MHz | 62.9 Ω | 1.2 Ω | 約 52 |
| 10 MHz | 682 Ω | 1.4 Ω | 約 480 (下記の注意を見る) |
| 20 MHz | 1837 Ω | 2.6 Ω | 約 716 (下記の注意を見る) |

SRF ≈ 1 / (2π√(10 µH × 2 pF)) ≈ 35.6 MHz。このモデルは損失が小さいぶん共振が
とても鋭く、SRF のごく近くでは周波数をわずかに動かすだけで |Z| が
メガオーム級まで跳ね上がってから符号を変える (掃引の点の取り方しだいで
読み値が大きく揺れるほど鋭い)。実物のコイルはここまで鋭くならない —
下記の注意を見る。

分かること:

- **1 MHz での Q ≈ 50 は、この大きさの小型コイルとして現実的な値。** X (= ωL (ω はオメガ))
  は周波数に比例して素直に増える
- **このモデル (ESR を周波数によらず一定とする) では、Q が高い周波数までどこまでも
  増え続けてしまう。** 実物のコイルは周波数が上がると表皮効果や磁芯の損失で
  実効抵抗そのものが増えるため、Q はどこかでピークを打ってから下がり、SRF 付近の
  ピークもここまで鋭くはならない。この治具の理想線と実測がずれ始めたら、それが
  表皮効果・磁芯損失の効き始め
- SRF (Cp による並列共振) を境に X の符号が変わり、それより上ではコイルは
  コンデンサのように振る舞う。**使う周波数は SRF のずっと下**に収める

## LTspice での確かめ

`sim/04-inductor.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。LTspice のコイルに付く既定の直列抵抗は 1 µΩ に固定)。
理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 図の読み値 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図4 | 1 MHz | X | 62.9 Ω | 62.9 Ω | 合う |
| 図4 | 10 MHz | X | 682.2 Ω | 682.2 Ω | 合う |
| 図4 | 20 MHz | X | 1.84 kΩ | 1.84 k Ω | 合う |

</details>

3 点すべて図の読み値と合う。

## 出典

自作。

参考: [Wikipedia「インダクタ」](https://ja.wikipedia.org/wiki/インダクタ)、[Wikipedia「寄生容量」](https://ja.wikipedia.org/wiki/寄生容量)
