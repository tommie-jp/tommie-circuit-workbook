---
book: nanovna
chapter: 3
id: 3-10
title: 市販のテストボードと自作の比較
tier: 100
source: 自作
board: PF
device: H4
---

# 3-10 市販のテストボードと自作の比較

NanoVNA の周りには「RF Demo Kit」「テストボード」などの名で、1 枚の基板にスルー・
Open / Short / Load・アッテネータ・フィルタを並べた練習用の基板が売られている。
自作の perfboard の治具 (3-1〜3-6) と比べて、**どこが違い、どこまで同じに使えるか**を
スルーで確かめる。載っている物は製品ごとに違うので、手元の基板の印刷と説明書を見る。

S パラメータを見る題なので、AD3 とオシロの図は使わない (vna の図にする)。

## 何が違うか

| | 自作 (perfboard、3-6 のスルー) | 市販のテストボード |
| --- | --- | --- |
| 線 | 穴の上に張った 1 本の線。GND は隣の行の 1 本の線だけ | 裏が全面 GND の基板に、幅を決めた**マイクロストリップ** (50 Ω (オーム) を狙った線) |
| SMA | 端面 SMA を縁に半田付け | 基板用の端面 SMA、ピンの周りの GND が近い |
| 高い周波数での振る舞い | 線が**インダクタンス**に見える (3-6 の 52 nH) | 線が**線路**に見える (遅延はあるが反射は小さい) |
| 作り直し | すぐできる。測る部品を自由に挿せる | できない。載っている物しか測れない |

**線路に見える**とは、線の特性インピーダンスが 50 Ω に近く、長さが遅延 (位相の回り) に
なるだけで反射がほとんど出ないこと。遅延はポート延長 (3-7) で消せるが、インダクタンスの
反射は消せない (3-8 の De-embedding が要る)。

## 回路図

2 つのスルーをモデルで描き比べる (等価回路)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/03-fixtures/circuit/10-commercial-test-board.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 スルーの等価回路 (上が自作、下が市販)
parts:
  J1: sma 2,2 mirror CH0
  L1: inductor 4,2 6,2 52n
  J2: sma 8,2 CH1
  G1: ground 2,3
  G2: ground 8,3
  J3: sma 2,5 mirror CH0
  T1: tline 4,5 6,5 50
  J4: sma 8,5 CH1
  G3: ground 2,6
  G4: ground 8,6
wires:
  - J1.1 -- 4,2
  - 6,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
  - J3.1 -- 4,5
  - 6,5 -- J4.1
  - J3.2 -- 2,6
  - J4.2 -- 8,6
notes:
  - text 5,1 center: "自作 (3-6)、線がインダクタンス"
  - text 5,4 center: "市販、50 Ω のマイクロストリップ"
```

</details>

- L1 (52 nH) は 3-6 で 8-3 の経験式から見積もった自作のスルーの寄生インダクタンス
- T1 は市販の基板のスルーの線。長さ 3 cm、FR-4 のマイクロストリップ (VF 0.55、1-10 の表)
  と仮定する。SMA のピンと線の継ぎ目に 0.5 nH ずつ残るとする (見積もり)

## 実体配線図

自作の側は 3-6 のスルー治具 (5×7 cm のユニバーサル基板の幅いっぱい、中心導体の間 23 穴) をそのまま使う。市販の基板は
perfboard ではないので描かない (基板の印刷でスルーの区画を探す)。

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/03-fixtures/perfboard/10-commercial-test-board.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
title: 図2 自作のスルー治具 (3-6 の図 2 と同じ)
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
wires:
  - a10 -- x10
  - 09 -- y9 black
```

</details>

図 2 は自作のスルー治具 (部品面から見た図、3-6 の図 2 と同じ)。

## 掃引の設定

| 項目 | 値 |
| --- | --- |
| 範囲 | 1 MHz〜300 MHz |
| 点数 | 101 |
| 校正 | SOLT。ケーブルの先で (市販の基板の Open / Short / Load では校正しない。比べる物で校正すると比べられない) |
| 表示 | S11 の Log Mag と S21 の位相 |

**1. 自作のスルー** — 見えるはずの画面 (3-6 と同じモデル)。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/03-fixtures/vna/10-commercial-test-board-1.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-300M 101
title: 図3 自作のスルー — 300 MHz で S11 は −3.1 dB
dut:
  - series R 0 esl 52.1n
traces:
  - S11 logmag
  - S21 phase 20deg
markers:
  - 100M
  - 300M
```

</details>

**2. 市販のテストボードのスルー** — 同じ設定で。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/03-fixtures/vna/10-commercial-test-board-2.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-300M 101
title: 図4 市販のスルー — S11 は低いまま、位相は遅延で回る
dut:
  - series L 0.5n
  - line 50 3cm vf 0.55
  - series L 0.5n
traces:
  - S11 logmag
  - S21 phase 10deg
markers:
  - 100M
  - 300M
```

</details>

## 見るべき値

計算値 (モデルから)。

| 周波数 | 自作の S11 (図3) | 市販の S11 (図4) | 自作の S21 の位相 | 市販の S21 の位相 |
| --- | --- | --- | --- | --- |
| 100 MHz | −10.1 dB | −44.1 dB | −18.1° | −6.9° |
| 300 MHz | −3.1 dB | −35.1 dB | −44.5° | −20.7° |

- **反射 (S11) は市販のほうが 30 dB 以上低い。** 自作は 23 穴の線の 52 nH がそのまま反射に
  なり、市販は継ぎ目の小さなインダクタンスしか残らない
- **位相は、自作のほうが大きく回るが、中身が違う。** 市販の位相は線の遅延 (3 cm で
  0.18 ns) で、周波数に比例してまっすぐ回る。欠点ではなく、ポート延長 (3-7) で消せる。
  自作の位相は 52 nH のリアクタンスによるもので、遅延ではない。周波数に比例せず
  (周波数が 3 倍の所で、−18.1° から −44.5° と約 2.5 倍)、S11 の反射と組で出るので、ポート延長では
  消せない (3-8 の De-embedding が要る)。図3・図4 はどちらも 45°/目盛の同じ枠で、
  どちらも 1 目盛に満たない
- 自作の治具は S11 の −20 dB の目安を約 31 MHz で超える (3-6)。300 MHz では −3.1 dB で、
  治具としては使えない。市販の基板はその縁が 300 MHz より上へ伸びる。
  **部品を自由に挿せる自作 (HF まで) と、線のきれいな市販 (VHF 以上)**を、
  測る物と周波数で使い分ける
- 市販の基板の Load や Open / Short も、自作の 3-4 と同じ手順 (Smith で中心・右端・左端に
  どれだけ近いか) で比べられる

## LTspice での確かめ

`sim/10-commercial-test-board.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。1 端子の `dut:` は最後を短絡か開放。LTspice のコイルに付く既定の直列抵抗は 1 µΩ (マイクロオーム) に固定)。理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図3 (自作、52.1 nH) | 100 MHz | S11 / S21 の位相 | −10.1 dB / −18.1° | −10.14 dB / −18.1° | 合う |
| 図3 | 300 MHz | S11 / S21 の位相 | −3.1 dB / −44.5° | −3.09 dB / −44.5° | 合う |
| 図4 (市販、0.5 nH + 3 cm・VF 0.55 + 0.5 nH) | 100 MHz | S11 / S21 の位相 | −44.1 dB / −6.9° | −44.10 dB / −6.9° | 合う |
| 図4 | 300 MHz | S11 / S21 の位相 | −35.1 dB / −20.7° | −35.05 dB / −20.7° | 合う |

</details>

## 出典

自作。市販のテストボードの中身は製品ごとに違うので、特定の製品の値ではなく、
マイクロストリップの線と perfboard の線の違いをモデルで比べた。

参考: [特性インピーダンス (Wikipedia)](https://ja.wikipedia.org/wiki/特性インピーダンス)、[インピーダンス整合 (Wikipedia)](https://ja.wikipedia.org/wiki/インピーダンス整合)
