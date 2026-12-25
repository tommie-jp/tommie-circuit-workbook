---
book: denken
chapter: 6
id: 6-4
title: OP アンプの反転・非反転増幅 — 仮想短絡
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 6-4 OP アンプの反転・非反転増幅 — 仮想短絡

オペアンプは負帰還がかかると、+ と − の 2 つの入力の電圧が等しくなるように
出力を動かす (**仮想短絡**。電流は流れ込まないが電圧は同じになる)。同じ入力
信号を、反転増幅と非反転増幅の 2 通りに増幅して比べる。1 個のパッケージ
(TL072、2 回路入り) の両方を使う。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| V_− = V_+ (仮想短絡) | 負帰還がかかったオペアンプの基本 |
| A_v = −R_f / R_in (反転) | 反転入力に信号、+ は GND。V_− ≈ 0 V (仮想接地) |
| A_v = 1 + R_f / R_1 (非反転) | + に信号を直接入れる。V_− ≈ V_+ = 入力そのもの |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/06-electronics/circuit/04-opamp-amplifiers.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 反転増幅と非反転増幅
parts:
  V1: sine 1,1 1,3 0.2 l=$\mathrm{W1}$
  G1: ground 1,3
  Rin: resistor 3,1 5,1 10k
  Rf1: resistor 6,1 9,1 100k
  U1: opamp 7,3 +down TL072
  G2: ground 6,4
  OUT1: port 12,3
  U2: opamp 7,7 +up
  R3b: resistor 6,9 9,9 90k
  R2b: resistor 5,9 5,11 10k
  G3: ground 5,11
  OUT2: port 12,7
wires:
  - 1,1 -- 3,1
  - 5,1 -- 6,1
  - 5,1 |- U1.-
  - 6,4 |- U1.+
  - 9,1 -- 10,1 -- 10,3
  - U1.out -- 10,3 -- 12,3
  - 2,1 |- U2.+
  - 5,9 |- U2.-
  - 5,9 -- 6,9
  - 9,9 -- 10,9 -- 10,7
  - U2.out -- 10,7 -- 12,7
notes:
  - text 1,3.7 blue: 反転
  - text 3,8.7 blue: 非反転
  - text 7,10.7: R3b は 180 kΩ を 2 本並列 (90 kΩ)
style:
  standard: jis
  grid: on
  pitch: 1.3
spice:
  U1: vp=5 vn=-5
  U2: vp=5 vn=-5
```

</details>

- 上 (U1) が反転増幅。R_in (10 kΩ (キロオーム)) を通して − へ、+ は GND。ゲイン = −R_f1/R_in
  = −100k/10k = **−10 倍**
- 下 (U2) が非反転増幅。入力は直接 + へ (電流が流れ込まないので抵抗を挟まなくてよい)。
  ゲイン = 1 + R3b/R2b = 1 + 90k/10k = **+10 倍**。90 kΩ は E24 に無いので、180 kΩ を 2 本並列にして作る
- 大きさが同じ (10 倍) で符号だけ違うように値を選んである。同じ入力からどちらも作れる

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/06-electronics/breadboard/04-opamp-amplifiers.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  U1: dip8 @ f14 r180 TL072
  Rin: resistor c10 c16 10k
  Rf1: resistor b16 b17 100k
  R2b: resistor i11 i15 10k
  R3b1: resistor g15 g16 180k
  R3b2: resistor j15 j16 180k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, W1, 1+, 1-, V-, 2+, 2-]
wires:
  - AD.V+ -- +t6 red
  - AD.GND -- -t8 black
  - AD.W1 -- a10 yellow
  - AD.1+ -- b10 yellow [h10]
  - AD.1- -- -t12 black
  - AD.V- -- a14 purple
  - AD.2+ -- a17 blue
  - AD.2- -- -t19 black
  - a15 -- -t15 black
  - e10 -- f10 yellow
  - g10 -- g14 yellow
  - j11 -- -b11 black
  - i17 -- i18 red
  - j18 -- +b18 red
  - -t2 -- -b2 black
  - +t29 -- +b29 red
notes:
  - text small: TL072 (1 回路目が反転、2 回路目が非反転)
  - text small: 2 回目の測定は AD.2+ を U1.7 (OUT2、非反転側) に挿し替える
```

</details>

- Rin・Rf1 が 1 回路目 (反転)、R2b・R3b1・R3b2 が 2 回路目 (非反転)。U1 は `r180` で置き、
  上の段 (e14〜e17) が 4・3・2・1 番 (1 回路目の側)、下の段 (f14〜f17) が 5・6・7・8 番
  (2 回路目の側)。帰還抵抗 Rf1 (2 番↔1 番) と R3b (6 番↔7 番) は隣り合う列に立てて挿す。
  R3b は 180 kΩ の 2 本 (R3b1 を g 行、R3b2 を j 行) で、15・16 列の間に並列に入る
- 入力 (W1) は 10 列。黄色の線で溝を渡り、下の段の g 行で 5 番 (IN2+) へ運ぶ。
  上の段は −t が GND、下の段は左端の黒い線で −b も GND、右端の赤い線で +b も V+ にしてある

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V、V− = −5 V |
| Wavegen | W1: Sine、1 kHz、Amplitude 0.2 V、Offset 0 V |
| Scope (1 回目) | CH1 = 入力、CH2 = OUT1 (反転) |
| Scope (2 回目) | CH2 を OUT2 (非反転) に挿し替える |
| Measure | CH1・CH2 の Amplitude と、CH1 に対する CH2 の Phase |

入力を 0.2 V にとどめるのは、TL072 が ±5 V の電源で振れる出力が約 ±3.5 V (typ) までで、
0.3 V を入れると出力 3 V が振れの限界に近づき、山がつぶれることがあるため。0.2 V なら
出力は 2 V で余裕がある。図3 は CH1 を 100 mV/div、CH2 を 1 V/div と分け、上下が逆になるのを
見やすくした (V/div が 10 倍違うので、2 本は同じ高さに見える)。図4 は 2 ch とも 1 V/div にそろえ、
10 倍の差を高さのまま見せる。2 回の画面で CH2 の高さは同じで、向きだけが逆になる。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/06-electronics/scope/04-opamp-amplifiers-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 1 回目 — 反転増幅の OUT1 (CH2) は 10 倍で上下が逆 (V/div は別)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 200mV, range: 100mV/div}
ch2: {wave: ch1 | gain -10, range: 1V/div}
measure: [vmax, phase]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/06-electronics/scope/04-opamp-amplifiers-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 2 回目 — 非反転増幅の OUT2 (CH2) は 10 倍で同じ向き (2 ch とも 1 V/div)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 200mV, range: 1V/div}
ch2: {wave: ch1 | gain 10, range: 1V/div}
measure: [vmax, phase]
```

</details>

### オシロスコープと信号発生器

1− と 2− は GND のレールなので、測り方は GND 基準のままでよい
([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)・
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。

| AD | 汎用の計器 |
| --- | --- |
| W1 | FG の OUT。Sine、1 kHz、**0.4 Vpp** (AD の Amplitude 0.2 V は山の高さ)、Offset 0 V、出力は High-Z |
| V+ / V− | 2 出力の安定化電源で ±5 V。電流制限は各 10 mA (TL072 の消費電流 数 mA と出力の電流に余裕を見た値) |
| 1+ | CH1 の先端を 10 列 (入力)、グランドクリップを GND のレール |
| 2+ | CH2 の先端を 17 列 (U1 の 1 番、OUT1)。2 回目は 16 列の下の段 (U1 の 7 番、OUT2)。グランドクリップは GND のレール |

FG が引く電流は R_in (10 kΩ、仮想接地へ) の分だけで、50 Ω による振幅の低下は
0.5 % と無視できる。

## 見るべき値

計算値。オペアンプは理想 (仮想短絡) として計算している。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| 入力の振幅 | 0.2 V | — |
| OUT1 (反転) の振幅 | 2.0 V | ゲイン 10 倍。位相は入力と 180° ずれる |
| OUT2 (非反転) の振幅 | 2.0 V | ゲイン 10 倍。位相は入力と同じ (0°) |
| U1.− の電圧 (仮想接地) | ほぼ 0 V | 仮想短絡 (V_− = V_+ = GND) の直接の証拠 |

分かること:

- **大きさは同じでも位相が違う。** 反転は 180°、非反転は 0°。オシロで重ねると
  上下が逆さまの同じ大きさの波形になる
- 反転増幅の入力インピーダンスは R_in (10 kΩ) で決まるが、非反転増幅は
  オペアンプの入力そのもの (非常に高い) — この違いはエミッタフォロア (6-8) の
  役割と同じ発想
- U1.− を直接測ると、入力振幅が変わってもほぼ 0 V のまま。**仮想短絡は
  電圧が同じという意味で、電流が流れるという意味ではない** (オペアンプの
  入力には電流がほぼ流れ込まない)

## LTspice での確かめ

`sim/04-opamp-amplifiers.cir` で理想のオペアンプ (利得 10⁶) を 0.2 V、1 kHz で走らせた。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| OUT1 (反転) | 2.0 V、180° | 2.000 V、−180° | 合う |
| OUT2 (非反転) | 2.0 V、0° | 2.000 V | 合う |
| U1.− の電圧 | ほぼ 0 V | 2 µV (マイクロボルト) | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen・Supplies・Scope の節)。
