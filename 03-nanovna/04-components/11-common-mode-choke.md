---
book: nanovna
chapter: 4
id: 4-11
title: コモンモードチョーク
tier: 100
source: 自作
board: PF
device: H4
---

# 4-11 コモンモードチョーク

コモンモードチョークは、1 つのコアに 2 本の巻線を**同じ向き**に巻いた部品。行きと帰りの
電流 (ディファレンシャルモード、信号そのもの) は磁束が打ち消し合って素通りし、2 本の線に
同じ向きに乗ったノイズ (コモンモード) だけが大きなインダクタンスに当たる。3-1 の直列治具に
**2 通りのつなぎ方**で挿し、この差を S21 で見る。

S パラメータを見る題なので、AD3 とオシロの図は使わない (vna の図にする)。

## 回路図

**コモンモードのつなぎ方** — 2 本の巻線を並列にして直列の位置に入れる。2 本に同じ向きの
電流が流れ、磁束が足し合う。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/circuit/11-common-mode-choke-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 コモンモード (2 本の巻線を並列に)
parts:
  J1: sma 2,4 mirror CH0
  L1: transformer 6,4
  J2: sma 10,4 CH1
  G1: ground 2,5
  G2: ground 10,5
wires:
  - J1.1 -| L1.A1
  - L1.A1 |- 6,3
  - 6,3 -| L1.B1
  - L1.A2 |- 6,5
  - 6,5 -| L1.B2
  - L1.B2 -| J2.1
  - J1.2 -- 2,5
  - J2.2 -- 10,5
```

</details>

**ディファレンシャルモードのつなぎ方** — 巻線 A を通った電流が巻線 B を**逆向き**に
戻る。行きと帰りの電流と同じで、磁束が打ち消し合う。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/circuit/11-common-mode-choke-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 ディファレンシャルモード (A2 と B2 を結んで直列に)
parts:
  J1: sma 2,4 mirror CH0
  L1: transformer 6,4
  J2: sma 10,4 CH1
  G1: ground 2,5
  G2: ground 10,5
wires:
  - J1.1 -| L1.A1
  - L1.A2 |- 6,5
  - 6,5 -| L1.B2
  - L1.B1 -| J2.1
  - J1.2 -- 2,5
  - J2.2 -- 10,5
```

</details>

- L1 は巻線 2 本の部品をトランスの記号で描いた。A1・B1 が巻き始め (データシートの ● のピン)
- 1 本の巻線のインダクタンスを 1 mH (コモンモード)、2 本を逆向きに通したときに残る
  漏れを 2 µH (マイクロヘンリー、ディファレンシャルモード) とする。巻線の間の容量は 10 pF と 5 pF
  (どれも見積もり。部品のデータシートの値に替える)

## 実体配線図

ピンの並びは、左の列が巻線 A (上が A1)、右の列が巻線 B (上が B1) とする。
実物のピンの並びは品ごとに違うので、データシートのピンの図で確かめる。

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/perfboard/11-common-mode-choke-1.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
title: 図3 コモンモードのつなぎ方
points:
  GND: b6
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  L1: transformer f10 f8 i10 i8 CMC
wires:
  - a10 -- f10
  - f10 -- f11
  - f11 -- i11
  - i11 -- i10
  - f8 -- f7
  - f7 -- i7
  - i7 -- i8
  - i7 -- m7
  - m7 -- m10
  - m10 -- x10
  - 09 -- b9 black
  - b9 -- GND black
  - GND -- o6 black
  - y9 -- o9 black
  - o9 -- o6 black
```

</details>

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/perfboard/11-common-mode-choke-2.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
title: 図4 ディファレンシャルモードのつなぎ方
unused: [L1.2, L1.4]
points:
  GND: b6
parts:
  J1: sma/female-edge a10 011 09
  J2: sma/female-edge x10 y9
  L1: transformer f10 f8 i10 i8 CMC
wires:
  - a10 -- f10
  - f8 -- f7
  - f7 -- i7
  - i7 -- i8
  - i10 -- x10
  - 09 -- b9 black
  - b9 -- GND black
  - GND -- o6 black
  - y9 -- o9 black
  - o9 -- o6 black
```

</details>

- 違いは**上の 2 本のピン (f10・i10) を 11 行で結ぶか**と、**CH1 へ出すピン**だけ。コモンモードは
  下の結び (7 行) から、ディファレンシャルモードは B1 (i10) から出す。GND は 6 行
- 図4 の f7・i7 の線は L1.2 と L1.4 を結ぶだけで、ほかへはつながない。この 2 本は
  `unused:` に並べて ERC の「つながっていない」から外した

## 掃引の設定

| 項目 | 値 |
| --- | --- |
| 範囲 | 50 kHz〜10 MHz |
| 点数 | 201 |
| 校正 | SOLT。ケーブルの先 (治具の SMA) で Open / Short / Load / Thru |
| 表示 | S21 の Log Mag と位相 |

**1. コモンモード** — 見えるはずの画面。1 mH と 10 pF の並列共振 (1.59 MHz) で
いちばん通らない。理想の谷は枠の下へ抜ける (印 3 は −94 dB) が、実物はコアの損失で丸まる。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/vna/11-common-mode-choke-1.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 50k-10M 201
title: 図5 コモンモード — 1 MHz で −40.3 dB、1.59 MHz で谷
dut:
  - series L 1m esr 0.5 cp 10p
traces:
  - S21 logmag
  - S21 phase
markers:
  - 100k
  - 1M
  - 1.59M
```

</details>

**2. ディファレンシャルモード** — 同じ設定で。漏れの 2 µH しか残らず、ほとんど素通り。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/04-components/vna/11-common-mode-choke-2.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 50k-10M 201
title: 図6 ディファレンシャルモード — 1 MHz で −0.15 dB
dut:
  - series L 2u esr 1 cp 5p
traces:
  - S21 logmag 1dB
  - S21 phase
markers:
  - 100k
  - 1M
  - 1.59M
```

</details>

## 見るべき値

計算値 (モデルから)。直列治具なので S21 = 100 / (100 + Z)。

| 周波数 | コモンモードの S21 | ディファレンシャルモードの S21 |
| --- | --- | --- |
| 100 kHz | −16.1 dB | −0.09 dB |
| 1 MHz | −40.3 dB | −0.15 dB |
| 1.59 MHz | −94.2 dB (理想の谷。実物はもっと浅い) | −0.25 dB |

分かること:

- **同じ部品なのに、つなぎ方で 40 dB 近く違う。** コモンモードのノイズだけを止め、
  信号 (ディファレンシャルモード) は通す — これがコモンモードチョークの働き。図6 の S21 が
  上端の 0 dB 近くからほとんど動かない (10 MHz までで 4 dB ほど) のは意図どおりで、
  素通りを見る線
- コモンモードの谷は巻線の容量との並列共振。それより上では容量が効いて Z が下がり、
  チョークが効かなくなる。**効く帯域は谷のまわり**で、データシートのインピーダンスの
  曲線 (コモンモード) と同じ形になる
- このモデルは損失を巻線の抵抗 (0.5 Ω (オーム)) だけにしているので、谷が鋭く深すぎる。
  実物はコアの損失で谷が丸まり、深さは数十 dB に留まる。実測との差がコアの損失
- ディファレンシャルモードでも、2 µH の漏れは周波数が上がると効いてくる。
  USB などの速い信号の線に使うチョークは、この漏れが小さい物を選ぶ

## LTspice での確かめ

`sim/11-common-mode-choke.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。LTspice のコイルに付く既定の直列抵抗は 1 µΩ に固定)。
理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 図の読み値 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図5 | 100 kHz | S21 / S21 位相 | −16.11 dB / −80.95° | −16.11 dB / −80.9° | 合う |
| 図5 | 1 MHz | S21 / S21 位相 | −40.33 dB / −89.44° | −40.33 dB / −89.4° | 合う |
| 図5 | 1.59 MHz | S21 / S21 位相 | −94.21 dB / −88.53° | −94.21 dB / −88.5° | 合う |
| 図6 | 100 kHz | S21 / S21 位相 | −0.09 dB / −0.71° | −0.09 dB / −0.7° | 合う |
| 図6 | 1 MHz | S21 / S21 位相 | −0.15 dB / −7.09° | −0.15 dB / −7.1° | 合う |
| 図6 | 1.59 MHz | S21 / S21 位相 | −0.25 dB / −11.20° | −0.25 dB / −11.2° | 合う |

</details>

6 点すべて図の読み値と合う。

## 出典

自作。

参考: [Wikipedia "Common-mode choke"](https://en.wikipedia.org/wiki/Common-mode_choke)、[Wikipedia「変成器」](https://ja.wikipedia.org/wiki/変成器)
