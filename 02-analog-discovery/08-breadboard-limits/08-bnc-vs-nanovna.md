---
book: analog-discovery
chapter: 8
id: 8-8
title: 同じスルーを BNC で 25 MHz まで、LiteVNA64 で 1〜100 MHz
tier: 100
source: 自作 (計器の操作は Digilent の Using the Network Analyzer)
board: PF
---

# 8-8 同じスルーを BNC で 25 MHz まで、LiteVNA64 で 1〜100 MHz

perfboard に端面 SMA を 2 つ載せただけの「スルー治具」(**VNA の教科書 (LiteVNA64) の
3-3 と同じ物**) を、まず AD3 に BNC アダプタ経由でつないで 25 MHz まで測り、
続けて同じ治具を LiteVNA64 につなぎ替えて 1〜100 MHz まで測る。2 つの計器が
重なる範囲 (1〜25 MHz) で値が揃うかどうかが、この治具を橋渡しに使ってよい
かどうかの確認になる。**10 MHz より上を測るときの本命は LiteVNA64** — ここから先は
VNA の教科書 (LiteVNA64) で続ける。

2 つの計器の重なる範囲 (1〜25 MHz) で値を比べる題なので、3 MHz を超えて測る。治具はユニバーサル基板と端面 SMA で、ブレッドボードには組まない。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/08-breadboard-limits/circuit/08-bnc-vs-nanovna.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 SMA スルー治具を AD3 の BNC 入力へ
parts:
  AD:
    type: device
    at: 2,3
    label: Analog Discovery
    pins: [2+, W1, 1+, GND, 1-, 2-]
    turn: mirror
  J1: sma 5,8 mirror
  J2: sma 12,8
  G1: ground 5,9
  G2: ground 12,9
  G3: ground 5,5
notes:
  - text 5,7 center: P1
  - text 12,7 center: P2
wires:
  - AD.W1 -| 8,8
  - AD.1+ -| 7,8
  - J1.1 -- 7,8 -- 8,8 -- 11,8 -- J2.1
  - AD.2+ -| 4,1
  - 4,1 -- 11,1 -- 11,8
  - AD.GND -| 6,5
  - AD.1- -| 5,5
  - AD.2- -| 4,5
  - 4,5 -- 5,5 -- 6,5
  - J1.2 -- 5,9
  - J2.2 -- 12,9
style:
  pitch: 1.2
```

</details>

- J1 (P1) が入力側、J2 (P2) が出力側。AD の BNC アダプタ経由の配線なので、
  1+・2+ の名前は BNC を挟んでも変わらない (0-5 で確かめたとおり)
- 中身は単なる導通 (スルー)。J1 と J2 の中心導体を結ぶ横線が治具の線 (実体配線図の
  i 行)。理想値は S21 = 0 dB
- LiteVNA64 へつなぎ替えるときは、この図の AD を外して LiteVNA64 の CH0 を P1、
  CH1 を P2 に直結する (SMA なのでアダプタ不要)

## 実体配線図

治具そのものは VNA の教科書 (LiteVNA64) の 3-3 と同じ perfboard (端面 SMA 2 つ、
中心導体どうしを 1 本の線でつなぐだけ)。**1 度作れば両方の計器で使い回す。**

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/08-breadboard-limits/perfboard/08-bnc-vs-nanovna.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
title: 図2 perfboard の SMA スルー治具
points:
  GND: 09
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y11 j25
wires:
  - a10 -- x10
  - 09 -- y9 black
```

</details>

- J1 (P1) が i1、J2 (P2) が i24。中心導体どうしを i 行 1 本でつなぐだけの、
  部品を挟まない「素通し」の治具
- AD へは BNC-SMA 変換アダプタ経由、LiteVNA64 へは SMA ケーブルで直結する

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| AD Network | BNC アダプタ (W1 側ジャンパは 50 Ω (オーム) 側にして LiteVNA64 と条件を揃える)。掃引 100 kHz〜25 MHz、点数 101、振幅 1 V、Reference = CH1、DUT = CH2 |
| LiteVNA64 | 掃引 1 MHz〜100 MHz (LiteVNA64 の範囲は 50 kHz〜6.3 GHz)、点数 101 (本体で 10〜1001 点)。使うのは S21 (S11・S21 だけを測る機種で足りる)。校正は SOLT (Open / Short / Load / Thru を P1・P2 の SMA 面で)。表示 S21 の Log Mag |

計器は 1〜25 MHz を Analog Discovery 3 の Network (BNC アダプタ付き)、それより上を LiteVNA64 (S21 は 50 Ω の系で測る)。
この題はオシロの図を付けない — 25 MHz・100 MHz は 10 MHz を超えて AD3 の Scope では見えないので、VNA の画面 (図3) にする。

LiteVNA64 の画面は図3 のとおり。L<sub>stray</sub> = 52.1 nH の直列インダクタとして描いた。
100 MHz の X = 2π (π はパイ) × 100 MHz × 52.1 nH = 32.7 Ω、S21 = 100 Ω / \|100 Ω + j32.7 Ω\| = 0.9505 (−0.44 dB)、
S11 の大きさ \|Γ (ガンマ)\| = 32.7 Ω / \|100 Ω + j32.7 Ω\| = 0.311 で、SWR = (1 + 0.311)/(1 − 0.311) = 1.90。
S21 の変化は 0.44 dB と小さく、LOGMAG の枠 (0〜−80 dB) では上端に張り付くので、図3 は反射の SWR とリアクタンス X で見せる
(S21 の dB の値は図4 のグラフ)。X は 25 MHz で 8.2 Ω、100 MHz で 32.7 Ω と周波数に比例して増え、治具が小さなインダクタンスに見えることを示す。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/08-breadboard-limits/vna/08-bnc-vs-nanovna.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
sweep: 1M-100M 101
title: 図3 100 MHz で SWR 1.90、X = 32.7 Ω
dut: series L 52.1n
traces:
  - S11 swr
  - S11 x
markers:
  - 25M
  - 100M
```

</details>

## 見るべき値

計算値。治具の中心導体 (i1〜i24、23 穴 ≒ 58.4 mm) を経験式 (8-3 と同じ) で
見積もったインダクタンスは約 52.1 nH。

| 周波数 | AD (1 MΩ 入力、電圧比) | LiteVNA64 (50 Ω 系、真の S21) |
| --- | --- | --- |
| 1 MHz | 0.00 dB (差は測定限界以下) | −0.00 dB |
| 10 MHz | +0.04 dB (52.1 nH と CH2 の入力容量 24 pF の持ち上がり) | −0.0046 dB |
| 25 MHz | +0.27 dB (同上、AD の上限) | −0.0290 dB |
| 100 MHz | 測れない (AD の範囲外) | **−0.44 dB** |

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/08-breadboard-limits/graph/08-bnc-vs-nanovna.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図4 AD は 25 MHz まで 0 dB 近く (+0.27 dB)、LiteVNA64 は 100 MHz で −0.44 dB
x: 周波数 Hz log 100k..100M
y: S21 dB -0.5..0.4
lines:
  AD 1 MΩ dB:
    - 100k 0
    - 1M 0
    - 10M 0.04
    - 25M 0.27
  LiteVNA64 50 Ω dB: -10*log10(1+(2*pi*x*52.1n/100)^2)
notes:
  - mark 10M
  - mark 25M
```

</details>

AD の線は 25 MHz (上限) で止まる。1 MHz〜25 MHz の重なりでは 2 本の差は 10 MHz で 0.05 dB、25 MHz で 0.30 dB (AD +0.27 dB、VNA −0.03 dB) に収まる。

**AD の読みは 25 MHz まで 0 dB のまま、+0.3 dB 以内にしか動かない。** 動くとすれば上向きで、
治具の 52.1 nH と CH2 の入力容量 24 pF が作る持ち上がり (電圧比 1/(1 − ω²LC (ω はオメガ))、25 MHz で +0.27 dB) である。
読みがほとんど動かないのは、
治具が優秀だからというより、**AD の入力が 1 MΩ と高いせいで、治具のわずかな
インダクタンス (数十 nH) の影響がほとんど埋もれてしまう**ため — AD の
Network アナライザは 50 Ω の系ではなく、高い入力インピーダンスでの電圧比を
測っている。LiteVNA64 は本物の 50 Ω の系で測るので、同じインダクタンスが
S21 の低下としてそのまま見える。**1〜25 MHz の重なる範囲では、AD の
「ほぼ 0 dB」と LiteVNA64 の「ほぼ 0 dB」が矛盾なく一致する**ので橋渡しとして
使えるが、**治具の限界そのものを追い詰めるには LiteVNA64 が要る** —
これがそのまま VNA の教科書 (LiteVNA64) の 3-6 (治具の限界周波数) につながる。

## LTspice での確かめ

`sim/08-bnc-vs-nanovna.cir` で、スルー治具の中心導体 (52.1 nH の直列インダクタ) を、50 Ω の系 (LiteVNA64) と AD3 の入力 (1 MΩ ∥ 24 pF、電圧比) で解いた。治具の寄生は本文の仮定 (経験式) で、**実測ではない**。

<details><summary>結果の表</summary>

| 周波数 | 本文の数字 (AD / VNA) | LTspice (AD / VNA の S21) | 判定 |
| --- | --- | --- | --- |
| 1 MHz | 0.00 dB / −0.00 dB | +0.000 dB / −0.000 dB | 合う |
| 10 MHz | +0.04 dB / −0.0046 dB | +0.043 dB / −0.0046 dB | 直した (旧 0.00 dB) |
| 25 MHz | +0.27 dB / −0.0290 dB | +0.272 dB / −0.0290 dB | 直した (旧 0.00 dB) |
| 100 MHz | 測れない / −0.44 dB | (範囲外) / −0.442 dB | 合う |

</details>

AD の列を 0.00 dB としていたのを、CH2 の入力容量 24 pF が 52.1 nH と作る持ち上がり (1 / (1 − ω²LC)) の分、10 MHz で +0.04 dB、25 MHz で +0.27 dB に直した。表・図4 の線・重なる範囲の差 (0.03 dB → 25 MHz で 0.30 dB) も合わせた。VNA の SWR 1.90 (100 MHz、X = 32.7 Ω) は算術 (|Γ| = 32.7 / |100 + j32.7| = 0.311、SWR = 1.90) のとおり。

## 出典

自作。計器の名前と操作は Digilent の
[Using the Network Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-network-analyzer)。
治具は VNA の教科書 (LiteVNA64) の 3-3 (スルー治具) と同じもの。

LiteVNA64 の周波数範囲・点数の数字は、本の標準の計器の決め (作者が持っている機種) による。
この題の LiteVNA64 の読みは計算値で、**実機は未確認**。
