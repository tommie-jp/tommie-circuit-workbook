---
book: analog-discovery
chapter: 4
id: 4-9
title: 555 の出力スペクトル
tier: 100
source: 自作
board: BB
---

# 4-9 555 の出力スペクトル

2-8 で MSO のために組んだ NE555 の非安定発振を、そのまま Spectrum で見る。
NE555 の標準的な非安定接続は**デューティ比が必ず 50% を超える** (Ra + Rb を
充電、Rb だけで放電するため)。4-2 の理想の方形波 (デューティちょうど 50%、
奇数次だけ) と比べて、555 では偶数次がわずかに残ることを確かめる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/04-spectrum/circuit/09-555-spectrum.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 555 の非安定発振
parts:
  U1: ic 6,5 NE555
  VCC: vcc 2,2 5V
  Ra: resistor 2,2 2,3 1k
  Rb: resistor 2,4.5 2,6.5 10k
  Ct: capacitor 4,6.5 4,8.5 68n
  G2: ground 4,8.5
  G1: ground 6,8.5
  Ccv: capacitor 8,7 8,8.5 10n
  G3: ground 8,8.5
  AD:
    type: device
    at: 11,4
    label: Analog Discovery
    pins: [V+, 1+, 1-, GND]
  VCC: vcc 10,2 5V
  G7: ground 10,6
wires:
  - 2,2 -- 6.5,2
  - U1.VCC |- 6,2
  - U1.RESET |- 6.5,2
  - 2,3 -- 2,4.5
  - U1.DISCH -| 2,4.5
  - U1.THRES -| 4,5
  - U1.TRIG -| 4,5.5
  - 4,5 -- 4,6.5
  - 2,6.5 -- 4,6.5
  - U1.GND |- 6,8.5
  - U1.CONT |- 8,7
  - U1.OUT -| 9,5
  - 9,5 |- AD.1+
  - AD.V+ -| 10,2
  - AD.1- -| 10,6
  - AD.GND -| 10,6
style:
  grid: on
```

</details>

2-8 と同じ 555 回路 (Ra 1 kΩ (キロオーム)・Rb 10 kΩ・Ct 68 nF)。4017 の分周は使わず、
CH1 (`1+`) で OUT (3 番) をそのまま Spectrum に送る。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/04-spectrum/breadboard/09-555-spectrum.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードで 555 を組む
board: half
parts:
  U1: dip8 @ e10 NE555
  Ra: resistor b7 b11 1k cap=below:-2,0
  Rb: resistor a11 a12 10k
  Ct: capacitor i9 i6 68n
  Ccv: capacitor d13 d17 10n
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, V+, 1+, 1-]
wires:
  - AD.V+ -- +t8 red
  - AD.GND -- -t3 black
  - +t1 -- +b1 red
  - -t2 -- -b2 black
  - a10 -- +t10 red
  - c12 -- c9 purple
  - d9 -- g9 purple
  - h9 -- h11 purple
  - j6 -- -b6 black
  - +t7 -- a7 red
  - c17 -- -t17 black
  - j10 -- -b10 black
  - j13 -- +b13 red
  - i12 -- i16 yellow
  - AD.1+ -- g16 orange
  - AD.1- -- -t18 black
```

</details>

2-8 の配線から 4017 (U2) を外しただけ。Ra・Rb・Ct が発振の CR 網、Ccv は 5 番
(CV) の定番バイパス。

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V、Master Enable (555 は数 mA で、USB 給電の Supplies の目安 (2 レールで 1 W、5 V で 200 mA)に収まる) |
| Spectrum | Source: Channel 1。Start 0 Hz、Stop 9 kHz。サンプル周波数 20 kHz、FFT 点数 32768。Window: Flat-top。単位: dBm |

出力を 0〜5 V・デューティ 52.4% の理想の方形波として描くと次のようになる。
0 Hz の線は直流分 (平均 2.62 V) である。

![スペクトラムアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/04-spectrum/spectrum/09-555-spectrum.svg)

<details><summary>図の元 (spectrum フェンス)</summary>

```spectrum
# スペクトラムアナライザの画面 (tommie-fence の spectrum フェンス)
title: 図3 デューティが 50% からずれているので偶数次が −2 dBm ほどで残る
device: ad3
sweep: 0-9kHz
samples: 32768
window: flattop
unit: dBm
ref: 33dBm
signal: pulse 1008Hz 2.5V offset 2.5V duty 52.4%
markers: [1008Hz, 2016Hz, 3024Hz, 4032Hz]
```

</details>

同じ出力を時間軸で見ると図4 になる。周期は 1 / 1008 Hz ≈ 992 µs (マイクロ秒)、High の時間は 992 µs × 0.524 ≈ 520 µs、
Low は 472 µs。High のほうがわずかに長く、これが偶数次の源になる。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/04-spectrum/scope/09-555-spectrum.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 555 の出力 — 周期 992 µs、デューティ 52.4 % (High が 520 µs)
time: 200us/div
trigger: ch1 rising 2.5V
ch1: {wave: pulse 1008Hz 2.5V offset 2.5V duty 52.4%, range: 1V/div}
cursors: [10us, 530us]
measure: [freq, avg, vpp]
```

</details>

## 見るべき値

計算値。2-8 と同じく f = 1.44 / ((Ra + 2Rb) × Ct) ≈ **1008 Hz**、
デューティ D = (Ra + Rb) / (Ra + 2Rb) = 11/21 ≈ **52.4%**。出力は理想的に
0〜Vcc (5 V) の方形波とみなす (実際は数百 mV 内側に留まる、目安)。0〜A の
矩形波の n 次高調波の振幅は (2A/nπ (π はパイ))×|sin(nπD)|。

| 次数 n | 周波数 | 振幅 (0-peak) | dBm |
| --- | --- | --- | --- |
| 1 | 1008 Hz | 3.174 V | +20.03 dBm |
| 2 | 2017 Hz | 0.237 V | −2.50 dBm |
| 3 | 3025 Hz | 1.034 V | +10.29 dBm |
| 4 | 4034 Hz | 0.235 V | −2.59 dBm |
| 5 | 5042 Hz | 0.593 V | +5.46 dBm |
| 6 | 6050 Hz | 0.230 V | −2.76 dBm |
| 7 | 7059 Hz | 0.394 V | +1.91 dBm |

参考: DC 平均 = Vcc×D ≈ 2.62 V (Scope の Average で確かめられる、3-1 と同じ考え方)。

分かること:

- **4-2 の理想方形波 (デューティ 50%) は偶数次が 0 だったが、555 はデューティが
  52.4% (50% から 2.4 ポイントずれている) なので、偶数次が完全には消えない。**
  2・4・6 次はどれも 0.23〜0.24 V 程度で、ほぼそろっている
- この「そろい方」には理由がある。偶数次 n の振幅 ≈ (2A/nπ)×sin(nπ(D−0.5)) は、
  n(D−0.5) が小さいうちは sin(x) ≈ x で近似でき、n が約分されて
  **2A(D−0.5) ≈ 0.238 V という n によらない値**になる。デューティが 50% から
  ずれているぶんだけ、偶数次がこの高さで居座り続ける
- 奇数次 (1・3・5・7) は理想の方形波と同じように大きく、次数が上がるほど
  下がっていく。**偶数次の有無で「デューティが正確に 50% かどうか」を
  Spectrum だけから判定できる** (2-2 で Scope のデューティ測定と併せて確認できる)

## LTspice での確かめ (対象外)

NE555 は IC なので、出力を 0〜5 V・デューティ 11 / 21 = 52.4 % の理想の方形波として算術で確かめた。n 次の振幅は (2 A / n π) |sin(n π D)| (Python で再計算)。

<details><summary>結果の表</summary>

| n | 振幅 | dBm | 本文 |
| --- | --- | --- | --- |
| 1 | 3.174 V | +20.03 | 合う |
| 2 | 0.237 V | −2.50 | 合う |
| 3 | 1.034 V | +10.29 | 合う |
| 4 | 0.235 V | −2.59 | 本文の表の −2.60 を −2.59 に直した |
| 5 | 0.593 V | +5.46 | 合う |
| 6 | 0.230 V | −2.76 | 合う |
| 7 | 0.394 V | +1.91 | 合う |

</details>

周波数は f = 1.44 / (21 kΩ × 68 nF) = 1008 Hz (厳密な 1.4427 では 1010 Hz)。DC 平均 5 × 0.524 = 2.62 V。

## 出典

自作。矩形波のフーリエ級数 (振幅 (2A/nπ)|sin(nπD)|) は信号処理の教科書に
載っている標準的な導出。555 の発振の式は 2-8 で使ったものと同じ。

参考: [フーリエ級数 (Wikipedia)](https://ja.wikipedia.org/wiki/フーリエ級数)、[TI NE555 データシート](https://www.ti.com/lit/ds/symlink/ne555.pdf)、[WaveForms Spectrum Analyzer (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-spectrum-analyzer)
