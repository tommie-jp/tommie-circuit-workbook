---
book: analog-discovery
chapter: 1
id: 1-6
title: 画面の構成 — 計器の窓、Run / Stop / Single、Help
tier: 50
source: 自作
board: BB
---

# 1-6 画面の構成 — 計器の窓、Run / Stop / Single、Help

WaveForms の画面そのものに慣れる題。0-3 のループバックを画面に出したまま、
**計器の窓の開き方・並べ方**と、**Run / Stop / Single** の違いを確かめる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/01-waveforms/circuit/06-ui-layout.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 ループバック配線 (0-3 と同じ)
parts:
  W1: sine 1,1 1,3 1
  M1: voltmeter 3,1 3,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1
  - 1,3 -- 3,3
```

</details>

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/01-waveforms/breadboard/06-ui-layout.svg)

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
  - AD.W1 -- a5 yellow [h10, v106]
  - AD.1+ -- b5 orange [h-20, v126]
  - AD.GND -- -t3 black
  - AD.1- -- -t8 black
```

</details>

配線は 0-3 と同じ。W1 と 1+ を 5 列に挿し、GND と 1− を上の − レールにまとめる。

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen (W1) | 正弦波、1 kHz、振幅 1 V |
| Scope (CH1) | DC、Auto トリガ |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/01-waveforms/scope/06-ui-layout.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 Run 中の画面 — 1 kHz・Vpp 2.00 V の正弦波 (Stop を押すとこの波形で止まる)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
measure: [vpp, freq]
```

</details>

図3 は 0-3 と同じ波形を、Run 中に Stop で止めたところ。止めた画面の波形は残り、値はそのまま読める。

## 画面の読み方

- **計器の窓**: メニューバーの各計器名 (Scope / Wavegen / Supplies …) を
  クリックすると窓が開く。窓はドラッグで動かせ、端をつまむと他の窓と
  タブでまとめられる。**Window > Save Layout** で窓の配置だけを保存できる
  (0-4 のワークスペース保存は設定ごと、こちらは配置だけ)
- **Run**: 選んだトリガ条件で繰り返し取り込み続ける (既定)
- **Stop**: 取り込みを止め、直前の波形を画面に残す。値をゆっくり読みたい
  ときに押す
- **Single**: 条件に合った瞬間を **1 回だけ**取り込んで止まる。単発の現象
  (2-18 の突入電流など) を捉えるときに使う
- **Help**: 各計器の窓の右上に `?` があり、押すとその計器の公式マニュアルの
  該当ページが開く

## 見るべき値

| 操作 | 期待する見え方 | 分かること |
| --- | --- | --- |
| Run 中 | 波形が絶えず更新される | 既定の動き |
| Stop を押す | 波形が止まって残る | 更新が止まるだけで、それまでの波形は消えない |
| 再度 Run を押す | また更新が始まる | Stop は一時停止であって、設定は消えない |
| Single を押す | 次にトリガ条件に合った瞬間だけ取り込んで自動的に止まる | Run との違いは「1 回で止まる」こと |

## LTspice での確かめ (対象外)

画面操作 (Run・Stop・Single) の題で、回路は 0-3 のループバック。計算する量が無い。

## 出典

自作。

参考: [Analog Discovery 3 Reference Manual](https://assets.testequity.com/te1/Documents/pdf/digilent/Digilent_Analog-Discovery-3-Reference-Manual_1123.pdf)、[WaveForms Oscilloscope (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope)、[WaveForms Wavegen (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-waveform-generator)
