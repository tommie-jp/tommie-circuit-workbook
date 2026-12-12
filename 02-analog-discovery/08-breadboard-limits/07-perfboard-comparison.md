---
book: analog-discovery
chapter: 8
id: 8-7
title: 同じ回路を perfboard で作って比べる
tier: 100
source: 自作 (計器の操作は Digilent の Using the Network Analyzer)
board: [ BB, PF ]
---

# 8-7 同じ回路を perfboard で作って比べる

8-4 で測った RC ローパス (R = 10 kΩ (キロオーム)、C = 10 pF) を、**そっくり同じ定数で
perfboard に組み直す**。perfboard は穴が 1 つ 1 つ独立していて、長い金属レール
どうしが並走するブレッドボードと違い、列間容量のような寄生が原理的に小さい。
同じ回路・同じ測り方で、基板を変えると寄生の分がどれだけ変わるかを比べる。
出力を読む AD3 の CH2 入力容量 (24 pF) はどちらの基板にも同じだけ乗るので、共通の土台として
先に数に入れる (8-4)。

ブレッドボードの目安 (3 MHz 以下) の根拠を測る章なので、この題はわざと 3 MHz を超えて 10 MHz まで掃引する。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/08-breadboard-limits/circuit/07-perfboard-comparison.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 RC ローパス (基板に依らない共通の回路)
parts:
  AD:
    type: device
    at: 1,1
    turn: mirror
    label: Analog Discovery
    pins: [GND, 1-, 2-, 2+, W1, 1+]
  R1: resistor 3,3 6,3 10k
  C1: capacitor 9,3 12,3 10p
  G1: ground 14,3
wires:
  - AD.W1 -| 3,3
  - AD.1+ -| 3,3
  - AD.1- -| 14,3
  - 6,3 -- 9,3
  - AD.2+ -| 9,3
  - AD.2- -| 14,3
  - 12,3 -- 14,3
  - AD.GND -| 14,3
```

</details>

R = 10 kΩ、C = 10 pF は 8-4 とまったく同じ値。1+ が入力 (W1)、2+ が出力
(R と C の中点)。この回路自体は基板に依らない。

## 実体配線図 (breadboard)

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/08-breadboard-limits/breadboard/07-perfboard-comparison.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery (8-4 と同じ配置)
board: half
parts:
  R1: resistor c5 c10 10k
  C1: capacitor/ceramic c15 c20 10p
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, W1, 1+, 1-, 2+, 2-]
wires:
  - AD.W1 -- a5 yellow [h-10]
  - AD.GND -- -t1 black
  - AD.1+ -- b5 white [h10]
  - e10 -- e15 blue
  - AD.1- -- -t11 black
  - AD.2+ -- a15 gray
  - AD.2- -- -t18 black
  - a20 -- -t20 black
```

</details>

8-4 と全く同じ配置 (R1 が 5〜10 列、C1 が 15〜20 列)。R1 と C1 の中点を渡す
配線 (10 列→15 列) が、そのまま隣の列との寄生容量を持ち込む。

## 実体配線図 (perfboard)

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/08-breadboard-limits/perfboard/07-perfboard-comparison.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board: 16x10
title: 図3 perfboard と Analog Discovery
parts:
  R1: resistor f3 f7 10k
  C1: capacitor/ceramic f8 f11 10p
  AD:
    type: device
    at: -c3
    label: Analog Discovery
    pins: [W1, 1+, 2+, GND, 1-, 2-]
wires:
  - AD.W1 -- a3 yellow
  - a3 -- d3 yellow
  - d3 -- f3 yellow
  - AD.1+ -- a4 white
  - a4 -- d4 white
  - d4 -- d3 white
  - AD.2+ -- a5 gray
  - a5 -- e5 gray
  - e5 -- e7 gray
  - e7 -- f7 gray
  - f7 -- f8 gray
  - AD.GND -- a6 black
  - a6 -- b6 black
  - b6 -- b7 black
  - AD.1- -- a7 black
  - a7 -- b7 black
  - b7 -- b8 black
  - AD.2- -- a8 black
  - a8 -- b8 black
  - b8 -- b11 black
  - b11 -- f11 black
```

</details>

- AD のピンはユニバーサル基板の真上 (3〜8 列) に並べ、それぞれ a 行へまっすぐ降ろす。
  並びは信号 (W1・1+・2+) を左、GND (GND・1−・2−) を右にまとめ、線が交わらないようにした (実物の並びとは違う。ピンの名前で探す)
- R1 (f 行、3〜7 列) と C1 (f 行、8〜11 列) の中点をつなぐ配線は隣の穴へ渡す
  (f7 → f8) だけの最短の 1 本。breadboard のように**長い金属レールと並走する区間が
  無い**ので、隣に寄生が乗る心配がほとんど無い
- GND (1−・2−・AD.GND) は b 行に束ねて、C1 のもう一方のピン (f11) へまとめて配線する。
  このユニバーサル基板は穴どうしが独立しているので、配線を引かない限りどこもつながらない
  (breadboard のような「同じ列は自動でつながる」という前提が無い)

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Network | 掃引 100 kHz〜10 MHz、点数 101、振幅 1 V、Reference = CH1、DUT = CH2 |
| 表示 | S21 の Log Mag と位相 |

10 MHz は AD3 の 2×15 ヘッダ直の帯域 (9 MHz @ −3 dB、5-8) を超えるので、この題は
**BNC アダプタを付けて**測る (Scope 30+ MHz、Wavegen 12 MHz @ −3 dB)。CH1 を基準にした比を
読むので、2 つのチャンネルが同じ帯域を持つ限り、帯域の影響は小さい (目安)。
計器は Analog Discovery 3 の Network (Wavegen と Scope の組。BNC アダプタ付き)。
1 MHz の 1 点を Scope で見るとこうなる。

perfboard 相当 (34.3 pF) の 1 MHz の画面を図4 に示す。
ωRC (ω はオメガ) = 2π (π はパイ) × 1 MHz × 10 kΩ × 34.3 pF = 2.155、利得は 1/√(1 + 2.155²) = 0.421 (−7.52 dB)、位相は −atan(2.155) = −65.1°。
CH1 (W1 の入力) の振幅を 1 V とすると CH2 の振幅は 0.421 V。
breadboard 相当 (36.5 pF) では 0.40 V・−66.4° で、波形は図4 とほとんど見分けがつかない
(0.45 dB の差は表のとおり)。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/08-breadboard-limits/scope/07-perfboard-comparison.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 perfboard の 1 MHz は CH2 が 0.42 V で CH1 より 65.1° 遅れる
time: 500ns/div
trigger: ch1 rising 0V
ch1: {wave: sine 1MHz 1V, range: 500mV/div}
ch2: {wave: sine 1MHz 0.421V phase -65.1deg, range: 500mV/div}
measure: [vpp, phase]
```

</details>

## 見るべき値

計算値。理想 (C = 10 pF のみ) の折れ点は 1.59 MHz (8-4 と同じ)。
どちらのユニバーサル基板にも AD3 の入力容量 24 pF が乗る (共通)。
breadboard 側は 8-4 の実測相当 (10 + 2.5 + 24 = 36.5 pF、折れ点 436 kHz)。
perfboard 側は**列間容量の代わりに隣接パッド間の容量**が乗るが、長い並走区間が
無いぶん一桁小さいと見積もり、0.3 pF (**仮定・目安**) を足した 34.3 pF
(10 + 0.3 + 24、折れ点 464 kHz) とする。

| 周波数 | 理論値 (10 pF のみ) | breadboard 相当 (36.5 pF) | perfboard 相当 (34.3 pF) |
| --- | --- | --- | --- |
| 1 MHz | −1.45 dB、−32.1° | −7.97 dB、−66.4° | −7.52 dB、−65.1° |
| 10 MHz | −16.07 dB、−81.0° | −27.22 dB、−87.5° | −26.68 dB、−87.3° |

2 枚のユニバーサル基板の差は 1 MHz で約 0.45 dB、10 MHz で約 0.5 dB。どちらも理論値 (10 pF のみ) との
差 (6〜11 dB) に比べるとずっと小さい。

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/08-breadboard-limits/graph/07-perfboard-comparison.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図5 入力容量 24 pF が共通の土台で、ユニバーサル基板の差 (36.5 pF と 34.3 pF) はその上の小さい差
x: 周波数 Hz log 100k..10M
y: 利得 dB -30..0
lines:
  理論 10 pF dB: -10*log10(1+(2*pi*x*10k*10p)^2)
  breadboard 36.5 pF dB: -10*log10(1+(2*pi*x*10k*36.5p)^2)
  perfboard 34.3 pF dB: -10*log10(1+(2*pi*x*10k*34.3p)^2)
notes:
  - mark 1M
  - mark 10M
  - level -3dB
```

</details>

**perfboard は breadboard よりユニバーサル基板の寄生が小さい。** ユニバーサル基板の寄生の見積もりは
2.5 pF から 0.3 pF (仮定) へ、約 1/8 に減る。ただし**この回路では計器の入力容量
(24 pF) のほうがずっと大きい**ので、Network の曲線の上ではユニバーサル基板の差は 0.5 dB ほどしか
出ない。ユニバーサル基板の差を大きく見たいときは、入力容量の小さい測り方 (10:1 プローブなど)
に替えるか、8-2 の挿す・抜くの差で寄生だけを取り出す。さらに正確に測るには
8-8 のように同軸コネクタで引き回す必要がある。
perfboard の線どうしの容量を 50 Ω の系で測り、ブレッドボードと並べた題は NanoVNA の冊の 4-16 にある。

## LTspice での確かめ

`sim/04-rc-lowpass-deviation.cir` (8-4 と同じ回路で容量を振る。34.3 pF = perfboard 相当、36.5 pF = breadboard 相当) で解いた (容量は本文の仮定)。

<details><summary>結果の表</summary>

| 容量 | 本文の数字 (1 MHz、10 MHz) | LTspice | 判定 |
| --- | --- | --- | --- |
| 36.5 pF (breadboard 相当) | −7.97 dB、−66.4° / −27.22 dB、−87.5° | −7.965 dB、−66.4° / −27.218 dB、−87.5° | 合う |
| 34.3 pF (perfboard 相当) | −7.52 dB、−65.1° / −26.68 dB、−87.3° | −7.516 dB、−65.1° / −26.679 dB、−87.3° | 合う |
| 折れ点 (34.3 pF) | 464 kHz | 464.0 kHz | 合う |
| 2 枚の差 | 1 MHz で 0.45 dB、10 MHz で 0.5 dB | 0.45 dB、0.54 dB | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[Using the Network Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-network-analyzer)。
