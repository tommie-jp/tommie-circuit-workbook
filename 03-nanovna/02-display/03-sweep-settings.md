---
book: nanovna
chapter: 2
id: 2-3
title: 掃引の設定 — 開始・終了・中心・スパン
tier: 50
source: 自作
board: —
device: H4
---

# 2-3 掃引の設定 — 開始・終了・中心・スパン

NanoVNA の掃引範囲は**開始・終了**でも、**中心・スパン**でも入力できる。
どちらで入れても同じ点の並びになるので、目的に合わせて使い分ける。

## 変換の式

```text
開始 = 中心 − スパン / 2
終了 = 中心 + スパン / 2

中心 = (開始 + 終了) / 2
スパン = 終了 − 開始
```

たとえば 144 MHz 帯のアンテナ (7-2) を調整するとき、**中心 144 MHz・
スパン 20 MHz**と入れれば、開始 134 MHz・終了 154 MHz と同じ範囲になる。
「共振点を追いかける」ときは中心・スパンのほうが、共振周波数を中心に
置いたまま幅だけ変えられて扱いやすい。

## 掃引の設定

計器は VNA。この本の図は NanoVNA-H4 で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

この題は実体配線図を付けない — 画面と PC ソフトの操作の題で、組む回路が無い。

| 入れ方 | 値 |
| --- | --- |
| 中心・スパンで入力 | 中心 144 MHz、スパン 20 MHz |
| 開始・終了に換算すると | 134 MHz〜154 MHz |
| 点数 | 101 |
| 校正 | この題は理想値の確認なので不要 |

この教科書のフェンスは開始–終了の書き方だけを取るので、中心・スパンで
考えた範囲も開始–終了に直してから書く。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/02-display/vna/03-sweep-settings.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 134M-154M 101
title: 図1 中心 144 MHz・スパン 20 MHz を開始–終了に直す
dut: series R 0
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 134M
  - 144M
  - 154M
notes:
  - text 135M -40dB: 印 2 が中心 144 MHz (スパン 20 MHz の真ん中)
```

</details>

## 見るべき値

| 入れ方 | 開始 | 終了 | 中心のマーカーが指す周波数 |
| --- | --- | --- | --- |
| 中心 144 MHz・スパン 20 MHz | 134 MHz | 154 MHz | 144 MHz |
| 開始 134 MHz・終了 154 MHz | 134 MHz | 154 MHz | 144 MHz (計算どおり一致) |

**点数を変えても中心・スパンは変わらない。** 点数は範囲の中に何点
打つかだけを決める (点数と分解能の話は 1-13)。

## LTspice での確かめ (対象外)

中心・スパンと開始・終了の換算の題で、計算する回路が無い。144 − 20/2 = 134 MHz、144 + 20/2 = 154 MHz (算術)。図1 の 0 Ω (オーム) のスルーは `sim/03-sweep-settings.cir` で 134・144・154 MHz を解き、S21 = 0.00 dB・S11 は検出限界以下で図と合う。

## 出典

自作。

参考: [Network analyzer (electrical) (Wikipedia)](https://en.wikipedia.org/wiki/Network_analyzer_(electrical))、[NanoVNA V2 Official Site](https://nanorfe.com/nanovna-v2.html)
