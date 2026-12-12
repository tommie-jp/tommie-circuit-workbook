---
book: nanovna
chapter: 5
id: 5-6
title: 50 Ω と 75 Ω の違い
tier: 50
source: 自作
board: —
device: H4
---

# 5-6 50 Ω と 75 Ω の違い

無線機や NanoVNA は 50 Ω (オーム) 系だが、テレビ・CATV の同軸 (RG-6 など) は 75 Ω 系。
特性インピーダンスが違う線路をつなぐと、**line の Z0 と系の Z0 (50 Ω) の比
だけ**で反射が生まれる。75 Ω のケーブルを、(1) その先を正しく 75 Ω で
終端した場合と、(2) 先をうっかり 50 Ω で終端してしまった場合で比べる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/05-transmission-lines/circuit/06-fifty-vs-seventy-five.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 75 Ω のケーブルを 50 Ω 系につなぐ
parts:
  J1: sma 2,2 mirror
  G1: ground 2,3
wires:
  - J1.1 -- 8,2
  - J1.2 -- 2,3
notes:
  - text 2,1 center: CH0 (50 Ω)
  - text 5,5 center: 75 Ω のケーブル
  - text 8.2,2: 先端 (75 Ω または 50 Ω で終端)
```

</details>

## 掃引の設定

計器は VNA。この本の図は NanoVNA-H4 で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

この題は実体配線図を付けない — ケーブルを測る題で、基板に載せる回路が無い (終端の抵抗は 5-5 の図2の基板を使う)。

| 項目 | 値 |
| --- | --- |
| 範囲 | 1 MHz〜300 MHz |
| 点数 | 301 |
| 校正 | SOLT。ケーブルの根元 (CH0 の SMA、50 Ω の基準) で Open / Short / Load / Thru |
| 表示 | S11 の SWR |

先を正しく 75 Ω で終端 — 線路のどこにも反射を起こす場所が無いので、
入口 (50/75 の境目) の分だけの一定の SWR になる。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/05-transmission-lines/vna/06-fifty-vs-seventy-five-1.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-300M 301
title: 図2 75 Ω ケーブル・先端を 75 Ω で終端 — SWR は一定
dut:
  - line 75 2m vf 0.66
  - series R 75
  - short
traces:
  - S11 swr
markers:
  - 24.73M
  - 49.47M
```

</details>

先を (75 Ω ではなく) **50 Ω で終端してしまった**場合 — 入口と先端の
両方で反射が起き、線路の長さぶんだけ位相が回るので、SWR が周波数で揺れる。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/05-transmission-lines/vna/06-fifty-vs-seventy-five-2.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-300M 301
title: 図3 75 Ω ケーブルの先を 50 Ω で終端 (間違い) — SWR が揺れる
dut:
  - line 75 2m vf 0.66
  - series R 50
  - short
traces:
  - S11 swr
markers:
  - 24.73M
  - 49.47M
```

</details>

## 見るべき値

計算値。75 Ω を 75 Ω で正しく終端すると、線路のどこを切っても
入口から見た Z は 75 Ω のまま変わらない。一方、先を 50 Ω で終端すると、
入口 (50/75) と先端 (75/50) の両方に段差ができ、線路の長さぶんの位相が
2 つの反射の間で回るので、λ/4 (λ はラムダ) の奇数倍で最大、偶数倍で最小になる。
2 m・vf 0.66 の線路では λ/4 = 24.73 MHz おき。

| 項目 | 値 |
| --- | --- |
| 75 Ω で終端したときの SWR | 75 / 50 = **1.5 (周波数によらず一定)** |
| 50 Ω で終端したときの SWR の最大 (24.73 MHz、λ/4 の奇数倍) | 75² / 50² = **2.25** |
| 50 Ω で終端したときの SWR の最小 (49.47 MHz、λ/2 の整数倍) | **1.0 (たまたま合って見える)** |

分かること:

- **正しく終端していれば、50/75 の違いは「入口の 1.5」だけで済む。** これは
  よくある BNC 変換や測定器の入力インピーダンスの違いとほぼ同じ扱いで、
  実用上は気にしなくてよいことが多い
- **終端を間違えると、ケーブルの長さと周波数で SWR が暴れる。** 75 Ω の
  ケーブルをうっかり 50 Ω の負荷で終端すると、λ/2 の整数倍の周波数では
  SWR がちょうど 1 になって「たまたま良く見える」が、その中間 (λ/4 の
  奇数倍) では 2.25 まで悪化する — **周波数を 1 点しか測らないと見誤る**典型
- 75 Ω の CATV 分配器やテレビのアンテナ線を 50 Ω の無線機につなぐときは、
  **入口と先端の両方**を意識する。片方だけ 75 Ω に合わせても、もう片方が
  ずれていれば揺れが残る

## LTspice での確かめ

`sim/06-fifty-vs-seventy-five.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。LTspice のコイルに付く既定の直列抵抗は 1 µΩ (マイクロオーム) に固定)。
理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 図の読み値 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図2 | 24.73 MHz | SWR | 1.50 | 1.50 | 合う |
| 図2 | 49.47 MHz | SWR | 1.50 | 1.50 | 合う |
| 図3 | 24.73 MHz | SWR | 2.25 | 2.25 | 合う |
| 図3 | 49.47 MHz | SWR | 1.00 | 1.00 | 合う |

</details>

4 点すべて図の読み値と合う。

## 出典

自作。

参考: [Wikipedia「特性インピーダンス」](https://ja.wikipedia.org/wiki/特性インピーダンス)、[Wikipedia「電圧定在波比」](https://ja.wikipedia.org/wiki/電圧定在波比)、[Lessons in Electric Circuits Vol. II 第 14 章 伝送線路](https://www.ibiblio.org/kuphaldt/electricCircuits/AC/AC_14.html)
