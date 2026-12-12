---
book: denken
chapter: 11
id: 11-12
title: シーケンス制御 — リレーの自己保持回路
tier: 200
source: 自作
board: BB
---

# 11-12 シーケンス制御 — リレーの自己保持回路

押しボタンは押している間しか閉じない。それでも「入」を一度押せば動き続け、「切」を押すまで止まらない —
電動機の運転回路はこう作る。からくりは、**リレーが自分の接点で自分のコイルの電流を保つ**ことで、これを**自己保持回路**という。
始動の押しボタン PB1 (a 接点) にリレーの a 接点を並列に、停止の押しボタン PB2 (b 接点) を直列に入れる。
もう 1 組の接点で負荷 (ここでは LED) を入り切りし、押した時刻とリレーの動きをオシロのタイムチャートで見る。

## この実験で確かめる式

| 式 (論理式) | 意味 |
| --- | --- |
| X = (PB1 + X) · PB2‾ | 自己保持の式。X はリレーが入っていること、+ は OR (並列)、· は AND (直列)、PB2‾ は b 接点 (押すと 0) |
| PB1 = 1 → X = 1 | 始動。押して離しても、X が自分を保つ (PB1 + X = 1) |
| PB2 を押す → X = 0 | 停止。PB1 と同時に押しても X = 0 (停止優先) |
| I_coil ≈ 5 V / 50 Ω (オーム) = 0.1 A、I_B ≈ (5 − 0.7) V / 1 kΩ ≈ 4 mA | コイルの電流と、Q1 を飽和させるベースの電流 |

a 接点はふだん開いていて押す (コイルに電流が流れる) と閉じる接点 (メーク、NO)、b 接点はその逆 (ブレーク、NC)。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/11-applications/circuit/12-self-holding.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 リレーの自己保持回路 (PB1 で入り、PB2 で切れる)
style:
  standard: jis
  pitch: 1.2
parts:
  VCC: vcc 3,1 5V
  PB2: button-nc 3,3 3,1 l=$\mathrm{PB2}$
  PB1: button 3,3 3,6 l=$\mathrm{PB1}$
  K1: relay 8,6 r180 G5V-2
  VCC: vcc 8.88,4.5 5V
  VCC: vcc 7.87,4.5 5V
  D1: diode 11.5,7 11.5,5 1N4148
  Q1: npn 9,9 mirror 2SC1815
  R1: resistor 12,12 12,9 1k
  R3: resistor 13.5,9 13.5,10.5 10k
  R2: resistor 7.71,7.5 7.71,9 330
  D2: led 7.71,9 7.71,10.5 l=$\mathrm{LED}$
  G2: ground 13.5,10.5
  G3: ground 8.88,10.5
  G4: ground 7.71,10.5
wires:
  - 3,3 -| K1.COM2
  - 3,6 -- 3,12
  - K1.NO2 |- 5.5,7
  - 5.5,7 -- 5.5,12
  - 3,12 -- 5.5,12 -- 12,12
  - K1.A2 |- 8.88,4.5
  - 11.5,5 -| K1.A2
  - K1.A1 |- Q1.C
  - 11.5,7 -| K1.A1
  - Q1.E |- 8.88,10.5
  - 12,9 -- 13.5,9
  - Q1.B -| 12,9
  - K1.COM1 |- 7.87,4.5
  - K1.NO1 |- 7.71,7.5
notes:
  - text 4.2,11.6 blue: CH1
  - text 6.7,9 blue: CH2
```

</details>

- 左の縦の列が操作の回路。+5 V → PB2 (b 接点) → PB1 (a 接点) → R1 → Q1 のベース。K1 の接点 COM2–NO2 が PB1 と並列に入り、
  これが自己保持の接点
- Q1 (2SC1815) がコイルを入り切りする。押しボタンに直接コイルの電流 (0.1 A) を流すと、タクトスイッチの定格 (多くは 50 mA) を超えるため。
  ボタンと接点に流れるのはベースの電流の 4 mA だけ
- D1 (1N4148) はコイルを切ったときの逆起電力を逃がす (01-circuits 7-1 と同じ)。R3 (10 kΩ) はボタンを離したときにベースを 0 V に落とす
- 負荷はもう 1 組の接点 COM1–NO1 で入り切りする LED。実際の制御盤では、ここが電動機の電磁接触器のコイルになる
- CH1 は保持の線 (PB1・NO2・R1 の節点)、CH2 は LED のアノード。どちらも GND 基準

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/11-applications/breadboard/12-self-holding.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 自己保持回路のブレッドボード
board: half
parts:
  PSU:
    type: device
    at: top
    label: 電源 5V (AC アダプタ)
    pins: ["+", "-"]
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3 (Scope)
    pins: [1+, 1-, 2-, 2+]
  PB2: button-nc @ e2
  PB1: button @ e6
  K1: relay @ f15
  Q1: transistor i14(E) i15(C) i16(B) 2SC1815 cap=right
  R1: resistor h10 h16 1k cap=below:-1,0
  R3: resistor j16 -b16 10k
  D1: diode g15(A) g18(K) 1N4148 cap=right
  R2: resistor h22 h26 330
  D2: led g26(A) g27(K) red
wires:
  - PSU.+ -- +t1 red
  - PSU.- -- -t3 black
  - j2 -- +b2 red
  - c4 -- c6 white
  - c8 -- c18 white
  - i8 -- i10 yellow
  - g10 -- d10 yellow
  - b10 -- b22 yellow
  - +t15 -- a15 red
  - j14 -- -b14 black
  - j18 -- +b18 red
  - j27 -- -b27 black
  - +t30 -- +b30 red
  - -t29 -- -b29 black
  - AD.1+ -- j10 yellow
  - AD.1- -- -b11 black
  - AD.2+ -- j26 green
  - AD.2- -- -b25 black
```

</details>

- K1 (G5V-2) は f15 に置く。下の列が 1 番 A1 (15 列)・4 番 COM1 (18 列)・6 番 NC1 (20 列)・8 番 NO1 (22 列)、上の列が 16 番 A2 (15 列)・13 番 COM2 (18 列)・11 番 NC2・9 番 NO2 (22 列)
- PB2 (2〜4 列) は下の側を + レールへ、上の側から白い線で PB1 (6〜8 列) の上の側と COM2 (18 列) へ。ここまでが X1 (PB2 を通った線)
- PB1 の下の側 (8 列) から黄色の線で 10 列へ移り、溝をまたいで上へ渡し、b 行で NO2 (22 列) へ。10 列の下の側から R1 (1 kΩ) が Q1 のベース (16 列) へ。この黄色の線が保持の線 X2 で、CH1 (1+) をつなぐ
- Q1 は i14 (E)・i15 (C)・i16 (B)。コレクタの 15 列がそのままコイルの A1。エミッタは − レールへ、R3 はベースと − レールの間
- D1 は A1 (15 列) からカソードを COM1 (18 列、+5 V) へ向けて g 行に置く
- 負荷: COM1 (18 列) を + レールへ、NO1 (22 列) → R2 (330 Ω) → LED (26 列) → − レール。CH2 (2+) は LED のアノード (26 列)
- 電源は 5 V の AC アダプタ。コイル 0.1 A と LED 9 mA で 0.55 W と USB 給電の Supplies の目安 1 W には収まるが、コイルの逆起電力から AD3 を守るため、AD3 は Scope だけに使う

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| 電源 | AC アダプタ | 5 V・0.5 A 以上 |
| K1 | リレー | オムロン G5V-2 (5 V。コイル 50 Ω・約 0.1 A、2 回路の切り替え接点) |
| PB1 | タクトスイッチ (a 接点) | 始動。緑のキャップのものを選ぶと分かりやすい |
| PB2 | タクトスイッチ (b 接点) | 停止。押すと開く品。無ければ a 接点のタクトスイッチと別の小さなリレーで作るか、ワニ口の線を外して代える |
| Q1 | トランジスタ | 2SC1815 |
| R1 | 抵抗 | 1 kΩ |
| R3 | 抵抗 | 10 kΩ |
| D1 | ダイオード | 1N4148 |
| R2 | 抵抗 | 330 Ω |
| LED | 赤の LED | 5 mm。約 9 mA |

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Scope | CH1 = 保持の線、CH2 = LED のアノード。どちらも 2 V/div、Offset −3 div。Time base 1 s/div |
| Trigger | Single。CH1 の立ち上がり 2.5 V、Position を左へ 4 目盛 (PB1 を押した瞬間を左寄りに) |
| カーソル | X1 = 1 s (PB1 を離した後)、X2 = 7 s (PB2 を押した後) |

PB1 を 0.3 s ほど押して離し、6 s 後に PB2 を押す。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/11-applications/scope/12-self-holding.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 PB1 を押して離しても入ったまま、PB2 で切れる (計算値)
time: 1s/div
trigger: ch1 rising 2.5V at -4div
ch1: {wave: "= 5V * step(t) * step(6s - t)", range: 2V/div, position: -3div}
ch2: {wave: "= 2V * step(t) * step(6s - t)", range: 2V/div, position: -3div}
cursors: [1s, 7s]
measure: [vmax, vmin]
notes:
  - band 0 300ms: PB1
  - band 6s 6.3s: PB2
  - text 3s 5V: 保持 (PB1 は離している)
```

</details>

1 s/div ではリレーの動作の遅れ (数 ms) は見えない。見たいときは Time base を 2 ms/div にし、PB1 を押した瞬間で Trigger する。
CH1 が 5 V に上がってから CH2 が上がるまでが、コイルの電流が育って接点が閉じるまでの時間。

## 見るべき値

| 状態 | 保持の線 (CH1) | LED (CH2) | コイル | 何が起きているか |
| --- | --- | --- | --- | --- |
| 始め | 0 V | 0 V | 0 | PB1 も接点も開いている |
| PB1 を押す (0〜0.3 s) | 5.0 V | 2.0 V | 約 0.09 A | PB1 を通ってベースに 約 4 mA、Q1 が入ってリレーが引く |
| PB1 を離す (X1 = 1 s) | 5.0 V | 2.0 V | 約 0.09 A | NO2 が PB1 の代わりに電流を通す (自己保持) |
| PB2 を押す (6 s〜) | 0 V | 0 V | 0 | 保持の線が切れ、リレーが落ちて NO2 も開く。PB2 を離しても戻らない |

コイルの電流と時間は下の LTspice のモデルの値 (計算値)。LED の電流は (5 − 2.0) V / 330 Ω ≒ 9 mA。

分かること:

- **一度入れたら、押しボタンを離しても入ったまま。** 状態を「覚える」のは接点 NO2 で、リレー 1 個が 1 ビットの記憶になる
  (フリップフロップのリレー版)
- **停止優先。** PB2 は PB1 と NO2 の両方より電源側にあるので、両方を同時に押すと止まる。非常停止はこの形にする
  (PB2 を PB1 だけと直列にすると始動優先になり、押している間は止まらない)
- **停電の後に勝手に動き出さない。** 電源が切れるとリレーが落ちて保持も外れるので、電源が戻っても PB1 を押すまで止まったまま。
  電動機を止めた状態から急に回さないための性質
- 動作の遅れ (リレーが引くまで数 ms、落ちるまで数 ms) は、コイルのインダクタンスと抵抗の時定数で決まる

## LTspice での確かめ

`sim/12-self-holding.cir` で過渡解析した。リレーは「コイル 50 Ω + 0.2 H、コイル電流 75 mA で接点が閉じ 30 mA で開く」とした仮定のモデル、
押しボタンは時刻で開閉するスイッチ、2SC1815 はほかの題と同じ仮定のモデル (Q1815)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 保持中 (3 s) の保持の線 / LED | 5.0 V / 2.0 V | 5.000 V / 2.004 V | 合う |
| 保持中のコイル電流 / ベース電流 | 約 0.09 A / 約 4 mA | 87.4 mA / 3.93 mA | 合う |
| LED の電流 | 9 mA | 9.08 mA | 合う |
| PB2 の後 (7 s) の保持の線 / LED | 0 V / 0 V | 1.1 mV / 50 mV (CH2 の 1 MΩ と LED の漏れ) | 合う |
| PB1 から LED まで / PB2 から消えるまで | 数 ms | 6.9 ms / 3.8 ms (モデルの値) | 合う |

</details>

## 出典

自作。

参考: [自己保持回路 (Wikipedia)](https://ja.wikipedia.org/wiki/自己保持回路)、[シーケンス制御 (Wikipedia)](https://ja.wikipedia.org/wiki/シーケンス制御)
