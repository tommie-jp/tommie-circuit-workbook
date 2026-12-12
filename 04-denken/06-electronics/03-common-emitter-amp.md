---
book: denken
chapter: 6
id: 6-3
title: エミッタ接地増幅 — 電圧増幅度とバイアス
tier: 50
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 6-3 エミッタ接地増幅 — 電圧増幅度とバイアス

トランジスタ 1 個で電圧を増幅する、最も基本の**エミッタ接地増幅回路**。
分圧バイアス (R1・R2) で動作点を決め、エミッタの抵抗 R_E をそのまま残す
(バイパスコンデンサを入れない) ことで、増幅度が h_FE によらず
**A_v ≈ −R_C / R_E** という簡単な式になる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| V_B = V_CC × R2 / (R1 + R2) | 分圧バイアスのベース電圧 (ベース電流の分は無視) |
| V_E = V_B − V_BE、I_E ≈ V_E / R_E | エミッタの電圧と電流。V_BE ≈ 0.6 V |
| V_C = V_CC − I_C × R_C (I_C ≈ I_E) | コレクタの電圧 |
| A_v ≈ −R_C / R_E | 電圧増幅度。R_E をバイパスしないので h_FE によらず決まる |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/06-electronics/circuit/03-common-emitter-amp.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 エミッタ接地増幅 (分圧バイアス)
parts:
  VCC: vcc 6,1 5V
  R1: resistor 6,1 6,4 39k
  R2: resistor 7,6 7,9 10k
  G1: ground 7,9
  IN: port 1,5
  Cin: capacitor 2,5 5,5 10u
  Q1: npn 9,5 2SC1815
  RC: resistor 9,1 9,3 2.2k
  Cout: capacitor 10,3 13,3 10u
  OUT: port 15,3
  RE: resistor 9,7 9,9 470
  G2: ground 9,9
wires:
  - 6,1 -- 9,1
  - 6,4 -- 6,5 -- 7,5 -- 7,6
  - 1,5 -- 2,5
  - 5,5 -- 6,5
  - 7,5 -- Q1.B
  - 9,3 -- Q1.C
  - 9,3 -- 10,3
  - 13,3 -- 15,3
  - Q1.E -- 9,7
style:
  standard: jis
  grid: on
  pitch: 1.5
```

</details>

- R1 (39 kΩ (キロオーム))・R2 (10 kΩ) が分圧バイアス、R_C (2.2 kΩ) がコレクタ抵抗、
  R_E (470 Ω) がエミッタ抵抗
- Cin・Cout (各 10 µF (マイクロファラド)) は直流を遮って交流だけを通す結合コンデンサ
- Q1 は 2SC1815。V_CC は AD の Supplies (+5 V)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/06-electronics/breadboard/03-common-emitter-amp.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: full
parts:
  R1: resistor b18 b22 39k
  R2: resistor d22 d19 10k
  RC: resistor b30 b23 2.2k
  RE: resistor d24 d28 470
  Cin: capacitor/electrolytic c22(+) c5 10u v=16V
  Cout: capacitor/electrolytic c23(+) c38 10u v=16V
  Q1: transistor e22(B) e23(C) e24(E) 2SC1815
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [W1, 1+, 1-, V+, GND, 2-, 2+]
wires:
  - AD.W1 -- a5 yellow
  - AD.1+ -- b5 yellow [h10]
  - AD.1- -- -t15 black
  - AD.V+ -- +t17 red
  - AD.GND -- -t20 black
  - AD.2- -- -t21 black
  - AD.2+ -- a38 green
  - +t18 -- a18 red
  - a19 -- -t19 black
  - +t30 -- a30 red
  - a28 -- -t28 black
```

</details>

- 列 22 がベース (分圧の中点)、列 23 がコレクタ、列 24 がエミッタ。
  R1・R2・Cin はベースの列、RC・Cout はコレクタの列、RE はエミッタの列に直に挿し、
  同じ穴を 2 度挿さないように行を分けている
- Cin の + (22 列側) がベースの直流電位、Cout の + (23 列側) がコレクタの直流電位
  (どちらも 0 V より高いので、電解コンデンサの + はそちら向き)

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V |
| Wavegen | W1: Sine、1 kHz、Amplitude 50 mV、Offset 0 V |
| Scope | CH1 = 入力 (Cin の手前)、CH2 = 出力 (Cout の先) |
| Measure | CH1・CH2 の Amplitude |

入力は 50 mV と小さいので、CH1 は 20 mV/div、CH2 は 100 mV/div と V/div を分けてある。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/06-electronics/scope/03-common-emitter-amp.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 出力 (CH2) は入力 (CH1) の 4.68 倍で上下が逆 (V/div は別)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 50mV, range: 20mV/div}
ch2: {wave: ch1 | gain -4.68, range: 100mV/div}
measure: [vmax, phase]
```

</details>

### オシロスコープと信号発生器

1− と 2− は GND のレールなので、測り方は GND 基準のままでよい
([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)・
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。

| AD | 汎用の計器 |
| --- | --- |
| W1 | FG の OUT。Sine、1 kHz、**100 mVpp** (AD の Amplitude 50 mV は山の高さ)、Offset 0 V、出力は High-Z |
| V+ | 安定化電源の 5 V。電流制限は 10 mA (I_C 0.78 mA と分圧の 0.1 mA に余裕を見た値) |
| 1+ | CH1 の先端を 5 列 (Cin の手前)、グランドクリップを GND のレール |
| 2+ | CH2 の先端を 38 列 (Cout の先)、グランドクリップを GND のレール |

- 入力は 50 mV と小さい。CH1 は 10〜20 mV/div にし、ノイズが気になれば
  トリガを CH1 にして Average を掛ける
- FG の 50 Ω は、この回路の入力インピーダンス (R1 ∥ R2 ∥ h_FE R_E ≒ 7.5 kΩ) に
  対して 0.7 % の電圧降下で、無視できる。CH1 は Cin の手前 (FG の端子) を測るので、
  増幅度の読みにはそもそも入らない

## 見るべき値

計算値。h_FE = 250 と仮定 (実測は個体差で変わるが、A_v は h_FE によらない)。

| 測る所 | 期待する値 |
| --- | --- |
| ベース電圧 V_B | 1.00 V (分圧 1.02 V からベース電流の分が下がる) |
| エミッタ電圧 V_E | 0.37 V (V_BE ≈ 0.63 V) |
| エミッタ電流 I_E | 0.78 mA |
| コレクタ電圧 V_C | 3.30 V |
| V_CE | 2.93 V (能動領域) |
| 電圧増幅度 A_v (= −R_C / R_E) | −4.68 倍 |
| 出力の振幅 (入力 50 mV のとき) | 約 230 mV (実測は内部抵抗 r_e′ ≈ 33 Ω のぶんだけ少し小さく、−4.4 倍前後で 215 mV ほどになる) |

分かること:

- **R_E を残す (バイパスしない) と、増幅度は R_C と R_E の比だけで決まる。**
  h_FE が個体でばらついても A_v はほとんど変わらない — 実用回路で R_E を
  残す理由
- 出力は入力に対して**位相が 180° 反転**する (マイナス符号)。エミッタ接地の特徴
- R_E に並列にコンデンサを足す (バイパス) と増幅度は −g_m R_C まで上がるが、
  h_FE (g_m) の個体差の影響を受けやすくなる (6-9 の負帰還で詳しく)

## LTspice での確かめ

`sim/03-common-emitter-amp.cir` (直流動作点) と `sim/03b-common-emitter-gain.cir` (利得、入力 50 mV、1 kHz、負荷なし) を 2SC1815 の代用モデル (BF = 250、実測ではない) で走らせた。最初の本文の値は V_BE = 0.6 V・ベース電流無視の見積もりで、LTspice の V_BE は 0.63 V、分圧にベース電流が流れるぶん V_B が下がる。そこで見るべき値の表を LTspice の値に直した。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| V_B | 1.02 V (分圧のみ) | 0.996 V | 直した (1.00 V) |
| V_E | 0.42 V | 0.365 V | 直した (0.37 V) |
| I_E | 0.89 mA | 0.777 mA | 直した (0.78 mA) |
| V_C | 3.03 V | 3.297 V | 直した (3.30 V) |
| V_CE | 2.61 V | 2.932 V | 直した (2.93 V) |
| 出力の振幅 (入力 50 mV) | 約 230 mV (−4.68 倍)、実物は −4.4 倍前後 | 216 mV (−4.33 倍、位相 −180°) | 合う (R_C / (R_E + r_e′) = 2200 / 503 = −4.37 と同じ) |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen・Supplies・Scope の節)。
