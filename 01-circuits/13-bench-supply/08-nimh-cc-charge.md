---
book: circuits
chapter: 13
id: 13-8
title: 定電流で充電する — NiMH と、やってはいけない Li-ion
tier: 200
source: 自作
---

# 13-8 定電流で充電する — NiMH と、やってはいけない Li-ion

ニッケル水素 (NiMH) の充電池は、**小さな一定の電流を決まった時間流す**だけで充電できる。電池の容量を C (シー、単 4 の 800 mAh なら 800 mA を 1 時間ぶん) と書き、
容量の 1/10 の電流 (0.1 C = 80 mA) で 14〜16 時間流すのが、昔からの標準の充電 (目安)。充電の効率は 100 % ではないので、容量の 1.4〜1.6 倍の電荷を入れる。
80 mA × 16 h = 1,280 mAh で、800 mAh の 1.6 倍。

電源装置の CC (13-2) を使えば、この定電流がそのまま作れる。電圧のつまみは電流を決めるのではなく、**上限**として 1.65 V に置く。
電池の電圧が上限より低い間は CC で 80 mA が流れ、何かの故障で電池の電圧が上がりすぎたときだけ CV に入って電流が絞られる。

0.1 C のゆっくりした充電は、満充電の後もしばらく続けて電池を大きく傷めない、と言われる範囲 (目安)。それより速い充電 (0.5 C や 1 C) は、満充電を電圧の下がり (−ΔV (Δ はデルタ)) や温度で
見つけて止める専用の充電器の仕事で、電源装置でやってはいけない。

**Li-ion (リチウムイオン) は電源装置で充電してはいけない。** Li-ion は CC のあと 4.20 V (品種で決まる値) の CV に移り、電流が十分小さくなったら止める決まった手順 (CC-CV) が要る。
電圧を 4.2 V より少し上げすぎる、止め忘れる、保護回路の無いセルに大きな電流を流す、のどれでも発熱・発火のおそれがある。電源装置の CV/CC は形だけ似ているが、
止める仕組みも、セルの温度を見る仕組みも無い。Li-ion は 5-8 の TP4056 のような専用の充電 IC で充電する。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/13-bench-supply/circuit/08-nimh-cc-charge.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 NiMH 電池 1 本を電源装置の定電流 80 mA で充電する
parts:
  U1:
    type: device
    at: 2,3
    label: PSU
    pins: ["+", "-"]
    turn: mirror
  B1: battery 7,3 7,6 1.2
  M1: voltmeter 9,3 9,6 l=$\mathrm{CH1}$
  RS: resistor 7,6 7,8 1
  M2: voltmeter 5,6 5,8 l=$\mathrm{CH2}$
  G1: ground 7,8
wires:
  - U1.+ -- 7,3 -- 9,3
  - 7,6 -- 9,6
  - 5,6 -- 7,6
  - U1.- -| 4,8
  - 4,8 -- 5,8 -- 7,8
style:
  grid: on
  pitch: 1.2
```

</details>

- PSU は電源装置 (電圧の上限 1.65 V、電流制限 80 mA)。B1 は単 4 の NiMH 電池 (公称 1.2 V、800 mAh の例) を電池ホルダーに入れたもの
- RS (1 Ω (オーム)) は電流を見るシャント。CH2 が RS の両端 (80 mA で 80 mV)、CH1 が電池の両端
- 電池の + を電源装置の + に、− を − (RS を通して) に。逆につなぐと電池を放電させる向きに電流が流れるので、つなぐ前にテスターで向きを確かめる

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/13-bench-supply/breadboard/08-nimh-cc-charge.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 電池ホルダーの線をブレッドボードに挿し、戻りに RS を入れる
board: half
parts:
  PSU:
    type: device
    at: top
    label: 電源装置 (1.65 V、電流制限 80 mA)
    pins: ["-", "+"]
  BAT:
    type: device
    at: top
    label: 単 4 NiMH 電池 (ホルダー)
    pins: ["+", "-"]
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3 (CH2)
    pins: [2+, 2-, GND]
  AD1:
    type: device
    at: top
    label: AD3 (CH1)
    pins: [1+, 1-]
  RS: resistor g10 g15 1
wires:
  - PSU.- -- -b1 black
  - PSU.+ -- a5 red
  - BAT.+ -- b5 red
  - BAT.- -- a10 blue
  - e10 -- f10 blue
  - j15 -- -b15 black
  - AD1.1+ -- c5 yellow
  - AD1.1- -- c10 white
  - AD.2+ -- j10 green
  - AD.2- -- i15 black
  - AD.GND -- -b20 black
```

</details>

- 電源装置の + (赤) と電池ホルダーの + (赤) を 5 列に挿す。電池ホルダーの − (青) は 10 列、そこから下のブロックへ渡して RS (`g10`–`g15`)、15 列から下の青いレールへ
- 電源装置の − (黒) は下の青いレールへ。RS が電源装置の − と電池の − の間に入る
- CH1 は 1+ を 5 列、1− を 10 列 (電池の両端)。CH2 は 2+ を 10 列 (`j10`)、2− を 15 列 (`i15`)。AD3 の GND は下の青いレール
- 流れる電流は 80 mA で、ブレッドボードの範囲 (1 穴 200 mA) の内側。ただし 16 時間つなぐので、ブレッドボードの接触の緩みに注意する (電流は電源装置の表示でときどき見る)

## 計器の設定

電源は電源装置 (CC がこの題の主役)。AD3 は Scope だけを使う。

1. 電池をつながずに、電源装置を 1.65 V・電流制限 80 mA にする。出力を切ってから電池をつなぐ
2. Scope は CH1 500 mV/div、CH2 20 mV/div、どちらも 0 V を下から 1 目盛 (−4 div)、時間軸 1 s/div。トリガは単発で CH2 の立ち上がり 40 mV
3. 出力を入れる (t = 0)。電源装置の表示が CC・80 mA であることを確かめる
4. タイマーを 16 時間に合わせ、時間が来たら出力を切る (電源装置は自分では止まらない)。1 時間おきに電池の電圧と温度 (手で触って温かくない) を見る

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/13-bench-supply/scope/08-nimh-cc-charge.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 出力を入れると電流 80 mA (CH2)、電池の電圧 (CH1) は 1.25 V から 1.26 V へ
time: 1s/div
trigger: ch2 rising 40mV at -4div
ch1: {wave: "= 1.25V + 8mV * step(t)", range: 500mV/div, position: -4div}
ch2: {wave: "= 80mV * step(t)", range: 20mV/div, position: -4div}
cursors: [5s]
measure: [vmax, vmin]
```

</details>

図3 は理想 (計算) の画面で、電池を 1.25 V の起電力 + 内部抵抗 0.1 Ω のモデル (仮定) で描いた。CH2 は 80 mV (= 80 mA) で平ら。
CH1 は 1.25 V から内部抵抗の分 (80 mA × 0.1 Ω = 8 mV) だけ上がって 1.26 V。電源装置の出力は、これに RS の 80 mV を足した 1.34 V で、1.65 V の上限より低いので CC のまま。

16 時間の間に電池の電圧は 1.4 V 台へゆっくり上がる (目安。電池の品種と温度で違う)。これは Scope の画面では追えないので、テスターで 1 時間ごとに読んで表にする。

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| B1 | NiMH 充電池 (単 4) と電池ホルダー | 公称 1.2 V、800 mAh の例 (容量は電池の表示で読み替える) |
| RS | 抵抗 (1/4 W) | 1 Ω (80 mA で 6.4 mW) |
| — | 電源 | 電源装置 (電圧の上限 1.65 V、電流制限 80 mA = 0.1 C)。この章の題なので電源装置を使う |
| — | 計器 | AD3 の Scope (CH1 = 電池、CH2 = RS の両端)、テスター |

## 見るべき値

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| 電流 (CH2・電源装置の表示) | 80 mA (0.1 C) で一定、表示は CC | 電源装置の CC が充電の電流を決める |
| 電池の電圧 (始め) | 約 1.26 V (起電力 1.25 V + 内部抵抗の 8 mV、仮定のモデル) | 電池の電圧は電流で少し持ち上がる |
| 電源装置の出力 (始め) | 約 1.34 V | 1.65 V の上限まで余裕があるので CC のまま |
| 電池の電圧 (終わりの目安) | 1.4 V 台 | 満充電に近づくと電圧が上がる |
| 入れた電荷 | 80 mA × 16 h = 1,280 mAh (容量の 1.6 倍) | 充電の効率の分だけ多めに入れる |
| もし電池の電圧が 1.6 V まで上がったら | 電源装置が CV に入り、電流が 45 mA に絞られる (モデル) | 電圧の上限は故障のときの保険 |

- 単 3 (2,000 mAh) なら 0.1 C は 200 mA で、ブレッドボードの 1 穴の上限 (200 mA) ちょうどになる。単 3 は電池ホルダーから電源装置へ直接つなぎ、ブレッドボードを通さない
- 電池を何本も直列にして 1 本ずつの電圧を見ずに充電すると、容量の違う電池が過充電になる。この題は 1 本だけにする

## LTspice での確かめ

`sim/08-nimh-cc-charge.cir` で、図1 の電源装置を t = 1 s で入れたときの電流と電圧を、電池の起電力 1.25 V・1.45 V・1.60 V の 3 通りで解いた。
電池は起電力 + 内部抵抗 0.1 Ω の仮定のモデル (充電の化学は入れていない)、電源装置は CV/CC のモデル (5-15 と同じ)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 電流 (起電力 1.25 V・1.45 V) | 80 mA | 80.0 mA・80.0 mA | 合う (どちらも CC) |
| 電池の端子の電圧 (起電力 1.25 V) | 約 1.26 V | 1.258 V | 合う |
| 電源装置の出力 (起電力 1.25 V・1.45 V) | 約 1.34 V・1.54 V | 1.338 V・1.538 V | 合う |
| 起電力 1.60 V のときの電流 | 45 mA (CV に入る) | 45.5 mA、出力 1.650 V | 合う |

</details>

16 時間の充電の電圧の変わり方は、電池のモデルに化学が入っていないので確かめていない。表の「1.4 V 台」は目安で、実測で書き換える。

## 出典

自作。

参考: [ニッケル・水素充電池 (Wikipedia)](https://ja.wikipedia.org/wiki/ニッケル・水素充電池)、[リチウムイオン二次電池 (Wikipedia)](https://ja.wikipedia.org/wiki/リチウムイオン二次電池)、[Battery charger (Wikipedia)](https://en.wikipedia.org/wiki/Battery_charger)
