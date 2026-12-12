---
book: nanovna
chapter: 5
id: 5-3
title: ケーブルの損失 (1 m、30 / 144 / 430 MHz)
tier: 50
source: 自作
board: —
device: H4
---

# 5-3 ケーブルの損失 (1 m、30 / 144 / 430 MHz)

同軸ケーブルは完全には無損失ではない。信号は導体の**表皮効果**と誘電体の
損失で少しずつ減っていく。長さ 1 m の同軸ケーブル (RG-58 相当) を CH0-CH1 間に
繋いで S21 を測り、アマチュア無線でよく使う 3 つの帯 (30 MHz・144 MHz・
430 MHz) での減衰量を比べる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/05-transmission-lines/circuit/03-cable-loss.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 CH0-CH1 間に 1 m のケーブル
parts:
  J1: sma 2,2 mirror
  J2: sma 8,2
  G1: ground 2,3
  G2: ground 8,3
wires:
  - J1.1 -- 5,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
notes:
  - text 2,1 center: CH0
  - text 8,1 center: CH1
  - text 5,2.7 center: 1 m の同軸ケーブル
```

</details>

## 掃引の設定

計器は VNA。この本の図は NanoVNA-H4 で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

この題は実体配線図を付けない — ケーブルそのものを測る題で、基板に載せる回路が無い。

| 項目 | 値 |
| --- | --- |
| 範囲 | 10 MHz〜500 MHz |
| 点数 | 401 |
| 校正 | SOLT。ケーブルの両端の SMA で Open / Short / Load / Thru |
| 表示 | S21 の Log Mag |

`line` の理想モデルは損失を持たないので、見えるはずの画面 (理想) は
**0 dB のまま**。実測はこの下に沈む。沈んだぶんがケーブルの損失そのもの。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/05-transmission-lines/vna/03-cable-loss.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 10M-500M 401
title: 図2 1 m のケーブルの S21 (理想は 0 dB、損失は持たない)
dut:
  - line 50 1m vf 0.66
traces:
  - S21 logmag
markers:
  - 30M
  - 144M
  - 430M
notes:
  - text 160M 0dB: 損失の計算 −0.06 / −0.14 / −0.25 dB
```

</details>

## 見るべき値

表皮効果の式から計算した見積り (実測ではない)。同軸の導体損失は
α (アルファ) ∝ R_s (1/a + 1/b)、表面抵抗 R_s = √(π (パイ) f µ₀ (µ はマイクロ) / σ (シグマ))。内部導体半径
a ≈ 0.405 mm、誘電体外径から求めた外部導体内半径 b ≈ 1.43 mm
(比誘電率 2.30、Z₀ = 50 Ω (オーム) から逆算)、銅の導電率 σ = 5.96 × 10⁷ S/m として
1 m あたりの減衰を計算する。誘電体損失 (tan δ (デルタ) = 2 × 10⁻⁴ と仮定) は
430 MHz でも 0.01 dB ほどで、ほとんど効かない。

| 周波数 | 1 m の減衰 (計算値) |
| --- | --- |
| 30 MHz | 約 0.06 dB |
| 144 MHz | 約 0.14 dB |
| 430 MHz | 約 0.25 dB |

この式は芯線も外部導体も滑らかな銅の筒とみなしている。実物の RG-58 は
撚り線の芯線と編組の外部導体なので、この見積りより大きく出る
(目安で 1.5〜2 倍)。

分かること:

- **減衰はおよそ周波数の平方根に比例して増える** (表皮効果の式のとおり)。
  430 MHz は 30 MHz の 14.3 倍の周波数だが、減衰は 4 倍ほどにしかならない
  (√14.3 ≈ 3.8 に近い)
- 1 m での値は小さく見えるが、**アンテナまで 10 m 引けば 10 倍**になる。
  430 MHz なら見積りで約 2.5 dB で、電力の 4 割ほどが線路で失われる。
  実物ではさらに大きい。高い周波数ほど給電線を短くし、良いケーブルを使うのはこのため
  (5-13 で GHz 帯のケーブル損失を扱う)
- ここでの数値は表皮効果の式からの見積りで、実物のより方 (より線か単線か)・
  メッキ・誘電体の材質でずれる。**実測して重ねるとどれだけ違うかが分かる**

## LTspice での確かめ

`sim/03-cable-loss.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。LTspice のコイルに付く既定の直列抵抗は 1 µΩ に固定)。
理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 図の読み値 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図2 | 30 MHz | S21 | 0.00 dB | 0.00 dB | 合う |
| 図2 | 144 MHz | S21 | 0.00 dB | 0.00 dB | 合う |
| 図2 | 430 MHz | S21 | 0.00 dB | 0.00 dB | 合う |

</details>

3 点すべて図の読み値と合う。

## 出典

自作。減衰の見積りは表皮効果の式 (導体損失) による計算。

参考: [Wikipedia「表皮効果」](https://ja.wikipedia.org/wiki/表皮効果)、[Wikipedia「同軸ケーブル」](https://ja.wikipedia.org/wiki/同軸ケーブル)
