# おまけ: 3-7 の歪みをスペクトラムで見る — 基本波と 3 次の高調波

[3-7 ウィーンブリッジ — OP アンプで正弦波](../07-wien-bridge.md) のおまけ。題ではないので、目次と進み具合の表には出ない。

波形の頭の平らさは、時間軸では目で見分けにくい。AD3 の Spectrum (FFT) なら、基本波と高調波を dB で並べて読める。
Spectrum を OUT に当て、周波数を 0〜5 kHz、窓を Flat top (振幅を正しく読める窓)、点数を 32768 にする。
基本波 (約 987 Hz) の山と、その 3 倍 (約 2.96 kHz) の山の高さの差が、歪みの大きさになる。

見えるはずの画面 (3-7 の図3 と同じ SPICE の値 — 基本波 1.628 V・3 次 65.2 mV (ピーク) — から描いた計算値で、実測ではない)。

![スペクトラムアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/03-oscillators/07-wien-bridge-spectrum/spectrum/README.svg)

<details><summary>図の元 (spectrum フェンス)</summary>

```spectrum
# スペクトラムアナライザの画面 (tommie-fence の spectrum フェンス)
title: 図1 基本波と 3 次の高調波 — 3 次は基本波より約 28 dB 低い
device: ad3
sweep: 0-5kHz
samples: 32768
window: flattop
unit: dBm
ref: 23dBm
signal:
  - sine 986.55Hz 1.628V
  - sine 2959.65Hz 65.2mV
markers: [986.55Hz, 2959.65Hz]
```

</details>

- 山の高さは 50 Ω の電力の dBm で出る。基本波は約 +14.2 dBm、3 次は約 −13.7 dBm で、差は約 27.9 dB。65.2 mV ÷ 1.628 V ≈ 4.0 % (THD の目安) と合う
- 偶数次 (2・4 倍) がほとんど出ないのは、D1 と D2 が正負で対称に働くため。偶数次が目立つなら、2 つのダイオードの特性がそろっていない
- 実測の 3 次は D1・D2 の個体差や電源の揺れで動く。ここで見ているのは大きさの目安
