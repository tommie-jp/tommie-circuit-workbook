---
book: nanovna
chapter: 4
id: 4-18
title: フェライトビーズの GHz 特性
tier: 200
source: 自作
board: CB
device: V2
---

# 4-18 フェライトビーズの GHz 特性

4-5 ではリード付きのフェライトビーズを 900 MHz まで測り、R (抵抗分) と X (リアクタンス) が入れ替わる様子を見た。
データシートのビーズの値はふつう「100 MHz で 600 Ω (オーム)」のように 1 点で書かれる。ところが、Wi-Fi・BLE の 2.4 GHz の
ノイズを止めたくてビーズを入れても、**100 MHz で大きいビーズが 2.4 GHz でも大きいとは限らない**。
ここでは 1608 (0603) のチップビーズを銅張り基板のマイクロストリップに**直列**に載せ、V2 で 3 GHz まで掃引して、
汎用のビーズと GHz 帯向けのビーズを比べる。

## この実験で確かめる式

ビーズのモデルは 4-5 と同じ Rdc + (L ∥ R ∥ C)。Rdc は直流抵抗、L は芯のインダクタンス、R は芯の損失、C は電極の間の容量。

- 山の周波数 f0 = 1 / (2π√(L·C) (π はパイ))。f0 で \|Z\| = R (の上限)、その上は C が効いて \|Z\| が下がる
- 50 Ω の線路に直列に Z を入れると S21 = 100 / (100 + Z)、S11 = Z / (100 + Z) (3-1 の直列治具と同じ式)
- S21 から Z を逆算する: Z = 100·(1/S21 − 1) (S21 は複素数。NanoVNA-Saver などで Touchstone を保存し、表計算で計算する)

| ビーズ (モデル。目安) | L | R | C | Rdc | f0 |
| --- | --- | --- | --- | --- | --- |
| A: 汎用 (100 MHz で約 600 Ω) | 1 µH (マイクロヘンリー) | 800 Ω | 0.6 pF | 0.3 Ω | 205.5 MHz |
| B: GHz 帯向け (1 GHz で約 600 Ω) | 150 nH | 600 Ω | 0.15 pF | 0.3 Ω | 1.061 GHz |

値はメーカーのある品番のものではなく、よくある形の Z-f 曲線になるように決めた目安。
実物を測るときは、買ったビーズのデータシートの Z-f のグラフと見比べる。

## 回路図

治具の等価回路 (ビーズ A の値)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/circuit/18-ferrite-bead-ghz.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 マイクロストリップにチップのビーズを直列に (等価回路)
parts:
  J1: sma 2,3 mirror CH0
  T1: tline 3,3 5,3 50 l=$\mathrm{20mm}$
  R1: resistor 5,3 6,3 0.3 l=$\mathrm{Rdc}$
  L1: inductor 6.5,2 8.5,2 1u
  R2: resistor 6.5,3 8.5,3 800
  C1: capacitor 6.5,4 8.5,4 0.6p
  T2: tline 9,3 11,3 50 l=$\mathrm{20mm}$
  J2: sma 12,3 CH1
  G1: ground 2,4
  G2: ground 12,4
wires:
  - J1.1 -- 3,3
  - 6,2 -- 6,3
  - 6,3 -- 6,4
  - 6,2 -- 6.5,2
  - 6,3 -- 6.5,3
  - 6,4 -- 6.5,4
  - 8.5,2 -- 9,2
  - 9,2 -- 9,3
  - 9,3 -- 9,4
  - 8.5,3 -- 9,3
  - 8.5,4 -- 9,4
  - 11,3 -- J2.1
  - J1.2 -- 2,4
  - J2.2 -- 12,4
```

</details>

- R1・L1・R2・C1 の 4 つで 1 個のビーズ。ビーズ B は値だけが替わる
- T1・T2 は 50 Ω の線路で、S21 の大きさは変えない

## 実体配線図

4-17 と同じく、5×7 cm の両面の銅張り基板から 40 mm × 20 mm を切り出す。線路の真ん中を 0.8 mm 切り、その隙間を跨いでビーズを半田付けする。

![銅張り基板の寸法図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/copper/18-ferrite-bead-ghz.svg)

<details><summary>図の元 (copper フェンス)</summary>

```copper
# 銅張り基板の寸法図 (tommie-fence の copper フェンス)
board:
  size: 40x20mm
  ground: back
title: 図2 線路の真ん中に 1608 のビーズを直列に載せる
f: 1G
copper:
  L1: line 0,10 40,10 3.06mm
parts:
  J1: sma left 10 CH0
  J2: sma right 10 CH1
  FB1: bead/1608 20,10 600R@100M
notes:
  - dim 0,16 20,16
  - text 23,14: 線路を 0.8 mm 切って FB1 を跨がせる
```

</details>

| 何 | 寸法・置き方 |
| --- | --- |
| 基板 | 両面の FR4、厚さ 1.6 mm、40 mm × 20 mm。裏は全面の銅 (GND) |
| 線 L1 | 表の中央に幅 3.06 mm・長さ 40 mm (計算値 50 Ω)。真ん中 (左端から 20 mm) を幅 0.8 mm 切る |
| FB1 | 切れ目を跨いで載せる。A を測ったら外し、同じ所に B を載せる |
| 端面 SMA (J1・J2) | 左右の縁。中心ピンを線の端へ、外皮の脚は裏のベタへ |

- 銅張り基板にするのは、GHz で 50 Ω の線路と面の GND が要るから (perfboard は 300 MHz くらいまで、3-6・9-3)。
  ビーズを挿さずに切れ目を半田で埋めればスルーになり、治具だけの S21 を先に確かめられる
- 線路の幅 3.06 mm に対してビーズの幅は 0.8 mm しかない。この細りの影響は 3 GHz で小さい (目安) が、
  気になるなら 0 Ω のチップ抵抗を同じ所に載せて掃引し、その S21 を基準にする (3-8 の考え方)

## 部品

| 部品 | 値 | 備考 |
| --- | --- | --- |
| FB1 (A) | チップのフェライトビーズ、1608、100 MHz で約 600 Ω の汎用品 | モデルは上の表 |
| FB1 (B) | チップのフェライトビーズ、1608、GHz 帯向け (1 GHz 付近で約 600 Ω) | モデルは上の表 |
| J1・J2 | 端面 SMA (メス) | 2 個 |
| 基板 | 両面 FR4 1.6 mm | 40 mm × 20 mm |

## 掃引の設定

計器は VNA。この題の図は NanoVNA V2 (歴史的な機種、3 GHz まで) で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。
AD3 とオシロは使わない (S パラメータを見る題)。

| 項目 | 値 |
| --- | --- |
| 範囲 | 100 MHz〜3 GHz |
| 点数 | 301 |
| 校正 | SOLT。ケーブルの先 (治具の SMA に挿す手前) で |
| 表示 | S21 の Log Mag (5 dB/目盛)。S11 は 0 dB の近くで 3 dB ほどしか動かないので表で見る |

ビーズ A (汎用) の見えるはずの画面 (理想のモデル)。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/vna/18-ferrite-bead-ghz-1.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: v2
sweep: 100M-3G 301
title: 図3 汎用ビーズ A — 205 MHz で深く、2.4 GHz では −4 dB しか落ちない
dut:
  - series L 1u rp 800 cp 0.6p esr 0.3
traces:
  - S21 logmag 5dB
markers:
  - 100M
  - 1G
  - 2.4G
  - 3G
```

</details>

ビーズ B (GHz 帯向け) に付け替えたときの画面。設定は図3 と同じ。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/vna/18-ferrite-bead-ghz-2.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: v2
sweep: 100M-3G 301
title: 図4 GHz 帯向けビーズ B — 谷は 1.06 GHz、2.4 GHz でも −13.6 dB
dut:
  - series L 150n rp 600 cp 0.15p esr 0.3
traces:
  - S21 logmag 5dB
expect:
  - match: の幅 (100.000 MHz〜
    why: 図3 と同じ掃引で並べて比べる図。谷は 1 GHz の前後に広く、狭めると 2.4 GHz と 3 GHz が外れる
markers:
  - 100M
  - 1G
  - 2.4G
  - 3G
```

</details>

- 直列のビーズは、Z が大きいほど S21 が下がる。S21 の**谷**がビーズの \|Z\| の**山**
- ビーズは反射ではなく熱で止める部品だが、50 Ω の系では Z が大きければ反射も増える。
  S11 が 0 dB に近いのはそのため。回路の中では前後のインピーダンスで効き方が変わる (下の「分かること」)

## 見るべき値

計算値 (モデルは上の表)。

| ビーズ | 周波数 | Z | \|Z\| | S21 | S11 |
| --- | --- | --- | --- | --- | --- |
| A | 100 MHz | 412 + j400 Ω | 574 Ω | −16.25 dB | −1.07 dB |
| A | 205.5 MHz (f0) | 800 Ω | 800 Ω | −19.08 dB | −1.02 dB |
| A | 1 GHz | 86 − j247 Ω | 262 Ω | −9.81 dB | −1.45 dB |
| A | 2.4 GHz | 15 − j109 Ω | 110 Ω | −4.01 dB | −3.16 dB |
| A | 3 GHz | 10 − j88 Ω | 88 Ω | −2.95 dB | −4.04 dB |
| B | 100 MHz | 15 + j93 Ω | 94 Ω | −3.39 dB | −3.94 dB |
| B | 1 GHz | 597 + j42 Ω | 598 Ω | −16.88 dB | −1.34 dB |
| B | 1.061 GHz (f0) | 600 Ω | 600 Ω | −16.90 dB | −1.34 dB |
| B | 2.4 GHz | 274 − j299 Ω | 405 Ω | −13.60 dB | −1.44 dB |
| B | 3 GHz | 187 − j278 Ω | 335 Ω | −12.04 dB | −1.53 dB |

分かること:

- **A は 100 MHz で 574 Ω あるのに、2.4 GHz では 110 Ω まで落ちる。** しかもその大半は X (容量性) で、
  R (熱にする分) は 15 Ω しかない。f0 より上では電極の間の 0.6 pF がビーズを素通りさせる
- **B は 100 MHz では 94 Ω と小さいが、1〜3 GHz で 300 Ω を超える。** 止めたい周波数で選ぶ。
  データシートの「100 MHz の値」だけで選ぶと、GHz では外れる
- 2.4 GHz の帯で比べると、S21 は A が −4.0 dB、B が −13.6 dB。差は約 10 dB
- 実物の芯の損失は周波数で変わり、L・R・C の 3 つで書いたモデルより山はなだらかになる。
  測った S21 から Z を逆算して、データシートの Z-f 曲線と重ねる
- 回路の中ではビーズの前後は 50 Ω とは限らない。電源の線のように前後が小さいインピーダンスなら、
  同じビーズでも 50 Ω の系で見るより強く効く (分ける Z の比が大きくなる)

## LTspice での確かめ

`sim/18-ferrite-bead-ghz.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。
LTspice のコイルに付く既定の直列抵抗は 1 µΩ に固定)。理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図3 (A) | 100 MHz | S21 | −16.25 dB | −16.25 dB | 合う |
| 図3 (A) | 205.5 MHz | S21 | −19.08 dB | −19.08 dB | 合う |
| 図3 (A) | 2.4 GHz | S21 | −4.01 dB | −4.01 dB | 合う |
| 図3 (A) | 3 GHz | S21 | −2.95 dB | −2.95 dB | 合う |
| 図4 (B) | 100 MHz | S21 | −3.39 dB | −3.39 dB | 合う |
| 図4 (B) | 1.061 GHz | S21 | −16.90 dB | −16.90 dB | 合う |
| 図4 (B) | 2.4 GHz | S21 | −13.60 dB | −13.60 dB | 合う |

</details>

7 点すべて合う。Z の逆算の式 Z = 100·(1/S21 − 1) は表の Z と S21 の組で算術で確かめた。

## 出典

自作。

参考: [Wikipedia "Ferrite bead"](https://en.wikipedia.org/wiki/Ferrite_bead)、[Wikipedia "Microstrip"](https://en.wikipedia.org/wiki/Microstrip)
