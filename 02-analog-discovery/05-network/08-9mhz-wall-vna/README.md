# おまけ: 5-8 の壁の外を VNA で測る — 28.4 MHz の 7 次ローパス

[5-8 9 MHz の壁 — スルーで NA 自身の特性を取る](../08-9mhz-wall.md) のおまけ。題ではないので、目次と進み具合の表には出ない。

AD の Network で 9 MHz より上のフィルタを測ると、DUT の特性に AD 自身の壁が重なって、本当の遮断周波数が分からない。
遮断周波数が 10 MHz を超えるフィルタは、LiteVNA64 (50 kHz〜6.3 GHz) の S21 で測る。AD の 2×15 ヘッダに頼らず、
SMA の治具で DUT を CH0 と CH1 の間に挿し、校正してから掃引する。校正でケーブルと治具の分が消えるので、壁は現れない。

例として、遮断周波数 28.4 MHz の 7 次ローパス (03-nanovna/06-filters/01-lc-lowpass.md の 6-1) を見る。
AD では 9 MHz の壁が先に効いて、この −3 dB 点 (28.4 MHz) は読めない。VNA なら −3 dB 点と阻止域まで見える。
見えるはずの画面 (理想のモデルで、実測ではない)。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/05-network/08-9mhz-wall-vna/vna/README.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: litevna64
sweep: 1M-100M 201
title: 図1 28.4 MHz の 7 次ローパス — AD の壁 (9 MHz) の先の −3 dB 点と阻止域
dut:
  - shunt C 47p
  - series L 330n
  - shunt C 200p
  - series L 560n
  - shunt C 200p
  - series L 330n
  - shunt C 47p
traces:
  - S21 logmag
markers:
  - 9M
  - 28.4M
  - 100M
```

</details>

図の読み値は、9 MHz で 0.00 dB (壁のない値)、28.4 MHz で −3.0 dB、100 MHz で −74 dB。

## LTspice での確かめ

7 次ローパス (28.4 MHz) は題の `sim/08-9mhz-wall.cir` で 50 Ω (オーム) の系の S21 (= 2 V(out) / V(src)) を読んだ (理想の L・C)。

| 周波数 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 9 MHz | 0.00 dB | −0.00 dB (S21) | 合う |
| 28.4 MHz | −3.0 dB | −2.99 dB | 合う |
| 100 MHz | −74 dB | −74.4 dB | 合う |
| −3 dB 点 | 28.4 MHz | 28.42 MHz | 合う |
