---
book: analog-discovery
chapter: 5
id: 5-5
title: 掃引の設定 — 開始・終了・ステップ・振幅・平均
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 5-5 掃引の設定 — 開始・終了・ステップ・振幅・平均

Network の掃引パラメータ (Start・Stop・Steps・Type・Amplitude・Average) が
測定にどう効くかを、DUT を挟まない**スルー (基準) 測定**で確かめる。W1 を
CH1 と CH2 の両方に直結すれば、理想的には**どの周波数でも 0 dB・0°** になる
はずで、ここからのずれが掃引設定の効果として見える。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/05-network/circuit/05-sweep-settings.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 スルー (基準) の結線
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  M2: voltmeter 5,1 5,3 l=$\mathrm{CH2}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 1,3 -- 3,3 -- 5,3
```

</details>

W1 を CH1・CH2 の両方に直結する (5-8 で使うスルー基準と同じ考え方。配線は図2)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/05-network/breadboard/05-sweep-settings.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery 3 (W1 を 1+ と 2+ の両方へ)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, W1, 1+, 2+, 1-, 2-]
wires:
  - AD.W1 -- a5 yellow [h23, v106]
  - AD.1+ -- b5 orange [h3, v126]
  - AD.2+ -- c5 blue [h3, v146]
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
  - AD.2- -- -t12 black
```

</details>

W1・1+・2+ を同じ 5 列に挿す。GND・1−・2− は上の − レールにまとめる。部品は無い。

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Amplitude を変えて比較 (下表) |
| Network | Start・Stop・Steps・Type (Linear/Log)・Average を下表のとおり変える |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/05-network/scope/05-sweep-settings.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 スルーなら CH2 は CH1 にぴったり重なる (100 kHz、0 dB・0°)
time: 2us/div
trigger: ch1 rising 0V
ch1: {wave: sine 100kHz 1V, range: 500mV/div}
ch2: {wave: sine 100kHz 1V, range: 500mV/div}
measure: [vpp, freq]
```

</details>

図3 はスルーの 100 kHz の 1 点をオシロの時間波形で見た画面 (計算値)。2 本が重なって 1 本に見えるのが 0 dB・0° で、
掃引設定のずれは、この重なりからの外れとして現れる。

## 見るべき値

計算値。**Steps と Type**: Start 100 Hz、Stop 1 MHz、Steps 201 のとき、

| 掃引の種類 | 1 ステップあたりの周波数の増え方 |
| --- | --- |
| Linear | 一定間隔 Δf (Δ はデルタ) = (1 MHz − 100 Hz) / 200 ≈ **4999.5 Hz** ずつ |
| Log | 一定比率 ×(1 MHz / 100 Hz)^(1/200) ≈ **×1.0471** (1 ステップで約 4.7% ずつ) |

図4 は Steps 201 の各点の周波数を、ステップの番号に対して描いたもの。

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/05-network/graph/05-sweep-settings.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図4 Linear は 1 歩目で 5.1 kHz に飛び、Log は 50 歩で 1 桁ずつ進む
x: ステップ番号 番 0..200
y: 周波数 Hz log 100..1M
lines:
  Linear Hz: 100+4999.5*x
  Log Hz: 100*pow(10,0.02*x)
notes:
  - mark 1
  - mark 50
  - mark 100
```

</details>

分かること (図4):

- Linear の点は 1 歩目から 5.1 kHz にあり、100 Hz〜5 kHz の間に点が 1 つも無い
- Log の点は縦の対数軸の上で等間隔に並ぶ。50 歩で 10 倍 (100 Hz → 1 kHz → 10 kHz …)

分かること:

- **Linear は低い周波数の刻みが粗すぎる。** 100 Hz 付近では次の点が 5 kHz 先
  ("50 倍" 先) に飛ぶので、低域のカーブの形がほとんど分からない。**Bode 線図の
  ように何桁もの範囲を見るときは Log を選ぶ**のが基本 (5-1〜5-4 はすべて Log)
- **Steps を増やすと分解能は上がるが、掃引にかかる時間も増える。** 特に低い
  周波数の点は 1 周期が長いぶん 1 点の測定に時間がかかるので、Start を低く
  取るほど掃引全体の時間は伸びる
- **Average を増やすと、1 点ごとの読みのばらつきが減る** (4-5 と同じ
  10 log₁₀(N) dB の考え方が、Network の 1 周波数点ぶんの読み値にも当てはまる)。
  ただし Steps × Average の分だけ掃引時間が伸びるので、まず Average 1 で
  全体の形を見てから、気になる周波数だけ Average を上げて確かめるとよい
- **Amplitude を上げると SNR は良くなるが、DUT を壊したり非線形にしたりする
  リスクが増える。** オペアンプやトランジスタを挟む測定 (第 9 章) では、
  出力が飽和しない小さな振幅 (数十 mV) を選ぶ

## LTspice での確かめ (対象外)

スルー (DUT 無し) の掃引設定の算術で確かめた。Linear は (1 MHz − 100 Hz) / 200 = 4999.5 Hz ずつ、Log は (10<sup>4</sup>)<sup>1/200</sup> = 10<sup>0.02</sup> = ×1.0471 (約 4.7 %)。50 歩で 10 倍。本文の値と合う。

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Network の節)。
