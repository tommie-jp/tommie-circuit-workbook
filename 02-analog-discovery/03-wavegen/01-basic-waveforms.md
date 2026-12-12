---
book: analog-discovery
chapter: 3
id: 3-1
title: 正弦・方形・三角・ノコギリ・DC と振幅・オフセット
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 3-1 正弦・方形・三角・ノコギリ・DC と振幅・オフセット

**Wavegen** (波形発生器) の W1 から基本の 5 つの波形 — Sine・Square・Triangle・
Ramp Up (ノコギリ) ・DC — を順に出し、Scope で読む。**Amplitude はオフセットからの
片振幅 (0-peak)** で、Vpp (画面で読む値) とは違う。ここを取り違えると、あとの章の
FFT やネットワークアナライザで振幅が計算と合わなくなる。

## 回路図

W1 を 1+ に直結するだけの**ループバック**。ブレッドボードに部品は載せない (配線は図2)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/03-wavegen/circuit/01-basic-waveforms.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 ループバック (W1 を 1+ に直結)
parts:
  V1: sine 1,1 1,3 l=$\mathrm{W1}$
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1
  - 1,3 -- 3,3
```

</details>

- V1 は波形の種類を切り替える W1 の代わり (図では正弦の記号を使うが、実際は
  Sine / Square / Triangle / Ramp Up / DC を Wavegen の画面で選ぶ)
- 1− は GND に、W1 の GND (黒) も同じ GND に落とす。**GND を共通にしないと
  読みが浮く** (0-1 の話)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/03-wavegen/breadboard/01-basic-waveforms.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery 3 (W1 を 1+ に直結)
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, W1, 1+, 1-]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange [v126]
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
```

</details>

W1 と 1+ は 5 列に挿すだけで、列の内側でつながる。GND と 1− は上の − レールにまとめる。部品は無い。

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Frequency 1 kHz、**Amplitude 2 V**、**Offset 0.5 V**。Function を Sine → Square → Triangle → Ramp Up → DC の順に切り替える |
| Scope | CH1: DC 結合、Range 1 V/div。Measure に Maximum・Minimum・Average・RMS を出す |

**Amplitude 2 V** は「オフセットから ±2 V」という意味。Offset 0.5 V と合わせると、
波形はどれも **+2.5 V から −1.5 V の間**を振れる (Vpp = 2 × Amplitude = 4 V)。
DC だけは Amplitude が効かず、Offset の値がそのまま出力になる。

Sine と Ramp Up を同じ設定で読むと、形は違っても最大・最小・平均は同じ所に出る。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/03-wavegen/scope/01-basic-waveforms-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 Sine は +2.5 V と −1.5 V の間を振れ、平均は Offset の 0.5 V
time: 200us/div
trigger: ch1 rising 0.5V
ch1: {wave: sine 1kHz 2V offset 0.5V, range: 1V/div}
measure: [vmax, vmin, vpp, avg]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/03-wavegen/scope/01-basic-waveforms-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 Ramp Up でも最大・最小・平均は Sine と同じ
time: 200us/div
trigger: ch1 rising 0.5V
ch1: {wave: sawtooth 1kHz 2V offset 0.5V, range: 1V/div}
measure: [vmax, vmin, vpp, avg]
```

</details>

## 見るべき値

計算値。RMS の列は交流成分だけ (Average を引いた分) の実効値。

| 波形 | 最大値 | 最小値 | Vpp | 平均 (Average) | RMS (交流分) |
| --- | --- | --- | --- | --- | --- |
| Sine | 2.5 V | −1.5 V | 4.0 V | 0.5 V | 1.414 V (= 2/√2) |
| Square (50%) | 2.5 V | −1.5 V | 4.0 V | 0.5 V | 2.000 V (= 2) |
| Triangle | 2.5 V | −1.5 V | 4.0 V | 0.5 V | 1.155 V (= 2/√3) |
| Ramp Up (ノコギリ) | 2.5 V | −1.5 V | 4.0 V | 0.5 V | 1.155 V (= 2/√3) |
| DC | 0.5 V | 0.5 V | 0 V | 0.5 V | 0 V |

分かること:

- **最大値・最小値・Vpp はどの波形でも同じ** (Amplitude と Offset だけで決まる)。
  違うのは波形の**形**で、RMS (実効値、電力に効く量) が変わる
- RMS は Square が最大 (いつも振れ切っているため)、Sine が次で、Triangle と Ramp Up が最小。
  Triangle と Ramp Up は同じ RMS になる (どちらも直線で振れ、各電圧に居る時間の割合が同じため)
- Average は**どの波形でも Offset に一致する**。どの波形も Offset の上と下で面積が等しいので、
  直流成分は Offset だけで決まる

## LTspice での確かめ (対象外)

波形の統計量の算術で確かめた。振幅 2 V・オフセット 0.5 V で最大 2.5 V、最小 −1.5 V、Vpp 4.0 V、平均 0.5 V。交流分の RMS は正弦波 2 / √2 = 1.414 V、方形波 2 V、三角波・ノコギリ 2 / √3 = 1.155 V。本文の表と合う。

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen の節)。
