---
book: circuits
chapter: 7
id: 7-14
title: ソリッドステートリレー (フォトトライアック)
tier: 200
source: 自作
era: 今
---

# 7-14 ソリッドステートリレー (フォトトライアック)

7-1 のリレーは、コイルの磁力で接点を動かして交流の負荷を開閉する。接点は擦り減り、切り替えのたびに火花と音が出る。
**ソリッドステートリレー (SSR)** は、接点の代わりにトライアック (7-13) で交流を開閉し、入力と出力の間を光でつなぐ。

- 入力は LED。LED を光らせると、同じパッケージの中の**フォトトライアック** (光で点くトライアック) が ON になる。
  入力と出力の間は電気的に絶縁されていて (MOC3021 の資料では 5,000 V<sub>rms</sub>)、マイコンの側に交流の電圧が回り込まない
- フォトトライアックの電流は小さい (資料のピーク 1 A は 1 ms の繰り返しの値) ので、ゲートの感度の高い外のトライアック (7-13 の Z0103MA) のゲートを点けるのに使う。
  負荷の電流は外のトライアックが流す
- トライアックは、点いたら電流が 0 になるまで切れない。**入力を切っても、出力は交流の次のゼロクロス (電圧と電流が 0 になる所) まで ON のまま**残る。
  入力を入れた瞬間にはすぐ点く (MOC3021 はゼロクロスを待たない型。待つ型は MOC3041 など)

この題では、7-13 と同じ 12 V の AC アダプタと負荷 RL を使い、AD3 の W1 の 4 Hz の方形波で SSR を開閉して、入力と負荷の電圧のずれを見る。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/07-power/circuit/14-ssr.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 MOC3021 と Z0103MA のソリッドステートリレー (入力は W1)
parts:
  VCC: vcc 4.4,1.4 5V
  R1: resistor 4.4,1.4 4.4,2.8 180
  U1A: led 4.4,2.8 4.4,4
  Q1: nmos-e 4.4,4.81 2N7000
  W1: square 1.2,5 1.2,6.6 l=$\mathrm{W1}$
  G1: ground 1.2,6.6
  G3: ground 4.4,6.6
  TR1: triac 9.6,2.8 9.6,5.2 Z0103MA
  R2: resistor 12.8,2 12.8,3.2 330
  U1B: triac 12.8,3.2 12.8,4.4
  RGK: resistor 12.8,4.8 12.8,6 1k
  RL: resistor 14,2 15.6,2 220
  M2: voltmeter 14,3.4 15.6,3.4 l=$\mathrm{CH2}$
  V1: sine 17,2 17,6 l=$\mathrm{AC}$
  G4: ground 9.6,6.6
wires:
  - 4.4,4 -- Q1.D
  - Q1.S -- 4.4,6.6
  - 1.2,5 -| Q1.G
  - 9.6,2 -- 9.6,2.8
  - 9.6,2 -- 12.8,2 -- 14,2
  - 15.6,2 -- 17,2
  - 14,2 -- 14,3.4
  - 15.6,2 -- 15.6,3.4
  - 12.8,4.4 -- 12.8,4.8
  - TR1.g |- 12.8,4.8
  - 9.6,5.2 -- 9.6,6
  - 9.6,6 -- 9.6,6.6
  - 9.6,6 -- 12.8,6 -- 17,6
notes:
  - arrow 5.2,3.4 11.4,3.7 red
  - text 7.1,2.9 center: U1 MOC3021 (光でつながる)
  - text 8.8,2.4: MT2
  - text 8.8,5.6: MT1
style:
  grid: on
  pitch: 1.2
```

</details>

- 入力: AD3 の V+ (5 V) から R1 (180 Ω (オーム)) を通して U1 の LED (U1A) に電流を流し、Q1 (2N7000) で開閉する。LED の電流は (5 − 1.15) V ÷ 180 Ω ≈ 21 mA
  (1.15 V は LED の順方向電圧の典型)。MOC3021 の LED を確実に点ける電流 I<sub>FT</sub> は最大 15 mA で、資料は I<sub>FT</sub> の最大と絶対最大 50 mA の間で使うよう勧めている
- AD3 の W1 は 10 mA ほどしか出せないので、LED を W1 でじかに光らせず、Q1 を通して V+ から流す (7-2・7-7 と同じローサイドのスイッチ)
- 出力: U1 のフォトトライアック (U1B、6 番と 4 番) が、R2 (330 Ω) を通して MT2 から TR1 のゲートへ電流を流す。RGK (1 kΩ) はゲートと MT1 の間の抵抗で、
  U1 が OFF の間にゲートに誘導される電流を逃がして、TR1 が誤って点くのを防ぐ。U1B の図のゲートは光で、つなぐピンは無い
- R2 は、U1 が点いた瞬間のゲートの電流のピークを抑える。各半周期の始めに MT2 が数 V まで上がった所で点くので、ピークは数 mA (LTspice で 2.6 mA)
- **この題の図は、AC の側の共通 (MT1) を AD3 の GND と共通にしている**。AD3 の Scope で両方を見るためで、本来の SSR は入力と出力を絶縁して使う。
  AC100 V を開閉する SSR を自作するときは、この教科書の範囲の外になる

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/07-power/breadboard/14-ssr.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 MOC3021 で Z0103MA を点ける (上が AC の側、下が入力の側)
board: half
parts:
  U1: dip6 @ e10 MOC3021
  R1: resistor j10 +b10 180
  Q1: transistor h13(D) h14(G) h15(S) 2N7000
  TR1: triac b16(T2) b17(G) b18(T1) Z0103MA cap=above:4,0
  R2: resistor c10 c16 330
  RGK: resistor e17 e21 1k
  RL: resistor d16 d24 220 cap=above
  ADS:
    type: device
    at: top
    label: AD3 (Scope 2)
    pins: [2-, 2+]
  ACA:
    type: device
    at: top
    label: AC アダプタ 12V (交流出力)
    pins: [AC1, AC2]
  ADW:
    type: device
    at: bottom
    label: AD3 (V+・W1・Scope 1)
    pins: [V+, GND, 1-, 1+, W1]
wires:
  - ACA.AC2 -- -t28 black
  - ACA.AC1 -- a24 orange
  - a12 -- a17 orange
  - a18 -- -t18 black
  - a21 -- -t21 black
  - i11 -- i13 white
  - j15 -- -b15 black
  - -t30 -- -b30 black
  - ADS.2+ -- e24 yellow
  - ADS.2- -- e16 green
  - ADW.V+ -- +b6 red
  - ADW.GND -- -b8 black
  - ADW.W1 -- j14 yellow
  - ADW.1+ -- i14 blue
  - ADW.1- -- -b12 black
```

</details>

- U1 (MOC3021、DIP-6) は 10〜12 列で、溝をまたぐ。下の段が入力 (f10 が 1 番 A、f11 が 2 番 K、f12 が 3 番 NC)、上の段が出力 (e10 が 6 番、e11 が 5 番 (IC の中でチップの基板につながるピンで、どこにもつながない)、e12 が 4 番)。
  資料のピンの並び (1 アノード・2 カソード・3 NC・4 主端子・5 基板・6 主端子) で確かめる
- 入力の側 (下のブロック): 下の + レールが AD3 の V+ (5 V)、下の − レールが AD3 の GND。R1 は + レールから 1 番 (10 列) へ。2 番 (11 列) から白の線で Q1 のドレイン (13 列) へ。
  Q1 (2N7000) は、ドレインを左にするため印字面を奥に向けて挿す (左から D・G・S で 13・14・15 列。7-2 と同じ向き)。G (14 列) に W1 (黄) と Scope の 1+ (青)、S (15 列) は − レールへ。
  **実物で確かめる: onsemi の 2007 年版の図は S G D、2022 年版の表は D G S で食い違う。この教科書の図のピンの名前は 2007 年版 (S G D) に従う。実物はテスタで確かめる**
- Q1 のゲートのプルダウンは省いた (W1 をいつもつないでおくため。W1 を外すときは先に V+ を切る。外したまま V+ を入れると、ゲートが浮いて LED が点くことがある)
- 出力の側 (上のブロック): 上の − レールが AC の片側 (AC2) で、MT1 の側。TR1 は 16・17・18 列 (16 列 T2 = MT2、17 列 G、18 列 T1 = MT1)。
  **TO-92 のトライアックはピンの並びが作る会社で違う** (7-13 と同じ注意)。18 列は − レールへ
- R2 は U1 の 6 番 (10 列) から MT2 (16 列) へ。U1 の 4 番 (12 列) から橙の線で TR1 のゲート (17 列) へ。RGK はゲート (17 列) から 21 列 (− レール) へ
- RL は MT2 (16 列) から 24 列へ、24 列に AC の片側 (AC1、橙)。Scope の 2+ (黄) を 24 列 (`e24`)、2− (緑) を 16 列 (`e16`) に当て、RL の両端の電圧を差動で読む
- 上下の − レールは 30 列でつなぐ (AC の共通と AD3 の GND を共通にする。回路図の注意)。ブレッドボードの範囲 (定常 12 V・ピーク 20 V 以下、1 穴 200 mA) の内側

## 計器の設定

計器は Analog Discovery 3 の V+ (入力の LED の電源)、W1 (SSR を開閉する信号) と Scope (W1 と負荷の電圧)。
入力を切ってから出力が切れるまでの遅れは時間の波形で見る。Supplies の V+ は 5 V (LED に 21 mA。USB 給電の目安 (2 レールで 1 W、5 V で 200 mA) の内側)。
W1 は Simple の Square、Frequency 4 Hz、Amplitude 2.5 V、Offset 2.5 V (0〜5 V)、Symmetry 50 % (125 ms ON・125 ms OFF)。
Scope は 1+ を Q1 のゲート (W1)、2+・2− を RL の両端にして、CH1 を 2 V/div、CH2 を 10 V/div、20 ms/div。トリガは CH1 の立ち上がり。
AC の周期と W1 の周期は揃っていないので、図3 の負荷の波の位相は 1 回ごとに変わる。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/07-power/scope/14-ssr.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 W1 (CH1) を切っても負荷 (CH2) は次のゼロクロスまで流れる
time: 20ms/div
trigger: ch1 rising 2.5V at -3div
ch1: {wave: pulse 4Hz 2.5V offset 2.5V duty 50%, range: 2V/div, position: 1div}
ch2: {wave: "= 16.97V * sin(2 * pi * 50Hz * t - 0.9425) * step(t) * step(133ms - t) * step(0.9823 - cos(2 * pi * 100Hz * (t - 3ms) - 0.1885))", range: 10V/div, position: -2div}
cursors: [125.5ms, 133.5ms]
measure: [vmax, vmin, freq]
```

</details>

図3 は理想の形で、点いている間の TR1 の電圧 (約 0.8 V) は 0 V として描いた。AC は 3 ms・13 ms・… がゼロクロスになるように置いた (図の都合)。

- t = 0 で W1 が H になると、その瞬間に TR1 が点き、負荷に AC が掛かる (MOC3021 はゼロクロスを待たない)
- ON の間は、各半周期の始めに MT2 が数 V になるまで点かないので、ゼロクロスの直後に 0.5〜0.7 ms の切れ目ができる (位相で 9〜12°)
- **W1 が 125 ms で L になっても (X1 はその直後)、負荷の電流は 133 ms のゼロクロスまで流れ続ける (X2 はその直後で 0 V)**。遅れは 0〜10 ms (50 Hz の半周期) のどこかで、
  入力を切った瞬間の AC の位相で決まる。60 Hz なら 0〜8.3 ms

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| U1 | フォトトライアックカプラ (DIP-6、ゼロクロスを待たない型) | MOC3021 (I<sub>FT</sub> 最大 15 mA、V<sub>DRM</sub> 400 V、絶縁 5,000 V<sub>rms</sub>) |
| TR1 | トライアック (感度の高いゲート、TO-92) | Z0103MA (7-13 と同じ) |
| Q1 | N チャネル MOSFET | 2N7000 |
| R1 | 抵抗 (LED の電流) | 180 Ω (21 mA) |
| R2 | 抵抗 (ゲートの電流の制限) | 330 Ω |
| RGK | 抵抗 (ゲートと MT1 の間) | 1 kΩ |
| RL | 抵抗 (負荷、2 W) | 220 Ω (全部 ON で 0.65 W) |
| — | 電源 | 入力は Analog Discovery 3 の V+ (5 V、21 mA)。出力は 12 V の AC アダプタ (出力が交流のトランス式。7-13 と同じ) |
| — | 信号源・計器 | Analog Discovery 3 の W1 (0〜5 V、4 Hz) と Scope (1+ = Q1 のゲート、2+・2− = RL の両端) |

## 見るべき値

表の値は計算値と LTspice の値で、実測ではない (トライアックとフォトトライアックは 7-13 と同じ形の仮定のモデル)。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| LED の電流 (R1 の電圧 ÷ 180 Ω) | 約 21 mA (LTspice 18.5 mA) | I<sub>FT</sub> の最大 15 mA より多く、絶対最大 50 mA より少ない |
| W1 が H の間の負荷の電圧 (RMS) | 約 11.3 V | ゼロクロスの直後の切れ目と TR1 の降下のぶん、12 V より少し小さい |
| ON の間の負荷の電流のピーク | 約 73 mA | (17 − 0.8) V ÷ 220 Ω |
| ゼロクロスから点くまで | 0.5〜0.7 ms (9〜12°) | MT2 が数 V になって、R2 と RGK を通るゲートの電流が足りた所で点く |
| W1 を L にしてから負荷が切れるまで | 0〜10 ms (図3 では 7.7 ms) | トライアックは電流が 0 になるまで切れない |
| W1 を H にしてから負荷が点くまで | ほぼ 0 | ゼロクロスを待たない型 (MOC3021) |
| 入力 (AD3 の V+ と GND) と AC の側の間の抵抗 (回路から外した U1 で) | テスターで測れないほど大きい | 光でつながっていて、電気は絶縁されている |

## LTspice での確かめ

`sim/14-ssr.cir` で図1 を回した。TR1 は 7-13 と同じ 2 組のサイリスタのモデル、U1 の出力も同じ形で、LED の電流の 1/10 を両方の組へ送る (光で点く、の仮定)。
LED と 2N7000 のモデルも仮定で、実測ではない。AC は 12 V 実効値・50 Hz、W1 は 4 Hz。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| LED の電流 | 約 21 mA | 18.5 mA | 近い (モデルの LED の順方向電圧が 1.3 V ほどで、2N7000 の降下もある) |
| 負荷の電圧 (W1 が H の間の RMS) | 約 11.3 V | 11.28 V | 合う |
| 負荷の電流のピーク | 約 73 mA | 73.5 mA | 合う |
| ゼロクロスから点くまで (正 / 負の半周期) | 0.5〜0.7 ms | 0.69 ms (3.65 V) / 0.51 ms (−2.72 V) | 本文の値は LTspice の読み |
| W1 を L にしてから負荷が切れるまで | 図3 で 7.7 ms | 7.65 ms (132.65 ms で電流が 5 mA を切る) | 合う |
| W1 を H にした瞬間 | すぐ点く | 250.0 ms (W1 の立ち上がり) で点く (13.7 V のとき) | 合う |
| U1 を通るゲートの電流のピーク | 数 mA | 2.6 mA | 合う (フォトトライアックの 1 A の内側) |

</details>

## 出典

自作。

参考: [Lite-On MOC3020〜MOC3023 のデータシート](https://datasheets.pl/elementy_czynne/optocouplers/MOC3020.pdf)、[ソリッドステートリレー (Wikipedia)](https://ja.wikipedia.org/wiki/ソリッドステートリレー)、[Solid-state relay (Wikipedia)](https://en.wikipedia.org/wiki/Solid-state_relay)
