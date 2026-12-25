---
book: denken
chapter: 4
id: 4-16
title: 三相の力率改善 — Δ に入れたコンデンサ
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 4-16 三相の力率改善 — Δ に入れたコンデンサ

3-7 では単相の遅れ力率の負荷にコンデンサを並列に入れ、線電流と線路の損失が減るのを見た。
三相でも考え方は同じで、3 本の線の間に**コンデンサを Δ (デルタ) に結んで**入れる。工場の受電設備の進相コンデンサがこの形だ。
Δ のコンデンサは線間電圧 (相電圧の √3 倍) を受けるので、同じ無効電力を出すのに Y に入れる場合の **1/3 の容量**で済む。

4-1 の三相電源の各線に、線路の抵抗とシャントを兼ねた Rs = 10 Ω (オーム) を入れ、R = 68 Ω + L = 10 mH の Y 負荷
(力率 0.734 の遅れ) をつなぐ。Δ に 390 nF を入れる前と後で、a 線の電流の大きさと位相を測る。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| cos θ (シータ) = R / √(R² + (ωL)²) | 負荷の力率 (遅れ)。ω (オメガ) L = 62.8 Ω で 0.734 |
| Q_L = P tan θ | 三相の負荷の遅れ無効電力 |
| Q_C = 3 ω C_Δ V_L² | Δ のコンデンサの進み無効電力。V_L は線間電圧の実効値 |
| C_Δ = C_Y / 3 | Y に入れるなら 3 倍の容量が要る (Y の C は相電圧 V_L/√3 しか受けない) |
| C_Y = L / Z² (Z = √(R² + (ωL)²)) | 力率を 1 にする Y 1 相ぶんの容量。この題は 1.167 µF (マイクロファラド)、C_Δ = 389 nF |
| 線路の損失 = 3 I² Rs | 線電流が減ると 2 乗で減る |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/circuit/16-three-phase-pf.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 三相電源、線路の抵抗 Rs、遅れ力率の Y 負荷とデルタのコンデンサ
style:
  standard: jis
  pitch: 1.2
parts:
  V1: sine 1,3 1,5 l=$\mathrm{W1}$
  G1: ground 1,5
  V2: sine 1,9 1,11 l=$\mathrm{W2}$
  G2: ground 1,11
  R1: resistor 3,3 3,5 10k
  R2: resistor 4,9 4,7 10k
  U1: opamp 8,6 +down TL071
  G3: ground 6,7
  Rf: resistor 7,4 10,4 10k
  M1: voltmeter 12,3 12,5 l=$\mathrm{CH1}$
  G4: ground 12,5
  Rsa: resistor 13,3 15,3 10
  Rsc: resistor 13,6 15,6 10
  Rsb: resistor 13,9 15,9 10
  M2: voltmeter 13,1 15,1 l=$\mathrm{CH2}$
  Cca: capacitor 17,3 17,6 390n
  Cbc: capacitor 18,6 18,9 390n
  Cab: capacitor 21,3 21,4.8 390n
  Ra: resistor 23,3 25,3 68
  Rc: resistor 23,6 25,6 68
  Rb: resistor 23,9 25,9 68
  La: inductor 26,3 28,3 10m
  Lc: inductor 26,6 28,6 10m
  Lb: inductor 26,9 28,9 10m
  G5: ground 30,10
wires:
  - 1,3 -- 3,3 -- 12,3 -- 13,3
  - 1,9 -- 4,9 -- 13,9
  - 3,5 -- 4,5 -- 7,5
  - 4,5 -- 4,7
  - 7,4 -- 7,5
  - 7,5 |- U1.-
  - 6,7 |- U1.+
  - 10,4 -- 10,6
  - U1.out -- 10,6 -- 13,6
  - 13,1 -- 13,3
  - 15,1 -- 15,3
  - 15,3 -- 17,3 -- 21,3 -- 23,3
  - 15,6 -- 17,6 -- 18,6 -- 23,6
  - 15,9 -- 18,9 -- 21,9 -- 23,9
  - 21,4.8 -- 21,9
  - 25,3 -- 26,3
  - 25,6 -- 26,6
  - 25,9 -- 26,9
  - 28,3 -- 30,3 -- 30,6 -- 30,9 -- 30,10
  - 28,6 -- 30,6
  - 28,9 -- 30,9
notes:
  - text 8,2: 1 相目 (a)
  - text 11,7: 3 相目 (c)
  - text 8,8: 2 相目 (b)
  - text 30.3,4: N
spice:
  U1: vp=5 vn=-5
```

</details>

- 左は 4-1 の三相電源 (W1・W2 の振幅 0.5 V)。Rsa・Rsb・Rsc (10 Ω) が線路の抵抗で、Rsa は a 線の電流を測るシャントも兼ねる
- Ra・La、Rb・Lb、Rc・Lc が遅れ力率の Y 負荷。N は GND (平衡なので中性線に電流は流れない、4-4)
- Cab・Cbc・Cca (390 nF) が Δ のコンデンサ。Cab の線は c 線と交わるが、つながっていない (黒丸の無い交差)
- CH1 は a 線の送電端の電圧 (W1、GND 基準)、CH2 は Rsa の両端 (差動) で、÷ 10 Ω が a 線の電流

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| R1・R2・Rf | 抵抗 (1/4 W) | 10 kΩ (キロオーム)。4-1 の三相電源 |
| U1 | オペアンプ | TL071 (4-1) |
| Rsa・Rsb・Rsc | 抵抗 (1/4 W) | 10 Ω (線路の抵抗とシャント) |
| Ra・Rb・Rc | 抵抗 (1/4 W) | 68 Ω |
| La・Lb・Lc | アキシャルのインダクタ | 10 mH (3-7 と同じ物)。巻線抵抗は計算では 0 とした (仮定) |
| Cab・Cbc・Cca | フィルムコンデンサ | 390 nF (E12)。計算の 389 nF に最も近い値 |
| — | 電源 | AD の Supplies の ±5 V (TL071)。三相は Wavegen の W1・W2 (1 kHz、振幅 0.5 V) |

線電流は最大 5.0 mA (C なし) で、この本の目安 10 mA (0-1) に収まる。振幅を 1 V にすると 10 mA になるので、0.5 V で組む。
コイルの巻線抵抗 (数 Ω〜数十 Ω) はテスターで測り、Ra などに足して計算し直す (3-7 と同じ)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/breadboard/16-three-phase-pf.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
# 上のブロック: 30・38・46 列が送電端の a・b・c 線。Rs を通った 33・41・49 列が受電端で、R と L (L は GND のレールへ)。
# Δ の C は、Cca が上の段の b 行、Cab と Cbc が下の段 (受電端の列を e→f の線で下ろす)
board: full
parts:
  R1: resistor b17 b21 10k
  R2: resistor c25 c21 10k
  Rf: resistor i21 i14 10k
  U1: dip8 @ f13 r180 TL071
  Rsa: resistor d30 d33 10
  Ra: resistor c33 c36 68
  La: inductor/axial a36 -t36 10m
  Rsb: resistor d38 d41 10
  Rb: resistor c41 c44 68
  Lb: inductor/axial a44 -t44 10m
  Rsc: resistor d46 d49 10
  Rc: resistor c49 c52 68
  Lc: inductor/axial a52 -t52 10m
  Cca: capacitor/film b33 b49 390n cap=above
  Cab: capacitor/film i33 i41 390n cap=below:6,0
  Cbc: capacitor/film g41 g49 390n cap=below:5,0
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V-, W1, V+, GND, W2, 1-, 1+, 2+, 2-]
wires:
  - AD.V+ -- +t19 red
  - AD.GND -- -t21 black
  - AD.1- -- -t26 black
  - AD.V- -- a13 purple
  - AD.W1 -- a17 yellow
  - AD.W2 -- a25 orange
  - a14 -- -t14 black
  - d15 -- d21 green
  - e21 -- f21 green
  - +t2 -- +b2 red
  - j15 -- +b15 red
  - e17 -- f17 yellow
  - g17 -- g30 yellow
  - e25 -- f25 orange
  - j25 -- j38 orange
  - h14 -- h46 blue
  - f30 -- e30 yellow
  - f38 -- e38 orange
  - f46 -- e46 blue
  - c30 -- c28 yellow
  - e33 -- f33 white
  - e41 -- f41 white
  - e49 -- f49 white
  - AD.1+ -- a28 yellow
  - AD.2+ -- a30 pink
  - AD.2- -- a33 pink
notes:
  - text small: 33・41・49 列が受電端の a・b・c。L の上の端は GND のレール (= N)
```

</details>

- 三相電源の部分 (13〜25 列) は 4-6 と同じ。g・j・h 行の線で a・b・c 線を 30・38・46 列の下の段へ運び、e→f の線で上の段へ上げる
- 各線: Rs (d 行) で 3 列右の受電端 (33・41・49 列) へ。R (c 行) で 3 列右へ、L を a 行から GND のレール (−t) へ立てる
- Δ のコンデンサ: Cca (b33–b49) は上の段で a と c をつなぐ。受電端の列を白い線で下の段へ下ろし、Cab (i33–i41) と Cbc (g41–g49) を下の段に置く。
  長いコンデンサの線は途中の穴に挿さない (リードを浮かせて渡す)
- 1+ は a 線 (28 列。c30–c28 の黄の線で延ばした)、2+ は 30 列 (Rsa の送電端)、2− は 33 列 (Rsa の受電端)。1− は GND のレール
- C を外すときは Cca・Cab・Cbc の 3 本を抜く

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、1 kHz、**Amplitude 0.5 V**、Phase 0°。W2: 同じく Phase −120° |
| Supplies | V+ = 5 V、V− = −5 V |
| Scope | CH1 = a 線の送電端 (200 mV/div)、CH2 = Rsa の両端 (差動、20 mV/div)。Trigger は CH1 の立ち上がり 0 V。Average を 16 回 |
| Measure | CH1・CH2 の Amplitude、CH1 に対する CH2 の Phase |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/scope/16-three-phase-pf-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 C なし — a 線の電流 (CH2) は 4.99 mA で 38.9° 遅れる
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.5V, range: 200mV/div}
ch2: {wave: sine 1kHz 49.9mV phase -38.9deg, range: 20mV/div}
measure: [vmax, phase]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/scope/16-three-phase-pf-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 Δ に 390 nF — 電流は 3.67 mA に減り、位相は 0.1°
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.5V, range: 200mV/div}
ch2: {wave: sine 1kHz 36.7mV phase 0.1deg, range: 20mV/div}
measure: [vmax, phase]
```

</details>

### オシロスコープと信号発生器

信号発生器・電源の読み替えは 4-1 と同じ ([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)・
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。Rsa の両端の差動は、汎用オシロでは 3-7 と同じく
**Rs を N 側へ移す**のでは測れない (三相の線電流は線の上にしか無い)。2 本の先端を Rsa の両端 (30 列と 33 列) に当て、
Math の CH1 − CH2 で引く。差は 37〜50 mV で、0.5 V から 8 bit で引くと分解能 (約 4 mV) に近いので、Average を多めにする。
送電端の電圧は FG の出力そのもので、Math の基準にはそれを使う。

## 見るべき値

計算値 (相電圧の振幅 0.5 V、R = 68 Ω、L = 10 mH、Rs = 10 Ω、オペアンプは理想。巻線抵抗は 0)。位相は CH1 (W1) に対する値。

| 量 | C なし | Δ に 390 nF | Y に 1.2 µF (比べる) |
| --- | --- | --- | --- |
| Rsa の電圧 (CH2 の振幅) | 49.9 mV | **36.7 mV** | 36.8 mV |
| a 線の電流の振幅 | 4.99 mA | **3.67 mA** | 3.68 mA |
| CH1 に対する CH2 の Phase | −38.9° | **+0.1°** | +1.4° |
| 受電端の相電圧の振幅 | 0.462 V | 0.463 V | 0.463 V |
| 負荷の電力 (3 相) | 2.54 mW | 2.55 mW | 2.55 mW |
| 線路の損失 (3 本の Rs) | 0.374 mW | **0.203 mW** | 0.203 mW |
| コンデンサ 1 本の容量 | — | 390 nF | 1.2 µF |

分かること:

- **Δ のコンデンサで線電流は 26 % 減り、送電端から見た位相差はほぼ 0 になる。** 負荷の電力は変わらない (受電端の電圧がわずかに上がるので 0.5 % 増える)
- 線路の損失は電流の 2 乗で、0.374 mW → 0.203 mW と 46 % 減る
- 同じ効き目に、Y では 1.2 µF (3 倍) が要る。Δ のコンデンサは線間電圧を受けるので、容量あたりの無効電力が 3 倍になる。
  その代わり、Δ のコンデンサの耐圧は線間電圧で選ぶ
- 送電端で見た遅れ (38.9°) は、受電端の負荷の角 (42.7°) より小さい。Rs (抵抗) が足されて、見かけの力率が良くなるから
- 力率を 1 より進めすぎると (コンデンサを大きくしすぎると) 電流はまた増える。軽負荷のときに進み力率にしないよう、
  受電設備ではコンデンサを負荷に合わせて切り替える

## LTspice での確かめ

`sim/16-three-phase-pf.cir` で 1 kHz の AC 解析を行った。C なし・Δ に 390 nF・Y に 1.2 µF の 3 組を 1 つのデッキに並べ、
電源は 4-1 と同じく理想オペアンプの反転加算で 3 相目を作った (振幅 0.5 V)。コイルは巻線抵抗 0 (`Rser=0`)。
位相は `.meas` の符号が当てにならないので、節点の式の算術 (Python) で符号を確かめた。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| C なしの Rsa の電圧・位相 | 49.9 mV、−38.9° | 49.92 mV、(−)38.85° | 合う |
| Δ 390 nF の Rsa の電圧・位相 | 36.7 mV、+0.1° | 36.75 mV、0.14° | 合う |
| Y 1.2 µF の Rsa の電圧・位相 | 36.8 mV、+1.4° | 36.76 mV、1.40° | 合う |
| 受電端の電圧 (C なし / Δ) | 0.462 / 0.463 V | 0.4622 / 0.4633 V | 合う |
| 負荷の電力 (C なし / Δ) | 2.54 / 2.55 mW | 2.542 / 2.554 mW | 合う |
| 線路の損失 (C なし / Δ) | 0.374 / 0.203 mW | 0.3738 / 0.2026 mW | 合う |
| C_Δ の計算値 | 389 nF | 算術 10 mH / 8572 Ω² / 3 = 389 nF | 合う (算術) |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen・Supplies・Scope の節)。

参考: [力率](https://ja.wikipedia.org/wiki/%E5%8A%9B%E7%8E%87)、[三相交流](https://ja.wikipedia.org/wiki/%E4%B8%89%E7%9B%B8%E4%BA%A4%E6%B5%81)
