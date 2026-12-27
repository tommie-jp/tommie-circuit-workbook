# おまけ: 74HC の D-FF とゲートで作る電子サイコロ — 7 個の LED をサイコロの目に並べる

[10-19 電子サイコロ (4017 + 555)](../19-dice.md) のおまけ。題ではないので、目次と進み具合の表には出ない。

10-19 は 4017 と 555 で 6 個の LED のうち 1 個を点けた。ここでは手書きの回路図から起こした別の作り方を読む。
カウンタは D フリップフロップ (D-FF) 3 個、発振はインバータ 2 個で作り、7 個の LED を本物のサイコロの目の形に点ける。
SW を 1 回押すと回り、もう 1 回押すと止まる。

**実機では動かしていない。** 数は計算とシミュレーションの値。IC の型番・ゲートの割り当て・LED の並びは手書きの図に無く、動きから推定した。
回路の動きを読む話なので、実体配線図と AD3 の画面は載せない。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/10-logic/19-dice-discrete/circuit/README.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 74HC のゲートと D-FF で作る電子サイコロ
parts:
  CN1: terminal2 1.5,3 r180 mirror
  C2: ecap 3.3,1.5 3.3,4.5 10u
  C3: capacitor 5,1.5 5,4.5 10n
  U1G: kicad 6.6,3 74xx/74HC04
  C4: capacitor 7.8,1.5 7.8,4.5 10n
  U2C: kicad 9.4,3 74xx/74HC74
  C5: capacitor 10.6,1.5 10.6,4.5 10n
  U3C: kicad 12.2,3 74xx/74HC74
  C6: capacitor 13.4,1.5 13.4,4.5 10n
  U4E: kicad 15,3 74xx/74HC00
  C7: capacitor 16.2,1.5 16.2,4.5 10n
  U5E: kicad 17.8,3 74xx/74HC00
  U6E: kicad 19.8,3 74xx/74HC00
  V0: vcc 20.6,1.5 5V
  G0: ground 2.5,4.5
  R1: resistor 1,6.5 3.5,6.5 100k
  C1: capacitor 3.5,6.5 6.5,6.5 470n
  R2: resistor 3.5,6.5 3.5,8.5 10k
  U1A: kicad 2.25,8.5 74xx/74HC04
  U1B: kicad 4.75,8.5 74xx/74HC04
  Q1: port 7,9 in
  U6A: kicad 8.4,8.75 74xx/74HC00
  U1E: kicad 10.4,8.75 74xx/74HC04
  CK: port 11.8,8.75 out
  Q3: port 12.5,7 in
  Q4: port 12.5,7.5 in
  U4A: kicad 13.9,7.25 74xx/74HC00
  RST: port 14.4,8.6 in
  U4B: kicad 15.9,7.5 74xx/74HC00
  CK: port 16.4,8.85 in
  U4C: kicad 17.9,7.75 74xx/74HC00
  RST: port 19.2,7.75 out
  V1: vcc 1,11 5V
  SW: button 1,11 1,12.75 l=$\mathrm{SW}$
  R3: resistor 1,12.75 1,14.5 10k
  G1: ground 1,14.5
  C8: ecap 2.8,12.75 2.8,14.5 10u
  G2: ground 2.8,14.5
  R4: resistor 2.8,12.75 4.25,12.75 10k
  U1C: kicad 5.25,12.75 74xx/74HC04
  U1D: kicad 7,12.75 74xx/74HC04
  R26: resistor 4.25,11.5 8,11.5 47k
  U2A: kicad 9.75,12.75 74xx/74HC74
  V2: vcc 9.75,11.75 5V
  V3: vcc 10.9,14.2 5V
  Q1: port 11.1,12.5 out
  CK: port 12.6,13.6 in
  RST: port 13.3,15.1 in
  U2B: kicad 14.4,13.6 74xx/74HC74
  V4: vcc 14.4,12.6 5V
  Q2: port 15.75,13.35 out
  nQ2: port 17.05,14.35 out
  U3A: kicad 18.6,13.6 74xx/74HC74
  V5: vcc 18.6,12.6 5V
  Q3: port 19.95,13.35 out
  nQ3: port 21.25,14.35 out
  U3B: kicad 22.8,13.6 74xx/74HC74
  V6: vcc 22.8,12.6 5V
  Q4: port 24.15,13.35 out
  nQ4: port 25.45,14.35 out
  Q2: port 20.25,5.25 in
  Q4: port 20.25,5.75 in
  U5A: kicad 21.75,5.5 74xx/74HC00
  U5B: kicad 24,5.5 74xx/74HC00
  nQ3: port 20.25,7.25 in
  nQ4: port 20.25,7.75 in
  U5C: kicad 21.75,7.5 74xx/74HC00
  nQ4: port 20.25,9.25 in
  U5D: kicad 21.75,9.5 74xx/74HC00
  nQ2: port 20.25,10.75 in
  R6: resistor 25.5,4.5 27.5,4.5 22k
  R7: resistor 27.5,4.5 27.5,6 47k
  GB1: ground 27.5,6
  Tr1: npn 29.4,4.5 2SC1815
  D1: led 29.4,1.5 29.4,2.75
  R5: resistor 29.4,2.75 29.4,4 330
  VL1: vcc 29.4,1.5 5V
  GE1: ground 29.4,6
  R24: resistor 25.5,10.75 27.5,10.75 22k
  R25: resistor 27.5,10.75 27.5,12.25 47k
  GB7: ground 27.5,12.25
  Tr7: npn 29.4,10.75 2SC1815
  D7: led 29.4,7.75 29.4,9
  R23: resistor 29.4,9 29.4,10.25 330
  VL7: vcc 29.4,7.75 5V
  GE7: ground 29.4,12.25
  f: port 26.25,6.5 out
  a: port 26.25,7.15 out
  g: port 26.25,7.85 out
  c: port 26.25,9.15 out
  e: port 26.25,9.85 out
wires:
  - CN1.2 -| 2.5,1.5 -- 20.6,1.5
  - CN1.1 -| 2.5,4.5 -- 19.8,4.5
  - 6.6,1.5 -- U1G.VCC
  - U1G.GND -- 6.6,4.5
  - 9.4,1.5 -- U2C.VCC
  - U2C.GND -- 9.4,4.5
  - 12.2,1.5 -- U3C.VCC
  - U3C.GND -- 12.2,4.5
  - 15,1.5 -- U4E.VCC
  - U4E.GND -- 15,4.5
  - 17.8,1.5 -- U5E.VCC
  - U5E.GND -- 17.8,4.5
  - 19.8,1.5 -- U6E.VCC
  - U6E.GND -- 19.8,4.5
  - 1,6.5 -- 1,8.5 -- U1A.1A
  - U1A.1Y -- 3.5,8.5 -- U1B.2A
  - U1B.2Y -- 6.5,8.5 -- U6A.1A
  - 6.5,8.5 -- 6.5,6.5
  - 7,9 -- U6A.1B
  - U6A.1Y -- U1E.5A
  - U1E.5Y -- 11.8,8.75
  - 12.5,7 -- U4A.1A
  - 12.5,7.5 -- U4A.1B
  - U4A.1Y -- U4B.2A
  - 14.4,8.6 -- 15,8.6 -- 15,7.75 -- U4B.2B
  - U4B.2Y -- U4C.3A
  - 16.4,8.85 -- 17,8.85 -- 17,8 -- U4C.3B
  - U4C.3Y -- 19.2,7.75
  - 1,12.75 -- 2.8,12.75
  - 4.25,11.5 -- 4.25,12.75 -- U1C.3A
  - U1C.3Y -- U1D.4A
  - U1D.4Y -- 8,12.75 -- U2A.1CLK
  - 8,12.75 -- 8,11.5
  - 9.75,11.75 -- U2A.1PRE
  - 10.9,14.2 -- 10.9,14.5 -- 9.75,14.5 -- U2A.1CLR
  - U2A.1Q -- 11.1,12.5
  - U2A./1Q -- 11.75,13 -- 11.75,10.75 -- 8.5,10.75 -- 8.5,12.5 -- U2A.1D
  - 12.6,13.6 -- U2B.2CLK
  - 14.4,12.6 -- U2B.2PRE
  - U2B.2Q -- 15.75,13.35
  - U2B./2Q -- 16.4,13.85 -- 16.4,13.6 -- U3A.1CLK
  - 16.4,13.6 -- 16.4,11.6 -- 13.15,11.6 -- 13.15,13.35 -- U2B.2D
  - 16.4,13.85 -- 16.4,14.35 -- 17.05,14.35
  - 18.6,12.6 -- U3A.1PRE
  - U3A.1Q -- 19.95,13.35
  - U3A./1Q -- 20.6,13.85 -- 20.6,13.6 -- U3B.2CLK
  - 20.6,13.6 -- 20.6,11.6 -- 17.35,11.6 -- 17.35,13.35 -- U3A.1D
  - 20.6,13.85 -- 20.6,14.35 -- 21.25,14.35
  - 22.8,12.6 -- U3B.2PRE
  - U3B.2Q -- 24.15,13.35
  - U3B./2Q -- 24.8,13.85 -- 24.8,11.6 -- 21.55,11.6 -- 21.55,13.35 -- U3B.2D
  - 24.8,13.85 -- 24.8,14.35 -- 25.45,14.35
  - 13.3,15.1 -- 14.4,15.1 -- 18.6,15.1 -- 22.8,15.1
  - U2B.2CLR -- 14.4,15.1
  - U3A.1CLR -- 18.6,15.1
  - U3B.2CLR -- 22.8,15.1
  - 20.25,5.25 -- U5A.1A
  - 20.25,5.75 -- U5A.1B
  - U5A.1Y -- 22.875,5.5 -- 22.875,5.25 -- U5B.2A
  - 22.875,5.5 -- 22.875,5.75 -- U5B.2B
  - 20.25,7.25 -- U5C.3A
  - 20.25,7.75 -- U5C.3B
  - 20.25,9.25 -- U5D.4A
  - 20.25,10.75 -- 20.75,10.75 -- 25.5,10.75
  - 20.75,10.75 -- 20.75,9.75 -- U5D.4B
  - U5B.2Y -- 25.5,5.5 -- 25.5,4.5
  - 25.5,5.5 -- 25.5,6.5 -- 26.25,6.5
  - U5C.3Y -- 25.5,7.5 -- 25.5,7.15 -- 26.25,7.15
  - 25.5,7.5 -- 25.5,7.85 -- 26.25,7.85
  - U5D.4Y -- 25.5,9.5 -- 25.5,9.15 -- 26.25,9.15
  - 25.5,9.5 -- 25.5,9.85 -- 26.25,9.85
  - 27.5,4.5 -- Tr1.B
  - 29.4,4 -- Tr1.C
  - Tr1.E -- 29.4,6
  - 27.5,10.75 -- Tr7.B
  - 29.4,10.25 -- Tr7.C
  - Tr7.E -- 29.4,12.25
notes:
  - text 11,1 blue center: 電源とパスコン
  - text 2.25,5.7 blue center: 発振
  - text 15.9,6.2 blue center: 6 でリセット
  - text 4,10.3 blue center: スイッチ (押すたびに回す / 止める)
  - text 17,11.1 blue center: 6 進カウンタ
  - text 24.9,6.1 blue center: b, f
  - text 24.9,8 blue center: a, g
  - text 24.9,10 blue center: c, e
  - text 24.9,11.1 blue center: d
  - arrow 27.4,8 27.4,6.8 blue
  - arrow 27.4,8.6 27.4,9.9 blue
  - text 27.4,8.3 blue center: ×7
expect:
  - match: 個の部品は KiCad の記号
    why: ゲートと D-FF は、ピン番号の出る KiCad の記号でわざと描いている
style:
  pitch: 1.4
```

</details>

同じ名前の端子 (`CK` `RST` `Q1`〜`Q4` `nQ2`〜`nQ4`) どうしはつながっている。`n` は反転 (上線) の意味。
ゲートの英字は IC の中の何個めかを表す (`U1A` は U1 の 1 個め)。

- **発振** (U1A・U1B・R1・R2・C1): 周波数は 1 ÷ (2.2 × R2 × C1) = 1 ÷ (2.2 × 10 kΩ (キロオーム) × 470 nF) ≈ 97 Hz
- **スイッチ** (R3・C8・R4・R26・U1C・U1D): C8 でチャタリングをならし、R4 と R26 でヒステリシス (上がるときと下がるときのしきい値の差) を付ける
- **回す・止める** (U2A・U6A・U1E): U2A は D に /Q を戻してあり、SW を押すたびに Q1 が反転する。Q1 が H の間だけ発振が `CK` に通る
- **6 進カウンタ** (U2B・U3A・U3B): /Q を D と次の段のクロックにつなぎ、2 進で数える。Q2 が 1 の位、Q3 が 2 の位、Q4 が 4 の位
- **6 でリセット** (U4A〜U4C): Q3 と Q4 が両方 H (= 6) になると、U4B と U4C のラッチが `RST` を L にして 0 へ戻す。`RST` は `CK` が L になるまで L のまま
- **LED の駆動**: 図には Tr1 と Tr7 の 2 組だけを描いた。残りの f・a・g・c・e にも同じ回路を付け、全部で 7 組にする
- 使わないゲートの入力 (U1 の 1 個・U4 の 1 個・U6 の 3 個) は GND につなぐ
- パスコンは手書きの図のとおり C3〜C7 の 5 個。IC は 6 個なので、組むときは U6 にも 1 個足す

## LED の並びと目

信号 a〜g は、LED をオン・オフするトランジスタの入力。H で点く。中央の d のほかは 2 個が組で点くので、信号は 4 種類で足りる。

![LED a〜g の並びと、目 1〜6 で点く LED](led-layout.svg)

図2 LED の並び (推定)。左の列が上から a・b・c、中央が d、右の列が上から e・f・g。

| カウンタ | 目 | d | a・g | c・e | b・f |
| --- | --- | --- | --- | --- | --- |
| 0 | 1 | 点 | | | |
| 1 | 2 | | | 点 | |
| 2 | 3 | 点 | 点 | | |
| 3 | 4 | | 点 | 点 | |
| 4 | 5 | 点 | 点 | 点 | |
| 5 | 6 | | 点 | 点 | 点 |

式にすると、d は「Q2 でない」、a・g は「Q3 または Q4」、c・e は「Q2 または Q4」、b・f は「Q2 かつ Q4」。
NAND は入力を反転すると OR になるので、`nQ2`〜`nQ4` を使えば NAND だけで作れる。

## タイミング

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/10-logic/19-dice-discrete/logic/README-1.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図3 6 進カウンタと LED の点灯 (シミュレーション)
device: generic
time: 8ms/div
signals:
  CK: edges 0s=0 5.16ms=1 10.33ms=0 15.49ms=1 20.65ms=0 25.82ms=1 30.98ms=0 36.14ms=1 41.31ms=0 46.47ms=1 51.63ms=0 56.80ms=1 61.96ms=0 67.13ms=1 72.29ms=0 77.45ms=1
  Q2: edges 0s=1 5.16ms=0 15.49ms=1 25.82ms=0 36.14ms=1 46.47ms=0 56.80ms=1 67.13ms=0 77.45ms=1
  Q3: edges 0s=0 25.82ms=1 46.47ms=0
  Q4: edges 0s=1 5.16ms=0 46.47ms=1 67.13ms=0
  RST: edges 0s=1 5.16ms=0 10.33ms=1 67.13ms=0 72.29ms=1
  d: edges 0s=0 5.16ms=1 15.49ms=0 25.82ms=1 36.14ms=0 46.47ms=1 56.80ms=0 67.13ms=1 77.45ms=0
  ag: edges 0s=1 5.16ms=0 25.82ms=1 67.13ms=0
  ce: edges 0s=1 5.16ms=0 15.49ms=1 25.82ms=0 36.14ms=1 67.13ms=0 77.45ms=1
  bf: edges 0s=1 5.16ms=0 56.80ms=1 67.13ms=0
buses:
  Count: Q4 Q3 Q2 dec
cursors: [5.17ms, 67.13ms]
notes:
  - text below: Count 0 → 1 → 2 → 3 → 4 → 5 が、サイコロの目 1 → 2 → 3 → 4 → 5 → 6 に当たる
  - text below: 点く LED は d が 1 個、ag・ce・bf が 2 個ずつ (H で点灯)。5 の次の 6 はリセットで一瞬で消え、0 に戻る
```

</details>

- `CK` の立ち上がりで 1 つ進む。1 周は 62.0 ms で、1 秒に約 16 周する。止まる目は選べない
- 5 の次は 6 になるが、すぐにリセットがかかって 0 へ戻る。この間は 1 µs (マイクロ秒) より短く、LED には見えない

## R26 を 47 kΩ にする理由

手書きの図の R26 は 20 kΩ だった。この値では、2 回めに押しても止まらないことがある。

SW を離して C8 が放電しても、U1D の出力 (H = 5 V) から R26 → R4 → R3 と電流が流れ続ける。U1C の入力は次の電圧で落ち着く。

5 V × (R3 + R4) ÷ (R3 + R4 + R26)

| R26 | 落ち着く電圧 | 動き |
| --- | --- | --- |
| 20 kΩ | 2.50 V | しきい値 (電源の約半分) と重なる。L に戻るかは IC しだい |
| 47 kΩ | 1.49 V | L に戻る。図1 はこの値 |
| 100 kΩ | 0.83 V | L に戻る。ヒステリシスは狭くなる |

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/10-logic/19-dice-discrete/logic/README-2.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図4 SW で回す・止める — R26 が 20k と 47k の比べ (シミュレーション)
device: generic
time: 70ms/div
signals:
  SW: edges 0s=0 50.00ms=1 130.00ms=0 450.00ms=1 530.00ms=0
  S_20k: edges 0s=0 50.00ms=1
  Q1_20k: edges 0s=0 50.00ms=1
  S_47k: edges 0s=0 50.00ms=1 236.12ms=0 450.00ms=1 636.12ms=0
  Q1_47k: edges 0s=0 50.00ms=1 450.00ms=0
notes:
  - text below: S は U1D の出力 (U2A のクロック)、Q1 が H の間だけ回る。74HC04 のしきい値を 2.5 V とした計算
  - text below: 20k では SW を離しても S が L に戻らず、2 回めを押しても止まらない。47k なら止まる
```

</details>

47 kΩ では、離してから約 0.11 秒で S が L に戻り、次の押しを受け付ける。

## シミュレーションでの確かめ

[dice-tb.v](dice-tb.v) に図1 のつながりをゲートの単位で書き、iverilog で回した。
発振の周期 (理想の式)、ゲートの遅れ 10 ns、D-FF の遅れ 20 ns、74HC04 のしきい値 2.5 V は仮定。SW のチャタリングは入れていない。

```bash
# WSL2 の bash (このフォルダで)
iverilog -g2012 -o /tmp/dice dice-tb.v && vvp /tmp/dice
iverilog -g2012 -Ptb.R26=20000.0 -o /tmp/dice dice-tb.v && vvp /tmp/dice
```

```text
count=0  d=1 ag=0 ce=0 bf=0  LED 1 個
count=1  d=0 ag=0 ce=1 bf=0  LED 2 個
count=2  d=1 ag=1 ce=0 bf=0  LED 3 個
count=3  d=0 ag=1 ce=1 bf=0  LED 4 個
count=4  d=1 ag=1 ce=1 bf=0  LED 5 個
count=5  d=0 ag=1 ce=1 bf=1  LED 6 個
1 周 62.0 ms
R26=47 k: 2 回めの押しの前 S=0 Q1=1
R26=47 k: 2 回めの押しの後 Q1=0
R26=20 k: 2 回めの押しの前 S=1 Q1=1
R26=20 k: 2 回めの押しの後 Q1=1
```

20 kΩ の行は、2 本めのコマンドの最後の 2 行 (ほかの行は 47 kΩ と同じ)。Q1 が 0 なら止まり、1 なら回ったまま。

## 出典

手書きの回路図から起こし、図は描き直した。

参考: [SN74HC04 データシート](https://www.ti.com/lit/ds/symlink/sn74hc04.pdf)、[SN74HC74 データシート](https://www.ti.com/lit/ds/symlink/sn74hc74.pdf)、[SN74HC00 データシート](https://www.ti.com/lit/ds/symlink/sn74hc00.pdf)
