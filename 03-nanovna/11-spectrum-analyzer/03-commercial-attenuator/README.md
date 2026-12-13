# おまけ: 11-3 で市販のアッテネータを使う — SMA の固定アッテネータ

[11-3 ノイズフロアとアッテネータ — 小さい信号をどこまで見られるか](../03-noise-floor-attenuator.md) のおまけ。題ではないので、目次と進み具合の表には出ない。

自作のパッドの代わりに、**SMA の固定アッテネータ** (50 Ω、10 / 20 / 30 dB など) を
使ってもよい。中は同じ T 型 (か π (パイ) 型) の抵抗で、筒の両端が SMA になっている。

<img src="03-attenuators.jpg" width="320" alt="市販の同軸アッテネータ 2 つ。左は放熱のひだの付いた大きな筒、右は両端が SMA の細い金属の筒">

写真1 市販のアッテネータの例。右の細い筒がこの題で使う形で、筒に DC〜18 GHz と
書いてある。左は放熱のひだを付けて大きな電力に耐えるようにした品 (送信機の出力を
直に受けるときなどに使う。この題では要らない)。
写真: Gadi Vishne, [Attenuators.jpg](https://commons.wikimedia.org/wiki/File:Attenuators.jpg)
(Wikimedia Commons), [CC BY 2.5](https://creativecommons.org/licenses/by/2.5/)。手を加えずに載せた。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/11-spectrum-analyzer/03-commercial-attenuator/circuit/README.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 市販の 30 dB アッテネータ (SMA) を tinySA の入力に付ける
parts:
  X1:
    type: device
    at: 1,2
    label: Analog Discovery
    pins: [W1, GND]
    turn: mirror
  R1: resistor 5,2 7,2 1k
  P1: resistor 8,2 10,2 47
  P2: resistor 10,2 10,4 3.3
  P3: resistor 10,2 12,2 47
  X2:
    type: device
    at: 14,2
    label: tinySA
    pins: [RF, GND]
  GA: ground 4,4
  GP: ground 10,4
  GM: ground 13,4
wires:
  - X1.W1 -| 5,2
  - 7,2 -- 8,2
  - 12,2 -| X2.RF
  - X1.GND -| 4,4
  - X2.GND -| 13,4
notes:
  - box 8,1 12,5
```

</details>

破線の枠の中が、市販のアッテネータの筒の中にあたる。

- **tinySA の入力に直にねじ込む**。ケーブルの先で壊れる心配が減り、入力の上限
  (絶対最大 +6 dBm、11-1) を超える信号をつないでしまっても、筒のぶん下がってから入る
- 信号源の側は、R1 の先に SMA とワニ口のケーブルをつなぐ。R1 (1 kΩ) は残す —
  アッテネータの入力も 50 Ω なので、Analog Discovery の W1 から直に 50 Ω に振ると
  電流が 20 mA (1 V ÷ 50 Ω) になり、Wavegen の保証 (10 mA) を超える
- 10 dB と 20 dB を**重ねて 30 dB** にもできる (dB は足し算)
- 自作のパッドとの違い:

| | 自作のパッド (11-3 の図1・図2) | 市販のアッテネータ |
| --- | --- | --- |
| 周波数の上限 | 1 MHz なら十分。100 MHz を超えると部品のピンと浮遊容量で狂う | DC から GHz 帯まで平らな品が多い (仕様書で確かめる) |
| 減衰量の確かさ | E24 に丸めたぶん 30 dB からずれる (計算値で 29.7 dB、約 0.3 dB 小さい) と、抵抗の誤差 | 仕様書の値 (±0.5〜1 dB ほどの品が多い。**目安、自分の品の仕様書を見る**) |
| 耐える電力 | 1/4 W の抵抗。P1 で決まる | 1〜2 W の品が多い (+30〜+33 dBm) |
| 手軽さ | 部品を挿すだけ | 買って付けるだけ。**何度も使う計器の入力の保護に向く** |

- 見えるはずの値は自作と同じで、約 **−46.4 dBm** (計算値)。自作と市販を付け替えて、
  読みが 1 dB 以内で合えば、自作のパッドも 1 MHz では十分に使えると分かる
- 基板に SMA を付けて自作のアッテネータを作るなら 3-5 (10 dB)。同じ作り方で 30 dB も作れる
- 注意: 50 Ω の系で使う。定格の電力を超えない。抵抗の型は DC も通すので、
  直流を止めたいときは DC ブロックを別に足す

## 出典

写真1 は Wikimedia Commons から借りた (作者・ライセンスは写真の下に書いた)。
