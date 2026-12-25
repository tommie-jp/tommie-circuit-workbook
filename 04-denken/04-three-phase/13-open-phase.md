---
book: denken
chapter: 4
id: 4-13
title: 欠相 — 1 線が切れたときの各相の電圧
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 4-13 欠相 — 1 線が切れたときの各相の電圧

三相 3 線式の 1 本が切れる (ヒューズが 1 本だけ飛ぶ・端子が外れる) ことを**欠相**という。
残った 2 本の間の線間電圧は 1 つだけなので、負荷は**単相**で働くことになる。
平衡な Y 負荷なら、切れた相の電流は 0 になり、残る 2 つの相は線間電圧を半分ずつ受ける。
電動機では欠相のまま回し続けると巻線が焼けるので、電験では保護継電器の話にもつながる。

4-1 の三相電源と、中性点を浮かせた 1 kΩ (キロオーム) の Y 負荷で、c 線にスイッチ S1 を入れて切る。
切る前と後で、各相の負荷の電圧と、浮いた中性点の動きを測る。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| İ_c = 0 | 切れた相には電流が流れない。R_c の電圧も 0 |
| V̇_aN = V̇_ab / 2、V̇_bN = −V̇_ab / 2 | 残る 2 相は直列になり、線間電圧 V_ab (= √3 V) を半分ずつ受ける |
| V_aN = (√3/2) V = 0.866 V | 相電圧 V の 0.866 倍。2 つは逆位相 (180° ずれる) |
| V̇_N = (V̇_a + V̇_b) / 2 | 浮いた中性点は a と b の中点へ動く (大きさ V/2) |
| P' = V_ab² / (2R) = P / 2 | Y でも Δ (デルタ) でも、欠相で電力は半分になる |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/circuit/13-open-phase.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 三相電源と Y 負荷 (N は浮かせる)、c 線にスイッチ S1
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
  S1: switch 12,6 14,6
  Ra: resistor 16,3 18,3 1k
  Rc: resistor 16,6 18,6 1k
  Rb: resistor 16,9 18,9 1k
  M1: voltmeter 16,1 18,1 l=$\mathrm{CH1}$
  M2: voltmeter 16,11 18,11 l=$\mathrm{CH2}$
wires:
  - 1,3 -- 3,3 -- 16,3
  - 1,9 -- 4,9 -- 16,9
  - 3,5 -- 4,5 -- 7,5
  - 4,5 -- 4,7
  - 7,4 -- 7,5
  - 7,5 |- U1.-
  - 6,7 |- U1.+
  - 10,4 -- 10,6
  - U1.out -- 10,6 -- 12,6
  - 14,6 -- 16,6
  - 18,3 -- 20,3 -- 20,6 -- 20,9
  - 18,6 -- 20,6
  - 18,9 -- 20,9
  - 16,1 -- 16,3
  - 18,1 -- 18,3
  - 16,11 -- 16,9
  - 18,11 -- 18,9
notes:
  - text 9,2: 1 相目 (a)
  - text 11,7: 3 相目 (c)
  - text 9,8: 2 相目 (b)
  - text 20.3,4: N
spice:
  U1: vp=5 vn=-5
```

</details>

- 左は 4-1 の三相電源。Ra・Rb・Rc (1 kΩ) が Y 負荷で、右の端を束ねた N はどこにもつながない
- S1 が c 線。開くと欠相になる (ブレッドボードではスライドスイッチ。線を 1 本抜いてもよい)
- CH1 は Ra の両端、CH2 は Rb の両端 (どちらも差動)

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| R1・R2・Rf | 抵抗 (1/4 W) | 10 kΩ (4-1 の三相電源) |
| U1 | オペアンプ | TL071 (4-1) |
| Ra・Rb・Rc | 抵抗 (1/4 W) | 1 kΩ |
| S1 | スライドスイッチ | 1 回路 2 接点 (2 ピンだけ使う) |
| — | 電源 | AD の Supplies の ±5 V (TL071)。三相は Wavegen の W1・W2 (1 kHz、振幅 1 V) |

線電流は最大 1 mA で、Wavegen と TL071 の出力に十分小さい。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/breadboard/13-open-phase.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
# 上のブロック: TL071 の入力側と R1・R2、右に Y 負荷。下のブロック: 出力側と Rf、g・j・h 行で 3 相を右へ運ぶ。c 線の途中に S1
board: full
parts:
  R1: resistor b17 b21 10k
  R2: resistor c25 c21 10k
  Rf: resistor i21 i14 10k
  U1: dip8 @ f13 r180 TL071
  Ra: resistor b35 b39 1k
  Rb: resistor b42 b46 1k
  Rc: resistor b49 b53 1k cap=above
  S1: switch i46 i49
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V-, W1, V+, GND, W2, 1+, 1-, 2+, 2-]
wires:
  - AD.V+ -- +t19 red
  - AD.GND -- -t21 black
  - AD.V- -- a13 purple
  - AD.W1 -- a17 yellow
  - AD.W2 -- a25 orange
  - a14 -- -t14 black
  - d15 -- d21 green
  - e21 -- f21 green
  - +t2 -- +b2 red
  - j15 -- +b15 red
  - e17 -- f17 yellow
  - g17 -- g35 yellow
  - e25 -- f25 orange
  - j25 -- j42 orange
  - h14 -- h46 blue
  - f35 -- e35 yellow
  - f42 -- e42 orange
  - f49 -- e49 blue
  - d39 -- d46 green
  - c46 -- c53 green
  - AD.1+ -- a35 pink
  - AD.1- -- a39 white
  - AD.2+ -- a42 pink
  - AD.2- -- a46 white
notes:
  - text small: 35・42・49 列が a・b・c 相。c 線は 46 列 (下の段) から S1 を通って 49 列へ。39・46・53 列を束ねた緑の線が N
```

</details>

- 三相電源の部分 (13〜25 列) は 4-6 と同じ。3 相目は h 行の青い線で下の段の 46 列へ運び、S1 (i46–i49) を通って 49 列へ渡す
- Ra・Rb・Rc の右の端を d 行と c 行の緑の線で束ねて N にする。N は GND のレールにつながない
- 1+ を 35 列 (a 線)、1− を 39 列 (N)、2+ を 42 列 (b 線)、2− を 46 列 (N) に挿す
- 下の段の 46 列 (h46・i46) は c 線で、上の段の 46 列 (N) とは溝で分かれている

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、1 kHz、Amplitude 1 V、Phase 0°。W2: 同じく Phase −120° |
| Supplies | V+ = 5 V、V− = −5 V |
| Scope | CH1 = Ra の両端 (差動)、CH2 = Rb の両端 (差動)。どちらも 500 mV/div。Trigger は CH1 の立ち上がり 0 V |
| Measure | CH1・CH2 の Amplitude、CH1 に対する CH2 の Phase |

S1 を閉じたまま 1 回、開いて 1 回測る。次に CH2 を Rc の両端 (2+ を 49 列、2− を 53 列) と、S1 の両端 (2+ を h46、2− を h49) に移して測る。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/scope/13-open-phase-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 S1 を閉じたとき — Ra (CH1)・Rb (CH2) とも 1 V、120° ずれ
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
ch2: {wave: sine 1kHz 1V phase -120deg, range: 500mV/div}
measure: [vmax, phase]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/scope/13-open-phase-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 S1 を開いたとき (欠相) — 2 つとも 0.866 V で逆位相
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 0.866V, range: 500mV/div}
ch2: {wave: sine 1kHz 0.866V phase 180deg, range: 500mV/div}
measure: [vmax, phase]
```

</details>

### オシロスコープと信号発生器

信号発生器・電源の読み替えは 4-1 と同じ ([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)・
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。AD 版は 1−・2− を浮いた N に挿す差動の測り方で、
汎用オシロのグランドクリップは N に当てられない (当てると N が GND に落ち、中性線のある 4 線式になって、
欠相しても残る 2 相は 1 V のまま変わらない)。

- 汎用オシロでは、CH1 の先端を 35 列 (a 線)、CH2 の先端を 39 列 (N) に当て、グランドクリップは 2 本とも GND のレール。
  Math の CH1 − CH2 が Ra の電圧。Rb は CH1 を 42 列へ移して同じように引く
- 引き算する 2 つの量は 1 V 前後で、8 bit でも埋もれない

## 見るべき値

計算値 (相電圧の振幅 1 V、R = 1 kΩ、オペアンプは理想)。位相は 1 相目 (W1) に対する値。

| 量 | S1 を閉じる (平衡) | S1 を開く (欠相) |
| --- | --- | --- |
| Ra の電圧 (CH1) | 1.000 V、0° | **0.866 V、+30°** |
| Rb の電圧 (CH2) | 1.000 V、−120° | **0.866 V、−150°** |
| CH1 に対する CH2 の Phase | −120° | **180°** |
| Rc の電圧 | 1.000 V | **0 V** |
| N の電圧 (GND に対して) | 0 V | 0.500 V、−60° |
| S1 の両端の電圧 | 0 V | 1.500 V |
| 負荷の電力 (3 つの和) | 1.50 mW | **0.75 mW** |

Δ 負荷 (4-3。各辺 1 kΩ) で c 線を切った場合 (計算値)。

| 量 | 平衡 | c 線を切る |
| --- | --- | --- |
| R_ab の電圧 | 1.732 V | 1.732 V (変わらない) |
| R_bc・R_ca の電圧 | 1.732 V | 0.866 V (直列で V_ab を半分ずつ) |
| 負荷の電力 | 4.50 mW | 2.25 mW |

分かること:

- **欠相すると、残る 2 相は線間電圧を半分ずつ受け、相電圧の 0.866 倍になる。** 2 つは同じ電流の流れる直列なので、位相は 180° ずれた単相になる
- 切れた相の負荷は電圧 0。代わりに切れ目 (S1) には 1.5 V (相電圧の 1.5 倍) がかかる。切れた線の負荷側の端は浮いた中性点と同じ電位になるから
- 浮いた中性点は a と b の中点 (0.5 V、−60°) へ動く。これは中性点の移動 (4-14) の、片方の負荷が無限大の場合に当たる
- 電力は Y でも Δ でも半分になる。三相の電動機なら、同じ仕事を続けようとして残る線の電流が増え、巻線が熱くなる。三相の回路に欠相の保護を置く理由

## LTspice での確かめ

`sim/13-open-phase.cir` で 1 kHz の AC 解析を行った。S1 を閉じた組と、1 GΩ (ギガオーム) で開いた組を 1 つのデッキに並べた。
電源は 4-1 と同じく理想オペアンプの反転加算で 3 相目を作った。位相は `.meas` が符号を落とすので算術で符号を確かめた。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 平衡の Ra の電圧 | 1.000 V | 1.000 V | 合う |
| 欠相の Ra / Rb の電圧 | 0.866 V、+30° / −150° | 0.8660 V、30.0° / 0.8660 V、(−)150.0° | 合う |
| 欠相の Rc の電圧 | 0 V | 1.5 µV (マイクロボルト) | 合う |
| N の電圧 | 0.500 V、−60° | 0.5000 V、(−)60.0° (算術で (1 + 1∠−120°)/2 = 0.5∠−60°) | 合う |
| S1 の両端 | 1.500 V | 1.5000 V | 合う |
| 電力 平衡 / 欠相 | 1.50 / 0.75 mW | 1.500 / 0.750 mW | 合う |
| Δ の電力 | 4.50 / 2.25 mW | 算術 3 × 1.732² / 2 kΩ = 4.50、1.732²/2k + 1.732²/4k = 2.25 | 合う (算術) |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen・Supplies・Scope の節)。

参考: [三相交流](https://ja.wikipedia.org/wiki/%E4%B8%89%E7%9B%B8%E4%BA%A4%E6%B5%81)
