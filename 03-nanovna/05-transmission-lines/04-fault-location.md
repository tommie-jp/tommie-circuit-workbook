---
book: nanovna
chapter: 5
id: 5-4
title: 断線・短絡の位置 (TDR)
tier: 50
source: 自作
board: —
device: H4
---

# 5-4 断線・短絡の位置 (TDR)

アンテナに繋いだケーブルの具合が悪いとき、「途中で切れているのか、
どこかで芯線とシールドが接触しているのか」を、ケーブルを切らずに調べたい。
5-1 の TDR を使うと、**山の位置**からその距離が分かる。断線 (開放) と
短絡それぞれで、山の位置は同じだが山の形は同じに見える、という TDR の
弱点も確かめる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/05-transmission-lines/circuit/04-fault-location.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 4 m の所で断線 (開放) したケーブル
parts:
  J1: sma 2,2 mirror
  G1: ground 2,3
wires:
  - J1.1 -- 8,2
  - J1.2 -- 2,3
notes:
  - text 2,1 center: CH0
  - text 5,5 center: 4 m の所で断線 (先は開放)
  - text 8.2,2: 開放
```

</details>

先 (b8) は断線した先という意味で、意図して開放のままにする。

## 掃引の設定

計器は VNA。この本の図は NanoVNA-H4 で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

この題は実体配線図を付けない — ケーブルそのものを測る題で、基板に載せる回路が無い。

| 項目 | 値 |
| --- | --- |
| 範囲 | 1 MHz〜900 MHz |
| 点数 | 401 (TDR には等間隔の掃引が要る) |
| 校正 | SOLT。ケーブルの根元 (CH0 の SMA) で Open / Short / Load / Thru |
| 表示 | S11 の TDR (速度係数 0.66) |

見えるはずの画面 (理想のモデル)。断線 (開放) の場合。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/05-transmission-lines/vna/04-fault-location-1.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-900M 401
title: 図2 4 m で断線 (開放) — TDR の山は 4 m に立つ
dut:
  - line 50 4m vf 0.66
  - open
traces:
  - S11 tdr vf 0.66
```

</details>

同じ距離で、断線ではなく**芯線とシールドが短絡**した場合。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/05-transmission-lines/vna/04-fault-location-2.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-900M 401
title: 図3 4 m で短絡 — 山は開放と同じ 4 m・同じ上向き
dut:
  - line 50 4m vf 0.66
  - short
traces:
  - S11 tdr vf 0.66
```

</details>

## 見るべき値

| 項目 | 開放 (断線) | 短絡 |
| --- | --- | --- |
| 山の位置 | 約 4 m | 約 4 m (同じ) |
| 山の形 (この TDR) | 上向きの山 | 上向きの山 (見分けが付かない) |

分かること:

- **山の位置さえ読めれば、断線・短絡どちらでも故障箇所までの距離が分かる。**
  ケーブルを引き回した壁の中や屋根の上まで登らなくても、根元で測るだけで
  見当が付く
- 一方、この TDR (S11 を帯域通過のまま逆フーリエ変換したもの) は**開放か
  短絡かを見分けない** — 山の向きも高さもほぼ同じになる。見分けるには
  低い周波数まで含めたステップ応答型の TDR (専用の測定器) か、
  DC 抵抗をテスターで別に当たるしかない
- 実際の現場では「テスターで通電を見てから距離だけ TDR で当たる」のが早い。
  TDR は**距離を当てる**道具、導通の有無は別の道具、と役割分担する

## LTspice での確かめ

TDR の山は LTspice の AC 解析では直接出ないので、算術で確かめた (対象外)。損失なしの線路の片道の遅れは TD = 4 m / (0.66 × 2.998×10<sup>8</sup> m/s) = 20.2 ns で、
往復 40.4 ns が距離 4 m に当たる。開放も短絡も反射の大きさは 1 (符号だけが逆) で、この TDR は大きさだけを見るので山の位置と形は同じになる。本文のとおり。

## 出典

自作。

参考: [Wikipedia "Time-domain reflectometry"](https://en.wikipedia.org/wiki/Time-domain_reflectometry)、[Wikipedia「ネットワーク・アナライザ」](https://ja.wikipedia.org/wiki/ネットワーク・アナライザ)
