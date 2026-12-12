---
book: nanovna
chapter: 2
id: 2-2
title: マーカー 4 つと読み方
tier: 50
source: 自作
board: —
device: H4
---

# 2-2 マーカー 4 つと読み方

NanoVNA は画面に**マーカーを最大 4 つ**置ける。周波数を指定すると、
その点の読み値 (dB・度など) が表に出る。LC ローパスフィルタを例に、
4 つのマーカーで通過域・遮断点・阻止域を読む練習をする。

## 掃引の設定

計器は VNA。この本の図は NanoVNA-H4 で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

この題は実体配線図を付けない — 画面と PC ソフトの操作の題で、組む回路が無い。

| 項目 | 値 |
| --- | --- |
| 範囲 | 1 MHz〜200 MHz |
| 点数 | 201 |
| 校正 | この題は理想値の確認なので不要 |
| 表示 | S21 の Log Mag、S11 の Log Mag |

DUT は shunt C 68 pF – series L 180 nH – shunt C 68 pF の 3 次 LC
ローパス (6-1 で作るものと同じ考え方)。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/02-display/vna/02-markers.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-200M 201
title: 図1 4 つのマーカー — LC ローパスの読み所
dut:
  - shunt C 68p
  - series L 180n
  - shunt C 68p
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 30M
  - 69M
  - 90M
  - 150M
notes:
  - band 1M 69M
  - text 5M -60dB: 通過域 (〜69 MHz)
  - text 72M -40dB: 印 2 (69 MHz) が −3 dB の遮断
```

</details>

- **マーカー 1 (30 MHz)** — 通過域。S21 はほぼ 0 dB
- **マーカー 2 (69 MHz)** — **遮断周波数**。S21 が −3 dB まで落ちる点
  (整合が取れているので S11 もほぼ同じ −3 dB になる)
- **マーカー 3 (90 MHz)** — 遷移域。急に落ち始める
- **マーカー 4 (150 MHz)** — 阻止域。S21 が大きく減衰している

## 見るべき値

| マーカー | 周波数 | S21 Log Mag | S11 Log Mag |
| --- | --- | --- | --- |
| 1 | 30 MHz | −0.11 dB | −15.91 dB |
| 2 | 69 MHz | −3.02 dB | −3.00 dB |
| 3 | 90 MHz | −9.62 dB | −0.50 dB |
| 4 | 150 MHz | −24.05 dB | −0.02 dB |

**マーカー 2 で S21 と S11 がほぼ同じ値 (−3 dB) になるのは偶然ではない。**
損失の無い回路では、通り抜けた分と跳ね返った分を足すと必ず 100% になる
(|S21|² + |S11|² = 1)。半分ずつ (−3 dB ずつ) になる点が遮断周波数の
目安になる。

## LTspice での確かめ

`sim/02-markers.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω (オーム) の電源と 50 Ω の終端。1 端子の `dut:` は最後を短絡か開放。LTspice のコイルに付く既定の直列抵抗は 1 µΩ (マイクロオーム) に固定)。理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| マーカー | 周波数 | 本文の S21 / S11 | LTspice | 判定 |
| --- | --- | --- | --- | --- |
| 1 | 30 MHz | −0.11 dB / −15.91 dB | −0.11 dB / −15.91 dB | 合う |
| 2 | 69 MHz | −3.02 dB / −3.00 dB | −3.02 dB / −3.00 dB | 合う |
| 3 | 90 MHz | −9.62 dB / −0.50 dB | −9.62 dB / −0.50 dB | 合う |
| 4 | 150 MHz | −24.05 dB / −0.02 dB | −24.05 dB / −0.02 dB | 合う |

</details>

69 MHz で |S21|² + |S11|² = 0.499 + 0.501 = 1 も合う。

## 出典

自作。

参考: [スミスチャート (Wikipedia)](https://ja.wikipedia.org/wiki/スミスチャート)、[Network analyzer (electrical) (Wikipedia)](https://en.wikipedia.org/wiki/Network_analyzer_(electrical))
