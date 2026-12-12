---
book: denken
chapter: 10
id: 10-7
title: 三相全波整流 — 6 パルスとリップル
tier: 200
source: 自作
board: BB
---

# 10-7 三相全波整流 — 6 パルスとリップル

ダイオード 6 個をブリッジに組み、三相の 3 本の線をつなぐと、出力には線間電圧の山の高い所だけが次々に
つながって出る。1 周期に山が 6 つ (**6 パルス**) で、谷が浅く、単相の全波整流 (10-1) よりずっと平らになる。
三相は AD の波形発生器 2 ch を **V 結線** (4-10) にして作る。b 相を GND にし、W1 を a 相、W2 を c 相にすると、
3 つの線間電圧がどれも同じ振幅で 120° (度) ずつずれる。ブリッジは線間電圧しか見ないので、これで三相の整流になる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| v_ab = Vm sin ωt (ω はオメガ)、v_bc = Vm sin(ωt − 120°)、v_ca = Vm sin(ωt + 120°) | 線間電圧。W1 = v_ab、W2 = v_cb = Vm sin(ωt + 60°) で作る |
| vd = 3 つの線間電圧の絶対値のうち一番大きいもの | ブリッジの出力 (理想ダイオード)。山が 1 周期に 6 つ |
| Vd0 = (3 / π (パイ)) Vm = (3√2 / π) V_L ≒ 1.35 V_L | 出力の平均値。V_L は線間電圧の実効値 |
| ΔV (Δ はデルタ) = Vm (1 − cos 30°) ≒ 0.134 Vm、周波数 6f | リップル (peak-to-peak)。谷は山の cos 30° の高さ |
| Vd0 (単相) = (2 / π) Vm ≒ 0.9 V_L | 比べる単相の全波整流 (10-1)。リップルは Vm、周波数 2f |

W1・W2 は振幅 5 V・50 Hz。Vm = 5 V、V_L = 3.54 V なので、理想の Vd0 は 4.77 V、リップルは 0.67 Vpp。
実際は電流が 2 個のダイオードを通るので、順電圧 2 個分 (0.46 V ほど) 下がる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/circuit/07-three-phase-bridge.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 V 結線の三相で 6 個のダイオードのブリッジ
style:
  standard: jis
  pitch: 1.2
parts:
  W1: sine 1,7 1,10 l=$\mathrm{W1}$
  M2: voltmeter 3,7 3,10 l=$\mathrm{CH2}$
  D1: schottky 5,7 5,4 1N5819
  D2: schottky 5,10 5,7 1N5819
  D3: schottky 8,7 8,4 1N5819
  D4: schottky 8,10 8,7 1N5819
  D5: schottky 11,7 11,4 1N5819
  D6: schottky 11,10 11,7 1N5819
  W2: sine 14,7 14,10 l=$\mathrm{W2}$
  RL: resistor 17,5 17,9 4.7k
  M1: voltmeter 20,5 20,9 l=$\mathrm{CH1}$
  G1: ground 1,10
  G2: ground 9.5,8.5
  G3: ground 14,10
wires:
  - 1,7 -- 3,7 -- 5,7
  - 1,10 -- 3,10
  - 8,7 -- 9.5,7 -- 9.5,8.5
  - 11,7 -- 14,7
  - 5,4 -- 5,3 -- 8,3 -- 11,3 -- 17,3 -- 17,5
  - 8,4 -- 8,3
  - 11,4 -- 11,3
  - 5,10 -- 5,11 -- 8,11 -- 11,11 -- 17,11 -- 17,9
  - 8,10 -- 8,11
  - 11,10 -- 11,11
  - 17,5 -- 20,5
  - 17,9 -- 20,9
notes:
  - text 4.3,6.6 blue: a
  - text 7.3,6.6 blue: b
  - text 10.3,6.6 blue: c
  - text 14,2.5 blue: P
  - text 14,11.6 blue: N
```

</details>

- W1 は AD の Wavegen 1 (振幅 5 V、50 Hz、位相 0°) で a 相、W2 は Wavegen 2 (振幅 5 V、50 Hz、位相 +60°) で c 相。
  b 相は GND。W1 と W2 は b を共通にした 2 つの線間電圧で、これが V 結線 (4-10)
- D1・D3・D5 (上の 3 個) は、3 つの線のうち一番高い線を P につなぐ。D2・D4・D6 (下の 3 個) は一番低い線を N につなぐ。
  どの瞬間も上下で 1 個ずつ、計 2 個が流れる
- ダイオードは 1N5819 (ショットキー)。順電圧が小さく (この電流で 0.23 V ほど)、5 V の低い電圧でも山が削られにくい
- RL (4.7 kΩ (キロオーム)) が負荷。流れるのは平均 0.92 mA (計算値) で、W1・W2 の電流は山でも 1 mA ほど (AD3 の上限 10 mA の内)
- CH1 は P と N の間 (差動) で出力を読む。CH2 は W1 (a 相を b 相から見た電圧)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/breadboard/07-three-phase-bridge.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
# 上の赤レール (+t) = 出力の P、上の青レール (-t) = 出力の N、下の青レール (-b) = GND
board: half
parts:
  D1: schottky f4(A) e4(K) 1N5819 cap=left
  D2: schottky e6(A) f6(K) 1N5819 cap=right
  D3: schottky f12(A) e12(K) 1N5819 cap=left
  D4: schottky e14(A) f14(K) 1N5819 cap=right
  D5: schottky f20(A) e20(K) 1N5819 cap=left
  D6: schottky e22(A) f22(K) 1N5819 cap=right
  RL: resistor c25 c29 4.7k
  ADS:
    type: device
    at: top
    label: Analog Discovery (CH1)
    pins: [1+, 1-]
  ADW:
    type: device
    at: bottom
    label: Analog Discovery (Wavegen・CH2)
    pins: [W1, 2+, 2-, GND, W2]
wires:
  - a4 -- +t4 orange
  - a6 -- -t6 white
  - a12 -- +t12 orange
  - a14 -- -t14 white
  - a20 -- +t20 orange
  - a22 -- -t22 white
  - a25 -- +t25 orange
  - a29 -- -t29 white
  - h4 -- h6 yellow
  - h12 -- h14 black
  - h20 -- h22 green
  - j12 -- -b12 black
  - ADS.1+ -- +t27 orange
  - ADS.1- -- -t30 white
  - ADW.W1 -- j4 yellow
  - ADW.2+ -- j6 yellow
  - ADW.2- -- -b9 black
  - ADW.GND -- -b16 black
  - ADW.W2 -- j20 green
```

</details>

- 上の 2 本のレールを出力に使う。赤レール (+t) が P、青レール (−t) が N。電源のレールではないので、線の色は橙 (P) と白 (N) にした
- 1 つの相は 2 列で作る (a 相は 4・6 列、b 相は 12・14 列、c 相は 20・22 列)。下のブロックの h 行の短い線で 2 列をつなぐ
- 上側のダイオード (D1・D3・D5) は溝をまたいで立てる。アノードが下のブロック (相)、カソードが上のブロックで、a 行から橙の線で赤レール (P) へ。
  下側のダイオード (D2・D4・D6) も溝をまたぎ、アノードが上のブロックで、a 行から白の線で青レール (N) へ
- b 相の 12 列は j12 から下の青レール (GND) へ。AD の GND と 2− も下の青レール
- W1 は j4、W2 は j20、CH2 の 2+ は j6 (a 相のもう 1 列)。CH1 の 1+ は上の赤レール、1− は上の青レール

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、50 Hz、Amplitude 5 V、Phase 0°。W2: Sine、50 Hz、Amplitude 5 V、Phase +60°。2 つの ch を同期 (Synchronized) にする |
| Scope | CH1 = 出力 (1+ を P、1− を N)。CH2 = W1。Time base 5 ms/div。CH1 は Offset で 4.2 V を中央に寄せ、200 mV/div で谷を見る |
| Measure | CH1 の Average・Peak-Peak・Minimum・Frequency |

W2 の位相の符号の約束は機種で違う。CH1 の山が 1 周期に 6 つそろって同じ高さに並べば合っている。
逆 (−60°) にすると線間電圧の 1 つが √3 倍の大きさになり、山の高さが 3 つおきに違う。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/scope/07-three-phase-bridge-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 三相 — 出力 (CH1) は 1 周期に 6 つの山、リップルは 0.67 Vpp
time: 5ms/div
trigger: ch2 rising 0V
ch1: {wave: "= max(max(abs(5V * sin(2 * pi * 50Hz * t)), abs(5V * sin(2 * pi * 50Hz * t - 2.0944))), abs(5V * sin(2 * pi * 50Hz * t + 2.0944))) - 0.46V", range: 200mV/div, position: -19div}
ch2: {wave: sine 50Hz 5V, range: 2V/div, position: -1.5div}
measure: [avg, vpp, vmin, freq]
```

</details>

図はダイオード 2 個分の順電圧を 0.46 V 一定として引いた。次に W2 の線 (j20) を抜く。c 相が浮き、a と b の間だけの
単相の全波整流 (10-1 と同じ形) になる。CH1 を 1 V/div に戻して比べる。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/10-power-electronics/scope/07-three-phase-bridge-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 W2 を外した単相 — 山は 1 周期に 2 つ、谷は 0 V まで落ちる
time: 5ms/div
trigger: ch2 rising 0V
ch1: {wave: sine 50Hz 5V | abs | offset -0.46V | clip 0V, range: 1V/div, position: -1div}
ch2: {wave: sine 50Hz 5V, range: 2V/div, position: -1.5div}
measure: [avg, vpp, vmin, freq]
```

</details>

### オシロスコープと信号発生器

計器の読み替えは[回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md) と
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)。

- 信号発生器は **2 ch で、ch の間の位相を決められる機種**が要る (4-1 と同じ)。CH1・CH2 とも Sine、50 Hz、10 Vpp、
  出力は High-Z。CH2 の Phase を 60° にし、周波数を結合する設定にする。1 ch の機種を 2 台並べても位相は保てない
- 信号発生器の出力の 50 Ω (オーム) は電流 1 mA で 0.05 V 下げるだけで、読みにはほとんど出ない (計算値)
- **N は GND ではない** (P と N はどちらも GND から浮いて動く)。グランドクリップを N に当てると、N が b 相とつながって
  D4 が短絡され、出力が変わる。10-1 の全波と同じく、**CH1 の先端を P、CH2 の先端を N に当て、Math の CH1 − CH2 で出力を作る**。
  グランドクリップは 2 本とも下の青レール (GND)。W1 は見られなくなるので、トリガは信号発生器の同期出力から取る
- リップル (0.67 Vpp) は、各点の振れ (5 V ほど) の 1 割ほどで、8 bit (10 V の幅で 1 段 0.04 V) でも 17 段ほどに当たり読める

## 見るべき値

計算値 (順電圧はダイオード 1 個あたり 0.23 V、2 個で 0.46 V とした)。

| 測る所 | 三相 (図3) | 単相 (W2 を外す、図4) | 分かること |
| --- | --- | --- | --- |
| CH1 の Average | 4.31 V (理想 4.77 V) | 2.74 V (理想 3.18 V) | 同じ振幅の線間電圧から、三相は単相の 1.5 倍の直流 |
| CH1 の Peak-Peak (リップル) | 0.67 V | 4.54 V | 三相のリップルは山の 13 % |
| CH1 の Minimum | 3.87 V | 0 V | 谷は山の cos 30° (理想 4.33 V) から順電圧を引いた所 |
| CH1 の Frequency | 300 Hz | 100 Hz | リップルの周波数は 6f と 2f |

- **三相全波整流は 6 パルス。** 3 つの線間電圧とその逆向きの、計 6 本の山の上側をつないだ形で、60° ごとに次の山へ乗り換える
- 三相の平均 (理想 4.77 V) は山 (5 V) の 95 %。平滑のコンデンサが無くても、ほぼ直流になる。周波数が 6f と高いので、平滑するにしても小さい容量で済む
- 出力の P を GND (b 相) から測ると、3 つの相の電圧の一番高い所をつないだ **3 パルス** の波になる。
  ブリッジは上下の 2 組の 3 パルスの差で、山の位置が 60° ずれているので 6 パルスになる
- 低い電圧なので、順電圧 0.46 V が平均を 1 割近く下げる。商用の高い電圧では順電圧は目立たない

## LTspice での確かめ

`sim/07-three-phase-bridge.cir` で、振幅 5 V・50 Hz の W1 (0°) と W2 (+60°)、b 相を GND にした V 結線の三相を、
1N5819 に似せたモデル (D5819、仮定) の 6 個のブリッジと 4.7 kΩ で過渡解析した。波形発生器は出力抵抗 0 の理想。
単相は W2 を 1 GΩ で切り離した。実測ではない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 三相の Average | 4.31 V | 4.306 V | 合う |
| 三相の Peak-Peak | 0.67 V | 0.641 V | 合う (順電圧が電流で変わる分だけ小さい) |
| 三相の Minimum / Maximum | 3.87 V / 4.54 V | 3.899 V / 4.540 V | 合う |
| 三相の周波数 | 300 Hz | 300.0 Hz | 合う |
| 単相の Average | 2.74 V | 2.760 V | 合う |
| 単相の周波数 | 100 Hz | 100.0 Hz | 合う |
| W1 の電流 (山) | 1 mA ほど | 0.97 mA | 合う |

</details>

## 出典

自作。

参考: [整流器 (Wikipedia)](https://ja.wikipedia.org/wiki/整流器)、[Rectifier (Wikipedia、三相の節)](https://en.wikipedia.org/wiki/Rectifier)
