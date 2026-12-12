---
book: nanovna
chapter: 0
id: 0-1
title: 機種と範囲 — LiteVNA64 (標準、〜6.3 GHz) と H4・V2 (比較用)、どれで何が測れるか
tier: 50
source: 自作
board: —
device: H4
---

# 0-1 機種と範囲 — LiteVNA64 (標準、〜6.3 GHz) と H4・V2 (比較用)、どれで何が測れるか

この教科書の標準の機種は **LiteVNA64** で、50 kHz〜6.3 GHz を測れる。
NanoVNA-H4 (1.5 GHz まで) と NanoVNA V2 (SAA-2N や Plus4 など、3〜4.4 GHz まで) は
歴史的な機種で、比べるために残す。図の多くは H4 で書いてあり (`device: H4` の印)、
LiteVNA64 でも同じ手順で測れる。この教科書の**必須 50 題は全部 H4 でも測れる**。
まずどの機種で何が測れるかを表で確かめ、範囲を超えた掃引を組んだときに何が起きるかを見る。

## 機種

| | LiteVNA64 (標準) | NanoVNA-H4 | NanoVNA V2 (SAA-2N) | NanoVNA V2 Plus4 |
| --- | --- | --- | --- | --- |
| 周波数範囲 | 50 kHz〜6.3 GHz | 50 kHz〜1.5 GHz | 50 kHz〜3 GHz | 50 kHz〜4.4 GHz |
| 方式 | — (この本では扱わない) | si5351 の高調波 (300 / 900 MHz で段差) | ADF4350 + ミキサ | 同左 |
| この教科書の印 | `device: LV64` | `device: H4` | `device: V2` | `device: V2` |

**H4 は 300 MHz と 900 MHz で高調波の次数が変わる** (この段差は 9-10 で測る)。
V2 系は基本波方式なのでこの段差が無い。

## 掃引の設定

計器は VNA。この本の図は NanoVNA-H4 で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

この題は実体配線図を付けない — 機種の範囲を選ぶ題で、組む回路が無い。

| 項目 | 値 |
| --- | --- |
| 範囲 | 50 kHz〜1.5 GHz (H4 の全域) |
| 点数 | 101 |
| 校正 | 不要 (0 Ω (オーム) のスルーの理想値を見るだけ) |
| 表示 | S21 の Log Mag、S11 の Log Mag |

H4 の全域を 1 本のスルー (0 Ω) で見ると、**理想値は端から端まで平ら**になる。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/00-tools/vna/01-device-range-1.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 50k-1.5G 101
title: 図1 H4 の全域 50 kHz〜1.5 GHz でスルーの理想は平ら
dut: series R 0
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 50k
  - 1.5G
notes:
  - text 100M -40dB: 理想は平ら (S21 は 0 dB、S11 は −∞ で枠の下)
```

</details>

- 50 kHz でも 1.5 GHz でも S21 は 0 dB、S11 は検出限界以下 (実用上 0)。
  掃引の欄に上限の表示は出ない。H4 の上限は、高調波の作り方という
  電気的な設計で決まっている
- 実機でも、この理想からのずれが小さければ「H4 の範囲内でちゃんと動いている」
  という確認になる

範囲を 3 GHz まで広げて `device: h4` のまま掃引すると、フェンス自身が
範囲外だとお知らせで言う。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/00-tools/vna/01-device-range-2.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 50k-3G 101
title: 図2 H4 で 3 GHz まで — 1.5 GHz より上は範囲の外
dut: series R 0
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 50k
  - 3G
notes:
  - band 1.5G 3G: H4 の範囲の外
expect:
  - match: 1.5 GHz までです
    why: 範囲の外を見せる図
```

</details>

- 図は出るが、**「NanoVNA-H4 は 1.5 GHz までです」**と言われる。実機でも
  1.5 GHz より上は測れない (どう見えるかは 9-1 で確かめる)
- この図は範囲の外をわざと見せるので、`expect:` にお知らせの文の一部 (`match`) と
  理由 (`why`) を書いた。お知らせは消えずに `[想定どおり: 範囲の外を見せる図]` の印付きで出る。
  `device: v2` に替えてお知らせが出なくなったら、当たらない `expect:` を消すよう言われる
- 3 GHz まで測りたいなら `device: v2` に替える。V2 なら同じ図がお知らせ無しで出る

## 見るべき値

| 掃引の上限 | `device: H4` | `device: V2` | LiteVNA64 (実機) |
| --- | --- | --- | --- |
| 1.5 GHz まで | お知らせ無し | お知らせ無し | 範囲内 |
| 1.5 GHz 〜 3 GHz | **お知らせが出る** (範囲外。図2 は `expect:` で想定どおりと出る) | お知らせ無し | 範囲内 |
| 3 GHz 〜 4.4 GHz | お知らせが出る | お知らせ無し (Plus4 のみ) | 範囲内 |
| 4.4 GHz 〜 6.3 GHz | お知らせが出る | お知らせが出る | 範囲内 |

必須 50 題はすべて 1.5 GHz 以下なので、標準の LiteVNA64 でも、H4 だけでも進められる。V2 が要る題には
`device: V2` の印が付く (中級の GHz 帯、第 9 章にまとまっている)。LiteVNA64 ならその題も測れる。

## LTspice での確かめ (対象外)

機種の周波数範囲を比べる題で、計算する回路が無い。H4 の 1.5 GHz の壁 (si5351 の高調波方式) は計器の仕様で、LTspice のモデルにならない。
図1・図2 の 0 Ω のスルーだけ `sim/01-device-range.cir` で 50 kHz・100 MHz・1.5 GHz・3 GHz を解いた。どの周波数でも S21 は 0.00 dB、S11 は検出限界以下で、図の「理想は平ら」と合う。

## 出典

自作。機種の周波数範囲は各社の製品ページ・ユーザーガイドに載っている値。

参考: [NanoVNA V2 Official Site](https://nanorfe.com/nanovna-v2.html)、[LiteVNA](https://www.zeenko.tech/litevna) (LiteVNA64 の 50 kHz〜6.3 GHz)
