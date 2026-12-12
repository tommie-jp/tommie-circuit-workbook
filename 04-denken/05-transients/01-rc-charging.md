---
book: denken
chapter: 5
id: 5-1
title: RC の充電 — 時定数 τ = CR で 63 %
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 5-1 RC の充電 — 時定数 τ = CR で 63 %

AD の波形発生器 (Wavegen) で方形波を作り、抵抗とコンデンサの直列回路 (RC 回路)
に加える。コンデンサの電圧は電源の電圧へ一気には届かず、**時定数 τ (タウ) = CR** で
決まる速さで近づく。1 τ 経った時点でちょうど 63 % まで来ていることを確かめる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| τ = CR | 時定数。電圧が最終値の 63.2 % に達するまでの時間 |
| v(t) = V(1 − e^(−t/τ)) | コンデンサの電圧 (0 から充電を始めたとき) |
| v(τ) = 0.632 V、v(2τ) = 0.865 V、v(3τ) = 0.950 V、v(5τ) = 0.993 V | τ の倍数ごとの到達率 |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/05-transients/circuit/01-rc-charging.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 RC 直列の充電回路
parts:
  V1: square 1,1 1,3 1 l=$\mathrm{W1}$
  R1: resistor 1,1 5,1 10k
  C1: capacitor 5,1 5,3 100n
  G1: ground 1,3
wires:
  - 1,3 -- 5,3
notes:
  - text 1,1 blue: 入力
  - text 5,1 blue: 出力 (Vc)
style:
  standard: jis
  grid: on
```

</details>

- R1 (10 kΩ (キロオーム)) と C1 (100 nF) で τ = CR = 1.0 ms
- 入力は AD の Wavegen (W1) の方形波。0 V と 2 V を行き来する
  (Amplitude 1 V、Offset 1 V)
- 出力 (Vc、C1 の両端) を見ると、方形波の**角が取れた**波形になる

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/05-transients/breadboard/01-rc-charging.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  R1: resistor c5 c10 10k
  C1: capacitor/ceramic c15 c20 100n
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, 1+, W1, 1-, 2-, 2+]
wires:
  - AD.GND -- -t2 black
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 orange
  - AD.1- -- -t9 black
  - b10 -- b15 green
  - AD.2+ -- a15 green
  - AD.2- -- -t13 black
  - a20 -- -t20 black
```

</details>

- 5〜10 列が R1、15〜20 列が C1。10 列と 15 列をつなぐ緑の線の所が出力の節点
- CH1 (1+) は入力 (Wavegen の直後)、CH2 (2+) は出力 (C1 の両端) に挿す

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Square、100 Hz、Amplitude 1 V、Offset 1 V (0 V〜2 V の方形波) |
| Scope | CH1 = 入力、CH2 = 出力。Time base は 1 ms/div 前後、Trigger は CH1 の立ち上がり |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/05-transients/scope/01-rc-charging.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 立ち上がりから 1τ (1 ms) で出力 (CH2) は 63 % に届く
time: 1ms/div
trigger: ch1 rising 1V
ch1: {wave: square 100Hz 1V offset 1V, range: 500mV/div, position: -3div}
ch2: {wave: ch1 | rc 1ms, range: 500mV/div, position: -3div}
cursors: [0, 1ms]
measure: [vmax, rise]
```

</details>

### オシロスコープと信号発生器

1− と 2− は GND のレールなので、測り方は GND 基準のままでよい
([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)・
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。

| AD | 汎用の計器 |
| --- | --- |
| W1 | FG の OUT。Square、100 Hz、**2 Vpp、Offset 1 V** (AD の Amplitude 1 V は山の高さ。FG の多くは Vpp で決める)、出力は High-Z。High 2 V・Low 0 V で決められる機種はそれでよい |
| 1+ | CH1 の先端を 5 列 (入力)、グランドクリップを GND のレール |
| 2+ | CH2 の先端を 15 列 (C1 の上の端)、グランドクリップを GND のレール |

FG の 50 Ω は R1 に直列に足される。τ = 100 nF × 10.05 kΩ = 1.005 ms (計算値) で、
0.5 % の違いは部品の誤差に隠れる。見るべき値はそのまま使える。

## 見るべき値

計算値。τ = CR = 10 kΩ × 100 nF = 1.0 ms。方形波の半周期 5 ms は 5τ ぶんあるので、
毎回ほぼ 0 V (または 2 V) まで戻ってから次の充電が始まる。

| 時間 (立ち上がりから) | 出力の電圧 | 最終値 (2 V) に対する割合 |
| --- | --- | --- |
| 0 (t = 0) | 0 V | 0 % |
| 1 τ (1.0 ms) | 1.26 V | 63.2 % |
| 2 τ (2.0 ms) | 1.73 V | 86.5 % |
| 3 τ (3.0 ms) | 1.90 V | 95.0 % |
| 5 τ (5.0 ms) | 1.99 V | 99.3 % |

分かること:

- **τ 後の到達率はいつも 63.2 %** で、R や C の値によらない。R を 2 倍にすると
  τ も 2 倍になり、波形が横に間延びするだけで形は変わらない
- 5 τ でほぼ 100 % (99.3 %) に届く。**「5 τ でほぼ終わる」という目安**は
  タイマー回路や電源のリップルの計算でもよく使う

## LTspice での確かめ

`sim/01-rc-charging.cir` で 0 → 2 V の段を R1 = 10 kΩ、C1 = 100 nF に加えて過渡解析を行った (理想の計器)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 1 τ | 1.26 V | 1.264 V | 合う |
| 2 τ | 1.73 V | 1.729 V | 合う |
| 3 τ | 1.90 V | 1.900 V | 合う |
| 5 τ | 1.99 V | 1.987 V | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen・Scope の節)。
