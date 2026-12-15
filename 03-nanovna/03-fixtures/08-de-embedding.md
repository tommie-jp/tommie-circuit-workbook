---
book: nanovna
chapter: 3
id: 3-8
title: De-embedding — 治具の S2P を引く
tier: 100
source: 自作
board: PF
device: H4
---

# 3-8 De-embedding — 治具の S2P を引く

ポート延長 (3-7) は治具の線の**遅延だけ**を消す。線のインダクタンスや SMA の根元の
容量は残る。**De-embedding** は、治具そのものの S パラメータ (`.s2p`) を測っておき、
部品を挿して測った値から**行列の計算で治具のぶんを引く**方法。3-1 の直列治具で
10 Ω (オーム) を測り、治具の線のせいで乗った X を計算で取り除く。

S パラメータを見る題なので、AD3 とオシロの図は使わない (vna の図にする)。

## 考え方

3-1 の治具に部品を挿すと、CH0 から見て「治具の左半分 A → 部品 → 治具の右半分 B」の
縦続になる。A と B の S パラメータが分かれば、測った値から A と B を外せる。

A と B は単独では測れない (片側がユニバーサル基板の上で終わっている)。そこで**部品の代わりに
線を通したユニバーサル基板 (2x-Thru)** を作って測り、それを真ん中で 2 つに割って A と B とする。
割る計算は IEEE 370 に決まった手順があり、scikit-rf に入っている。

3-1 の治具は左右が対称でない。SMA から部品までの線が、左は 5 穴、右は 15 穴ある。
真ん中で割ると、A と B の取り方は実物とずれる。それでもこの章の直列の測り方なら
答えは狂わない。理由は「見るべき値」の後で計算して示す。

## 回路図

治具に 10 Ω を挿したときの等価回路。C は SMA の根元の容量、L は SMA から部品までの
線のインダクタンス (値は見積もり)。L3 は部品のピン (f10〜i10 の 3 穴ぶん)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/03-fixtures/circuit/08-de-embedding.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 治具ごと測った 10 Ω の等価回路
parts:
  J1: sma 1,2 mirror CH0
  C1: capacitor 3,2 3,4 1p
  L1: inductor 4,2 5,2 11.3n
  R1: resistor 7,2 8,2 10
  L3: inductor 9,2 10,2 6.8n
  L2: inductor 12,2 13,2 34.0n
  C2: capacitor 14,2 14,4 1p
  J2: sma 16,2 CH1
  G1: ground 1,3
  G2: ground 3,4
  G3: ground 14,4
  G4: ground 16,3
wires:
  - J1.1 -- 3,2 -- 4,2
  - 5,2 -- 7,2
  - 8,2 -- 9,2
  - 10,2 -- 12,2
  - 13,2 -- 14,2 -- J2.1
  - J1.2 -- 1,3
  - J2.2 -- 16,3
notes:
  - box 2,1.5 5.5,4.7 blue
  - box 11.5,1.5 15,4.7 blue
  - text 4,1 blue center: 治具 A
  - text 13,1 blue center: 治具 B
```

</details>

- 青い枠 A・B が引きたい治具。真ん中の R1 だけが部品
- 小さい抵抗ほど治具の L が効く (10 Ω に対して、300 MHz の 52 nH は +j98 Ω)。
  3-1 の 100 Ω より治具の影響がはっきり見えるので、ここでは 10 Ω を測る
- モデルの L は、8-3 の直線の導線の経験式 L (nH) ≈ 0.2 l {ln(2l/d) − 0.75}
  (l は mm、d = 0.64 mm) による見積もり。穴の間隔は 2.54 mm。L1・L3・L2 は一直線に
  並んだ 23 穴 (5.84 cm) の線で、全体は 52.1 nH。経験式は長さに比例しないので、
  区間ごとに当てて足すと 7.4 + 3.7 + 30.7 = 41.8 nH と小さく出る (同じ向きに電流が
  流れる区間どうしの相互インダクタンスのぶん)。そこで全体の 52.1 nH を長さで割り振り、
  左の L1 は 5 穴 (1.27 cm) で 11.3 nH、右の L2 は 15 穴 (3.81 cm) で 34.0 nH、
  ピンの L3 は 3 穴 (7.62 mm) で 6.8 nH とした。C は SMA の根元の 1 pF で、線の長さによらず左右同じとした。
  実物の値は分からなくてよい — De-embedding は**測った 2x-Thru そのもの**を使う

## 実体配線図

2x-Thru は、3-1 と同じ 5×7 cm のユニバーサル基板に、部品の代わりに線を a10〜x10 の 23 穴通したユニバーサル基板。
ユニバーサル基板は切らない。部品のピンが通る f10〜i10 の 3 穴も線にする。こうすると、引いた後に
残るのは「部品」と「同じ長さの線」の差になり、ピンの L3 は線のぶんで消える。

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/03-fixtures/perfboard/08-de-embedding.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
title: 図2 2x-Thru のユニバーサル基板
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
wires:
  - a10 -- x10
  - 09 -- y9 black
```

</details>

- 線の太さ・GND の回し方も 3-1 とそろえる。**2x-Thru と治具が違う作りだと、
  違ったぶんが部品の値に残る**
- 部品を挿す治具は 3-1 の図2 をそのまま使う

## 掃引の設定

| 項目 | 値 |
| --- | --- |
| 範囲 | 3 MHz〜300 MHz |
| 点数 | 100 (間隔 3 MHz。開始を間隔と同じにしておくと、IEEE 370 の計算が 0 Hz へ素直に伸ばせる。DiSlord 版は SWEEP POINTS → SET POINTS で 100 を入れる) |
| 校正 | SOLT。ケーブルの先 (治具の SMA に挿す手前) で Open / Short / Load / Thru |
| 表示 | S11 の Smith チャートと X (CH1 は NanoVNA の 50 Ω で終わる) |
| 保存 | 2x-Thru と、10 Ω を挿した治具を、同じ掃引で `.s2p` に保存する (2-4・2-5) |

**1. 2x-Thru** — 見えるはずの画面。線のインダクタンスで Smith の点が中心から上へずれる。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/03-fixtures/vna/08-de-embedding-1.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 3M-300M 100
title: 図3 2x-Thru — 治具だけで 300 MHz に +j105.4 Ω
dut:
  - shunt C 1p
  - series L 52.1n
  - shunt C 1p
traces:
  - S11 smith
  - S11 x
markers:
  - 100M
  - 300M
```

</details>

**2. 3-1 の治具に 10 Ω** — 治具ごと測った値。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/03-fixtures/vna/08-de-embedding-2.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 3M-300M 100
title: 図4 治具ごと測った 10 Ω — 300 MHz で 86.2 Ω + j101.8 Ω
dut:
  - shunt C 1p
  - series L 11.3n
  - series R 10
  - series L 6.8n
  - series L 34.0n
  - shunt C 1p
traces:
  - S11 smith
  - S11 x
markers:
  - 100M
  - 300M
```

</details>

**3. De-embedding の後** — 治具を引くと、部品だけ (50 Ω + 10 Ω = 60 Ω の 1 点) が残る。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/03-fixtures/vna/08-de-embedding-3.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 3M-300M 100
title: 図5 治具を引いた後は 60 Ω の 1 点 (X は 0)
dut: series R 10
traces:
  - S11 smith
  - S11 x
markers:
  - 100M
  - 300M
```

</details>

## 計算 (scikit-rf)

Python の scikit-rf で、保存した 2 つのファイルから治具を引く (Python で Touchstone を
読むところは 10-2)。

```python
import skrf as rf
from skrf.calibration import IEEEP370_SE_NZC_2xThru

thru = rf.Network("2xthru.s2p")          # 図2 の基板
meas = rf.Network("fixture-10ohm.s2p")   # 3-1 の治具に 10 Ω

dm = IEEEP370_SE_NZC_2xThru(dummy_2xthru=thru, name="2xthru")
dut = dm.deembed(meas)                   # A の逆 × 測った値 × B の逆
dut.write_touchstone("dut-10ohm")        # dut-10ohm.s2p ができる
```

- 書き出した `dut-10ohm.s2p` をこのファイルの隣に置き、図5 に `data: dut-10ohm.s2p` を
  書き足すと、引いた後の実測が実線で重なる
- 2x-Thru を割るとき、**左右の半分が同じ作り** (対称) だと仮定している。3-1 の治具は
  対称でないが、直列の部品ならこの仮定で困らない (次の節)

## 見るべき値

計算値 (モデルから)。CH1 側は NanoVNA の 50 Ω で終わるので、S11 の Smith は
「部品 + 50 Ω」を読む (10 Ω なら 60 Ω)。

| 周波数 | 2x-Thru (図3) | 治具ごとの 10 Ω (図4) | 引いた後 (図5) |
| --- | --- | --- | --- |
| 100 MHz | 51.9 Ω + j30.1 Ω | 62.3 Ω + j29.4 Ω | 60.0 Ω + j0.0 Ω |
| 300 MHz | 72.1 Ω + j105.4 Ω | 86.2 Ω + j101.8 Ω | 60.0 Ω + j0.0 Ω |

- **X は 300 MHz で +101.8 Ω も乗る。** 部品の値 (10 Ω) の 10 倍を超える X が、治具の
  せいで乗っている。R も C と L のせいで 26.2 Ω ずれる (S21 で見ると −0.83 dB が
  −3.04 dB になる)
- 引いた後は 300 MHz まで 60 Ω の 1 点に戻る。実測では、2x-Thru と治具の作りの差、
  ケーブルの揺れ (3-9) のぶんが残り、1 点のまわりに小さく散る
- ポート延長 (3-7) との違い: **遅延だけでなく、L と C の効き (大きさのずれ) も引ける**。
  その代わり 2x-Thru のユニバーサル基板を 1 枚余分に作り、PC で計算する手間がかかる

## 左右が対称でない治具を割る

2x-Thru は C 1 pF・L 52.1 nH・C 1 pF。真ん中で割ると、A は「C 1 pF + L 26.05 nH」、
B は「L 26.05 nH + C 1 pF」になる。実物の A は L1 の 11.3 nH、B は L3 と L2 の
40.8 nH だから、A は 14.75 nH 多く、B は 14.75 nH 少なく取られる。

それでも、引いた後の答えは 10 Ω にぴったり戻る。A と B の間にあるのが**直列の部品
だけ**なので、直列の L は左右どちらに置いても足し算で同じになる。
引く量の合計は 26.05 + 26.05 = 52.1 nH で、L1 + L3 + L2 = 52.1 nH と等しい。
ABCD 行列で計算すると、300 MHz で引いた後の直列のインピーダンスは 10.0 Ω + j0.0 Ω。

ずれが残るのは次の 2 つ。

- **2x-Thru の線の長さが治具と違うとき。** ユニバーサル基板を切ってピンのぶん (3 穴) を詰め、
  20 穴 (経験式で 43.9 nH) の 2x-Thru にすると、治具の 52.1 nH との差の 8.2 nH が
  引かれずに残る。ピンの 3 穴を単独で数えた 3.7 nH より大きい。300 MHz で
  60.0 Ω + j15.5 Ω になり、X が +16 Ω ずれる。2x-Thru を治具と同じ 23 穴で作るのはこのため
- **A と B の間に、直列でない部品があるとき** (並列の C、π (パイ) 形のフィルタなど)。
  L を左右で取り違えたぶんが、そのまま値のずれになる。そのときは治具を左右対称に
  作り直すか、左の腕と右の腕を別々の 2x-Thru (5 穴 + 5 穴、15 穴 + 15 穴) で測る。
  15 穴 + 15 穴は 30 穴あり、5×7 cm のユニバーサル基板 (端から端まで 23 穴) には載らない

この章では、ユニバーサル基板を切らずに作れて、直列の部品なら誤差が出ない 23 穴の 2x-Thru を選ぶ。

## LTspice での確かめ

`sim/08-de-embedding.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。1 端子の `dut:` は最後を短絡か開放。LTspice のコイルに付く既定の直列抵抗は 1 µΩ (マイクロオーム) に固定)。理想のモデルどうしの比べで、実測ではない。

CH1 は 50 Ω で終端した。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図3 (2x-Thru) | 100 MHz | R + jX | 51.9 Ω + j30.1 Ω | 51.91 Ω + j30.13 Ω | 合う |
| 図3 | 300 MHz | R + jX | 72.1 Ω + j105.4 Ω | 72.12 Ω + j105.38 Ω | 合う |
| 図4 (治具ごとの 10 Ω) | 100 MHz | R + jX | 62.3 Ω + j29.4 Ω | 62.28 Ω + j29.40 Ω | 合う |
| 図4 | 300 MHz | R + jX | 86.2 Ω + j101.8 Ω | 86.18 Ω + j101.81 Ω | 合う |
| 図4 | 300 MHz | S21 | −3.04 dB | −3.04 dB | 合う |
| 図5 (引いた後) | 100 MHz・300 MHz | R + jX | 60.0 Ω + j0.0 Ω | 60.00 Ω + j0.00 Ω | 合う |
| 図5 | 同 | S21 | −0.83 dB | −0.83 dB | 合う |

</details>

引く計算は算術で確かめた。A = C 1 pF + L 26.05 nH、B = L 26.05 nH + C 1 pF を外すと、直列の L は (11.3 + 6.8 + 34.0) − 52.1 = 0 nH になり、10 Ω だけが残る。
2x-Thru を 20 穴 (43.9 nH) にした場合の残り 52.1 − 43.9 = 8.2 nH は、300 MHz で 2π × 300 MHz × 8.2 nH = +j15.5 Ω で、本文の「+j15.5 Ω」と合う。

## 出典

自作。De-embedding の手順は IEEE Std 370-2020 (電気的な治具の S パラメータの規格)、
計算は [scikit-rf](https://scikit-rf.readthedocs.io/en/latest/) (`skrf.calibration.IEEEP370_SE_NZC_2xThru`) の実装による。
