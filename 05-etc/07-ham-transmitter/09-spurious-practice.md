---
book: etc
chapter: 7
id: 7-9
title: 不要発射の測り方を練習する — 電波を出さずに、信号発生器 3 つを送信機に見立てて tinySA で測る
tier: 300
source: 自作
board: —
---

# 7-9 不要発射の測り方を練習する — 電波を出さずに、信号発生器 3 つを送信機に見立てて tinySA で測る

送信機は、目的の周波数のほかに**不要発射** (高調波や、すぐ隣に広がる成分) を出す。その強さには決まりがあり、
自作の送信機は自分で測って確かめる。この題では、送信機を作る前に**測り方だけ**を練習する。
手持ちの信号発生器 3 つを送信機に見立て、同軸ケーブルで tinySA Ultra に直につなぐ。送信機は使わず、計器どうしをケーブルでつなぐだけなので、電波を出す実験ではない。

手順は、JARD (日本アマチュア無線振興協会) の資料「アマチュア無線機の測定 〜スプリアス発射および不要発射〜」をなぞる。
資料は据え置きのスペクトラムアナライザ (スペアナ) と 7.1 MHz・100 W の無線機が例なので、tinySA Ultra と小さな送信機に合わせて読み替える。
**読み替えた所は資料どおりの測定ではない。** tinySA Ultra で測った画面で JARD の保証を受けたという報告はネットに複数あるが ([7-1](01-rules.md) に挙げた)、
公式に認められた計器ではないので、この題の値が手続きの資料として通ることは請け合わない。
ここで身に付けるのは「自分の送信機を自分で確かめる」ための手順で、本物の送信機には 7-10 (計画) で同じ手順を当てる。

この題は実機で測っていない。下の数は仕様と計算から出した**見えるはずの値**。

新しい基板は組まない。前の題の基板 (下の表) をケーブルでつなぐだけなので、回路図と実体配線図は前の題の図を指す。
見る物は周波数の成分なので、オシロの図の代わりにスペアナの画面 (spectrum) を描く。

## 決まり — 何を、どこまで測るか

許容値は[無線設備規則](https://laws.e-gov.go.jp/law/325M50080000018)の別表第三号にある。
30 MHz 以下のアマチュア局は 41 項で、空中線電力の区分は 3 つ。

| 空中線電力 | 帯域外領域のスプリアス発射 | スプリアス領域の不要発射 |
| --- | --- | --- |
| 5 W を超える | 50 mW 以下、かつ基本周波数の平均電力より 40 dB 低い | 50 mW 以下、かつ基本周波数の尖頭電力より 50 dB 低い |
| 1 W を超え 5 W 以下 | 同上 | 50 µW (マイクロワット) 以下 |
| **1 W 以下** | **100 µW 以下 (−10 dBm)** | **50 µW 以下 (−13 dBm)** |

- 第 7 章の送信機 (数十 mW〜0.3 W) は「1 W 以下」。**許容値は電力の絶対値**で、搬送波との比 (dBc) の条件は無い
- 帯域外領域は**無変調**で、スプリアス領域は**変調をかけて**測る。30 MHz 以下のアマチュア局の不要発射は尖頭電力で見る (別表第三号の 1)
- **帯域外領域とスプリアス領域の境界**は、150 kHz を超え 30 MHz 以下で必要周波数帯幅が 4 kHz より狭ければ、中心から ±10 kHz (別表第三号の 2(3))。
  CW (A1A) は占有周波数帯幅が 0.5 kHz なので、**±250 Hz の外から ±10 kHz までが帯域外領域**、その外がスプリアス領域 (JARD の資料の表 1)
- **スプリアス領域の測る範囲**は、送信周波数が 100 MHz 以下なら 9 kHz〜1 GHz (JARD の資料の表 4)。高調波の周りだけでなく全体を探す
- **参照帯域幅** (スペアナの RBW) は、9 kHz を超え 150 kHz 以下で 1 kHz、30 MHz 以下で 10 kHz、1 GHz 以下で 100 kHz (別表第三号の 2(2))
- **CW の変調**は 25 ボーのキーイング (JARD の資料の表 5)。25 ボーは短点 40 ms で、短点の連続なら周期 80 ms (12.5 Hz)、速さは 30 WPM に当たる

免許・保証の決まりと、ほかの技術基準 (周波数の偏差・電力) は [7-1](01-rules.md) で扱う。

## 送信機に見立てる 3 つの信号発生器

**0.32 W (+25 dBm) の送信機を、45 dB の減衰器を通して測っている**と見立てる。減衰器の後ろは −20 dBm で、発生器の出力とちょうど同じになる。
tinySA に「外に 45 dB の減衰器がある」と教えれば (`EXT GAIN` に −45)、画面は送信機の出力をそのまま表示し、上の表の −10 dBm と −13 dBm をそのまま当てられる。
これは資料の「Reference Offset に減衰値を入れる」手順の練習になる。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/05-etc/07-ham-transmitter/plantuml/09-spurious-practice.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
skinparam packageStyle rectangle

package "本番 (7-10、計画)" as P0 {
  rectangle "送信機\n0.32 W (+25 dBm)" as TX #FDECEA
  rectangle "減衰器\n45 dB" as ATT #FFF8E1
}
package "練習 (この題)" as P1 {
  rectangle "A: 2 台めの tinySA の発生器\n7.1 MHz 正弦波 −20 dBm" as GA #E8F0FE
  rectangle "B: NanoVNA の CH0 (CW)\n7.1 MHz 方形波" as GB #E8F0FE
  rectangle "20 dB パッド\n(03-nanovna 0-3)" as PAD #FFF8E1
  rectangle "ローパスフィルタ\n(03-nanovna 6-17、有り / 無し)" as LPF #E6F4EA
  rectangle "C: AD3 の W1\n7.1 MHz 正弦波 + 1 kΩ" as GC #E8F0FE
}
rectangle "tinySA Ultra\nRF 入力は約 −20 dBm\nEXT GAIN で +25 dBm と読む" as SA #F3E5F5

TX --> ATT
ATT --> SA
GA --> SA
GB --> PAD
PAD --> LPF
LPF --> SA
GC --> SA
@enduml
```

</details>

| 見立て | 信号発生器 | つなぎ方 (前の題の図) | 役 |
| --- | --- | --- | --- |
| A | 2 台めの tinySA Ultra の発生器。7.1 MHz・−20 dBm の正弦波 | SMA ケーブルで直結 | 高調波の少ない送信機。BURST で 25 ボーのキーイングもできる |
| B | NanoVNA (LiteVNA64 でもよい) の CH0。CW で 7.1 MHz | [03-nanovna 11-4](../../03-nanovna/11-spectrum-analyzer/04-nanovna-output.md) の図1・図2 の 20 dB パッド。その後ろに [6-17](../../03-nanovna/06-filters/17-qrp-harmonic-lpf.md) のローパスフィルタを入れる・外す | 高調波だらけの終段と、フィルタの効き |
| C | Analog Discovery 3 (AD3) の Wavegen W1。7.1 MHz・振幅 1 V<sub>p</sub> の正弦波 | [11-2](../../03-nanovna/11-spectrum-analyzer/02-center-span-rbw.md) の図1・図2 (直列 1 kΩ (キロオーム)) | 高調波でない所に山が立つ送信機 (D/A 変換の像) |

- **A**: 発生器の仕様は 100 kHz〜800 MHz の正弦波、−115〜−19 dBm、確かさ ±2 dB。高調波は仕様の頁で「−40 dB より下」、発生器の頁では「最大の出力の近くで −35 dB」。
  −20 dBm は最大の近くなので、許容値 (−38 dBc に当たる) の**すれすれ**になる。通るかどうかは測らないと分からない
- **B**: NanoVNA-H4 の CH0 は Si5351 の方形波に近い ([11-4](../../03-nanovna/11-spectrum-analyzer/04-nanovna-output.md))。出力は作者の公表値が無く、
  [N8DMT の実測](https://qsl.net/n8dmt/nanovna-h4-source-power/index.html)では 50 MHz で約 −9 dBm。パッドの後ろは −29 dBm 前後 (目安)。
  LiteVNA64 の波形とレベルは確かめられなかったので、まず画面で見る
- **C**: W1 の 1 V<sub>p</sub> を 1 kΩ で 50 Ω (オーム) に落とすと 47.6 mV<sub>p</sub>、−16.4 dBm。W1 は D/A 変換器で波を作るので、
  標本化の周波数 (公称 125 MS/s) ± 7.1 MHz の **117.9 MHz と 132.1 MHz に像**が出る。零次ホールドの sinc だけなら −24.5 dBc と −25.4 dBc で、
  その後ろのフィルタでどこまで落ちるかは公開の値から見積れない。**7.1 MHz の整数倍ではない山**を探す練習になる
- どの発生器も出力は −4 dBm より小さく、tinySA Ultra の入力の上限 (減衰 0 dB で +6 dBm、推奨は 0 dBm 以下) に収まる。
  本物の送信機は違う。0.32 W を直に入れると壊れる ([11-1](../../03-nanovna/11-spectrum-analyzer/01-kinds-and-safety.md))
- 発生器とスペアナを両方 USB で PC につなぐと、GND の輪ができて小さい信号の読みが乱れる (公式の注意)。tinySA は電池で動かす

## 計器の設定

計器は tinySA Ultra。資料の設定と、tinySA Ultra での読み替え。

| 手順 | JARD の資料 (据え置きのスペアナ) | tinySA Ultra | メニュー |
| --- | --- | --- | --- |
| 入力のレベル | 外の減衰器で +10 dBm 以下、内部の減衰 30 dB ほど | 外の減衰器で **−20 dBm 前後**、内部の減衰 10 dB (手動) | `LEVEL` → `ATTENUATE` |
| 減衰値の補正 | Reference Offset に減衰値 | 減衰器は**負の値** (45 dB なら −45) | `LEVEL` → `EXT GAIN` |
| 検波 | Positive Peak | 選ぶメニューは無い。RBW が点の間隔より狭いと測定点を自動で足し、その最大を 1 点にする (公式の FAQ) | — |
| 搬送波電力 | スパン 0 Hz でピークを読む | 同じ (ゼロスパン。[11-11](../../03-nanovna/11-spectrum-analyzer/11-zero-span.md))。この題の図はスパン 100 kHz で描く | `FREQUENCY` → `ZERO SPAN` |
| 帯域外領域 | スパン 20 kHz、**RBW 10 Hz** | スパン 20 kHz、**RBW 200 Hz (最小)** | `FREQUENCY` → `RBW` |
| スプリアス領域 | 変調をかけて MAX HOLD、RBW は参照帯域幅 | 同じ。範囲は下の表の 5 段に分ける | `TRACE` → `CALC` → `MAX HOLD` |

- 資料の「+10 dBm 以下」は据え置きの機種の値。tinySA Ultra は −25 dBm より下で最もよく測れ、高調波を見るときは基本波を −20 dBm 以下にする (公式の Harmonic 測定の頁)
- **RBW 10 Hz は選べない。** 総務省の測定方法 (下の出典) は帯域外領域の分解能帯域幅を「10 Hz から 1 kHz 程度まで」としているので 200 Hz は範囲の内だが、
  搬送波のすぐ隣は見えなくなる (下の図3)。使った RBW は記録に書く

スプリアス領域は 1 回の掃引では測れない。参照帯域幅と tinySA Ultra の範囲で 5 段に分ける。

| 段 | 範囲 | RBW | 計器 |
| --- | --- | --- | --- |
| 1 | 9 kHz〜100 kHz | 1 kHz | **AD3 の Spectrum** (tinySA Ultra の下限は 100 kHz) |
| 2 | 100 kHz〜150 kHz | 1 kHz | tinySA Ultra |
| 3 | 150 kHz〜30 MHz (搬送波 ±10 kHz を除く) | 10 kHz | tinySA Ultra |
| 4 | 30 MHz〜800 MHz | 100 kHz | tinySA Ultra |
| 5 | 800 MHz〜1 GHz | 100 kHz | tinySA Ultra の Ultra モード (`CONFIG` → `MORE` → `ENABLE ULTRA`)。像が出るので `SPUR REMOVAL` は自動のまま ([11-10](../../03-nanovna/11-spectrum-analyzer/10-spurs-and-images.md)) |

段 1 は、tinySA の代わりに AD3 の 1+ を 50 Ω で終わらせてつなぎ、Spectrum で 9 kHz〜100 kHz を見る。AD3 に `EXT GAIN` は無いので、読みに 45 dB を手で足す。
標本化は 7.1 MHz の搬送波が折り返さない速さ (20 MS/s 以上) にする。

### キーイング (スプリアス領域の変調)

| 発生器 | 25 ボーの作り方 |
| --- | --- |
| A | 変調の `BURST` で周期 80 ms、オン 40 ms、連続 |
| B | できない (連続のまま測る。MAX HOLD の練習にはならない) |
| C | Wavegen の AM を、変調波 12.5 Hz の方形波・深さ 100 % にする。山が 2 倍になるので振幅は 0.5 V<sub>p</sub> に下げる |

本物の送信機では 7-8 (計画) のキーヤーで短点を連続して送る。キーイングした信号は掃引のたびに読みが変わるので、MAX HOLD にして 10 回以上掃引する。

## 手順と見えるはずの画面

図は `EXT GAIN` を入れた後の画面で、縦軸は送信機の出力に換算した dBm。フロアも同じだけ上がるので、機種を `generic` にしてフロアを書いた
(tinySA Ultra のフロア −102 dBm + 10 log<sub>10</sub>(RBW ÷ 30 kHz) + 内部の減衰 + 外の減衰)。
4 枚とも REF 40 dBm・1 目盛 12 dB にそろえた (搬送波の +25 dBm が上端から 1 目盛余り下に来て、図2 のフロアまで画面に入る)。

### 1. 搬送波電力 (見立て A、無変調)

発生器を 7.1 MHz・−20 dBm にし、スペアナの `EXT GAIN` を −45 にする。ピークを読んで記録する。これが後の比 (dBc) の基準になる。

![スペクトラムアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/05-etc/07-ham-transmitter/spectrum/09-spurious-practice-1.svg)

<details><summary>図の元 (spectrum フェンス)</summary>

```spectrum
# スペクトラムアナライザの画面 (tommie-fence の spectrum フェンス)
title: 図1 搬送波 — EXT GAIN −45 で +25 dBm (0.32 W) と読む
device: generic
unit: dBm
center: 7.1MHz
span: 100kHz
points: 450
rbw: 1kHz
ref: 40dBm
scale: 12dB
floor: -61.8dBm
signal: sine 7.1MHz 25dBm
markers: [peak]
```

</details>

B と C は出力が決まっていないので、先に `EXT GAIN` を 0 にして搬送波を読み、**読み − 25** を `EXT GAIN` に入れる (−29 dBm なら −54)。

### 2. 帯域外領域 (無変調)

無変調のまま、スパンを 20 kHz、RBW を 200 Hz にする。±250 Hz の外から ±10 kHz までに、−10 dBm を超える成分が無いかを見る。

![スペクトラムアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/05-etc/07-ham-transmitter/spectrum/09-spurious-practice-2.svg)

<details><summary>図の元 (spectrum フェンス)</summary>

```spectrum
# スペクトラムアナライザの画面 (tommie-fence の spectrum フェンス)
title: 図2 帯域外領域 — RBW 200 Hz では ±250 Hz の端が搬送波の裾に隠れる
device: generic
unit: dBm
center: 7.1MHz
span: 20kHz
points: 450
rbw: 200Hz
ref: 40dBm
scale: 12dB
floor: -68.8dBm
signal: sine 7.1MHz 25dBm
markers:
  - 7.1M
  - 7.10025M: 帯域外領域の内側の端
  - 7.101M
  - 7.11M: スプリアス領域との境界
```

</details>

画面の山の幅は**送信機の広がりではなく、RBW のフィルタの形**。理想のフィルタで描いた図2 でも、±250 Hz の読みは +6.9 dBm で許容値の −10 dBm より上にあり、
帯域外領域の内側の端は判定できない。図では ±1 kHz でフロアまで下がるが、実機の裾はフィルタの形と局部発振の雑音でこれより広い。そこで、**先に見立て A (きれいな正弦波) で裾を測っておき、送信機の画面と重ねて比べる**。
A の画面より膨らんだ所が、送信機の出した成分になる。

### 3. スプリアス領域 (キーイングして MAX HOLD)

キーイングをかけ、MAX HOLD にして段 2〜5 を順に掃引する。−13 dBm を超える山を探し、見つけた山は周波数と値を記録する。

![スペクトラムアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/05-etc/07-ham-transmitter/spectrum/09-spurious-practice-3.svg)

<details><summary>図の元 (spectrum フェンス)</summary>

```spectrum
# スペクトラムアナライザの画面 (tommie-fence の spectrum フェンス)
title: 図3 見立て A の段 3 — 2 倍と 3 倍が仕様の −40 dBc なら −15 dBm
device: generic
unit: dBm
sweep: 0.15M-30M 450
rbw: 10kHz
ref: 40dBm
scale: 12dB
floor: -51.8dBm
signal:
  - sine 7.1MHz 25dBm
  - sine 14.2MHz -15dBm
  - sine 21.3MHz -15dBm
markers: [7.1M, 14.2M, 21.3M]
```

</details>

段 3 の範囲 (150 kHz〜30 MHz) は参照帯域幅の区切りで決まるので、3 倍 (21.3 MHz) の右に空きが残る。

![スペクトラムアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/05-etc/07-ham-transmitter/spectrum/09-spurious-practice-4.svg)

<details><summary>図の元 (spectrum フェンス)</summary>

```spectrum
# スペクトラムアナライザの画面 (tommie-fence の spectrum フェンス)
title: 図4 見立て B (フィルタ無し) の段 4 — 奇数次の高調波が 800 MHz まで並ぶ
device: generic
unit: dBm
sweep: 30M-800M 450
rbw: 100kHz
ref: 40dBm
scale: 12dB
floor: -42.8dBm
signal: square 7.1MHz 22.9dBm
markers: [35.5M, 49.7M, 788.1M]
```

</details>

図4 は理想の方形波 (奇数次が 1/n) で描いた。800 MHz 近くの 111 倍 (788.1 MHz) でも −15.9 dBm あり、許容値の −13 dBm まで 2.9 dB しか無い。
本物の CH0 は立ち上がりが有限で、高い次数はこれより速く落ちる。それでも**高調波は 30 MHz の上にも続く**ので、段 4・5 を省けないことが分かる。

### 4. 山が本物かを確かめる

−13 dBm に近い山を見つけたら、内部の減衰を 10 dB 増やして測り直す。読みが変わらなければ入力にある山、
下がればスペアナの中で作られた山 ([11-10](../../03-nanovna/11-spectrum-analyzer/10-spurs-and-images.md))。発生器を止めても残る山は、スペアナの中か、外から飛び込んだ電波。

## 見るべき値

搬送波を +25.0 dBm に合わせた後の読み (計算値と仕様の値。実測ではない)。判定は「1 W 以下」の許容値。

| 見立て | 測る所 | 見えるはずの値 | 許容値 | 判定 |
| --- | --- | --- | --- | --- |
| A | 搬送波 7.1 MHz | +25.0 dBm (発生器の確かさ ±2 dB) | — | 基準 |
| A | 帯域外領域 ±1〜±10 kHz | フロア (−68.8 dBm) まで何も無い | −10 dBm | 適合の見込み |
| A | 14.2 MHz・21.3 MHz | −15 dBm (仕様の頁の −40 dBc)〜−10 dBm (発生器の頁の −35 dBc) | −13 dBm | **測らないと分からない** |
| B、フィルタ無し | 21.3 MHz (3 倍) | +15.5 dBm (−9.5 dBc) | −13 dBm | 不適合 |
| B、フィルタ無し | 35.5 MHz (5 倍)・49.7 MHz (7 倍) | +11.0 dBm・+8.1 dBm | −13 dBm | 不適合 |
| B、フィルタ有り | 21.3 MHz (3 倍) | −35.1 dBm (−60.1 dBc) | −13 dBm | 適合 |
| B、フィルタ有り | 35.5 MHz (5 倍) | −62.7 dBm (フロア −42.8 dBm の下で見えない) | −13 dBm | 適合 |
| C | 117.9 MHz・132.1 MHz (像) | 見積り無し (sinc だけなら +0.5 dBm・−0.4 dBm、フィルタの分だけ下がる) | −13 dBm | 測って決める |

分かること:

- **許容値が絶対値なので、出力の小さい送信機ほど dBc では楽になる。** 0.32 W では −13 dBm は −38 dBc に当たり、50 mW (+17 dBm) なら −30 dBc でよい。
  「5 W を超える」区分の −50 dBc をそのまま当てると、厳しすぎる判定になる
- **フロアが許容値より十分に低いこと**を先に確かめる。段 4 のフロアは −41.8 dBm (見立て A) で、−13 dBm の 28.8 dB 下。
  外の減衰器を増やすとフロアは同じだけ上がるので、減衰は「tinySA の入力が −20 dBm 前後」になる所までにする
- ローパスフィルタは 3 倍を 50.7 dB 落とし、不適合を適合に変える。偶数次 (14.2 MHz など) は理想の方形波には無いが、デューティが 50 % からずれると出る。
  フィルタ有りで 2 倍に残るのは、もとの 2 倍 − 31.1 dB
- 実物のフィルタの減衰は、コイルどうしの結合で計算より浅くなる (6-17)。計算で 22 dB の余裕があっても、測って確かめる

## 記録の表

資料の「測定結果サンプル」の項目を、自作機に合わせて並べた。空欄を測った値で埋める。

| 項目 | 書くこと |
| --- | --- |
| 被試験機器 | 名前 (自作機は自分で付ける)、製造番号 (無ければ「無し」) |
| 測定者・測定日 | |
| 周波数・定格出力・電波の型式 | 7.1 MHz、0.32 W、A1A |
| 搬送波電力 | 実測値 [dBm] |
| 測定器 | 機種、製造番号、校正 (tinySA Ultra は「校正無し」と書く)、ファームウェアの版 |
| 外の減衰器 | 減衰値 [dB] と `EXT GAIN` の値 |

| 領域 | 変調 | 測定周波数 [MHz] | RBW | 実測値 [dBm] | 搬送波との比 [dBc] | 許容値 | 適合 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 帯域外領域 | 無変調 | | 200 Hz | | | −10 dBm | |
| スプリアス領域 | A1A 25 ボー | | | | | −13 dBm | |

- スプリアス領域は、**いちばん大きい 1 波**を周波数とともに書く (総務省の測定方法)。段ごとの画面も保存しておく
  (PC に取り込む方法は [11-13](../../03-nanovna/11-spectrum-analyzer/13-pc-logging.md))
- 資料どおりでない所 (RBW 200 Hz、検波、9 kHz〜100 kHz を AD3 で測ったこと) は、表の下に書き添える

## LTspice での確かめ (対象外)

新しい回路が無く、数は算術で確かめた (`sim/09-spurious-practice.py`)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | 算術 | 判定 |
| --- | --- | --- | --- |
| 100 µW・50 µW | −10 dBm・−13 dBm | −10.0・−13.0 dBm | 合う |
| +25 dBm の電力と、許容値の比 | 0.32 W、−35 dBc・−38 dBc | 0.316 W、−35.0・−38.0 dBc | 合う |
| AD3 の W1 (1 V<sub>p</sub>、1 kΩ) | 47.6 mV<sub>p</sub>、−16.4 dBm | 47.6 mV<sub>p</sub>、−16.4 dBm | 合う |
| 25 ボー | 短点 40 ms、12.5 Hz、30 WPM | 40 ms、12.5 Hz、30 WPM | 合う |
| 方形波の 3・5・7 倍 | +15.5・+11.0・+8.1 dBm | +15.46・+11.02・+8.10 dBm | 合う |
| 方形波の 111 倍 (788.1 MHz) と許容値までの差 | −15.9 dBm、2.9 dB | −15.91 dBm、2.9 dB | 合う |
| フィルタの後の 3・5 倍 | −35.1・−62.7 dBm | −35.11・−62.66 dBm | 合う |
| フロア (図1〜図4) | −61.8・−68.8・−51.8・−42.8 dBm | 同じ | 合う |
| D/A 変換の像の sinc | −24.5・−25.4 dBc | −24.5・−25.4 dB | 合う |

</details>

ローパスフィルタの 21.3 MHz の減衰 (−50.72 dB) は 6-17 の `sim/17-qrp-harmonic-lpf.cir` (LTspice) と同じ値。35.5 MHz (−73.84 dB) は同じモデルを数値で解いた。
発生器の高調波・スペアナの中の歪み・D/A 変換の後ろのフィルタは計器の性質で、SPICE の対象外。

## 出典

自作。測る手順は JARD の[アマチュア無線機の測定 〜スプリアス発射および不要発射〜](https://www.jard.or.jp/warranty/kihondata/spurious_measurement_method.pdf)
(2019-04-25 作成) を自分の言葉でなぞった。許容値・参照帯域幅・領域の境界は[無線設備規則](https://laws.e-gov.go.jp/law/325M50080000018)の別表第三号、
測定方法は総務省の電波利用ホームページにある告示の別表「スプリアス発射又は不要発射の強度の測定方法」
(2026-12-09 に読んだ。その後に機械からの取得を断られるようになったので、リンクは付けていない)。
tinySA Ultra の値は公式 wiki の[仕様](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.Specification)・
[発生器](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.SignalGenerator)・[変調](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.MODULATION)・
[LEVEL (EXT GAIN)](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.LEVEL)・[CALC (MAX HOLD)](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.CALC)・
[制限](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.Limitations)・[Harmonic 測定](https://tinysa.org/wiki/pmwiki.php?n=TinySA4.IMD)の頁
(いずれも 2026-12-09 に確認)。
