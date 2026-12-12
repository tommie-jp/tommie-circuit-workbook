---
book: circuits
chapter: 8
id: 8-9
title: 水位・土壌湿度 (電極)
tier: 100
source: 自作
board: BB
era: 古
---

# 8-9 水位・土壌湿度 (電極)

水に浸かったら (または土が湿ったら) LED が点く回路を作る。
2 本の裸の電極を水や土に挿すと、電極間の抵抗は、水分が多いほど小さくなる
(水道水や土に含まれるイオンが電流を通すため)。8-1 の CdS と同じ分圧の
考え方で、電極間の抵抗を電圧に変えられる。水位センサーなら水面の高さに
電極を並べ、土壌湿度センサーなら土に挿すだけで、同じ回路で両方に使える。
電極は、ステンレスの線や、被覆をむいた銅線でよい。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/08-sensors/circuit/09-water-level-electrodes.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 電極間の抵抗が下がるとトランジスタが ON になる
parts:
  VCC: vcc 2,3 5V
  RS: resistor-var 2,3 2,5
  R1: resistor 2,5 2,7 10k
  G1: ground 2,7
  Q1: npn 5,5 2SC1815
  VCC: vcc 3,2 5V
  R2: resistor 3,2 5,2 330
  D1: led 5,2 5,4
  G2: ground 5,6
wires:
  - 2,5 -- Q1.B
  - 5,4 -- Q1.C
  - Q1.E -- 5,6
style:
  grid: on
  pitch: 1.2
```

</details>

- RS は 2 本の電極間 (水や土) の抵抗で、図1 では値の変わる抵抗の記号で表した。R1 (固定 10 kΩ (キロオーム)) との分圧の中点が、
  Q1 のベースにつながる。電極間の抵抗が下がる (水分が増える) ほど、中点の電圧は
  +5 V に近づく。Q1 の V<sub>BE</sub> (約 0.7 V) を超えると ON になって、
  D1 が点く。8-1 の CdS と上下は逆だが、同じ考え方だ
- 電極に直流を流しっぱなしにすると、電気分解で電極が少しずつ溶けたり (電食)、
  電極の表面に酸化物が付いて抵抗が変わったりする。この図は
  簡単さを優先した直流方式で、市販の安い水位センサー基板も同じ方式が多いが、
  長い間つけっぱなしにする用途には向かない。ちゃんとした製品は、交流や
  パルスで駆動して直流の成分をゼロに近づける (555 やマイコンで数百 Hz の
  方形波を電極に送り、整流して読む) ことで、電食を避ける
- 電極の間隔と水質 (含まれるイオンの量) で抵抗の絶対値は大きく変わるので、
  R1 の値は実測して電極に合わせて選び直すとよい

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/08-sensors/breadboard/09-water-level-electrodes.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 電極と分圧、トランジスタ、LED を組む
board: half
parts:
  AD:
    type: device
    at: top
    label: Analog Discovery 3 (Supplies)
    pins: [V+, GND]
  ELEC:
    type: device
    at: top
    label: 電極 (水・土に挿す 2 本)
    pins: [E1, E2]
  R1: resistor b6 b10 10k
  Q1: transistor h6(B) h7(C) h8(E) 2SC1815
  R2: resistor i12 i16 330
  D1: led g16(A) g7(K) red i=9mA vf=2.0V
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - +t30 -- +b30 red
  - -t29 -- -b29 black
  - ELEC.E2 -- +t20 red
  - ELEC.E1 -- a6 yellow
  - a10 -- -t10 black
  - e6 -- f6 green
  - j8 -- -b8 black
  - j12 -- +b12 red
```

</details>

- 5 V の電源は Analog Discovery 3 (AD3) の Supplies の V+ (WaveForms で 5 V にして出力を入れる)。V+ を上の + レール、GND を上の − レールへつなぎ、右端の 2 本で下のレールへ渡す
- 電極はブレッドボードに挿さず、片方 (E2、赤の線) を + レールへ、もう片方 (E1、黄の線) を 6 列へつなぐ。6 列が RS と R1 の分圧の中点で、R1 (6→10 列) の右端 (10 列) は黒の線で − レールへ落とす。緑の線で 6 列を下のブロックの Q1 のベース (6 列) へ渡す
- Q1 (2SC1815) は、平らな面を手前にして見ると左から E・C・B と並ぶ。図2 では丸い面を奥に向けて挿し、左から B (6 列)・C (7 列)・E (8 列) になるので、図のピンの名前と実物のピンを突き合わせる。エミッタ (8 列) は黒の線で − レールへ
- R2 (12→16 列) の左端 (12 列) は赤の線で + レールへ。右端 (16 列) が D1 のアノード、D1 のカソード (7 列) が Q1 のコレクタ。LED は長いピンがアノード (16 列側)
- 電流は、D1 が点いているとき約 9 mA、分圧に流れるのは水道水のとき 5 V ÷ 12 kΩ ≈ 0.4 mA。合計しても USB 給電の AD3 の Supplies の目安 (2 レールで 1 W、5 V で 200 mA) と、ブレッドボードの 500 mA の内側に収まる。5 V の直流で、電極にも触れる水にも危険な電圧は掛からない (電食を避けるため通電は実験の間だけにする)

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| RS | 電極 (2 本、水や土に挿す) | 抵抗値は水分・水質で大きく変わる (目安は下表) |
| R1 | 抵抗 | 10 kΩ |
| Q1 | NPN トランジスタ | 2SC1815 |
| R2 | 抵抗 | 330 Ω |
| D1 | LED (赤) | V<sub>F</sub> ≈ 2.0 V |
| — | 電源 | 5 V (AD3 の Supplies の V+。約 9 mA) |
| — | 計器 | Analog Discovery 3 の Supplies (V+ = 5 V)。中点の電圧はテスター |

## 計器の設定

計器は Analog Discovery 3 の Supplies (V+ = 5 V) だけを使い、分圧の中点の電圧はテスターで読む。この題はオシロの図を付けない — 見るのは電極間の抵抗で決まる直流の電圧で、時間で変わらない量だけなので、テスターの読み値で足りるため。

## 見るべき値

表の値は計算値と目安。電極間の抵抗は、水道水で数 kΩ、乾いた土で数 MΩ という
代表的な目安を使った (電極の間隔・面積、水質で大きく変わる)。
中点の電圧は 5 V × 10 kΩ / (R<sub>S</sub> + 10 kΩ) で、Q1 をつながないときの値。Q1 が ON になると、約 0.7 V に抑えられる。
電極間の抵抗は、回路から外してテスターの抵抗レンジで測れる (測る間も電極は少しずつ電食する)。

| 状態 | 電極間の抵抗 (目安) | 分圧の中点の電圧 | Q1 と LED |
| --- | --- | --- | --- |
| 乾いている | 約 1 MΩ 以上 | 約 0.05 V 以下 | OFF (消灯) |
| 湿った土 | 約 50 kΩ | 約 0.8 V | 切り替わる付近 |
| 水道水に浸す | 約 2 kΩ | 約 4.2 V | ON (点灯) |
| 塩水に浸す (イオンが多い) | 数百 Ω 以下 | 約 4.9 V | ON (しっかり点灯) |

この教科書では、実験のときだけ通電し、使い終わったら電源を切る。
長時間つけっぱなしにしなければ、直流駆動でも電食の影響を小さくできる。

## LTspice での確かめ

`sim/09-water-level-electrodes.cir` で、電極間の抵抗 R<sub>S</sub> を 300 Ω / 2 kΩ / 50 kΩ / 1 MΩ に振って図1 を直流で解いた。Q1 は 2SC1815 の代用モデル、LED は 1-1 と同じ仮定のモデル (実測ではない)。

<details><summary>結果の表</summary>

| R<sub>S</sub> | 本文の中点 (Q1 を付けない値) | LTspice の中点 (Q1 あり) | LED の電流 (LTspice) | 判定 |
| --- | --- | --- | --- | --- |
| 1 MΩ (乾いている) | 約 0.05 V | 0.05 V | 0 | 合う (OFF) |
| 50 kΩ (湿った土) | 約 0.8 V | 0.68 V | 4.5 mA | 合う (切り替わる付近) |
| 2 kΩ (水道水) | 約 4.2 V | 0.78 V | 8.8 mA | 合う (ON。Q1 が 0.7 V 台に押さえる) |
| 300 Ω (塩水) | 約 4.9 V | 1.14 V | 8.8 mA | 合う (ON。ベースに 14 mA 流れ、r<sub>bb′</sub> で V<sub>BE</sub> が 1.1 V まで上がる) |

</details>

「Q1 を付けない値」は 5 V × 10 kΩ / (R<sub>S</sub> + 10 kΩ) の算術。300 Ω のようにベース電流が大きい場合は、実際には R<sub>S</sub> に直列に抵抗を入れて電流を制限する。

## 出典

自作。

参考: [Level sensor (Wikipedia)](https://en.wikipedia.org/wiki/Level_sensor)
