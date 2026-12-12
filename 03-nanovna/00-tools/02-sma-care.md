---
book: nanovna
chapter: 0
id: 0-2
title: SMA の締め方・トルク・ケーブルの扱い
tier: 50
source: 自作
board: —
device: H4
---

# 0-2 SMA の締め方・トルク・ケーブルの扱い

NanoVNA の値の再現性は、**コネクタの締め方**で大きく変わる。緩いと反射が増え、
締めすぎるとコネクタを傷める。正しい締め方を覚えてから測り始める。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/00-tools/circuit/02-sma-care.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 CH0 にケーブルをつなぐ
parts:
  M1:
    type: device
    at: 2,3.12
    label: NanoVNA
    pins: [CH0, CH1]
    turn: mirror
  J1: sma 8,3
  G1: ground 8,4
wires:
  - M1.CH0 -- J1.1
  - J1.2 -- 8,4
notes:
  - text 8,2 blue center: ケーブルの SMA (オス)
```

</details>

- SMA は**ねじ込み式**。まずオスとメスを軽く合わせ、ガタが無いことを確かめて
  から**手でねじを回す** (工具は使わない)
- 最後の締め込みだけトルクレンチを使う。**目安は 8 in-lb (約 0.9 N·m)**。
  トルクレンチが無ければ、手で締めた後に平レンチで軽く増し締めする程度にとどめる (目安)
- **ケーブル本体をひねらない。** 回すのは金属のナットだけ。ケーブルごと
  回すと、コネクタの中で中心導体がねじれて断線や接触不良の元になる
- 使わないときはオス・メスともキャップをして、中心導体にほこりが入るのを防ぐ
- 曲げるときは**急な角度を付けない** (半径 25 mm 程度より緩やかに)。
  ケーブルの中の芯線が偏心すると、高い周波数で反射が増える (5-18 で測る)

## 掃引の設定

計器は VNA。この本の図は NanoVNA-H4 で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

この題は実体配線図を付けない — SMA の締め方の手順で、組む回路が無い。

| 項目 | 値 |
| --- | --- |
| 範囲 | 1 MHz〜300 MHz |
| 点数 | 101 |
| 校正 | ケーブルの先で SOLT (1-1) |
| 表示 | S21 の Log Mag、S11 の Log Mag |

正しく締めたケーブルで CH0 と CH1 をつなぎ (スルー)、ケーブルの先で校正してから測ると、
**理想の 0 dB・反射なし**に近い値になる。締め方の良し悪しはこの理想値からの
ずれで見る。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/00-tools/vna/02-sma-care.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-300M 101
title: 図2 正しく締めたスルーの理想は平ら (ずれを見る基準)
dut: series R 0
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 1M
  - 300M
notes:
  - text 20M -40dB: 理想は平ら (S21 は 0 dB、S11 は −∞ で枠の下)
```

</details>

- 理想値は S21 = 0 dB、S11 は検出限界以下 (実用上 0)。**きちんと締めた
  実測はこの理想値にかなり近づく**
- 緩んだままのコネクタでは、この理想値から外れて S11 が持ち上がったり、
  ケーブルを軽く揺すると値がふらつく (再現性は 0-8 で測る)

## 見るべき値

| 締め方 | S11 の目安 | 分かること |
| --- | --- | --- |
| 手でしっかり + トルクレンチ | 理想値に近い (低い) | 正しい締め方 |
| 手締めだけ (緩い) | 理想値より高い、ふらつく | 反射が増え、測るたびに値が変わる |
| 締めすぎ | ねじ山を傷める恐れ | 次に挿すときの再現性が落ちる |

## LTspice での確かめ (対象外)

SMA の締め方の手順の題で、計算する回路が無い。トルクの目安は 8 in-lb × 0.113 N·m/in-lb ≈ 0.90 N·m で、本文の「約 0.9 N·m」と合う (算術)。
図2 の 0 Ω (オーム) のスルーは `sim/02-sma-care.cir` で 1 MHz と 300 MHz を解いた。S21 は 0.00 dB、S11 は検出限界以下で、図と合う。

## 出典

自作。SMA のトルクの目安は一般的な RF コネクタの資料 (8 in-lb ≈ 0.9 N·m) による。

参考: [SMA connector (Wikipedia)](https://en.wikipedia.org/wiki/SMA_connector)、[特性インピーダンス (Wikipedia)](https://ja.wikipedia.org/wiki/特性インピーダンス)
