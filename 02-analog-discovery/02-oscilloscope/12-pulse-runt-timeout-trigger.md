---
book: analog-discovery
chapter: 2
id: 2-12
title: "トリガ: パルス幅・ラント・タイムアウト"
tier: 100
source: 自作
board: BB
---

# 2-12 トリガ: パルス幅・ラント・タイムアウト

2-1 のエッジ・レベル・ホールドオフは「毎回同じ形の波形」を止めて見せるための
トリガだった。ここで扱う 3 つは逆に、**普段と違う 1 回だけを捕まえる**ための
トリガ。2-1 と同じ 2 kHz の方形波に、押している間だけ線を GND へ落とす
ボタンを添え、わざと作った異常を Single トリガで捕まえる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/02-oscilloscope/circuit/12-pulse-runt-timeout-trigger.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 方形波にボタンで異常を作り込む
parts:
  W1: square 1,1 1,3 1.65
  R1: resistor 1,1 4,1 1k
  M1: voltmeter 5,1 5,3 l=$\mathrm{CH1}$
  SW1: button 5,1 7,1
  R2: resistor 7,1 9,1 330
  G1: ground 1,3
wires:
  - 4,1 -- 5,1
  - 1,3 -- 5,3
  - 9,1 |- 5,3
```

</details>

W1（2 kHz、0〜3.3 V の方形波）→ R1（1 kΩ (キロオーム)、直列）→ CH1 の節点。SW1（ボタン）と
R2（330 Ω）は CH1 の節点から GND への「わざと作る短絡経路」。普段は開いていて
波形に影響しない (CH1 の入力は 1 MΩ なので R1 の電圧降下はほぼ 0)。押すと
R1 と R2 の分圧で節点が 3.3 V × 330 / (1 k + 330) ≈ 0.82 V まで下がる。
R1 は Wavegen の出力電流を AD3 の歪みなく出せる上限（30 mA）より十分小さく抑える制限抵抗も兼ねる
（押している間 3.3 V ÷ 1.33 kΩ ≈ 2.5 mA）。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/02-oscilloscope/breadboard/12-pulse-runt-timeout-trigger.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードで方形波とボタンを組む
board: half
parts:
  R1: resistor c5 c10 1k
  SW1: button @ e15
  R2: resistor i15 i20 330
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [W1, 1+, 1-, GND]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- a10 orange
  - b10 -- b15 purple
  - AD.1- -- -t18 black
  - AD.GND -- -t20 black
  - j20 -- -b20 black
  - -t25 -- -b25 black
```

</details>

W1 は 5 列から R1 を通って 10 列へ。CH1 (1+) は R1 の後ろの 10 列で測る。
SW1（`@ e15`、溝をまたぐタクトスイッチ）の上側（e15 の 15 列）が信号線、下側
（f15 の 15 列。R2 の左端 i15）が R2 を通って下の − レール（j20）へ。下の − レールは
25 列のジャンパで上の − レールに渡し、AD.GND（と `1-`）につなぐ。ボタンを押すと 10 列（CH1 の節点）が
330 Ω 経由で GND に引かれる。

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen (W1) | 方形波、2 kHz、振幅 1.65 V、オフセット 1.65 V（周期 500 µs (マイクロ秒)、High/Low 各 250 µs） |
| Scope (CH1) | DC、Range 0〜3.3 V、トリガモード **Single** |

Runt トリガで Single にし、High の途中でボタンを押したときに捕まる画面。
押している半周期だけ山が 0.82 V で止まる。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/02-oscilloscope/scope/12-pulse-runt-timeout-trigger.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 Runt で捕まえた 1 回 — 山が 0.5 V を越え 3.0 V に届かず 0.82 V で戻る
time: 200us/div
trigger: ch1 rising 500mV
ch1: {wave: "= clip(1kV * sin(2 * pi * 2kHz * t), 0V, 3.3V) * (1 - 0.752 * (step(t) - step(t - 250us)))", range: 500mV/div, position: -3div}
measure: [vmax]
notes:
  - band 0 250us: ボタンを押した半周期
  - text 125us 0.82V: 0.82 V
```

</details>

## 見るべき値

正常な波形は周期 500 µs、High 250 µs・Low 250 µs で変わらない。3 つのトリガは
どれも「この決まった形から外れた瞬間」だけを捕まえるよう設定する。

| トリガ | 条件の例 | 通常運転（ボタンを押さない） | ボタンを押すと |
| --- | --- | --- | --- |
| **Pulse Width**（パルス幅） | 正のパルス幅 < 200 µs でトリガ | 250 µs は 200 µs を下回らないのでトリガしない | High の途中で押すと、その分だけ Low への遷移が早まり 200 µs 未満のパルスができ、その 1 回だけ捕まる |
| **Runt**（ラント） | 下側しきい値 0.5 V は超えるが上側しきい値 3.0 V は超えずに戻る | 通常の振幅は 0〜3.3 V で毎回 3.0 V を超えるのでトリガしない | 押している間は山が約 0.82 V までしか上がらず (0.5 V は超え 3.0 V に届かない)、その半端な山を捕まえる |
| **Timeout**（タイムアウト） | 1 ms（周期 500 µs の 2 倍）の間エッジが来なければトリガ | 250 µs ごとにエッジが来るのでトリガしない | ボタンを押し続けると山が約 0.82 V に抑えられ、トリガレベル (1.65 V) をまたぐエッジが無くなるので、1 ms 経った瞬間に「エッジが来ない」でトリガする |

**Single モードにしてボタンを 1 回押すと、その 1 回だけを捕えて止まる**——これが
3 つの新しいトリガに共通する使い方。押さずに待っても画面は更新され続けるだけで、
何も捕まらない。

## LTspice での確かめ (対象外)

トリガ条件の題で、回路は分圧だけ。算術で確かめた。ボタンを押すと節点は 3.3 V × 330 / (1000 + 330) = 0.819 V (0.82 V)、電流は 3.3 V / 1.33 kΩ = 2.48 mA。図3 の波形式の係数 (1 − 0.752) × 3.3 V = 0.818 V とも合う。

## 出典

自作。

参考: [WaveForms Oscilloscope (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope)、[トリガ (Wikipedia)](https://ja.wikipedia.org/wiki/トリガ)
