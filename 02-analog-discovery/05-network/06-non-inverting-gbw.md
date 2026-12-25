---
book: analog-discovery
chapter: 5
id: 5-6
title: オペアンプ非反転増幅の利得と帯域 (GBW)
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 5-6 オペアンプ非反転増幅の利得と帯域 (GBW)

オペアンプの**利得帯域幅積 (GBW)** は「利得 × 帯域幅 ≒ 一定」という関係。
非反転アンプの利得を変えて、帯域 (−3 dB 点) がどう動くかを Network で測る。
LM358 (GBW ≈ 1 MHz、データシート代表値) を使う。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/05-network/circuit/06-non-inverting-gbw.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 非反転増幅
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
  G2: ground 3,3
  U1: opamp 6,2 +up
  Rin: resistor 7,3 7,4 1k
  G3: ground 7,4
  Rf: resistor 7,3 9,3 10k
  M2: voltmeter 10,2 10,4 l=$\mathrm{CH2}$
  G4: ground 10,4
wires:
  - 1,1 -- 3,1
  - 3,1 -- 5,1 |- U1.+
  - U1.- -| 5,3 -- 7,3
  - U1.out -- 9,2 -- 10,2
  - 9,3 -- 9,2
spice:
  U1: vp=5 vn=-5
```

</details>

利得 A<sub>v</sub> = 1 + R<sub>f</sub> / R<sub>in</sub>。図は R<sub>f</sub> = 10 kΩ (キロオーム)
(A<sub>v</sub> = 11) の状態。**R<sub>f</sub> を 100 kΩ に差し替えると A<sub>v</sub> = 101**
になる。W1 の Amplitude は 20 mV に抑える (出力が電源レールに近づかないように)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/05-network/breadboard/06-non-inverting-gbw.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  U1: dip8 @ f8 LM358
  Rin: resistor i9 i4 1k
  Rf: resistor g9 g8 10k
  AD:
    type: device
    at: bottom
    label: Analog Discovery
    pins: [2+, 1+, V-, W1, GND, 1-, 2-, V+]
wires:
  - -b1 -- -t1 black
  - j4 -- -b4 black
  - a9 -- a10 green
  - a11 -- -t11 black
  - +t8 -- a8 red
  - AD.2+ -- j8 blue
  - AD.1+ -- j10 orange
  - AD.V- -- j11 purple
  - i10 -- i12 yellow
  - AD.W1 -- j12 yellow
  - AD.GND -- -b14 black
  - AD.1- -- -b15 black
  - AD.2- -- -b16 black
  - AD.V+ -- +b18 red
  - +b20 -- +t20 red
```

</details>

- U1 (LM358) は 2 回路入り。使うのは 1 回路目 (1 番 OUT・2 番 IN−・3 番 IN+・
  4 番 V−)、5〜8 番は 8 番が V+、5〜7 番が使わない側の回路 (5 番 IN2+・6 番 IN2−・7 番 OUT2)
- **使わない側は 7 番 (OUT2) と 6 番 (IN2−) を短絡し、5 番 (IN2+) を GND に落とす**
  (`a9 -- a10` と `a11 -- -t11`)。フォロワにして入力を固定し、発振や不定動作を防ぐ
- 3 番 (IN1+、上の回路図の +) に W1 と CH1、1 番 (OUT1) に CH2、2 番 (IN1−) に
  R<sub>in</sub>、1 番と 2 番の間に R<sub>f</sub> を渡す。3 番 (10 列) は W1 と CH1 の 2 本を挿すので、
  黄の短い線 (`i10 -- i12`) で 12 列へ延ばして W1 をそちらに挿す
- AD は下の帯に置いた (つなぐ先の多くが下のブロックにあるため)。V+ は下の + レールから
  20 列の赤線で上の + レールへ渡して 8 番 (`a8`) に入れる。GND は下の − レールに落とし、
  1 列目の黒線 (`-b1 -- -t1`) で上の − レールとつなぐ (5 番の GND はこちら)

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V、V− = −5 V。Master Enable を入れる (1-1 と同じ) |
| Wavegen | W1: Amplitude 20 mV |
| Network | Start 1 kHz、Stop 1 MHz、Log、Steps 101、Reference: Channel 1 |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/05-network/scope/06-non-inverting-gbw.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 利得 11 倍 — 1 kHz で CH2 は CH1 の 11 倍 (20 mV → 220 mV)
time: 500us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 20mV, range: 10mV/div}
ch2: {wave: sine 1kHz 220mV, range: 100mV/div}
measure: [vpp]
```

</details>

図3 は帯域より十分低い 1 kHz の画面 (計算値)。CH1 は 10 mV/div、CH2 は 100 mV/div と尺度を 10 倍変えてあるので、
波の高さが同じに見えても CH2 は 11 倍。Vpp は CH1 0.04 V、CH2 0.44 V。R<sub>f</sub> を 100 kΩ にすると CH2 は 2.02 V<sub>p</sub> に増える。

## 見るべき値

計算値。GBW ≈ 1 MHz (LM358 のデータシート代表値) として、
**帯域 (−3 dB) ≈ GBW / A<sub>v</sub>**。

| R<sub>f</sub> | 利得 A<sub>v</sub> | 直流利得 (dB) | 予想帯域 (−3 dB) |
| --- | --- | --- | --- |
| 10 kΩ | 11 | 20.8 dB | 90.9 kHz |
| 100 kΩ | 101 | 40.1 dB | 9.90 kHz |

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/05-network/graph/06-non-inverting-gbw.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図4 利得を 11 倍 → 101 倍にすると、−3 dB 点は 90.9 kHz → 9.90 kHz に下がる
x: 周波数 Hz log 1k..1M
y: 利得 dB 0..60
lines:
  Av = 11 dB: 20*log10(11/sqrt(1+(x*11/1M)^2))
  Av = 101 dB: 20*log10(101/sqrt(1+(x*101/1M)^2))
  開ループ (GBW 1 MHz) dB: 20*log10(1M/x)
notes:
  - mark 9.90k
  - mark 90.9k
```

</details>

分かること (図4):

- 2 本とも、平らな所から落ち始めると開ループの線 (GBW ÷ f) に沿って下がる。
  帯域の端は「平らな利得の線」と「GBW の線」が交わる所
- mark の読み値は 9.90 kHz で Av = 101 の線が 37.1 dB (40.1 − 3)、90.9 kHz で Av = 11 の線が 17.8 dB (20.8 − 3)

分かること:

- **利得を 10 倍にすると帯域はほぼ 1/10 になる。** 90.9 kHz → 9.90 kHz と、
  ほぼきれいに 1/10 (GBW が一定という近似が成り立つ範囲)
- 出力の振幅は A<sub>v</sub> = 101 のとき最大で 20 mV × 101 ≈ 2.02 V<sub>p</sub>。
  スルーレートで必要な dV/dt は 2π (π はパイ) × 9.9 kHz × 2.02 V ≈ 0.126 V/µs (µ はマイクロ) で、
  LM358 のスルーレート (0.3 V/µs 程度) の範囲内 — 波形がなまらずに測れる
- 実測の帯域がこの計算値より低く出たら、GBW がデータシート代表値より低い
  個体か、ブレッドボードの浮遊容量 (第 8 章) が効いている可能性がある

## LTspice での確かめ

`sim/06-non-inverting-gbw.cir` で図1 を解いた。オペアンプは 1 次のモデル (DC 利得 100 dB、GBW = 1 MHz。LM358 の代表値からの仮定で、実測ではない)。R<sub>in</sub> = 1 kΩ、R<sub>f</sub> = 10 kΩ / 100 kΩ。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 直流側の利得 (R<sub>f</sub> 10 kΩ) | 20.8 dB (11 倍) | 20.83 dB (1 kHz) | 合う |
| −3 dB 点 (R<sub>f</sub> 10 kΩ) | 90.9 kHz | 90.9 kHz | 合う |
| 直流側の利得 (R<sub>f</sub> 100 kΩ) | 40.1 dB (101 倍) | 40.03 dB (1 kHz。1 MHz / 1 kHz = 1000 倍のループ利得が有限なぶん 0.06 dB 低い) | 合う |
| −3 dB 点 (R<sub>f</sub> 100 kΩ) | 9.90 kHz | 10.0 kHz (1 kHz の値 40.03 dB から −3 dB の点。閉ループの極は 9.91 kHz) | 合う |
| 100 kΩ で 10 kHz の利得 | 37.1 dB (図4 の mark) | 37.03 dB | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Network の節)。LM358 の GBW はデータシートの代表値。
