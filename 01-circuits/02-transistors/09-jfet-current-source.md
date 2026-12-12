---
book: circuits
chapter: 2
id: 2-9
title: JFET の定電流
tier: 100
board: BB
source: 自作
---

# 2-9 JFET の定電流

接合型 FET (JFET) は、2-5 の MOSFET と同じくゲート・ドレイン・ソースの 3 ピンで、
ゲートに電流をほぼ流さない部品。MOSFET と違い、ゲートに電圧をかけないとき (V<sub>GS</sub> = 0)
に最も多く電流が流れ (この電流を I<sub>DSS</sub> と呼ぶ)、ゲートをソースより低くするほど電流が減る。
ゲートをソースより V<sub>GS(off)</sub> だけ低くすると、電流は止まる。

この性質を使い、**ソースに抵抗 1 本を足してゲートを直接 GND に落とす**だけで、電源電圧が変わっても
ほぼ一定の電流を流し続ける 2 端子の定電流素子 (定電流ダイオード) になる。2-7 の
カレントミラーより部品の少ない定電流の作り方。この題では電流を計算で決め、可変の電源で電源電圧を振って、電流が変わらない範囲を確かめる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/02-transistors/circuit/09-jfet-current-source.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 JFET のセルフバイアスで定電流を作る
parts:
  V1: vsource 1,1 1,4 5
  G0: ground 1,4
  D1: led 4,1 4,3
  J1: njfet 4,4
  G1: ground 3,5
  RS: resistor 4,5 4,7 470
  G2: ground 4,7
wires:
  - 1,1 -- 4,1
  - 4,3 -- J1.D
  - 3,5 |- J1.G
  - J1.S -- 4,5
style:
  grid: on
  pitch: 1.2
```

</details>

図1 の `J1` のゲートは `G1` で直接 GND に落としてある。ソースが `RS` を通して
GND から浮くと、ゲート-ソース間には **V<sub>GS</sub> = −I<sub>D</sub> × RS** の
逆バイアス (ゲートをソースより低くする向きの電圧) がかかり、これが FET 自身の電流を絞る (セルフバイアス)。
J1 は 2SK30A の Y ランク (I<sub>DSS</sub> が 1.2〜3.0 mA の組) を想定するが、**同じランクでも個体差が大きく**、
V<sub>GS(off)</sub> の絶対値は 1 V 台前半から 2.5 V 程度までばらつく。5 V では
ドレイン電圧が 5 − V<sub>F</sub> = 3.0 V しかなく、V<sub>GS(off)</sub> の絶対値が大きい個体を挿すと
定電流領域を保てなくなる (後述)。そこで**組む前に実際の J1 の
V<sub>GS(off)</sub> を測り、絶対値がおよそ 1.5 V 以下の個体を選ぶ**前提で、
代表値として I<sub>DSS</sub> = 1.5 mA、V<sub>GS(off)</sub> = −1.5 V とする
(計算値、選別した個体の目安)。RS は 1 kΩ (キロオーム) だと電流が約 0.57 mA と小さく LED が暗いので、
**470 Ω に下げて**明るさを確保した。

- ショックレーの式 I<sub>D</sub> = I<sub>DSS</sub>(1 − V<sub>GS</sub>/V<sub>GS(off)</sub>)<sup>2</sup>
  と V<sub>GS</sub> = −I<sub>D</sub>×RS を連立して解くと、RS = 470 Ω のとき
  **I<sub>D</sub> ≈ 0.82 mA**、V<sub>GS</sub> ≈ **−0.39 V** (計算値)
- ドレイン-ソース間の最小電圧: V<sub>DS(min)</sub> =
  V<sub>GS</sub> − V<sub>GS(off)</sub> ≈ −0.39 − (−1.5) ≈ **1.11 V**。V<sub>DS</sub> がこれより大きい間は、
  ドレイン電圧を上げても電流がほとんど増えない (ピンチオフ。定電流領域とも呼ぶ)
- LED (V<sub>F</sub> ≈ 2.0 V) をつないだときのドレイン電圧は 5 − 2.0 = 3.0 V、
  ソース電圧は I<sub>D</sub>×RS ≈ 0.39 V、V<sub>DS</sub> ≈ **2.61 V** — 最小値
  1.11 V との差、つまり余裕は約 **1.5 V** (計算値)
- この余裕は「ドレイン電圧 3.0 V (固定) − V<sub>GS(off)</sub> の絶対値」で決まり、
  **RS を変えても動かない** (RS はドレイン電流だけを決める)。選別せず
  V<sub>GS(off)</sub> = −2.5 V の個体を挿すと、余裕は 3.0 − 2.5 = **約 0.5 V** まで薄くなり、
  ばらつきでピンチオフを割り込みかねない

電源電圧を 5 V から 7 V や 9 V に変えても、V<sub>DS</sub> が最小値を超えている
限り I<sub>D</sub> はほぼ 0.82 mA のまま — **1-1 の「抵抗 1 本で電流を決める」
方法は電源電圧で電流が変わったが、JFET のセルフバイアスは電源電圧にほぼ無関係**。

## 実体配線図

電源は Analog Discovery 3 (AD3) の Supplies の +5 V。電流は約 0.8 mA で、1 穴 200 mA の範囲と、USB 給電の Supplies の目安 (2 レールで 1 W、5 V で 200 mA) に収まる。
RS の両端の電圧は AD3 の Scope の 1+ / 1− を電圧計として当てて読む (÷470 Ω で I<sub>D</sub>。テスターの DCV でもよい)。
直流の電流・電圧だけを見るので、オシロの波形の図は付けない。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/02-transistors/breadboard/09-jfet-current-source.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 JFET の定電流を組む (Scope 1+ / 1− を RS の両端へ)
# 上の赤いレール = +5V、青いレール = GND
board: half
parts:
  PS:
    type: device
    at: top
    label: AD3 Supplies 5V
    pins: [V+, GND]
  SC:
    type: device
    at: top
    label: AD3 Scope (DC 電圧計)
    pins: [1+, 1-]
  D1: led b7(A) b12(K) red i=0.82mA vf=2.0V
  J1: transistor e10(S) e11(G) e12(D) 2SK30A
  RS: resistor a10 -t10 470
wires:
  - PS.V+ -- +t1 red
  - PS.GND -- -t2 black
  - +t7 -- a7 red
  - a11 -- -t11 black
  - SC.1+ -- c10 orange
  - SC.1- -- -t14 black
```

</details>

- J1 を e10 (S)・e11 (G)・e12 (D) に挿す。2SK30A (TO-92) は、平らな面を手前に、ピンを下に向けて、左から S (ソース)・G (ゲート)・D (ドレイン) の順。出典は東芝の 2SK30ATM のデータシート (1997-04-10 版) のピンの図で、1 番 SOURCE、2 番 GATE、3 番 DRAIN。同じ並びで別のメーカーの品が出ることもあるので、買った品のデータシートも見る
- D1 (LED) のアノードを b7、カソードを b12 (ドレインの列) に挿す。+5 V は赤の線 `+t7 → a7`
- RS (470 Ω) はソースの列 10 の `a10` から GND のレールへ立てて挿す。ゲート (列 11) は黒の線 `a11 → -t11` で直接 GND へ
- Scope の 1+ (橙) をソースの列 10 (`c10`)、1− (黒) を GND のレールへ。読みが RS の電圧 (約 0.4 V)

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| J1 | N チャネル JFET | 2SK30A (Y ランク、V<sub>GS(off)</sub> の絶対値 1.5 V 以下を選別)、代表値 I<sub>DSS</sub> = 1.5 mA、V<sub>GS(off)</sub> = −1.5 V |
| RS | 抵抗 (1/4 W) | 470 Ω |
| D1 | LED (赤、5 mm) | V<sub>F</sub> ≈ 2.0 V |
| — | 電源 | 5 V (AD3 の Supplies の V+) |
| — | 計器 | AD3 の Scope 1+ / 1− (RS の電圧を読む) |
| — | 可変の定電圧電源 (あれば) | 0〜12 V、電流制限 20 mA ほど。次の節で電源の電圧を振るときだけ使う |

## 可変の定電圧電源で電源の電圧を振る

可変の定電圧電源 (安定化電源、0-6) があれば、5 V の USB の代わりにつなぎ、
**電源の電圧を変えても電流が変わらないか**を確かめる。「どこまで下げると
定電流でなくなるか」も分かる。

1. 電源を 0 V、電流制限を 20 mA ほどにしてから回路につなぐ
2. RS の両端にテスターを当て (÷470 Ω で電流)、電源を 12 V → 9 V → 7 V → 5 V →
   4 V → 3.5 V → 3 V → 2.5 V と下げながら読む
3. 電流が落ち始めた電源の電圧を書き留める。そこから V<sub>F</sub> と RS の電圧を
   引いた値が、この個体の V<sub>DS(min)</sub> (定電流を保てる最小の電圧)

| 電源の電圧 | LED の電流 (計算値) | V<sub>DS</sub> | 状態 |
| --- | --- | --- | --- |
| 12 V | 0.82 mA | 9.6 V | 定電流 (J1 の発熱は約 8 mW で問題ない) |
| 9 V | 0.82 mA | 6.6 V | 定電流 |
| 5 V | 0.82 mA | 2.6 V | 定電流 (この題の既定) |
| 4 V | 0.82 mA | 1.6 V | 定電流 |
| 3.5 V | 0.82 mA | 1.1 V | 定電流の下限ぎりぎり (V<sub>DS(min)</sub> ≈ 1.1 V) |
| 3 V | 0.73 mA | 0.7 V | 定電流が崩れ始める (J1 が線形領域に入る) |
| 2.5 V | 0.44 mA | 0.3 V | 電流が電源の電圧につれて減る — ただの抵抗に近い |
| 2 V 以下 | ほぼ 0 | — | LED の V<sub>F</sub> に届かない |

- 計算は LED の V<sub>F</sub> を 2.0 V で一定とした理想の値。実物は電流が減ると
  V<sub>F</sub> も下がるので、落ち始めはなだらかになる。また JFET は
  V<sub>DS</sub> が大きいほど電流がわずかに増える (チャネル長変調) ので、12 V では
  5 V より数 % 多く読めることがある
- **下限の電圧は V<sub>F</sub> + RS の電圧 + V<sub>DS(min)</sub> ≈ 2.0 + 0.4 + 1.1 = 3.5 V**。
  選別していない個体 (I<sub>DSS</sub> = 3 mA、V<sub>GS(off)</sub> = −2.5 V とすると) なら、
  電流は約 1.5 mA に増え、V<sub>DS(min)</sub> は 1.8 V ほどに上がって、下限は 4.5 V 前後
- 1-1 の抵抗 1 本の回路では、電流は電源の電圧にほぼ比例して変わる。

## 見るべき値

| 測る所 | 期待する値 (計算値、個体差あり) | 分かること |
| --- | --- | --- |
| RS の両端の電圧 (÷470 Ω で I<sub>D</sub>) | 約 0.4 V (I<sub>D</sub> ≈ 0.8 mA) | ソース電流がそのまま LED の電流になる |
| V<sub>GS</sub> (ゲート-ソース間) | 約 −0.4 V | JFET 自身がこの逆バイアスで電流を絞っている |
| 電源電圧を 5 V→9 V に変えたときの LED の電流 | ほとんど変わらない (V<sub>DS</sub> の余裕が増えるだけ) | 電源電圧に対する定電流性。下限まで振る実験は前の節 |
| RS を 220 Ω に替えたときの電流 | 約 1.1 mA 前後に増える (計算値、余裕度は変わらない) | RS はドレイン電流だけを動かし、V<sub>DS</sub> の余裕は変えない |

## LTspice での確かめ

`sim/09-jfet-current-source.cir` で図1 を過渡解析し、電源の電圧を 2 V から 12 V に振って LED の電流を読んだ。
J1 は SPICE の JFET の代用モデル (I<sub>DSS</sub> = 1.5 mA、V<sub>GS(off)</sub> = −1.5 V、チャネル長変調 λ (ラムダ) = 0.01 は仮定で、実測ではない)。
LED は V<sub>F</sub> が約 1.5 V (1 µA (マイクロアンペア))・約 2.0 V (8.5 mA) になる仮定のモデル。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 5 V での I<sub>D</sub> (RS = 470 Ω) | 約 0.82 mA | 0.84 mA | 合う |
| 5 V での V<sub>GS</sub>・V<sub>DS</sub> | 約 −0.39 V・約 2.61 V | −0.39 V・2.73 V | 合う (LED の V<sub>F</sub> が 1.9 V ほど) |
| 3.5 V・4 V での電流 | 0.82 mA (下限ぎりぎり) | 0.83 mA | 合う |
| 3 V での電流 | 0.73 mA | 0.78 mA | 近い (LED の V<sub>F</sub> が電流で下がる分、V<sub>DS</sub> が増える) |
| 2.5 V・2 V での電流 | 0.44 mA・ほぼ 0 | 0.55 mA・0.20 mA | 近い (LED のモデルは 1 µA で 1.5 V。本文の「V<sub>F</sub> = 2.0 V 一定」より緩やか) |
| 12 V での電流 (5 V 比) | 数 % 多い | 0.87 mA (+4%) | 合う |
| RS = 220 Ω の電流 | 約 1.1 mA | 1.08 mA | 合う |
| 選別しない個体 (I<sub>DSS</sub> = 3 mA、V<sub>GS(off)</sub> = −2.5 V) の 5 V での電流・下限 | 約 1.5 mA・4.5 V 前後 | 1.55 mA・4.5 V あたりから下がる (4 V で 1.49 mA、3 V で 1.03 mA) | 合う |

</details>

## 出典

自作。

参考: [JFET (Wikipedia)](https://ja.wikipedia.org/wiki/JFET)、[定電流源 (Wikipedia)](https://ja.wikipedia.org/wiki/定電流源)、[Lessons in Electric Circuits Vol. III 第 5 章 Junction field-effect transistors](https://www.ibiblio.org/kuphaldt/electricCircuits/Semi/SEMI_5.html)
