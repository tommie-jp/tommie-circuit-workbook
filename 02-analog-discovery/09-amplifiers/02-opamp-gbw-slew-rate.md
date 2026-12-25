---
book: analog-discovery
chapter: 9
id: 9-2
title: オペアンプの GBW とスルーレート
tier: 50
source: 自作 (計器の操作は Digilent の Using the Network Analyzer)
board: BB
---

# 9-2 オペアンプの GBW とスルーレート

LM358 の非反転増幅 (利得 11 倍) を組み、**Network** で −3 dB 帯域を測って
GBW (利得帯域幅積) を確かめる。続けて **Wavegen で方形波**を入れ、出力の
立ち上がりがスルーレートで頭打ちになる様子を見る。同じ回路で 2 つの限界
(帯域とスルーレート) のどちらが効くかを切り分けるのがこの題の目的。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/09-amplifiers/circuit/02-opamp-gbw-slew-rate.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 LM358 非反転増幅 (単電源、利得 11 倍)
parts:
  AD:
    type: device
    at: 2,6
    label: Analog Discovery
    pins: [2+, V+, W1, 1+, 1-, 2-, GND]
    turn: mirror
  R1: resistor 11,3 11,5 100k
  R2: resistor 11,5 11,7 100k
  Cin: capacitor 6,5 8,5 1u
  U1: opamp 14,5.35 +up LM358
  Rf: resistor 17,7 13,7 10k
  Rg: resistor 13,7 13,9 1k
  Cg: capacitor 13,9 13,11 10u
  G1: ground 13,11
  G2: ground 11,7
  G3: ground 5,8
wires:
  - AD.V+ -| 5,3
  - 5,3 -- 11,3
  - AD.W1 -| 6,5
  - 8,5 -- 9,5 -- 11,5
  - AD.1+ -| 9,5
  - 11,5 -| U1.+
  - U1.- -| 13,7
  - U1.out -| 17,7
  - AD.2+ -| 4,2
  - 4,2 -- 18,2 -- 18,7
  - 17,7 -- 18,7
  - AD.GND -| 4,8
  - AD.2- -| 5,8
  - AD.1- -| 6,8
  - 4,8 -- 5,8 -- 6,8
style:
  pitch: 1.2
spice:
  U1: vp=5 vn=0
```

</details>

- R1・R2 (100 kΩ (キロオーム)) が **Vcc/2 のバイアス**、Cin (1 µF (マイクロファラド)) が W1 を交流だけ重ねる
  結合コンデンサ
- Rg (1 kΩ) は Cg (10 µF) で交流だけ GND に落とす。直流の帰還利得は 1 倍
  (Vout の直流 = V+ の直流 = Vcc/2) のまま、**交流の利得だけ 1 + Rf/Rg = 11 倍**
- 1+ が入力 (バイアス点)、2+ が出力。単電源なので 1−・2− は GND のままでよい
  (交流成分だけを見る)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/09-amplifiers/breadboard/02-opamp-gbw-slew-rate.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  U1: dip8 @ e12 r180 LM358
  Cin: capacitor/ceramic a5 a8 1u
  R1: resistor c3 c8 100k
  R2: resistor d8 d12 100k
  Rf: resistor h17 h20 10k
  Rg: resistor i20 i24 1k
  Cg: capacitor/electrolytic g24(+) g27(-) 10uF v=16V
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [W1, V+, GND, 1-, 1+, 2+, 2-]
wires:
  - AD.V+ -- +t7 red
  - AD.GND -- -t9 black
  - AD.W1 -- b5 yellow
  - AD.1+ -- a13 orange
  - AD.1- -- -t10 black
  - AD.2+ -- a17 gray
  - AD.2- -- -t19 black
  - a3 -- +t3 red
  - b8 -- b13 orange
  - a12 -- -t12 black
  - b15 -- b17 gray
  - c14 -- c20 green
  - e17 -- f17 gray
  - e20 -- f20 green
  - j12 -- -b12 black
  - g13 -- g14 green
  - j15 -- +b15 red
  - j27 -- -b27 black
  - +t29 -- +b29 red
  - -t30 -- -b30 black
```

</details>

- LM358 (`U1`) は `r180` で置き、使う 1〜4 番を上ブロックに揃える:
  4=GND (e12)・3=IN1+ (e13)・2=IN1− (e14)・1=OUT1 (e15)。8=VCC (f15) は +b へ
- 使わない 2 回路目は浮かせず**フォロワにして入力を固定する**: 7=OUT2 (f14) と
  6=IN2− (f13) を緑の線で短絡し (`g13 -- g14`)、5=IN2+ (f12) を GND へ落とす
  (`j12 -- -b12`)。浮いたままだと発振や余計な電流の元になる (9-3〜9-5 も同じ)
- 分圧・結合コンデンサ (R1・R2・Cin) は**チップの胴に重ならないよう**左の上ブロックで
  組み、節点 (8 列) を橙の線 (`b8 -- b13`) で 3=IN1+ へ橋渡しする。R2 の GND 側は
  4=GND と同じ 12 列に挿す
- 帰還 (Rf・Rg・Cg) は右の下ブロックで組む。1=OUT1 を `b15 -- b17` と溝越しの
  `e17 -- f17` で 17 列へ、2=IN1− を `c14 -- c20` と `e20 -- f20` で 20 列へ下ろし、
  その間に Rf を挿す。上下のレールは 29・30 列で渡す

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V、Master Enable を入れる |
| Network (GBW 測定) | 掃引 100 Hz〜1 MHz、点数 101、振幅 20 mV、Reference = CH1、DUT = CH2 |
| Wavegen (スルーレート測定) | W1: Square、1 kHz、Amplitude 82 mV (出力 1.8 Vpp 相当)、Offset 0 V。出力の上側は Vcc − 1.5 V = 3.5 V ほどまでしか振れないので (9-3)、バイアス 2.5 V から ±0.9 V に収める |
| Scope (スルーレート測定) | CH2 の立ち上がり時間を Measurements で読む |

方形波の立ち上がりの 1 つを 5 µs/div で拡大した。CH2 がスルーレート (0.3 V/µs) で
傾く出力、CH3 は比べるための「帯域 90.9 kHz だけで決まる出力」(1 次の低域、
τ (タウ) = 1/(2π (π はパイ) × 90.9 kHz) = 1.75 µs)。CH2 と CH3 は同じ 500 mV/div、入力 CH1 は
振幅が 1/11 なので 50 mV/div にしてある。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/09-amplifiers/scope/02-opamp-gbw-slew-rate.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 出力は 1.8 V を 6 µs かけて直線で上る (CH2)。帯域だけなら 3.85 µs (CH3)
time: 5us/div
trigger: ch1 rising 0V at -3div
ch1: {wave: square 1kHz 82mV, range: 50mV/div}
ch2: {wave: "= clip(-0.9V + 0.3V / 1us * t, -0.9V, 0.9V)", range: 500mV/div}
ch3: {wave: ch1 | gain 11 | rc 1.75us, range: 500mV/div}
cursors: [0, 6us]
measure: [vpp, rise]
```

</details>

CH2 の Rise (10〜90 %) は 4.8 µs と出る。1.8 V 全部を振り切る時間 (カーソルの 0〜6 µs) は
6 µs で、見るべき値の表の「実際の立ち上がり時間」はこちらを指す。CH3 の Rise は
0.35/BW の 3.85 µs に当たる。

## 見るべき値

計算値。LM358 の代表値: GBW ≈ 1 MHz、スルーレート SR ≈ 0.3 V/µs (データシート
の代表値)。

| 項目 | 計算値 | 分かること |
| --- | --- | --- |
| 交流利得 Av = 1 + Rf/Rg | 11 倍 (20.8 dB) | 帰還抵抗の比だけで決まる |
| 予想 −3 dB 帯域 = GBW / Av | 90.9 kHz | GBW が一定なら利得を上げるほど帯域が狭くなる |
| 帯域だけで決まる立ち上がり時間 (0.35/BW) | 3.85 µs | スルーレートが無限なら、この時間で 1.8 V 変化するはず |
| 必要な傾き (1.8 V / 3.85 µs) | 0.47 V/µs | **LM358 の SR (0.3 V/µs) を超えている** |
| 実際の立ち上がり時間 (ΔV (Δ はデルタ) / SR = 1.8 V / 0.3 V/µs) | **6 µs** | 帯域予想の 1.6 倍遅い — **スルーレートが効いている** |

**利得 11 倍でも、出力の段差が 1.2 V (= 0.3 V/µs × 3.85 µs) を超えるとスルー律速になる。**
GBW から予想した帯域と実際の立ち上がりが合わないときは、振幅を絞ってスルーレートの
影響を消してから帯域だけを測り直すとよい。

Network で見える利得を計算で描く (GBW 1 MHz の 1 次の極、Cg と Rg の低域も入れた)。

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/09-amplifiers/graph/02-opamp-gbw-slew-rate.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図4 利得 20.8 dB、−3 dB は 90.9 kHz (計算)
x: 周波数 Hz log 100..1M
y: 利得 dB 0..25
lines:
  計算 dB: 20*log10(sqrt((1+10k*1k/(1k^2+(1/(2*pi*x*10u))^2))^2+(10k*(1/(2*pi*x*10u))/(1k^2+(1/(2*pi*x*10u))^2))^2)) - 10*log10(1+(x/90.9k)^2)
notes:
  - level 17.8dB
  - mark 1k
  - mark 90.9k
```

</details>

分かること:

- 1 kHz〜10 kHz の平らな所が 1 + Rf/Rg の 20.8 dB。100 Hz で 0.1 dB ほど低いのは
  Cg (10 µF) の 1/(2πfC) が Rg に足されるため
- 利得が 11 倍だと、GBW 1 MHz のうち帯域に使えるのは 90.9 kHz まで

## LTspice での確かめ

`sim/02-opamp-gbw-slew-rate.cir` (帯域) と `sim/02-opamp-slew-rate.cir` (立ち上がり) で図1 を解いた。
オペアンプは 1 極の簡易モデル (GBW 1 MHz、SR 0.3 V/µs、出力は V+ − 1.5 V と V− + 0.1 V で頭打ち。LM358 の代表値を置いた**仮定**で、実測ではない)。
入力は ±82 mV の方形波 (出力 ±0.9 V、バイアス 2.5 V)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 交流利得 | 11 倍 (20.8 dB) | 20.8 dB (1 kHz 以上で平ら) | 合う |
| −3 dB 帯域 | 90.9 kHz | 90.9 kHz | 合う (GBW 1 MHz ÷ 11 をモデルに置いたとおり) |
| 帯域だけの立ち上がり (10〜90 %) | 3.85 µs | 3.72 µs (SR を 10 V/µs にしたとき) | 合う |
| 立ち上がり (SR 0.3 V/µs) | 4.8 µs (10〜90 %、直線)・6 µs (全振幅) | 5.4 µs (10〜90 %)・7.8 µs (1.65〜3.35 V) | スルーレート律速は確認。直線の 4.8 µs に帯域の丸みが足されて 1 割ほど長い |
| 出力の振れ | ±0.9 V | 1.57〜3.42 V (±0.92 V) | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[Using the Network Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-network-analyzer)。
LM358 の GBW・スルーレートはメーカーのデータシートの代表値。
