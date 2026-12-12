---
book: denken
chapter: 5
id: 5-8
title: 充電したコンデンサ同士をつなぐ — エネルギーの半分が消える
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 5-8 充電したコンデンサ同士をつなぐ — エネルギーの半分が消える

5 V に充電したコンデンサ C1 を、空の同じ容量のコンデンサ C2 に抵抗を通してつなぐ。
電荷は保存されるので、2 つの電圧は 5 V の半分の 2.5 V にそろう。ところが蓄えたエネルギー
(CV²/2) を足すと、つなぐ前の**半分**しか残っていない。消えた半分は抵抗で熱になったもので、
その量は**抵抗の値によらない**。抵抗を 10 倍にして、変わるのは速さだけであることを確かめる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| C1 V0 = (C1 + C2) V | 電荷の保存。つないだ後の電圧 V = C1 V0 / (C1 + C2) |
| W0 = C1 V0² / 2 | つなぐ前のエネルギー (C2 は空) |
| W = (C1 + C2) V² / 2 = W0 · C1 / (C1 + C2) | つないだ後のエネルギー。C1 = C2 なら W0 の半分 |
| ΔW = W0 − W = W0 · C2 / (C1 + C2) | 抵抗で熱になる分。R が式に出てこない |
| τ = R · C1 C2 / (C1 + C2) | 2 つの電圧が近づく時定数 (C1 と C2 の直列の容量と R) |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/05-transients/circuit/08-capacitor-charge-sharing.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 C1 を 5 V に充電してから、R1 を通して C2 へつなぐ
parts:
  VCC: vcc 7,1 5V
  SW1: spdt 4,3
  C1: capacitor 2,3 2,6 1u
  R1: resistor 7,4 10,4 1k
  C2: capacitor 11,4 11,6 1u
  G1: ground 2,6
wires:
  - 2,3 -- SW1.in
  - SW1.1 -| 7,1
  - SW1.2 -| 7,4
  - 10,4 -- 11,4
  - 2,6 -- 11,6
notes:
  - text 1,2.3 blue: v1 (CH1)
  - text 11,3.3 blue: v2 (CH2)
  - text 8,2.5: 1 側で充電、2 側でつなぐ
style:
  standard: jis
  grid: on
```

</details>

- SW1 (スライドスイッチ) を 1 側に倒すと C1 (1 µF (マイクロファラド)) が AD の Supplies の 5 V に
  じかにつながり、5 V まで充電される。2 側に倒すと C1 は電源から外れ、R1 (1 kΩ (キロオーム)) を通して
  C2 (1 µF) につながる
- R1 は 1 kΩ と 10 kΩ の 2 通りにする。τ = R1 × 0.5 µF で 0.5 ms と 5 ms
- C1 と C2 は同じ型番のフィルムコンデンサにし、テスターで容量を測っておく (表の値は C1 = C2 で計算した)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/05-transients/breadboard/08-capacitor-charge-sharing.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  SW1: slide-switch c8(1) c9(C) c10(2)
  C1: capacitor/film j9 -b9 1u
  R1: resistor d10 d16 1k
  C2: capacitor/film j16 -b16 1u
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, V+, 1+, 1-, 2+, 2-]
wires:
  - AD.GND -- -t2 black
  - AD.V+ -- +t5 red
  - a8 -- +t8 red
  - AD.1+ -- b9 orange
  - AD.1- -- -t12 black
  - AD.2+ -- b16 blue
  - AD.2- -- -t19 black
  - e9 -- f9 orange
  - e16 -- f16 blue
  - -t1 -- -b1 black
notes:
  - text small: 1 回ごとに、C2 の両端 (h16 と下の − のレール) を線でしばらくつないで空にしてから SW1 を 1 側 → 2 側へ倒す
```

</details>

- SW1 の真ん中 (9 列) が共通。9 列に CH1 (1+)。橙の短い線で溝を渡り、下の段の 9 列から C1 を下の − のレールへ
- 1 側 (8 列) は赤の線で + のレール (V+ = 5 V) へ。2 側 (10 列) から R1 (10〜16 列) を通って 16 列へ
- 16 列に CH2 (2+)。青の短い線で溝を渡り、下の段の 16 列から C2 を下の − のレールへ。
  上下の − のレールは左端の黒い線でつなぐ。1− と 2− は GND のレール
- C2 を空にする線 (h16 と下の − のレール) は、つなぐ前に一度挿して抜く (1 µF を 2.5 V から短絡しても電流は一瞬で、部品は傷まない)

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V |
| Scope | CH1 = v1 (C1)、CH2 = v2 (C2)。2 ch とも 1 V/div、0 V を下から 2 目盛。Time base 500 µs/div (R1 = 10 kΩ では 5 ms/div) |
| Trigger | CH2 の立ち上がり、0.1 V、**Single** (1 回だけ取り込む)。位置を左から 1 目盛 |
| Cursors | X1 = つないだ瞬間 (トリガの 0.04 τ 前。−20 µs、10 kΩ では −204 µs)、X2 = X1 + 1 τ (480 µs、10 kΩ では 4.796 ms) |
| Measure | CH1・CH2 の Minimum・Maximum (画面の右端の値が最終値) |

SW1 を手で倒すので、Scope は Single で待たせておき、SW1 を 2 側へ倒した瞬間を 1 回だけ取る。
トリガは v2 が 0.1 V を越えた所で掛かり、これはつないでから 0.04 τ (τ × ln(2.5 / 2.4)) 後になる。
カーソル X1 をその分だけ前に置き、つないだ瞬間から測る。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/05-transients/scope/08-capacitor-charge-sharing-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 R1 = 1 kΩ — 5 V と 0 V が τ = 0.5 ms で 2.5 V に寄る
time: 500us/div
trigger: ch2 rising 100mV at -4div
ch1: {wave: = 5V - 2.5V * step(t) * (1 - exp(-t / 500us)), range: 1V/div, position: -2div}
ch2: {wave: = 2.5V * step(t) * (1 - exp(-t / 500us)), range: 1V/div, position: -2div}
cursors: [-20us, 480us]
measure: [vmax, vmin]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/05-transients/scope/08-capacitor-charge-sharing-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 R1 = 10 kΩ — 時間の目盛を 10 倍にすると図3 と同じ形
time: 5ms/div
trigger: ch2 rising 100mV at -4div
ch1: {wave: = 5V - 2.5V * step(t) * (1 - exp(-t / 5ms)), range: 1V/div, position: -2div}
ch2: {wave: = 2.5V * step(t) * (1 - exp(-t / 5ms)), range: 1V/div, position: -2div}
cursors: [-204us, 4.796ms]
measure: [vmax, vmin]
```

</details>

図の 2 本は、C1 = C2 = 1 µF の式で描いた理想の波形である。図3 と図4 は時間の目盛だけが 10 倍違い、
線の形も最後の値 (2.5 V) も同じになる。

### オシロスコープと信号発生器

1− と 2− は GND のレールなので、測り方は GND 基準のままでよい
([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)・
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。

| AD | 汎用の計器 |
| --- | --- |
| V+ | 安定化電源で 5 V。電流制限は 50 mA ほど (1 µF の充電は一瞬で終わる) |
| 1+ | CH1 の先端を 9 列 (C1)、グランドクリップを GND のレール |
| 2+ | CH2 の先端を 16 列 (C2)、グランドクリップを GND のレール |

- 汎用のオシロのトリガは **Single** (Single Seq) にし、CH2 の立ち上がり 0.1 V で待たせる
- プローブは ×10 (入力 10 MΩ (メガオーム)) にする。×1 (1 MΩ) だと C1 と C2 が 1 MΩ × 1 µF = 1 s で
  放電し、10 kΩ の 5 ms の測定でも最後の値が 0.5 % ほど下がる。AD の入力 (1 MΩ) でも同じ目減りがあるので、
  最後の値は 2〜3 τ の所 (図の右寄り) で読む

## 見るべき値

計算値。C1 = C2 = 1 µF、V0 = 5 V。

| 量 | R1 = 1 kΩ | R1 = 10 kΩ | 分かること |
| --- | --- | --- | --- |
| 時定数 τ | 0.5 ms | 5 ms | R に比例する |
| 1 τ 後の v1 / v2 | 3.42 V / 1.58 V | 3.42 V / 1.58 V | 差 5 V が e^(−1) = 0.37 倍の 1.84 V に縮む |
| 最後の v1 = v2 | 2.50 V | 2.50 V | 電荷 5 µC (マイクロクーロン) が 2 µF に分かれる |
| 流れ始めの電流 | 5 mA | 0.5 mA | 5 V / R1。CH1 − CH2 を R1 で割った値 |
| つなぐ前のエネルギー W0 | 12.5 µJ | 12.5 µJ | 1 µF × (5 V)² / 2 |
| つないだ後のエネルギー W | 6.25 µJ | 6.25 µJ | 2 µF × (2.5 V)² / 2。W0 の半分 |
| 抵抗の熱 ΔW | 6.25 µJ | 6.25 µJ | R によらない |

R1 で熱になる分を電流から確かめるには、AD の Math で (C1 − C2) × (C1 − C2) / 1000 (R1 = 1 kΩ のとき、W) を
出し、時間で積む。p = (5 V)² / 1 kΩ × e^(−2t/τ) を 0 から ∞ まで積むと 25 mW × τ / 2 = 6.25 µJ になり、
上の ΔW と同じになる。R1 = 10 kΩ では電力が 1/10 で、時間が 10 倍なので積は同じ。

分かること:

- **電荷は保存されるが、エネルギーは保存されない。** 消えた分は抵抗の熱になる。R を小さくすると電流は
  大きくなるが時間は短くなり、熱の合計は同じ 6.25 µJ。導線だけでつないでも (R がとても小さくても)
  半分が消え、そのときは導線の抵抗の熱と、火花や電波になる
- C2 の容量を変えると消える割合は C2 / (C1 + C2) になる。C2 が C1 よりずっと大きいとほぼ全部が消え、
  ずっと小さいとほとんど消えない
- 最後の電圧は C1 と C2 の比だけで決まる。C1 と C2 が 5 % 違えば、最後の電圧は 2.5 V から 2.5 % ずれる。
  テスターで測った容量で計算し直す

## LTspice での確かめ

`sim/08-capacitor-charge-sharing.cir` で、5 V に充電した C1 = 1 µF を t = 0 に R1 を通して空の C2 = 1 µF へ
つなぎ (`.ic` で初めの電圧を決めた)、R1 = 1 kΩ と 10 kΩ を 1 回ずつ走らせた (理想の部品、計器の入力の抵抗は入れていない)。R1 の熱は R1 の電力を時間で積んだ。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 1 τ 後の v1 / v2 (1 kΩ・10 kΩ とも) | 3.42 V / 1.58 V | 3.420 V / 1.580 V | 合う |
| 最後の v1 = v2 (20 τ 後) | 2.50 V | 2.500 V | 合う |
| R1 の熱 (1 kΩ / 10 kΩ) | 6.25 µJ / 6.25 µJ | 6.251 µJ / 6.251 µJ | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Supplies・Scope の節)。
