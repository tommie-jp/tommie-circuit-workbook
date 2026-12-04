---
book: circuits
chapter: 4
id: 4-3
title: 反転増幅
tier: 50
source: 自作
board: BB
reviewed: 2026-12-05
---

# 4-3 反転増幅

信号を − 入力へ抵抗 (Rin) で入れ、出力から同じ − 入力へ抵抗 (Rf) で帰還をかける。
非反転入力 (+ 入力) は GND に直結。利得は −Rf/Rin で、**符号が反転**する。OP アンプの
基本形の 3 つ目。この題では 1 kHz の正弦波を入れ、出力が 10 倍の大きさで逆向きに出ることを確かめる。

## 回路図

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 反転増幅
parts:
  VP: vsource vp mid 5
  VN: vsource mid vm 5
  G1: ground 2,3
  V1: sine 3,2 3,4 0.1
  G2: ground 3,4
  Rin: resistor 3,2 6,2 10k
  Rf: resistor 6,1 9,1 100k
  U1: opamp 8,3 +down
  G3: ground 7,4
  OUT: port 10,3
points:
  vp: 1,1
  vm: 1,5
  mid: 1,3
wires:
  - mid -- 2,3
  - 6,2 |- U1.-
  - 7,4 |- U1.+
  - 6,2 -- 6,1
  - 9,1 -- 9,3
  - U1.out -- 9,3 -- 10,3
style:
  grid: on
```

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/04-opamps/circuit/03-inverting-amp.svg)

- 左の VP・VN は OP アンプの ±5 V 電源。AD3 の Supplies の V+・V− で作る (4-1 と同じ)
- **+ 入力を GND に直結**したのが反転増幅の印。OP アンプは + 入力 = − 入力になるように出力を
  動かすので、− 入力は GND につながっていないのに 0 V に保たれる。これを**仮想接地**と呼ぶ
- Rin (10 kΩ (キロオーム)) が入力インピーダンス、Rf (100 kΩ) が帰還。
  **利得 = −Rf/Rin = −10 倍**
- − 入力が 0 V なので、Rin には 入力 ÷ Rin の電流が流れる。OP アンプの入力には電流が
  流れ込まないので、この電流はそのまま Rf を通って出力へ抜ける。Rf の両端の電圧は
  電流 × Rf なので、出力 = −入力 × Rf/Rin になる

## 実体配線図

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードに組む
# 上のレールは +5V (赤) と GND (青)。下の青レールは −5V (V−)。下の赤レールは使わない
board: half
parts:
  AD3:
    type: device
    at: top
    label: AD3 (Supplies ±5V・W1)
    pins: [V+, GND, V-, W1]
  SC:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [1+, 2+, 2-, 1-]
  U1: dip8 @ e10 LM358
  Rin: resistor g6 g11 10k
  Rf: resistor i10 i11 100k cap=left
wires:
  - AD3.V+ -- +t1 red
  - AD3.GND -- -t2 black
  - AD3.V- -- -b3 blue
  - AD3.W1 -- a6 yellow
  - SC.1+ -- j6 orange
  - SC.2+ -- j10 green
  - SC.1- -- j15 black
  - SC.2- -- i15 black
  - e6 -- f6 yellow
  - +t10 -- a10 red
  - j13 -- -b13 blue
  - h12 -- h15 black
  - f15 -- e15 black
  - a15 -- -t15 black
notes:
  - text below: 上の赤レール = +5V、上の青レール = GND、下の青レール = −5V (V−)
```

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/04-opamps/breadboard/03-inverting-amp.svg)

- 図2 の AD3 は、Supplies (V+・V−) が図1 の VP・VN、W1 が V1 (信号発生器) に当たる。
  電源のレールの分け方は 4-1 と同じ (下の青レールは −5 V で、GND ではない)
- **IN+ (PIN 3、12 列) は GND に直結。** `h12--h15`、溝をまたぐ線、`a15--(-t15)` の
  3 本の黒い線で上の青レールへつなぐ。分圧は要らない
- **IN− (PIN 2、11 列) に Rin と Rf の両方が集まる。** W1 の信号は 6 列で溝をまたいで下ブロックへ下り、
  Rin (6→11 列) を通ってここへ入る。Rf はここから出力 (PIN 1、10 列) へ戻す
- Scope はブレッドボードの下に別の箱 (AD3 Scope) で描いた。1+ (橙) は入力の 6 列 (`j6`)、2+ (緑) は出力の 10 列 (`j10`) に挿し、
  1− と 2− (黒) は GND につながる 15 列 (`j15`・`i15`) へ挿す
- コンデンサ (直流カット) は無い。信号発生器 (W1) は 0 V を中心に振れるので直結でよい

## 計器の設定

オシロには AD3 の Scope を使う。1 kHz の正弦波の振幅と向き (反転) を見る題で、10 MHz よりずっと低いから。
W1 は 4-2 と同じ 1 kHz・振幅 0.1 V・オフセット 0 V。Scope は CH1 を入力 (6 列)、CH2 を出力 (10 列) にする。

| 設定 | 値 |
| --- | --- |
| Wavegen W1 | Sine、1 kHz、振幅 0.1 V、オフセット 0 V |
| Scope CH1 (入力、6 列) | DC、500 mV/div |
| Scope CH2 (出力、10 列) | DC、500 mV/div |
| Time | 200 µs/div (マイクロ秒) |
| Trigger | CH1、立ち上がり、0 V |

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 入力 (CH1) と出力 (CH2) — 出力は 10 倍で逆向き
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.1V, range: 500mV/div}
ch2: {wave: sine 1kHz 1V phase 180deg, range: 500mV/div}
measure: [vpp, freq, phase]
```

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/04-opamps/scope/03-inverting-amp.svg)

図3 は 2 本とも 500 mV/div。CH1 (入力) は 0.2 Vpp、CH2 (出力) は 2.0 Vpp で、高さは 10 倍。
入力が上がるとき出力は下がり、山と谷が入れ替わる (位相 180°)。

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| U1 | オペアンプ (2 回路入りの片方) | LM358 |
| Rin | 抵抗 (入力) | 10 kΩ |
| Rf | 抵抗 (帰還) | 100 kΩ |
| — | 信号源 | 1 kHz、振幅 0.1 V |
| — | 電源 | ±5 V (AD3 の Supplies。V+ = +5 V、V− = −5 V) |
| — | 計器 | AD3 の W1 (信号源)・Scope 1+/2+ (入力と出力) |

## 見るべき値

測り方は 4-2 と同じ (信号発生器は AD3 の W1、Scope の CH1 を入力の 6 列、CH2 を出力の 10 列。図3)。表の値は計算値。利得 A = −Rf/Rin。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| 出力振幅 | 1.0 V | 0.1 V × 10 |
| 位相 | 入力と 180° ずれる (反転) | 反転増幅の名の由来 |
| 利得 | −10 倍 (20 dB) | −Rf/Rin = −100k/10k |
| 入力インピーダンス | 10 kΩ (Rin そのもの) | 4-2 (非反転、Rb = 100 kΩ) より低い |

**入力インピーダンスが Rin で決まってしまう**のが反転増幅の弱点。
高いインピーダンスが欲しい信号源には 4-2 の非反転を使う。

## LTspice での確かめ

`sim/03-inverting-amp.cir` で図1 を過渡解析で走らせた (1 kHz、0.1 V)。オペアンプは 1 極の簡易モデル
(GBW 1 MHz、SR 0.3 V/µs、出力は V+ − 1.5 V と V− + 0.1 V で頭打ち。LM358 相当の**仮定**で、実測ではない)。

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 出力振幅 | 1.0 V | 1.000 V (2.00 Vpp) | 合う |
| 位相 | 180° ずれる | 反転 (出力のゼロ交差が 1.7 µs 遅れるだけ。1 kHz で位相の遅れは 0.6°) | 合う |
| − 入力 (仮想接地) | 0 V に保たれる | ±1.0 mV | 合う |
| 入力インピーダンス | 10 kΩ | (R<sub>in</sub> そのもの。算術) | 本文のとおり |

## 出典

自作。
参考: [TI LM358 のデータシート](https://www.ti.com/lit/ds/symlink/lm358.pdf)、[Inverting amplifier (Wikipedia)](https://en.wikipedia.org/wiki/Inverting_amplifier)、[Lessons In Electric Circuits Vol. III 第 8 章 (演算増幅器)](https://www.ibiblio.org/kuphaldt/electricCircuits/Semi/SEMI_8.html)
