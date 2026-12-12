---
book: circuits
chapter: 2
id: 2-5
title: MOSFET スイッチ (2N7000、ロジックレベル)
tier: 50
source: 自作
era: 今
board: BB
reviewed: 2026-12-05
---

# 2-5 MOSFET スイッチ (2N7000、ロジックレベル)

MOSFET はゲートに電圧をかけるだけでオン・オフするスイッチ。ピンは 3 本で、ゲート (G)・
ドレイン (D)・ソース (S) と呼ぶ。BJT (2-1〜2-4 で使ったバイポーラトランジスタ) のベース・コレクタ・エミッタに当たる。
ゲートとソースの間に電圧をかけるとドレインからソースへ電流が流れ、ゲートには電流がほとんど
流れない (BJT のようなベース電流が要らない)。

2N7000 は**ロジックレベル**の MOSFET、つまりロジック回路の電圧 (5 V) をゲートにかけるだけで
十分にオンにできる MOSFET である。マイコンの出力で直接駆動できるのが利点。ただし 3.3 V の
マイコンでは、個体によってオンが浅くなる (しきい値が最大 3 V のため。下の計算)。
この題では、スイッチでゲートを 0 V と 5 V に切り替えて LED を点け、2-1 の BJT のスイッチと比べる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/02-transistors/circuit/05-mosfet-switch.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 2N7000 でスイッチする (CH2 でゲート、CH1 でドレインを見る)
parts:
  VCC: vcc 4,2 5V
  R1: resistor 7,2 7,4 330
  D1: led 7,4 7,5
  Q1: nmos-e 7,5.8
  SW: switch 4,2 4,3.6
  RG: resistor 4,3.6 4,5.4 220
  RPD: resistor 4,6 4,8 100k
  G2: ground 4,8
  G3: ground 7,7
  M2: voltmeter 2,5.4 2,8 l=$\mathrm{CH2}$
  G4: ground 2,8
  M1: voltmeter 10,5 10,7 l=$\mathrm{CH1}$
  G5: ground 10,7
wires:
  - 4,2 -- 7,2
  - 2,5.4 -- 4,5.4 -- 4,6
  - 7,5 -- 10,5
  - 7,5 -- Q1.D
  - 4,6 |- Q1.G
  - Q1.S -- 7,7
style:
  grid: on
  pitch: 1.2
```

</details>

図1 の +5 V は Analog Discovery の電源出力 V+ (WaveForms の Supplies で 5 V にして入れる)。
流れるのは LED の 9 mA ほどなので V+ で足りる。CH2 はゲート、CH1 はドレインの電圧を GND から測る。

`SW` を閉じるとゲートに 5 V がかかり、MOSFET がオンになって LED が点く。
`RPD` (100 kΩ (キロオーム)、プルダウン) が `SW` を開けたときにゲートを確実に 0 V へ落とす。
`RG` (220 Ω) はゲートを充電する瞬間の電流を抑える保護抵抗。

- 2N7000 のしきい値電圧 V<sub>GS(th)</sub> (ドレイン電流が流れ始めるゲート-ソース間の電圧) は
  最小 0.8 V・代表 2.1 V・最大 3 V (V<sub>DS</sub> = V<sub>GS</sub>、I<sub>D</sub> = 1 mA の条件。onsemi NDS7002A/D Rev.11 の規格)。5 V を掛ければ、最大の 3 V より 2 V 以上高いので確実にオンになる
- オン抵抗 R<sub>DS(on)</sub> は V<sub>GS</sub> = 5 V で数 Ω 程度 (十分小さい)
- LED の電流: I = (5 − V<sub>F</sub>) / R1 ≈ (5 − 2.0) / 330 ≈ **9.1 mA**
  (R<sub>DS(on)</sub> による電圧降下 数十 mV は無視できるほど小さい)
- ゲートに流れる電流は**ほぼ 0** (MOSFET は電圧駆動)。`RG` があっても
  定常時の電圧降下はほぼ無い

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/02-transistors/breadboard/05-mosfet-switch.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 2N7000 でスイッチする
# 5V は AD の V+ から上の + レールへ、GND は上の − レール (下のレールは使わない)
board: half
parts:
  R1: resistor b5 b8 330
  D1: led c8(A) c9(K) red i=9.1mA vf=2.0V
  Q1: transistor e13(D) e14(G) e15(S) 2N7000
  RG: resistor b21 b14 220
  RPD: resistor a14 -t14 100k
  SW: button @ e17
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [V+, GND, 1+, 1-, 2+, 2-]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t2 black
  - AD.1+ -- a9 orange
  - AD.1- -- -t10 black
  - AD.2- -- -t19 black
  - AD.2+ -- a16 blue
  - d16 -- d14 blue
  - +t5 -- a5 red
  - b9 -- b13 orange
  - +t17 -- a17 red
  - g19 -- c21 orange
  - a15 -- -t15 black
```

</details>

図2 のとおり、5 V は Analog Discovery の V+ (赤) から上の + レールの `+t1` へ、GND (黒) は `-t2` へ入れる。

- **Q1 は上のブロックの e 行に、180 度回して挿す** (`e13` D・`e14` G・`e15` S)。
  2N7000 は**平らな面を見て左から S・G・D** (2SC1815 とは並びが違うので注意) なので、
  回すと左から D・G・S になり、線が重ならない
  ※ **実物で確かめる: onsemi の 2007 年版の図は S G D、2022 年版の表は D G S で食い違う。この教科書の図のピンの名前は 2007 年版 (S G D) に従う。実物はテスタで確かめる**
- **ドレイン (列 13)**: LED のカソード (列 9) から橙の線 `b9`–`b13`。CH1 の 1+ (橙) は `a9` に挿す
- **ゲート (列 14)**: `RG` の左端 (`b14`) と、− レールへ縦に挿した `RPD` (`a14`) が同じ列。
  CH2 の 2+ (青) は `a16` に挿し、`d16`–`d14` の青線でゲートの列へ渡す
- **ソース (列 15)**: `a15` から上の − レールへ (黒)
- 2N7000 のゲートは静電気で壊れやすい。触る前に PC の金属の部分などに触れて体の静電気を逃がし、`RPD` を先に挿しておく
- **スイッチ**: 上側のピン (列 17) は赤線で +5 V、下側のピン (`g19`) から橙の線で `RG` の右端 (`c21`) へ。
  タクトスイッチは対角の 2 ピン (上の 17 列と下の 19 列) を使う (理由は 3-3)
- 1− と 2− (黒) は上の − レール (`-t10` `-t19`) へ。下のレールは使わない

## オシロで見る

CH2 (ゲート) の立ち上がり 2.5 V でトリガを掛け (Normal)、SW を押す。押した瞬間の 1 回を
画面に止める。ゲートは RG (220 Ω) と 2N7000 の入力容量 (数十 pF) で 10 ns ほどで上がり、
V<sub>GS</sub> がしきい値を越えたところでドレインが落ちる (図3)。
ただし AD3 が標本を取る間隔は 8 ns (最大 125 MS/s)、付属ワイヤでつないだときの帯域は 9 MHz なので、
実際の画面では立ち上がりが 40 ns ほどに鈍り、点も数個しか乗らない。図3 の時間は目安で、ここで確かめるのは
順番 (ゲートが上がってからドレインが落ちる) と前後の電圧。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/02-transistors/scope/05-mosfet-switch.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 SW を押した瞬間 — ゲート (CH2) が上がるとドレイン (CH1) が落ちる
time: 20ns/div
trigger: ch2 rising 2.5V
ch1: {wave: "= 3.5V - 3.47V * step(t + 3ns) * (1 - exp(-(t + 3ns) / 8ns))", range: 1V/div, position: -3div}
ch2: {wave: "= 5V * step(t + 10ns) * (1 - exp(-(t + 10ns) / 15ns))", range: 1V/div, position: -3div}
measure: [vmax, vmin]
```

</details>

- CH2 は 0 V から約 5 V へ上がる (RG の電圧降下はほぼ 0)
- CH1 は押す前が約 3.5 V。オフの MOSFET と CH1 の入力抵抗 (1 MΩ) で LED に µA (マイクロアンペア) ほどしか
  流れず、LED の両端に 1.5 V ほど残るため 5 V にはならない。押すと約 0.03 V (数十 mV) まで落ちる
- タクトスイッチはチャタリング (接点の跳ね) で何度か開け閉めするが、トリガは最初の立ち上がりで
  止まるので、画面にはその 1 回が映る。時間軸を 1 ms/div ほどに広げると跳ねが見える

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| R1 | 抵抗 (1/4 W) | 330 Ω |
| RG | 抵抗 (1/4 W) | 220 Ω |
| RPD | 抵抗 (1/4 W) | 100 kΩ |
| D1 | LED (赤、5 mm) | V<sub>F</sub> ≈ 2.0 V |
| Q1 | ロジックレベル N-MOSFET | 2N7000 |
| SW | タクトスイッチ | — |
| — | 電源 | Analog Discovery の V+ (5 V) |

## 見るべき値

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| SW を押していないときのゲート電圧 (CH2) | 0 V | RPD がゲートを GND に落としている |
| SW を押していないときのドレイン電圧 (CH1) | 約 3.5 V | LED に µA しか流れず V<sub>F</sub> が 1.5 V ほど残る |
| SW を押したときのゲート電圧 (CH2) | 約 5 V | RG の電圧降下はほぼ 0 (ゲート電流がないため) |
| SW を押したときの LED の電流 | 約 9.1 mA | 計算値どおり。BJT のスイッチ (2-1) とほぼ同じ電流 |
| SW を押したときの Q1 の D-S 間電圧 (CH1) | 数十 mV 程度 (約 0.03 V) | R<sub>DS(on)</sub> が小さいので BJT の飽和電圧 (0.2 V) よりさらに小さい |

## LTspice での確かめ

`sim/05-mosfet-switch.cir` で図1 を過渡解析し、ゲートの電圧 (0 V / 3.3 V / 5 V) としきい値 V<sub>GS(th)</sub> (1 V / 2.1 V / 3 V) を振って読んだ。
2N7000 は SPICE の標準のレベル 1 の代用モデル (オン抵抗が V<sub>GS</sub> = 5 V・しきい値 2.1 V で約 3.4 Ω になるよう置いた仮定で、実測ではない)。
LED は V<sub>F</sub> が約 1.5 V (1 µA)・約 2.0 V (8.5 mA) になる仮定のモデルで、CH1 は 1 MΩ の負荷として置いた。
ゲートの立ち上がりの時間 (数十 ns) は入力容量を仮定した値で、ここでは走らせていない (対象外)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| SW を押した LED の電流 (V<sub>GS</sub> = 5 V、しきい値 2.1 V) | 約 9.1 mA | 9.0 mA | 合う |
| SW を押した D-S 間電圧 | 約 0.03 V | 0.031 V | 合う (オン抵抗の仮定の値) |
| SW を開けたときのドレイン (CH1) | 約 3.5 V | 3.43 V | 合う |
| 最大しきい値 3 V の個体で 5 V を掛けた LED の電流 | 確実にオン | 8.9 mA (D-S 間 0.045 V) | 合う |
| しきい値 3 V の個体に 3.3 V を掛けた LED の電流 | オンが浅くなる | 4.4 mA (D-S 間 1.6 V) | 合う (半分ほどしか点かない) |
| しきい値 2.1 V の個体に 3.3 V を掛けた LED の電流 | — | 8.8 mA (D-S 間 0.08 V) | 代表値なら 3.3 V でも点く |

</details>

## 出典

自作。

参考: [MOSFET (Wikipedia)](https://ja.wikipedia.org/wiki/MOSFET)、[2N7000 / BS170 データシート (Vishay, 70226)](https://www.vishay.com/docs/70226/70226.pdf)
