---
book: analog-discovery
chapter: 1
id: 1-2
title: 1 kHz の正弦波を出してオシロで見る (最初の 1 本)
tier: 50
source: 自作 (公式は Digilent Using the Oscilloscope ガイド)
board: BB
---

# 1-2 1 kHz の正弦波を出してオシロで見る (最初の 1 本)

Wavegen (波形発生器) で正弦波を作り、ブレッドボードに実際に組んだ負荷に流して
Scope (オシロスコープ) で見る。0-3 のループバックとの違いは、**間に本物の
部品 (抵抗) を挟む**こと。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/01-waveforms/circuit/02-first-sine.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 正弦波を作って測る
parts:
  W1: sine 1,1 1,3 1
  R1: resistor 3,1 3,3 1k
  M1: voltmeter 5,1 5,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 1,3 -- 3,3 -- 5,3
```

</details>

W1 (Wavegen の `W1`) に負荷 R1 (1 kΩ (キロオーム)) をつなぎ、CH1 で R1 の両端 (= W1 の
出力そのもの) を読む。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/01-waveforms/breadboard/02-first-sine.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードで正弦波を測る
board: half
parts:
  R1: resistor c5 c10 1k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [1+, W1, 1-, GND]
wires:
  - AD.W1 -- b5 yellow
  - AD.GND -- b10 black
  - AD.1+ -- a5 orange
  - AD.1- -- a10 black
```

</details>

- R1 は W1 と GND の間の負荷。5 列が W1 側、10 列が GND 側
- CH1 (`1+` / `1-`) は R1 の両端に、5 列・10 列の別の穴から挿す
  (同じ列は中でつながっているので、R1 のピンと同じ穴を使わなくてよい)

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen (W1) | 正弦波、1 kHz、振幅 1 V (2 Vpp)、オフセット 0 V |
| Scope (CH1) | DC、Range ±2 V 程度、Auto トリガ、Time/div 0.2 ms 程度 (画面に 2 周期) |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/01-waveforms/scope/02-first-sine.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 R1 の両端 — Vpp 2.00 V、カーソルの間が 1 周期 1.00 ms
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
cursors: [0, 1ms]
measure: [vpp, freq]
```

</details>

## 見るべき値

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| CH1 の Vpp | 2.00 V (計算値。振幅 1 V の 2 倍) | 負荷 1 kΩ をつないでも振幅は変わらない (Wavegen の出力インピーダンスは 1 kΩ に対して十分小さい) |
| CH1 の周波数 | 1.000 kHz | Time/div を変えても表示が伸び縮みするだけで値は変わらない |
| 1 周期の時間 | 1.00 ms (= 1 / 1 kHz) | カーソルや自動計測 (2-2) で読める |

## LTspice での確かめ (対象外)

理想の発生器 (出力抵抗 0 Ω) と抵抗 1 kΩ だけで、SPICE で見る回路が無い。W1 の出力インピーダンスは 1 kΩ に対して十分小さい (3-5)ので、振幅 1 V は負荷をつないでも変わらず Vpp 2.00 V、周期 1 / 1 kHz = 1.00 ms。本文の値と合う。

## 出典

自作。計器の名前と操作は Digilent の
[Using the Oscilloscope](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope)。
