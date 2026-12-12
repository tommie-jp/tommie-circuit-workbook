---
book: nanovna
chapter: 5
id: 5-1
title: ケーブルの S21 と長さ (TDR)
tier: 50
source: 自作
board: —
device: H4
---

# 5-1 ケーブルの S21 と長さ (TDR)

同軸ケーブルの先が開放か短絡かだけなら S11 の位相からも分かるが、**どこまでの
長さがあるか**は周波数領域の図からは読み取りにくい。S11 を逆フーリエ変換した
**TDR (時間領域反射)** を使うと、山の位置がそのまま距離になる。長さ 5 m の
同軸ケーブル (先端は開放) で確かめる。

## 回路図

CH0 に 5 m のケーブルをつなぎ、先端は開放のまま。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/05-transmission-lines/circuit/01-cable-length.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 先を開放した 5 m のケーブル
parts:
  J1: sma 2,2 mirror
  G1: ground 2,3
wires:
  - J1.1 -- 8,2
  - J1.2 -- 2,3
notes:
  - text 2,1 center: CH0
  - text 5,5 center: 5 m の同軸ケーブル
  - text 8.2,2: 開放
```

</details>

先端 (b8) は何にもつながず、意図して開放のままにする。

## 掃引の設定

計器は VNA。この本の図は NanoVNA-H4 で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

この題は実体配線図を付けない — ケーブルそのものを測る題で、基板に載せる回路が無い。

| 項目 | 値 |
| --- | --- |
| 範囲 | 1 MHz〜900 MHz |
| 点数 | 401 (TDR には等間隔の掃引が要る) |
| 校正 | SOLT。ケーブルの根元 (CH0 の SMA) で Open / Short / Load / Thru |
| 表示 | S11 の TDR (速度係数 0.66) と Log Mag |

見えるはずの画面 (理想のモデル)。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/05-transmission-lines/vna/01-cable-length.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-900M 401
title: 図2 TDR の山が先端の 5 m に立つ (Log Mag は 0 dB で平ら)
dut:
  - line 50 5m vf 0.66
  - open
traces:
  - S11 tdr vf 0.66
  - S11 logmag
notes:
  - text 450M 0dB: 全反射で 0 dB (開放も短絡も同じ)
```

</details>

## 見るべき値

TDR の横軸は距離 (速度係数から換算)。山の位置がケーブルの先端までの距離。
このモデルと掃引で `check` が報告する山の位置は **4.99 m**。5 m との差は
401 点の離散化による誤差で、ケーブルの物理長とほぼ一致する。

| 項目 | 値 |
| --- | --- |
| 山の位置 | 約 5 m (計算値 4.99 m。物理長そのもの) |
| S11 Log Mag | 0 dB (全反射。損失の無い理想の線路なので周波数によらず一定) |

分かること:

- **TDR の山の位置を読むだけで、ケーブルの長さが分かる。** 巻いてあって
  端が見えないケーブルでも、長さや途中の状態が調べられる
- 一方 Log Mag (S11) は**全反射である限り常に 0 dB** になる。開放でも短絡でも
  同じ 0 dB なので、Log Mag だけでは「開放か短絡か」も「どこまでの
  長さか」も分からない。TDR が要るのはこのため
- 横に見える範囲は掃引の点の間隔で決まる (1 / 点間隔)。この掃引
  (点間隔 2.25 MHz) では往復で約 44 m まで見える (計算値)。もっと遠くまで
  見たいときは点数を増やすか、範囲を狭くする

## LTspice での確かめ

TDR の山 (時間領域に直した反射) は LTspice の AC 解析では直接出ないので、算術で確かめた (対象外)。損失なしの線路の片道の遅れは TD = 5 m / (0.66 × 2.998×10<sup>8</sup> m/s) = 25.3 ns。
開放端からの反射は往復の 50.5 ns で戻り、距離に直すと 5 m。`check` の 4.99 m (50.40 ns) は 401 点の離散化ぶんのずれで合う。
見える範囲は 1 / 点間隔 (2.2475 MHz) = 445 ns の往復、つまり 0.66 × 2.998×10<sup>8</sup> × 445 ns / 2 ≈ 44 m で、本文の「約 44 m」と合う。

## 出典

自作。

参考: [Wikipedia「同軸ケーブル」](https://ja.wikipedia.org/wiki/同軸ケーブル)、[Wikipedia「伝送線路」](https://ja.wikipedia.org/wiki/伝送線路)
