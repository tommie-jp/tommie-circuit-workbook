---
book: analog-discovery
chapter: 1
id: 1-9
title: データロガーで温度 (LM35) を 10 分
tier: 100
source: 自作
board: BB
---

# 1-9 データロガーで温度 (LM35) を 10 分

1-3 は固定の抵抗分圧を 1 分記録し、「時間が経っても値が変わらない」ことを
確かめた。ここでは温度センサー **LM35** を使い、10 分という長い時間で
実際に変化しうる値を記録する。LM35 は 1 °C あたり 10 mV を出す、電源 1 系統
だけで動く 3 ピンの IC。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/01-waveforms/circuit/09-logger-lm35.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 LM35 の出力を電圧計で読む
parts:
  VCC: vcc 2,1 5V
  U1:
    type: ic3
    model: LM35
    at: 4,3
    label: LM35
    pins: [VS, VOUT, GND]
  G1: ground 7,3
  M1: voltmeter 4,5 7,5 l=$\mathrm{CH1}$
wires:
  - 2,1 |- U1.VS
  - U1.GND -| 7,3
  - U1.VOUT -- 4,5
  - 7,3 -- 7,5
```

</details>

`+Vs` を V+（5 V）、`GND` を GND につなぎ、`Vout` を CH1 で読む。LM35 は出力に
負荷をほとんど流さない（オシロの 1 MΩ (メガオーム) に対して LM35 の出力インピーダンスは
十分低い）ので、分圧のような負荷計算は要らない。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/01-waveforms/breadboard/09-logger-lm35.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードで LM35 を記録する
board: half
parts:
  U1: ic3 e5(+Vs) e6(Vout) e7(GND) LM35
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, 1+, GND, 1-]
wires:
  - AD.V+ -- a5 red
  - AD.1+ -- a6 orange
  - AD.GND -- a7 black
  - AD.1- -- b7 black
```

</details>

LM35 は TO-92（`ic3` の既定の姿）で、5〜7 列の `e` 行（上半分のブロック）にピンを
置く。`+Vs`（5 列）を V+ へ、`GND`（7 列）を GND へ、`Vout`（6 列）を CH1 の
`1+` へつなぐ。**5〜7 列は上半分（`a`〜`e` 行）と下半分（`f`〜`j` 行）が別の
ノードなので**、AD3 からの配線も `a`〜`e` 側の穴（`a5` `a6` `a7`）
へ挿す。`1-` は GND と同じ 7 列の別の穴（`b7`）から取る。

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V、Master Enable |
| Voltmeter | CH1、DC |
| Data Logger | 記録元 CH1、間隔 1 s、長さ 600 s（600 点。1-3 の 10 倍の長さ） |

この題はオシロの波形の図を付けない — 見るのは温度でゆっくり変わる直流の電圧で、時間軸の波形ではなく、Data Logger のグラフ (図3) で追うため。

## 見るべき値

室温を 25 °C と仮定すると、LM35 の出力は **10 mV/°C × 25 °C = 250 mV（計算値・仮定）**。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| Voltmeter（CH1）の 1 回の読み | 0.25 V 前後（仮定した室温による目安） | LM35 の出力は電源電圧に関係なく摂氏の温度に比例する（分圧と違い基準電圧を選ばなくてよい） |
| Data Logger の 600 点（10 分間） | ほぼ横ばい。室温がわずかに動けば 1 °C あたり 10 mV だけ緩やかに上下する | 1-3 の固定抵抗（完全に横ばい）と違い、**LM35 は本当に環境（温度）を映す**。エアコンの吹き出しや直射日光に近づけると、その分だけ数分かけて値が動くのが見える |
| グラフの横軸 | 0〜600 s | 1-3 より 1 桁長い時間で、ゆっくりした変化を追える |

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/01-waveforms/graph/09-logger-lm35.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図3 LM35 の出力は 10 mV/°C — 25 °C で 250 mV、体温 36 °C で 360 mV
x: 温度 °C 0..50
y: LM35 の出力 mV 0..500
lines:
  10 mV/°C mV: 10*x
notes:
  - mark 25
  - mark 36
```

</details>

指で LM35 の胴体を軽く挟むと体温（約 36 °C）に近づき、Vout は 0.36 V 付近まで
数十秒かけて上がる。放すとまた室温へ戻っていく様子も記録できる。

## LTspice での確かめ (対象外)

LM35 は IC (出力 10 mV/°C) で、内部のモデルを持たないので SPICE の対象外。算術では、25 °C で 10 mV/°C × 25 °C = 250 mV、体温 36 °C で 360 mV。本文の値と合う。

## 出典

自作。

参考: [TI LM35 データシート](https://www.ti.com/lit/ds/symlink/lm35.pdf)、[WaveForms Logger (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-data-logger)
